# basedata_dict_medicine

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_medicine` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 20 |
| 主键 | `medicine_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medicine_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 药品商品标识 |
| 2 | `medicine_primary_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品商品主编码 |
| 3 | `medicine_name_chinese` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品名称 |
| 4 | `commodity_name_chinese` | character varying(255) | 255 | — | — | 否 | 否 | — | 商品名中文 |
| 5 | `commodity_name_english` | character varying(255) | 255 | — | — | 否 | 否 | — | 商品名英文 |
| 6 | `medicine_name_english` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品名称(英文) |
| 7 | `medicine_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 商品状态 |
| 8 | `manufacturer_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | 生产厂家OID标识 |
| 9 | `medicine_source_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品来源代码 |
| 10 | `pack_spec` | character varying(255) | 255 | — | — | 否 | 否 | — | 包装规格 |
| 11 | `basic_pack_unit_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 基本包装单位代码 |
| 12 | `retail_pack_unit_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 零售价包装单位代码 |
| 13 | `retail_pack_conv_factor` | character varying(255) | 255 | — | — | 否 | 否 | — | 零售价包装系数 |
| 14 | `cadn_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品通用名标识 |
| 15 | `antibactrl_level_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 抗菌药物等级代码 |
| 16 | `nedl_flag` | character varying(255) | 255 | — | — | 否 | 否 | — | 国家基本药物目录标志 |
| 17 | `nation_monitored_medicine_flag` | character varying(255) | 255 | — | — | 否 | 否 | — | 国家重点监控药品标志 |
| 18 | `aval_packing_unit` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品商品可用包装单位 |
| 19 | `med_insti_basic_data_mapping` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品贯标医疗保险数据对照 |
| 20 | `medicine_price` | character varying(255) | 255 | — | — | 否 | 否 | — | 药品商品价格 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；20 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
