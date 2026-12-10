# dws_treat_chemo_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_treat_chemo_d` |
| 对象类型 | TABLE |
| 表注释 | dws_门诊化疗治疗(treat)_门诊化疗治疗 |
| 字段数 | 41 |
| 主键 | `hosp_scope_soid`, `encounter_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 业务主键，关联dws_outp_encounter_d |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 关联dim_encounter_type |
| 15 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 16 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 17 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 急诊/门诊/住院/体检等 |
| 18 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联dim_dept |
| 19 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 20 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 21 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 22 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 关联dim_doctor |
| 23 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 24 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编码 |
| 25 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 医生姓名 |
| 26 | `visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 就诊时间 主要统计时间，时间筛选字段 |
| 27 | `chemo_tnm` | character varying | 64 | — | — | 否 | 否 | — | 化疗TNM分期 |
| 28 | `chemo_regimen` | character varying | 256 | — | — | 否 | 否 | — | 化疗方案 含化疗方案名称、药物剂量等 |
| 29 | `chemo_reaction` | character varying | 512 | — | — | 否 | 否 | — | 化疗反应 |
| 30 | `chemo_consent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 是否签订化疗知情同意书 1:是,0:否 |
| 31 | `chemo_lab` | character varying | 512 | — | — | 否 | 否 | — | 化疗辅助检验检查结果 |
| 32 | `chemo_followup` | character varying | 512 | — | — | 否 | 否 | — | 化疗随访建议 |
| 33 | `iv_treatment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉治疗标志 1:是（门诊化疗患者行静脉治疗）,0:否 |
| 34 | `iv_adr_type` | character varying | 64 | — | — | 否 | 否 | — | 静脉治疗不良事件类型 给药错误/药物外渗 |
| 35 | `phlebitis_grade` | character varying | 64 | — | — | 否 | 否 | — | 静脉炎分级 ≥2级为静脉治疗相关不良事件 |
| 36 | `adr_grade` | character varying | 64 | — | — | 否 | 否 | — | 不良反应分级 ≥3级为严重不良反应（参考CTCAE 5.0版） |
| 37 | `adr_treatment_related` | numeric | — | 4 | 0 | 否 | 否 | — | 不良反应与治疗相关性 1:治疗相关,0:无关 |
| 38 | `chemo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊化疗标志 1:是（门诊进行化学治疗的患者就诊）,0:否 |
| 39 | `chemo_cmp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 化疗病历记录完整标志 1:是（化疗病历记录包含TNM分期、化疗方案、化疗反应、知情同意书、辅助检验检查结果、随访建议）,0:否 |
| 40 | `chemo_sae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 化疗严重不良反应标志 1:是（化疗期间和随访中出现≥3级治疗相关不良反应，参考CTCAE 5.0版）,0:否 |
| 41 | `iv_ae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉治疗相关不良事件标志 1:是（发生给药错误、药物外渗、≥2级静脉炎）,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；41 列，主键 hosp_scope_soid, encounter_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
