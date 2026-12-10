# dws_et_resus_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_et_resus_d` |
| 对象类型 | TABLE |
| 表注释 | 急诊复苏业务表 |
| 字段数 | 53 |
| 主键 | `sys_soid`, `et_resus_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 院区范围标识，主键1 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统范围标识，主键2 |
| 3 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 4 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 6 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志，1:是,0:否 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志，1:删除,0:正常 |
| 8 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统 |
| 9 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识，关联 DWS_OP_ENCOUNTER_D |
| 10 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识，关联 DWS_OP_ENCOUNTER_D |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键，关联 dim_encounter_type |
| 12 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 13 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 14 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称，急诊/门诊/住院/体检等 |
| 15 | `et_resus_id` | character varying | 64 | — | — | 是 | 是 | — | 急诊抢救记录标识 |
| 16 | `resus_adm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入抢救室时间，主要统计时间 |
| 17 | `resus_leave_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 离抢救室时间 |
| 18 | `resus_stay_minutes` | numeric | — | 8 | 2 | 否 | 否 | — | 抢救室滞留时长(分钟)，离抢救室-入抢救室;排除死亡 |
| 19 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键，dim_hospital |
| 20 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 21 | `hospital_name` | character varying | 128 | — | — | 否 | 否 | — | 医疗机构名称 |
| 22 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键，dim_dept |
| 23 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 24 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 25 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 26 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键，dim_doctor |
| 27 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 28 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编号 |
| 29 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 医生名称 |
| 30 | `cpr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心肺复苏标志，1:实施CPR,0:否 |
| 31 | `cpr_quality_monitor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CPR质量监测标志，1:是,0:否;按压质量/ETCO2至少一项 |
| 32 | `cardiac_arrest_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心脏骤停标志，1:是,0:否 |
| 33 | `prehospital_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 院前心脏骤停标志，1:院前,0:院内;首发地点 |
| 34 | `resus_success_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复苏成功标志，1:成功,0:未成功;ROSC>=20min |
| 35 | `post_resus_coma_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复苏后昏迷标志，1:是,0:否 |
| 36 | `ttm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 目标体温管理标志，1:是,0:否;32-36度>=24h |
| 37 | `disch_survive_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院存活标志，1:存活,0:死亡 |
| 38 | `ecpr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ECPR实施标志，1:是,0:否;ECMO辅助CPR |
| 39 | `ecpr_duration_min` | numeric | — | 8 | 2 | 否 | 否 | — | ECPR实施时长(分钟)，ECPR开始至结束 |
| 40 | `resus_adm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抢救室收治标志，1:是,0:否 |
| 41 | `resus_leave_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 离抢救室标志，1:是,0:否 |
| 42 | `cpr_performed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实施CPR标志，1:是,0:否 |
| 43 | `ca_resus_success_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心脏骤停复苏成功标志，1:成功,0:未成功;限CA患者 |
| 44 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 45 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 46 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 47 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 48 | `encounter_type_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型标识 |
| 49 | `survive_hours` | numeric | — | 18 | 2 | 否 | 否 | — | 抢救后存活小时数 |
| 50 | `survive_to_next_resus_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 存活至下一次抢救标识 |
| 51 | `cpr_family_refuse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CPR家属拒绝排除标志；1:是(家属要求不再CPR,需排除),0:否; TAG物化:CPR家属拒绝排除标志 |
| 52 | `non_death_exit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非死亡离开抢救室标志；1:是(离开抢救室方式≠死亡),0:否; TAG物化:非死亡离开抢救室标志 |
| 53 | `ecmo_circulation_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 体外循环开始时间；ECPR实施时间统计基准；与清单事件时间字段 ecmo_circulation_start_time 对应；无需单独STAT_DATE |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；53 列，主键 sys_soid, et_resus_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
