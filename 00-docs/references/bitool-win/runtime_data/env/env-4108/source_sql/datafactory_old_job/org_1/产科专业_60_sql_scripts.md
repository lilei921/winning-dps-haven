# 作业: 产科专业_60 - SQL脚本

共 3 个子作业

## 子作业 1 (job504514816678291459 - OBS_QCTAG_CS_REC_60)

目标表：PUBLIC.OBS_QCTAG_CS_REC


```sql
-- OBS_QCTAG_CS_REC
-- 产科分娩_剖宫产住院质控表
-- 源库：HOSPITAL_HDW_GA2601.ods
-- 目标库：HOSPITAL_HDW_GA2601.public
-- 规则：不使用旧病案源表（MAHP_*）；主临时表只捕获参与 ODS 表的 lake_modified_at 增量。
-- 病案替换：
--   MAHP_MAIN       -> ods_win60.inpatient_encounter
--   MAHP_PATIENT    -> ods_win60.inpatient_record
--   MAHP_ICD_DX     -> 手麻 ods_wn_sm.th_busi_operation_info（术前诊断 diagnosisname/diagnosiscode）
--                      + ods_wn_sm.th_busi_evt_opt_diag（术中/术后诊断）
--   MAHP_ICD_SURG   -> 手麻 ods_wn_sm.th_busi_operation_info（拟施手术）
--                      + ods_wn_sm.th_busi_evt_opt_opername（实际手术名称）
--   MAHP_TREATMENT  -> ods_win60.inp_cli_order_item
--   MAHP_COST       -> ods_win60.inpatient_bill_detail
--   MAHP_NEWBORN    -> ods_win60.inpat_encounter_newborn
--   （新生儿产伤诊断仍取 inp_patient_enc_diagnosis，属新生儿独立实体，非产妇诊断）
-- flag 字段值域：98175=是，98176=否
-- ============================================================
-- S00: 就诊键映射 —— 手麻表用 inhospitalno（varchar）关联，先物化文本键
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_00_enc;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_00_enc
(
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_00_enc
(
ENCOUNTER_ID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID,
HOSP_SCOPE_SOID
)
SELECT
ie.encounter_id AS ENCOUNTER_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID_TEXT,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_00_enc_key
ON tmp.tmp_obs_qctag_cs_rec_00_enc (ENCOUNTER_ID_TEXT);
-- ============================================================
-- S01: 主临时表 —— 捕获所有参与 ODS 表的增量 key
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_main;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_main
(
source_encounter_id NUMERIC(19,
     0),
source_hospital_soid NUMERIC(19,
     0),
source_person_id NUMERIC(19,
     0),
ENCOUNTER_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
SOURCE_TABLE_CREATED_AT timestamp
);
-- 段1：住院就诊主表增量
INSERT INTO tmp.tmp_obs_qctag_cs_rec_main
(
source_encounter_id,
source_hospital_soid,
source_person_id,
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID,
SOURCE_TABLE_CREATED_AT
)
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
ie.person_id AS source_person_id,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID,
ie.lake_modified_at AS SOURCE_TABLE_CREATED_AT
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
--ie.lake_modified_at >='2099-01-01'
UNION
-- 段2：住院患者记录增量
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
ie.person_id AS source_person_id,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID,
ie.lake_modified_at AS SOURCE_TABLE_CREATED_AT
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
--ie.lake_modified_at >='2099-01-01'
UNION
-- 段3：手麻手术信息增量（原住院诊断表 → 手麻）
SELECT DISTINCT
e.ENCOUNTER_ID AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
ie.person_id AS source_person_id,
e.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
e.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID,
ie.lake_modified_at AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_obs_qctag_cs_rec_00_enc e
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = e.ENCOUNTER_ID
INNER JOIN ods_wn_sm.th_busi_operation_info sm
ON e.ENCOUNTER_ID_TEXT = sm.inhospitalno
WHERE
sm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
-- 段4：手麻实际手术名称增量（原 clibasic_surg_enc_info → 手麻）
SELECT DISTINCT
e.ENCOUNTER_ID AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
ie.person_id AS source_person_id,
e.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
e.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID,
ie.lake_modified_at AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_obs_qctag_cs_rec_00_enc e
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = e.ENCOUNTER_ID
INNER JOIN ods_wn_sm.th_busi_operation_info sm
ON e.ENCOUNTER_ID_TEXT = sm.inhospitalno
INNER JOIN ods_wn_sm.th_busi_evt_opt_opername opn
ON opn.docid = sm.regoptid
WHERE
opn.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(opn.lake_del_flag,
     0) = 0
UNION
-- 段5：住院医嘱增量
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
ie.person_id AS source_person_id,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID,
ie.lake_modified_at AS SOURCE_TABLE_CREATED_AT
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
-- 段6：住院费用增量
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
ie.person_id AS source_person_id,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID,
ie.lake_modified_at AS SOURCE_TABLE_CREATED_AT
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bill
ON ie.encounter_id = bill.encounter_id
AND ie.hospital_soid = bill.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
bill.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
-- 段7：新生儿记录增量
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
ie.person_id AS source_person_id,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID,
ie.lake_modified_at AS SOURCE_TABLE_CREATED_AT
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON ie.encounter_id = nb.encounter_id
AND ie.hospital_soid = nb.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
nb.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
-- 段8：病历内容增量
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
ie.person_id AS source_person_id,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID,
ie.lake_modified_at AS SOURCE_TABLE_CREATED_AT
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
-- ============================================================
-- S02: 基础就诊信息临时表 —— 从 _main 驱动
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_01_base;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_01_base
(
ENCOUNTER_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
source_encounter_id NUMERIC(19,
     0),
source_hospital_soid NUMERIC(19,
     0),
source_person_id NUMERIC(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE DATE,
ADMITTED_AT TIMESTAMP,
DISCHARGED_AT TIMESTAMP,
STAT_DATE DATE,
LOS_DAYS numeric(9,
     2),
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
GENDER_CODE varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
CURRENT_STATUS varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_01_base
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID,
source_encounter_id,
source_hospital_soid,
source_person_id,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
ADMITTED_AT,
DISCHARGED_AT,
STAT_DATE,
LOS_DAYS,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
GENDER_CODE,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
CURRENT_STATUS
)
SELECT
m.ENCOUNTER_ID,
m.HOSPITAL_SOID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.source_encounter_id,
m.source_hospital_soid,
m.source_person_id,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
ie.first_admitted_to_ward_at AS ADMITTED_AT,
ie.discharged_from_hospital_at AS DISCHARGED_AT,
CAST(ie.discharged_from_hospital_at AS DATE) AS STAT_DATE,
(CAST(ie.discharged_from_hospital_at AS DATE) - CAST(ie.first_admitted_to_ward_at AS DATE)) AS LOS_DAYS,
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
dept.org_no AS DEPT_NO,
dept.org_name AS DEPT_NAME,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS
FROM tmp.tmp_obs_qctag_cs_rec_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.organization dept
ON ie.current_dept_id = dept.org_id
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_01_base_key
ON tmp.tmp_obs_qctag_cs_rec_01_base (ENCOUNTER_ID,
     HOSPITAL_SOID,
     HOSP_SCOPE_SOID);
-- ============================================================
-- S03: 诊断临时表 —— 主诊断 + 产科相关诊断（从 _main 驱动）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_02a_opn;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_02a_opn
(
DOCID varchar(64),
OPER_NAMES text
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_02a_opn
(
DOCID,
OPER_NAMES
)
SELECT
opn.docid AS DOCID,
string_agg(COALESCE(opn.name,
     ''),
     '|') AS OPER_NAMES
FROM ods_wn_sm.th_busi_evt_opt_opername opn
WHERE
COALESCE(opn.lake_del_flag,
     0) = 0
GROUP BY
opn.docid
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_02a_opn_key
ON tmp.tmp_obs_qctag_cs_rec_02a_opn (DOCID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_02a_diag;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_02a_diag
(
DOCID varchar(64),
DIAG_NAMES text
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_02a_diag
(
DOCID,
DIAG_NAMES
)
SELECT
dg.docid AS DOCID,
string_agg(COALESCE(dg.name,
     ''),
     '|') AS DIAG_NAMES
FROM ods_wn_sm.th_busi_evt_opt_diag dg
WHERE
COALESCE(dg.lake_del_flag,
     0) = 0
GROUP BY
dg.docid
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_02a_diag_key
ON tmp.tmp_obs_qctag_cs_rec_02a_diag (DOCID);
-- 手麻口径聚合：术前诊断 + 拟施手术 + 实际手术名称 + 术中诊断，一次扫描出全部标志
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_02a_sm;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_02a_sm
(
ENCOUNTER_ID_TEXT varchar(64),
CS_FLAG varchar(8),
PEVAL_FLAG varchar(8),
FD_IND_FLAG varchar(8),
SCAR_UT_FLAG varchar(8),
DELIV_COMPL_FLAG varchar(8),
PPH_FLAG varchar(8),
HYS_REM_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_02a_sm
(
ENCOUNTER_ID_TEXT,
CS_FLAG,
PEVAL_FLAG,
FD_IND_FLAG,
SCAR_UT_FLAG,
DELIV_COMPL_FLAG,
PPH_FLAG,
HYS_REM_FLAG
)
SELECT
sm.inhospitalno AS ENCOUNTER_ID_TEXT,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(sm.designedoptcode,
     '') ~ '^(74\.0|74\.1|74\.2|74\.4|74\.99)'
OR COALESCE(sm.designedoptname,
     '') ~ '剖宫产|剖腹产'
OR COALESCE(sm.diagnosiscode,
     '') ~ '^O82'
OR COALESCE(sm.diagnosisname,
     '') ~ '剖宫产|剖腹产'
OR COALESCE(opn.OPER_NAMES,
     '') ~ '剖宫产|剖腹产'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CS_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN sm.regoptid IS NOT NULL 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS PEVAL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(sm.diagnosiscode,
     '') ~ '^(O68|P20)'
OR COALESCE(sm.diagnosisname,
     '') ~ '胎儿窘迫|胎儿宫内窘迫|胎心异常'
OR COALESCE(dg.DIAG_NAMES,
     '') ~ '胎儿窘迫|胎儿宫内窘迫|胎心异常'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FD_IND_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(sm.diagnosiscode,
     '') ~ '^(O34\.2|O71\.7|N85\.8)'
OR COALESCE(sm.diagnosisname,
     '') ~ '瘢痕子宫|疤痕子宫|子宫瘢痕'
OR COALESCE(dg.DIAG_NAMES,
     '') ~ '瘢痕子宫|疤痕子宫|子宫瘢痕'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SCAR_UT_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(sm.diagnosiscode,
     '') ~ '^(O60|O61|O62|O63|O64|O65|O66|O67|O68|O69|O70|O71|O72|O73|O74|O75)'
OR COALESCE(sm.diagnosisname,
     '') ~ '分娩并发症|产程异常|产后出血|胎盘滞留|子宫破裂|羊水栓塞'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DELIV_COMPL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(sm.diagnosiscode,
     '') ~ '^O72'
OR COALESCE(sm.diagnosisname,
     '') ~ '产后出血|产后大出血'
OR COALESCE(dg.DIAG_NAMES,
     '') ~ '产后出血|产后大出血'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PPH_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(opn.OPER_NAMES,
     '') ~ '子宫切除|全子宫切除'
OR COALESCE(sm.designedoptname,
     '') ~ '子宫切除|全子宫切除'
OR COALESCE(sm.diagnosiscode,
     '') ~ '^(68\.4|68\.6)'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS HYS_REM_FLAG
FROM ods_wn_sm.th_busi_operation_info sm
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_02a_opn opn
ON opn.DOCID = sm.regoptid
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_02a_diag dg
ON dg.DOCID = sm.regoptid
WHERE
COALESCE(sm.lake_del_flag,
     0) = 0
GROUP BY
sm.inhospitalno
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_02a_sm_key
ON tmp.tmp_obs_qctag_cs_rec_02a_sm (ENCOUNTER_ID_TEXT);
-- 病历文本聚合（一次扫描，替代每指标一次关联）
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_02b_emr;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_02b_emr
(
ENCOUNTER_ID_TEXT varchar(64),
PEVAL_EMR_FLAG varchar(8),
MAT_REQ_FLAG varchar(8),
VAG_FAIL_CS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_02b_emr
(
ENCOUNTER_ID_TEXT,
PEVAL_EMR_FLAG,
MAT_REQ_FLAG,
VAG_FAIL_CS_FLAG
)
SELECT
CAST(ec.encounter_id AS VARCHAR) AS ENCOUNTER_ID_TEXT,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~ '产前评估|术前评估|术前讨论'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PEVAL_EMR_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~ '孕妇要求|产妇要求|个人意愿|社会因素|无医学指征'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS MAT_REQ_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~ '阴道试产失败|试产失败|中转剖宫产|产程停滞转剖宫产'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VAG_FAIL_CS_FLAG
FROM ods_win60.inpatient_emr_content ec
WHERE
COALESCE(ec.is_del,
     0) = 0
GROUP BY
ec.encounter_id
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_02b_emr_key
ON tmp.tmp_obs_qctag_cs_rec_02b_emr (ENCOUNTER_ID_TEXT);
-- 出院结局聚合（死亡标记）
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_02c_enc;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_02c_enc
(
ENCOUNTER_ID_TEXT varchar(64),
DEATH_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_02c_enc
(
ENCOUNTER_ID_TEXT,
DEATH_FLAG
)
SELECT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID_TEXT,
CASE 
WHEN MAX(
CASE 
WHEN CAST(ie.inpatient_status AS VARCHAR) = '5'
OR CAST(dd.discharge_outcome_code AS VARCHAR) IN ('5',
     '6')
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DEATH_FLAG
FROM ods_win60.inpatient_encounter ie
LEFT JOIN ods_win60.inpat_discharge dd
ON ie.encounter_id = dd.encounter_id
AND ie.hospital_soid = dd.hospital_soid
GROUP BY
ie.encounter_id
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_02c_enc_key
ON tmp.tmp_obs_qctag_cs_rec_02c_enc (ENCOUNTER_ID_TEXT);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_02_dx;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_02_dx
(
ENCOUNTER_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
CS_FLAG varchar(8),
PEVAL_FLAG varchar(8),
FD_IND_FLAG varchar(8),
SCAR_UT_FLAG varchar(8),
DELIV_COMPL_FLAG varchar(8),
PPH_FLAG varchar(8),
HYS_REM_FLAG varchar(8),
DEATH_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_02_dx
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
CS_FLAG,
PEVAL_FLAG,
FD_IND_FLAG,
SCAR_UT_FLAG,
DELIV_COMPL_FLAG,
PPH_FLAG,
HYS_REM_FLAG,
DEATH_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
COALESCE(sm.CS_FLAG,
     '98176') AS CS_FLAG,
CASE 
WHEN COALESCE(sm.PEVAL_FLAG,
     '98176') = '98175'
OR COALESCE(em.PEVAL_EMR_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS PEVAL_FLAG,
COALESCE(sm.FD_IND_FLAG,
     '98176') AS FD_IND_FLAG,
COALESCE(sm.SCAR_UT_FLAG,
     '98176') AS SCAR_UT_FLAG,
COALESCE(sm.DELIV_COMPL_FLAG,
     '98176') AS DELIV_COMPL_FLAG,
COALESCE(sm.PPH_FLAG,
     '98176') AS PPH_FLAG,
COALESCE(sm.HYS_REM_FLAG,
     '98176') AS HYS_REM_FLAG,
COALESCE(ec.DEATH_FLAG,
     '98176') AS DEATH_FLAG
FROM tmp.tmp_obs_qctag_cs_rec_main m
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_02a_sm sm
ON m.ENCOUNTER_ID = sm.ENCOUNTER_ID_TEXT
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_02b_emr em
ON m.ENCOUNTER_ID = em.ENCOUNTER_ID_TEXT
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_02c_enc ec
ON m.ENCOUNTER_ID = ec.ENCOUNTER_ID_TEXT
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_02_dx_key
ON tmp.tmp_obs_qctag_cs_rec_02_dx (ENCOUNTER_ID,
     HOSPITAL_SOID,
     HOSP_SCOPE_SOID);
-- ============================================================
-- S04: 手术信息临时表 —— 剖宫产手术明细（从 _main 驱动）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_03_surg;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_03_surg
(
ENCOUNTER_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SURG_OPRT_CODE varchar(64),
SURG_OPRT_NO varchar(128),
SURG_OPRT_NAME varchar(256),
SURGICAL_INCISION_LEVEL_CODE varchar(64),
INCIS_C2_SURG_FLAG varchar(8),
WOUND_HEAL_A_FLAG varchar(8),
UNPLAN_REOP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_03_surg
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SURG_OPRT_CODE,
SURG_OPRT_NO,
SURG_OPRT_NAME,
SURGICAL_INCISION_LEVEL_CODE,
INCIS_C2_SURG_FLAG,
WOUND_HEAL_A_FLAG,
UNPLAN_REOP_FLAG
)
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSPITAL_SOID,
     m.HOSP_SCOPE_SOID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
sm.designedoptcode AS SURG_OPRT_CODE,
sm.designedoptcode AS SURG_OPRT_NO,
LEFT(COALESCE(sm.designedoptname,
     opn.OPER_NAMES),
     256) AS SURG_OPRT_NAME,
CAST(sm.cutlevel AS VARCHAR) AS SURGICAL_INCISION_LEVEL_CODE,
CASE 
WHEN CAST(sm.cutlevel AS VARCHAR) IN ('2',
     'II',
     'Ⅱ') 
THEN '98175' 
ELSE '98176' 
END AS INCIS_C2_SURG_FLAG,
'98176' AS WOUND_HEAL_A_FLAG,
'98176' AS UNPLAN_REOP_FLAG
FROM tmp.tmp_obs_qctag_cs_rec_main m
INNER JOIN ods_wn_sm.th_busi_operation_info sm
ON sm.inhospitalno = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_02a_opn opn
ON opn.DOCID = sm.regoptid
WHERE
COALESCE(sm.lake_del_flag,
     0) = 0
AND (
COALESCE(sm.designedoptcode,
     '') ~ '^(74\.0|74\.1|74\.2|74\.4|74\.99)'
OR COALESCE(sm.designedoptname,
     '') ~ '剖宫产|剖腹产'
OR COALESCE(opn.OPER_NAMES,
     '') ~ '剖宫产|剖腹产'
)
ORDER BY
m.ENCOUNTER_ID,
m.HOSPITAL_SOID,
m.HOSP_SCOPE_SOID,
sm.operadate NULLS LAST
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_03_surg_key
ON tmp.tmp_obs_qctag_cs_rec_03_surg (ENCOUNTER_ID,
     HOSPITAL_SOID,
     HOSP_SCOPE_SOID);
-- ============================================================
-- S05: 孕产次与妊娠信息临时表（从 _main 驱动）
-- 孕产次/孕周来源：ods_win60.inp_emr_section_data_element 结构化数据元
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_04a_elem;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_04a_elem
(
ENCOUNTER_ID_TEXT varchar(64),
GRAVIDITY smallint,
PARITY smallint,
GESTATIONAL_WEEKS numeric(9,
     2)
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_04a_elem
(
ENCOUNTER_ID_TEXT,
GRAVIDITY,
PARITY,
GESTATIONAL_WEEKS
)
SELECT
CAST(de.encounter_id AS VARCHAR) AS ENCOUNTER_ID_TEXT,
CAST(MAX(
CASE 
WHEN de.inp_emr_data_element_name ~ '孕次|gravidity|孕产次'
THEN de.data_element_value_num 
END) AS smallint) AS GRAVIDITY,
CAST(MAX(
CASE 
WHEN de.inp_emr_data_element_name ~ '产次|parity'
THEN de.data_element_value_num 
END) AS smallint) AS PARITY,
CAST(MAX(
CASE 
WHEN de.inp_emr_data_element_name ~ '孕周|gestational'
THEN de.data_element_value_num 
END) AS numeric(9,
     2)) AS GESTATIONAL_WEEKS
FROM ods_win60.inp_emr_section_data_element de
WHERE
COALESCE(de.is_del,
     0) = 0
AND de.inp_emr_data_element_name ~ '孕次|产次|孕周|gravidity|parity|gestational'
GROUP BY
de.encounter_id
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_04a_elem_key
ON tmp.tmp_obs_qctag_cs_rec_04a_elem (ENCOUNTER_ID_TEXT);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_04_obs;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_04_obs
(
ENCOUNTER_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
GRAVIDITY SMALLINT,
PARITY SMALLINT,
GEST_WK_GE28_FLAG varchar(8),
PRIMIPARA_FLAG varchar(8),
MAT_REQ_FLAG varchar(8),
VAG_FAIL_CS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_04_obs
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
GRAVIDITY,
PARITY,
GEST_WK_GE28_FLAG,
PRIMIPARA_FLAG,
MAT_REQ_FLAG,
VAG_FAIL_CS_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
COALESCE(el.GRAVIDITY,
     0)::SMALLINT AS GRAVIDITY,
COALESCE(el.PARITY,
     0)::SMALLINT AS PARITY,
CASE 
WHEN COALESCE(el.GESTATIONAL_WEEKS,
     0) >= 28
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
CASE 
WHEN COALESCE(el.PARITY,
     0) = 0
OR (COALESCE(el.GRAVIDITY,
     0) = 1 
AND COALESCE(el.PARITY,
     0) <= 1)
THEN '98175' 
ELSE '98176' 
END AS PRIMIPARA_FLAG,
COALESCE(em.MAT_REQ_FLAG,
     '98176') AS MAT_REQ_FLAG,
COALESCE(em.VAG_FAIL_CS_FLAG,
     '98176') AS VAG_FAIL_CS_FLAG
FROM tmp.tmp_obs_qctag_cs_rec_main m
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_04a_elem el
ON m.ENCOUNTER_ID = el.ENCOUNTER_ID_TEXT
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_02b_emr em
ON m.ENCOUNTER_ID = em.ENCOUNTER_ID_TEXT
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_04_obs_key
ON tmp.tmp_obs_qctag_cs_rec_04_obs (ENCOUNTER_ID,
     HOSPITAL_SOID,
     HOSP_SCOPE_SOID);
-- ============================================================
-- S06: 新生儿信息临时表（从 _main 驱动）
-- ods_win60.inpat_encounter_newborn 为关联表，新生儿临床数据通过
-- newborn_admitted_encounter_id 关联 ods_win60.inpatient_encounter 获取
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_05_nb;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_05_nb
(
ENCOUNTER_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
NEWBORN_COUNT numeric(9,
     2),
NEONAT_DEATH_FLAG varchar(8),
NEWBORN_DEATH_COUNT numeric(9,
     2),
NEONAT_TRAUMA_FLAG varchar(8),
NEONAT_TRAUMA_COUNT numeric(9,
     2),
NB1_APGAR_5MIN_LT7_FLAG varchar(8),
NB2_APGAR_5MIN_LT7_FLAG varchar(8),
NB3_APGAR_5MIN_LT7_FLAG varchar(8),
NB4_APGAR_5MIN_LT7_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_05_nb
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
NEWBORN_COUNT,
NEONAT_DEATH_FLAG,
NEWBORN_DEATH_COUNT,
NEONAT_TRAUMA_FLAG,
NEONAT_TRAUMA_COUNT,
NB1_APGAR_5MIN_LT7_FLAG,
NB2_APGAR_5MIN_LT7_FLAG,
NB3_APGAR_5MIN_LT7_FLAG,
NB4_APGAR_5MIN_LT7_FLAG
)
SELECT
m.ENCOUNTER_ID,
m.HOSPITAL_SOID,
m.HOSP_SCOPE_SOID,
COUNT(DISTINCT nb.newborn_admitted_encounter_id)::numeric(9,
     2) AS NEWBORN_COUNT,
CASE 
WHEN COUNT(
CASE 
WHEN ie_nb.inpatient_status = '5' 
OR dd_nb.discharge_outcome_code IN ('5',
     '6') 
THEN 1 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS NEONAT_DEATH_FLAG,
COUNT(
CASE 
WHEN ie_nb.inpatient_status = '5' 
OR dd_nb.discharge_outcome_code IN ('5',
     '6') 
THEN 1 
END)::numeric(9,
     2) AS NEWBORN_DEATH_COUNT,
CASE 
WHEN COUNT(
CASE 
WHEN dx_nb.diagnosis_no ~ '^(P10|P11|P12|P13|P14|P15)'
OR dx_nb.diagnosis_desc ~ '产伤|分娩损伤|锁骨骨折|臂丛神经损伤|头颅血肿'
THEN 1 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS NEONAT_TRAUMA_FLAG,
COUNT(
CASE 
WHEN dx_nb.diagnosis_no ~ '^(P10|P11|P12|P13|P14|P15)'
OR dx_nb.diagnosis_desc ~ '产伤|分娩损伤|锁骨骨折|臂丛神经损伤|头颅血肿'
THEN 1 
END)::numeric(9,
     2) AS NEONAT_TRAUMA_COUNT,
'98176' AS NB1_APGAR_5MIN_LT7_FLAG,
'98176' AS NB2_APGAR_5MIN_LT7_FLAG,
'98176' AS NB3_APGAR_5MIN_LT7_FLAG,
'98176' AS NB4_APGAR_5MIN_LT7_FLAG
FROM tmp.tmp_obs_qctag_cs_rec_main m
LEFT JOIN ods_win60.inpat_encounter_newborn nb
ON m.source_encounter_id = nb.mother_encounter_id
AND m.source_hospital_soid = nb.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie_nb
ON nb.newborn_admitted_encounter_id = ie_nb.encounter_id
AND nb.hospital_soid = ie_nb.hospital_soid
LEFT JOIN ods_win60.inpat_discharge dd_nb
ON nb.newborn_admitted_encounter_id = dd_nb.encounter_id
AND nb.hospital_soid = dd_nb.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx_nb
ON nb.newborn_admitted_encounter_id = dx_nb.encounter_id
AND nb.hospital_soid = dx_nb.hospital_soid
WHERE
COALESCE(nb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.HOSPITAL_SOID,
m.HOSP_SCOPE_SOID
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_05_nb_key
ON tmp.tmp_obs_qctag_cs_rec_05_nb (ENCOUNTER_ID,
     HOSPITAL_SOID,
     HOSP_SCOPE_SOID);
-- ============================================================
-- S07: 输血标记临时表（从 _main 驱动）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_06_blood;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_06_blood
(
ENCOUNTER_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
BLOOD_TRANS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_06_blood
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
BLOOD_TRANS_FLAG
)
SELECT
m.ENCOUNTER_ID,
m.HOSPITAL_SOID,
m.HOSP_SCOPE_SOID,
CASE 
WHEN COUNT(oi.cli_order_item_id) > 0 
THEN '98175' 
ELSE '98176' 
END AS BLOOD_TRANS_FLAG
FROM tmp.tmp_obs_qctag_cs_rec_main m
LEFT JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
AND (oi.order_item_content like '%输血%' or oi.CS_NAME like '%输血%')
WHERE
oi.cli_order_item_id IS NULL
OR COALESCE(oi.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.HOSPITAL_SOID,
m.HOSP_SCOPE_SOID
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_06_blood_key
ON tmp.tmp_obs_qctag_cs_rec_06_blood (ENCOUNTER_ID,
     HOSPITAL_SOID,
     HOSP_SCOPE_SOID);
-- ============================================================
-- S08: 出院后死亡 + 31天内非预期再住院标记（从 _main 驱动）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_07_disch;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_07_disch
(
ENCOUNTER_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
DISCH_DEATH_FLAG varchar(8),
UNPLAN_READMIT31D_FLAG varchar(8),
DEATH_AT TIMESTAMP
);
INSERT INTO tmp.tmp_obs_qctag_cs_rec_07_disch
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
DISCH_DEATH_FLAG,
UNPLAN_READMIT31D_FLAG,
DEATH_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN CAST(ie.inpatient_status AS VARCHAR) = '5'
OR CAST(dd.discharge_outcome_code AS VARCHAR) IN ('5',
     '6')
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS DISCH_DEATH_FLAG,
'98176' AS UNPLAN_READMIT31D_FLAG,
     -- 待确认：31天非预期再住院需跨就诊关联
MAX(
CASE 
WHEN CAST(ie.inpatient_status AS VARCHAR) = '5'
OR CAST(dd.discharge_outcome_code AS VARCHAR) IN ('5',
     '6')
THEN ie.discharged_from_hospital_at 
END) AS DEATH_AT
FROM tmp.tmp_obs_qctag_cs_rec_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpat_discharge dd
ON m.source_encounter_id = dd.encounter_id
AND m.source_hospital_soid = dd.hospital_soid
GROUP BY
m.ENCOUNTER_ID,
m.HOSPITAL_SOID,
m.HOSP_SCOPE_SOID
;
CREATE INDEX idx_tmp_obs_qctag_cs_rec_07_disch_key
ON tmp.tmp_obs_qctag_cs_rec_07_disch (ENCOUNTER_ID,
     HOSPITAL_SOID,
     HOSP_SCOPE_SOID);
-- ============================================================
-- S99: 业务结果临时表 _final —— 从已生成业务临时表驱动
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_cs_rec_final;
CREATE TABLE tmp.tmp_obs_qctag_cs_rec_final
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
LOS_DAYS numeric(9,
     2),
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
GRAVIDITY SMALLINT,
PARITY SMALLINT,
GEST_WK_GE28_FLAG varchar(8),
PRIMIPARA_FLAG varchar(8),
CS_FLAG varchar(8),
PEVAL_FLAG varchar(8),
MAT_REQ_FLAG varchar(8),
FD_IND_FLAG varchar(8),
VAG_FAIL_CS_FLAG varchar(8),
SCAR_UT_FLAG varchar(8),
PPH_FLAG varchar(8),
BLOOD_TRANS_FLAG varchar(8),
DELIV_COMPL_FLAG varchar(8),
HYS_REM_FLAG varchar(8),
SURG_OPRT_CODE varchar(64),
SURG_OPRT_NO varchar(128),
SURG_OPRT_NAME varchar(256),
SURGICAL_INCISION_LEVEL_CODE varchar(64),
SURGICAL_INCISION_LEVEL_NO varchar(64),
SURGICAL_INCISION_LEVEL_NAME varchar(128),
INCIS_C2_SURG_FLAG varchar(8),
WOUND_HEAL_A_FLAG varchar(8),
NEWBORN_COUNT numeric(9,
     2),
NEONAT_DEATH_FLAG varchar(8),
NEWBORN_DEATH_COUNT numeric(9,
     2),
NEONAT_TRAUMA_FLAG varchar(8),
NEONAT_TRAUMA_COUNT numeric(9,
     2),
NB1_APGAR_5MIN_LT7_FLAG varchar(8),
NB2_APGAR_5MIN_LT7_FLAG varchar(8),
NB3_APGAR_5MIN_LT7_FLAG varchar(8),
NB4_APGAR_5MIN_LT7_FLAG varchar(8),
DISCH_DEATH_FLAG varchar(8),
DEATH_FLAG varchar(8),
DEATH_AT TIMESTAMP,
UNPLAN_REOP_FLAG varchar(8),
UNPLAN_READMIT31D_FLAG varchar(8),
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
INSERT INTO tmp.tmp_obs_qctag_cs_rec_final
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
LOS_DAYS,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
GRAVIDITY,
PARITY,
GEST_WK_GE28_FLAG,
PRIMIPARA_FLAG,
CS_FLAG,
PEVAL_FLAG,
MAT_REQ_FLAG,
FD_IND_FLAG,
VAG_FAIL_CS_FLAG,
SCAR_UT_FLAG,
PPH_FLAG,
BLOOD_TRANS_FLAG,
DELIV_COMPL_FLAG,
HYS_REM_FLAG,
SURG_OPRT_CODE,
SURG_OPRT_NO,
SURG_OPRT_NAME,
SURGICAL_INCISION_LEVEL_CODE,
SURGICAL_INCISION_LEVEL_NO,
SURGICAL_INCISION_LEVEL_NAME,
INCIS_C2_SURG_FLAG,
WOUND_HEAL_A_FLAG,
NEWBORN_COUNT,
NEONAT_DEATH_FLAG,
NEWBORN_DEATH_COUNT,
NEONAT_TRAUMA_FLAG,
NEONAT_TRAUMA_COUNT,
NB1_APGAR_5MIN_LT7_FLAG,
NB2_APGAR_5MIN_LT7_FLAG,
NB3_APGAR_5MIN_LT7_FLAG,
NB4_APGAR_5MIN_LT7_FLAG,
DISCH_DEATH_FLAG,
DEATH_FLAG,
DEATH_AT,
UNPLAN_REOP_FLAG,
UNPLAN_READMIT31D_FLAG,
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
b.ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE,
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID,
b.FULL_NAME,
b.BIRTH_DATE,
b.ADMITTED_AT,
b.DISCHARGED_AT,
b.STAT_DATE,
b.LOS_DAYS,
b.DEPT_ID,
b.DEPT_NO,
b.DEPT_NAME,
COALESCE(o.GRAVIDITY,
     0)::SMALLINT AS GRAVIDITY,
COALESCE(o.PARITY,
     0)::SMALLINT AS PARITY,
COALESCE(o.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
COALESCE(o.PRIMIPARA_FLAG,
     '98176') AS PRIMIPARA_FLAG,
COALESCE(d.CS_FLAG,
     '98176') AS CS_FLAG,
COALESCE(d.PEVAL_FLAG,
     '98176') AS PEVAL_FLAG,
COALESCE(o.MAT_REQ_FLAG,
     '98176') AS MAT_REQ_FLAG,
COALESCE(d.FD_IND_FLAG,
     '98176') AS FD_IND_FLAG,
COALESCE(o.VAG_FAIL_CS_FLAG,
     '98176') AS VAG_FAIL_CS_FLAG,
COALESCE(d.SCAR_UT_FLAG,
     '98176') AS SCAR_UT_FLAG,
COALESCE(d.PPH_FLAG,
     '98176') AS PPH_FLAG,
COALESCE(bl.BLOOD_TRANS_FLAG,
     '98176') AS BLOOD_TRANS_FLAG,
COALESCE(d.DELIV_COMPL_FLAG,
     '98176') AS DELIV_COMPL_FLAG,
COALESCE(d.HYS_REM_FLAG,
     '98176') AS HYS_REM_FLAG,
COALESCE(s.SURG_OPRT_CODE,
     '') AS SURG_OPRT_CODE,
COALESCE(s.SURG_OPRT_NO,
     '') AS SURG_OPRT_NO,
COALESCE(s.SURG_OPRT_NAME,
     '') AS SURG_OPRT_NAME,
COALESCE(s.SURGICAL_INCISION_LEVEL_CODE,
     '') AS SURGICAL_INCISION_LEVEL_CODE,
inc_level_vs.value_no AS SURGICAL_INCISION_LEVEL_NO,
inc_level_vs.value_desc AS SURGICAL_INCISION_LEVEL_NAME,
COALESCE(s.INCIS_C2_SURG_FLAG,
     '98176') AS INCIS_C2_SURG_FLAG,
COALESCE(s.WOUND_HEAL_A_FLAG,
     '98176') AS WOUND_HEAL_A_FLAG,
COALESCE(nb.NEWBORN_COUNT,
     0) AS NEWBORN_COUNT,
COALESCE(nb.NEONAT_DEATH_FLAG,
     '98176') AS NEONAT_DEATH_FLAG,
COALESCE(nb.NEWBORN_DEATH_COUNT,
     0) AS NEWBORN_DEATH_COUNT,
COALESCE(nb.NEONAT_TRAUMA_FLAG,
     '98176') AS NEONAT_TRAUMA_FLAG,
COALESCE(nb.NEONAT_TRAUMA_COUNT,
     0) AS NEONAT_TRAUMA_COUNT,
COALESCE(nb.NB1_APGAR_5MIN_LT7_FLAG,
     '98176') AS NB1_APGAR_5MIN_LT7_FLAG,
COALESCE(nb.NB2_APGAR_5MIN_LT7_FLAG,
     '98176') AS NB2_APGAR_5MIN_LT7_FLAG,
COALESCE(nb.NB3_APGAR_5MIN_LT7_FLAG,
     '98176') AS NB3_APGAR_5MIN_LT7_FLAG,
COALESCE(nb.NB4_APGAR_5MIN_LT7_FLAG,
     '98176') AS NB4_APGAR_5MIN_LT7_FLAG,
COALESCE(dd.DISCH_DEATH_FLAG,
     '98176') AS DISCH_DEATH_FLAG,
COALESCE(d.DEATH_FLAG,
     '98176') AS DEATH_FLAG,
dd.DEATH_AT,
COALESCE(s.UNPLAN_REOP_FLAG,
     '98176') AS UNPLAN_REOP_FLAG,
COALESCE(dd.UNPLAN_READMIT31D_FLAG,
     '98176') AS UNPLAN_READMIT31D_FLAG,
b.CURRENT_STATUS,
b.HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID,
b.HOSPITAL_SOID,
b.SYS_SOID,
0::SMALLINT AS IS_DEL,
NOW() AS CREATED_AT,
NOW() AS MODIFIED_AT,
'ODS' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
NOW() AS LOCAL_CREATED_AT,
NOW() AS LOCAL_MODIFIED_AT,
CAST(m.SOURCE_TABLE_CREATED_AT AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
NULL::varchar AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_obs_qctag_cs_rec_01_base b
INNER JOIN tmp.tmp_obs_qctag_cs_rec_main m
ON b.ENCOUNTER_ID = m.ENCOUNTER_ID
AND b.HOSPITAL_SOID = m.HOSPITAL_SOID
AND b.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_02_dx d
ON b.ENCOUNTER_ID = d.ENCOUNTER_ID
AND b.HOSPITAL_SOID = d.HOSPITAL_SOID
AND b.HOSP_SCOPE_SOID = d.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_03_surg s
ON b.ENCOUNTER_ID = s.ENCOUNTER_ID
AND b.HOSPITAL_SOID = s.HOSPITAL_SOID
AND b.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_04_obs o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
AND b.HOSPITAL_SOID = o.HOSPITAL_SOID
AND b.HOSP_SCOPE_SOID = o.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_05_nb nb
ON b.ENCOUNTER_ID = nb.ENCOUNTER_ID
AND b.HOSPITAL_SOID = nb.HOSPITAL_SOID
AND b.HOSP_SCOPE_SOID = nb.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_06_blood bl
ON b.ENCOUNTER_ID = bl.ENCOUNTER_ID
AND b.HOSPITAL_SOID = bl.HOSPITAL_SOID
AND b.HOSP_SCOPE_SOID = bl.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_cs_rec_07_disch dd
ON b.ENCOUNTER_ID = dd.ENCOUNTER_ID
AND b.HOSPITAL_SOID = dd.HOSPITAL_SOID
AND b.HOSP_SCOPE_SOID = dd.HOSP_SCOPE_SOID
LEFT JOIN public.value_set enc_type_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set inc_level_vs
ON CAST(s.SURGICAL_INCISION_LEVEL_CODE AS VARCHAR) = inc_level_vs.value_id
;
-- ============================================================
-- DELETE + INSERT: 最终写入目标表
-- ============================================================
DELETE 
FROM public.OBS_QCTAG_CS_REC t
USING tmp.tmp_obs_qctag_cs_rec_main m
WHERE
t.ENCOUNTER_ID = m.ENCOUNTER_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.OBS_QCTAG_CS_REC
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
LOS_DAYS,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
GRAVIDITY,
PARITY,
GEST_WK_GE28_FLAG,
PRIMIPARA_FLAG,
CS_FLAG,
PEVAL_FLAG,
MAT_REQ_FLAG,
FD_IND_FLAG,
VAG_FAIL_CS_FLAG,
SCAR_UT_FLAG,
PPH_FLAG,
BLOOD_TRANS_FLAG,
DELIV_COMPL_FLAG,
HYS_REM_FLAG,
SURG_OPRT_CODE,
SURG_OPRT_NO,
SURG_OPRT_NAME,
SURGICAL_INCISION_LEVEL_CODE,
SURGICAL_INCISION_LEVEL_NO,
SURGICAL_INCISION_LEVEL_NAME,
INCIS_C2_SURG_FLAG,
WOUND_HEAL_A_FLAG,
NEWBORN_COUNT,
NEONAT_DEATH_FLAG,
NEWBORN_DEATH_COUNT,
NEONAT_TRAUMA_FLAG,
NEONAT_TRAUMA_COUNT,
NB1_APGAR_5MIN_LT7_FLAG,
NB2_APGAR_5MIN_LT7_FLAG,
NB3_APGAR_5MIN_LT7_FLAG,
NB4_APGAR_5MIN_LT7_FLAG,
DISCH_DEATH_FLAG,
DEATH_FLAG,
DEATH_AT,
UNPLAN_REOP_FLAG,
UNPLAN_READMIT31D_FLAG,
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
f.ENCOUNTER_ID,
                       -- 就诊ID
f.ENCOUNTER_TYPE_CODE,
                -- 就诊类型代码
f.ENCOUNTER_TYPE_NO,
                  -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME,
                -- 就诊类型名称
f.PERSON_ID,
                          -- 患者ID
f.FULL_NAME,
                          -- 患者姓名
f.BIRTH_DATE,
                         -- 出生日期
f.ADMITTED_AT,
                        -- 入院时间
f.DISCHARGED_AT,
                      -- 出院时间
f.STAT_DATE,
                          -- 统计日期
f.LOS_DAYS,
                           -- 住院天数
f.DEPT_ID,
                            -- 科室ID
f.DEPT_NO,
                            -- 科室编号
f.DEPT_NAME,
                          -- 科室名称
f.GRAVIDITY,
                          -- 孕次
f.PARITY,
                             -- 产次
f.GEST_WK_GE28_FLAG,
                  -- 妊娠>=28周标志
f.PRIMIPARA_FLAG,
                     -- 初产妇标志
f.CS_FLAG,
                            -- 剖宫产标志
f.PEVAL_FLAG,
                         -- 产前评估完成标志
f.MAT_REQ_FLAG,
                       -- 孕妇要求手术标志
f.FD_IND_FLAG,
                        -- 胎儿窘迫指征标志
f.VAG_FAIL_CS_FLAG,
                   -- 阴道试产失败转剖宫产标志
f.SCAR_UT_FLAG,
                       -- 瘢痕子宫标志
f.PPH_FLAG,
                           -- 产后出血标志
f.BLOOD_TRANS_FLAG,
                   -- 输血治疗标志
f.DELIV_COMPL_FLAG,
                   -- 分娩并发症标志
f.HYS_REM_FLAG,
                       -- 子宫切除标志
f.SURG_OPRT_CODE,
                     -- 手术操作编码
f.SURG_OPRT_NO,
                       -- 手术操作编号
f.SURG_OPRT_NAME,
                     -- 手术操作名称
f.SURGICAL_INCISION_LEVEL_CODE,
       -- 手术切口等级代码
f.SURGICAL_INCISION_LEVEL_NO,
         -- 手术切口等级编号
f.SURGICAL_INCISION_LEVEL_NAME,
       -- 手术切口等级名称
f.INCIS_C2_SURG_FLAG,
                 -- Ⅱ类切口手术标志
f.WOUND_HEAL_A_FLAG,
                  -- 切口甲级愈合标志
f.NEWBORN_COUNT,
                      -- 新生儿数量
f.NEONAT_DEATH_FLAG,
                  -- 新生儿死亡标志
f.NEWBORN_DEATH_COUNT,
                -- 新生儿死亡数量
f.NEONAT_TRAUMA_FLAG,
                 -- 新生儿产伤标志
f.NEONAT_TRAUMA_COUNT,
                -- 新生儿产伤数量
f.NB1_APGAR_5MIN_LT7_FLAG,
            -- 第1新生儿5分钟Apgar<7标志
f.NB2_APGAR_5MIN_LT7_FLAG,
            -- 第2新生儿5分钟Apgar<7标志
f.NB3_APGAR_5MIN_LT7_FLAG,
            -- 第3新生儿5分钟Apgar<7标志
f.NB4_APGAR_5MIN_LT7_FLAG,
            -- 第4新生儿5分钟Apgar<7标志
f.DISCH_DEATH_FLAG,
                   -- 出院死亡标志
f.DEATH_FLAG,
                         -- 死亡标志
f.DEATH_AT,
                           -- 死亡时间
f.UNPLAN_REOP_FLAG,
                   -- 非计划重返手术室标志
f.UNPLAN_READMIT31D_FLAG,
             -- 出院后0-31天非预期再住院标志
f.CURRENT_STATUS,
                     -- 当前状态
f.HOSPITAL_AREA_ID,
                   -- 院区ID
f.HOSPITAL_AREA_NO,
                   -- 院区编号
f.HOSP_SCOPE_SOID,
                    -- 机构SOID
f.HOSPITAL_SOID,
                      -- 院区SOID
f.SYS_SOID,
                           -- 系统SOID
f.IS_DEL,
                             -- 删除标志
f.CREATED_AT,
                         -- 创建时间
f.MODIFIED_AT,
                        -- 修改时间
f.SYS_DATA_SOURCE,
                    -- 系统数据来源
f.IS_SYNC,
                            -- 同步标志
f.LOCAL_CREATED_AT,
                   -- 本地创建时间
f.LOCAL_MODIFIED_AT,
                  -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT,
            -- 源表创建时间
f.LOCAL_TABLE_CREATED_AT          -- 本地表创建时间
FROM tmp.tmp_obs_qctag_cs_rec_final f
;
```

