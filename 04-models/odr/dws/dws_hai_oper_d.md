# dws_hai_oper_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_hai_oper_d` |
| 对象类型 | TABLE |
| 表注释 | dws_院感手术业务表 |
| 字段数 | 36 |
| 主键 | `hosp_scope_soid`, `oper_exec_id`, `encounter_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 6 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 8 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 9 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 10 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 11 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 12 | `oper_exec_id` | character varying | 64 | — | — | 是 | 是 | — | 手术执行标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 15 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 16 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 17 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 18 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 19 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 20 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 21 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 22 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 23 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 24 | `stat_date` | date | — | — | — | 否 | 否 | — | 统计日期 |
| 25 | `oper_name` | character varying | 128 | — | — | 否 | 否 | — | 术式名称 |
| 26 | `oper_grade_name` | character varying | 128 | — | — | 否 | 否 | — | 手术级别名称 |
| 27 | `surgeon_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主刀医生代理键 |
| 28 | `surgeon_name` | character varying | 128 | — | — | 否 | 否 | — | 主刀医生姓名 |
| 29 | `wound_class_code` | character varying | 64 | — | — | 否 | 否 | — | 切口等级代码 |
| 30 | `wound_class_name` | character varying | 128 | — | — | 否 | 否 | — | 切口等级名称 |
| 31 | `asa_score` | character varying | 128 | — | — | 否 | 否 | — | ASA评分 |
| 32 | `cw1_flag` | numeric | — | 4 | 0 | 否 | 否 | — | I类切口手术标志 |
| 33 | `implant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入物手术标志 |
| 34 | `ssi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术部位感染标志 |
| 35 | `abx_prevention_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预防性使用抗菌药物标志 |
| 36 | `surgeon_no` | character varying | 64 | — | — | 否 | 否 | — | 主刀医生编码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；36 列，主键 hosp_scope_soid, oper_exec_id, encounter_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
