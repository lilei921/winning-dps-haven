# dws_pub_opo_org_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_pub_opo_org_d` |
| 对象类型 | TABLE |
| 表注释 | dws_器官捐献(OPO)_获取器官业务表 |
| 字段数 | 33 |
| 主键 | `organ_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `organ_id` | character varying | 64 | — | — | 是 | 是 | — | 获取器官标识 |
| 13 | `donation_id` | character varying | 64 | — | — | 否 | 否 | — | 器官捐献标识 |
| 14 | `transplant_oper_exec_id` | character varying | 64 | — | — | 否 | 否 | — | 移植手术执行标识 |
| 15 | `donor_person_id` | character varying | 64 | — | — | 否 | 否 | — | 供体患者标识 |
| 16 | `organ_procurement_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 器官获取时间 |
| 17 | `transplant_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 器官移植时间 |
| 18 | `organ_type_code` | character varying | 64 | — | — | 否 | 否 | — | 器官类型代码 |
| 19 | `organ_type_name` | character varying | 128 | — | — | 否 | 否 | — | 器官类型名称 |
| 20 | `organ_status_code` | character varying | 64 | — | — | 否 | 否 | — | 器官状态代码 |
| 21 | `organ_status_name` | character varying | 128 | — | — | 否 | 否 | — | 器官状态名称 |
| 22 | `pre_biopsy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 获取前活检时间 |
| 23 | `post_biopsy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 获取后活检时间 |
| 24 | `preservation_culture_result_code` | character varying | 64 | — | — | 否 | 否 | — | 保存液培养结果代码 |
| 25 | `preservation_culture_result_name` | character varying | 128 | — | — | 否 | 否 | — | 保存液培养结果名称 |
| 26 | `organ_quality_assessment_code` | character varying | 64 | — | — | 否 | 否 | — | 器官质量评估代码 |
| 27 | `organ_quality_assessment_name` | character varying | 128 | — | — | 否 | 否 | — | 器官质量评估名称 |
| 28 | `procured_organ_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 获取器官标志 |
| 29 | `organ_txpl_completed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 器官移植完成标志 |
| 30 | `pre_procurement_biopsy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 获取前活检标志 |
| 31 | `post_procurement_biopsy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 获取后活检标志 |
| 32 | `marginal_organ_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 边缘供器官标志 |
| 33 | `preservation_culture_pos_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 保存液培养阳性标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；33 列，主键 organ_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
