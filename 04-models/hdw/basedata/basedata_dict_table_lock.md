# basedata_dict_table_lock

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_table_lock` |
| 对象类型 | TABLE |
| 表注释 | 主数据字典表分布式锁表 |
| 字段数 | 6 |
| 主键 | `table_name` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `table_name` | character varying(255) | 255 | — | — | 是 | 是 | — | 字典表名 |
| 2 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 3 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 4 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 5 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 6 | `is_del` | character varying(255) | 255 | — | — | 否 | 否 | — | 逻辑删除 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；6 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
