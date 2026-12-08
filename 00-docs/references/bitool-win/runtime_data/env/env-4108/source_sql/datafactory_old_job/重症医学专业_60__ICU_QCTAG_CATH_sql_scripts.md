# 作业: 重症医学专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job498762938493429763 - ICU_QCTAG_CATH_60)

目标表：PUBLIC.ICU_QCTAG_CATH


```sql
-- ============================================================
-- ICU_QCTAG_CATH 重症医学专业 HDW 抽取脚本
-- 目标表: public.ICU_QCTAG_CATH
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径: 严格按桌面《01 指标质量核查协作.xlsx》重症医学 ODS_SQL 列实现（R58 血管导管、R57 CRBSI）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_00_enc;
CREATE TABLE tmp.tmp_icu_qctag_cath_00_enc
(
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_ID_TEXT varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_icu_qctag_cath_00_enc
(
ENCOUNTER_ID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
HOSPITAL_SOID,
HOSP_SCOPE_SOID
)
SELECT
ie.encounter_id AS ENCOUNTER_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID_TEXT,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_icu_qctag_cath_00_enc_key ON tmp.tmp_icu_qctag_cath_00_enc(ENCOUNTER_ID_TEXT);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_main;
CREATE TABLE tmp.tmp_icu_qctag_cath_main
(
ICU_CATH_ID varchar(64),
ICU_PATIENT_ID varchar(64),
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_icu_qctag_cath_main
(
ICU_CATH_ID,
ICU_PATIENT_ID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
cath.catheter_record_id AS ICU_CATH_ID,
inpat.inpatient_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_wn_icu.icis_busi_catheter_record cath
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON cath.icu_record_id = info.icu_record_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON info.inpatient_id = inpat.inpatient_id
INNER JOIN ods_wn_icu.icis_base_catheter base
ON cath.catheter_code = base.catheter_code
INNER JOIN ods_wn_icu.icis_sys_dict_item item
ON item.dict_code = base.catheter_type_dict
AND item.dict_group_code = 'ICIS_DICT_CATHETER_TYPE'
LEFT JOIN tmp.tmp_icu_qctag_cath_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
(
cath.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR info.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR inpat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR base.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_icu_qctag_cath_main_key ON tmp.tmp_icu_qctag_cath_main(ICU_CATH_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_01_base;
CREATE TABLE tmp.tmp_icu_qctag_cath_01_base
(
ICU_CATH_ID varchar(64),
ICU_PATIENT_ID varchar(64),
PERSON_ID varchar(64),
ENCOUNTER_ID_TEXT varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
DEPT_ID varchar(64),
DEPT_NAME varchar(128),
CATHETER_CODE varchar(64),
CATHETER_NAME varchar(128),
START_TIME timestamp,
END_TIME timestamp,
CATHETER_RECORD_DEL varchar(16)
);
INSERT INTO tmp.tmp_icu_qctag_cath_01_base
(
ICU_CATH_ID,
ICU_PATIENT_ID,
PERSON_ID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
DEPT_ID,
DEPT_NAME,
CATHETER_CODE,
CATHETER_NAME,
START_TIME,
END_TIME,
CATHETER_RECORD_DEL
)
SELECT
m.ICU_CATH_ID AS ICU_CATH_ID,
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
inpat.patient_id AS PERSON_ID,
m.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
e.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
info.current_dept_code AS DEPT_ID,
info.current_dept_name AS DEPT_NAME,
cath.catheter_code AS CATHETER_CODE,
cath.catheter_name AS CATHETER_NAME,
cath.start_time AS START_TIME,
cath.end_time AS END_TIME,
cath.is_del AS CATHETER_RECORD_DEL
FROM tmp.tmp_icu_qctag_cath_main m
INNER JOIN ods_wn_icu.icis_busi_catheter_record cath
ON m.ICU_CATH_ID = cath.catheter_record_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON cath.icu_record_id = info.icu_record_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON m.ICU_PATIENT_ID = inpat.inpatient_id
LEFT JOIN tmp.tmp_icu_qctag_cath_00_enc e
ON e.ENCOUNTER_ID_TEXT = m.ENCOUNTER_ID_TEXT
;
CREATE INDEX idx_tmp_icu_qctag_cath_01_key ON tmp.tmp_icu_qctag_cath_01_base(ICU_CATH_ID);
-- R57 CRBSI：院感上报 导管相关血流感染（感染部位 003002 + 风险因素含 PICC/CVC/输液港/脐静脉）
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_02_crbsi;
CREATE TABLE tmp.tmp_icu_qctag_cath_02_crbsi
(
ENCOUNTER_ID_TEXT varchar(64),
CRBSI_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_cath_02_crbsi
(
ENCOUNTER_ID_TEXT,
CRBSI_FLAG
)
SELECT
m.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
'98175' AS CRBSI_FLAG
FROM tmp.tmp_icu_qctag_cath_main m
INNER JOIN ods_yg.report_fill_main_info fm
ON fm.visit_no = m.ENCOUNTER_ID_TEXT
INNER JOIN ods_yg.report_infect_base_info ib
ON fm.id = ib.fill_main_id
WHERE
fm.card_code = 'YG001'
AND fm.card_status = 2
AND fm.has_delete = 0
AND ib.pat_infect_part_code = '003002'
AND (fm.dept_name LIKE '%重症%' 
OR fm.dept_name LIKE '%ICU%')
AND (ib.pat_rsk_factor_name LIKE '%PICC%'
OR ib.pat_rsk_factor_name LIKE '%CVC%'
OR ib.pat_rsk_factor_name LIKE '%输液港%'
OR ib.pat_rsk_factor_name LIKE '%脐静脉%')
GROUP BY
m.ENCOUNTER_ID_TEXT
;
CREATE INDEX idx_tmp_icu_qctag_cath_02_key ON tmp.tmp_icu_qctag_cath_02_crbsi(ENCOUNTER_ID_TEXT);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_99_final;
CREATE TABLE tmp.tmp_icu_qctag_cath_99_final
(
ICU_CATH_ID varchar(64),
ICU_PATIENT_ID varchar(64),
PERSON_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
RECORD_AT timestamp,
BLD_CATH_TYPE_CODE varchar(64),
BLD_CATH_TYPE_NO varchar(64),
BLD_CATH_TYPE_NAME varchar(128),
BLD_CATH_FLAG varchar(8),
BLD_CATH_DAYS numeric(9,
     2),
EXTUBATION_AT timestamp,
CRBSI_FLAG varchar(8),
CURRENT_STATUS varchar(64),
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
INSERT INTO tmp.tmp_icu_qctag_cath_99_final
(
ICU_CATH_ID,
ICU_PATIENT_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
RECORD_AT,
BLD_CATH_TYPE_CODE,
BLD_CATH_TYPE_NO,
BLD_CATH_TYPE_NAME,
BLD_CATH_FLAG,
BLD_CATH_DAYS,
EXTUBATION_AT,
CRBSI_FLAG,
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
SELECT
b.ICU_CATH_ID AS ICU_CATH_ID,
b.ICU_PATIENT_ID AS ICU_PATIENT_ID,
b.PERSON_ID AS PERSON_ID,
b.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
b.DEPT_ID AS DEPT_ID,
b.DEPT_ID AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.START_TIME AS RECORD_AT,
b.CATHETER_CODE AS BLD_CATH_TYPE_CODE,
CASE 
WHEN b.CATHETER_NAME LIKE '%中心静脉导管%' 
THEN '1'
WHEN b.CATHETER_NAME LIKE '%PICC%' 
THEN '2'
WHEN b.CATHETER_NAME LIKE '%输液港%' 
THEN '3'
WHEN b.CATHETER_NAME LIKE '%脐静脉%' 
THEN '4'
ELSE '9' 
END AS BLD_CATH_TYPE_NO,
b.CATHETER_NAME AS BLD_CATH_TYPE_NAME,
CASE 
WHEN b.CATHETER_NAME LIKE '%中心静脉导管%'
OR b.CATHETER_NAME LIKE '%输液港%'
OR b.CATHETER_NAME LIKE '%脐静脉%'
THEN '98175' 
ELSE '98176' 
END AS BLD_CATH_FLAG,
CASE 
WHEN b.END_TIME IS NOT NULL
THEN ROUND((EXTRACT(EPOCH 
FROM (b.END_TIME - b.START_TIME)) / 3600.0)::numeric / 24.0,
     2)
ELSE CAST(0 AS numeric(9,
     2)) 
END AS BLD_CATH_DAYS,
b.END_TIME AS EXTUBATION_AT,
COALESCE(c2.CRBSI_FLAG,
     '98176') AS CRBSI_FLAG,
CASE 
WHEN b.END_TIME IS NULL 
THEN '1' 
ELSE '2' 
END AS CURRENT_STATUS,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
b.START_TIME AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
b.START_TIME AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(cath.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_icu_qctag_cath_01_base b
INNER JOIN tmp.tmp_icu_qctag_cath_main m
ON b.ICU_CATH_ID = m.ICU_CATH_ID
LEFT JOIN tmp.tmp_icu_qctag_cath_02_crbsi c2
ON b.ENCOUNTER_ID_TEXT = c2.ENCOUNTER_ID_TEXT
LEFT JOIN ods_wn_icu.icis_busi_catheter_record cath
ON b.ICU_CATH_ID = cath.catheter_record_id
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
;
CREATE INDEX idx_tmp_icu_qctag_cath_99_key ON tmp.tmp_icu_qctag_cath_99_final(ICU_CATH_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DELETE 
FROM public.ICU_QCTAG_CATH t
USING tmp.tmp_icu_qctag_cath_99_final f
WHERE
t.ICU_CATH_ID = f.ICU_CATH_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = COALESCE(f.HOSP_SCOPE_SOID,
     '1')
;
INSERT INTO public.ICU_QCTAG_CATH
(
ICU_CATH_ID,
ICU_PATIENT_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
RECORD_AT,
BLD_CATH_TYPE_CODE,
BLD_CATH_TYPE_NO,
BLD_CATH_TYPE_NAME,
BLD_CATH_FLAG,
BLD_CATH_DAYS,
EXTUBATION_AT,
CRBSI_FLAG,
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
SELECT
f.ICU_CATH_ID AS ICU_CATH_ID,
     -- ICU导管使用记录ID
f.ICU_PATIENT_ID AS ICU_PATIENT_ID,
     -- ICU病人入区登记ID
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.DEPT_ID AS DEPT_ID,
     -- 科室代码
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.BLD_CATH_TYPE_CODE AS BLD_CATH_TYPE_CODE,
     -- 血导管类型代码
f.BLD_CATH_TYPE_NO AS BLD_CATH_TYPE_NO,
     -- 血导管类型编码
f.BLD_CATH_TYPE_NAME AS BLD_CATH_TYPE_NAME,
     -- 血导管类型名称
f.BLD_CATH_FLAG AS BLD_CATH_FLAG,
     -- 血导管使用标志
f.BLD_CATH_DAYS AS BLD_CATH_DAYS,
     -- 血导管使用天数
f.EXTUBATION_AT AS EXTUBATION_AT,
     -- 拔管时间
f.CRBSI_FLAG AS CRBSI_FLAG,
     -- CRBSI感染标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
coalesce(f.HOSP_SCOPE_SOID,
    '1') AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC AS IS_SYNC,
     -- 是否同步
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建日期时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改日期时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建日期时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建日期时间
FROM tmp.tmp_icu_qctag_cath_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_99_final;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_02_crbsi;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_01_base;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_main;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_00_enc;
```

