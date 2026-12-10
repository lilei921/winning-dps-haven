# dws_medtech_pis_specimen_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_pis_specimen_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医技(medtech)_病理标本 |
| 字段数 | 51 |
| 主键 | `sys_soid`, `pis_specimen_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid 业务主键2 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 业务主键3 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 0:有效,1:删除 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 15 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 门诊/住院病历号 |
| 16 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请科室代理键 关联维度表dim_dept |
| 17 | `req_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 申请科室标识 |
| 18 | `req_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 申请科室编码 |
| 19 | `req_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 申请科室名称 |
| 20 | `req_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请病区代理键 关联维度表dim_ward |
| 21 | `req_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 申请病区标识 |
| 22 | `req_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 申请病区编码 |
| 23 | `req_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 申请病区名称 |
| 24 | `req_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请医生代理键 关联维度表dim_req_doctor |
| 25 | `req_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 申请医生标识 |
| 26 | `req_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 申请医生编码 |
| 27 | `req_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 申请医生名称 |
| 28 | `operator_key` | numeric | — | 19 | 0 | 否 | 否 | — | 操作者代理键 关联维度表dim_operator |
| 29 | `operator_id` | character varying | 64 | — | — | 否 | 否 | — | 操作者标识 |
| 30 | `operator_no` | character varying | 64 | — | — | 否 | 否 | — | 操作者编码 |
| 31 | `operator_name` | character varying | 128 | — | — | 否 | 否 | — | 操作者名称 |
| 32 | `pis_specimen_id` | character varying | 64 | — | — | 是 | 是 | — | 病理标本标识 业务主键1 |
| 33 | `specimen_barcode` | character varying | 64 | — | — | 否 | 否 | — | 标本条码 |
| 34 | `specimen_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标本种类代理键 |
| 35 | `specimen_code` | character varying | 64 | — | — | 否 | 否 | — | 标本种类标识 |
| 36 | `specimen_no` | character varying | 64 | — | — | 否 | 否 | — | 标本种类编码 |
| 37 | `specimen_name` | character varying | 128 | — | — | 否 | 否 | — | 标本种类名称 |
| 38 | `specimen_status_code` | character varying | 64 | — | — | 否 | 否 | — | 标本状态代码 |
| 39 | `specimen_status_no` | character varying | 64 | — | — | 否 | 否 | — | 标本状态编码 |
| 40 | `specimen_status_name` | character varying | 128 | — | — | 否 | 否 | — | 标本状态名称 |
| 41 | `diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 诊断代码 ICD编码 |
| 42 | `diagnosis_no` | character varying | 64 | — | — | 否 | 否 | — | 诊断编号 诊断序号 |
| 43 | `diagnosis_name` | character varying | 128 | — | — | 否 | 否 | — | 诊断名称 |
| 44 | `sampled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 取样时间 |
| 45 | `received_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 接收时间 |
| 46 | `fixed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 固定完成时间 |
| 47 | `fixed_completion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 固定完成标志 1:已完成,0:未完成 |
| 48 | `received_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 接收标志 1:已接收,0:未接收 |
| 49 | `qualified_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 合格标志 1:合格,0:不合格 |
| 50 | `emergency_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急查标志 1:急查,0:常规 |
| 51 | `std_fix_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 标本规范化固定标志 1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；51 列，主键 sys_soid, pis_specimen_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
