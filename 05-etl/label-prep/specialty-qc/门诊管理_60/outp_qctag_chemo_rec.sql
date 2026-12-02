-- group: QC-门诊管理专业



-- job_id: 501350327724271619



-- job_name: OUTP_QCTAG_CHEMO_REC_60



-- job_update_time: 2026-07-03 14:16:18



-- exported_at: 2026-07-07T10:28:02







-- ============================================================







-- OUTP_QCTAG_CHEMO_REC 抽取脚本







-- 专业: 门诊管理专业







-- 数据源: HDW ods_win60.schema







-- 目标表: HDW public schema OUTP_QCTAG_CHEMO_REC







-- 规则: 通用ETL抽取模板规则，显式tmp建表，增量字段lake_modified_at，不使用病案源表







-- ============================================================















DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_main;







CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_main







(







    ENCOUNTER_ID varchar(64),







    HOSP_SCOPE_SOID varchar(64),







    SYS_SOID varchar(64)







);















INSERT INTO tmp.tmp_outp_qctag_chemo_rec_main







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







    CAST(item.encounter_id AS VARCHAR) AS ENCOUNTER_ID,







    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,







    'WIN60' AS SYS_SOID







FROM ods_win60.clinical_order_item item







INNER JOIN ods_win60.outpatient_encounter enc







    ON item.encounter_id = enc.encounter_id







LEFT JOIN public.basedata_organization org







    ON CAST(enc.hospital_soid AS VARCHAR) = org.code



    AND org.is_del='0'







WHERE







    item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}







UNION







SELECT DISTINCT







    CAST(ord.encounter_id AS VARCHAR) AS ENCOUNTER_ID,







    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,







    'WIN60' AS SYS_SOID







FROM ods_win60.clinical_order ord







INNER JOIN ods_win60.outpatient_encounter enc







    ON ord.encounter_id = enc.encounter_id







LEFT JOIN public.basedata_organization org







    ON CAST(enc.hospital_soid AS VARCHAR) = org.code



    AND org.is_del='0'







WHERE







    ord.lake_modified_at >= ${QCTAG_INCREMENT_TIME}







UNION







SELECT DISTINCT







    CAST(enc.encounter_id AS VARCHAR) AS ENCOUNTER_ID,







    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,







    'WIN60' AS SYS_SOID







FROM ods_win60.emr_set e







INNER JOIN ods_win60.outpatient_encounter enc







    ON e.encounter_id = enc.encounter_id







    AND e.hospital_soid = enc.hospital_soid







LEFT JOIN public.basedata_organization org







    ON CAST(enc.hospital_soid AS VARCHAR) = org.code



    AND org.is_del='0'







WHERE







    e.lake_modified_at >= ${QCTAG_INCREMENT_TIME}







;















CREATE INDEX idx_tmp_outp_qctag_chemo_rec_main_key







ON tmp.tmp_outp_qctag_chemo_rec_main







(







    ENCOUNTER_ID,







    HOSP_SCOPE_SOID,







    SYS_SOID







);















DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_99_final;







CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_99_final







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







    CHEMO_TNM_CODE varchar(64),







    CHEMO_TNM_NO varchar(64),







    CHEMO_REGIMEN varchar(1024),







    CHEMO_REACTION varchar(1024),







    CHEMO_LAB varchar(1024),







    CHEMO_FOLLOWUP varchar(1024),







    CHEMO_FLAG varchar(8),







    CHEMO_CONSENT_FLAG varchar(8),







    CHEMO_CMP_FLAG varchar(8),







    CHEMO_SAE_FLAG varchar(8),







    CHEMO_ADR_GRADE_NO varchar(64),







    ADR_TREAT_REL_FLAG varchar(8),







    IV_TREATMENT_FLAG varchar(8),







    IV_ADR_FLAG varchar(8),







    IV_ADR_TYPE_NAME varchar(64),







    PHLEBITIS_GRADE_NO varchar(64),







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















