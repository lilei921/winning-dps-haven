# 作业: 脑损伤_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500796160978970627 - BDI_QCTAG_INP_ENC_60)

目标表：PUBLIC.BDI_QCTAG_INP_ENC


```sql
-- ============================================================================
-- BDI_QCTAG_INP_ENC  脑损伤专项住院就诊记录质量标签抽取（60 版）
-- ----------------------------------------------------------------------------
-- 口径基线：脑损伤评价_修复版v3_20261112.xlsx  Sheet1 的 SQL 列（30 行 = 10 段 × 3 副本）
-- 目标库  ：public.bdi_qctag_inp_enc
-- 源库    ：ods_win60 / ods_sf / public
-- 增量字段：所有参与 ODS 表 lake_modified_at（统一用 ${QCTAG_INCREMENT_TIME}）
-- flag 值域：98175 = 是，98176 = 否
-- ----------------------------------------------------------------------------
-- v15（2026-11-21）：① 修无口径风险 4 项（P0-2 随访 
LEFT JOIN 条件、P1-2 体征同源、
--   P1-3 主治医师整行取、P2-2/P2-3 删除标志补齐）；② main_dx_all 接线为「主诊断集合」判定。
-- v16（2026-11-24）：TFS 267994 mRS 取值正则补 (?i) 4 处（住院 / 门诊各 2 处）；
--   TFS 268001 GCS 回退正则补 (?i) 8 处（住院 / 门诊各 4 处），与同段 has_mrs / has_gcs_a / has_gcs_b
--   的 ~* 判定口径对齐；修复因「判定忽略大小写、取值区分大小写」口径分裂导致的分值取空。
-- ----------------------------------------------------------------------------
-- 10 段指标 → 18 个 flag 的对应关系
--   指标1  自发性脑出血CTA检查率             sich_flag + cta_done_flag
--   指标2  自发性脑出血GCS评估率             sich_flag + gcs_assess_flag
--   指标3  自发性脑出血mRS评估率             sich_flag + mrs_assess_flag
--   指标4  轻中度自发性脑出血紧急降压有效率   sich_flag + mild_sich_flag
--                                           + emerg_antihpn_flag + antihpn_effective_flag
--   指标5  自发性脑出血随访率                sich_flag + followup_6m_flag
--   指标6  急性重型颅脑创伤ICP监测率         severe_tbi_flag + icp_monitor_flag
--   指标7  急性颅脑创伤GCS评估率             tbi_flag + gcs_assess_flag
--   指标8  急性颅脑创伤随访GOS评估率         tbi_flag + followup_6m_gos_flag
--   指标9  急性脑梗死初诊脑血管影像学评估率   aci_flag + aci_first_diag_flag + cvimg_done_flag
--   指标10 脑梗死患者康复治疗率              ci_flag + rehab_flag
-- ----------------------------------------------------------------------------
-- 【现场适配点】主诊断标志码——住院/门诊两个来源字典不同，切勿一并替换
--   住院支 02_dx 别名 d（ods_win60.inp_patient_enc_diagnosis）：
--     '98451' = 主要诊断，GA2612 测试库实测该表 98451 有 4796 行，**保持 98451**。
--   门诊支 02_dx 别名 dp（ods_win60.diagnosis_principal）：
--     '432176' = 主要诊断 / '432177' = 附属诊断，测试库 98451 为 0 行，
--     故此处已按现场字典取 '432176'（对应 TFS 266053）。
--   公版 xlsx 基线两侧均写 98451（value_no=1「主要诊断」）。换现场时须分别核对
--   这两张表的 diagnosis_pri_sec_code 实际取值后再改，不可只核一侧、也不可两侧同改。
-- ----------------------------------------------------------------------------
-- 【结构说明】xlsx 每段是完整 CTE 链；本脚本按门禁拆成显式临时表：
--   00_inc_key       病历内容表增量键暂存（encounter_id 为 varchar，先转数值键，
--                    规避 
JOIN ON 里出现 CAST）
--   00_dict_enc_type 就诊类型术语（97746，住院 + 门诊两来源）
--   00_dict_outcome  离院方式术语（64591 现场字典 ∪ 97767 国家标准，见 00b）
--   main             增量圈定的就诊池（住院 ∪ 门诊，含证据表增量分支）
--   01_enc           就诊主档（患者 / 时间 / 就诊类型 / 离院方式）
--   01b_doc          主治医师（住院参与人 1000096 / 门诊接诊医师）
--   02_dx            就诊 × 诊断类别命中（含 SICH 五条判定的编码侧证据）
--   03_enc_dx        01 + 02 合并，作为后续唯一驱动集
--   04_emr_doc       文书级抽取（SICH 文本证据 / GCS 分值 / mRS / GOS / 时点）
--   05a_emr_agg      文书按就诊聚合（GCS 三档 / 评估标志 / TBI 双时点）
--   05_sich          SICH 五条判定三态打标（P / F / U）
--   05_emr_flag      三态计数 + GCS / mRS / GOS / TBI 汇总
--   06_order         医嘱证据（静脉降压 / ICP / 康复）
--   07_settle        结算证据（CTA / 脑血管影像）
--   08_vital         体征（入院基线 SBP）
--   09a_sf           随访系统按 biz_role_id 聚合
--   09_fu            随访（随访域成品表 + 随访系统 + 文书 GOS，6 个月窗口）
--   10a_onset        发病相对小时数（文本推算）
--   10b_event        发病时点与首次静脉降压时点
--   10b_anti         用药后 1 小时血压达标情况
--   10c_aci_raw      既往 I63 诊断事实（全历史）
--   10d_aci_hist     每个患者最早一次 I63 时点（初诊判定用）
--   10_flag          18 个 flag 汇总（一就诊一行）
--   99_final         输出 public 表 55 列
--   del_key          软删除同步键（本期 lake_del_flag = 1 的就诊，落库前先清理）
-- ----------------------------------------------------------------------------
-- 【现场数据现状（GA2604 实测，2026-11-12）】影响出数但不影响逻辑正确性：
--   inp_patient_enc_diagnosis  0 行   → 住院侧诊断全断，住院主诊断为 NULL
--   outp_emr_content           0 行   → 门诊文书证据为空
--   inp_cli_order_item         7 行   → 降压 / ICP / 康复医嘱证据极少
--   inpatient_participant      0 行   → 住院主治医师为空（不改逻辑，等源数据）
--   inpat_health_condition     每住院 1 行入院体征 → 用药后血压序列为空，
--                              指标4 的有效缓解分子天然偏严
--   fu_qctag_plan / fu_qctag_followup 0 行 → 6 个月随访由随访系统 ods_sf 兜底
--   ※ 2026-11-16 P0-4：住院主档 inpatient_encounter 已补 lake_del_flag 过滤（11 处 
JOIN + 首路 
WHERE）；
--     门诊主档 outpatient_encounter 的该列待现场证实，暂留 is_del。
--   上述缺口补数后，本脚本无需改逻辑即可出数。
-- ============================================================================
-- ----------------------------------------------------------------------------
-- 00a 病历内容增量键暂存
--    public.inp_emr_content / outp_emr_content 的 encounter_id、hospital_soid 是
--    varchar，与 ods_win60 就诊表的 numeric 类型不一致。
JOIN ON 内禁止 CAST，
--    因此先把增量命中的键落成数值键，主临时表再按数值等值关联。
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_00_inc_key;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_00_inc_key
(
src VARCHAR(8),
encounter_id NUMERIC(19,
     0),
hospital_soid NUMERIC(19,
     0)
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_00_inc_key
(
src,
encounter_id,
hospital_soid
)
SELECT
'住院' AS src,
CAST(ec.encounter_id AS NUMERIC(19,
     0)) AS encounter_id,
CAST(ec.hospital_soid AS NUMERIC(19,
     0)) AS hospital_soid
FROM public.inp_emr_content ec
WHERE ec.local_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(ec.is_del,
     0) = 0
AND ec.encounter_id ~ '^[0-9]+$'
AND ec.hospital_soid ~ '^[0-9]+$'
UNION
SELECT
'门诊' AS src,
CAST(ec.encounter_id AS NUMERIC(19,
     0)) AS encounter_id,
CAST(ec.hospital_soid AS NUMERIC(19,
     0)) AS hospital_soid
FROM public.outp_emr_content ec
WHERE ec.local_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(ec.is_del,
     0) = 0
AND ec.encounter_id ~ '^[0-9]+$'
AND ec.hospital_soid ~ '^[0-9]+$'
;
CREATE INDEX idx_bdi_qctag_inp_enc_00a_inc_key_01 ON tmp.tmp_bdi_qctag_inp_enc_00_inc_key (src,
     encounter_id,
     hospital_soid);
-- ----------------------------------------------------------------------------
-- 00 主临时表：增量圈定的就诊池
--    住院侧：就诊表增量 ∪ 住院诊断增量 ∪ 医嘱增量 ∪ 体征增量
--            ∪ 结算增量 ∪ 病历内容增量 ∪ 随访系统增量
--            ∪ 参与人增量 ∪ 随访域成品表增量（fu_qctag_plan / fu_qctag_followup）
--    门诊侧：门诊就诊表增量 ∪ 门诊诊断增量 ∪ 结算增量 ∪ 病历内容增量
--            ∪ 门诊诊断明细增量（diagnosis_principal：02_dx 门诊侧与 10c 历史 I63 均依赖它）
--    ※ 按技能包规则，增量条件只出现在本段；下游业务临时表不再重复过滤，
--      以保证「证据表变更也能触发对应就诊重算」。
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_main;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_main
(
enc_key VARCHAR(64),
src VARCHAR(8),
encounter_id NUMERIC(19,
     0),
encounter_id_text VARCHAR(64),
target_encounter_id VARCHAR(64),
person_id NUMERIC(19,
     0),
person_id_text VARCHAR(64),
hospital_soid NUMERIC(19,
     0),
hospital_soid_text VARCHAR(64),
biz_role_id BIGINT,
hosp_scope_soid VARCHAR(64),
sys_soid VARCHAR(64)
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_main
(
enc_key,
src,
encounter_id,
encounter_id_text,
target_encounter_id,
person_id,
person_id_text,
hospital_soid,
hospital_soid_text,
biz_role_id,
hosp_scope_soid,
sys_soid
)
SELECT
'I' || CAST(ie.encounter_id AS VARCHAR(64)) AS enc_key,
'住院' AS src,
ie.encounter_id,
CAST(ie.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(ie.encounter_id AS VARCHAR(64)) AS target_encounter_id,
ie.person_id,
CAST(ie.person_id AS VARCHAR(64)) AS person_id_text,
ie.hospital_soid,
CAST(ie.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
ie.biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(ie.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(ie.lake_del_flag,
     0) = 0
UNION
SELECT
'I' || CAST(ie.encounter_id AS VARCHAR(64)) AS enc_key,
'住院' AS src,
ie.encounter_id,
CAST(ie.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(ie.encounter_id AS VARCHAR(64)) AS target_encounter_id,
ie.person_id,
CAST(ie.person_id AS VARCHAR(64)) AS person_id_text,
ie.hospital_soid,
CAST(ie.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
ie.biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(ie.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.inp_patient_enc_diagnosis d
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = d.encounter_id
AND ie.hospital_soid = d.hospital_soid
AND COALESCE(ie.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
'O' || CAST(oe.encounter_id AS VARCHAR(64)) AS enc_key,
'门诊' AS src,
oe.encounter_id,
CAST(oe.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(oe.encounter_id AS VARCHAR(64)) AS target_encounter_id,
oe.person_id,
CAST(oe.person_id AS VARCHAR(64)) AS person_id_text,
oe.hospital_soid,
CAST(oe.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
CAST(0 AS BIGINT) AS biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(oe.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.outpatient_encounter oe
LEFT JOIN public.basedata_organization org
ON CAST(oe.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
-- 【P2-2 修复 2026-11-21】原 TODO(P0-4 门诊侧) 关闭：ods_win60.outpatient_encounter 的
--   lake_del_flag 已现场证实存在（GA2604 information_schema）。门诊侧 8 处 oe 统一补
--   lake_del_flag 过滤，与住院侧口径一致；删除类变更由 del_key 段（lake_del_flag=1）负责下架。
WHERE oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(oe.lake_del_flag,
     0) = 0
UNION
SELECT
'O' || CAST(oe.encounter_id AS VARCHAR(64)) AS enc_key,
'门诊' AS src,
oe.encounter_id,
CAST(oe.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(oe.encounter_id AS VARCHAR(64)) AS target_encounter_id,
oe.person_id,
CAST(oe.person_id AS VARCHAR(64)) AS person_id_text,
oe.hospital_soid,
CAST(oe.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
CAST(0 AS BIGINT) AS biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(oe.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.diagnosis_encounter de
INNER JOIN ods_win60.outpatient_encounter oe
ON oe.encounter_id = de.encounter_id
AND oe.hospital_soid = de.hospital_soid
AND COALESCE(oe.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(oe.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
'I' || CAST(ie.encounter_id AS VARCHAR(64)) AS enc_key,
'住院' AS src,
ie.encounter_id,
CAST(ie.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(ie.encounter_id AS VARCHAR(64)) AS target_encounter_id,
ie.person_id,
CAST(ie.person_id AS VARCHAR(64)) AS person_id_text,
ie.hospital_soid,
CAST(ie.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
ie.biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(ie.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.inp_cli_order_item oi
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
AND COALESCE(ie.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(oi.is_del,
     0) = 0
UNION
SELECT
'I' || CAST(ie.encounter_id AS VARCHAR(64)) AS enc_key,
'住院' AS src,
ie.encounter_id,
CAST(ie.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(ie.encounter_id AS VARCHAR(64)) AS target_encounter_id,
ie.person_id,
CAST(ie.person_id AS VARCHAR(64)) AS person_id_text,
ie.hospital_soid,
CAST(ie.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
ie.biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(ie.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.inpat_health_condition vs
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = vs.encounter_id
AND ie.hospital_soid = vs.hospital_soid
AND COALESCE(ie.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE vs.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(vs.is_del,
     0) = 0
UNION
SELECT
'I' || CAST(ie.encounter_id AS VARCHAR(64)) AS enc_key,
'住院' AS src,
ie.encounter_id,
CAST(ie.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(ie.encounter_id AS VARCHAR(64)) AS target_encounter_id,
ie.person_id,
CAST(ie.person_id AS VARCHAR(64)) AS person_id_text,
ie.hospital_soid,
CAST(ie.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
ie.biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(ie.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
-- 【TFS 267341】住院费用改取住院费用明细（inpatient_bill_detail）。
--   settlement_detail 是门诊收费表：现场实测 68,
    905 行 100% 命中 outpatient_encounter，
--   命中 inpatient_encounter 为 0 行，原写法本分支恒 0 行 —— 住院补录费用不会触发重算。
--   住院费用明细取 ods_win60.inpatient_bill_detail：该表自带 encounter_id 与 hospital_soid，
--   直接与就诊表对齐，不再经 inpatient_settlement 中转（结算单未生成/未落库也照样能圈到）。
FROM ods_win60.inpatient_bill_detail ibd
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = ibd.encounter_id
-- hospital_soid 有值时做院区校验；为空时只按 encounter_id 关联，
-- 避免费用明细未回填院区（现场可能存在）时整条就诊被丢掉
AND (ibd.hospital_soid IS NULL 
OR ie.hospital_soid = ibd.hospital_soid)
AND COALESCE(ie.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE ibd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(ibd.is_del,
     0) = 0
UNION
SELECT
'O' || CAST(oe.encounter_id AS VARCHAR(64)) AS enc_key,
'门诊' AS src,
oe.encounter_id,
CAST(oe.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(oe.encounter_id AS VARCHAR(64)) AS target_encounter_id,
oe.person_id,
CAST(oe.person_id AS VARCHAR(64)) AS person_id_text,
oe.hospital_soid,
CAST(oe.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
CAST(0 AS BIGINT) AS biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(oe.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.settlement_detail sd
INNER JOIN ods_win60.outpatient_encounter oe
ON oe.encounter_id = sd.encounter_id
AND oe.hospital_soid = sd.hospital_soid
AND COALESCE(oe.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(oe.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE sd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(sd.is_del,
     0) = 0
UNION
SELECT
'I' || CAST(ie.encounter_id AS VARCHAR(64)) AS enc_key,
'住院' AS src,
ie.encounter_id,
CAST(ie.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(ie.encounter_id AS VARCHAR(64)) AS target_encounter_id,
ie.person_id,
CAST(ie.person_id AS VARCHAR(64)) AS person_id_text,
ie.hospital_soid,
CAST(ie.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
ie.biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(ie.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM tmp.tmp_bdi_qctag_inp_enc_00_inc_key k
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = k.encounter_id
AND ie.hospital_soid = k.hospital_soid
AND COALESCE(ie.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE k.src = '住院'
UNION
SELECT
'O' || CAST(oe.encounter_id AS VARCHAR(64)) AS enc_key,
'门诊' AS src,
oe.encounter_id,
CAST(oe.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(oe.encounter_id AS VARCHAR(64)) AS target_encounter_id,
oe.person_id,
CAST(oe.person_id AS VARCHAR(64)) AS person_id_text,
oe.hospital_soid,
CAST(oe.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
CAST(0 AS BIGINT) AS biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(oe.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM tmp.tmp_bdi_qctag_inp_enc_00_inc_key k
INNER JOIN ods_win60.outpatient_encounter oe
ON oe.encounter_id = k.encounter_id
AND oe.hospital_soid = k.hospital_soid
AND COALESCE(oe.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(oe.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE k.src = '门诊'
UNION
SELECT
'I' || CAST(ie.encounter_id AS VARCHAR(64)) AS enc_key,
'住院' AS src,
ie.encounter_id,
CAST(ie.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(ie.encounter_id AS VARCHAR(64)) AS target_encounter_id,
ie.person_id,
CAST(ie.person_id AS VARCHAR(64)) AS person_id_text,
ie.hospital_soid,
CAST(ie.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
ie.biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(ie.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_sf.p_visit_plan_patient pp
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.biz_role_id = pp.biz_patid
AND COALESCE(ie.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
--    新增 4 路（2026-11-16 P0-3）：
--      参与人（住院主治医师）、门诊诊断明细（02_dx 门诊侧 / 10c 历史 I63）、
--      随访域成品表 fu_qctag_plan / fu_qctag_followup（指标5 / 指标8 的唯一数据源）。
--      这几张表补录/更正后，原脚本不会触发对应就诊重算 ⇒ 指标恒 0 或主治医师恒空。
--    【增量列已现场核实·2026-11-16 20:51】4 张表的增量列全部存在，本段可直接执行：
--      public.fu_qctag_plan.local_modified_at          ✔
--      public.fu_qctag_followup.local_modified_at      ✔
--      ods_win60.diagnosis_principal.lake_modified_at  ✔
--      ods_win60.inpatient_participant.lake_modified_at ✔
--      ※ public 层用 local_modified_at、ODS 层用 lake_modified_at，两套审计列口径不同，
--        不能统一成同一个列名；换环境时若列名有变，只改下面 4 个分支的 
WHERE，
--        不要动 01~11 路。
--      核实 SQL（换库复查时照抄，返回 4 行即通过）：
--        
SELECT table_schema,
     table_name,
     column_name 
FROM information_schema.columns
--         
WHERE (table_schema,
     table_name,
     column_name) IN (
--               ('public',
    'fu_qctag_plan',
    'local_modified_at'),
--               ('public',
    'fu_qctag_followup',
    'local_modified_at'),
--               ('ods_win60',
    'diagnosis_principal',
    'lake_modified_at'),
--               ('ods_win60',
    'inpatient_participant',
    'lake_modified_at'))
UNION
SELECT
'I' || CAST(ie.encounter_id AS VARCHAR(64)) AS enc_key,
'住院' AS src,
ie.encounter_id,
CAST(ie.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(ie.encounter_id AS VARCHAR(64)) AS target_encounter_id,
ie.person_id,
CAST(ie.person_id AS VARCHAR(64)) AS person_id_text,
ie.hospital_soid,
CAST(ie.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
ie.biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(ie.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.inpatient_participant ip
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = ip.encounter_id
AND ie.hospital_soid = ip.hospital_soid
AND COALESCE(ie.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(ip.is_del,
     0) = 0
UNION
SELECT
'O' || CAST(oe.encounter_id AS VARCHAR(64)) AS enc_key,
'门诊' AS src,
oe.encounter_id,
CAST(oe.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(oe.encounter_id AS VARCHAR(64)) AS target_encounter_id,
oe.person_id,
CAST(oe.person_id AS VARCHAR(64)) AS person_id_text,
oe.hospital_soid,
CAST(oe.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
CAST(0 AS BIGINT) AS biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(oe.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.diagnosis_principal dp
INNER JOIN ods_win60.diagnosis_encounter de
ON de.diagnosis_encounter_id = dp.diagnosis_encounter_id
AND de.hospital_soid = dp.hospital_soid
INNER JOIN ods_win60.outpatient_encounter oe
ON oe.encounter_id = de.encounter_id
AND oe.hospital_soid = de.hospital_soid
AND COALESCE(oe.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(oe.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE dp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(dp.is_del,
     0) = 0
UNION
SELECT
'I' || CAST(ie.encounter_id AS VARCHAR(64)) AS enc_key,
'住院' AS src,
ie.encounter_id,
CAST(ie.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(ie.encounter_id AS VARCHAR(64)) AS target_encounter_id,
ie.person_id,
CAST(ie.person_id AS VARCHAR(64)) AS person_id_text,
ie.hospital_soid,
CAST(ie.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
ie.biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(ie.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM (
-- public 层随访成品表的 encounter_id 为 varchar，且类型在两种环境可能不同，
-- 统一先 CAST 成 varchar 判纯数字、再 CAST 成数值键，
JOIN ON 内不出现函数
SELECT CAST(fp.encounter_id AS NUMERIC(19,
     0)) AS encounter_id
FROM public.fu_qctag_plan fp
WHERE fp.local_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(fp.is_del,
     0) = 0
AND CAST(fp.encounter_id AS VARCHAR(64)) ~ '^[0-9]+$'
) fk
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = fk.encounter_id
AND COALESCE(ie.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
UNION
SELECT
'I' || CAST(ie.encounter_id AS VARCHAR(64)) AS enc_key,
'住院' AS src,
ie.encounter_id,
CAST(ie.encounter_id AS VARCHAR(64)) AS encounter_id_text,
CAST(ie.encounter_id AS VARCHAR(64)) AS target_encounter_id,
ie.person_id,
CAST(ie.person_id AS VARCHAR(64)) AS person_id_text,
ie.hospital_soid,
CAST(ie.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
ie.biz_role_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(ie.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM (
SELECT CAST(ff.encounter_id AS NUMERIC(19,
     0)) AS encounter_id
FROM public.fu_qctag_followup ff
WHERE ff.local_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(ff.is_del,
     0) = 0
AND CAST(ff.encounter_id AS VARCHAR(64)) ~ '^[0-9]+$'
) fk
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = fk.encounter_id
AND COALESCE(ie.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
;
CREATE INDEX idx_bdi_qctag_inp_enc_main_01 ON tmp.tmp_bdi_qctag_inp_enc_main (enc_key);
-- ----------------------------------------------------------------------------
-- 00b 术语字典（就诊类型 97746 / 离院方式 64591 ∪ 97767）
--    门禁要求字典走 public.value_set，但 
JOIN ON 内不得出现 CAST 以外的函数与
--    附加条件；因此先把字典按码表裁好落到临时表，主表只做单等值关联。
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_00_dict_enc_type;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_00_dict_enc_type
(
value_id VARCHAR(64),
value_no VARCHAR(64),
value_desc VARCHAR(256)
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_00_dict_enc_type
(
value_id,
value_no,
value_desc
)
SELECT
CAST(vs.value_id AS VARCHAR(64)) AS value_id,
CAST(vs.value_no AS VARCHAR(64)) AS value_no,
CAST(vs.value_desc AS VARCHAR(256)) AS value_desc
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.value_set vs
ON CAST(ie.encounter_type_code AS VARCHAR) = vs.value_id
WHERE vs.code_system_id = '97746'
AND vs.is_del = '0'
UNION
SELECT
CAST(vs.value_id AS VARCHAR(64)) AS value_id,
CAST(vs.value_no AS VARCHAR(64)) AS value_no,
CAST(vs.value_desc AS VARCHAR(256)) AS value_desc
FROM ods_win60.outpatient_encounter oe
INNER JOIN public.value_set vs
ON CAST(oe.encounter_type_code AS VARCHAR) = vs.value_id
WHERE vs.code_system_id = '97746'
AND vs.is_del = '0'
;
CREATE INDEX idx_bdi_qctag_inp_enc_00_dict_enc_type_01 ON tmp.tmp_bdi_qctag_inp_enc_00_dict_enc_type (value_id);
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_00_dict_outcome;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_00_dict_outcome
(
value_id VARCHAR(64),
value_no VARCHAR(64),
value_desc VARCHAR(256)
);
-- 【2026-11-18 修复 TFS#266055 问题①】原 `
WHERE vs.code_system_id = '97767'` 写死了国家标准码表，
--   而源表 ods_win60.inpatient_encounter.discharge_outcome_code 存的是现场字典 64591 体系的
--   value_id（死亡 136571 / 治愈 64592 / 好转 64593 / 稳定 64594 / 其他 136572），
--   两套 value_id 无交集 ⇒ 本临时表为空 ⇒ 01_enc 回填的 DISCHARGE_OUTCOME_NO / NAME 100% 为 NULL。
--   现在同时接受 64591（现场）与 97767（国家标准）两套，按源值实际命中的那套建表，不再绑死单个码表。
--   两套码表的 value_id 段位不重叠（97767 为 1383xx，64591 为 6459x / 13657x），共存不会撞行；
--   末尾 
GROUP BY value_id 是兜底：万一同一 value_id 同时出现在两套码表里也只保留一行，
--   避免 01_enc 的 
LEFT JOIN 因字典重复而放大行数。
--   注意 death_flag 依赖本表回填出的 value_no，本处修好后它才有值可取（见后层 death_flag 注释）。
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_00_dict_outcome
(
value_id,
value_no,
value_desc
)
SELECT
CAST(vs.value_id AS VARCHAR(64)) AS value_id,
CAST(MAX(vs.value_no) AS VARCHAR(64)) AS value_no,
CAST(MAX(vs.value_desc) AS VARCHAR(256)) AS value_desc
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.value_set vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = vs.value_id
WHERE vs.code_system_id IN ('64591',
     '97767')
AND vs.is_del = '0'
GROUP BY vs.value_id
;
CREATE INDEX idx_bdi_qctag_inp_enc_00_dict_outcome_01 ON tmp.tmp_bdi_qctag_inp_enc_00_dict_outcome (value_id);
-- ----------------------------------------------------------------------------
-- 01 就诊主档：患者标识 / 就诊时间 / 就诊类型 / 离院方式
--    pid 口径与 xlsx 一致：身份证号(15/18 位) > person_id > encounter_id
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_01_enc;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_01_enc
(
enc_key VARCHAR(64),
src VARCHAR(8),
encounter_id NUMERIC(19,
     0),
encounter_id_text VARCHAR(64),
person_id NUMERIC(19,
     0),
person_id_text VARCHAR(64),
hospital_soid NUMERIC(19,
     0),
hospital_soid_text VARCHAR(64),
hosp_scope_soid VARCHAR(64),
sys_soid VARCHAR(64),
pid VARCHAR(64),
patient_name VARCHAR(128),
idcard_no VARCHAR(64),
mr_no VARCHAR(64),
birth_date DATE,
admitted_at TIMESTAMP,
discharged_at TIMESTAMP,
occur_at TIMESTAMP,
lake_modified_at TIMESTAMP,
encounter_type_code VARCHAR(64),
encounter_type_no VARCHAR(64),
encounter_type_name VARCHAR(128),
dept_id VARCHAR(64),
dept_no VARCHAR(64),
dept_name VARCHAR(128),
discharge_outcome_code VARCHAR(64),
discharge_outcome_no VARCHAR(64),
discharge_outcome_name VARCHAR(128)
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_01_enc
(
enc_key,
src,
encounter_id,
encounter_id_text,
person_id,
person_id_text,
hospital_soid,
hospital_soid_text,
hosp_scope_soid,
sys_soid,
pid,
patient_name,
idcard_no,
mr_no,
birth_date,
admitted_at,
discharged_at,
occur_at,
lake_modified_at,
encounter_type_code,
encounter_type_no,
encounter_type_name,
dept_id,
dept_no,
dept_name,
discharge_outcome_code,
discharge_outcome_no,
discharge_outcome_name
)
SELECT
m.enc_key,
m.src,
m.encounter_id,
m.encounter_id_text,
m.person_id,
m.person_id_text,
m.hospital_soid,
m.hospital_soid_text,
m.hosp_scope_soid,
m.sys_soid,
COALESCE(
CASE 
WHEN LENGTH(TRIM(ie.idcard_no)) IN (15,
     18) 
THEN UPPER(TRIM(ie.idcard_no)) 
END,
'P' || CAST(ie.person_id AS VARCHAR(64)),
'E' || CAST(ie.encounter_id AS VARCHAR(64))
) AS pid,
CAST(ie.full_name AS VARCHAR(128)) AS patient_name,
CAST(TRIM(ie.idcard_no) AS VARCHAR(64)) AS idcard_no,
CAST(ie.imrn AS VARCHAR(64)) AS mr_no,
CAST(ie.birth_date AS DATE) AS birth_date,
ie.admitted_at,
COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at) AS discharged_at,
COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at) AS occur_at,
ie.lake_modified_at,
CAST(ie.encounter_type_code AS VARCHAR(64)) AS encounter_type_code,
CAST(enc_type_vs.value_no AS VARCHAR(64)) AS encounter_type_no,
CAST(enc_type_vs.value_desc AS VARCHAR(128)) AS encounter_type_name,
CAST(ie.current_dept_id AS VARCHAR(64)) AS dept_id,
CAST(ie.current_dept_no AS VARCHAR(64)) AS dept_no,
CAST(ie.current_dept_name AS VARCHAR(128)) AS dept_name,
CAST(ie.discharge_outcome_code AS VARCHAR(64)) AS discharge_outcome_code,
CAST(outcome_vs.value_no AS VARCHAR(64)) AS discharge_outcome_no,
CAST(outcome_vs.value_desc AS VARCHAR(128)) AS discharge_outcome_name
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
AND COALESCE(ie.lake_del_flag,
     0) = 0
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_00_dict_enc_type enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_00_dict_outcome outcome_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = outcome_vs.value_id
WHERE m.src = '住院'
AND COALESCE(ie.is_del,
     0) = 0
UNION ALL
SELECT
m.enc_key,
m.src,
m.encounter_id,
m.encounter_id_text,
m.person_id,
m.person_id_text,
m.hospital_soid,
m.hospital_soid_text,
m.hosp_scope_soid,
m.sys_soid,
COALESCE(
CASE 
WHEN LENGTH(TRIM(oe.idcard_no)) IN (15,
     18) 
THEN UPPER(TRIM(oe.idcard_no)) 
END,
'P' || CAST(oe.person_id AS VARCHAR(64)),
'E' || CAST(oe.encounter_id AS VARCHAR(64))
) AS pid,
CAST(oe.patient_name AS VARCHAR(128)) AS patient_name,
CAST(TRIM(oe.idcard_no) AS VARCHAR(64)) AS idcard_no,
CAST(oe.person_id AS VARCHAR(64)) AS mr_no,
NULL::DATE AS birth_date,
NULL::TIMESTAMP AS admitted_at,
NULL::TIMESTAMP AS discharged_at,
COALESCE(oe.visited_at,
     oe.first_visited_at,
     oe.created_at) AS occur_at,
oe.lake_modified_at,
CAST(oe.encounter_type_code AS VARCHAR(64)) AS encounter_type_code,
CAST(enc_type_vs.value_no AS VARCHAR(64)) AS encounter_type_no,
CAST(enc_type_vs.value_desc AS VARCHAR(128)) AS encounter_type_name,
CAST(oe.visited_dept_id AS VARCHAR(64)) AS dept_id,
CAST(oe.visited_dept_no AS VARCHAR(64)) AS dept_no,
CAST(oe.visited_dept_name AS VARCHAR(128)) AS dept_name,
NULL::VARCHAR(64) AS discharge_outcome_code,
NULL::VARCHAR(64) AS discharge_outcome_no,
NULL::VARCHAR(128) AS discharge_outcome_name
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.outpatient_encounter oe
ON m.encounter_id = oe.encounter_id
AND m.hospital_soid = oe.hospital_soid
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_00_dict_enc_type enc_type_vs
ON CAST(oe.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE m.src = '门诊'
AND COALESCE(oe.is_del,
     0) = 0
AND COALESCE(oe.lake_del_flag,
     0) = 0
AND oe.cancelled_at IS NULL
;
CREATE INDEX idx_bdi_qctag_inp_enc_01_enc_01 ON tmp.tmp_bdi_qctag_inp_enc_01_enc (enc_key);
-- ----------------------------------------------------------------------------
-- 01b 主治医师（住院取参与人表最早一条 / 门诊取接诊医师）
--    inpatient_participant 与 outpatient_encounter 均已带编号与姓名，
--    不再二次关联 employee_info。
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_01b_doc;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_01b_doc
(
enc_key VARCHAR(64),
atnd_doc_id VARCHAR(64),
atnd_doc_no VARCHAR(64),
atnd_doc_name VARCHAR(128)
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_01b_doc
(
enc_key,
atnd_doc_id,
atnd_doc_no,
atnd_doc_name
)
-- 【P1-3 修复 2026-11-21】原写法三列各自 MIN()：
--   一个住院有主任 + 主治两位参与人时，id 取最小的、name 也取最小的，两者可能来自不同医师，
--   拼出一个不存在的「医师 id + 姓名」组合（与 TFS 266660 的「三列独立 MAX」同型错误）。
--   改为 ROW_NUMBER() 整行选取，id / no / name 保证同源；排序按参与时间
--   （participant_at 缺失退回 created_at / modified_at）→ 顺序号 → employee_id，
--   与段注释「取参与人表最早一条」一致。
SELECT
t.enc_key,
CAST(t.employee_id AS VARCHAR(64)) AS atnd_doc_id,
CAST(t.employee_no AS VARCHAR(64)) AS atnd_doc_no,
CAST(t.employee_name AS VARCHAR(128)) AS atnd_doc_name
FROM (
SELECT
m.enc_key,
ip.employee_id,
emp.employee_no,
emp.employee_name,
ROW_NUMBER() OVER (
PARTITION BY m.enc_key
ORDER BY COALESCE(ip.participant_at,
     ip.created_at,
     ip.modified_at) ASC NULLS LAST,
ip.order_num ASC NULLS LAST,
ip.employee_id ASC
) AS rn
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.inpatient_participant ip
ON ip.encounter_id = m.encounter_id
AND ip.hospital_soid = m.hospital_soid
INNER JOIN ods_win60.employee_info emp
ON ip.employee_id = emp.employee_id
WHERE m.src = '住院'
AND COALESCE(ip.is_del,
     0) = 0
AND COALESCE(ip.lake_del_flag,
     0) = 0
AND ip.inpat_participant_type_code = 1000096
) t
WHERE t.rn = 1
UNION ALL
SELECT
m.enc_key,
CAST(oe.visited_doctor_id AS VARCHAR(64)) AS atnd_doc_id,
CAST(oe.visited_doctor_no AS VARCHAR(64)) AS atnd_doc_no,
CAST(oe.visited_doctor_name AS VARCHAR(128)) AS atnd_doc_name
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.outpatient_encounter oe
ON oe.encounter_id = m.encounter_id
AND oe.hospital_soid = m.hospital_soid
AND COALESCE(oe.lake_del_flag,
     0) = 0
WHERE m.src = '门诊'
;
CREATE INDEX idx_bdi_qctag_inp_enc_01b_doc_01 ON tmp.tmp_bdi_qctag_inp_enc_01b_doc (enc_key);
-- ----------------------------------------------------------------------------
-- 02 就诊 × 诊断类别命中（一就诊一行）
--    主诊断 = diagnosis_pri_sec_code '98451'（公版主诊断码，现场不同改此值）
--    诊断类别：颅脑创伤 S00-S09 / 高血压 I10-I15 / 凝血障碍 / 血管病变 / 脑肿瘤
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_02_dx;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_02_dx
(
enc_key VARCHAR(64),
hospital_soid NUMERIC(19,
     0),
main_dx VARCHAR(64),
main_dx_code VARCHAR(64),
main_dx_name VARCHAR(256),
main_dx_all VARCHAR(4000),
all_dx VARCHAR(4000),
dx_trauma_flag SMALLINT,
dx_htn_flag SMALLINT,
dx_coag_flag SMALLINT,
dx_vasc_flag SMALLINT,
dx_tumor_flag SMALLINT
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_02_dx
(
enc_key,
hospital_soid,
main_dx,
main_dx_code,
main_dx_name,
main_dx_all,
all_dx,
dx_trauma_flag,
dx_htn_flag,
dx_coag_flag,
dx_vasc_flag,
dx_tumor_flag
)
SELECT
m.enc_key,
m.hospital_soid,
-- 【TFS 266660】主诊断整行选取，替代原三列独立 MAX(
CASE ...)：
--   ① 一条就诊存在多条主诊断时 MAX 只留一条，I61 会被 S37/A71 覆盖丢弃
--      （实测 encounter 516721846025463809：I61.902 丢失，sich_flag 恒 98176）；
--   ② main_dx / main_dx_code / main_dx_name 三次独立 MAX 可能取自不同诊断行
--      （实测 main_dx=S37.810、code=523787 属 S37.810、name=黄疸 属 R17.x00）；
--   ③ 下游 main_dx_clean 驱动的 SICH/TBI/ACI 标志与指标 1~5 分母全部依赖该单值。
--   改为 ROW_NUMBER() 整行选取，保证 no/code/name 同源；排序优先级：
--   脑损伤家族（I60-I63、S00-S09）优先，其次按诊断编码升序，保证结果确定。
md.main_dx,
md.main_dx_code,
md.main_dx_name,
-- 【TFS 266660 兜底 · 2026-11-21 接线】仅主诊断行（diagnosis_pri_sec_code = '98451'）的编码集合，
--   统一去点 / 去空格 / 转大写，并首尾补逗号 ⇒ 下游可直接用 LIKE '%,
    I61%' 做「集合包含」判定。
--   与 all_dx 的区别：all_dx 含全部诊断（含次要诊断），本列只含主诊断行。
--   ※ 用法（重要）：本列不是「单值兜底」—— 主诊断整行选取为空 ⟺ 本集合也为空，
--     取不到任何兜底值；正确用法是「一就诊多条主诊断时，任一命中即算命中」，
--     由 05_sich.s2_site 与 99_final 的 SICH / TBI / ACI / CI 判定引用。
CAST(
',
    ' || COALESCE(STRING_AGG(
DISTINCT 
CASE 
WHEN d.diagnosis_pri_sec_code::text = '98451'
THEN REPLACE(UPPER(REPLACE(TRIM(COALESCE(d.diagnosis_no,
     '')),
     ' ',
     '')),
     '.',
     '') 
END,
     ',
    '
),
     '') || ',
    '
AS VARCHAR(4000)) AS main_dx_all,
CAST(STRING_AGG(
DISTINCT UPPER(REPLACE(TRIM(COALESCE(d.diagnosis_no,
     '')),
     ' ',
     '')),
     ',
    '
) AS VARCHAR(4000)) AS all_dx,
MAX(
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     ''),
     3)
BETWEEN 'S00' 
AND 'S09' 
THEN 1 
ELSE 0 
END) AS dx_trauma_flag,
MAX(
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     ''),
     3)
BETWEEN 'I10' 
AND 'I15' 
THEN 1 
ELSE 0 
END) AS dx_htn_flag,
MAX(
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     ''),
     3)
IN ('D65',
     'D66',
     'D67',
     'D68',
     'D69',
     'D61',
     'D70',
     'D71',
     'D76')
OR LEFT(REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     ''),
     3)
BETWEEN 'C81' 
AND 'C96' 
THEN 1 
ELSE 0 
END) AS dx_coag_flag,
MAX(
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     ''),
     3) = 'I60'
OR REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'I671%'
OR REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'Q282%'
OR REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'Q283%'
OR REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'I770%'
OR REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'I672%'
THEN 1 
ELSE 0 
END) AS dx_vasc_flag,
MAX(
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     ''),
     3)
IN ('D32',
     'D33',
     'D43',
     'C71')
OR REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'C793%'
THEN 1 
ELSE 0 
END) AS dx_tumor_flag
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
AND COALESCE(ie.lake_del_flag,
     0) = 0
LEFT JOIN ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = m.encounter_id
AND d.hospital_soid = m.hospital_soid
-- 【TFS 266660】一就诊一条主诊断的整行选取（rn=1），单独一段子查询，
--   不改动原 
GROUP BY 上的 all_dx / 五个诊断类别标志，避免互相干扰。
LEFT JOIN (
SELECT enc_key,
     hospital_soid,
     main_dx,
     main_dx_code,
     main_dx_name
FROM (
SELECT
mdx.enc_key,
mdx.hospital_soid,
TRIM(dx.diagnosis_no) AS main_dx,
CAST(dx.diagnosis_code AS VARCHAR(64)) AS main_dx_code,
TRIM(dx.diagnosis_desc) AS main_dx_name,
ROW_NUMBER() OVER (
PARTITION BY mdx.enc_key,
     mdx.hospital_soid
ORDER BY
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(dx.diagnosis_no,
     ''))),
     '.',
     ''),
     3) IN ('I60',
     'I61',
     'I62',
     'I63')
OR LEFT(REPLACE(UPPER(TRIM(COALESCE(dx.diagnosis_no,
     ''))),
     '.',
     ''),
     3) BETWEEN 'S00' 
AND 'S09'
THEN 0 
ELSE 1 
END,
TRIM(dx.diagnosis_no),
dx.diagnosis_code
) AS rn
FROM tmp.tmp_bdi_qctag_inp_enc_main mdx
INNER JOIN ods_win60.inpatient_encounter iex
ON mdx.encounter_id = iex.encounter_id
AND mdx.hospital_soid = iex.hospital_soid
AND COALESCE(iex.lake_del_flag,
     0) = 0
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = mdx.encounter_id
AND dx.hospital_soid = mdx.hospital_soid
WHERE mdx.src = '住院'
AND COALESCE(dx.is_del,
     0) = 0
AND dx.diagnosis_pri_sec_code::text = '98451'
) t
WHERE t.rn = 1
) md
ON md.enc_key = m.enc_key
AND md.hospital_soid = m.hospital_soid
WHERE m.src = '住院'
AND COALESCE(d.is_del,
     0) = 0
GROUP BY m.enc_key,
     m.hospital_soid,
     md.main_dx,
     md.main_dx_code,
     md.main_dx_name
UNION ALL
SELECT
m.enc_key,
m.hospital_soid,
-- 【TFS 266660】门诊分支同构：ROW_NUMBER() 整行选取，主诊断码 432176。
mdp.main_dx,
mdp.main_dx_code,
mdp.main_dx_name,
-- 【TFS 266660 兜底 · 2026-11-21 接线】仅主诊断行（432176）的编码集合，
--   口径与住院分支完全一致：去点 / 去空格 / 转大写 + 首尾补逗号，供集合包含判定使用。
CAST(
',
    ' || COALESCE(STRING_AGG(
DISTINCT 
CASE 
WHEN dp.diagnosis_pri_sec_code::text = '432176'
THEN REPLACE(UPPER(REPLACE(TRIM(COALESCE(dp.diagnosis_no,
     '')),
     ' ',
     '')),
     '.',
     '') 
END,
     ',
    '
),
     '') || ',
    '
AS VARCHAR(4000)) AS main_dx_all,
CAST(STRING_AGG(
DISTINCT UPPER(REPLACE(TRIM(COALESCE(dp.diagnosis_no,
     '')),
     ' ',
     '')),
     ',
    '
) AS VARCHAR(4000)) AS all_dx,
MAX(
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     ''),
     3)
BETWEEN 'S00' 
AND 'S09' 
THEN 1 
ELSE 0 
END) AS dx_trauma_flag,
MAX(
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     ''),
     3)
BETWEEN 'I10' 
AND 'I15' 
THEN 1 
ELSE 0 
END) AS dx_htn_flag,
MAX(
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     ''),
     3)
IN ('D65',
     'D66',
     'D67',
     'D68',
     'D69',
     'D61',
     'D70',
     'D71',
     'D76')
OR LEFT(REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     ''),
     3)
BETWEEN 'C81' 
AND 'C96' 
THEN 1 
ELSE 0 
END) AS dx_coag_flag,
MAX(
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     ''),
     3) = 'I60'
OR REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'I671%'
OR REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'Q282%'
OR REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'Q283%'
OR REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'I770%'
OR REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'I672%'
THEN 1 
ELSE 0 
END) AS dx_vasc_flag,
MAX(
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     ''),
     3)
IN ('D32',
     'D33',
     'D43',
     'C71')
OR REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     '') LIKE 'C793%'
THEN 1 
ELSE 0 
END) AS dx_tumor_flag
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.outpatient_encounter oe
ON m.encounter_id = oe.encounter_id
AND m.hospital_soid = oe.hospital_soid
AND COALESCE(oe.lake_del_flag,
     0) = 0
INNER JOIN ods_win60.diagnosis_encounter de
ON de.encounter_id = m.encounter_id
AND de.hospital_soid = m.hospital_soid
INNER JOIN ods_win60.diagnosis_principal dp
ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id
AND dp.hospital_soid = de.hospital_soid
-- 【TFS 266660】门诊一就诊一条主诊断的整行选取（rn=1），同构于住院分支。
LEFT JOIN (
SELECT enc_key,
     hospital_soid,
     main_dx,
     main_dx_code,
     main_dx_name
FROM (
SELECT
mdx.enc_key,
mdx.hospital_soid,
TRIM(dpx.diagnosis_no) AS main_dx,
CAST(dpx.diagnosis_code AS VARCHAR(64)) AS main_dx_code,
TRIM(dpx.diagnosis_desc) AS main_dx_name,
ROW_NUMBER() OVER (
PARTITION BY mdx.enc_key,
     mdx.hospital_soid
ORDER BY
CASE 
WHEN LEFT(REPLACE(UPPER(TRIM(COALESCE(dpx.diagnosis_no,
     ''))),
     '.',
     ''),
     3) IN ('I60',
     'I61',
     'I62',
     'I63')
OR LEFT(REPLACE(UPPER(TRIM(COALESCE(dpx.diagnosis_no,
     ''))),
     '.',
     ''),
     3) BETWEEN 'S00' 
AND 'S09'
THEN 0 
ELSE 1 
END,
TRIM(dpx.diagnosis_no),
dpx.diagnosis_code
) AS rn
FROM tmp.tmp_bdi_qctag_inp_enc_main mdx
INNER JOIN ods_win60.outpatient_encounter oex
ON mdx.encounter_id = oex.encounter_id
AND mdx.hospital_soid = oex.hospital_soid
AND COALESCE(oex.lake_del_flag,
     0) = 0
INNER JOIN ods_win60.diagnosis_encounter dex
ON dex.encounter_id = mdx.encounter_id
AND dex.hospital_soid = mdx.hospital_soid
INNER JOIN ods_win60.diagnosis_principal dpx
ON dpx.diagnosis_encounter_id = dex.diagnosis_encounter_id
AND dpx.hospital_soid = dex.hospital_soid
WHERE mdx.src = '门诊'
AND COALESCE(dex.is_del,
     0) = 0
AND COALESCE(dpx.is_del,
     0) = 0
AND dpx.diagnosis_pri_sec_code::text = '432176'
) t
WHERE t.rn = 1
) mdp
ON mdp.enc_key = m.enc_key
AND mdp.hospital_soid = m.hospital_soid
WHERE m.src = '门诊'
AND COALESCE(de.is_del,
     0) = 0
AND COALESCE(dp.is_del,
     0) = 0
GROUP BY m.enc_key,
     m.hospital_soid,
     mdp.main_dx,
     mdp.main_dx_code,
     mdp.main_dx_name
;
-- ----------------------------------------------------------------------------
-- 03 就诊 × 诊断类别（01 + 02 合并，回填 main_dx_clean）
--    后续所有业务段统一以本表为驱动集
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_03_enc_dx;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_03_enc_dx
(
enc_key VARCHAR(64),
src VARCHAR(8),
encounter_id NUMERIC(19,
     0),
encounter_id_text VARCHAR(64),
person_id NUMERIC(19,
     0),
person_id_text VARCHAR(64),
hospital_soid NUMERIC(19,
     0),
hospital_soid_text VARCHAR(64),
hosp_scope_soid VARCHAR(64),
sys_soid VARCHAR(64),
pid VARCHAR(64),
patient_name VARCHAR(128),
idcard_no VARCHAR(64),
mr_no VARCHAR(64),
birth_date DATE,
admitted_at TIMESTAMP,
discharged_at TIMESTAMP,
occur_at TIMESTAMP,
lake_modified_at TIMESTAMP,
main_dx_clean VARCHAR(64),
main_dx_code VARCHAR(64),
main_dx_name VARCHAR(256),
main_dx_all VARCHAR(4000),
all_dx VARCHAR(4000),
dx_trauma_flag SMALLINT,
dx_htn_flag SMALLINT,
dx_coag_flag SMALLINT,
dx_vasc_flag SMALLINT,
dx_tumor_flag SMALLINT,
encounter_type_code VARCHAR(64),
encounter_type_no VARCHAR(64),
encounter_type_name VARCHAR(128),
dept_id VARCHAR(64),
dept_no VARCHAR(64),
dept_name VARCHAR(128),
discharge_outcome_code VARCHAR(64),
discharge_outcome_no VARCHAR(64),
discharge_outcome_name VARCHAR(128)
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_03_enc_dx
(
enc_key,
src,
encounter_id,
encounter_id_text,
person_id,
person_id_text,
hospital_soid,
hospital_soid_text,
hosp_scope_soid,
sys_soid,
pid,
patient_name,
idcard_no,
mr_no,
birth_date,
admitted_at,
discharged_at,
occur_at,
lake_modified_at,
main_dx_clean,
main_dx_code,
main_dx_name,
main_dx_all,
all_dx,
dx_trauma_flag,
dx_htn_flag,
dx_coag_flag,
dx_vasc_flag,
dx_tumor_flag,
encounter_type_code,
encounter_type_no,
encounter_type_name,
dept_id,
dept_no,
dept_name,
discharge_outcome_code,
discharge_outcome_no,
discharge_outcome_name
)
SELECT
e.enc_key,
e.src,
e.encounter_id,
e.encounter_id_text,
e.person_id,
e.person_id_text,
e.hospital_soid,
e.hospital_soid_text,
e.hosp_scope_soid,
e.sys_soid,
e.pid,
e.patient_name,
e.idcard_no,
e.mr_no,
e.birth_date,
e.admitted_at,
e.discharged_at,
e.occur_at,
e.lake_modified_at,
CAST(REPLACE(UPPER(TRIM(COALESCE(x.main_dx,
     ''))),
     '.',
     '') AS VARCHAR(64)) AS main_dx_clean,
x.main_dx_code,
x.main_dx_name,
x.main_dx_all,
x.all_dx,
COALESCE(x.dx_trauma_flag,
     0) AS dx_trauma_flag,
COALESCE(x.dx_htn_flag,
     0) AS dx_htn_flag,
COALESCE(x.dx_coag_flag,
     0) AS dx_coag_flag,
COALESCE(x.dx_vasc_flag,
     0) AS dx_vasc_flag,
COALESCE(x.dx_tumor_flag,
     0) AS dx_tumor_flag,
e.encounter_type_code,
e.encounter_type_no,
e.encounter_type_name,
e.dept_id,
e.dept_no,
e.dept_name,
e.discharge_outcome_code,
e.discharge_outcome_no,
e.discharge_outcome_name
FROM tmp.tmp_bdi_qctag_inp_enc_01_enc e
INNER JOIN tmp.tmp_bdi_qctag_inp_enc_main m
ON m.enc_key = e.enc_key
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_02_dx x
ON x.enc_key = e.enc_key
;
CREATE INDEX idx_bdi_qctag_inp_enc_03_enc_dx_01 ON tmp.tmp_bdi_qctag_inp_enc_03_enc_dx (enc_key);
-- ----------------------------------------------------------------------------
-- 04 文书级抽取（一份文书一行）
--    txt_a = COALESCE(record_json_text,
     cd_content)         —— xlsx 指标1/2/3 取法
--    txt_b = COALESCE(NULLIF(cd_content,
    ''),
     record_json_text) —— xlsx 指标6/7 取法
--    txt_s = txt_a 经「否定片段剥离」后的文本（SICH 五条判定用）
--    GCS 分值：txt_a 与 txt_b 各抽一次，取值限定 3-15
--    mRS 分值：0-6；GOS：0-5
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_04_emr_doc;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_04_emr_doc
(
enc_key VARCHAR(64),
hospital_soid VARCHAR(64),
doc_at TIMESTAMP,
txt_a TEXT,
txt_b TEXT,
txt_s TEXT,
gcs_a SMALLINT,
gcs_b SMALLINT,
adm_ctx_a SMALLINT,
adm_ctx_b SMALLINT,
has_gcs_a SMALLINT,
has_gcs_b SMALLINT,
mrs_v SMALLINT,
has_mrs SMALLINT,
has_gos SMALLINT,
hit_htn SMALLINT,
hit_site SMALLINT,
hit_coag_bad SMALLINT,
hit_coag_ok SMALLINT,
hit_angio_bad SMALLINT,
hit_angio_neg SMALLINT,
hit_tumor_bad SMALLINT,
hit_tumor_neg SMALLINT
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_04_emr_doc
(
enc_key,
hospital_soid,
doc_at,
txt_a,
txt_b,
txt_s,
gcs_a,
gcs_b,
adm_ctx_a,
adm_ctx_b,
has_gcs_a,
has_gcs_b,
mrs_v,
has_mrs,
has_gos,
hit_htn,
hit_site,
hit_coag_bad,
hit_coag_ok,
hit_angio_bad,
hit_angio_neg,
hit_tumor_bad,
hit_tumor_neg
)
SELECT
m.enc_key,
ec.hospital_soid,
ec.created_at AS doc_at,
COALESCE(ec.record_json_text,
     ec.cd_content) AS txt_a,
COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text) AS txt_b,
REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
'g'
) AS txt_s,
CAST(
CASE 
WHEN COALESCE(
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})\s*分'),
     '')::int,
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})'),
     '')::int
) BETWEEN 3 
AND 15
THEN COALESCE(
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})\s*分'),
     '')::int,
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})'),
     '')::int
) 
END AS SMALLINT) AS gcs_a,
CAST(
CASE 
WHEN COALESCE(
NULLIF(SUBSTRING(COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})\s*分'),
     '')::int,
NULLIF(SUBSTRING(COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})'),
     '')::int
) BETWEEN 3 
AND 15
THEN COALESCE(
NULLIF(SUBSTRING(COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})\s*分'),
     '')::int,
NULLIF(SUBSTRING(COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})'),
     '')::int
) 
END AS SMALLINT) AS gcs_b,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~ '(入院记录|入院时|入科时|首次评估|首评|入院评估|急诊入院|急诊就诊)'
THEN 1 
ELSE 0 
END AS adm_ctx_a,
CASE 
WHEN COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
~ '(入院时|入科时|入院评估|首次评估|首评)'
THEN 1 
ELSE 0 
END AS adm_ctx_b,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~* '(gcs|格拉斯哥)[^。；\x3b\r\n]{0,
    30}[0-9]'
THEN 1 
ELSE 0 
END AS has_gcs_a,
CASE 
WHEN COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
~* '(gcs|格拉斯哥)[^。；\x3b\r\n]{0,
    30}[0-9]'
THEN 1 
ELSE 0 
END AS has_gcs_b,
CAST(
CASE 
WHEN COALESCE(
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:mrs|改良rankin|改良Rankin)[^0-9]{0,
    20}?([0-6])'),
     '')::int
) BETWEEN 0 
AND 6
THEN COALESCE(
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:mrs|改良rankin|改良Rankin)[^0-9]{0,
    20}?([0-6])'),
     '')::int
) 
END AS SMALLINT) AS mrs_v,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~* '(mrs|改良rankin|改良Rankin)' 
THEN 1 
ELSE 0 
END AS has_mrs,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~* '(GOS|格拉斯哥预后|格拉斯哥结果)'
AND COALESCE(ec.record_json_text,
     ec.cd_content)
~ '(GOS|格拉斯哥预后|格拉斯哥结果)[^。；\x3b\r\n]{0,
    20}([1-5]\s*分|[:：=]\s*[1-5])'
THEN 1 
ELSE 0 
END AS has_gos,
CASE 
WHEN REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
     'g')
~ '(高血压病史|高血压[0-9一二三四五六七八九十]{1,
    3}(级|年)|既往.{0,
    8}高血压)'
THEN 1 
ELSE 0 
END AS hit_htn,
CASE 
WHEN REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
     'g')
~ '(基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶).{0,
    8}(出血|血肿)'
THEN 1 
ELSE 0 
END AS hit_site,
CASE 
WHEN REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
     'g')
~ '(凝血功能障碍|血友病|血小板减少|紫癜|DIC|弥漫性血管内凝血|再生障碍性贫血|白血病|淋巴瘤|骨髓瘤)'
THEN 1 
ELSE 0 
END AS hit_coag_bad,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~ '(凝血功能|凝血四项|血常规|血小板).{0,
    24}(正常|大致正常|基本正常|未见异常|未见明显异常|无明显异常)'
THEN 1 
ELSE 0 
END AS hit_coag_ok,
CASE 
WHEN REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
     'g')
~ '(动脉瘤|动静脉畸形|血管畸形|海绵状血管瘤|烟雾病).{0,
    10}(破裂|出血|所致|引起|继发)'
THEN 1 
ELSE 0 
END AS hit_angio_bad,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~ '((未见|未见解剖|未发现|未提示|未见明确|排除).{0,
    14}(动脉瘤|动静脉畸形|血管畸形|血管病变|血管异常))|((动脉瘤|动静脉畸形|血管畸形).{0,
    10}(未见|未显示|未显影|未提示))'
THEN 1 
ELSE 0 
END AS hit_angio_neg,
CASE 
WHEN REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
     'g')
~ '(脑肿瘤|脑恶性肿瘤|脑转移|胶质瘤|脑膜瘤|垂体瘤|颅内占位)'
THEN 1 
ELSE 0 
END AS hit_tumor_bad,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~ '((未见|未发现|未提示|排除).{0,
    14}(肿瘤|占位|强化灶|转移))|((增强|强化).{0,
    10}(MRI|MR|磁共振|核磁).{0,
    80}(未见|未发现|排除|无明显))'
THEN 1 
ELSE 0 
END AS hit_tumor_neg
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN public.inp_emr_content ec
ON m.encounter_id_text = ec.encounter_id
AND m.hospital_soid_text = ec.hospital_soid
WHERE m.src = '住院'
AND COALESCE(ec.is_del,
     0) = 0
UNION ALL
SELECT
m.enc_key,
ec.hospital_soid,
ec.created_at AS doc_at,
COALESCE(ec.record_json_text,
     ec.cd_content) AS txt_a,
COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text) AS txt_b,
REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
'g'
) AS txt_s,
CAST(
CASE 
WHEN COALESCE(
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})\s*分'),
     '')::int,
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})'),
     '')::int
) BETWEEN 3 
AND 15
THEN COALESCE(
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})\s*分'),
     '')::int,
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})'),
     '')::int
) 
END AS SMALLINT) AS gcs_a,
CAST(
CASE 
WHEN COALESCE(
NULLIF(SUBSTRING(COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})\s*分'),
     '')::int,
NULLIF(SUBSTRING(COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})'),
     '')::int
) BETWEEN 3 
AND 15
THEN COALESCE(
NULLIF(SUBSTRING(COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})\s*分'),
     '')::int,
NULLIF(SUBSTRING(COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
FROM '(?i)(?:gcs|格拉斯哥)[^0-9]{0,
    20}?([0-9]{1,
    2})'),
     '')::int
) 
END AS SMALLINT) AS gcs_b,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~ '(入院记录|入院时|入科时|首次评估|首评|入院评估|急诊入院|急诊就诊)'
THEN 1 
ELSE 0 
END AS adm_ctx_a,
CASE 
WHEN COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
~ '(入院时|入科时|入院评估|首次评估|首评)'
THEN 1 
ELSE 0 
END AS adm_ctx_b,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~* '(gcs|格拉斯哥)[^。；\x3b\r\n]{0,
    30}[0-9]'
THEN 1 
ELSE 0 
END AS has_gcs_a,
CASE 
WHEN COALESCE(NULLIF(ec.cd_content,
     ''),
     ec.record_json_text)
~* '(gcs|格拉斯哥)[^。；\x3b\r\n]{0,
    30}[0-9]'
THEN 1 
ELSE 0 
END AS has_gcs_b,
CAST(
CASE 
WHEN COALESCE(
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:mrs|改良rankin|改良Rankin)[^0-9]{0,
    20}?([0-6])'),
     '')::int
) BETWEEN 0 
AND 6
THEN COALESCE(
NULLIF(SUBSTRING(COALESCE(ec.record_json_text,
     ec.cd_content)
FROM '(?i)(?:mrs|改良rankin|改良Rankin)[^0-9]{0,
    20}?([0-6])'),
     '')::int
) 
END AS SMALLINT) AS mrs_v,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~* '(mrs|改良rankin|改良Rankin)' 
THEN 1 
ELSE 0 
END AS has_mrs,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~* '(GOS|格拉斯哥预后|格拉斯哥结果)'
AND COALESCE(ec.record_json_text,
     ec.cd_content)
~ '(GOS|格拉斯哥预后|格拉斯哥结果)[^。；\x3b\r\n]{0,
    20}([1-5]\s*分|[:：=]\s*[1-5])'
THEN 1 
ELSE 0 
END AS has_gos,
CASE 
WHEN REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
     'g')
~ '(高血压病史|高血压[0-9一二三四五六七八九十]{1,
    3}(级|年)|既往.{0,
    8}高血压)'
THEN 1 
ELSE 0 
END AS hit_htn,
CASE 
WHEN REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
     'g')
~ '(基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶).{0,
    8}(出血|血肿)'
THEN 1 
ELSE 0 
END AS hit_site,
CASE 
WHEN REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
     'g')
~ '(凝血功能障碍|血友病|血小板减少|紫癜|DIC|弥漫性血管内凝血|再生障碍性贫血|白血病|淋巴瘤|骨髓瘤)'
THEN 1 
ELSE 0 
END AS hit_coag_bad,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~ '(凝血功能|凝血四项|血常规|血小板).{0,
    24}(正常|大致正常|基本正常|未见异常|未见明显异常|无明显异常)'
THEN 1 
ELSE 0 
END AS hit_coag_ok,
CASE 
WHEN REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
     'g')
~ '(动脉瘤|动静脉畸形|血管畸形|海绵状血管瘤|烟雾病).{0,
    10}(破裂|出血|所致|引起|继发)'
THEN 1 
ELSE 0 
END AS hit_angio_bad,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~ '((未见|未见解剖|未发现|未提示|未见明确|排除).{0,
    14}(动脉瘤|动静脉畸形|血管畸形|血管病变|血管异常))|((动脉瘤|动静脉畸形|血管畸形).{0,
    10}(未见|未显示|未显影|未提示))'
THEN 1 
ELSE 0 
END AS hit_angio_neg,
CASE 
WHEN REGEXP_REPLACE(
COALESCE(ec.record_json_text,
     ec.cd_content),
'(?:未见|未发现|未提示|未显示|未显影|未及|否认|排除|不支持|不考虑)[^，,
    。；\x3b：:、\r\n]{0,
    8}?(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)|无[^，,
    。；\x3b：:、\r\n]{0,
    2}(?:基底节|丘脑|脑室|小脑|脑干|脑叶|额叶|颞叶|顶叶|枕叶|凝血|血友病|血小板|动脉瘤|动静脉畸形|血管畸形|烟雾病|肿瘤|占位|高血压)',
'',
     'g')
~ '(脑肿瘤|脑恶性肿瘤|脑转移|胶质瘤|脑膜瘤|垂体瘤|颅内占位)'
THEN 1 
ELSE 0 
END AS hit_tumor_bad,
CASE 
WHEN COALESCE(ec.record_json_text,
     ec.cd_content)
~ '((未见|未发现|未提示|排除).{0,
    14}(肿瘤|占位|强化灶|转移))|((增强|强化).{0,
    10}(MRI|MR|磁共振|核磁).{0,
    80}(未见|未发现|排除|无明显))'
THEN 1 
ELSE 0 
END AS hit_tumor_neg
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN public.outp_emr_content ec
ON m.encounter_id_text = ec.encounter_id
AND m.hospital_soid_text = ec.hospital_soid
WHERE m.src = '门诊'
AND COALESCE(ec.is_del,
     0) = 0
;
CREATE INDEX idx_bdi_qctag_inp_enc_04_emr_doc_01 ON tmp.tmp_bdi_qctag_inp_enc_04_emr_doc (enc_key);
-- ----------------------------------------------------------------------------
-- 05a 文书标志按就诊聚合
--    SICH 五条判定的文本侧证据 + GCS/mRS/GOS + TBI 入院/出院双时点
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_05a_emr_agg;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_05a_emr_agg
(
enc_key VARCHAR(64),
hospital_soid VARCHAR(64),
hit_htn SMALLINT,
hit_site SMALLINT,
hit_coag_bad SMALLINT,
hit_coag_ok SMALLINT,
hit_angio_bad SMALLINT,
hit_angio_neg SMALLINT,
hit_tumor_bad SMALLINT,
hit_tumor_neg SMALLINT,
gcs_a_adm SMALLINT,
gcs_a_min SMALLINT,
gcs_a_max SMALLINT,
gcs_a_cnt SMALLINT,
gcs_b_adm SMALLINT,
gcs_b_min SMALLINT,
gcs_b_max SMALLINT,
gcs_b_cnt SMALLINT,
gcs_assess_sich SMALLINT,
mrs_assess SMALLINT,
gos_hit SMALLINT,
tbi_adm_hit SMALLINT,
tbi_dis_hit SMALLINT,
tbi_any_hit SMALLINT,
first_doc_at TIMESTAMP
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_05a_emr_agg
(
enc_key,
hospital_soid,
hit_htn,
hit_site,
hit_coag_bad,
hit_coag_ok,
hit_angio_bad,
hit_angio_neg,
hit_tumor_bad,
hit_tumor_neg,
gcs_a_adm,
gcs_a_min,
gcs_a_max,
gcs_a_cnt,
gcs_b_adm,
gcs_b_min,
gcs_b_max,
gcs_b_cnt,
gcs_assess_sich,
mrs_assess,
gos_hit,
tbi_adm_hit,
tbi_dis_hit,
tbi_any_hit,
first_doc_at
)
SELECT
d.enc_key,
d.hospital_soid,
MAX(d.hit_htn) AS hit_htn,
MAX(d.hit_site) AS hit_site,
MAX(d.hit_coag_bad) AS hit_coag_bad,
MAX(d.hit_coag_ok) AS hit_coag_ok,
MAX(d.hit_angio_bad) AS hit_angio_bad,
MAX(d.hit_angio_neg) AS hit_angio_neg,
MAX(d.hit_tumor_bad) AS hit_tumor_bad,
MAX(d.hit_tumor_neg) AS hit_tumor_neg,
MIN(
CASE 
WHEN d.adm_ctx_a = 1 
THEN d.gcs_a 
END) AS gcs_a_adm,
MIN(d.gcs_a) AS gcs_a_min,
MAX(d.gcs_a) AS gcs_a_max,
COUNT(d.gcs_a) AS gcs_a_cnt,
MIN(
CASE 
WHEN d.adm_ctx_b = 1 
THEN d.gcs_b 
END) AS gcs_b_adm,
MIN(d.gcs_b) AS gcs_b_min,
MAX(d.gcs_b) AS gcs_b_max,
COUNT(d.gcs_b) AS gcs_b_cnt,
MAX(
CASE 
WHEN (
d.txt_a ILIKE '%GCS评分%'
OR d.txt_a ILIKE '%GCS 评分%'
OR d.txt_a ~* 'gcs[^。；\x3b\r\n]{0,
    12}(评分|评分表|分值|评级|计分|昏迷)'
OR d.txt_a ~* '格拉斯哥[^。；\x3b\r\n]{0,
    12}(昏迷|评分)'
OR d.txt_a ~* 'gcs[^。；\x3b\r\n]{0,
    10}[:：][^。；\x3b\r\n]{0,
    14}[0-9０-９]'
)
AND NOT (
d.txt_a ~* '(gcs|格拉斯哥)[^。；\x3b\r\n]{0,
    20}(无法评估|未评估|未查|未评)'
OR d.txt_a ~* '格拉斯哥[^。；\x3b\r\n]{0,
    8}(预后|结局)'
OR d.txt_a ~* '(gcs|格拉斯哥)[^。；\x3b\r\n]{0,
    60}(评分标准|评分方法|量表说明|分级标准|评分说明)'
)
AND d.txt_a ~* '(gcs|格拉斯哥)[^。；\x3b\r\n]{0,
    30}[0-9]'
THEN 1 
ELSE 0 
END) AS gcs_assess_sich,
MAX(
CASE 
WHEN d.has_mrs = 1
AND d.mrs_v IS NOT NULL
AND NOT (d.txt_a ~* '(mrs|改良rankin)[^。；\x3b\r\n]{0,
    20}(无法评估|未评估|未查|未评|未做)')
THEN 1 
ELSE 0 
END) AS mrs_assess,
MAX(d.has_gos) AS gos_hit,
MAX(
CASE 
WHEN d.txt_b ~* '(gcs|格拉斯哥)' 
AND d.has_gcs_b = 1
AND d.txt_b ~ '(主诉|现病史|入院诊断|入院记录|首次病程|入院评估)'
AND d.txt_b !~ '(出院诊断|出院医嘱|出院带药)'
THEN 1 
ELSE 0 
END) AS tbi_adm_hit,
MAX(
CASE 
WHEN d.txt_b ~* '(gcs|格拉斯哥)' 
AND d.has_gcs_b = 1
AND d.txt_b ~ '(出院诊断|出院医嘱|出院带药|出院情况|出院小结)'
THEN 1 
ELSE 0 
END) AS tbi_dis_hit,
MAX(
CASE 
WHEN d.txt_b ~* '(gcs|格拉斯哥)' 
AND d.has_gcs_b = 1
THEN 1 
ELSE 0 
END) AS tbi_any_hit,
MIN(d.doc_at) AS first_doc_at
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN tmp.tmp_bdi_qctag_inp_enc_04_emr_doc d
ON d.enc_key = m.enc_key
GROUP BY d.enc_key,
     d.hospital_soid
;
CREATE INDEX idx_bdi_qctag_inp_enc_05a_emr_agg_01 ON tmp.tmp_bdi_qctag_inp_enc_05a_emr_agg (enc_key);
-- ----------------------------------------------------------------------------
-- 05a2 SICH 五条判定 · 三态打标（一就诊一行）
--    ① 高血压病史 ② 出血部位 必须有肯定证据（P）
--    ③ 凝血 ④ 血管 ⑤ 肿瘤 只要求不出现排除性证据（无 F）
--    三态来源：编码侧（03_enc_dx）+ 文本侧（05a_emr_agg）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_05_sich;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_05_sich
(
enc_key VARCHAR(64),
s1_htn VARCHAR(2),
s2_site VARCHAR(2),
s3_coag VARCHAR(2),
s4_vasc VARCHAR(2),
s5_tumor VARCHAR(2),
s0_trauma VARCHAR(2),
gcs_a_adm SMALLINT,
gcs_a_min SMALLINT,
gcs_a_max SMALLINT,
gcs_a_cnt SMALLINT,
gcs_b_adm SMALLINT,
gcs_b_min SMALLINT,
gcs_b_max SMALLINT,
gcs_b_cnt SMALLINT,
gcs_assess_sich SMALLINT,
mrs_assess SMALLINT,
gos_hit SMALLINT,
tbi_adm_hit SMALLINT,
tbi_dis_hit SMALLINT,
tbi_any_hit SMALLINT
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_05_sich
(
enc_key,
s1_htn,
s2_site,
s3_coag,
s4_vasc,
s5_tumor,
s0_trauma,
gcs_a_adm,
gcs_a_min,
gcs_a_max,
gcs_a_cnt,
gcs_b_adm,
gcs_b_min,
gcs_b_max,
gcs_b_cnt,
gcs_assess_sich,
mrs_assess,
gos_hit,
tbi_adm_hit,
tbi_dis_hit,
tbi_any_hit
)
SELECT
e.enc_key,
CASE 
WHEN COALESCE(e.dx_htn_flag,
     0) = 1 
THEN 'P'
WHEN COALESCE(a.hit_htn,
     0) = 1 
THEN 'P'
ELSE 'U' 
END AS s1_htn,
CASE 
WHEN LEFT(e.main_dx_clean,
     3) = 'I60' 
THEN 'U'
WHEN e.main_dx_clean LIKE 'I610%' 
OR e.main_dx_clean LIKE 'I611%'
OR e.main_dx_clean LIKE 'I613%' 
OR e.main_dx_clean LIKE 'I614%'
OR e.main_dx_clean LIKE 'I615%' 
OR e.main_dx_clean LIKE 'I616%'
-- 【兜底 2026-11-21】主诊断集合里任一条 I61.x 即算「脑出血部位」肯定证据；
--   单值 main_dx_clean 在 S06 + I61 并存时只会留下 S06，部位证据会漏判。
OR e.main_dx_all LIKE '%,
    I61%'
THEN 'P'
WHEN COALESCE(a.hit_site,
     0) = 1 
THEN 'P'
ELSE 'U' 
END AS s2_site,
CASE 
WHEN COALESCE(e.dx_coag_flag,
     0) = 1
OR COALESCE(a.hit_coag_bad,
     0) = 1 
THEN 'F'
WHEN COALESCE(a.hit_coag_ok,
     0) = 1 
THEN 'P'
ELSE 'U' 
END AS s3_coag,
CASE 
WHEN COALESCE(e.dx_vasc_flag,
     0) = 1
OR COALESCE(a.hit_angio_bad,
     0) = 1 
THEN 'F'
WHEN COALESCE(a.hit_angio_neg,
     0) = 1 
THEN 'P'
ELSE 'U' 
END AS s4_vasc,
CASE 
WHEN COALESCE(e.dx_tumor_flag,
     0) = 1
OR COALESCE(a.hit_tumor_bad,
     0) = 1 
THEN 'F'
WHEN COALESCE(a.hit_tumor_neg,
     0) = 1 
THEN 'P'
ELSE 'U' 
END AS s5_tumor,
CASE 
WHEN COALESCE(e.dx_trauma_flag,
     0) = 1 
THEN 'F' 
ELSE 'P' 
END AS s0_trauma,
a.gcs_a_adm,
a.gcs_a_min,
a.gcs_a_max,
a.gcs_a_cnt,
a.gcs_b_adm,
a.gcs_b_min,
a.gcs_b_max,
a.gcs_b_cnt,
COALESCE(a.gcs_assess_sich,
     0) AS gcs_assess_sich,
COALESCE(a.mrs_assess,
     0) AS mrs_assess,
COALESCE(a.gos_hit,
     0) AS gos_hit,
COALESCE(a.tbi_adm_hit,
     0) AS tbi_adm_hit,
COALESCE(a.tbi_dis_hit,
     0) AS tbi_dis_hit,
COALESCE(a.tbi_any_hit,
     0) AS tbi_any_hit
FROM tmp.tmp_bdi_qctag_inp_enc_03_enc_dx e
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_05a_emr_agg a
ON a.enc_key = e.enc_key;
CREATE INDEX idx_bdi_qctag_inp_enc_05_sich_01 ON tmp.tmp_bdi_qctag_inp_enc_05_sich (enc_key);
-- ----------------------------------------------------------------------------
-- 05 各类评估标志汇总（SICH 三态计数 + GCS / mRS / GOS / TBI 双时点）
--    gcs_src 说明取值来源：入院语境 / 住院最小值兜底 / 无记录
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_05_emr_flag;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_05_emr_flag
(
enc_key VARCHAR(64),
s1_htn VARCHAR(2),
s2_site VARCHAR(2),
s3_coag VARCHAR(2),
s4_vasc VARCHAR(2),
s5_tumor VARCHAR(2),
pass_cnt SMALLINT,
fail_cnt SMALLINT,
unknown_cnt SMALLINT,
gcs_a_adm SMALLINT,
gcs_a_min SMALLINT,
gcs_a_max SMALLINT,
gcs_a_cnt SMALLINT,
gcs_b_adm SMALLINT,
gcs_b_min SMALLINT,
gcs_b_max SMALLINT,
gcs_b_cnt SMALLINT,
gcs_src VARCHAR(16),
gcs_assess_sich SMALLINT,
mrs_assess SMALLINT,
gos_hit SMALLINT,
tbi_adm_hit SMALLINT,
tbi_dis_hit SMALLINT,
tbi_any_hit SMALLINT
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_05_emr_flag
(
enc_key,
s1_htn,
s2_site,
s3_coag,
s4_vasc,
s5_tumor,
pass_cnt,
fail_cnt,
unknown_cnt,
gcs_a_adm,
gcs_a_min,
gcs_a_max,
gcs_a_cnt,
gcs_b_adm,
gcs_b_min,
gcs_b_max,
gcs_b_cnt,
gcs_src,
gcs_assess_sich,
mrs_assess,
gos_hit,
tbi_adm_hit,
tbi_dis_hit,
tbi_any_hit
)
SELECT
t.enc_key,
t.s1_htn,
t.s2_site,
t.s3_coag,
t.s4_vasc,
t.s5_tumor,
CAST((
CASE 
WHEN t.s1_htn = 'P' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s2_site = 'P' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s3_coag = 'P' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s4_vasc = 'P' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s5_tumor = 'P' 
THEN 1 
ELSE 0 
END) AS SMALLINT) AS pass_cnt,
CAST((
CASE 
WHEN t.s0_trauma = 'F' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s1_htn = 'F' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s2_site = 'F' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s3_coag = 'F' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s4_vasc = 'F' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s5_tumor = 'F' 
THEN 1 
ELSE 0 
END) AS SMALLINT) AS fail_cnt,
CAST((
CASE 
WHEN t.s1_htn = 'U' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s2_site = 'U' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s3_coag = 'U' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s4_vasc = 'U' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN t.s5_tumor = 'U' 
THEN 1 
ELSE 0 
END) AS SMALLINT) AS unknown_cnt,
t.gcs_a_adm,
t.gcs_a_min,
t.gcs_a_max,
t.gcs_a_cnt,
t.gcs_b_adm,
t.gcs_b_min,
t.gcs_b_max,
t.gcs_b_cnt,
CAST(
CASE 
WHEN t.gcs_b_adm IS NOT NULL 
THEN '入院语境'
WHEN t.gcs_b_min IS NOT NULL 
THEN '住院最小値兜底'
ELSE '无GCS记录' 
END AS VARCHAR(16)) AS gcs_src,
t.gcs_assess_sich,
t.mrs_assess,
t.gos_hit,
t.tbi_adm_hit,
t.tbi_dis_hit,
t.tbi_any_hit
FROM tmp.tmp_bdi_qctag_inp_enc_05_sich t
;
CREATE INDEX idx_bdi_qctag_inp_enc_05_emr_flag_01 ON tmp.tmp_bdi_qctag_inp_enc_05_emr_flag (enc_key);
-- ----------------------------------------------------------------------------
-- 06 医嘱证据（就诊级）
--    静脉降压（指标4 分母条件之二）/ 有创颅内压监测（指标6 分子）/ 康复治疗（指标10 分子）
--    ※ 医嘱 ≠ 执行，率值会系统性偏高；现场若有 order_status/exec_time 请在此补执行状态过滤
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_06_order;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_06_order
(
enc_key VARCHAR(64),
hospital_soid VARCHAR(64),
anti_first_at TIMESTAMP,
anti_cnt INTEGER,
icp_first_at TIMESTAMP,
icp_cnt INTEGER,
rehab_first_at TIMESTAMP,
rehab_cnt INTEGER
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_06_order
(
enc_key,
hospital_soid,
anti_first_at,
anti_cnt,
icp_first_at,
icp_cnt,
rehab_first_at,
rehab_cnt
)
SELECT
m.enc_key,
m.hospital_soid_text AS hospital_soid,
MIN(
CASE 
WHEN CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(乌拉地尔|压宁定|尼卡地平|佩尔地平|拉贝洛尔|艾司洛尔|依那普利|硝普钠|硝酸甘油)'
AND CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(注射|静滴|静脉|输液|静推|静注|泵入|微量泵|中心静脉|静点)'
THEN oi.created_at 
END) AS anti_first_at,
COUNT(
CASE 
WHEN CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(乌拉地尔|压宁定|尼卡地平|佩尔地平|拉贝洛尔|艾司洛尔|依那普利|硝普钠|硝酸甘油)'
AND CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(注射|静滴|静脉|输液|静推|静注|泵入|微量泵|中心静脉|静点)'
THEN 1 
END) AS anti_cnt,
MIN(
CASE 
WHEN CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(颅内压|ICP|脑室内压|有创.{0,
    6}(压力|监测)|压力传感器|侧脑室.{0,
    6}(穿刺|置管|引流))'
AND NOT (CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(无创|经颅多普勒|TCD|红外|护理|宣教|知情同意)')
THEN oi.created_at 
END) AS icp_first_at,
COUNT(
CASE 
WHEN CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(颅内压|ICP|脑室内压|有创.{0,
    6}(压力|监测)|压力传感器|侧脑室.{0,
    6}(穿刺|置管|引流))'
AND NOT (CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(无创|经颅多普勒|TCD|红外|护理|宣教|知情同意)')
THEN 1 
END) AS icp_cnt,
MIN(
CASE 
WHEN CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(康复|物理治疗|运动疗法|作业疗法|作业治疗|言语治疗|言语训练|吞咽训练|吞咽治疗|偏瘫肢体综合训练|关节松动|脑电生物反馈|电刺激|空气压力波|减重步态|平衡训练|转移训练|日常生活能力训练|ADL训练)'
AND NOT (CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(会诊|知情同意|宣教|指导|建议|计划|评估|评定|康复科门诊|康复方案)')
AND NOT (CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(针灸|针刺|电针|推拿|艾灸|拔罐|穴位)')
THEN oi.created_at 
END) AS rehab_first_at,
COUNT(
CASE 
WHEN CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(康复|物理治疗|运动疗法|作业疗法|作业治疗|言语治疗|言语训练|吞咽训练|吞咽治疗|偏瘫肢体综合训练|关节松动|脑电生物反馈|电刺激|空气压力波|减重步态|平衡训练|转移训练|日常生活能力训练|ADL训练)'
AND NOT (CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(会诊|知情同意|宣教|指导|建议|计划|评估|评定|康复科门诊|康复方案)')
AND NOT (CONCAT_WS(' ',
     oi.cs_name,
     oi.order_item_content)
~* '(针灸|针刺|电针|推拿|艾灸|拔罐|穴位)')
THEN 1 
END) AS rehab_cnt
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.encounter_id = oi.encounter_id
AND m.hospital_soid = oi.hospital_soid
WHERE m.src = '住院'
AND COALESCE(oi.is_del,
     0) = 0
AND oi.created_at IS NOT NULL
GROUP BY m.enc_key,
     m.hospital_soid_text
;
CREATE INDEX idx_bdi_qctag_inp_enc_06_order_01 ON tmp.tmp_bdi_qctag_inp_enc_06_order (enc_key);
-- ----------------------------------------------------------------------------
-- 07 结算证据（就诊级）
--    CTA（指标1 分子）/ 脑血管影像 CTA+MRA（指标9 分子）
--    剔除退费行与数量金额非正的行；排除 CCTA/冠脉/肺动脉/胸部/腹部/主动脉/造影剂/注射，
--    以及 颈椎/颈动脉/颈部（头颈部除外）/下肢/上肢/四肢/肾动脉/肠系膜/门静脉（S2-10）
--    【TFS 267341】住院与门诊分表取数：
--      住院 → ods_win60.inpatient_bill_detail（自带 encounter_id，直接对齐就诊池）
--      门诊 → ods_win60.settlement_detail
--      原写法两侧共用 settlement_detail，而该表全部属门诊，住院支恒空
--      → cta_first_at 恒 NULL、cta_done_flag 恒 98176、指标1 住院分子恒 0。
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_07_settle;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_07_settle
(
enc_key VARCHAR(64),
hospital_soid VARCHAR(64),
cta_first_at TIMESTAMP,
cta_cnt INTEGER,
cvimg_first_at TIMESTAMP,
cvimg_cnt INTEGER
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_07_settle
(
enc_key,
hospital_soid,
cta_first_at,
cta_cnt,
cvimg_first_at,
cvimg_cnt
)
-- 【TFS 267341】住院支 —— 住院费用明细
--   ① 表域：settlement_detail 全属门诊，住院取 inpatient_bill_detail（费用明细表）；
--      inpatient_settlement_detail 是「结算明细」，只有已结算的费用才有行，
--      拿它判 CTA 会漏掉在院未结算/结算未落库的费用，故不用它。
--   ② 关联：inpatient_bill_detail 自带 encounter_id 与 hospital_soid，
--      直接与就诊池对齐，不再经 inpatient_settlement 中转（少一次 
JOIN）；
--   ③ 时间列：发生时间取 COALESCE(billed_at,
     created_at)；
--   ④ 退费/删除：refund_inp_bill_detail_id / is_del / lake_del_flag，与门诊侧语义对齐；
--   ⑤ 住院表无 commodity_type_des，原「药|材料」剔除改为并入负向词，口径等价性需现场抽查。
--   列名已核对（GA2604 元数据，135 列）：
--      encounter_id / hospital_soid / billing_resource_name / billed_at / created_at /
--      retail_qty / retail_amount / refund_inp_bill_detail_id / lake_del_flag 均存在。
SELECT
m.enc_key,
m.hospital_soid_text AS hospital_soid,
MIN(
CASE 
WHEN ibd.billing_resource_name ~* '(CTA|CT血管|CT 血管|CT血管成像|CT血管造影)'
THEN COALESCE(ibd.billed_at,
     ibd.created_at) 
END) AS cta_first_at,
COUNT(
CASE 
WHEN ibd.billing_resource_name ~* '(CTA|CT血管|CT 血管|CT血管成像|CT血管造影)'
THEN 1 
END) AS cta_cnt,
MIN(
CASE 
WHEN ibd.billing_resource_name
~* '(CTA|CT血管|CT 血管|CT血管成像|CT血管造影|MRA|MR血管|MR 血管|磁共振血管)'
THEN COALESCE(ibd.billed_at,
     ibd.created_at) 
END) AS cvimg_first_at,
COUNT(
CASE 
WHEN ibd.billing_resource_name
~* '(CTA|CT血管|CT 血管|CT血管成像|CT血管造影|MRA|MR血管|MR 血管|磁共振血管)'
THEN 1 
END) AS cvimg_cnt
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN tmp.tmp_bdi_qctag_inp_enc_03_enc_dx e
ON e.enc_key = m.enc_key
INNER JOIN ods_win60.inpatient_bill_detail ibd
ON ibd.encounter_id = m.encounter_id
-- hospital_soid 为空时不做院区过滤，与 00_inc_key 住院费用分支保持同一口径
AND (ibd.hospital_soid IS NULL 
OR ibd.hospital_soid = m.hospital_soid)
WHERE m.src = '住院'
AND COALESCE(ibd.is_del,
     0) = 0
AND COALESCE(ibd.lake_del_flag::text,
     '0') IN ('0',
     '')
AND COALESCE(TRIM(ibd.refund_inp_bill_detail_id::text),
     '') IN ('',
     '0')
AND ibd.retail_qty > 0
AND ibd.retail_amount > 0
AND ibd.billing_resource_name IS NOT NULL
AND ibd.billing_resource_name
~* '(CTA|CT血管|CT 血管|CT血管成像|CT血管造影|MRA|MR血管|MR 血管|磁共振血管)'
-- 负向词与门诊侧一致（S2-10），另并入「药|材料」替代住院表缺失的项目类别列
-- (?<![头颅])颈部：保留「头颈CTA」「颅颈部CTA」，排除「颈部CTA」；后向断言需 PG >= 9.6
AND ibd.billing_resource_name
!~* '(CCTA|冠|肺动脉|胸部|腹部|主动脉|造影剂|注射|颈椎|颈动脉|颈内|颈外|颈总|椎动脉|(?<![头颅])颈部|下肢|上肢|四肢|肾动脉|肠系膜|门静脉|药|材料)'
-- 窗口沿用 S2-3 结论：未出院时以当前时间作上界，窗口保持敞开
AND e.admitted_at IS NOT NULL
AND COALESCE(ibd.billed_at,
     ibd.created_at) >= e.admitted_at
AND COALESCE(ibd.billed_at,
     ibd.created_at) < COALESCE(e.discharged_at,
     clock_timestamp()) + INTERVAL '1 day'
GROUP BY m.enc_key,
     m.hospital_soid_text
UNION ALL
-- 门诊支 —— 门诊收费明细（原逻辑不变，仅用 m.src = '门诊' 收窄，与住院支互斥不重复）
SELECT
m.enc_key,
m.hospital_soid_text AS hospital_soid,
MIN(
CASE 
WHEN sd.commodity_name_chinese ~* '(CTA|CT血管|CT 血管|CT血管成像|CT血管造影)'
THEN sd.created_at 
END) AS cta_first_at,
COUNT(
CASE 
WHEN sd.commodity_name_chinese ~* '(CTA|CT血管|CT 血管|CT血管成像|CT血管造影)'
THEN 1 
END) AS cta_cnt,
MIN(
CASE 
WHEN sd.commodity_name_chinese
~* '(CTA|CT血管|CT 血管|CT血管成像|CT血管造影|MRA|MR血管|MR 血管|磁共振血管)'
THEN sd.created_at 
END) AS cvimg_first_at,
COUNT(
CASE 
WHEN sd.commodity_name_chinese
~* '(CTA|CT血管|CT 血管|CT血管成像|CT血管造影|MRA|MR血管|MR 血管|磁共振血管)'
THEN 1 
END) AS cvimg_cnt
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN tmp.tmp_bdi_qctag_inp_enc_03_enc_dx e
ON e.enc_key = m.enc_key
INNER JOIN ods_win60.settlement_detail sd
ON m.encounter_id = sd.encounter_id
AND m.hospital_soid = sd.hospital_soid
WHERE m.src = '门诊'
AND COALESCE(sd.is_del,
     0) = 0
AND COALESCE(sd.lake_del_flag::text,
     '0') IN ('0',
     '')
AND COALESCE(TRIM(sd.refund_settlement_detail_id::text),
     '') IN ('',
     '0')
AND sd.retail_qty > 0
AND sd.retail_amount > 0
AND COALESCE(sd.commodity_type_des,
     '') !~ '药|材料'
AND sd.commodity_name_chinese IS NOT NULL
AND sd.commodity_name_chinese
~* '(CTA|CT血管|CT 血管|CT血管成像|CT血管造影|MRA|MR血管|MR 血管|磁共振血管)'
-- 【A 组修复 2026-11-17 · S2-10】原负向词只排除 冠/肺/胸/腹/主脉，颈部 CTA、
--   颈动脉 CTA、下肢 MRA 会被当成头颅影像（指标1/9 分子虚高）。
--   仍保持「宽匹配 + 负向排除」形态（很多医院项目名就叫 'CTA'，加正向锚点会漏）。
--   (?<![头颅])颈部：保留「头颈CTA」「颅颈部CTA」（含颅脑），排除「颈部CTA」；
--   另补 颈内/颈外/颈总/椎动脉（「颈内动脉CTA」「椎动脉CTA」不含「颈动脉」三字，原负向词漏判）。
--   ※ 后向断言需 PostgreSQL >= 9.6（9.5 文档尚无 (?<!re) 约束）。
AND sd.commodity_name_chinese
!~* '(CCTA|冠|肺动脉|胸部|腹部|主动脉|造影剂|注射|颈椎|颈动脉|颈内|颈外|颈总|椎动脉|(?<![头颅])颈部|下肢|上肢|四肢|肾动脉|肠系膜|门静脉)'
-- 【A 组修复 2026-11-17 · S2-3】门诊按就诊时点前后取窗，不受出院时间缺失影响
AND sd.created_at >= e.occur_at - INTERVAL '1 day'
AND sd.created_at < e.occur_at + INTERVAL '7 days'
GROUP BY m.enc_key,
     m.hospital_soid_text
;
CREATE INDEX idx_bdi_qctag_inp_enc_07_settle_01 ON tmp.tmp_bdi_qctag_inp_enc_07_settle (enc_key);
-- ----------------------------------------------------------------------------
-- 08 体征（就诊级）
--    inpat_health_condition 每次住院只有 1 行入院体征，只能提供「用药前基线 SBP」；
--    给不了逐次测量序列 → 指标4 的「用药后 1 小时」判定恒无证据，分子侧单独计数。
--    ※ 接入护理记录/体温单后：把 bp_at 换成真实测量时间，并在 eff 段恢复 6 小时窗
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_08_vital;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_08_vital
(
enc_key VARCHAR(64),
hospital_soid VARCHAR(64),
sbp_baseline NUMERIC(10,
     2),
bp_at TIMESTAMP,
bp_cnt INTEGER
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_08_vital
(
enc_key,
hospital_soid,
sbp_baseline,
bp_at,
bp_cnt
)
-- 【P1-2 修复 2026-11-21】原写法 MAX(phy_exam_sbp) 与 MIN(created_at) 取自不同行：
--   基线血压来自「最高那一次」、时点来自「最早那一次」，两列不同源。
--   改为 ROW_NUMBER() 按 SBP 降序（同一 SBP 并列时取较早那次）取整行，
--   sbp_baseline 与 bp_at 同源；sbp_baseline 仍等于该次住院的最高有效 SBP，口径不变。
SELECT
t.enc_key,
t.hospital_soid,
MAX(t.phy_exam_sbp) AS sbp_baseline,
MAX(
CASE 
WHEN t.rn = 1 
THEN t.bp_at 
END) AS bp_at,
COUNT(t.phy_exam_sbp) AS bp_cnt
FROM (
SELECT
m.enc_key,
m.hospital_soid_text AS hospital_soid,
vs.phy_exam_sbp,
COALESCE(vs.created_at,
     vs.modified_at) AS bp_at,
ROW_NUMBER() OVER (
PARTITION BY m.enc_key
ORDER BY vs.phy_exam_sbp DESC,
COALESCE(vs.created_at,
     vs.modified_at) ASC NULLS LAST
) AS rn
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.inpat_health_condition vs
ON m.encounter_id = vs.encounter_id
AND m.hospital_soid = vs.hospital_soid
WHERE m.src = '住院'
AND COALESCE(vs.is_del,
     0) = 0
AND COALESCE(vs.lake_del_flag,
     0) = 0
AND vs.phy_exam_sbp BETWEEN 30 
AND 300
) t
GROUP BY t.enc_key,
     t.hospital_soid
;
CREATE INDEX idx_bdi_qctag_inp_enc_08_vital_01 ON tmp.tmp_bdi_qctag_inp_enc_08_vital (enc_key);
-- ----------------------------------------------------------------------------
-- 09a 随访系统取数（pid 级聚合）
--    关联链：inpatient_encounter.biz_role_id = p_visit_plan_patient.biz_patid
--            p_visit_plan_patient.plan_patient_code = p_visit_record.biz_code
--            p_visit_plan_patient.plan_code = p_specialized_plan.plan_code
--    实际随访日 fu_at = COALESCE(vr.visit_date,
     pp.actual_visit_date)
--    ※ 刻意不用 pp.visit_date —— 那是「计划随访日」，计划一批出来就有值，患者没来也会落，
--      直接当随访完成会把随访率虚高（随访类指标最典型的坑）
--    已执行 exec_flag：1=有随访记录 2=有实际随访日 3=visit_status=2(已完成)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_09a_sf;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_09a_sf
(
biz_role_id BIGINT,
sf_first_at TIMESTAMP,
sf_cnt INTEGER,
sf_gos_first_at TIMESTAMP,
sf_gos_cnt INTEGER
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_09a_sf
(
biz_role_id,
sf_first_at,
sf_cnt,
sf_gos_first_at,
sf_gos_cnt
)
SELECT
pp.biz_patid AS biz_role_id,
MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date) IS NOT NULL
AND (
CASE 
WHEN vr.record_code IS NOT NULL 
THEN 1
WHEN pp.actual_visit_date IS NOT NULL 
THEN 2
WHEN COALESCE(pp.visit_status,
     -1) = 2 
THEN 3
ELSE 0 
END) > 0
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date) 
END) AS sf_first_at,
COUNT(DISTINCT 
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date) IS NOT NULL
AND (
CASE 
WHEN vr.record_code IS NOT NULL 
THEN 1
WHEN pp.actual_visit_date IS NOT NULL 
THEN 2
WHEN COALESCE(pp.visit_status,
     -1) = 2 
THEN 3
ELSE 0 
END) > 0
THEN COALESCE(vr.record_code,
     pp.plan_patient_code) 
END) AS sf_cnt,
MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date) IS NOT NULL
AND (
CASE 
WHEN vr.record_code IS NOT NULL 
THEN 1
WHEN pp.actual_visit_date IS NOT NULL 
THEN 2
WHEN COALESCE(pp.visit_status,
     -1) = 2 
THEN 3
ELSE 0 
END) > 0
AND (
(
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' '
|| COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' '
|| COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '')
|| ' ' || COALESCE(pp.remark,
     '')
) ~ '(GOS|格拉斯哥预后|格拉斯哥结果|格拉斯哥结局)'
AND (
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' '
|| COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' '
|| COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '')
|| ' ' || COALESCE(pp.remark,
     '')
) ~ '(GOS|格拉斯哥预后|格拉斯哥结果|格拉斯哥结局)[^。；\x3b\r\n]{0,
    20}([1-5]\s*分|[:：=]\s*[1-5])'
)
OR (
COALESCE(pp.plan_name,
     sp.plan_name,
     '') ~* '(GOS|格拉斯哥)'
AND (   COALESCE(vr.value1,
     '') ~ '^[ ]*[1-5][ ]*$'
OR COALESCE(vr.value2,
     '') ~ '^[ ]*[1-5][ ]*$'
OR COALESCE(vr.value3,
     '') ~ '^[ ]*[1-5][ ]*$')
)
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date) 
END) AS sf_gos_first_at,
COUNT(DISTINCT 
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date) IS NOT NULL
AND (
CASE 
WHEN vr.record_code IS NOT NULL 
THEN 1
WHEN pp.actual_visit_date IS NOT NULL 
THEN 2
WHEN COALESCE(pp.visit_status,
     -1) = 2 
THEN 3
ELSE 0 
END) > 0
AND (
(
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' '
|| COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' '
|| COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '')
|| ' ' || COALESCE(pp.remark,
     '')
) ~ '(GOS|格拉斯哥预后|格拉斯哥结果|格拉斯哥结局)'
AND (
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' '
|| COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' '
|| COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '')
|| ' ' || COALESCE(pp.remark,
     '')
) ~ '(GOS|格拉斯哥预后|格拉斯哥结果|格拉斯哥结局)[^。；\x3b\r\n]{0,
    20}([1-5]\s*分|[:：=]\s*[1-5])'
)
OR (
COALESCE(pp.plan_name,
     sp.plan_name,
     '') ~* '(GOS|格拉斯哥)'
AND (   COALESCE(vr.value1,
     '') ~ '^[ ]*[1-5][ ]*$'
OR COALESCE(vr.value2,
     '') ~ '^[ ]*[1-5][ ]*$'
OR COALESCE(vr.value3,
     '') ~ '^[ ]*[1-5][ ]*$')
)
THEN COALESCE(vr.record_code,
     pp.plan_patient_code) 
END) AS sf_gos_cnt
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
-- 【P2-3 修复 2026-11-21】删除标志口径统一：ods_sf 三表只有 is_delete + lake_del_flag（无 is_del），
--   原写法只认业务删除 is_delete，湖仓侧删除（lake_del_flag=1）的随访仍参与聚合
--   ⇒ 随访次数 / 随访率虚高。业务删除与湖仓删除任一命中即排除；
--   拆成独立 COALESCE（原 COALESCE(vr.is_delete,
     sp.is_delete,
     0) 在 vr 为空时会借 sp 的值，
--   与逐表判定语义不一致）。
WHERE COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
GROUP BY pp.biz_patid
;
CREATE INDEX idx_bdi_qctag_inp_enc_09a_sf_01 ON tmp.tmp_bdi_qctag_inp_enc_09a_sf (biz_role_id);
-- ----------------------------------------------------------------------------
-- 09 随访（就诊级）
--    A. 随访域成品表（主）：public.fu_qctag_plan 给 6 个月窗口与随访时点
--                         public.fu_qctag_followup 给 GOS 评估标志
--       两张表按原就诊号关联：main.target_encounter_id = fp/ff.encounter_id
--    B. 随访系统 ods_sf（兜底）：按 biz_role_id 聚合的已执行随访
--    C. 文书 GOS（兜底）：本就诊文书里出现 GOS 的最早时点
--    6 个月窗口 = 出院 + 150 天 ~ 出院 + 6 个月 45 天
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_09_fu;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_09_fu
(
enc_key VARCHAR(64),
hospital_soid VARCHAR(64),
fu_6m_at TIMESTAMP,
fu_6m_win SMALLINT,
gos_6m_at TIMESTAMP,
gos_6m_flag SMALLINT,
sf_first_at TIMESTAMP,
sf_cnt INTEGER,
sf_gos_first_at TIMESTAMP,
gos_doc_first_at TIMESTAMP
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_09_fu
(
enc_key,
hospital_soid,
fu_6m_at,
fu_6m_win,
gos_6m_at,
gos_6m_flag,
sf_first_at,
sf_cnt,
sf_gos_first_at,
gos_doc_first_at
)
SELECT
e.enc_key,
e.hospital_soid_text AS hospital_soid,
-- 【P1-1 修复 2026-11-16】时点与标志必须取自同一行。
--   原写法：时间取 MIN（最早那次随访）、标志取 MAX（只要有一次命中就算 1）。
--   患者有多次随访时，两者来自不同行 ⇒ 10_flag 的窗口判定
--   （gos_6m_at 落在 出院+150d ~ +6m45d / fu_6m_win=1）拿"窗外那一次"去比，
--   窗内那次被漏掉，指标 5 / 指标 8 分子偏小。
--   改法：命中标志的那一次时点优先；一次都没命中时退回最早时点（保留原兜底语义）。
--   用 MIN(
CASE 
WHEN ... 
THEN x 
END) 而非 FILTER，与同段 gos_doc_first_at 的写法一致，
--   
CASE 无 
ELSE 时未命中返回 NULL，MIN 自动忽略，不影响无随访患者的 NULL 结果。
COALESCE(MIN(
CASE 
WHEN fp.fu_win_6m_flag = '98175' 
THEN fp.followup_6m_at 
END),
MIN(fp.followup_6m_at)) AS fu_6m_at,
MAX(
CASE 
WHEN fp.fu_win_6m_flag = '98175' 
THEN 1 
ELSE 0 
END) AS fu_6m_win,
COALESCE(MIN(
CASE 
WHEN ff.bdi_6m_gos_flag = '98175' 
THEN ff.followup_at 
END),
MIN(ff.followup_at)) AS gos_6m_at,
MAX(
CASE 
WHEN ff.bdi_6m_gos_flag = '98175' 
THEN 1 
ELSE 0 
END) AS gos_6m_flag,
MIN(s.sf_first_at) AS sf_first_at,
COALESCE(MAX(s.sf_cnt),
     0) AS sf_cnt,
MIN(s.sf_gos_first_at) AS sf_gos_first_at,
MIN(
CASE 
WHEN d.has_gos = 1 
THEN d.doc_at 
END) AS gos_doc_first_at
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN tmp.tmp_bdi_qctag_inp_enc_03_enc_dx e
ON e.enc_key = m.enc_key
-- 【P0-2 修复 2026-11-21】删除标志从 
WHERE 挪进 ON：
--   原写法在 
WHERE 里过滤 
LEFT JOIN 右表 = 隐式 INNER —— 随访计划一旦软删，整条就诊被丢弃，
--   连带挂在同一链上的随访系统证据（09a_sf）与文书 GOS（04_emr_doc）一起清空
--   ⇒ 指标5 / 指标8 分子漏标。挪进 ON 后软删只影响对应右表列，不影响整行留存。
LEFT JOIN public.fu_qctag_plan fp
ON m.target_encounter_id = fp.encounter_id
AND COALESCE(fp.is_del,
     0) = 0
LEFT JOIN public.fu_qctag_followup ff
ON m.target_encounter_id = ff.encounter_id
AND COALESCE(ff.is_del,
     0) = 0
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_09a_sf s
ON s.biz_role_id = m.biz_role_id
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_04_emr_doc d
ON d.enc_key = e.enc_key
GROUP BY e.enc_key,
     e.hospital_soid_text
;
CREATE INDEX idx_bdi_qctag_inp_enc_09_fu_01 ON tmp.tmp_bdi_qctag_inp_enc_09_fu (enc_key);
-- ----------------------------------------------------------------------------
-- 10a 发病时间相对小时数（文书文本推算）
--    「X 小时前 / X 天前」折算小时，取该就诊最早值
--    指标4 的「发病至首次静脉降压 <= 2 小时」用它判定
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_10a_onset;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_10a_onset
(
enc_key VARCHAR(64),
rel_hours SMALLINT,
onset_cnt INTEGER
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_10a_onset
(
enc_key,
rel_hours,
onset_cnt
)
SELECT
d.enc_key,
CAST(MIN(
COALESCE(
NULLIF(SUBSTRING(d.txt_a 
FROM '([0-9]{1,
    2})\s*(?:个)?小时(?:前|余)'),
     '')::int,
NULLIF(SUBSTRING(d.txt_a 
FROM '([0-9]{1,
    2})\s*天(?:前|余)'),
     '')::int * 24
)
) AS SMALLINT) AS rel_hours,
COUNT(
CASE 
WHEN d.txt_a ~ '([0-9]{1,
    2})\s*(个)?(小时|天)(前|余)' 
THEN 1 
END) AS onset_cnt
FROM tmp.tmp_bdi_qctag_inp_enc_04_emr_doc d
WHERE d.txt_a ~ '([0-9]{1,
    2})\s*(个)?(小时|天)(前|余)'
GROUP BY d.enc_key
;
CREATE INDEX idx_bdi_qctag_inp_enc_10a_onset_01 ON tmp.tmp_bdi_qctag_inp_enc_10a_onset (enc_key);
-- ----------------------------------------------------------------------------
-- 10b1 发病时点与首次静脉降压时点（一就诊一行）
--    onset_at = 首份文书时间 - 文本推算相对小时数，兜底取入院时间
--    ※ 兜底口径等价于「入院 2 小时内开药」，属证据不足，注释里单列说明
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_10b_event;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_10b_event
(
enc_key VARCHAR(64),
onset_at TIMESTAMP,
anti_at TIMESTAMP,
sbp_baseline NUMERIC(10,
     2)
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_10b_event
(
enc_key,
onset_at,
anti_at,
sbp_baseline
)
SELECT
e.enc_key,
CASE 
WHEN o.rel_hours IS NOT NULL 
AND a.first_doc_at IS NOT NULL
THEN a.first_doc_at - (o.rel_hours * INTERVAL '1 hour')
ELSE e.admitted_at 
END AS onset_at,
ord.anti_first_at AS anti_at,
v.sbp_baseline
FROM tmp.tmp_bdi_qctag_inp_enc_03_enc_dx e
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_06_order ord
ON ord.enc_key = e.enc_key
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_08_vital v
ON v.enc_key = e.enc_key
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_10a_onset o
ON o.enc_key = e.enc_key
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_05a_emr_agg a
ON a.enc_key = e.enc_key
WHERE e.src = '住院'
;
CREATE INDEX idx_bdi_qctag_inp_enc_10b_event_01 ON tmp.tmp_bdi_qctag_inp_enc_10b_event (enc_key);
-- ----------------------------------------------------------------------------
-- 10b2 用药后 1 小时血压达标情况（指标4 分子）
--    reach_140     用药后 1 小时内出现过 SBP <= 140
--    in_range_pct  用药后 2 小时内 SBP 落在 130-150 的记录占比
--    ※ 【A 组修复 2026-11-17 · S2-5】原 in_range_pct 的分母是「用药后全住院所有读数」，
--      可能跨数天，几乎不可能 ≥80% 落在 130-150 ⇒ 指标4 分子系统性偏低。
--      现限定 [anti_at,
     anti_at + 2h]（reach_140 仍按口径的 1h 不放大）；
--      2h 这个跨度属待口径确认项，接入护理记录后可再调。
--    ※ inpat_health_condition 现场仅有入院一行，用药后序列基本为空，
--      分子天然偏严（宁低不高），接入护理记录/体温单后再放开
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_10b_anti;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_10b_anti
(
enc_key VARCHAR(64),
onset_to_anti_h NUMERIC(10,
     2),
reach_140 SMALLINT,
bp_after_cnt INTEGER,
bp_in_range_cnt INTEGER,
in_range_pct NUMERIC(10,
     2)
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_10b_anti
(
enc_key,
onset_to_anti_h,
reach_140,
bp_after_cnt,
bp_in_range_cnt,
in_range_pct
)
SELECT
ev.enc_key,
CAST(
CASE 
WHEN ev.onset_at IS NULL 
OR ev.anti_at IS NULL 
THEN NULL
ELSE ROUND(CAST(EXTRACT(EPOCH 
FROM (ev.anti_at - ev.onset_at)) AS NUMERIC) / 3600.0,
     2) 
END AS NUMERIC(10,
     2)) AS onset_to_anti_h,
MAX(
CASE 
WHEN vs.created_at >= ev.anti_at
AND vs.created_at < ev.anti_at + INTERVAL '1 hour'
AND vs.phy_exam_sbp <= 140 
THEN 1 
ELSE 0 
END) AS reach_140,
COUNT(
CASE 
WHEN (vs.created_at > ev.anti_at 
AND vs.created_at < ev.anti_at + INTERVAL '2 hours') 
THEN 1 
END) AS bp_after_cnt,
COUNT(
CASE 
WHEN (vs.created_at > ev.anti_at 
AND vs.created_at < ev.anti_at + INTERVAL '2 hours')
AND vs.phy_exam_sbp BETWEEN 130 
AND 150 
THEN 1 
END) AS bp_in_range_cnt,
CAST(
CASE 
WHEN COUNT(
CASE 
WHEN (vs.created_at > ev.anti_at 
AND vs.created_at < ev.anti_at + INTERVAL '2 hours') 
THEN 1 
END) = 0 
THEN 0
ELSE ROUND(100.0 * COUNT(
CASE 
WHEN (vs.created_at > ev.anti_at 
AND vs.created_at < ev.anti_at + INTERVAL '2 hours')
AND vs.phy_exam_sbp BETWEEN 130 
AND 150 
THEN 1 
END)
/ COUNT(
CASE 
WHEN (vs.created_at > ev.anti_at 
AND vs.created_at < ev.anti_at + INTERVAL '2 hours') 
THEN 1 
END),
     2) 
END AS NUMERIC(10,
     2)) AS in_range_pct
FROM tmp.tmp_bdi_qctag_inp_enc_10b_event ev
INNER JOIN tmp.tmp_bdi_qctag_inp_enc_03_enc_dx e
ON e.enc_key = ev.enc_key
INNER JOIN ods_win60.inpat_health_condition vs
ON vs.encounter_id = e.encounter_id
AND vs.hospital_soid = e.hospital_soid
WHERE ev.anti_at IS NOT NULL
AND COALESCE(vs.is_del,
     0) = 0
AND COALESCE(vs.lake_del_flag,
     0) = 0
AND vs.phy_exam_sbp BETWEEN 30 
AND 300
GROUP BY ev.enc_key,
     ev.onset_at,
     ev.anti_at
;
CREATE INDEX idx_bdi_qctag_inp_enc_10b_anti_01 ON tmp.tmp_bdi_qctag_inp_enc_10b_anti (enc_key);
-- ----------------------------------------------------------------------------
-- 10c 既往脑梗死诊断（全历史，不受增量限制）
--    初诊判定要求回溯「本机构既往全部 I63 诊断」，故本段刻意不做增量过滤，
--    只取住院 + 门诊两侧的诊断事实，落到 person_id 维度。
--    ※ 现场 inp_patient_enc_diagnosis 为 0 行时，住院侧自然为空，
--      初诊判定实际由门诊诊断支撑（属数据缺口，不是逻辑缺口）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_10c_aci_raw;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_10c_aci_raw
(
hospital_soid NUMERIC(19,
     0),
person_id NUMERIC(19,
     0),
aci_at TIMESTAMP
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_10c_aci_raw
(
hospital_soid,
person_id,
aci_at
)
SELECT
ie.hospital_soid,
ie.person_id,
COALESCE(ie.admitted_at,
     ie.created_at) AS aci_at
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = ie.encounter_id
AND d.hospital_soid = ie.hospital_soid
WHERE COALESCE(d.is_del,
     0) = 0
-- 【A 组修复 2026-11-17 · S2-2】既往确诊回溯必须同时排除就诊主档的删除标志，
--   否则已删/已撤销就诊仍参与「既往是否确诊 I63」判定 ⇒ aci_first_diag_flag 假阴性。
AND COALESCE(ie.is_del,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND LEFT(REPLACE(UPPER(TRIM(COALESCE(d.diagnosis_no,
     ''))),
     '.',
     ''),
     3) = 'I63'
UNION ALL
SELECT
oe.hospital_soid,
oe.person_id,
COALESCE(oe.visited_at,
     oe.first_visited_at,
     oe.created_at) AS aci_at
FROM ods_win60.outpatient_encounter oe
INNER JOIN ods_win60.diagnosis_encounter de
ON de.encounter_id = oe.encounter_id
AND de.hospital_soid = oe.hospital_soid
INNER JOIN ods_win60.diagnosis_principal dp
ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id
AND dp.hospital_soid = de.hospital_soid
WHERE COALESCE(de.is_del,
     0) = 0
AND COALESCE(dp.is_del,
     0) = 0
AND COALESCE(oe.lake_del_flag,
     0) = 0
-- 【A 组修复 2026-11-17 · S2-2】门诊侧与 01_enc（第 752-754 行）对齐：
--   is_del + cancelled_at IS NULL，避免已取消预约/作废门诊参与既往判定。
AND COALESCE(oe.is_del,
     0) = 0
AND oe.cancelled_at IS NULL
AND LEFT(REPLACE(UPPER(TRIM(COALESCE(dp.diagnosis_no,
     ''))),
     '.',
     ''),
     3) = 'I63'
;
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_10d_aci_hist;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_10d_aci_hist
(
hospital_soid NUMERIC(19,
     0),
person_id NUMERIC(19,
     0),
first_aci_at TIMESTAMP
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_10d_aci_hist
(
hospital_soid,
person_id,
first_aci_at
)
SELECT
r.hospital_soid,
r.person_id,
MIN(r.aci_at) AS first_aci_at
FROM tmp.tmp_bdi_qctag_inp_enc_10c_aci_raw r
GROUP BY r.hospital_soid,
     r.person_id
;
CREATE INDEX idx_bdi_qctag_inp_enc_10d_aci_hist_01 ON tmp.tmp_bdi_qctag_inp_enc_10d_aci_hist (hospital_soid,
     person_id);
-- ----------------------------------------------------------------------------
-- 10 18 个 flag 汇总（一就诊一行）
--    flag 值域 98175 = 是，98176 = 否
--    指标 → flag 对照见文件头
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_10_flag;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_10_flag
(
enc_key VARCHAR(64),
sich_flag VARCHAR(8),
mild_sich_flag VARCHAR(8),
tbi_flag VARCHAR(8),
severe_tbi_flag VARCHAR(8),
aci_flag VARCHAR(8),
aci_first_diag_flag VARCHAR(8),
ci_flag VARCHAR(8),
cta_done_flag VARCHAR(8),
gcs_assess_flag VARCHAR(8),
mrs_assess_flag VARCHAR(8),
cvimg_done_flag VARCHAR(8),
followup_6m_gos_flag VARCHAR(8),
emerg_antihpn_flag VARCHAR(8),
antihpn_effective_flag VARCHAR(8),
icp_monitor_flag VARCHAR(8),
rehab_flag VARCHAR(8),
followup_6m_flag VARCHAR(8),
death_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_10_flag
(
enc_key,
sich_flag,
mild_sich_flag,
tbi_flag,
severe_tbi_flag,
aci_flag,
aci_first_diag_flag,
ci_flag,
cta_done_flag,
gcs_assess_flag,
mrs_assess_flag,
cvimg_done_flag,
followup_6m_gos_flag,
emerg_antihpn_flag,
antihpn_effective_flag,
icp_monitor_flag,
rehab_flag,
followup_6m_flag,
death_flag
)
SELECT
s.enc_key,
s.sich_flag,
s.mild_sich_flag,
s.tbi_flag,
s.severe_tbi_flag,
s.aci_flag,
s.aci_first_diag_flag,
s.ci_flag,
s.cta_done_flag,
s.gcs_assess_flag,
s.mrs_assess_flag,
s.cvimg_done_flag,
s.followup_6m_gos_flag,
s.emerg_antihpn_flag,
-- 【A 组修复 2026-11-17 · S1-2】指标4 分子必须嵌套分母。
--   原写法只判「有静脉降压 + 1h 内≤140 + 130-150 占比≥80% + 读数≥2」，
--   完全没校验病种(I61)/轻中度(GCS≥5)/发病2h内/基线SBP150-220，
--   非 I61 或非轻中度患者只要血压好看也记「有效」⇒ 有效率可 >100%。
--   现改为引用同层已算好的 emerg_antihpn_flag：分母条件只写一套，不会再漂。
CASE 
WHEN s.emerg_antihpn_flag = '98175'
AND COALESCE(s.reach_140,
     0) = 1
AND COALESCE(s.in_range_pct,
     0) >= 80
AND COALESCE(s.bp_after_cnt,
     0) >= 2
THEN '98175' 
ELSE '98176' 
END AS antihpn_effective_flag,
s.icp_monitor_flag,
s.rehab_flag,
s.followup_6m_flag,
s.death_flag
FROM (
SELECT
e.enc_key,
-- SICH 分母：主诊断 I61 且「自发性」排除链未命中（fail_cnt = 0）
--   05_emr_flag.fail_cnt = s0_trauma + s1..s5 六条（创伤 / 高血压部位 / 凝血 / 血管畸形 / 肿瘤）
--   原写法只看 main_dx LIKE 'I61%' ⇒ 继发性脑出血全计入分母，指标1~5 分母虚高
-- 【兜底 2026-11-21 · TFS 266660】判定条件从「单值 main_dx_clean」扩为
--   「单值 或 主诊断集合 main_dx_all 命中」：一就诊并存 S06.x（颅脑创伤）与 I61.x（脑出血）时，
--   ROW_NUMBER 只能留一条，另一侧指标必然判否 —— 用集合兜底才能两边都命中。
--   main_dx_all 只含 diagnosis_pri_sec_code = '98451' 的主诊断行，不会把次要诊断提成主诊断。
CASE 
WHEN (e.main_dx_clean LIKE 'I61%' 
OR e.main_dx_all LIKE '%,
    I61%')
AND COALESCE(f.fail_cnt,
     0) = 0
THEN '98175' 
ELSE '98176' 
END AS sich_flag,
CASE 
WHEN (e.main_dx_clean LIKE 'I61%' 
OR e.main_dx_all LIKE '%,
    I61%')
AND COALESCE(f.fail_cnt,
     0) = 0
AND COALESCE(f.gcs_a_adm,
     f.gcs_b_adm,
     f.gcs_a_min,
     f.gcs_b_min) >= 5
THEN '98175' 
ELSE '98176' 
END AS mild_sich_flag,
CASE 
WHEN (LEFT(e.main_dx_clean,
     3) BETWEEN 'S00' 
AND 'S09'
OR e.main_dx_all ~ ',
    S0[0-9]')
THEN '98175' 
ELSE '98176' 
END AS tbi_flag,
CASE 
WHEN (LEFT(e.main_dx_clean,
     3) BETWEEN 'S00' 
AND 'S09'
OR e.main_dx_all ~ ',
    S0[0-9]')
AND COALESCE(f.gcs_a_adm,
     f.gcs_b_adm,
     f.gcs_a_min,
     f.gcs_b_min) BETWEEN 3 
AND 8
THEN '98175' 
ELSE '98176' 
END AS severe_tbi_flag,
CASE 
WHEN (LEFT(e.main_dx_clean,
     3) = 'I63'
OR SUBSTRING(e.main_dx_clean,
     1,
     6) IN ('O99431',
     '099431')
OR e.main_dx_all LIKE '%,
    I63%'
OR e.main_dx_all LIKE '%,
    O99431%')
THEN '98175' 
ELSE '98176' 
END AS aci_flag,
CASE 
WHEN (LEFT(e.main_dx_clean,
     3) = 'I63'
OR SUBSTRING(e.main_dx_clean,
     1,
     6) IN ('O99431',
     '099431')
OR e.main_dx_all LIKE '%,
    I63%'
OR e.main_dx_all LIKE '%,
    O99431%')
AND (h.first_aci_at IS NULL
OR COALESCE(e.admitted_at,
     e.occur_at) <= h.first_aci_at)
THEN '98175' 
ELSE '98176' 
END AS aci_first_diag_flag,
CASE 
WHEN (LEFT(e.main_dx_clean,
     3) = 'I63'
OR SUBSTRING(e.main_dx_clean,
     1,
     6) IN ('I69300',
     'O99431')
OR e.main_dx_all LIKE '%,
    I63%'
OR e.main_dx_all LIKE '%,
    I693%'
OR e.main_dx_all LIKE '%,
    O99431%')
THEN '98175' 
ELSE '98176' 
END AS ci_flag,
CASE 
WHEN st.cta_first_at IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS cta_done_flag,
CASE 
WHEN ((e.main_dx_clean LIKE 'I61%' 
OR e.main_dx_all LIKE '%,
    I61%')
AND COALESCE(f.fail_cnt,
     0) = 0
AND COALESCE(f.gcs_assess_sich,
     0) = 1)
OR ((LEFT(e.main_dx_clean,
     3) BETWEEN 'S00' 
AND 'S09'
OR e.main_dx_all ~ ',
    S0[0-9]')
AND COALESCE(f.tbi_adm_hit,
     0) = 1
AND COALESCE(f.tbi_dis_hit,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS gcs_assess_flag,
CASE 
WHEN COALESCE(f.mrs_assess,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS mrs_assess_flag,
CASE 
WHEN st.cvimg_first_at IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS cvimg_done_flag,
CASE 
WHEN (e.discharged_at IS NOT NULL
AND fu.gos_6m_flag = 1
AND fu.gos_6m_at >= e.discharged_at + INTERVAL '150 days'
AND fu.gos_6m_at < e.discharged_at + INTERVAL '6 months' + INTERVAL '45 days')
OR (e.discharged_at IS NOT NULL
AND fu.sf_gos_first_at >= e.discharged_at + INTERVAL '150 days'
AND fu.sf_gos_first_at < e.discharged_at + INTERVAL '6 months' + INTERVAL '45 days')
OR (e.discharged_at IS NOT NULL
AND fu.gos_doc_first_at >= e.discharged_at + INTERVAL '150 days'
AND fu.gos_doc_first_at < e.discharged_at + INTERVAL '6 months' + INTERVAL '45 days')
THEN '98175' 
ELSE '98176' 
END AS followup_6m_gos_flag,
CASE 
WHEN (e.main_dx_clean LIKE 'I61%' 
OR e.main_dx_all LIKE '%,
    I61%')
AND COALESCE(f.fail_cnt,
     0) = 0
AND COALESCE(f.gcs_a_adm,
     f.gcs_b_adm,
     f.gcs_a_min,
     f.gcs_b_min) >= 5
AND ord.anti_first_at IS NOT NULL
AND ant.onset_to_anti_h IS NOT NULL
AND ant.onset_to_anti_h <= 2
AND v.sbp_baseline BETWEEN 150 
AND 220
THEN '98175' 
ELSE '98176' 
END AS emerg_antihpn_flag,
CASE 
WHEN e.admitted_at IS NOT NULL
AND ord.icp_first_at >= e.admitted_at
AND ord.icp_first_at < COALESCE(e.discharged_at,
     clock_timestamp()) + INTERVAL '1 day'
THEN '98175' 
ELSE '98176' 
END AS icp_monitor_flag,
CASE 
WHEN e.admitted_at IS NOT NULL
AND ord.rehab_first_at >= e.admitted_at
AND ord.rehab_first_at < COALESCE(e.discharged_at,
     clock_timestamp()) + INTERVAL '1 day'
THEN '98175' 
ELSE '98176' 
END AS rehab_flag,
CASE 
WHEN (e.discharged_at IS NOT NULL
AND fu.fu_6m_win = 1
AND fu.fu_6m_at IS NOT NULL)
OR (e.discharged_at IS NOT NULL
AND fu.sf_first_at >= e.discharged_at + INTERVAL '150 days'
AND fu.sf_first_at < e.discharged_at + INTERVAL '6 months' + INTERVAL '45 days')
THEN '98175' 
ELSE '98176' 
END AS followup_6m_flag,
-- 【2026-11-18 修复 TFS#266055 问题②】原写作 e.discharge_outcome_code = '5'：
--   discharge_outcome_code 透传的是源表原始 value_id（死亡 136571 / 138332），
--   '5' 是 value_no，两者不等价 ⇒ 该条件恒不成立；而第一条件依赖 discharge_outcome_name，
--   该列因 00b 码表写错而恒为 NULL，LIKE '%死亡%' 也永不成立 ⇒ 死亡病例全部漏标。
--   现改为比较 value_no（与 00b 修好的字典同源），并保留 name 作为主判据：
--   字典回填成功后 name 直接是「死亡」文本，即便某现场 value_no 不是 5 也能命中。
CASE 
WHEN COALESCE(e.discharge_outcome_name,
     '') LIKE '%死亡%'
OR COALESCE(e.discharge_outcome_no,
     '') = '5'
THEN '98175' 
ELSE '98176' 
END AS death_flag,
-- 透传给外层：指标4 的有效判定要用到这三列（S1-2 分子嵌套分母）
ant.reach_140 AS reach_140,
ant.in_range_pct AS in_range_pct,
ant.bp_after_cnt AS bp_after_cnt
FROM tmp.tmp_bdi_qctag_inp_enc_03_enc_dx e
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_05_emr_flag f
ON f.enc_key = e.enc_key
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_06_order ord
ON ord.enc_key = e.enc_key
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_07_settle st
ON st.enc_key = e.enc_key
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_08_vital v
ON v.enc_key = e.enc_key
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_09_fu fu
ON fu.enc_key = e.enc_key
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_10b_anti ant
ON ant.enc_key = e.enc_key
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_10d_aci_hist h
ON h.hospital_soid = e.hospital_soid
AND h.person_id = e.person_id
) s
;
CREATE INDEX idx_bdi_qctag_inp_enc_10_flag_01 ON tmp.tmp_bdi_qctag_inp_enc_10_flag (enc_key);
-- ----------------------------------------------------------------------------
-- 99 输出：public.BDI_QCTAG_INP_ENC 55 列
--   业务列取自 03_enc_dx，flag 取自 10_flag，主治医师取自 01b_doc
--   院区字段：现场未提供院区主数据，按机构 SOID 填充（GA2604 仅一个院区）
--   主诊断：MAIN_DX_CODE 取院内诊断代码，MAIN_DX_NO 取 ICD 编码（已去点）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_99_final;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE DATE,
ADMITTED_AT TIMESTAMP,
DISCHARGED_AT TIMESTAMP,
STAT_DATE DATE,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ATND_DOC_ID varchar(64),
ATND_DOC_NO varchar(64),
ATND_DOC_NAME varchar(128),
MAIN_DX_CODE varchar(64),
MAIN_DX_NO varchar(64),
MAIN_DX_NAME varchar(256),
DISCHARGE_OUTCOME_CODE varchar(64),
DISCHARGE_OUTCOME_NO varchar(64),
DISCHARGE_OUTCOME_NAME varchar(128),
SICH_FLAG varchar(8),
MILD_SICH_FLAG varchar(8),
TBI_FLAG varchar(8),
SEVERE_TBI_FLAG varchar(8),
ACI_FLAG varchar(8),
ACI_FIRST_DIAG_FLAG varchar(8),
CI_FLAG varchar(8),
CTA_DONE_FLAG varchar(8),
GCS_ASSESS_FLAG varchar(8),
MRS_ASSESS_FLAG varchar(8),
CVIMG_DONE_FLAG varchar(8),
FOLLOWUP_6M_GOS_FLAG varchar(8),
EMERG_ANTIHPN_FLAG varchar(8),
ANTIHPN_EFFECTIVE_FLAG varchar(8),
ICP_MONITOR_FLAG varchar(8),
REHAB_FLAG varchar(8),
FOLLOWUP_6M_FLAG varchar(8),
DEATH_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE varchar(32),
IS_SYNC varchar(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT varchar(64),
LOCAL_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_99_final
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
ADMITTED_AT,
DISCHARGED_AT,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ATND_DOC_ID,
ATND_DOC_NO,
ATND_DOC_NAME,
MAIN_DX_CODE,
MAIN_DX_NO,
MAIN_DX_NAME,
DISCHARGE_OUTCOME_CODE,
DISCHARGE_OUTCOME_NO,
DISCHARGE_OUTCOME_NAME,
SICH_FLAG,
MILD_SICH_FLAG,
TBI_FLAG,
SEVERE_TBI_FLAG,
ACI_FLAG,
ACI_FIRST_DIAG_FLAG,
CI_FLAG,
CTA_DONE_FLAG,
GCS_ASSESS_FLAG,
MRS_ASSESS_FLAG,
CVIMG_DONE_FLAG,
FOLLOWUP_6M_GOS_FLAG,
EMERG_ANTIHPN_FLAG,
ANTIHPN_EFFECTIVE_FLAG,
ICP_MONITOR_FLAG,
REHAB_FLAG,
FOLLOWUP_6M_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
e.encounter_id_text AS ENCOUNTER_ID,
e.encounter_type_code AS ENCOUNTER_TYPE_CODE,
e.encounter_type_no AS ENCOUNTER_TYPE_NO,
e.encounter_type_name AS ENCOUNTER_TYPE_NAME,
e.person_id_text AS PERSON_ID,
e.patient_name AS FULL_NAME,
e.birth_date AS BIRTH_DATE,
e.admitted_at AS ADMITTED_AT,
e.discharged_at AS DISCHARGED_AT,
COALESCE(CAST(e.discharged_at AS DATE),
     CAST(e.occur_at AS DATE)) AS STAT_DATE,
e.dept_id AS DEPT_ID,
e.dept_no AS DEPT_NO,
e.dept_name AS DEPT_NAME,
d.atnd_doc_id AS ATND_DOC_ID,
d.atnd_doc_no AS ATND_DOC_NO,
d.atnd_doc_name AS ATND_DOC_NAME,
e.main_dx_code AS MAIN_DX_CODE,
e.main_dx_clean AS MAIN_DX_NO,
e.main_dx_name AS MAIN_DX_NAME,
e.discharge_outcome_code AS DISCHARGE_OUTCOME_CODE,
e.discharge_outcome_no AS DISCHARGE_OUTCOME_NO,
e.discharge_outcome_name AS DISCHARGE_OUTCOME_NAME,
f.sich_flag AS SICH_FLAG,
f.mild_sich_flag AS MILD_SICH_FLAG,
f.tbi_flag AS TBI_FLAG,
f.severe_tbi_flag AS SEVERE_TBI_FLAG,
f.aci_flag AS ACI_FLAG,
f.aci_first_diag_flag AS ACI_FIRST_DIAG_FLAG,
f.ci_flag AS CI_FLAG,
f.cta_done_flag AS CTA_DONE_FLAG,
f.gcs_assess_flag AS GCS_ASSESS_FLAG,
f.mrs_assess_flag AS MRS_ASSESS_FLAG,
f.cvimg_done_flag AS CVIMG_DONE_FLAG,
f.followup_6m_gos_flag AS FOLLOWUP_6M_GOS_FLAG,
f.emerg_antihpn_flag AS EMERG_ANTIHPN_FLAG,
f.antihpn_effective_flag AS ANTIHPN_EFFECTIVE_FLAG,
f.icp_monitor_flag AS ICP_MONITOR_FLAG,
f.rehab_flag AS REHAB_FLAG,
f.followup_6m_flag AS FOLLOWUP_6M_FLAG,
f.death_flag AS DEATH_FLAG,
'1' AS CURRENT_STATUS,
e.hosp_scope_soid AS HOSPITAL_AREA_ID,
e.hosp_scope_soid AS HOSPITAL_AREA_NO,
e.hosp_scope_soid AS HOSP_SCOPE_SOID,
e.hosp_scope_soid AS HOSPITAL_SOID,
e.sys_soid AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
TO_CHAR(e.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_bdi_qctag_inp_enc_03_enc_dx e
INNER JOIN tmp.tmp_bdi_qctag_inp_enc_10_flag f
ON f.enc_key = e.enc_key
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_01b_doc d
ON d.enc_key = e.enc_key
;
-- 【A 组修复 2026-11-17 · S2-12】机构兜底由 '1' 改为 'UNKNOWN_<医院SOID>'，
--   幂等键 HOSP_SCOPE_SOID 的取值随之改变。若此前已用旧逻辑试跑过，
--   上线前先清理旧键：DELETE 
FROM public.BDI_QCTAG_INP_ENC 
WHERE HOSP_SCOPE_SOID = '1'（句末不加分号）
-- ----------------------------------------------------------------------------
-- 【软删除同步】现场存在就诊软删除场景（lake_del_flag = 1）
--   main 增量集只收 lake_del_flag = 0 的就诊，被软删的就诊进不了 99_final，
--   下面「按增量集 DELETE + INSERT」也就清不掉它 ⇒ 旧标签行会永久残留。
--   故在落库前补一段删除同步：只针对「本期 lake_del_flag = 1」的住院/门诊就诊，
--   按 (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID) 精确物理删除。
--   ① 用物理 DELETE 而非置 IS_DEL=1：落库段本身就是物理 DELETE + INSERT，
--      目标表不承担留痕职责；且下游是否过滤 IS_DEL 不受本脚本控制，物理删除更可预期。
--   ② 与 main 增量集互补不重叠：这里只取 =1，main 只取 =0。
--   ③ HOSP_SCOPE_SOID 必须用与 INSERT 完全相同的兜底表达式
--      （COALESCE(org.id,
     'UNKNOWN_'||hospital_soid)），否则键对不上、删不掉。
--   ④ 前提：软删除动作会刷新 lake_modified_at。若现场软删不刷新该列，
--      这里会漏删，需改走全量对账（按 lake_del_flag = 1 全表比对）。
--   ⑤ 实现走「先落 tmp 键表、再 USING tmp 表删除」，不可写成
--      DELETE ... USING (子查询)：DF 解析器对 USING 后的派生表直接报
--      POSTGRESQL_PARSE_FAILED（本脚本 v9 实测），与落库段保持一致最稳。
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_del_key;
CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_del_key
(
encounter_id VARCHAR(64),
hosp_scope_soid VARCHAR(64),
sys_soid VARCHAR(64)
);
INSERT INTO tmp.tmp_bdi_qctag_inp_enc_del_key
(
encounter_id,
hosp_scope_soid,
sys_soid
)
SELECT
CAST(ie.encounter_id AS VARCHAR(64)) AS encounter_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(ie.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(ie.lake_del_flag,
     0) = 1
UNION
SELECT
CAST(oe.encounter_id AS VARCHAR(64)) AS encounter_id,
COALESCE(CAST(org.id AS VARCHAR(64)),
     'UNKNOWN_' || CAST(COALESCE(oe.hospital_soid,
     0) AS VARCHAR(64))) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.outpatient_encounter oe
LEFT JOIN public.basedata_organization org
ON CAST(oe.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(oe.lake_del_flag,
     0) = 1
;
DELETE 
FROM public.BDI_QCTAG_INP_ENC t
USING tmp.tmp_bdi_qctag_inp_enc_del_key d
WHERE t.ENCOUNTER_ID = d.encounter_id
AND t.SYS_SOID = d.sys_soid
AND t.HOSP_SCOPE_SOID = d.hosp_scope_soid
;
DELETE 
FROM public.BDI_QCTAG_INP_ENC t
USING tmp.tmp_bdi_qctag_inp_enc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.BDI_QCTAG_INP_ENC
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
ADMITTED_AT,
DISCHARGED_AT,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ATND_DOC_ID,
ATND_DOC_NO,
ATND_DOC_NAME,
MAIN_DX_CODE,
MAIN_DX_NO,
MAIN_DX_NAME,
DISCHARGE_OUTCOME_CODE,
DISCHARGE_OUTCOME_NO,
DISCHARGE_OUTCOME_NAME,
SICH_FLAG,
MILD_SICH_FLAG,
TBI_FLAG,
SEVERE_TBI_FLAG,
ACI_FLAG,
ACI_FIRST_DIAG_FLAG,
CI_FLAG,
CTA_DONE_FLAG,
GCS_ASSESS_FLAG,
MRS_ASSESS_FLAG,
CVIMG_DONE_FLAG,
FOLLOWUP_6M_GOS_FLAG,
EMERG_ANTIHPN_FLAG,
ANTIHPN_EFFECTIVE_FLAG,
ICP_MONITOR_FLAG,
REHAB_FLAG,
FOLLOWUP_6M_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识 | 注释与示例：关联急诊入科患者表ET_IN_PATIENT主键ID字段
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码 | 术语或枚举：97746 | 注释与示例：138138:门诊,
    138139:急诊,
    138140:体检,
    145235:住院,
    145236:家床,
    138141:其他
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码 | 术语或枚举：1:门诊,
    2:急诊,
    3:体检,
    4:住院,
    10:临床试验
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识 | 注释与示例：关联PERSON表
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.ADMITTED_AT AS ADMITTED_AT,
     -- 入院时间
f.DISCHARGED_AT AS DISCHARGED_AT,
     -- 出院时间
f.STAT_DATE AS STAT_DATE,
     -- 统计日期 | 注释与示例：默认为出院时间
f.DEPT_ID AS DEPT_ID,
     -- 科室标识 | 注释与示例：关联字典表科室DICT_DEPT
f.DEPT_NO AS DEPT_NO,
     -- 科室编码 | 注释与示例：关联字典表科室DICT_DEPT
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ATND_DOC_ID AS ATND_DOC_ID,
     -- 主治医师标识 | 注释与示例：关联DICT_EMPLOYEE字典-员工代码
f.ATND_DOC_NO AS ATND_DOC_NO,
     -- 主治医师编码 | 注释与示例：关联DICT_EMPLOYEE字典-员工代码
f.ATND_DOC_NAME AS ATND_DOC_NAME,
     -- 主治医师名称
f.MAIN_DX_CODE AS MAIN_DX_CODE,
     -- 主诊断代码 | 注释与示例：关联字典-院内诊断DICT_DX
f.MAIN_DX_NO AS MAIN_DX_NO,
     -- 主诊断编码 | 注释与示例：关联字典-院内诊断DICT_DX
f.MAIN_DX_NAME AS MAIN_DX_NAME,
     -- 主诊断名称
f.DISCHARGE_OUTCOME_CODE AS DISCHARGE_OUTCOME_CODE,
     -- 出院情况代码 | 术语或枚举：64591(现场)/97767(国标) | 注释与示例：136571:死亡,
    64592:治愈,
    64593:好转,
    64594:稳定,
    136572:其他
f.DISCHARGE_OUTCOME_NO AS DISCHARGE_OUTCOME_NO,
     -- 出院情况编码
f.DISCHARGE_OUTCOME_NAME AS DISCHARGE_OUTCOME_NAME,
     -- 出院情况名称
f.SICH_FLAG AS SICH_FLAG,
     -- 自发性脑出血标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（主诊断ICD编码∈I61.x）否；TERM:诊断条件物化
f.MILD_SICH_FLAG AS MILD_SICH_FLAG,
     -- 轻中度自发性脑出血标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（GCS评分≥5分的自发性脑出血患者）否；需临床判断（基于GCS评分值）
f.TBI_FLAG AS TBI_FLAG,
     -- 急性颅脑创伤标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（主诊断ICD编码∈S06.x）否；TERM:诊断条件物化
f.SEVERE_TBI_FLAG AS SEVERE_TBI_FLAG,
     -- 急性重型颅脑创伤标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（GCS评分3～8分的急性颅脑创伤患者）否；需临床判断（基于GCS评分值）
f.ACI_FLAG AS ACI_FLAG,
     -- 急性脑梗死标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（主诊断ICD编码∈I63.x，首次确诊）否；TERM:诊断条件物化
f.ACI_FIRST_DIAG_FLAG AS ACI_FIRST_DIAG_FLAG,
     -- 急性脑梗死首次确诊标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（既往从未被确诊为急性脑梗死I63.x，本次新发诊断）否；需就诊历史回溯判定
f.CI_FLAG AS CI_FLAG,
     -- 脑梗死标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（主诊断ICD编码∈I63.x）否；TERM:诊断条件物化
f.CTA_DONE_FLAG AS CTA_DONE_FLAG,
     -- CTA检查完成标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（完成电子计算机断层扫描血管成像CTA检查）否；DICT:检查项目字典可判定
f.GCS_ASSESS_FLAG AS GCS_ASSESS_FLAG,
     -- GCS评估完成标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（完成格拉斯哥昏迷量表GCS评分，含入院和出院前评估）否；需临床判断
f.MRS_ASSESS_FLAG AS MRS_ASSESS_FLAG,
     -- mRS评估完成标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（完成改良Rankin量表mRS评估，含入院和出院前评估）否；需临床判断
f.CVIMG_DONE_FLAG AS CVIMG_DONE_FLAG,
     -- 脑血管影像学评估完成标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（完成头颅CTA或MRA）否；DICT:检查项目字典可判定
f.FOLLOWUP_6M_GOS_FLAG AS FOLLOWUP_6M_GOS_FLAG,
     -- 6个月随访GOS评估完成标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（6个月随访中完成格拉斯哥结果评估量表GOS评估）否；需跨系统关联
f.EMERG_ANTIHPN_FLAG AS EMERG_ANTIHPN_FLAG,
     -- 紧急降压治疗标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（收缩压150～220mmHg，脑出血后2h内开始连续静脉降压）否；需跨系统时间比对
f.ANTIHPN_EFFECTIVE_FLAG AS ANTIHPN_EFFECTIVE_FLAG,
     -- 紧急降压有效缓解标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（降压1h内SBP≤140mmHg并维持130～150mmHg）否；需多时点血压监测判定
f.ICP_MONITOR_FLAG AS ICP_MONITOR_FLAG,
     -- 有创ICP监测标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（行有创颅内压力ICP监测）否；需医嘱/监测记录判定
f.REHAB_FLAG AS REHAB_FLAG,
     -- 康复治疗标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（住院期间接受康复治疗）否；DICT:医嘱类型字典可判定
f.FOLLOWUP_6M_FLAG AS FOLLOWUP_6M_FLAG,
     -- 6个月随访完成标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（出院后完成6个月随访）否；需跨系统关联（随访系统）
f.DEATH_FLAG AS DEATH_FLAG,
     -- 住院死亡标志 | 术语或枚举：98175:是,
    98176:否 | 注释与示例：是:（出院方式为死亡）否；DICT:出院方式∈{死亡}
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态 | 术语或枚举：1:启用；2:停用
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识 | 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码 | 注释与示例：填写业务活动发生院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID | 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID | 注释与示例：填写业务数据所属院区或医疗机构,
    能区分院区填院区，不能区分填医疗机构ID。
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID | 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC AS IS_SYNC,
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 来源表创建时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地入湖时间
FROM tmp.tmp_bdi_qctag_inp_enc_99_final f
;
```

