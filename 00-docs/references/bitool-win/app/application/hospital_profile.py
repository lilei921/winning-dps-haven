"""医院适配层（P2-05 第一版）：把现场差异外置为可校验配置。

当前覆盖：
- source_sql 可选表/模式（中间库、测试库、临时表）；
- 时间字段命名；
- 中间库/测试库模式（供后续生成器适配层使用）。

生成器内部仍有现场特判；本版先把配置模型、校验和 Readiness 白名单落地。
"""

from __future__ import annotations

import fnmatch
import json
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

PROFILE_FILENAME = "hospital_profile.json"
SCHEMA_VERSION = 1


class HospitalProfileError(ValueError):
    pass


def _as_list(value: Any) -> tuple[str, ...]:
    if value is None:
        return ()
    if isinstance(value, str):
        return (value,)
    return tuple(str(item) for item in value if str(item).strip())


@dataclass(frozen=True)
class HospitalProfile:
    schema_version: int = SCHEMA_VERSION
    hospital_key: str = "default"
    time_fields: dict[str, str] = field(default_factory=lambda: {"snapshot": "SNAPSHOT_AT", "increment": "INCREMENTTIME"})
    intermediate_library_patterns: tuple[str, ...] = ()
    source_sql_optional_tables: tuple[str, ...] = ()
    source_sql_optional_patterns: tuple[str, ...] = ()
    dim_forbidden_patterns: tuple[str, ...] = ("DIM_*",)

    @classmethod
    def from_dict(cls, data: dict[str, Any]) -> "HospitalProfile":
        if not isinstance(data, dict):
            raise HospitalProfileError("医院配置必须是 JSON 对象")
        version = int(data.get("schema_version") or SCHEMA_VERSION)
        if version != SCHEMA_VERSION:
            raise HospitalProfileError(f"不支持的医院配置版本: {version}")
        time_fields = data.get("time_fields") or {}
        source_sql = data.get("source_sql") or {}
        intermediate = data.get("intermediate_library") or {}
        dim = data.get("dim_tables") or {}
        return cls(
            schema_version=version,
            hospital_key=str(data.get("hospital_key") or "default"),
            time_fields={
                "snapshot": str(time_fields.get("snapshot") or "SNAPSHOT_AT"),
                "increment": str(time_fields.get("increment") or "INCREMENTTIME"),
            },
            intermediate_library_patterns=_as_list(intermediate.get("patterns")),
            source_sql_optional_tables=_as_list(source_sql.get("optional_tables")),
            source_sql_optional_patterns=_as_list(source_sql.get("optional_patterns")),
            dim_forbidden_patterns=(
                _as_list(dim.get("forbidden_patterns"))
                if "forbidden_patterns" in dim
                else ("DIM_*",)
            ),
        )

    @classmethod
    def load_near(cls, config_path: str | Path | None) -> "HospitalProfile":
        if not config_path:
            return cls()
        path = Path(config_path).parent / PROFILE_FILENAME
        if not path.is_file():
            return cls()
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
            return cls.from_dict(data)
        except (OSError, ValueError, HospitalProfileError):
            # Readiness 不应因现场配置损坏而整体不可用；API 会显式返回错误
            return cls()

    def is_source_optional(self, table: str) -> bool:
        upper = str(table or "").upper()
        if upper in {item.upper() for item in self.source_sql_optional_tables}:
            return True
        return any(fnmatch.fnmatch(upper, pattern.upper()) for pattern in self.source_sql_optional_patterns)

    def is_dim_forbidden(self, table: str) -> bool:
        upper = str(table or "").upper()
        return any(fnmatch.fnmatch(upper, pattern.upper()) for pattern in self.dim_forbidden_patterns)

    def to_dict(self) -> dict[str, Any]:
        return {
            "schema_version": self.schema_version,
            "hospital_key": self.hospital_key,
            "time_fields": dict(self.time_fields),
            "intermediate_library": {"patterns": list(self.intermediate_library_patterns)},
            "source_sql": {
                "optional_tables": list(self.source_sql_optional_tables),
                "optional_patterns": list(self.source_sql_optional_patterns),
            },
            "dim_tables": {"forbidden_patterns": list(self.dim_forbidden_patterns)},
        }
