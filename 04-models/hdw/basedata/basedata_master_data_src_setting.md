# basedata_master_data_src_setting

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_master_data_src_setting` |
| 对象类型 | TABLE |
| 表注释 | 主数据标准来源设置表 |
| 字段数 | 19 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | — | ID |
| 2 | `name` | character varying(255) | 255 | — | — | 否 | 否 | — | 主数据名称 |
| 3 | `table_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 主数据表名 |
| 4 | `concept_domain_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 概念域ID |
| 5 | `src_org_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 来源机构ID |
| 6 | `src_org_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 来源机构代码 |
| 7 | `src_org_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 来源机构名称 |
| 8 | `src_sys_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 来源系统ID |
| 9 | `src_sys_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 来源系统代码 |
| 10 | `src_sys_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 来源系统名称 |
| 11 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 13 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 14 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 15 | `is_del` | character varying(255) | 255 | — | — | 否 | 否 | — | 逻辑删除 |
| 16 | `is_special` | character varying(1) | 1 | — | — | 否 | 否 | '1'::character varying | — |
| 17 | `is_edited` | character varying(1) | 1 | — | — | 否 | 否 | — | — |
| 18 | `run_state` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 19 | `check_state` | character varying(10) | 10 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；19 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
