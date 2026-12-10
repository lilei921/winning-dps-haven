# dim_time

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_time` |
| 对象类型 | TABLE |
| 表注释 | dim_全院(enp)_时间 |
| 字段数 | 20 |
| 主键 | `time_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 日期代理键 |
| 2 | `month_key` | character varying | 32 | — | — | 否 | 否 | — | 月代理键 |
| 3 | `month_no` | character varying | 32 | — | — | 否 | 否 | — | 月编码 |
| 4 | `month_name` | character varying | 32 | — | — | 否 | 否 | — | 月度 |
| 5 | `quarter_key` | character varying | 32 | — | — | 否 | 否 | — | 季代理键 |
| 6 | `quarter_no` | numeric | — | 19 | 0 | 否 | 否 | — | 季编码 |
| 7 | `quarter_name` | character varying | 32 | — | — | 否 | 否 | — | 季度 |
| 8 | `year_key` | character varying | 32 | — | — | 否 | 否 | — | 年代理键 |
| 9 | `year_no` | character varying | 32 | — | — | 否 | 否 | — | 年编码 |
| 10 | `year_name` | character varying | 32 | — | — | 否 | 否 | — | 年度 |
| 11 | `week_key` | character varying | 32 | — | — | 否 | 否 | — | 周代理键 |
| 12 | `week_no` | character varying | 32 | — | — | 否 | 否 | — | 周编码 |
| 13 | `week_name` | character varying | 32 | — | — | 否 | 否 | — | 周 |
| 14 | `week_day` | character varying | 32 | — | — | 否 | 否 | — | 周顺序 |
| 15 | `week_day_name` | character varying | 32 | — | — | 否 | 否 | — | 周顺序名称 |
| 16 | `is_holiday` | numeric | — | 19 | 0 | 否 | 否 | — | 是否是节假日(0:工作日；1:假日) |
| 17 | `holiday_name` | character varying | 32 | — | — | 否 | 否 | — | 节假日名称 |
| 18 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | ''::character varying | 系统SOID |
| 19 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 20 | `time_key_int` | numeric | — | 19 | 0 | 否 | 否 | — | 日期代理键-可视化虚拟字段 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；20 列，主键 time_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
