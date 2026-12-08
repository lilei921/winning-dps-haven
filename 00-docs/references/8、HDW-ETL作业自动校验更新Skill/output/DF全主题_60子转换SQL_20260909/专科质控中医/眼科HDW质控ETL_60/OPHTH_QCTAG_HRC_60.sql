-- 眼科人力统计表 HDW ETL



-- 2026-08-11 修复：dept 关联两侧类型不一致(numeric=varchar)改为原生类型等值关联；



--   employee_info 无 hospital_area_id 列，院区字段保持NULL（与儿科人力类脚本口径一致）



-- 目标表：public.ophth_qctag_hrc



-- 已验证来源：ods_win60.employee_info、organization



-- OPH_DOCTOR/NURSE/OPTOMETRIST=从position_code推导, CERT_VALID=从cert_expire_at推导



-- OPH_ORBIT_SPEC=从科室名称推导, FIXED_DUTY=从employment_type_code推导



-- STAT_TYPE/STAT_SOURCE：无对应ODS字段，保持NULL







BEGIN;







-- Step 1: 增量主键临时表



DROP TABLE IF EXISTS tmp.tmp_ophth_qctag_hrc_main;







CREATE TABLE tmp.tmp_ophth_qctag_hrc_main



(



    report_detail_id varchar(64),



    stat_date_at     varchar(64),



    sys_soid         varchar(64),



    hosp_scope_soid  varchar(64)



);







INSERT INTO tmp.tmp_ophth_qctag_hrc_main



(



    report_detail_id,



    stat_date_at,



    sys_soid,



    hosp_scope_soid



)



SELECT DISTINCT



    emp.employee_id::varchar(64)                 AS report_detail_id,



    TO_CHAR(CURRENT_DATE, 'YYYYMMDD')            AS stat_date_at,



    'WIN60'::varchar(64)                         AS sys_soid,



    COALESCE(org.id::varchar(64), '1') AS hosp_scope_soid



