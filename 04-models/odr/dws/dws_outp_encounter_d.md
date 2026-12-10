# dws_outp_encounter_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_outp_encounter_d` |
| 对象类型 | TABLE |
| 表注释 | dws_门诊(outp)_门诊就诊 |
| 字段数 | 195 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `person_id`, `encounter_type_code`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 门诊就诊标识 |
| 2 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 3 | `encounter_type_code` | character varying | 64 | — | — | 是 | 是 | — | 就诊类型代码 |
| 4 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码-冗 |
| 5 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称-冗 |
| 6 | `enc_reg_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记流水号 |
| 7 | `person_id` | character varying | 64 | — | — | 是 | 是 | — | 患者标识 |
| 8 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件号码 |
| 9 | `idcard_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别代码 |
| 10 | `idcard_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别编码-冗 |
| 11 | `idcard_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊证件类别名称-冗 |
| 12 | `identity_type_code` | character varying | 64 | — | — | 否 | 否 | — | 身份标识类型代码 |
| 13 | `identity_type_no` | character varying | 64 | — | — | 否 | 否 | — | 身份标识类型编码-冗 |
| 14 | `identity_type_name` | character varying | 128 | — | — | 否 | 否 | — | 身份标识类型名称-冗 |
| 15 | `identity_no` | character varying | 64 | — | — | 否 | 否 | — | 身份标识号码 |
| 16 | `armymen_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 军人标志 |
| 17 | `armymen_type_no` | character varying | 64 | — | — | 否 | 否 | — | 军人类型编码 |
| 18 | `armymen_type_name` | character varying | 128 | — | — | 否 | 否 | — | 军人类型名称 |
| 19 | `age` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊时年龄 |
| 20 | `age_unit` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊时年龄单位 |
| 21 | `med_insti_insur_name` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构的医疗保险名称 |
| 22 | `encounter_site_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊入场代码 |
| 23 | `encounter_site_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊入场编码-冗 |
| 24 | `encounter_site_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊入场名称-冗 |
| 25 | `init_visit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 初诊标志 |
| 26 | `encounter_register_status` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记状态 |
| 27 | `encounter_register_status_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记状态编码-冗 |
| 28 | `encounter_register_status_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记名称-冗 |
| 29 | `encounter_status` | character varying | 64 | — | — | 否 | 否 | — | 就诊状态 |
| 30 | `encounter_status_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊状态编码-冗 |
| 31 | `encounter_status_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊状态名称-冗 |
| 32 | `visited_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前接诊医生代理键 |
| 33 | `visited_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 当前接诊医生标识 |
| 34 | `visited_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 当前接诊医生编码-冗 |
| 35 | `visited_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 当前接诊医生名称-冗 |
| 36 | `visited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 接诊日期时间 |
| 37 | `ess_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊科目服务标识(关联ENC_SUBJECT_SERVICE表) |
| 38 | `ess_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊科目服务编码 |
| 39 | `ess_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊科目服务名称 |
| 40 | `enc_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊科室代理键 |
| 41 | `enc_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊科室标识 |
| 42 | `enc_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊科室编码-冗 |
| 43 | `enc_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊科室名称-冗 |
| 44 | `ess_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊科目服务类型代码 |
| 45 | `ess_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊科目服务类型编码-冗 |
| 46 | `ess_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊科目服务类型名称-冗 |
| 47 | `enc_doc_reception_shift_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊班次代码 |
| 48 | `enc_doc_reception_shift_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊班次编码-冗 |
| 49 | `enc_doc_reception_shift_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊班次名称-冗 |
| 50 | `scheduled_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊(挂号)医生标识 |
| 51 | `scheduled_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊(挂号)医生编码-冗 |
| 52 | `scheduled_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊(挂号)医生名称-冗 |
| 53 | `scheduled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 就诊时间 |
| 54 | `scheduled_time_period` | character varying | 32 | — | — | 否 | 否 | — | 就诊时段 |
| 55 | `scheduled_appointed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊预约标志 |
| 56 | `day_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术标志 |
| 57 | `enc_schedule_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊排班标识(暂不扩展) |
| 58 | `first_visited_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 首诊医生代理键 |
| 59 | `first_visited_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 首诊医生标识 |
| 60 | `first_visited_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 首诊医生编码-冗 |
| 61 | `first_visited_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 首诊医生名称-冗 |
| 62 | `shift_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 换班医生标识 |
| 63 | `shift_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 换班医生编码-冗 |
| 64 | `shift_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 换班医生名称-冗 |
| 65 | `visited_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 接诊科室代理键 |
| 66 | `visited_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 接诊科室标识 |
| 67 | `visited_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 接诊科室编码-冗 |
| 68 | `visited_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 接诊科室名称-冗 |
| 69 | `clinic_area_id` | character varying | 64 | — | — | 否 | 否 | — | 诊区标识(DICT_CLINIC_AREA) |
| 70 | `clinic_area_no` | character varying | 64 | — | — | 否 | 否 | — | 诊区编码-冗 |
| 71 | `clinic_area_name` | character varying | 64 | — | — | 否 | 否 | — | 诊区名称-冗 |
| 72 | `first_visited_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 首诊科室标识 |
| 73 | `first_visited_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 首诊科室编码-冗 |
| 74 | `first_visited_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 首诊科室名称-冗 |
| 75 | `first_visited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首诊时间 |
| 76 | `omrn` | character varying | 64 | — | — | 否 | 否 | — | 门(急)诊病历号 |
| 77 | `bld_donation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 献血者标志 |
| 78 | `appointment_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊预约标识 |
| 79 | `register_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记标识 |
| 80 | `ess_channel_key` | numeric | — | 19 | 0 | 否 | 否 | — | 服务渠道代理键 |
| 81 | `ess_channel_id` | character varying | 64 | — | — | 否 | 否 | — | 服务渠道标识 |
| 82 | `ess_channel_no` | character varying | 64 | — | — | 否 | 否 | — | 服务渠道编码 |
| 83 | `ess_channel_name` | character varying | 64 | — | — | 否 | 否 | — | 服务渠道名称 |
| 84 | `ess_channel_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 服务渠道分类代理键 |
| 85 | `ess_channel_type_id` | character varying | 64 | — | — | 否 | 否 | — | 服务渠道分类标识 |
| 86 | `ess_channel_type_no` | character varying | 64 | — | — | 否 | 否 | — | 服务渠道分类编码 |
| 87 | `ess_channel_type_name` | character varying | 64 | — | — | 否 | 否 | — | 服务渠道分类名称 |
| 88 | `biz_resource_id` | character varying | 64 | — | — | 否 | 否 | — | 业务资源(号源池)标识 |
| 89 | `cs_channel_type_code` | character varying | 64 | — | — | 否 | 否 | — | 诊疗科目服务渠道分类代码 |
| 90 | `cs_channel_type_no` | character varying | 64 | — | — | 否 | 否 | — | 诊疗科目服务渠道分类编码-冗 |
| 91 | `cs_channel_type_name` | character varying | 128 | — | — | 否 | 否 | — | 诊疗科目服务渠道分类名称-冗 |
| 92 | `appointment_payment_status` | character varying | 64 | — | — | 否 | 否 | — | 预约付费状态 |
| 93 | `appointment_payment_no` | character varying | 64 | — | — | 否 | 否 | — | 预约付费状态编码-冗 |
| 94 | `appointment_payment_name` | character varying | 64 | — | — | 否 | 否 | — | 预约付费状态名称-冗 |
| 95 | `appointing_operator_id` | character varying | 64 | — | — | 否 | 否 | — | 预约操作员标识 |
| 96 | `appointing_operator_no` | character varying | 64 | — | — | 否 | 否 | — | 预约操作员编码-冗 |
| 97 | `appointing_operator_name` | character varying | 128 | — | — | 否 | 否 | — | 预约操作员名称-冗 |
| 98 | `appointment_person_name` | character varying | 128 | — | — | 否 | 否 | — | 预约人姓名 |
| 99 | `appointment_person_mobile` | character varying | 64 | — | — | 否 | 否 | — | 预约人手机号码 |
| 100 | `appointed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 预约日期时间 |
| 101 | `appointment_notice` | character varying | 128 | — | — | 否 | 否 | — | 预约提醒 |
| 102 | `cancel_method_code` | character varying | 64 | — | — | 否 | 否 | — | 取消方式代码 |
| 103 | `cancel_method_no` | character varying | 64 | — | — | 否 | 否 | — | 取消方式编码-冗 |
| 104 | `cancel_method_name` | character varying | 128 | — | — | 否 | 否 | — | 取消方式名称-冗 |
| 105 | `canceling_operator_id` | character varying | 64 | — | — | 否 | 否 | — | 取消操作员标识 |
| 106 | `canceling_operator_no` | character varying | 64 | — | — | 否 | 否 | — | 取消操作员编码-冗 |
| 107 | `canceling_operator_name` | character varying | 128 | — | — | 否 | 否 | — | 取消操作员名称-冗 |
| 108 | `canceled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 取消日期时间 |
| 109 | `cancel_reason` | character varying | 256 | — | — | 否 | 否 | — | 取消原因 |
| 110 | `biz_resource_no` | character varying | 64 | — | — | 否 | 否 | — | 业务资源编号 |
| 111 | `appointment_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 预约流水号 |
| 112 | `ess_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊科目服务类别代理键 |
| 113 | `ess_category_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊科目服务类别标识 |
| 114 | `ess_category_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊科目服务类别编码 |
| 115 | `ess_category_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊科目服务类别名称 |
| 116 | `schedule_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 排班医生标识 |
| 117 | `schedule_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 排班医生编码-冗 |
| 118 | `schedule_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 排班医生名称-冗 |
| 119 | `union_company_no` | character varying | 64 | — | — | 否 | 否 | — | 共同体单位编码-冗 |
| 120 | `union_company_name` | character varying | 128 | — | — | 否 | 否 | — | 共同体单位名称-冗 |
| 121 | `union_province_name` | character varying | 64 | — | — | 否 | 否 | — | 共同体所属省-冗 |
| 122 | `union_city_name` | character varying | 64 | — | — | 否 | 否 | — | 共同体所属市-冗 |
| 123 | `union_county_name` | character varying | 64 | — | — | 否 | 否 | — | 共同体所属区-冗 |
| 124 | `appointment_break_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预约爽约标志 |
| 125 | `registered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 就诊登记日期时间 |
| 126 | `enc_free_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊免费方式代码 |
| 127 | `enc_free_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊免费方式编码-冗 |
| 128 | `enc_free_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊免费方式名称-冗 |
| 129 | `encounter_charge_status` | character varying | 64 | — | — | 否 | 否 | — | 就诊收费状态 |
| 130 | `encounter_charge_status_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊收费状态编码-冗 |
| 131 | `encounter_charge_status_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊收费状态名称-冗 |
| 132 | `enc_lag_pay_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊后付费标志 |
| 133 | `registering_operator_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记操作员标识 |
| 134 | `registering_operator_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记操作员编码-冗 |
| 135 | `registering_operator_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊登记操作员名称-冗 |
| 136 | `additional_number_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加号标志 |
| 137 | `registered_expired_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 登记失效日期时间 |
| 138 | `visit_location` | character varying | 256 | — | — | 否 | 否 | — | 就诊位置 |
| 139 | `free_charge_reason` | character varying | 256 | — | — | 否 | 否 | — | 免费挂号原因 |
| 140 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 姓名 |
| 141 | `contact_name` | character varying | 128 | — | — | 否 | 否 | — | 联系人姓名 |
| 142 | `age_segment_code` | character varying | 64 | — | — | 否 | 否 | — | 年龄分段代码 |
| 143 | `age_segment_desc` | character varying | 64 | — | — | 否 | 否 | — | 年龄分段说明 |
| 144 | `nationality_code` | character varying | 64 | — | — | 否 | 否 | — | 国籍代码 |
| 145 | `nationality_no` | character varying | 64 | — | — | 否 | 否 | — | 国籍编码-冗 |
| 146 | `nationality_name` | character varying | 128 | — | — | 否 | 否 | — | 国籍名称-冗 |
| 147 | `nation_code` | character varying | 64 | — | — | 否 | 否 | — | 民族代码 |
| 148 | `nation_no` | character varying | 64 | — | — | 否 | 否 | — | 民族编码-冗 |
| 149 | `nation_name` | character varying | 128 | — | — | 否 | 否 | — | 民族名称-冗 |
| 150 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理健 |
| 151 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码 |
| 152 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 153 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称 |
| 154 | `telephone_no` | character varying | 64 | — | — | 否 | 否 | — | 电话号码 |
| 155 | `addr_country_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-国家代码 |
| 156 | `addr_country_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-国家编码-冗 |
| 157 | `addr_country_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-国家名称-冗 |
| 158 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省(自治区、直辖市)代理键 |
| 159 | `addr_province_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)代码 |
| 160 | `addr_province_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)编码-冗 |
| 161 | `addr_province_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)名称-冗 |
| 162 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市(地区、州)代理键 |
| 163 | `addr_city_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-市(地区、州)代码 |
| 164 | `addr_city_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-市(地区、州)编码-冗 |
| 165 | `addr_city_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-市(地区、州)名称-冗 |
| 166 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县(区)代理键 |
| 167 | `addr_county_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-县(区)代码 |
| 168 | `addr_county_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-县(区)编码-冗 |
| 169 | `addr_county_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-县(区)名称-冗 |
| 170 | `addr_town_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)代码 |
| 171 | `addr_town_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)编码-冗 |
| 172 | `addr_town_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)名称-冗 |
| 173 | `addr_village` | character varying | 128 | — | — | 否 | 否 | — | 地址-村(街、路、弄等) |
| 174 | `addr_house_no` | character varying | 128 | — | — | 否 | 否 | — | 地址-门牌号码 |
| 175 | `addr_detail` | character varying | 256 | — | — | 否 | 否 | — | 详细地址 |
| 176 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 177 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 178 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 179 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 180 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid |
| 181 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 182 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 183 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 184 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 |
| 185 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 186 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 187 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 188 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保分类代理键 |
| 189 | `medinsur_category_id` | character varying | 64 | — | — | 否 | 否 | — | 医保分类标识 |
| 190 | `medinsur_category_no` | character varying | 64 | — | — | 否 | 否 | — | 医保分类编码 |
| 191 | `medinsur_category_name` | character varying | 64 | — | — | 否 | 否 | — | 医保分类名称 |
| 192 | `diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊断代理键 |
| 193 | `diag_code` | character varying | 256 | — | — | 否 | 否 | — | 诊断代码 |
| 194 | `diag_no` | character varying | 256 | — | — | 否 | 否 | — | 诊断编码 |
| 195 | `diag_name` | character varying | 256 | — | — | 否 | 否 | — | 诊断名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；195 列，主键 sys_soid, hosp_scope_soid, person_id, encounter_type_code, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
