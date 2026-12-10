# dws_medtech_lis_qc_report_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_lis_qc_report_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医技(medtech)_检验报告质量 |
| 字段数 | 191 |
| 主键 | `lis_qctag_rpt_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 7 | `sys_data_source` | character varying | 32 | — | — | 否 | 否 | — | 多机构-系统来源 |
| 8 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间戳 |
| 12 | `medtech_rpt_id` | character varying | 64 | — | — | 否 | 否 | — | 医技报告标识 |
| 13 | `medtech_rpt_title` | character varying | 128 | — | — | 否 | 否 | — | 医技报告标题 |
| 14 | `medtech_rpt_desc` | character varying | 4000 | — | — | 否 | 否 | — | 医技报告说明 |
| 15 | `medtech_rpt_type_key` | numeric | — | 4 | 0 | 否 | 否 | — | 医技报告类别代理键 |
| 16 | `medtech_rpt_type_id` | character varying | 64 | — | — | 否 | 否 | — | 医技报告类别标识 |
| 17 | `medtech_rpt_type_no` | character varying | 64 | — | — | 否 | 否 | — | 医技报告类别编码 |
| 18 | `medtech_rpt_type_name` | character varying | 128 | — | — | 否 | 否 | — | 医技报告类别名称 |
| 19 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 20 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 21 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 门诊/住院病历号 |
| 22 | `empi_id` | character varying | 64 | — | — | 否 | 否 | — | EMPIID |
| 23 | `birth_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出生日期 |
| 24 | `age` | numeric | — | 4 | 0 | 否 | 否 | — | 年龄 |
| 25 | `age_unit` | character varying | 12 | — | — | 否 | 否 | — | 年龄单位，如：天、月、岁 |
| 26 | `phone` | character varying | 32 | — | — | 否 | 否 | — | 联系电话 |
| 27 | `contact_addr_detail` | character varying | 256 | — | — | 否 | 否 | — | 联系人详细地址 |
| 28 | `gender_key` | numeric | — | 4 | 0 | 否 | 否 | — | 性别代理键 |
| 29 | `gender_code` | character varying | 16 | — | — | 否 | 否 | — | 性别代码 |
| 30 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 31 | `gender_name` | character varying | 64 | — | — | 否 | 否 | — | 性别名称 |
| 32 | `nation_no` | character varying | 64 | — | — | 否 | 否 | — | 民族编码 |
| 33 | `nation_name` | character varying | 128 | — | — | 否 | 否 | — | 民族名称 |
| 34 | `nationality_no` | character varying | 64 | — | — | 否 | 否 | — | 国籍编码 |
| 35 | `nationality_name` | character varying | 128 | — | — | 否 | 否 | — | 国籍名称 |
| 36 | `idcard_type_code` | character varying | 64 | — | — | 否 | 否 | — | 身份证件类别代码 |
| 37 | `idcard_type_no` | character varying | 64 | — | — | 否 | 否 | — | 身份证件类别编码 |
| 38 | `idcard_type_name` | character varying | 128 | — | — | 否 | 否 | — | 身份证件类别名称 |
| 39 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 身份证件号码 |
| 40 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识 |
| 41 | `enc_reg_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记流水号 |
| 42 | `encounter_type_key` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 43 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 44 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 45 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 46 | `med_insti_insur_key` | numeric | — | 4 | 0 | 否 | 否 | — | 医疗保险代理键 |
| 47 | `med_insti_insur_id` | character varying | 64 | — | — | 否 | 否 | — | 医疗保险标识 |
| 48 | `med_insti_insur_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗保险编码 |
| 49 | `med_insti_insur_name` | character varying | 128 | — | — | 否 | 否 | — | 医疗保险名称 |
| 50 | `pat_prop_key` | numeric | — | 4 | 0 | 否 | 否 | — | 病人特征代理键 |
| 51 | `pat_prop_id` | character varying | 64 | — | — | 否 | 否 | — | 病人特征标识 |
| 52 | `pat_prop_no` | character varying | 64 | — | — | 否 | 否 | — | 病人特征编码 |
| 53 | `pat_prop_name` | character varying | 128 | — | — | 否 | 否 | — | 病人特征名称 |
| 54 | `diagnosis_code` | character varying | 256 | — | — | 否 | 否 | — | 诊断代码 |
| 55 | `diagnosis_no` | character varying | 256 | — | — | 否 | 否 | — | 诊断编码 |
| 56 | `diagnosis_name` | character varying | 256 | — | — | 否 | 否 | — | 诊断名称 |
| 57 | `his_req_no` | character varying | 128 | — | — | 否 | 否 | — | HIS申请单号 |
| 58 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 医嘱开立时间 |
| 59 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 申请时间 |
| 60 | `clinical_summary` | character varying | 1024 | — | — | 否 | 否 | — | 临床摘要 |
| 61 | `exam_purpose` | character varying | 1024 | — | — | 否 | 否 | — | 检查目的 |
| 62 | `req_dept_key` | numeric | — | 4 | 0 | 否 | 否 | — | 申请科室代理键 |
| 63 | `req_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 申请科室标识 |
| 64 | `req_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 申请科室编码 |
| 65 | `req_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 申请科室名称 |
| 66 | `req_ward_key` | numeric | — | 4 | 0 | 否 | 否 | — | 申请病区代理键 |
| 67 | `req_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 申请病区标识 |
| 68 | `req_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 申请病区编码 |
| 69 | `req_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 申请病区名称 |
| 70 | `req_doctor_key` | numeric | — | 4 | 0 | 否 | 否 | — | 申请医生代理键 |
| 71 | `req_doctor_by_id` | character varying | 64 | — | — | 否 | 否 | — | 申请医生标识 |
| 72 | `req_doctor_by_no` | character varying | 64 | — | — | 否 | 否 | — | 申请医生编码 |
| 73 | `req_doctor_by_name` | character varying | 128 | — | — | 否 | 否 | — | 申请医生名称 |
| 74 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床号编码 |
| 75 | `newborn_no` | character varying | 32 | — | — | 否 | 否 | — | 婴儿序号 |
| 76 | `baby_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 婴儿标志0-非婴儿1-婴儿 |
| 77 | `specimen_key` | numeric | — | 4 | 0 | 否 | 否 | — | 标本种类代理键 |
| 78 | `specimen_id` | character varying | 64 | — | — | 否 | 否 | — | 标本种类标识 |
| 79 | `specimen_no` | character varying | 64 | — | — | 否 | 否 | — | 标本种类编码 |
| 80 | `specimen_name` | character varying | 128 | — | — | 否 | 否 | — | 标本种类名称 |
| 81 | `specimen_type_key` | numeric | — | 4 | 0 | 否 | 否 | — | 标本大类代理键 |
| 82 | `specimen_type_no` | character varying | 64 | — | — | 否 | 否 | — | 标本大类编码 |
| 83 | `specimen_type_name` | character varying | 64 | — | — | 否 | 否 | — | 标本大类编码 |
| 84 | `sample_desc_key` | numeric | — | 4 | 0 | 否 | 否 | — | 标本说明代理键 |
| 85 | `sample_desc_id` | character varying | 64 | — | — | 否 | 否 | — | 标本说明标识 |
| 86 | `sample_desc_no` | character varying | 64 | — | — | 否 | 否 | — | 标本说明编码 |
| 87 | `sample_desc_name` | character varying | 128 | — | — | 否 | 否 | — | 标本说明名称 |
| 88 | `sampled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 采样时间 |
| 89 | `submitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 送检时间 |
| 90 | `sampled_position_no` | character varying | 32 | — | — | 否 | 否 | — | 采集部位编码 |
| 91 | `sampled_position_name` | character varying | 128 | — | — | 否 | 否 | — | 采集部位名称 |
| 92 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 签收时间 |
| 93 | `attendant_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 护工签收时间 |
| 94 | `group_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 小组签收时间 |
| 95 | `group_sec_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 小组二级签收时间 |
| 96 | `reg_by_no` | character varying | 32 | — | — | 否 | 否 | — | 登记医生编码 |
| 97 | `reg_by_name` | character varying | 64 | — | — | 否 | 否 | — | 登记医生姓名 |
| 98 | `reg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 登记时间/检验开始时间 |
| 99 | `reg_pc_name` | character varying | 256 | — | — | 否 | 否 | — | 登记计算机名 |
| 100 | `inst_key` | numeric | — | 4 | 0 | 否 | 否 | — | 仪器代理键 |
| 101 | `inst_no` | character varying | 64 | — | — | 否 | 否 | — | 仪器编码 |
| 102 | `inst_name` | character varying | 128 | — | — | 否 | 否 | — | 仪器名称 |
| 103 | `inst_group_key` | numeric | — | 4 | 0 | 否 | 否 | — | 仪器工作组代理键 |
| 104 | `inst_group_id` | character varying | 64 | — | — | 否 | 否 | — | 仪器工作组标识 |
| 105 | `inst_group_no` | character varying | 64 | — | — | 否 | 否 | — | 仪器工作组编码 |
| 106 | `inst_group_name` | character varying | 128 | — | — | 否 | 否 | — | 仪器工作组名称 |
| 107 | `exec_dept_key` | numeric | — | 4 | 0 | 否 | 否 | — | 执行科室代理键 |
| 108 | `exec_dept_id` | character varying | 32 | — | — | 否 | 否 | — | 执行科室标识 |
| 109 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码 |
| 110 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 111 | `inspection_by_key` | numeric | — | 4 | 0 | 否 | 否 | — | 检验/检查医生代理键 |
| 112 | `inspection_by_id` | character varying | 64 | — | — | 否 | 否 | — | 检验/检查医生标识 |
| 113 | `inspection_by_no` | character varying | 64 | — | — | 否 | 否 | — | 检验/检查医生编码 |
| 114 | `inspection_by_name` | character varying | 128 | — | — | 否 | 否 | — | 检验/检查医生姓名 |
| 115 | `inspection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检验/检查时间 |
| 116 | `in_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入库时间 |
| 117 | `check_by_no` | character varying | 64 | — | — | 否 | 否 | — | 核对操作员编码 |
| 118 | `check_by_name` | character varying | 128 | — | — | 否 | 否 | — | 核对操作员姓名 |
| 119 | `check_operator_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 核对日期时间 |
| 120 | `pre_verifier_by_no` | character varying | 32 | — | — | 否 | 否 | — | 初审医生编码 |
| 121 | `pre_verifier_by_name` | character varying | 64 | — | — | 否 | 否 | — | 初审医生姓名 |
| 122 | `pre_verify_pc_name` | character varying | 256 | — | — | 否 | 否 | — | 初审计算机名称 |
| 123 | `pre_verify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 初审时间 |
| 124 | `verifier_by_no` | character varying | 32 | — | — | 否 | 否 | — | 终审医生编码 |
| 125 | `verifier_by_name` | character varying | 64 | — | — | 否 | 否 | — | 终审医生姓名 |
| 126 | `verify_pc_name` | character varying | 256 | — | — | 否 | 否 | — | 终审计算机名称 |
| 127 | `verify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 终审时间 |
| 128 | `evaluation_by_no` | character varying | 64 | — | — | 否 | 否 | — | 评价医生编码 |
| 129 | `evaluation_by_name` | character varying | 128 | — | — | 否 | 否 | — | 评价医生姓名 |
| 130 | `evaluation_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 评价时间 |
| 131 | `evaluation_content` | character varying | 1024 | — | — | 否 | 否 | — | 评价内容 |
| 132 | `publisher_by_key` | numeric | — | 4 | 0 | 否 | 否 | — | 发布医生代理键 |
| 133 | `publisher_by_id` | character varying | 64 | — | — | 否 | 否 | — | 发布医生标识 |
| 134 | `publisher_by_no` | character varying | 64 | — | — | 否 | 否 | — | 发布医生编码 |
| 135 | `publisher_by_name` | character varying | 64 | — | — | 否 | 否 | — | 发布医生姓名 |
| 136 | `first_pub_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次发布时间 |
| 137 | `publish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 发布时间 |
| 138 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告时间 |
| 139 | `recovery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 回收标志 |
| 140 | `pub_recovery` | numeric | — | 9 | 2 | 否 | 否 | — | 回收间隔 |
| 141 | `recovery_content` | character varying | 2000 | — | — | 否 | 否 | — | 报告回收备注 |
| 142 | `recovery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 回收时间 |
| 143 | `recovery_by_no` | character varying | 32 | — | — | 否 | 否 | — | 回收人编码 |
| 144 | `recovery_by_name` | character varying | 64 | — | — | 否 | 否 | — | 回收人姓名 |
| 145 | `ca_sign_info` | character varying | 256 | — | — | 否 | 否 | — | CA签名信息 |
| 146 | `ca_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | CA签名时间 |
| 147 | `exam_result` | character varying | 1000 | — | — | 否 | 否 | — | 检验印象 |
| 148 | `lab_diagnosis` | character varying | 500 | — | — | 否 | 否 | — | 实验室诊断最终的建议和解释 |
| 149 | `medtech_rpt_status` | character varying | 64 | — | — | 否 | 否 | — | 医技报告状态代码 |
| 150 | `medtech_rpt_no` | character varying | 64 | — | — | 否 | 否 | — | 医技报告状态编码 |
| 151 | `medtech_rpt_name` | character varying | 4000 | — | — | 否 | 否 | — | 医技报告状态名称 |
| 152 | `his_charging_item_group_key` | numeric | — | 4 | 0 | 否 | 否 | — | HIS收费项目集合代理键 |
| 153 | `his_charging_item_group_id` | character varying | 500 | — | — | 否 | 否 | — | HIS收费项目集合标识 |
| 154 | `his_charging_item_group_no` | character varying | 500 | — | — | 否 | 否 | — | HIS收费项目集合编码 |
| 155 | `his_charging_item_group_name` | character varying | 4000 | — | — | 否 | 否 | — | HIS收费项目集合名称 |
| 156 | `charge_amount` | numeric | — | 9 | 2 | 否 | 否 | — | 收费金额 |
| 157 | `test_cat_key` | numeric | — | 4 | 0 | 否 | 否 | — | 检验分类代理键 |
| 158 | `test_cat_id` | character varying | 64 | — | — | 否 | 否 | — | 检验分类标识 |
| 159 | `test_cat_no` | character varying | 64 | — | — | 否 | 否 | — | 检验分类编码 |
| 160 | `test_cat_name` | character varying | 128 | — | — | 否 | 否 | — | 检验分类名称 |
| 161 | `qt_work_group_id` | character varying | 64 | — | — | 否 | 否 | — | 质量指标专业组标识 |
| 162 | `qt_work_group_no` | character varying | 64 | — | — | 否 | 否 | — | 质量指标专业组编码 |
| 163 | `qt_work_group_name` | character varying | 128 | — | — | 否 | 否 | — | 质量指标专业组名称 |
| 164 | `qt_pat_type_no` | character varying | 64 | — | — | 否 | 否 | — | 质量指标病人类型编码 |
| 165 | `qt_pat_type_name` | character varying | 128 | — | — | 否 | 否 | — | 质量指标病人类型名称 |
| 166 | `qt_print_access_status` | numeric | — | 4 | 0 | 否 | 否 | — | 打印预览标志 |
| 167 | `auto_verify_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自动审核通过标志 |
| 168 | `abnormal_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 异常标志 |
| 169 | `critical_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急标志 |
| 170 | `incorrect_rpt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 报告不正确标志 |
| 171 | `correct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 报告正确标志 |
| 172 | `critical_circulate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急值通报标志 |
| 173 | `critical_need_circulate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急值需要通报标志 |
| 174 | `cv_report_ontime_item_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急值通报及时标志 |
| 175 | `cbc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血常规检验标志 |
| 176 | `abg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 动脉血气分析标志 |
| 177 | `e_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病原学送检标志 |
| 178 | `submi_t_rpt_45m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 45分钟内报告发布标志 |
| 179 | `blood_culture_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血培养标志 |
| 180 | `urgent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加急标志 |
| 181 | `biohazard_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 传染病标志 |
| 182 | `lab_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验科标志 |
| 183 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 184 | `lis_qty` | numeric | — | 19 | 0 | 否 | 否 | — | LIS报告例数 |
| 185 | `ref_inst_code` | character varying | 64 | — | — | 否 | 否 | — | 送检机构代码 |
| 186 | `test_inst_code` | character varying | 64 | — | — | 否 | 否 | — | 检验机构代码 |
| 187 | `memo` | character varying | 256 | — | — | 否 | 否 | — | 备注 |
| 188 | `lis_qctag_rpt_id` | character varying | 64 | — | — | 是 | 是 | — | 检验报告质量管理标签ID |
| 189 | `specimen_type_id` | character varying | 64 | — | — | 否 | 否 | — | 标本大类标识 |
| 190 | `pre_tat_min` | numeric | — | 19 | 4 | 否 | 否 | — | 检验前周转时长分钟数；由 SIGN_AT - SAMPLED_AT 计算，承载 LAB_SPT_TAT_SPEC_DUR_PRE_MEDIAN 的中位数口径 |
| 191 | `inlab_tat_min` | numeric | — | 19 | 4 | 否 | 否 | — | 实验室内周转时长分钟数；由 PUBLISH_AT - SIGN_AT 计算，承载 LAB_SPT_TAT_SPEC_DUR_INLAB_MEDIAN 的中位数口径 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；191 列，主键 lis_qctag_rpt_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
