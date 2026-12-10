# ads_thr_rad_trt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_thr_rad_trt_d` |
| 对象类型 | TABLE |
| 表注释 | ads_专科治疗(thr)_放射性粒子植入治疗执行汇总表 |
| 字段数 | 35 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（治疗执行） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生维度键 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 10 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 11 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 12 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 13 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 14 | `indication_correct_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入适应证正确人次 |
| 15 | `bseed_trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入治疗人次 |
| 16 | `pre_tps_done_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入术前TPS完成人次 |
| 17 | `post_dosim_verify_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入术后剂量验证完成人次 |
| 18 | `puncture_major_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入穿刺主要并发症人次 |
| 19 | `puncture_infection_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入穿刺感染人次 |
| 20 | `puncture_bleeding_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入穿刺出血人次 |
| 21 | `puncture_pneumothorax_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入穿刺气胸人次 |
| 22 | `lung_tumor_trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肺部实体肿瘤放射性粒子植入治疗人次 |
| 23 | `puncture_nerve_injury_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入穿刺神经损伤人次 |
| 24 | `rad_injury_major_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入放射损伤主要并发症人次 |
| 25 | `rad_skin_ulcer_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入皮肤溃疡人次 |
| 26 | `superficial_tumor_trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 浅表肿瘤放射性粒子植入治疗人次 |
| 27 | `rad_pneumonitis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入放射性肺炎人次 |
| 28 | `rad_myelitis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入放射性脊髓炎人次 |
| 29 | `bone_adjacent_tumor_trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 骨组织或邻近组织肿瘤放射性粒子植入治疗人次 |
| 30 | `rad_cystitis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入放射性膀胱炎人次 |
| 31 | `pelvic_tumor_trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 盆腔实体肿瘤放射性粒子植入治疗人次 |
| 32 | `rad_enteritis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入放射性肠炎人次 |
| 33 | `abdominal_organ_tumor_trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 腹腔脏器肿瘤放射性粒子植入治疗人次 |
| 34 | `rad_brain_necrosis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射性粒子植入放射性脑坏死人次 |
| 35 | `intracranial_tumor_trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 颅内肿瘤放射性粒子植入治疗人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；35 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
