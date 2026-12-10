# ads_immu_outp_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_immu_outp_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_免疫学(immu)_免疫学门诊汇总表 |
| 字段数 | 15 |
| 主键 | `time_key`, `dept_key`, `hospital_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 机构维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间维度键 (YYYYMMDD) |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 科室维度键 (执行科室) |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 机构SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `immu_allergy_qty` | numeric | — | 20 | 2 | 否 | 否 | — | 风湿免疫科变态反应就诊患者数 |
| 8 | `immu_anaph_qty` | numeric | — | 20 | 2 | 否 | 否 | — | 风湿免疫科过敏性休克就诊患者数 |
| 9 | `immu_allg_scit_qty` | numeric | — | 20 | 2 | 否 | 否 | — | 风湿免疫科SCIT皮下免疫治疗注射就诊人次 |
| 10 | `immu_allg_sadr_qty` | numeric | — | 20 | 2 | 否 | 否 | — | 风湿免疫科SCIT全身不良反应就诊人次 |
| 11 | `immu_allg_sige_qty` | numeric | — | 20 | 2 | 否 | 否 | — | 风湿免疫科门诊AR/哮喘sIgE检测患者数 |
| 12 | `immu_anaph_epi_qty` | numeric | — | 20 | 2 | 否 | 否 | — | 风湿免疫科门诊过敏性休克肾上腺素使用患者数 |
| 13 | `immu_allg_ait_qty` | numeric | — | 20 | 2 | 否 | 否 | — | 风湿免疫科AR/哮喘AIT脱敏治疗患者数 |
| 14 | `immu_outp_pat_qty` | numeric | — | 20 | 0 | 否 | 否 | — | 风湿免疫科门诊就诊患者数 |
| 15 | `immu_outp_vis_cnt` | numeric | — | 20 | 0 | 否 | 否 | — | 风湿免疫科门诊就诊人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，主键 time_key, dept_key, hospital_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
