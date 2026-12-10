# dws_oper_all_proc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_oper_all_proc_d` |
| 对象类型 | TABLE |
| 表注释 | DWS手术全流程信息 |
| 字段数 | 306 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `encounter_id`, `oper_exec_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 5 | `oper_exec_id` | character varying | 64 | — | — | 是 | 是 | — | 手术执行记录标识 |
| 6 | `cli_order_item_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱项标识 |
| 7 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识 |
| 8 | `hospitalization_times` | character varying | 64 | — | — | 否 | 否 | — | 住院次数 |
| 9 | `biz_role_id` | character varying | 64 | — | — | 否 | 否 | — | 业务角色标识 |
| 10 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 11 | `full_name` | character varying | 64 | — | — | 否 | 否 | — | 姓名 |
| 12 | `birth_date` | date | — | — | — | 否 | 否 | — | 出生日期 |
| 13 | `age` | character varying | 64 | — | — | 否 | 否 | — | 年龄 |
| 14 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 身份证件号码（默认） |
| 15 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 16 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 17 | `gender_name` | character varying | 64 | — | — | 否 | 否 | — | 性别名称 |
| 18 | `outp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊病历号码 |
| 19 | `inp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 住院病历号码 |
| 20 | `height` | character varying | 64 | — | — | 否 | 否 | — | 身高 |
| 21 | `weight` | character varying | 64 | — | — | 否 | 否 | — | 体重 |
| 22 | `abo_bld_type_code` | character varying | 64 | — | — | 否 | 否 | — | ABO血型代码 |
| 23 | `abo_bld_type_no` | character varying | 64 | — | — | 否 | 否 | — | ABO血型编码 |
| 24 | `abo_bld_type_name` | character varying | 64 | — | — | 否 | 否 | — | ABO血型名称 |
| 25 | `rh_bld_type_code` | character varying | 64 | — | — | 否 | 否 | — | RH血型代码 |
| 26 | `rh_bld_type_no` | character varying | 64 | — | — | 否 | 否 | — | RH血型编码 |
| 27 | `rh_bld_type_name` | character varying | 64 | — | — | 否 | 否 | — | RH血型名称 |
| 28 | `prescribing_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立医生代理键 |
| 29 | `prescribing_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 开立医生编码 |
| 30 | `prescribing_doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 开立医生名称 |
| 31 | `prescribing_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立科室标识 |
| 32 | `prescribing_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 开立科室编码 |
| 33 | `prescribing_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 开立科室名称 |
| 34 | `prescribing_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立病区标识 |
| 35 | `prescribing_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 开立病区编码 |
| 36 | `prescribing_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 开立病区名称 |
| 37 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 开立日期时间 |
| 38 | `bed_service_id` | character varying | 64 | — | — | 否 | 否 | — | 床位服务标识(源自INPATIENT_BED_SERVICE) |
| 39 | `bed_service_no` | character varying | 64 | — | — | 否 | 否 | — | 床位服务编码 |
| 40 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床位编号 |
| 41 | `pre_oper_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 术前诊断代理键 |
| 42 | `pre_oper_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 术前诊断编码 |
| 43 | `pre_oper_diag_name` | character varying | 64 | — | — | 否 | 否 | — | 术前诊断名称 |
| 44 | `post_oper_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 术后诊断代理键 |
| 45 | `post_oper_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 术后诊断编码 |
| 46 | `post_oper_diag_name` | character varying | 64 | — | — | 否 | 否 | — | 术后诊断名称 |
| 47 | `surgical_anesthesia_no` | character varying | 64 | — | — | 否 | 否 | — | 拟施手术编码 |
| 48 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术代理键 |
| 49 | `oper_no` | character varying | 64 | — | — | 否 | 否 | — | 手术编码 |
| 50 | `oper_name` | character varying | 64 | — | — | 否 | 否 | — | 手术名称 |
| 51 | `oper_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术科室代理键 |
| 52 | `oper_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 手术科室编码 |
| 53 | `oper_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 手术科室名称 |
| 54 | `oper_count` | numeric | — | 4 | 0 | 否 | 否 | — | 手术台次 |
| 55 | `oper_room_no` | character varying | 64 | — | — | 否 | 否 | — | 手术房间 |
| 56 | `oper_coeff` | character varying | 64 | — | — | 否 | 否 | — | 手术系数 |
| 57 | `oper_coeff_desc` | character varying | 64 | — | — | 否 | 否 | — | 手术系数说明 |
| 58 | `oper_applied_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术申请时间 |
| 59 | `oper_scheduled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术安排时间 |
| 60 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 61 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 62 | `oper_time` | character varying | 64 | — | — | 否 | 否 | — | 手术工作量 |
| 63 | `anes_key` | numeric | — | 19 | 0 | 否 | 否 | — | GB: 麻醉方式代理键 |
| 64 | `anes_no` | character varying | 64 | — | — | 否 | 否 | — | GB: 麻醉方式代码 |
| 65 | `anes_name` | character varying | 64 | — | — | 否 | 否 | — | GB: 麻醉方式名称 |
| 66 | `pre_anes_prepare_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉前准备时间 |
| 67 | `pre_anes_prepare_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉前准备结束时间 |
| 68 | `anes_oprt_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉操作开始时间 |
| 69 | `anes_orpt_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉操作结束时间 |
| 70 | `anes_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉开始时间 |
| 71 | `anes_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉结束时间 |
| 72 | `anes_time` | character varying | 64 | — | — | 否 | 否 | — | 麻醉工作量 |
| 73 | `work_over_time` | character varying | 64 | — | — | 否 | 否 | — | 加班工作量 |
| 74 | `surg_prepare_pat_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 外科准备病人时间 |
| 75 | `pat_entry_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 病人入室时间 |
| 76 | `pat_exit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 病人出室时间 |
| 77 | `oper_room_entered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入手术室时间 |
| 78 | `oper_room_exited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出手术室时间 |
| 79 | `resus_room_entered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入复苏室时间 |
| 80 | `resus_room_exited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出复苏室时间 |
| 81 | `pacu_enter_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入恢复室时间 |
| 82 | `pacu_exit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出恢复室时间 |
| 83 | `tpv_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 三方核查时间 |
| 84 | `iv_drip_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 开放点滴 |
| 85 | `incision_close_at` | character varying | 64 | — | — | 否 | 否 | — | 关伤口 |
| 86 | `prep_room_enter_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入准备室 |
| 87 | `anes_asa_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉ASA分级代理健 |
| 88 | `anes_asa_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉ASA分级编码 |
| 89 | `anes_asa_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉ASA分级名称 |
| 90 | `oper_doctor` | character varying | 64 | — | — | 否 | 否 | — | 手术医生（多个逗号分隔） |
| 91 | `anes_doctor` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生（多个逗号分隔） |
| 92 | `instrument_nurse` | character varying | 64 | — | — | 否 | 否 | — | 器械护士（多个逗号分隔） |
| 93 | `circuit_nurse` | character varying | 64 | — | — | 否 | 否 | — | 巡回护士（多个逗号分隔） |
| 94 | `oper_scheduled_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 择期手术标志 |
| 95 | `day_oper_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 日间手术标志 |
| 96 | `emerg_oper_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 急诊手术标志 |
| 97 | `successful_rescue_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 抢救标志 |
| 98 | `surgeon_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主刀医生代码 |
| 99 | `surgeon_no` | character varying | 64 | — | — | 否 | 否 | — | 主刀医生编码 |
| 100 | `surgeon_name` | character varying | 64 | — | — | 否 | 否 | — | 主刀医生名称 |
| 101 | `surgeon_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 主刀开始工作时间 |
| 102 | `surgeon_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 主刀结束工作时间 |
| 103 | `surgeon_time` | character varying | 64 | — | — | 否 | 否 | — | 主刀工作量 |
| 104 | `oper_assistant1_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医生 I 助代理键 |
| 105 | `oper_assistant1_no` | character varying | 64 | — | — | 否 | 否 | — | 手术医生 I 助编码 |
| 106 | `oper_assistant1_name` | character varying | 64 | — | — | 否 | 否 | — | 手术医生 I 助名称 |
| 107 | `oper_assistant2_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医生 II 助代理键 |
| 108 | `oper_assistant2_no` | character varying | 64 | — | — | 否 | 否 | — | 手术医生 II 助编码 |
| 109 | `oper_assistant2_name` | character varying | 64 | — | — | 否 | 否 | — | 手术医生 II 助名称 |
| 110 | `oper_assistant3_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医生 Ⅲ 助代理键 |
| 111 | `oper_assistant3_no` | character varying | 64 | — | — | 否 | 否 | — | 手术医生 Ⅲ 助编码 |
| 112 | `oper_assistant3_name` | character varying | 64 | — | — | 否 | 否 | — | 手术医生 Ⅲ 助名称 |
| 113 | `oper_assistant4_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医生 Ⅳ 助代理键 |
| 114 | `oper_assistant4_no` | character varying | 64 | — | — | 否 | 否 | — | 手术医生 Ⅳ 助编码 |
| 115 | `oper_assistant4_name` | character varying | 64 | — | — | 否 | 否 | — | 手术医生 Ⅳ 助名称 |
| 116 | `anesthesiologist_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生代理键 |
| 117 | `anesthesiologist_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生编码 |
| 118 | `anesthesiologist_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生名称 |
| 119 | `anesthesiologist_start_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生开始工作时间 |
| 120 | `anesthesiologist_end_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生结束工作时间 |
| 121 | `anesthesiologist_time` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生工作量 |
| 122 | `anesthesiologist2_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生2代理键 |
| 123 | `anesthesiologist2_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生2编码 |
| 124 | `anesthesiologist2_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生2名称 |
| 125 | `anesthesiologist2_start_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生2开始工作时间 |
| 126 | `anesthesiologist2_end_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生2结束工作时间 |
| 127 | `anesthesiologist2_time` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生2工作量 |
| 128 | `anesthesiologist3_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生3名称 |
| 129 | `anesthesiologist3_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生3代理键 |
| 130 | `anesthesiologist3_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生3编码 |
| 131 | `anesthesiologist3_start_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生3开始工作时间 |
| 132 | `anesthesiologist3_end_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生3结束工作时间 |
| 133 | `anesthesiologist3_time` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生3工作量 |
| 134 | `anesthesiologist4_start_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生4开始工作时间 |
| 135 | `anesthesiologist4_end_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生4结束工作时间 |
| 136 | `anesthesiologist4_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生4代理键 |
| 137 | `anesthesiologist4_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生4编码 |
| 138 | `anesthesiologist4_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生4名称 |
| 139 | `anesthesiologist4_time` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生4工作量 |
| 140 | `anes_assistant1_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生 I 助代理键 |
| 141 | `anes_assistant1_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 I 助编码 |
| 142 | `anes_assistant1_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 I 助名称 |
| 143 | `anes_assistant1_start_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 I 助开始工作时间 |
| 144 | `anes_assistant1_end_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 I 助结束工作时间 |
| 145 | `anes_assistant1_time` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 I 助工作量 |
| 146 | `anes_assistant2_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生 II 助代理键 |
| 147 | `anes_assistant2_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 II 助编码 |
| 148 | `anes_assistant2_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 II 助名称 |
| 149 | `anes_assistant2_start_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 II 助开始工作时间 |
| 150 | `anes_assistant2_end_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 II 助结束工作时间 |
| 151 | `anes_assistant2_time` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 II 助工作量 |
| 152 | `anes_assistant3_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生 Ⅲ 助代理键 |
| 153 | `anes_assistant3_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 Ⅲ 助编码 |
| 154 | `anes_assistant3_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 Ⅲ 助名称 |
| 155 | `anes_assistant3_start_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 Ⅲ 助开始工作时间 |
| 156 | `anes_assistant3_end_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 Ⅲ 助结束工作时间 |
| 157 | `anes_assistant3_time` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 Ⅲ 助工作量 |
| 158 | `anes_assistant4_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医生 Ⅳ 助代理键 |
| 159 | `anes_assistant4_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 Ⅳ 助编码 |
| 160 | `anes_assistant4_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 Ⅳ 助名称 |
| 161 | `anes_assistant4_start_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 Ⅳ 助开始工作时间 |
| 162 | `anes_assistant4_end_at` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 Ⅳ 助结束工作时间 |
| 163 | `anes_assistant4_time` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生 Ⅳ 助工作量 |
| 164 | `rep_anes_name` | character varying | 64 | — | — | 否 | 否 | — | 代看台麻醉医生 |
| 165 | `ask_for_standers` | character varying | 64 | — | — | 否 | 否 | — | 要求代看台者 |
| 166 | `instrument_nurse_key` | numeric | — | 19 | 0 | 否 | 否 | — | 器械护士代理键 |
| 167 | `instrument_nurse_no` | character varying | 64 | — | — | 否 | 否 | — | 器械护士编码 |
| 168 | `instrument_nurse_name` | character varying | 64 | — | — | 否 | 否 | — | 器械护士名称 |
| 169 | `instrument_nurse2_key` | numeric | — | 19 | 0 | 否 | 否 | — | 器械护士2代理键 |
| 170 | `instrument_nurse2_no` | character varying | 64 | — | — | 否 | 否 | — | 器械护士2编码 |
| 171 | `instrument_nurse2_name` | character varying | 64 | — | — | 否 | 否 | — | 器械护士2名称 |
| 172 | `circuit_nurse_key` | numeric | — | 19 | 0 | 否 | 否 | — | 巡台护士代理键 |
| 173 | `circuit_nurse_no` | character varying | 64 | — | — | 否 | 否 | — | 巡台护士编码 |
| 174 | `circuit_nurse_name` | character varying | 64 | — | — | 否 | 否 | — | 巡台护士名称 |
| 175 | `circuit_nurse2_key` | numeric | — | 19 | 0 | 否 | 否 | — | 巡台护士2代理键 |
| 176 | `circuit_nurse2_no` | character varying | 64 | — | — | 否 | 否 | — | 巡台护士2编码 |
| 177 | `circuit_nurse2_name` | character varying | 64 | — | — | 否 | 否 | — | 巡台护士2名称 |
| 178 | `oper_site_no` | character varying | 64 | — | — | 否 | 否 | — | 手术部位编码 |
| 179 | `oper_site_name` | character varying | 64 | — | — | 否 | 否 | — | 手术部位名称 |
| 180 | `oper_site_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术部位代理键 |
| 181 | `oper_pos_code` | character varying | 64 | — | — | 否 | 否 | — | 手术体位代码 |
| 182 | `oper_pos_name` | character varying | 64 | — | — | 否 | 否 | — | 手术体位名称 |
| 183 | `oper_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术级别代理键 |
| 184 | `oper_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 手术级别代码 |
| 185 | `oper_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 手术级别名称 |
| 186 | `oper_incision_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 切口等级代理键 |
| 187 | `oper_incision_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 切口等级编码 |
| 188 | `oper_incision_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 切口等级名称 |
| 189 | `oper_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术分类代理键 |
| 190 | `oper_type_no` | character varying | 64 | — | — | 否 | 否 | — | 手术分类编码 |
| 191 | `oper_type_name` | character varying | 64 | — | — | 否 | 否 | — | 手术分类名称 |
| 192 | `oper_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术类型代理键（门诊住院） |
| 193 | `oper_category_no` | character varying | 64 | — | — | 否 | 否 | — | 手术分类编码（门诊住院） |
| 194 | `oper_category_name` | character varying | 64 | — | — | 否 | 否 | — | 手术分类名称（门诊住院） |
| 195 | `fasting_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 术前禁食 |
| 196 | `pre_oper_spec_cond_desc` | character varying | 64 | — | — | 否 | 否 | — | 术前特殊情况 |
| 197 | `oper_success_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 手术成功标志 |
| 198 | `post_oper_destination_code` | character varying | 64 | — | — | 否 | 否 | — | 术后去向代码 |
| 199 | `post_oper_destination_no` | character varying | 64 | — | — | 否 | 否 | — | 术后去向编码 |
| 200 | `post_oper_destination_name` | character varying | 64 | — | — | 否 | 否 | — | 术后去向名称 |
| 201 | `instructor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 指导医生代理键 |
| 202 | `instructor_no` | character varying | 64 | — | — | 否 | 否 | — | 指导医生编码 |
| 203 | `instructor_name` | character varying | 64 | — | — | 否 | 否 | — | 指导医生名称 |
| 204 | `anes_exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉执行科室代理键 |
| 205 | `anes_exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉执行科室编码 |
| 206 | `anes_exec_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉执行科室名称 |
| 207 | `oper_plan_status` | character varying | 64 | — | — | 否 | 否 | — | 手术安排记录状态 |
| 208 | `post_oper_condition_desc` | character varying | 64 | — | — | 否 | 否 | — | 手术后情况描述 |
| 209 | `oper_status_code` | character varying | 64 | — | — | 否 | 否 | — | 手术状态 |
| 210 | `healing_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 愈合等级代理健 |
| 211 | `healing_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 愈合等级编码 |
| 212 | `healing_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 愈合等级名称 |
| 213 | `oper_plan_type_code` | character varying | 64 | — | — | 否 | 否 | — | 手术时限类型代码 |
| 214 | `oper_plan_type_no` | character varying | 64 | — | — | 否 | 否 | — | 手术时限类型编码 |
| 215 | `oper_plan_type_name` | character varying | 64 | — | — | 否 | 否 | — | 手术时限类型说明 |
| 216 | `back_oper_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 重返手术标志 |
| 217 | `use_antibiotics_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 使用抗菌药物标志 |
| 218 | `oper_approach_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 临床路径手术标志 |
| 219 | `planned_reoperation_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 计划再手术标志 |
| 220 | `blood_preparation_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 需备血标志 |
| 221 | `autologous_blood_trans_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 是否自体血回输标志 |
| 222 | `infected_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 感染标志 |
| 223 | `unplanned_reoperation_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划再次手术标志 |
| 224 | `major_oper_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 重大手术标志 |
| 225 | `icu_plan_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 计划转入ICU标志 |
| 226 | `unplanned_endotra_intubat_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划二次气管插管 |
| 227 | `anes_in24_death_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉开始后 24小时内死亡 |
| 228 | `anes_in24_cardiacarrest_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉开始后 24小时内心跳骤停 |
| 229 | `anes_crit_allergy_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉期间严重过敏反应发生标志 |
| 230 | `crit_allergy_epinephrine_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 严重过敏反应后是否使用肾上腺素 |
| 231 | `vc_complication_over72_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 椎管内麻醉后严重神经并发症并持续超过72 小时标志 |
| 232 | `cvp_complication_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 中心静脉穿刺严重并发症发生标志 |
| 233 | `ei_hoarseness_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 全麻气管插管拔管后声音嘶哑发生标志 |
| 234 | `anes_new_coma_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉后新发昏迷 发 生 标 志 |
| 235 | `anes_surg_cancel_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉开始后手术取消标志 |
| 236 | `death_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 死亡标志 |
| 237 | `on_time_oper_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 准时开台标志 |
| 238 | `delay_finish_oper_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 延迟结束手术标志 |
| 239 | `oper_waiting_time` | numeric | — | 19 | 0 | 否 | 否 | — | 接台时间(本次手术与上次手术时间差) |
| 240 | `number_of_operations` | numeric | — | 19 | 0 | 否 | 否 | — | 本次住院手术次数 |
| 241 | `disc_status` | character varying | 64 | — | — | 否 | 否 | — | 出院患者状态 |
| 242 | `bleed_vol` | character varying | 64 | — | — | 否 | 否 | — | 出血量 |
| 243 | `urine_vol` | character varying | 64 | — | — | 否 | 否 | — | 尿量 |
| 244 | `total_out_vol` | character varying | 64 | — | — | 否 | 否 | — | 总出量 |
| 245 | `total_input_vol` | character varying | 64 | — | — | 否 | 否 | — | 总入量 |
| 246 | `real_in_vol` | character varying | 64 | — | — | 否 | 否 | — | 实入量 |
| 247 | `infusion_vol` | character varying | 64 | — | — | 否 | 否 | — | 输液量 |
| 248 | `blood_transfusion_vol` | character varying | 64 | — | — | 否 | 否 | — | 输血量 |
| 249 | `oper_queryway_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术查询路径代理键（补录手术查询、住院手术查询、门诊手术查询、其他查询） |
| 250 | `oper_queryway_no` | character varying | 64 | — | — | 否 | 否 | — | 手术查询路径编码（补录手术查询、住院手术查询、门诊手术查询、其他查询） |
| 251 | `oper_queryway_name` | character varying | 64 | — | — | 否 | 否 | — | 手术查询路径名称（补录手术查询、住院手术查询、门诊手术查询、其他查询） |
| 252 | `oper_time2` | character varying | 64 | — | — | 否 | 否 | — | 手术工作量（分钟手术时长） |
| 253 | `anes_time2` | character varying | 64 | — | — | 否 | 否 | — | 麻醉工作量（分钟麻醉时长） |
| 254 | `verification_time` | numeric | — | 19 | 0 | 否 | 否 | — | 等待三方核查时间（病人入室-三方核查） |
| 255 | `ao_waittime` | numeric | — | 19 | 0 | 否 | 否 | — | 外科手术准备时间（麻醉结束-手术开始时间差） |
| 256 | `oper_link_time` | numeric | — | 19 | 0 | 否 | 否 | — | 手术衔接时间（出室时间-入室时间差） |
| 257 | `third_party_check_time` | numeric | — | 19 | 0 | 否 | 否 | — | 等待手术医生核查时间(三方核查-开放点滴) |
| 258 | `anes_prepare_time` | numeric | — | 19 | 0 | 否 | 否 | — | 等待麻醉时间(麻醉操作开始-三方核查) |
| 259 | `anes_oper_time` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉操作时间(麻醉操作结束-麻醉操作开始) |
| 260 | `anes_total_time` | numeric | — | 19 | 0 | 否 | 否 | — | 总麻醉工作时间(麻醉结束时间-麻醉开始时间) |
| 261 | `oper_prepare_time` | numeric | — | 19 | 0 | 否 | 否 | — | 等待外科医生手术时间(手术开始-外科准备病人) |
| 262 | `leave_room_time` | numeric | — | 19 | 0 | 否 | 否 | — | 离室时间(病人出室-手术结束时间) |
| 263 | `recover_time` | numeric | — | 19 | 0 | 否 | 否 | — | 术毕恢复时间(出恢复室-手术结束) |
| 264 | `anes_desc` | character varying | 64 | — | — | 否 | 否 | — | 麻醉描述 |
| 265 | `change_operation_desc` | character varying | 64 | — | — | 否 | 否 | — | 更改手术说明 |
| 266 | `outp_surg_location` | character varying | 64 | — | — | 否 | 否 | — | 门诊手术地点 |
| 267 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 268 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 269 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除 |
| 270 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 271 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 272 | `crystalloids_vol` | character varying | 64 | — | — | 否 | 否 | — | 晶体液 |
| 273 | `colloid_vol` | character varying | 64 | — | — | 否 | 否 | — | 胶体液 |
| 274 | `self_bld_vol` | character varying | 64 | — | — | 否 | 否 | — | 自体血回输 |
| 275 | `red_cell_suspension_vol` | character varying | 64 | — | — | 否 | 否 | — | 悬浮红细胞 |
| 276 | `blood_plasma_vol` | character varying | 64 | — | — | 否 | 否 | — | 血浆 |
| 277 | `platelet_vol` | character varying | 64 | — | — | 否 | 否 | — | 血小板 |
| 278 | `full_bld_vol` | character varying | 64 | — | — | 否 | 否 | — | 全血 |
| 279 | `id2` | character varying | 64 | — | — | 否 | 否 | — | id2 |
| 280 | `e_date` | date | — | — | — | 否 | 否 | — | 手术时间 |
| 281 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 282 | `planned_oper_time` | character varying | 64 | — | — | 否 | 否 | — | 拟手术时间 |
| 283 | `hospital_name` | character varying | 64 | — | — | 否 | 否 | — | 医院名称 |
| 284 | `statistic_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 统计标志 |
| 285 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构范围SOID |
| 286 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 287 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 288 | `surgery_id` | character varying | 64 | — | — | 否 | 否 | — | 手术标识 业务主键 |
| 289 | `surgery_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 290 | `eye_side_code` | character varying | 64 | — | — | 否 | 否 | — | 眼别代码 区分左/右眼 |
| 291 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 292 | `anti_vegf_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 玻切前30天抗VEGF治疗标志 1:是,0:否 |
| 293 | `day_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术标志 1:是,0:否 |
| 294 | `dr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 糖尿病视网膜病变标志 1:是,0:否; TERM:ICD-10 H36.0 |
| 295 | `func_iol_implant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 功能性人工晶状体植入标志 1:是,0:否 |
| 296 | `fundus_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 眼底并发症标志 1:是,0:否 |
| 297 | `icl_implant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有晶体眼人工晶体植入标志 1:是,0:否 |
| 298 | `icl_reposition_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1年内人工晶体位置异常调位/取出标志 1:是,0:否 |
| 299 | `iol_disorder_reop_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 人工晶体障碍再手术标志 1:是,0:否 |
| 300 | `open_eye_trauma_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 开放性眼外伤标志 1:是,0:否; TERM:ICD-10 S05 |
| 301 | `oph_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 眼科科室标志 1:是,0:否; DICT物化:DICT_DEPT.科室 IN (眼科) |
| 302 | `pterygium_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 翼状胬肉手术标志 1:是,0:否; TERM:ICD-9-CM-3 |
| 303 | `recurrent_pterygium_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复发性翼状胬肉标志 1:是,0:否 |
| 304 | `rrd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 孔源性视网膜脱离标志 1:是,0:否; TERM:ICD-10 H33.0 |
| 305 | `vitrectomy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 玻璃体切除术标志 1:是,0:否; TERM:ICD-9-CM-3 |
| 306 | `vitrec_reop_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 玻切术后1年内再手术标志 1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；306 列，主键 sys_soid, hosp_scope_soid, encounter_id, oper_exec_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
