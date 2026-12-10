# basedata_dict_charge_major_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_charge_major_item` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 16 |
| 主键 | `charging_item_category_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `charging_item_category_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 收费大项目标识 |
| 2 | `charging_item_category_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 收费大项目编码 |
| 3 | `charging_item_category_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 收费大项目代码 |
| 4 | `charging_item_category_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 收费大项目名称 |
| 5 | `outp_invoice_item_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 门诊发票项目代码 |
| 6 | `inp_invoice_item_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 住院发票项目代码 |
| 7 | `outp_accounting_subject_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 门诊会计科目代码 |
| 8 | `inp_accounting_subject_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 住院会计科目代码 |
| 9 | `accounting_item_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 门诊核算项目代码 |
| 10 | `inp_accounting_item_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 住院核算项目代码 |
| 11 | `medical_record_item_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 病案项目代码 |
| 12 | `charging_item_category_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 收费大项目状态 |
| 13 | `outp_med_insur_item_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 门诊医保项目代码 |
| 14 | `outp_med_insur_item_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 门诊医保项目名称 |
| 15 | `inp_med_insur_item_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 住院医保项目代码 |
| 16 | `inp_med_insur_item_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 住院医保项目名称 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；16 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
