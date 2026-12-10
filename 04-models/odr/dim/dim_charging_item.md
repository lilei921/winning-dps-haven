# dim_charging_item

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_charging_item` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_收费项目 |
| 字段数 | 50 |
| 主键 | `charge_item_no`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `charge_item_key` | numeric | — | 19 | 0 | 否 | 否 | — | 收费项目代理键 |
| 6 | `charge_item_id` | character varying | 64 | — | — | 否 | 否 | — | 收费项目标识 |
| 7 | `charge_item_no` | character varying | 64 | — | — | 是 | 是 | — | 收费项目代码 |
| 8 | `charge_item_name` | character varying | 256 | — | — | 否 | 否 | — | 收费项目名称 |
| 9 | `rescue_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抢救项目标志 |
| 10 | `ett_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 气管插管项目标志 |
| 11 | `mechanical_ventilation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 机械通气项目标志 |
| 12 | `special_care_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特级护理项目标志 |
| 13 | `primary_care_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一级护理项目标志 |
| 14 | `secondary_care_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 二级护理项目标志 |
| 15 | `tertiary_care_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级护理项目标志 |
| 16 | `abg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 动脉血气分析项目标志 |
| 17 | `e_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病原学送检项目标志 |
| 18 | `outp_charge_item_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊收费项目代码 |
| 19 | `inp_charge_item_no` | character varying | 64 | — | — | 否 | 否 | — | 住院收费项目代码 |
| 20 | `internal_code` | character varying | 64 | — | — | 否 | 否 | — | 标准项目代码 |
| 21 | `hvc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 高值耗材标志 |
| 22 | `covid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新型冠状病毒项目标志 |
| 23 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 24 | `is_current` | numeric | — | 19 | 0 | 否 | 是 | — | 当前是否可用 |
| 25 | `ms_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医疗服务标志 |
| 26 | `price_no` | character varying | 64 | — | — | 否 | 否 | — | 物价编码 |
| 27 | `stat_standard_charging_item_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 28 | `stat_standard_charging_item_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 29 | `stat_standard_charging_item_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 30 | `charge_item_category_no` | character varying | 64 | — | — | 否 | 否 | — | 收费项目分类编码 |
| 31 | `charge_item_category_name` | character varying | 128 | — | — | 否 | 否 | — | 收费项目分类名称 |
| 32 | `outp_invoice_item_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊发票项目代码编码 |
| 33 | `outp_invoice_item_name` | character varying | 128 | — | — | 否 | 否 | — | 门诊发票项目代码名称 |
| 34 | `inp_invoice_item_no` | character varying | 64 | — | — | 否 | 否 | — | 住院发票项目代码编码 |
| 35 | `inp_invoice_item_name` | character varying | 128 | — | — | 否 | 否 | — | 住院发票项目代码名称 |
| 36 | `outp_accounting_subject_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊会计科目代码编码 |
| 37 | `outp_accounting_subject_name` | character varying | 128 | — | — | 否 | 否 | — | 门诊会计科目代码名称 |
| 38 | `inp_accounting_subject_no` | character varying | 64 | — | — | 否 | 否 | — | 住院会计科目代码编码 |
| 39 | `inp_accounting_subject_name` | character varying | 128 | — | — | 否 | 否 | — | 住院会计科目代码名称 |
| 40 | `outp_accounting_item_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊核算项目代码编码 |
| 41 | `outp_accounting_item_name` | character varying | 128 | — | — | 否 | 否 | — | 门诊核算项目代码名称 |
| 42 | `inp_accounting_item_no` | character varying | 64 | — | — | 否 | 否 | — | 住院核算项目代码编码 |
| 43 | `inp_accounting_item_name` | character varying | 128 | — | — | 否 | 否 | — | 住院核算项目代码名称 |
| 44 | `medical_record_item_no` | character varying | 64 | — | — | 否 | 否 | — | 病案项目编码 |
| 45 | `medical_record_item_name` | character varying | 128 | — | — | 否 | 否 | — | 病案项目名称 |
| 46 | `inp_invoice_item_key` | numeric | — | 19 | 0 | 否 | 否 | — | 住院发票项目代理键 |
| 47 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 48 | `charge_item_no_f5` | character varying | 64 | — | — | 否 | 否 | — | 收费项目代码[标化结果] |
| 49 | `source_charge_item_no` | character varying | 64 | — | — | 否 | 否 | — | 原收费项目代码 |
| 50 | `outp_invoice_item_key` | numeric | — | 9 | 0 | 否 | 否 | — | 门诊发票项目代理键 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；50 列，主键 charge_item_no, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
