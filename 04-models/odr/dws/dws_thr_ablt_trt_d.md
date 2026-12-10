# dws_thr_ablt_trt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_thr_ablt_trt_d` |
| 对象类型 | TABLE |
| 表注释 | dws_肿瘤(ablt)_肿瘤消融治疗执行明细业务表 |
| 字段数 | 49 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid`, `procedure_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `procedure_id` | character varying | 64 | — | — | 是 | 是 | — | 肿瘤消融治疗记录标识 |
| 15 | `procedure_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 治疗执行时间 |
| 16 | `treat_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 治疗执行科室代理键 |
| 17 | `treat_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 治疗执行科室标识 |
| 18 | `treat_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 治疗执行科室编码 |
| 19 | `treat_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 治疗执行科室名称 |
| 20 | `treat_mode_code` | character varying | 64 | — | — | 否 | 否 | — | 治疗方式代码 |
| 21 | `treat_mode_name` | character varying | 128 | — | — | 否 | 否 | — | 治疗方式名称 |
| 22 | `ablt_treatment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肿瘤消融治疗标志 |
| 23 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 24 | `first_ablt_procedure_id` | character varying | 64 | — | — | 否 | 否 | — | 首次肿瘤消融治疗记录标识 |
| 25 | `last_ablt_procedure_id` | character varying | 64 | — | — | 否 | 否 | — | 末次肿瘤消融治疗记录标识 |
| 26 | `ablt_procedure_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 本次住院肿瘤消融治疗次数 |
| 27 | `hospital_stay_days` | numeric | — | 19 | 4 | 否 | 否 | — | 出院占用床日数 |
| 28 | `ablt_encounter_anchor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肿瘤消融住院锚点标志 |
| 29 | `ablt_method_code` | character varying | 64 | — | — | 否 | 否 | — | 消融方式代码 |
| 30 | `ablt_method_name` | character varying | 128 | — | — | 否 | 否 | — | 消融方式名称 |
| 31 | `ablt_site_code` | character varying | 64 | — | — | 否 | 否 | — | 消融部位代码 |
| 32 | `ablt_site_name` | character varying | 128 | — | — | 否 | 否 | — | 消融部位名称 |
| 33 | `plan_lesion_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 计划消融病灶数量 |
| 34 | `completed_lesion_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 实际完成消融病灶数量 |
| 35 | `tumor_max_diam_cm` | numeric | — | 19 | 4 | 否 | 否 | — | 肿瘤最大径厘米数 |
| 36 | `pta_value` | numeric | — | 19 | 4 | 否 | 否 | — | 凝血酶原活动度值 |
| 37 | `organ_dysfunc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 器官功能障碍标志 |
| 38 | `child_pugh_grade` | character varying | 16 | — | — | 否 | 否 | — | Child-Pugh分级 |
| 39 | `ecog_score` | numeric | — | 19 | 4 | 否 | 否 | — | ECOG体能状态评分 |
| 40 | `asa_grade` | character varying | 16 | — | — | 否 | 否 | — | ASA麻醉病情分级 |
| 41 | `thy_benign_tumor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲状腺良性肿瘤标志 |
| 42 | `thy_malignant_tumor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲状腺恶性肿瘤标志 |
| 43 | `ablt_indication_ok_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融治疗指征正确标志 |
| 44 | `ablt_completed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融实际完成标志 |
| 45 | `ablt_bleeding_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融后大量出血标志 |
| 46 | `ablt_pneumothorax_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融后严重气胸标志 |
| 47 | `ablt_organ_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融后邻近脏器损伤标志 |
| 48 | `ablt_severe_inf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消融后严重感染标志 |
| 49 | `tumor_lt_2cm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肿瘤最大径小于2cm标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；49 列，主键 encounter_id, hosp_scope_soid, sys_soid, procedure_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
