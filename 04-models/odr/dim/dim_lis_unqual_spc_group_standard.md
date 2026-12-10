# dim_lis_unqual_spc_group_standard

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_lis_unqual_spc_group_standard` |
| 对象类型 | TABLE |
| 表注释 | dim_医技(medtech)_标准不合格标本工作组 |
| 字段数 | 4 |
| 主键 | `stat_standard_unqual_spc_grp_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `stat_standard_unqual_spc_grp_key` | integer | — | 32 | 0 | 是 | 是 | nextval('"SEQ_dim_lis_unqual_spc_group_standard"'::regclass) | 标准不合格标本工作组代理键 |
| 2 | `stat_standard_unqual_spc_grp_no` | character varying | 64 | — | — | 否 | 否 | — | 标准不合格标本工作组编码 |
| 3 | `stat_standard_unqual_spc_grp_name` | character varying | 128 | — | — | 否 | 否 | — | 标准不合格标本工作组名称 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 抽取时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；4 列，主键 stat_standard_unqual_spc_grp_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
