from __future__ import annotations

import json
import re
from dataclasses import dataclass, replace
from pathlib import Path
from typing import Any

from .datasource_config import COMBINED_HDW_ODS_KEY, DATAFACTORY_KEY, DataSourceConfig, load_config, save_config, validate_config
from .project_paths import resolve_project_path
from .script_generator import (
    ScriptSourceConfig,
    load_script_source_config,
    normalize_script_source_paths,
    relativize_script_source_paths,
    save_script_source_config,
    validate_script_source_config,
)


DEFAULT_PROFILE_KEY = "default"
DEFAULT_PROFILE_NAME = "默认环境"


def resolve_environment_paths(
    environment_path: str | Path,
    datasource_path: str | Path,
    script_source_path: str | Path,
    project_root: str | Path | None = None,
) -> tuple[Path, Path, Path]:
    return (
        resolve_project_path(environment_path, project_root),
        resolve_project_path(datasource_path, project_root),
        resolve_project_path(script_source_path, project_root),
    )


@dataclass(frozen=True)
class EnvironmentProfile:
    key: str
    name: str
    datasource_data: dict[str, Any]
    script_source_data: dict[str, Any]

    @property
    def datasource(self) -> DataSourceConfig:
        return validate_config(self.datasource_data)

    @property
    def script_source(self) -> ScriptSourceConfig:
        return validate_script_source_config(self.script_source_data)

    def to_dict(self, include_secret: bool = True) -> dict[str, Any]:
        datasource = self.datasource_data
        script_source = self.script_source_data
        if not include_secret:
            try:
                datasource = validate_config(datasource).to_dict(include_password=False)
            except Exception:
                datasource = mask_datasource_data(datasource)
            try:
                script_source = validate_script_source_config(script_source).to_dict(include_secret=False, include_internal=True)
            except Exception:
                script_source = mask_script_source_data(script_source)
        return {
            "key": self.key,
            "name": self.name,
            "datasource": datasource,
            "script_source": script_source,
        }


@dataclass(frozen=True)
class EnvironmentConfig:
    active_profile: str
    profiles: dict[str, EnvironmentProfile]

    def active(self) -> EnvironmentProfile:
        profile = self.profiles.get(self.active_profile)
        if profile is None:
            raise ValueError(f"当前环境不存在: {self.active_profile}")
        return profile

    def to_dict(self, include_secret: bool = True) -> dict[str, Any]:
        return {
            "active_profile": self.active_profile,
            "profiles": {
                key: profile.to_dict(include_secret=include_secret)
                for key, profile in self.profiles.items()
            },
        }


def default_datasource_data() -> dict[str, Any]:
    return {
        "timeout": 60,
        "data_sources": {
            "odr": {
                "name": "ODR",
                "db_type": "postgresql",
                "host": "",
                "port": 5432,
                "database": "",
                "username": "",
                "password": "",
                "schema": "",
                "connect_timeout": 10,
                "enabled": False,
            },
            COMBINED_HDW_ODS_KEY: {
                "name": "HDW/ODS",
                "db_type": "postgresql",
                "host": "",
                "port": 5432,
                "database": "",
                "username": "",
                "password": "",
                "schema": "",
                "connect_timeout": 10,
                "enabled": False,
            },
            DATAFACTORY_KEY: {
                "name": "DF 数据库",
                "db_type": "postgresql",
                "host": "",
                "port": 5432,
                "database": "",
                "username": "",
                "password": "",
                "schema": "",
                "connect_timeout": 10,
                "enabled": False,
            },
        },
        "layer_routes": {"ADS": "odr", "DWS": "odr", "HDW": COMBINED_HDW_ODS_KEY, "ODS": COMBINED_HDW_ODS_KEY},
    }


def default_script_source_data() -> dict[str, Any]:
    return relativize_script_source_paths(load_script_source_config(None)).to_dict(include_secret=True, include_internal=True)


