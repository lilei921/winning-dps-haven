# sdqc_epilepsy_seizure_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `sdqc_epilepsy_seizure_rec` |
| 对象类型 | TABLE |
| 表注释 | 癫痫类神经系统疾病发作记录 |
| 字段数 | 51 |
| 主键 | `seizure_rec_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `seizure_rec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `seizure_rec_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `epilepsy_rec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `epilepsy_rec_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 6 | `seizure_start` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `seizure_end` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `duration_seconds` | integer | — | — | — | 否 | 否 | — | — |
| 9 | `seizure_times` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `seizure_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `seizure_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `seizure_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `seizure_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `seizure_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `seizure_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `consciousness_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `consciousness_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `consciousness_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `symptoms_before_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `symptoms_before` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 21 | `symptoms_during` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 22 | `symptoms_after` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 23 | `location` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 24 | `injury_falg` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `injury_type_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 26 | `et_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `rescue_medicine` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 28 | `current_medicines_falg` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `medicine_adherence_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `medicine_adherence_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `medicine_name1` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 32 | `medicine_name2` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 33 | `medicine_name3` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 34 | `sleep_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `sleep_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `mood_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `mood_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `remark` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 39 | `recorder_type_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 42 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 43 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 45 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 48 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；51 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
