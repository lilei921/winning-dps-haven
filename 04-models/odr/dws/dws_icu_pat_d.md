# dws_icu_pat_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_icu_pat_d` |
| 对象类型 | TABLE |
| 表注释 | dws_重症医学(icu)_ICU患者在院快照日表 |
| 字段数 | 51 |
| 主键 | `hosp_scope_soid`, `encounter_id`, `snapshot_at`, `icu_patient_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 2 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 3 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 4 | `cvc_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血管导管使用标志 |
| 5 | `urinary_catheter_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 导尿管使用标志 |
| 6 | `sepsis_shock_diag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性休克诊断标志 |
| 7 | `sepsis3h_bundle_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性休克3h-bundle完成标志 |
| 8 | `sepsis6h_bundle_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性休克6h-bundle完成标志 |
| 9 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构 |
| 10 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统来源 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 12 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 14 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志 |
| 15 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志 |
| 16 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统 |
| 17 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 住院就诊标识 |
| 18 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 19 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间 |
| 20 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 21 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 22 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 23 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 24 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 25 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 26 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 27 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 28 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识 |
| 29 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编号 |
| 30 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 31 | `adm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入区时间 |
| 32 | `icu_los_hours` | numeric | — | 19 | 2 | 否 | 否 | — | ICU住院时长(小时) |
| 33 | `acute_brain_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急性脑损伤标志 |
| 34 | `mod_severe_ards_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中重度ARDS标志 |
| 35 | `icu_over48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入住ICU超48h标志 |
| 36 | `antibiotic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用抗菌药物标志 |
| 37 | `pre_abx_send_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物前送检标志 |
| 38 | `dvt_prophylaxis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DVT预防标志 |
| 39 | `prone_position_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 俯卧位通气治疗标志 |
| 40 | `analgesia_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 镇痛评估标志 |
| 41 | `sedation_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 镇静评估标志 |
| 42 | `consciousness_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 意识评估标志 |
| 43 | `en_48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 48h内EN启动标志 |
| 44 | `death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 死亡标志 |
| 45 | `brain_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院时脑死亡标志 |
| 46 | `organ_donor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 器官捐献标志 |
| 47 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 48 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 49 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 50 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 51 | `icu_patient_id` | character varying | 64 | — | — | 是 | 是 | — | ICU患者记录ID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；51 列，主键 hosp_scope_soid, encounter_id, snapshot_at, icu_patient_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
