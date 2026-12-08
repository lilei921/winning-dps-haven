"""下钻 SQL 生成所需的表元数据解析：BI 接口优先，数据库回退。

生成链路只需要“列名 + 字段备注”，不再强依赖数据库连接：

1. 有 BI 元数据客户端时，逐表调用 appIndicator getColumns；
2. 接口查不到的表，若 DWS 数据源已启用且配置了地址，再回退数据库查询；
3. 两边都拿不到时给出可操作的错误，而不是生成缺字段的 SQL。

返回值保持与原数据库函数一致：
- 列：{表别名: [大写列名, ...]}（按列顺序）
- 备注：{表别名: {大写列名: 备注}}
"""

from __future__ import annotations

from typing import Any

from .bi_metadata import BiMetadataClient, BiMetadataError
from .datasource_config import DataSourceConfig
from .layer_executor import query_table_column_comments_for_layer, query_table_columns_for_layer, table_schema_and_name


class MetadataUnavailableError(RuntimeError):
    """BI 接口与数据库都无法提供表元数据。"""


def declared_layer_source(config: DataSourceConfig, layer: str):
    """返回层路由声明的数据源（不要求 enabled），用于只读 db_type / schema。"""
    getter = getattr(config, "layer_source_declaration", None)
    if getter is not None:
        return getter(layer)
    return config.layer_source(layer)


def database_available(config: DataSourceConfig, layer: str) -> bool:
    """数据库是否可用于元数据回退（已启用且配置了地址）。"""
    try:
        source = declared_layer_source(config, layer)
    except ValueError:
        return False
    return bool(getattr(source, "enabled", False) and str(getattr(source, "host", "") or "").strip())


def _table_name(ref: dict[str, Any]) -> str:
    name = str(ref.get("table_name") or "").strip()
    if name:
        return name
    _schema, table = table_schema_and_name(str(ref.get("table_ref") or ""))
    return table


def _normalize_refs(table_refs: list[dict[str, Any]] | None) -> list[dict[str, str]]:
    refs: list[dict[str, str]] = []
    for ref in table_refs or []:
        if not isinstance(ref, dict):
            continue
        qualifier = str(ref.get("qualifier") or "").upper()
        table = _table_name(ref)
        if not qualifier or not table:
            continue
        refs.append({"table_ref": str(ref.get("table_ref") or table), "qualifier": qualifier, "table_name": table})
    return refs


def _api_columns(
    client: BiMetadataClient | None,
    refs: list[dict[str, str]],
) -> tuple[dict[str, list[str]], list[dict[str, str]], Exception | None]:
    columns: dict[str, list[str]] = {}
    missing: list[dict[str, str]] = []
    last_error: Exception | None = None
    for ref in refs:
        if client is None:
            missing.append(ref)
            continue
        try:
            table_columns = client.column_names(ref["table_name"])
        except BiMetadataError as exc:
            last_error = exc
            missing.append(ref)
            continue
        if table_columns:
            columns[ref["qualifier"]] = table_columns
        else:
            missing.append(ref)
    return columns, missing, last_error


def _db_columns(
    layer: str,
    refs: list[dict[str, str]],
    config: DataSourceConfig,
    connect_func=None,
) -> dict[str, list[str]]:
    fetched = query_table_columns_for_layer(layer, refs, config, connect_func=connect_func)
    return {str(key).upper(): list(value) for key, value in (fetched or {}).items()}


def _db_available_or_raise(config: DataSourceConfig, layer: str, client_error: str) -> bool:
    if database_available(config, layer):
        return True
    if client_error:
        raise MetadataUnavailableError(
            f"无法获取 {layer} 层字段元数据：BI 元数据接口不可用（{client_error}），"
            f"且 {layer} 层数据源未配置或未启用"
        )
    return False


def resolve_table_columns(
    layer: str,
    table_refs: list[dict[str, Any]] | None,
    config: DataSourceConfig,
    *,
    connect_func=None,
    client: BiMetadataClient | None = None,
    client_error: str = "",
    required: bool = True,
) -> dict[str, list[str]]:
    """解析表字段清单：BI 接口优先，缺失的表回退数据库。

    required=False 用于备用表这类“查到就加、查不到就跳过”的场景。
    """
    refs = _normalize_refs(table_refs)
    if not refs:
        return {}
    columns, missing, api_error = _api_columns(client, refs)
    if missing:
        try:
            if _db_available_or_raise(config, layer, client_error):
                columns.update(_db_columns(layer, missing, config, connect_func=connect_func))
            elif client is None:
                # 未提供接口客户端时保持原行为：直接走数据库（未配置会抛出原有错误）
                columns.update(_db_columns(layer, missing, config, connect_func=connect_func))
        except MetadataUnavailableError:
            if required:
                raise
        except ValueError as exc:
            # 数据源未启用时数据库函数会抛 ValueError；若 BI 登录也失败，合并成可操作提示
            if required and client_error:
                raise MetadataUnavailableError(
                    f"无法获取 {layer} 层字段元数据：BI 元数据接口不可用（{client_error}），且 {exc}"
                ) from exc
            if required:
                raise
    unresolved = [ref for ref in refs if ref["qualifier"] not in columns]
    if unresolved and required:
        names = "、".join(sorted({ref["table_name"] for ref in unresolved}))
        detail = str(api_error) if api_error is not None else "BI 接口未返回这些表"
        raise MetadataUnavailableError(
            f"无法获取 {layer} 层字段元数据：{detail}（{names}）；"
            f"请确认表名是否正确，或配置可用的 {layer} 层数据库"
        )
    return columns


def _api_comments(
    client: BiMetadataClient | None,
    refs: list[dict[str, str]],
) -> tuple[dict[str, dict[str, str]], list[dict[str, str]]]:
    comments: dict[str, dict[str, str]] = {}
    missing: list[dict[str, str]] = []
    for ref in refs:
        if client is None:
            missing.append(ref)
            continue
        try:
            table_comments = client.column_comments(ref["table_name"])
        except BiMetadataError:
            missing.append(ref)
            continue
        if table_comments:
            comments[ref["qualifier"]] = table_comments
        else:
            missing.append(ref)
    return comments, missing


def resolve_table_comments(
    layer: str,
    table_refs: list[dict[str, Any]] | None,
    config: DataSourceConfig,
    *,
    connect_func=None,
    client: BiMetadataClient | None = None,
) -> dict[str, dict[str, str]]:
    """解析字段中文备注；拿不到时返回空 dict（别名保持英文，不影响生成）。"""
    refs = _normalize_refs(table_refs)
    if not refs:
        return {}
    comments, missing = _api_comments(client, refs)
    if not missing:
        return comments
    try:
        if database_available(config, layer):
            fetched = query_table_column_comments_for_layer(layer, missing, config, connect_func=connect_func)
            comments.update({str(key).upper(): dict(value) for key, value in (fetched or {}).items()})
        elif client is None:
            fetched = query_table_column_comments_for_layer(layer, missing, config, connect_func=connect_func)
            comments.update({str(key).upper(): dict(value) for key, value in (fetched or {}).items()})
    except Exception:
        # 备注只影响中文别名，任何失败都不应中断下钻 SQL 生成
        return comments
    return comments
