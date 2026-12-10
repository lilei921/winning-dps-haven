# ads_medtech_lis_iqc_cv_item_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_lis_iqc_cv_item_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_医技(medtech)_检验项目室内质控变异系数汇总 |
| 字段数 | 14 |
| 主键 | `qc_item_id`, `time_key`, `dept_key`, `hospital_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（检测时间） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 科室代理键 |
| 4 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院SOID |
| 5 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 6 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 7 | `qc_item_id` | character varying | 256 | — | — | 是 | 是 | — | 检验项目质量标识（检验项目标识_仪器代码） |
| 8 | `item_id` | character varying | 64 | — | — | 否 | 否 | — | 检验项目标识 |
| 9 | `inst_id` | character varying | 64 | — | — | 否 | 否 | — | 仪器代码（检测系统） |
| 10 | `lab_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验科标志 1:是,0:否 |
| 11 | `iqc_req_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 应开展室内质控标志 1:是,0:否 |
| 12 | `cv_need_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 变异系数有要求标志 1:是,0:否 |
| 13 | `cv_over_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 变异系数超过要求标志 1:是,0:否 |
| 14 | `cv_over_level_cnt` | numeric | — | 4 | 0 | 否 | 否 | — | 超要求浓度水平数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；14 列，主键 qc_item_id, time_key, dept_key, hospital_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
