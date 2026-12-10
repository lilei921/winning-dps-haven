# dws_medtech_nm_inp_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_nm_inp_d` |
| 对象类型 | TABLE |
| 表注释 | 通用审计字段 |
| 字段数 | 31 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 |
| 15 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 19 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 20 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 出院科室标识 |
| 21 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 出院科室编码 |
| 22 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 出院科室名称 |
| 23 | `discharge_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 24 | `discharge_diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 出院主诊断代码 |
| 25 | `discharge_diagnosis_no` | character varying | 64 | — | — | 否 | 否 | — | 出院主诊断编号 |
| 26 | `discharge_diagnosis_name` | character varying | 128 | — | — | 否 | 否 | — | 出院主诊断名称 |
| 27 | `thyroid_malign_primary_dx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲状腺恶性肿瘤主诊断标志 |
| 28 | `dtc_thyroid_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 分化型甲状腺癌标志 |
| 29 | `i131_therapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 131I治疗标志 |
| 30 | `pre_i131_tsh_ok_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 131I治疗前TSH达标标志 |
| 31 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；31 列，主键 hosp_scope_soid, sys_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
