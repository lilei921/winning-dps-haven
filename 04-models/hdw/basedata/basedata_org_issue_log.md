# basedata_org_issue_log

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_org_issue_log` |
| 对象类型 | TABLE |
| 表注释 | 机构下发运行日志 |
| 字段数 | 12 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | — | ID |
| 2 | `config_id` | character varying(255) | 255 | — | — | 否 | 否 | — | 任务名称 |
| 3 | `start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 开始时间 |
| 4 | `end_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 结束时间 |
| 5 | `request_content` | character varying(8000) | 8000 | — | — | 否 | 否 | — | 发送内容 |
| 6 | `response_code` | character varying(10) | 10 | — | — | 否 | 否 | — | 相应结果 |
| 7 | `response_content` | character varying(8000) | 8000 | — | — | 否 | 否 | — | 相应内容 |
| 8 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 11 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 12 | `is_del` | character varying(2) | 2 | — | — | 否 | 否 | — | 逻辑删除 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；12 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
