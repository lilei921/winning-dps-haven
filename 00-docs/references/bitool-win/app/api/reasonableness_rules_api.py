"""指标合理性校验规则（L1 政策/业务锚点）的只读列表与单条编辑。

规则文件：config/reasonableness_rules.json。只修改 policy_anchors 中指定 code 的
可编辑字段；code/name/level 不可改，写入使用临时文件 + os.replace 原子替换。
"""
from __future__ import annotations

import json
import math
import os
import threading
from datetime import datetime
from pathlib import Path
from typing import Any

ALLOWED_KINDS = {"hard", "target", "benchmark", "direction"}
ALLOWED_DIRECTIONS = {"高优", "低优", "适度", "中性"}
ALLOWED_UNITS = {"%", "ratio", "DDDs/百床日", "minutes", "hours"}
ALLOWED_CONFIDENCE = {"高", "中", "低"}
EDITABLE_FIELDS = (
    "kind",
    "direction",
    "unit",
    "min",
    "max",
    "target",
    "range_text",
    "source",
    "confidence",
    "note",
    "enabled",
)
_RULE_LOCK = threading.Lock()


def _load_document(path: str | Path) -> dict[str, Any]:
    file_path = Path(path)
    try:
        payload = json.loads(file_path.read_text(encoding="utf-8"))
    except FileNotFoundError as exc:
        raise ValueError(f"规则文件不存在：{file_path}") from exc
    except (OSError, json.JSONDecodeError) as exc:
        raise ValueError(f"规则文件读取失败：{exc}") from exc
    if not isinstance(payload, dict):
        raise ValueError("规则文件格式错误：根节点必须是对象")
    anchors = payload.get("policy_anchors")
    if not isinstance(anchors, list):
        raise ValueError("规则文件格式错误：policy_anchors 必须是数组")
    return payload


def _normalize_rule(rule: dict[str, Any]) -> dict[str, Any]:
    normalized = dict(rule)
    normalized["enabled"] = rule.get("enabled", True) is not False
    return normalized


def list_rules(path: str | Path) -> dict[str, Any]:
    """返回规则文件里的全部锚点；enabled 缺省视为启用。"""
    file_path = Path(path)
    document = _load_document(file_path)
    anchors = [
        _normalize_rule(item)
        for item in document.get("policy_anchors") or []
        if isinstance(item, dict) and item.get("code")
    ]
    constants = document.get("constants")
    return {
        "path": str(file_path),
        "count": len(anchors),
        "anchors": anchors,
        "constants": constants if isinstance(constants, dict) else {},
        "generated_at": str(document.get("generated_at") or ""),
        "updated_at": _latest_updated_at(anchors),
    }


def _latest_updated_at(anchors: list[dict[str, Any]]) -> str:
    values = [str(item.get("updated_at") or "") for item in anchors]
    return max((value for value in values if value), default="")


def _as_number(value: Any, label: str) -> float | None:
    if value is None:
        return None
    if isinstance(value, bool):
        raise ValueError(f"{label} 必须是数字")
    if isinstance(value, str) and not value.strip():
        return None
    try:
        number = float(value)
    except (TypeError, ValueError) as exc:
        raise ValueError(f"{label} 必须是数字") from exc
    if not math.isfinite(number):
        raise ValueError(f"{label} 必须是有限数字")
    return number


def _as_text(value: Any, label: str, max_length: int) -> str:
    if value is None:
        return ""
    if not isinstance(value, str):
        raise ValueError(f"{label} 必须是文本")
    text = value.strip()
    if len(text) > max_length:
        raise ValueError(f"{label} 不能超过 {max_length} 个字符")
    return text


def _as_bool(value: Any, label: str) -> bool:
    if isinstance(value, bool):
        return value
    if value in (0, 1):
        return bool(value)
    if isinstance(value, str):
        lowered = value.strip().lower()
        if lowered in ("1", "true", "yes", "on"):
            return True
        if lowered in ("0", "false", "no", "off"):
            return False
    raise ValueError(f"{label} 必须是布尔值")


