# 作业: 医院感染专业质控_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job498994525277513731 - HAI_QCTAG_INP_ENC_60)

目标表：PUBLIC.HAI_QCTAG_INP_ENC


```sql
-- ============================================================================
-- HAI_QCTAG_INP_ENC · 院感专项_住院就诊记录（HDW 抽取脚本 · 60 版）
-- 口径基线：医院感染管理.xlsx ODS_SQL 列
--   16 RATE_IP_WDO_DIS_PAT_CABX_ETI  联合使用重点抗菌药物治疗前病原学送检率
--   17 IP_WDO_DIS_PAT_CNT_CABX_ETI   联合使用重点抗菌药物治疗前送检出院人次
--   18 IP_WDO_DIS_PAT_CNT_CABX       联合使用重点抗菌药物治疗出院人次
--   19 RATE_SUR_IOP_OPR_SURG_CW1_ABX_PRV  I 类切口手术抗菌药物预防使用率
--   20 SUR_IOP_OPR_SURG_CNT_CW1_ABX_PRV   预防性使用抗菌药物的 I 类切口手术台次
--   21 SUR_IOP_OPR_SURG_CNT_CW1            I 类切口手术台次
--   22 RATE_SUR_IOP_OPR_SURG_CW1_SSI       I 类切口手术部位感染率
--   23 SUR_IOP_OPR_SURG_CNT_CW1_SSI        I 类切口手术部位感染台次
--   24 SUR_IOP_OPR_SURG_CNT_CW1            I 类切口手术台次（感染率分母）
-- 源表：ods_ygjck.hmdb_patient_visit（住院就诊主档）
--       ods_ygjck.hmdb_patient_basic_info（患者基本信息）
--       ods_ygjck.hmdb_in_patient_diag（住院诊断）
--       ods_yg.inpat_operation_info_final（手术记录 · 切口等级 / 数据来源）
--       ods_yg.inpat_record_antibiosis_medicine_use_info（抗菌药物使用明细）
--       重点抗菌药物国家闭口清单 7 类 25 品种（国卫办医政函〔2024〕150 号 指标六，
--       脚本内 
CASE 归一为品种编码，不再依赖 sys_infect_business_config.TYPE_CODE=0060）
--       ods_yg.report_fill_main_info / report_infect_base_info
--       ods_yg.report_infect_operation_info（院感报告卡 · 手术部位感染）
--       public.dict_dept / dict_employee / value_set / basedata_organization
-- 结构：main → 01_visit → 02_diag → 03_surg → 04_abx
--       → 05a_key_abx_raw → 05b_key_abx_day → 05_key_abx
--       → 06_key_abx_combi → 07_pre_etiology → 08_infected
--       → 99_final → DELETE + INSERT
-- ----------------------------------------------------------------------------
-- 口径要点（逐 flag 与 xlsx ODS_SQL 对齐）：
--   SURG_FLAG           该住院序号在 inpat_operation_info_final 存在有效手术记录
--                       （data_source IN 1/2 为手术排班 / 手麻系统，与 #21 分母同口径）
--                       【2026-11-26 · TFS 266408 问题8】现场确认 data_source 含义：
--                         1 = 手术排班（HIS）  2 = 手麻系统  3 = 病案
--                       本版**仍只取 1/2**：3（病案）与手麻记录存在同一台手术双套记录的可能，
--                       直接纳入会重复计台次；待现场做「手麻 ∩ 病案」去重核查后再定是否纳入，
--                       核查方式见脚本尾注（按 患者+手术日期+手术编码 比对两来源重叠行数）。
--   INCIS_C1_SURG_FLAG  incision = '0076-001'（I 类切口，术语值域，非旧版 '1'）
--   INFECTED_FLAG       院感报告卡 YG001 已审核（card_status = 2）且感染部位
--                       007001 表浅切口 / 007002 深部切口 / 007003 器官腔隙，
--                       经 report_infect_operation_info.operation_num 关联到
--                       I 类切口手术例次（#23 分子口径）
--   ANTIBACT_TREAT_FLAG purpose = 1（治疗用药；按院感系统存储过程参数说明，1=治疗 / 2=预防 / 3=全部）
--   ABX_SYSTEMIC_FLAG   purpose = 1 且 usage_name 属全身给药途径（现场简称 + 全名并集判定）
--   KEY_ABX_FLAG        用药名称命中重点抗菌药物国家闭口清单（25 品种，按品种编码归一）
--   KEY_ABX_COMBI_FLAG  同一住院序号同一用药日使用 >= 2 个品种的重点抗菌药物
--                       （COUNT(DISTINCT 品种编码) >= 2，与 #17 / #18 完全一致）
--   PRE_ETIOLOGY_FLAG   同一用药日联合使用 >= 2 个品种，且当日医嘱行
--                       before_use_antibiosis_submit_flag 最大值 = 1（与 #17 分子同口径）
-- ----------------------------------------------------------------------------
-- 【2026-11-14 口径变更 · 对齐 xlsx ODS_SQL K17 / K18 / K19】
--   1）重点药物认定：由「院内配置目录 sys_infect_business_config type_code='0060'」
--      改为「国家闭口清单 7 类 25 品种」；清单原文无「等」字，去甲万古霉素不在清单，
--      首条 
WHEN 显式置 NULL 排除
--   2）联用判定：由「全部抗菌药 code 去重 > 1」改为「清单内品种编码去重 >= 2」
--      （同一通用名不同规格/厂家 code 不同，不去重会被误算成 2 个品种）
--   3）用药目的：purpose IN (2,
     22,
     23)（治疗），码表 383939：← 已被下条 2026-11-26 口径确认覆盖
--      1=预防（11 非手术 / 12 手术）、2=治疗（22 经验性用药 / 23 明确诊断的感染）、3=抗结核
--   4）送检判定：由「全历史任一医嘱 before_use_antibiosis_submit_flag = 1」
--      改为「与联用同一用药日，取当日最大值」
--   5）给药途径：口服 / 皮下注射 / 肌肉注射 / 肌内注射 / 静脉滴注 / 静脉注射（全身给药）
--      ← 已被下条 2026-11-26 说明覆盖：现场为简称，按简称 + 全名并集判定
-- ----------------------------------------------------------------------------
-- 【2026-11-26 口径确认 · TFS 266406】用药目的改按「院感系统自带存储过程」的参数说明：
--     @purpose —— 抗菌药物使用目的，1 = 治疗，2 = 预防，3 = 全部（不分目的）
--   故「治疗用药」统一判定为 purpose = 1，原 (2,
     22,
     23) 的写法及其 383939 码表依据不再使用。
--   ⚠ 该说明与旧注释引用的码表 383939（1 = 预防）方向相反；本脚本以现场存储过程语义为准，
--     码表 383939 的映射差异留待实施书面确认后另行登记，不在脚本内再做分支判断。
--   ⚠ 2612 测试库实测 purpose 值域只有 1 / 0 / NULL（2 缺数据不等于语义不存在：
--     另一现场 INPAT_RECORD_ANTIBIOSIS_MEDICINE_USE_INFO 实测 1、2、0、NULL 四值共存，
--     且 1 的用法为口服/泵入/静推/静注、2 的用法为静滴/口服，与 1=治疗 / 2=预防 一致）。
--   ⚠ 0 / NULL 不视为治疗用药；若现场认为「未填」应并入治疗，属另一口径问题，
--     需实施明确后再改，勿在此处放宽。
-- ----------------------------------------------------------------------------
-- 【2026-11-26 现场适配 · TFS 266406】给药途径按现场 usage_name 实际值域归一：
--   现场为简称，原「静脉滴注 / 静脉注射 / 肌肉注射」等全名一行都命中不了。
--   现场完整值域（
GROUP BY PURPOSE,
     USAGE_NAME，21 组 / 136,
    326 行）：
--     purpose = 1 : 静滴 21838、静推 5142、静注 2616、口服 1991、泵入 2、腹腔 2   （共 31,
    591）
--     purpose = 2 : 静滴 14906、口服 1085、腹腔 1                              （共 15,
    992）
--     purpose = 0 : 静滴 81962、口服 4108、静推 758、静注 435、皮下注射 4、
--                   腹腔 4、泵入 2、鼻饲 1                                     （共 87,
    274）
--     purpose 空  : 静滴 1454、静注 9、口服 5、静推 1                            （共 1,
    469）
--   途径实际只有 8 个取值：静滴 / 静推 / 静注 / 口服 / 泵入 / 皮下注射 / 鼻饲 / 腹腔，
--   全名（静脉滴注、静脉注射、肌肉注射、肌内注射）0 行 → 原全名枚举必然 0 命中。
--   故按「途径族」并集判定，既兼容简称也兼容字典全名：
--     口服族 = 口服 / 鼻饲
--     静脉族 = 静滴 / 静点 / 静推 / 静注 / 静脉输注 / 泵入 / 静脉滴注 / 静脉注射
--     肌注族 = 肌注 / 肌肉注射 / 肌内注射
--     皮下族 = 皮下 / 皮下注射
--   不纳入：腹腔（腹腔内局部给药，全表 7 行，purpose=1 仅 2 行）、
--           外用 / 雾化 / 口腔等非全身途径
--   本口径下 purpose=1 计入 31,
    589 行 / 31,
    591 行（仅排除 腹腔 2 行）。
-- ----------------------------------------------------------------------------
-- 【现场适配点 · 已按 GA2604 实测取值】
--   I 类切口术语：incision = '0076-001'（旧版写 '1'，与 xlsx ODS_SQL #20/#21/#23 不符，已改）
--   就诊类型：145235 = 住院（value_no 4），经 public.value_set 取编号与名称，
--             不再硬编码 '145236' / '4' / '住院'
--   性别：源 pat_sex_code_oid 为 OID，先映射为术语值 50602 男 / 50603 女 / 50604 未说明，
--         再经 public.value_set（code_system_id 12535）取编号与名称
--   出院方式：取 out_come_id_src 与 out_come 原文，不做术语强映射
--             （现场出院方式字典与 97766 命名不一致，强映射会整列落空）
--   死亡标志：out_come 文本含「死亡」即置是（与旧版 OUT_COME = '死亡' 等价，容错更强）
--   新生儿标志：mother_encounter_id 或 mat_dlv_new_born_id 非空即置是（旧版恒为否）
-- ----------------------------------------------------------------------------
-- 【现场数据现状（GA2604 实测，2026-11-12）】影响出数不影响逻辑正确性：
--   hmdb_patient_visit / hmdb_patient_basic_info / hmdb_in_patient_diag   0 行
--   inpat_operation_info_final / sys_infect_business_config              0 行
--   report_fill_main_info / report_infect_base_info / report_infect_operation_info  0 行
--   inpat_record_antibiosis_medicine_use_info                          100 行
-- ============================================================================
-- 【2026-11-26 · TFS 266408 问题9 决策】就诊池增量口径保持现状（仅 lake_modified_at）。
--   现场确认：ods_ygjck.hmdb_patient_visit 只有 lake_modified_at 一个增量时间字段，
--   数据新增或内容变更都会刷新该字段，因此用它判增量是当前唯一可行口径，本版**不改**。
--   ⚠ 留待现场验证的一点：SSI 报卡属 report_* 表的新增/变更，若报卡写入时**回写**了就诊行
--     （如更新感染标志或就诊修改时间），则迟到报卡仍会被 lake_modified_at 捕获，本口径完整；
--     若未回写就诊行，则"出院早于增量窗口、报卡迟到"的病例仍进不了 main（infected_flag 保持为否）。
--     验证方法：取一例出院后报卡的 encounter_id，报卡前后各查一次该就诊行的 lake_modified_at
--     与 modified_at，若时间变化即说明可覆盖；若不变，需按"出院后 90 天内就诊"补池再议。
--   在验证结论出来前，不做并集/回补改造，避免无依据地扩大增量边界影响全链路。
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_main;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_main
(
encounter_id VARCHAR(64),
hospital_soid VARCHAR(64),
hospital_area_id VARCHAR(64)
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_main
(
encounter_id,
hospital_soid,
hospital_area_id
)
SELECT DISTINCT
CAST(v.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(v.hosp_id AS VARCHAR(64)) AS hospital_soid,
CAST(v.area_id AS VARCHAR(64)) AS hospital_area_id
FROM ods_ygjck.hmdb_patient_visit v
WHERE v.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(v.lake_del_flag,
     0) = 0
AND v.in_hosp_at IS NOT NULL
;
CREATE INDEX idx_hai_inp_enc_main ON tmp.tmp_hai_qctag_inp_enc_main (encounter_id);
-- ----------------------------------------------------------------------------
-- 01 就诊主档（患者 / 时间 / 就诊类型 / 出院方式 / 死亡与在院状态）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_01_visit;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_01_visit
(
encounter_id VARCHAR(64),
person_id VARCHAR(64),
newborn_flag VARCHAR(8),
full_name VARCHAR(128),
birth_date DATE,
gender_code VARCHAR(64),
encounter_type_code VARCHAR(64),
record_at TIMESTAMP,
admit_at TIMESTAMP,
admit_dept_no VARCHAR(32),
admit_dept_name VARCHAR(64),
discharge_at TIMESTAMP,
disch_dept_no VARCHAR(32),
disch_dept_name VARCHAR(64),
attending_doctor_no VARCHAR(64),
attending_doctor_name VARCHAR(128),
discharge_type_code VARCHAR(64),
discharge_type_no VARCHAR(32),
discharge_type_name VARCHAR(64),
death_flag VARCHAR(8),
current_status VARCHAR(64),
hospital_soid VARCHAR(64),
hospital_area_id VARCHAR(64),
lake_modified_at TIMESTAMP
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_01_visit
(
encounter_id,
person_id,
newborn_flag,
full_name,
birth_date,
gender_code,
encounter_type_code,
record_at,
admit_at,
admit_dept_no,
admit_dept_name,
discharge_at,
disch_dept_no,
disch_dept_name,
attending_doctor_no,
attending_doctor_name,
discharge_type_code,
discharge_type_no,
discharge_type_name,
death_flag,
current_status,
hospital_soid,
hospital_area_id,
lake_modified_at
)
SELECT
CAST(v.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(v.pat_id AS VARCHAR(64)) AS person_id,
CAST(
CASE
WHEN COALESCE(v.mother_encounter_id,
     '') <> '' 
THEN '98175'
WHEN COALESCE(v.mat_dlv_new_born_id,
     '') <> '' 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS newborn_flag,
CAST(COALESCE(b.pat_name,
     v.patient_name) AS VARCHAR(128)) AS full_name,
CAST(COALESCE(b.pat_birth,
     v.birth_date) AS DATE) AS birth_date,
CAST(
CASE
WHEN b.pat_sex_code_oid = '1.2.156.112604.1.2.5.2' 
THEN '50602'
WHEN b.pat_sex_code_oid = '1.2.156.112604.1.2.5.3' 
THEN '50603'
ELSE '50604'
END AS VARCHAR(64)
) AS gender_code,
CAST('145235' AS VARCHAR(64)) AS encounter_type_code,
COALESCE(v.db_last_update_date,
     v.create_at) AS record_at,
v.in_hosp_at AS admit_at,
CAST(v.in_dept_no AS VARCHAR(32)) AS admit_dept_no,
CAST(v.in_dept_name AS VARCHAR(64)) AS admit_dept_name,
v.out_hosp_at AS discharge_at,
CAST(v.out_dept_no AS VARCHAR(32)) AS disch_dept_no,
CAST(v.out_dept_name AS VARCHAR(64)) AS disch_dept_name,
CAST(v.charge_dr_no AS VARCHAR(64)) AS attending_doctor_no,
CAST(v.charge_dr_name AS VARCHAR(128)) AS attending_doctor_name,
CAST(v.out_come_id_src AS VARCHAR(64)) AS discharge_type_code,
CAST(v.out_come_id_src AS VARCHAR(32)) AS discharge_type_no,
CAST(COALESCE(NULLIF(TRIM(v.out_come),
     ''),
     '其他') AS VARCHAR(64)) AS discharge_type_name,
CAST(
CASE
WHEN COALESCE(v.out_come,
     '') LIKE '%死亡%' 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS death_flag,
CAST(
CASE
WHEN COALESCE(v.is_in_hospital,
     '0') = '1' 
THEN '1'
ELSE '2'
END AS VARCHAR(64)
) AS current_status,
CAST(v.hosp_id AS VARCHAR(64)) AS hospital_soid,
CAST(v.area_id AS VARCHAR(64)) AS hospital_area_id,
v.lake_modified_at AS lake_modified_at
FROM tmp.tmp_hai_qctag_inp_enc_main m
INNER JOIN ods_ygjck.hmdb_patient_visit v
ON v.encounter_id = m.encounter_id
LEFT JOIN ods_ygjck.hmdb_patient_basic_info b
ON b.pat_id = v.pat_id
;
CREATE INDEX idx_hai_inp_enc_01_visit ON tmp.tmp_hai_qctag_inp_enc_01_visit (encounter_id);
-- ----------------------------------------------------------------------------
-- 02 主诊断（主要诊断类别 1.2.156.112604.1.2.763.2，排除入院诊断阶段）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_02_diag;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_02_diag
(
encounter_id VARCHAR(64),
primary_diag_no VARCHAR(64),
primary_diag_name VARCHAR(128)
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_02_diag
(
encounter_id,
primary_diag_no,
primary_diag_name
)
SELECT DISTINCT ON (g.encounter_id)
CAST(g.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(g.diag_code AS VARCHAR(64)) AS primary_diag_no,
CAST(g.diag_name AS VARCHAR(128)) AS primary_diag_name
FROM tmp.tmp_hai_qctag_inp_enc_main m
INNER JOIN ods_ygjck.hmdb_in_patient_diag g
ON g.encounter_id = m.encounter_id
WHERE g.diag_type_id_oid = '1.2.156.112604.1.2.763.2'
AND COALESCE(g.diag_stage_id_oid,
     '') <> '1.2.156.112604.1.2.744.2'
AND COALESCE(g.is_phy_del,
     0) = 0
ORDER BY g.encounter_id,
     g.sort_no,
     g.diag_at
;
CREATE INDEX idx_hai_inp_enc_02_diag ON tmp.tmp_hai_qctag_inp_enc_02_diag (encounter_id);
-- ----------------------------------------------------------------------------
-- 03 手术标志 / I 类切口标志（data_source IN 1/2 = 手术排班 / 手麻系统）
--   TFS 266408 问题8：3 = 病案，本版不纳入（避免与手麻重复计台次），详见头部口径说明
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_03_surg;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_03_surg
(
encounter_id VARCHAR(64),
surg_flag VARCHAR(8),
incis_c1_surg_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_03_surg
(
encounter_id,
surg_flag,
incis_c1_surg_flag
)
SELECT
CAST(o.visit_no AS VARCHAR(64)) AS encounter_id,
CAST('98175' AS VARCHAR(8)) AS surg_flag,
CAST(
CASE
WHEN MAX(
CASE 
WHEN o.incision = '0076-001' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS incis_c1_surg_flag
FROM tmp.tmp_hai_qctag_inp_enc_main m
INNER JOIN ods_yg.inpat_operation_info_final o
ON o.visit_no = m.encounter_id
AND o.hospital_soid = m.hospital_soid
WHERE COALESCE(o.lake_del_flag,
     0) = 0
AND o.data_source IN (1,
     2)
GROUP BY o.visit_no
;
CREATE INDEX idx_hai_inp_enc_03_surg ON tmp.tmp_hai_qctag_inp_enc_03_surg (encounter_id);
-- ----------------------------------------------------------------------------
-- 04 抗菌药物治疗标志 / 全身使用抗菌药物标志
--    治疗用药 = purpose = 1（TFS 266406：院感存储过程 @purpose 1=治疗 / 2=预防 / 3=全部）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_04_abx;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_04_abx
(
encounter_id VARCHAR(64),
antibact_treat_flag VARCHAR(8),
abx_systemic_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_04_abx
(
encounter_id,
antibact_treat_flag,
abx_systemic_flag
)
SELECT
CAST(a.visit_no AS VARCHAR(64)) AS encounter_id,
CAST(
CASE
WHEN MAX(
CASE 
WHEN a.purpose = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS antibact_treat_flag,
CAST(
CASE
WHEN MAX(
CASE
WHEN a.purpose = 1
-- 全身给药途径（TFS 266406：现场 usage_name 为简称，需与全名并集判定）
--   口服族：口服 / 鼻饲
--   静脉族：静滴 / 静点 / 静推 / 静注 / 静脉输注 / 泵入（含全名静脉滴注、静脉注射）
--   肌注族：肌注 / 肌肉注射 / 肌内注射
--   皮下族：皮下 / 皮下注射
-- 不纳入：腹腔（腹腔内局部给药）、口腔、外用、雾化等非全身途径
AND a.usage_name IN ('口服',
     '鼻饲',
'静滴',
     '静点',
     '静推',
     '静注',
     '静脉输注',
     '泵入',
'静脉滴注',
     '静脉注射',
'肌注',
     '肌肉注射',
     '肌内注射',
'皮下',
     '皮下注射')
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS abx_systemic_flag
FROM tmp.tmp_hai_qctag_inp_enc_main m
INNER JOIN ods_yg.inpat_record_antibiosis_medicine_use_info a
ON a.visit_no = m.encounter_id
AND a.hospital_soid = m.hospital_soid
WHERE COALESCE(a.lake_del_flag,
     0) = 0
GROUP BY a.visit_no
;
CREATE INDEX idx_hai_inp_enc_04_abx ON tmp.tmp_hai_qctag_inp_enc_04_abx (encounter_id);
-- ----------------------------------------------------------------------------
-- 05a 重点抗菌药物行级明细（国家闭口清单 7 类 25 品种，按品种编码归一）
--     清单依据：国卫办医政函〔2024〕150 号 指标六（HAIQI-RSEA-06）
--     一行为一条抗菌药物医嘱记录（RECORD_DATE 为量化用药日）
--     时间范围由 main 的增量窗口（QCTAG_INCREMENT_TIME）约束，等价于 ODS_SQL 的
--     RECORD_DATE >= 起始时间（BeginTime） 
AND < 结束时间（EndTime）+ 1
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_05a_key_abx_raw;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_05a_key_abx_raw
(
encounter_id VARCHAR(64),
use_date DATE,
mbz_cd VARCHAR(16),
submit_flag INTEGER
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_05a_key_abx_raw
(
encounter_id,
use_date,
mbz_cd,
submit_flag
)
SELECT
CAST(a.visit_no AS VARCHAR(64)) AS encounter_id,
CAST(a.record_date AS DATE) AS use_date,
CASE
WHEN a.name LIKE '%去甲万古霉素%' 
THEN NULL
WHEN a.name LIKE '%亚胺培南%' 
THEN 'IMP'
WHEN a.name LIKE '%美罗培南%' 
THEN 'MEP'
WHEN a.name LIKE '%帕尼培南%' 
THEN 'PAP'
WHEN a.name LIKE '%比阿培南%' 
THEN 'BIP'
WHEN a.name LIKE '%厄他培南%' 
THEN 'ETP'
WHEN a.name LIKE '%万古霉素%' 
THEN 'VAN'
WHEN a.name LIKE '%替考拉宁%' 
THEN 'TEC'
WHEN a.name LIKE '%替加环素%' 
THEN 'TGC'
WHEN a.name LIKE '%奥玛环素%' 
OR a.name LIKE '%奥马环素%' 
THEN 'OMC'
WHEN a.name LIKE '%依拉环素%' 
THEN 'ERA'
WHEN a.name LIKE '%利奈唑胺%' 
THEN 'LZD'
WHEN a.name LIKE '%特地唑胺%' 
THEN 'TZD'
WHEN a.name LIKE '%康替唑胺%' 
THEN 'CZD'
WHEN a.name LIKE '%多黏菌素B%' 
OR a.name LIKE '%多粘菌素B%' 
THEN 'PMB'
WHEN a.name LIKE '%甲磺酸%' 
AND (a.name LIKE '%多黏菌素%' 
OR a.name LIKE '%多粘菌素%'
OR a.name LIKE '%黏菌素%' 
OR a.name LIKE '%粘菌素%') 
THEN 'CMS'
WHEN a.name LIKE '%黏菌素%' 
OR a.name LIKE '%粘菌素%' 
THEN 'COL'
WHEN a.name LIKE '%头孢哌酮%' 
AND a.name LIKE '%舒巴坦%' 
THEN 'CFP-SBT'
WHEN a.name LIKE '%头孢他啶%' 
AND a.name LIKE '%阿维巴坦%' 
THEN 'CAZ-AVI'
WHEN a.name LIKE '%哌拉西林%' 
AND a.name LIKE '%他唑巴坦%' 
THEN 'TZP'
WHEN a.name LIKE '%伏立康唑%' 
THEN 'VRC'
WHEN a.name LIKE '%泊沙康唑%' 
THEN 'PSC'
WHEN a.name LIKE '%艾莎康唑%' 
OR a.name LIKE '%艾沙康唑%' 
THEN 'ISC'
WHEN a.name LIKE '%卡泊芬净%' 
THEN 'CAS'
WHEN a.name LIKE '%米卡芬净%' 
THEN 'MCF'
WHEN a.name LIKE '%两性霉素%' 
THEN 'AMB'
END AS mbz_cd,
CAST(COALESCE(a.before_use_antibiosis_submit_flag,
     0) AS INTEGER) AS submit_flag
FROM tmp.tmp_hai_qctag_inp_enc_main m
INNER JOIN ods_yg.inpat_record_antibiosis_medicine_use_info a
ON a.visit_no = m.encounter_id
AND a.hospital_soid = m.hospital_soid
WHERE COALESCE(a.lake_del_flag,
     0) = 0
AND a.purpose = 1
-- 全身给药途径：与 04_abx 的 abx_systemic_flag 完全同口径（现场简称 + 全名并集）
AND a.usage_name IN ('口服',
     '鼻饲',
'静滴',
     '静点',
     '静推',
     '静注',
     '静脉输注',
     '泵入',
'静脉滴注',
     '静脉注射',
'肌注',
     '肌肉注射',
     '肌内注射',
'皮下',
     '皮下注射')
AND a.record_date IS NOT NULL
;
CREATE INDEX idx_hai_inp_enc_05a ON tmp.tmp_hai_qctag_inp_enc_05a_key_abx_raw (encounter_id,
     use_date);
-- ----------------------------------------------------------------------------
-- 05b 重点抗菌药物日级品种数（同一住院序号同一用药日的清单品种数 + 当日送检最大值）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_05b_key_abx_day;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_05b_key_abx_day
(
encounter_id VARCHAR(64),
use_date DATE,
mbz_kind_cnt INTEGER,
submit_max INTEGER
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_05b_key_abx_day
(
encounter_id,
use_date,
mbz_kind_cnt,
submit_max
)
SELECT
r.encounter_id AS encounter_id,
r.use_date AS use_date,
CAST(COUNT(DISTINCT r.mbz_cd) AS INTEGER) AS mbz_kind_cnt,
CAST(MAX(r.submit_flag) AS INTEGER) AS submit_max
FROM tmp.tmp_hai_qctag_inp_enc_05a_key_abx_raw r
WHERE r.mbz_cd IS NOT NULL
GROUP BY r.encounter_id,
     r.use_date
;
CREATE INDEX idx_hai_inp_enc_05b ON tmp.tmp_hai_qctag_inp_enc_05b_key_abx_day (encounter_id);
-- ----------------------------------------------------------------------------
-- 05 重点抗菌药物使用标志（住院期间使用过清单内任一品种）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_05_key_abx;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_05_key_abx
(
encounter_id VARCHAR(64),
key_abx_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_05_key_abx
(
encounter_id,
key_abx_flag
)
SELECT DISTINCT
CAST(r.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST('98175' AS VARCHAR(8)) AS key_abx_flag
FROM tmp.tmp_hai_qctag_inp_enc_05a_key_abx_raw r
WHERE r.mbz_cd IS NOT NULL
;
CREATE INDEX idx_hai_inp_qctag_key_abx ON tmp.tmp_hai_qctag_inp_enc_05_key_abx (encounter_id);
-- ----------------------------------------------------------------------------
-- 06 联合使用重点抗菌药物标志（存在某一天使用 >= 2 个品种的重点抗菌药物）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_06_key_abx_combi;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_06_key_abx_combi
(
encounter_id VARCHAR(64),
key_abx_combi_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_06_key_abx_combi
(
encounter_id,
key_abx_combi_flag
)
SELECT
d.encounter_id AS encounter_id,
CAST(
CASE
WHEN MAX(
CASE 
WHEN d.mbz_kind_cnt >= 2 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS key_abx_combi_flag
FROM tmp.tmp_hai_qctag_inp_enc_05b_key_abx_day d
GROUP BY d.encounter_id
;
CREATE INDEX idx_hai_inp_enc_06 ON tmp.tmp_hai_qctag_inp_enc_06_key_abx_combi (encounter_id);
-- ----------------------------------------------------------------------------
-- 07 治疗前病原学送检标志（与 #17 分子同口径：当日联用 >= 2 个品种，且当日医嘱行送检为是）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_07_pre_etiology;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_07_pre_etiology
(
encounter_id VARCHAR(64),
pre_etiology_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_07_pre_etiology
(
encounter_id,
pre_etiology_flag
)
SELECT
d.encounter_id AS encounter_id,
CAST(
CASE
WHEN MAX(
CASE 
WHEN d.mbz_kind_cnt >= 2 
AND d.submit_max = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS pre_etiology_flag
FROM tmp.tmp_hai_qctag_inp_enc_05b_key_abx_day d
GROUP BY d.encounter_id
;
CREATE INDEX idx_hai_inp_enc_07 ON tmp.tmp_hai_qctag_inp_enc_07_pre_etiology (encounter_id);
-- ----------------------------------------------------------------------------
-- 08 手术部位感染标志（院感卡 YG001 已审核 · 切口类感染部位 · 关联 I 类切口手术）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_08_infected;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_08_infected
(
encounter_id VARCHAR(64),
infected_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_08_infected
(
encounter_id,
infected_flag
)
SELECT DISTINCT
CAST(f.visit_no AS VARCHAR(64)) AS encounter_id,
CAST('98175' AS VARCHAR(8)) AS infected_flag
FROM tmp.tmp_hai_qctag_inp_enc_main m
INNER JOIN ods_yg.report_fill_main_info f
ON f.visit_no = m.encounter_id
AND f.hospital_soid = m.hospital_soid
INNER JOIN ods_yg.report_infect_base_info b
ON b.fill_main_id = f.id
INNER JOIN ods_yg.report_infect_operation_info o
ON o.fill_main_id = f.id
INNER JOIN ods_yg.inpat_operation_info_final op
ON op.visit_no = o.visit_no
AND op.operation_num = o.operation_num
AND op.hospital_soid = f.hospital_soid
WHERE f.card_code = 'YG001'
AND f.card_status = 2
AND COALESCE(f.has_delete,
     0) = 0
AND COALESCE(f.lake_del_flag,
     0) = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND b.pat_infect_part_code IN ('007001',
     '007002',
     '007003')
AND op.data_source IN (1,
     2)
AND op.incision = '0076-001'
;
CREATE INDEX idx_hai_inp_enc_08 ON tmp.tmp_hai_qctag_inp_enc_08_infected (encounter_id);
-- ----------------------------------------------------------------------------
-- 99 最终结果（列名与目标表一一对应）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_enc_99_final;
CREATE TABLE tmp.tmp_hai_qctag_inp_enc_99_final
(
encounter_id VARCHAR(64),
encounter_type_code VARCHAR(64),
encounter_type_no VARCHAR(64),
encounter_type_name VARCHAR(128),
person_id VARCHAR(64),
newborn_flag VARCHAR(8),
full_name VARCHAR(128),
birth_date DATE,
gender_code VARCHAR(64),
gender_no VARCHAR(64),
gender_name VARCHAR(128),
record_at TIMESTAMP,
admit_at TIMESTAMP,
admit_dept_id VARCHAR(64),
admit_dept_no VARCHAR(32),
admit_dept_name VARCHAR(64),
discharge_at TIMESTAMP,
disch_dept_id VARCHAR(64),
disch_dept_no VARCHAR(32),
disch_dept_name VARCHAR(64),
attending_doctor_id VARCHAR(64),
attending_doctor_no VARCHAR(64),
attending_doctor_name VARCHAR(128),
primary_diag_no VARCHAR(64),
primary_diag_name VARCHAR(128),
key_abx_flag VARCHAR(8),
key_abx_combi_flag VARCHAR(8),
pre_etiology_flag VARCHAR(8),
discharge_type_code VARCHAR(64),
discharge_type_no VARCHAR(32),
discharge_type_name VARCHAR(64),
death_flag VARCHAR(8),
current_status VARCHAR(64),
hospital_area_id VARCHAR(64),
hospital_area_no VARCHAR(64),
hosp_scope_soid VARCHAR(64),
hospital_soid VARCHAR(64),
sys_soid VARCHAR(64),
is_del SMALLINT,
created_at TIMESTAMP,
modified_at TIMESTAMP,
sys_data_source VARCHAR(32),
is_sync VARCHAR(8),
local_created_at TIMESTAMP,
local_modified_at TIMESTAMP,
source_table_created_at VARCHAR(64),
local_table_created_at VARCHAR(64),
surg_flag VARCHAR(8),
incis_c1_surg_flag VARCHAR(8),
infected_flag VARCHAR(8),
antibact_treat_flag VARCHAR(8),
abx_systemic_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_inp_enc_99_final
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
newborn_flag,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
admit_at,
admit_dept_id,
admit_dept_no,
admit_dept_name,
discharge_at,
disch_dept_id,
disch_dept_no,
disch_dept_name,
attending_doctor_id,
attending_doctor_no,
attending_doctor_name,
primary_diag_no,
primary_diag_name,
key_abx_flag,
key_abx_combi_flag,
pre_etiology_flag,
discharge_type_code,
discharge_type_no,
discharge_type_name,
death_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
surg_flag,
incis_c1_surg_flag,
infected_flag,
antibact_treat_flag,
abx_systemic_flag
)
SELECT
v.encounter_id AS encounter_id,
v.encounter_type_code AS encounter_type_code,
CAST(et.value_no AS VARCHAR(64)) AS encounter_type_no,
CAST(et.value_desc AS VARCHAR(128)) AS encounter_type_name,
COALESCE(v.person_id,
     v.encounter_id) AS person_id,
COALESCE(v.newborn_flag,
     '98176') AS newborn_flag,
COALESCE(v.full_name,
     v.encounter_id) AS full_name,
v.birth_date AS birth_date,
v.gender_code AS gender_code,
CAST(gender_vs.value_no AS VARCHAR(64)) AS gender_no,
CAST(gender_vs.value_desc AS VARCHAR(128)) AS gender_name,
v.record_at AS record_at,
v.admit_at AS admit_at,
COALESCE(CAST(dd.dept_id AS VARCHAR(64)),
     CAST(ddx.dept_id AS VARCHAR(64)),
     v.admit_dept_no) AS admit_dept_id,
COALESCE(v.admit_dept_no,
     CAST(dd.dept_no AS VARCHAR(32)),
     CAST(ddx.dept_no AS VARCHAR(32))) AS admit_dept_no,
COALESCE(CAST(dd.dept_name AS VARCHAR(64)),
     CAST(ddx.dept_name AS VARCHAR(64)),
     v.admit_dept_name,
     '未知科室') AS admit_dept_name,
v.discharge_at AS discharge_at,
COALESCE(CAST(dd2.dept_id AS VARCHAR(64)),
     CAST(ddx2.dept_id AS VARCHAR(64)),
     v.disch_dept_no) AS disch_dept_id,
COALESCE(v.disch_dept_no,
     CAST(dd2.dept_no AS VARCHAR(32)),
     CAST(ddx2.dept_no AS VARCHAR(32))) AS disch_dept_no,
COALESCE(CAST(dd2.dept_name AS VARCHAR(64)),
     CAST(ddx2.dept_name AS VARCHAR(64)),
     v.disch_dept_name,
     '未知科室') AS disch_dept_name,
COALESCE(CAST(emp.employee_id AS VARCHAR(64)),
     v.attending_doctor_no) AS attending_doctor_id,
COALESCE(v.attending_doctor_no,
     CAST(emp.employee_no AS VARCHAR(64))) AS attending_doctor_no,
COALESCE(CAST(emp.employee_name AS VARCHAR(128)),
     v.attending_doctor_name,
     '未知医师') AS attending_doctor_name,
dg.primary_diag_no AS primary_diag_no,
dg.primary_diag_name AS primary_diag_name,
COALESCE(ka.key_abx_flag,
     '98176') AS key_abx_flag,
COALESCE(kc.key_abx_combi_flag,
     '98176') AS key_abx_combi_flag,
COALESCE(pe.pre_etiology_flag,
     '98176') AS pre_etiology_flag,
v.discharge_type_code AS discharge_type_code,
v.discharge_type_no AS discharge_type_no,
v.discharge_type_name AS discharge_type_name,
COALESCE(v.death_flag,
     '98176') AS death_flag,
COALESCE(v.current_status,
     '2') AS current_status,
COALESCE(CAST(hos.id AS VARCHAR(64)),
     CAST(org.id AS VARCHAR(64))) AS hospital_area_id,
m.hospital_area_id AS hospital_area_no,
CAST(org.id AS VARCHAR(64)) AS hosp_scope_soid,
COALESCE(CAST(hos.id AS VARCHAR(64)),
     CAST(org.id AS VARCHAR(64))) AS hospital_soid,
CAST('USS_YG60' AS VARCHAR(64)) AS sys_soid,
CAST(0 AS SMALLINT) AS is_del,
v.record_at AS created_at,
COALESCE(v.record_at,
     v.admit_at) AS modified_at,
CAST('YG60' AS VARCHAR(32)) AS sys_data_source,
CAST('0' AS VARCHAR(8)) AS is_sync,
v.record_at AS local_created_at,
v.record_at AS local_modified_at,
TO_CHAR(v.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS source_table_created_at,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS local_table_created_at,
COALESCE(sg.surg_flag,
     '98176') AS surg_flag,
COALESCE(sg.incis_c1_surg_flag,
     '98176') AS incis_c1_surg_flag,
COALESCE(inf.infected_flag,
     '98176') AS infected_flag,
COALESCE(ab.antibact_treat_flag,
     '98176') AS antibact_treat_flag,
COALESCE(ab.abx_systemic_flag,
     '98176') AS abx_systemic_flag
FROM tmp.tmp_hai_qctag_inp_enc_main m
INNER JOIN tmp.tmp_hai_qctag_inp_enc_01_visit v
ON v.encounter_id = m.encounter_id
LEFT JOIN public.value_set et
ON CAST(v.encounter_type_code AS VARCHAR) = et.value_id
AND et.code_system_id = '97746'
AND et.is_del = '0'
LEFT JOIN public.value_set gender_vs
ON CAST(v.gender_code AS VARCHAR) = gender_vs.value_id
AND gender_vs.code_system_id = '12535'
AND gender_vs.is_del = '0'
-- TFS 266405：dict_dept 原先只按 dept_no + is_del 关联，同一 dept_no 若在两个
--   hosp_scope_soid 下各有一条（跨机构域同名科室），关联后就变成 2 行；
--   放大行主键相同、dept_id/dept_name 不同 → INSERT 违反目标唯一索引（TFS 266412 的主键约束报错）。
--   修法：① org 提前到 dict_dept 之前，用它算出「行所属机构域」；
--        ② 字典先按 (dept_no,
     hosp_scope_soid) 聚合成唯一一行，再按机构域精确关联；
--        ③ 再挂按 dept_no 收敛的 ddx/ddx2 兜底（仅当精确关联未命中时生效）。
--   这样无论字典侧是否有该机构域，关联结果都恒 <= 1 行，结构上不可能再放大。
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
LEFT JOIN (
SELECT dept_no,
     hosp_scope_soid,
MIN(dept_id) AS dept_id,
MIN(dept_name) AS dept_name
FROM public.dict_dept
WHERE is_del = 0
GROUP BY dept_no,
     hosp_scope_soid
) dd
ON v.admit_dept_no = dd.dept_no
AND dd.hosp_scope_soid = CAST(org.id AS VARCHAR(64))
LEFT JOIN (
SELECT dept_no,
MIN(dept_id) AS dept_id,
MIN(dept_name) AS dept_name
FROM public.dict_dept
WHERE is_del = 0
GROUP BY dept_no
) ddx
ON dd.dept_no IS NULL 
AND v.admit_dept_no = ddx.dept_no
LEFT JOIN (
SELECT dept_no,
     hosp_scope_soid,
MIN(dept_id) AS dept_id,
MIN(dept_name) AS dept_name
FROM public.dict_dept
WHERE is_del = 0
GROUP BY dept_no,
     hosp_scope_soid
) dd2
ON v.disch_dept_no = dd2.dept_no
AND dd2.hosp_scope_soid = CAST(org.id AS VARCHAR(64))
LEFT JOIN (
SELECT dept_no,
MIN(dept_id) AS dept_id,
MIN(dept_name) AS dept_name
FROM public.dict_dept
WHERE is_del = 0
GROUP BY dept_no
) ddx2
ON dd2.dept_no IS NULL 
AND v.disch_dept_no = ddx2.dept_no
-- TFS 270461：dict_employee 为多来源共表（USS_YG60 / WIN60 / WN_SM / ALL / HIS / WN_LIS / WN_RIS），
--   同一工号在各来源下各存一条，直接按 employee_no 关联会把 1 行放大成多行，
--   导致 encounter_id 重复，违反目标唯一索引 pk_c7017401002。
--   修法：① 限定 sys_soid（优先应用层 USS_YG60，取不到退 WIN60）；
--        ② DISTINCT ON (employee_no) 保证每个工号恒 1 行，结构上不再放大。
LEFT JOIN (
SELECT DISTINCT ON (employee_no)
employee_no,
employee_id,
employee_name
FROM public.dict_employee
WHERE is_del = 0
AND sys_soid IN ('USS_YG60',
     'WIN60')
ORDER BY employee_no,
(sys_soid = 'USS_YG60') DESC,
       -- 优先与应用层 sys_soid 一致的那份
serial_no DESC NULLS LAST       -- 同来源内取最新一条
) emp
ON v.attending_doctor_no = emp.employee_no
LEFT JOIN tmp.tmp_hai_qctag_inp_enc_02_diag dg
ON dg.encounter_id = v.encounter_id
LEFT JOIN tmp.tmp_hai_qctag_inp_enc_03_surg sg
ON sg.encounter_id = v.encounter_id
LEFT JOIN tmp.tmp_hai_qctag_inp_enc_04_abx ab
ON ab.encounter_id = v.encounter_id
LEFT JOIN tmp.tmp_hai_qctag_inp_enc_05_key_abx ka
ON ka.encounter_id = v.encounter_id
LEFT JOIN tmp.tmp_hai_qctag_inp_enc_06_key_abx_combi kc
ON kc.encounter_id = v.encounter_id
LEFT JOIN tmp.tmp_hai_qctag_inp_enc_07_pre_etiology pe
ON pe.encounter_id = v.encounter_id
LEFT JOIN tmp.tmp_hai_qctag_inp_enc_08_infected inf
ON inf.encounter_id = v.encounter_id
-- org 已提前到 dict_dept 之前（TFS 266405：需先取机构域才能按机构域关联科室字典）
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code 
AND hos.is_del = '0'
;
CREATE INDEX idx_hai_inp_enc_99 ON tmp.tmp_hai_qctag_inp_enc_99_final (encounter_id);
-- ----------------------------------------------------------------------------
-- 落库
-- ----------------------------------------------------------------------------
-- TFS 266408 问题1：删除键补齐机构域，与目标唯一索引
--   (业务ID,
     sys_soid,
     hosp_scope_soid) 三列对齐。原写法只按前两列删除，
--   同一业务 ID 跨机构域出现时会先删掉其他机构域的行、再只插回一行。
DELETE 
FROM public.HAI_QCTAG_INP_ENC t
USING tmp.tmp_hai_qctag_inp_enc_99_final f
WHERE
t.ENCOUNTER_ID = f.encounter_id
AND t.SYS_SOID = f.sys_soid
AND t.HOSP_SCOPE_SOID = f.hosp_scope_soid
;
INSERT INTO public.HAI_QCTAG_INP_ENC
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_FLAG,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
RECORD_AT,
ADMIT_AT,
ADMIT_DEPT_ID,
ADMIT_DEPT_NO,
ADMIT_DEPT_NAME,
DISCHARGE_AT,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
KEY_ABX_FLAG,
KEY_ABX_COMBI_FLAG,
PRE_ETIOLOGY_FLAG,
DISCHARGE_TYPE_CODE,
DISCHARGE_TYPE_NO,
DISCHARGE_TYPE_NAME,
DEATH_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
SYS_DATA_SOURCE,
IS_SYNC,
LOCAL_CREATED_AT,
LOCAL_MODIFIED_AT,
SOURCE_TABLE_CREATED_AT,
LOCAL_TABLE_CREATED_AT,
SURG_FLAG,
INCIS_C1_SURG_FLAG,
INFECTED_FLAG,
ANTIBACT_TREAT_FLAG,
ABX_SYSTEMIC_FLAG
)
SELECT
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
newborn_flag,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
admit_at,
admit_dept_id,
admit_dept_no,
admit_dept_name,
discharge_at,
disch_dept_id,
disch_dept_no,
disch_dept_name,
attending_doctor_id,
attending_doctor_no,
attending_doctor_name,
primary_diag_no,
primary_diag_name,
key_abx_flag,
key_abx_combi_flag,
pre_etiology_flag,
discharge_type_code,
discharge_type_no,
discharge_type_name,
death_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
surg_flag,
incis_c1_surg_flag,
infected_flag,
antibact_treat_flag,
abx_systemic_flag
FROM tmp.tmp_hai_qctag_inp_enc_99_final
;
```

