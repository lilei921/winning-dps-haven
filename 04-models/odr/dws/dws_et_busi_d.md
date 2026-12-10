# dws_et_busi_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_et_busi_d` |
| 对象类型 | TABLE |
| 表注释 | dws_急诊急救(et)_急诊业务量 |
| 字段数 | 35 |
| 主键 | `sys_soid`, `inhouseid`, `hospital_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间戳 |
| 5 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 6 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类别代理键 |
| 8 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类别 |
| 9 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 10 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者ID |
| 11 | `inhouseid` | character varying | 64 | — | — | 是 | 是 | — | 急诊业务表主键 |
| 12 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 13 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 业务日期 |
| 14 | `et_reception_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊接诊患者标志 |
| 15 | `et_graded_triage_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊执行分级分诊的患者标志 |
| 16 | `et_level4_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科就诊的Ⅳ级患者标志 |
| 17 | `et_level4_infusion_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 接受静脉输液治疗的急诊IV级患者标志 |
| 18 | `et_cpr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CPR患者标志 |
| 19 | `et_cpr_quality_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 进行CPR质量监测的患者标志 |
| 20 | `et_cpr_inhos_cardiac_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 行CPR的院内心脏骤停患者标志 |
| 21 | `et_cpr_inhos_recovery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复苏成功的院内心脏骤停患者标志 |
| 22 | `et_inhos_arrest_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 院内心脏骤停患者标志 |
| 23 | `et_inhos_arrest_alive_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 院内心脏骤停患者出院时存活患者标志 |
| 24 | `et_septic_shock_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脓毒性休克患者标志 |
| 25 | `et_septic_shock_1hour_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脓毒性休克1小时内使用抗菌药物的患者标志 |
| 26 | `et_wound_evaluate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊创伤患者应用创伤评分系统完成量化评估标志 |
| 27 | `et_wound_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊创伤患者标志 |
| 28 | `et_serious_wound_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重创伤患者标志 |
| 29 | `et_24alive_serious_wound_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊24小时后存活的严重创伤患者标志 |
| 30 | `et_vein_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊中心静脉置管标志 |
| 31 | `et_vein_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊中心静脉置管发生早期血管并发症标志 |
| 32 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院SOID |
| 33 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 34 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除 |
| 35 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；35 列，主键 sys_soid, inhouseid, hospital_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
