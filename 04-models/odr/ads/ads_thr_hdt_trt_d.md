# ads_thr_hdt_trt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_thr_hdt_trt_d` |
| 对象类型 | TABLE |
| 表注释 | ads_治疗服务(thr)_维持性血液透析治疗明细表 |
| 字段数 | 63 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hdcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院患者血液透析所致并发症发生例数 |
| 2 | `hd_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 血液透析出院人次 |
| 3 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 6 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（透析） |
| 7 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（血液透析科室） |
| 8 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 9 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 10 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 11 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 12 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构SOID |
| 13 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 14 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 15 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 16 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 17 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 18 | `dialysis_patient_id` | character varying | 64 | — | — | 否 | 否 | — | 透析患者登记标识 |
| 19 | `hdt_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 透析科室标识 |
| 20 | `hdt_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 透析科室编号 |
| 21 | `hdt_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 透析科室名称 |
| 22 | `dialysis_record_id` | character varying | 64 | — | — | 否 | 否 | — | 透析记录标识 |
| 23 | `first_dialysis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次血液透析时间 |
| 24 | `last_dialysis_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 末次血液透析时间 |
| 25 | `dialysis_frequency_weekly` | numeric | — | 19 | 4 | 否 | 否 | — | 近4周周均透析频次 |
| 26 | `vascular_access_code` | character varying | 64 | — | — | 否 | 否 | — | 血管通路代码 |
| 27 | `vascular_access_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 血管通路启用时间 |
| 28 | `dialysis_status_code` | character varying | 64 | — | — | 否 | 否 | — | 透析状态代码 |
| 29 | `dialysis_status_name` | character varying | 128 | — | — | 否 | 否 | — | 透析状态名称 |
| 30 | `sp_ktv` | numeric | — | 19 | 4 | 否 | 否 | — | 单室Kt/V |
| 31 | `urr` | numeric | — | 19 | 4 | 否 | 否 | — | 尿素下降率 |
| 32 | `beta2_microglobulin` | numeric | — | 19 | 4 | 否 | 否 | — | β2微球蛋白 |
| 33 | `hemoglobin` | numeric | — | 19 | 4 | 否 | 否 | — | 血红蛋白 |
| 34 | `calcium` | numeric | — | 19 | 4 | 否 | 否 | — | 血钙 |
| 35 | `phosphorus` | numeric | — | 19 | 4 | 否 | 否 | — | 血磷 |
| 36 | `ipth` | numeric | — | 19 | 4 | 否 | 否 | — | 全段甲状旁腺素 |
| 37 | `serum_albumin` | numeric | — | 19 | 4 | 否 | 否 | — | 血清白蛋白 |
| 38 | `prealbumin` | numeric | — | 19 | 4 | 否 | 否 | — | 血清前白蛋白 |
| 39 | `crp` | numeric | — | 19 | 4 | 否 | 否 | — | C反应蛋白 |
| 40 | `ferritin` | numeric | — | 19 | 4 | 否 | 否 | — | 血清铁蛋白 |
| 41 | `transferrin_saturation` | numeric | — | 19 | 4 | 否 | 否 | — | 转铁蛋白饱和度 |
| 42 | `pre_dialysis_sbp` | numeric | — | 19 | 4 | 否 | 否 | — | 透析前收缩压 |
| 43 | `pre_dialysis_dbp` | numeric | — | 19 | 4 | 否 | 否 | — | 透析前舒张压 |
| 44 | `body_weight_kg` | numeric | — | 19 | 4 | 否 | 否 | — | 体重(kg) |
| 45 | `weight_gain_kg` | numeric | — | 19 | 4 | 否 | 否 | — | 体重增长量(kg) |
| 46 | `idwg_ratio` | numeric | — | 19 | 4 | 否 | 否 | — | 透析间期体重增长比例 |
| 47 | `mhd_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 维持性血液透析患者标志 |
| 48 | `hd_6_4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前6个月存在血源性传染病标志物检验标志 |
| 49 | `mhd_hbv_hcv_new_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新增乙型肝炎或丙型肝炎标志 |
| 50 | `mhd_adequacy_pass_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 透析充分性达标标志 |
| 51 | `hd_b2m_6m_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | β2微球蛋白定时检验完成标志 |
| 52 | `mhd_idwg_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 透析间期体重增长控制达标标志 |
| 53 | `mhd_avf_long_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 动静脉内瘘长期使用标志 |
| 54 | `hd_3_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前3个月存在血常规检验标志 |
| 55 | `hd_3_13_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前3个月存在血液生化全套检验标志 |
| 56 | `hd_6_ipth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前6个月存在iPTH检验标志 |
| 57 | `hd_ferritin_tsat_6m_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血清铁蛋白和转铁蛋白饱和度定时检验完成标志 |
| 58 | `hd_prealb_6m_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血清前白蛋白定时检验完成标志 |
| 59 | `hd_6_crp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前6个月存在CRP检验标志 |
| 60 | `hd_bp_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血液透析患者血压控制达标标志 |
| 61 | `hd_hgb_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肾性贫血控制达标标志 |
| 62 | `hd_ckd_mbd_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CKD-MBD指标控制达标标志 |
| 63 | `hd_alb_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血清白蛋白控制达标标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；63 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
