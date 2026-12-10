# basedata_dict_charge_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_charge_item` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 12 |
| 主键 | `charging_item_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `charging_item_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 收费项目标识 |
| 2 | `charging_item_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 收费项目编码 |
| 3 | `charging_item_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 收费项目名称 |
| 4 | `charging_item_category_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 5 | `charge_unit` | character varying(255) | 255 | — | — | 否 | 否 | — | 计价单位 |
| 6 | `charging_item_spec` | character varying(255) | 255 | — | — | 否 | 否 | — | 项目规格 |
| 7 | `charging_item_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 收费项目状态 |
| 8 | `hvc_flag` | character varying(255) | 255 | — | — | 否 | 否 | — | 高植耗材标志 |
| 9 | `production_place_type_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 生产地类型 |
| 10 | `supplier_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | 供应商OID |
| 11 | `med_insti_basic_data_mapping` | character varying(255) | 255 | — | — | 否 | 否 | — | 收费项目医疗保险数据对照 |
| 12 | `prices_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；12 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
