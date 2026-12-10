# value_mapping

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空与视图定义已核实。未推断业务语义与外键约束。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 对象名 | `value_mapping` |
| 对象类型 | VIEW |
| 注释 | — |
| 字段数 | 12 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `source_sys_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 2 | `source_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 3 | `source_code` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 4 | `source_name` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 5 | `target_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 6 | `target_code` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 7 | `target_name` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 8 | `target_sys_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 9 | `domain_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 10 | `org_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 11 | `code_system_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 12 | `src_code_system_id` | character varying(255) | 255 | — | — | 否 | 否 | — | — |

## 视图定义

```sql
SELECT s.sys_id AS source_sys_id,     mp.src_id AS source_id,     mp.src_code AS source_code,     mp.src_name AS source_name,     mp.target_id,     mp.target_code,     mp.target_name,     plat.sys_id AS target_sys_id,     mp.concept_domain_id AS domain_id,     o.org_id,     mp.src_code_system_id AS code_system_id,     mp.src_code_system_id    FROM basedata_value_set_mapping mp      JOIN basedata_code_system_x_org o ON o.code_system_id::text = mp.src_code_system_id::text      JOIN basedata_code_system_x_sys s ON s.code_system_id::text = mp.src_code_system_id::text AND mp.is_del::text = '0'::text AND o.is_del::text = '0'::text AND s.is_del::text = '0'::text      LEFT JOIN basedata_code_system plat ON mp.target_code_system_id::text = plat.id::text AND plat.is_del::text = '0'::text;
```

依赖对象：`basedata_value_set_mapping`、`basedata_code_system_x_org`、`basedata_code_system_x_sys`、`basedata_code_system`。

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；12 列。
- 未核实项：业务语义、视图实际使用范围、底层表数据质量。