## 子作业 2 (job500795463046785027 - OBS_QCTAG_MATERNAL_REC_60)

目标表：PUBLIC.OBS_QCTAG_MATERNAL_REC


```sql
-- ============================================================
-- OBS_QCTAG_MATERNAL_REC 产科专业 HDW 抽取脚本
-- 目标表: public.OBS_QCTAG_MATERNAL_REC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径来源: 桌面 01 质量指标核查协作.xlsx 产科专业 ODS_SQL 列
-- 说明: 观察文书按 ODS_SQL 使用 inpat_obs_doc_section.doc_section_data_cotent JSON 解析；医嘱内容按 ODS_SQL 使用 inp_cli_order_item.cs_name
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_main;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_main
(
ENCOUNTER_ID NUMERIC(19,
     0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_main
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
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
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON oi.cli_order_id = ord.cli_order_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ord.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
bd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON ie.encounter_id = nb.mother_encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
nb.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_obs_doc_section ds
ON ie.encounter_id = ds.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ds.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.maternity_delivery md
ON ie.encounter_id = md.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
md.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.maternity_delivery md
ON ie.encounter_id = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mnb.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_obs_delivery od
ON ie.encounter_id = od.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
od.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_main_key ON tmp.tmp_obs_qctag_maternal_rec_main(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_01_base;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_01_base
(
ENCOUNTER_ID NUMERIC(19,
     0),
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
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL SMALLINT,
SOURCE_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_01_base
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
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
SOURCE_TABLE_CREATED_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
ie.first_admitted_to_ward_at AS ADMITTED_AT,
ie.discharged_from_hospital_at AS DISCHARGED_AT,
CAST(ie.discharged_from_hospital_at AS DATE) AS STAT_DATE,
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
ie.current_dept_no AS DEPT_NO,
ie.current_dept_name AS DEPT_NAME,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL,
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
LEFT JOIN public.value_set et_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = et_vs.value_id;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_01_key ON tmp.tmp_obs_qctag_maternal_rec_01_base(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02c_anes;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02_dlv;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_02_dlv
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
GEST_WK SMALLINT,
GEST_WK_GE28_FLAG varchar(8),
PRIMIPARA_FLAG varchar(8),
CESAREAN_FLAG varchar(8),
VAGINAL_DELIV_FLAG varchar(8),
MACROSOMIA_FLAG varchar(8),
LIVE_BIRTH_FLAG varchar(8),
DELIV_MODE_CODE varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_02_dlv
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
GEST_WK,
GEST_WK_GE28_FLAG,
PRIMIPARA_FLAG,
CESAREAN_FLAG,
VAGINAL_DELIV_FLAG,
MACROSOMIA_FLAG,
LIVE_BIRTH_FLAG,
DELIV_MODE_CODE
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(MAX(mnb.mat_dlv_gestation_weeks) AS SMALLINT) AS GEST_WK,
CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.birth_order = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PRIMIPARA_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.delivery_mode_code IN (956897,
     50752) 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CESAREAN_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.delivery_mode_code IN (50750) 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VAGINAL_DELIV_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.birth_weight >= 4 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS MACROSOMIA_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
OR mnb.birth_weight >= 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG,
CAST(MAX(mnb.delivery_mode_code) AS VARCHAR) AS DELIV_MODE_CODE
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_02_key ON tmp.tmp_obs_qctag_maternal_rec_02_dlv(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
PLC_ABRUPT_FLAG varchar(8),
PUERP_INFECT_FLAG varchar(8),
PUERP_GRAV_INFECT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
PLC_ABRUPT_FLAG,
PUERP_INFECT_FLAG,
PUERP_GRAV_INFECT_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%胎盘早剥%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PLC_ABRUPT_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%产褥感染%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PUERP_INFECT_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%产褥感染%'
AND (dx.diagnosis_desc LIKE '%重%' 
OR dx.diagnosis_desc LIKE '%严重%')
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PUERP_GRAV_INFECT_FLAG
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
WHERE
COALESCE(dx.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_02b_key ON tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02c_anes;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_02c_anes
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
ANES_METHOD_ID varchar(64),
ANES_MODE_NO varchar(32),
ANES_MODE_NAME varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_02c_anes
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
ANES_METHOD_ID,
ANES_MODE_NO,
ANES_MODE_NAME
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(MAX(od.analgesia_codes) AS VARCHAR) AS ANES_METHOD_ID,
CAST(MAX(od.analgesia_codes) AS VARCHAR) AS ANES_MODE_NO,
CAST(MAX(od.analgesia_codes) AS VARCHAR) AS ANES_MODE_NAME
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.inpat_obs_delivery od
ON m.ENCOUNTER_ID = od.encounter_id
WHERE
COALESCE(od.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_02c_key ON tmp.tmp_obs_qctag_maternal_rec_02c_anes(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_03_order;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_03_order
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
CS_NAME varchar(2000),
ORDER_AT TIMESTAMP
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_03_order
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
CS_NAME,
ORDER_AT
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(oi.cs_name AS VARCHAR) AS CS_NAME,
CAST(COALESCE(ord.start_at,
     ord.created_at) AS TIMESTAMP) AS ORDER_AT
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID = oi.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON oi.cli_order_id = ord.cli_order_id
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(ord.is_del,
     0) = 0
AND COALESCE(ord.cli_order_status,
     0) <> 98440;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_03_key ON tmp.tmp_obs_qctag_maternal_rec_03_order(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_04_order_flag;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_04_order_flag
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
CESAREAN_FLAG varchar(8),
DELIVERY_ORDER_FLAG varchar(8),
SPINAL_ANES_FLAG varchar(8),
HYSTERECTOMY_FLAG varchar(8),
DEATH_ORDER_FLAG varchar(8),
INDUCE_AT TIMESTAMP,
CESAREAN_AT TIMESTAMP,
CERVIX_EXAM_AT TIMESTAMP
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_04_order_flag
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
CESAREAN_FLAG,
DELIVERY_ORDER_FLAG,
SPINAL_ANES_FLAG,
HYSTERECTOMY_FLAG,
DEATH_ORDER_FLAG,
INDUCE_AT,
CESAREAN_AT,
CERVIX_EXAM_AT
)
SELECT
o.ENCOUNTER_ID AS ENCOUNTER_ID,
o.SYS_SOID AS SYS_SOID,
o.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%剖宫产术%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CESAREAN_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%分娩%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DELIVERY_ORDER_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%分娩镇痛%' 
OR o.CS_NAME LIKE '%硬膜外%' 
OR o.CS_NAME LIKE '%蛛网膜%' 
OR o.CS_NAME LIKE '%腰硬联合%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SPINAL_ANES_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%子宫切除术%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS HYSTERECTOMY_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%死亡%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DEATH_ORDER_FLAG,
MAX(
CASE 
WHEN o.CS_NAME LIKE '%引产%' 
THEN o.ORDER_AT 
END) AS INDUCE_AT,
MAX(
CASE 
WHEN o.CS_NAME LIKE '%剖宫产术%' 
THEN o.ORDER_AT 
END) AS CESAREAN_AT,
MAX(
CASE 
WHEN o.CS_NAME LIKE '%宫颈内口探查术%' 
THEN o.ORDER_AT 
END) AS CERVIX_EXAM_AT
FROM tmp.tmp_obs_qctag_maternal_rec_03_order o
GROUP BY
o.ENCOUNTER_ID,
o.SYS_SOID,
o.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_04_key ON tmp.tmp_obs_qctag_maternal_rec_04_order_flag(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_05_bill;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_05_bill
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
BLOOD_TRANS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_05_bill
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
BLOOD_TRANS_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN bd.billing_resource_name LIKE '%输血%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS BLOOD_TRANS_FLAG
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.inpatient_bill_detail bd
ON m.ENCOUNTER_ID = bd.encounter_id
WHERE
COALESCE(bd.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_05_key ON tmp.tmp_obs_qctag_maternal_rec_05_bill(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_06_newborn;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_06_newborn
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
HAS_NEWBORN_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_06_newborn
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
HAS_NEWBORN_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN nb.mother_encounter_id IS NOT NULL 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS HAS_NEWBORN_FLAG
FROM tmp.tmp_obs_qctag_maternal_rec_main m
LEFT JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.mother_encounter_id
WHERE
COALESCE(nb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_06_key ON tmp.tmp_obs_qctag_maternal_rec_06_newborn(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_07_doc_json;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_07_doc_json
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
CONCEPT_ID varchar(64),
ELEMENT_VALUE varchar(4000)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_07_doc_json
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
CONCEPT_ID,
ELEMENT_VALUE
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(j.concept_id AS VARCHAR) AS CONCEPT_ID,
CAST(j.element_value AS VARCHAR) AS ELEMENT_VALUE
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.inpat_obs_doc_section t
ON m.ENCOUNTER_ID = t.encounter_id
CROSS 
JOIN jsonb_to_recordset(CAST(t.doc_section_data_cotent AS JSONB)) AS j(concept_id TEXT,
     element_value TEXT)
WHERE
COALESCE(t.is_del,
     0) = 0
AND t.doc_section_data_cotent IS NOT NULL
AND j.element_value IS NOT NULL;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_07_key ON tmp.tmp_obs_qctag_maternal_rec_07_doc_json(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_08_blood_loss;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_08_blood_loss
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
BLOOD_LOSS_24H_ML NUMERIC(9,
     2),
SEVERE_PPH_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_08_blood_loss
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
BLOOD_LOSS_24H_ML,
SEVERE_PPH_FLAG
)
SELECT
d.ENCOUNTER_ID AS ENCOUNTER_ID,
d.SYS_SOID AS SYS_SOID,
d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(MAX(CAST(TRIM(d.ELEMENT_VALUE) AS NUMERIC)) AS NUMERIC(9,
     2)) AS BLOOD_LOSS_24H_ML,
CASE 
WHEN MAX(CAST(TRIM(d.ELEMENT_VALUE) AS NUMERIC)) >= 1000 
THEN '98175' 
ELSE '98176' 
END AS SEVERE_PPH_FLAG
FROM tmp.tmp_obs_qctag_maternal_rec_07_doc_json d
WHERE
d.CONCEPT_ID IN ('399339889',
     '399339890')
AND TRIM(d.ELEMENT_VALUE) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
GROUP BY
d.ENCOUNTER_ID,
d.SYS_SOID,
d.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_08_key ON tmp.tmp_obs_qctag_maternal_rec_08_blood_loss(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_99_final;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_99_final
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
GRAVIDITY SMALLINT,
PARITY SMALLINT,
GESTATIONAL_WEEK SMALLINT,
GEST_WK_GE28_FLAG varchar(8),
PRIMIPARA_FLAG varchar(8),
PRETERM_FLAG varchar(8),
EARLY_PRETERM_FLAG varchar(8),
DELIV_MODE_CODE varchar(64),
DELIV_MODE_NO varchar(32),
DELIV_MODE_NAME varchar(64),
CESAREAN_FLAG varchar(8),
VAGINAL_DELIV_FLAG varchar(8),
CONV_CSEC_FLAG varchar(8),
ANES_METHOD_ID varchar(64),
ANES_MODE_NO varchar(32),
ANES_MODE_NAME varchar(64),
SPINAL_ANES_FLAG varchar(8),
BLOOD_LOSS_24H_ML NUMERIC(9,
     2),
SEVERE_PPH_FLAG varchar(8),
BLOOD_TRANS_FLAG varchar(8),
PREG_HYSTERECTOMY_FLAG varchar(8),
UNPLAN_REOP_FLAG varchar(8),
MATERNAL_DEATH_FLAG varchar(8),
PLC_ABRUPT_FLAG varchar(8),
MACROSOMIA_FLAG varchar(8),
PUERP_INFECT_FLAG varchar(8),
PUERP_GRAV_INFECT_FLAG varchar(8),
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
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_99_final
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
GRAVIDITY,
PARITY,
GESTATIONAL_WEEK,
GEST_WK_GE28_FLAG,
PRIMIPARA_FLAG,
PRETERM_FLAG,
EARLY_PRETERM_FLAG,
DELIV_MODE_CODE,
DELIV_MODE_NO,
DELIV_MODE_NAME,
CESAREAN_FLAG,
VAGINAL_DELIV_FLAG,
CONV_CSEC_FLAG,
ANES_METHOD_ID,
ANES_MODE_NO,
ANES_MODE_NAME,
SPINAL_ANES_FLAG,
BLOOD_LOSS_24H_ML,
SEVERE_PPH_FLAG,
BLOOD_TRANS_FLAG,
PREG_HYSTERECTOMY_FLAG,
UNPLAN_REOP_FLAG,
MATERNAL_DEATH_FLAG,
PLC_ABRUPT_FLAG,
MACROSOMIA_FLAG,
PUERP_INFECT_FLAG,
PUERP_GRAV_INFECT_FLAG,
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
CAST(b.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.ADMITTED_AT AS ADMITTED_AT,
b.DISCHARGED_AT AS DISCHARGED_AT,
b.STAT_DATE AS STAT_DATE,
b.DEPT_ID AS DEPT_ID,
b.DEPT_NO AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
CAST(0 AS SMALLINT) AS GRAVIDITY,
CAST(0 AS SMALLINT) AS PARITY,
COALESCE(dl.GEST_WK,
     0) AS GESTATIONAL_WEEK,
COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
COALESCE(dl.PRIMIPARA_FLAG,
     '98176') AS PRIMIPARA_FLAG,
CASE 
WHEN COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK,
     0) < 37 
THEN '98175' 
ELSE '98176' 
END AS PRETERM_FLAG,
CASE 
WHEN COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK,
     0) < 34 
THEN '98175' 
ELSE '98176' 
END AS EARLY_PRETERM_FLAG,
COALESCE(dl.DELIV_MODE_CODE,
     '0') AS DELIV_MODE_CODE,
COALESCE(dm_vs.value_no,
     '0') AS DELIV_MODE_NO,
COALESCE(dm_vs.value_desc,
     '0') AS DELIV_MODE_NAME,
COALESCE(dl.CESAREAN_FLAG,
     '98176') AS CESAREAN_FLAG,
COALESCE(dl.VAGINAL_DELIV_FLAG,
     '98176') AS VAGINAL_DELIV_FLAG,
CASE 
WHEN o.INDUCE_AT IS NOT NULL 
AND o.CESAREAN_AT IS NOT NULL 
AND o.INDUCE_AT < o.CESAREAN_AT 
THEN '98175' 
ELSE '98176' 
END AS CONV_CSEC_FLAG,
COALESCE(anes.ANES_METHOD_ID,
     '0') AS ANES_METHOD_ID,
COALESCE(anes.ANES_MODE_NO,
     '0') AS ANES_MODE_NO,
COALESCE(anes.ANES_MODE_NAME,
     '0') AS ANES_MODE_NAME,
COALESCE(o.SPINAL_ANES_FLAG,
     '98176') AS SPINAL_ANES_FLAG,
COALESCE(bl.BLOOD_LOSS_24H_ML,
     0) AS BLOOD_LOSS_24H_ML,
COALESCE(bl.SEVERE_PPH_FLAG,
     '98176') AS SEVERE_PPH_FLAG,
CASE 
WHEN COALESCE(bill.BLOOD_TRANS_FLAG,
     '98176') = '98175' 
AND COALESCE(bl.SEVERE_PPH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS BLOOD_TRANS_FLAG,
CASE 
WHEN COALESCE(o.HYSTERECTOMY_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS PREG_HYSTERECTOMY_FLAG,
CASE 
WHEN o.CESAREAN_AT IS NOT NULL 
AND o.CERVIX_EXAM_AT IS NOT NULL
AND o.CESAREAN_AT < o.CERVIX_EXAM_AT
AND COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS UNPLAN_REOP_FLAG,
CASE 
WHEN COALESCE(o.DEATH_ORDER_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS MATERNAL_DEATH_FLAG,
COALESCE(dxf.PLC_ABRUPT_FLAG,
     '98176') AS PLC_ABRUPT_FLAG,
CASE 
WHEN COALESCE(dl.MACROSOMIA_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS MACROSOMIA_FLAG,
COALESCE(dxf.PUERP_INFECT_FLAG,
     '98176') AS PUERP_INFECT_FLAG,
COALESCE(dxf.PUERP_GRAV_INFECT_FLAG,
     '98176') AS PUERP_GRAV_INFECT_FLAG,
'1' AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_obs_qctag_maternal_rec_01_base b
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_02_dlv dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_04_order_flag o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
AND b.SYS_SOID = o.SYS_SOID
AND b.HOSP_SCOPE_SOID = o.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_05_bill bill
ON b.ENCOUNTER_ID = bill.ENCOUNTER_ID
AND b.SYS_SOID = bill.SYS_SOID
AND b.HOSP_SCOPE_SOID = bill.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_06_newborn nb
ON b.ENCOUNTER_ID = nb.ENCOUNTER_ID
AND b.SYS_SOID = nb.SYS_SOID
AND b.HOSP_SCOPE_SOID = nb.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_08_blood_loss bl
ON b.ENCOUNTER_ID = bl.ENCOUNTER_ID
AND b.SYS_SOID = bl.SYS_SOID
AND b.HOSP_SCOPE_SOID = bl.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag dxf
ON b.ENCOUNTER_ID = dxf.ENCOUNTER_ID
AND b.SYS_SOID = dxf.SYS_SOID
AND b.HOSP_SCOPE_SOID = dxf.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_02c_anes anes
ON b.ENCOUNTER_ID = anes.ENCOUNTER_ID
AND b.SYS_SOID = anes.SYS_SOID
AND b.HOSP_SCOPE_SOID = anes.HOSP_SCOPE_SOID
LEFT JOIN public.value_set dm_vs
ON dl.DELIV_MODE_CODE = dm_vs.value_id;
DELETE 
FROM public.OBS_QCTAG_MATERNAL_REC t
USING tmp.tmp_obs_qctag_maternal_rec_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;
INSERT INTO public.OBS_QCTAG_MATERNAL_REC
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
GRAVIDITY,
PARITY,
GESTATIONAL_WEEK,
GEST_WK_GE28_FLAG,
PRIMIPARA_FLAG,
PRETERM_FLAG,
EARLY_PRETERM_FLAG,
DELIV_MODE_CODE,
DELIV_MODE_NO,
DELIV_MODE_NAME,
CESAREAN_FLAG,
VAGINAL_DELIV_FLAG,
CONV_CSEC_FLAG,
ANES_METHOD_ID,
ANES_MODE_NO,
ANES_MODE_NAME,
SPINAL_ANES_FLAG,
BLOOD_LOSS_24H_ML,
SEVERE_PPH_FLAG,
BLOOD_TRANS_FLAG,
PREG_HYSTERECTOMY_FLAG,
UNPLAN_REOP_FLAG,
MATERNAL_DEATH_FLAG,
PLC_ABRUPT_FLAG,
MACROSOMIA_FLAG,
PUERP_INFECT_FLAG,
PUERP_GRAV_INFECT_FLAG,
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
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
f.PERSON_ID AS PERSON_ID,
f.FULL_NAME AS FULL_NAME,
f.BIRTH_DATE AS BIRTH_DATE,
f.ADMITTED_AT AS ADMITTED_AT,
f.DISCHARGED_AT AS DISCHARGED_AT,
f.STAT_DATE AS STAT_DATE,
f.DEPT_ID AS DEPT_ID,
f.DEPT_NO AS DEPT_NO,
f.DEPT_NAME AS DEPT_NAME,
f.GRAVIDITY AS GRAVIDITY,
f.PARITY AS PARITY,
f.GESTATIONAL_WEEK AS GESTATIONAL_WEEK,
f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
f.PRIMIPARA_FLAG AS PRIMIPARA_FLAG,
f.PRETERM_FLAG AS PRETERM_FLAG,
f.EARLY_PRETERM_FLAG AS EARLY_PRETERM_FLAG,
f.DELIV_MODE_CODE AS DELIV_MODE_CODE,
f.DELIV_MODE_NO AS DELIV_MODE_NO,
f.DELIV_MODE_NAME AS DELIV_MODE_NAME,
f.CESAREAN_FLAG AS CESAREAN_FLAG,
f.VAGINAL_DELIV_FLAG AS VAGINAL_DELIV_FLAG,
f.CONV_CSEC_FLAG AS CONV_CSEC_FLAG,
f.ANES_METHOD_ID AS ANES_METHOD_ID,
f.ANES_MODE_NO AS ANES_MODE_NO,
f.ANES_MODE_NAME AS ANES_MODE_NAME,
f.SPINAL_ANES_FLAG AS SPINAL_ANES_FLAG,
f.BLOOD_LOSS_24H_ML AS BLOOD_LOSS_24H_ML,
f.SEVERE_PPH_FLAG AS SEVERE_PPH_FLAG,
f.BLOOD_TRANS_FLAG AS BLOOD_TRANS_FLAG,
f.PREG_HYSTERECTOMY_FLAG AS PREG_HYSTERECTOMY_FLAG,
f.UNPLAN_REOP_FLAG AS UNPLAN_REOP_FLAG,
f.MATERNAL_DEATH_FLAG AS MATERNAL_DEATH_FLAG,
f.PLC_ABRUPT_FLAG AS PLC_ABRUPT_FLAG,
f.MACROSOMIA_FLAG AS MACROSOMIA_FLAG,
f.PUERP_INFECT_FLAG AS PUERP_INFECT_FLAG,
f.PUERP_GRAV_INFECT_FLAG AS PUERP_GRAV_INFECT_FLAG,
f.CURRENT_STATUS AS CURRENT_STATUS,
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
f.HOSPITAL_SOID AS HOSPITAL_SOID,
f.SYS_SOID AS SYS_SOID,
f.IS_DEL AS IS_DEL,
f.CREATED_AT AS CREATED_AT,
f.MODIFIED_AT AS MODIFIED_AT,
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
f.IS_SYNC AS IS_SYNC,
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_obs_qctag_maternal_rec_99_final f;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_99_final;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_08_blood_loss;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_07_doc_json;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_06_newborn;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_05_bill;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_04_order_flag;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_03_order;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02_dlv;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_01_base;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_main;
```

