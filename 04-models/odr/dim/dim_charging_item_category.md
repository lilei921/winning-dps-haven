# dim_charging_item_category

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_charging_item_category` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_收费大项目 |
| 字段数 | 75 |
| 主键 | `sys_soid`, `charging_item_category_no`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `charging_item_category_key` | numeric | — | 19 | 0 | 否 | 是 | — | 收费大项目代理键 |
| 6 | `charging_item_category_no` | character varying | 64 | — | — | 是 | 是 | — | 收费大项目代码 |
| 7 | `charging_item_category_name` | text | — | — | — | 否 | 是 | — | 收费大项目名称 |
| 8 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 当前是否可用 |
| 9 | `outp_bill_code` | character varying | 64 | — | — | 否 | 否 | — | 原医信门诊收费大项目代码 |
| 10 | `inp_bill_code` | character varying | 64 | — | — | 否 | 否 | — | 原医信住院收费大项目代码 |
| 11 | `charging_item_category_name_other` | text | — | — | — | 否 | 否 | — | 收费大项目名称别名 |
| 12 | `rdhy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 摄片费标志 |
| 13 | `scopy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 透视费标志 |
| 14 | `blo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血费标志 |
| 15 | `oxy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输氧费标志 |
| 16 | `wm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 西药费标志 |
| 17 | `tcmpat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中成药费标志 |
| 18 | `tcmherb_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中草药费标志 |
| 19 | `oth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 其他费用标志 |
| 20 | `register_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 挂号费标志 |
| 21 | `oper_fee_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术费标志 |
| 22 | `drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药品费标志 |
| 23 | `trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 治疗费标志 |
| 24 | `oper_matl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术材料费标志 |
| 25 | `medinsur_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检查费标志 |
| 26 | `labtest_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验费标志 |
| 27 | `mtrl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 材料费标志 |
| 28 | `ms_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医疗服务标志 |
| 29 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | ''::character varying | 系统SOID |
| 30 | `outp_invoice_item_key` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊发票项目代理键 |
| 31 | `outp_invoice_item_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊发票项目代码 |
| 32 | `outp_invoice_item_name` | text | — | — | — | 否 | 否 | — | 门诊发票项目名称 |
| 33 | `inp_invoice_item_key` | numeric | — | 19 | 0 | 否 | 否 | — | 住院发票项目代理键 |
| 34 | `inp_invoice_item_no` | character varying | 64 | — | — | 否 | 否 | — | 住院发票项目代码 |
| 35 | `inp_invoice_item_name` | text | — | — | — | 否 | 否 | — | 住院发票项目名称 |
| 36 | `stat_standard_ci_category_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 37 | `stat_standard_ci_category_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 38 | `stat_standard_ci_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 39 | `no_tcm_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药品标志（不含饮片） |
| 40 | `nurs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护理费标志 |
| 41 | `clc_diag_reagent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床诊断试剂费用标志 |
| 42 | `tcm_diag_tech_service_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医诊疗技术服务费用标志 |
| 43 | `diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 诊疗费标志 |
| 44 | `charging_item_category_id` | character varying | 64 | — | — | 否 | 否 | — | 收费大项目标识 |
| 45 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 46 | `source_charging_item_category_no` | character varying | 64 | — | — | 否 | 否 | — | 原收费大项目代码 |
| 47 | `outp_invoice_item_code` | character varying | 64 | — | — | 否 | 否 | — | 门诊发票项目编码 |
| 48 | `inp_invoice_item_code` | character varying | 64 | — | — | 否 | 否 | — | 住院发票项目编码 |
| 49 | `outp_accounting_subject_code` | character varying | 64 | — | — | 否 | 否 | — | 门诊会计科目编码 |
| 50 | `outp_accounting_subject_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊会计科目对照序号 |
| 51 | `outp_accounting_subject_name` | character varying | 128 | — | — | 否 | 否 | — | 门诊会计科目对照名称 |
| 52 | `inp_accounting_subject_code` | character varying | 64 | — | — | 否 | 否 | — | 住院会计科目编码 |
| 53 | `inp_accounting_subject_no` | character varying | 64 | — | — | 否 | 否 | — | 住院会计科目对照序号 |
| 54 | `inp_accounting_subject_name` | character varying | 128 | — | — | 否 | 否 | — | 住院会计科目对照名称 |
| 55 | `outp_accounting_item_code` | character varying | 64 | — | — | 否 | 否 | — | 门诊核算项目编码 |
| 56 | `outp_accounting_item_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊核算项目对照序号 |
| 57 | `outp_accounting_item_name` | character varying | 128 | — | — | 否 | 否 | — | 门诊核算项目对照名称 |
| 58 | `inp_accounting_item_code` | character varying | 64 | — | — | 否 | 否 | — | 住院核算项目编码 |
| 59 | `inp_accounting_item_no` | character varying | 64 | — | — | 否 | 否 | — | 住院核算项目对照序号 |
| 60 | `inp_accounting_item_name` | character varying | 128 | — | — | 否 | 否 | — | 住院核算项目对照名称 |
| 61 | `accounting_item_code` | character varying | 64 | — | — | 否 | 否 | — | 核算项目编码 |
| 62 | `accounting_item_no` | character varying | 64 | — | — | 否 | 否 | — | 核算项目对照序号 |
| 63 | `accounting_item_name` | character varying | 128 | — | — | 否 | 否 | — | 核算项目对照名称 |
| 64 | `medical_record_item_code` | character varying | 64 | — | — | 否 | 否 | — | 病历项目编码 |
| 65 | `medical_record_item_no` | character varying | 64 | — | — | 否 | 否 | — | 病历项目对照序号 |
| 66 | `medical_record_item_name` | character varying | 128 | — | — | 否 | 否 | — | 病历项目对照名称 |
| 67 | `nurse_calculate_subject_code` | character varying | 64 | — | — | 否 | 否 | — | 护士核算科目编码 |
| 68 | `nurse_calculate_subject_no` | character varying | 64 | — | — | 否 | 否 | — | 护士核算科目对照序号 |
| 69 | `nurse_calculate_subject_name` | character varying | 128 | — | — | 否 | 否 | — | 护士核算科目对照名称 |
| 70 | `outp_insurace_item_code` | character varying | 64 | — | — | 否 | 否 | — | 门诊医保项目编码 |
| 71 | `outp_insurace_item_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊医保项目对照序号 |
| 72 | `outp_insurace_item_name` | character varying | 128 | — | — | 否 | 否 | — | 门诊医保项目对照名称 |
| 73 | `inp_insurace_item_code` | character varying | 64 | — | — | 否 | 否 | — | 住院医保项目编码 |
| 74 | `inp_insurace_item_no` | character varying | 64 | — | — | 否 | 否 | — | 住院医保项目对照序号 |
| 75 | `inp_insurace_item_name` | character varying | 128 | — | — | 否 | 否 | — | 住院医保项目对照名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；75 列，主键 sys_soid, charging_item_category_no, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
