# dim_medtech_pis_specimen

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_medtech_pis_specimen` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 14 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID 主键 |
| 4 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID 主键 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 6 | `medtech_pis_specimen_key` | numeric | — | 4 | 0 | 否 | 否 | — | 医技病理标本种类代理键 |
| 7 | `medtech_pis_specimen_id` | character varying | 64 | — | — | 否 | 否 | — | 医技病理标本种类标识 |
| 8 | `medtech_pis_specimen_no` | character varying | 64 | — | — | 否 | 否 | — | 医技病理标本种类编码 主键（业务主键） |
| 9 | `medtech_pis_specimen_name` | character varying | 128 | — | — | 否 | 否 | — | 医技病理标本种类名称 |
| 10 | `stat_standard_specimen_key` | numeric | — | 4 | 0 | 否 | 否 | — | 标准标本种类代理键 标准化映射 |
| 11 | `stat_standard_specimen_no` | character varying | 64 | — | — | 否 | 否 | — | 标准标本种类编码 标准化映射 |
| 12 | `stat_standard_specimen_name` | character varying | 128 | — | — | 否 | 否 | — | 标准标本种类名称 标准化映射 |
| 13 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志 1:是,0:否 |
| 14 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；14 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
