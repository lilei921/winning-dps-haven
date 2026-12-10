# ads_medtech_pis_qc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_pis_qc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_医技(medtech)_病理质控质评汇总 |
| 字段数 | 15 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（质评/质控完成时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `qc_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 质控类型代理键 |
| 8 | `pathol_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病理类型代理键 |
| 9 | `stain_method_key` | numeric | — | 19 | 0 | 否 | 否 | — | 染色方式代理键 |
| 10 | `ihc_eqa_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 免疫组化染色室间质评次数 |
| 11 | `ihc_eqa_pass_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 免疫组化染色室间质评合格次数 |
| 12 | `mol_eqa_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分子病理室间质评次数 |
| 13 | `mol_eqa_pass_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分子病理室间质评合格次数 |
| 14 | `cyto_qc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 细胞学病理抽查质控次数 |
| 15 | `cyto_qc_concordant_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 细胞学质控诊断符合次数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
