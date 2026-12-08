#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Shared loader for the BI delivery assistant unified config."""

import json
from pathlib import Path


BASE_DIR = Path(__file__).resolve().parents[1]
DEFAULT_CONFIG_PATH = BASE_DIR / "config" / "bi_delivery.json"


SECTION_ALIASES = {
    "dv_datasource": "dv",
    "app_indicator_table_list": "app_indicator",
    "canvas_indicator": "canvas",
    "layer_table_check": "table_check",
}


def deep_merge_dicts(base, override):
    merged = dict(base or {})
    for key, value in (override or {}).items():
        if isinstance(value, dict) and isinstance(merged.get(key), dict):
            merged[key] = deep_merge_dicts(merged[key], value)
        else:
            merged[key] = value
    return merged


def config_candidate_paths(path):
    path = Path(path)
    if path.name != DEFAULT_CONFIG_PATH.name:
        return [path]
    return [
        path.with_name(f"{path.stem}.example{path.suffix}"),
        path,
        path.with_name(f"{path.stem}.local{path.suffix}"),
    ]


def read_json_file(path):
    data = json.loads(Path(path).read_text(encoding="utf-8"))
    if not isinstance(data, dict):
        raise ValueError("配置文件必须是 JSON 对象")
    return data


def load_json_chain(path):
    data = {}
    found = False
    for candidate in config_candidate_paths(path):
        if not candidate.exists():
            continue
        data = deep_merge_dicts(data, read_json_file(candidate))
        found = True
    return data if found else None


def legacy_candidate_paths(path):
    path = Path(path)
    return [
        path.with_name(f"{path.stem}.example{path.suffix}"),
        path,
        path.with_name(f"{path.stem}.local{path.suffix}"),
    ]


def load_legacy_json_chain(path):
    data = {}
    found = False
    for candidate in legacy_candidate_paths(path):
        if not candidate.exists():
            continue
        data = deep_merge_dicts(data, read_json_file(candidate))
        found = True
    return data if found else None


def load_unified_section_file(path, section):
    if not Path(path).exists():
        return None
    return section_from_unified(read_json_file(path), section)


def section_from_unified(config, section):
    section = SECTION_ALIASES.get(section, section)
    value = (config or {}).get(section, {})
    if value and not isinstance(value, dict):
        raise ValueError(f"bi_delivery.{section} 必须是 JSON 对象")
    return dict(value or {})


def load_section(config_path=None, section="dv", legacy_path=None):
    unified_path = Path(config_path) if config_path else DEFAULT_CONFIG_PATH
    if unified_path.name != DEFAULT_CONFIG_PATH.name:
        unified = load_json_chain(unified_path)
        if unified is not None:
            return section_from_unified(unified, section)
        if legacy_path is not None:
            return load_json_chain(Path(legacy_path)) or {}
        return {}

    example_path, actual_path, local_path = config_candidate_paths(unified_path)
    data = {}
    found = False
    example = load_unified_section_file(example_path, section)
    if example is not None:
        data = deep_merge_dicts(data, example)
        found = True

    if legacy_path is not None:
        legacy = load_legacy_json_chain(Path(legacy_path))
        if legacy is not None:
            data = deep_merge_dicts(data, legacy)
            found = True

    for candidate in (actual_path, local_path):
        loaded = load_unified_section_file(candidate, section)
        if loaded is not None:
            data = deep_merge_dicts(data, loaded)
            found = True
    return data if found else {}


def load_legacy_or_section(config_path, default_legacy_path, section):
    path = Path(config_path) if config_path else Path(default_legacy_path)
    default_legacy_path = Path(default_legacy_path)
    if path.name == DEFAULT_CONFIG_PATH.name:
        return load_section(
            config_path=path,
            section=section,
            legacy_path=default_legacy_path,
        )
    if path.name != default_legacy_path.name:
        return load_json_chain(path) or {}
    legacy_path = path
    return load_section(
        config_path=legacy_path.with_name(DEFAULT_CONFIG_PATH.name),
        section=section,
        legacy_path=legacy_path,
    )
