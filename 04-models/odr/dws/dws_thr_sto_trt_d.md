# dws_thr_sto_trt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_thr_sto_trt_d` |
| 对象类型 | TABLE |
| 表注释 | 口腔诊疗操作事实表 |
| 字段数 | 49 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `dental_treat_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `dental_treat_id` | character varying | 64 | — | — | 是 | 是 | — | 口腔诊疗操作标识；业务主键，来源 HIS.DENTAL_TREATMENT |
| 13 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识；关联DWS_OUTP_ENCOUNTER_D/DWS_INP_ENCOUNTER_D |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识；关联基础就诊模型获取患者属性 |
| 15 | `dental_treat_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 口腔诊疗类型代理键；关联dim_dental_treat_type |
| 16 | `dental_treat_type_code` | character varying | 64 | — | — | 否 | 否 | — | 口腔诊疗类型代码；口腔诊疗类型标准代码 |
| 17 | `dental_treat_type_no` | character varying | 64 | — | — | 否 | 否 | — | 口腔诊疗类型编码；院内口腔诊疗类型编码 |
| 18 | `dental_treat_type_name` | character varying | 128 | — | — | 否 | 否 | — | 口腔诊疗类型名称；院内口腔诊疗类型名称 |
| 19 | `dental_treat_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 口腔诊疗完成时间；指标统计时间：口腔诊疗完成时间；与清单事件时间字段 dental_treat_time 对应；无需单独STAT_DATE |
| 20 | `endo_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ENDO_TREAT_FLAG；1:是(根管治疗标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 根管治疗 |
| 21 | `ext_bleed_2h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | EXT_BLEED_2H_FLAG；1:是(拔牙后2小时出血标志),0:否; TAG物化:拔牙后出血标志 |
| 22 | `ext_infect_flag` | numeric | — | 4 | 0 | 否 | 否 | — | EXT_INFECT_FLAG；1:是(拔牙后感染标志),0:否; TAG物化:拔牙后感染标志 |
| 23 | `ext_wrong_tooth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | EXT_WRONG_TOOTH_FLAG；1:是(拔牙错误标志),0:否; TAG物化:拔牙错误标志 |
| 24 | `filling_loss_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | FILLING_LOSS_1Y_FLAG；1:是(充填物1年内脱落标志),0:否; TAG物化:充填物脱落标志 |
| 25 | `fixed_prosthesis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | FIXED_PROSTHESIS_FLAG；1:是(固定义齿修复标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 固定义齿修复 |
| 26 | `fpd_loss_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | FPD_LOSS_1Y_FLAG；1:是(固定义齿1年内脱落标志),0:否; TAG物化:固定义齿脱落标志 |
| 27 | `implant_placement_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IMPLANT_PLACEMENT_FLAG；1:是(口腔种植标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 口腔种植 |
| 28 | `implant_postop_bleed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IMPLANT_POSTOP_BLEED_FLAG；1:是(种植术后手术部位出血标志),0:否; TAG物化:种植术后出血标志 |
| 29 | `implant_postop_infect_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IMPLANT_POSTOP_INFECT_FLAG；1:是(种植术后手术部位感染标志),0:否; TAG物化:种植术后感染标志 |
| 30 | `implant_prosthesis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IMPLANT_PROSTHESIS_FLAG；1:是(种植修复标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 种植修复 |
| 31 | `implant_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IMPLANT_TREAT_FLAG；1:是(口腔种植诊疗标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 口腔种植诊疗 |
| 32 | `orthodontic_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ORTHODONTIC_TREAT_FLAG；1:是(口腔正畸治疗标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 口腔正畸 |
| 33 | `ortho_demineral_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ORTHO_DEMINERAL_1Y_FLAG；1:是(正畸1年内牙齿脱矿标志),0:否; TAG物化:正畸牙齿脱矿标志 |
| 34 | `ortho_gingivitis_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ORTHO_GINGIVITIS_1Y_FLAG；1:是(正畸1年内牙龈炎标志),0:否; TAG物化:正畸牙龈炎标志 |
| 35 | `outp_visit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | OUTP_VISIT_FLAG；1:是(门诊就诊标志),0:否; DICT物化:DICT_VISIT.就诊类型 = 门诊 |
| 36 | `periodontal_scaling_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PERIODONTAL_SCALING_FLAG；1:是(牙周刮治标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 牙周刮治 |
| 37 | `perio_abscess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PERIO_ABSCESS_FLAG；1:是(牙周刮治后牙周脓肿标志),0:否; TAG物化:牙周脓肿标志 |
| 38 | `peri_implantitis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PERI_IMPLANTITIS_FLAG；1:是(种植体周围炎标志),0:否; TAG物化:种植体周围炎标志 |
| 39 | `prosthesis_repair_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PROSTHESIS_REPAIR_FLAG；1:是(义齿修复标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 义齿修复 |
| 40 | `prosthesis_rework_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PROSTHESIS_REWORK_FLAG；1:是(修复体返工标志),0:否; TAG物化:修复体返工标志 |
| 41 | `rcf_pain_1w_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RCF_PAIN_1W_FLAG；1:是(根管充填后1周疼痛标志),0:否; TAG物化:根管充填后疼痛标志 |
| 42 | `rcf_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RCF_TREAT_FLAG；1:是(根管充填标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 根管充填 |
| 43 | `removable_prosthesis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | REMOVABLE_PROSTHESIS_FLAG；1:是(活动义齿修复标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 活动义齿修复 |
| 44 | `restorative_filling_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RESTORATIVE_FILLING_FLAG；1:是(牙体充填标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 牙体充填 |
| 45 | `rpd_damage_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RPD_DAMAGE_1Y_FLAG；1:是(活动义齿1年内损坏标志),0:否; TAG物化:活动义齿损坏标志 |
| 46 | `rubber_dam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RUBBER_DAM_FLAG；1:是(橡皮障隔离术标志),0:否; TAG物化:橡皮障隔离术标志 |
| 47 | `scaling_bleed_2h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | SCALING_BLEED_2H_FLAG；1:是(龈上洁治后2小时出血标志),0:否; TAG物化:洁治后出血标志 |
| 48 | `supragingival_scaling_flag` | numeric | — | 4 | 0 | 否 | 否 | — | SUPRAGINGIVAL_SCALING_FLAG；1:是(龈上洁治术标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 龈上洁治 |
| 49 | `tooth_extraction_flag` | numeric | — | 4 | 0 | 否 | 否 | — | TOOTH_EXTRACTION_FLAG；1:是(患牙拔除标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 拔牙 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；49 列，主键 sys_soid, hosp_scope_soid, dental_treat_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
