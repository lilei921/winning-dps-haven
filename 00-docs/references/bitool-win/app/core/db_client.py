from __future__ import annotations

from typing import Any, Callable

from .datasource_config import DataSourceEntry


class DatabaseDriverError(RuntimeError):
    pass


def postgres_connect_kwargs(source: DataSourceEntry) -> dict[str, Any]:
    kwargs: dict[str, Any] = {
        "host": source.host,
        "port": int(source.port or 5432),
        "dbname": source.database,
        "user": source.username,
        "password": source.password,
        "connect_timeout": int(source.connect_timeout or 10),
    }
    if source.sslmode:
        kwargs["sslmode"] = source.sslmode
    if source.schema:
        kwargs["options"] = f"-c search_path={source.schema}"
    return kwargs


def default_postgres_connector(**kwargs):
    try:
        import psycopg

        return psycopg.connect(**kwargs)
    except ImportError:
        try:
            import psycopg2

            return psycopg2.connect(**kwargs)
        except ImportError as exc:
            raise DatabaseDriverError(
                "缺少 PostgreSQL 驱动。源码运行请安装 psycopg 或 psycopg2；打包交付时需要把驱动内置到工具目录。"
            ) from exc


def doris_connect_kwargs(source: DataSourceEntry) -> dict[str, Any]:
    return {
        "host": source.host,
        "port": int(source.port or 9030),
        "database": source.database,
        "user": source.username,
        "password": source.password,
        "connect_timeout": int(source.connect_timeout or 10),
        "charset": "utf8mb4",
    }


def default_doris_connector(**kwargs):
    try:
        import pymysql

        return pymysql.connect(**kwargs)
    except ImportError as exc:
        raise DatabaseDriverError(
            "缺少 Doris 驱动。源码运行请安装 PyMySQL；打包交付时需要把驱动内置到工具目录。"
        ) from exc


def sqlserver_connect_kwargs(source: DataSourceEntry) -> dict[str, Any]:
    return {
        "server": source.host,
        "port": int(source.port or 1433),
        "database": source.database,
        "user": source.username,
        "password": source.password,
        "login_timeout": int(source.connect_timeout or 10),
        "timeout": int(source.connect_timeout or 10),
        "charset": "UTF-8",
    }


def default_sqlserver_connector(**kwargs):
    try:
        import pymssql

        return pymssql.connect(**kwargs)
    except ImportError as exc:
        raise DatabaseDriverError(
            "缺少 SQL Server 驱动。源码运行请安装 pymssql；打包交付时需要把驱动内置到工具目录。"
        ) from exc


def connect_data_source(
    source_name: str,
    *,
    source: DataSourceEntry | None = None,
    source_entry: DataSourceEntry | None = None,
    connector: Callable[..., Any] | None = None,
    **kwargs,
):
    datasource = source_entry or source
    if datasource is None:
        raise ValueError(f"{source_name} 数据源配置为空")
    if datasource.db_type == "postgresql":
        connect = connector or default_postgres_connector
        return connect(**postgres_connect_kwargs(datasource))
    if datasource.db_type == "doris":
        connect = connector or default_doris_connector
        return connect(**doris_connect_kwargs(datasource))
    if datasource.db_type == "sqlserver":
        connect = connector or default_sqlserver_connector
        return connect(**sqlserver_connect_kwargs(datasource))
    raise ValueError(f"{source_name} 数据源类型不支持: {datasource.db_type}")
