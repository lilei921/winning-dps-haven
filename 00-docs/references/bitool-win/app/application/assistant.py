"""交付助手（P2-07/08 规则版）：失败归因建议 + 交付文档草稿。

不调用外部模型；所有结论来自 Issue/Evidence 与固定 playbook。
后续接入 LLM 时保留同样的输入/输出契约，便于替换。
"""

from __future__ import annotations

from collections import OrderedDict
from datetime import datetime
from pathlib import Path
from typing import Any

from app.application.ai_provider import LLMConfig, OpenAICompatibleProvider, attribution_messages
from app.infra.case_store import CaseStore

PLAYBOOKS: dict[str, dict[str, Any]] = {
    "TIME_FIELD_NOW": {
        "summary": "DWS/HDW 时间字段使用 NOW() 或 CURRENT_DATE，导致 HDW/ODS 不可追溯。",
        "likely_causes": ["上游 source_sql 的 SNAPSHOT_AT/TIME_KEY 取了数据库当前时间", "增量字段配置缺失"],
        "actions": [
            "在 DWS source_sql 中把 SNAPSHOT_AT/TIME_KEY 改为业务时间字段（就诊/出院/报告时间）",
            "重新生成 DWS → HDW → ODS，确认时间过滤使用 @kssj/@jssj",
        ],
        "verify": ["HDW/ODS 状态变为已生成", "抽查生成 SQL 中不再出现 NOW()/CURRENT_DATE"],
    },
    "DIM_REF": {
        "summary": "生成 SQL 直接引用了 DIM_* 维表。",
        "likely_causes": ["口径或 source_sql 中把维表关联写在了 ODS/HDW 层"],
        "actions": ["把 DIM_* 关联前移到 DWS/HDW 事实层", "或在 source_sql 中改用可追溯的维度字段"],
        "verify": ["重新生成后 SQL 中不再出现 DIM_* 直接引用"],
    },
    "SOURCE_SQL_MISSING": {
        "summary": "被引用的表缺少 source_sql，无法反推上游逻辑。",
        "likely_causes": ["ODR/DF 作业未刷新", "表未纳入作业映射", "source_sql 目录未同步"],
        "actions": ["刷新 ODR/DataFactory 作业并补取 source_sql", "确认表名/别名与作业输出一致"],
        "verify": ["G2 覆盖率 100%", "Readiness 的 source_sql 缺失 blocking 消失"],
    },
    "UPSTREAM_NOT_GENERATED": {
        "summary": "上游层未生成，当前层无法继续。",
        "likely_causes": ["上游层生成失败或未执行", "上游 source_sql 缺失"],
        "actions": ["按 ADS→DWS→HDW→ODS 顺序修复并重生成", "先看同指标的上一层错误，不要直接重试当前层"],
        "verify": ["上一层状态为已生成", "当前层重新生成成功"],
    },
    "DEFINITION_FAIL": {
        "summary": "指标定义接口获取失败。",
        "likely_causes": ["Token/登录失效", "指标定义接口不可用", "指标代码不存在"],
        "actions": ["重新登录/刷新 Token", "在指标清单中核对该指标定义", "重新解析画布"],
        "verify": ["定义接口返回正常", "明细 CSV 中指标名称/公式完整"],
    },
    "EMPTY_CANVAS": {
        "summary": "画布没有指标明细或解析结果为空。",
        "likely_causes": ["菜单/画布未解析", "画布配置为空", "解析接口失败"],
        "actions": ["先重新解析菜单，再重新解析画布", "检查画布配置指标是否为空"],
        "verify": ["画布明细 CSV 有数据行", "Readiness G1 通过"],
    },
    "SQL_STATIC_INVALID": {
        "summary": "生成 SQL 未通过静态校验。",
        "likely_causes": ["派生表未输出外层引用字段", "别名不可见", "占位符未替换"],
        "actions": ["按错误提示补齐派生表输出字段/别名", "检查 ODS 契约与参数替换"],
        "verify": ["静态校验通过", "执行结果与上游一致"],
    },
    "UNTRACEABLE_FIELD": {
        "summary": "上游字段不可追溯，当前层按设计不生成。",
        "likely_causes": ["source_sql 未输出该字段", "字段映射缺口"],
        "actions": ["在 source_sql 中补齐字段映射", "确认该字段是否真的可追溯；否则登记例外审批"],
        "verify": ["字段出现在上游 SELECT", "重新生成后状态为已生成"],
    },
    "RESULT_MISMATCH": {
        "summary": "四层结果值不一致。",
        "likely_causes": ["口径/过滤条件差异", "时间范围或机构范围不一致", "去重键不同"],
        "actions": ["对比四层 SQL 的 WHERE/GROUP BY/去重键", "用下钻明细定位差异行"],
        "verify": ["四层结果一致或差异有书面说明"],
    },
}

