# dws_inp_clin_order_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_clin_order_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_住院医嘱事实 |
| 字段数 | 57 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid`, `cli_order_item_id` |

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
| 12 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 13 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 15 | `encounter_type_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型标识 |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 19 | `cli_order_item_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱项标识 |
| 20 | `cli_order_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱标识 |
| 21 | `order_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 医嘱开立时间 |
| 22 | `order_start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 医嘱开始时间 |
| 23 | `order_stop_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 医嘱停止时间 |
| 24 | `order_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医嘱类型代理键 |
| 25 | `order_type_code` | character varying | 64 | — | — | 否 | 否 | — | 医嘱类型代码 |
| 26 | `order_type_name` | character varying | 128 | — | — | 否 | 否 | — | 医嘱类型名称 |
| 27 | `order_period_code` | character varying | 64 | — | — | 否 | 否 | — | 医嘱时效类型代码 |
| 28 | `order_period_name` | character varying | 128 | — | — | 否 | 否 | — | 医嘱时效类型名称 |
| 29 | `service_id` | character varying | 64 | — | — | 否 | 否 | — | 开立项目或药品标识 |
| 30 | `service_no` | character varying | 64 | — | — | 否 | 否 | — | 开立项目或药品编码 |
| 31 | `service_name` | character varying | 256 | — | — | 否 | 否 | — | 开立项目或药品名称 |
| 32 | `order_item_content` | character varying | 512 | — | — | 否 | 否 | — | 医嘱内容 |
| 33 | `prescribing_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立科室代理键 |
| 34 | `prescribing_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 开立科室标识 |
| 35 | `prescribing_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 开立科室编号 |
| 36 | `prescribing_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 开立科室名称 |
| 37 | `prescribing_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立病区代理键 |
| 38 | `prescribing_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 开立病区标识 |
| 39 | `prescribing_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 开立病区编号 |
| 40 | `prescribing_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 开立病区名称 |
| 41 | `prescribing_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立医生代理键 |
| 42 | `prescribing_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 开立医生标识 |
| 43 | `prescribing_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 开立医生编码 |
| 44 | `prescribing_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 开立医生姓名 |
| 45 | `medicine_id` | character varying | 64 | — | — | 否 | 否 | — | 药品标识 |
| 46 | `medicine_code` | character varying | 64 | — | — | 否 | 否 | — | 药品代码 |
| 47 | `medicine_name` | character varying | 256 | — | — | 否 | 否 | — | 药品名称 |
| 48 | `antibiotic_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 抗菌药物分级代理键 |
| 49 | `antibiotic_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 抗菌药物分级编码 |
| 50 | `antibiotic_grade_name` | character varying | 128 | — | — | 否 | 否 | — | 抗菌药物分级名称 |
| 51 | `restricted_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 限制使用级抗菌药物标志 |
| 52 | `unrestricted_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非限制使用级抗菌药物标志 |
| 53 | `non_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非抗菌药物标志 |
| 54 | `long_term_order_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 长期医嘱标志 |
| 55 | `stop_same_day_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 当日终止标志 |
| 56 | `special_antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特殊使用级抗菌药物标志 |
| 57 | `antibiotic_consult_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有对应会诊记录标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；57 列，主键 encounter_id, hosp_scope_soid, sys_soid, cli_order_item_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
