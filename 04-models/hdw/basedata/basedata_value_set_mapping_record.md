# basedata_value_set_mapping_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_value_set_mapping_record` |
| 对象类型 | TABLE |
| 表注释 | 术语映射记录表 |
| 字段数 | 13 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | — | id |
| 2 | `src_code_system_id` | character varying(255) | 255 | — | — | 否 | 是 | — | 源编码体系id |
| 3 | `src_code_system_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 源编码体系代码 |
| 4 | `src_code_system_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 源编码体系名称 |
| 5 | `target_code_system_id` | character varying(255) | 255 | — | — | 否 | 是 | — | 目标编码体系id |
| 6 | `target_code_system_code` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标编码体系代码 |
| 7 | `target_code_system_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 目标编码体系名称 |
| 8 | `is_done` | character varying(255) | 255 | — | — | 否 | 否 | — | 是否映射完成 |
| 9 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 12 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 13 | `is_del` | character varying(255) | 255 | — | — | 否 | 是 | — | 逻辑删除 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；13 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