def load_environment_config(
    environment_path: str | Path,
    datasource_path: str | Path,
    script_source_path: str | Path,
    project_root: str | Path | None = None,
) -> EnvironmentConfig:
    env_path, datasource_path, script_source_path = resolve_environment_paths(
        environment_path,
        datasource_path,
        script_source_path,
        project_root=project_root,
    )
    if env_path.exists():
        return parse_environment_config(json.loads(env_path.read_text(encoding="utf-8")))

    datasource_data = load_legacy_datasource_data(datasource_path)
    script_source_data = load_legacy_script_source_data(script_source_path)
    config = EnvironmentConfig(
        active_profile=DEFAULT_PROFILE_KEY,
        profiles={
            DEFAULT_PROFILE_KEY: EnvironmentProfile(
                key=DEFAULT_PROFILE_KEY,
                name=DEFAULT_PROFILE_NAME,
                datasource_data=datasource_data,
                script_source_data=script_source_data,
            )
        },
    )
    save_environment_config(env_path, config)
    mirror_active_profile(config, datasource_path, script_source_path)
    return config


def parse_environment_config(data: dict[str, Any]) -> EnvironmentConfig:
    if not isinstance(data, dict):
        raise ValueError("环境配置必须是 JSON 对象")
    active_profile = normalize_profile_key(data.get("active_profile") or DEFAULT_PROFILE_KEY)
    raw_profiles = data.get("profiles") or {}
    if not isinstance(raw_profiles, dict):
        raise ValueError("profiles 必须是对象")
    profiles: dict[str, EnvironmentProfile] = {}
    for raw_key, raw_profile in raw_profiles.items():
        if not isinstance(raw_profile, dict):
            continue
        key = normalize_profile_key(raw_profile.get("key") or raw_key)
        profiles[key] = EnvironmentProfile(
            key=key,
            name=str(raw_profile.get("name") or key),
            datasource_data=dict(raw_profile.get("datasource") or default_datasource_data()),
            script_source_data=dict(raw_profile.get("script_source") or default_script_source_data()),
        )
    if not profiles:
        profiles[DEFAULT_PROFILE_KEY] = EnvironmentProfile(
            key=DEFAULT_PROFILE_KEY,
            name=DEFAULT_PROFILE_NAME,
            datasource_data=default_datasource_data(),
            script_source_data=default_script_source_data(),
        )
    if active_profile not in profiles:
        active_profile = next(iter(profiles))
    return EnvironmentConfig(active_profile=active_profile, profiles=profiles)


def save_environment_config(environment_path: str | Path, config: EnvironmentConfig, project_root: str | Path | None = None) -> EnvironmentConfig:
    env_path = resolve_project_path(environment_path, project_root)
    config = relativize_environment_script_source_paths(config, env_path, project_root=project_root)
    env_path.parent.mkdir(parents=True, exist_ok=True)
    env_path.write_text(json.dumps(config.to_dict(include_secret=True), ensure_ascii=False, indent=2), encoding="utf-8")
    return config


def save_active_datasource_config(
    environment_path: str | Path,
    datasource_path: str | Path,
    script_source_path: str | Path,
    datasource_data: dict[str, Any] | DataSourceConfig,
    project_root: str | Path | None = None,
) -> DataSourceConfig:
    environment_path, datasource_path, script_source_path = resolve_environment_paths(
        environment_path,
        datasource_path,
        script_source_path,
        project_root=project_root,
    )
    config = load_environment_config(environment_path, datasource_path, script_source_path)
    normalized = datasource_data if isinstance(datasource_data, DataSourceConfig) else validate_config(datasource_data)
    updated = replace_profile(
        config,
        config.active_profile,
        datasource_data=normalized.to_dict(include_password=True),
    )
    save_environment_config(environment_path, updated)
    mirror_active_profile(updated, datasource_path, script_source_path)
    return normalized


def save_active_script_source_config(
    environment_path: str | Path,
    datasource_path: str | Path,
    script_source_path: str | Path,
    script_source_data: dict[str, Any] | ScriptSourceConfig,
    project_root: str | Path | None = None,
) -> ScriptSourceConfig:
    environment_path, datasource_path, script_source_path = resolve_environment_paths(
        environment_path,
        datasource_path,
        script_source_path,
        project_root=project_root,
    )
    config = load_environment_config(environment_path, datasource_path, script_source_path)
    normalized = script_source_data if isinstance(script_source_data, ScriptSourceConfig) else validate_script_source_config(script_source_data)
    normalized = normalize_script_source_paths(normalized, script_source_path, project_root=project_root)
    portable = relativize_script_source_paths(normalized, script_source_path, project_root=project_root)
    updated = replace_profile(
        config,
        config.active_profile,
        script_source_data=portable.to_dict(include_secret=True, include_internal=True),
    )
    save_environment_config(environment_path, updated)
    mirror_active_profile(updated, datasource_path, script_source_path)
    return normalized


