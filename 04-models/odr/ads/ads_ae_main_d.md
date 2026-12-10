# ads_ae_main_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_ae_main_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_AE_MAIN_D_门诊不良事件日汇总表 |
| 字段数 | 26 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `qc_aem_rpt_enc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 不良事件上报例数 |
| 2 | `ae_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 不良事件类型维度键 |
| 3 | `ae_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 不良事件等级维度键 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 5 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（不良事件发生时间） |
| 6 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 事件发生科室代理键 |
| 7 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 8 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 9 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 10 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 11 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 12 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省(自治区、直辖市)代理键 |
| 13 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市(地区、州)代理键 |
| 14 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县(区)代理键 |
| 15 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 16 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊医生代理键 |
| 17 | `diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊诊断代理键 |
| 18 | `outp_ae_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊不良事件例数 |
| 19 | `pn_ntr_ae_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肠外营养治疗不良事件上报例数 |
| 20 | `en_ntr_ae_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肠内营养治疗不良事件上报例数 |
| 21 | `dn_ntr_ae_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 膳食营养治疗不良事件上报例数 |
| 22 | `mae_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 药品不良反应上报例数 |
| 23 | `serious_or_new_adr_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 严重或新的药品不良反应上报例数 |
| 24 | `med_error_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 用药错误报告例数 |
| 25 | `med_error_ci_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | C-I级用药错误报告例数 |
| 26 | `iol_ae_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 互联网诊疗不良事件上报例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
