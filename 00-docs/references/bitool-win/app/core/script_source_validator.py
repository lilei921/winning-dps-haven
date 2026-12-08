from __future__ import annotations

import importlib.util
import sys
from pathlib import Path
from types import ModuleType
from typing import Any, Callable

from .script_generator import ScriptSourceConfig, build_bi_execute_query_endpoint, embedded_script_runtime_source, normalize_system_base_url


LoginFunc = Callable[[str, dict[str, Any], int], str]


def _load_runtime_module(path: Path, module_name: str) -> ModuleType:
    spec = importlib.util.spec_from_file_location(module_name, path)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"无法加载登录校验脚本: {path}")
    module = importlib.util.module_from_spec(spec)
    parent = str(path.parent)
    added = parent not in sys.path
    if added:
        sys.path.insert(0, parent)
    try:
        spec.loader.exec_module(module)
    finally:
        if added:
            try:
                sys.path.remove(parent)
            except ValueError:
                pass
    return module


def _default_bi_login_func() -> LoginFunc:
    module = _load_runtime_module(embedded_script_runtime_source() / "scripts" / "execute_query.py", "bi_canvas_value_tool_execute_query")
    return module.request_login_token


def _default_df_login_func() -> LoginFunc:
    module = _load_runtime_module(
        embedded_script_runtime_source() / "datafactory_old_job" / "scripts" / "get_job_sql.py",
        "bi_canvas_value_tool_datafactory_get_job_sql",
    )
    return module.request_login_token


def _success(name: str, target: str) -> dict[str, str]:
    return {"name": name, "status": "ready", "message": "登录通过", "error": "", "target": target}


def _failure(name: str, error: str, target: str = "") -> dict[str, str]:
    return {"name": name, "status": "failed", "message": "登录失败", "error": error, "target": target}


def _disabled(name: str) -> dict[str, str]:
    return {"name": name, "status": "disabled", "message": "未配置", "error": "", "target": ""}


def _missing_message(name: str, fields: list[str]) -> str:
    return f"{name}{'、'.join(fields)}不能为空"


def _check_bi_family_login(
    name: str,
    host: str,
    username: str,
    password: str,
    timeout: int,
    login_func: LoginFunc | None = None,
    optional: bool = False,
) -> dict[str, str]:
    if optional and not any((host, username, password)):
        return _disabled(name)
    missing = []
    if not host:
        missing.append("IP/地址")
    if not username:
        missing.append("账号")
    if not password:
        missing.append("密码")
    endpoint = build_bi_execute_query_endpoint(host)
    if missing:
        return _failure(name, _missing_message(name, missing), endpoint)
    try:
        login = login_func or _default_bi_login_func()
        token = login(
            endpoint,
            {
                "username": username,
                "password": password,
                "loginType": "3",
            },
            timeout=timeout,
        )
        if not token:
            return _failure(name, f"{name}登录未返回 token", endpoint)
        return _success(name, endpoint)
    except Exception as exc:
        return _failure(name, str(exc).strip() or exc.__class__.__name__, endpoint)


def _check_bi_login(config: ScriptSourceConfig, login_func: LoginFunc | None = None) -> dict[str, str]:
    return _check_bi_family_login(
        "运营决策",
        config.bi_host,
        config.bi_username,
        config.bi_password,
        config.timeout,
        login_func=login_func,
    )


def _check_quality_login(config: ScriptSourceConfig, login_func: LoginFunc | None = None) -> dict[str, str]:
    return _check_bi_family_login(
        "质量指标",
        config.quality_host,
        config.quality_username,
        config.quality_password,
        config.timeout,
        login_func=login_func,
        optional=True,
    )


def _check_performance_login(config: ScriptSourceConfig, login_func: LoginFunc | None = None) -> dict[str, str]:
    return _check_bi_family_login(
        "绩效考核",
        config.performance_host,
        config.performance_username,
        config.performance_password,
        config.timeout,
        login_func=login_func,
        optional=True,
    )


def _check_df_login(config: ScriptSourceConfig, login_func: LoginFunc | None = None) -> dict[str, str]:
    name = "数据工厂"
    if not any((config.df_host, config.df_username, config.df_password)):
        return _disabled(name)
    missing = []
    if not config.df_host:
        missing.append("IP/地址")
    if not config.df_username:
        missing.append("账号")
    if not config.df_password:
        missing.append("密码")
    base_url = normalize_system_base_url(config.df_host)
    if missing:
        return _failure(name, _missing_message(name, missing), base_url)
    try:
        login = login_func or _default_df_login_func()
        token = login(
            base_url,
            {
                "username": config.df_username,
                "password": config.df_password,
                "login_page": "/webui-datafactory/login/",
            },
            timeout=config.timeout,
        )
        if not token:
            return _failure(name, "DataFactory 登录未返回 token", base_url)
        return _success(name, base_url)
    except Exception as exc:
        return _failure(name, str(exc).strip() or exc.__class__.__name__, base_url)


def test_script_source_logins(
    config: ScriptSourceConfig,
    bi_login_func: LoginFunc | None = None,
    quality_login_func: LoginFunc | None = None,
    performance_login_func: LoginFunc | None = None,
    df_login_func: LoginFunc | None = None,
) -> dict[str, Any]:
    sources = {
        "bi": _check_bi_login(config, login_func=bi_login_func),
        "quality": _check_quality_login(config, login_func=quality_login_func),
        "performance": _check_performance_login(config, login_func=performance_login_func),
        "df": _check_df_login(config, login_func=df_login_func),
    }
    failed = {key: item for key, item in sources.items() if item["status"] == "failed"}
    return {
        "status": "failed" if failed else "ready",
        "mode": "login",
        "sources": sources,
        "failed": failed,
    }
