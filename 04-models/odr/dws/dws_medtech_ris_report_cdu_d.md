# dws_medtech_ris_report_cdu_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_ris_report_cdu_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医技(medtech)_超声报告信息 |
| 字段数 | 137 |
| 主键 | `sys_soid`, `medtech_rpt_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 5 | `medtech_rpt_id` | character varying | 64 | — | — | 是 | 是 | — | 医技报告标识 |
| 6 | `medtech_rpt_title` | character varying | 128 | — | — | 否 | 否 | — | 医技报告标题 |
| 7 | `medtech_rpt_desc` | character varying | 256 | — | — | 否 | 否 | — | 医技报告说明 |
| 8 | `medtech_rpt_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医技报告类别代理健 |
| 9 | `medtech_rpt_type_id` | character varying | 64 | — | — | 否 | 否 | — | 医技报告类别标识 |
| 10 | `medtech_rpt_type_no` | character varying | 64 | — | — | 否 | 否 | — | 医技报告类别编码 |
| 11 | `medtech_rpt_type_name` | character varying | 64 | — | — | 否 | 否 | — | 医技报告类别名称 |
| 12 | `biz_role_id` | character varying | 64 | — | — | 否 | 否 | — | 业务角色标识 |
| 13 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理健 |
| 15 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 16 | `outp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊病历号码 |
| 17 | `inp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 住院病历号码 |
| 18 | `medinsur_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类型代理键 |
| 19 | `medinsur_type_no` | character varying | 64 | — | — | 否 | 否 | — | 医保类型代码 |
| 20 | `medinsur_type_name` | character varying | 64 | — | — | 否 | 否 | — | 医保类型名称 |
| 21 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 22 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称 |
| 23 | `enc_reg_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记流水号 |
| 24 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 25 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理健 |
| 26 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码 |
| 27 | `gender_no` | character varying | 4 | — | — | 否 | 否 | — | 性别编码 |
| 28 | `gender_name` | character varying | 24 | — | — | 否 | 否 | — | 性别名称 |
| 29 | `age` | character varying | 16 | — | — | 否 | 否 | — | 年龄 |
| 30 | `idcard_type_code` | character varying | 64 | — | — | 否 | 否 | — | 身份证件类别代码 |
| 31 | `idcard_type_no` | character varying | 64 | — | — | 否 | 否 | — | 身份证件类别编码 |
| 32 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 身份证件号码 |
| 33 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 34 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 35 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 36 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 37 | `ward_no` | character varying | 32 | — | — | 否 | 否 | — | 病区编码 |
| 38 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 39 | `bed_id` | character varying | 64 | — | — | 否 | 否 | — | 床号标识 |
| 40 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床号编码 |
| 41 | `clinical_summary` | character varying | 1024 | — | — | 否 | 否 | — | 临床摘要 |
| 42 | `exam_purpose` | character varying | 1024 | — | — | 否 | 否 | — | 检查目的 |
| 43 | `speci_no` | character varying | 64 | — | — | 否 | 否 | — | 标本编码 |
| 44 | `speci_name` | character varying | 128 | — | — | 否 | 否 | — | 标本名称 |
| 45 | `exam_item` | character varying | 32 | — | — | 否 | 否 | — | 检查项目 |
| 46 | `speci_text` | character varying | 512 | — | — | 否 | 否 | — | 标本说明信息 |
| 47 | `instrument_key` | numeric | — | 19 | 0 | 否 | 否 | — | 检验/检查仪器代理健 |
| 48 | `instrument_id` | character varying | 64 | — | — | 否 | 否 | — | 检验/检查仪器标识 |
| 49 | `instrument_no` | character varying | 64 | — | — | 否 | 否 | — | 检验/检查仪器编码 |
| 50 | `instrument_name` | character varying | 128 | — | — | 否 | 否 | — | 检验/检查仪器名称 |
| 51 | `inspection_operator_id` | character varying | 64 | — | — | 否 | 否 | — | 检验/检查医生标识 |
| 52 | `inspection_operator_no` | character varying | 64 | — | — | 否 | 否 | — | 检验/检查医生编码 |
| 53 | `inspection_operator_name` | character varying | 128 | — | — | 否 | 否 | — | 检验/检查医生姓名 |
| 54 | `inspection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检验/检查时间 |
| 55 | `check_operator_id` | character varying | 64 | — | — | 否 | 否 | — | 核对人员标识 |
| 56 | `check_operator_no` | character varying | 64 | — | — | 否 | 否 | — | 核对操作员编码 |
| 57 | `inspection_room` | character varying | 255 | — | — | 否 | 否 | — | 检验/检查地点 |
| 58 | `inspection_dept_key2` | numeric | — | 19 | 0 | 否 | 否 | — | 检查科室代理键 |
| 59 | `inspection_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 检查科室编码 |
| 60 | `inspection_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 检查科室名称 |
| 61 | `check_operator_name` | character varying | 128 | — | — | 否 | 否 | — | 核对操作员姓名 |
| 62 | `check_operator_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 核对日期时间 |
| 63 | `evaluation_operator_id` | character varying | 64 | — | — | 否 | 否 | — | 评价医生标识 |
| 64 | `evaluation_operator_no` | character varying | 64 | — | — | 否 | 否 | — | 评价医生编码 |
| 65 | `evaluation_operator_name` | character varying | 128 | — | — | 否 | 否 | — | 评价医生姓名 |
| 66 | `evaluation_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 评价时间 |
| 67 | `evaluation_content` | character varying | 1024 | — | — | 否 | 否 | — | 评价内容 |
| 68 | `infectious_disease_rpt_info` | character varying | 32 | — | — | 否 | 否 | — | 传染病报告标志信息 |
| 69 | `medtech_rpt_status` | character varying | 64 | — | — | 否 | 否 | — | 医技报告状态代码 |
| 70 | `medtech_rpt_no` | character varying | 64 | — | — | 否 | 否 | — | 医技报告状态编码 |
| 71 | `medtech_rpt_name` | character varying | 64 | — | — | 否 | 否 | — | 医技报告状态名称 |
| 72 | `memo` | character varying | 256 | — | — | 否 | 否 | — | 备注 |
| 73 | `ca_sign_info` | character varying | 256 | — | — | 否 | 否 | — | CA签名信息 |
| 74 | `ca_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | CA签名时间 |
| 75 | `cli_order_requisition_no` | character varying | 256 | — | — | 否 | 否 | — | 临床医嘱申请单号 |
| 76 | `cli_order_req_no` | character varying | 64 | — | — | 否 | 否 | — | 临床医嘱申请人编码 |
| 77 | `cli_order_req_name` | character varying | 64 | — | — | 否 | 否 | — | 临床医嘱申请人名称 |
| 78 | `cli_order_req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 临床医嘱申请时间 |
| 79 | `abnormal_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 异常标志 |
| 80 | `critical_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急标志 |
| 81 | `critical_circulate_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 危急值通报标志 |
| 82 | `critical_circulate_in10m_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 危急值10分钟内通报标志 |
| 83 | `correct_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 报告正确标志 |
| 84 | `use_large_equipment_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 使用大型设备标志 |
| 85 | `positive_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 阳性标志 |
| 86 | `ris_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | RIS报告例数 |
| 87 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 88 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | 逻辑删除 |
| 89 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 90 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 91 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 92 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 93 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识 |
| 94 | `hospitalization_times` | integer | — | 32 | 0 | 否 | 否 | 0 | 住院次数 |
| 95 | `series_at` | timestamp without time zone | — | — | — | 否 | 否 | NULL::timestamp without time zone | 扫码时间 |
| 96 | `work_flow` | integer | — | 32 | 0 | 否 | 否 | 0 | 工作流程 |
| 97 | `exam_type` | integer | — | 32 | 0 | 否 | 否 | 0 | 检查类型 |
| 98 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 99 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告时间 |
| 100 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 101 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 申请时间 |
| 102 | `exam_complete_48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 48h内完成检查标志 |
| 103 | `breast_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乳腺超声标志 |
| 104 | `breast_birads_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乳腺超声进行BI?RADS分类标志 |
| 105 | `cdu_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声诊断标志 |
| 106 | `cdu_diag_valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声诊断正确标志 |
| 107 | `cdu_breastmass_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声诊乳腺占位诊断标志 |
| 108 | `cdu_breastmass_diag_valid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声诊乳腺占位诊断正确标志 |
| 109 | `cdu_interpose_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声介入标志 |
| 110 | `cdu_interpose_com_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声介入并发症标志 |
| 111 | `cdu_qualified_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 报告合格标志 |
| 112 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid |
| 113 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 114 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 115 | `cdu_puerpera_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声产检的孕妇标志 |
| 116 | `cdu_fetal_abn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声查出胎儿重大致死性畸形的孕妇标志 |
| 117 | `cdu_cas50_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声诊断颈动脉狭窄并可获得DSA或CTA等其他影像结果标志 |
| 118 | `cdu_cas50_diagfit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声诊断为颈动脉狭窄与DSA或CTA等其他影像结果相符合标志 |
| 119 | `exam_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检查开始时间 |
| 120 | `exam_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检查结束时间 |
| 121 | `critical_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 危急值发现时间 |
| 122 | `birads_category` | character varying | 12 | — | — | 否 | 否 | — | BIRADS分类 乳腺检查专用，0-6类 |
| 123 | `us_gs_match_flg` | numeric | — | 4 | 0 | 否 | 否 | — | 超声与金标准诊断符合标志 |
| 124 | `gs_ref_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有金标诊断对照诊断标志 |
| 125 | `us_path_match_flg` | numeric | — | 4 | 0 | 否 | 否 | — | 超声诊断与病理或临床诊断符合标志 |
| 126 | `us_has_ref_diag_flg` | numeric | — | 4 | 0 | 否 | 否 | — | 有病理或临床诊断标志 |
| 127 | `breast_lesion_flg` | numeric | — | 4 | 0 | 否 | 否 | — | 乳腺病变超声报告标志 |
| 128 | `breast_birads_no` | character varying | 12 | — | — | 否 | 否 | — | BIRADS分类 乳腺检查专用，0-6类 |
| 129 | `cdu_thyroid_site_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲状腺检查部位标志；1:是,0:否；DICT物化：DICT_EXAM_SITE.检查部位 ∈ {甲状腺} |
| 130 | `cdu_thyroid_nodule_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲状腺结节标志；1:是,0:否；TAG物化：甲状腺结节标志；超声诊断为甲状腺结节/占位性病变 |
| 131 | `cdu_thyroid_path_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲状腺结节送病理标志；1:是,0:否；组合物化：甲状腺检查部位 + 甲状腺结节 + 病理检验完成 |
| 132 | `cdu_thyroid_dx_path_match_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲状腺超声诊断与病理一致标志；1:是,0:否；组合物化：甲状腺检查部位 + 甲状腺结节 + 病理检验完成 + 超声诊断与病理一致 |
| 133 | `cdu_ovary_adnexa_site_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 卵巢附件检查部位标志；1:是,0:否；DICT物化：DICT_EXAM_SITE.检查部位 ∈ {卵巢,附件} |
| 134 | `cdu_ovary_adnexa_lesion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 卵巢附件病变标志；1:是,0:否；TAG物化：卵巢附件病变标志；超声诊断为卵巢-附件恶性或良性病变 |
| 135 | `cdu_ovary_adnexa_path_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 卵巢附件病变送病理标志；1:是,0:否；组合物化：卵巢附件检查部位 + 卵巢附件病变 + 病理检验完成 |
| 136 | `cdu_ovary_adnexa_dx_path_match_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 卵巢附件超声诊断与病理一致标志；1:是,0:否；组合物化：卵巢附件检查部位 + 卵巢附件病变 + 病理检验完成 + 超声诊断与病理一致 |
| 137 | `pathol_result_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理检验完成标志；1:是,0:否；TAG物化：存在病理检验报告且诊断明确 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；137 列，主键 sys_soid, medtech_rpt_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
