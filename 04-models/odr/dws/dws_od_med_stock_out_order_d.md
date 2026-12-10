# dws_od_med_stock_out_order_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_med_stock_out_order_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_药品出库明细宽表 |
| 字段数 | 69 |
| 主键 | `med_stock_out_order_id`, `hosp_scope_soid`, `sys_soid`, `med_stock_out_detail_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_stock_out_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 药品出库单明细标识；数据库主键；粒度：一行一条药品出库明细 |
| 2 | `med_stock_out_order_id` | character varying | 64 | — | — | 是 | 是 | — | 药品采购出库单标识；数据库主键；粒度：一行一条药品出库明细 |
| 3 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一条药品出库明细 |
| 4 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一条药品出库明细 |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 6 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 7 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 8 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 9 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 10 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间戳 |
| 14 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 15 | `drug_storage_key` | numeric | — | 19 | 0 | 否 | 否 | — | 库房代理键 |
| 16 | `drug_storage_no` | character varying | 128 | — | — | 否 | 否 | — | 库房编码 |
| 17 | `drug_storage_name` | character varying | 128 | — | — | 否 | 否 | — | 库房名称 |
| 18 | `drug_storage_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 库房类别代理键 |
| 19 | `drug_storage_type_name` | character varying | 128 | — | — | 否 | 否 | — | 库房类别名称 |
| 20 | `med_stock_out_order_no` | character varying | 256 | — | — | 否 | 否 | — | 药品采购出库账单号 |
| 21 | `med_stock_out_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 药品采购出库账单日期 |
| 22 | `med_stock_out_order_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出库单类型代理键 |
| 23 | `med_stock_out_order_type_no` | character varying | 8 | — | — | 否 | 否 | — | 出库单类型编码 |
| 24 | `med_stock_out_order_type_name` | character varying | 32 | — | — | 否 | 否 | — | 出库单类型名称 |
| 25 | `total_purchase_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 总进价金额 |
| 26 | `total_retail_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 总零售价金额 |
| 27 | `total_wholesale_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 总批发价金额 |
| 28 | `med_purch_stock_in_bill_status` | character varying | 64 | — | — | 否 | 否 | — | 药品采购入库账单状态 |
| 29 | `standing_book_keeper_id` | character varying | 64 | — | — | 否 | 否 | — | 台账记账操作人员标识 |
| 30 | `standing_book_keeper_no` | character varying | 16 | — | — | 否 | 否 | — | 台账记账操作人员编号 |
| 31 | `standing_book_keeper_name` | character varying | 64 | — | — | 否 | 否 | — | 台账记账操作人员名称 |
| 32 | `standing_book_kept_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 台账记账日期 |
| 33 | `standing_book_kept_status` | character varying | 64 | — | — | 否 | 否 | — | 台账记账状态 |
| 34 | `printed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 打印标志；1:是,0:否 |
| 35 | `printed_count` | integer | — | 32 | 0 | 否 | 否 | — | 打印次数 |
| 36 | `printed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 打印操作日期时间 |
| 37 | `seq_no` | integer | — | 32 | 0 | 否 | 否 | — | 排序序号 |
| 38 | `medicine_id` | character varying | 64 | — | — | 否 | 否 | — | 药品商品标识 |
| 39 | `medicine_primary_no` | character varying | 64 | — | — | 否 | 否 | — | 药品商品主编码 |
| 40 | `commodity_name_chinese` | character varying | 128 | — | — | 否 | 否 | — | 商品名（中文） |
| 41 | `commodity_name_english` | character varying | 64 | — | — | 否 | 否 | — | 商品名（英文） |
| 42 | `approval_no` | character varying | 256 | — | — | 否 | 否 | — | 批准文号 |
| 43 | `medicine_mfr_batch_no` | character varying | 64 | — | — | 否 | 否 | — | 药品生产批号 |
| 44 | `manufacturer_id` | character varying | 64 | — | — | 否 | 否 | — | 生产厂家标识 |
| 45 | `manufacturer_no` | character varying | 32 | — | — | 否 | 否 | — | 生产厂家编码 |
| 46 | `manufacturer_name` | character varying | 64 | — | — | 否 | 否 | — | 生产厂家名称 |
| 47 | `medicine_mfr_date` | date | — | — | — | 否 | 否 | — | 药品生产日期 |
| 48 | `medicine_expiry_date` | date | — | — | — | 否 | 否 | — | 药品失效日期 |
| 49 | `med_purch_stock_in_qty` | numeric | — | 16 | 6 | 否 | 否 | — | 药品采购入库数量 |
| 50 | `med_purch_stock_in_unit_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品采购入库单位代理键 |
| 51 | `med_purch_stock_in_unit_desc` | character varying | 32 | — | — | 否 | 否 | — | 药品采购入库单位说明 |
| 52 | `med_purch_stock_in_unit_factor` | numeric | — | 16 | 6 | 否 | 否 | — | 药品采购入库单位系数 |
| 53 | `basic_pack_unit_key` | numeric | — | 19 | 0 | 否 | 否 | — | 基本包装单位代理键 |
| 54 | `basic_pack_unit_desc` | character varying | 32 | — | — | 否 | 否 | — | 基本包装单位说明 |
| 55 | `retail_pack_unit_key` | numeric | — | 19 | 0 | 否 | 否 | — | 零售价包装单位代理键 |
| 56 | `retail_pack_unit_desc` | character varying | 32 | — | — | 否 | 否 | — | 零售价包装单位说明 |
| 57 | `retail_pack_conv_factor` | numeric | — | 16 | 6 | 否 | 否 | — | 零售价包装系数 |
| 58 | `wholesale_price` | numeric | — | 16 | 6 | 否 | 否 | — | 批发价 |
| 59 | `purchase_price` | numeric | — | 16 | 6 | 否 | 否 | — | 进价 |
| 60 | `retail_price` | numeric | — | 16 | 6 | 否 | 否 | — | 零售价 |
| 61 | `price_addition` | numeric | — | 19 | 0 | 否 | 否 | — | 售价加成比率 |
| 62 | `purchase_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 进价金额 |
| 63 | `retail_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 零售价金额 |
| 64 | `wholesale_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 批发价金额 |
| 65 | `memo` | character varying | 256 | — | — | 否 | 否 | — | 备注 |
| 66 | `invoice_arrived_status` | character varying | 64 | — | — | 否 | 否 | — | 到票状态 |
| 67 | `med_basic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 基本药品标志；1:是,0:否 |
| 68 | `centra_purch_med_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 集采中选药品标志；1:是,0:否 |
| 69 | `reiceive_storage_no` | character varying | 64 | — | — | 否 | 否 | — | 接收库房编码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；69 列，主键 med_stock_out_order_id, hosp_scope_soid, sys_soid, med_stock_out_detail_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
