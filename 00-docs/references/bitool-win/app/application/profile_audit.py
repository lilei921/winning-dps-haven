"""医院适配配置审计（P2-05）：扫描生成 SQL 是否违反 profile 规则。

只读审计，不阻断生成；输出 findings 供 UI/交付前检查。
"""

from __future__ import annotations

import csv
import re
from datetime import datetime
from pathlib import Path
from typing import Any

from app.application.hospital_profile import HospitalProfile
from app.infra.case_store import CaseStore

SYSTEM_DIRS = {"operation": "运营决策", "quality": "质量指标", "performance": "绩效考核"}
LAYERS = ("ADS", "DWS", "HDW", "ODS")
DETAIL_SUFFIX = "_指标四层脚本明细.csv"
DIM_REF = re.compile(r"\bDIM_[A-Za-z0-9_]+\b", re.IGNORECASE)
NOW_REF = re.compile(r"\bNOW\s*\(\s*\)|CURRENT_DATE", re.IGNORECASE)


class ProfileAuditor:
    def __init__(self, store: CaseStore, runtime_root: str | Path, profile: HospitalProfile | None = None):
        self.store = store
        self.runtime_root = Path(runtime_root)
        self.profile = profile or HospitalProfile()

    def audit(self, case_id: str) -> dict[str, Any]:
        read = self.store.get_case(case_id)
        if not read:
            raise KeyError(case_id)
        detail = (
            self.runtime_root
            / "env"
            / read["env_key"]
            / "input"
            / SYSTEM_DIRS.get(read["system"], read["system"])
            / read["canvas_dir"]
        )
        matches = sorted(detail.glob(f"*{DETAIL_SUFFIX}"))
        if not matches:
            return {
                "case_id": case_id,
                "profile": self.profile.to_dict(),
                "findings": [],
                "counts": {"high": 0, "medium": 0, "info": 0},
                "error": "画布没有明细 CSV",
            }
        findings: list[dict[str, Any]] = []
        with matches[0].open("r", encoding="utf-8-sig", newline="") as handle:
            for row in csv.DictReader(handle):
                code = str(row.get("原子指标代码") or "").strip()
                for layer in LAYERS:
                    sql = str(row.get(f"{layer}脚本信息") or "")
                    if not sql.strip():
                        continue
                    for dim in sorted(set(DIM_REF.findall(sql))):
                        if self.profile.is_dim_forbidden(dim):
                            findings.append(_finding("DIM_REFERENCE", "high", layer, code, f"直接引用维表 {dim}", sql, dim))
                    if NOW_REF.search(sql):
                        findings.append(
                            _finding("NOW_IN_SQL", "high", layer, code, "SQL 使用 NOW()/CURRENT_DATE，生产时点不可追溯", sql)
                        )
                    snapshot = self.profile.time_fields.get("snapshot") or "SNAPSHOT_AT"
                    if layer in {"DWS", "HDW", "ODS"} and snapshot.upper() not in sql.upper():
                        findings.append(
                            _finding("SNAPSHOT_MISSING", "info", layer, code, f"SQL 未出现快照字段 {snapshot}", sql)
                        )
        counts = {"high": 0, "medium": 0, "info": 0}
        for item in findings:
            counts[item["severity"]] = counts.get(item["severity"], 0) + 1
        return {
            "case_id": case_id,
            "generated_at": datetime.now().isoformat(timespec="seconds"),
            "profile": self.profile.to_dict(),
            "findings": findings[:500],
            "counts": counts,
        }


def _finding(code: str, severity: str, layer: str, indicator: str, message: str, sql: str, evidence: str = "") -> dict[str, Any]:
    snippet = ""
    if evidence and evidence in sql:
        index = sql.find(evidence)
        snippet = sql[max(0, index - 40) : index + len(evidence) + 40].replace("\n", " ")
    return {
        "code": code,
        "severity": severity,
        "layer": layer,
        "indicator_code": indicator,
        "message": message,
        "snippet": snippet,
    }
