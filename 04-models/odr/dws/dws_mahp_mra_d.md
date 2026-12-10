# dws_mahp_mra_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_mahp_mra_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医政(mahp)_病案主页_D |
| 字段数 | 83 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围SOID (医院范围必填) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID (系统必填) |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 (关联dim_hospital) |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编号 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源ETL时间 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 (0:否,1:是) |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 (业务主键) |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 人员标识 |
| 14 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病案号 (住院病历号) |
| 15 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 (关联dim_encounter_type) |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编号 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 (急诊/门诊/住院/体检等) |
| 19 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 (关联dim_person_gender;窄链维度) |
| 20 | `age` | character varying | 32 | — | — | 否 | 否 | — | 年龄 (单位：岁) |
| 21 | `mahp_id` | character varying | 64 | — | — | 否 | 否 | — | 病案标识 (病案系统唯一标识) |
| 22 | `mahp_archive_no` | character varying | 64 | — | — | 否 | 否 | — | 病案归档号 (病案归档编号) |
| 23 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 24 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 (主要统计时间) |
| 25 | `mahp_archive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 病案归档时间 (病案实际归档完成时间) |
| 26 | `mahp_trace_handle_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 病案追踪处理时间 |
| 27 | `in_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 (关联dim_dept) |
| 28 | `in_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 入院科室标识 (源系统科室ID) |
| 29 | `in_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 入院科室编号 |
| 30 | `in_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 入院科室名称 |
| 31 | `out_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 (关联dim_dept;窄链维度) |
| 32 | `out_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 出院科室标识 (源系统科室ID) |
| 33 | `out_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 出院科室编号 |
| 34 | `out_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 出院科室名称 |
| 35 | `attend_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医师代理键 (关联dim_doctor;兼职角色类) |
| 36 | `attend_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 主治医师标识 |
| 37 | `attend_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 主治医师编号 |
| 38 | `attend_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 主治医师姓名 |
| 39 | `main_diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 主要诊断ICD代码 (ICD-10编码) |
| 40 | `main_diagnosis_name` | character varying | 128 | — | — | 否 | 否 | — | 主要诊断名称 (描述性字段，不用于筛选) |
| 41 | `surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术标志 (1:是(勾选手术知情同意书),0:否) |
| 42 | `ctmri_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CT/MRI检查标志 (1:是(勾选CT或MRI检查),0:否) |
| 43 | `path_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理检查标志 (1:是(勾选病理检查),0:否) |
| 44 | `bac_culture_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 细菌培养检查标志 (1:是(勾选细菌培养),0:否) |
| 45 | `atb_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物使用标志 (1:是(勾选使用抗菌药物),0:否) |
| 46 | `chemo_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 化学治疗标志 (1:是(勾选化学治疗),0:否) |
| 47 | `radio_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射治疗标志 (1:是(勾选放射治疗),0:否) |
| 48 | `implant_mat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入物使用标志 (1:是(勾选使用植入物),0:否) |
| 49 | `grade_a_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲级病案标志 (1:是(甲级病案质量),0:否) |
| 50 | `malig_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 恶性肿瘤上报标志 (1:是(勾选恶性肿瘤C00-C97),0:否) |
| 51 | `archive_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案归档标志 (1:是(病案已归档),0:否) |
| 52 | `arch2d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 2个工作日内病案归档标志 (1:是(出院后2个工作日内归档),0:否) |
| 53 | `adm24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院记录24小时完成标志 (1:是(入院记录在入院24h内完成),0:否) |
| 54 | `surg_opr24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术记录24小时完成标志 (1:是(手术记录在手术后24h内完成),0:否) |
| 55 | `dis24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院记录24小时完成标志 (1:是(出院记录在出院后24h内完成),0:否) |
| 56 | `fp24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案首页24小时完成标志 (1:是(病案首页在出院后24h内完成),0:否) |
| 57 | `ctmri_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CT/MRI检查记录上报标志 (1:是（CT/MRI检查医嘱、报告单、病程记录齐全且对应）,0:否) |
| 58 | `path_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理检查记录上报标志 (1:是（病理检查报告单、手术记录、病程记录齐全且对应）,0:否) |
| 59 | `bac_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 细菌培养检查记录上报标志 (1:是（细菌培养医嘱、报告单、病程记录齐全且对应）,0:否) |
| 60 | `atb_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物使用记录上报标志 (1:是（抗菌药物医嘱单完整且病程有相应记录）,0:否) |
| 61 | `chemo_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 化学治疗记录上报标志 (1:是（化疗医嘱完整且病程有相应记录）,0:否) |
| 62 | `radio_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射治疗记录上报标志 (1:是（放疗医嘱完整且病程有相应记录）,0:否) |
| 63 | `surg_rcd_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术知情同意记录完整标志 (1:是（手术医嘱、术前讨论、手术记录、安全核查表齐全）,0:否) |
| 64 | `impl_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入物使用记录上报标志 (1:是（植入物条形码齐全且记录到位）,0:否) |
| 65 | `blood_exists_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间输血标志 (1:是（住院期间存在输血治疗记录）,0:否; 跨系统关联TRN.TRN_TRANSFUSION) |
| 66 | `blood_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血记录上报完整标志 (1:是（输血知情同意书、医嘱、输血记录单齐全且合规）,0:否) |
| 67 | `wr_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医生工作站记录完整标志 (1:是（查房记录符合规范要求）,0:否) |
| 68 | `rsc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案质控扣分标志 (1:是（住院期间接受抢救治疗）,0:否) |
| 69 | `rsc_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 质控记录及时完成标志 (1:是（抢救记录书写时限和内容符合规范）,0:否) |
| 70 | `rcd_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案信息上传完整标志 (1:是（归档内容符合《病历书写基本规范》）,0:否) |
| 71 | `dx_corr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主要诊断填写正确标志 (1:是（病案首页主要诊断填写符合规范）,0:否) |
| 72 | `dxcd_corr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主要诊断编码正确标志 (1:是（主要诊断编码符合国家临床版）,0:否) |
| 73 | `surg_fill_corr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主要手术填写正确标志 (1:是（病案首页主要手术填写符合规范）,0:否; 依赖SURGERY_FLAG=1) |
| 74 | `surg_cd_corr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主要手术编码正确标志 (1:是（主要手术编码符合国家临床版）,0:否; 依赖SURGERY_FLAG=1) |
| 75 | `cpy_err_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案采集质控报错标志 (1:是（存在不合理复制病历内容）,0:否) |
| 76 | `ic_exists_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 知情同意书签署标志 (1:是（病历中存在知情同意书签署记录）,0:否) |
| 77 | `ic_sign_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 知情同意书规范签署标志 (1:是（各类知情同意书签署符合规范）,0:否; 依赖IC_EXISTS_FLAG=1) |
| 78 | `oper_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医师代理键 (关联dim_doctor（手术实施医生角色）) |
| 79 | `oper_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 手术医师标识 |
| 80 | `oper_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 手术医师编号 |
| 81 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 82 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 83 | `gender_name` | character varying | 64 | — | — | 否 | 否 | — | 性别名称 |
| 84 | `oper_doctor_name` | character varying | 255 | — | — | 否 | 否 | — | 手术医师名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；83 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
