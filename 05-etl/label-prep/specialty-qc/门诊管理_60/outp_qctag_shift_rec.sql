-- group: QC-门诊管理专业



-- job_id: 501409593977989122



-- job_name: OUTP_QCTAG_SHIFT_REC_60



-- job_update_time: 2026-07-03 14:16:18



-- exported_at: 2026-07-07T10:28:02







-- ============================================================





-- OUTP_QCTAG_SHIFT_REC 抽取脚本





-- 专业: 门诊管理专业





-- 数据源: HDW ods schema





-- 目标表: HDW public schema OUTP_QCTAG_SHIFT_REC





-- 规则: 通用ETL抽取模板规则，显式tmp建表，增量字段lake_modified_at，不使用病案源表





-- ============================================================











DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_main;





CREATE TABLE tmp.tmp_outp_qctag_shift_rec_main





(





    SCHEDULE_ID varchar(64),





    HOSP_SCOPE_SOID varchar(64),





    SYS_SOID varchar(64)





);











INSERT INTO tmp.tmp_outp_qctag_shift_rec_main





(





    SCHEDULE_ID,





    HOSP_SCOPE_SOID,





    SYS_SOID





)





SELECT DISTINCT





    CAST(s.outp_sched_id AS VARCHAR) AS SCHEDULE_ID,





    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,





    'WIN60' AS SYS_SOID





FROM ods_win60.outp_schedule s





LEFT JOIN public.basedata_organization org





    ON CAST(s.hospital_soid AS VARCHAR) = org.code





    AND org.is_del='0'



WHERE





    s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}





UNION





SELECT DISTINCT





    CAST(s.outp_sched_id AS VARCHAR) AS SCHEDULE_ID,





    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,





    'WIN60' AS SYS_SOID





FROM ods_win60.outp_schedule s





INNER JOIN ods_win60.outpatient_encounter enc





    ON s.outp_sched_id = enc.enc_schedule_id





LEFT JOIN public.basedata_organization org





    ON CAST(s.hospital_soid AS VARCHAR) = org.code





    AND org.is_del='0'



WHERE





    enc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}





;











CREATE INDEX idx_tmp_outp_qctag_shift_rec_main_key





ON tmp.tmp_outp_qctag_shift_rec_main





(





    SCHEDULE_ID,





    HOSP_SCOPE_SOID,





    SYS_SOID





);











DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_99_final;





CREATE TABLE tmp.tmp_outp_qctag_shift_rec_99_final





