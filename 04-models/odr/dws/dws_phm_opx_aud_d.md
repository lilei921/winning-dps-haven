# dws_phm_opx_aud_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_phm_opx_aud_d` |
| 对象类型 | TABLE |
| 表注释 | dws_药事服务(phm)_门诊药房审核 |
| 字段数 | 40 |
| 主键 | `prescription_id`, `sys_soid`, `hosp_scope_soid` |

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
| 12 | `prescription_id` | character varying | 64 | — | — | 是 | 是 | — | 处方标识 业务主键 |
| 13 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 关联门诊/急诊就诊 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 关联dim_encounter_type |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 急诊/门诊/住院/体检等 |
| 19 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联dim_dept |
| 20 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 21 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 22 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 23 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 关联dim_doctor |
| 24 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 25 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编码 |
| 26 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 医生姓名 |
| 27 | `audit_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 审核药师代理键 关联dim_doctor |
| 28 | `audit_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 审核药师标识 |
| 29 | `audit_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 审核药师编码 |
| 30 | `audit_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 审核药师姓名 |
| 31 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 审核时间 指标统计时间：处方收费前审核时间 |
| 32 | `rx_type_code` | character varying | 64 | — | — | 否 | 否 | — | 处方类型代码 按《处方管理办法》处方类型分类：普通处方、急诊处方、儿科处方、麻醉药品和第一类精神药品处方、第二类精神药品处方 |
| 33 | `rx_type_name` | character varying | 128 | — | — | 否 | 否 | — | 处方类型名称 普通处方为白色，急诊处方淡黄色，儿科处方淡绿色，麻精一处方淡红色，精二处方白色 |
| 34 | `drug_category_code` | character varying | 64 | — | — | 否 | 否 | — | 药品分类代码 西药、中成药、中药饮片等 |
| 35 | `drug_category_name` | character varying | 128 | — | — | 否 | 否 | — | 药品分类名称 西药、中成药、中药饮片等 |
| 36 | `pharmacy_type_code` | character varying | 64 | — | — | 否 | 否 | — | 药房类型代码 |
| 37 | `pharmacy_type_name` | character varying | 128 | — | — | 否 | 否 | — | 药房类型名称 |
| 38 | `op_rx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊处方标志 1:是(普通门诊就诊场景开具的处方),0:否 |
| 39 | `emg_rx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊处方标志 1:是(急诊科就诊场景开具的处方),0:否 |
| 40 | `pre_charge_audit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 收费前审核标志 1:是(药师审核发生在药品收费之前),0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；40 列，主键 prescription_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