def _validate_patch(rule: dict[str, Any], patch: dict[str, Any]) -> dict[str, Any]:
    if not isinstance(patch, dict):
        raise ValueError("请求体必须是对象")
    cleaned: dict[str, Any] = {}
    for key in EDITABLE_FIELDS:
        if key not in patch:
            continue
        value = patch[key]
        if key == "kind":
            text = str(value or "").strip()
            if text not in ALLOWED_KINDS:
                raise ValueError(f"kind 只能是 {', '.join(sorted(ALLOWED_KINDS))}")
            cleaned[key] = text
        elif key == "direction":
            text = str(value or "").strip()
            if text not in ALLOWED_DIRECTIONS:
                raise ValueError(f"direction 只能是 {', '.join(sorted(ALLOWED_DIRECTIONS))}")
            cleaned[key] = text
        elif key == "unit":
            text = "" if value is None else str(value).strip()
            if text and text not in ALLOWED_UNITS:
                raise ValueError(f"unit 只能是 {', '.join(sorted(ALLOWED_UNITS))} 或留空")
            cleaned[key] = text or None
        elif key in ("min", "max", "target"):
            cleaned[key] = _as_number(value, key)
        elif key == "range_text":
            cleaned[key] = _as_text(value, "区间文案", 500)
        elif key == "source":
            cleaned[key] = _as_text(value, "依据", 1000)
        elif key == "note":
            cleaned[key] = _as_text(value, "备注", 2000)
        elif key == "confidence":
            text = str(value or "").strip()
            if text not in ALLOWED_CONFIDENCE:
                raise ValueError(f"置信度只能是 {', '.join(sorted(ALLOWED_CONFIDENCE))}")
            cleaned[key] = text
        elif key == "enabled":
            cleaned[key] = _as_bool(value, "enabled")
    merged = {**rule, **cleaned}
    minimum = merged.get("min")
    maximum = merged.get("max")
    if minimum is not None and maximum is not None:
        try:
            minimum_value = float(minimum)
            maximum_value = float(maximum)
        except (TypeError, ValueError) as exc:
            raise ValueError("min/max 必须是数字") from exc
        if minimum_value > maximum_value:
            raise ValueError("下限不能大于上限")
    return cleaned


def _write_document(path: str | Path, document: dict[str, Any]) -> None:
    file_path = Path(path)
    if file_path.is_symlink():
        raise ValueError("规则文件是符号链接，拒绝写入")
    text = json.dumps(document, ensure_ascii=False, indent=2) + "\n"
    temp_path = file_path.with_name(f".{file_path.name}.{os.getpid()}.{threading.get_ident()}.tmp")
    try:
        temp_path.write_text(text, encoding="utf-8")
        os.replace(temp_path, file_path)
    except OSError as exc:
        try:
            temp_path.unlink(missing_ok=True)
        except OSError:
            pass
        raise ValueError(f"规则文件写入失败：{exc}") from exc


def update_rule(path: str | Path, code: str, patch: dict[str, Any], actor: str = "") -> dict[str, Any]:
    """更新一条规则；返回更新后的规则对象。"""
    target_code = str(code or "").strip()
    if not target_code:
        raise ValueError("缺少规则 code")
    file_path = Path(path)
    with _RULE_LOCK:
        document = _load_document(file_path)
        anchors = document.get("policy_anchors")
        if not isinstance(anchors, list):
            raise ValueError("规则文件格式错误：policy_anchors 必须是数组")
        target = next((item for item in anchors if isinstance(item, dict) and str(item.get("code") or "").strip() == target_code), None)
        if target is None:
            raise ValueError(f"规则不存在：{target_code}")
        cleaned = _validate_patch(target, patch)
        target.update(cleaned)
        target["updated_at"] = datetime.now().isoformat(timespec="seconds")
        target["updated_by"] = str(actor or "local")
        _write_document(file_path, document)
        return _normalize_rule(target)


