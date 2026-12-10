# dws_od_outp_order_label_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_outp_order_label_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_门急诊处方医嘱标签宽表 |
| 字段数 | 28 |
| 主键 | `hosp_scope_soid`, `cli_order_item_id`, `cli_order_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cli_order_item_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱项标识；数据库主键；粒度：一行一条处方医嘱明细 |
| 2 | `cli_order_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱套标识；数据库主键；粒度：一行一条处方医嘱明细 |
| 3 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一条处方医嘱明细 |
| 4 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID(门诊临床医嘱)；数据库主键；粒度：一行一条处方医嘱明细 |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 6 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 7 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID(门诊临床医嘱)；数据库实际字段 |
| 8 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 9 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；数据库实际字段 |
| 10 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除(门诊临床医嘱)；数据库实际字段 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间(门诊临床医嘱)；数据库实际字段 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间(门诊临床医嘱)；数据库实际字段 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；数据库实际字段 |
| 14 | `prescribing_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立科室代理键；数据库实际字段 |
| 15 | `prescribing_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 开立科室标识；数据库实际字段 |
| 16 | `prescribing_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 开立科室编码；数据库实际字段 |
| 17 | `prescribing_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 开立科室名称；数据库实际字段 |
| 18 | `prescribing_doctor_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立医生所属科室编码；数据库实际字段 |
| 19 | `prescribing_doctor_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 开立医生所属科室编码；数据库实际字段 |
| 20 | `prescribing_doctor_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 开立医生所属科室名称；数据库实际字段 |
| 21 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 开立日期时间；数据库实际字段 |
| 22 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键；数据库实际字段 |
| 23 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 执行科室标识；数据库实际字段 |
| 24 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码；数据库实际字段 |
| 25 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称；数据库实际字段 |
| 26 | `emerg_med_admin_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 紧急用药标志；1:是,0:否 |
| 27 | `western_medicine_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 西药处方标志；1:是,0:否 |
| 28 | `ess_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 基本药物标志；1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；28 列，主键 hosp_scope_soid, cli_order_item_id, cli_order_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
