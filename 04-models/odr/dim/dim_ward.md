# dim_ward

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_ward` |
| 对象类型 | TABLE |
| 表注释 | dim_病区(ward)_病区信息 |
| 字段数 | 27 |
| 主键 | `sys_soid`, `ward_no`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 是 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `ward_key` | numeric | — | 19 | 0 | 否 | 是 | — | 病区代理键 |
| 6 | `ward_no` | character varying | 64 | — | — | 是 | 是 | — | 病区编码 |
| 7 | `ward_name` | text | — | — | — | 否 | 是 | — | 病区名称 |
| 8 | `hospital_name` | character varying | 64 | — | — | 否 | 否 | — | 医院名称 |
| 9 | `beds_amount` | numeric | — | 19 | 0 | 否 | 否 | — | 床位数 |
| 10 | `ward_type` | numeric | — | 19 | 0 | 否 | 否 | — | 病区类别 |
| 11 | `record_status` | numeric | — | 19 | 0 | 否 | 否 | — | 记录状态 |
| 12 | `borrowing_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 借床标志 |
| 13 | `spec_ward_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特殊病区标志 |
| 14 | `is_current` | numeric | — | 19 | 0 | 否 | 否 | — | 是否有效 |
| 15 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区id |
| 16 | `comprehensive_ward_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 综合病区标志 |
| 17 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | ''::character varying | 系统SOID |
| 18 | `stat_standard_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 19 | `stat_standard_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 20 | `stat_standard_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 21 | `statistic_flag` | numeric | — | 19 | 0 | 否 | 否 | — | 统计标志 |
| 22 | `branch_id` | character varying | 64 | — | — | 否 | 否 | — | 所属院区id |
| 23 | `branch_no` | character varying | 64 | — | — | 否 | 否 | — | 所属院区编码 |
| 24 | `branch_name` | character varying | 128 | — | — | 否 | 否 | — | 所属院区名称 |
| 25 | `pub_ward_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 公共病区标志 |
| 26 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 27 | `source_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 原病区编码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，主键 sys_soid, ward_no, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
