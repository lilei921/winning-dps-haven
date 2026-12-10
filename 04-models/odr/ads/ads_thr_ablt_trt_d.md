# ads_thr_ablt_trt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_thr_ablt_trt_d` |
| 对象类型 | TABLE |
| 表注释 | ads_专科治疗(thr)_肿瘤消融治疗执行汇总表 |
| 字段数 | 24 |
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
| 14 | `ablt_indication_ok_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肿瘤消融治疗指征正确人次 |
| 15 | `ablt_trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肿瘤消融治疗人次 |
| 16 | `ablt_completed_lesion_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 实际完成消融的病灶数 |
| 17 | `ablt_plan_lesion_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 计划消融的病灶总数 |
| 18 | `ablt_bleeding_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肿瘤消融大量出血人次 |
| 19 | `ablt_pneumothorax_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肿瘤消融严重气胸人次 |
| 20 | `ablt_organ_injury_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肿瘤消融邻近重要脏器损伤人次 |
| 21 | `ablt_severe_inf_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肿瘤消融严重感染人次 |
| 22 | `ablt_thy_benign_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 甲状腺良性肿瘤消融治疗人次 |
| 23 | `ablt_thy_all_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 甲状腺良恶性肿瘤消融治疗人次 |
| 24 | `ablt_thy_benign_2cm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 小于2cm甲状腺良性肿瘤消融治疗人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；24 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
