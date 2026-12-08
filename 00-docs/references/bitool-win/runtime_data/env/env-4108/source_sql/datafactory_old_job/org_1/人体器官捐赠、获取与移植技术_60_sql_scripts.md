# 作业: 人体器官捐赠、获取与移植技术_60 - SQL脚本

共 3 个子作业

## 子作业 1 (job503586571166410753 - OPO_QCTAG_DON_RPT_60)

目标表：PUBLIC.OPO_QCTAG_DON_RPT


```sql
-- group: QC-人体器官捐赠、获取与移植技术
-- job_id: 503586571166410753
-- job_name: OPO_QCTAG_DON_RPT_60
-- job_update_time: 2026-06-24 20:41:37
-- exported_at: 2026-07-07T10:28:03
-- ============================================================
-- OPO_QCTAG_DON_RPT 人体器官捐赠、获取与移植技术 HDW 抽取脚本
-- 目标表: public.OPO_QCTAG_DON_RPT
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_opo_qctag_don_rpt_main;
CREATE TABLE tmp.tmp_opo_qctag_don_rpt_main
(
SOURCE_SURGERY_ID varchar(128),
SOURCE_ENCOUNTER_ID numeric,
SOURCE_HOSPITAL_SOID numeric,
DONATION_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_opo_qctag_don_rpt_main
(
SOURCE_SURGERY_ID,
SOURCE_ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
DONATION_ID,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE
surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_opo_qctag_don_rpt_main_key
ON tmp.tmp_opo_qctag_don_rpt_main (DONATION_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DROP TABLE IF EXISTS tmp.tmp_opo_qctag_don_rpt_01_base;
CREATE TABLE tmp.tmp_opo_qctag_don_rpt_01_base
(
DONATION_ID varchar(64),
DONATION_AT timestamp,
OPO_INTENT_RPT_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
ORG_PROC_FIN_AT timestamp,
DON_STAT_NO varchar(64),
DON_STAT_NAME varchar(64),
DEATH_JUD_TYPE_CODE varchar(64),
DEATH_JUD_TYPE_NO varchar(64),
DEATH_JUD_TYPE_NAME varchar(128),
DONOR_FLAG varchar(8),
ORG_PROC_FIN_FLAG varchar(8),
DBD_DONOR_FLAG varchar(8),
DCD_DONOR_FLAG varchar(8),
DBCD_DONOR_FLAG varchar(8),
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
INSERT INTO tmp.tmp_opo_qctag_don_rpt_01_base
(
DONATION_ID,
DONATION_AT,
OPO_INTENT_RPT_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ORG_PROC_FIN_AT,
DON_STAT_NO,
DON_STAT_NAME,
DEATH_JUD_TYPE_CODE,
DEATH_JUD_TYPE_NO,
DEATH_JUD_TYPE_NAME,
DONOR_FLAG,
ORG_PROC_FIN_FLAG,
DBD_DONOR_FLAG,
DCD_DONOR_FLAG,
DBCD_DONOR_FLAG,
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
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
     -- 人体器官捐献确认标识
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS DONATION_AT,
     -- 人体器官捐献确认时间
m.SOURCE_SURGERY_ID AS OPO_INTENT_RPT_ID,
     -- 人体器官捐献意向报告标识
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊标识
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
enc_vs.value_no AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
enc_vs.value_desc AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
     -- 患者标识
ie.full_name AS FULL_NAME,
     -- 患者姓名
CASE
WHEN NULLIF(surg.endtime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.endtime::timestamp
WHEN NULLIF(surg.endtime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.endtime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.endtime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS ORG_PROC_FIN_AT,
     -- org_proc_fin_at
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS DON_STAT_NO,
     -- don_stat_no
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS DON_STAT_NAME,
     -- don_stat_name
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS DEATH_JUD_TYPE_CODE,
     -- death_jud_type_code
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS DEATH_JUD_TYPE_NO,
     -- death_jud_type_no
CAST(NULLIF('',
     '') AS VARCHAR(128)) AS DEATH_JUD_TYPE_NAME,
     -- death_jud_type_name
'98176' AS DONOR_FLAG,
     -- donor_flag
'98176' AS ORG_PROC_FIN_FLAG,
     -- org_proc_fin_flag
'98176' AS DBD_DONOR_FLAG,
     -- dbd_donor_flag
'98176' AS DCD_DONOR_FLAG,
     -- dcd_donor_flag
'98176' AS DBCD_DONOR_FLAG,
     -- dbcd_donor_flag
CAST(COALESCE(surg.lake_del_flag,
     0) AS VARCHAR) AS CURRENT_STATUS,
     -- current_status
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
     -- hospital_area_id
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
     -- hospital_area_no
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构主数据标识
m.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区主数据标识
m.SYS_SOID AS SYS_SOID,
     -- 系统标识
CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL,
     -- 删除标志
surg.lake_modified_at AS CREATED_AT,
     -- 源表创建时间
surg.lake_modified_at AS MODIFIED_AT,
     -- 源表修改时间
'ODS' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 是否同步
NOW() AS LOCAL_CREATED_AT,
     -- 本地创建时间
NOW() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
TO_CHAR(surg.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间字符
TO_CHAR(NOW(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_don_rpt_main m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.value_set enc_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_vs.value_id
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
;
CREATE INDEX idx_opo_qctag_don_rpt_01_key
ON tmp.tmp_opo_qctag_don_rpt_01_base (DONATION_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DROP TABLE IF EXISTS tmp.tmp_opo_qctag_don_rpt_99_final;
CREATE TABLE tmp.tmp_opo_qctag_don_rpt_99_final
(
DONATION_ID varchar(64),
DONATION_AT timestamp,
OPO_INTENT_RPT_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
ORG_PROC_FIN_AT timestamp,
DON_STAT_NO varchar(64),
DON_STAT_NAME varchar(64),
DEATH_JUD_TYPE_CODE varchar(64),
DEATH_JUD_TYPE_NO varchar(64),
DEATH_JUD_TYPE_NAME varchar(128),
DONOR_FLAG varchar(8),
ORG_PROC_FIN_FLAG varchar(8),
DBD_DONOR_FLAG varchar(8),
DCD_DONOR_FLAG varchar(8),
DBCD_DONOR_FLAG varchar(8),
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
INSERT INTO tmp.tmp_opo_qctag_don_rpt_99_final
(
DONATION_ID,
DONATION_AT,
OPO_INTENT_RPT_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ORG_PROC_FIN_AT,
DON_STAT_NO,
DON_STAT_NAME,
DEATH_JUD_TYPE_CODE,
DEATH_JUD_TYPE_NO,
DEATH_JUD_TYPE_NAME,
DONOR_FLAG,
ORG_PROC_FIN_FLAG,
DBD_DONOR_FLAG,
DCD_DONOR_FLAG,
DBCD_DONOR_FLAG,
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
f.DONATION_ID,
     -- 人体器官捐献确认标识
f.DONATION_AT,
     -- 人体器官捐献确认时间
f.OPO_INTENT_RPT_ID,
     -- 人体器官捐献意向报告标识
f.ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID,
     -- 患者标识
f.FULL_NAME,
     -- 患者姓名
f.ORG_PROC_FIN_AT,
     -- org_proc_fin_at
f.DON_STAT_NO,
     -- don_stat_no
f.DON_STAT_NAME,
     -- don_stat_name
f.DEATH_JUD_TYPE_CODE,
     -- death_jud_type_code
f.DEATH_JUD_TYPE_NO,
     -- death_jud_type_no
f.DEATH_JUD_TYPE_NAME,
     -- death_jud_type_name
f.DONOR_FLAG,
     -- donor_flag
f.ORG_PROC_FIN_FLAG,
     -- org_proc_fin_flag
f.DBD_DONOR_FLAG,
     -- dbd_donor_flag
f.DCD_DONOR_FLAG,
     -- dcd_donor_flag
f.DBCD_DONOR_FLAG,
     -- dbcd_donor_flag
f.CURRENT_STATUS,
     -- current_status
f.HOSPITAL_AREA_ID,
     -- hospital_area_id
f.HOSPITAL_AREA_NO,
     -- hospital_area_no
f.HOSP_SCOPE_SOID,
     -- 医疗机构主数据标识
f.HOSPITAL_SOID,
     -- 院区主数据标识
f.SYS_SOID,
     -- 系统标识
f.IS_DEL,
     -- 删除标志
f.CREATED_AT,
     -- 源表创建时间
f.MODIFIED_AT,
     -- 源表修改时间
f.SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC,
     -- 是否同步
f.LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间字符
f.LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_don_rpt_01_base f
;
DELETE 
FROM public.OPO_QCTAG_DON_RPT t
USING tmp.tmp_opo_qctag_don_rpt_main m
WHERE
t.DONATION_ID = m.DONATION_ID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND t.SYS_SOID = m.SYS_SOID
;
INSERT INTO public.OPO_QCTAG_DON_RPT
(
DONATION_ID,
DONATION_AT,
OPO_INTENT_RPT_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ORG_PROC_FIN_AT,
DON_STAT_NO,
DON_STAT_NAME,
DEATH_JUD_TYPE_CODE,
DEATH_JUD_TYPE_NO,
DEATH_JUD_TYPE_NAME,
DONOR_FLAG,
ORG_PROC_FIN_FLAG,
DBD_DONOR_FLAG,
DCD_DONOR_FLAG,
DBCD_DONOR_FLAG,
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
f.DONATION_ID,
     -- 人体器官捐献确认标识
f.DONATION_AT,
     -- 人体器官捐献确认时间
f.OPO_INTENT_RPT_ID,
     -- 人体器官捐献意向报告标识
f.ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID,
     -- 患者标识
f.FULL_NAME,
     -- 患者姓名
f.ORG_PROC_FIN_AT,
     -- org_proc_fin_at
f.DON_STAT_NO,
     -- don_stat_no
f.DON_STAT_NAME,
     -- don_stat_name
f.DEATH_JUD_TYPE_CODE,
     -- death_jud_type_code
f.DEATH_JUD_TYPE_NO,
     -- death_jud_type_no
f.DEATH_JUD_TYPE_NAME,
     -- death_jud_type_name
f.DONOR_FLAG,
     -- donor_flag
f.ORG_PROC_FIN_FLAG,
     -- org_proc_fin_flag
f.DBD_DONOR_FLAG,
     -- dbd_donor_flag
f.DCD_DONOR_FLAG,
     -- dcd_donor_flag
f.DBCD_DONOR_FLAG,
     -- dbcd_donor_flag
f.CURRENT_STATUS,
     -- current_status
f.HOSPITAL_AREA_ID,
     -- hospital_area_id
f.HOSPITAL_AREA_NO,
     -- hospital_area_no
f.HOSP_SCOPE_SOID,
     -- 医疗机构主数据标识
f.HOSPITAL_SOID,
     -- 院区主数据标识
f.SYS_SOID,
     -- 系统标识
f.IS_DEL,
     -- 删除标志
f.CREATED_AT,
     -- 源表创建时间
f.MODIFIED_AT,
     -- 源表修改时间
f.SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC,
     -- 是否同步
f.LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间字符
f.LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_don_rpt_99_final f
;
```

