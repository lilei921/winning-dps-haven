# ads_od_inp_encounter_daily_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_inp_encounter_daily_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_运营决策(od)_在院患者日快照表 |
| 字段数 | 41 |
| 主键 | `hospital_soid`, `encounter_id`, `current_dept_no`, `time_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（快照时间snapshot_at） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 在院当前科室维度键（current_dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊ID（快照业务主键组成） |
| 8 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围SOID（源字段保留） |
| 9 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编号 |
| 10 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源系统ETL时间（审计字段） |
| 11 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 系统数据来源（审计字段） |
| 12 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志（审计字段，ETL已过滤=0） |
| 13 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间（审计字段） |
| 14 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间（审计字段） |
| 15 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编号 |
| 16 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 源就诊ID |
| 17 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者ID（在院患者数COUNT(DISTINCT person_id)去重业务主键） |
| 18 | `imrn` | character varying | 64 | — | — | 否 | 否 | — | 住院号 |
| 19 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 20 | `current_dept_no` | character varying | 64 | — | — | 是 | 是 | — | 在院当前科室编码（快照业务主键组成） |
| 21 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 22 | `first_admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次入区时间 |
| 23 | `admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入区时间 |
| 24 | `current_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 在院当前科室ID |
| 25 | `current_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 在院当前科室名称 |
| 26 | `current_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 在院当前病区维度键（病区维度） |
| 27 | `current_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 在院当前病区ID |
| 28 | `current_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 在院当前病区编码 |
| 29 | `current_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 在院当前病区名称 |
| 30 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 在院当前医疗组维度键 |
| 31 | `current_medical_group_id` | character varying | 64 | — | — | 否 | 否 | — | 在院当前医疗组ID |
| 32 | `current_medical_group_no` | character varying | 64 | — | — | 否 | 否 | — | 在院当前医疗组编码 |
| 33 | `current_medical_group_name` | character varying | 128 | — | — | 否 | 否 | — | 在院当前医疗组名称 |
| 34 | `responsible_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 责任医生ID |
| 35 | `responsible_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 责任医生编码 |
| 36 | `responsible_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 责任医生姓名 |
| 37 | `in_ward_qty` | numeric | — | 16 | 6 | 否 | 否 | — | 在院人次（DWS固定置1） |
| 38 | `transfer_out_qty` | numeric | — | 16 | 6 | 否 | 否 | — | 转出人次（DWS固定置0） |
| 39 | `statistic_flag` | smallint | — | 16 | 0 | 否 | 否 | — | 统计标志（进入在院快照即=1，DWS固定置1） |
| 40 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 本地创建时间 |
| 41 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 本地修改时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；41 列，主键 hospital_soid, encounter_id, current_dept_no, time_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
