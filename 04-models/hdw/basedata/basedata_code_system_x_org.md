# basedata_code_system_x_org

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_code_system_x_org` |
| 对象类型 | TABLE |
| 表注释 | 编码体系机构引用表 |
| 字段数 | 10 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | — | ID |
| 2 | `code_system_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 编码体系ID |
| 3 | `code_system_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 编码体系名称 |
| 4 | `org_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 引用机构ID |
| 5 | `org_name` | character varying(255) | 255 | — | — | 否 | 否 | — | 引用机构名称 |
| 6 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 7 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 8 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 9 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 10 | `is_del` | character varying(255) | 255 | — | — | 否 | 否 | — | 逻辑删除 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；10 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