## 子作业 2 (job503586770882390019 - OPO_QCTAG_INTENT_RPT_60)

目标表：PUBLIC.OPO_QCTAG_INTENT_RPT


```sql
-- group: QC-人体器官捐赠、获取与移植技术
-- job_id: 503586770882390019
-- job_name: OPO_QCTAG_INTENT_RPT_60
-- job_update_time: 2026-06-24 20:41:37
-- exported_at: 2026-07-07T10:28:03
-- ============================================================
-- OPO_QCTAG_INTENT_RPT 人体器官捐赠、获取与移植技术 HDW 抽取脚本
-- 目标表: public.OPO_QCTAG_INTENT_RPT
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_opo_qctag_intent_rpt_main;
CREATE TABLE tmp.tmp_opo_qctag_intent_rpt_main
(
SOURCE_SURGERY_ID varchar(128),
SOURCE_ENCOUNTER_ID numeric,
SOURCE_HOSPITAL_SOID numeric,
OPO_INTENT_RPT_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_opo_qctag_intent_rpt_main
(
SOURCE_SURGERY_ID,
SOURCE_ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
OPO_INTENT_RPT_ID,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS OPO_INTENT_RPT_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS OPO_INTENT_RPT_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE
surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_opo_qctag_intent_rpt_main_key
ON tmp.tmp_opo_qctag_intent_rpt_main (OPO_INTENT_RPT_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DROP TABLE IF EXISTS tmp.tmp_opo_qctag_intent_rpt_01_base;
CREATE TABLE tmp.tmp_opo_qctag_intent_rpt_01_base
(
OPO_INTENT_RPT_ID varchar(64),
OPO_INTENT_RPT_AT timestamp,
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
DEPT_CODE varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
REPORT_SOURCE_NO varchar(64),
REPORT_SOURCE_NAME varchar(64),
REPORT_STATUS_CODE varchar(64),
REPORT_STATUS_NO varchar(64),
REPORT_STATUS_NAME varchar(128),
OPO_ORG_CODE varchar(64),
OPO_ORG_NAME varchar(128),
OPO_REF_PAT_FLAG varchar(8),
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
INSERT INTO tmp.tmp_opo_qctag_intent_rpt_01_base
(
OPO_INTENT_RPT_ID,
OPO_INTENT_RPT_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
DEPT_CODE,
DEPT_NO,
DEPT_NAME,
REPORT_SOURCE_NO,
REPORT_SOURCE_NAME,
REPORT_STATUS_CODE,
REPORT_STATUS_NO,
REPORT_STATUS_NAME,
OPO_ORG_CODE,
OPO_ORG_NAME,
OPO_REF_PAT_FLAG,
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
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS OPO_INTENT_RPT_ID,
     -- 人体器官捐献意向报告标识
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS OPO_INTENT_RPT_AT,
     -- 人体器官捐献意向报告时间
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊标识
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
enc_vs.value_no AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
enc_vs.value_desc AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
     -- 患者标识
ie.full_name AS FULL_NAME,
     -- 患者姓名
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_CODE,
     -- dept_code
ie.current_dept_no AS DEPT_NO,
     -- dept_no
ie.current_dept_name AS DEPT_NAME,
     -- dept_name
LEFT(CAST(COALESCE(surg.designedoptcode,
     surg.regoptid) AS VARCHAR),
     64) AS REPORT_SOURCE_NO,
     -- report_source_no
LEFT(surg.designedoptname,
     64) AS REPORT_SOURCE_NAME,
     -- report_source_name
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS REPORT_STATUS_CODE,
     -- report_status_code
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS REPORT_STATUS_NO,
     -- report_status_no
CAST(NULLIF('',
     '') AS VARCHAR(128)) AS REPORT_STATUS_NAME,
     -- report_status_name
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS OPO_ORG_CODE,
     -- opo_org_code
CAST(NULLIF('',
     '') AS VARCHAR(128)) AS OPO_ORG_NAME,
     -- opo_org_name
'98176' AS OPO_REF_PAT_FLAG,
     -- opo_ref_pat_flag
CAST(COALESCE(surg.lake_del_flag,
     0) AS VARCHAR) AS CURRENT_STATUS,
     -- current_status
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
     -- hospital_area_id
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
     -- hospital_area_no
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构主数据标识
m.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区主数据标识
m.SYS_SOID AS SYS_SOID,
     -- 系统标识
CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL,
     -- 删除标志
surg.lake_modified_at AS CREATED_AT,
     -- 源表创建时间
surg.lake_modified_at AS MODIFIED_AT,
     -- 源表修改时间
'ODS' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 是否同步
NOW() AS LOCAL_CREATED_AT,
     -- 本地创建时间
NOW() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
TO_CHAR(surg.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间字符
TO_CHAR(NOW(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_intent_rpt_main m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.value_set enc_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_vs.value_id
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
;
CREATE INDEX idx_opo_qctag_intent_rpt_01_key
ON tmp.tmp_opo_qctag_intent_rpt_01_base (OPO_INTENT_RPT_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DROP TABLE IF EXISTS tmp.tmp_opo_qctag_intent_rpt_99_final;
CREATE TABLE tmp.tmp_opo_qctag_intent_rpt_99_final
(
OPO_INTENT_RPT_ID varchar(64),
OPO_INTENT_RPT_AT timestamp,
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
DEPT_CODE varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
REPORT_SOURCE_NO varchar(64),
REPORT_SOURCE_NAME varchar(64),
REPORT_STATUS_CODE varchar(64),
REPORT_STATUS_NO varchar(64),
REPORT_STATUS_NAME varchar(128),
OPO_ORG_CODE varchar(64),
OPO_ORG_NAME varchar(128),
OPO_REF_PAT_FLAG varchar(8),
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
INSERT INTO tmp.tmp_opo_qctag_intent_rpt_99_final
(
OPO_INTENT_RPT_ID,
OPO_INTENT_RPT_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
DEPT_CODE,
DEPT_NO,
DEPT_NAME,
REPORT_SOURCE_NO,
REPORT_SOURCE_NAME,
REPORT_STATUS_CODE,
REPORT_STATUS_NO,
REPORT_STATUS_NAME,
OPO_ORG_CODE,
OPO_ORG_NAME,
OPO_REF_PAT_FLAG,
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
f.OPO_INTENT_RPT_ID,
     -- 人体器官捐献意向报告标识
f.OPO_INTENT_RPT_AT,
     -- 人体器官捐献意向报告时间
f.ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID,
     -- 患者标识
f.FULL_NAME,
     -- 患者姓名
f.DEPT_CODE,
     -- dept_code
f.DEPT_NO,
     -- dept_no
f.DEPT_NAME,
     -- dept_name
f.REPORT_SOURCE_NO,
     -- report_source_no
f.REPORT_SOURCE_NAME,
     -- report_source_name
f.REPORT_STATUS_CODE,
     -- report_status_code
f.REPORT_STATUS_NO,
     -- report_status_no
f.REPORT_STATUS_NAME,
     -- report_status_name
f.OPO_ORG_CODE,
     -- opo_org_code
f.OPO_ORG_NAME,
     -- opo_org_name
f.OPO_REF_PAT_FLAG,
     -- opo_ref_pat_flag
f.CURRENT_STATUS,
     -- current_status
f.HOSPITAL_AREA_ID,
     -- hospital_area_id
f.HOSPITAL_AREA_NO,
     -- hospital_area_no
f.HOSP_SCOPE_SOID,
     -- 医疗机构主数据标识
f.HOSPITAL_SOID,
     -- 院区主数据标识
f.SYS_SOID,
     -- 系统标识
f.IS_DEL,
     -- 删除标志
f.CREATED_AT,
     -- 源表创建时间
f.MODIFIED_AT,
     -- 源表修改时间
f.SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC,
     -- 是否同步
f.LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间字符
f.LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_intent_rpt_01_base f
;
DELETE 
FROM public.OPO_QCTAG_INTENT_RPT t
USING tmp.tmp_opo_qctag_intent_rpt_main m
WHERE
t.OPO_INTENT_RPT_ID = m.OPO_INTENT_RPT_ID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND t.SYS_SOID = m.SYS_SOID
;
INSERT INTO public.OPO_QCTAG_INTENT_RPT
(
OPO_INTENT_RPT_ID,
OPO_INTENT_RPT_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
DEPT_CODE,
DEPT_NO,
DEPT_NAME,
REPORT_SOURCE_NO,
REPORT_SOURCE_NAME,
REPORT_STATUS_CODE,
REPORT_STATUS_NO,
REPORT_STATUS_NAME,
OPO_ORG_CODE,
OPO_ORG_NAME,
OPO_REF_PAT_FLAG,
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
f.OPO_INTENT_RPT_ID,
     -- 人体器官捐献意向报告标识
f.OPO_INTENT_RPT_AT,
     -- 人体器官捐献意向报告时间
f.ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID,
     -- 患者标识
f.FULL_NAME,
     -- 患者姓名
f.DEPT_CODE,
     -- dept_code
f.DEPT_NO,
     -- dept_no
f.DEPT_NAME,
     -- dept_name
f.REPORT_SOURCE_NO,
     -- report_source_no
f.REPORT_SOURCE_NAME,
     -- report_source_name
f.REPORT_STATUS_CODE,
     -- report_status_code
f.REPORT_STATUS_NO,
     -- report_status_no
f.REPORT_STATUS_NAME,
     -- report_status_name
f.OPO_ORG_CODE,
     -- opo_org_code
f.OPO_ORG_NAME,
     -- opo_org_name
f.OPO_REF_PAT_FLAG,
     -- opo_ref_pat_flag
f.CURRENT_STATUS,
     -- current_status
f.HOSPITAL_AREA_ID,
     -- hospital_area_id
f.HOSPITAL_AREA_NO,
     -- hospital_area_no
f.HOSP_SCOPE_SOID,
     -- 医疗机构主数据标识
f.HOSPITAL_SOID,
     -- 院区主数据标识
f.SYS_SOID,
     -- 系统标识
f.IS_DEL,
     -- 删除标志
f.CREATED_AT,
     -- 源表创建时间
f.MODIFIED_AT,
     -- 源表修改时间
f.SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC,
     -- 是否同步
f.LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间字符
f.LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_intent_rpt_99_final f
;
```

