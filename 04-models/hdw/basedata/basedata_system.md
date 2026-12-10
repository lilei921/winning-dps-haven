# basedata_system

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_system` |
| 对象类型 | TABLE |
| 表注释 | 机构系统表 |
| 字段数 | 13 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | — | 系统ID |
| 2 | `manufacturer` | character varying(255) | 255 | — | — | 否 | 否 | — | 厂商名称 |
| 3 | `code` | character varying(255) | 255 | — | — | 否 | 是 | — | 系统编码 |
| 4 | `name` | character varying(255) | 255 | — | — | 否 | 是 | — | 系统名称 |
| 6 | `version` | character varying(255) | 255 | — | — | 否 | 否 | — | 系统版本 |
| 7 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 8 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 9 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 10 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 11 | `is_del` | character varying(255) | 255 | — | — | 否 | 是 | — | 逻辑删除 |
| 12 | `is_init` | character varying(1) | 1 | — | — | 否 | 否 | — | — |
| 13 | `system_type` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 14 | `mdm_oid` | character varying(255) | 255 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；13 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
