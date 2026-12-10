# dws_oper_exec_proc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_oper_exec_proc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_手术麻醉(oper)_手术执行过程明细标签 |
| 字段数 | 184 |
| 主键 | `oper_exec_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `dbcd_donor_org_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DBCD来源器官标志 |
| 2 | `dbd_donor_org_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DBD来源器官标志 |
| 3 | `dcd_donor_org_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DCD来源器官标志 |
| 4 | `dgf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 移植物功能延迟恢复标志 |
| 5 | `donation_id` | character varying | 64 | — | — | 否 | 否 | — | 器官捐献标识 |
| 6 | `organ_id` | character varying | 64 | — | — | 否 | 否 | — | 获取器官标识 |
| 7 | `organ_txpl_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 器官移植手术标志 |
| 8 | `organ_type_code` | character varying | 64 | — | — | 否 | 否 | — | 移植器官类型代码 |
| 9 | `organ_type_name` | character varying | 128 | — | — | 否 | 否 | — | 移植器官类型名称 |
| 10 | `pnf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 原发性无功能标志 |
| 11 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 12 | `encounter_type_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型标识 |
| 13 | `general_anes_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全麻手术标志 |
| 14 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构范围SOID，主键组成部分 |
| 15 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID，主键组成部分 |
| 16 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键，→dim_hospital |
| 17 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 18 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 机构SOID |
| 19 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 删除标志 |
| 20 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 21 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统 |
| 22 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 多机构-系统来源 |
| 23 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 24 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 25 | `oper_exec_id` | character varying | 64 | — | — | 是 | 是 | — | 手术执行标识，业务主键 |
| 26 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识，业务主键，关联DWS_INP_ENCOUNTER_D |
| 27 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 28 | `outp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊病历号码 |
| 29 | `inp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 住院病历号码 |
| 30 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键，→dim_encounter_type |
| 31 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 32 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 33 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称 |
| 34 | `admiss_times` | numeric | — | 19 | 0 | 否 | 否 | — | 入院次数 |
| 35 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 源就诊标识 |
| 36 | `oper_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术科室代理键，→dim_dept |
| 37 | `oper_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 手术科室编码 |
| 38 | `oper_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 手术科室名称 |
| 39 | `prescribing_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立科室代理键，→dim_dept |
| 40 | `prescribing_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 开立科室编码 |
| 41 | `prescribing_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 开立科室名称 |
| 42 | `prescribing_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立病区代理键，→dim_ward |
| 43 | `prescribing_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 开立病区编码 |
| 44 | `prescribing_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 开立病区名称 |
| 45 | `anes_exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉执行科室代理键，→dim_dept |
| 46 | `anes_exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉执行科室编码 |
| 47 | `anes_exec_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉执行科室名称 |
| 48 | `surgeon_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主刀医生代理键，→dim_doctor |
| 49 | `surgeon_no` | character varying | 64 | — | — | 否 | 否 | — | 主刀医生编码 |
| 50 | `surgeon_name` | character varying | 64 | — | — | 否 | 否 | — | 主刀医生名称 |
| 51 | `oper_assistant1_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医生I助代理键，→dim_doctor |
| 52 | `oper_assistant1_no` | character varying | 64 | — | — | 否 | 否 | — | 手术医生I助编码 |
| 53 | `oper_assistant1_name` | character varying | 64 | — | — | 否 | 否 | — | 手术医生I助名称 |
| 54 | `oper_assistant2_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医生II助代理键，→dim_doctor |
| 55 | `oper_assistant2_no` | character varying | 64 | — | — | 否 | 否 | — | 手术医生II助编码 |
| 56 | `oper_assistant2_name` | character varying | 64 | — | — | 否 | 否 | — | 手术医生II助名称 |
| 57 | `instructor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 指导医生代理键，→dim_doctor |
| 58 | `instructor_no` | character varying | 64 | — | — | 否 | 否 | — | 指导医生编码 |
| 59 | `instructor_name` | character varying | 64 | — | — | 否 | 否 | — | 指导医生名称 |
| 60 | `prescribing_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立医生代理键，→dim_doctor |
| 61 | `prescribing_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 开立医生编码 |
| 62 | `prescribing_doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 开立医生名称 |
| 63 | `anesthesiologist_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生代理键，→dim_doctor |
| 64 | `anesthesiologist_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生编码 |
| 65 | `anesthesiologist_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生名称 |
| 66 | `anes_assistant1_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生I助代理键，→dim_doctor |
| 67 | `anes_assistant1_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生I助编码 |
| 68 | `anes_assistant1_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生I助名称 |
| 69 | `anes_assistant2_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生II助代理键，→dim_doctor |
| 70 | `anes_assistant2_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生II助编码 |
| 71 | `anes_assistant2_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生II助名称 |
| 72 | `instrument_nurse_key` | numeric | — | 19 | 0 | 否 | 否 | — | 器械护士代理键，→dim_doctor |
| 73 | `instrument_nurse_no` | character varying | 64 | — | — | 否 | 否 | — | 器械护士编码 |
| 74 | `instrument_nurse_name` | character varying | 64 | — | — | 否 | 否 | — | 器械护士名称 |
| 75 | `circuit_nurse_key` | numeric | — | 19 | 0 | 否 | 否 | — | 巡台护士代理键，→dim_doctor |
| 76 | `circuit_nurse_no` | character varying | 64 | — | — | 否 | 否 | — | 巡台护士编码 |
| 77 | `circuit_nurse_name` | character varying | 64 | — | — | 否 | 否 | — | 巡台护士名称 |
| 78 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术代理键，→dim_oper |
| 79 | `oper_no` | character varying | 64 | — | — | 否 | 否 | — | 手术编码 |
| 80 | `oper_name` | character varying | 512 | — | — | 否 | 否 | — | 手术名称 |
| 81 | `oper_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术级别代理键，→dim_oper_grade |
| 82 | `oper_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 手术级别代码 |
| 83 | `oper_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 手术级别名称 |
| 84 | `oper_incision_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 切口等级代理键，→dim_incision_grade |
| 85 | `oper_incision_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 切口等级编码 |
| 86 | `oper_incision_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 切口等级名称 |
| 87 | `healing_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 切口愈合等级代理键，→dim_healing_grade |
| 88 | `healing_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 切口愈合等级编码 |
| 89 | `healing_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 切口愈合等级名称 |
| 90 | `oper_site_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术部位代理键，→dim_oper_site |
| 91 | `oper_site_no` | character varying | 64 | — | — | 否 | 否 | — | 手术部位编码 |
| 92 | `oper_site_name` | character varying | 64 | — | — | 否 | 否 | — | 手术部位名称 |
| 93 | `oper_pos_code` | character varying | 64 | — | — | 否 | 否 | — | 手术体位代码 |
| 94 | `oper_pos_name` | character varying | 64 | — | — | 否 | 否 | — | 手术体位名称 |
| 95 | `oper_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术分类代理键，→dim_oper_type |
| 96 | `oper_type_no` | character varying | 64 | — | — | 否 | 否 | — | 手术分类编码 |
| 97 | `oper_type_name` | character varying | 64 | — | — | 否 | 否 | — | 手术分类名称 |
| 98 | `anes_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉方式代理键，→dim_anes |
| 99 | `anes_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉方式代码 |
| 100 | `anes_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉方式名称 |
| 101 | `pre_oper_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 术前诊断代理键，→dim_diag |
| 102 | `pre_oper_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 术前诊断编码 |
| 103 | `pre_oper_diag_name` | character varying | 64 | — | — | 否 | 否 | — | 术前诊断名称 |
| 104 | `post_oper_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 术后诊断代理键，→dim_diag |
| 105 | `post_oper_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 术后诊断编码 |
| 106 | `post_oper_diag_name` | character varying | 64 | — | — | 否 | 否 | — | 术后诊断名称 |
| 107 | `post_oper_destination_code` | character varying | 64 | — | — | 否 | 否 | — | 术后去向代码 |
| 108 | `post_oper_destination_no` | character varying | 64 | — | — | 否 | 否 | — | 术后去向编码 |
| 109 | `post_oper_destination_name` | character varying | 64 | — | — | 否 | 否 | — | 术后去向名称 |
| 110 | `oper_plan_type_code` | character varying | 64 | — | — | 否 | 否 | — | 手术时限类型代码 |
| 111 | `oper_plan_type_no` | character varying | 64 | — | — | 否 | 否 | — | 手术时限类型编码 |
| 112 | `oper_plan_type_name` | character varying | 64 | — | — | 否 | 否 | — | 手术时限类型说明 |
| 113 | `oper_status_code` | character varying | 64 | — | — | 否 | 否 | — | 手术状态 |
| 114 | `oper_plan_status` | character varying | 64 | — | — | 否 | 否 | — | 手术安排记录状态 |
| 115 | `bed_service_id` | character varying | 64 | — | — | 否 | 否 | — | 床位服务标识 |
| 116 | `bed_service_no` | character varying | 64 | — | — | 否 | 否 | — | 床位服务编码 |
| 117 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床位编号 |
| 118 | `cli_order_item_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱项标识 |
| 119 | `oper_applied_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术申请时间 |
| 120 | `oper_scheduled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术安排时间 |
| 121 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 122 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间，★统计时间 |
| 123 | `anes_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉开始时间 |
| 124 | `anes_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉结束时间 |
| 125 | `oper_start_at_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间(精确到秒) |
| 126 | `oper_count` | numeric | — | 19 | 0 | 否 | 否 | — | 手术台次 |
| 127 | `oper_room_no` | character varying | 64 | — | — | 否 | 否 | — | 手术房间 |
| 128 | `oper_serial_number` | numeric | — | 4 | 0 | 否 | 否 | — | 手术序号 |
| 129 | `oper_times` | numeric | — | 19 | 0 | 否 | 否 | — | 手术次数 |
| 130 | `pre_oper_inp_days_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 术前住院天数 |
| 131 | `oper_waiting_time` | numeric | — | 19 | 0 | 否 | 否 | — | 接台时间(分钟)，本次手术与上次手术时间差 |
| 132 | `post_oper_condition_desc` | character varying | 512 | — | — | 否 | 否 | — | 手术后情况描述 |
| 133 | `pre_oper_spec_cond_desc` | character varying | 1024 | — | — | 否 | 否 | — | 术前特殊情况 |
| 134 | `fasting_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前禁食标志 |
| 135 | `oper_amount` | numeric | — | 19 | 4 | 否 | 否 | — | 手术费用 |
| 136 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 137 | `oper_anes_same_doc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术麻醉同一医师标志，同一时间内手术麻醉医师为同一人 |
| 138 | `oper_scheduled_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 择期手术标志，1=是 |
| 139 | `day_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术标志，1=是 |
| 140 | `on_time_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 准时开台标志，1=是 |
| 141 | `not_on_time_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 未准时开台标志，1=是 |
| 142 | `first_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首台手术标志，1=是 |
| 143 | `add_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临时新增手术标志，1=是 |
| 144 | `cancel_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临时取消手术标志，1=是 |
| 145 | `major_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重大手术标志，1=是 |
| 146 | `mini_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 微创手术标志，1=是 |
| 147 | `back_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重返手术标志，1=是 |
| 148 | `planned_reoperation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 计划再手术标志，1=是 |
| 149 | `unplanned_reoperation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划再次手术标志，1=是 |
| 150 | `oper_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术并发症标志，1=是 |
| 151 | `infected_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染标志，1=是 |
| 152 | `oper_success_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术成功标志，1=是 |
| 153 | `icu_plan_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 计划转入ICU标志，1=是 |
| 154 | `blood_preparation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 需备血标志，1=是 |
| 155 | `autologous_blood_trans_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自体血回输标志，1=是 |
| 156 | `use_antibiotics_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用抗菌药物标志，1=是 |
| 157 | `death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 死亡标志，1=是 |
| 158 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志，1=是 |
| 159 | `oper_approach_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床路径手术标志，1=是 |
| 160 | `delay_finish_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 延迟结束手术标志，1=是 |
| 161 | `armymen_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 军人标志，1=是 |
| 162 | `workday_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 工作日标志，1=是 |
| 163 | `oper_apply_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术申请标志，1=是 |
| 164 | `unplanned_endotra_intubat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划二次气管插管，1=是 |
| 165 | `anes_in24_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉后24小时内死亡，1=是 |
| 166 | `anes_in24_cardiacarrest_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉后24小时内心跳骤停，1=是 |
| 167 | `anes_crit_allergy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉期间严重过敏反应标志，1=是 |
| 168 | `crit_allergy_epinephrine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重过敏反应后使用肾上腺素，1=是 |
| 169 | `vc_complication_over72_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 椎管内麻醉后严重神经并发症>72h，1=是 |
| 170 | `cvp_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中心静脉穿刺严重并发症，1=是 |
| 171 | `ei_hoarseness_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全麻拔管后声音嘶哑，1=是 |
| 172 | `anes_new_coma_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉后新发昏迷，1=是 |
| 173 | `anes_surg_cancel_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉开始后手术取消，1=是 |
| 174 | `oper_grade1_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一级手术标志，1=是 |
| 175 | `oper_grade2_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 二级手术标志，1=是 |
| 176 | `oper_grade3_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级手术标志，1=是 |
| 177 | `oper_grade4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级手术标志，1=是 |
| 178 | `airt_conversion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 人工智能辅助手术中转标志 |
| 179 | `airt_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 人工智能辅助治疗标志 |
| 180 | `intraop_device_ae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中设备不良事件标志 |
| 181 | `major_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重大并发症标志 |
| 182 | `oper_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 手术科室标识 |
| 183 | `oper_duration_minutes` | numeric | — | 19 | 4 | 否 | 否 | — | 手术时长分钟数 |
| 184 | `preop_prep_duration_minutes` | numeric | — | 19 | 4 | 否 | 否 | — | 术前准备时长分钟数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；184 列，主键 oper_exec_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