## 子作业 3 (job503586856781735938 - OPO_QCTAG_ORG_DETA_60)

目标表：PUBLIC.OPO_QCTAG_ORG_DETA


```sql
-- group: QC-人体器官捐赠、获取与移植技术
-- job_id: 503586856781735938
-- job_name: OPO_QCTAG_ORG_DETA_60
-- job_update_time: 2026-06-24 20:41:37
-- exported_at: 2026-07-07T10:28:03
-- ============================================================
-- OPO_QCTAG_ORG_DETA 人体器官捐赠、获取与移植技术 HDW 抽取脚本
-- 目标表: public.OPO_QCTAG_ORG_DETA
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_opo_qctag_org_deta_main;
CREATE TABLE tmp.tmp_opo_qctag_org_deta_main
(
SOURCE_SURGERY_ID varchar(128),
SOURCE_ENCOUNTER_ID numeric,
SOURCE_HOSPITAL_SOID numeric,
DON_ORGAN_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_opo_qctag_org_deta_main
(
SOURCE_SURGERY_ID,
SOURCE_ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
DON_ORGAN_ID,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE
surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_opo_qctag_org_deta_main_key
ON tmp.tmp_opo_qctag_org_deta_main (DON_ORGAN_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DROP TABLE IF EXISTS tmp.tmp_opo_qctag_org_deta_01_base;
CREATE TABLE tmp.tmp_opo_qctag_org_deta_01_base
(
DON_ORGAN_ID varchar(64),
DONATION_ID varchar(64),
TRAN_OPER_EXEC_FLAG varchar(64),
DONOR_PAT_ID varchar(64),
ORG_PROC_AT timestamp,
TRANSP_AT timestamp,
ORGAN_TYPE_CODE varchar(64),
ORGAN_TYPE_NO varchar(64),
ORGAN_TYPE_NAME varchar(128),
ORGAN_STATUS_CODE varchar(64),
ORGAN_STATUS_NO varchar(64),
ORGAN_STATUS_NAME varchar(128),
PRE_BIOPSY_AT timestamp,
POST_BIOPSY_AT timestamp,
PRES_CUL_RES_CODE varchar(64),
PRES_CUL_RES_NO varchar(64),
PRES_CUL_RES_NAME varchar(128),
ORG_QUA_ASSE_CODE varchar(64),
ORG_QUA_ASSE_NO varchar(64),
ORG_QUA_ASSE_NAME varchar(128),
PROC_ORG_FLAG varchar(8),
ORG_TX_FIN_FLAG varchar(8),
PRE_PROC_BIOP_FLAG varchar(8),
POST_PROC_BIOP_FLAG varchar(8),
MARG_ORG_FLAG varchar(8),
PRES_CUL_POS_FLAG varchar(8),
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
INSERT INTO tmp.tmp_opo_qctag_org_deta_01_base
(
DON_ORGAN_ID,
DONATION_ID,
TRAN_OPER_EXEC_FLAG,
DONOR_PAT_ID,
ORG_PROC_AT,
TRANSP_AT,
ORGAN_TYPE_CODE,
ORGAN_TYPE_NO,
ORGAN_TYPE_NAME,
ORGAN_STATUS_CODE,
ORGAN_STATUS_NO,
ORGAN_STATUS_NAME,
PRE_BIOPSY_AT,
POST_BIOPSY_AT,
PRES_CUL_RES_CODE,
PRES_CUL_RES_NO,
PRES_CUL_RES_NAME,
ORG_QUA_ASSE_CODE,
ORG_QUA_ASSE_NO,
ORG_QUA_ASSE_NAME,
PROC_ORG_FLAG,
ORG_TX_FIN_FLAG,
PRE_PROC_BIOP_FLAG,
POST_PROC_BIOP_FLAG,
MARG_ORG_FLAG,
PRES_CUL_POS_FLAG,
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
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
     -- 人体器官捐献器官明细标识
m.SOURCE_SURGERY_ID AS DONATION_ID,
     -- 人体器官捐献确认标识
'98176' AS TRAN_OPER_EXEC_FLAG,
     -- tran_oper_exec_flag
CAST(ie.person_id AS VARCHAR) AS DONOR_PAT_ID,
     -- donor_pat_id
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS ORG_PROC_AT,
     -- org_proc_at
CASE
WHEN NULLIF(surg.endtime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.endtime::timestamp
WHEN NULLIF(surg.endtime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.endtime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.endtime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS TRANSP_AT,
     -- transp_at
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS ORGAN_TYPE_CODE,
     -- organ_type_code
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS ORGAN_TYPE_NO,
     -- organ_type_no
CASE
WHEN COALESCE(surg.designedoptname,
     '') LIKE '%肾%' 
THEN '肾'
WHEN COALESCE(surg.designedoptname,
     '') LIKE '%肝%' 
THEN '肝'
WHEN COALESCE(surg.designedoptname,
     '') LIKE '%心%' 
THEN '心'
WHEN COALESCE(surg.designedoptname,
     '') LIKE '%肺%' 
THEN '肺'
WHEN COALESCE(surg.designedoptname,
     '') LIKE '%胰%' 
THEN '胰腺'
WHEN COALESCE(surg.designedoptname,
     '') LIKE '%角膜%' 
THEN '角膜'
ELSE CAST(NULLIF('',
     '') AS VARCHAR(128))
END AS ORGAN_TYPE_NAME,
     -- organ_type_name
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS ORGAN_STATUS_CODE,
     -- organ_status_code
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS ORGAN_STATUS_NO,
     -- organ_status_no
CAST(NULLIF('',
     '') AS VARCHAR(128)) AS ORGAN_STATUS_NAME,
     -- organ_status_name
CAST(NULLIF('',
     '') AS TIMESTAMP) AS PRE_BIOPSY_AT,
     -- pre_biopsy_at
CAST(NULLIF('',
     '') AS TIMESTAMP) AS POST_BIOPSY_AT,
     -- post_biopsy_at
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS PRES_CUL_RES_CODE,
     -- pres_cul_res_code
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS PRES_CUL_RES_NO,
     -- pres_cul_res_no
CAST(NULLIF('',
     '') AS VARCHAR(128)) AS PRES_CUL_RES_NAME,
     -- pres_cul_res_name
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS ORG_QUA_ASSE_CODE,
     -- org_qua_asse_code
CAST(NULLIF('',
     '') AS VARCHAR(64)) AS ORG_QUA_ASSE_NO,
     -- org_qua_asse_no
CAST(NULLIF('',
     '') AS VARCHAR(128)) AS ORG_QUA_ASSE_NAME,
     -- org_qua_asse_name
'98176' AS PROC_ORG_FLAG,
     -- proc_org_flag
'98176' AS ORG_TX_FIN_FLAG,
     -- org_tx_fin_flag
'98176' AS PRE_PROC_BIOP_FLAG,
     -- pre_proc_biop_flag
'98176' AS POST_PROC_BIOP_FLAG,
     -- post_proc_biop_flag
'98176' AS MARG_ORG_FLAG,
     -- marg_org_flag
'98176' AS PRES_CUL_POS_FLAG,
     -- pres_cul_pos_flag
CAST(COALESCE(surg.lake_del_flag,
     0) AS VARCHAR) AS CURRENT_STATUS,
     -- current_status
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
     -- hospital_area_id
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
     -- hospital_area_no
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构主数据标识
m.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区主数据标识
m.SYS_SOID AS SYS_SOID,
     -- 系统标识
CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL,
     -- 删除标志
surg.lake_modified_at AS CREATED_AT,
     -- 源表创建时间
surg.lake_modified_at AS MODIFIED_AT,
     -- 源表修改时间
'ODS' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 是否同步
NOW() AS LOCAL_CREATED_AT,
     -- 本地创建时间
NOW() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
TO_CHAR(surg.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间字符
TO_CHAR(NOW(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_org_deta_main m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.value_set enc_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_vs.value_id
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
;
CREATE INDEX idx_opo_qctag_org_deta_01_key
ON tmp.tmp_opo_qctag_org_deta_01_base (DON_ORGAN_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DROP TABLE IF EXISTS tmp.tmp_opo_qctag_org_deta_99_final;
CREATE TABLE tmp.tmp_opo_qctag_org_deta_99_final
(
DON_ORGAN_ID varchar(64),
DONATION_ID varchar(64),
TRAN_OPER_EXEC_FLAG varchar(64),
DONOR_PAT_ID varchar(64),
ORG_PROC_AT timestamp,
TRANSP_AT timestamp,
ORGAN_TYPE_CODE varchar(64),
ORGAN_TYPE_NO varchar(64),
ORGAN_TYPE_NAME varchar(128),
ORGAN_STATUS_CODE varchar(64),
ORGAN_STATUS_NO varchar(64),
ORGAN_STATUS_NAME varchar(128),
PRE_BIOPSY_AT timestamp,
POST_BIOPSY_AT timestamp,
PRES_CUL_RES_CODE varchar(64),
PRES_CUL_RES_NO varchar(64),
PRES_CUL_RES_NAME varchar(128),
ORG_QUA_ASSE_CODE varchar(64),
ORG_QUA_ASSE_NO varchar(64),
ORG_QUA_ASSE_NAME varchar(128),
PROC_ORG_FLAG varchar(8),
ORG_TX_FIN_FLAG varchar(8),
PRE_PROC_BIOP_FLAG varchar(8),
POST_PROC_BIOP_FLAG varchar(8),
MARG_ORG_FLAG varchar(8),
PRES_CUL_POS_FLAG varchar(8),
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
INSERT INTO tmp.tmp_opo_qctag_org_deta_99_final
(
DON_ORGAN_ID,
DONATION_ID,
TRAN_OPER_EXEC_FLAG,
DONOR_PAT_ID,
ORG_PROC_AT,
TRANSP_AT,
ORGAN_TYPE_CODE,
ORGAN_TYPE_NO,
ORGAN_TYPE_NAME,
ORGAN_STATUS_CODE,
ORGAN_STATUS_NO,
ORGAN_STATUS_NAME,
PRE_BIOPSY_AT,
POST_BIOPSY_AT,
PRES_CUL_RES_CODE,
PRES_CUL_RES_NO,
PRES_CUL_RES_NAME,
ORG_QUA_ASSE_CODE,
ORG_QUA_ASSE_NO,
ORG_QUA_ASSE_NAME,
PROC_ORG_FLAG,
ORG_TX_FIN_FLAG,
PRE_PROC_BIOP_FLAG,
POST_PROC_BIOP_FLAG,
MARG_ORG_FLAG,
PRES_CUL_POS_FLAG,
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
f.DON_ORGAN_ID,
     -- 人体器官捐献器官明细标识
f.DONATION_ID,
     -- 人体器官捐献确认标识
f.TRAN_OPER_EXEC_FLAG,
     -- tran_oper_exec_flag
f.DONOR_PAT_ID,
     -- donor_pat_id
f.ORG_PROC_AT,
     -- org_proc_at
f.TRANSP_AT,
     -- transp_at
f.ORGAN_TYPE_CODE,
     -- organ_type_code
f.ORGAN_TYPE_NO,
     -- organ_type_no
f.ORGAN_TYPE_NAME,
     -- organ_type_name
f.ORGAN_STATUS_CODE,
     -- organ_status_code
f.ORGAN_STATUS_NO,
     -- organ_status_no
f.ORGAN_STATUS_NAME,
     -- organ_status_name
f.PRE_BIOPSY_AT,
     -- pre_biopsy_at
f.POST_BIOPSY_AT,
     -- post_biopsy_at
f.PRES_CUL_RES_CODE,
     -- pres_cul_res_code
f.PRES_CUL_RES_NO,
     -- pres_cul_res_no
f.PRES_CUL_RES_NAME,
     -- pres_cul_res_name
f.ORG_QUA_ASSE_CODE,
     -- org_qua_asse_code
f.ORG_QUA_ASSE_NO,
     -- org_qua_asse_no
f.ORG_QUA_ASSE_NAME,
     -- org_qua_asse_name
f.PROC_ORG_FLAG,
     -- proc_org_flag
f.ORG_TX_FIN_FLAG,
     -- org_tx_fin_flag
f.PRE_PROC_BIOP_FLAG,
     -- pre_proc_biop_flag
f.POST_PROC_BIOP_FLAG,
     -- post_proc_biop_flag
f.MARG_ORG_FLAG,
     -- marg_org_flag
f.PRES_CUL_POS_FLAG,
     -- pres_cul_pos_flag
f.CURRENT_STATUS,
     -- current_status
f.HOSPITAL_AREA_ID,
     -- hospital_area_id
f.HOSPITAL_AREA_NO,
     -- hospital_area_no
f.HOSP_SCOPE_SOID,
     -- 医疗机构主数据标识
f.HOSPITAL_SOID,
     -- 院区主数据标识
f.SYS_SOID,
     -- 系统标识
f.IS_DEL,
     -- 删除标志
f.CREATED_AT,
     -- 源表创建时间
f.MODIFIED_AT,
     -- 源表修改时间
f.SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC,
     -- 是否同步
f.LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间字符
f.LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_org_deta_01_base f
;
DELETE 
FROM public.OPO_QCTAG_ORG_DETA t
USING tmp.tmp_opo_qctag_org_deta_main m
WHERE
t.DON_ORGAN_ID = m.DON_ORGAN_ID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND t.SYS_SOID = m.SYS_SOID
;
INSERT INTO public.OPO_QCTAG_ORG_DETA
(
DON_ORGAN_ID,
DONATION_ID,
TRAN_OPER_EXEC_FLAG,
DONOR_PAT_ID,
ORG_PROC_AT,
TRANSP_AT,
ORGAN_TYPE_CODE,
ORGAN_TYPE_NO,
ORGAN_TYPE_NAME,
ORGAN_STATUS_CODE,
ORGAN_STATUS_NO,
ORGAN_STATUS_NAME,
PRE_BIOPSY_AT,
POST_BIOPSY_AT,
PRES_CUL_RES_CODE,
PRES_CUL_RES_NO,
PRES_CUL_RES_NAME,
ORG_QUA_ASSE_CODE,
ORG_QUA_ASSE_NO,
ORG_QUA_ASSE_NAME,
PROC_ORG_FLAG,
ORG_TX_FIN_FLAG,
PRE_PROC_BIOP_FLAG,
POST_PROC_BIOP_FLAG,
MARG_ORG_FLAG,
PRES_CUL_POS_FLAG,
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
f.DON_ORGAN_ID,
     -- 人体器官捐献器官明细标识
f.DONATION_ID,
     -- 人体器官捐献确认标识
f.TRAN_OPER_EXEC_FLAG,
     -- tran_oper_exec_flag
f.DONOR_PAT_ID,
     -- donor_pat_id
f.ORG_PROC_AT,
     -- org_proc_at
f.TRANSP_AT,
     -- transp_at
f.ORGAN_TYPE_CODE,
     -- organ_type_code
f.ORGAN_TYPE_NO,
     -- organ_type_no
f.ORGAN_TYPE_NAME,
     -- organ_type_name
f.ORGAN_STATUS_CODE,
     -- organ_status_code
f.ORGAN_STATUS_NO,
     -- organ_status_no
f.ORGAN_STATUS_NAME,
     -- organ_status_name
f.PRE_BIOPSY_AT,
     -- pre_biopsy_at
f.POST_BIOPSY_AT,
     -- post_biopsy_at
f.PRES_CUL_RES_CODE,
     -- pres_cul_res_code
f.PRES_CUL_RES_NO,
     -- pres_cul_res_no
f.PRES_CUL_RES_NAME,
     -- pres_cul_res_name
f.ORG_QUA_ASSE_CODE,
     -- org_qua_asse_code
f.ORG_QUA_ASSE_NO,
     -- org_qua_asse_no
f.ORG_QUA_ASSE_NAME,
     -- org_qua_asse_name
f.PROC_ORG_FLAG,
     -- proc_org_flag
f.ORG_TX_FIN_FLAG,
     -- org_tx_fin_flag
f.PRE_PROC_BIOP_FLAG,
     -- pre_proc_biop_flag
f.POST_PROC_BIOP_FLAG,
     -- post_proc_biop_flag
f.MARG_ORG_FLAG,
     -- marg_org_flag
f.PRES_CUL_POS_FLAG,
     -- pres_cul_pos_flag
f.CURRENT_STATUS,
     -- current_status
f.HOSPITAL_AREA_ID,
     -- hospital_area_id
f.HOSPITAL_AREA_NO,
     -- hospital_area_no
f.HOSP_SCOPE_SOID,
     -- 医疗机构主数据标识
f.HOSPITAL_SOID,
     -- 院区主数据标识
f.SYS_SOID,
     -- 系统标识
f.IS_DEL,
     -- 删除标志
f.CREATED_AT,
     -- 源表创建时间
f.MODIFIED_AT,
     -- 源表修改时间
f.SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC,
     -- 是否同步
f.LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间字符
f.LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_org_deta_99_final f
;
```

