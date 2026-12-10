# dws_od_outp_appointment_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_outp_appointment_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_门诊预约宽表 |
| 字段数 | 53 |
| 主键 | `hosp_scope_soid`, `appointment_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `appointment_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊预约标识；数据库主键；粒度：一行一次预约 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一次预约 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一次预约 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID；数据库实际字段 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；数据库实际字段 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间；数据库实际字段 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；数据库实际字段 |
| 13 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码；数据库实际字段 |
| 14 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识；数据库实际字段 |
| 15 | `apnt_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 预约科室名称；数据库实际字段 |
| 16 | `schedule_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 预约排班医生代理键；数据库实际字段 |
| 17 | `schedule_doctor_no` | character varying | 32 | — | — | 否 | 否 | — | 预约排班医生编码；数据库实际字段 |
| 18 | `schedule_doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 预约排班医生名称；数据库实际字段 |
| 19 | `apnt_time_segment_key` | numeric | — | 19 | 0 | 否 | 否 | — | 预约时间段代理键；数据库实际字段 |
| 20 | `apnt_time_segment_no` | character varying | 32 | — | — | 否 | 否 | — | 预约时间段编码；数据库实际字段 |
| 21 | `apnt_time_segment_name` | character varying | 64 | — | — | 否 | 否 | — | 预约时间段名称；数据库实际字段 |
| 22 | `register_id` | character varying | 64 | — | — | 否 | 否 | — | 挂号标识；数据库实际字段 |
| 23 | `biz_resource_id` | character varying | 64 | — | — | 否 | 否 | — | 业务资源标识；数据库实际字段 |
| 24 | `appointment_seq_no` | character varying | 32 | — | — | 否 | 否 | — | 预约流水号；数据库实际字段 |
| 25 | `apnt_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 预约科室代理键；数据库实际字段 |
| 26 | `apnt_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 预约科室编码；数据库实际字段 |
| 27 | `init_visit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 初诊标志；1:是,0:否 |
| 28 | `apnt_expert_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预约专家标志；1:是,0:否 |
| 29 | `break_apnt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 爽约标记；1:是,0:否 |
| 30 | `break_apnt_re_apnt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 爽约后再预约标志；1:是,0:否 |
| 31 | `cancel_apnt_re_apnt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 取消预约号再预约标志；1:是,0:否 |
| 32 | `apnt_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 预约人次；数据库实际字段 |
| 33 | `cancel_apnt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 取消预约标志；1:是,0:否 |
| 34 | `appointed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 预约日期时间；数据库实际字段 |
| 35 | `apnt_channel_key` | numeric | — | 19 | 0 | 否 | 否 | — | 预约方式代理键；数据库实际字段 |
| 36 | `apnt_channel_no` | character varying | 32 | — | — | 否 | 否 | — | 预约方式编码；数据库实际字段 |
| 37 | `apnt_channel_name` | character varying | 64 | — | — | 否 | 否 | — | 预约方式名称；数据库实际字段 |
| 38 | `scheduled_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 预约就诊日期；数据库实际字段 |
| 39 | `register_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号类别代理键；数据库实际字段 |
| 40 | `allow_apnt_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 可预约数量；数据库实际字段 |
| 41 | `noon_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 午别代理键；数据库实际字段 |
| 42 | `return_visit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复诊标志；1:是,0:否 |
| 43 | `visit_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊人次；数据库实际字段 |
| 44 | `register_type_no` | character varying | 64 | — | — | 否 | 否 | — | register_type_no；数据库实际字段 |
| 45 | `register_type_name` | character varying | 128 | — | — | 否 | 否 | — | 挂号类别名称；数据库实际字段 |
| 46 | `apnt_enc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预约就诊标志；1:是,0:否 |
| 47 | `lv2_register_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 二级挂号类别代理键；数据库实际字段 |
| 48 | `apnt_ordinary_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 普通预约标志；1:是,0:否 |
| 49 | `full_name` | character varying | 64 | — | — | 否 | 否 | — | 患者姓名；数据库实际字段 |
| 50 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志；1:是,0:否 |
| 51 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识；数据库实际字段 |
| 52 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识；数据库实际字段 |
| 53 | `test` | character varying | 64 | — | — | 否 | 否 | — | TEST；数据库实际字段 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；53 列，主键 hosp_scope_soid, appointment_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
