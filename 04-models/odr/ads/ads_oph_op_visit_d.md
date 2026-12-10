# ads_oph_op_visit_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_oph_op_visit_d` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 15 |
| 主键 | `hospital_soid`, `time_key`, `encounter_id`, `sys_soid` |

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
| 9 | `oph_op_total_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 10 | `oph_op_eye_tumor_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 11 | `oph_op_eye_tumor_tnm_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | — |
| 12 | `oph_op_cornulcer_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 眼科门诊角膜溃疡或角膜炎人次 |
| 13 | `oph_op_cornulcer_patho_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 眼科门诊角膜溃疡或角膜炎患者病原学检查人次 |
| 14 | `oph_op_refr_axial_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 儿童青少年屈光不正患者门诊眼轴检查年频次 |
| 15 | `oph_op_myopia_atropine_cnt` | integer | — | 32 | 0 | 否 | 否 | 0 | 儿童青少年近视患者使用低浓度阿托品门诊复诊年频次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，主键 hospital_soid, time_key, encounter_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
