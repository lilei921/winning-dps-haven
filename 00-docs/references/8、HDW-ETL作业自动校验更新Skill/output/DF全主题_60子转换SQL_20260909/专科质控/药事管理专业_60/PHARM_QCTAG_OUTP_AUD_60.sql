DROP TABLE 
  IF EXISTS TMP.TEMP_pharm_qctag_outp_aud_main; 

CREATE TABLE 
  TMP.TEMP_pharm_qctag_outp_aud_main AS 
SELECT 
  autoid, 
  presno, 
  admno, 
  admintype, 
  patid, 
  name, 
  birthdate, 
  gender, 
  submittime, 
  doctorcode, 
  doctorname, 
  deptcode, 
  deptname, 
  type, 
  pharcode, 
  pharname, 
  userid, 
  hospcode, 
  deleted 
FROM 
  ( 
    SELECT 
      ROW_NUMBER() OVER ( 
        PARTITION BY 
          hcpo.admno, 
          hcpo.presno 
        ORDER BY 
          hcao.autoid DESC 
      ) AS rowid, 
      hcpo.autoid, 
      hcpo.presno, 
      hcpo.admno, 
      hcao.admintype, 
      hcao.patid, 
      hcao.name, 
      hcao.birthdate, 
      hcao.gender, 
      hcao.submittime, 
      hcpo.doctorcode, 
      hcpo.doctorname, 
      hcpo.deptcode, 
      hcpo.deptname, 
      hcpo.type, 
      hcpo.pharcode, 
      hcpo.pharname, 
      hcpo.userid, 
      hcao.hospcode, 
      hcpo.deleted 
    FROM 
      ods_ys.hos_clientadmissionop hcao 
      INNER JOIN ods_ys.hos_clientprescriptionop hcpo ON hcao.id = hcpo.adminid 
      AND hcpo.isnew = 1 
  ) a 
WHERE 
  a.rowid = 1 
  AND (submittime:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}); 

UPDATE 
  public.pharm_qctag_outp_aud t 
SET 
  audit_by_no = COALESCE(b.username, ''), 
  audit_by_name = COALESCE(b.name, ''), 
  audit_at = CASE 
    WHEN c.auditdate > a.submittime THEN c.auditdate 
    ELSE a.submittime 
  END, 
  modified_at = NOW() 
FROM 
  TMP.TEMP_pharm_qctag_outp_aud_main a 
  LEFT JOIN ods_ys.sys_user b ON b.id = a.userid 
  LEFT JOIN ods_ys.cr_prescriptionstatusop c ON a.admno = c.admno 
  AND a.presno = c.presno 
WHERE 
  t.pharm_outp_aud_id = a.autoid:: TEXT 
  AND t.sys_soid = 'USS_SF1.0'; 

INSERT INTO 
  public.pharm_qctag_outp_aud ( 
    pharm_outp_aud_id, 
    recipe_no, 
    encounter_id, 
    encounter_type_code, 
    encounter_type_no, 
    encounter_type_name, 
    person_id, 
    full_name, 
    birth_date, 
    gender_code, 
    gender_no, 
    gender_name, 
    scheduled_at, 
    recipe_doc_by, 
    recipe_doc_by_no, 
    recipe_doc_by_name, 
    recipe_dept_id, 
    recipe_dept_no, 
    recipe_dept_name, 
    recipe_type_code, 
    recipe_type_no, 
    recipe_type_name, 
    med_type_code, 
    med_type_no, 
    med_type_name, 
    pharmacy_id, 
    pharmacy_no, 
    pharmacy_name, 
    audit_by, 
    audit_by_no, 
    audit_by_name, 
    audit_at, 
    stat_date, 
    op_rx_flag, 
    emg_rx_flag, 
    pre_charge_audit_flag, 
    current_status, 
    hospital_area_id, 
    hospital_area_no, 
    hosp_scope_soid, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at 
  ) 
