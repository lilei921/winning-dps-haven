# dim_lis_pat_prop

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_lis_pat_prop` |
| 对象类型 | TABLE |
| 表注释 | dim_医技(medtech)_病人特征 |
| 字段数 | 14 |
| 主键 | `pat_prop_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 是否有效 |
| 8 | `pat_prop_key` | integer | — | 32 | 0 | 是 | 是 | nextval('"SEQ_dim_lis_pat_prop"'::regclass) | 病人特征代码代理键 |
| 9 | `pat_prop_id` | character varying | 64 | — | — | 否 | 否 | — | 病人特征标识 |
| 10 | `pat_prop_no` | character varying | 64 | — | — | 否 | 否 | — | 病人特征编码 |
| 11 | `pat_prop_name` | character varying | 128 | — | — | 否 | 否 | — | 病人特征名称 |
| 12 | `stat_standard_pat_prop_key` | numeric | — | 4 | 0 | 否 | 否 | — | 标准病人特征代理键 |
| 13 | `stat_standard_pat_prop_no` | character varying | 64 | — | — | 否 | 否 | — | 标准病人特征编码 |
| 14 | `stat_standard_pat_prop_name` | character varying | 128 | — | — | 否 | 否 | — | 标准病人特征名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；14 列，主键 pat_prop_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
