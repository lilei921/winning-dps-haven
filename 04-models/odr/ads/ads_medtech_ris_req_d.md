# ads_medtech_ris_req_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_ris_req_d` |
| 对象类型 | TABLE |
| 表注释 | ads_医技(medtech)_医技检验申请分析 |
| 字段数 | 14 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键(申请时间) |
| 2 | `encounter_type_key` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 4 | `req_ward_key` | numeric | — | 4 | 0 | 否 | 否 | — | 申请病区代理键 |
| 5 | `req_doctor_key` | numeric | — | 4 | 0 | 否 | 否 | — | 申请医生代理键 |
| 6 | `exec_dept_key` | numeric | — | 4 | 0 | 否 | 否 | — | 检验科室代理键 |
| 7 | `req_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 申请单数量 |
| 8 | `us_req_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 超声申请单数量 |
| 9 | `comp_req_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 完成检查的申请单数量 |
| 10 | `comp_us_req_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 完成检查的超声申请单数量 |
| 11 | `comp_48h_us_req_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 48小时内完成检查的超声申请单数量 |
| 12 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 13 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 14 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | now() | 数据加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；14 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