DEFAULT_PLAYBOOK = {
    "summary": "未归类的失败，需要查看原始错误与 SQL。",
    "likely_causes": ["需要人工判读"],
    "actions": ["打开 Issue 详情与原始错误", "保留错误原文，不做强行归类"],
    "verify": ["错误可复现并已定位"],
}


class AssistantService:
    def __init__(self, store: CaseStore, provider=None):
        self.store = store
        self.provider = provider if provider is not None else OpenAICompatibleProvider(LLMConfig.from_env())

    def attribution(self, case_id: str, *, use_llm: bool = False) -> dict[str, Any]:
        issues = [
            issue
            for issue in self.store.list_issues(case_id=case_id, status=None)
            if issue.get("status") in {"open", "acknowledged"}
        ]
        grouped: "OrderedDict[str, dict[str, Any]]" = OrderedDict()
        for issue in issues:
            cause = issue["cause_code"]
            group = grouped.setdefault(
                cause,
                {
                    "cause_code": cause,
                    "count": 0,
                    "layers": set(),
                    "indicators": [],
                    "issue_ids": [],
                    "severity": issue.get("severity") or "medium",
                },
            )
            group["count"] += 1
            if issue.get("layer"):
                group["layers"].add(issue["layer"])
            if issue.get("indicator_code") and issue["indicator_code"] not in group["indicators"]:
                group["indicators"].append(issue["indicator_code"])
            group["issue_ids"].append(issue["issue_id"])
            if issue.get("severity") == "blocker":
                group["severity"] = "blocker"

        recommendations = []
        for cause, group in grouped.items():
            playbook = PLAYBOOKS.get(cause, DEFAULT_PLAYBOOK)
            recommendations.append(
                {
                    "cause_code": cause,
                    "severity": group["severity"],
                    "count": group["count"],
                    "layers": sorted(group["layers"]),
                    "indicators": group["indicators"][:20],
                    "issue_ids": group["issue_ids"][:50],
                    "summary": playbook["summary"],
                    "likely_causes": playbook["likely_causes"],
                    "actions": playbook["actions"],
                    "verify": playbook["verify"],
                    "confidence": "rule-based",
                }
            )
        recommendations.sort(key=lambda item: (item["severity"] != "blocker", -item["count"]))
        result = {
            "case_id": case_id,
            "mode": "rules",
            "generated_at": datetime.now().isoformat(timespec="seconds"),
            "open_issues": len(issues),
            "recommendations": recommendations,
            "next_actions": [item for rec in recommendations[:3] for item in rec["actions"][:1]],
        }
        if use_llm and self.provider is not None and self.provider.enabled:
            try:
                result["llm_analysis"] = self.provider.complete(attribution_messages(result))
                result["mode"] = "rules+llm"
            except Exception as exc:  # noqa: BLE001 - LLM 失败必须回退规则结果
                result["llm_error"] = str(exc)
        return result

    def delivery_doc(self, case_id: str) -> dict[str, Any]:
        read = self.store.get_case(case_id)
        if not read:
            raise KeyError(case_id)
        artifacts = self.store.list_artifacts(case_id=case_id)
        approvals = self.store.list_approvals(case_id)
        issues = [
            issue
            for issue in self.store.list_issues(case_id=case_id, status=None)
            if issue.get("status") in {"open", "acknowledged"}
        ]
        lines = [
            f"# 交付说明 · {read.get('canvas_dir') or case_id}",
            "",
            f"- 环境：{read.get('env_key')}（{read.get('env_name') or ''}）",
            f"- 系统：{read.get('system')}",
            f"- 指标数：{read.get('indicator_count')}",
            f"- 当前状态：{read.get('state')}",
            f"- 生成时间：{datetime.now().isoformat(timespec='seconds')}",
            "",
            "## 交付物",
            "",
        ]
        if artifacts:
            for artifact in artifacts:
                lines.append(f"- `{Path(artifact['path']).name}`（{artifact['kind']}，sha256={str(artifact.get('sha256') or '')[:16]}…）")
        else:
            lines.append("- 暂无交付物")
        lines.extend(["", "## 审批", ""])
        if approvals:
            for approval in approvals:
                lines.append(
                    f"- {approval.get('decision')} · {approval.get('reviewer')} · "
                    f"target={approval.get('target') or '-'} · 签名{'有效' if approval.get('signature') else '缺失'}"
                )
        else:
            lines.append("- 无")
        lines.extend(["", "## 未关闭问题", ""])
        if issues:
            for issue in issues[:50]:
                lines.append(f"- [{issue.get('severity')}] {issue.get('cause_code')} · {issue.get('indicator_code')} · {issue.get('detail')}")
        else:
            lines.append("- 无")
        lines.extend(
            [
                "",
                "## 说明",
                "",
                "- 本文档由规则模板生成，未调用外部模型；请交付前人工复核。",
                "- 交付物哈希以 manifest/package_manifest 为准。",
                "",
            ]
        )
        filename = f"交付说明-{read.get('canvas_dir') or case_id}.md"
        return {"case_id": case_id, "filename": filename, "markdown": "\n".join(lines)}