def create_rule(path: str | Path, payload: dict[str, Any], actor: str = "") -> dict[str, Any]:
    """新增一条 L1 规则；code 不能与已有规则重复。"""
    if not isinstance(payload, dict):
        raise ValueError("请求体必须是对象")
    code = str(payload.get("code") or "").strip()
    name = str(payload.get("name") or "").strip()
    if not code:
        raise ValueError("缺少规则 code")
    if not name:
        raise ValueError("缺少规则名称")
    if not all(char.isalnum() or char in "_-" for char in code):
        raise ValueError("规则 code 只能包含字母、数字、下划线或短横线")
    level = str(payload.get("level") or "parent").strip()
    if level not in ("parent", "atom"):
        raise ValueError("level 只能是 parent 或 atom")
    file_path = Path(path)
    with _RULE_LOCK:
        document = _load_document(file_path)
        anchors = document.get("policy_anchors")
        if not isinstance(anchors, list):
            raise ValueError("规则文件格式错误：policy_anchors 必须是数组")
        if any(isinstance(item, dict) and str(item.get("code") or "").strip() == code for item in anchors):
            raise ValueError(f"规则已存在：{code}")
        base: dict[str, Any] = {
            "code": code,
            "name": name,
            "anchor": "自定义",
            "kind": "direction",
            "direction": "中性",
            "unit": None,
            "range_text": "",
            "source": "",
            "confidence": "中",
            "note": "",
            "enabled": True,
            "level": level,
        }
        cleaned = _validate_patch(base, payload)
        base.update(cleaned)
        if not str(base.get("range_text") or "").strip():
            raise ValueError("区间文案不能为空")
        if not str(base.get("source") or "").strip():
            raise ValueError("依据不能为空")
        now = datetime.now().isoformat(timespec="seconds")
        base["created_at"] = now
        base["updated_at"] = now
        base["updated_by"] = str(actor or "local")
        anchors.append(base)
        _write_document(file_path, document)
        return _normalize_rule(base)


def load_catalog(path: str | Path) -> dict[str, Any]:
    """读取全环境指标规则目录（L0 模板 + L1 锚点快照）。"""
    file_path = Path(path)
    try:
        payload = json.loads(file_path.read_text(encoding="utf-8"))
    except FileNotFoundError as exc:
        raise ValueError(f"指标规则目录不存在：{file_path}") from exc
    except (OSError, json.JSONDecodeError) as exc:
        raise ValueError(f"指标规则目录读取失败：{exc}") from exc
    if not isinstance(payload, dict):
        raise ValueError("指标规则目录格式错误")
    items = payload.get("items")
    if not isinstance(items, list):
        raise ValueError("指标规则目录格式错误：items 必须是数组")
    return {
        "path": str(file_path),
        "schema_version": payload.get("schema_version", 1),
        "generated_at": str(payload.get("generated_at") or ""),
        "source": str(payload.get("source") or ""),
        "l0_templates": payload.get("l0_templates") if isinstance(payload.get("l0_templates"), list) else [],
        "count": len(items),
        "items": items,
    }


def load_business_rules(catalog: dict[str, Any]) -> list[dict[str, Any]]:
    """从全量规则目录提取复合指标的通用业务上下限，作为默认强制规则。"""
    items = catalog.get("items") if isinstance(catalog, dict) else None
    if not isinstance(items, list):
        raise ValueError("规则目录格式错误：items 必须是数组")
    rules: list[dict[str, Any]] = []
    for item in items:
        if not isinstance(item, dict) or item.get("level") != "parent":
            continue
        rule = item.get("rule")
        if not isinstance(rule, dict):
            continue
        if rule.get("min") is None and rule.get("max") is None:
            continue
        rules.append(
            {
                "code": item.get("code"),
                "name": item.get("name") or rule.get("name") or item.get("code"),
                "kind": rule.get("kind") or "hard",
                "direction": rule.get("direction") or "中性",
                "unit": rule.get("unit"),
                "min": rule.get("min"),
                "max": rule.get("max"),
                "target": rule.get("target"),
                "range_text": rule.get("range_text") or "",
                "source": rule.get("source") or "业务通用规则",
                "confidence": rule.get("confidence") or "低",
                "note": rule.get("note") or "",
                "enabled": rule.get("enabled", True) is not False,
                "level": "parent",
                "anchor": "业务",
            }
        )
    return rules


def merge_business_rules(document: dict[str, Any], business_rules: list[dict[str, Any]]) -> dict[str, Any]:
    """已配置规则优先；未配置数值上下限的复合指标补业务上下限。"""
    anchors = list(document.get("policy_anchors") or [])
    by_code = {
        str(item.get("code")): item
        for item in anchors
        if isinstance(item, dict) and item.get("code")
    }
    for business in business_rules:
        code = str(business.get("code") or "")
        if not code:
            continue
        existing = by_code.get(code)
        if existing is None:
            anchors.append(business)
            by_code[code] = business
            continue
        if existing.get("min") is not None or existing.get("max") is not None:
            continue
        existing["min"] = business.get("min")
        existing["max"] = business.get("max")
        existing["unit"] = existing.get("unit") or business.get("unit")
        existing["range_text"] = business.get("range_text") or existing.get("range_text")
        if business.get("note"):
            existing["note"] = "；".join(part for part in [existing.get("note", ""), business["note"]] if part)
    return {**document, "policy_anchors": anchors}
