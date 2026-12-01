-- ============================================================
-- OUTP_QCTAG_ENC_APP 门诊专项 60版 HDW 抽取脚本
-- 目标表: public.OUTP_QCTAG_ENC_APP
-- 源库: ods_win60
-- 目标库: public
-- 规则: ODS lake_modified_at增量；flag按98175/98176输出；不使用通配字段、CTE或CTAS。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_app_main;
CREATE TABLE tmp.tmp_outp_qctag_enc_app_main (APPOINTMENT_ID numeric, SYS_SOID varchar(64), HOSP_SCOPE_SOID varchar(64));
INSERT INTO tmp.tmp_outp_qctag_enc_app_main (APPOINTMENT_ID,SYS_SOID,HOSP_SCOPE_SOID)
SELECT DISTINCT a.appointment_id,'WIN60',COALESCE((SELECT o.id FROM public.basedata_organization o WHERE o.code=(a.hospital_soid)::varchar AND o.is_del='0' LIMIT 1),'1')
FROM ods_win60.appointment a
LEFT JOIN ods_win60.outpatient_encounter e ON e.encounter_id=a.encounter_id AND e.hospital_soid=a.hospital_soid
LEFT JOIN ods_win60.organization dept ON dept.org_id=e.enc_dept_id
LEFT JOIN ods_win60.register r ON r.encounter_id=a.encounter_id AND r.hospital_soid=a.hospital_soid
LEFT JOIN public.value_set et ON CAST(e.encounter_type_code AS varchar)=et.value_id WHERE COALESCE(a.lake_del_flag,0)=0 AND (a.lake_modified_at >= ${QCTAG_INCREMENT_TIME} OR e.lake_modified_at >= ${QCTAG_INCREMENT_TIME} OR dept.lake_modified_at >= ${QCTAG_INCREMENT_TIME} OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME});

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_app_01_result;
CREATE TABLE tmp.tmp_outp_qctag_enc_app_01_result (
    APPOINTMENT_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    RECORD_AT timestamp,
    APPOINTED_AT timestamp,
    APPT_TIME_PERIOD varchar(16),
    APNT_DEPT_ID varchar(64),
    APNT_DEPT_NO varchar(32),
    APNT_DEPT_NAME varchar(64),
    CS_CHANNEL_TYPE_CODE varchar(64),
    CS_CHANNEL_TYPE_NO varchar(64),
    CS_CHANNEL_TYPE_NAME varchar(128),
    VALID_APNT_FLAG varchar(8),
    APNT_QTY numeric(9,2),
    CANCEL_APNT_FLAG varchar(8),
    CANCEL_APNT_AT timestamp,
    BREAK_APNT_FLAG varchar(8),
    REGISTER_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL smallint,
    CREATED_AT timestamp,
    MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_outp_qctag_enc_app_01_result (
    APPOINTMENT_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    RECORD_AT,
    APPOINTED_AT,
    APPT_TIME_PERIOD,
    APNT_DEPT_ID,
    APNT_DEPT_NO,
    APNT_DEPT_NAME,
    CS_CHANNEL_TYPE_CODE,
    CS_CHANNEL_TYPE_NO,
    CS_CHANNEL_TYPE_NAME,
    VALID_APNT_FLAG,
    APNT_QTY,
    CANCEL_APNT_FLAG,
    CANCEL_APNT_AT,
    BREAK_APNT_FLAG,
    REGISTER_FLAG,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT
)
SELECT DISTINCT ON (a.appointment_id)
    a.appointment_id::varchar AS APPOINTMENT_ID,
    a.encounter_id::varchar AS ENCOUNTER_ID,
    e.encounter_type_code::varchar AS ENCOUNTER_TYPE_CODE,
    (SELECT v.value_no FROM public.value_set v WHERE v.value_id=(e.encounter_type_code)::varchar LIMIT 1) AS ENCOUNTER_TYPE_NO,
    (SELECT v.value_desc FROM public.value_set v WHERE v.value_id=(e.encounter_type_code)::varchar LIMIT 1) AS ENCOUNTER_TYPE_NAME,
    e.person_id::varchar AS PERSON_ID,
    a.created_at AS RECORD_AT,
    a.appointed_at AS APPOINTED_AT,
    e.scheduled_time_period AS APPT_TIME_PERIOD,
    e.enc_dept_id::varchar AS APNT_DEPT_ID,
    dept.org_no AS APNT_DEPT_NO,
    COALESCE(dept.org_name,e.enc_dept_name) AS APNT_DEPT_NAME,
    a.cs_channel_type_code::varchar AS CS_CHANNEL_TYPE_CODE,
    (SELECT v.value_no FROM public.value_set v WHERE v.value_id=(a.cs_channel_type_code)::varchar LIMIT 1) AS CS_CHANNEL_TYPE_NO,
    (SELECT v.value_desc FROM public.value_set v WHERE v.value_id=(a.cs_channel_type_code)::varchar LIMIT 1) AS CS_CHANNEL_TYPE_NAME,
    CASE WHEN COALESCE(a.is_del,0)=0 AND a.canceled_at IS NULL THEN '98175' ELSE '98176' END AS VALID_APNT_FLAG,
    CASE WHEN a.canceled_at IS NULL THEN 1 ELSE 0 END AS APNT_QTY,
    CASE WHEN a.canceled_at IS NOT NULL THEN '98175' ELSE '98176' END AS CANCEL_APNT_FLAG,
    a.canceled_at AS CANCEL_APNT_AT,
    CASE WHEN a.canceled_at IS NULL AND e.visited_at IS NULL AND a.appointed_at < clock_timestamp() THEN '98175' ELSE '98176' END AS BREAK_APNT_FLAG,
    CASE WHEN r.register_id IS NOT NULL THEN '98175' ELSE '98176' END AS REGISTER_FLAG,
    a.appointment_payment_status::varchar AS CURRENT_STATUS,
    e.hospital_area_id::varchar AS HOSPITAL_AREA_ID,
    e.hospital_area_id::varchar AS HOSPITAL_AREA_NO,
    COALESCE((SELECT o.id FROM public.basedata_organization o WHERE o.code=(a.hospital_soid)::varchar AND o.is_del='0' LIMIT 1),'1') AS HOSP_SCOPE_SOID,
    COALESCE((SELECT o.id FROM public.basedata_organization o WHERE o.code=(COALESCE(e.hospital_area_id,e.hospital_soid))::varchar AND o.is_del='0' LIMIT 1),'1') AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(a.is_del,0)::smallint AS IS_DEL,
    a.created_at AS CREATED_AT,
    clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_outp_qctag_enc_app_main main_keys
INNER JOIN ods_win60.appointment a ON a.appointment_id=main_keys.APPOINTMENT_ID

LEFT JOIN ods_win60.outpatient_encounter e ON e.encounter_id=a.encounter_id AND e.hospital_soid=a.hospital_soid
LEFT JOIN ods_win60.organization dept ON dept.org_id=e.enc_dept_id
LEFT JOIN ods_win60.register r ON r.encounter_id=a.encounter_id AND r.hospital_soid=a.hospital_soid
LEFT JOIN public.value_set et ON CAST(e.encounter_type_code AS varchar)=et.value_id
WHERE COALESCE(a.lake_del_flag,0)=0 AND (a.lake_modified_at >= ${QCTAG_INCREMENT_TIME} OR e.lake_modified_at >= ${QCTAG_INCREMENT_TIME} OR dept.lake_modified_at >= ${QCTAG_INCREMENT_TIME} OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
ORDER BY a.appointment_id, a.appointment_id DESC;

DELETE FROM public.OUTP_QCTAG_ENC_APP t USING tmp.tmp_outp_qctag_enc_app_01_result s
WHERE t.APPOINTMENT_ID=s.APPOINTMENT_ID AND t.SYS_SOID=s.SYS_SOID AND t.HOSP_SCOPE_SOID=s.HOSP_SCOPE_SOID;
INSERT INTO public.OUTP_QCTAG_ENC_APP (
    APPOINTMENT_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    RECORD_AT,
    APPOINTED_AT,
    APPT_TIME_PERIOD,
    APNT_DEPT_ID,
    APNT_DEPT_NO,
    APNT_DEPT_NAME,
    CS_CHANNEL_TYPE_CODE,
    CS_CHANNEL_TYPE_NO,
    CS_CHANNEL_TYPE_NAME,
    VALID_APNT_FLAG,
    APNT_QTY,
    CANCEL_APNT_FLAG,
    CANCEL_APNT_AT,
    BREAK_APNT_FLAG,
    REGISTER_FLAG,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT
) SELECT
    APPOINTMENT_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    RECORD_AT,
    APPOINTED_AT,
    APPT_TIME_PERIOD,
    APNT_DEPT_ID,
    APNT_DEPT_NO,
    APNT_DEPT_NAME,
    CS_CHANNEL_TYPE_CODE,
    CS_CHANNEL_TYPE_NO,
    CS_CHANNEL_TYPE_NAME,
    VALID_APNT_FLAG,
    APNT_QTY,
    CANCEL_APNT_FLAG,
    CANCEL_APNT_AT,
    BREAK_APNT_FLAG,
    REGISTER_FLAG,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT
FROM tmp.tmp_outp_qctag_enc_app_01_result;