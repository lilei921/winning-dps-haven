# dws_od_outp_encounter_timing_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_outp_encounter_timing_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_门诊就诊时序宽表 |
| 字段数 | 58 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `register_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `register_id` | character varying | 64 | — | — | 是 | 是 | — | 挂号登记标识；数据库主键；粒度：一行一次挂号就诊时序 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid；数据库主键；粒度：一行一次挂号就诊时序 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一次挂号就诊时序 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院编码；数据库实际字段 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间；数据库实际字段 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；数据库实际字段 |
| 13 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码；数据库实际字段 |
| 14 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 门诊就诊标识；数据库实际字段 |
| 15 | `biz_role_id` | character varying | 64 | — | — | 否 | 否 | — | 业务角色标识；数据库实际字段 |
| 16 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识；数据库实际字段 |
| 17 | `full_name` | character varying | 64 | — | — | 否 | 否 | — | 患者姓名；数据库实际字段 |
| 18 | `age` | numeric | — | 19 | 0 | 否 | 否 | — | 年龄；数据库实际字段 |
| 19 | `birth_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 出生日期；数据库实际字段 |
| 20 | `register_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号科室代理键；数据库实际字段 |
| 21 | `register_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 挂号科室编码；数据库实际字段 |
| 22 | `register_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 挂号科室名称；数据库实际字段 |
| 23 | `register_doct_key` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号医生代理键；数据库实际字段 |
| 24 | `register_doct_no` | character varying | 64 | — | — | 否 | 否 | — | 挂号医生编码；数据库实际字段 |
| 25 | `register_doct_name` | character varying | 64 | — | — | 否 | 否 | — | 挂号医生名称；数据库实际字段 |
| 26 | `register_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 挂号时间；数据库实际字段 |
| 27 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键；数据库实际字段 |
| 28 | `encounter_type_no` | character varying | 16 | — | — | 否 | 否 | — | 就诊类型编码；数据库实际字段 |
| 29 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称；数据库实际字段 |
| 30 | `triage_id` | character varying | 64 | — | — | 否 | 否 | — | 分诊标识；数据库实际字段 |
| 31 | `triage_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 分诊签到时间；数据库实际字段 |
| 32 | `triage_first_call_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 分诊首次叫号时间；数据库实际字段 |
| 33 | `triage_last_call_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 分诊最后叫号时间；数据库实际字段 |
| 34 | `recipe_id` | character varying | 64 | — | — | 否 | 否 | — | 处方标识；数据库实际字段 |
| 35 | `recipe_no` | character varying | 64 | — | — | 否 | 否 | — | 处方编号；数据库实际字段 |
| 36 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后处方开立时间(结束就诊时间)；数据库实际字段 |
| 37 | `settlement_id` | character varying | 64 | — | — | 否 | 否 | — | 结算单标识；数据库实际字段 |
| 38 | `settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 缴费时间(多次缴费取第一次缴费时间)；数据库实际字段 |
| 39 | `outp_med_disp_reqn_id` | character varying | 64 | — | — | 否 | 否 | — | 门诊发药申请单标识；数据库实际字段 |
| 40 | `outp_med_disp_reqn_recipe_id` | character varying | 64 | — | — | 否 | 否 | — | 门诊发药申请处方标识；数据库实际字段 |
| 41 | `med_disp_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 患者取药签到日期；数据库实际字段 |
| 42 | `outp_med_disp_prepare_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 门诊配药日期；数据库实际字段 |
| 43 | `med_dispensed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 取药时间(多次取药取第一次取药时间)；数据库实际字段 |
| 44 | `medtech_rpt_id` | character varying | 64 | — | — | 否 | 否 | — | 医技报告标识；数据库实际字段 |
| 45 | `ris_apply_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 患者检查申请时间；数据库实际字段 |
| 46 | `ris_inspection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 患者检查时间(多次检查取第一次检查时间)；数据库实际字段 |
| 47 | `ris_public_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检查报告发布时间；数据库实际字段 |
| 48 | `outp_med_disp_req_id` | character varying | 64 | — | — | 否 | 否 | — | 门诊发药申请标识；数据库实际字段 |
| 49 | `med_disp_req_recipe_id` | character varying | 64 | — | — | 否 | 否 | — | 药品发药申请处方标识；数据库实际字段 |
| 50 | `apnt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预约患者标志；1:是,0:否 |
| 51 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志；1:是,0:否 |
| 52 | `visited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 接诊日期时间；数据库实际字段 |
| 53 | `visited_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 当前接诊医生标识；数据库实际字段 |
| 54 | `scheduled_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊(挂号)医生标识；数据库实际字段 |
| 55 | `expert_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 专家标志；1:是,0:否 |
| 56 | `internet_appointment_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 互联网预约标志；1:是,0:否 |
| 57 | `wait_duration_min` | numeric | — | 18 | 2 | 否 | 否 | — | 就诊等待时长(分钟)；VISITED_AT与REGISTER_AT的分钟差；在原有模型基础上扩充 |
| 58 | `appt_wait_duration_min` | numeric | — | 18 | 2 | 否 | 否 | — | 预约就诊等候时长(分钟)；预约到实际就诊的分钟差；在原有模型基础上扩充 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；58 列，主键 sys_soid, hosp_scope_soid, register_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
