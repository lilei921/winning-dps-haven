# dws_inp_gyn_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_gyn_d` |
| 对象类型 | TABLE |
| 表注释 | DWS层-妇科住院出院业务表 |
| 字段数 | 47 |
| 主键 | `encounter_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 机构代理键；关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识；关联DWS_INP_ENCOUNTER_D |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键；关联dim_encounter_type |
| 15 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 16 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 17 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 18 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键；关联dim_dept |
| 19 | `discharge_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间；指标统计时间字段 |
| 20 | `admit_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 21 | `length_of_stay` | numeric | — | 10 | 0 | 否 | 否 | — | 住院天数 |
| 22 | `gyn_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科科室标志；1:是(科室∈{妇科}),0:否; DICT物化:DICT_DEPT.科室 IN (妇科) |
| 23 | `gyn_pid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院急性盆腔炎症标志；1:是,0:否; TERM物化:ICD-10 N70/N71/N73 |
| 24 | `gyn_ec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫内膜癌标志；1:是,0:否; TERM物化:ICD-10 C54.1 |
| 25 | `gyn_cc_init_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 宫颈癌初治患者标志；1:是,0:否; TERM物化:ICD-10 C53 |
| 26 | `gyn_oc_nonsur_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 卵巢癌初治非手术治疗标志；1:是,0:否; TERM物化:ICD-10 C56 |
| 27 | `gyn_endo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫内膜异位症手术标志；1:是,0:否; TERM物化:ICD-10 N80 |
| 28 | `gyn_malig_lv4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科恶性肿瘤四级手术标志；1:是,0:否; TERM物化:ICD-10 C51-C58/D39.2 |
| 29 | `gyn_pid_std_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院急性盆腔炎规范化治疗标志；1:是,0:否; 依赖GYN_PID_FLAG=1 + 抗菌药规范方案 |
| 30 | `gyn_ec_conserv_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫内膜癌保育治疗标志；1:是,0:否; 依赖GYN_EC_FLAG=1 + 保育治疗记录 |
| 31 | `gyn_ec_complex_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫内膜癌复杂病例标志；1:是,0:否; 依赖GYN_EC_FLAG=1 + 复杂条件≥1 |
| 32 | `gyn_ec_complex_mdt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫内膜癌复杂病例MDT标志；1:是,0:否; 依赖GYN_EC_COMPLEX_FLAG=1 + MDT完成 |
| 33 | `gyn_ec_moltype_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫内膜癌分子分型检测标志；1:是,0:否; 依赖GYN_EC_FLAG=1 + 分子分型报告 |
| 34 | `gyn_cc_init_path_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 宫颈癌初治前病理诊断标志；1:是,0:否; 依赖GYN_CC_INIT_FLAG=1 + 治疗前病理 |
| 35 | `gyn_oc_nonsur_path_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 卵巢癌非手术治疗前病理诊断标志；1:是,0:否; 依赖GYN_OC_NONSUR_FLAG=1 + 治疗前病理 |
| 36 | `gyn_aub_curet_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 异常子宫出血诊刮术标志；1:是(诊刮手术记录存在),0:否 |
| 37 | `gyn_aub_curet_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 诊刮病理癌或癌前病变标志；1:是,0:否; 依赖GYN_AUB_CURET_FLAG=1 + 病理癌/癌前 |
| 38 | `gyn_pfd_implant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 盆底植入物手术标志；1:是(盆底+植入物),0:否 |
| 39 | `gyn_pfd_implant_sdm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 盆底手术术前共享决策标志；1:是,0:否; 依赖GYN_PFD_IMPLANT_FLAG=1 + SDM5项全部 |
| 40 | `gyn_pfd_implant_reg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 盆底手术植入物平台登记标志；1:是,0:否; 依赖GYN_PFD_IMPLANT_FLAG=1 + 平台登记 |
| 41 | `gyn_endo_recur_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复发性子宫内膜异位症标志；1:是,0:否; 依赖GYN_ENDO_FLAG=1 + 既往手术+复发 |
| 42 | `gyn_malig_lv4_mdt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 妇科恶性肿瘤四级手术MDT标志；1:是,0:否; 依赖GYN_MALIG_LV4_FLAG=1 + MDT完成≥3学科 |
| 43 | `gyn_ec_sur_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫内膜癌根治性手术标志；1:是,0:否; 依赖GYN_EC_FLAG=1 + 含子宫切除且非宫腔镜/诊刮 |
| 44 | `gyn_ec_early_low_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期低危子宫内膜癌标志；1:是,0:否; 依赖GYN_EC_FLAG=1 + IA期+低级别+内膜样癌 |
| 45 | `gyn_ec_early_low_sln_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期低危子宫内膜癌前哨淋巴结活检标志；1:是,0:否; 依赖GYN_EC_EARLY_LOW_FLAG=1+GYN_EC_SUR_FLAG=1+SLN |
| 46 | `gyn_ec_figo2023_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫内膜癌FIGO2023分期标志；1:是,0:否; 依赖GYN_EC_FLAG=1+GYN_EC_SUR_FLAG=1+FIGO2023 |
| 47 | `inp_pat_cnt` | numeric | — | 10 | 0 | 否 | 否 | — | 住院人次；出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；47 列，主键 encounter_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
