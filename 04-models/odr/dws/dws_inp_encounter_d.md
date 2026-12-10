# dws_inp_encounter_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_encounter_d` |
| 对象类型 | TABLE |
| 表注释 | 住院就诊主档(跨域复用) |
| 字段数 | 172 |
| 主键 | `encounter_id`, `person_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 2 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院日期时间；指标统计时间：入院时间（与清单事件时间字段 admission_time 对应） |
| 3 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 4 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 5 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 6 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 7 | `inpat_enc_reg_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 住院就诊登记流水号 |
| 8 | `person_id` | character varying | 64 | — | — | 是 | 是 | — | 患者标识 |
| 9 | `idcard_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别代码 |
| 10 | `idcard_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别编码 |
| 11 | `idcard_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊证件类别名称 |
| 12 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件号码 |
| 13 | `identity_type_code` | character varying | 64 | — | — | 否 | 否 | — | 身份标识类型代码 |
| 14 | `identity_type_no` | character varying | 64 | — | — | 否 | 否 | — | 身份标识类型编码 |
| 15 | `identity_type_name` | character varying | 128 | — | — | 否 | 否 | — | 身份标识类型名称 |
| 16 | `identity_no` | character varying | 64 | — | — | 否 | 否 | — | 身份标识号码 |
| 17 | `case_no` | character varying | 64 | — | — | 否 | 否 | — | 病案号 |
| 18 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 姓名 |
| 19 | `contact_name` | character varying | 128 | — | — | 否 | 否 | — | 联系人姓名 |
| 20 | `age_segment_code` | character varying | 64 | — | — | 否 | 否 | — | 年龄分段代码 |
| 21 | `age_segment_desc` | character varying | 64 | — | — | 否 | 否 | — | 年龄分段说明 |
| 22 | `nationality_code` | character varying | 64 | — | — | 否 | 否 | — | 国籍代码 |
| 23 | `nationality_no` | character varying | 64 | — | — | 否 | 否 | — | 国籍编码-冗 |
| 24 | `nationality_name` | character varying | 128 | — | — | 否 | 否 | — | 国籍名称-冗 |
| 25 | `nation_code` | character varying | 64 | — | — | 否 | 否 | — | 民族代码 |
| 26 | `nation_no` | character varying | 64 | — | — | 否 | 否 | — | 民族编码-冗 |
| 27 | `nation_name` | character varying | 128 | — | — | 否 | 否 | — | 民族名称-冗 |
| 28 | `marital_status_code` | character varying | 64 | — | — | 否 | 否 | — | 婚姻状况代码 |
| 29 | `marital_status_no` | character varying | 64 | — | — | 否 | 否 | — | 婚姻状况编码-冗 |
| 30 | `marital_status_name` | character varying | 128 | — | — | 否 | 否 | — | 婚姻状况名称-冗 |
| 31 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理健 |
| 32 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码 |
| 33 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 34 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称 |
| 35 | `telephone_no` | character varying | 64 | — | — | 否 | 否 | — | 电话号码 |
| 36 | `addr_country_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-国家代码 |
| 37 | `addr_country_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-国家编码-冗 |
| 38 | `addr_country_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-国家名称-冗 |
| 39 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省(自治区、直辖市)代理键 |
| 40 | `addr_province_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)代码 |
| 41 | `addr_province_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)编码-冗 |
| 42 | `addr_province_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)名称-冗 |
| 43 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市(地区、州)代理键 |
| 44 | `addr_city_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-市(地区、州)代码 |
| 45 | `addr_city_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-市(地区、州)编码-冗 |
| 46 | `addr_city_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-市(地区、州)名称-冗 |
| 47 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县(区)代理键 |
| 48 | `addr_county_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-县(区)代码 |
| 49 | `addr_county_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-县(区)编码-冗 |
| 50 | `addr_county_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-县(区)名称-冗 |
| 51 | `addr_town_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)代码 |
| 52 | `addr_town_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)编码-冗 |
| 53 | `addr_town_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)名称-冗 |
| 54 | `addr_village` | character varying | 128 | — | — | 否 | 否 | — | 地址-村(街、路、弄等) |
| 55 | `addr_house_no` | character varying | 128 | — | — | 否 | 否 | — | 地址-门牌号码 |
| 56 | `addr_detail` | character varying | 256 | — | — | 否 | 否 | — | 详细地址 |
| 57 | `age` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊时年龄 |
| 58 | `age_unit` | character varying | 16 | — | — | 否 | 否 | — | 就诊时年龄单位 |
| 59 | `med_insti_insur_name` | character varying | 128 | — | — | 否 | 否 | — | 医疗机构的医疗保险名称 |
| 60 | `armymen_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 军人标志 |
| 61 | `armymen_type_no` | character varying | 64 | — | — | 否 | 否 | — | 军人类型编码 |
| 62 | `armymen_type_name` | character varying | 128 | — | — | 否 | 否 | — | 军人类型名称 |
| 63 | `encounter_site_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊入场代码 |
| 64 | `encounter_site_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊入场编码 |
| 65 | `encounter_site_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊入场说明 |
| 66 | `first_admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次入院入区时间 |
| 67 | `admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 当前入院入区日期时间 |
| 68 | `admitted_to_ward_oper_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院入区操作日期时间 |
| 69 | `admitted_to_ward_oper_by` | character varying | 64 | — | — | 否 | 否 | — | 当前入院入区操作人员标识 |
| 70 | `admitted_to_ward_oper_no` | character varying | 64 | — | — | 否 | 否 | — | 当前入院入区操作人员编码-冗 |
| 71 | `admitted_to_ward_oper_name` | character varying | 128 | — | — | 否 | 否 | — | 当前入院入区操作人员名称-冗 |
| 72 | `admitted_to_ward_route_code` | character varying | 64 | — | — | 否 | 否 | — | 入区途径代码 |
| 73 | `admitted_to_ward_route_no` | character varying | 64 | — | — | 否 | 否 | — | 入区途径编码-冗 |
| 74 | `admitted_to_ward_route_name` | character varying | 128 | — | — | 否 | 否 | — | 入区途径名称-冗 |
| 75 | `hospitalization_times` | integer | — | 32 | 0 | 否 | 否 | — | 住院次数 |
| 76 | `current_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前科室代理键 |
| 77 | `current_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 当前科室标识 |
| 78 | `current_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 当前科室编码-冗 |
| 79 | `current_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 当前科室名称-冗 |
| 80 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 81 | `current_medical_group_id` | character varying | 64 | — | — | 否 | 否 | — | 当前医疗组标识 |
| 82 | `current_medical_group_no` | character varying | 64 | — | — | 否 | 否 | — | 当前医疗组编码-冗 |
| 83 | `current_medical_group_name` | character varying | 128 | — | — | 否 | 否 | — | 当前医疗组名称-冗 |
| 84 | `current_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 85 | `current_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 当前病区标识 |
| 86 | `current_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 当前病区编码-冗 |
| 87 | `current_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 当前病区名称-冗 |
| 88 | `planned_discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 计划出院日期时间 |
| 89 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 转出操作日期时间 |
| 90 | `discharged_from_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出区日期时间 |
| 91 | `discharged_from_ward_oper_by` | character varying | 64 | — | — | 否 | 否 | — | 出区操作人员标识 |
| 92 | `discharged_from_ward_oper_no` | character varying | 64 | — | — | 否 | 否 | — | 出区操作人员编码-冗 |
| 93 | `discharged_from_ward_oper_name` | character varying | 128 | — | — | 否 | 否 | — | 出区操作人员名称-冗 |
| 94 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 95 | `discharge_outcome_code` | character varying | 64 | — | — | 否 | 否 | — | 出院情况代码 |
| 96 | `discharge_outcome_no` | character varying | 64 | — | — | 否 | 否 | — | 出院情况编码 |
| 97 | `discharge_outcome_name` | character varying | 128 | — | — | 否 | 否 | — | 出院情况名称 |
| 98 | `clinical_pathway_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床路径标志 |
| 99 | `medical_record_sealed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病历封存标志 |
| 100 | `discharged_from_hospital_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院日期时间 |
| 101 | `discharged_from_hosp_by` | character varying | 64 | — | — | 否 | 否 | — | 出院操作员 |
| 102 | `discharged_from_hosp_no` | character varying | 64 | — | — | 否 | 否 | — | 出院操作员编码-冗 |
| 103 | `discharged_from_hosp_name` | character varying | 128 | — | — | 否 | 否 | — | 出院操作员名称-冗 |
| 104 | `in_ward_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 在病区标志 |
| 105 | `on_leave_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 请假外出标志 |
| 106 | `discharge_settlement_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院结算标志 |
| 107 | `pre_discharge_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预出院标志 |
| 108 | `pre_discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 预出院日期时间 |
| 109 | `charge_checked_status` | character varying | 64 | — | — | 否 | 否 | — | 费用审核状态 |
| 110 | `charge_checked_status_no` | character varying | 64 | — | — | 否 | 否 | — | 费用审核状态编码-冗 |
| 111 | `charge_checked_status_name` | character varying | 64 | — | — | 否 | 否 | — | 费用审核状态名称-冗 |
| 112 | `appointment_status` | character varying | 64 | — | — | 否 | 否 | — | 床位预约状态 |
| 113 | `appointment_status_no` | character varying | 64 | — | — | 否 | 否 | — | 床位预约状态编码-冗 |
| 114 | `appointment_status_name` | character varying | 64 | — | — | 否 | 否 | — | 床位预约状态名称-冗 |
| 115 | `inpatient_status` | character varying | 64 | — | — | 否 | 否 | — | 住院状态 |
| 116 | `inpatient_status_no` | character varying | 64 | — | — | 否 | 否 | — | 住院状态编码-冗 |
| 117 | `inpatient_status_name` | character varying | 64 | — | — | 否 | 否 | — | 住院状态名称-冗 |
| 118 | `current_nurse_group_id` | character varying | 64 | — | — | 否 | 否 | — | 当前护理组标识 |
| 119 | `current_nurse_group_no` | character varying | 64 | — | — | 否 | 否 | — | 当前护理组编码-冗 |
| 120 | `current_nurse_group_name` | character varying | 128 | — | — | 否 | 否 | — | 当前护理组名称-冗 |
| 121 | `inpat_enc_biz_type_code` | character varying | 64 | — | — | 否 | 否 | — | 住院就诊角色类型代码-DHCV04723 |
| 122 | `inpat_enc_biz_type_no` | character varying | 64 | — | — | 否 | 否 | — | 住院就诊角色类型编码-冗 |
| 123 | `inpat_enc_biz_type_name` | character varying | 128 | — | — | 否 | 否 | — | 住院就诊角色类型名称-冗 |
| 124 | `imrn` | character varying | 64 | — | — | 否 | 否 | — | 住院病历号 |
| 125 | `admission_scene_code` | character varying | 64 | — | — | 否 | 否 | — | 入院登记场景代码 |
| 126 | `admission_scene_no` | character varying | 64 | — | — | 否 | 否 | — | 入院登记场景编码 |
| 127 | `admission_scene_name` | character varying | 64 | — | — | 否 | 否 | — | 入院登记场景名称 |
| 128 | `bld_donation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 献血者标志 |
| 129 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工标识 |
| 130 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码-冗 |
| 131 | `nurs_level_code` | character varying | 64 | — | — | 否 | 否 | — | 护理等级代码 |
| 132 | `nurs_level_no` | character varying | 64 | — | — | 否 | 否 | — | 护理等级编码-冗 |
| 133 | `nurs_level_name` | character varying | 64 | — | — | 否 | 否 | — | 护理等级名称-冗 |
| 134 | `outp_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊诊断代理键 |
| 135 | `outp_diag_code` | character varying | 256 | — | — | 否 | 否 | — | 门诊诊断代码 |
| 136 | `outp_diag_no` | character varying | 256 | — | — | 否 | 否 | — | 门诊诊断编码 |
| 137 | `outp_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 门诊诊断名称 |
| 138 | `admitted_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院诊断代理键 |
| 139 | `admitted_diag_code` | character varying | 256 | — | — | 否 | 否 | — | 入院诊断代码 |
| 140 | `admitted_diag_no` | character varying | 256 | — | — | 否 | 否 | — | 入院诊断编码 |
| 141 | `admitted_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 入院诊断名称 |
| 142 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 143 | `discharge_diag_code` | character varying | 256 | — | — | 否 | 否 | — | 出院诊断代码 |
| 144 | `discharge_diag_no` | character varying | 256 | — | — | 否 | 否 | — | 出院诊断编码 |
| 145 | `discharge_diag_name` | character varying | 256 | — | — | 否 | 否 | — | 出院诊断名称 |
| 146 | `hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 院区标识 |
| 147 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 148 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 149 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 150 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 151 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid，主键2 |
| 152 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 153 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 154 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID，主键3 |
| 155 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 |
| 156 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 157 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 158 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 159 | `current_attend_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前床位医生代理键 |
| 160 | `current_attend_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 当前床位医生标识 |
| 161 | `current_attend_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 当前床位医生编码-冗 |
| 162 | `current_attend_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 当前床位医生名称-冗 |
| 163 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保分类代理键 |
| 164 | `medinsur_category_id` | character varying | 64 | — | — | 否 | 否 | — | 医保分类标识 |
| 165 | `medinsur_category_no` | character varying | 64 | — | — | 否 | 否 | — | 医保分类编码 |
| 166 | `medinsur_category_name` | character varying | 64 | — | — | 否 | 否 | — | 医保分类名称 |
| 167 | `icu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ICU标志 |
| 169 | `age_month_le6_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 年龄小于等于6月标志；1:是,0:否；按出生日期与入院/出院时间派生 |
| 170 | `bf_at_admission_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院时母乳喂养标志；1:是,0:否；TAG 物化入院评估母乳喂养 |
| 171 | `bf_maintained_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间持续母乳喂养标志；1:是,0:否；TAG 物化出院/住院过程持续母乳喂养 |
| 172 | `admit_in_day_shift_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 白班时段入院标志；1:是(入院时间落在白班班次时段内),0:否; TAG:班次时段入院标志=是 |
| 173 | `admit_in_night_shift_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 夜班时段入院标志；1:是(入院时间落在夜班班次时段内),0:否; TAG:班次时段入院标志=是 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；172 列，主键 encounter_id, person_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
