# dws_outp_schedule_attend_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_outp_schedule_attend_d` |
| 对象类型 | TABLE |
| 表注释 | dws_门诊管理(outp)_门诊排班出班 |
| 字段数 | 36 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `schedule_id`, `doctor_id`, `schedule_date` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `schedule_id` | character varying | 64 | — | — | 是 | 是 | — | 排班标识 业务主键组成部分 |
| 13 | `doctor_id` | character varying | 64 | — | — | 是 | 是 | — | 医生标识 业务主键组成部分 |
| 14 | `schedule_date` | date | — | — | — | 是 | 是 | — | 出诊日期 业务主键组成部分 |
| 15 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联dim_dept |
| 16 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 17 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 18 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 19 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 关联dim_doctor |
| 20 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编码 |
| 21 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 医生姓名 |
| 22 | `visit_period_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊时段代理键 关联dim_visit_period |
| 23 | `visit_period_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊时段代码 |
| 24 | `visit_period_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊时段编码 |
| 25 | `visit_period_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊时段名称 上午/下午/晚间等 |
| 26 | `stop_reason_key` | numeric | — | 19 | 0 | 否 | 否 | — | 停诊原因代理键 关联dim_stop_reason |
| 27 | `stop_reason_code` | character varying | 64 | — | — | 否 | 否 | — | 停诊原因代码 |
| 28 | `stop_reason_name` | character varying | 128 | — | — | 否 | 否 | — | 停诊原因名称 病假/事假/学术会议等 |
| 29 | `schedule_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 排班时间 计划出诊开始时间 |
| 30 | `actual_start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 实际开始时间 医务人员实际开始接诊时间 |
| 31 | `scheduled_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 计划出诊标志 1:是（按排班计划安排的门诊出诊单元且已开放预约号源）,0:否 |
| 32 | `appointment_open_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预约开放标志 1:是（已开放预约号源）,0:否 |
| 33 | `actual_visit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实际出诊标志 1:是（实际出诊）,0:否 |
| 34 | `substitute_doc_id` | character varying | 64 | — | — | 否 | 否 | — | 替代医生标识 同专业同级别及以上医师代替出诊的医生ID |
| 35 | `ontime_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 准时出诊标志 1:是（实际开始时间≤计划开始时间）,0:否 |
| 36 | `stop_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 停诊标志 1:是（计划出诊但未出诊且未安排同专业同级别及以上医师代替出诊）,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；36 列，主键 sys_soid, hosp_scope_soid, schedule_id, doctor_id, schedule_date。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
