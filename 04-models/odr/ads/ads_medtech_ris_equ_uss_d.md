# ads_medtech_ris_equ_uss_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_ris_equ_uss_d` |
| 对象类型 | TABLE |
| 表注释 | 医技(medtech)_超声设备质检统计（ADS，按统计日期/科室） |
| 字段数 | 20 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间维度键（统计日期） |
| 2 | `hospital_key` | numeric | — | 4 | 0 | 否 | 否 | — | 医院代理键 |
| 3 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 4 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 5 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源数据更新时间 |
| 6 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 院区SOID |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 数据来源 |
| 8 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 9 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 源系统编码 |
| 10 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 删除标志（0-正常，1-删除） |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL加载时间 |
| 14 | `report_detail_id` | character varying | 64 | — | — | 否 | 否 | — | 质检统计明细ID |
| 15 | `dept_key` | numeric | — | 4 | 0 | 否 | 否 | — | 科室代理键 |
| 16 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室ID |
| 17 | `dept_no` | character varying | 32 | — | — | 否 | 否 | — | 科室编码 |
| 18 | `dept_name` | character varying | 64 | — | — | 否 | 否 | — | 科室名称 |
| 19 | `uss_equ_inuse_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 在用超声仪器数（台） |
| 20 | `uss_equ_qcdone_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 完成质检超声仪器数（台） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；20 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
