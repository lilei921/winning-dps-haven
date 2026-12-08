"""只读文件索引器：把现有 runtime_data 文件扫描成 Case Store 读模型。

P0 约束：
- 只读文件，不修改 `runtime_data/`、CSV、JSON、XLSX。
- 可重复执行；同一环境采用“整环境替换”，保证幂等。
- 不解析 SQL 语义，只建立 Case/Issue/Artifact 索引；门禁计算在 Readiness 服务里做。
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
import sys
from collections import defaultdict
from dataclasses import dataclass, field
from datetime import datetime
from pathlib import Path
from typing import Any, Iterable

from app.infra.case_store import CaseStore

LAYERS = ("ADS", "DWS", "HDW", "ODS")
DETAIL_SUFFIX = "_指标四层脚本明细.csv"
XLSX_SUFFIX = "_交付清单.xlsx"
SUMMARY_SUFFIX = "_四层脚本汇总.md"
RULES_SUFFIX = "_生成规则说明.md"

SYSTEM_LABELS = {
    "operation": "运营决策",
    "quality": "质量指标",
    "performance": "绩效考核",
}
SYSTEM_KEYS = {label: key for key, label in SYSTEM_LABELS.items()}

HARD_CAUSES = {"EMPTY_CANVAS", "DEFINITION_FAIL", "SOURCE_SQL_MISSING", "UPSTREAM_NOT_GENERATED"}
SKIP_MARKERS = ("中间库", "无需生成", "跳过", "不生成", "补录")
TERMINAL_GENERATED = "已生成"


def is_design_skip(text: str) -> bool:
    if "不可追溯" in text:
        return False
    return any(marker in text for marker in SKIP_MARKERS)


def now_iso() -> str:
    return datetime.now().isoformat(timespec="seconds")


def file_sha256(path: Path, *, max_bytes: int = 64 * 1024 * 1024) -> str | None:
    try:
        if path.stat().st_size > max_bytes:
            return None
        digest = hashlib.sha256()
        with path.open("rb") as handle:
            for chunk in iter(lambda: handle.read(1024 * 1024), b""):
                digest.update(chunk)
        return digest.hexdigest()
    except OSError:
        return None


def stable_id(*parts: Any, prefix: str = "") -> str:
    raw = "|".join(str(part) for part in parts)
    digest = hashlib.sha1(raw.encode("utf-8")).hexdigest()[:20]
    return f"{prefix}{digest}" if prefix else digest


def classify_issue(status: str, error: str) -> tuple[str, str] | None:
    """把 CSV 状态/错误文本归一化为 (cause_code, severity)；返回 None 表示按设计跳过。"""
    text = f"{status} {error}"
    lower = text.lower()
    if "定义失败" in text:
        return "DEFINITION_FAIL", "blocker"
    if "source_sql" in lower and ("缺" in text or "未找到" in text or "无法" in text):
        return "SOURCE_SQL_MISSING", "blocker"
    if "源字段不可追溯" in text:
        return "UNTRACEABLE_FIELD", "high"
    if "NOW()" in text or "不可追溯" in text:
        return "TIME_FIELD_NOW", "high"
    if "DIM_" in text:
        return "DIM_REF", "high"
    if "静态校验失败" in text:
        return "SQL_STATIC_INVALID", "high"
    if is_design_skip(text):
        return None
    if "未生成" in status:
        return "UPSTREAM_NOT_GENERATED", "high"
    if "失败" in text or "错误" in text:
        return "GENERATION_FAILED", "high"
    return None


def is_generated_status(status: str) -> bool:
    return status.startswith(TERMINAL_GENERATED)


@dataclass
class CanvasScan:
    env_key: str
    env_name: str
    system: str
    canvas_dir: str
    canvas_path: Path
    report_id: str = ""
    menu_title: str = ""
    rows: list[dict[str, str]] = field(default_factory=list)
    detail_path: Path | None = None
    artifacts: list[dict[str, Any]] = field(default_factory=list)


class CaseFileIndexer:
    def __init__(self, runtime_root: str | Path, db_path: str | Path | None = None):
        self.runtime_root = Path(runtime_root)
        self.db_path = Path(db_path) if db_path else self.runtime_root / "_control" / "case_store.sqlite3"
        self.store = CaseStore(self.db_path)

    # ---- 扫描 ----

    def environments(self) -> list[Path]:
        env_root = self.runtime_root / "env"
        if not env_root.is_dir():
            return []
        return sorted(path for path in env_root.iterdir() if path.is_dir() and not path.name.startswith("_"))

    def scan_environment(self, env_path: Path) -> dict[str, Any]:
        env_key, env_name = self._env_identity(env_path)
        canvases = self._scan_canvases(env_path, env_key, env_name)
        by_canvas = {(item.system, item.canvas_dir): item for item in canvases}

        cases: list[dict[str, Any]] = []
        targets: list[dict[str, Any]] = []
        issues: list[dict[str, Any]] = []
        artifacts: list[dict[str, Any]] = []
        seen_at = now_iso()

        for canvas in canvases:
            case_id = stable_id(env_key, canvas.system, canvas.canvas_dir, prefix="case-")
            target_rows, issue_rows, generated_layers, terminal_layers, total_layers = self._targets_and_issues(
                canvas, case_id, env_key, seen_at
            )
            state, reason = self._derive_state(canvas, issue_rows, terminal_layers, total_layers)
            cases.append(
                {
                    "case_id": case_id,
                    "env_key": env_key,
                    "env_name": env_name,
                    "system": canvas.system,
                    "canvas_dir": canvas.canvas_dir,
                    "report_id": canvas.report_id,
                    "menu_title": canvas.menu_title,
                    "state": state,
                    "state_reason": reason,
                    "indicator_count": len({row.get("原子指标代码", "").strip() for row in canvas.rows if row.get("原子指标代码")}),
                    "generated_layers": generated_layers,
                    "total_layers": total_layers,
                    "indexed_at": seen_at,
                }
            )
            targets.extend(target_rows)
            issues.extend(issue_rows)
            artifacts.extend(self._artifact_rows(canvas, case_id, env_key, seen_at))

        runs = self._scan_runs(env_path, env_key, canvases)
        drilldowns = self._scan_drilldowns(env_path, env_key, by_canvas)
        return {
            "env_key": env_key,
            "env_name": env_name,
            "cases": cases,
            "targets": targets,
            "issues": issues,
            "runs": runs,
            "drilldowns": drilldowns,
            "artifacts": artifacts,
        }

    def _env_identity(self, env_path: Path) -> tuple[str, str]:
        meta_path = env_path / "_environment.json"
        key = env_path.name
        name = env_path.name
        if meta_path.is_file():
            try:
                meta = json.loads(meta_path.read_text(encoding="utf-8"))
                key = str(meta.get("environment_key") or key)
                name = str(meta.get("environment_name") or name)
            except (OSError, ValueError):
                pass
        return key, name

    def _scan_canvases(self, env_path: Path, env_key: str, env_name: str) -> list[CanvasScan]:
        input_root = env_path / "input"
        if not input_root.is_dir():
            return []
        result: list[CanvasScan] = []
        for system_dir in sorted(input_root.iterdir()):
            if not system_dir.is_dir():
                continue
            system = SYSTEM_LABELS.get(system_dir.name, system_dir.name)
            for canvas_path in sorted(system_dir.iterdir()):
                if not canvas_path.is_dir() or canvas_path.name.startswith("."):
                    continue
                detail_files = sorted(canvas_path.glob(f"*{DETAIL_SUFFIX}"))
                rows: list[dict[str, str]] = []
                detail_path = detail_files[0] if detail_files else None
                if detail_path:
                    try:
                        with detail_path.open("r", encoding="utf-8-sig", newline="") as handle:
                            rows = list(csv.DictReader(handle))
                    except (OSError, csv.Error):
                        rows = []
                meta = self._read_json(canvas_path / "_canvas_metadata.json")
                result.append(
                    CanvasScan(
                        env_key=env_key,
                        env_name=env_name,
                        system=system,
                        canvas_dir=canvas_path.name,
                        canvas_path=canvas_path,
                        report_id=str(meta.get("report_id") or ""),
                        menu_title=str(meta.get("menu_title") or canvas_path.name),
                        rows=rows,
                        detail_path=detail_path,
                    )
                )
        return result

    def _targets_and_issues(
        self,
        canvas: CanvasScan,
        case_id: str,
        env_key: str,
        seen_at: str,
    ) -> tuple[list[dict[str, Any]], list[dict[str, Any]], int, int, int]:
        # 同一原子指标可能在多个配置指标下重复出现，按 (code, layer) 去重
        targets_by_key: dict[tuple[str, str], dict[str, Any]] = {}
        for row in canvas.rows:
            code = str(row.get("原子指标代码") or "").strip()
            name = str(row.get("原子指标名称") or "").strip()
            if not code:
                continue
            for layer in LAYERS:
                status = str(row.get(f"{layer}状态") or "").strip()
                error = self._layer_error(str(row.get("错误信息") or "").strip(), layer)
                key = (code, layer)
                current = targets_by_key.get(key)
                if current is None:
                    targets_by_key[key] = {
                        "case_id": case_id,
                        "indicator_code": code,
                        "indicator_name": name,
                        "layer": layer,
                        "status": status,
                        "error": error,
                        "sql_sha256": None,
                    }
                    continue
                # 同一指标/层出现多次时，优先保留“已生成”，并把不同错误合并去重
                if is_generated_status(status) and not is_generated_status(current["status"]):
                    current["status"] = status
                errors = [item for item in (current["error"], error) if item]
                current["error"] = "; ".join(dict.fromkeys(errors))

        generated = 0
        terminal = 0
        total = 0
        issues: list[dict[str, Any]] = []
        for target in targets_by_key.values():
            status = target["status"]
            total += 1
            if is_generated_status(status):
                generated += 1
            if is_generated_status(status) or is_design_skip(status):
                terminal += 1
            if not status or is_generated_status(status) or is_design_skip(status):
                continue
            classified = classify_issue(status, target["error"])
            if classified is None:
                continue
            cause, severity = classified
            issues.append(
                {
                    "issue_id": stable_id(case_id, target["indicator_code"], target["layer"], cause, prefix="issue-"),
                    "case_id": case_id,
                    "env_key": env_key,
                    "indicator_code": target["indicator_code"],
                    "layer": target["layer"],
                    "phase": "generation",
                    "cause_code": cause,
                    "severity": severity,
                    "status": "open",
                    "detail": target["error"] or status,
                    "first_seen": seen_at,
                    "last_seen": seen_at,
                }
            )

        if not canvas.rows:
            issues.append(
                {
                    "issue_id": stable_id(case_id, "EMPTY_CANVAS", prefix="issue-"),
                    "case_id": case_id,
                    "env_key": env_key,
                    "indicator_code": None,
                    "layer": None,
                    "phase": "parse",
                    "cause_code": "EMPTY_CANVAS",
                    "severity": "blocker",
                    "status": "open",
                    "detail": "画布目录存在但没有指标明细 CSV，或 CSV 无数据行",
                    "first_seen": seen_at,
                    "last_seen": seen_at,
                }
            )
        return list(targets_by_key.values()), issues, generated, terminal, total

    @staticmethod
    def _layer_error(error: str, layer: str) -> str:
        """从整行错误中取当前层片段；没有分层前缀时返回原文。"""
        if not error:
            return ""
        parts = re.split(r";\s*(?=[A-Z]{2,4}:\s)", error)
        has_layer_prefix = any(re.match(r"^[A-Z]{2,4}:\s", part.strip()) for part in parts)
        if not has_layer_prefix:
            return error
        matched = [part.strip() for part in parts if part.strip().upper().startswith(f"{layer}:")]
        return matched[0] if matched else ""

    def _derive_state(
        self,
        canvas: CanvasScan,
        issues: list[dict[str, Any]],
        terminal_layers: int,
        total_layers: int,
    ) -> tuple[str, str]:
        if not canvas.rows:
            return "Blocked", "空画布：无指标明细"
        hard = [issue for issue in issues if issue["cause_code"] in HARD_CAUSES]
        if hard:
            return "Blocked", f"{len(hard)} 个硬阻塞问题（{hard[0]['cause_code']} 等）"
        if issues:
            return "NeedsFix", f"{len(issues)} 个待修复问题"
        if total_layers and terminal_layers == total_layers:
            return "Generated", "四层脚本全部生成或按设计跳过"
        return "Parsed", "已解析，但存在未归类状态"

    def _artifact_rows(self, canvas: CanvasScan, case_id: str, env_key: str, seen_at: str) -> list[dict[str, Any]]:
        kinds = [
            (f"*{DETAIL_SUFFIX}", "detail_csv"),
            (f"*{SUMMARY_SUFFIX}", "summary_md"),
            (f"*{RULES_SUFFIX}", "rules_md"),
            (f"*{XLSX_SUFFIX}", "delivery_xlsx"),
            ("manifest.json", "manifest"),
        ]
        rows: list[dict[str, Any]] = []
        for pattern, kind in kinds:
            for path in sorted(canvas.canvas_path.glob(pattern)):
                if not path.is_file():
                    continue
                stat = path.stat()
                rows.append(
                    {
                        "artifact_id": stable_id(case_id, path.as_posix(), prefix="artifact-"),
                        "env_key": env_key,
                        "case_id": case_id,
                        "run_id": None,
                        "path": path.as_posix(),
                        "kind": kind,
                        "sha256": file_sha256(path),
                        "size": stat.st_size,
                        "mtime": datetime.fromtimestamp(stat.st_mtime).isoformat(timespec="seconds"),
                    }
                )
        return rows

    def _scan_runs(self, env_path: Path, env_key: str, canvases: list[CanvasScan]) -> list[dict[str, Any]]:
        output_root = env_path / "output"
        if not output_root.is_dir():
            return []
        by_name = {canvas.canvas_dir: canvas for canvas in canvases}
        rows: list[dict[str, Any]] = []
        for run_dir in sorted(output_root.iterdir()):
            if not run_dir.is_dir() or run_dir.name.startswith("."):
                continue
            progress = self._read_json(run_dir / "progress.json")
            if not progress:
                continue
            label = str(progress.get("label") or "")
            case_id = None
            for canvas_name, canvas in sorted(by_name.items(), key=lambda item: len(item[0]), reverse=True):
                if canvas_name and canvas_name in label:
                    case_id = stable_id(env_key, canvas.system, canvas.canvas_dir, prefix="case-")
                    break
            rows.append(
                {
                    "run_id": str(progress.get("run_id") or run_dir.name),
                    "env_key": env_key,
                    "case_id": case_id,
                    "label": label,
                    "status": str(progress.get("status") or ""),
                    "percent": int(progress.get("percent") or 0),
                    "current_step": str(progress.get("current_step") or ""),
                    "created_at": str(progress.get("created_at") or ""),
                    "updated_at": str(progress.get("updated_at") or ""),
                    "path": run_dir.as_posix(),
                }
            )
        return rows

    def _scan_drilldowns(
        self,
        env_path: Path,
        env_key: str,
        by_canvas: dict[tuple[str, str], CanvasScan],
    ) -> list[dict[str, Any]]:
        root = env_path / "drilldown_sql"
        if not root.is_dir():
            return []
        rows: list[dict[str, Any]] = []
        for system_dir in sorted(root.iterdir()):
            if not system_dir.is_dir():
                continue
            system = SYSTEM_LABELS.get(system_dir.name, system_dir.name)
            for canvas_dir in sorted(system_dir.iterdir()):
                if not canvas_dir.is_dir():
                    continue
                canvas = by_canvas.get((system, canvas_dir.name))
                for entry_path in sorted(canvas_dir.glob("*.json")):
                    if not entry_path.is_file():
                        continue
                    entry = self._read_json(entry_path)
                    if not entry:
                        continue
                    code = str(entry.get("indicator_code") or entry_path.stem)
                    saved_at = str(entry.get("saved_at") or "")
                    case_id = (
                        stable_id(env_key, system, canvas_dir.name, prefix="case-")
                        if canvas
                        else None
                    )
                    rows.append(
                        {
                            "entry_id": stable_id(env_key, entry_path.as_posix(), prefix="drill-"),
                            "env_key": env_key,
                            "case_id": case_id,
                            "system": system,
                            "canvas_dir": canvas_dir.name,
                            "indicator_code": code,
                            "indicator_name": str(entry.get("indicator_name") or ""),
                            "status": "saved" if saved_at else "generated",
                            "sql_sha256": str(entry.get("saved_sql_sha256") or entry.get("sql_sha256") or ""),
                            "saved_at": saved_at,
                            "path": entry_path.as_posix(),
                        }
                    )
        return rows

    @staticmethod
    def _read_json(path: Path) -> dict[str, Any]:
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
            return data if isinstance(data, dict) else {}
        except (OSError, ValueError):
            return {}

    # ---- 写入 ----

    def index_environment(self, env_path: Path) -> dict[str, Any]:
        self.store.initialize()
        payload = self.scan_environment(env_path)
        self.store.replace_environment(
            payload["env_key"],
            payload["cases"],
            payload["targets"],
            payload["issues"],
            payload["runs"],
            payload["drilldowns"],
            payload["artifacts"],
        )
        return {
            "env_key": payload["env_key"],
            "env_name": payload["env_name"],
            "cases": len(payload["cases"]),
            "issues": len(payload["issues"]),
            "runs": len(payload["runs"]),
            "drilldowns": len(payload["drilldowns"]),
            "artifacts": len(payload["artifacts"]),
        }

    def index_all(self, env_keys: Iterable[str] | None = None) -> list[dict[str, Any]]:
        self.store.initialize()
        wanted = set(env_keys or [])
        results: list[dict[str, Any]] = []
        for env_path in self.environments():
            env_key = self._env_identity(env_path)[0]
            if wanted and env_key not in wanted and env_path.name not in wanted:
                continue
            results.append(self.index_environment(env_path))
        return results


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="扫描 runtime_data，建立 Case Store 只读索引")
    parser.add_argument("--runtime-root", default="runtime_data", help="运行数据根目录")
    parser.add_argument("--db", default=None, help="SQLite 路径（默认 <runtime-root>/_control/case_store.sqlite3）")
    parser.add_argument("--env", action="append", default=[], help="只索引指定环境，可重复")
    parser.add_argument("--rebuild", action="store_true", help="重建所有索引（删除整库后重建）")
    parser.add_argument("--json", action="store_true", help="输出 JSON")
    args = parser.parse_args(argv)

    runtime_root = Path(args.runtime_root)
    db_path = Path(args.db) if args.db else runtime_root / "_control" / "case_store.sqlite3"
    if args.rebuild and db_path.exists():
        db_path.unlink()
    indexer = CaseFileIndexer(runtime_root, db_path)
    results = indexer.index_all(args.env)
    summary = indexer.store.summary()
    payload = {"environments": results, "summary": summary, "db": db_path.as_posix()}
    if args.json:
        print(json.dumps(payload, ensure_ascii=False, indent=2))
    else:
        total = sum(item["cases"] for item in results)
        print(f"索引完成：{len(results)} 个环境 / {total} 个画布 / {summary['open_issues']} 个未关闭问题")
        for item in results:
            print(
                f"  {item['env_key']} ({item['env_name']}): "
                f"case={item['cases']} issue={item['issues']} run={item['runs']} "
                f"drilldown={item['drilldowns']} artifact={item['artifacts']}"
            )
        print(f"数据库：{db_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