(





    SCHEDULE_ID varchar(64),





    SCHEDULE_DATE TIMESTAMP,





    DEPT_ID varchar(64),





    DEPT_NO varchar(32),





    DEPT_NAME varchar(64),





    DOCTOR_ID varchar(64),





    DOCTOR_NO varchar(64),





    DOCTOR_NAME varchar(128),





    VISIT_DATE TIMESTAMP,





    VISIT_PERIOD_CODE varchar(64),





    VISIT_PERIOD_NO varchar(64),





    VISIT_PERIOD_NAME varchar(128),





    SCHEDULED_FLAG varchar(8),





    APPT_OPEN_FLAG varchar(8),





    ACTUAL_VISIT_FLAG varchar(8),





    ONTIME_FLAG varchar(8),





    SUBSTITUTE_DOC_ID varchar(64),





    SUBSTITUTE_DOC_NO varchar(64),





    SUBSTITUTE_DOC_NAME varchar(128),





    STOP_FLAG varchar(8),





    STOP_REASON_CODE varchar(64),





    STOP_REASON_NAME varchar(128),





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











INSERT INTO tmp.tmp_outp_qctag_shift_rec_99_final





(





    SCHEDULE_ID,





    SCHEDULE_DATE,





    DEPT_ID,





    DEPT_NO,





    DEPT_NAME,





    DOCTOR_ID,





    DOCTOR_NO,





    DOCTOR_NAME,





    VISIT_DATE,





    VISIT_PERIOD_CODE,





    VISIT_PERIOD_NO,





    VISIT_PERIOD_NAME,





    SCHEDULED_FLAG,





    APPT_OPEN_FLAG,





    ACTUAL_VISIT_FLAG,





    ONTIME_FLAG,





    SUBSTITUTE_DOC_ID,





    SUBSTITUTE_DOC_NO,





    SUBSTITUTE_DOC_NAME,





    STOP_FLAG,





    STOP_REASON_CODE,





    STOP_REASON_NAME,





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





SELECT DISTINCT ON (b.SCHEDULE_ID, COALESCE(b.hosp_scope_soid, '1'))





    b.SCHEDULE_ID AS SCHEDULE_ID, -- 排班ID





    b.scheduled_date AS SCHEDULE_DATE, -- 排班日期





    b.enc_dept_id_text AS DEPT_ID, -- 科室ID





    b.enc_dept_id_text AS DEPT_NO, -- 科室编号





    COALESCE(b.visit_address, b.enc_dept_id_text, 'NA') AS DEPT_NAME, -- 科室名称





    COALESCE(b.schedule_doctor_id_text, b.ess_id_text, 'NA') AS DOCTOR_ID, -- 医生ID





    COALESCE(b.schedule_doctor_id_text, b.ess_id_text, 'NA') AS DOCTOR_NO, -- 医生编号





    COALESCE(b.schedule_doctor_id_text, b.ess_id_text, 'NA') AS DOCTOR_NAME, -- 医生姓名





    b.scheduled_date AS VISIT_DATE, -- 出诊日期





    b.noon_type_code_text AS VISIT_PERIOD_CODE, -- 出诊时段代码





    b.noon_type_code_text AS VISIT_PERIOD_NO, -- 出诊时段编号





    COALESCE(b.noon_start_time || '-' || b.noon_end_time, b.noon_type_code_text, 'NA') AS VISIT_PERIOD_NAME, -- 出诊时段名称





    CASE WHEN COALESCE(b.enabled_flag, 0) <> 0 THEN '98175' ELSE '98176' END AS SCHEDULED_FLAG, -- 计划出诊标志，98175=是，98176=否





    CASE WHEN COALESCE(b.resource_qty, 0) > 0 OR COALESCE(b.schedule_open_channels, '') <> '' THEN '98175' ELSE '98176' END AS APPT_OPEN_FLAG, -- 开放预约标志，98175=是，98176=否





    CASE WHEN COALESCE(b.actual_visit_qty, 0) > 0 THEN '98175' ELSE '98176' END AS ACTUAL_VISIT_FLAG, -- 实际出诊标志，98175=是，98176=否





    CASE WHEN b.actual_start_at IS NOT NULL AND b.actual_start_at <= (b.scheduled_date::date + COALESCE(NULLIF(b.noon_start_time, ''), '00:00')::time) THEN '98175' ELSE '98176' END AS ONTIME_FLAG, -- 准时出诊标志，98175=是，98176=否





    COALESCE(b.outp_replace_sched_id_text, b.schedule_doctor_id_text, b.ess_id_text, 'NA') AS SUBSTITUTE_DOC_ID, -- 替诊医生ID





    COALESCE(b.outp_replace_sched_id_text, b.schedule_doctor_id_text, b.ess_id_text, 'NA') AS SUBSTITUTE_DOC_NO, -- 替诊医生编号





    COALESCE(b.outp_replace_sched_id_text, b.schedule_doctor_id_text, b.ess_id_text, 'NA') AS SUBSTITUTE_DOC_NAME, -- 替诊医生姓名





    CASE WHEN b.outp_svc_closed_at IS NOT NULL OR COALESCE(b.outp_svc_closed_reason, '') <> '' THEN '98175' ELSE '98176' END AS STOP_FLAG, -- 停诊标志，98175=是，98176=否





    COALESCE(b.schedule_status_text, '未停诊') AS STOP_REASON_CODE, -- 停诊原因代码





    COALESCE(NULLIF(b.outp_svc_closed_reason, ''), NULLIF(b.outp_svc_closed_reason_ext, ''), '未停诊') AS STOP_REASON_NAME, -- 停诊原因名称





    COALESCE(b.current_status_text, 'NA') AS CURRENT_STATUS, -- 当前状态





    COALESCE(b.hosp_scope_soid, '1') AS HOSP_SCOPE_SOID, -- 医疗机构SOID





    b.hospital_soid AS HOSPITAL_SOID, -- 院区SOID





    'WIN60' AS SYS_SOID, -- 系统SOID





    COALESCE(b.is_del, 0)::SMALLINT AS IS_DEL, -- 删除标志





    COALESCE(b.created_at, b.modified_at, clock_timestamp()) AS CREATED_AT, -- 创建时间





    COALESCE(b.modified_at, b.created_at, clock_timestamp()) AS MODIFIED_AT, -- 修改时间





    'OUTP_SCHEDULE' AS SYS_DATA_SOURCE, -- 系统数据来源





    '0' AS IS_SYNC, -- 同步标志





    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间





    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间





  --  TO_CHAR(COALESCE(b.created_at, b.modified_at, clock_timestamp()), 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间





  TO_CHAR(b.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间





    TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间





FROM tmp.tmp_outp_qctag_shift_rec_main m





INNER JOIN (





    SELECT





        CAST(s.outp_sched_id AS VARCHAR) AS SCHEDULE_ID,





        s.scheduled_date,





        CAST(s.enc_dept_id AS VARCHAR) AS enc_dept_id_text,





        CAST(s.ess_id AS VARCHAR) AS ess_id_text,





        CAST(ds.schedule_doctor_id AS VARCHAR) AS schedule_doctor_id_text,





        s.visit_address,





        CAST(s.noon_type_code AS VARCHAR) AS noon_type_code_text,





        s.noon_start_time,





        s.noon_end_time,





        s.enabled_flag,





        s.resource_qty,





        s.schedule_open_channels,





        s.outp_svc_closed_at,





        s.outp_svc_closed_reason,





        s.outp_svc_closed_reason_ext,





        CAST(s.schedule_status AS VARCHAR) AS schedule_status_text,





        CAST(s.outp_replace_sched_id AS VARCHAR) AS outp_replace_sched_id_text,





        va.actual_start_at,





        va.actual_visit_qty,





        COALESCE(CAST(org.id AS VARCHAR), '1') AS hospital_soid,





        COALESCE(CAST(org.id AS VARCHAR), '1') AS hosp_scope_soid,





        COALESCE(s.is_del, s.lake_del_flag, 0) AS is_del,





        CAST(s.schedule_status AS VARCHAR) AS current_status_text,





        s.created_at,





        s.modified_at,





        s.lake_modified_at





    FROM ods_win60.outp_schedule s





    LEFT JOIN (





        SELECT





            outp_sched_id,





            schedule_doctor_id





        FROM ods_win60.outp_doctor_schedule





        WHERE





            COALESCE(lake_del_flag, 0) = 0





    ) ds





        ON s.outp_sched_id = ds.outp_sched_id





    LEFT JOIN (





        SELECT





            enc_schedule_id,





            MIN(first_visited_at) AS actual_start_at,





            COUNT(*) FILTER (WHERE visited_at IS NOT NULL OR first_visited_at IS NOT NULL) AS actual_visit_qty





        FROM ods_win60.outpatient_encounter





        WHERE





            COALESCE(lake_del_flag, 0) = 0





        GROUP BY





            enc_schedule_id





    ) va





        ON s.outp_sched_id = va.enc_schedule_id





    LEFT JOIN public.basedata_organization org





        ON CAST(s.hospital_soid AS VARCHAR) = org.code





    AND org.is_del='0'



    WHERE





        COALESCE(s.lake_del_flag, 0) = 0





) b





    ON m.SCHEDULE_ID = b.SCHEDULE_ID





;











DELETE FROM public.OUTP_QCTAG_SHIFT_REC t





USING tmp.tmp_outp_qctag_shift_rec_99_final f





WHERE





    t.SCHEDULE_ID = f.SCHEDULE_ID





    AND t.SYS_SOID = f.SYS_SOID





    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID





;











INSERT INTO public.OUTP_QCTAG_SHIFT_REC





(





    SCHEDULE_ID, -- 排班ID





    SCHEDULE_DATE, -- 排班日期





    DEPT_ID, -- 科室ID





    DEPT_NO, -- 科室编号





    DEPT_NAME, -- 科室名称





    DOCTOR_ID, -- 医生ID





    DOCTOR_NO, -- 医生编号





    DOCTOR_NAME, -- 医生姓名





    VISIT_DATE, -- 出诊日期





    VISIT_PERIOD_CODE, -- 出诊时段代码





    VISIT_PERIOD_NO, -- 出诊时段编号





    VISIT_PERIOD_NAME, -- 出诊时段名称





    SCHEDULED_FLAG, -- 计划出诊标志，98175=是，98176=否





    APPT_OPEN_FLAG, -- 开放预约标志，98175=是，98176=否





    ACTUAL_VISIT_FLAG, -- 实际出诊标志，98175=是，98176=否





    ONTIME_FLAG, -- 准时出诊标志，98175=是，98176=否





    SUBSTITUTE_DOC_ID, -- 替诊医生ID





    SUBSTITUTE_DOC_NO, -- 替诊医生编号





    SUBSTITUTE_DOC_NAME, -- 替诊医生姓名





    STOP_FLAG, -- 停诊标志，98175=是，98176=否





    STOP_REASON_CODE, -- 停诊原因代码





    STOP_REASON_NAME, -- 停诊原因名称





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





    f.SCHEDULE_ID AS SCHEDULE_ID, -- 排班ID





    f.SCHEDULE_DATE AS SCHEDULE_DATE, -- 排班日期





    f.DEPT_ID AS DEPT_ID, -- 科室ID





    f.DEPT_NO AS DEPT_NO, -- 科室编号





    f.DEPT_NAME AS DEPT_NAME, -- 科室名称





    f.DOCTOR_ID AS DOCTOR_ID, -- 医生ID





    f.DOCTOR_NO AS DOCTOR_NO, -- 医生编号





    f.DOCTOR_NAME AS DOCTOR_NAME, -- 医生姓名





    f.VISIT_DATE AS VISIT_DATE, -- 出诊日期





    f.VISIT_PERIOD_CODE AS VISIT_PERIOD_CODE, -- 出诊时段代码





    f.VISIT_PERIOD_NO AS VISIT_PERIOD_NO, -- 出诊时段编号





    f.VISIT_PERIOD_NAME AS VISIT_PERIOD_NAME, -- 出诊时段名称





    f.SCHEDULED_FLAG AS SCHEDULED_FLAG, -- 计划出诊标志，98175=是，98176=否





    f.APPT_OPEN_FLAG AS APPT_OPEN_FLAG, -- 开放预约标志，98175=是，98176=否





    f.ACTUAL_VISIT_FLAG AS ACTUAL_VISIT_FLAG, -- 实际出诊标志，98175=是，98176=否





    f.ONTIME_FLAG AS ONTIME_FLAG, -- 准时出诊标志，98175=是，98176=否





    f.SUBSTITUTE_DOC_ID AS SUBSTITUTE_DOC_ID, -- 替诊医生ID





    f.SUBSTITUTE_DOC_NO AS SUBSTITUTE_DOC_NO, -- 替诊医生编号





    f.SUBSTITUTE_DOC_NAME AS SUBSTITUTE_DOC_NAME, -- 替诊医生姓名





    f.STOP_FLAG AS STOP_FLAG, -- 停诊标志，98175=是，98176=否





    f.STOP_REASON_CODE AS STOP_REASON_CODE, -- 停诊原因代码





    f.STOP_REASON_NAME AS STOP_REASON_NAME, -- 停诊原因名称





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





FROM tmp.tmp_outp_qctag_shift_rec_99_final f





;











DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_main;





DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_99_final;