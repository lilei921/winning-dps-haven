# dws_inp_ntr_diet_ord_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_ntr_diet_ord_d` |
| 对象类型 | TABLE |
| 表注释 | dws_临床营养(ntr)_膳食医嘱执行口径前置事实表 |
| 字段数 | 29 |
| 主键 | `sys_soid`, `cli_order_id`, `cli_order_item_id`, `order_execute_date`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；关联维度：dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识；关联 dws_inp_encounter_d |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `cli_order_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱标识；医嘱业务标识，主键组成部分 |
| 15 | `cli_order_item_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱项标识；医嘱项业务标识，主键组成部分 |
| 16 | `order_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 医嘱开立时间 |
| 17 | `order_start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 医嘱开始时间 |
| 18 | `order_stop_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 医嘱停止时间 |
| 19 | `order_execute_date` | date | — | — | — | 是 | 是 | — | 医嘱执行日期；事件时间 order_execute_date；医嘱执行天数按日截断，发文每跨0点计1日、当天起停不计 |
| 20 | `diet_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 膳食类型代理键；关联维度：dim_diet_type |
| 21 | `diet_type_code` | character varying | 64 | — | — | 否 | 否 | — | 膳食类型代码；膳食类型标准代码，指标按代码筛选（禁止中文硬编码） |
| 22 | `diet_type_no` | character varying | 64 | — | — | 否 | 否 | — | 膳食类型编码 |
| 23 | `diet_type_name` | character varying | 128 | — | — | 否 | 否 | — | 膳食类型名称 |
| 24 | `execute_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键；关联维度：dim_dept |
| 25 | `execute_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 执行科室标识 |
| 26 | `execute_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码 |
| 27 | `execute_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 28 | `diet_order_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 膳食医嘱标志；1:是(order_type=膳食),0:否；TAG物化：医嘱类型=膳食医嘱；分母第一级过滤 |
| 29 | `order_exec_day_count` | numeric | — | 19 | 4 | 否 | 否 | — | 医嘱执行天数；一行一条医嘱一天计1；承载 IP_WDT_STP_ITM_DAY 分母（SUM）；发文每跨0点计1日、当天起停不计 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；29 列，主键 sys_soid, cli_order_id, cli_order_item_id, order_execute_date, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
