# dim_admission_mode

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_admission_mode` |
| 对象类型 | TABLE |
| 表注释 | dim_住院（inp）_入院通道（身份属性）信息 |
| 字段数 | 4 |
| 主键 | `admission_mode_key`, `admission_mode_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 2 | `admission_mode_key` | numeric | — | 19 | 0 | 是 | 是 | — | 入院通道（身份属性）代理键 |
| 3 | `admission_mode_no` | character varying | 64 | — | — | 是 | 是 | — | 入院通道（身份属性）代码 |
| 4 | `admission_mode_name` | character varying | 64 | — | — | 否 | 否 | — | 入院通道（身份属性）名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；4 列，主键 admission_mode_key, admission_mode_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