def copy_environment_profile(
    environment_path: str | Path,
    datasource_path: str | Path,
    script_source_path: str | Path,
    key: str,
    name: str,
    copy_from: str | None = None,
    blank: bool = False,
    project_root: str | Path | None = None,
) -> EnvironmentProfile:
    environment_path, datasource_path, script_source_path = resolve_environment_paths(
        environment_path,
        datasource_path,
        script_source_path,
        project_root=project_root,
    )
    config = load_environment_config(environment_path, datasource_path, script_source_path)
    target_key = normalize_profile_key(key)
    if target_key in config.profiles:
        raise ValueError(f"环境已存在: {target_key}")
    if blank:
        datasource_data = default_datasource_data()
        script_source_data = default_script_source_data()
    else:
        source_key = normalize_profile_key(copy_from or config.active_profile)
        source = config.profiles.get(source_key)
        if source is None:
            raise ValueError(f"复制来源环境不存在: {source_key}")
        datasource_data = source.datasource_data
        script_source_data = source.script_source_data
    profile = EnvironmentProfile(
        key=target_key,
        name=str(name or target_key),
        datasource_data=deepcopy_json(datasource_data),
        script_source_data=deepcopy_json(script_source_data),
    )
    profiles = dict(config.profiles)
    profiles[target_key] = profile
    updated = EnvironmentConfig(active_profile=config.active_profile, profiles=profiles)
    save_environment_config(environment_path, updated)
    return profile


def delete_environment_profile(
    environment_path: str | Path,
    datasource_path: str | Path,
    script_source_path: str | Path,
    key: str,
    project_root: str | Path | None = None,
) -> EnvironmentConfig:
    environment_path, datasource_path, script_source_path = resolve_environment_paths(
        environment_path,
        datasource_path,
        script_source_path,
        project_root=project_root,
    )
    config = load_environment_config(environment_path, datasource_path, script_source_path)
    profile_key = normalize_profile_key(key)
    if profile_key not in config.profiles:
        raise ValueError(f"环境不存在: {profile_key}")
    if len(config.profiles) <= 1:
        raise ValueError("至少保留一个环境")
    profiles = dict(config.profiles)
    profiles.pop(profile_key)
    active_profile = config.active_profile
    if active_profile == profile_key:
        active_profile = next(iter(profiles))
    updated = EnvironmentConfig(active_profile=active_profile, profiles=profiles)
    save_environment_config(environment_path, updated)
    mirror_active_profile(updated, datasource_path, script_source_path)
    return updated


def rename_environment_profile(
    environment_path: str | Path,
    datasource_path: str | Path,
    script_source_path: str | Path,
    key: str,
    name: str,
    project_root: str | Path | None = None,
) -> EnvironmentConfig:
    environment_path, datasource_path, script_source_path = resolve_environment_paths(
        environment_path,
        datasource_path,
        script_source_path,
        project_root=project_root,
    )
    config = load_environment_config(environment_path, datasource_path, script_source_path)
    profile_key = normalize_profile_key(key)
    profile = config.profiles.get(profile_key)
    if profile is None:
        raise ValueError(f"环境不存在: {profile_key}")
    display_name = str(name or "").strip()
    if not display_name:
        raise ValueError("环境名称不能为空")
    profiles = dict(config.profiles)
    profiles[profile_key] = replace(profile, name=display_name)
    updated = EnvironmentConfig(active_profile=config.active_profile, profiles=profiles)
    save_environment_config(environment_path, updated)
    if updated.active_profile == profile_key:
        mirror_active_profile(updated, datasource_path, script_source_path)
    return updated


def set_active_profile(
    environment_path: str | Path,
    datasource_path: str | Path,
    script_source_path: str | Path,
    key: str,
    project_root: str | Path | None = None,
) -> EnvironmentConfig:
    environment_path, datasource_path, script_source_path = resolve_environment_paths(
        environment_path,
        datasource_path,
        script_source_path,
        project_root=project_root,
    )
    config = load_environment_config(environment_path, datasource_path, script_source_path)
    profile_key = normalize_profile_key(key)
    if profile_key not in config.profiles:
        raise ValueError(f"环境不存在: {profile_key}")
    updated = EnvironmentConfig(active_profile=profile_key, profiles=dict(config.profiles))
    save_environment_config(environment_path, updated)
    mirror_active_profile(updated, datasource_path, script_source_path)
    return updated


