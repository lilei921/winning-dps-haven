# dim_doctor

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_doctor` |
| 对象类型 | TABLE |
| 表注释 | dim_医生(doctor)_医生(职工)信息 |
| 字段数 | 37 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `doctor_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `doctor_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医生代理键 |
| 6 | `doctor_no` | character varying | 64 | — | — | 是 | 是 | — | 医生代码 |
| 7 | `doctor_name` | character varying | 64 | — | — | 否 | 否 | — | 医生名称 |
| 8 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室代码 |
| 9 | `dept_name` | character varying | 64 | — | — | 否 | 否 | — | 科室名称 |
| 10 | `doctor_job_title_no` | character varying | 64 | — | — | 否 | 否 | — | 职称代码 |
| 11 | `doctor_job_title_name` | character varying | 64 | — | — | 否 | 否 | — | 职称名称 |
| 12 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 是否有效 |
| 13 | `record_status` | numeric | — | 19 | 0 | 否 | 否 | — | 记录状态 |
| 14 | `temp_worker_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临时工标志 |
| 15 | `employee_type_no` | character varying | 64 | — | — | 否 | 否 | — | 职工类别代码 |
| 16 | `employee_type_name` | character varying | 64 | — | — | 否 | 否 | — | 职工类别名称 |
| 17 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区代吗 |
| 18 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 19 | `doctor_job_title_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 职称级别代码 |
| 20 | `doctor_job_title_grade_name` | character varying | 64 | — | — | 否 | 否 | — | 职称级别名称 |
| 21 | `birth_date` | date | — | — | — | 否 | 否 | — | 出生日期 |
| 22 | `erp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ERP标记 |
| 23 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | ''::character varying | 系统SOID |
| 24 | `stat_standard_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 25 | `stat_standard_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 26 | `stat_standard_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 27 | `doctor_id` | character varying | 64 | — | — | 否 | 是 | — | 医生id |
| 28 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 29 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标记 |
| 30 | `source_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 原医生代码 |
| 31 | `source_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 原科室代码 |
| 32 | `source_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 原病区编码 |
| 33 | `chief_physician_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主任医师标志 |
| 34 | `deputy_chief_physician_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 副主任医师标志 |
| 35 | `attending_physician_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主治医师标志 |
| 36 | `outp_physician_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊医师标志 |
| 37 | `outp_senior_physician_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊副高及以上医师标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；37 列，主键 sys_soid, hosp_scope_soid, doctor_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
