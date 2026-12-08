"""P0 Readiness G0–G2：环境、解析、资产覆盖。

原则：
- 只读文件，不连接数据库（连接检查留给显式的“测试连接”动作）。
- 每个 gate 返回 pass / fail / unknown / waived + 可直接展示的 blocker。
- 结果写入 Case Store 的 readiness_checks，便于 UI 和验收脚本读取。
"""

from __future__ import annotations

import argparse
import csv
import json
import re
import threading
import sys
from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path
from typing import Any

from app.application.hospital_profile import HospitalProfile
from app.infra.case_store import CaseStore

DETAIL_SUFFIX = "_指标四层脚本明细.csv"
LAYERS = ("ADS", "DWS", "HDW", "ODS")
TABLE_RE = re.compile(r"\b(?:FROM|JOIN)\s+([A-Za-z_][A-Za-z0-9_]*\.)?([A-Za-z_][A-Za-z0-9_]*)\b", re.IGNORECASE)
SOURCE_TABLE_RE = re.compile(r"\b(?:DWS|ADS|DIM|HDW|ODS|WN)_[A-Za-z0-9_]+\b", re.IGNORECASE)
_SOURCE_CACHE: dict[tuple[str, tuple], set[str]] = {}
_SOURCE_CACHE_LOCK = threading.Lock()
_SOURCE_CACHE_MAX = 16


def now_iso() -> str:
    return datetime.now().isoformat(timespec="seconds")


@dataclass
class GateResult:
    gate: str
    status: str  # pass / fail / unknown / waived
    blockers: list[dict[str, Any]] = field(default_factory=list)
    checks: list[dict[str, Any]] = field(default_factory=list)
    checked_at: str = field(default_factory=now_iso)

    def to_dict(self) -> dict[str, Any]:
        return {
            "gate": self.gate,
            "status": self.status,
            "blockers": self.blockers,
            "checks": self.checks,
            "checked_at": self.checked_at,
        }


def blocker(code: str, message: str, action: str, evidence: str | None = None) -> dict[str, Any]:
    return {"code": code, "message": message, "action": action, "evidence": evidence}


def _source_signature(root: Path) -> tuple:
    if not root.is_dir():
        return ()
    entries = []
    for path in root.rglob("*"):
        if not path.is_file():
            continue
        try:
            stat = path.stat()
        except OSError:
            continue
        entries.append((str(path), stat.st_mtime_ns, stat.st_size))
    return tuple(sorted(entries))


