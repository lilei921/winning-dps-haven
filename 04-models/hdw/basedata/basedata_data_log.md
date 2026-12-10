# basedata_data_log

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_data_log` |
| 对象类型 | TABLE |
| 表注释 | 数据变更日志表 |
| 字段数 | 17 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | — | ID |
| 2 | `table_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 表名 |
| 3 | `concept_domain_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 概念域ID |
| 4 | `concept_domain_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 概念域名称 |
| 5 | `code_system_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 编码体系ID |
| 6 | `code_system_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 编码体系名称 |
| 7 | `data_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 数据项ID |
| 8 | `change_type` | character varying(255) | 255 | — | — | 否 | 否 | — | 变更类型 |
| 9 | `before_data` | character varying(8000) | 8000 | — | — | 否 | 否 | — | 变更前数据 |
| 10 | `after_data` | character varying(8000) | 8000 | — | — | 否 | 否 | — | 变更后数据 |
| 11 | `change_content` | character varying(8000) | 8000 | — | — | 否 | 否 | — | 变更内容总结 |
| 12 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 13 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 14 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 15 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 16 | `is_del` | character varying(255) | 255 | — | — | 否 | 否 | — | 逻辑删除 |
| 17 | `org_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；17 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
