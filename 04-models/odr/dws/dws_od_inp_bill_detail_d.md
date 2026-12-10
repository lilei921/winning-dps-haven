# dws_od_inp_bill_detail_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_inp_bill_detail_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_住院计费明细宽表 |
| 字段数 | 77 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `inpatient_bill_detail_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpatient_bill_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 住院账单明细标识；数据库主键；粒度：一行一笔计费明细 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；数据库主键；粒度：一行一笔计费明细 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一笔计费明细 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID；数据库实际字段 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间；数据库实际字段 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 本地时间戳；数据库实际字段 |
| 13 | `encounter_id` | character varying | 128 | — | — | 否 | 否 | — | 就诊标识；数据库实际字段 |
| 14 | `produce_fee_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 产生费用的就诊标识；数据库实际字段 |
| 15 | `bed_id` | character varying | 64 | — | — | 否 | 否 | — | 床位标识；数据库实际字段 |
| 16 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床位编码；数据库实际字段 |
| 17 | `cli_order_item_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱项标识；数据库实际字段 |
| 18 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识；数据库实际字段 |
| 19 | `prescribing_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立科室代理键；数据库实际字段 |
| 20 | `prescribing_dept_no` | character varying | 128 | — | — | 否 | 否 | — | 开立科室编码；数据库实际字段 |
| 21 | `prescribing_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 开立科室名称；数据库实际字段 |
| 22 | `prescribing_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立病区代理键；数据库实际字段 |
| 23 | `prescribing_ward_no` | character varying | 128 | — | — | 否 | 否 | — | 开立病区编码；数据库实际字段 |
| 24 | `prescribing_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 开立病区名称；数据库实际字段 |
| 25 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键；数据库实际字段 |
| 26 | `exec_dept_no` | character varying | 128 | — | — | 否 | 否 | — | 执行科室编码；数据库实际字段 |
| 27 | `exec_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 执行科室名称；数据库实际字段 |
| 28 | `billing_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 记账科室代理键；数据库实际字段 |
| 29 | `billing_dept_no` | character varying | 128 | — | — | 否 | 否 | — | 记账科室编码；数据库实际字段 |
| 30 | `billing_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 记账科室名称；数据库实际字段 |
| 31 | `billing_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 记账病区代理键；数据库实际字段 |
| 32 | `billing_ward_no` | character varying | 128 | — | — | 否 | 否 | — | 记账病区编码；数据库实际字段 |
| 33 | `billing_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 记账病区名称；数据库实际字段 |
| 34 | `billed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 记账时间；数据库实际字段 |
| 35 | `retail_price` | numeric | — | 19 | 4 | 否 | 否 | — | 零售单价；数据库实际字段 |
| 36 | `retail_price_numerator` | numeric | — | 19 | 4 | 否 | 否 | — | 零售单价分子；数据库实际字段 |
| 37 | `retail_price_denominator` | numeric | — | 19 | 4 | 否 | 否 | — | 零售单价分母；数据库实际字段 |
| 38 | `retail_amount` | numeric | — | 19 | 4 | 否 | 否 | — | 零售金额；数据库实际字段 |
| 39 | `standard_price` | numeric | — | 19 | 4 | 否 | 否 | — | 标准单价；数据库实际字段 |
| 40 | `standard_price_id` | character varying | 64 | — | — | 否 | 否 | — | 标准单价标识；数据库实际字段 |
| 41 | `standard_amount` | numeric | — | 19 | 4 | 否 | 否 | — | 标准金额；数据库实际字段 |
| 42 | `rounding_amount` | numeric | — | 19 | 4 | 否 | 否 | — | 舍入金额；数据库实际字段 |
| 43 | `ms_id` | character varying | 64 | — | — | 否 | 否 | — | 医疗服务标识；数据库实际字段 |
| 44 | `antibactrl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物标志；源INP_QCTAG_BILL_SUM.AB_FLAG经ENCOUNTER_ID关联的就诊级贴标，1:是,0:否；非明细级判定，按明细金额汇总含非抗菌费用（住院抗菌药物收入口径风险，2026-09-16经确认按此贴标实现） |
| 45 | `essential_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 基本药物标志；源INP_QCTAG_BILL_DTL.ESSENTIAL_DRUG_FLAG明细级标志，1:是,0:否（应药剂分析住院基本药品费用要求扩充，2026-09-16） |
| 46 | `medinsur_high_price_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医保高价药标志；1:是,0:否 |
| 47 | `herb_falg` | numeric | — | 4 | 0 | 否 | 否 | — | 中草药标识；数据库实际字段 |
| 48 | `mtrl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 材料费标志；1:是,0:否 |
| 49 | `medical_service_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医疗服务费用标志；1:是,0:否 |
| 50 | `tcm_diag_tech_service_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医诊疗技术服务费用标志；1:是,0:否 |
| 51 | `clc_diag_reagent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床诊断试剂费用标志；1:是,0:否 |
| 52 | `wm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 西药费标志；1:是,0:否 |
| 53 | `tcmpat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中成药费标志；1:是,0:否 |
| 54 | `tcmherb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中草药费标志；1:是,0:否 |
| 55 | `retail_price_unit_factor` | numeric | — | 16 | 4 | 否 | 否 | — | 零售价单位系数；数据库实际字段 |
| 56 | `basic_pack_unit_price` | numeric | — | 16 | 4 | 否 | 否 | — | 基本包装单位单价；数据库实际字段 |
| 57 | `basic_pack_unit_amount` | numeric | — | 16 | 4 | 否 | 否 | — | 基本包装单位金额；数据库实际字段 |
| 58 | `diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 诊疗费标志；1:是,0:否 |
| 59 | `oprn_matl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术材料费标志；1:是,0:否 |
| 60 | `operating_room_mtrl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执行科室为手术室的材料费标志；1:是,0:否 |
| 61 | `operating_room_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执行科室为手术室的诊疗费标志；1:是,0:否 |
| 62 | `cu_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执行科室为监护室的诊疗费标志；1:是,0:否 |
| 63 | `ms_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗服务编码；数据库实际字段 |
| 64 | `ms_name` | character varying | 64 | — | — | 否 | 否 | — | 医疗服务名称；数据库实际字段 |
| 65 | `belonged_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 患者所属科室代理健；数据库实际字段 |
| 66 | `belonged_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 患者所属科室标识；数据库实际字段 |
| 67 | `belonged_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 患者所属科室编码；数据库实际字段 |
| 68 | `belonged_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 患者所属科室名称；数据库实际字段 |
| 69 | `planned_exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 执行时间；数据库实际字段 |
| 70 | `herb_prepa_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中药制剂标志；1:是,0:否 |
| 71 | `medical_ins_herb_prepa_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医疗机构中药制剂标志；1:是,0:否 |
| 72 | `admitted_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键；数据库实际字段 |
| 73 | `discharged_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键；数据库实际字段 |
| 74 | `sdq_surg_matl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单病种住院手术一次性医用材料标志；单病种质控标志=是且手术标志=是（INP_QCTAG_ENCOUNTER）且材料费标志=是且手术材料费标志=是时取1；1:是,0:否 |
| 75 | `charging_item_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 收费大项目代理键 |
| 76 | `charging_item_category_no` | character varying | 64 | — | — | 否 | 否 | — | 收费大项目编码 |
| 77 | `charging_item_category_name` | character varying | 128 | — | — | 否 | 否 | — | 收费大项目名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；77 列，主键 hosp_scope_soid, sys_soid, inpatient_bill_detail_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
