# dws_thr_rad_trt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_thr_rad_trt_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_放射治疗执行业务表 |
| 字段数 | 57 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `procedure_id`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `procedure_id` | character varying | 64 | — | — | 是 | 是 | — | 治疗操作标识 |
| 15 | `procedure_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 治疗执行时间 |
| 16 | `treat_mode_code` | character varying | 64 | — | — | 否 | 否 | — | 治疗方式代码 |
| 17 | `treat_mode_name` | character varying | 128 | — | — | 否 | 否 | — | 治疗方式名称 |
| 18 | `bseed_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射性粒子植入治疗标志 |
| 19 | `disch_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 20 | `tps_plan_id` | character varying | 64 | — | — | 否 | 否 | — | TPS治疗计划标识 |
| 21 | `tps_plan_at` | timestamp without time zone | — | — | — | 否 | 否 | — | TPS治疗计划制订时间 |
| 22 | `target_volume_cm3` | numeric | — | 19 | 4 | 否 | 否 | — | 靶区体积cm3 |
| 23 | `prescription_dose_gy` | numeric | — | 19 | 4 | 否 | 否 | — | 处方剂量Gy |
| 24 | `seed_activity_mbq` | numeric | — | 19 | 4 | 否 | 否 | — | 粒子活度MBq |
| 25 | `post_dosim_verify_id` | character varying | 64 | — | — | 否 | 否 | — | 术后剂量验证记录标识 |
| 26 | `post_dosim_verify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 术后剂量验证时间 |
| 27 | `tumor_max_diameter_cm` | numeric | — | 19 | 4 | 否 | 否 | — | 肿瘤最大径cm |
| 28 | `metastasis_lesion_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 转移灶数目 |
| 29 | `max_metastasis_diameter_cm` | numeric | — | 19 | 4 | 否 | 否 | — | 单个转移灶最大径cm |
| 30 | `kps_score` | numeric | — | 19 | 4 | 否 | 否 | — | 卡氏评分 |
| 31 | `expected_survival_months` | numeric | — | 19 | 4 | 否 | 否 | — | 预计生存期月数 |
| 32 | `complication_id` | character varying | 64 | — | — | 否 | 否 | — | 并发症记录标识 |
| 33 | `complication_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 并发症发生时间 |
| 34 | `complication_type_code` | character varying | 64 | — | — | 否 | 否 | — | 并发症类型代码 |
| 35 | `complication_type_name` | character varying | 128 | — | — | 否 | 否 | — | 并发症类型名称 |
| 36 | `lung_solid_tumor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肺部实体肿瘤标志 |
| 37 | `superficial_tumor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 浅表肿瘤标志 |
| 38 | `bone_adjacent_tumor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 骨组织或邻近组织肿瘤标志 |
| 39 | `pelvic_solid_tumor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 盆腔实体肿瘤标志 |
| 40 | `abdominal_organ_tumor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 腹腔脏器肿瘤标志 |
| 41 | `intracranial_tumor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 颅内肿瘤标志 |
| 42 | `intervention_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 介入操作标志 |
| 43 | `indication_correct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入指征正确标志 |
| 44 | `pre_tps_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前TPS完成标志 |
| 45 | `post_dosim_verify_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后剂量验证完成标志 |
| 46 | `puncture_major_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 穿刺相关主要并发症标志 |
| 47 | `puncture_infection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 穿刺相关感染标志 |
| 48 | `puncture_bleeding_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 穿刺相关出血标志 |
| 49 | `puncture_pneumothorax_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 穿刺相关气胸标志 |
| 50 | `puncture_nerve_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 穿刺相关神经损伤标志 |
| 51 | `rad_injury_major_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射性损伤主要并发症标志 |
| 52 | `rad_skin_ulcer_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射性皮肤溃疡标志 |
| 53 | `rad_pneumonitis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射性肺炎标志 |
| 54 | `rad_myelitis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射性脊髓炎标志 |
| 55 | `rad_cystitis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射性膀胱炎标志 |
| 56 | `rad_enteritis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射性肠炎标志 |
| 57 | `rad_brain_necrosis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射性脑坏死标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；57 列，主键 sys_soid, hosp_scope_soid, procedure_id, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
