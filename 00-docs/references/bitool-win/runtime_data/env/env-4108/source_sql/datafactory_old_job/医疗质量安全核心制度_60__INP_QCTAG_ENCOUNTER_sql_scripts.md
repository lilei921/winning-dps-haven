# 作业: 医疗质量安全核心制度_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job503468047248910345 - INP_QCTAG_ENCOUNTER_60)

目标表：PUBLIC.INP_QCTAG_ENCOUNTER


```sql
-- ============================================================
-- INP_QCTAG_ENCOUNTER 医疗质量安全核心制度 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_ENCOUNTER
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径: 标签逻辑逐条对应《01 质量指标核查协作_医疗质量安全核心制度ODS_SQL补全.xlsx》[医疗质量安全核心制度]![ODS_SQL]。
-- 指标口径: IP_WDT_TNO_PAT_CNT_48H、IP_WDT_ORD_PAT_CNT_8H、IP_WDR_VST_PAT_CNT_NORM、SUR_IOP_OPR_PAT_CNT_UNPLAN、
--           IP_WDO_DIS_PAT_CNT_SUR_NL1、IP_WDO_DIS_PAT_CNT_REPLAN、QC_NQI_MON_PAT_CNT_REPLAN_DIFF、QC_NQI_MON_PAT_CNT_REPLAN_DIFFREC、
--           QC_NQI_MON_PAT_CNT_HICOST_DIFF、IP_WDO_DIS_PAT_CNT_HICOST、QC_NQI_MON_PAT_CNT_DTH5D、IP_WDO_DTH_PAT_CNT、
--           QC_NQI_MON_PAT_CNT_DTH_ADMIN、IP_WDO_DTH_PAT_CNT_DISP、QC_NQI_MON_PAT_CNT_DTH_CHIEF、MR_MRA_RPT_RPTD_CNT_DTH、
--           SUR_IOP_OPR_PAT_CNT_LV3_COMP、SUR_IOP_OPR_PAT_CNT_LV4_COMP、TRN_BTU_TRT_PAT_CNT_IOP、
--           EM_IHR_RSC_PAT_CNT、EM_IHR_RSC_PAT_CNT_SUCC。
-- 业务源表: ods_win60.inpatient_encounter、inpatient_record、inpat_admitted、inpat_transfer、inp_cli_order、inp_cli_order_item、
--           inpatient_bill、inp_emr_mahp、inp_emr_mahp_diag、inp_emr_mahp_surgery、inp_emr_ex_info、inp_emr_section_data_element、
--           mahp_dmts_main、mahp_dmts_clinical_operation、mahp_dmts_icd_diagnosis、maupld_result、inpatient_emr_set、
--           inpatient_emr_content、mras_business_diffi_emr、mras_business_death、inpat_encounter_newborn、organization。
-- 时间口径: 入院取 first_admitted_to_ward_at，出院取 discharged_from_hospital_at；抵达病区取 inpat_admitted 入区登记最早 operated_at；
--           转科取 inpat_transfer.inpat_transfer_at；医嘱时限取 prescribed_at；死亡取病案首页 death_at 回退 discharged_time、out_hosp_dtime。
-- 目标表契约: 以 HOSPITAL_HDW_GA2604.public.inp_qctag_enconter 实库 113 列为准，本脚本写入其中有口径证据的 94 列。
-- 未写入列（指标清单与 ODS_SQL 均无口径，实库现有数据亦全为空值）共 19 列，见同目录覆盖说明缺口章节：
--   oper_sched_flag、sur_d0_death_flag、post24h_death_flag、post48h_death_flag、low_risk_disease_flag、clinical_pathway_flag、
--   tcm_main_treat_flag、critical_care_flag、critically_ill_days、auto_disch_flag、cure_flag、improve_flag、
--   single_disease_flag、single_disease_no、single_disease_name、admitted_path_code、admitted_path_no、
--   admitted_path_name、iv_comply_flag。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_99_final;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_21_hqms;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_20_readmit;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_19_newborn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_18_mras;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_17_unplan_op;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_16_emr_txt;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_15_disc_wd;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_14_emr_sup;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13_mahp_ex;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_12_mahp;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_11_dx_compl;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_10_surg_lvl;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_09_surg;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_08_surg_seq;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_07_cost;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_06_nurse;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_05_nurse_rn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_04_order;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_03_transfer;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_02_arrive;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_01_base;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_main;
CREATE TABLE tmp.tmp_inp_qctag_encounter_main
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric,
SOURCE_HOSPITAL_SOID numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_main
(
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
SOURCE_HOSPITAL_SOID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_admitted ia
ON ie.encounter_id = ia.encounter_id
AND ie.hospital_soid = ia.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ia.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_transfer tr
ON ie.encounter_id = tr.encounter_id
AND ie.hospital_soid = tr.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
tr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order oc
ON ie.encounter_id = oc.encounter_id
AND ie.hospital_soid = oc.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oci
ON oc.cli_order_id = oci.cli_order_id
AND oc.hospital_soid = oci.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
oc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oci.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill ib
ON ie.encounter_id = ib.encounter_id
AND ie.hospital_soid = ib.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ib.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_emr_mahp_surgery sur
ON ie.encounter_id = sur.encounter_id
AND ie.hospital_soid = sur.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
sur.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main mdm
ON ie.encounter_id = mdm.encounter_id
AND ie.hospital_soid = mdm.hospital_soid
INNER JOIN ods_win60.mahp_dmts_clinical_operation mdco
ON mdm.mahp_dmts_id = mdco.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mdm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mdco.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main mdm2
ON ie.encounter_id = mdm2.encounter_id
AND ie.hospital_soid = mdm2.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis mdic
ON mdm2.mahp_dmts_id = mdic.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mdm2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mdic.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_emr_mahp mahp
ON ie.encounter_id = mahp.encounter_id
AND ie.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_diag mahpdg
ON mahp.inp_emr_mahp_id = mahpdg.inp_emr_mahp_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mahpdg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_emr_ex_info exi
ON ie.encounter_id = exi.encounter_id
AND ie.hospital_soid = exi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
exi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es0
ON ie.encounter_id = es0.encounter_id
AND ie.hospital_soid = es0.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec0
ON es0.inp_emr_set_id = ec0.inp_emr_set_id
AND es0.hospital_soid = ec0.hospital_soid
INNER JOIN ods_win60.inp_emr_section_data_element de0
ON ie.encounter_id = de0.encounter_id
AND ie.hospital_soid = de0.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
es0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ec0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR de0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mras_business_diffi_emr mde0
ON ie.encounter_id = mde0.encounter_id
AND ie.hospital_soid = mde0.hospital_soid
INNER JOIN ods_win60.mras_business_death mbd0
ON ie.encounter_id = mbd0.encounter_id
AND ie.hospital_soid = mbd0.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mde0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mbd0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_encounter_newborn nw0
ON ie.encounter_id = nw0.mother_encounter_id
AND ie.hospital_soid = nw0.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
nw0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main mdm3
ON ie.encounter_id = mdm3.encounter_id
AND ie.hospital_soid = mdm3.hospital_soid
INNER JOIN ods_win60.maupld_result mur
ON mdm3.mahp_dmts_id = mur.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mdm3.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mur.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_inp_qctag_encounter_main_key
ON tmp.tmp_inp_qctag_encounter_main (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_01_base
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ADM_DEPT_ID varchar(64),
ADM_DEPT_NO varchar(32),
ADM_DEPT_NAME varchar(64),
ADM_WARD_ID varchar(64),
ADM_WARD_NO varchar(32),
ADM_WARD_NAME varchar(64),
DISCH_DEPT_ID varchar(64),
DISCH_DEPT_NO varchar(32),
DISCH_DEPT_NAME varchar(64),
DISCH_WARD_ID varchar(64),
DISCH_WARD_NO varchar(32),
DISCH_WARD_NAME varchar(64),
EICU_DISCH_FLAG varchar(8),
PED_DEPT_FLAG varchar(8),
ADMIT_AT timestamp,
ORD_ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
MAHP_UPLOAD_AT timestamp,
HQMS_FEED_AT timestamp,
CASE_NO varchar(32),
IRREV_DISCH_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
SYS_DATA_SOURCE varchar(32),
IS_SYNC varchar(8),
LOCAL_CREATED_AT timestamp,
LOCAL_MODIFIED_AT timestamp,
SOURCE_TABLE_CREATED_AT varchar(64),
LOCAL_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_01_base
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADM_DEPT_ID,
ADM_DEPT_NO,
ADM_DEPT_NAME,
ADM_WARD_ID,
ADM_WARD_NO,
ADM_WARD_NAME,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
DISCH_WARD_ID,
DISCH_WARD_NO,
DISCH_WARD_NAME,
EICU_DISCH_FLAG,
PED_DEPT_FLAG,
ADMIT_AT,
ORD_ADMIT_AT,
DISCHARGE_AT,
MAHP_UPLOAD_AT,
HQMS_FEED_AT,
CASE_NO,
IRREV_DISCH_FLAG,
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
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
encounter_type_vs.value_no AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
encounter_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
CAST(COALESCE(ir.person_id,
     ie.person_id) AS VARCHAR) AS PERSON_ID,
     -- 患者ID
COALESCE(ir.full_name,
     ie.full_name) AS FULL_NAME,
     -- 患者姓名
CAST(COALESCE(ir.birth_date,
     ie.birth_date) AS DATE) AS BIRTH_DATE,
     -- 出生日期
CAST(COALESCE(ir.gender_code,
     ie.gender_code) AS VARCHAR) AS GENDER_CODE,
     -- 性别代码
gender_vs.value_no AS GENDER_NO,
     -- 性别编号
gender_vs.value_desc AS GENDER_NAME,
     -- 性别名称
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
     -- 科室ID
ie.current_dept_no AS DEPT_NO,
     -- 科室编号
ie.current_dept_name AS DEPT_NAME,
     -- 科室名称
CAST(ie.adm_dept_id AS VARCHAR) AS ADM_DEPT_ID,
     -- 入院科室ID
adm_dept_org.org_no AS ADM_DEPT_NO,
     -- 入院科室编号
adm_dept_org.org_name AS ADM_DEPT_NAME,
     -- 入院科室名称
CAST(ie.adm_ward_id AS VARCHAR) AS ADM_WARD_ID,
     -- 入院病区ID
adm_ward_org.org_no AS ADM_WARD_NO,
     -- 入院病区编号
adm_ward_org.org_name AS ADM_WARD_NAME,
     -- 入院病区名称
CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
     -- 出院科室ID取离院时点科室
ie.current_dept_no AS DISCH_DEPT_NO,
     -- 出院科室编号
ie.current_dept_name AS DISCH_DEPT_NAME,
     -- 出院科室名称
CAST(ie.current_ward_id AS VARCHAR) AS DISCH_WARD_ID,
     -- 出院病区ID取离院时点病区
ie.current_ward_no AS DISCH_WARD_NO,
     -- 出院病区编号
ie.current_ward_name AS DISCH_WARD_NAME,
     -- 出院病区名称
CASE
WHEN COALESCE(adm_dept_org.org_name,
     '') LIKE '%急诊ICU%'
OR COALESCE(adm_dept_org.org_name,
     '') LIKE '%EICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%急诊ICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%EICU%'
THEN '98175' 
ELSE '98176'
END AS EICU_DISCH_FLAG,
     -- 急诊ICU出院标志按科室名称识别
CASE
WHEN COALESCE(adm_dept_org.org_name,
     '') LIKE '%儿科%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%儿科%'
THEN '98175' 
ELSE '98176'
END AS PED_DEPT_FLAG,
     -- 儿科科室标志按科室名称识别
ie.first_admitted_to_ward_at AS ADMIT_AT,
     -- 入院时间取首次入区时间
COALESCE(ie.admitted_at,
     ie.inpat_registered_at) AS ORD_ADMIT_AT,
     -- 医嘱时限判定用入院时间
ie.discharged_from_hospital_at AS DISCHARGE_AT,
     -- 出院时间取离院时间
ie.identity_review_at AS MAHP_UPLOAD_AT,
     -- 病案审核时间替代病案首页上传时间
ie.medical_record_archived_at AS HQMS_FEED_AT,
     -- 病案归档时间替代HQMS反馈时间
COALESCE(ir.case_no,
     ie.case_no,
     ie.imrn) AS CASE_NO,
     -- 病案号
CASE
WHEN COALESCE(discharge_vs.value_desc,
     '') LIKE '%死亡%'
OR COALESCE(discharge_vs.value_desc,
     '') LIKE '%非医嘱%'
OR COALESCE(discharge_vs.value_desc,
     '') LIKE '%自动出院%'
THEN '98175' 
ELSE '98176'
END AS IRREV_DISCH_FLAG,
     -- 非医嘱离院或不可逆转归标志
status_vs.value_desc AS CURRENT_STATUS,
     -- 当前状态
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
     -- 源院区ID
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
     -- 源院区编号
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 机构SOID
m.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区SOID
m.SYS_SOID AS SYS_SOID,
     -- 系统SOID
CAST(COALESCE(ie.lake_del_flag,
     ie.is_del,
     0) AS SMALLINT) AS IS_DEL,
     -- 删除标志
ie.created_at AS CREATED_AT,
     -- 创建时间
ie.modified_at AS MODIFIED_AT,
     -- 修改时间
'WIN60' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 同步标志
Clock_Timestamp() AS LOCAL_CREATED_AT,
     -- 本地创建时间
Clock_Timestamp() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
     -- 源表时间取住院就诊增量时间
CAST(Clock_Timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
AND ir.is_del = 0
LEFT JOIN ods_win60.organization adm_dept_org
ON ie.adm_dept_id = adm_dept_org.org_id
LEFT JOIN ods_win60.organization adm_ward_org
ON ie.adm_ward_id = adm_ward_org.org_id
LEFT JOIN public.value_set encounter_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set discharge_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = discharge_vs.value_id
LEFT JOIN public.value_set status_vs
ON CAST(ie.inpatient_status AS VARCHAR) = status_vs.value_id
WHERE
COALESCE(ie.is_del,
     0) = 0;
CREATE INDEX idx_tmp_inp_qctag_encounter_01_key
ON tmp.tmp_inp_qctag_encounter_01_base (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_02_arrive
(
ENCOUNTER_ID varchar(64),
ARRIVE_AT timestamp
);
INSERT INTO tmp.tmp_inp_qctag_encounter_02_arrive
(
ENCOUNTER_ID,
ARRIVE_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
COALESCE(
MIN(
CASE 
WHEN ia.inpat_admitted_oper_type_code = 3 
AND ia.operated_at IS NOT NULL 
THEN ia.operated_at 
END),
MIN(ie.first_admitted_to_ward_at)
) AS ARRIVE_AT -- 抵达病区时间取入区登记最早操作时间
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpat_admitted ia
ON ie.encounter_id = ia.encounter_id
AND ie.hospital_soid = ia.hospital_soid
AND ia.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_02_key
ON tmp.tmp_inp_qctag_encounter_02_arrive (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_03_transfer
(
ENCOUNTER_ID varchar(64),
FIRST_TRANS_AT timestamp,
INP_48H_TRANS_FLAG varchar(8),
ICU_TRANS_FLAG varchar(8),
ICU_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_03_transfer
(
ENCOUNTER_ID,
FIRST_TRANS_AT,
INP_48H_TRANS_FLAG,
ICU_TRANS_FLAG,
ICU_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
MIN(
CASE 
WHEN tr.inpat_transfer_at IS NOT NULL 
AND COALESCE(tr.destination_rejected_by,
     0) = 0 
THEN tr.inpat_transfer_at 
END) AS FIRST_TRANS_AT,
     -- 首次转科时间取有效流转最早时间
CASE
WHEN MAX(
CASE
WHEN tr.inpat_transfer_at IS NOT NULL
AND COALESCE(tr.destination_rejected_by,
     0) = 0
AND COALESCE(tr.origin_dept_id,
     -1) <> COALESCE(tr.destination_dept_id,
     -2)
AND COALESCE(tr_org_from.org_name,
     '') NOT LIKE '%ICU%'
AND COALESCE(tr_org_from.org_name,
     '') NOT LIKE '%重症%'
AND COALESCE(tr_org_to.org_name,
     '') NOT LIKE '%ICU%'
AND COALESCE(tr_org_to.org_name,
     '') NOT LIKE '%重症%'
AND ar.ARRIVE_AT IS NOT NULL
AND tr.inpat_transfer_at >= ar.ARRIVE_AT
AND tr.inpat_transfer_at <= ar.ARRIVE_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS INP_48H_TRANS_FLAG,
     -- 入院48小时内转科标志排除ICU转科
CASE
WHEN MAX(
CASE
WHEN tr.inpat_transfer_at IS NOT NULL
AND COALESCE(tr.destination_rejected_by,
     0) = 0
AND (COALESCE(tr_org_to.org_name,
     '') LIKE '%ICU%' 
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%重症%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS ICU_TRANS_FLAG,
     -- ICU转科标志取转入科室为ICU
CASE
WHEN MAX(
CASE
WHEN (tr.inpat_transfer_at IS NOT NULL
AND (COALESCE(tr_org_from.org_name,
     '') LIKE '%ICU%'
OR COALESCE(tr_org_from.org_name,
     '') LIKE '%重症%'
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%ICU%'
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%重症%'))
OR COALESCE(ie.current_dept_name,
     '') LIKE '%ICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%重症%'
OR COALESCE(ie.current_ward_name,
     '') LIKE '%ICU%'
OR COALESCE(ie.current_ward_name,
     '') LIKE '%重症%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS ICU_FLAG -- ICU入住标志含转科与当前科室病区
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpat_transfer tr
ON ie.encounter_id = tr.encounter_id
AND ie.hospital_soid = tr.hospital_soid
AND tr.is_del = 0
LEFT JOIN ods_win60.organization tr_org_from
ON tr.origin_dept_id = tr_org_from.org_id
LEFT JOIN ods_win60.organization tr_org_to
ON tr.destination_dept_id = tr_org_to.org_id
LEFT JOIN tmp.tmp_inp_qctag_encounter_02_arrive ar
ON m.ENCOUNTER_ID = ar.ENCOUNTER_ID
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_03_key
ON tmp.tmp_inp_qctag_encounter_03_transfer (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_04_order
(
ENCOUNTER_ID varchar(64),
FIRST_EXAM_THER_AT timestamp,
INP_8H_ORD_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_04_order
(
ENCOUNTER_ID,
FIRST_EXAM_THER_AT,
INP_8H_ORD_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
MIN(
CASE 
WHEN oci.cs_type_code IN (98078,
     98098) 
AND oc.prescribed_at IS NOT NULL 
THEN oc.prescribed_at 
END) AS FIRST_EXAM_THER_AT,
     -- 首次检查或治疗医嘱时间
CASE
WHEN MIN(
CASE 
WHEN oci.cs_type_code IN (98078,
     98098) 
AND oc.prescribed_at IS NOT NULL 
THEN oc.prescribed_at 
END) IS NOT NULL
AND MIN(COALESCE(ie.admitted_at,
     ie.inpat_registered_at)) IS NOT NULL
AND MIN(
CASE
WHEN oci.cs_type_code IN (98078,
     98098)
AND oc.prescribed_at >= COALESCE(ie.admitted_at,
     ie.inpat_registered_at)
THEN oc.prescribed_at
END) <= MIN(COALESCE(ie.admitted_at,
     ie.inpat_registered_at)) + INTERVAL '8 hours'
THEN '98175' 
ELSE '98176'
END AS INP_8H_ORD_FLAG -- 入院8小时内检查或治疗医嘱标志
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inp_cli_order oc
ON ie.encounter_id = oc.encounter_id
AND ie.hospital_soid = oc.hospital_soid
AND oc.is_del = 0
LEFT JOIN ods_win60.inp_cli_order_item oci
ON oc.cli_order_id = oci.cli_order_id
AND oc.hospital_soid = oci.hospital_soid
AND oci.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_04_key
ON tmp.tmp_inp_qctag_encounter_04_order (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_05_nurse_rn
(
ENCOUNTER_ID varchar(64),
NURSING_GRADE_CODE varchar(64),
NURSING_GRADE_NO varchar(32),
NURSING_GRADE_NAME varchar(64),
NURSING_CONTENT varchar(1024),
NURSE_RN numeric
);
INSERT INTO tmp.tmp_inp_qctag_encounter_05_nurse_rn
(
ENCOUNTER_ID,
NURSING_GRADE_CODE,
NURSING_GRADE_NO,
NURSING_GRADE_NAME,
NURSING_CONTENT,
NURSE_RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(oci.cs_id AS VARCHAR) AS NURSING_GRADE_CODE,
     -- 护理级别代码取医嘱项目标识
oci.cs_no AS NURSING_GRADE_NO,
     -- 护理级别编号
SUBSTRING(COALESCE(oci.cs_name,
     oci.order_item_content),
     1,
     64) AS NURSING_GRADE_NAME,
     -- 护理级别名称
oci.order_item_content AS NURSING_CONTENT,
     -- 护理级别医嘱内容
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY oc.prescribed_at DESC,
     oc.cli_order_id DESC,
     oci.cli_order_item_id DESC) AS NURSE_RN -- 出院前最后一条护理级别医嘱序号
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order oc
ON ie.encounter_id = oc.encounter_id
AND ie.hospital_soid = oc.hospital_soid
AND oc.is_del = 0
INNER JOIN ods_win60.inp_cli_order_item oci
ON oc.cli_order_id = oci.cli_order_id
AND oc.hospital_soid = oci.hospital_soid
AND oci.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
AND oc.prescribed_at IS NOT NULL
AND oc.prescribed_at <= COALESCE(ie.discharged_from_hospital_at,
     Clock_Timestamp())
AND COALESCE(oci.order_item_content,
     '') LIKE '%级护理%';
CREATE INDEX idx_tmp_inp_qctag_encounter_05_key
ON tmp.tmp_inp_qctag_encounter_05_nurse_rn (ENCOUNTER_ID,
     NURSE_RN);
CREATE TABLE tmp.tmp_inp_qctag_encounter_06_nurse
(
ENCOUNTER_ID varchar(64),
NURSING_GRADE_CODE varchar(64),
NURSING_GRADE_NO varchar(32),
NURSING_GRADE_NAME varchar(64),
DISCH_NUR_LV1_SPEC_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_06_nurse
(
ENCOUNTER_ID,
NURSING_GRADE_CODE,
NURSING_GRADE_NO,
NURSING_GRADE_NAME,
DISCH_NUR_LV1_SPEC_FLAG
)
SELECT
nr.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
nr.NURSING_GRADE_CODE AS NURSING_GRADE_CODE,
     -- 护理级别代码
nr.NURSING_GRADE_NO AS NURSING_GRADE_NO,
     -- 护理级别编号
nr.NURSING_GRADE_NAME AS NURSING_GRADE_NAME,
     -- 护理级别名称
CASE
WHEN COALESCE(nr.NURSING_CONTENT,
     '') LIKE '%特级%'
OR COALESCE(nr.NURSING_CONTENT,
     '') LIKE '%一级%'
THEN '98175' 
ELSE '98176'
END AS DISCH_NUR_LV1_SPEC_FLAG -- 出院时特级或一级护理标志
FROM tmp.tmp_inp_qctag_encounter_05_nurse_rn nr
WHERE
nr.NURSE_RN = 1;
CREATE INDEX idx_tmp_inp_qctag_encounter_06_key
ON tmp.tmp_inp_qctag_encounter_06_nurse (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_07_cost
(
ENCOUNTER_ID varchar(64),
TOTAL_COST numeric(19,
    4),
HIGH_ABN_COST_PAT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_07_cost
(
ENCOUNTER_ID,
TOTAL_COST,
HIGH_ABN_COST_PAT_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
COALESCE(SUM(COALESCE(ib.aggregate_amount,
     0)),
     0) AS TOTAL_COST,
     -- 住院账单费用合计
CASE
WHEN COALESCE(SUM(COALESCE(ib.aggregate_amount,
     0)),
     0) > 200000
THEN '98175' 
ELSE '98176'
END AS HIGH_ABN_COST_PAT_FLAG -- 高额异常费用患者标志按20万元阈值
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.inpatient_bill ib
ON m.ENCOUNTER_ID_NUM = ib.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ib.hospital_soid
AND ib.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_07_key
ON tmp.tmp_inp_qctag_encounter_07_cost (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_08_surg_seq
(
ENCOUNTER_ID varchar(64),
SURGERY_ID numeric,
SURGERY_AT timestamp,
SURGERY_NAME varchar(512),
PREV_SURGERY_AT timestamp,
SURG_SEQ numeric
);
INSERT INTO tmp.tmp_inp_qctag_encounter_08_surg_seq
(
ENCOUNTER_ID,
SURGERY_ID,
SURGERY_AT,
SURGERY_NAME,
PREV_SURGERY_AT,
SURG_SEQ
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
sur.inp_emr_mahp_surgery_id AS SURGERY_ID,
     -- 病案首页手术ID
sur.surgery_date AS SURGERY_AT,
     -- 手术日期
sur.surgery_name AS SURGERY_NAME,
     -- 手术名称
LAG(sur.surgery_date) OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY sur.surgery_date NULLS LAST,
     sur.seq_no NULLS LAST,
     sur.inp_emr_mahp_surgery_id) AS PREV_SURGERY_AT,
     -- 同次住院前一次手术日期
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY sur.surgery_date NULLS LAST,
     sur.seq_no NULLS LAST,
     sur.inp_emr_mahp_surgery_id) AS SURG_SEQ -- 手术序号
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery sur
ON ie.encounter_id = sur.encounter_id
AND ie.hospital_soid = sur.hospital_soid
AND sur.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0;
CREATE INDEX idx_tmp_inp_qctag_encounter_08_key
ON tmp.tmp_inp_qctag_encounter_08_surg_seq (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_09_surg
(
ENCOUNTER_ID varchar(64),
SURGERY_FLAG varchar(8),
FIRST_SURGERY_AT timestamp,
LAST_SURGERY_AT timestamp,
UNPLAN_REOP_FLAG varchar(8),
UNPLAN_REOP48H_FLAG varchar(8),
UNPLAN_REOP31D_FLAG varchar(8),
AIRT_SURG_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_09_surg
(
ENCOUNTER_ID,
SURGERY_FLAG,
FIRST_SURGERY_AT,
LAST_SURGERY_AT,
UNPLAN_REOP_FLAG,
UNPLAN_REOP48H_FLAG,
UNPLAN_REOP31D_FLAG,
AIRT_SURG_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE 
WHEN COUNT(ss.SURGERY_ID) > 0 
THEN '98175' 
ELSE '98176' 
END AS SURGERY_FLAG,
     -- 手术患者标志
MIN(ss.SURGERY_AT) AS FIRST_SURGERY_AT,
     -- 首次手术时间
MAX(ss.SURGERY_AT) AS LAST_SURGERY_AT,
     -- 末次手术时间
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '31 days'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP_FLAG,
     -- 非计划再次手术标志
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP48H_FLAG,
     -- 48小时内非计划再次手术标志
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '31 days'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP31D_FLAG,
     -- 31天内非计划再次手术标志
CASE
WHEN MAX(
CASE
WHEN COALESCE(ss.SURGERY_NAME,
     '') LIKE '%气管插管%'
OR COALESCE(ss.SURGERY_NAME,
     '') LIKE '%气管切开%'
OR COALESCE(ss.SURGERY_NAME,
     '') LIKE '%人工气道%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS AIRT_SURG_FLAG -- 人工气道相关手术标志
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN tmp.tmp_inp_qctag_encounter_08_surg_seq ss
ON m.ENCOUNTER_ID = ss.ENCOUNTER_ID
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_09_key
ON tmp.tmp_inp_qctag_encounter_09_surg (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_10_surg_lvl
(
ENCOUNTER_ID varchar(64),
OPER_L3_FLAG varchar(8),
OPER_L4_FLAG varchar(8),
INTRAOP_TRANS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_10_surg_lvl
(
ENCOUNTER_ID,
OPER_L3_FLAG,
OPER_L4_FLAG,
INTRAOP_TRANS_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN mdco.operation_grade_code = 136618
OR COALESCE(mdco.operation_grade_name,
     '') LIKE '%三级%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS OPER_L3_FLAG,
     -- 三级手术标志
CASE
WHEN MAX(
CASE
WHEN mdco.operation_grade_code = 136619
OR COALESCE(mdco.operation_grade_name,
     '') LIKE '%四级%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS OPER_L4_FLAG,
     -- 四级手术标志
CASE
WHEN MAX(
CASE
WHEN COALESCE(mdco.intra_blood_flag,
     0) = 98175
OR COALESCE(mdco.intra_blood_transfusion_name,
     '') <> ''
OR (
CASE 
WHEN COALESCE(mdco.intra_blood_transfusion_vol,
     '') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(mdco.intra_blood_transfusion_vol AS NUMERIC) 
ELSE 0 
END) > 0
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS INTRAOP_TRANS_FLAG -- 术中输血标志
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.mahp_dmts_clinical_operation mdco
ON mdm.mahp_dmts_id = mdco.mahp_dmts_id
AND mdco.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_10_key
ON tmp.tmp_inp_qctag_encounter_10_surg_lvl (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_11_dx_compl
(
ENCOUNTER_ID varchar(64),
COMPL_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_11_dx_compl
(
ENCOUNTER_ID,
COMPL_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN mdic.mahp_dmts_icd_diagnosis_id IS NOT NULL
AND COALESCE(mdic.admission_condition_name,
     '') = '无'
AND (mdic.diagnosis_no LIKE 'T8%'
OR mdic.diagnosis_no LIKE 'I26%'
OR mdic.diagnosis_no LIKE 'J95%'
OR mdic.diagnosis_no LIKE 'K91%'
OR mdic.diagnosis_no LIKE 'N99%'
OR mdic.diagnosis_no LIKE 'G97%'
OR mdic.diagnosis_no LIKE 'M96%'
OR mdic.diagnosis_no LIKE 'I80%'
OR COALESCE(mdic.diagnosis_name,
     '') LIKE '%术后%'
OR COALESCE(mdic.diagnosis_name,
     '') LIKE '%并发症%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS COMPL_FLAG -- 并发症诊断标志取入院情况为无的并发症诊断
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.mahp_dmts_icd_diagnosis mdic
ON mdm.mahp_dmts_id = mdic.mahp_dmts_id
AND mdic.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_11_key
ON tmp.tmp_inp_qctag_encounter_11_dx_compl (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_12_mahp
(
ENCOUNTER_ID varchar(64),
DEATH_FLAG varchar(8),
DEATH_AT timestamp,
ACTUAL_INPAT_DAYS numeric
);
INSERT INTO tmp.tmp_inp_qctag_encounter_12_mahp
(
ENCOUNTER_ID,
DEATH_FLAG,
DEATH_AT,
ACTUAL_INPAT_DAYS
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN mahp.death_at IS NOT NULL
OR COALESCE(mahp.discharge_name,
     '') LIKE '%死亡%'
OR COALESCE(mahpdg.discharge_condition_name,
     '') LIKE '%死亡%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS DEATH_FLAG,
     -- 死亡标志取病案首页死亡时间与离院方式及出院情况
MAX(COALESCE(mahp.death_at,
     mahp.discharged_time,
     mahp.out_hosp_dtime)) AS DEATH_AT,
     -- 死亡时间
MAX(mahp.actual_inpat_days) AS ACTUAL_INPAT_DAYS -- 病案首页实际住院天数
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.inp_emr_mahp mahp
ON m.ENCOUNTER_ID_NUM = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
AND mahp.is_del = 0
LEFT JOIN ods_win60.inp_emr_mahp_diag mahpdg
ON mahp.inp_emr_mahp_id = mahpdg.inp_emr_mahp_id
AND mahpdg.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_12_key
ON tmp.tmp_inp_qctag_encounter_12_mahp (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_13_mahp_ex
(
ENCOUNTER_ID varchar(64),
TRANS_EX_FLAG varchar(8),
AUTOTRANS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_13_mahp_ex
(
ENCOUNTER_ID,
TRANS_EX_FLAG,
AUTOTRANS_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN COALESCE(SUM(COALESCE(exi.bld_tran_vol_rbc,
     0)
+ COALESCE(exi.bld_tran_vol_plas,
     0)
+ COALESCE(exi.bld_tran_vol_plat,
     0)
+ COALESCE(exi.whole_blood_trans_vol,
     0)
+ COALESCE(exi.else_blood_trans_vol,
     0)
+ COALESCE(exi.auto_blood_trans_vol,
     0)),
     0) > 0
THEN '98175' 
ELSE '98176'
END AS TRANS_EX_FLAG,
     -- 病案首页输血或用血标志
CASE
WHEN COALESCE(SUM(COALESCE(exi.auto_blood_trans_vol,
     0)),
     0) > 0
THEN '98175' 
ELSE '98176'
END AS AUTOTRANS_FLAG -- 自体输血标志取自体输血量
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.inp_emr_ex_info exi
ON m.ENCOUNTER_ID_NUM = exi.encounter_id
AND m.SOURCE_HOSPITAL_SOID = exi.hospital_soid
AND exi.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_13_key
ON tmp.tmp_inp_qctag_encounter_13_mahp_ex (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn
(
ENCOUNTER_ID varchar(64),
EMERGENCY_COUNT numeric,
EMERGENCY_SUCCESS_COUNT numeric,
EX_RN numeric
);
INSERT INTO tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn
(
ENCOUNTER_ID,
EMERGENCY_COUNT,
EMERGENCY_SUCCESS_COUNT,
EX_RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
exi.emergency_count AS EMERGENCY_COUNT,
     -- 病案首页附页抢救次数
exi.emergency_success_count AS EMERGENCY_SUCCESS_COUNT,
     -- 病案首页附页抢救成功次数
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY exi.filled_in_at DESC NULLS LAST,
     exi.modified_at DESC NULLS LAST,
     exi.inp_emr_ex_info_id DESC) AS EX_RN -- 附页记录序号取最新一条
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_ex_info exi
ON ie.encounter_id = exi.encounter_id
AND ie.hospital_soid = exi.hospital_soid
AND exi.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0;
CREATE INDEX idx_tmp_inp_qctag_encounter_13a_key
ON tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn (ENCOUNTER_ID,
     EX_RN);
CREATE TABLE tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last
(
ENCOUNTER_ID varchar(64),
EMERG_TOTAL_CNT smallint,
EMERG_SUCC_CNT smallint
);
INSERT INTO tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last
(
ENCOUNTER_ID,
EMERG_TOTAL_CNT,
EMERG_SUCC_CNT
)
SELECT
rn.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(COALESCE(rn.EMERGENCY_COUNT,
     0) AS SMALLINT) AS EMERG_TOTAL_CNT,
     -- 抢救总次数取附页最新一条
CAST(COALESCE(rn.EMERGENCY_SUCCESS_COUNT,
     0) AS SMALLINT) AS EMERG_SUCC_CNT -- 抢救成功次数取附页最新一条
FROM tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn rn
WHERE
rn.EX_RN = 1;
CREATE INDEX idx_tmp_inp_qctag_encounter_13b_key
ON tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_14_emr_sup
(
ENCOUNTER_ID varchar(64),
SUP_DOC_ROUND_STD_FLAG varchar(8),
MED_DISPUTE_FLAG varchar(8),
DISC_AT timestamp
);
INSERT INTO tmp.tmp_inp_qctag_encounter_14_emr_sup
(
ENCOUNTER_ID,
SUP_DOC_ROUND_STD_FLAG,
MED_DISPUTE_FLAG,
DISC_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN (COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%查房%')
AND (COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%上级%'
OR COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%主任%'
OR COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%主治%')
AND es.emr_set_submit_at IS NOT NULL
AND es.first_emr_set_submit_at IS NOT NULL
AND es.first_emr_set_submit_at <= b.ORD_ADMIT_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS SUP_DOC_ROUND_STD_FLAG,
     -- 上级医师查房记录规范完整标志
CASE
WHEN MAX(
CASE
WHEN COALESCE(ie.medical_record_sealed_flag,
     0) = 1
OR COALESCE(es.sealed_status,
     0) <> 0
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS MED_DISPUTE_FLAG,
     -- 医疗纠纷标志取病历封存状态
MIN(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%死亡%'
AND COALESCE(es.inp_emr_set_title,
     '') LIKE '%讨论%'
AND COALESCE(es.first_emr_set_submit_at,
     es.emr_set_submit_at) IS NOT NULL
THEN COALESCE(es.first_emr_set_submit_at,
     es.emr_set_submit_at)
END) AS DISC_AT -- 死亡讨论记录提交时间
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_inp_qctag_encounter_01_base b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
b.ORD_ADMIT_AT;
CREATE INDEX idx_tmp_inp_qctag_encounter_14_key
ON tmp.tmp_inp_qctag_encounter_14_emr_sup (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_15_disc_wd
(
ENCOUNTER_ID varchar(64),
N_DAYS numeric,
Q_WEEKS numeric,
R_DAYS numeric,
S_DOW numeric
);
INSERT INTO tmp.tmp_inp_qctag_encounter_15_disc_wd
(
ENCOUNTER_ID,
N_DAYS,
Q_WEEKS,
R_DAYS,
S_DOW
)
SELECT
es.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE) AS NUMERIC) AS N_DAYS,
     -- 死亡到讨论的自然日数
CAST((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE)) / 7 AS NUMERIC) AS Q_WEEKS,
     -- 完整周数
CAST((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE))
- 7 * ((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE)) / 7) AS NUMERIC) AS R_DAYS,
     -- 余数天数
CAST(EXTRACT(ISODOW 
FROM CAST(mh.DEATH_AT AS DATE)) AS NUMERIC) AS S_DOW -- 死亡日星期序号
FROM tmp.tmp_inp_qctag_encounter_14_emr_sup es
INNER JOIN tmp.tmp_inp_qctag_encounter_12_mahp mh
ON es.ENCOUNTER_ID = mh.ENCOUNTER_ID
WHERE
es.DISC_AT IS NOT NULL
AND mh.DEATH_AT IS NOT NULL
AND CAST(es.DISC_AT AS DATE) >= CAST(mh.DEATH_AT AS DATE);
CREATE INDEX idx_tmp_inp_qctag_encounter_15_key
ON tmp.tmp_inp_qctag_encounter_15_disc_wd (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_16_emr_txt
(
ENCOUNTER_ID varchar(64),
MED_ORG_DEATH_DISC_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_16_emr_txt
(
ENCOUNTER_ID,
MED_ORG_DEATH_DISC_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%死亡%'
AND COALESCE(es.inp_emr_set_title,
     '') LIKE '%讨论%'
AND (COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务科%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务处%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务部%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医疗管理部门%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS MED_ORG_DEATH_DISC_FLAG -- 医务部门组织死亡讨论标志
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
INNER JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id
AND es.hospital_soid = ec.hospital_soid
AND ec.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_16_key
ON tmp.tmp_inp_qctag_encounter_16_emr_txt (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_17_unplan_op
(
ENCOUNTER_ID varchar(64),
UNPLAN_OP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_17_unplan_op
(
ENCOUNTER_ID,
UNPLAN_OP_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%术前讨论%'
AND COALESCE(de.inp_emr_data_element_value,
     '') LIKE '%非计划%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_OP_FLAG -- 非计划手术标志取术前讨论数据元
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
INNER JOIN ods_win60.inp_emr_section_data_element de
ON es.inp_emr_set_id = de.inp_emr_set_id
AND es.hospital_soid = de.hospital_soid
AND de.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_17_key
ON tmp.tmp_inp_qctag_encounter_17_unplan_op (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_18_mras
(
ENCOUNTER_ID varchar(64),
DIFF_CASE_DISC_FLAG varchar(8),
DISC_CONC_REC_FLAG varchar(8),
DIR_HOST_DEATH_DISC_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_18_mras
(
ENCOUNTER_ID,
DIFF_CASE_DISC_FLAG,
DISC_CONC_REC_FLAG,
DIR_HOST_DEATH_DISC_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE 
WHEN mde.mras_business_diffi_emr_id IS NOT NULL 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS DIFF_CASE_DISC_FLAG,
     -- 疑难病例讨论标志
CASE
WHEN MAX(
CASE
WHEN mde.mras_business_diffi_emr_id IS NOT NULL
AND mde.emr_set_submit_at IS NOT NULL
AND mde.actual_finish_at IS NOT NULL
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS DISC_CONC_REC_FLAG,
     -- 讨论结论记入病历标志
CASE
WHEN MAX(
CASE 
WHEN COALESCE(mbd.chief_physician_chaired,
     0) = 1 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS DIR_HOST_DEATH_DISC_FLAG -- 科主任主持死亡讨论标志
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.mras_business_diffi_emr mde
ON m.ENCOUNTER_ID_NUM = mde.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mde.hospital_soid
AND mde.is_del = 0
LEFT JOIN ods_win60.mras_business_death mbd
ON m.ENCOUNTER_ID_NUM = mbd.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mbd.hospital_soid
AND mbd.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_18_key
ON tmp.tmp_inp_qctag_encounter_18_mras (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_19_newborn
(
ENCOUNTER_ID varchar(64),
NEWBORN_COUNT numeric(9,
    2)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_19_newborn
(
ENCOUNTER_ID,
NEWBORN_COUNT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
COUNT(nb.mat_dlv_newborn_id) AS NEWBORN_COUNT -- 新生儿数量
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID_NUM = nb.mother_encounter_id
AND m.SOURCE_HOSPITAL_SOID = nb.hospital_soid
AND nb.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_19_key
ON tmp.tmp_inp_qctag_encounter_19_newborn (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_20_readmit
(
ENCOUNTER_ID varchar(64),
UNPLAN_READMIT_FLAG varchar(8),
UNPLAN_READMIT31D_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_20_readmit
(
ENCOUNTER_ID,
UNPLAN_READMIT_FLAG,
UNPLAN_READMIT31D_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(prev.discharged_from_hospital_at) IS NOT NULL
AND MAX(prev.discharged_from_hospital_at) >= MAX(cur.admitted_at) - INTERVAL '31 days'
THEN '98175' 
ELSE '98176'
END AS UNPLAN_READMIT_FLAG,
     -- 非计划再次住院标志取同人前次出院后31天内再入院
CASE
WHEN MAX(prev.discharged_from_hospital_at) IS NOT NULL
AND MAX(prev.discharged_from_hospital_at) >= MAX(cur.admitted_at) - INTERVAL '31 days'
THEN '98175' 
ELSE '98176'
END AS UNPLAN_READMIT31D_FLAG -- 31天内非计划再次住院标志
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter cur
ON m.ENCOUNTER_ID_NUM = cur.encounter_id
AND m.SOURCE_HOSPITAL_SOID = cur.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter prev
ON prev.person_id = cur.person_id
AND prev.hospital_soid = cur.hospital_soid
AND prev.encounter_id <> cur.encounter_id
AND prev.is_del = 0
AND prev.discharged_from_hospital_at IS NOT NULL
AND prev.discharged_from_hospital_at < cur.admitted_at
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_20_key
ON tmp.tmp_inp_qctag_encounter_20_readmit (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_21_hqms
(
ENCOUNTER_ID varchar(64),
HQMS_UPLOAD_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_21_hqms
(
ENCOUNTER_ID,
HQMS_UPLOAD_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE 
WHEN mur.maupld_prov_id = 309165925800615937 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HQMS_UPLOAD_FLAG -- HQMS病案上传标志取HQMS上报结果
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.maupld_result mur
ON mdm.mahp_dmts_id = mur.mahp_dmts_id
AND mur.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_21_key
ON tmp.tmp_inp_qctag_encounter_21_hqms (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ADMIT_AT timestamp,
ADM_DEPT_ID varchar(64),
ADM_DEPT_NO varchar(32),
ADM_DEPT_NAME varchar(64),
ADM_WARD_ID varchar(64),
ADM_WARD_NO varchar(32),
ADM_WARD_NAME varchar(64),
DISCHARGE_AT timestamp,
DISCH_DEPT_ID varchar(64),
DISCH_DEPT_NO varchar(32),
DISCH_DEPT_NAME varchar(64),
DISCH_WARD_ID varchar(64),
DISCH_WARD_NO varchar(32),
DISCH_WARD_NAME varchar(64),
EICU_DISCH_FLAG varchar(8),
FIRST_EXAM_THER_AT timestamp,
FIRST_TRANS_AT timestamp,
DEATH_AT timestamp,
MAHP_UPLOAD_AT timestamp,
HQMS_FEED_AT timestamp,
TOTAL_COST numeric(19,
    4),
NURSING_GRADE_CODE varchar(64),
NURSING_GRADE_NO varchar(32),
NURSING_GRADE_NAME varchar(64),
CASE_NO varchar(32),
HQMS_UPLOAD_FLAG varchar(8),
OPER_L3_COMPL_FLAG varchar(8),
OPER_L3_FLAG varchar(8),
OPER_L4_COMPL_FLAG varchar(8),
OPER_L4_FLAG varchar(8),
INP_48H_TRANS_FLAG varchar(8),
ICU_FLAG varchar(8),
ICU_TRANS_FLAG varchar(8),
INP_8H_ORD_FLAG varchar(8),
SUP_DOC_ROUND_STD_FLAG varchar(8),
SURGERY_FLAG varchar(8),
UNPLAN_OP_FLAG varchar(8),
UNPLAN_REOP_FLAG varchar(8),
UNPLAN_REOP48H_FLAG varchar(8),
UNPLAN_REOP31D_FLAG varchar(8),
UNPLAN_READMIT_FLAG varchar(8),
UNPLAN_READMIT31D_FLAG varchar(8),
DISCH_NUR_LV1_SPEC_FLAG varchar(8),
DIFF_CASE_DISC_FLAG varchar(8),
DISC_CONC_REC_FLAG varchar(8),
HIGH_ABN_COST_PAT_FLAG varchar(8),
DEATH_CASE_5D_DISC_FLAG varchar(8),
MED_ORG_DEATH_DISC_FLAG varchar(8),
MED_DISPUTE_FLAG varchar(8),
DIR_HOST_DEATH_DISC_FLAG varchar(8),
HQMS_DEATH_UPLOAD_FLAG varchar(8),
DEATH_UPLOAD_FLAG varchar(8),
OPER_CMPL_FLAG varchar(8),
TRANS_FLAG varchar(8),
INTRAOP_TRANS_FLAG varchar(8),
AUTOTRANS_FLAG varchar(8),
AIRT_SURG_FLAG varchar(8),
IRREV_DISCH_FLAG varchar(8),
DEATH_FLAG varchar(8),
PERIOP_DEATH_FLAG varchar(8),
NEWBORN_COUNT numeric(9,
    2),
INP_DAY_COUNT numeric(9,
    2),
ACTUAL_INPAT_DAYS numeric(9,
    2),
EMERG_TOTAL_CNT smallint,
EMERG_SUCC_CNT smallint,
PED_DEPT_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
SYS_DATA_SOURCE varchar(32),
IS_SYNC varchar(8),
LOCAL_CREATED_AT timestamp,
LOCAL_MODIFIED_AT timestamp,
SOURCE_TABLE_CREATED_AT varchar(64),
LOCAL_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_99_final
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
ADM_DEPT_ID,
ADM_DEPT_NO,
ADM_DEPT_NAME,
ADM_WARD_ID,
ADM_WARD_NO,
ADM_WARD_NAME,
DISCHARGE_AT,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
DISCH_WARD_ID,
DISCH_WARD_NO,
DISCH_WARD_NAME,
EICU_DISCH_FLAG,
FIRST_EXAM_THER_AT,
FIRST_TRANS_AT,
DEATH_AT,
MAHP_UPLOAD_AT,
HQMS_FEED_AT,
TOTAL_COST,
NURSING_GRADE_CODE,
NURSING_GRADE_NO,
NURSING_GRADE_NAME,
CASE_NO,
HQMS_UPLOAD_FLAG,
OPER_L3_COMPL_FLAG,
OPER_L3_FLAG,
OPER_L4_COMPL_FLAG,
OPER_L4_FLAG,
INP_48H_TRANS_FLAG,
ICU_FLAG,
ICU_TRANS_FLAG,
INP_8H_ORD_FLAG,
SUP_DOC_ROUND_STD_FLAG,
SURGERY_FLAG,
UNPLAN_OP_FLAG,
UNPLAN_REOP_FLAG,
UNPLAN_REOP48H_FLAG,
UNPLAN_REOP31D_FLAG,
UNPLAN_READMIT_FLAG,
UNPLAN_READMIT31D_FLAG,
DISCH_NUR_LV1_SPEC_FLAG,
DIFF_CASE_DISC_FLAG,
DISC_CONC_REC_FLAG,
HIGH_ABN_COST_PAT_FLAG,
DEATH_CASE_5D_DISC_FLAG,
MED_ORG_DEATH_DISC_FLAG,
MED_DISPUTE_FLAG,
DIR_HOST_DEATH_DISC_FLAG,
HQMS_DEATH_UPLOAD_FLAG,
DEATH_UPLOAD_FLAG,
OPER_CMPL_FLAG,
TRANS_FLAG,
INTRAOP_TRANS_FLAG,
AUTOTRANS_FLAG,
AIRT_SURG_FLAG,
IRREV_DISCH_FLAG,
DEATH_FLAG,
PERIOP_DEATH_FLAG,
NEWBORN_COUNT,
INP_DAY_COUNT,
ACTUAL_INPAT_DAYS,
EMERG_TOTAL_CNT,
EMERG_SUCC_CNT,
PED_DEPT_FLAG,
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
b.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
b.PERSON_ID AS PERSON_ID,
     -- 患者ID
b.FULL_NAME AS FULL_NAME,
     -- 患者姓名
b.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
b.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
b.GENDER_NO AS GENDER_NO,
     -- 性别编号
b.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
b.DEPT_ID AS DEPT_ID,
     -- 科室ID
b.DEPT_NO AS DEPT_NO,
     -- 科室编号
b.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
b.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
b.ADM_DEPT_ID AS ADM_DEPT_ID,
     -- 入院科室ID
b.ADM_DEPT_NO AS ADM_DEPT_NO,
     -- 入院科室编号
b.ADM_DEPT_NAME AS ADM_DEPT_NAME,
     -- 入院科室名称
b.ADM_WARD_ID AS ADM_WARD_ID,
     -- 入院病区ID
b.ADM_WARD_NO AS ADM_WARD_NO,
     -- 入院病区编号
b.ADM_WARD_NAME AS ADM_WARD_NAME,
     -- 入院病区名称
b.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室ID
b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编号
b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
b.DISCH_WARD_ID AS DISCH_WARD_ID,
     -- 出院病区ID
b.DISCH_WARD_NO AS DISCH_WARD_NO,
     -- 出院病区编号
b.DISCH_WARD_NAME AS DISCH_WARD_NAME,
     -- 出院病区名称
COALESCE(b.EICU_DISCH_FLAG,
     '98176') AS EICU_DISCH_FLAG,
     -- 急诊ICU出院标志
od.FIRST_EXAM_THER_AT AS FIRST_EXAM_THER_AT,
     -- 首次检查或治疗医嘱时间
tr.FIRST_TRANS_AT AS FIRST_TRANS_AT,
     -- 首次转科时间
mh.DEATH_AT AS DEATH_AT,
     -- 死亡时间
b.MAHP_UPLOAD_AT AS MAHP_UPLOAD_AT,
     -- 病案审核时间
b.HQMS_FEED_AT AS HQMS_FEED_AT,
     -- 病案归档时间
COALESCE(cst.TOTAL_COST,
     0) AS TOTAL_COST,
     -- 住院账单费用合计
nu.NURSING_GRADE_CODE AS NURSING_GRADE_CODE,
     -- 护理级别代码
nu.NURSING_GRADE_NO AS NURSING_GRADE_NO,
     -- 护理级别编号
nu.NURSING_GRADE_NAME AS NURSING_GRADE_NAME,
     -- 护理级别名称
b.CASE_NO AS CASE_NO,
     -- 病案号
COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') AS HQMS_UPLOAD_FLAG,
     -- HQMS病案上传标志
CASE
WHEN COALESCE(sl.OPER_L3_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_L3_COMPL_FLAG,
     -- 三级手术并发症标志
COALESCE(sl.OPER_L3_FLAG,
     '98176') AS OPER_L3_FLAG,
     -- 三级手术标志
CASE
WHEN COALESCE(sl.OPER_L4_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_L4_COMPL_FLAG,
     -- 四级手术并发症标志
COALESCE(sl.OPER_L4_FLAG,
     '98176') AS OPER_L4_FLAG,
     -- 四级手术标志
COALESCE(tr.INP_48H_TRANS_FLAG,
     '98176') AS INP_48H_TRANS_FLAG,
     -- 入院48小时内转科标志
COALESCE(tr.ICU_FLAG,
     '98176') AS ICU_FLAG,
     -- ICU入住标志
COALESCE(tr.ICU_TRANS_FLAG,
     '98176') AS ICU_TRANS_FLAG,
     -- ICU转科标志
COALESCE(od.INP_8H_ORD_FLAG,
     '98176') AS INP_8H_ORD_FLAG,
     -- 入院8小时内检查或治疗医嘱标志
COALESCE(es.SUP_DOC_ROUND_STD_FLAG,
     '98176') AS SUP_DOC_ROUND_STD_FLAG,
     -- 上级医师查房记录标志
COALESCE(sg.SURGERY_FLAG,
     '98176') AS SURGERY_FLAG,
     -- 手术患者标志
COALESCE(uo.UNPLAN_OP_FLAG,
     '98176') AS UNPLAN_OP_FLAG,
     -- 非计划手术标志
COALESCE(sg.UNPLAN_REOP_FLAG,
     '98176') AS UNPLAN_REOP_FLAG,
     -- 非计划再次手术标志
COALESCE(sg.UNPLAN_REOP48H_FLAG,
     '98176') AS UNPLAN_REOP48H_FLAG,
     -- 48小时内非计划再次手术标志
COALESCE(sg.UNPLAN_REOP31D_FLAG,
     '98176') AS UNPLAN_REOP31D_FLAG,
     -- 31天内非计划再次手术标志
COALESCE(rd.UNPLAN_READMIT_FLAG,
     '98176') AS UNPLAN_READMIT_FLAG,
     -- 非计划再次住院标志
COALESCE(rd.UNPLAN_READMIT31D_FLAG,
     '98176') AS UNPLAN_READMIT31D_FLAG,
     -- 31天内非计划再次住院标志
COALESCE(nu.DISCH_NUR_LV1_SPEC_FLAG,
     '98176') AS DISCH_NUR_LV1_SPEC_FLAG,
     -- 出院时特级或一级护理标志
COALESCE(mr.DIFF_CASE_DISC_FLAG,
     '98176') AS DIFF_CASE_DISC_FLAG,
     -- 疑难病例讨论标志
COALESCE(mr.DISC_CONC_REC_FLAG,
     '98176') AS DISC_CONC_REC_FLAG,
     -- 讨论结论记入病历标志
COALESCE(cst.HIGH_ABN_COST_PAT_FLAG,
     '98176') AS HIGH_ABN_COST_PAT_FLAG,
     -- 高额异常费用患者标志
CASE
WHEN wd.N_DAYS IS NOT NULL
AND (5 * wd.Q_WEEKS
+ 
CASE
WHEN wd.R_DAYS <= 7 - wd.S_DOW
THEN GREATEST(0,
     LEAST(wd.R_DAYS,
     5 - wd.S_DOW))
ELSE GREATEST(0,
     5 - wd.S_DOW) + LEAST(wd.R_DAYS - (7 - wd.S_DOW),
     5)
END) <= 5
THEN '98175' 
ELSE '98176'
END AS DEATH_CASE_5D_DISC_FLAG,
     -- 死亡病例5个工作日内讨论标志
COALESCE(et.MED_ORG_DEATH_DISC_FLAG,
     '98176') AS MED_ORG_DEATH_DISC_FLAG,
     -- 医疗机构死亡讨论标志
COALESCE(es.MED_DISPUTE_FLAG,
     '98176') AS MED_DISPUTE_FLAG,
     -- 医疗纠纷标志
COALESCE(mr.DIR_HOST_DEATH_DISC_FLAG,
     '98176') AS DIR_HOST_DEATH_DISC_FLAG,
     -- 科主任主持死亡讨论标志
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS HQMS_DEATH_UPLOAD_FLAG,
     -- HQMS死亡病例上传标志
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS DEATH_UPLOAD_FLAG,
     -- 死亡病例上传标志
CASE
WHEN COALESCE(sg.SURGERY_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_CMPL_FLAG,
     -- 手术并发症标志
CASE
WHEN COALESCE(sl.INTRAOP_TRANS_FLAG,
     '98176') = '98175'
OR COALESCE(ex.TRANS_EX_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS TRANS_FLAG,
     -- 输血或用血标志
COALESCE(sl.INTRAOP_TRANS_FLAG,
     '98176') AS INTRAOP_TRANS_FLAG,
     -- 术中输血标志
COALESCE(ex.AUTOTRANS_FLAG,
     '98176') AS AUTOTRANS_FLAG,
     -- 自体输血标志
COALESCE(sg.AIRT_SURG_FLAG,
     '98176') AS AIRT_SURG_FLAG,
     -- 人工气道相关手术标志
b.IRREV_DISCH_FLAG AS IRREV_DISCH_FLAG,
     -- 非医嘱离院或不可逆转归标志
COALESCE(mh.DEATH_FLAG,
     '98176') AS DEATH_FLAG,
     -- 死亡标志
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND sg.FIRST_SURGERY_AT IS NOT NULL
AND sg.LAST_SURGERY_AT IS NOT NULL
AND mh.DEATH_AT IS NOT NULL
AND mh.DEATH_AT >= sg.FIRST_SURGERY_AT - INTERVAL '1 day'
AND mh.DEATH_AT <= sg.LAST_SURGERY_AT + INTERVAL '30 days'
THEN '98175' 
ELSE '98176'
END AS PERIOP_DEATH_FLAG,
     -- 围手术期死亡标志取术中至术后30日内死亡
COALESCE(nb.NEWBORN_COUNT,
     0) AS NEWBORN_COUNT,
     -- 新生儿数量
CASE
WHEN b.ADMIT_AT IS NOT NULL 
AND b.DISCHARGE_AT IS NOT NULL
THEN CAST(EXTRACT(EPOCH 
FROM (b.DISCHARGE_AT - b.ADMIT_AT)) / 86400.0 AS NUMERIC(9,
    2))
ELSE 0
END AS INP_DAY_COUNT,
     -- 住院天数
COALESCE(
mh.ACTUAL_INPAT_DAYS,
CASE
WHEN b.ADMIT_AT IS NOT NULL 
AND b.DISCHARGE_AT IS NOT NULL
THEN CAST(EXTRACT(EPOCH 
FROM (b.DISCHARGE_AT - b.ADMIT_AT)) / 86400.0 AS NUMERIC(9,
    2))
ELSE 0
END
) AS ACTUAL_INPAT_DAYS,
     -- 实际住院天数取病案首页并回退住院天数
COALESCE(exl.EMERG_TOTAL_CNT,
     0) AS EMERG_TOTAL_CNT,
     -- 抢救总次数
COALESCE(exl.EMERG_SUCC_CNT,
     0) AS EMERG_SUCC_CNT,
     -- 抢救成功次数
COALESCE(b.PED_DEPT_FLAG,
     '98176') AS PED_DEPT_FLAG,
     -- 儿科标志
b.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 源院区ID
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 源院区编号
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 机构SOID
b.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区SOID
b.SYS_SOID AS SYS_SOID,
     -- 系统SOID
b.IS_DEL AS IS_DEL,
     -- 删除标志
b.CREATED_AT AS CREATED_AT,
     -- 创建时间
b.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
b.IS_SYNC AS IS_SYNC,
     -- 同步标志
b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表时间
b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_encounter_01_base b
LEFT JOIN tmp.tmp_inp_qctag_encounter_03_transfer tr
ON b.ENCOUNTER_ID = tr.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_04_order od
ON b.ENCOUNTER_ID = od.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_06_nurse nu
ON b.ENCOUNTER_ID = nu.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_07_cost cst
ON b.ENCOUNTER_ID = cst.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_09_surg sg
ON b.ENCOUNTER_ID = sg.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_10_surg_lvl sl
ON b.ENCOUNTER_ID = sl.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_11_dx_compl dc
ON b.ENCOUNTER_ID = dc.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_12_mahp mh
ON b.ENCOUNTER_ID = mh.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_13_mahp_ex ex
ON b.ENCOUNTER_ID = ex.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last exl
ON b.ENCOUNTER_ID = exl.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_14_emr_sup es
ON b.ENCOUNTER_ID = es.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_15_disc_wd wd
ON b.ENCOUNTER_ID = wd.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_16_emr_txt et
ON b.ENCOUNTER_ID = et.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_17_unplan_op uo
ON b.ENCOUNTER_ID = uo.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_18_mras mr
ON b.ENCOUNTER_ID = mr.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_19_newborn nb
ON b.ENCOUNTER_ID = nb.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_20_readmit rd
ON b.ENCOUNTER_ID = rd.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_21_hqms hq
ON b.ENCOUNTER_ID = hq.ENCOUNTER_ID;
DELETE 
FROM public.INP_QCTAG_ENCOUNTER t
USING tmp.tmp_inp_qctag_encounter_main m
WHERE
t.ENCOUNTER_ID = m.ENCOUNTER_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID;
INSERT INTO public.INP_QCTAG_ENCOUNTER
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
ADM_DEPT_ID,
ADM_DEPT_NO,
ADM_DEPT_NAME,
ADM_WARD_ID,
ADM_WARD_NO,
ADM_WARD_NAME,
DISCHARGE_AT,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
DISCH_WARD_ID,
DISCH_WARD_NO,
DISCH_WARD_NAME,
EICU_DISCH_FLAG,
FIRST_EXAM_THER_AT,
FIRST_TRANS_AT,
DEATH_AT,
MAHP_UPLOAD_AT,
HQMS_FEED_AT,
TOTAL_COST,
NURSING_GRADE_CODE,
NURSING_GRADE_NO,
NURSING_GRADE_NAME,
CASE_NO,
HQMS_UPLOAD_FLAG,
OPER_L3_COMPL_FLAG,
OPER_L3_FLAG,
OPER_L4_COMPL_FLAG,
OPER_L4_FLAG,
INP_48H_TRANS_FLAG,
ICU_FLAG,
ICU_TRANS_FLAG,
INP_8H_ORD_FLAG,
SUP_DOC_ROUND_STD_FLAG,
SURGERY_FLAG,
UNPLAN_OP_FLAG,
UNPLAN_REOP_FLAG,
UNPLAN_REOP48H_FLAG,
UNPLAN_REOP31D_FLAG,
UNPLAN_READMIT_FLAG,
UNPLAN_READMIT31D_FLAG,
DISCH_NUR_LV1_SPEC_FLAG,
DIFF_CASE_DISC_FLAG,
DISC_CONC_REC_FLAG,
HIGH_ABN_COST_PAT_FLAG,
DEATH_CASE_5D_DISC_FLAG,
MED_ORG_DEATH_DISC_FLAG,
MED_DISPUTE_FLAG,
DIR_HOST_DEATH_DISC_FLAG,
HQMS_DEATH_UPLOAD_FLAG,
DEATH_UPLOAD_FLAG,
OPER_CMPL_FLAG,
TRANS_FLAG,
INTRAOP_TRANS_FLAG,
AUTOTRANS_FLAG,
AIRT_SURG_FLAG,
IRREV_DISCH_FLAG,
DEATH_FLAG,
PERIOP_DEATH_FLAG,
NEWBORN_COUNT,
INP_DAY_COUNT,
ACTUAL_INPAT_DAYS,
EMERG_TOTAL_CNT,
EMERG_SUCC_CNT,
PED_DEPT_FLAG,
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
     -- 就诊ID
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者ID
f.FULL_NAME AS FULL_NAME,
     -- 患者姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编号
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.DEPT_ID AS DEPT_ID,
     -- 科室ID
f.DEPT_NO AS DEPT_NO,
     -- 科室编号
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.ADM_DEPT_ID AS ADM_DEPT_ID,
     -- 入院科室ID
f.ADM_DEPT_NO AS ADM_DEPT_NO,
     -- 入院科室编号
f.ADM_DEPT_NAME AS ADM_DEPT_NAME,
     -- 入院科室名称
f.ADM_WARD_ID AS ADM_WARD_ID,
     -- 入院病区ID
f.ADM_WARD_NO AS ADM_WARD_NO,
     -- 入院病区编号
f.ADM_WARD_NAME AS ADM_WARD_NAME,
     -- 入院病区名称
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室ID
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编号
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
f.DISCH_WARD_ID AS DISCH_WARD_ID,
     -- 出院病区ID
f.DISCH_WARD_NO AS DISCH_WARD_NO,
     -- 出院病区编号
f.DISCH_WARD_NAME AS DISCH_WARD_NAME,
     -- 出院病区名称
f.EICU_DISCH_FLAG AS EICU_DISCH_FLAG,
     -- 急诊ICU出院标志
f.FIRST_EXAM_THER_AT AS FIRST_EXAM_THER_AT,
     -- 首次检查或治疗医嘱时间
f.FIRST_TRANS_AT AS FIRST_TRANS_AT,
     -- 首次转科时间
f.DEATH_AT AS DEATH_AT,
     -- 死亡时间
f.MAHP_UPLOAD_AT AS MAHP_UPLOAD_AT,
     -- 病案审核时间
f.HQMS_FEED_AT AS HQMS_FEED_AT,
     -- 病案归档时间
f.TOTAL_COST AS TOTAL_COST,
     -- 住院账单费用合计
f.NURSING_GRADE_CODE AS NURSING_GRADE_CODE,
     -- 护理级别代码
f.NURSING_GRADE_NO AS NURSING_GRADE_NO,
     -- 护理级别编号
f.NURSING_GRADE_NAME AS NURSING_GRADE_NAME,
     -- 护理级别名称
f.CASE_NO AS CASE_NO,
     -- 病案号
f.HQMS_UPLOAD_FLAG AS HQMS_UPLOAD_FLAG,
     -- HQMS病案上传标志
f.OPER_L3_COMPL_FLAG AS OPER_L3_COMPL_FLAG,
     -- 三级手术并发症标志
f.OPER_L3_FLAG AS OPER_L3_FLAG,
     -- 三级手术标志
f.OPER_L4_COMPL_FLAG AS OPER_L4_COMPL_FLAG,
     -- 四级手术并发症标志
f.OPER_L4_FLAG AS OPER_L4_FLAG,
     -- 四级手术标志
f.INP_48H_TRANS_FLAG AS INP_48H_TRANS_FLAG,
     -- 入院48小时内转科标志
f.ICU_FLAG AS ICU_FLAG,
     -- ICU入住标志
f.ICU_TRANS_FLAG AS ICU_TRANS_FLAG,
     -- ICU转科标志
f.INP_8H_ORD_FLAG AS INP_8H_ORD_FLAG,
     -- 入院8小时内检查或治疗医嘱标志
f.SUP_DOC_ROUND_STD_FLAG AS SUP_DOC_ROUND_STD_FLAG,
     -- 上级医师查房记录标志
f.SURGERY_FLAG AS SURGERY_FLAG,
     -- 手术患者标志
f.UNPLAN_OP_FLAG AS UNPLAN_OP_FLAG,
     -- 非计划手术标志
f.UNPLAN_REOP_FLAG AS UNPLAN_REOP_FLAG,
     -- 非计划再次手术标志
f.UNPLAN_REOP48H_FLAG AS UNPLAN_REOP48H_FLAG,
     -- 48小时内非计划再次手术标志
f.UNPLAN_REOP31D_FLAG AS UNPLAN_REOP31D_FLAG,
     -- 31天内非计划再次手术标志
f.UNPLAN_READMIT_FLAG AS UNPLAN_READMIT_FLAG,
     -- 非计划再次住院标志
f.UNPLAN_READMIT31D_FLAG AS UNPLAN_READMIT31D_FLAG,
     -- 31天内非计划再次住院标志
f.DISCH_NUR_LV1_SPEC_FLAG AS DISCH_NUR_LV1_SPEC_FLAG,
     -- 出院时特级或一级护理标志
f.DIFF_CASE_DISC_FLAG AS DIFF_CASE_DISC_FLAG,
     -- 疑难病例讨论标志
f.DISC_CONC_REC_FLAG AS DISC_CONC_REC_FLAG,
     -- 讨论结论记入病历标志
f.HIGH_ABN_COST_PAT_FLAG AS HIGH_ABN_COST_PAT_FLAG,
     -- 高额异常费用患者标志
f.DEATH_CASE_5D_DISC_FLAG AS DEATH_CASE_5D_DISC_FLAG,
     -- 死亡病例5个工作日内讨论标志
f.MED_ORG_DEATH_DISC_FLAG AS MED_ORG_DEATH_DISC_FLAG,
     -- 医务部门组织死亡讨论标志
f.MED_DISPUTE_FLAG AS MED_DISPUTE_FLAG,
     -- 医疗纠纷标志
f.DIR_HOST_DEATH_DISC_FLAG AS DIR_HOST_DEATH_DISC_FLAG,
     -- 科主任主持死亡讨论标志
f.HQMS_DEATH_UPLOAD_FLAG AS HQMS_DEATH_UPLOAD_FLAG,
     -- HQMS死亡病例上传标志
f.DEATH_UPLOAD_FLAG AS DEATH_UPLOAD_FLAG,
     -- 死亡病例上传标志
f.OPER_CMPL_FLAG AS OPER_CMPL_FLAG,
     -- 手术并发症标志
f.TRANS_FLAG AS TRANS_FLAG,
     -- 输血或用血标志
f.INTRAOP_TRANS_FLAG AS INTRAOP_TRANS_FLAG,
     -- 术中输血标志
f.AUTOTRANS_FLAG AS AUTOTRANS_FLAG,
     -- 自体输血标志
f.AIRT_SURG_FLAG AS AIRT_SURG_FLAG,
     -- 人工气道相关手术标志
f.IRREV_DISCH_FLAG AS IRREV_DISCH_FLAG,
     -- 非医嘱离院或不可逆转归标志
f.DEATH_FLAG AS DEATH_FLAG,
     -- 死亡标志
f.PERIOP_DEATH_FLAG AS PERIOP_DEATH_FLAG,
     -- 围手术期死亡标志
f.NEWBORN_COUNT AS NEWBORN_COUNT,
     -- 新生儿数量
f.INP_DAY_COUNT AS INP_DAY_COUNT,
     -- 住院天数
f.ACTUAL_INPAT_DAYS AS ACTUAL_INPAT_DAYS,
     -- 实际住院天数
f.EMERG_TOTAL_CNT AS EMERG_TOTAL_CNT,
     -- 抢救总次数
f.EMERG_SUCC_CNT AS EMERG_SUCC_CNT,
     -- 抢救成功次数
f.PED_DEPT_FLAG AS PED_DEPT_FLAG,
     -- 儿科标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 源院区ID
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 源院区编号
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC AS IS_SYNC,
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_encounter_99_final f;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_99_final;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_21_hqms;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_20_readmit;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_19_newborn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_18_mras;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_17_unplan_op;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_16_emr_txt;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_15_disc_wd;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_14_emr_sup;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13_mahp_ex;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_12_mahp;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_11_dx_compl;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_10_surg_lvl;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_09_surg;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_08_surg_seq;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_07_cost;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_06_nurse;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_05_nurse_rn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_04_order;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_03_transfer;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_02_arrive;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_01_base;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_main;
```

