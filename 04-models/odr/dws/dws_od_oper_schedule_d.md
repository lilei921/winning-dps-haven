# dws_od_oper_schedule_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_oper_schedule_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_手术排程宽表 |
| 字段数 | 43 |
| 主键 | `sys_soid`, `cli_order_item_id`, `encounter_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cli_order_item_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱项标识；数据库主键；粒度：一行一台手术排程 |
| 2 | `encounter_id` | character varying | 128 | — | — | 是 | 是 | — | 就诊标识；数据库主键；粒度：一行一台手术排程 |
| 3 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一台手术排程 |
| 4 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一台手术排程 |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 6 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 8 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 9 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 10 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间；数据库实际字段 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；数据库实际字段 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识；数据库实际字段 |
| 15 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键；数据库实际字段 |
| 16 | `encounter_type_no` | character varying | 16 | — | — | 否 | 否 | — | 就诊类型编码；数据库实际字段 |
| 17 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称；数据库实际字段 |
| 18 | `prescribing_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立医生代理键；数据库实际字段 |
| 19 | `prescribing_doctor_no` | character varying | 16 | — | — | 否 | 否 | — | 开立医生编码；数据库实际字段 |
| 20 | `prescribing_doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 开立医生名称；数据库实际字段 |
| 21 | `prescribing_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立科室标识；数据库实际字段 |
| 22 | `prescribing_dept_no` | character varying | 16 | — | — | 否 | 否 | — | 开立科室编码；数据库实际字段 |
| 23 | `prescribing_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 开立科室名称；数据库实际字段 |
| 24 | `prescribing_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立病区标识；数据库实际字段 |
| 25 | `prescribing_ward_no` | character varying | 16 | — | — | 否 | 否 | — | 开立病区编码；数据库实际字段 |
| 26 | `prescribing_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 开立病区名称；数据库实际字段 |
| 27 | `oper_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术级别代理键；数据库实际字段 |
| 28 | `oper_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 手术级别代码；数据库实际字段 |
| 29 | `oper_grade_name` | character varying | 100 | — | — | 否 | 否 | — | 手术级别名称；数据库实际字段 |
| 30 | `planned_oper_time` | character varying | 10 | — | — | 否 | 否 | — | 拟手术时间；数据库实际字段 |
| 31 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束日期时间；数据库实际字段 |
| 32 | `oper_duration` | integer | — | 32 | 0 | 否 | 否 | — | 手术时长；数据库实际字段 |
| 33 | `oper_duration_unit_code` | character varying | 64 | — | — | 否 | 否 | — | 手术时长单位-97851；数据库实际字段 |
| 34 | `oper_duration_unit_no` | character varying | 8 | — | — | 否 | 否 | — | 手术时长单位编码；数据库实际字段 |
| 35 | `oper_duration_unit_name` | character varying | 32 | — | — | 否 | 否 | — | 手术时长单位名称；数据库实际字段 |
| 36 | `operating_room_id` | character varying | 64 | — | — | 否 | 否 | — | 手术室标识；数据库实际字段 |
| 37 | `operation_count` | integer | — | 32 | 0 | 否 | 否 | — | 手术台次；数据库实际字段 |
| 38 | `surgeon_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主刀医生代码；数据库实际字段 |
| 39 | `surgeon_no` | character varying | 16 | — | — | 否 | 否 | — | 主刀医生编码；数据库实际字段 |
| 40 | `surgeon_name` | character varying | 64 | — | — | 否 | 否 | — | 主刀医生名称；数据库实际字段 |
| 41 | `cancel_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 取消手术标志；1:是,0:否 |
| 42 | `first_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 每日首台标志；1:是,0:否 |
| 43 | `temp_added_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临时新增手术标志；1:是,0:否 |
| 44 | `on_time_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 准时开台标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；43 列，主键 sys_soid, cli_order_item_id, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
