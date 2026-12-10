# basedata_master_data_mapping

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_master_data_mapping` |
| 对象类型 | TABLE |
| 表注释 | 主数据映射表 |
| 字段数 | 31 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | nextval('basedata_master_data_mapping_id_seq'::regclass) | ID |
| 2 | `value_set_mapping_record_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 术语映射记录ID |
| 3 | `dict_table_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 数仓字典表名 |
| 4 | `concept_domain_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 概念域ID |
| 5 | `src_org_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 源机构ID |
| 6 | `src_org_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 源机构代码 |
| 7 | `src_org_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 源机构名称 |
| 8 | `src_sys_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 源系统ID |
| 9 | `src_sys_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 源系统代码 |
| 10 | `src_sys_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 源系统名称 |
| 11 | `src_code_system_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 源编码体系ID |
| 12 | `src_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 源值ID |
| 13 | `src_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 源值代码 |
| 14 | `src_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 源值名称 |
| 15 | `target_org_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标机构ID |
| 16 | `target_org_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标机构代码 |
| 17 | `target_org_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标机构名称 |
| 18 | `target_sys_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标系统ID |
| 19 | `target_sys_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标系统代码 |
| 20 | `target_sys_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标系统名称 |
| 21 | `target_code_system_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标编码体系ID |
| 22 | `target_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标值ID |
| 23 | `target_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标值代码 |
| 24 | `target_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标值名称 |
| 25 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 26 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 27 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 28 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 29 | `is_del` | character varying(255) | 255 | — | — | 否 | 否 | — | 逻辑删除 |
| 30 | `src_relate_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 31 | `target_relate_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；31 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
