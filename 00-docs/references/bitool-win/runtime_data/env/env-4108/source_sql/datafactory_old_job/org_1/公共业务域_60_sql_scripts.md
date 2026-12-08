# 作业: 公共业务域_60 - SQL脚本

共 2 个子作业

## 子作业 1 (job501905130124732417 - BI_HIS_INBED_DAILY_60)

目标表：PUBLIC.BI_HIS_INBED_DAILY


```sql
-- group: QC-公共业务域
-- job_id: 501905130124732417
-- job_name: BI_HIS_INBED_DAILY_60
-- job_update_time: 2026-06-30 09:27:24
-- exported_at: 2026-07-07T10:28:10
-- ============================================================
-- S01 | DAILY_SNAPSHOT_KEYS
-- Purpose : Collect all current valid beds for the previous-day snapshot.
-- Reads   : ods_win60 inpatient bed service and room
-- Writes  : tmp.tmp_bi_his_inbed_daily_main
-- Grain   : his_inbed_rec_id,
     sys_soid,
     hosp_scope_soid_raw
-- Note    : This is a daily snapshot. Do not gate rows by lake_modified_at.
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_bi_his_inbed_daily_main;
CREATE TABLE tmp.tmp_bi_his_inbed_daily_main (
his_inbed_rec_id VARCHAR(64),
rec_date TIMESTAMP,
bed_service_id VARCHAR(64),
hosp_scope_soid_raw VARCHAR(64),
sys_soid VARCHAR(64),
hospital_soid_raw VARCHAR(64)
);
CREATE INDEX idx_tmp_bi_his_inbed_daily_main ON tmp.tmp_bi_his_inbed_daily_main (
his_inbed_rec_id,
sys_soid,
hosp_scope_soid_raw
);
INSERT INTO
tmp.tmp_bi_his_inbed_daily_main (
his_inbed_rec_id,
rec_date,
bed_service_id,
hosp_scope_soid_raw,
sys_soid,
hospital_soid_raw
)
SELECT
DISTINCT CAST(B.INPAT_BED_SERVICE_ID AS VARCHAR) || '_' || TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS his_inbed_rec_id,
CAST(CURRENT_DATE - 1 AS TIMESTAMP) AS rec_date,
CAST(B.INPAT_BED_SERVICE_ID AS VARCHAR) AS bed_service_id,
CAST(B.HOSPITAL_SOID AS VARCHAR) AS hosp_scope_soid_raw,
'WIN60' AS sys_soid,
CAST(B.HOSPITAL_SOID AS VARCHAR) AS hospital_soid_raw
FROM
ods_win60.INPATIENT_BED_SERVICE B
INNER JOIN ods_win60.INPATIENT_ROOM R ON B.INPAT_ROOM_ID = R.INPAT_ROOM_ID
AND B.HOSPITAL_SOID = R.HOSPITAL_SOID
WHERE
COALESCE(B.IS_DEL,
     0) = 0
AND COALESCE(R.IS_DEL,
     0) = 0;
-- ============================================================
-- S02 | CURRENT_OCCUPANCY
-- Purpose : Resolve current inpatient bed occupancy details from lineage-proven ODS sources.
-- Reads   : tmp.tmp_bi_his_inbed_daily_main,
     ods_win60.INPAT_BED_IN_USE,
     ods_win60.INPATIENT_ENCOUNTER
-- Writes  : tmp.tmp_bi_his_inbed_daily_occ
-- Grain   : bed_service_id,
     hospital source
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_bi_his_inbed_daily_occ;
CREATE TABLE tmp.tmp_bi_his_inbed_daily_occ AS
SELECT
K.his_inbed_rec_id,
CAST(U.ENCOUNTER_ID AS VARCHAR) AS encounter_id,
CAST(E.PERSON_ID AS VARCHAR) AS person_id,
CAST(U.BED_OCCUPANCY_CODE AS VARCHAR) AS bed_occupancy_code,
occ_vs.value_no AS bed_occupancy_no,
occ_vs.value_desc AS bed_occupancy_name,
CAST(U.BED_RENT_FLAG AS VARCHAR) AS bed_rent_flag,
CAST(E.CURRENT_DEPT_ID AS VARCHAR) AS bed_occupy_dept_no,
CAST(E.CURRENT_DEPT_NAME AS VARCHAR) AS bed_occupy_dept_name,
ROW_NUMBER() OVER (
PARTITION BY K.his_inbed_rec_id,
K.sys_soid,
K.hosp_scope_soid_raw
ORDER BY
U.MODIFIED_AT DESC
) AS rn
FROM
tmp.tmp_bi_his_inbed_daily_main K
INNER JOIN ods_win60.INPAT_BED_IN_USE U ON K.bed_service_id = CAST(U.BED_SERVICE_ID AS VARCHAR)
AND K.hosp_scope_soid_raw = CAST(U.HOSPITAL_SOID AS VARCHAR)
INNER JOIN ods_win60.INPATIENT_ENCOUNTER E ON U.ENCOUNTER_ID = E.ENCOUNTER_ID
AND U.HOSPITAL_SOID = E.HOSPITAL_SOID
LEFT JOIN public.value_set occ_vs ON CAST(U.BED_OCCUPANCY_CODE AS VARCHAR) = occ_vs.value_id
WHERE
COALESCE(CAST(U.IS_DEL AS SMALLINT),
     0) = 0;
-- ============================================================
-- S03 | TARGET_SHAPED_DATA
-- Purpose : Build target-shaped inpatient bed daily rows from lineage-proven ODS sources.
-- Reads   : tmp.tmp_bi_his_inbed_daily_main,
     occupancy temp table,
     approved ODS bed service and inpatient sources
-- Writes  : tmp.tmp_bi_his_inbed_daily_01
-- Grain   : his_inbed_rec_id,
     sys_soid,
     hosp_scope_soid
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_bi_his_inbed_daily_01;
CREATE TABLE tmp.tmp_bi_his_inbed_daily_01 (
his_inbed_rec_id VARCHAR(64),
rec_date TIMESTAMP,
bed_service_id VARCHAR(64),
bed_service_no VARCHAR(64),
bed_id VARCHAR(64),
bed_no VARCHAR(32),
bed_type_code VARCHAR(64),
bed_type_no VARCHAR(64),
bed_type_name VARCHAR(128),
bed_status_code VARCHAR(64),
bed_status_no VARCHAR(64),
bed_status_name VARCHAR(128),
bed_occupancy_code VARCHAR(64),
bed_occupancy_no VARCHAR(64),
bed_occupancy_name VARCHAR(128),
adm_room_id VARCHAR(64),
adm_room_no VARCHAR(64),
adm_room_name VARCHAR(128),
encounter_id VARCHAR(64),
encounter_type_code VARCHAR(64),
encounter_type_no VARCHAR(64),
encounter_type_name VARCHAR(128),
person_id VARCHAR(64),
bed_ward_id VARCHAR(64),
bed_ward_no VARCHAR(32),
bed_ward_name VARCHAR(64),
bed_dept_id VARCHAR(64),
bed_dept_no VARCHAR(32),
bed_dept_name VARCHAR(64),
charge_item_id VARCHAR(64),
charge_item_no VARCHAR(64),
charge_item_name VARCHAR(128),
bed_service_qty NUMERIC(9,
     2),
occupancy_qty NUMERIC(9,
     2),
bed_occupy_dept_no VARCHAR(32),
bed_occupy_dept_name VARCHAR(64),
public_ward_flag VARCHAR(8),
bed_compile_flag VARCHAR(8),
bed_approve_flag VARCHAR(8),
bed_enable_flag VARCHAR(8),
bed_open_flag VARCHAR(8),
bed_vip_flag VARCHAR(8),
bed_icu_flag VARCHAR(8),
bed_tcm_flag VARCHAR(8),
bed_rehab_flag VARCHAR(8),
bed_pediat_flag VARCHAR(8),
bed_pain_flag VARCHAR(8),
bed_infect_conv_flag VARCHAR(8),
bed_infect_flag VARCHAR(8),
bed_neg_press_flag VARCHAR(8),
bed_extra_flag VARCHAR(8),
bed_borrow_flag VARCHAR(8),
main_campus_bed_flag VARCHAR(8),
hospital_area_id VARCHAR(64),
hospital_area_no VARCHAR(64),
hospital_area_name VARCHAR(128),
current_status VARCHAR(64),
hosp_scope_soid VARCHAR(64),
hospital_soid VARCHAR(64),
sys_soid VARCHAR(64),
is_del SMALLINT,
created_at TIMESTAMP,
modified_at TIMESTAMP,
local_table_created_at TIMESTAMP
);
INSERT INTO
tmp.tmp_bi_his_inbed_daily_01 (
his_inbed_rec_id,
rec_date,
bed_service_id,
bed_service_no,
bed_id,
bed_no,
bed_type_code,
bed_type_no,
bed_type_name,
bed_status_code,
bed_status_no,
bed_status_name,
bed_occupancy_code,
bed_occupancy_no,
bed_occupancy_name,
adm_room_id,
adm_room_no,
adm_room_name,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
bed_ward_id,
bed_ward_no,
bed_ward_name,
bed_dept_id,
bed_dept_no,
bed_dept_name,
charge_item_id,
charge_item_no,
charge_item_name,
bed_service_qty,
occupancy_qty,
bed_occupy_dept_no,
bed_occupy_dept_name,
public_ward_flag,
bed_compile_flag,
bed_approve_flag,
bed_enable_flag,
bed_open_flag,
bed_vip_flag,
bed_icu_flag,
bed_tcm_flag,
bed_rehab_flag,
bed_pediat_flag,
bed_pain_flag,
bed_infect_conv_flag,
bed_infect_flag,
bed_neg_press_flag,
bed_extra_flag,
bed_borrow_flag,
main_campus_bed_flag,
hospital_area_id,
hospital_area_no,
hospital_area_name,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
local_table_created_at
)
SELECT
K.his_inbed_rec_id AS his_inbed_rec_id,
K.rec_date AS rec_date,
K.bed_service_id AS bed_service_id,
MAX(
NULLIF(
BTRIM(CAST(B.INPAT_BED_SERVICE_NO AS VARCHAR)),
''
)
) AS bed_service_no,
MAX(
NULLIF(
BTRIM(CAST(B.INPAT_BED_SERVICE_ID AS VARCHAR)),
''
)
) AS bed_id,
MAX(NULLIF(BTRIM(CAST(B.BED_NO AS VARCHAR)),
     '')) AS bed_no,
MAX(CAST(B.BED_TYPE_CODE AS VARCHAR)) AS bed_type_code,
MAX(bt_vs.value_no) AS bed_type_no,
MAX(bt_vs.value_desc) AS bed_type_name,
COALESCE(
MAX(CAST(B.BED_MAINT_STATUS AS VARCHAR)),
'399297209'
) AS bed_status_code,
COALESCE(MAX(bs_vs.value_no),
     '1') AS bed_status_no,
MAX(bs_vs.value_desc) AS bed_status_name,
MAX(OCC.bed_occupancy_code) AS bed_occupancy_code,
MAX(OCC.bed_occupancy_no) AS bed_occupancy_no,
MAX(OCC.bed_occupancy_name) AS bed_occupancy_name,
MAX(
NULLIF(BTRIM(CAST(B.INPAT_ROOM_ID AS VARCHAR)),
     '')
) AS adm_room_id,
MAX(
NULLIF(BTRIM(CAST(R.INPAT_ROOM_NO AS VARCHAR)),
     '')
) AS adm_room_no,
MAX(NULLIF(BTRIM(CAST(R.ROOM_NAME AS VARCHAR)),
     '')) AS adm_room_name,
MAX(OCC.encounter_id) AS encounter_id,
'145235' AS encounter_type_code,
'4' AS encounter_type_no,
'住院' AS encounter_type_name,
MAX(OCC.person_id) AS person_id,
MAX(NULLIF(BTRIM(CAST(R.WARD_ID AS VARCHAR)),
     '')) AS bed_ward_id,
MAX(
NULLIF(BTRIM(CAST(WARD_ORG.ORG_NO AS VARCHAR)),
     '')
) AS bed_ward_no,
MAX(
COALESCE(
NULLIF(BTRIM(CAST(WARD_ORG.ORG_NAME AS VARCHAR)),
     ''),
NULLIF(BTRIM(CAST(R.ROOM_NAME AS VARCHAR)),
     '')
)
) AS bed_ward_name,
MAX(NULLIF(BTRIM(CAST(B.DEPT_ID AS VARCHAR)),
     '')) AS bed_dept_id,
MAX(
COALESCE(
NULLIF(BTRIM(CAST(DEPT_ORG.ORG_NO AS VARCHAR)),
     ''),
NULLIF(BTRIM(CAST(WARD_ORG.ORG_NO AS VARCHAR)),
     ''),
NULLIF(BTRIM(CAST(R.INPAT_ROOM_NO AS VARCHAR)),
     '')
)
) AS bed_dept_no,
MAX(
COALESCE(
NULLIF(BTRIM(CAST(DEPT_ORG.ORG_NAME AS VARCHAR)),
     ''),
NULLIF(BTRIM(CAST(WARD_ORG.ORG_NAME AS VARCHAR)),
     ''),
NULLIF(BTRIM(CAST(R.ROOM_NAME AS VARCHAR)),
     '')
)
) AS bed_dept_name,
CAST(NULL AS VARCHAR) AS charge_item_id,
CAST(NULL AS VARCHAR) AS charge_item_no,
CAST(NULL AS VARCHAR) AS charge_item_name,
CAST(
MAX(
CASE
WHEN CAST(B.ENABLED_FLAG AS VARCHAR) IN ('1',
     '98175') 
THEN 1
ELSE 0
END
) AS NUMERIC(9,
     2)
) AS bed_service_qty,
CAST(
MAX(
CASE
WHEN OCC.encounter_id IS NOT NULL
AND CAST(B.BED_TYPE_CODE AS VARCHAR) <> '959852' 
THEN 1
ELSE 0
END
) AS NUMERIC(9,
     2)
) AS occupancy_qty,
MAX(OCC.bed_occupy_dept_no) AS bed_occupy_dept_no,
MAX(OCC.bed_occupy_dept_name) AS bed_occupy_dept_name,
CASE
WHEN MAX(
CASE
WHEN COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
''
) LIKE '%公共%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS public_ward_flag,
CASE
WHEN MAX(
CASE
WHEN CAST(B.BED_TYPE_CODE AS VARCHAR) = '959851' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_compile_flag,
CASE
WHEN MAX(
CASE
WHEN CAST(B.BED_TYPE_CODE AS VARCHAR) = '959851' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_approve_flag,
CASE
WHEN MAX(
CASE
WHEN CAST(B.ENABLED_FLAG AS VARCHAR) IN ('1',
     '98175') 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_enable_flag,
CASE
WHEN MAX(
CASE
WHEN CAST(B.BED_TYPE_CODE AS VARCHAR) IN ('959851',
     '959852')
AND CAST(B.ENABLED_FLAG AS VARCHAR) IN ('1',
     '98175') 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_open_flag,
CASE
WHEN MAX(
CASE
WHEN COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
B.MEMO,
''
) LIKE '%特需%'
OR UPPER(
COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
B.MEMO,
''
)
) LIKE '%VIP%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_vip_flag,
CASE
WHEN MAX(
CASE
WHEN COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
''
) LIKE '%重症%'
OR UPPER(
COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
''
)
) LIKE '%ICU%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_icu_flag,
CASE
WHEN MAX(
CASE
WHEN COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
''
) LIKE '%中医%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_tcm_flag,
CASE
WHEN MAX(
CASE
WHEN COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
''
) LIKE '%康复%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_rehab_flag,
CASE
WHEN MAX(
CASE
WHEN COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
''
) LIKE '%儿科%'
OR COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
''
) LIKE '%儿童%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_pediat_flag,
CASE
WHEN MAX(
CASE
WHEN COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
''
) LIKE '%疼痛%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_pain_flag,
CASE
WHEN MAX(
CASE
WHEN (
COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
B.MEMO,
R.MEMO,
''
) LIKE '%可转换%'
OR COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
B.MEMO,
R.MEMO,
''
) LIKE '%可转%'
)
AND COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
B.MEMO,
R.MEMO,
''
) LIKE '%感染%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_infect_conv_flag,
CASE
WHEN MAX(
CASE
WHEN COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
''
) LIKE '%感染%'
OR COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
''
) LIKE '%传染%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_infect_flag,
CASE
WHEN MAX(
CASE
WHEN COALESCE(
DEPT_ORG.ORG_NAME,
WARD_ORG.ORG_NAME,
R.ROOM_NAME,
B.MEMO,
R.MEMO,
''
) LIKE '%负压%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_neg_press_flag,
CASE
WHEN MAX(
CASE
WHEN CAST(B.BED_TYPE_CODE AS VARCHAR) = '959852' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_extra_flag,
CASE
WHEN MAX(
CASE
WHEN OCC.bed_rent_flag IN ('1',
     '98175') 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS bed_borrow_flag,
CASE
WHEN MAX(
CASE
WHEN HI.ORG_ID = HI.HOSPITAL_SOID
AND CAST(HI.GENERAL_HOSPITAL_FLAG AS VARCHAR) IN ('1',
     '98175') 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS main_campus_bed_flag,
K.hospital_soid_raw AS hospital_area_id,
K.hospital_soid_raw AS hospital_area_no,
CAST(NULL AS VARCHAR) AS hospital_area_name,
COALESCE(MAX(CAST(B.ENABLED_FLAG AS VARCHAR)),
     '1') AS current_status,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS hosp_scope_soid,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS hospital_soid,
K.sys_soid AS sys_soid,
CAST(
MAX(CAST(COALESCE(B.IS_DEL,
     0) AS SMALLINT)) AS SMALLINT
) AS is_del,
COALESCE(MAX(CAST(B.CREATED_AT AS TIMESTAMP)),
     NOW()) AS created_at,
COALESCE(MAX(CAST(B.MODIFIED_AT AS TIMESTAMP)),
     NOW()) AS modified_at,
NOW() AS local_table_created_at
FROM
tmp.tmp_bi_his_inbed_daily_main K
INNER JOIN ods_win60.INPATIENT_BED_SERVICE B ON K.bed_service_id = CAST(B.INPAT_BED_SERVICE_ID AS VARCHAR)
AND K.hosp_scope_soid_raw = CAST(B.HOSPITAL_SOID AS VARCHAR)
INNER JOIN ods_win60.INPATIENT_ROOM R ON B.INPAT_ROOM_ID = R.INPAT_ROOM_ID
AND B.HOSPITAL_SOID = R.HOSPITAL_SOID
LEFT JOIN ods_win60.ORGANIZATION DEPT_ORG ON B.DEPT_ID = DEPT_ORG.ORG_ID
AND COALESCE(DEPT_ORG.IS_DEL,
     0) = 0
LEFT JOIN ods_win60.ORGANIZATION WARD_ORG ON R.WARD_ID = WARD_ORG.ORG_ID
AND COALESCE(WARD_ORG.IS_DEL,
     0) = 0
LEFT JOIN ods_win60.HOSPITAL_INFO HI ON B.HOSPITAL_SOID = HI.ORG_ID
AND COALESCE(HI.IS_DEL,
     0) = 0
LEFT JOIN public.basedata_organization org ON CAST(B.HOSPITAL_SOID AS VARCHAR) = org.code
AND org.is_del = '0'
LEFT JOIN public.basedata_organization hos ON CAST(B.HOSPITAL_SOID AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN tmp.tmp_bi_his_inbed_daily_occ OCC ON K.his_inbed_rec_id = OCC.his_inbed_rec_id
AND OCC.rn = 1
LEFT JOIN public.value_set bt_vs ON CAST(B.BED_TYPE_CODE AS VARCHAR) = bt_vs.value_id
LEFT JOIN public.value_set bs_vs ON COALESCE(CAST(B.BED_MAINT_STATUS AS VARCHAR),
     '399297209') = bs_vs.value_id
GROUP BY
K.his_inbed_rec_id,
K.rec_date,
K.bed_service_id,
K.hosp_scope_soid_raw,
K.sys_soid,
K.hospital_soid_raw,
org.id,
hos.id;
-- ============================================================
-- S20 | TARGET_DELETE_INSERT
-- Purpose : Replace changed BI_HIS_INBED_DAILY rows by primary key.
-- Reads   : tmp.tmp_bi_his_inbed_daily_01
-- Writes  : public.bi_his_inbed_daily
-- Grain   : his_inbed_rec_id,
     sys_soid,
     hosp_scope_soid
-- ============================================================
DELETE 
FROM
public.bi_his_inbed_daily T USING tmp.tmp_bi_his_inbed_daily_01 D
WHERE
T.his_inbed_rec_id = D.his_inbed_rec_id
AND T.sys_soid = D.sys_soid
AND T.hosp_scope_soid = D.hosp_scope_soid;
INSERT INTO
public.bi_his_inbed_daily (
his_inbed_rec_id,
rec_date,
bed_service_id,
bed_service_no,
bed_id,
bed_no,
bed_type_code,
bed_type_no,
bed_type_name,
bed_status_code,
bed_status_no,
bed_status_name,
bed_occupancy_code,
bed_occupancy_no,
bed_occupancy_name,
adm_room_id,
adm_room_no,
adm_room_name,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
bed_ward_id,
bed_ward_no,
bed_ward_name,
bed_dept_id,
bed_dept_no,
bed_dept_name,
charge_item_id,
charge_item_no,
charge_item_name,
bed_service_qty,
occupancy_qty,
bed_occupy_dept_no,
bed_occupy_dept_name,
public_ward_flag,
bed_compile_flag,
bed_approve_flag,
bed_enable_flag,
bed_open_flag,
bed_vip_flag,
bed_icu_flag,
bed_tcm_flag,
bed_rehab_flag,
bed_pediat_flag,
bed_pain_flag,
bed_infect_conv_flag,
bed_infect_flag,
bed_neg_press_flag,
bed_extra_flag,
bed_borrow_flag,
main_campus_bed_flag,
hospital_area_id,
hospital_area_no,
hospital_area_name,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
local_table_created_at
)
SELECT
D.his_inbed_rec_id,
D.rec_date,
D.bed_service_id,
D.bed_service_no,
D.bed_id,
D.bed_no,
D.bed_type_code,
D.bed_type_no,
D.bed_type_name,
D.bed_status_code,
D.bed_status_no,
D.bed_status_name,
D.bed_occupancy_code,
D.bed_occupancy_no,
D.bed_occupancy_name,
D.adm_room_id,
D.adm_room_no,
D.adm_room_name,
D.encounter_id,
D.encounter_type_code,
D.encounter_type_no,
D.encounter_type_name,
D.person_id,
D.bed_ward_id,
D.bed_ward_no,
D.bed_ward_name,
D.bed_dept_id,
D.bed_dept_no,
D.bed_dept_name,
D.charge_item_id,
D.charge_item_no,
D.charge_item_name,
D.bed_service_qty,
D.occupancy_qty,
D.bed_occupy_dept_no,
D.bed_occupy_dept_name,
D.public_ward_flag,
D.bed_compile_flag,
D.bed_approve_flag,
D.bed_enable_flag,
D.bed_open_flag,
D.bed_vip_flag,
D.bed_icu_flag,
D.bed_tcm_flag,
D.bed_rehab_flag,
D.bed_pediat_flag,
D.bed_pain_flag,
D.bed_infect_conv_flag,
D.bed_infect_flag,
D.bed_neg_press_flag,
D.bed_extra_flag,
D.bed_borrow_flag,
D.main_campus_bed_flag,
D.hospital_area_id,
D.hospital_area_no,
D.hospital_area_name,
D.current_status,
D.hosp_scope_soid,
D.hospital_soid,
D.sys_soid,
D.is_del,
D.created_at,
D.modified_at,
NOW() AS local_table_created_at
FROM
tmp.tmp_bi_his_inbed_daily_01 D;
DROP TABLE IF EXISTS tmp.tmp_bi_his_inbed_daily_occ;
DROP TABLE IF EXISTS tmp.tmp_bi_his_inbed_daily_01;
DROP TABLE IF EXISTS tmp.tmp_bi_his_inbed_daily_main;
```

