# dws_thr_hdt_trt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_thr_hdt_trt_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_血液透析患者治疗质量业务表 |
| 字段数 | 72 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `dialysis_record_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 2 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 3 | `hdt_trt_id` | character varying | 64 | — | — | 否 | 否 | — | 透析治疗标识 |
| 4 | `trt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 透析治疗时间 |
| 5 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 6 | `dx_code` | character varying | 64 | — | — | 否 | 否 | — | 透析并发症诊断编码 |
| 7 | `dx_name` | character varying | 256 | — | — | 否 | 否 | — | 透析并发症诊断名称 |
| 8 | `no_on_admission_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院病情无标志 |
| 9 | `hd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血液透析标志 |
| 10 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 11 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 12 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 13 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 14 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 15 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 16 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 17 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 18 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 19 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 20 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 21 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 22 | `dialysis_patient_id` | character varying | 64 | — | — | 否 | 否 | — | 透析患者登记标识 |
| 23 | `hdt_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 透析科室代理键 |
| 24 | `hdt_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 透析科室标识 |
| 25 | `hdt_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 透析科室编号 |
| 26 | `hdt_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 透析科室名称 |
| 27 | `dialysis_record_id` | character varying | 64 | — | — | 是 | 是 | — | 透析记录标识 |
| 28 | `dialysis_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 透析时间 |
| 29 | `dialysis_type_code` | character varying | 64 | — | — | 否 | 否 | — | 透析方式代码 |
| 30 | `first_dialysis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次血液透析时间 |
| 31 | `last_dialysis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 末次血液透析时间 |
| 32 | `dialysis_frequency_weekly` | numeric | — | 19 | 4 | 否 | 否 | — | 近4周周均透析频次 |
| 33 | `vascular_access_code` | character varying | 64 | — | — | 否 | 否 | — | 血管通路代码 |
| 34 | `vascular_access_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 血管通路启用时间 |
| 35 | `dialysis_status_code` | character varying | 64 | — | — | 否 | 否 | — | 透析状态代码 |
| 36 | `dialysis_status_name` | character varying | 128 | — | — | 否 | 否 | — | 透析状态名称 |
| 37 | `sp_ktv` | numeric | — | 19 | 4 | 否 | 否 | — | 单室Kt/V |
| 38 | `urr` | numeric | — | 19 | 4 | 否 | 否 | — | 尿素下降率 |
| 39 | `beta2_microglobulin` | numeric | — | 19 | 4 | 否 | 否 | — | β2微球蛋白 |
| 40 | `hemoglobin` | numeric | — | 19 | 4 | 否 | 否 | — | 血红蛋白 |
| 41 | `calcium` | numeric | — | 19 | 4 | 否 | 否 | — | 血钙 |
| 42 | `phosphorus` | numeric | — | 19 | 4 | 否 | 否 | — | 血磷 |
| 43 | `ipth` | numeric | — | 19 | 4 | 否 | 否 | — | 全段甲状旁腺素 |
| 44 | `serum_albumin` | numeric | — | 19 | 4 | 否 | 否 | — | 血清白蛋白 |
| 45 | `prealbumin` | numeric | — | 19 | 4 | 否 | 否 | — | 血清前白蛋白 |
| 46 | `crp` | numeric | — | 19 | 4 | 否 | 否 | — | C反应蛋白 |
| 47 | `ferritin` | numeric | — | 19 | 4 | 否 | 否 | — | 血清铁蛋白 |
| 48 | `transferrin_saturation` | numeric | — | 19 | 4 | 否 | 否 | — | 转铁蛋白饱和度 |
| 49 | `pre_dialysis_sbp` | numeric | — | 19 | 4 | 否 | 否 | — | 透析前收缩压 |
| 50 | `pre_dialysis_dbp` | numeric | — | 19 | 4 | 否 | 否 | — | 透析前舒张压 |
| 51 | `body_weight_kg` | numeric | — | 19 | 4 | 否 | 否 | — | 体重(kg) |
| 52 | `weight_gain_kg` | numeric | — | 19 | 4 | 否 | 否 | — | 体重增长量(kg) |
| 53 | `idwg_ratio` | numeric | — | 19 | 4 | 否 | 否 | — | 透析间期体重增长比例 |
| 54 | `hd_bbp_test_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血源性传染病标志物检验完成标志 |
| 55 | `mhd_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 维持性血液透析患者标志 |
| 56 | `hd_6_4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前6个月存在血源性传染病标志物检验（乙型肝炎+丙型肝炎+梅毒+艾滋病4项全部完成） |
| 57 | `mhd_hbv_hcv_new_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新增乙型肝炎或丙型肝炎标志 |
| 58 | `mhd_adequacy_pass_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 透析充分性达标标志 |
| 59 | `hd_b2m_6m_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | β2微球蛋白定时检验完成标志 |
| 60 | `mhd_idwg_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 透析间期体重增长控制达标标志 |
| 61 | `mhd_avf_long_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 动静脉内瘘长期使用标志 |
| 62 | `hd_3_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前3个月存在血常规检验 |
| 63 | `hd_3_13_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前3个月存在血液生化全套检验（13项全部完成） |
| 64 | `hd_6_ipth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前6个月存在iPTH检验 |
| 65 | `hd_ferritin_tsat_6m_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血清铁蛋白和转铁蛋白饱和度定时检验完成标志 |
| 66 | `hd_prealb_6m_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血清前白蛋白定时检验完成标志 |
| 67 | `hd_6_crp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前6个月存在CRP检验 |
| 68 | `hd_bp_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血液透析患者血压控制达标标志 |
| 69 | `hd_hgb_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肾性贫血控制达标标志 |
| 70 | `hd_ckd_mbd_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CKD-MBD指标控制达标标志 |
| 71 | `hd_alb_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血清白蛋白控制达标标志 |
| 72 | `dialysis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | DIALYSIS_TIME |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；72 列，主键 sys_soid, hosp_scope_soid, dialysis_record_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
