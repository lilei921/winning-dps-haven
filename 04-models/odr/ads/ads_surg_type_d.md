# ads_surg_type_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_surg_type_d` |
| 对象类型 | TABLE |
| 表注释 | ads_手术(oper)_三四级手术术种明细表 |
| 字段数 | 15 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（快照日期） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `surgery_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术分级维度键 |
| 8 | `surgery_type_code` | character varying | 64 | — | — | 否 | 否 | — | 术种代码 |
| 9 | `snapshot_date` | date | — | — | — | 否 | 否 | — | 快照日期 |
| 10 | `registration_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 备案时间 |
| 11 | `last_performed_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 最近实际开展时间 |
| 12 | `surgery_level3_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 三级手术标志 |
| 13 | `surgery_level4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 四级手术标志 |
| 14 | `registered_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 备案标志 |
| 15 | `actual_performed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实际开展标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