SELECT 
  a.autoid:: TEXT AS pharm_outp_aud_id, 
  a.presno AS recipe_no, 
  a.admno AS encounter_id, 
  CASE 
    WHEN a.admintype = '200' THEN '138139' 
    ELSE '138138' 
  END AS encounter_type_code, 
  CASE 
    WHEN a.admintype = '200' THEN '2' 
    ELSE '1' 
  END AS encounter_type_no, 
  CASE 
    WHEN a.admintype = '200' THEN '急诊' 
    ELSE '门诊' 
  END AS encounter_type_name, 
  a.patid AS person_id, 
  a.name AS full_name, 
  CAST(a.birthdate AS DATE) AS birth_date, 
  CASE 
    a.gender 
    WHEN '男' THEN '50602' 
    WHEN '女' THEN '50603' 
    ELSE '50604' 
  END AS gender_code, 
  a.gender AS gender_no, 
  a.gender AS gender_name, 
  a.submittime AS scheduled_at, 
  '' AS recipe_doc_by, 
  -- NULL 改成 '' 
  a.doctorcode AS recipe_doc_by_no, 
  a.doctorname AS recipe_doc_by_name, 
  '' AS recipe_dept_id, 
  -- NULL 改成 '' 
  a.deptcode AS recipe_dept_no, 
  a.deptname AS recipe_dept_name, 
  '' AS recipe_type_code, 
  -- NULL 改成 '' 
  '' AS recipe_type_no, 
  -- NULL 改成 '' 
  CASE 
    a.type 
    WHEN 'H' THEN '草药处方' 
    ELSE '西药处方' 
  END AS recipe_type_name, 
  CASE 
    a.type 
    WHEN 'H' THEN '98365' 
    ELSE '98363' 
  END AS med_type_code, 
  '' AS med_type_no, 
  -- NULL 改成 '' 
  CASE 
    a.type 
    WHEN 'H' THEN '中草药' 
    ELSE '西药' 
  END AS med_type_name, 
  '' AS pharmacy_id, 
  -- NULL 改成 '' 
  a.pharcode AS pharmacy_no, 
  a.pharname AS pharmacy_name, 
  '' AS audit_by, 
  -- NULL 改成 '' 
  COALESCE(b.username, '') AS audit_by_no, 
  COALESCE(b.name, '') AS audit_by_name, 
  CASE 
    WHEN c.auditdate > a.submittime THEN c.auditdate 
    ELSE a.submittime 
  END AS audit_at, 
  a.submittime AS stat_date, 
  CASE 
    WHEN a.admintype = '200' THEN '98176' 
    ELSE '98175' 
  END AS op_rx_flag, 
  CASE 
    WHEN a.admintype = '200' THEN '98175' 
    ELSE '98176' 
  END AS emg_rx_flag, 
  '98175' AS pre_charge_audit_flag, 
  CASE 
    a.deleted 
    WHEN 1 THEN 0 
    ELSE 2 
  END AS current_status, 
  '' AS hospital_area_id, 
  -- NULL 改成 '' 
  a.hospcode AS hospital_area_no, 
  '' AS hosp_scope_soid, 
  -- 【关键修复】不允许NULL，给空字符串 
  '' AS hospital_soid, 
  -- NULL 改成 '' 
  'USS_SF1.0' AS sys_soid, 
  CASE 
    a.deleted 
    WHEN 1 THEN 1 
    ELSE 0 
  END AS is_del, 
  NOW() AS created_at, 
  NOW() AS modified_at 
FROM 
  TMP.TEMP_pharm_qctag_outp_aud_main a 
  LEFT JOIN ods_ys.sys_user b ON b.id = a.userid 
  LEFT JOIN ods_ys.cr_prescriptionstatusop c ON a.admno = c.admno 
  AND a.presno = c.presno 
WHERE 
  NOT EXISTS ( 
    SELECT 
      1 
    FROM 
      public.pharm_qctag_outp_aud t 
    WHERE 
      t.pharm_outp_aud_id = a.autoid:: TEXT 
      AND t.sys_soid = 'USS_SF1.0' 
  );

