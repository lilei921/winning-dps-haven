# dws_outp_inf_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_outp_inf_d` |
| 对象类型 | TABLE |
| 表注释 | dws_感染性疾病(INF)_门诊感染性疾病业务表 |
| 字段数 | 26 |
| 主键 | `encounter_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联维度：dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 6 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 8 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 9 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 10 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 11 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 业务主键，关联DWS_OUTP_ENCOUNTER_D获取性别/医保/科室信息 |
| 12 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 13 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 门诊病历号 |
| 14 | `visit_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 就诊时间 主要统计时间 |
| 15 | `flu_diagnosis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 流感诊断标志 1:是（ICD-10 J09-J11）,0:否 |
| 16 | `abx_systemic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用抗菌药物标志（全身给药） 1:是（口服/肌肉注射/静脉滴注/静脉注射）,0:否 |
| 17 | `diarr_diagnosis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性腹泻诊断标志 1:是（ICD-10 A00-A09）,0:否 |
| 18 | `flu_avdrug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用抗流感病毒药物标志 1:是,0:否 |
| 19 | `flu_avdrug_pathpos_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗流感病毒药物使用前病原学阳性标志 1:是,0:否 |
| 20 | `diarr_pathpos_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性腹泻病原学诊断阳性标志 1:是,0:否 |
| 21 | `fluid_therapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 行补液治疗标志 1:是,0:否 |
| 22 | `ors_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用口服补液盐（ORS）标志 1:是,0:否 |
| 23 | `hcv_ab_first_pos_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次检出HCV抗体阳性标志 1:是,0:否 |
| 24 | `hcv_rna_test_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 行HCV-RNA检测标志 1:是,0:否 |
| 25 | `hcv_rna_pos_flag` | numeric | — | 4 | 0 | 否 | 否 | — | HCV-RNA阳性标志 1:是,0:否 |
| 26 | `hcv_antiviral_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 行抗病毒治疗标志（HCV） 1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，主键 encounter_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
