# ads_thr_pdt_trt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_thr_pdt_trt_d` |
| 对象类型 | TABLE |
| 表注释 | ads_治疗服务(thr)_腹膜透析治疗明细表 |
| 字段数 | 51 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（透析） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（腹膜透析科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 8 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 9 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构SOID |
| 10 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 11 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 15 | `dialysis_patient_id` | character varying | 64 | — | — | 否 | 否 | — | 透析患者登记标识 |
| 16 | `pdt_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 透析科室标识 |
| 17 | `pdt_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 透析科室编号 |
| 18 | `pdt_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 透析科室名称 |
| 19 | `dialysis_record_id` | character varying | 64 | — | — | 否 | 否 | — | 透析记录标识 |
| 20 | `pd_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 腹膜透析开始时间 |
| 21 | `last_pd_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 末次腹膜透析时间 |
| 22 | `dialysis_status_code` | character varying | 64 | — | — | 否 | 否 | — | 透析状态代码 |
| 23 | `dialysis_status_name` | character varying | 128 | — | — | 否 | 否 | — | 透析状态名称 |
| 24 | `ktv_weekly` | numeric | — | 19 | 4 | 否 | 否 | — | 周Kt/V |
| 25 | `total_ccr_weekly` | numeric | — | 19 | 4 | 否 | 否 | — | 每周总内生肌酐清除率 |
| 26 | `pet_test_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 腹膜平衡试验时间 |
| 27 | `beta2_microglobulin` | numeric | — | 19 | 4 | 否 | 否 | — | β2微球蛋白 |
| 28 | `hemoglobin` | numeric | — | 19 | 4 | 否 | 否 | — | 血红蛋白 |
| 29 | `calcium` | numeric | — | 19 | 4 | 否 | 否 | — | 血钙 |
| 30 | `phosphorus` | numeric | — | 19 | 4 | 否 | 否 | — | 血磷 |
| 31 | `ipth` | numeric | — | 19 | 4 | 否 | 否 | — | 全段甲状旁腺素 |
| 32 | `serum_albumin` | numeric | — | 19 | 4 | 否 | 否 | — | 血清白蛋白 |
| 33 | `prealbumin` | numeric | — | 19 | 4 | 否 | 否 | — | 血清前白蛋白 |
| 34 | `crp` | numeric | — | 19 | 4 | 否 | 否 | — | C反应蛋白 |
| 35 | `ferritin` | numeric | — | 19 | 4 | 否 | 否 | — | 血清铁蛋白 |
| 36 | `transferrin_saturation` | numeric | — | 19 | 4 | 否 | 否 | — | 转铁蛋白饱和度 |
| 37 | `systolic_bp` | numeric | — | 19 | 4 | 否 | 否 | — | 收缩压 |
| 38 | `diastolic_bp` | numeric | — | 19 | 4 | 否 | 否 | — | 舒张压 |
| 39 | `pd_active_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 腹膜透析在治患者标志 |
| 40 | `pd_adequacy_pass_flag` | numeric | — | 4 | 0 | 否 | 否 | — | Kt/V及总Ccr达标标志 |
| 41 | `pd_b2m_6m_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | β2微球蛋白定时检验完成标志 |
| 42 | `pd_pet_6m_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 腹膜平衡试验定时完成标志 |
| 43 | `pd_3_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前3个月存在血常规检验标志 |
| 44 | `pd_3_13_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前3个月存在血液生化全套检验标志 |
| 45 | `pd_6_ipth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前6个月存在iPTH检验标志 |
| 46 | `pd_6_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前6个月存在血清铁蛋白和转铁蛋白饱和度检验标志 |
| 47 | `pd_prealb_6m_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血清前白蛋白定时检验完成标志 |
| 48 | `pd_6_crp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前6个月存在CRP检验标志 |
| 49 | `pd_bp_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 腹透血压达标标志 |
| 50 | `pd_hgb_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肾性贫血控制达标标志 |
| 51 | `pd_ckd_mbd_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CKD-MBD达标标志 |
| 52 | `pd_alb_control_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血清白蛋白达标标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；51 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
