# dict_dept

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_dept` |
| 对象类型 | TABLE |
| 表注释 | 字典-科室 |
| 字段数 | 78 |
| 主键 | `dept_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_dept_serial_no_seq'::regclass) | — |
| 2 | `dept_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `dept_abbr` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `dept_summary` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 9 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 10 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `hospital_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `hospital_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `branch_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `branch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `branch_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `dept_level1_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `dept_level1_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `dept_level1_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `dept_level2_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `dept_level2_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `dept_level2_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `bill_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `bill_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `bill_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `master_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `master_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `master_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `insur_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `insur_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `group_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `group_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `statistics_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `statistics_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `dept_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `dept_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `dept_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `standard_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `standard_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `standard_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `dept_enc_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `dept_enc_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `dept_enc_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `paediatric_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `specialty_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `specialty_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `tcm_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `open_beds` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 50 | `standard_beds` | numeric(5,0) | — | 5 | 0 | 否 | 否 | 0 | — |
| 51 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 54 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 55 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 57 | `reserved_01` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 58 | `reserved_02` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 59 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 60 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 61 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `dept_level3_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `dept_level3_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `dept_level3_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 68 | `dept_level4_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `dept_level4_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `dept_level4_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 71 | `dept_level5_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `dept_level5_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `dept_level5_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 74 | `dept_level6_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `dept_level6_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `dept_level6_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 77 | `dept_outp_enc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 78 | `dept_inp_enc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；78 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
