# ads_inp_ems_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_ems_d` |
| 对象类型 | TABLE |
| 表注释 | ADS层-子宫内膜异位症手术出院质控汇总 |
| 字段数 | 55 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（出院） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（来自就诊模型current_dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 8 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 9 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 10 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 12 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 15 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 16 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 17 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 18 | `ems_docqual_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 有资质医师执行或监督的子宫内膜异位症出院手术患者人次 |
| 19 | `ems_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 子宫内膜异位症手术出院患者总人次 |
| 20 | `ems_pretx_dx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 治疗前完善规范病史询问、妇科检查、超声等辅助检查的内异症患者人次 |
| 21 | `ems_pretx_type_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 治疗前临床分型检查评估符合策略的内异症患者人次 |
| 22 | `ems_fert_assess_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 有生育需求内异症患者首次治疗前完成生育力评估的患者人次 |
| 23 | `ems_ovary_ok_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | OMA患者在接受治疗前完成卵巢功能评估的患者人次 |
| 24 | `ems_oma_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受治疗的OMA患者人次 |
| 25 | `ems_vas_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床拟诊内异症患者在接受治疗前完成EAP的VAS评估患者人次 |
| 26 | `ems_suspect_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受治疗的临床拟诊内异症患者人次 |
| 27 | `ems_pretx_img_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床拟诊内异症患者在接受治疗前完成影像学评估的患者人次 |
| 28 | `ems_cplx_mdt_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 复杂内异症患者在接受治疗前完成MDT的患者人次 |
| 29 | `ems_complex_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受治疗的复杂内异症患者人次 |
| 30 | `ems_mdt3_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 拟行手术且术前完成至少3名专家MDT讨论的子宫内膜异位症出院手术患者人次 |
| 31 | `ems_preop_exam_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 拟行手术且术前检查完整的子宫内膜异位症出院手术患者人次 |
| 32 | `ems_op_ind_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前符合手术指征的内异症患者人次 |
| 33 | `ems_oprec_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术记录完整规范的内异症患者人次 |
| 34 | `ems_stage_efi_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完整规范记录ASRM分期、EFI 评分的内异症手术患者人次 |
| 35 | `ems_path_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后病理学诊断为内异症的患者人次 |
| 36 | `ems_abxok_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 预防性抗菌药物选择与使用规范的内异症手术患者人次 |
| 37 | `ems_abx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用抗菌药物的内异症手术患者人次 |
| 38 | `ems_compl_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生并发症的内异症手术患者人次 |
| 39 | `ems_compl30_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后30天内发生器官损伤或非计划二次手术的子宫内膜异位症出院手术患者人次 |
| 40 | `ems_drug_cons_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受药物保守治疗的内异症患者人次 |
| 41 | `ems_drug2y_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 药物保守治疗2年后内异症相关症状明显缓解的患者人次 |
| 42 | `ems_fert_talk_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 与可保留生育功能的内异症患者进行书面沟通的人次 |
| 43 | `ems_fert_keep_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 可保留生育功能的患者人次 |
| 44 | `ems_edu_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后进行书面宣教的内异症患者人次 |
| 45 | `ems_fu5y_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后5年内按规范随访的内异症患者人次 |
| 46 | `ems_surg5y_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 5年内手术的内异症患者人次 |
| 47 | `ems_recur2y_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后2年内复发的内异症患者人次 |
| 48 | `ems_recur2y_th_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后2年内症状VAS>5分或病灶≥3cm复发的子宫内膜异位症手术出院患者人次 |
| 49 | `ems_preg2y_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 内异症患者接受保育手术后2年内妊娠的人次 |
| 50 | `ems_fert_surg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 内异症保育术后患者人次 |
| 51 | `ems_stay_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 子宫内膜异位症手术出院患者占用总床日数 |
| 52 | `ems_inp_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 子宫内膜异位症手术出院患者住院总费用 |
| 53 | `ems_drug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 子宫内膜异位症手术出院患者住院药品总费用 |
| 54 | `ems_oper_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 子宫内膜异位症手术出院患者住院手术治疗总费用 |
| 55 | `ems_dspmat_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 子宫内膜异位症手术出院患者住院手术用一次性医用材料总费用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；55 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
