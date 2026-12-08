# 作业: 重症医学专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job498762841856665602 - ICU_QCTAG_VENT_60)

目标表：PUBLIC.ICU_QCTAG_VENT


```sql
-- ============================================================
-- ICU_QCTAG_VENT 重症医学专业 HDW 抽取脚本
-- 目标表: public.ICU_QCTAG_VENT
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径: 严格按桌面《01 质量指标核查协作.xlsx》重症医学 ODS_SQL 列实现（R43 拔管、R45 48h再插管、R42 非计划拔管、R54 VAP）
-- 覆盖范围: 呼吸机使用记录的全部通气段，含 END_TIME 为空的仍在通气记录（CURRENT_STATUS='1'）；R43 的「END_TIME 非空」属拔管类指标的取数条件，由指标层按 VENT_END_AT IS NOT NULL 过滤，不在标签入口裁剪
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_00_enc;
CREATE TABLE tmp.tmp_icu_qctag_vent_00_enc
(
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_ID_TEXT varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_icu_qctag_vent_00_enc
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
CREATE INDEX idx_tmp_icu_qctag_vent_00_enc_key ON tmp.tmp_icu_qctag_vent_00_enc(ENCOUNTER_ID_TEXT);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_main;
CREATE TABLE tmp.tmp_icu_qctag_vent_main
(
ICU_VENT_ID varchar(64),
ICU_PATIENT_ID varchar(64),
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_icu_qctag_vent_main
(
ICU_VENT_ID,
ICU_PATIENT_ID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
cath.catheter_record_id AS ICU_VENT_ID,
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
LEFT JOIN tmp.tmp_icu_qctag_vent_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
(
cath.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR info.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR inpat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR base.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
AND cath.catheter_name LIKE '%气管%'
-- 入口不过滤 end_time：仍在通气的导管（END_TIME 为空）同样落表，由 CURRENT_STATUS 区分 1=在通气 / 2=已结束
AND cath.is_del = '0'
;
CREATE INDEX idx_tmp_icu_qctag_vent_main_key ON tmp.tmp_icu_qctag_vent_main(ICU_VENT_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_01_base;
CREATE TABLE tmp.tmp_icu_qctag_vent_01_base
(
ICU_VENT_ID varchar(64),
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
ICU_AREA_TIME timestamp
);
INSERT INTO tmp.tmp_icu_qctag_vent_01_base
(
ICU_VENT_ID,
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
ICU_AREA_TIME
)
SELECT
m.ICU_VENT_ID AS ICU_VENT_ID,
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
info.icu_area_time AS ICU_AREA_TIME
FROM tmp.tmp_icu_qctag_vent_main m
INNER JOIN ods_wn_icu.icis_busi_catheter_record cath
ON m.ICU_VENT_ID = cath.catheter_record_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON cath.icu_record_id = info.icu_record_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON m.ICU_PATIENT_ID = inpat.inpatient_id
LEFT JOIN tmp.tmp_icu_qctag_vent_00_enc e
ON e.ENCOUNTER_ID_TEXT = m.ENCOUNTER_ID_TEXT
;
CREATE INDEX idx_tmp_icu_qctag_vent_01_key ON tmp.tmp_icu_qctag_vent_01_base(ICU_VENT_ID,
     ENCOUNTER_ID_TEXT);
-- R45 拔管后 48h 再插管：按就诊 ROW_NUMBER(START_TIME) 排序，比较第 RN 条与 RN-1 条
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_02_rank;
CREATE TABLE tmp.tmp_icu_qctag_vent_02_rank
(
ICU_VENT_ID varchar(64),
ENCOUNTER_ID_TEXT varchar(64),
START_TIME timestamp,
END_TIME timestamp,
RN numeric(19,
     0)
);
INSERT INTO tmp.tmp_icu_qctag_vent_02_rank
(
ICU_VENT_ID,
ENCOUNTER_ID_TEXT,
START_TIME,
END_TIME,
RN
)
SELECT
cath.catheter_record_id AS ICU_VENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
cath.start_time AS START_TIME,
cath.end_time AS END_TIME,
ROW_NUMBER() OVER (PARTITION BY inpat.his_inpatient_id 
ORDER BY cath.start_time) AS RN
FROM tmp.tmp_icu_qctag_vent_main m
INNER JOIN ods_wn_icu.icis_busi_catheter_record cath
ON m.ICU_VENT_ID = cath.catheter_record_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON cath.icu_record_id = info.icu_record_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON info.inpatient_id = inpat.inpatient_id
;
CREATE INDEX idx_tmp_icu_qctag_vent_02_key ON tmp.tmp_icu_qctag_vent_02_rank(ICU_VENT_ID,
     ENCOUNTER_ID_TEXT,
     RN);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_03_reintub;
CREATE TABLE tmp.tmp_icu_qctag_vent_03_reintub
(
ICU_VENT_ID varchar(64),
REINTUB_48H_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_vent_03_reintub
(
ICU_VENT_ID,
REINTUB_48H_FLAG
)
SELECT
cur_rank.ICU_VENT_ID AS ICU_VENT_ID,
CASE 
WHEN next_rank.START_TIME IS NOT NULL
AND ROUND((EXTRACT(EPOCH 
FROM (next_rank.START_TIME - cur_rank.END_TIME)) / 3600.0)::numeric,
     2) <= 48
THEN '98175' 
ELSE '98176' 
END AS REINTUB_48H_FLAG
FROM tmp.tmp_icu_qctag_vent_02_rank cur_rank
LEFT JOIN tmp.tmp_icu_qctag_vent_02_rank next_rank
ON cur_rank.ENCOUNTER_ID_TEXT = next_rank.ENCOUNTER_ID_TEXT
AND cur_rank.RN = next_rank.RN - 1
;
CREATE INDEX idx_tmp_icu_qctag_vent_03_key ON tmp.tmp_icu_qctag_vent_03_reintub(ICU_VENT_ID);
-- R42 非计划拔管：护理不良事件（AERS_YWBL_HL_GL）导管类事件
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_04_unplan;
CREATE TABLE tmp.tmp_icu_qctag_vent_04_unplan
(
ENCOUNTER_ID_TEXT varchar(64),
UNPLAN_EXTUB_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_vent_04_unplan
(
ENCOUNTER_ID_TEXT,
UNPLAN_EXTUB_FLAG
)
SELECT
m.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
'98175' AS UNPLAN_EXTUB_FLAG
FROM tmp.tmp_icu_qctag_vent_main m
INNER JOIN ods_blsj.aers_ywbl_hl_gl src
ON 1 = 1
INNER JOIN ods_blsj.aers_event ev
ON ev.id = src.eventid
AND ev.zyh = m.ENCOUNTER_ID_TEXT
WHERE
COALESCE(src.xmhaylg,
     '') <> ''
OR COALESCE(src.xmhanbdg,
     '') <> ''
OR COALESCE(src.xmhaxhddg,
     '') <> ''
OR COALESCE(src.xmhajbdg,
     '') <> ''
OR COALESCE(src.xmhaxqdg,
     '') <> ''
OR COALESCE(src.xmhafqdg,
     '') <> ''
OR COALESCE(src.xmhapqdg,
     '') <> ''
OR COALESCE(src.xmhaqkskdg,
     '') <> ''
OR COALESCE(src.xmhagdddg,
     '') <> ''
OR COALESCE(src.xmhagcdg,
     '') <> ''
OR COALESCE(src.xmhasdg,
     '') <> ''
OR COALESCE(src.xmhamndg,
     '') <> ''
OR COALESCE(src.xmhandg,
     '') <> ''
OR COALESCE(src.xmhaqgdg,
     '') <> ''
OR COALESCE(src.xmhaxgdg,
     '') <> ''
OR COALESCE(src.xmhaqtdg,
     '') <> ''
GROUP BY
m.ENCOUNTER_ID_TEXT
;
CREATE INDEX idx_tmp_icu_qctag_vent_04_key ON tmp.tmp_icu_qctag_vent_04_unplan(ENCOUNTER_ID_TEXT);
-- R54 VAP：院感上报 呼吸机相关肺炎（感染部位 001002）且存在 0002-009 管路记录
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_05_vap;
CREATE TABLE tmp.tmp_icu_qctag_vent_05_vap
(
ENCOUNTER_ID_TEXT varchar(64),
VAP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_vent_05_vap
(
ENCOUNTER_ID_TEXT,
VAP_FLAG
)
SELECT
m.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
'98175' AS VAP_FLAG
FROM tmp.tmp_icu_qctag_vent_main m
INNER JOIN ods_yg.report_fill_main_info fm
ON fm.visit_no = m.ENCOUNTER_ID_TEXT
INNER JOIN ods_yg.report_infect_base_info ib
ON fm.id = ib.fill_main_id
WHERE
fm.card_code = 'YG001'
AND fm.card_status = 2
AND fm.has_delete = 0
AND ib.pat_infect_part_code = '001002'
AND (fm.dept_name LIKE '%重症%' 
OR fm.dept_name LIKE '%ICU%')
GROUP BY
m.ENCOUNTER_ID_TEXT
;
CREATE INDEX idx_tmp_icu_qctag_vent_05_key ON tmp.tmp_icu_qctag_vent_05_vap(ENCOUNTER_ID_TEXT);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_99_final;
CREATE TABLE tmp.tmp_icu_qctag_vent_99_final
(
ICU_VENT_ID varchar(64),
ICU_PATIENT_ID varchar(64),
PERSON_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
VENT_START_AT timestamp,
VENT_END_AT timestamp,
VENT_DAYS numeric(9,
     2),
VENT_TYPE_NO varchar(32),
INTUBATION_TYPE_NO varchar(32),
INVASIVE_FLAG varchar(8),
EXTUBATION_AT timestamp,
REINTUBATION_AT timestamp,
UNPLANNED_EXTUB_FLAG varchar(8),
REINTUB_48H_FLAG varchar(8),
VAP_FLAG varchar(8),
VENT_G30DEGREE_DAY_COUNT numeric(9,
     2),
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
INSERT INTO tmp.tmp_icu_qctag_vent_99_final
(
ICU_VENT_ID,
ICU_PATIENT_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
VENT_START_AT,
VENT_END_AT,
VENT_DAYS,
VENT_TYPE_NO,
INTUBATION_TYPE_NO,
INVASIVE_FLAG,
EXTUBATION_AT,
REINTUBATION_AT,
UNPLANNED_EXTUB_FLAG,
REINTUB_48H_FLAG,
VAP_FLAG,
VENT_G30DEGREE_DAY_COUNT,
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
b.ICU_VENT_ID AS ICU_VENT_ID,
b.ICU_PATIENT_ID AS ICU_PATIENT_ID,
b.PERSON_ID AS PERSON_ID,
b.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
b.DEPT_ID AS DEPT_ID,
b.DEPT_ID AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.START_TIME AS VENT_START_AT,
b.END_TIME AS VENT_END_AT,
CASE 
WHEN b.START_TIME IS NOT NULL
THEN ROUND((EXTRACT(EPOCH 
FROM (COALESCE(b.END_TIME,
     clock_timestamp()) - b.START_TIME)) / 3600.0)::numeric / 24.0,
     2)
ELSE CAST(0 AS numeric(9,
     2)) 
END AS VENT_DAYS,
     -- 已拔管按拔管时间；仍在通气按当前时刻计算已通气天数
'1' AS VENT_TYPE_NO,
CASE 
WHEN b.CATHETER_NAME LIKE '%气切%' 
OR b.CATHETER_NAME LIKE '%气管切开%' 
THEN '2' 
ELSE '1' 
END AS INTUBATION_TYPE_NO,
'98175' AS INVASIVE_FLAG,
b.END_TIME AS EXTUBATION_AT,
r3.START_TIME AS REINTUBATION_AT,
COALESCE(u4.UNPLAN_EXTUB_FLAG,
     '98176') AS UNPLANNED_EXTUB_FLAG,
COALESCE(rb3.REINTUB_48H_FLAG,
     '98176') AS REINTUB_48H_FLAG,
COALESCE(v5.VAP_FLAG,
     '98176') AS VAP_FLAG,
CAST(0 AS numeric(9,
     2)) AS VENT_G30DEGREE_DAY_COUNT,
CASE 
WHEN b.END_TIME IS NULL 
THEN '1' 
ELSE '2' 
END AS CURRENT_STATUS,
     -- 1=在通气（未拔管） 2=已结束（已拔管）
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
FROM tmp.tmp_icu_qctag_vent_01_base b
INNER JOIN tmp.tmp_icu_qctag_vent_main m
ON b.ICU_VENT_ID = m.ICU_VENT_ID
LEFT JOIN tmp.tmp_icu_qctag_vent_02_rank r2
ON b.ICU_VENT_ID = r2.ICU_VENT_ID
LEFT JOIN tmp.tmp_icu_qctag_vent_02_rank r3
ON r2.ENCOUNTER_ID_TEXT = r3.ENCOUNTER_ID_TEXT
AND r2.RN = r3.RN - 1
LEFT JOIN tmp.tmp_icu_qctag_vent_03_reintub rb3
ON b.ICU_VENT_ID = rb3.ICU_VENT_ID
LEFT JOIN tmp.tmp_icu_qctag_vent_04_unplan u4
ON b.ENCOUNTER_ID_TEXT = u4.ENCOUNTER_ID_TEXT
LEFT JOIN tmp.tmp_icu_qctag_vent_05_vap v5
ON b.ENCOUNTER_ID_TEXT = v5.ENCOUNTER_ID_TEXT
LEFT JOIN ods_wn_icu.icis_busi_catheter_record cath
ON b.ICU_VENT_ID = cath.catheter_record_id
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
;
CREATE INDEX idx_tmp_icu_qctag_vent_99_key ON tmp.tmp_icu_qctag_vent_99_final(ICU_VENT_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DELETE 
FROM public.ICU_QCTAG_VENT t
USING tmp.tmp_icu_qctag_vent_99_final f
WHERE
t.ICU_VENT_ID = f.ICU_VENT_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = COALESCE(f.HOSP_SCOPE_SOID,
     '1')
;
INSERT INTO public.ICU_QCTAG_VENT
(
ICU_VENT_ID,
ICU_PATIENT_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
VENT_START_AT,
VENT_END_AT,
VENT_DAYS,
VENT_TYPE_NO,
INTUBATION_TYPE_NO,
INVASIVE_FLAG,
EXTUBATION_AT,
REINTUBATION_AT,
UNPLANNED_EXTUB_FLAG,
REINTUB_48H_FLAG,
VAP_FLAG,
VENT_G30DEGREE_DAY_COUNT,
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
f.ICU_VENT_ID AS ICU_VENT_ID,
     -- ICU呼吸机使用记录ID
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
f.VENT_START_AT AS VENT_START_AT,
     -- 使用呼吸机开始时间
f.VENT_END_AT AS VENT_END_AT,
     -- 使用呼吸机结束时间
f.VENT_DAYS AS VENT_DAYS,
     -- 呼吸机使用天数
f.VENT_TYPE_NO AS VENT_TYPE_NO,
     -- 呼吸机类型
f.INTUBATION_TYPE_NO AS INTUBATION_TYPE_NO,
     -- 插管类型
f.INVASIVE_FLAG AS INVASIVE_FLAG,
     -- 有创机械通气标志
f.EXTUBATION_AT AS EXTUBATION_AT,
     -- 拔管时间
f.REINTUBATION_AT AS REINTUBATION_AT,
     -- 再插管时间
f.UNPLANNED_EXTUB_FLAG AS UNPLANNED_EXTUB_FLAG,
     -- 非计划拔管标志
f.REINTUB_48H_FLAG AS REINTUB_48H_FLAG,
     -- 拔管后48小时再插管标志
f.VAP_FLAG AS VAP_FLAG,
     -- VAP感染标志
f.VENT_G30DEGREE_DAY_COUNT AS VENT_G30DEGREE_DAY_COUNT,
     -- 使用呼吸机抬头大于30度天数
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
FROM tmp.tmp_icu_qctag_vent_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_99_final;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_05_vap;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_04_unplan;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_03_reintub;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_02_rank;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_01_base;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_main;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_00_enc;
```

