# oper_preop_transfer_task

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `oper_preop_transfer_task` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 19 |
| 主键 | `hosp_scope_soid`、`sys_soid`、`preop_task_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `sys_data_source` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `is_del` | numeric(4,0) | — | 4 | 0 | 否 | 否 | — | — |
| 6 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `preop_task_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 9 | `surg_schedule_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `notify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `task_receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `ward_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `ward_leave_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `oper_arrive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；19 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
