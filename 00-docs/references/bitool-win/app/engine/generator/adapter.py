"""GeneratorAdapter：把 18.8k 行生成器的调用收口为 DTO。

P2 第一版只做“契约包装”，内部仍调用 `run_layer_sql_generation`；
后续替换/拆分生成器时，上层不需要改参数拼装与返回值解析。
"""

from __future__ import annotations

import hashlib
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Callable

from app.core.script_generator import run_layer_sql_generation


@dataclass(frozen=True)
class GeneratorRequest:
    folder_name: str
    input_root: Path
    output_root: Path
    config_path: Path
    datasource_config_path: Path | None = None
    indicator_code: str | None = None
    indicator_codes: list[str] | None = None
    output_callback: Callable[[str], None] | None = None
    cancel_callback: Callable[[], bool] | None = None
    script_runtime_source: Path | str | None = None
    project_root: Path | str | None = None


@dataclass(frozen=True)
class GeneratorResult:
    folder_name: str
    raw: dict[str, Any] = field(default_factory=dict)

    def to_dict(self) -> dict[str, Any]:
        return dict(self.raw)


class LegacyGeneratorAdapter:
    def __init__(self, runner: Callable[..., dict[str, Any]] = run_layer_sql_generation):
        self.runner = runner

    def generate(self, request: GeneratorRequest) -> dict[str, Any]:
        return self.runner(
            request.folder_name,
            input_root=request.input_root,
            output_root=request.output_root,
            config_path=request.config_path,
            datasource_config_path=request.datasource_config_path,
            indicator_code=request.indicator_code,
            indicator_codes=request.indicator_codes,
            output_callback=request.output_callback,
            cancel_callback=request.cancel_callback,
            script_runtime_source=request.script_runtime_source,
            project_root=request.project_root,
        )

    @staticmethod
    def generator_version() -> dict[str, str]:
        path = Path(__file__).resolve().parents[2] / "script_runtime" / "scripts" / "generate_sql_enhanced.py"
        if not path.is_file():
            return {"name": path.name, "sha256": ""}
        digest = hashlib.sha256()
        with path.open("rb") as handle:
            for chunk in iter(lambda: handle.read(1024 * 1024), b""):
                digest.update(chunk)
        return {"name": path.name, "sha256": digest.hexdigest()}
