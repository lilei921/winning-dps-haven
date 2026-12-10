# dict_mahp_dept

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_mahp_dept` |
| 对象类型 | TABLE |
| 表注释 | 字典-病案首页科室 |
| 字段数 | 53 |
| 主键 | `dept_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_mahp_dept_serial_no_seq'::regclass) | — |
| 2 | `dept_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `dept_abbr` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 9 | `hospital_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `hospital_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `branch_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `branch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `branch_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `dept_level1_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `dept_level1_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `dept_level2_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `dept_level2_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `bill_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `bill_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `insur_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `insur_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `group_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `group_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `statistics_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `statistics_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `dept_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `dept_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `dept_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `standard_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `standard_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `standard_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `dept_enc_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `dept_enc_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `dept_enc_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `paediatric_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `specialty_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `specialty_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `tcm_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 44 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 45 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 47 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 50 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；53 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
