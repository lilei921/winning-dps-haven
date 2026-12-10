# dws_inp_car_evar_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_car_evar_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_主动脉腔内修复术日粒度业务表 |
| 字段数 | 53 |
| 主键 | `encounter_id`, `sys_soid`, `hosp_scope_soid` |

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
| 14 | `pat_age` | numeric | — | 4 | 0 | 否 | 否 | — | 患者年龄 |
| 15 | `pat_gender` | character varying | 16 | — | — | 否 | 否 | — | 患者性别 |
| 16 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 17 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 18 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 19 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 20 | `admit_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 |
| 21 | `admit_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 入院科室标识 |
| 22 | `admit_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 入院科室编码 |
| 23 | `admit_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 入院科室名称 |
| 24 | `disch_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 25 | `disch_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 出院科室标识 |
| 26 | `disch_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 出院科室编码 |
| 27 | `disch_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 出院科室名称 |
| 28 | `attending_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 |
| 29 | `attending_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 主治医生标识 |
| 30 | `attending_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 主治医生工号 |
| 31 | `attending_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 主治医生姓名 |
| 32 | `primary_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主诊断代理键 |
| 33 | `primary_diag_code` | character varying | 64 | — | — | 否 | 否 | — | 主诊断代码 |
| 34 | `primary_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 主诊断名称 |
| 35 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 36 | `surgery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术时间 |
| 37 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 38 | `evar_flag` | numeric | — | 4 | 0 | 否 | 否 | — | EVAR手术标志 |
| 39 | `surgery_id` | character varying | 64 | — | — | 否 | 否 | — | 手术标识 |
| 40 | `surgery_no` | character varying | 64 | — | — | 否 | 否 | — | 手术编码 |
| 41 | `surgery_name` | character varying | 128 | — | — | 否 | 否 | — | 手术名称 |
| 42 | `unplan_surg_evar_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 腔内修复术后非计划二次手术标志 |
| 43 | `endoleak_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后内漏标志 |
| 44 | `sci_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后脊髓损伤标志 |
| 45 | `cta_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后30天内CTA复查标志 |
| 46 | `fu_30d_evar_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后30天随访完成标志 |
| 47 | `pre_bb_evar_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前β受体阻滞剂使用标志 |
| 48 | `pre_statin_evar_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前他汀类药物使用标志 |
| 49 | `evar_inp_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 行主动脉腔内修复术住院死亡出院标志（1是/0否） |
| 50 | `mv24h_evar_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主动脉腔内修复术后连续机械通气≥24小时标志（1是/0否） |
| 51 | `stroke_evar_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主动脉腔内修复术后脑卒中标志（1是/0否） |
| 52 | `aki_evar_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主动脉腔内修复术后急性肾衰竭标志（1是/0否） |
| 53 | `mi_evar_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主动脉腔内修复术后心肌梗死标志（1是/0否） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；53 列，主键 encounter_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
