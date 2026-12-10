# sd_report_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `sd_report_record` |
| 对象类型 | TABLE |
| 表注释 | 单病种-上报记录 |
| 字段数 | 115 |
| 主键 | `sd_report_record_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `sd_report_record_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `sd_report_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `mahp_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `sd_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `sd_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `sd_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `record_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `org_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `org_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `clin_area_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `director_audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `director_audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `director_audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `qc_audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `qc_audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `qc_audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `resp_nurse_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `resp_nurse_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `qc_nurse_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `qc_nurse_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `report_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `report_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `report_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `report_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `report_doctor_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `input_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `input_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `input_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `submit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `operator_audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `operator_audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `operator_audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `cm_0_131_main` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `cm_0_131_other` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `cm_0_132_main` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `cm_0_132_other` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `cm_0_141_main` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `cm_0_141_other` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `cm_0_142_main` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `cm_0_142_other` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `cm_0_143` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `cm_0_150` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `cm_0_211` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `cm_0_212` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `cm_0_213` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 58 | `cm_0_214` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 59 | `cm_0_215` | numeric(5,1) | — | 5 | 1 | 否 | 否 | — | — |
| 60 | `cm_0_216` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 61 | `cm_0_221` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `cm_0_222` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `cm_0_231` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `cm_0_232` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `cm_0_241` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `cm_0_242` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `cm_0_251` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `cm_0_252` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `cm_0_261` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `cm_0_262` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `cm_0_310` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `cm_0_320` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `cm_0_330` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `cm_6_01` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 75 | `cm_6_02` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 76 | `cm_6_03` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 77 | `cm_6_04` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 78 | `cm_6_05` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 79 | `cm_6_06` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 80 | `cm_6_07` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 81 | `cm_6_08` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 82 | `cm_6_09` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 83 | `cm_6_10` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 84 | `cm_6_11` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 85 | `cm_6_12` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 86 | `cm_6_13` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 87 | `cm_6_14` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 88 | `cm_6_15` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 89 | `cm_6_16` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 90 | `cm_6_17` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 91 | `cm_6_18` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 92 | `cm_6_19` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 93 | `cm_6_20` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 94 | `cm_6_21` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 95 | `cm_6_22` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 96 | `cm_6_23` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 97 | `cm_6_24` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 98 | `cm_6_25` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 99 | `cm_6_26` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 100 | `cm_6_27` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 101 | `cm_6_28` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 102 | `cm_6_29` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 103 | `cm_6_30` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 104 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 105 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 106 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 107 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 108 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 109 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 111 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 112 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 113 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 114 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 115 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；115 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