def replace_profile(
    config: EnvironmentConfig,
    key: str,
    datasource_data: dict[str, Any] | None = None,
    script_source_data: dict[str, Any] | None = None,
    name: str | None = None,
) -> EnvironmentConfig:
    profile_key = normalize_profile_key(key)
    profile = config.profiles.get(profile_key)
    if profile is None:
        raise ValueError(f"环境不存在: {profile_key}")
    profiles = dict(config.profiles)
    profiles[profile_key] = EnvironmentProfile(
        key=profile.key,
        name=name if name is not None else profile.name,
        datasource_data=deepcopy_json(datasource_data if datasource_data is not None else profile.datasource_data),
        script_source_data=deepcopy_json(script_source_data if script_source_data is not None else profile.script_source_data),
    )
    return EnvironmentConfig(active_profile=config.active_profile, profiles=profiles)


def mirror_active_profile(config: EnvironmentConfig, datasource_path: Path, script_source_path: Path) -> None:
    profile = config.active()
    try:
        # record_table_version 随 profile.datasource 一起镜像到数据源配置
        # （下钻生成读的是 datasource.json / 环境快照，不是 environments.json）。
        save_config(profile.datasource, datasource_path)
    except Exception:
        datasource_path.parent.mkdir(parents=True, exist_ok=True)
        datasource_path.write_text(json.dumps(profile.datasource_data, ensure_ascii=False, indent=2), encoding="utf-8")
    save_script_source_config(profile.script_source, script_source_path)


def relativize_environment_script_source_paths(
    config: EnvironmentConfig,
    environment_path: Path,
    project_root: str | Path | None = None,
) -> EnvironmentConfig:
    profiles: dict[str, EnvironmentProfile] = {}
    for key, profile in config.profiles.items():
        try:
            script_source = validate_script_source_config(profile.script_source_data)
            script_source_data = relativize_script_source_paths(
                script_source,
                environment_path,
                project_root=project_root,
            ).to_dict(include_secret=True, include_internal=True)
        except Exception:
            script_source_data = profile.script_source_data
        profiles[key] = EnvironmentProfile(
            key=profile.key,
            name=profile.name,
            datasource_data=deepcopy_json(profile.datasource_data),
            script_source_data=deepcopy_json(script_source_data),
        )
    return EnvironmentConfig(active_profile=config.active_profile, profiles=profiles)


def load_legacy_datasource_data(path: Path) -> dict[str, Any]:
    if not path.exists():
        return default_datasource_data()
    raw = json.loads(path.read_text(encoding="utf-8"))
    try:
        return validate_config(raw).to_dict(include_password=True)
    except ValueError:
        # Service startup and runtime migration must not require a complete
        # datasource form. Preserve provided values and fill disabled defaults;
        # actual connection endpoints still validate before use.
        merged = default_datasource_data()
        if isinstance(raw, dict):
            merged.update({key: value for key, value in raw.items() if key != "data_sources"})
            raw_sources = raw.get("data_sources")
            if isinstance(raw_sources, dict):
                merged["data_sources"].update(raw_sources)
        return merged


def load_legacy_script_source_data(path: Path) -> dict[str, Any]:
    if not path.exists():
        return default_script_source_data()
    return relativize_script_source_paths(load_script_source_config(path), path).to_dict(include_secret=True, include_internal=True)


def normalize_profile_key(value: Any) -> str:
    text = str(value or "").strip().lower()
    text = re.sub(r"[^a-z0-9_-]+", "-", text).strip("-_")
    if not text:
        raise ValueError("环境 key 不能为空")
    return text


def deepcopy_json(value: Any) -> Any:
    return json.loads(json.dumps(value, ensure_ascii=False))


def mask_datasource_data(data: dict[str, Any]) -> dict[str, Any]:
    masked = deepcopy_json(data)
    for source in (masked.get("data_sources") or {}).values():
        if isinstance(source, dict) and source.get("password"):
            source["password"] = "***"
    return masked


def mask_script_source_data(data: dict[str, Any]) -> dict[str, Any]:
    masked = deepcopy_json(data)
    for field in ("bi_password", "quality_password", "performance_password", "df_password"):
        if masked.get(field):
            masked[field] = "***"
    return masked
