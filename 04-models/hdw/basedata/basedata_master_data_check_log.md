# basedata_master_data_check_log

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_master_data_check_log` |
| 对象类型 | TABLE |
| 表注释 | 基础字典生成校验结果日志 |
| 字段数 | 14 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | — | ID |
| 2 | `task_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 任务名称 |
| 3 | `table_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 数仓字典表名 |
| 4 | `concept_domain_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 概念域ID |
| 5 | `org_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 源机构ID |
| 6 | `start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 开始时间 |
| 7 | `end_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 结束时间 |
| 8 | `result_content` | character varying(8000) | 8000 | — | — | 否 | 否 | — | 日志内容 |
| 9 | `result_state` | character varying(10) | 10 | — | — | 否 | 否 | — | 运行状态 |
| 10 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 12 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 13 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 14 | `is_del` | character varying(2) | 2 | — | — | 否 | 否 | — | 逻辑删除 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；14 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
