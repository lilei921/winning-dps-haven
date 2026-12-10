# dna_sql_script_execute_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dna_sql_script_execute_record` |
| 对象类型 | TABLE |
| 表注释 | SQL脚本执行记录 |
| 字段数 | 9 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | bigint | — | — | — | 是 | 是 | — | id |
| 2 | `script_name` | character varying(255) | 255 | — | — | 否 | 是 | — | sql脚本名称 |
| 3 | `check_value` | character varying(255) | 255 | — | — | 否 | 是 | — | 文件校验值 |
| 4 | `db_type` | character varying(50) | 50 | — | — | 否 | 是 | — | 数据库类型 |
| 5 | `status` | character varying(20) | 20 | — | — | 否 | 否 | — | 执行状态 |
| 6 | `create_uid` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 7 | `create_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 8 | `update_uid` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 9 | `update_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；9 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
