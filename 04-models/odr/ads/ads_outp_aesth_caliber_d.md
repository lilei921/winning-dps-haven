# ads_outp_aesth_caliber_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_outp_aesth_caliber_d` |
| 对象类型 | TABLE |
| 表注释 | ads_门诊(outp)_医美就诊口径汇总 |
| 字段数 | 13 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | — |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | — |
| 7 | `outp_aesth_surgery_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 8 | `outp_aesth_injection_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 9 | `outp_aesth_phototherapy_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 10 | `outp_aesth_treatment_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 11 | `outp_injection_btx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 12 | `outp_injection_ha_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 13 | `outp_injection_complication_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | — |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；13 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
