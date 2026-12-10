# dws_nur_inp_order_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_nur_inp_order_d` |
| 对象类型 | TABLE |
| 表注释 | 护理住院医嘱执行明细 |
| 字段数 | 70 |
| 主键 | `nurs_exec_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID-主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID-主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键-关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | 0 | 逻辑删除标志-0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `nurs_exec_id` | character varying | 64 | — | — | 是 | 是 | — | 护理住院医嘱执行ID-业务主键 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识-关联PERSON表 |
| 14 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识-关联INP_ENCOUNTER表 |
| 15 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键-关联dim_encounter_type |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码-97746:138138门诊,138139急诊,145235住院 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码-1门诊,2急诊,4住院 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 19 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键-关联dim_ward |
| 20 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识-关联字典病区代码 |
| 21 | `ward_no` | character varying | 32 | — | — | 否 | 否 | — | 病区编码 |
| 22 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 23 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键-关联dim_dept |
| 24 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识-关联字典科室DICT_DEPT |
| 25 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 26 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 27 | `cli_order_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱标识-关联INP_CLINIC_ORDER_ITEM |
| 28 | `cli_order_item_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱项标识-关联INP_CLINIC_ORDER_ITEM |
| 29 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 开立时间 |
| 30 | `prescribing_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立科室代理键-关联dim_dept |
| 31 | `prescribing_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 开立科室标识-关联科室字典DICT_DEPT |
| 32 | `prescribing_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 开立科室编码 |
| 33 | `prescribing_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 开立科室名称 |
| 34 | `prescribing_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立医生代理键-关联dim_doctor |
| 35 | `prescribing_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 开立医生标识-关联字典员工DICT_EMPLOYEE |
| 36 | `prescribing_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 开立医生编码 |
| 37 | `prescribing_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 开立医生名称 |
| 38 | `service_type_code` | character varying | 64 | — | — | 否 | 否 | — | 开立项目或药品类型代码-97871:98071检验,98078检查,98094药品 |
| 39 | `service_type_no` | character varying | 64 | — | — | 否 | 否 | — | 开立项目或药品类型编码 |
| 40 | `service_type_name` | character varying | 128 | — | — | 否 | 否 | — | 开立项目或药品类型名称 |
| 41 | `order_item_content` | character varying | 1024 | — | — | 否 | 否 | — | 医嘱项内容 |
| 42 | `billing_resource_id` | character varying | 64 | — | — | 否 | 否 | — | — |
| 43 | `billing_resource_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 44 | `billing_resource_name` | character varying | 128 | — | — | 否 | 否 | — | — |
| 45 | `billing_resource_unit` | character varying | 64 | — | — | 否 | 否 | — | — |
| 46 | `retail_price` | numeric | — | 16 | 6 | 否 | 否 | — | 零售单价 |
| 47 | `retail_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 零售数量 |
| 48 | `retail_amount` | numeric | — | 19 | 6 | 否 | 否 | — | 零售金额 |
| 49 | `executed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 执行时间 |
| 50 | `exec_nurse_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行护士代理键-关联dim_doctor |
| 51 | `exec_nurse_id` | character varying | 64 | — | — | 否 | 否 | — | 执行护士标识-关联字典员工DICT_EMPLOYEE |
| 52 | `exec_nurse_no` | character varying | 64 | — | — | 否 | 否 | — | 执行护士编号 |
| 53 | `exec_nurse_name` | character varying | 128 | — | — | 否 | 否 | — | 执行护士姓名 |
| 54 | `quantity` | numeric | — | 19 | 2 | 否 | 否 | — | 执行数量 |
| 55 | `special_care_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特级护理标识-1:是,0:否 |
| 56 | `level1_care_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一级护理标识-1:是,0:否 |
| 57 | `level2_care_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 二级护理标识-1:是,0:否 |
| 58 | `level3_care_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级护理标识-1:是,0:否 |
| 59 | `physical_restraint_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 身体约束标识-1:是,0:否 |
| 60 | `cvc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CVC置管标识-1:是,0:否 |
| 61 | `picc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PICC置管标识-1:是,0:否 |
| 62 | `catheter_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 导尿管置管标识-1:是,0:否 |
| 63 | `ventilator_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 呼吸机使用标识-1:是,0:否 |
| 64 | `tracheal_tube_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 气管插管标识-1:是,0:否 |
| 65 | `gastro_catheter_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 经口/经鼻胃肠导管标识-1:是,0:否 |
| 66 | `gi_tube_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胃肠减压标识-1:是,0:否 |
| 67 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态-1:启用,2:停用 |
| 68 | `order_execute_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 医嘱执行时间；与清单 order_execute_date 对齐；由执行记录标准化，无单独 STAT_DATE；指标统计时间：医嘱执行日期（与清单事件时间字段 order_execute_date 对应）；ADS按月对本字段取日即可 |
| 69 | `hd_cvc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血液净化中心静脉导管标志；1:是,0:否；DICT/TAG 物化血液净化 CVC 医嘱/留置日 |
| 70 | `ped_pv_access_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿童外周静脉通路标志；1:是,0:否；TAG 物化儿童外周静脉通路医嘱/留置日 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；70 列，主键 nurs_exec_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
