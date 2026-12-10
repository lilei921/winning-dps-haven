# basedata_value_set_mapping

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_value_set_mapping` |
| 对象类型 | TABLE |
| 表注释 | 术语映射 |
| 字段数 | 22 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | — | 映射ID |
| 2 | `value_set_mapping_record_id` | character varying(255) | 255 | — | — | 否 | 是 | — | 术语映射记录ID |
| 3 | `concept_domain_id` | character varying(255) | 255 | — | — | 否 | 是 | — | 概念域ID |
| 4 | `concept_domain_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 概念域名称 |
| 5 | `src_id` | character varying(255) | 255 | — | — | 否 | 是 | — | 源值ID |
| 6 | `src_code` | character varying(255) | 255 | — | — | 否 | 是 | — | 源值编码 |
| 7 | `src_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 源值名称 |
| 8 | `src_code_system_id` | character varying(255) | 255 | — | — | 否 | 是 | — | 源值编码体系ID |
| 9 | `src_code_system_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 源值编码体系编码 |
| 10 | `src_code_system_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 源值编码体系名称 |
| 11 | `target_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标值ID |
| 12 | `target_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标值编码 |
| 13 | `target_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标值名称 |
| 14 | `target_code_system_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标编码体系ID |
| 15 | `target_code_system_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标编码体系编码 |
| 16 | `target_code_system_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标编码体系名称 |
| 17 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 18 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 19 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 20 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 21 | `is_del` | character varying(255) | 255 | — | — | 否 | 否 | — | 逻辑删除 |
| 22 | `src_code_system_no` | character varying(255) | 255 | — | — | 否 | 否 | — | 原始内码 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；22 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
