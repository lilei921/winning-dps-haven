-- 眼科门诊就诊事实表 HDW ETL



-- 2026-08-11 修复：JOIN 两侧类型不一致(numeric=varchar)改为原生类型等值关联；



--   COALESCE 混用 varchar/numeric 增加显式转换；emr 文本关联改用现存列 es.emr_id=em.emr_id、



--   文本列改为 es.emr_section_plain_text；emr_set 无 emr_type 列，该过滤条件移除(知识库缺口)；



--   LATERAL 相关子查询改写为派生表 JOIN（Greenplum 不支持跨 motion 传参）



-- 目标表：public.ophth_outp_qctag_enc



-- 已验证来源：ods_win60.outpatient_encounter、outpatient_record、organization、employee_info、diagnosis_encounter、diagnosis_principal



-- OUTP_MED_FLAG=从诊断描述匹配药/处方关键词



-- AXIAL_LENGTH_EXAM_FLAG=从门诊病历文本匹配眼轴/生物测量关键词



-- PATHOGEN_EXAM_DONE_FLAG=从门诊病历文本匹配病原学检查关键词



-- LOW_ATROPINE_USE_FLAG=从门诊病历文本匹配低浓度阿托品关键词







BEGIN;







-- Step 1: 增量主键临时表



DROP TABLE IF EXISTS tmp.tmp_ophth_outp_qctag_enc_main;







CREATE TABLE tmp.tmp_ophth_outp_qctag_enc_main



(



    encounter_id    varchar(64),



    sys_soid        varchar(64),



    hosp_scope_soid varchar(64)



);







INSERT INTO tmp.tmp_ophth_outp_qctag_enc_main



(



    encounter_id,



    sys_soid,



    hosp_scope_soid



)



SELECT DISTINCT



    src.encounter_id::varchar(64) AS encounter_id,



    'WIN60'::varchar(64)          AS sys_soid,



    COALESCE(org.id::varchar(64), '1') AS hosp_scope_soid