FROM ods_win60.employee_info emp
LEFT JOIN public.basedata_organization org
    ON CAST(emp.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'



WHERE emp.modified_at >= ${QCTAG_INCREMENT_TIME}



;







CREATE INDEX idx_tmp_ophth_qctag_hrc_main_key



ON tmp.tmp_ophth_qctag_hrc_main(report_detail_id, stat_date_at, sys_soid, hosp_scope_soid);







-- Step 2: 删旧



DELETE FROM public.ophth_qctag_hrc t



USING tmp.tmp_ophth_qctag_hrc_main m



WHERE t.report_detail_id = m.report_detail_id



  AND t.stat_date_at     = m.stat_date_at



  AND t.sys_soid         = m.sys_soid



  AND t.hosp_scope_soid  = m.hosp_scope_soid



;







-- Step 3: 插新



INSERT INTO public.ophth_qctag_hrc (



    report_detail_id, stat_date_at, stat_type_no, stat_type_name,



    stat_source_no, stat_source_name, stat_dat_ver,



    dept_id, dept_no, dept_name,



    oph_dept_flag, oph_doctor_flag, oph_nurse_flag, oph_optometrist_flag,



    cert_valid_flag, oph_orbit_spec_flag, on_duty_flag, fixed_duty_flag,



    current_status,



    hospital_area_id, hospital_area_no,



    hosp_scope_soid, hospital_soid, sys_soid,



    is_del, created_at, modified_at, sys_data_source, is_sync,



    local_created_at, local_modified_at,



    source_table_created_at, local_table_created_at



)



SELECT



    emp.employee_id::varchar(64),



    TO_CHAR(CURRENT_DATE, 'YYYYMMDD'),



    NULL::varchar(64), NULL::varchar(64),



    NULL::varchar(64), NULL::varchar(64),



    emp.modified_at,



    dept.org_id::varchar(64), dept.org_no, dept.org_name,



    CASE WHEN dept.org_name ILIKE '%眼科%' THEN '98175' ELSE '98176' END,
CASE WHEN COALESCE(et_vs.value_desc, '') ~ '(医生|医师)'
         AND EXISTS (
        SELECT 1
        FROM ods_win60.organization_x_employee role_oxe
        INNER JOIN ods_win60.organization role_dept
            ON role_dept.org_id = role_oxe.org_id
           AND role_dept.hospital_soid = role_oxe.hospital_soid
           AND COALESCE(role_dept.is_del, 0) = 0
        WHERE role_oxe.employee_id = emp.employee_id
          AND role_oxe.hospital_soid = emp.hospital_soid
          AND COALESCE(role_oxe.is_del, 0) = 0
          AND role_dept.org_name ILIKE '%眼科%'
    )
    THEN '98175' ELSE '98176' END::varchar(8),  -- OPH_DOCTOR_FLAG
CASE WHEN COALESCE(et_vs.value_desc, '') LIKE '%护士%'
         AND EXISTS (
        SELECT 1
        FROM ods_win60.organization_x_employee role_oxe
        INNER JOIN ods_win60.organization role_dept
            ON role_dept.org_id = role_oxe.org_id
           AND role_dept.hospital_soid = role_oxe.hospital_soid
           AND COALESCE(role_dept.is_del, 0) = 0
        WHERE role_oxe.employee_id = emp.employee_id
          AND role_oxe.hospital_soid = emp.hospital_soid
          AND COALESCE(role_oxe.is_del, 0) = 0
          AND role_dept.org_name ILIKE '%眼科%'
    )
    THEN '98175' ELSE '98176' END::varchar(8),  -- OPH_NURSE_FLAG
CASE WHEN (COALESCE(et_vs.value_desc, '') ILIKE '%视光%'
                    OR COALESCE(emp.employee_specialty, '') ILIKE '%视光%')
         AND EXISTS (
        SELECT 1
        FROM ods_win60.organization_x_employee role_oxe
        INNER JOIN ods_win60.organization role_dept
            ON role_dept.org_id = role_oxe.org_id
           AND role_dept.hospital_soid = role_oxe.hospital_soid
           AND COALESCE(role_dept.is_del, 0) = 0
        WHERE role_oxe.employee_id = emp.employee_id
          AND role_oxe.hospital_soid = emp.hospital_soid
          AND COALESCE(role_oxe.is_del, 0) = 0
          AND role_dept.org_name ILIKE '%眼科%'
    )
    THEN '98175' ELSE '98176' END::varchar(8),  -- OPH_OPTOMETRIST_FLAG
CASE WHEN COALESCE(emp.activated_at, CURRENT_DATE) <= CURRENT_DATE
              AND COALESCE(emp.deactivated_at, CURRENT_DATE + INTERVAL '1 day') > CURRENT_DATE
              AND COALESCE(emp.employee_status, 0) <> 0
         THEN '98175' ELSE '98176' END::varchar(8),  -- CERT_VALID_FLAG



    CASE WHEN dept.org_name ILIKE '%眼眶病%' OR dept.org_name ILIKE '%眼整形%' THEN '98175' ELSE '98176' END::varchar(8),



    CASE WHEN emp.deactivated_at IS NULL OR emp.deactivated_at > CURRENT_TIMESTAMP THEN '98175' ELSE '98176' END,



    CASE WHEN emp.employment_type_code = '1' THEN '98175' ELSE '98176' END::varchar(8),



    emp.employment_status::varchar(64),



    CAST(emp.hospital_soid AS VARCHAR),  -- HOSPITAL_AREA_ID



    CAST(emp.hospital_soid AS VARCHAR),  -- HOSPITAL_AREA_NO



    COALESCE(org.id::varchar(64), '1'), org.id::varchar(64), 'WIN60',



    emp.is_del::smallint, emp.created_at, emp.modified_at,



    'WIN60', '0',



    clock_timestamp(), clock_timestamp(),



    emp.created_at::varchar(64), clock_timestamp()::varchar(64)



FROM tmp.tmp_ophth_qctag_hrc_main m



INNER JOIN ods_win60.employee_info emp



    ON emp.employee_id::varchar(64) = m.report_detail_id
    LEFT JOIN public.basedata_organization org
        ON CAST(emp.hospital_soid AS VARCHAR) = org.code
        AND org.is_del = '0'



LEFT JOIN ods_win60.organization_x_employee oxe

    ON oxe.employee_id = emp.employee_id

    AND oxe.is_del = 0

    AND oxe.organization_x_employee_type = 399566319

LEFT JOIN ods_win60.organization dept



    ON dept.org_id = oxe.org_id



   AND dept.hospital_soid = emp.hospital_soid
   AND COALESCE(dept.is_del, 0) = 0
LEFT JOIN public.value_set et_vs
    ON CAST(emp.employment_type_code AS VARCHAR) = et_vs.value_id
WHERE COALESCE(emp.is_del, 0) = 0



;







-- Step 4: 清理



DROP TABLE IF EXISTS tmp.tmp_ophth_qctag_hrc_main;







COMMIT;



