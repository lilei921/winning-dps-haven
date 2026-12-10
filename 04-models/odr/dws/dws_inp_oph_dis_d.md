# dws_inp_oph_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_oph_dis_d` |
| 对象类型 | TABLE |
| 表注释 | dws_眼科(oph)_住院出院事实表 |
| 字段数 | 19 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联维度：dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 1:是,0:否 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 业务主键 关联DWS_INP_ENCOUNTER_D |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 关联DWS_INP_ENCOUNTER_D |
| 14 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 15 | `eye_malignant_tumor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 眼部恶性肿瘤标志 1:是,0:否 |
| 16 | `eye_tumor_tnm_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 眼部肿瘤TNM分期已完成标志 1:是,0:否 |
| 17 | `oph_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 眼科科室标志 1:是,0:否 |
| 18 | `surgery_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者标志 1:是,0:否 |
| 19 | `unplan_reop_31d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 31天内非计划再手术标志 1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；19 列，主键 sys_soid, hosp_scope_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
