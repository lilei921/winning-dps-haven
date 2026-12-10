# dws_od_oper_all_proc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_oper_all_proc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_手术操作全景宽表 |
| 字段数 | 90 |
| 主键 | `sys_soid`, `encounter_id`, `oper_exec_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识；数据库主键；粒度：一行一台手术 |
| 2 | `oper_exec_id` | character varying | 64 | — | — | 是 | 是 | — | 手术执行记录标识；数据库主键；粒度：一行一台手术 |
| 3 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | HOSP_SCOPE_SOID；数据库主键；粒度：一行一台手术 |
| 4 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一台手术 |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 6 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 7 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID；数据库实际字段 |
| 8 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳；数据库实际字段 |
| 9 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；数据库实际字段 |
| 10 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间；数据库实际字段 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；数据库实际字段 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识；数据库实际字段 |
| 15 | `hospitalization_times` | character varying | 64 | — | — | 否 | 否 | — | 住院次数；数据库实际字段 |
| 16 | `prescribing_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立医生代理键；数据库实际字段 |
| 17 | `prescribing_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 开立医生编码；数据库实际字段 |
| 18 | `prescribing_doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 开立医生名称；数据库实际字段 |
| 19 | `prescribing_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立科室标识；数据库实际字段 |
| 20 | `prescribing_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 开立科室编码；数据库实际字段 |
| 21 | `prescribing_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 开立科室名称；数据库实际字段 |
| 22 | `prescribing_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立病区标识；数据库实际字段 |
| 23 | `prescribing_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 开立病区编码；数据库实际字段 |
| 24 | `prescribing_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 开立病区名称；数据库实际字段 |
| 25 | `pre_oper_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 术前诊断代理键；数据库实际字段 |
| 26 | `pre_oper_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 术前诊断编码；数据库实际字段 |
| 27 | `pre_oper_diag_name` | character varying | 64 | — | — | 否 | 否 | — | 术前诊断名称；数据库实际字段 |
| 28 | `post_oper_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 术后诊断代理键；数据库实际字段 |
| 29 | `post_oper_diag_no` | character varying | 64 | — | — | 否 | 否 | — | 术后诊断编码；数据库实际字段 |
| 30 | `post_oper_diag_name` | character varying | 64 | — | — | 否 | 否 | — | 术后诊断名称；数据库实际字段 |
| 31 | `oper_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术科室代理键；数据库实际字段 |
| 32 | `oper_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 手术科室编码；数据库实际字段 |
| 33 | `oper_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 手术科室名称；数据库实际字段 |
| 34 | `oper_count` | numeric | — | 4 | 0 | 否 | 否 | — | 手术台次；数据库实际字段 |
| 35 | `oper_room_no` | character varying | 64 | — | — | 否 | 否 | — | 手术房间；数据库实际字段 |
| 36 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间；数据库实际字段 |
| 37 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间；数据库实际字段 |
| 38 | `oper_time` | character varying | 64 | — | — | 否 | 否 | — | 手术工作量；数据库实际字段 |
| 39 | `anes_key` | numeric | — | 19 | 0 | 否 | 否 | — | GB: 麻醉方式代理键；数据库实际字段 |
| 40 | `anes_no` | character varying | 64 | — | — | 否 | 否 | — | GB: 麻醉方式代码；数据库实际字段 |
| 41 | `anes_name` | character varying | 64 | — | — | 否 | 否 | — | GB: 麻醉方式名称；数据库实际字段 |
| 42 | `anes_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉开始时间；数据库实际字段 |
| 43 | `anes_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉结束时间；数据库实际字段 |
| 44 | `anes_time` | character varying | 64 | — | — | 否 | 否 | — | 麻醉工作量；数据库实际字段 |
| 45 | `oper_room_entered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入手术室时间；数据库实际字段 |
| 46 | `oper_room_exited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出手术室时间；数据库实际字段 |
| 47 | `anes_asa_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉ASA分级代理健；数据库实际字段 |
| 48 | `anes_asa_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉ASA分级编码；数据库实际字段 |
| 49 | `anes_asa_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉ASA分级名称；数据库实际字段 |
| 50 | `oper_doctor` | character varying | 64 | — | — | 否 | 否 | — | 手术医生（多个逗号分隔）；数据库实际字段 |
| 51 | `anes_doctor` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医生（多个逗号分隔）；数据库实际字段 |
| 52 | `day_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术标志；1:是,0:否 |
| 53 | `emerg_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊手术标志；1:是,0:否 |
| 54 | `surgeon_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主刀医生代码；数据库实际字段 |
| 55 | `surgeon_no` | character varying | 64 | — | — | 否 | 否 | — | 主刀医生编码；数据库实际字段 |
| 56 | `surgeon_name` | character varying | 64 | — | — | 否 | 否 | — | 主刀医生名称；数据库实际字段 |
| 57 | `surgeon_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 主刀开始工作时间；数据库实际字段 |
| 58 | `surgeon_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 主刀结束工作时间；数据库实际字段 |
| 59 | `surgeon_time` | character varying | 64 | — | — | 否 | 否 | — | 主刀工作量；数据库实际字段 |
| 60 | `rep_anes_name` | character varying | 64 | — | — | 否 | 否 | — | 代看台麻醉医生；数据库实际字段 |
| 61 | `oper_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术级别代理键；数据库实际字段 |
| 62 | `oper_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 手术级别代码；数据库实际字段 |
| 63 | `oper_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 手术级别名称；数据库实际字段 |
| 64 | `anes_exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉执行科室代理键；数据库实际字段 |
| 65 | `anes_exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉执行科室编码；数据库实际字段 |
| 66 | `anes_exec_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉执行科室名称；数据库实际字段 |
| 67 | `oper_plan_status` | character varying | 64 | — | — | 否 | 否 | — | 手术安排记录状态；数据库实际字段 |
| 68 | `oper_plan_type_code` | character varying | 64 | — | — | 否 | 否 | — | 手术时限类型代码；数据库实际字段 |
| 69 | `oper_plan_type_no` | character varying | 64 | — | — | 否 | 否 | — | 手术时限类型编码；数据库实际字段 |
| 70 | `oper_plan_type_name` | character varying | 64 | — | — | 否 | 否 | — | 手术时限类型说明；数据库实际字段 |
| 71 | `icu_plan_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 计划转入ICU标志；1:是,0:否 |
| 72 | `on_time_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 准时开台标志；1:是,0:否 |
| 73 | `delay_finish_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 延迟结束手术标志；1:是,0:否 |
| 74 | `oper_waiting_time` | numeric | — | 19 | 0 | 否 | 否 | — | 接台时间(本次手术与上次手术时间差)；数据库实际字段 |
| 75 | `oper_time2` | character varying | 64 | — | — | 否 | 否 | — | 手术工作量（分钟手术时长）；数据库实际字段 |
| 76 | `anes_time2` | character varying | 64 | — | — | 否 | 否 | — | 麻醉工作量（分钟麻醉时长）；数据库实际字段 |
| 77 | `verification_time` | numeric | — | 19 | 0 | 否 | 否 | — | 等待三方核查时间（病人入室-三方核查）；数据库实际字段 |
| 78 | `oper_link_time` | numeric | — | 19 | 0 | 否 | 否 | — | 手术衔接时间（出室时间-入室时间差）；数据库实际字段 |
| 79 | `anes_oper_time` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉操作时间(麻醉操作结束-麻醉操作开始)；数据库实际字段 |
| 80 | `anes_total_time` | numeric | — | 19 | 0 | 否 | 否 | — | 总麻醉工作时间(麻醉结束时间-麻醉开始时间)；数据库实际字段 |
| 81 | `e_date` | date | — | — | — | 否 | 否 | — | 手术时间；数据库实际字段 |
| 82 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键；数据库实际字段 |
| 83 | `planned_oper_time` | character varying | 64 | — | — | 否 | 否 | — | 拟手术时间；数据库实际字段 |
| 84 | `surgery_id` | character varying | 64 | — | — | 否 | 否 | — | 手术标识 业务主键；数据库实际字段 |
| 85 | `surgery_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间；数据库实际字段 |
| 86 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间；数据库实际字段 |
| 87 | `day_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术标志 1:是,0:否 |
| 88 | `oph_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 眼科科室标志 1:是,0:否; DICT物化:DICT_DEPT.科室 IN (眼科) |
| 89 | `minimally_invasive_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 微创手术标志；1:是,0:否 |
| 90 | `oper_dur_min` | numeric | — | 9 | 2 | 否 | 否 | — | 手术时长(分钟)，来源 OPER_EXEC_QCTAG_RPT.OPER_DUR_MIN |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；90 列，主键 sys_soid, encounter_id, oper_exec_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
