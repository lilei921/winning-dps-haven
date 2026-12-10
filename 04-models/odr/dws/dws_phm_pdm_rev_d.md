# dws_phm_pdm_rev_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_phm_pdm_rev_d` |
| 对象类型 | TABLE |
| 表注释 | dws_药事服务(phm)_处方点评 |
| 字段数 | 43 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `prescription_id` |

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
| 27 | `reviewer_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 点评药师代理键 关联dim_doctor |
| 28 | `reviewer_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 点评药师标识 |
| 29 | `reviewer_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 点评药师编码 |
| 30 | `reviewer_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 点评药师姓名 |
| 31 | `review_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 点评时间 主要统计时间 |
| 32 | `stat_date` | date | — | — | — | 否 | 否 | — | 统计日期 统计时间维度 |
| 33 | `rx_type_code` | character varying | 64 | — | — | 否 | 否 | — | 处方类型代码 门诊/急诊 |
| 34 | `rx_type_name` | character varying | 128 | — | — | 否 | 否 | — | 处方类型名称 |
| 35 | `drug_category_code` | character varying | 64 | — | — | 否 | 否 | — | 药品分类代码 |
| 36 | `drug_category_name` | character varying | 128 | — | — | 否 | 否 | — | 药品分类名称 |
| 37 | `pharmacy_type_code` | character varying | 64 | — | — | 否 | 否 | — | 药房类型代码 |
| 38 | `pharmacy_type_name` | character varying | 128 | — | — | 否 | 否 | — | 药房类型名称 |
| 39 | `reviewed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 已点评标志 1:是(已完成药学点评),0:否 |
| 40 | `reasonable_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 合理标志 1:是(点评结论为合理用药),0:否 |
| 41 | `op_rx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊处方标志 1:是(门诊就诊产生的处方),0:否 |
| 42 | `emg_rx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊处方标志 1:是(急诊就诊产生的处方),0:否 |
| 43 | `qualified_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 合格标志；天津口径合格率，兼容国家合理率扩展 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；43 列，主键 sys_soid, hosp_scope_soid, prescription_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
