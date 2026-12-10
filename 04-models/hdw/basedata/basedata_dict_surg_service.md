# basedata_dict_surg_service

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_surg_service` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 14 |
| 主键 | `cs_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cs_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 临床服务OID |
| 2 | `cs_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 临床服务编码，即his对应id |
| 3 | `cs_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 临床服务名称 |
| 4 | `cs_category_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | 服务分类OID |
| 5 | `cs_category_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 服务分类编码 |
| 6 | `cs_category_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 服务分类名称 |
| 7 | `cs_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 服务状态 |
| 8 | `cs_type_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 临床服务类型代码 |
| 9 | `ref_price` | character varying(255) | 255 | — | — | 否 | 否 | — | 参考价格 |
| 10 | `surgery_level_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 手术等级代码 |
| 11 | `icd_cm_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 手术操作编码代码 |
| 12 | `surgical_incision_level_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 切口等级代码 |
| 13 | `day_surgery_flag` | character varying(255) | 255 | — | — | 否 | 否 | — | 日间手术标 |
| 14 | `bs_composite_list` | character varying(10) | 10 | — | — | 否 | 否 | — | 服务费用列表 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；14 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
