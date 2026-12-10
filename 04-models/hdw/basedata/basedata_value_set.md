# basedata_value_set

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_value_set` |
| 对象类型 | TABLE |
| 表注释 | 术语数据集（字典数据） |
| 字段数 | 19 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | — | 数据ID |
| 2 | `code` | character varying(255) | 255 | — | — | 否 | 是 | — | 编码 |
| 3 | `name` | character varying(255) | 255 | — | — | 否 | 是 | — | 名称 |
| 4 | `pinyin` | character varying(255) | 255 | — | — | 否 | 否 | — | 名称拼音码 |
| 5 | `wubi` | character varying(255) | 255 | — | — | 否 | 否 | — | 名称五笔码 |
| 6 | `definition` | character varying(255) | 255 | — | — | 否 | 否 | — | 说明 |
| 7 | `parent_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 上级数据ID |
| 8 | `concept_domain_id` | character varying(255) | 255 | — | — | 否 | 是 | — | 概念域ID |
| 9 | `concept_domain_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 概念域名称 |
| 10 | `code_system_id` | character varying(255) | 255 | — | — | 否 | 是 | — | 编码体系ID |
| 11 | `code_system_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 编码体系编码 |
| 12 | `code_system_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 编码体系名称 |
| 17 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 18 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 19 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 20 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 21 | `is_del` | character varying(255) | 255 | — | — | 否 | 否 | — | 逻辑删除 |
| 22 | `mdm_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 23 | `value_set_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；19 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
