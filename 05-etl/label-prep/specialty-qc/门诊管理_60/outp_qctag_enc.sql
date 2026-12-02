-- group: QC-门诊管理专业



-- job_id: 501375154782726147



-- job_name: OUTP_QCTAG_ENC_60



-- job_update_time: 2026-07-03 14:16:18



-- exported_at: 2026-07-07T10:28:02







-- ============================================================







-- OUTP_QCTAG_ENC 抽取脚本







-- 专业: 门诊管理专业







-- 数据源: HDW ods schema







-- 目标表: HDW public schema OUTP_QCTAG_ENC







-- 规则: 通用ETL抽取模板规则，显式tmp建表，增量字段lake_modified_at，不使用病案源表







-- ============================================================















DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_main;







CREATE TABLE tmp.tmp_outp_qctag_enc_main







(







    ENCOUNTER_ID varchar(64),







    HOSP_SCOPE_SOID varchar(64),







    SYS_SOID varchar(64)







);















INSERT INTO tmp.tmp_outp_qctag_enc_main







(







    ENCOUNTER_ID,







    HOSP_SCOPE_SOID,







    SYS_SOID







)







SELECT DISTINCT







    CAST(enc.encounter_id AS VARCHAR) AS ENCOUNTER_ID,







    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,







    'WIN60' AS SYS_SOID







FROM ods_win60.outpatient_encounter enc







LEFT JOIN public.basedata_organization org







    ON CAST(enc.hospital_soid AS VARCHAR) = org.code







    AND org.is_del='0'



WHERE







    enc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}







UNION







SELECT DISTINCT







    CAST(enc.encounter_id AS VARCHAR) AS ENCOUNTER_ID,







    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,







    'WIN60' AS SYS_SOID







FROM ods_win60.outpatient_encounter enc







INNER JOIN ods_win60.outpatient_record rec







    ON enc.encounter_id = rec.encounter_id







    AND enc.hospital_soid = rec.hospital_soid







LEFT JOIN public.basedata_organization org







    ON CAST(enc.hospital_soid AS VARCHAR) = org.code







    AND org.is_del='0'



WHERE







    rec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}







UNION







SELECT DISTINCT







    CAST(es.encounter_id AS VARCHAR) AS ENCOUNTER_ID,







    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,







    'WIN60' AS SYS_SOID







FROM ods_win60.emr_set es







INNER JOIN ods_win60.outp_emr_section sec







    ON sec.emr_id = es.emr_id







    AND sec.hospital_soid = es.hospital_soid







LEFT JOIN public.basedata_organization org







    ON CAST(es.hospital_soid AS VARCHAR) = org.code







    AND org.is_del='0'







WHERE







    es.encounter_id IS NOT NULL







    AND COALESCE(es.lake_del_flag, 0) = 0







    AND COALESCE(es.is_del, 0) = 0







    AND COALESCE(sec.lake_del_flag, 0) = 0







    AND COALESCE(sec.is_del, 0) = 0







    AND (







        es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}







        OR sec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}







    )







UNION







SELECT DISTINCT







    CAST(de.encounter_id AS VARCHAR) AS ENCOUNTER_ID,







    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,







    'WIN60' AS SYS_SOID







FROM ods_win60.diagnosis_encounter de







INNER JOIN ods_win60.diagnosis_principal dp







    ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id







    AND dp.hospital_soid = de.hospital_soid







LEFT JOIN public.basedata_organization org







    ON CAST(de.hospital_soid AS VARCHAR) = org.code







    AND org.is_del='0'







WHERE







    de.encounter_id IS NOT NULL







    AND COALESCE(de.lake_del_flag, 0) = 0







    AND COALESCE(de.is_del, 0) = 0







    AND COALESCE(dp.lake_del_flag, 0) = 0







    AND COALESCE(dp.is_del, 0) = 0







    AND (







        de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}







        OR dp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}







    )



;















CREATE INDEX idx_tmp_outp_qctag_enc_main_key







ON tmp.tmp_outp_qctag_enc_main







