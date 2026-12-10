# basedata_dict_check_service

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_check_service` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 10 |
| 主键 | `cs_oid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cs_oid` | character varying(255) | 255 | — | — | 是 | 是 | — | 主键标识OID |
| 2 | `cs_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 临床服务编码，即his对应id |
| 3 | `cs_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 临床服务名称 |
| 4 | `cs_status` | character varying(255) | 255 | — | — | 否 | 否 | — | 服务状态 |
| 5 | `cs_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | 临床服务描述 |
| 6 | `cs_category_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | 服务分类OID |
| 7 | `cs_category_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 服务分类编码 |
| 8 | `cs_category_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 服务分类名称 |
| 9 | `cs_type_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 临床服务类型代码 |
| 10 | `ref_price` | character varying(255) | 255 | — | — | 否 | 否 | — | 参考价格 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；10 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