## 子作业 2 (job501912461633906690 - DICT_BRANCH_60)

目标表：PUBLIC.DICT_BRANCH


```sql
-- group: QC-公共业务域
-- job_id: 501912461633906690
-- job_name: DICT_BRANCH_60
-- job_update_time: 2026-06-24 20:40:26
-- exported_at: 2026-07-07T10:28:10
DROP TABLE IF EXISTS tmp.tmp_dict_branch_main;
CREATE TABLE tmp.tmp_dict_branch_main AS
SELECT
DISTINCT CAST(b.org_id AS VARCHAR) AS branch_id,
CAST('WIN60' AS VARCHAR) AS sys_soid,
CAST(b.hospital_soid AS VARCHAR) AS hospital_soid
FROM
ods_win60.ORGANIZATION b
WHERE
b.org_type_code = 152637
and b.lake_modified_at :: TIMESTAMP >= ${QCTAG_INCREMENT_TIME};
DROP TABLE IF EXISTS tmp.temp_dict_branch_data;
CREATE TABLE tmp.temp_dict_branch_data AS
SELECT
ROW_NUMBER() OVER (
ORDER BY
b.org_id
) AS serial_no,
CAST(b.org_id AS VARCHAR) AS branch_id,
CAST(b.org_no AS VARCHAR) AS branch_no,
CAST(b.org_name AS VARCHAR) AS branch_name,
CAST(b.pinyin AS VARCHAR) AS pinyin,
CAST(b.wubi AS VARCHAR) AS wubi,
CAST(COALESCE(b.shortcut,
     b.org_name) AS VARCHAR) AS branch_abbr,
CAST(
CASE
WHEN COALESCE(hi.hospital_district_flag,
     '98176') = '98175' 
THEN '98176'
ELSE '98175'
END AS VARCHAR
) AS main_campus_flag,
CAST(
CASE
WHEN COALESCE(hi.hospital_district_flag,
     '98176') = '98175' 
THEN '98175'
ELSE '98176'
END AS VARCHAR
) AS branch_campus_flag,
CAST(
CASE
WHEN COALESCE(b.is_del,
     0) = 0 
THEN '98175'
ELSE '98176'
END AS VARCHAR
) AS active_campus_flag,
CAST(NULL AS VARCHAR) AS stat_standard_no,
CAST(NULL AS VARCHAR) AS stat_standard_name,
CAST(b.org_id AS VARCHAR) AS source_serial_no,
CAST(b.org_status AS VARCHAR) AS current_status,
CAST(b.hospital_soid AS VARCHAR) AS hospital_soid,
CAST('WIN60' AS VARCHAR) AS sys_soid,
CAST(COALESCE(b.is_del,
     0) AS SMALLINT) AS is_del,
b.created_at :: TIMESTAMP AS created_at,
b.modified_at :: TIMESTAMP AS modified_at,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS hosp_scope_soid
FROM
tmp.tmp_dict_branch_main m
INNER JOIN ods_win60.ORGANIZATION b ON CAST(b.org_id AS VARCHAR) = m.branch_id
AND CAST(b.hospital_soid AS VARCHAR) = m.hospital_soid
LEFT JOIN public.basedata_organization org ON CAST(b.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
LEFT JOIN (
SELECT
CAST(org_id AS VARCHAR) AS org_id,
CAST(hospital_soid AS VARCHAR) AS hospital_soid,
MAX(CAST(hospital_district_flag AS VARCHAR)) AS hospital_district_flag
FROM ods_win60.HOSPITAL_INFO
WHERE COALESCE(is_del,
     0) = 0
GROUP BY
org_id,
hospital_soid
) hi ON CAST(b.org_id AS VARCHAR) = hi.org_id
AND CAST(b.hospital_soid AS VARCHAR) = hi.hospital_soid
WHERE
COALESCE(b.is_del,
     0) = 0
OR b.is_del IS NOT NULL;
DELETE 
FROM
public.dict_branch t USING tmp.temp_dict_branch_data s
WHERE
t.branch_id = s.branch_id
AND t.sys_soid = s.sys_soid
AND t.hospital_soid = s.hospital_soid;
INSERT INTO
public.dict_branch (
serial_no,
branch_id,
branch_no,
branch_name,
pinyin,
wubi,
branch_abbr,
main_campus_flag,
branch_campus_flag,
active_campus_flag,
stat_standard_no,
stat_standard_name,
source_serial_no,
current_status,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
local_table_created_at,
hosp_scope_soid
)
SELECT
s.serial_no,
substr(s.branch_id,
     1,
     64) AS branch_id,
substr(s.branch_no,
     1,
     64) AS branch_no,
substr(s.branch_name,
     1,
     64) AS branch_name,
substr(s.pinyin,
     1,
     64) AS pinyin,
substr(s.wubi,
     1,
     64) AS wubi,
substr(s.branch_abbr,
     1,
     64) AS branch_abbr,
s.main_campus_flag,
s.branch_campus_flag,
s.active_campus_flag,
substr(s.stat_standard_no,
     1,
     64) AS stat_standard_no,
s.stat_standard_name,
substr(s.source_serial_no,
     1,
     64) AS source_serial_no,
substr(s.current_status,
     1,
     64) AS current_status,
substr(s.hospital_soid,
     1,
     64) AS hospital_soid,
substr(s.sys_soid,
     1,
     64) AS sys_soid,
s.is_del,
s.created_at,
s.modified_at,
NOW() local_table_created_at,
s.hosp_scope_soid
FROM
tmp.temp_dict_branch_data s;
DROP TABLE IF EXISTS tmp.tmp_dict_branch_main;
DROP TABLE IF EXISTS tmp.temp_dict_branch_data;
```