class ReadinessService:
    def __init__(
        self,
        store: CaseStore,
        runtime_root: str | Path,
        *,
        config_path: str | Path | None = None,
        profile: HospitalProfile | None = None,
    ):
        self.store = store
        self.runtime_root = Path(runtime_root)
        self.config_path = Path(config_path) if config_path else self.runtime_root.parent / "config" / "environments.json"
        self.profile = profile or HospitalProfile.load_near(self.config_path)
        self._source_index_cache: dict[str, set[str]] = {}

    # ---- 公共入口 ----

    def evaluate(self, case_id: str) -> dict[str, Any]:
        case = self.store.get_case(case_id)
        if not case:
            raise KeyError(case_id)
        env_path = self.runtime_root / "env" / case["env_key"]
        targets = self.store.case_targets(case_id)
        issues = self.store.list_issues(case_id=case_id)

        gates = [
            self._g0_env(case, env_path),
            self._g1_parse(case, env_path, targets, issues),
            self._g2_assets(case, env_path),
        ]
        state, ready = self._overall_state(gates)
        next_action = next((gate.blockers[0]["action"] for gate in gates if gate.status == "fail"), "可以生成")
        self.store.replace_readiness(case_id, [self._check_row(case_id, gate) for gate in gates])
        return {
            "case_id": case_id,
            "env_key": case["env_key"],
            "system": case["system"],
            "canvas_dir": case["canvas_dir"],
            "state": state,
            "ready_for_generation": ready,
            "next_action": next_action,
            "gates": [gate.to_dict() for gate in gates],
        }

    def evaluate_env(self, env_key: str) -> dict[str, Any]:
        cases = self.store.list_cases(env_key=env_key, limit=1000)
        results = [self.evaluate(case["case_id"]) for case in cases]
        by_gate: dict[str, dict[str, int]] = {}
        for result in results:
            for gate in result["gates"]:
                counter = by_gate.setdefault(gate["gate"], {})
                counter[gate["status"]] = counter.get(gate["status"], 0) + 1
        return {
            "env_key": env_key,
            "cases": len(results),
            "ready_for_generation": sum(1 for item in results if item["ready_for_generation"]),
            "by_gate": by_gate,
            "blocked": [item for item in results if not item["ready_for_generation"]][:200],
        }

    # ---- G0 环境 ----

    def _g0_env(self, case: dict[str, Any], env_path: Path) -> GateResult:
        gate = GateResult("G0", "unknown")
        env_meta = env_path / "_environment.json"
        gate.checks.append({"name": "environment_dir", "ok": env_path.is_dir(), "detail": str(env_path)})
        if not env_path.is_dir():
            gate.status = "fail"
            gate.blockers.append(blocker("ENV_NOT_FOUND", "环境运行目录不存在", "检查环境是否已初始化", str(env_path)))
            return gate
        if not env_meta.is_file():
            gate.blockers.append(blocker("ENV_META_MISSING", "缺少环境元数据", "初始化环境运行空间", str(env_meta)))
            return gate

        if not self.config_path.is_file():
            gate.blockers.append(
                blocker(
                    "ENV_PROFILE_MISSING",
                    "未找到 environments.json，无法确认连接配置",
                    "从 config/environments.example.json 创建并填写环境配置",
                    str(self.config_path),
                )
            )
            return gate
        try:
            config = json.loads(self.config_path.read_text(encoding="utf-8"))
        except (OSError, ValueError) as exc:
            gate.status = "fail"
            gate.blockers.append(blocker("ENV_CONFIG_INVALID", f"环境配置无法解析: {exc}", "修正 environments.json", str(self.config_path)))
            return gate

        profiles = config.get("profiles") or {}
        profile = profiles.get(case["env_key"])
        gate.checks.append({"name": "environment_profile", "ok": bool(profile), "detail": case["env_key"]})
        if not profile:
            gate.status = "fail"
            gate.blockers.append(
                blocker("ENV_PROFILE_MISSING", f"环境配置中没有 {case['env_key']} 的 profile", "在环境管理中新增/修复该环境", str(self.config_path))
            )
            return gate

        datasources = (profile.get("datasource") or {}).get("data_sources") or {}
        enabled = [name for name, entry in datasources.items() if isinstance(entry, dict) and entry.get("enabled")]
        gate.checks.append({"name": "enabled_sources", "ok": bool(enabled), "detail": ",".join(enabled) or "none"})
        if not enabled:
            gate.blockers.append(blocker("ENV_CONFIG_INCOMPLETE", "环境没有启用的数据源", "在数据源维护中启用并填写 ODR/HDW", str(self.config_path)))
            return gate
        incomplete = [
            name
            for name in enabled
            if not str(datasources[name].get("host") or "").strip() or not str(datasources[name].get("database") or "").strip()
        ]
        if incomplete:
            gate.status = "fail"
            gate.blockers.append(
                blocker("ENV_CONFIG_INCOMPLETE", "数据源缺少 host/database: " + ", ".join(incomplete), "补齐数据源配置并测试连接", str(self.config_path))
            )
            return gate

        script_source = profile.get("script_source") or {}
        gate.checks.append({"name": "script_source", "ok": bool(script_source), "detail": "configured" if script_source else "missing"})
        gate.status = "pass"
        return gate

    # ---- G1 解析 ----

    def _g1_parse(self, case: dict[str, Any], env_path: Path, targets: list[dict[str, Any]], issues: list[dict[str, Any]]) -> GateResult:
        gate = GateResult("G1", "pass")
        detail = self._detail_path(env_path, case)
        gate.checks.append({"name": "detail_csv", "ok": bool(detail), "detail": detail.as_posix() if detail else "missing"})
        if not detail:
            gate.status = "fail"
            gate.blockers.append(blocker("EMPTY_CANVAS", "没有指标明细 CSV", "重新解析画布", None))
            return gate

        indicators = {target["indicator_code"] for target in targets}
        gate.checks.append({"name": "indicator_count", "ok": bool(indicators), "detail": str(len(indicators))})
        if not indicators:
            gate.status = "fail"
            gate.blockers.append(blocker("EMPTY_CANVAS", "明细 CSV 没有原子指标", "重新解析画布或检查画布配置", detail.as_posix()))
            return gate

        definition_issues = [issue for issue in issues if issue["cause_code"] == "DEFINITION_FAIL"]
        gate.checks.append({"name": "definition_failures", "ok": not definition_issues, "detail": str(len(definition_issues))})
        if definition_issues:
            gate.status = "fail"
            gate.blockers.append(
                blocker(
                    "DEFINITION_FAIL",
                    f"{len(definition_issues)} 个指标定义获取失败",
                    "检查指标定义接口/Token，重新解析",
                    definition_issues[0]["indicator_code"],
                )
            )
        return gate

    # ---- G2 资产覆盖 ----

    def _g2_assets(self, case: dict[str, Any], env_path: Path) -> GateResult:
        gate = GateResult("G2", "unknown")
        tables = self._referenced_tables(env_path, case)
        gate.checks.append({"name": "referenced_tables", "ok": bool(tables), "detail": str(len(tables))})
        if not tables:
            gate.blockers.append(blocker("SOURCE_SQL_NOT_DERIVED", "无法从明细/SQL 推导被引用表", "补充事实表或重新解析", None))
            return gate

        source_root = env_path / "source_sql"
        if not source_root.is_dir():
            gate.status = "fail"
            gate.blockers.append(blocker("SOURCE_SQL_NOT_INDEXED", "source_sql 目录不存在", "刷新 ODR/DF 作业并补取 source_sql", str(source_root)))
            return gate
        index = self._source_index(env_path)
        if not index:
            gate.status = "fail"
            gate.blockers.append(blocker("SOURCE_SQL_NOT_INDEXED", "source_sql 目录为空", "刷新 ODR/DF 作业并补取 source_sql", str(source_root)))
            return gate

        missing = sorted(
            table
            for table in tables
            if not self._has_source(table, index) and not self.profile.is_source_optional(table)
        )
        optional = [table for table in tables if self.profile.is_source_optional(table)]
        gate.checks.append({"name": "coverage", "ok": not missing, "detail": f"{len(tables) - len(missing)}/{len(tables)}"})
        gate.checks.append({"name": "profile_optional_tables", "ok": True, "detail": ",".join(optional)})
        if missing:
            gate.status = "fail"
            gate.blockers.append(
                blocker(
                    "SOURCE_SQL_MISSING",
                    f"{len(missing)} 个表缺少 source_sql: " + ", ".join(missing[:20]) + (" ..." if len(missing) > 20 else ""),
                    "按缺表清单补取 source_sql（ODR/DF）后重试",
                    ",".join(missing[:20]),
                )
            )
            return gate
        gate.status = "pass"
        return gate

    def _detail_path(self, env_path: Path, case: dict[str, Any]) -> Path | None:
        canvas = env_path / "input" / self._system_dir(case["system"]) / case["canvas_dir"]
        candidates = sorted(canvas.glob(f"*{DETAIL_SUFFIX}"))
        return candidates[0] if candidates else None

    @staticmethod
    def _system_dir(system: str) -> str:
        return {"operation": "运营决策", "quality": "质量指标", "performance": "绩效考核"}.get(system, system)

    def _referenced_tables(self, env_path: Path, case: dict[str, Any]) -> set[str]:
        detail = self._detail_path(env_path, case)
        if not detail:
            return set()
        tables: set[str] = set()
        try:
            with detail.open("r", encoding="utf-8-sig", newline="") as handle:
                for row in csv.DictReader(handle):
                    table = str(row.get("事实表") or "").strip()
                    if table:
                        tables.add(self._normalize_table(table))
                    for layer in LAYERS:
                        sql = str(row.get(f"{layer}脚本信息") or "")
                        for match in TABLE_RE.finditer(sql):
                            candidate = match.group(2)
                            upper = candidate.upper()
                            if upper.startswith(("DWS_", "ADS_", "DIM_", "HDW_", "ODS_", "WN_")):
                                tables.add(upper)
        except (OSError, csv.Error):
            return set()
        return {table for table in tables if table}

    @staticmethod
    def _normalize_table(value: str) -> str:
        table = value.strip().strip('"`[]')
        if "." in table:
            table = table.split(".")[-1]
        return table.upper()

    def _source_index(self, env_path: Path) -> set[str]:
        root = env_path / "source_sql"
        local_key = str(root)
        if local_key in self._source_index_cache:
            return self._source_index_cache[local_key]
        signature = _source_signature(root)
        cache_key = (str(root), signature)
        with _SOURCE_CACHE_LOCK:
            cached = _SOURCE_CACHE.get(cache_key)
            if cached is not None:
                return cached
        index: set[str] = set()
        for path in root.rglob("*"):
            if not path.is_file():
                continue
            name = path.stem.upper()
            index.add(name)
            index.update(SOURCE_TABLE_RE.findall(name))
            try:
                if path.stat().st_size > 2 * 1024 * 1024:
                    continue
                text = path.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            index.update(SOURCE_TABLE_RE.findall(text.upper()))
        with _SOURCE_CACHE_LOCK:
            if len(_SOURCE_CACHE) >= _SOURCE_CACHE_MAX:
                _SOURCE_CACHE.pop(next(iter(_SOURCE_CACHE)))
            _SOURCE_CACHE[cache_key] = index
        self._source_index_cache[local_key] = index
        return index

    @staticmethod
    def _has_source(table: str, index: set[str]) -> bool:
        upper = table.upper()
        if upper in index:
            return True
        return any(upper in item for item in index)

    # ---- 汇总 ----

    @staticmethod
    def _overall_state(gates: list[GateResult]) -> tuple[str, bool]:
        if any(gate.status == "fail" for gate in gates):
            return "Blocked", False
        if all(gate.status == "pass" for gate in gates):
            return "AssetsReady", True
        return "Parsed", False

    @staticmethod
    def _check_row(case_id: str, gate: GateResult) -> dict[str, Any]:
        import hashlib

        digest = hashlib.sha1(f"{case_id}|{gate.gate}".encode("utf-8")).hexdigest()[:20]
        return {
            "check_id": f"chk-{digest}",
            "case_id": case_id,
            "gate": gate.gate,
            "status": gate.status,
            "blockers_json": json.dumps(gate.blockers, ensure_ascii=False),
            "checked_at": gate.checked_at,
        }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="计算 Case 的 Readiness G0–G2")
    parser.add_argument("--runtime-root", default="runtime_data")
    parser.add_argument("--db", default=None)
    parser.add_argument("--config", default=None)
    parser.add_argument("--case", default="", help="单个 case_id")
    parser.add_argument("--env", default="", help="整个环境")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args(argv)

    runtime_root = Path(args.runtime_root)
    db_path = Path(args.db) if args.db else runtime_root / "_control" / "case_store.sqlite3"
    store = CaseStore(db_path)
    if not db_path.is_file():
        print(f"索引不存在: {db_path}，请先运行 make index", file=sys.stderr)
        return 2
    service = ReadinessService(store, runtime_root, config_path=args.config)
    if args.case:
        result = service.evaluate(args.case)
    elif args.env:
        result = service.evaluate_env(args.env)
    else:
        print("需要 --case 或 --env", file=sys.stderr)
        return 2
    if args.json:
        print(json.dumps(result, ensure_ascii=False, indent=2))
    else:
        if "gates" in result:
            print(f"{result['case_id']} {result['system']}/{result['canvas_dir']}: {result['state']} ready={result['ready_for_generation']}")
            for gate in result["gates"]:
                print(f"  {gate['gate']}: {gate['status']}")
                for item in gate["blockers"]:
                    print(f"    - [{item['code']}] {item['message']} → {item['action']}")
        else:
            print(f"{result['env_key']}: {result['cases']} cases, ready={result['ready_for_generation']}")
            for gate, counter in result["by_gate"].items():
                print(f"  {gate}: {counter}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
