# dws_inp_ntr_treatment_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_ntr_treatment_d` |
| 对象类型 | TABLE |
| 表注释 | dws_临床营养(ntr)_床旁治疗事实 |
| 字段数 | 22 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `treatment_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联维度：dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `treatment_id` | character varying | 64 | — | — | 是 | 是 | — | 治疗业务标识 主键组成部分 |
| 13 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `treatment_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 治疗时间 事件时间treatment_time |
| 16 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 关联维度：dim_dept |
| 17 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 执行科室标识 |
| 18 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编号 |
| 19 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 20 | `pn_therapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实施肠外营养治疗标志 1:是,0:否; TAG物化 |
| 21 | `en_therapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实施肠内营养治疗标志 1:是,0:否; TAG物化 |
| 22 | `dn_therapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实施膳食营养治疗标志 1:是,0:否; TAG物化 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；22 列，主键 sys_soid, hosp_scope_soid, treatment_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