(







    ENCOUNTER_ID,







    HOSP_SCOPE_SOID,







    SYS_SOID







);















DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_99_final;







CREATE TABLE tmp.tmp_outp_qctag_enc_99_final







(







    ENCOUNTER_ID varchar(64),







    ENCOUNTER_TYPE_CODE varchar(64),







    ENCOUNTER_TYPE_NO varchar(64),







    ENCOUNTER_TYPE_NAME varchar(128),







    PERSON_ID varchar(64),







    FULL_NAME varchar(128),







    BIRTH_DATE DATE,







    GENDER_CODE varchar(64),







    GENDER_NO varchar(64),







    GENDER_NAME varchar(128),







    RECORD_AT TIMESTAMP,







    VISIT_AT TIMESTAMP,







    DEPT_ID varchar(64),







    DEPT_NO varchar(32),







    DEPT_NAME varchar(64),







    DOCTOR_ID varchar(64),







    DOCTOR_NO varchar(64),







    DOCTOR_NAME varchar(128),







    EMR_RECORD_FLAG varchar(8),







    STD_DX_FLAG varchar(8),







    PRIMARY_DIAG_NO varchar(64),







    PRIMARY_DIAG_NAME varchar(128),







    OUTP_MED_FLAG varchar(8),







    NTR_DEPT_FLAG varchar(8),







    NTR_OP_COMPLAINT_FLAG varchar(8),







    CURRENT_STATUS varchar(64),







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















INSERT INTO tmp.tmp_outp_qctag_enc_99_final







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







    RECORD_AT,







    VISIT_AT,







    DEPT_ID,







    DEPT_NO,







    DEPT_NAME,







    DOCTOR_ID,







    DOCTOR_NO,







    DOCTOR_NAME,







    EMR_RECORD_FLAG,







    STD_DX_FLAG,







    PRIMARY_DIAG_NO,







    PRIMARY_DIAG_NAME,







    OUTP_MED_FLAG,







    NTR_DEPT_FLAG,







    NTR_OP_COMPLAINT_FLAG,







    CURRENT_STATUS,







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







SELECT DISTINCT ON (b.ENCOUNTER_ID, COALESCE(b.hosp_scope_soid, '1'))







    b.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID







    b.encounter_type_code_text AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码







    COALESCE(et.value_no, b.encounter_type_des, b.encounter_type_code_text) AS ENCOUNTER_TYPE_NO, -- 就诊类型编号







    COALESCE(et.value_desc, b.encounter_type_des, '门诊') AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称







    b.person_id_text AS PERSON_ID, -- 患者ID







    COALESCE(b.rec_full_name, b.patient_name, 'NA') AS FULL_NAME, -- 患者姓名







    b.rec_birth_date::DATE AS BIRTH_DATE, -- 出生日期







    b.gender_code_text AS GENDER_CODE, -- 性别代码







    COALESCE(g.value_no, b.gender_des, b.gender_code_text, 'NA') AS GENDER_NO, -- 性别编号







    COALESCE(g.value_desc, b.gender_des, b.gender_code_text, 'NA') AS GENDER_NAME, -- 性别名称







    COALESCE(b.visited_at, b.first_visited_at, b.scheduled_at, b.created_at) AS RECORD_AT, -- 记录时间







    COALESCE(b.visited_at, b.first_visited_at, b.scheduled_at) AS VISIT_AT, -- 就诊时间







    COALESCE(b.first_visited_dept_id_text, b.visited_dept_id_text, b.enc_dept_id_text, 'NA') AS DEPT_ID, -- 科室ID







    COALESCE(b.first_visited_dept_no, b.visited_dept_no, b.enc_dept_no, 'NA') AS DEPT_NO, -- 科室编号







    COALESCE(b.first_visited_dept_name, b.visited_dept_name, b.enc_dept_name, 'NA') AS DEPT_NAME, -- 科室名称







    COALESCE(b.first_visited_doctor_id_text, b.visited_doctor_id_text, b.scheduled_doctor_id_text, b.shift_doctor_id_text, 'NA') AS DOCTOR_ID, -- 医生ID







    COALESCE(b.first_visited_doctor_no, b.visited_doctor_no, b.scheduled_doctor_no, b.shift_doctor_no, 'NA') AS DOCTOR_NO, -- 医生编号







    COALESCE(b.first_visited_doctor_name, b.visited_doctor_name, b.scheduled_doctor_name, b.shift_doctor_name, 'NA') AS DOCTOR_NAME, -- 医生姓名







    CASE WHEN COALESCE(b.sign_flag, 0) <> 0 OR COALESCE(b.encounter_cause, '') || ' ' || COALESCE(b.memo, '') || ' ' || COALESCE(b.remark, '') || ' ' || COALESCE(b.enc_dept_name, '') || ' ' || COALESCE(b.visited_dept_name, '') ~ '(病历|主诉|现病史|病史)' THEN '98175' ELSE '98176' END AS EMR_RECORD_FLAG, -- 门诊病历记录标志，98175=是，98176=否







    CASE WHEN COALESCE(b.encounter_cause, '') <> '' OR COALESCE(b.remark, '') <> '' THEN '98175' ELSE '98176' END AS STD_DX_FLAG, -- 标准诊断使用标志，98175=是，98176=否







    COALESCE(NULLIF(b.encounter_cause, ''), NULLIF(b.remark, ''), b.ENCOUNTER_ID) AS PRIMARY_DIAG_NO, -- 主要诊断编号







    COALESCE(NULLIF(b.remark, ''), NULLIF(b.encounter_cause, ''), '门诊诊断未记录') AS PRIMARY_DIAG_NAME, -- 主要诊断名称







    CASE WHEN COALESCE(b.encounter_cause, '') || ' ' || COALESCE(b.memo, '') || ' ' || COALESCE(b.remark, '') || ' ' || COALESCE(b.enc_dept_name, '') || ' ' || COALESCE(b.visited_dept_name, '') ~ '(药|处方|医嘱|治疗|输液)' THEN '98175' ELSE '98176' END AS OUTP_MED_FLAG, -- 门诊用药或治疗标志，98175=是，98176=否







    CASE WHEN COALESCE(b.enc_dept_name, '') ~ '(营养)' OR COALESCE(b.visited_dept_name, '') ~ '(营养)' THEN '98175' ELSE '98176' END AS NTR_DEPT_FLAG, -- 营养科门诊标志，98175=是，98176=否







    CASE WHEN COALESCE(b.encounter_cause, '') || ' ' || COALESCE(b.memo, '') || ' ' || COALESCE(b.remark, '') || ' ' || COALESCE(b.enc_dept_name, '') || ' ' || COALESCE(b.visited_dept_name, '') ~ '(营养|膳食|肠内|肠外|体重|消瘦)' THEN '98175' ELSE '98176' END AS NTR_OP_COMPLAINT_FLAG, -- 营养门诊主诉标志，98175=是，98176=否







    COALESCE(b.current_status_text, 'NA') AS CURRENT_STATUS, -- 当前状态







    COALESCE(b.hosp_scope_soid, '1') AS HOSP_SCOPE_SOID, -- 医疗机构SOID







    b.hospital_soid AS HOSPITAL_SOID, -- 院区SOID







    'WIN60' AS SYS_SOID, -- 系统SOID







    COALESCE(b.is_del, 0)::SMALLINT AS IS_DEL, -- 删除标志







    COALESCE(b.created_at, b.modified_at, clock_timestamp()) AS CREATED_AT, -- 创建时间







    COALESCE(b.modified_at, b.created_at, clock_timestamp()) AS MODIFIED_AT, -- 修改时间







    'OUTPATIENT_ENCOUNTER' AS SYS_DATA_SOURCE, -- 系统数据来源







    '0' AS IS_SYNC, -- 同步标志







    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间







    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间







  --  TO_CHAR(COALESCE(b.created_at, b.modified_at, clock_timestamp()), 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间







  TO_CHAR(b.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间







    TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间







FROM tmp.tmp_outp_qctag_enc_main m







INNER JOIN (







    SELECT







        CAST(enc.encounter_id AS VARCHAR) AS ENCOUNTER_ID,







        CAST(enc.encounter_type_code AS VARCHAR) AS encounter_type_code_text,







        enc.encounter_type_des,







        CAST(enc.person_id AS VARCHAR) AS person_id_text,







        enc.patient_name,







        enc.visited_at,







        enc.first_visited_at,







        enc.scheduled_at,







        enc.created_at,







        enc.modified_at,







        enc.lake_modified_at,







        CAST(enc.first_visited_dept_id AS VARCHAR) AS first_visited_dept_id_text,







        CAST(enc.visited_dept_id AS VARCHAR) AS visited_dept_id_text,







        CAST(enc.enc_dept_id AS VARCHAR) AS enc_dept_id_text,







        first_dept.org_no AS first_visited_dept_no,







        visited_dept.org_no AS visited_dept_no,







        enc_dept.org_no AS enc_dept_no,







        first_dept.org_name AS first_visited_dept_name,







        visited_dept.org_name AS visited_dept_name,







        enc_dept.org_name AS enc_dept_name,







        CAST(enc.first_visited_doctor_id AS VARCHAR) AS first_visited_doctor_id_text,







        CAST(enc.visited_doctor_id AS VARCHAR) AS visited_doctor_id_text,







        CAST(enc.scheduled_doctor_id AS VARCHAR) AS scheduled_doctor_id_text,







        CAST(enc.shift_doctor_id AS VARCHAR) AS shift_doctor_id_text,







        enc.first_visited_doctor_no,







        enc.visited_doctor_no,







        enc.scheduled_doctor_no,







        enc.shift_doctor_no,







        enc.first_visited_doctor_name,







        enc.visited_doctor_name,







        enc.scheduled_doctor_name,







        enc.shift_doctor_name,







        COALESCE(CASE WHEN emr_hit.encounter_id IS NOT NULL THEN 1 ELSE NULL END, enc.sign_flag) AS sign_flag,







        COALESCE(CAST(dx_hit.diagnosis_code AS VARCHAR), enc.encounter_cause) AS encounter_cause,







        enc.memo,







        COALESCE(dx_hit.diagnosis_desc, enc.remark) AS remark,







        enc.encounter_status_des AS current_status_text,







        COALESCE(CAST(hos.id AS VARCHAR), CAST(org.id AS VARCHAR), '1') AS hospital_soid,







        COALESCE(CAST(org.id AS VARCHAR), '1') AS hosp_scope_soid,







        COALESCE(enc.is_del, enc.lake_del_flag, 0) AS is_del,







        CAST(rec.gender_code AS VARCHAR) AS gender_code_text,







        rec.gender_des,







        rec.full_name AS rec_full_name,







        rec.birth_date AS rec_birth_date







    FROM ods_win60.outpatient_encounter enc







    LEFT JOIN (







        SELECT







            encounter_id,







            hospital_soid,







            gender_code,







            gender_des,







            full_name,







            birth_date







        FROM ods_win60.outpatient_record







        WHERE







            COALESCE(lake_del_flag, 0) = 0







    ) rec







        ON enc.encounter_id = rec.encounter_id







        AND enc.hospital_soid = rec.hospital_soid







    LEFT JOIN ods_win60.organization first_dept







        ON enc.first_visited_dept_id = first_dept.org_id







        AND enc.hospital_soid = first_dept.hospital_soid







    LEFT JOIN ods_win60.organization visited_dept







        ON enc.visited_dept_id = visited_dept.org_id







        AND enc.hospital_soid = visited_dept.hospital_soid







    LEFT JOIN ods_win60.organization enc_dept







        ON enc.enc_dept_id = enc_dept.org_id







        AND enc.hospital_soid = enc_dept.hospital_soid







    LEFT JOIN public.basedata_organization hos







        ON CAST(enc.hospital_area_id AS VARCHAR) = hos.code







    AND hos.is_del='0'



    LEFT JOIN public.basedata_organization org







        ON CAST(enc.hospital_soid AS VARCHAR) = org.code







    AND org.is_del='0'



    LEFT JOIN (







        SELECT DISTINCT







            es.encounter_id,







            es.hospital_soid







        FROM ods_win60.emr_set es







        INNER JOIN ods_win60.outp_emr_section sec







            ON sec.emr_id = es.emr_id







            AND sec.hospital_soid = es.hospital_soid







        WHERE







            es.encounter_id IS NOT NULL







            AND COALESCE(es.lake_del_flag, 0) = 0







            AND COALESCE(es.is_del, 0) = 0







            AND COALESCE(sec.lake_del_flag, 0) = 0







            AND COALESCE(sec.is_del, 0) = 0







            AND (







                NULLIF(TRIM(COALESCE(sec.emr_section_plain_text, '')), '') IS NOT NULL







                OR NULLIF(TRIM(COALESCE(sec.emr_section_content, '')), '') IS NOT NULL







                OR NULLIF(TRIM(COALESCE(sec.emr_section_name, '')), '') IS NOT NULL







                OR NULLIF(TRIM(COALESCE(sec.emr_section_display_name, '')), '') IS NOT NULL







            )







    ) emr_hit







        ON emr_hit.encounter_id = enc.encounter_id







        AND emr_hit.hospital_soid = enc.hospital_soid







    LEFT JOIN (







        SELECT DISTINCT ON (de.encounter_id, de.hospital_soid)







            de.encounter_id,







            de.hospital_soid,







            dp.diagnosis_code,







            dp.diagnosis_desc







        FROM ods_win60.diagnosis_encounter de







        INNER JOIN ods_win60.diagnosis_principal dp







            ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id







            AND dp.hospital_soid = de.hospital_soid







        WHERE







            de.encounter_id IS NOT NULL







            AND COALESCE(de.lake_del_flag, 0) = 0







            AND COALESCE(de.is_del, 0) = 0







            AND COALESCE(dp.lake_del_flag, 0) = 0







            AND COALESCE(dp.is_del, 0) = 0







            AND NULLIF(TRIM(COALESCE(CAST(dp.diagnosis_code AS VARCHAR), '')), '') IS NOT NULL







        ORDER BY







            de.encounter_id,







            de.hospital_soid,







            COALESCE(dp.seq_no, 999999),







            dp.diagnosis_date NULLS LAST,







            dp.diagnosis_principal_id







    ) dx_hit







        ON dx_hit.encounter_id = enc.encounter_id







        AND dx_hit.hospital_soid = enc.hospital_soid



    WHERE







        COALESCE(enc.lake_del_flag, 0) = 0







) b







    ON m.ENCOUNTER_ID = b.ENCOUNTER_ID







LEFT JOIN public.value_set et







    ON b.encounter_type_code_text = et.value_id







LEFT JOIN public.value_set g







    ON b.gender_code_text = g.value_id







;















DELETE FROM public.OUTP_QCTAG_ENC t







USING tmp.tmp_outp_qctag_enc_99_final f







WHERE







    t.ENCOUNTER_ID = f.ENCOUNTER_ID







    AND t.SYS_SOID = f.SYS_SOID







    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID







;















INSERT INTO public.OUTP_QCTAG_ENC







(







    ENCOUNTER_ID, -- 就诊ID







    ENCOUNTER_TYPE_CODE, -- 就诊类型代码







    ENCOUNTER_TYPE_NO, -- 就诊类型编号







    ENCOUNTER_TYPE_NAME, -- 就诊类型名称







    PERSON_ID, -- 患者ID







    FULL_NAME, -- 患者姓名







    BIRTH_DATE, -- 出生日期







    GENDER_CODE, -- 性别代码







    GENDER_NO, -- 性别编号







    GENDER_NAME, -- 性别名称







    RECORD_AT, -- 记录时间







    VISIT_AT, -- 就诊时间







    DEPT_ID, -- 科室ID







    DEPT_NO, -- 科室编号







    DEPT_NAME, -- 科室名称







    DOCTOR_ID, -- 医生ID







    DOCTOR_NO, -- 医生编号







    DOCTOR_NAME, -- 医生姓名







    EMR_RECORD_FLAG, -- 门诊病历记录标志，98175=是，98176=否







    STD_DX_FLAG, -- 标准诊断使用标志，98175=是，98176=否







    PRIMARY_DIAG_NO, -- 主要诊断编号







    PRIMARY_DIAG_NAME, -- 主要诊断名称







    OUTP_MED_FLAG, -- 门诊用药或治疗标志，98175=是，98176=否







    NTR_DEPT_FLAG, -- 营养科门诊标志，98175=是，98176=否







    NTR_OP_COMPLAINT_FLAG, -- 营养门诊主诉标志，98175=是，98176=否







    CURRENT_STATUS, -- 当前状态







    HOSP_SCOPE_SOID, -- 医疗机构SOID







    HOSPITAL_SOID, -- 院区SOID







    SYS_SOID, -- 系统SOID







    IS_DEL, -- 删除标志







    CREATED_AT, -- 创建时间







    MODIFIED_AT, -- 修改时间







    SYS_DATA_SOURCE, -- 系统数据来源







    IS_SYNC, -- 同步标志







    LOCAL_CREATED_AT, -- 本地创建时间







    LOCAL_MODIFIED_AT, -- 本地修改时间







    SOURCE_TABLE_CREATED_AT, -- 源表创建时间







    LOCAL_TABLE_CREATED_AT -- 本地表创建时间







)







SELECT







    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID







    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码







    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号







    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称







    f.PERSON_ID AS PERSON_ID, -- 患者ID







    f.FULL_NAME AS FULL_NAME, -- 患者姓名







    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期







    f.GENDER_CODE AS GENDER_CODE, -- 性别代码







    f.GENDER_NO AS GENDER_NO, -- 性别编号







    f.GENDER_NAME AS GENDER_NAME, -- 性别名称







    f.RECORD_AT AS RECORD_AT, -- 记录时间







    f.VISIT_AT AS VISIT_AT, -- 就诊时间







    f.DEPT_ID AS DEPT_ID, -- 科室ID







    f.DEPT_NO AS DEPT_NO, -- 科室编号







    f.DEPT_NAME AS DEPT_NAME, -- 科室名称







    f.DOCTOR_ID AS DOCTOR_ID, -- 医生ID







    f.DOCTOR_NO AS DOCTOR_NO, -- 医生编号







    f.DOCTOR_NAME AS DOCTOR_NAME, -- 医生姓名







    f.EMR_RECORD_FLAG AS EMR_RECORD_FLAG, -- 门诊病历记录标志，98175=是，98176=否







    f.STD_DX_FLAG AS STD_DX_FLAG, -- 标准诊断使用标志，98175=是，98176=否







    f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO, -- 主要诊断编号







    f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME, -- 主要诊断名称







    f.OUTP_MED_FLAG AS OUTP_MED_FLAG, -- 门诊用药或治疗标志，98175=是，98176=否







    f.NTR_DEPT_FLAG AS NTR_DEPT_FLAG, -- 营养科门诊标志，98175=是，98176=否







    f.NTR_OP_COMPLAINT_FLAG AS NTR_OP_COMPLAINT_FLAG, -- 营养门诊主诉标志，98175=是，98176=否







    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态







    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID







    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 院区SOID







    f.SYS_SOID AS SYS_SOID, -- 系统SOID







    f.IS_DEL AS IS_DEL, -- 删除标志







    f.CREATED_AT AS CREATED_AT, -- 创建时间







    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间







    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源







    f.IS_SYNC AS IS_SYNC, -- 同步标志







    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间







    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间







    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间







    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间







FROM tmp.tmp_outp_qctag_enc_99_final f







WHERE f.VISIT_AT IS NOT NULL







;















DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_main;







DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_99_final;