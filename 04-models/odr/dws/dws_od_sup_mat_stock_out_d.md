# dws_od_sup_mat_stock_out_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_sup_mat_stock_out_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_医用耗材出库明细宽表 |
| 字段数 | 20 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `material_stock_out_detail_id`, `material_stock_out_order_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `material_stock_out_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 耗材出库明细标识 |
| 2 | `material_stock_out_order_id` | character varying | 64 | — | — | 是 | 是 | — | 耗材出库单标识 |
| 3 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 4 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 源系统标识 |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 关联维度：DIM_HOSPITAL |
| 6 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 7 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院源标识 |
| 8 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源端抽取时间 |
| 9 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 数据来源 |
| 10 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志 1:删除,0:有效 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL处理时间 |
| 14 | `material_id` | character varying | 64 | — | — | 否 | 否 | — | 耗材标识 |
| 15 | `material_no` | character varying | 64 | — | — | 否 | 否 | — | 耗材编码 |
| 16 | `material_name` | character varying | 128 | — | — | 否 | 否 | — | 耗材名称 |
| 17 | `material_stock_out_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 耗材出库时间 |
| 18 | `stock_out_qty` | numeric | — | 18 | 4 | 否 | 否 | — | 出库数量 |
| 19 | `issue_amount` | numeric | — | 18 | 2 | 否 | 否 | — | 出库金额 |
| 20 | `high_value_material_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 高值耗材标志 1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；20 列，主键 sys_soid, hosp_scope_soid, material_stock_out_detail_id, material_stock_out_order_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
