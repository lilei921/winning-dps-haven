# dws_treat_dial_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_treat_dial_d` |
| 对象类型 | TABLE |
| 表注释 | 透析治疗业务表 |
| 字段数 | 39 |
| 主键 | `dialysis_treatment_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `dialysis_treatment_id` | character varying | 64 | — | — | 是 | 是 | — | 透析治疗标识 |
| 13 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 |
| 16 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 17 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 18 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 19 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 20 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 21 | `age` | character varying | 64 | — | — | 否 | 否 | — | 年龄 |
| 22 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 23 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 透析科室代理键 |
| 24 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 透析科室标识 |
| 25 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 透析科室编号 |
| 26 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 透析科室名称 |
| 27 | `dialysis_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 透析治疗时间 |
| 28 | `dialysis_type_code` | character varying | 64 | — | — | 否 | 否 | — | 透析类型代码 |
| 29 | `dialysis_type_name` | character varying | 128 | — | — | 否 | 否 | — | 透析类型名称 |
| 30 | `vascular_access_code` | character varying | 64 | — | — | 否 | 否 | — | 血管通路代码 |
| 31 | `vascular_access_name` | character varying | 128 | — | — | 否 | 否 | — | 血管通路名称 |
| 32 | `dialysis_duration` | numeric | — | 10 | 0 | 否 | 否 | — | 透析时长 |
| 33 | `heparin_dose` | numeric | — | 10 | 2 | 否 | 否 | — | 抗凝剂剂量 |
| 34 | `dialysis_session` | numeric | — | 10 | 0 | 否 | 否 | — | 透析次数 |
| 35 | `hbv_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乙肝感染标志 |
| 36 | `hcv_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 丙肝感染标志 |
| 37 | `hiv_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 艾滋病感染标志 |
| 38 | `syphilis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 梅毒感染标志 |
| 39 | `dialysis_type_no` | character varying | 64 | — | — | 否 | 否 | — | 透析类型代码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；39 列，主键 dialysis_treatment_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
