# dws_od_inp_encounter_daily_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_inp_encounter_daily_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_在院患者日快照宽表 |
| 字段数 | 41 |
| 主键 | `encounter_id`, `current_dept_no`, `hospital_soid`, `snapshot_at` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `snapshot_at` | date | — | — | — | 是 | 是 | — | 数据快照日期；数据库主键；粒度：一名住院患者一个快照时点 |
| 2 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 住院就诊标识；数据库主键；粒度：一名住院患者一个快照时点 |
| 3 | `current_dept_no` | character varying | 64 | — | — | 是 | 是 | — | 快照时点所在科室编码；数据库主键；粒度：一名住院患者一个快照时点 |
| 4 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |
| 5 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 6 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 7 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 8 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院SOID；数据库主键；粒度：一名住院患者一个快照时点 |
| 9 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 10 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 11 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志，1表示删除，0表示有效 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源记录创建时间 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源记录最后修改时间 |
| 14 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 15 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 16 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 源系统住院就诊标识 |
| 17 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识 |
| 18 | `imrn` | character varying | 64 | — | — | 否 | 否 | — | 住院病历号 |
| 19 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 20 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院日期时间 |
| 21 | `first_admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次入院入区时间 |
| 22 | `admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 当前入院入区日期时间 |
| 23 | `current_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 快照时点所在科室代理键 |
| 24 | `current_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 快照时点所在科室标识 |
| 25 | `current_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 快照时点所在科室名称 |
| 26 | `current_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 快照时点所在病区代理键 |
| 27 | `current_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 快照时点所在病区标识 |
| 28 | `current_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 快照时点所在病区编码 |
| 29 | `current_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 快照时点所在病区名称 |
| 30 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 快照时点诊疗组代理键 |
| 31 | `current_medical_group_id` | character varying | 64 | — | — | 否 | 否 | — | 快照时点诊疗组标识 |
| 32 | `current_medical_group_no` | character varying | 64 | — | — | 否 | 否 | — | 快照时点诊疗组编码 |
| 33 | `current_medical_group_name` | character varying | 128 | — | — | 否 | 否 | — | 快照时点诊疗组名称 |
| 34 | `responsible_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 责任医生标识 |
| 35 | `responsible_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 责任医生编码 |
| 36 | `responsible_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 责任医生名称 |
| 37 | `in_ward_qty` | numeric | — | 16 | 6 | 否 | 否 | — | 在院人次 |
| 38 | `transfer_out_qty` | numeric | — | 16 | 6 | 否 | 否 | — | 转出人次 |
| 39 | `statistic_flag` | smallint | — | 16 | 0 | 否 | 否 | — | 统计标志；1:是,0:否 |
| 40 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 本地记录创建时间 |
| 41 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 本地记录最后修改时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；41 列，主键 encounter_id, current_dept_no, hospital_soid, snapshot_at。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
