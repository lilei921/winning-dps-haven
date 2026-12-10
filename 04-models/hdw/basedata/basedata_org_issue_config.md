# basedata_org_issue_config

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `basedata_org_issue_config` |
| 对象类型 | TABLE |
| 表注释 | 机构下发配置 |
| 字段数 | 14 |
| 主键 | `id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(255) | 255 | — | — | 是 | 是 | — | ID |
| 2 | `issue_name` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 3 | `issue_url` | character varying(255) | 255 | — | — | 否 | 否 | — | 下发地址的url |
| 4 | `issue_licid` | character varying(255) | 255 | — | — | 否 | 否 | — | 发送方授权码 |
| 5 | `issue_appid` | character varying(255) | 255 | — | — | 否 | 否 | — | 发送方系统代码 |
| 6 | `issue_rec_appid` | character varying(255) | 255 | — | — | 否 | 否 | — | 提供方系统代码 |
| 7 | `security_policy` | character varying(50) | 50 | — | — | 否 | 否 | — | 加密策略 |
| 8 | `security_content` | character varying(50) | 50 | — | — | 否 | 否 | — | 加密策略需要的内容 |
| 9 | `is_enable` | character varying(2) | 2 | — | — | 否 | 否 | — | 启停用（0：启用，1：停用） |
| 10 | `created_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 创建人 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 12 | `updated_by` | character varying(255) | 255 | — | — | 否 | 否 | — | 更新人 |
| 13 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 14 | `is_del` | character varying(2) | 2 | — | — | 否 | 否 | — | 逻辑删除 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；14 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
