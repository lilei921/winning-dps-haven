# 作业: 放射影像_60_公版 - SQL脚本

共 1 个子作业

## 子作业 1 (job515822372499482626 - MEDTECH_RIS_QCTAG_RPT_RI_60_公版)

目标表：PUBLIC.MEDTECH_RIS_QCTAG_RPT_RI


```sql
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_00_task_keys;  CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_ri_00_task_keys (     exam_task_id numeric(19,
    0) ) DISTRIBUTED
BY
(exam_task_id);  INSERT
INTO
tmp.tmp_medtech_ris_qctag_rpt_ri_00_task_keys
(     exam_task_id ) 
SELECT
t.exam_task_id
FROM
ods_wn_ris.exam_task t
WHERE
t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
r.exam_task_id
FROM
ods_wn_ris.exam_report r
WHERE
r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND r.exam_task_id IS NOT NULL
UNION
SELECT
t.exam_task_id
FROM
ods_wn_ris.exam_task t
JOIN
ods_wn_ris.exam_encounter e
ON e.exam_encounter_id = t.exam_encounter_id
WHERE
e.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
t.exam_task_id
FROM
ods_wn_ris.exam_task t
JOIN
ods_wn_ris.exam_category c
ON c.exam_category_id = t.exam_category_id
WHERE
c.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
dt.exam_task_id
FROM
ods_wn_ris.exam_diag_treat dt
WHERE
dt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dt.exam_task_id IS NOT NULL
UNION
SELECT
dt.exam_task_id
FROM
ods_wn_ris.exam_diag_treat_result v
JOIN
ods_wn_ris.exam_diag_treat dt
ON dt.exam_diag_treat_id = v.exam_diag_treat_id
WHERE
v.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dt.exam_task_id IS NOT NULL
UNION
SELECT
i.exam_task_id
FROM
ods_wn_ris.exam_register_item i
WHERE
i.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND i.exam_task_id IS NOT NULL
UNION
SELECT
cv.exam_task_id
FROM
ods_wn_ris.exam_critical_values cv
WHERE
cv.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND cv.exam_task_id IS NOT NULL;  CREATE INDEX idx_ri_00_task_keys
ON tmp.tmp_medtech_ris_qctag_rpt_ri_00_task_keys (exam_task_id);  DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_00_report_ids;  CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_ri_00_report_ids (     exam_report_id numeric(19,
0) ) DISTRIBUTED
BY
(exam_report_id);  INSERT
INTO
tmp.tmp_medtech_ris_qctag_rpt_ri_00_report_ids
(     exam_report_id ) 
SELECT
r.exam_report_id
FROM
ods_wn_ris.exam_report r
JOIN
tmp.tmp_medtech_ris_qctag_rpt_ri_00_task_keys a
ON a.exam_task_id = r.exam_task_id
UNION
SELECT
r.exam_report_id
FROM
ods_wn_ris.exam_report r
WHERE
r.lake_modified_at >= ${QCTAG_INCREMENT_TIME};  CREATE INDEX idx_ri_report_ids
ON tmp.tmp_medtech_ris_qctag_rpt_ri_00_report_ids (exam_report_id);  DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_main;  CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_ri_main (     exam_report_id numeric(19,
0),
exam_task_id numeric(19,
0),
task_key_rank bigint ) DISTRIBUTED
BY
(exam_report_id);  INSERT
INTO
tmp.tmp_medtech_ris_qctag_rpt_ri_main
(     exam_report_id,
         exam_task_id,
         task_key_rank ) 
SELECT
r.exam_report_id,
r.exam_task_id,
ROW_NUMBER() OVER (PARTITION
BY
r.exam_task_id
ORDER BY
r.exam_report_id) AS task_key_rank
FROM
tmp.tmp_medtech_ris_qctag_rpt_ri_00_report_ids k
JOIN
ods_wn_ris.exam_report r
ON r.exam_report_id = k.exam_report_id;  CREATE INDEX idx_ri_main
ON tmp.tmp_medtech_ris_qctag_rpt_ri_main (exam_report_id);  ANALYZE tmp.tmp_medtech_ris_qctag_rpt_ri_main;  DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_02_qc_item;  CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_ri_02_qc_item (     exam_task_id numeric(19,
0),
has_artifact_result boolean,
has_artifact boolean,
has_writing_result boolean,
standard_writing boolean,
has_infusion_result boolean,
extravasation boolean ) DISTRIBUTED
BY
(exam_task_id);  INSERT
INTO
tmp.tmp_medtech_ris_qctag_rpt_ri_02_qc_item
(     exam_task_id,
         has_artifact_result,
         has_artifact,
         has_writing_result,
         standard_writing,
         has_infusion_result,
         extravasation ) 
SELECT
dt.exam_task_id,
BOOL_OR(v.diag_treat_item_no = 'SFWY') AS has_artifact_result,
BOOL_OR(v.diag_treat_item_no = 'SFWY'
AND REPLACE(v.diag_treat_item_result,
'"',
'') = '是') AS has_artifact,
BOOL_OR(v.diag_treat_item_no = 'BGJC') AS has_writing_result,
BOOL_OR(v.diag_treat_item_no = 'BGJC'
AND REPLACE(v.diag_treat_item_result,
'"',
'') = '无') AS standard_writing,
BOOL_OR(v.diag_treat_item_no = 'SLQK') AS has_infusion_result,
BOOL_OR(v.diag_treat_item_no = 'SLQK'
AND REPLACE(v.diag_treat_item_result,
'"',
'') IN ('外渗',
'外漏')) AS extravasation
FROM
tmp.tmp_medtech_ris_qctag_rpt_ri_main a
JOIN
ods_wn_ris.exam_diag_treat dt
ON dt.exam_task_id = a.exam_task_id
AND dt.is_del = 0
JOIN
ods_wn_ris.exam_diag_treat_result v
ON v.exam_diag_treat_id = dt.exam_diag_treat_id
WHERE
a.task_key_rank = 1
AND v.is_del = 0
AND v.system_source_no = 'RIS'
AND v.diag_treat_item_no IN (
'SFWY',
     'BGJC',
     'SLQK'
)
AND v.diag_treat_item_result IS NOT NULL
GROUP BY
dt.exam_task_id;  CREATE INDEX idx_ri_02_qc_item
ON tmp.tmp_medtech_ris_qctag_rpt_ri_02_qc_item (exam_task_id);  DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_03_registered_item;  CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_ri_03_registered_item (     exam_task_id numeric(19,
0),
prostate boolean,
breast boolean ) DISTRIBUTED
BY
(exam_task_id);  INSERT
INTO
tmp.tmp_medtech_ris_qctag_rpt_ri_03_registered_item
(     exam_task_id,
         prostate,
         breast ) 
SELECT
i.exam_task_id,
BOOL_OR(i.exam_item_name LIKE '%前列腺%') AS prostate,
BOOL_OR(i.exam_item_name LIKE '%乳腺%'
OR i.exam_item_name LIKE '%钼靶%') AS breast
FROM
tmp.tmp_medtech_ris_qctag_rpt_ri_main a
JOIN
ods_wn_ris.exam_register_item i
ON i.exam_task_id = a.exam_task_id
WHERE
a.task_key_rank = 1
AND i.is_del = 0
GROUP BY
i.exam_task_id;  CREATE INDEX idx_ri_03_registered_item
ON tmp.tmp_medtech_ris_qctag_rpt_ri_03_registered_item (exam_task_id);  DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_04_critical;  CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_ri_04_critical (     exam_task_id numeric(19,
0),
hospital_soid numeric(19,
0),
publish_at timestamp without time zone,
dept_confirm_at timestamp without time zone ) DISTRIBUTED
BY
(exam_task_id);  INSERT
INTO
tmp.tmp_medtech_ris_qctag_rpt_ri_04_critical
(     exam_task_id,
         hospital_soid,
         publish_at,
         dept_confirm_at ) 
SELECT
cv.exam_task_id,
cv.hospital_soid,
MAX(cv.publish_at) AS publish_at,
MAX(cv.dept_confirm_at) AS dept_confirm_at
FROM
tmp.tmp_medtech_ris_qctag_rpt_ri_main a
JOIN
ods_wn_ris.exam_critical_values cv
ON cv.exam_task_id = a.exam_task_id
WHERE
a.task_key_rank = 1
AND cv.is_del = 0
AND cv.system_source_no = 'RIS'
AND cv.critical_values_status >= 399282034
AND cv.publish_at IS NOT NULL
GROUP BY
cv.exam_task_id,
cv.hospital_soid;  CREATE INDEX idx_ri_04_critical
ON tmp.tmp_medtech_ris_qctag_rpt_ri_04_critical (exam_task_id);  DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_05_org;  CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_ri_05_org (     code character varying(255),
hospital_soid_key numeric,
id text ) DISTRIBUTED
BY
(code);  INSERT
INTO
tmp.tmp_medtech_ris_qctag_rpt_ri_05_org
(     code,
         hospital_soid_key,
         id ) 
SELECT
code,
CASE
WHEN code ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN code::numeric(19,
0)
END AS hospital_soid_key,
MIN(id) AS id
FROM
public.basedata_organization
WHERE
is_del = '0'
AND code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
GROUP BY
code;  CREATE INDEX idx_ri_05_org
ON tmp.tmp_medtech_ris_qctag_rpt_ri_05_org (hospital_soid_key);  DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_05_report_org_keys;  CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_ri_05_report_org_keys (     exam_report_id numeric(19,
0),
scope_key numeric(19,
0),
area_key numeric(19,
0) ) DISTRIBUTED
BY
(exam_report_id);  INSERT
INTO
tmp.tmp_medtech_ris_qctag_rpt_ri_05_report_org_keys
(     exam_report_id,
         scope_key,
         area_key ) 
SELECT
r.exam_report_id,
COALESCE(r.hospital_soid,
t.hospital_soid) AS scope_key,
COALESCE(t.source_hospital_soid,
r.hospital_soid,
t.hospital_soid) AS area_key
FROM
tmp.tmp_medtech_ris_qctag_rpt_ri_main k
JOIN
ods_wn_ris.exam_report r
ON r.exam_report_id = k.exam_report_id
JOIN
ods_wn_ris.exam_task t
ON t.exam_task_id = r.exam_task_id;  CREATE INDEX idx_ri_report_org_keys
ON tmp.tmp_medtech_ris_qctag_rpt_ri_05_report_org_keys (exam_report_id);  DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_06_base;  CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_ri_06_base (     exam_report_id numeric(19,
0),
exam_task_id numeric(19,
0),
enc_reg_seq_no character varying(64),
admission_number character varying(256),
register_at timestamp without time zone,
exam_completion_at timestamp without time zone,
encounter_type_no character varying(32),
exam_main_category_no character varying(50),
ri_type_no text,
public_at timestamp without time zone,
review_at timestamp without time zone,
neg_pos_code character varying(10),
task_hospital_soid numeric(19,
0),
exam_conclusion_plain_text text,
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone,
hosp_scope_soid text,
hospital_soid text,
hospital_area_no character varying(255) ) DISTRIBUTED
BY
(exam_task_id);  INSERT
INTO
tmp.tmp_medtech_ris_qctag_rpt_ri_06_base
(     exam_report_id,
         exam_task_id,
         enc_reg_seq_no,
         admission_number,
         register_at,
         exam_completion_at,
         encounter_type_no,
         exam_main_category_no,
         ri_type_no,
         public_at,
         review_at,
         neg_pos_code,
         task_hospital_soid,
         exam_conclusion_plain_text,
         created_at,
         modified_at,
         lake_modified_at,
         hosp_scope_soid,
         hospital_soid,
         hospital_area_no ) 
SELECT
r.exam_report_id,
t.exam_task_id,
e.enc_reg_seq_no,
t.admission_number,
t.register_at,
t.exam_completion_at,
t.encounter_type_no,
t.exam_main_category_no,
CASE
WHEN COALESCE(NULLIF(c.exam_category_no,
''),
NULLIF(t.exam_category_no,
''),
t.exam_main_category_no) LIKE '%CT%' 
THEN '02'
WHEN COALESCE(NULLIF(c.exam_category_no,
''),
NULLIF(t.exam_category_no,
''),
t.exam_main_category_no) LIKE '%MR%' 
THEN '03'
WHEN COALESCE(NULLIF(c.exam_category_no,
''),
NULLIF(t.exam_category_no,
''),
t.exam_main_category_no) LIKE '%MG%' 
THEN '04'
WHEN COALESCE(NULLIF(c.exam_category_no,
''),
NULLIF(t.exam_category_no,
''),
t.exam_main_category_no) LIKE '%DSA%' 
THEN '05'
WHEN COALESCE(NULLIF(c.exam_category_no,
''),
NULLIF(t.exam_category_no,
''),
t.exam_main_category_no) LIKE '%XA%' 
THEN '06'
WHEN COALESCE(NULLIF(c.exam_category_no,
''),
NULLIF(t.exam_category_no,
''),
t.exam_main_category_no) LIKE '%DX%'
OR COALESCE(NULLIF(c.exam_category_no,
''),
NULLIF(t.exam_category_no,
''),
t.exam_main_category_no) LIKE '%DR%'
OR COALESCE(NULLIF(c.exam_category_no,
''),
NULLIF(t.exam_category_no,
''),
t.exam_main_category_no) LIKE '%CR%'
OR COALESCE(NULLIF(c.exam_category_no,
''),
NULLIF(t.exam_category_no,
''),
t.exam_main_category_no) = 'X' 
THEN '01'
ELSE '09'
END AS ri_type_no,
r.public_at,
r.review_at,
r.neg_pos_code,
t.hospital_soid AS task_hospital_soid,
r.exam_conclusion_plain_text,
r.created_at,
r.modified_at,
r.lake_modified_at,
COALESCE(org.id,
CAST(ko.scope_key AS VARCHAR)) AS hosp_scope_soid,
COALESCE(area.id,
CAST(ko.area_key AS VARCHAR)) AS hospital_soid,
area.code AS hospital_area_no
FROM
tmp.tmp_medtech_ris_qctag_rpt_ri_main a
JOIN
ods_wn_ris.exam_report r
ON r.exam_report_id = a.exam_report_id
AND r.is_del = 0
JOIN
ods_wn_ris.exam_task t
ON t.exam_task_id = r.exam_task_id
AND t.is_del = 0
LEFT JOIN
ods_wn_ris.exam_encounter e
ON e.exam_encounter_id = t.exam_encounter_id
AND e.is_del = 0
LEFT JOIN
ods_wn_ris.exam_category c
ON c.exam_category_id = t.exam_category_id
AND c.is_del = 0
JOIN
tmp.tmp_medtech_ris_qctag_rpt_ri_05_report_org_keys ko
ON ko.exam_report_id = r.exam_report_id
LEFT JOIN
tmp.tmp_medtech_ris_qctag_rpt_ri_05_org org
ON org.hospital_soid_key = ko.scope_key
LEFT JOIN
tmp.tmp_medtech_ris_qctag_rpt_ri_05_org area
ON area.hospital_soid_key = ko.area_key
WHERE
t.system_source_no = 'RIS'
AND t.exam_task_status >= 50
AND t.encounter_type_no IN (
'138138',
     '138139',
     '145235'
)
AND r.public_at IS NOT NULL;  CREATE INDEX idx_ri_06_base
ON tmp.tmp_medtech_ris_qctag_rpt_ri_06_base (exam_task_id);  DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_90_values;  CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_ri_90_values (     medtech_rpt_id character varying(64),
medtech_rpt_no character varying(64),
enc_reg_seq_no character varying(64),
mrn character varying(64),
exam_start_at timestamp without time zone,
exam_end_at timestamp without time zone,
critical_flag character varying(8),
critical_at timestamp without time zone,
critical_circulate_flag character varying(8),
critical_circulate_at timestamp without time zone,
critical_circulate_in10m_flag character varying(8),
positive_flag character varying(8),
report_at timestamp without time zone,
report_within_2h_flag character varying(8),
ri_report_flag character varying(8),
exam_count_flag character varying(8),
ri_type_no character varying(64),
ri_type_name character varying(64),
emergency_order_flag character varying(8),
artifact_flag character varying(8),
writing_standard_flag character varying(8),
enhanced_exam_flag character varying(8),
contrast_extravasation_flag character varying(8),
prostate_mri_flag character varying(8),
pi_rads_used_flag character varying(8),
mammography_flag character varying(8),
bi_rads_used_flag character varying(8),
prostate_exam_flag character varying(8),
breast_exam_flag character varying(8),
current_status character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
hosp_scope_soid character varying(64),
hospital_soid character varying(64),
sys_soid character varying(64),
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64) ) DISTRIBUTED
BY
(medtech_rpt_id);  INSERT
INTO
tmp.tmp_medtech_ris_qctag_rpt_ri_90_values
(     medtech_rpt_id,
         medtech_rpt_no,
         enc_reg_seq_no,
         mrn,
         exam_start_at,
         exam_end_at,
         critical_flag,
         critical_at,
         critical_circulate_flag,
         critical_circulate_at,
         critical_circulate_in10m_flag,
         positive_flag,
         report_at,
         report_within_2h_flag,
         ri_report_flag,
         exam_count_flag,
         ri_type_no,
         ri_type_name,
         emergency_order_flag,
         artifact_flag,
         writing_standard_flag,
         enhanced_exam_flag,
         contrast_extravasation_flag,
         prostate_mri_flag,
         pi_rads_used_flag,
         mammography_flag,
         bi_rads_used_flag,
         prostate_exam_flag,
         breast_exam_flag,
         current_status,
         hospital_area_id,
         hospital_area_no,
         hosp_scope_soid,
         hospital_soid,
         sys_soid,
         is_del,
         created_at,
         modified_at,
         sys_data_source,
         local_created_at,
         local_modified_at,
         source_table_created_at,
         local_table_created_at ) 
SELECT
CAST(b.exam_report_id AS varchar) AS medtech_rpt_id,
CAST(b.exam_task_id AS varchar) AS medtech_rpt_no,
b.enc_reg_seq_no AS enc_reg_seq_no,
CASE
WHEN CHAR_LENGTH(b.admission_number) <= 64 
THEN b.admission_number
END AS mrn,
b.register_at AS exam_start_at,
COALESCE(b.exam_completion_at,
b.register_at) AS exam_end_at,
CASE
WHEN cv.exam_task_id IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS critical_flag,
cv.publish_at AS critical_at,
CASE
WHEN cv.exam_task_id IS NOT NULL 
THEN 
CASE
WHEN cv.dept_confirm_at IS NOT NULL 
THEN '98175'
ELSE '98176'
END
ELSE '98176'
END AS critical_circulate_flag,
cv.dept_confirm_at AS critical_circulate_at,
CASE
WHEN cv.exam_task_id IS NOT NULL 
THEN 
CASE
WHEN date_trunc('minute',
cv.dept_confirm_at) - date_trunc('minute',
cv.publish_at) <= INTERVAL '10 minutes' 
THEN '98175'
ELSE '98176'
END
ELSE '98176'
END AS critical_circulate_in10m_flag,
CASE b.neg_pos_code
WHEN '383926' 
THEN '98176'
WHEN '383927' 
THEN '98175'
ELSE '98176'
END AS positive_flag,
b.public_at AS report_at,
CASE
WHEN b.encounter_type_no = '138139'
AND b.exam_main_category_no IN ('X',
'CT',
'MRI') 
THEN 
CASE
WHEN date_trunc('minute',
b.review_at) - date_trunc('minute',
COALESCE(b.exam_completion_at,
b.register_at)) <= INTERVAL '120 minutes' 
THEN '98175'
ELSE '98176'
END
ELSE '98176'
END AS report_within_2h_flag,
CAST('98175' AS varchar) AS ri_report_flag,
CAST('98175' AS varchar) AS exam_count_flag,
b.ri_type_no AS ri_type_no,
CASE b.ri_type_no
WHEN '01' 
THEN 'X射线成像'
WHEN '02' 
THEN 'CT成像'
WHEN '03' 
THEN '磁共振成像'
WHEN '04' 
THEN '乳腺钼靶'
WHEN '05' 
THEN '介入放射'
WHEN '06' 
THEN '造影'
ELSE '其他类型'
END AS ri_type_name,
CASE
WHEN b.encounter_type_no = '138139' 
THEN '98175'
ELSE '98176'
END AS emergency_order_flag,
CASE
WHEN q.has_artifact_result 
THEN 
CASE
WHEN q.has_artifact 
THEN '98175'
ELSE '98176'
END
ELSE '98176'
END AS artifact_flag,
CASE
WHEN q.has_writing_result 
THEN 
CASE
WHEN q.standard_writing 
THEN '98175'
ELSE '98176'
END
ELSE '98176'
END AS writing_standard_flag,
CASE
WHEN b.exam_main_category_no = 'CT'
AND q.has_infusion_result 
THEN '98175'
ELSE '98176'
END AS enhanced_exam_flag,
CASE
WHEN b.exam_main_category_no = 'CT'
AND q.has_infusion_result 
THEN 
CASE
WHEN q.extravasation 
THEN '98175'
ELSE '98176'
END
ELSE '98176'
END AS contrast_extravasation_flag,
CASE
WHEN i.prostate
AND b.exam_main_category_no IN ('MRI',
'MR') 
THEN '98175'
ELSE '98176'
END AS prostate_mri_flag,
CASE
WHEN i.prostate
AND b.exam_main_category_no IN ('MRI',
'MR') 
THEN 
CASE
WHEN b.exam_conclusion_plain_text LIKE '%PI-RADS%' 
THEN '98175'
ELSE '98176'
END
ELSE '98176'
END AS pi_rads_used_flag,
CASE
WHEN i.breast 
THEN '98175'
ELSE '98176'
END AS mammography_flag,
CASE
WHEN i.breast 
THEN 
CASE
WHEN b.exam_conclusion_plain_text LIKE '%BI-RADS%' 
THEN '98175'
ELSE '98176'
END
ELSE '98176'
END AS bi_rads_used_flag,
CASE
WHEN i.prostate 
THEN '98175'
ELSE '98176'
END AS prostate_exam_flag,
CASE
WHEN i.breast 
THEN '98175'
ELSE '98176'
END AS breast_exam_flag,
CAST('1' AS varchar) AS current_status,
b.hospital_soid AS hospital_area_id,
b.hospital_area_no AS hospital_area_no,
b.hosp_scope_soid AS hosp_scope_soid,
b.hospital_soid AS hospital_soid,
CAST('WIN60' AS varchar) AS sys_soid,
CAST(0 AS smallint) AS is_del,
b.created_at AS created_at,
b.modified_at AS modified_at,
CAST('WIN60' AS varchar) AS sys_data_source,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
CAST(b.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at
FROM
tmp.tmp_medtech_ris_qctag_rpt_ri_06_base b
LEFT JOIN
tmp.tmp_medtech_ris_qctag_rpt_ri_02_qc_item q
ON q.exam_task_id = b.exam_task_id
LEFT JOIN
tmp.tmp_medtech_ris_qctag_rpt_ri_03_registered_item i
ON i.exam_task_id = b.exam_task_id
LEFT JOIN
tmp.tmp_medtech_ris_qctag_rpt_ri_04_critical cv
ON cv.exam_task_id = b.exam_task_id
AND cv.hospital_soid = b.task_hospital_soid;  DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_99_final;  CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_ri_99_final (     medtech_rpt_id character varying(64),
medtech_rpt_no character varying(64),
enc_reg_seq_no character varying(64),
mrn character varying(64),
exam_start_at timestamp without time zone,
exam_end_at timestamp without time zone,
abnormal_flag character varying(8),
critical_flag character varying(8),
critical_at timestamp without time zone,
critical_circulate_flag character varying(8),
critical_circulate_at timestamp without time zone,
critical_circulate_in10m_flag character varying(8),
positive_flag character varying(8),
report_at timestamp without time zone,
report_within_2h_flag character varying(8),
ri_report_flag character varying(8),
exam_count_flag character varying(8),
ri_type_no character varying(64),
ri_type_name character varying(64),
emergency_order_flag character varying(8),
artifact_flag character varying(8),
writing_standard_flag character varying(8),
enhanced_exam_flag character varying(8),
contrast_extravasation_flag character varying(8),
prostate_mri_flag character varying(8),
pi_rads_used_flag character varying(8),
pi_rads_class_no character varying(64),
mammography_flag character varying(8),
bi_rads_used_flag character varying(8),
bi_rads_class_no character varying(64),
prostate_exam_flag character varying(8),
breast_exam_flag character varying(8),
current_status character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
hosp_scope_soid character varying(64),
hospital_soid character varying(64),
sys_soid character varying(64),
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
PRIMARY KEY (medtech_rpt_id,
sys_soid,
hosp_scope_soid) ) DISTRIBUTED
BY
(medtech_rpt_id,
sys_soid,
hosp_scope_soid);  INSERT
INTO
tmp.tmp_medtech_ris_qctag_rpt_ri_99_final
(     medtech_rpt_id,
         medtech_rpt_no,
         enc_reg_seq_no,
         mrn,
         exam_start_at,
         exam_end_at,
         abnormal_flag,
         critical_flag,
         critical_at,
         critical_circulate_flag,
         critical_circulate_at,
         critical_circulate_in10m_flag,
         positive_flag,
         report_at,
         report_within_2h_flag,
         ri_report_flag,
         exam_count_flag,
         ri_type_no,
         ri_type_name,
         emergency_order_flag,
         artifact_flag,
         writing_standard_flag,
         enhanced_exam_flag,
         contrast_extravasation_flag,
         prostate_mri_flag,
         pi_rads_used_flag,
         pi_rads_class_no,
         mammography_flag,
         bi_rads_used_flag,
         bi_rads_class_no,
         prostate_exam_flag,
         breast_exam_flag,
         current_status,
         hospital_area_id,
         hospital_area_no,
         hosp_scope_soid,
         hospital_soid,
         sys_soid,
         is_del,
         created_at,
         modified_at,
         sys_data_source,
         is_sync,
         local_created_at,
         local_modified_at,
         source_table_created_at,
         local_table_created_at ) 
SELECT
v.medtech_rpt_id AS medtech_rpt_id,
v.medtech_rpt_no AS medtech_rpt_no,
v.enc_reg_seq_no AS enc_reg_seq_no,
v.mrn AS mrn,
v.exam_start_at AS exam_start_at,
v.exam_end_at AS exam_end_at,
CASE
WHEN (p.sys_data_source = 'WIN60'
OR (p.sys_data_source IS NULL
AND p.medtech_rpt_id = p.medtech_rpt_no
AND p.medtech_rpt_no = v.medtech_rpt_no)) 
THEN p.abnormal_flag
END AS abnormal_flag,
v.critical_flag AS critical_flag,
v.critical_at AS critical_at,
v.critical_circulate_flag AS critical_circulate_flag,
v.critical_circulate_at AS critical_circulate_at,
v.critical_circulate_in10m_flag AS critical_circulate_in10m_flag,
v.positive_flag AS positive_flag,
v.report_at AS report_at,
v.report_within_2h_flag AS report_within_2h_flag,
v.ri_report_flag AS ri_report_flag,
v.exam_count_flag AS exam_count_flag,
v.ri_type_no AS ri_type_no,
v.ri_type_name AS ri_type_name,
v.emergency_order_flag AS emergency_order_flag,
v.artifact_flag AS artifact_flag,
v.writing_standard_flag AS writing_standard_flag,
v.enhanced_exam_flag AS enhanced_exam_flag,
v.contrast_extravasation_flag AS contrast_extravasation_flag,
v.prostate_mri_flag AS prostate_mri_flag,
v.pi_rads_used_flag AS pi_rads_used_flag,
CASE
WHEN (p.sys_data_source = 'WIN60'
OR (p.sys_data_source IS NULL
AND p.medtech_rpt_id = p.medtech_rpt_no
AND p.medtech_rpt_no = v.medtech_rpt_no)) 
THEN p.pi_rads_class_no
END AS pi_rads_class_no,
v.mammography_flag AS mammography_flag,
v.bi_rads_used_flag AS bi_rads_used_flag,
CASE
WHEN (p.sys_data_source = 'WIN60'
OR (p.sys_data_source IS NULL
AND p.medtech_rpt_id = p.medtech_rpt_no
AND p.medtech_rpt_no = v.medtech_rpt_no)) 
THEN p.bi_rads_class_no
END AS bi_rads_class_no,
v.prostate_exam_flag AS prostate_exam_flag,
v.breast_exam_flag AS breast_exam_flag,
v.current_status AS current_status,
v.hospital_area_id AS hospital_area_id,
v.hospital_area_no AS hospital_area_no,
v.hosp_scope_soid AS hosp_scope_soid,
v.hospital_soid AS hospital_soid,
v.sys_soid AS sys_soid,
v.is_del AS is_del,
v.created_at AS created_at,
v.modified_at AS modified_at,
v.sys_data_source AS sys_data_source,
CASE
WHEN (p.sys_data_source = 'WIN60'
OR (p.sys_data_source IS NULL
AND p.medtech_rpt_id = p.medtech_rpt_no
AND p.medtech_rpt_no = v.medtech_rpt_no)) 
THEN p.is_sync
ELSE '0'::character varying
END AS is_sync,
CASE
WHEN (p.sys_data_source = 'WIN60'
OR (p.sys_data_source IS NULL
AND p.medtech_rpt_id = p.medtech_rpt_no
AND p.medtech_rpt_no = v.medtech_rpt_no)) 
THEN p.local_created_at
ELSE v.local_created_at
END AS local_created_at,
v.local_modified_at AS local_modified_at,
v.source_table_created_at AS source_table_created_at,
v.local_table_created_at AS local_table_created_at
FROM
tmp.tmp_medtech_ris_qctag_rpt_ri_90_values v
LEFT JOIN
public.medtech_ris_qctag_rpt_ri p
ON p.medtech_rpt_id = v.medtech_rpt_id
AND p.sys_soid = v.sys_soid
AND p.hosp_scope_soid = v.hosp_scope_soid
WHERE
p.medtech_rpt_id IS NULL
OR (
p.sys_data_source = 'WIN60'
OR (
p.sys_data_source IS NULL
AND p.medtech_rpt_id = p.medtech_rpt_no
AND p.medtech_rpt_no = v.medtech_rpt_no
)
)
OR (
p.sys_data_source IS NULL
AND p.medtech_rpt_id = p.medtech_rpt_no
AND EXISTS (
SELECT
1
FROM
tmp.tmp_medtech_ris_qctag_rpt_ri_00_task_keys a
WHERE
p.medtech_rpt_no = CAST(a.exam_task_id AS varchar)
)
);  DELETE
FROM
public.medtech_ris_qctag_rpt_ri t USING tmp.tmp_medtech_ris_qctag_rpt_ri_99_final f
WHERE
t.medtech_rpt_id = f.medtech_rpt_id
AND t.sys_soid = f.sys_soid
AND t.hosp_scope_soid = f.hosp_scope_soid;  INSERT
INTO
public.medtech_ris_qctag_rpt_ri
(     medtech_rpt_id,
         medtech_rpt_no,
         enc_reg_seq_no,
         mrn,
         exam_start_at,
         exam_end_at,
         abnormal_flag,
         critical_flag,
         critical_at,
         critical_circulate_flag,
         critical_circulate_at,
         critical_circulate_in10m_flag,
         positive_flag,
         report_at,
         report_within_2h_flag,
         ri_report_flag,
         exam_count_flag,
         ri_type_no,
         ri_type_name,
         emergency_order_flag,
         artifact_flag,
         writing_standard_flag,
         enhanced_exam_flag,
         contrast_extravasation_flag,
         prostate_mri_flag,
         pi_rads_used_flag,
         pi_rads_class_no,
         mammography_flag,
         bi_rads_used_flag,
         bi_rads_class_no,
         prostate_exam_flag,
         breast_exam_flag,
         current_status,
         hospital_area_id,
         hospital_area_no,
         hosp_scope_soid,
         hospital_soid,
         sys_soid,
         is_del,
         created_at,
         modified_at,
         sys_data_source,
         is_sync,
         local_created_at,
         local_modified_at,
         source_table_created_at,
         local_table_created_at ) 
SELECT
f.medtech_rpt_id,
f.medtech_rpt_no,
f.enc_reg_seq_no,
f.mrn,
f.exam_start_at,
f.exam_end_at,
f.abnormal_flag,
f.critical_flag,
f.critical_at,
f.critical_circulate_flag,
f.critical_circulate_at,
f.critical_circulate_in10m_flag,
f.positive_flag,
f.report_at,
f.report_within_2h_flag,
f.ri_report_flag,
f.exam_count_flag,
f.ri_type_no,
f.ri_type_name,
f.emergency_order_flag,
f.artifact_flag,
f.writing_standard_flag,
f.enhanced_exam_flag,
f.contrast_extravasation_flag,
f.prostate_mri_flag,
f.pi_rads_used_flag,
f.pi_rads_class_no,
f.mammography_flag,
f.bi_rads_used_flag,
f.bi_rads_class_no,
f.prostate_exam_flag,
f.breast_exam_flag,
f.current_status,
f.hospital_area_id,
f.hospital_area_no,
f.hosp_scope_soid,
f.hospital_soid,
f.sys_soid,
f.is_del,
f.created_at,
f.modified_at,
f.sys_data_source,
f.is_sync,
f.local_created_at,
f.local_modified_at,
f.source_table_created_at,
f.local_table_created_at
FROM
tmp.tmp_medtech_ris_qctag_rpt_ri_99_final f;  DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_99_final; DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_90_values; DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_06_base; DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_05_report_org_keys; DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_05_org; DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_04_critical; DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_03_registered_item; DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_02_qc_item; DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_main; DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_00_report_ids; DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_ri_00_task_keys;
```

