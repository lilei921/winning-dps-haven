# basedata_dict_exam_item_category_list

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_dict_exam_item_category_list` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 13 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cs_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | 主表主键标识oid |
| 2 | `exam_item_category_oid` | character varying(64) | 64 | — | — | 否 | 否 | — | 检查项目分类OID |
| 3 | `exam_item_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | 检查项目分类编码 |
| 4 | `exam_item_category_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 检查项目分类名称 |
| 5 | `exam_item_list` | character varying(1024) | 1024 | — | — | 否 | 否 | — | 检查项目 |
| 6 | `cs_exam_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | 检查项目标识 |
| 7 | `cs_exam_item_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 检查项目名称 |
| 8 | `cs_exam_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | 检查项目编码，即his对应id |
| 9 | `cs_exam_item_status` | character varying(20) | 20 | — | — | 否 | 否 | — | 检查项目状态 |
| 10 | `body_site_code_list` | character varying(1024) | 1024 | — | — | 否 | 否 | — | 人体部位 |
| 11 | `charging_item_oid` | character varying(64) | 64 | — | — | 否 | 否 | — | 收费项目OID |
| 12 | `charging_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | 收费项目编码 |
| 13 | `charging_item_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 收费项目名称 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；13 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
