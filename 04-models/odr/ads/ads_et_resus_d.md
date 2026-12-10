# ads_et_resus_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_et_resus_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_急诊(et)_急诊复苏明细表 |
| 字段数 | 47 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（抢救开始时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `et_resus_id` | character varying | 64 | — | — | 否 | 否 | — | 复苏记录ID（去重业务主键） |
| 8 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 9 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 10 | `resus_adm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 抢救室收入时间 |
| 11 | `resus_leave_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 离开抢救室时间 |
| 12 | `resus_stay_minutes` | numeric | — | 19 | 2 | 否 | 否 | — | 抢救室滞留时长（分钟） |
| 13 | `cpr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 行CPR标志 |
| 14 | `cpr_quality_monitor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CPR质量监测标志 |
| 15 | `cardiac_arrest_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心脏骤停标志 |
| 16 | `prehospital_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 院前心脏骤停标志 |
| 17 | `resus_success_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复苏成功标志 |
| 18 | `post_resus_coma_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复苏成功后昏迷标志 |
| 19 | `ttm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 目标体温管理实施标志 |
| 20 | `disch_survive_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院存活标志 |
| 21 | `ecpr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实施ECPR标志 |
| 22 | `ecpr_duration_min` | numeric | — | 19 | 2 | 否 | 否 | — | ECPR实施时长（分钟） |
| 23 | `cpr_performed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 已行CPR标志 |
| 24 | `ca_resus_success_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心脏骤停复苏成功标志 |
| 25 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 26 | `resus_adm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抢救室收治标志，1:是,0:否 |
| 27 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 28 | `cpr_family_refuse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CPR家属拒绝排除标志 |
| 29 | `ecmo_circulation_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 体外循环开始时间 |
| 30 | `non_death_exit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非死亡离开抢救室标志 |
| 31 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 32 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 33 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源ETL时间 |
| 34 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 系统数据来源 |
| 35 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 36 | `em_resus_success_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03034237 急诊抢救成功例次数 |
| 37 | `ip_resus_success_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03034238 住院抢救成功例次数 |
| 38 | `em_resus_adm_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03034239 急诊抢救人次 |
| 39 | `ip_resus_adm_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI03034240 住院抢救人次 |
| 40 | `cpr_quality_monitor_resus_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080595 进行CPR质量监测的急诊抢救人次 |
| 41 | `inhos_ca_resus_success_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080599 复苏成功的院内心脏骤停急诊抢救人次 |
| 42 | `inhos_ca_cpr_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080600 行CPR的院内心脏骤停急诊抢救人次 |
| 43 | `cpr_resus_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080596 行CPR的急诊抢救人次 |
| 44 | `prehos_ca_cpr_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080598 行CPR的院前心脏骤停急诊抢救人次 |
| 45 | `post_resus_coma_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080602 复苏成功后昏迷的急诊抢救人次 |
| 46 | `prehos_ca_resus_success_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080597 复苏成功的院前心脏骤停急诊抢救人次 |
| 47 | `post_resus_coma_ttm_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080601 实施目标体温管理的复苏成功后昏迷急诊抢救人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；47 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
