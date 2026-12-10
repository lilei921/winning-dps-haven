# ads_ped_ip_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_ped_ip_dis_d` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 25 |
| 主键 | `time_key`, `hospital_soid`, `sys_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | CURRENT_TIMESTAMP | — |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | — |
| 4 | `dept_key` | character varying | 64 | — | — | 否 | 否 | — | — |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | — |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | — |
| 7 | `encounter_key` | character varying | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | — |
| 9 | `neo_jaundice_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 10 | `neo_jd_severe_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 11 | `neo_jd_severe_abr_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 12 | `neo_jd_severe_mri_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 13 | `neo_jd_hearing_abn_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 14 | `neo_bind_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 15 | `neo_bind_mri_abn_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 16 | `epi_g40_dis_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 17 | `epi_g40_veeg_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 18 | `epi_g40_mri_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 19 | `epi_g41_dis_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 20 | `epi_g41_veeg_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 21 | `epi_g41_mri_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 22 | `asphyxia_resus_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 23 | `asphyxia_hypo_assess_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 24 | `asphyxia_hypo_need_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 25 | `asphyxia_hypo_6h_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；25 列，主键 time_key, hospital_soid, sys_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
