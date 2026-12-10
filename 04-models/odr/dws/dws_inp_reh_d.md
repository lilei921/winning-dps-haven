# dws_inp_reh_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_reh_d` |
| 对象类型 | TABLE |
| 表注释 | 住院康复医学专业患者出院业务表 |
| 字段数 | 50 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 6 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 8 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 9 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 10 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 11 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 12 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 13 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 |
| 14 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 15 | `gender_code` | character varying | 32 | — | — | 否 | 否 | — | 性别代码 |
| 16 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称 |
| 17 | `insurance_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类型代理键 |
| 18 | `insurance_type_code` | character varying | 64 | — | — | 否 | 否 | — | 医保类型代码 |
| 19 | `insurance_type_name` | character varying | 128 | — | — | 否 | 否 | — | 医保类型名称 |
| 20 | `out_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 21 | `out_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 出院科室标识 |
| 22 | `out_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 出院科室编号 |
| 23 | `out_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 出院科室名称 |
| 24 | `discharge_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院方式代理键 |
| 25 | `discharge_type_code` | character varying | 64 | — | — | 否 | 否 | — | 出院方式代码 |
| 26 | `discharge_type_name` | character varying | 128 | — | — | 否 | 否 | — | 出院方式名称 |
| 27 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 28 | `primary_dx_code` | character varying | 64 | — | — | 否 | 否 | — | 主诊断编码 |
| 29 | `primary_op_code` | character varying | 64 | — | — | 否 | 否 | — | 主要手术编码 |
| 30 | `stroke_dx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脑卒中相关诊断标志 |
| 31 | `sci_dx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脊髓损伤相关诊断标志 |
| 32 | `tka_op_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 髋膝关节置换术标志 |
| 33 | `n31_ngb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 神经源性膀胱诊断标志 |
| 34 | `rhb_disch_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复医学科出院标志 |
| 35 | `erh_stroke_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期康复介入标志（脑卒中） |
| 36 | `erh_sci_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期康复介入标志（脊髓损伤） |
| 37 | `erh_tka_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期康复介入标志（关节置换术后） |
| 38 | `adl_improve_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ADL改善标志 |
| 39 | `motor_fn_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 运动功能评定标志 |
| 40 | `speech_fn_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 言语功能评定标志 |
| 41 | `swallow_fn_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 吞咽功能评定标志 |
| 42 | `sci_neuro_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 神经功能评定标志（NLI+AIS） |
| 43 | `tka_postop_fn_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后功能评定标志 |
| 44 | `iv_infusion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉输液治疗标志 |
| 45 | `stroke_shoulder_pain_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间脑卒中后肩痛标志 |
| 46 | `stroke_shoulder_prev_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脑卒中后肩痛预防实施标志 |
| 47 | `sci_uti_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间泌尿系感染标志 |
| 48 | `intermittent_cath_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 间歇性导尿实施标志 |
| 49 | `vte_occur_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间VTE发生标志 |
| 50 | `vte_proph_flag` | numeric | — | 4 | 0 | 否 | 否 | — | VTE规范预防标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；50 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
