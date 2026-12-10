# dws_od_outp_med_dispense_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_outp_med_dispense_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_门急诊药品发放明细宽表 |
| 字段数 | 73 |
| 主键 | `hosp_scope_soid`, `outp_med_disp_detail_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_med_disp_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 门诊发药明细标识；数据库主键；粒度：一行一条发药明细 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一条发药明细 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一条发药明细 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院编码；数据库实际字段 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；数据库实际字段 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间；数据库实际字段 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；数据库实际字段 |
| 13 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类别编码；数据库实际字段 |
| 14 | `outp_med_disp_id` | character varying | 64 | — | — | 否 | 否 | — | 门诊发药标识；数据库实际字段 |
| 15 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识；数据库实际字段 |
| 16 | `outp_med_disp_no` | character varying | 256 | — | — | 否 | 否 | — | 门诊发药单据号；数据库实际字段 |
| 17 | `biz_role_id` | character varying | 64 | — | — | 否 | 否 | — | 业务角色标识；数据库实际字段 |
| 18 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识；数据库实际字段 |
| 19 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类别代理键；数据库实际字段 |
| 20 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码；数据库实际字段 |
| 21 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类别名称；数据库实际字段 |
| 22 | `charging_item_category_no` | character varying | 64 | — | — | 否 | 否 | — | 收费大项目代码；数据库实际字段 |
| 23 | `charging_item_category_name` | character varying | 256 | — | — | 否 | 否 | — | 收费大项目名称；数据库实际字段 |
| 24 | `drug_storage_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药房代理键；数据库实际字段 |
| 25 | `drug_storage_no` | character varying | 64 | — | — | 否 | 否 | — | 药房编码；数据库实际字段 |
| 26 | `drug_storage_name` | character varying | 64 | — | — | 否 | 否 | — | 药房名称；数据库实际字段 |
| 27 | `retail_pack_unit_name` | character varying | 32 | — | — | 否 | 否 | — | 零售价包装单位名称；数据库实际字段 |
| 28 | `register_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 挂号科室代理键；数据库实际字段 |
| 29 | `register_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 挂号科室编码；数据库实际字段 |
| 30 | `register_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 挂号科室名称；数据库实际字段 |
| 31 | `charging_item_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 收费大项目代理键；数据库实际字段 |
| 32 | `med_dispensed_no` | character varying | 128 | — | — | 否 | 否 | — | 发药人编码；数据库实际字段 |
| 33 | `med_dispensed_name` | character varying | 64 | — | — | 否 | 否 | — | 发药人名称；数据库实际字段 |
| 34 | `med_dispensed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 发药日期时间；数据库实际字段 |
| 35 | `med_disp_req_recipe_id` | character varying | 64 | — | — | 否 | 否 | — | 药品发药申请处方标识；数据库实际字段 |
| 36 | `outp_med_disp_req_id` | character varying | 64 | — | — | 否 | 否 | — | 门诊发药申请标识；数据库实际字段 |
| 37 | `med_disp_req_order_item_id` | character varying | 64 | — | — | 否 | 否 | — | 发药申请医嘱信息标识；数据库实际字段 |
| 38 | `medicine_key` | numeric | — | 19 | 0 | 否 | 否 | — | 药品商品代理键；数据库实际字段 |
| 39 | `medicine_id` | character varying | 64 | — | — | 否 | 否 | — | 药品商品标识；数据库实际字段 |
| 40 | `medicine_primary_no` | character varying | 64 | — | — | 否 | 否 | — | 药品商品主编码；数据库实际字段 |
| 41 | `commodity_name_chinese` | character varying | 128 | — | — | 否 | 否 | — | 商品名（中文）；数据库实际字段 |
| 42 | `outp_med_disp_status` | character varying | 64 | — | — | 否 | 否 | — | 门诊发药状态代理键；数据库实际字段 |
| 43 | `outp_med_disp_status_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊发药状态编码；数据库实际字段 |
| 44 | `outp_med_disp_status_name` | character varying | 64 | — | — | 否 | 否 | — | 门诊发药状态名称；数据库实际字段 |
| 45 | `outp_med_disp_amount` | numeric | — | 19 | 6 | 否 | 否 | — | 门诊发药金额；数据库实际字段 |
| 46 | `outp_med_disp_qty` | numeric | — | 19 | 6 | 否 | 否 | — | 门诊发药数量；数据库实际字段 |
| 47 | `outp_med_disp_unit_code` | character varying | 64 | — | — | 否 | 否 | — | 门诊发药单位代码；数据库实际字段 |
| 48 | `outp_med_disp_unit_no` | character varying | 8 | — | — | 否 | 否 | — | 门诊发药单位编码；数据库实际字段 |
| 49 | `outp_med_disp_unit_name` | character varying | 32 | — | — | 否 | 否 | — | 门诊发药单位名称；数据库实际字段 |
| 50 | `outp_med_disp_unit_conv_factor` | numeric | — | 19 | 6 | 否 | 否 | — | 门诊发药单位换算系数；数据库实际字段 |
| 51 | `basic_pack_unit_code` | character varying | 64 | — | — | 否 | 否 | — | 基本包装单位代码；数据库实际字段 |
| 52 | `basic_pack_unit_no` | character varying | 8 | — | — | 否 | 否 | — | 基本包装单位编码；数据库实际字段 |
| 53 | `basic_pack_unit_name` | character varying | 32 | — | — | 否 | 否 | — | 基本包装单位名称；数据库实际字段 |
| 54 | `wholesale_price` | numeric | — | 19 | 6 | 否 | 否 | — | 批发价；数据库实际字段 |
| 55 | `purchase_price` | numeric | — | 19 | 6 | 否 | 否 | — | 进价；数据库实际字段 |
| 56 | `retail_price` | numeric | — | 19 | 6 | 否 | 否 | — | 零售价；数据库实际字段 |
| 57 | `retail_pack_unit_code` | character varying | 64 | — | — | 否 | 否 | — | 零售价包装单位代码；数据库实际字段 |
| 58 | `retail_pack_unit_no` | character varying | 8 | — | — | 否 | 否 | — | 零售价包装单位编码；数据库实际字段 |
| 59 | `herb_disp_total_qty` | integer | — | 32 | 0 | 否 | 否 | — | 草药发药总剂数；数据库实际字段 |
| 60 | `herb_disp_decoction_qty` | integer | — | 32 | 0 | 否 | 否 | — | 草药发药代煎付数；数据库实际字段 |
| 61 | `outp_med_refundable_unit_code` | character varying | 64 | — | — | 否 | 否 | — | 门诊可退数量单位；数据库实际字段 |
| 62 | `outp_med_refundable_unit_no` | character varying | 8 | — | — | 否 | 否 | — | 门诊可退数量单位编码；数据库实际字段 |
| 63 | `outp_med_refundable_unit_name` | character varying | 32 | — | — | 否 | 否 | — | 门诊可退数量单位名称；数据库实际字段 |
| 64 | `outp_med_refundable_unit_conv` | numeric | — | 19 | 6 | 否 | 否 | — | 门诊可退数量单位换算系数；数据库实际字段 |
| 65 | `outp_med_refundable_amount` | numeric | — | 19 | 6 | 否 | 否 | — | 门诊可退金额；数据库实际字段 |
| 66 | `herb_disp_refundable_qty` | integer | — | 32 | 0 | 否 | 否 | — | 草药可退剂数；数据库实际字段 |
| 67 | `full_name` | character varying | 64 | — | — | 否 | 否 | — | 患者姓名；数据库实际字段 |
| 68 | `outp_med_refundable_qty` | numeric | — | 19 | 6 | 否 | 否 | — | 门诊可退数量；数据库实际字段 |
| 69 | `med_dispensed_key` | numeric | — | 19 | 0 | 否 | 否 | — | 发药人标识；数据库实际字段 |
| 70 | `retail_pack_conv_factor` | numeric | — | 19 | 6 | 否 | 否 | — | 零售价包装系数；数据库实际字段 |
| 71 | `charged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 收费日期；数据库实际字段 |
| 72 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志；1:是,0:否 |
| 73 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识；数据库实际字段 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；73 列，主键 hosp_scope_soid, outp_med_disp_detail_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