INSERT INTO tmp.tmp_outp_qctag_chemo_rec_99_final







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







    CHEMO_TNM_CODE,







    CHEMO_TNM_NO,







    CHEMO_REGIMEN,







    CHEMO_REACTION,







    CHEMO_LAB,







    CHEMO_FOLLOWUP,







    CHEMO_FLAG,







    CHEMO_CONSENT_FLAG,







    CHEMO_CMP_FLAG,







    CHEMO_SAE_FLAG,







    CHEMO_ADR_GRADE_NO,







    ADR_TREAT_REL_FLAG,







    IV_TREATMENT_FLAG,







    IV_ADR_FLAG,







    IV_ADR_TYPE_NAME,







    PHLEBITIS_GRADE_NO,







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







    COALESCE(b.visited_at, b.first_visited_at, b.scheduled_at, b.created_at, b.modified_at, clock_timestamp()) AS VISIT_AT, -- 就诊时间







    COALESCE(b.first_visited_dept_id_text, b.visited_dept_id_text, b.enc_dept_id_text, 'NA') AS DEPT_ID, -- 科室ID







    COALESCE(b.first_visited_dept_no, b.visited_dept_no, b.enc_dept_no, 'NA') AS DEPT_NO, -- 科室编号







    COALESCE(b.first_visited_dept_name, b.visited_dept_name, b.enc_dept_name, 'NA') AS DEPT_NAME, -- 科室名称







    COALESCE(b.first_visited_doctor_id_text, b.visited_doctor_id_text, b.scheduled_doctor_id_text, b.shift_doctor_id_text, 'NA') AS DOCTOR_ID, -- 医生ID







    COALESCE(b.first_visited_doctor_no, b.visited_doctor_no, b.scheduled_doctor_no, b.shift_doctor_no, 'NA') AS DOCTOR_NO, -- 医生编号







    COALESCE(b.first_visited_doctor_name, b.visited_doctor_name, b.scheduled_doctor_name, b.shift_doctor_name, 'NA') AS DOCTOR_NAME, -- 医生姓名







    CASE WHEN COALESCE(b.chemo_tnm_count, 0) > 0 THEN 'TNM' ELSE 'NA' END AS CHEMO_TNM_CODE, -- 化疗TNM分期代码







    CASE WHEN COALESCE(b.chemo_tnm_count, 0) > 0 THEN 'TNM' ELSE 'NA' END AS CHEMO_TNM_NO, -- 化疗TNM分期编号







    COALESCE(NULLIF(b.chemo_regimen_text, ''), '未见结构化化疗方案记录') AS CHEMO_REGIMEN, -- 化疗方案







    COALESCE(NULLIF(b.chemo_reaction_text, ''), '当前知识库未补充化疗反应结构化来源') AS CHEMO_REACTION, -- 化疗反应







    '当前知识库未补充化疗检验检查结构化来源' AS CHEMO_LAB, -- 化疗检验检查结果







    '当前知识库未补充化疗随访建议结构化来源' AS CHEMO_FOLLOWUP, -- 化疗随访建议







    CASE WHEN COALESCE(b.chemo_order_count, 0) > 0







        OR COALESCE(b.anti_tumor_config_order_count, 0) > 0 THEN '98175' ELSE '98176' END AS CHEMO_FLAG, -- 门诊化疗标志，98175=是，98176=否；补充抗肿瘤化学药物配置医嘱口径







    CASE WHEN COALESCE(b.chemo_consent_count, 0) > 0 THEN '98175' ELSE '98176' END AS CHEMO_CONSENT_FLAG, -- 化疗知情同意标志，98175=是，98176=否







    CASE WHEN COALESCE(b.anti_tumor_config_order_count, 0) > 0







        AND COALESCE(b.has_submitted_emr, 0) > 0 THEN '98175' ELSE '98176' END AS CHEMO_CMP_FLAG, -- 化疗病历完整标志，98175=是，98176=否；临时口径：有化疗相关病历记录（抗肿瘤化学药物配置医嘱+已提交门诊病历），非严格记录完整性







    CASE WHEN COALESCE(b.chemo_sae_count, 0) > 0 THEN '98175' ELSE '98176' END AS CHEMO_SAE_FLAG, -- 化疗严重不良反应标志，98175=是，98176=否







    COALESCE(b.chemo_adr_grade_no, '0') AS CHEMO_ADR_GRADE_NO, -- 化疗不良反应等级编号







    CASE WHEN COALESCE(b.adr_treat_rel_count, 0) > 0 THEN '98175' ELSE '98176' END AS ADR_TREAT_REL_FLAG, -- 治疗相关不良反应标志，98175=是，98176=否







    CASE WHEN COALESCE(b.iv_treatment_count, 0) > 0 THEN '98175' ELSE '98176' END AS IV_TREATMENT_FLAG, -- 静脉治疗标志，98175=是，98176=否







    CASE WHEN COALESCE(b.iv_adr_count, 0) > 0 THEN '98175' ELSE '98176' END AS IV_ADR_FLAG, -- 静脉治疗相关不良事件标志，98175=是，98176=否







    COALESCE(b.iv_adr_type_name, '当前知识库未补充静脉治疗不良事件来源') AS IV_ADR_TYPE_NAME, -- 静脉不良事件类型名称







    COALESCE(b.phlebitis_grade_no, '0') AS PHLEBITIS_GRADE_NO, -- 静脉炎等级编号







    COALESCE(b.current_status_text, 'NA') AS CURRENT_STATUS, -- 当前状态







    COALESCE(b.hosp_scope_soid, '1') AS HOSP_SCOPE_SOID, -- 医疗机构SOID







    b.hospital_soid AS HOSPITAL_SOID, -- 院区SOID







    'WIN60' AS SYS_SOID, -- 系统SOID







    COALESCE(b.is_del, 0)::SMALLINT AS IS_DEL, -- 删除标志







    COALESCE(b.created_at, b.modified_at, clock_timestamp()) AS CREATED_AT, -- 创建时间







    COALESCE(b.modified_at, b.created_at, clock_timestamp()) AS MODIFIED_AT, -- 修改时间







    'CLINICAL_ORDER_ITEM' AS SYS_DATA_SOURCE, -- 系统数据来源







    '0' AS IS_SYNC, -- 同步标志







    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间







    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间







   -- TO_CHAR(COALESCE(b.created_at, b.modified_at, clock_timestamp()), 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间







    TO_CHAR(b.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间







    TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间







FROM tmp.tmp_outp_qctag_chemo_rec_main m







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







        GREATEST(







            enc.lake_modified_at,







            COALESCE(order_agg.last_order_modified_at, enc.lake_modified_at),







            COALESCE(emr.last_emr_modified_at, enc.lake_modified_at)







        ) AS lake_modified_at,







        CAST(enc.first_visited_dept_id AS VARCHAR) AS first_visited_dept_id_text,







        CAST(enc.visited_dept_id AS VARCHAR) AS visited_dept_id_text,







        CAST(enc.enc_dept_id AS VARCHAR) AS enc_dept_id_text,







        enc.first_visited_dept_no,







        enc.visited_dept_no,







        enc.enc_dept_no,







        enc.first_visited_dept_name,







        enc.visited_dept_name,







        enc.enc_dept_name,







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







        enc.sign_flag,







        enc.encounter_status_des AS current_status_text,







        COALESCE(CAST(hos.id AS VARCHAR), CAST(org.id AS VARCHAR), '1') AS hospital_soid,







        COALESCE(CAST(org.id AS VARCHAR), '1') AS hosp_scope_soid,







        COALESCE(enc.is_del, enc.lake_del_flag, 0) AS is_del,







        CAST(rec.gender_code AS VARCHAR) AS gender_code_text,







        rec.gender_des,







        rec.full_name AS rec_full_name,







        rec.birth_date AS rec_birth_date,







        COALESCE(order_agg.chemo_order_count, 0) AS chemo_order_count,







        COALESCE(order_agg.iv_treatment_count, 0) AS iv_treatment_count,







        COALESCE(order_agg.anti_tumor_config_order_count, 0) AS anti_tumor_config_order_count,







        COALESCE(order_agg.chemo_tnm_count, 0) AS chemo_tnm_count,







        order_agg.chemo_regimen_text,







        order_agg.chemo_reaction_text,







        0 AS chemo_consent_count,







        COALESCE(emr.has_submitted_emr, 0) AS has_submitted_emr,







        0 AS chemo_sae_count,







        '0' AS chemo_adr_grade_no,







        0 AS adr_treat_rel_count,







        0 AS iv_adr_count,







        NULL::varchar AS iv_adr_type_name,







        '0' AS phlebitis_grade_no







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







    LEFT JOIN (







        SELECT







            CAST(x.encounter_id AS VARCHAR) AS encounter_id,







            COUNT(*) FILTER (WHERE COALESCE(x.chemotherapy_drug_flag, 0) <> 0) AS chemo_order_count,







            COUNT(*) FILTER (







                WHERE COALESCE(x.chemotherapy_drug_flag, 0) <> 0







                    AND x.order_text ~* '(静脉|输液|输注|注射|静滴)'







            ) AS iv_treatment_count,







            COUNT(*) FILTER (







                WHERE x.order_text ~* '(抗肿瘤化学药物配置)'







            ) AS anti_tumor_config_order_count,







            COUNT(*) FILTER (







                WHERE COALESCE(x.chemotherapy_drug_flag, 0) <> 0







                    AND x.order_text ~* '(TNM|分期)'







            ) AS chemo_tnm_count,







            MAX(LEFT(x.order_text, 1024)) FILTER (







                WHERE COALESCE(x.chemotherapy_drug_flag, 0) <> 0







                    OR x.order_text ~* '(抗肿瘤化学药物配置)'







            ) AS chemo_regimen_text,







            MAX(LEFT(x.order_text, 1024)) FILTER (







                WHERE COALESCE(x.chemotherapy_drug_flag, 0) <> 0







                    AND x.order_text ~* '(反应|不良|毒性)'







            ) AS chemo_reaction_text,







            MAX(x.order_lake_modified_at) AS last_order_modified_at







        FROM (







            SELECT







                item.encounter_id,







                item.chemotherapy_drug_flag,







                GREATEST(item.lake_modified_at, ord.lake_modified_at) AS order_lake_modified_at,







                concat_ws(' ',







                    item.cs_name,







                    item.cli_order_item_content,







                    item.cs_set_name,







                    item.advice,







                    ord.clinical_notes,







                    ord.dosage_route_code::varchar







                ) AS order_text







            FROM ods_win60.clinical_order_item item







            LEFT JOIN ods_win60.clinical_order ord







                ON item.cli_order_id = ord.cli_order_id







            WHERE







                COALESCE(item.is_del, 0) = 0







                AND COALESCE(item.lake_del_flag, 0) = 0







                AND COALESCE(ord.is_del, 0) = 0







                AND COALESCE(ord.lake_del_flag, 0) = 0







        ) x







        GROUP BY CAST(x.encounter_id AS VARCHAR)







    ) order_agg







        ON CAST(enc.encounter_id AS VARCHAR) = order_agg.encounter_id







    LEFT JOIN (







        SELECT







            CAST(e.encounter_id AS VARCHAR) AS encounter_id,







            COUNT(*) FILTER (







                WHERE e.submitted_at IS NOT NULL







                    OR e.submitted_by IS NOT NULL







            ) AS has_submitted_emr,







            MAX(e.lake_modified_at) AS last_emr_modified_at







        FROM ods_win60.emr_set e







        WHERE







            COALESCE(e.is_del, 0) = 0







            AND COALESCE(e.lake_del_flag, 0) = 0







        GROUP BY CAST(e.encounter_id AS VARCHAR)







    ) emr







        ON CAST(enc.encounter_id AS VARCHAR) = emr.encounter_id







    LEFT JOIN public.basedata_organization hos







        ON CAST(enc.hospital_area_id AS VARCHAR) = hos.code



    AND hos.is_del='0'







    LEFT JOIN public.basedata_organization org







        ON CAST(enc.hospital_soid AS VARCHAR) = org.code



    AND org.is_del='0'







    WHERE







        COALESCE(enc.lake_del_flag, 0) = 0







) b







    ON m.ENCOUNTER_ID = b.ENCOUNTER_ID







LEFT JOIN public.value_set et







    ON b.encounter_type_code_text = et.value_id







LEFT JOIN public.value_set g







    ON b.gender_code_text = g.value_id







WHERE







    COALESCE(b.chemo_order_count, 0) > 0







    OR COALESCE(b.anti_tumor_config_order_count, 0) > 0







;















DELETE FROM public.OUTP_QCTAG_CHEMO_REC t







USING tmp.tmp_outp_qctag_chemo_rec_99_final f







WHERE







    t.ENCOUNTER_ID = f.ENCOUNTER_ID







    AND t.SYS_SOID = f.SYS_SOID







    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID







;















INSERT INTO public.OUTP_QCTAG_CHEMO_REC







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







    CHEMO_TNM_CODE, -- 化疗TNM分期代码







    CHEMO_TNM_NO, -- 化疗TNM分期编号







    CHEMO_REGIMEN, -- 化疗方案







    CHEMO_REACTION, -- 化疗反应







    CHEMO_LAB, -- 化疗检验检查结果







    CHEMO_FOLLOWUP, -- 化疗随访建议







    CHEMO_FLAG, -- 门诊化疗标志，98175=是，98176=否







    CHEMO_CONSENT_FLAG, -- 化疗知情同意标志，98175=是，98176=否







    CHEMO_CMP_FLAG, -- 化疗病历完整标志，98175=是，98176=否







    CHEMO_SAE_FLAG, -- 化疗严重不良反应标志，98175=是，98176=否







    CHEMO_ADR_GRADE_NO, -- 化疗不良反应等级编号







    ADR_TREAT_REL_FLAG, -- 治疗相关不良反应标志，98175=是，98176=否







    IV_TREATMENT_FLAG, -- 静脉治疗标志，98175=是，98176=否







    IV_ADR_FLAG, -- 静脉治疗相关不良事件标志，98175=是，98176=否







    IV_ADR_TYPE_NAME, -- 静脉不良事件类型名称







    PHLEBITIS_GRADE_NO, -- 静脉炎等级编号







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







    f.CHEMO_TNM_CODE AS CHEMO_TNM_CODE, -- 化疗TNM分期代码







    f.CHEMO_TNM_NO AS CHEMO_TNM_NO, -- 化疗TNM分期编号







    f.CHEMO_REGIMEN AS CHEMO_REGIMEN, -- 化疗方案







    f.CHEMO_REACTION AS CHEMO_REACTION, -- 化疗反应







    f.CHEMO_LAB AS CHEMO_LAB, -- 化疗检验检查结果







    f.CHEMO_FOLLOWUP AS CHEMO_FOLLOWUP, -- 化疗随访建议







    f.CHEMO_FLAG AS CHEMO_FLAG, -- 门诊化疗标志，98175=是，98176=否







    f.CHEMO_CONSENT_FLAG AS CHEMO_CONSENT_FLAG, -- 化疗知情同意标志，98175=是，98176=否







    f.CHEMO_CMP_FLAG AS CHEMO_CMP_FLAG, -- 化疗病历完整标志，98175=是，98176=否







    f.CHEMO_SAE_FLAG AS CHEMO_SAE_FLAG, -- 化疗严重不良反应标志，98175=是，98176=否







    f.CHEMO_ADR_GRADE_NO AS CHEMO_ADR_GRADE_NO, -- 化疗不良反应等级编号







    f.ADR_TREAT_REL_FLAG AS ADR_TREAT_REL_FLAG, -- 治疗相关不良反应标志，98175=是，98176=否







    f.IV_TREATMENT_FLAG AS IV_TREATMENT_FLAG, -- 静脉治疗标志，98175=是，98176=否







    f.IV_ADR_FLAG AS IV_ADR_FLAG, -- 静脉治疗相关不良事件标志，98175=是，98176=否







    f.IV_ADR_TYPE_NAME AS IV_ADR_TYPE_NAME, -- 静脉不良事件类型名称







    f.PHLEBITIS_GRADE_NO AS PHLEBITIS_GRADE_NO, -- 静脉炎等级编号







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







FROM tmp.tmp_outp_qctag_chemo_rec_99_final f







;















DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_main;







DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_99_final;