# dws_od_inp_drug_use_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_inp_drug_use_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_住院用药明细薄表（发生口径，一行一条住院用药医嘱项） |
| 字段数 | 25 |
| 主键 | `hosp_scope_soid`, `cli_order_item_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cli_order_item_id` | character varying | 64 | — | — | 是 | 是 | — | 医嘱项标识；数据库主键；粒度：一行一条住院用药医嘱项 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一条住院用药医嘱项 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一条住院用药医嘱项 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID；数据库实际字段 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间；数据库实际字段 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；数据库实际字段 |
| 13 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识；数据库实际字段 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识；数据库实际字段 |
| 15 | `medicine_id` | character varying | 64 | — | — | 否 | 否 | — | 药品标识；数据库实际字段 |
| 16 | `medicine_name` | character varying | 128 | — | — | 否 | 否 | — | 药品名称；数据库实际字段 |
| 17 | `med_dispensed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 发药时间；数据库实际字段（用药执行时间） |
| 18 | `stat_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 统计日期（用药发生业务日期）；数据库实际字段 |
| 19 | `qty` | numeric | — | 19 | 4 | 否 | 否 | — | 用药数量；数据库实际字段 |
| 20 | `ddd_value` | numeric | — | 19 | 4 | 否 | 否 | — | DDD值（WHO-ATC限定日剂量）；数据库实际字段 |
| 21 | `ddd_count` | numeric | — | 19 | 4 | 否 | 否 | — | DDD数（累计限定日剂量消耗量）；数据库实际字段 |
| 22 | `ab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物标志；源PHARM_QCTAG_INP_DRUG.AB_FLAG，1:是,0:否 |
| 23 | `ab_special_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特殊使用级抗菌药物标志；1:是,0:否 |
| 24 | `ivf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉输液标志；1:是,0:否 |
| 25 | `iv_route_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉给药途径标志；1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；25 列，主键 hosp_scope_soid, cli_order_item_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
