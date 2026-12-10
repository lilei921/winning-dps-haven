# dws_nur_hai_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_nur_hai_d` |
| 对象类型 | TABLE |
| 表注释 | dws_护理(NUR)_院内感染(护理相关)每院感报告记录 |
| 字段数 | 38 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `hai_report_id` |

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
| 12 | `hai_report_id` | character varying | 64 | — | — | 是 | 是 | — | 院感报告标识-业务主键 |
| 13 | `report_fill_main_id` | character varying | 64 | — | — | 否 | 否 | — | 报告卡填报信息标识-关联院感主表 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识-关联PERSON表 |
| 15 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识-关联INP_ENCOUNTER表 |
| 16 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键-关联dim_encounter_type |
| 17 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码-97746:138138门诊,138139急诊,145235住院 |
| 18 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码-1门诊,2急诊,4住院 |
| 19 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 20 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键-关联dim_ward |
| 21 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识-关联字典病区代码 |
| 22 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编码 |
| 23 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 24 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键-关联dim_dept |
| 25 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识-关联字典科室DICT_DEPT |
| 26 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 27 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 28 | `infection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 感染日期时间 |
| 29 | `infection_site` | character varying | 256 | — | — | 否 | 否 | — | 感染部位 |
| 30 | `infection_type_code` | character varying | 64 | — | — | 否 | 否 | — | — |
| 31 | `infection_type_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 32 | `infection_type_name` | character varying | 128 | — | — | 否 | 否 | — | — |
| 33 | `reported_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 已上报标志-1:已上报,0:未上报 |
| 34 | `cauti_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 导尿管相关尿路感染标志-1:是,0:否 |
| 35 | `clabsi_cvc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CVC相关血流感染标志-1:是,0:否 |
| 36 | `clabsi_picc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PICC相关血流感染标志-1:是,0:否 |
| 37 | `vap_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 呼吸机相关肺炎标志-1:是,0:否 |
| 38 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态-1:启用,2:停用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；38 列，主键 sys_soid, hosp_scope_soid, hai_report_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