FROM ods_win60.outpatient_encounter src
LEFT JOIN public.basedata_organization org
    ON CAST(src.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'



WHERE src.modified_at >= ${QCTAG_INCREMENT_TIME}



;







CREATE INDEX idx_tmp_ophth_outp_qctag_enc_main_key



ON tmp.tmp_ophth_outp_qctag_enc_main(encounter_id, sys_soid, hosp_scope_soid);







-- Step 2: 删旧



DELETE FROM public.ophth_outp_qctag_enc t



USING tmp.tmp_ophth_outp_qctag_enc_main m



WHERE t.encounter_id    = m.encounter_id



  AND t.sys_soid        = m.sys_soid



  AND t.hosp_scope_soid = m.hosp_scope_soid



;







-- Step 3: 插新



INSERT INTO public.ophth_outp_qctag_enc (



    encounter_id, encounter_type_code, encounter_type_no, encounter_type_name,



    person_id, full_name, birth_date, gender_code, gender_no, gender_name,



    record_at, visit_at, dept_id, dept_no, dept_name, doctor_id, doctor_no, doctor_name,



    emr_record_flag, std_dx_flag, primary_diag_no, primary_diag_name, outp_med_flag,



    child_adolescent_flag, oph_dept_flag, myopia_flag, refractive_error_flag, corneal_ulcer_flag,



    eye_malignant_tumor_flag, eye_tumor_tnm_done_flag, axial_length_exam_flag,



    pathogen_exam_done_flag, low_atropine_use_flag, current_status,



    hosp_scope_soid, hospital_soid, sys_soid, is_del, created_at, modified_at,



    sys_data_source, is_sync, local_created_at, local_modified_at,



    source_table_created_at, local_table_created_at



)



SELECT



    src.encounter_id::varchar(64),



    src.encounter_type_code::varchar(64),



    COALESCE(enc_type_vs.value_no, src.encounter_type_code::varchar)::varchar(64),



    COALESCE(enc_type_vs.value_desc, '门诊')::varchar(128),



    src.person_id::varchar(64), rec.full_name, rec.birth_date, rec.gender_code::varchar(64),



    COALESCE(gender_vs.value_no, rec.gender_code::varchar)::varchar(64),



    COALESCE(gender_vs.value_desc, rec.gender_code::varchar)::varchar(128),



    rec.created_at, src.visited_at, dept.org_id::varchar(64), dept.org_no, dept.org_name,



    doctor.employee_id::varchar(64), doctor.employee_no, doctor.employee_name,



    CASE WHEN rec.encounter_id IS NOT NULL THEN '98175' ELSE '98176' END::varchar(8),



    CASE WHEN diag.primary_diag_no IS NOT NULL THEN '98175' ELSE '98176' END::varchar(8),



    diag.primary_diag_no, diag.primary_diag_name,



    CASE WHEN diag.primary_diag_name ~ '药|处方|医嘱|口服|注射|外用'



         THEN '98175' ELSE '98176' END::varchar(8),



    CASE WHEN rec.birth_date IS NOT NULL



         AND (CURRENT_DATE - rec.birth_date::date) / 365.25 < 18



         THEN '98175' ELSE '98176' END::varchar(8),



    CASE WHEN dept.org_name ILIKE '%眼科%' THEN '98175' ELSE '98176' END,



    CASE WHEN diag.primary_diag_no LIKE 'H52.1%' THEN '98175' ELSE '98176' END::varchar(8),



    CASE WHEN diag.primary_diag_no ~ '^(H52\\.|H53)' THEN '98175' ELSE '98176' END::varchar(8),



    CASE WHEN diag.primary_diag_no LIKE 'H16.0%' THEN '98175' ELSE '98176' END::varchar(8),



    CASE WHEN diag.primary_diag_no LIKE 'C69%' THEN '98175' ELSE '98176' END::varchar(8),



    CASE WHEN emr_all.emr_text ~ '(TNM|T[0-4]N[0-3]M[01]|临床分期|病理分期|肿瘤分期|恶性|癌|肉瘤)'



         THEN '98175' ELSE '98176' END::varchar(8),



    -- AXIAL_LENGTH_EXAM_FLAG: 眼轴长度检查，源自门诊病历文本中生物测量关键词



    CASE WHEN COALESCE(emr_all.emr_text, '') ~ '(眼轴|AL[:\s]|IOL.?Master|Lenstar|光学生物测量|A超.*眼|生物测量|角膜曲率|前房深度|晶状体厚度|Pentacam|角膜地形图)'



         THEN '98175' ELSE '98176' END::varchar(8),



    -- PATHOGEN_EXAM_DONE_FLAG: 病原学检查完成，源自门诊病历文本中微生物检查关键词



    CASE WHEN COALESCE(emr_all.emr_text, '') ~ '(病原学|微生物培养|细菌培养|真菌培养|角膜刮片|涂片检查|药敏试验|分泌物培养|结膜囊培养|病原体|抗酸染色|PCR|革兰)'



         THEN '98175' ELSE '98176' END::varchar(8),



    -- LOW_ATROPINE_USE_FLAG: 低浓度阿托品使用，源自门诊病历文本中阿托品用药关键词



    CASE WHEN COALESCE(emr_all.emr_text, '') ~ '(低浓度阿托品|0\.01%.*阿托品|阿托品.*0\.01%|低阿|近视防控.*阿托品|阿托品.*滴眼|硫酸阿托品|Atropine.*low|阿托品.*近视)'



         THEN '98175' ELSE '98176' END::varchar(8),



    src.encounter_status::varchar(64),



    COALESCE(org.id::varchar(64), '1'), COALESCE(hos.id::varchar(64), org.id::varchar(64)), 'WIN60', src.is_del::smallint, src.created_at, src.modified_at,



    'WIN60', '0', clock_timestamp(), clock_timestamp(), src.created_at::varchar(64), clock_timestamp()::varchar(64)



FROM tmp.tmp_ophth_outp_qctag_enc_main m



INNER JOIN ods_win60.outpatient_encounter src



    ON src.encounter_id::varchar(64) = m.encounter_id
    LEFT JOIN public.basedata_organization hos
        ON CAST(src.hospital_area_id AS VARCHAR) = hos.code
        AND hos.is_del = '0'
    LEFT JOIN public.basedata_organization org
        ON CAST(src.hospital_soid AS VARCHAR) = org.code
        AND org.is_del = '0'



LEFT JOIN ods_win60.outpatient_record rec



    ON rec.encounter_id = src.encounter_id



   AND rec.hospital_soid = src.hospital_soid



   AND COALESCE(rec.is_del, 0) = 0



LEFT JOIN public.value_set enc_type_vs






    ON enc_type_vs.value_id = src.encounter_type_code::varchar(64)



LEFT JOIN public.value_set gender_vs






    ON gender_vs.value_id = rec.gender_code::varchar(64)



LEFT JOIN ods_win60.organization dept



    ON dept.org_id = src.visited_dept_id



   AND dept.hospital_soid = src.hospital_soid



   AND COALESCE(dept.is_del, 0) = 0



LEFT JOIN ods_win60.employee_info doctor



    ON doctor.employee_id = src.visited_doctor_id



   AND doctor.hospital_soid = src.hospital_soid



   AND COALESCE(doctor.is_del, 0) = 0



LEFT JOIN (



    SELECT DISTINCT ON (de.encounter_id, de.hospital_soid)



           de.encounter_id  AS diag_encounter_id,



           de.hospital_soid AS diag_hospital_soid,



           dp.diagnosis_no::varchar(64) AS primary_diag_no,



           dp.diagnosis_desc::varchar(128) AS primary_diag_name



    FROM ods_win60.diagnosis_encounter de



    JOIN ods_win60.diagnosis_principal dp



        ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id



       AND dp.hospital_soid = de.hospital_soid



       AND COALESCE(dp.is_del, 0) = 0



    WHERE COALESCE(de.is_del, 0) = 0



    ORDER BY de.encounter_id, de.hospital_soid, dp.seq_no NULLS LAST, dp.created_at



) diag ON diag.diag_encounter_id = src.encounter_id



      AND diag.diag_hospital_soid = src.hospital_soid



-- 门诊病历文本聚合子查询：汇总病历正文、专科检查等段落文本



LEFT JOIN (



    SELECT em.encounter_id  AS emr_encounter_id,



           em.hospital_soid AS emr_hospital_soid,



           string_agg(es.emr_section_plain_text, '') AS emr_text



    FROM ods_win60.emr_set em



    JOIN ods_win60.outp_emr_section es



        ON es.emr_id = em.emr_id



       AND es.hospital_soid = em.hospital_soid



       AND COALESCE(es.is_del, 0) = 0



    WHERE COALESCE(em.is_del, 0) = 0



      -- emr_set 无 emr_type 列，病历类型过滤条件移除（知识库缺口：待确认病历类型字段）



    GROUP BY em.encounter_id, em.hospital_soid



) emr_all ON emr_all.emr_encounter_id = src.encounter_id



         AND emr_all.emr_hospital_soid = src.hospital_soid



WHERE COALESCE(src.is_del, 0) = 0
  AND dept.org_name ILIKE '%眼科%'
;







-- Step 4: 清理



DROP TABLE IF EXISTS tmp.tmp_ophth_outp_qctag_enc_main;







COMMIT;



