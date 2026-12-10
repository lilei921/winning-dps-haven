# dws_inp_mon_bed_day_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_mon_bed_day_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_住院患者床日监测 |
| 字段数 | 26 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `encounter_id`, `inpatient_date` |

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
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 业务主键组成部分 |
| 13 | `inpatient_date` | date | — | — | — | 是 | 是 | — | 在院日期 业务主键组成部分 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联dim_dept |
| 16 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 17 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 18 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 19 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 关联dim_doctor |
| 20 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 21 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编码 |
| 22 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 医生姓名 |
| 23 | `bed_id` | character varying | 64 | — | — | 否 | 否 | — | 床位标识 |
| 24 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床位号 |
| 25 | `ivf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉输液标志 1:是(当日使用静脉输液>=50mL),0:否 |
| 26 | `ivf_volume_ml` | numeric | — | 12 | 2 | 否 | 否 | — | 静脉输液体积(mL) 当日静脉输液总体积 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，主键 hosp_scope_soid, sys_soid, encounter_id, inpatient_date。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
