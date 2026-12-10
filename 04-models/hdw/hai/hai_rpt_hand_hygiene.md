# hai_rpt_hand_hygiene

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_rpt_hand_hygiene` |
| 对象类型 | TABLE |
| 表注释 | 院感统计接口表-手卫生依从性 |
| 字段数 | 39 |
| 主键 | `hai_stat_time`、`order_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hai_stat_time` | character varying(8) | 8 | — | — | 是 | 是 | — | — |
| 2 | `order_no` | integer | — | — | — | 是 | 是 | — | — |
| 3 | `employee_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `employee_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `professional_title_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `professional_title_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `expertise_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `expertise_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `end_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `indication_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 19 | `indication_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 20 | `measure_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 21 | `measure_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `should_exec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `executed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `registered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `reg_employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `reg_employee_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 31 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 33 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 36 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；39 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