## 子作业 3 (job500795463046785029 - OBS_QCTAG_NEO_REC_60)

目标表：PUBLIC.OBS_QCTAG_NEO_REC


```sql
-- ============================================================
-- OBS_QCTAG_NEO_REC 产科专业 HDW 抽取脚本
-- 目标表: public.OBS_QCTAG_NEO_REC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径来源: 桌面 01 质量指标核查协作.xlsx 产科专业 ODS_SQL 列
-- 说明: Apgar 按 ODS_SQL 使用 inpat_obs_doc_section.doc_section_data_cotent JSON 解析；活产/足月/巨大儿按母亲诊断判定
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_main;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_main
(
ENCOUNTER_ID NUMERIC(19,
     0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_neo_rec_main
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
nb.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON nb.mother_encounter_id = dx.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
INNER JOIN ods_win60.inpat_obs_doc_section ds
ON nb.encounter_id = ds.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ds.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
INNER JOIN ods_win60.maternity_delivery md
ON nb.mother_encounter_id = md.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
md.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
INNER JOIN ods_win60.maternity_delivery md
ON nb.mother_encounter_id = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mnb.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_obs_qctag_neo_rec_main_key ON tmp.tmp_obs_qctag_neo_rec_main(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_01_base;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_01_base
(
ENCOUNTER_ID NUMERIC(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
NEWBORN_SNO SMALLINT,
FULL_NAME varchar(128),
STAT_DATE DATE,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
GENDER_CODE varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL SMALLINT,
SOURCE_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_neo_rec_01_base
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_SNO,
FULL_NAME,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
GENDER_CODE,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
SOURCE_TABLE_CREATED_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(ie.person_id,
     mie.person_id) AS VARCHAR) AS PERSON_ID,
CAST(1 AS SMALLINT) AS NEWBORN_SNO,
COALESCE(ie.full_name,
     mie.full_name) AS FULL_NAME,
CAST(COALESCE(ie.first_admitted_to_ward_at,
     mie.discharged_from_hospital_at) AS DATE) AS STAT_DATE,
CAST(COALESCE(ie.current_dept_id,
     mie.current_dept_id) AS VARCHAR) AS DEPT_ID,
COALESCE(ie.current_dept_no,
     mie.current_dept_no) AS DEPT_NO,
COALESCE(ie.current_dept_name,
     mie.current_dept_name) AS DEPT_NAME,
CAST(COALESCE(ie.gender_code,
     mie.gender_code) AS VARCHAR) AS GENDER_CODE,
CAST(COALESCE(ie.source_hospital_area_id,
     mie.source_hospital_area_id) AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(COALESCE(ie.source_hospital_area_id,
     mie.source_hospital_area_id) AS VARCHAR) AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(nb.is_del,
     0) AS SMALLINT) AS IS_DEL,
CAST(nb.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_obs_qctag_neo_rec_main m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.inpatient_encounter mie
ON nb.mother_encounter_id = mie.encounter_id
LEFT JOIN public.value_set et_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = et_vs.value_id;
CREATE INDEX idx_tmp_obs_qctag_neo_rec_01_key ON tmp.tmp_obs_qctag_neo_rec_01_base(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_02_dlv;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_02_dlv
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
MOTHER_GEST_WK SMALLINT,
GEST_WK_GE28_FLAG varchar(8),
GEST_WK_GE37_FLAG varchar(8),
LIVE_BIRTH_FLAG varchar(8),
MACROSOMIA_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_neo_rec_02_dlv
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
MOTHER_GEST_WK,
GEST_WK_GE28_FLAG,
GEST_WK_GE37_FLAG,
LIVE_BIRTH_FLAG,
MACROSOMIA_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(MAX(mnb.mat_dlv_gestation_weeks) AS SMALLINT) AS MOTHER_GEST_WK,
CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 37 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE37_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
OR mnb.birth_weight >= 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.birth_weight >= 4 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS MACROSOMIA_FLAG
FROM tmp.tmp_obs_qctag_neo_rec_main m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
INNER JOIN ods_win60.maternity_delivery md
ON nb.mother_encounter_id = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_neo_rec_02_key ON tmp.tmp_obs_qctag_neo_rec_02_dlv(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_03_doc_json;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_03_doc_json
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
CONCEPT_ID varchar(64),
ELEMENT_VALUE varchar(4000)
);
INSERT INTO tmp.tmp_obs_qctag_neo_rec_03_doc_json
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
CONCEPT_ID,
ELEMENT_VALUE
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(j.concept_id AS VARCHAR) AS CONCEPT_ID,
CAST(j.element_value AS VARCHAR) AS ELEMENT_VALUE
FROM tmp.tmp_obs_qctag_neo_rec_main m
INNER JOIN ods_win60.inpat_obs_doc_section t
ON m.ENCOUNTER_ID = t.encounter_id
CROSS 
JOIN jsonb_to_recordset(CAST(t.doc_section_data_cotent AS JSONB)) AS j(concept_id TEXT,
     element_value TEXT)
WHERE
COALESCE(t.is_del,
     0) = 0
AND t.doc_section_data_cotent IS NOT NULL
AND j.element_value IS NOT NULL;
CREATE INDEX idx_tmp_obs_qctag_neo_rec_03_key ON tmp.tmp_obs_qctag_neo_rec_03_doc_json(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_04_apgar;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_04_apgar
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
APGAR_5MIN_SCORE SMALLINT
);
INSERT INTO tmp.tmp_obs_qctag_neo_rec_04_apgar
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
APGAR_5MIN_SCORE
)
SELECT
d.ENCOUNTER_ID AS ENCOUNTER_ID,
d.SYS_SOID AS SYS_SOID,
d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(MAX(CAST(TRIM(d.ELEMENT_VALUE) AS NUMERIC)) AS SMALLINT) AS APGAR_5MIN_SCORE
FROM tmp.tmp_obs_qctag_neo_rec_03_doc_json d
WHERE
d.CONCEPT_ID = '399317282'
AND TRIM(d.ELEMENT_VALUE) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
GROUP BY
d.ENCOUNTER_ID,
d.SYS_SOID,
d.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_neo_rec_04_key ON tmp.tmp_obs_qctag_neo_rec_04_apgar(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_99_final;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
NEWBORN_SNO SMALLINT,
FULL_NAME varchar(128),
STAT_DATE DATE,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
BIRTH_AT TIMESTAMP,
BIRTH_WEIGHT NUMERIC(9,
     2),
GEST_WK_BIRTH SMALLINT,
GENDER_CODE varchar(64),
GENDER_NO varchar(32),
GENDER_NAME varchar(64),
LIVE_BIRTH_FLAG varchar(8),
TERM_FLAG varchar(8),
MACROSOMIA_FLAG varchar(8),
APGAR_1MIN_SCORE SMALLINT,
APGAR_5MIN_SCORE SMALLINT,
APGAR_5MIN_LT7_FLAG varchar(8),
APGAR_10MIN_SCORE SMALLINT,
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
INSERT INTO tmp.tmp_obs_qctag_neo_rec_99_final
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_SNO,
FULL_NAME,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
BIRTH_AT,
BIRTH_WEIGHT,
GEST_WK_BIRTH,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
LIVE_BIRTH_FLAG,
TERM_FLAG,
MACROSOMIA_FLAG,
APGAR_1MIN_SCORE,
APGAR_5MIN_SCORE,
APGAR_5MIN_LT7_FLAG,
APGAR_10MIN_SCORE,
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
CAST(b.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.NEWBORN_SNO AS NEWBORN_SNO,
b.FULL_NAME AS FULL_NAME,
b.STAT_DATE AS STAT_DATE,
b.DEPT_ID AS DEPT_ID,
b.DEPT_NO AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
CAST(b.STAT_DATE AS TIMESTAMP) AS BIRTH_AT,
0 AS BIRTH_WEIGHT,
COALESCE(dlv.MOTHER_GEST_WK,
     0) AS GEST_WK_BIRTH,
b.GENDER_CODE AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
CASE 
WHEN COALESCE(dlv.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG,
CASE 
WHEN COALESCE(dlv.GEST_WK_GE37_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS TERM_FLAG,
CASE 
WHEN COALESCE(dlv.MACROSOMIA_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS MACROSOMIA_FLAG,
0 AS APGAR_1MIN_SCORE,
COALESCE(ap.APGAR_5MIN_SCORE,
     0) AS APGAR_5MIN_SCORE,
CASE 
WHEN COALESCE(ap.APGAR_5MIN_SCORE,
     0) > 0
AND COALESCE(ap.APGAR_5MIN_SCORE,
     0) < 7
AND COALESCE(dlv.GEST_WK_GE37_FLAG,
     '98176') = '98175'
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS APGAR_5MIN_LT7_FLAG,
0 AS APGAR_10MIN_SCORE,
'1' AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_obs_qctag_neo_rec_01_base b
LEFT JOIN tmp.tmp_obs_qctag_neo_rec_02_dlv dlv
ON b.ENCOUNTER_ID = dlv.ENCOUNTER_ID
AND b.SYS_SOID = dlv.SYS_SOID
AND b.HOSP_SCOPE_SOID = dlv.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_neo_rec_04_apgar ap
ON b.ENCOUNTER_ID = ap.ENCOUNTER_ID
AND b.SYS_SOID = ap.SYS_SOID
AND b.HOSP_SCOPE_SOID = ap.HOSP_SCOPE_SOID
LEFT JOIN public.value_set gender_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gender_vs.value_id;
DELETE 
FROM public.OBS_QCTAG_NEO_REC t
USING tmp.tmp_obs_qctag_neo_rec_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;
INSERT INTO public.OBS_QCTAG_NEO_REC
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_SNO,
FULL_NAME,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
BIRTH_AT,
BIRTH_WEIGHT,
GEST_WK_BIRTH,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
LIVE_BIRTH_FLAG,
TERM_FLAG,
MACROSOMIA_FLAG,
APGAR_1MIN_SCORE,
APGAR_5MIN_SCORE,
APGAR_5MIN_LT7_FLAG,
APGAR_10MIN_SCORE,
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
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
f.PERSON_ID AS PERSON_ID,
f.NEWBORN_SNO AS NEWBORN_SNO,
f.FULL_NAME AS FULL_NAME,
f.STAT_DATE AS STAT_DATE,
f.DEPT_ID AS DEPT_ID,
f.DEPT_NO AS DEPT_NO,
f.DEPT_NAME AS DEPT_NAME,
f.BIRTH_AT AS BIRTH_AT,
f.BIRTH_WEIGHT AS BIRTH_WEIGHT,
f.GEST_WK_BIRTH AS GEST_WK_BIRTH,
f.GENDER_CODE AS GENDER_CODE,
f.GENDER_NO AS GENDER_NO,
f.GENDER_NAME AS GENDER_NAME,
f.LIVE_BIRTH_FLAG AS LIVE_BIRTH_FLAG,
f.TERM_FLAG AS TERM_FLAG,
f.MACROSOMIA_FLAG AS MACROSOMIA_FLAG,
f.APGAR_1MIN_SCORE AS APGAR_1MIN_SCORE,
f.APGAR_5MIN_SCORE AS APGAR_5MIN_SCORE,
f.APGAR_5MIN_LT7_FLAG AS APGAR_5MIN_LT7_FLAG,
f.APGAR_10MIN_SCORE AS APGAR_10MIN_SCORE,
f.CURRENT_STATUS AS CURRENT_STATUS,
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
f.HOSPITAL_SOID AS HOSPITAL_SOID,
f.SYS_SOID AS SYS_SOID,
f.IS_DEL AS IS_DEL,
f.CREATED_AT AS CREATED_AT,
f.MODIFIED_AT AS MODIFIED_AT,
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
f.IS_SYNC AS IS_SYNC,
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_obs_qctag_neo_rec_99_final f;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_99_final;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_04_apgar;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_03_doc_json;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_02_dlv;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_01_base;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_main;
```

