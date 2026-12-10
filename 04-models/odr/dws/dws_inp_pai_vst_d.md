# dws_inp_pai_vst_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_pai_vst_d` |
| 对象类型 | TABLE |
| 表注释 | dws_疼痛科住院患者随访业务表 |
| 字段数 | 34 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid`, `followup_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围SOID，HOSP_SCOPE级数据标识 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID，系统级数据标识 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键，关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码，医院业务编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构SOID，医院SOID标识 |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳，源表ETL时间 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源，数据来源标识 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志，0:正常 1:删除 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间，数据流水创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间，数据流水修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间，ETL数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识，关联DWS_INP_ENCOUNTER_D |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识，关联DWS_INP_ENCOUNTER_D |
| 14 | `followup_id` | character varying | 64 | — | — | 是 | 是 | — | 随访标识，随访唯一标识 |
| 15 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键，关联dim_encounter_type |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | — |
| 19 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键，关联dim_dept |
| 20 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 21 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 22 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | — |
| 23 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间，关联出院业务 |
| 24 | `followup_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 随访时间，核心时间字段 |
| 25 | `followup_days` | numeric | — | 8 | 0 | 否 | 否 | — | 随访距出院天数，随访时间-出院时间 |
| 26 | `followup_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 随访类型代理键，关联dim_followup_type |
| 27 | `followup_type_code` | character varying | 64 | — | — | 否 | 否 | — | 随访类型代码，如PHONE:电话, OUTPATIENT:门诊 |
| 28 | `followup_type_name` | character varying | 128 | — | — | 否 | 否 | — | 随访类型名称，如电话随访、门诊随访 |
| 29 | `followup_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 随访医生代理键，关联dim_doctor |
| 30 | `followup_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 随访医生标识 |
| 31 | `followup_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 随访医生代码 |
| 32 | `followup_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 随访医生名称 |
| 33 | `modsev_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中重度疼痛标志，1:中重度疼痛 0:否 |
| 34 | `followup_7d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院7天随访标志，1:出院7天内完成随访 0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；34 列，主键 encounter_id, hosp_scope_soid, sys_soid, followup_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
