# hai_inp_surgery_final

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_inp_surgery_final` |
| 对象类型 | TABLE |
| 表注释 | 住院患者最终手术信息表 |
| 字段数 | 69 |
| 主键 | `inp_surgery_final_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_surgery_final_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `surgery_num` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `ward_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 6 | `ward_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `dept_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `dept_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `surgeon_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `surgeon_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `surgery_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `surgery_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `apply_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `arrange_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `begin_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `arranger_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `surgery_dept_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `surgery_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `surgery_room` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `surgery_no` | integer | — | — | — | 否 | 否 | — | — |
| 22 | `incision` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `surgery_level` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `surgery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `surgery_type_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `interventional_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 27 | `emergency_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `anesthesia_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `anesthesia_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `anesthesia_begin_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `anesthesia_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `anesthesia_level` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `anesthesiologist_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `anesthesiologist_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `first_assistant_code` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 36 | `first_assistant_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `icd_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `implant` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `heal_level` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `endoscopic_surgery` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `consecutive_surgery` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `blood_loss_vol` | integer | — | — | — | 否 | 否 | — | — |
| 43 | `blood_in_vol` | integer | — | — | — | 否 | 否 | — | — |
| 44 | `has_before_agent_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 45 | `before_agent_hours` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `has_before_hours_agent_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 47 | `has_in_agent_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 48 | `has_after_agent_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 49 | `emergency_flag_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `dangerous_level` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `anesthesia_level_name` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 52 | `heal_level_name` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 53 | `surgery_level_name` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 54 | `incision_name` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 55 | `data_timestamp` | bigint | — | — | — | 否 | 否 | — | — |
| 56 | `third_num` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `data_source_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 59 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 61 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 63 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 65 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 66 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；69 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
