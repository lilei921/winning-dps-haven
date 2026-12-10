# dws_mahp_icd_operation_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_mahp_icd_operation_d` |
| 对象类型 | TABLE |
| 表注释 | dws_病案(mahp)病案手术_病案手术信息 |
| 字段数 | 123 |
| 主键 | `hosp_scope_soid`, `mahp_icd_operation_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `encounter_id` | character varying | 128 | — | — | 否 | 是 | — | 就诊标识 |
| 6 | `mahp_dmts_id` | character varying | 64 | — | — | 否 | 是 | — | 病案首页标识 |
| 7 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院日期时间 |
| 8 | `discharged_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院日期 |
| 9 | `inpat_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 住院流水号，接非6.0数据使用 |
| 10 | `mahp_no` | character varying | 32 | — | — | 否 | 否 | — | 病案号 |
| 11 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识 |
| 12 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 13 | `primary_operation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 是否主要手术标志 |
| 14 | `operation_performed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术日期 |
| 15 | `operation_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 16 | `operation_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 17 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术代理键 |
| 18 | `oper_no` | character varying | 32 | — | — | 否 | 否 | — | 手术码编码 |
| 19 | `oper_name` | character varying | 64 | — | — | 否 | 否 | — | 手术码名称 |
| 20 | `doctor_operation_desc` | character varying | 128 | — | — | 否 | 否 | — | 医生手写手术 |
| 21 | `oper_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术级别代理键 |
| 22 | `oper_grade_no` | character varying | 32 | — | — | 否 | 否 | — | 手术级别编码 |
| 23 | `oper_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 手术级别名称 |
| 24 | `oper_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术分类代理键 |
| 25 | `oper_type_no` | character varying | 32 | — | — | 否 | 否 | — | 手术操作类别编码 |
| 26 | `oper_type_name` | character varying | 64 | — | — | 否 | 否 | — | 手术操作类别名称 |
| 27 | `surgeon_key` | numeric | — | 19 | 0 | 否 | 否 | — | 术者（主刀医生）代理键 |
| 28 | `surgeon_no` | character varying | 32 | — | — | 否 | 否 | — | 术者编码 |
| 29 | `surgeon_name` | character varying | 64 | — | — | 否 | 否 | — | 术者名称 |
| 30 | `first_assistant_key` | numeric | — | 19 | 0 | 否 | 否 | — | I助代理键 |
| 31 | `first_assistant_no` | character varying | 32 | — | — | 否 | 否 | — | I助编码 |
| 32 | `first_assistant_name` | character varying | 64 | — | — | 否 | 否 | — | I助名称 |
| 33 | `second_assistant_key` | numeric | — | 19 | 0 | 否 | 否 | — | II助代理键 |
| 34 | `second_assistant_no` | character varying | 32 | — | — | 否 | 否 | — | II助编码 |
| 35 | `second_assistant_name` | character varying | 64 | — | — | 否 | 否 | — | II助名称 |
| 36 | `oper_incision_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 切口等级代理键 |
| 37 | `oper_incision_grade_no` | character varying | 32 | — | — | 否 | 否 | — | 切口等级编码 |
| 38 | `oper_incision_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 切口等级名称 |
| 39 | `oper_site_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术部位代理键 |
| 40 | `oper_site_no` | character varying | 32 | — | — | 否 | 否 | — | 切口部位编码 |
| 41 | `oper_site_name` | character varying | 64 | — | — | 否 | 否 | — | 切口部位名称 |
| 42 | `healing_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 愈合等级代理健 |
| 43 | `healing_grade_no` | character varying | 32 | — | — | 否 | 否 | — | 愈合等级编码 |
| 44 | `healing_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 愈合等级名称 |
| 45 | `operation_scheduled_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 择期手术代码 |
| 46 | `anes_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉开始时间 |
| 47 | `anes_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉结束日期时间 |
| 48 | `anes_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉方式代理键 |
| 49 | `anes_mode_no` | character varying | 32 | — | — | 否 | 否 | — | 麻醉方式编码 |
| 50 | `anes_mode_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉方式名称 |
| 51 | `anes_doct_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生代理键 |
| 52 | `anes_doct_no` | character varying | 32 | — | — | 否 | 否 | — | 麻醉医生编码 |
| 53 | `anes_doct_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生名称 |
| 54 | `anes_asa_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉ASA分级代理健 |
| 55 | `anes_asa_grade_no` | character varying | 32 | — | — | 否 | 否 | — | 麻醉ASA分级编码 |
| 56 | `anes_asa_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉ASA分级名称 |
| 57 | `oper_risk_lvl_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术风险(NNIS)分级代码 |
| 58 | `oper_risk_lvl_no` | character varying | 32 | — | — | 否 | 否 | — | 手术风险(NNIS)分级编码 |
| 59 | `oper_risk_lvl_name` | character varying | 64 | — | — | 否 | 否 | — | 手术风险(NNIS)分级名称 |
| 60 | `dsa_radiography_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DSA下造影标志 |
| 61 | `pre_oper_antibiotic_used_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前0.5-2小时内预防用抗菌类药物标志 |
| 62 | `unexpected_reoperation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非预期二次手术标志 |
| 63 | `emergency_operation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊手术标志 |
| 64 | `pre_oper_inhosp_days` | numeric | — | 19 | 0 | 否 | 否 | — | 术前住院天数 |
| 65 | `post_oper_inhosp_days` | numeric | — | 19 | 0 | 否 | 否 | — | 术后住院天数 |
| 66 | `oper_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术科室代理键 |
| 67 | `oper_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 手术科室编码 |
| 68 | `oper_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 手术科室名称 |
| 69 | `day_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术标志 |
| 70 | `elect_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 择期手术标志 |
| 71 | `return_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重返手术室手术标志 |
| 72 | `cesarean_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 剖宫产手术标志 |
| 73 | `unexpect_rtn_oproom_48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非预期48小时内重返手术室标志 |
| 74 | `unexpect_rtn_oproom_31d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非预期31天内内重返手术室标志 |
| 75 | `digestive_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 消化系统手术标志 |
| 76 | `circulatory_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 循环系统手术标志 |
| 77 | `nervous_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 神经系统手术标志 |
| 78 | `eye_appendage_organs_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 眼和附器器官手术标志 |
| 79 | `ear_mastoid_organs_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 耳和乳突器官手术标志 |
| 80 | `musculoskeletal_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肌肉骨骼器官手术标志 |
| 81 | `urogenital_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 泌尿生殖系统手术标志 |
| 82 | `oral_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 口腔系统手术标志 |
| 83 | `cardiac_vas_implant_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心脏和血管植入物手术标志 |
| 84 | `urogenital_implants_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 泌尿生殖道植入物手术标志 |
| 85 | `orthopaedic_implant_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 骨科植入物手术标志 |
| 86 | `other_implant_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 其他植入物手术标志 |
| 87 | `transplantation_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 移植手术标志 |
| 88 | `replantation_amputation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 再植和截肢手术标志 |
| 89 | `oper_record_cmpl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术记录完整标志 |
| 90 | `cc_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 宫颈癌手术治疗标志 |
| 91 | `cc_total_hysterectomy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 宫颈癌全子宫切除标志 |
| 92 | `cervix_ext_radical_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 宫颈广泛根治标志 |
| 93 | `uf_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫肌瘤手术标志 |
| 94 | `uf_total_hysterectomy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫肌瘤子宫全切除手术标志 |
| 95 | `uf_subtotal_hysterectomy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫肌瘤子宫次全切除手术标志 |
| 96 | `uf_myomectomy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫肌瘤肌瘤剥除手术标志 |
| 97 | `uf_24hour_stop_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫肌瘤术后24小时停止使用抗生素 |
| 98 | `interventional_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 介入手术标志 |
| 99 | `oper_plain_sailing_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术顺利标志 |
| 100 | `treatment_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 治疗性操作标志 |
| 101 | `clean_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 清洁手术标志 |
| 102 | `hospital_soid` | character varying | 64 | — | — | 否 | 是 | — | 医院SOID |
| 103 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 104 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | 逻辑删除 |
| 105 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 106 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 107 | `oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术例数 |
| 108 | `lvl1_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一级手术标志 |
| 109 | `lvl2_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 二级手术标志 |
| 110 | `lvl3_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级手术标志 |
| 111 | `lvl4_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级手术标志 |
| 112 | `mini_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 微创手术标志 |
| 113 | `day_oper_pat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术范围内手术标志 |
| 114 | `mahp_icd_operation_id` | character varying | 64 | — | — | 是 | 是 | — | 首页手术及操作分类标识 |
| 115 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 116 | `surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术标志（手术操作类别=”手术“） |
| 117 | `type1_oper_inci_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一类切口手术标志 |
| 118 | `unplanned_reoper0_1flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划内0-1天再手术标志 |
| 119 | `unplanned_reoper0_15flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划内0-15天再手术标志 |
| 120 | `unplanned_reoper0_31flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划内0-31天再手术标志 |
| 121 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 122 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 123 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；123 列，主键 hosp_scope_soid, mahp_icd_operation_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
