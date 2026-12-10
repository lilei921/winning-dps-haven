# dws_icu_vent_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_icu_vent_d` |
| 对象类型 | TABLE |
| 表注释 | dws_重症医学(icu)_ICU呼吸机管理日表 |
| 字段数 | 37 |
| 主键 | `vent_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 院区范围标识 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统范围标识 |
| 3 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 4 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 6 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志 |
| 8 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统 |
| 9 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 住院就诊标识 |
| 10 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 11 | `vent_id` | character varying | 64 | — | — | 是 | 是 | — | 呼吸机使用记录标识 |
| 12 | `vent_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 呼吸机开始时间 |
| 13 | `vent_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 呼吸机结束时间 |
| 14 | `extubation_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 拔管时间 |
| 15 | `reintubation_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 再插管时间 |
| 16 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 17 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 18 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 19 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 20 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 21 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 22 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 23 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 24 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识 |
| 25 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编号 |
| 26 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 27 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 28 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 29 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编号 |
| 30 | `doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 医生名称 |
| 31 | `vent_type` | character varying | 64 | — | — | 否 | 否 | — | 呼吸机类型 |
| 32 | `invasive_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有创机械通气标志 |
| 33 | `intubation_type` | character varying | 64 | — | — | 否 | 否 | — | 插管类型 |
| 34 | `vent_days` | numeric | — | 19 | 2 | 否 | 否 | — | 呼吸机使用天数 |
| 35 | `unplanned_extub_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划拔管标志 |
| 36 | `reintub_48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 拔管后48h再插管标志 |
| 37 | `vap_flag` | numeric | — | 4 | 0 | 否 | 否 | — | VAP感染标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；37 列，主键 vent_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
