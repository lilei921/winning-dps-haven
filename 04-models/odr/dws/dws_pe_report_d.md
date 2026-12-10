# dws_pe_report_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_pe_report_d` |
| 对象类型 | TABLE |
| 表注释 | dws_体检(pe)_体检报告 |
| 字段数 | 28 |
| 主键 | `pe_report_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID，主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID，主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键，关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_name` | character varying | 128 | — | — | 否 | 否 | — | 医院名称 |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志，0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `pe_report_id` | character varying | 64 | — | — | 是 | 是 | — | 体检报告ID，业务主键 |
| 13 | `pe_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 体检就诊ID，关联 DWS_PE_ENCOUNTER_D |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键，关联dim_dept |
| 16 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 17 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 18 | `report_published_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告发布时间，主要统计时间 |
| 19 | `pe_completed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 体检完成时间，冗余字段，用于计算报告完成天数 |
| 20 | `sign_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 签署医师代理键，关联dim_employee |
| 21 | `sign_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 签署医师标识 |
| 22 | `sign_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 签署医师工号 |
| 23 | `sign_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 签署医师姓名 |
| 24 | `report_issued_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 报告已发放标志，1:是,0:否 |
| 25 | `highdoc_sign_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 高级职称签署标志，1:是,0:否（职称>=副主任医师） |
| 26 | `pe_completion_days` | numeric | — | 19 | 0 | 否 | 否 | — | 报告完成天数，REPORT_PUBLISHED_AT - PE_COMPLETED_AT |
| 27 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 28 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；28 列，主键 pe_report_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
