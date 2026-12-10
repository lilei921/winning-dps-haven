# basedata_dict_generic_drug

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_generic_drug` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 16 |
| 主键 | `cadn_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cadn_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 药品通用标识 |
| 2 | `cadn_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品通用编码 |
| 3 | `cadn_chinese` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品通用名称 |
| 4 | `cadn_english` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品通用名称（英文） |
| 5 | `medicine_type_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品类型代码 |
| 6 | `medicine_spec` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品规格 |
| 7 | `dosage_conv_factor` | character varying(255) | 255 | — | — | 否 | 否 | — | 规格剂量系数 |
| 8 | `dosage_unit_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 剂量单位 |
| 9 | `medicine_dosage_form_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品剂型 |
| 10 | `cadn_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品服务状态 |
| 11 | `basic_pack_unit_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 基本包装单位代码 |
| 12 | `ast_reqired_flag` | character varying(255) | 255 | — | — | 否 | 否 | — | 需皮试标志 |
| 13 | `ast_type_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 皮试类型代码 |
| 14 | `charging_item_category_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 收费大项目代码 |
| 15 | `pharmacology_class_code_list` | text | — | — | — | 否 | 否 | — | 药品服务药理分类信息 |
| 16 | `psychotropics_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 精麻毒放 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；16 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
