# dws_nur_hrc_turnover_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_nur_hrc_turnover_d` |
| 对象类型 | TABLE |
| 表注释 | dws_护理(NUR)_护理人员流动-每人员流动事件记录 |
| 字段数 | 29 |
| 主键 | `turnover_id`, `hosp_scope_soid`, `sys_soid` |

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
| 12 | `turnover_id` | character varying | 64 | — | — | 是 | 是 | — | 人员流动记录ID-业务主键 |
| 13 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键-关联dim_doctor |
| 14 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工ID-关联字典员工DICT_EMPLOYEE |
| 15 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 16 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 |
| 17 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键-关联dim_ward |
| 18 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识-关联字典病区代码 |
| 19 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编码 |
| 20 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 21 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键-关联dim_dept |
| 22 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识-关联字典科室DICT_DEPT |
| 23 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 24 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 25 | `nurse_resign_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护士离职标志-1:离职,0:非离职流动 |
| 26 | `turnover_at` | date | — | — | — | 否 | 否 | — | 流动日期 |
| 27 | `turnover_reason` | character varying | 256 | — | — | 否 | 否 | — | 流动原因 |
| 28 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态-1:启用,2:停用 |
| 29 | `voluntary_resign_flag` | numeric | — | 4 | 0 | 否 | 否 | — | — |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；29 列，主键 turnover_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
