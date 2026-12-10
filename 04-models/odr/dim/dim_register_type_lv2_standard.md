# dim_register_type_lv2_standard

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_register_type_lv2_standard` |
| 对象类型 | TABLE |
| 表注释 | dim_门诊(outp)门诊就诊_标准二级挂号类别信息 |
| 字段数 | 3 |
| 主键 | `stat_standard_reg_type_lv2_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `stat_standard_reg_type_lv2_key` | numeric | — | 19 | 0 | 是 | 是 | — | 标准二级挂号类别代理健 |
| 2 | `stat_standard_reg_type_lv2_no` | character varying | 64 | — | — | 否 | 否 | — | 标准二级挂号类别编码 |
| 3 | `stat_standard_reg_type_lv2_name` | character varying | 128 | — | — | 否 | 否 | — | 标准二级挂号类别名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；3 列，主键 stat_standard_reg_type_lv2_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
