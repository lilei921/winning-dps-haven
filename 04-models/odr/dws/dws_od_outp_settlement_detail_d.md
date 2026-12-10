# dws_od_outp_settlement_detail_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_outp_settlement_detail_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_门急诊结算明细宽表 |
| 字段数 | 72 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `settlement_detail_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `settlement_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 结算单明细标识；数据库主键；粒度：一行一笔结算明细 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一笔结算明细 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一笔结算明细 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID；数据库实际字段 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；数据库实际字段 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间；数据库实际字段 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；数据库实际字段 |
| 13 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识；数据库实际字段 |
| 14 | `register_id` | character varying | 64 | — | — | 否 | 否 | — | 挂号标识；数据库实际字段 |
| 15 | `encounter_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立科室代理键；数据库实际字段 |
| 16 | `encounter_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 开立科室编码；数据库实际字段 |
| 17 | `encounter_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 开立科室名称；数据库实际字段 |
| 18 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识；数据库实际字段 |
| 19 | `ms_id` | character varying | 64 | — | — | 否 | 否 | — | 医疗服务标识；数据库实际字段 |
| 20 | `ms_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗服务编码；数据库实际字段 |
| 21 | `ms_name` | character varying | 128 | — | — | 否 | 否 | — | 医疗服务名称；数据库实际字段 |
| 22 | `standard_price` | numeric | — | 16 | 6 | 否 | 否 | — | 标准单价；数据库实际字段 |
| 23 | `standard_price_id` | character varying | 64 | — | — | 否 | 否 | — | 标准单价标识；数据库实际字段 |
| 24 | `standard_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 标准金额；数据库实际字段 |
| 25 | `retail_price` | numeric | — | 16 | 6 | 否 | 否 | — | 零售单价；数据库实际字段 |
| 26 | `retail_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 零售金额；数据库实际字段 |
| 27 | `wm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 西药费标志；1:是,0:否 |
| 28 | `tcmpat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中成药费标志；1:是,0:否 |
| 29 | `tcmherb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中草药费标志；1:是,0:否 |
| 30 | `register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 挂号费标志；1:是,0:否 |
| 31 | `medical_service_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医疗服务费标志；1:是,0:否 |
| 32 | `discount_fee` | numeric | — | 16 | 2 | 否 | 否 | — | 优惠金额（优惠明细）；数据库实际字段 |
| 33 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键；数据库实际字段 |
| 34 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码；数据库实际字段 |
| 35 | `exec_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 执行科室名称；数据库实际字段 |
| 36 | `basic_pack_unit_price` | numeric | — | 16 | 4 | 否 | 否 | — | 基本包装单位单价；数据库实际字段 |
| 37 | `basic_pack_unit_amount` | numeric | — | 16 | 4 | 否 | 否 | — | 基本包装单位金额；数据库实际字段 |
| 38 | `no_tcm_drug_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药品费用（不含中药饮片）标志；1:是,0:否 |
| 39 | `oth_drug_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药品费用（另一种规则）标志；1:是,0:否 |
| 40 | `oper_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术费标志；1:是,0:否 |
| 41 | `operating_room_mtrl_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执行科室为手术室的材料费标志；1:是,0:否 |
| 42 | `operating_room_drug_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执行科室为手术室的药费标志；1:是,0:否 |
| 43 | `operating_room_diag_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执行科室为手术室的诊疗费标志；1:是,0:否 |
| 44 | `cu_drug_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执行科室为监护室的药费标志；1:是,0:否 |
| 45 | `cu_diag_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执行科室为监护室的诊疗费标志；1:是,0:否 |
| 46 | `settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 结算日期；数据库实际字段 |
| 47 | `retail_price_unit_factor` | numeric | — | 16 | 4 | 否 | 否 | — | 零售价单位系数；数据库实际字段 |
| 48 | `report_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 报表科室编码；数据库实际字段 |
| 49 | `report_dept_key` | integer | — | 32 | 0 | 否 | 否 | — | 报表科室代理键；数据库实际字段 |
| 50 | `medinsur_type_key` | integer | — | 32 | 0 | 否 | 否 | — | 医保类型代理键；数据库实际字段 |
| 51 | `medinsur_type_no` | character varying | 64 | — | — | 否 | 否 | — | 医保类型编码；数据库实际字段 |
| 52 | `medinsur_type_name` | character varying | 255 | — | — | 否 | 否 | — | 医保类型名称；数据库实际字段 |
| 53 | `outp_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊费用标志；1:是,0:否 |
| 54 | `herb_prepa_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中药制剂标志；1:是,0:否 |
| 55 | `medical_ins_herb_prepa_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医疗机构中药制剂标志；1:是,0:否 |
| 56 | `discount_amount` | numeric | — | 16 | 6 | 否 | 否 | — | 优惠金额；数据库实际字段 |
| 57 | `discount_price` | numeric | — | 16 | 6 | 否 | 否 | — | 优惠单价；数据库实际字段 |
| 58 | `small_package_herb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 小包装标志；1:是,0:否 |
| 59 | `bulk_herb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 散装标志；1:是,0:否 |
| 60 | `material_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 卫生材料费标志；1:是,0:否 |
| 61 | `basic_medicine_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 基本药品费标志；1:是,0:否 |
| 62 | `antibiotic_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物费标志；1:是,0:否 |
| 63 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 64 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 65 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 66 | `lab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验标志 |
| 67 | `exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检查标志 |
| 68 | `charging_item_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 收费大项目代理键 |
| 69 | `charging_item_category_no` | character varying | 64 | — | — | 否 | 否 | — | 收费大项目编码 |
| 70 | `charging_item_category_name` | character varying | 128 | — | — | 否 | 否 | — | 收费大项目名称 |
| 71 | `hvc_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 高值耗材费用标志；1:是,0:否 |
| 72 | `lvc_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 低值耗材费用标志；1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；72 列，主键 hosp_scope_soid, sys_soid, settlement_detail_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
