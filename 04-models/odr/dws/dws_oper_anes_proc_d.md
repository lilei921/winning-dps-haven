# dws_oper_anes_proc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_oper_anes_proc_d` |
| 对象类型 | TABLE |
| 表注释 | 麻醉专业-手术麻醉过程事实 |
| 字段数 | 102 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `anes_record_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 源系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度代理键 |
| 7 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 8 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型序号 |
| 9 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称 |
| 10 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度代理键 |
| 11 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 麻醉科室标识 |
| 12 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉科室编码 |
| 13 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 麻醉科室名称 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度代理键 |
| 15 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识 |
| 16 | `ward_no` | character varying | 64 | — | — | 否 | 否 | — | 病区编码 |
| 17 | `ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 18 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL处理时间 |
| 19 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志 |
| 20 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 21 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统标识 |
| 22 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 23 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 24 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉医师维度代理键 |
| 25 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医师标识 |
| 26 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医师编码 |
| 27 | `employee_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉医师姓名 |
| 28 | `anes_key` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉方式维度代理键 |
| 29 | `anes_code` | character varying | 64 | — | — | 否 | 否 | — | 麻醉方式编码 |
| 30 | `anes_no` | character varying | 64 | — | — | 否 | 否 | — | 麻醉方式序号 |
| 31 | `anes_name` | character varying | 64 | — | — | 否 | 否 | — | 麻醉方式名称 |
| 32 | `asa_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | ASA分级维度代理键 |
| 33 | `asa_class_code` | character varying | 64 | — | — | 否 | 否 | — | ASA分级编码 |
| 34 | `asa_class_no` | character varying | 64 | — | — | 否 | 否 | — | ASA分级序号 |
| 35 | `asa_class_name` | character varying | 64 | — | — | 否 | 否 | — | ASA分级名称 |
| 36 | `diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 诊断维度代理键 |
| 37 | `diag_code` | character varying | 64 | — | — | 否 | 否 | — | 诊断编码 |
| 38 | `diag_no` | character varying | 64 | — | — | 否 | 否 | — | 诊断序号 |
| 39 | `diag_name` | character varying | 64 | — | — | 否 | 否 | — | 诊断名称 |
| 40 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术操作维度代理键 |
| 41 | `oper_code` | character varying | 64 | — | — | 否 | 否 | — | 手术操作编码 |
| 42 | `oper_no` | character varying | 64 | — | — | 否 | 否 | — | 手术操作序号 |
| 43 | `oper_name` | character varying | 64 | — | — | 否 | 否 | — | 手术操作名称 |
| 44 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度代理键 |
| 45 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 46 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别序号 |
| 47 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称 |
| 48 | `anes_record_id` | character varying | 64 | — | — | 是 | 是 | — | 麻醉记录标识 |
| 49 | `anes_complete_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉结束时间 |
| 50 | `in_or_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 入手术室时间 |
| 51 | `anes_start_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 麻醉开始时间 |
| 52 | `outside_or_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术室外麻醉标志 |
| 53 | `elective_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 择期手术标志 |
| 54 | `preanes_visit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉前访视完成标志 |
| 55 | `preanes_cancel_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉开始前手术取消标志 |
| 56 | `general_anes_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全身麻醉标志 |
| 57 | `temp_monitor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中体温监测标志 |
| 58 | `active_warm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中主动保温措施标志 |
| 59 | `intub_general_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全麻（气管插管）标志 |
| 60 | `teeth_injury_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉相关牙齿损伤标志 |
| 61 | `regurg_asp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重反流误吸标志 |
| 62 | `unplan_airway_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 计划外建立人工气道标志 |
| 63 | `cardiac_arrest_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中心脏骤停标志 |
| 64 | `allergy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重过敏反应标志 |
| 65 | `awareness_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中知晓标志 |
| 66 | `pacu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PACU复苏标志 |
| 67 | `hypothermia_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中低体温标志 |
| 68 | `pacu_delay_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PACU滞留超时（>2小时）标志 |
| 69 | `postop_extub_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后气管插管拔除标志 |
| 70 | `unplan_reintub_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划二次气管插管标志 |
| 71 | `unplan_icu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非计划转入ICU标志 |
| 72 | `analgesia_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后镇痛实施标志 |
| 73 | `vas_le_3_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后镇痛VAS评分≤3分标志 |
| 74 | `regional_block_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 区域阻滞麻醉标志 |
| 75 | `neuro_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重神经并发症标志 |
| 76 | `tracheal_intub_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 气管插管标志 |
| 77 | `hoarseness_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 拔管后声音嘶哑标志 |
| 78 | `postop_coma_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全麻后新发昏迷/谵妄标志 |
| 79 | `craniosurgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 颅脑手术标志 |
| 80 | `nonintub_general_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全麻（非气管插管）标志 |
| 81 | `spinal_anes_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 椎管内麻醉标志 |
| 82 | `nerve_block_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 神经阻滞麻醉标志 |
| 83 | `autologous_blood_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 术中自体血输注标志 |
| 84 | `blood_transf_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 术中异体输血标志 |
| 85 | `analg_vas_score` | numeric | — | 19 | 0 | 否 | 否 | — | 术后镇痛VAS疼痛评分 |
| 86 | `analg_vas_le_3_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 术后镇痛VAS≤3分达标标志 |
| 87 | `death_24h_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 麻醉后24小时内死亡标志 |
| 88 | `post_anes_cancel_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 麻醉开始后手术取消标志 |
| 89 | `pacu_hypothermia_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PACU入室低体温标志 |
| 90 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源数据ETL时间 |
| 91 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 源系统数据来源标识 |
| 92 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源记录创建时间 |
| 93 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源记录修改时间 |
| 94 | `asa1_anes_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ASA I 级麻醉标志 |
| 95 | `asa2_anes_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ASA II 级麻醉标志 |
| 96 | `asa3_anes_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ASA III 级麻醉标志 |
| 97 | `asa4_anes_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ASA IV 级麻醉标志 |
| 98 | `asa5_anes_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ASA V 级麻醉标志 |
| 99 | `combo_anes_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 复合麻醉标志 |
| 100 | `other_anes_method_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 其他麻醉方式标志 |
| 101 | `death_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 |
| 102 | `anes_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉科归属标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；102 列，主键 sys_soid, hosp_scope_soid, anes_record_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
