# dws_inp_immu_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_immu_d` |
| 对象类型 | TABLE |
| 表注释 | 免疫学住院业务表 |
| 字段数 | 59 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID (机构标识) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID (系统标识) |
| 3 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 出院记录标识 (就诊唯一标识) |
| 4 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 5 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 (v3.0规范必备) |
| 6 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 (v3.0规范必备) |
| 7 | `pat_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 (患者源系统ID) |
| 8 | `visit_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊次数标识 |
| 9 | `hospital_key` | numeric | — | 19 | 0 | 否 | 是 | — | 机构维度键 (关联dim_hospital) |
| 10 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 (关联dim_encounter_type) |
| 11 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 12 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 13 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 14 | `adm_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 入院科室代理键 (关联dim_dept) |
| 15 | `adm_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 入院科室标识 |
| 16 | `adm_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 入院科室编码 |
| 17 | `adm_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 入院科室名称 |
| 18 | `dis_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 (关联dim_dept) |
| 19 | `dis_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 出院科室标识 |
| 20 | `dis_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 出院科室编码 |
| 21 | `dis_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 出院科室名称 |
| 22 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 (关联dim_dept) |
| 23 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 执行科室标识 |
| 24 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码 |
| 25 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 26 | `rpt_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 (关联dim_doctor) |
| 27 | `rpt_doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 主治医生标识 |
| 28 | `rpt_doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 主治医生编码 |
| 29 | `rpt_doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 主治医生名称 |
| 30 | `admission_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 31 | `discharge_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 (主要统计时间) |
| 32 | `death_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 (死亡统计使用) |
| 33 | `diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院主诊断代理键 (关联dim_dx) |
| 34 | `diagnosis_code` | character varying | 64 | — | — | 否 | 否 | — | 出院主诊断代码 (ICD-10编码) |
| 35 | `diagnosis_no` | character varying | 64 | — | — | 否 | 否 | — | 出院主诊断编号 |
| 36 | `diagnosis_name` | character varying | 128 | — | — | 否 | 否 | — | 出院主诊断名称 |
| 37 | `length_of_stay` | numeric | — | 10 | 2 | 否 | 否 | — | 住院天数 (出院日期-入院日期) |
| 38 | `sle_disch_flag` | numeric | — | 4 | 0 | 否 | 否 | — | SLE出院标志 (病种:SLE出院标志) |
| 39 | `ra_disch_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RA出院标志 (病种:RA出院标志) |
| 40 | `ctdild_disch_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CTD-ILD出院标志 (病种:CTD-ILD出院标志) |
| 41 | `allergy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 变态反应出院标志 (病种:变态反应出院标志) |
| 42 | `anaph_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 过敏性休克出院标志 (病种:过敏性休克出院标志) |
| 43 | `sle_ln_flag` | numeric | — | 4 | 0 | 否 | 否 | — | SLE活动性狼疮肾炎标志 (条件:SLE+肾活检确认活动性狼疮肾炎标志) |
| 44 | `sle_upro_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | SLE尿蛋白评估完成标志 (条件:SLE+尿蛋白评估已完成标志) |
| 45 | `sle_sledai_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | SLE SLEDAI评估完成标志 (条件:SLE+SLEDAI疾病活动度评分已完成标志) |
| 46 | `sle_ln_biopsy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | LN肾穿刺完成标志 (条件:SLE_LN+肾穿刺活检已完成标志) |
| 47 | `ra_mtx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RA甲氨蝶呤使用标志 (条件:RA+出院前使用甲氨蝶呤标志) |
| 48 | `ra_gcs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RA糖皮质激素使用标志 (条件:RA+出院前使用糖皮质激素标志) |
| 49 | `ra_das28_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RA DAS28评估完成标志 (条件:RA+DAS28疾病活动度评分已完成标志) |
| 50 | `ctdild_pft_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CTD-ILD肺功能检查完成标志 (条件:CTD-ILD+肺功能检查已完成标志) |
| 51 | `ctdild_hrct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CTD-ILD胸部HRCT完成标志 (条件:CTD-ILD+胸部HRCT检查已完成标志) |
| 52 | `ctdild_autoab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CTD-ILD自身抗体检测完成标志 (条件:CTD-ILD+自身抗体谱检测已完成标志) |
| 53 | `allg_sige_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院AR/哮喘sIgE检测标志 (条件:住院过敏性鼻炎/哮喘+sIgE检测已完成标志) |
| 54 | `anaph_epi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院过敏性休克肾上腺素标志 (条件:住院过敏性休克+使用肾上腺素治疗标志) |
| 55 | `anaph_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 过敏性休克死亡标志 (条件:过敏性休克+死亡结局标志) |
| 56 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 57 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 58 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 59 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；59 列，主键 hosp_scope_soid, sys_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
