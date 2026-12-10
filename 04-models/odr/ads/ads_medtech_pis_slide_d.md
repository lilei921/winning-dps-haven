# ads_medtech_pis_slide_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_pis_slide_d` |
| 对象类型 | TABLE |
| 表注释 | ads_医技检查(medtech)_病理切片汇总表 |
| 字段数 | 13 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间维度键 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联维度表dim_dept |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID 业务主键4 |
| 7 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构soid 业务主键3 |
| 8 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 9 | `stain_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 染色类型代理键 |
| 10 | `he_stain_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 苏木精-伊红染色法（HE）染色切片数 |
| 11 | `he_stain_good_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 苏木精-伊红染色法（HE）染色优良切片数 |
| 12 | `ihc_stain_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 免疫组化染色切片数 |
| 13 | `ihc_stain_good_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 免疫组化染色优良切片数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；13 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
