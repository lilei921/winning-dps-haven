# 作业: 医疗服务质量安全_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job503594143193753603 - INP_QCTAG_DX_TYPE_REC_60)

目标表：PUBLIC.INP_QCTAG_DX_TYPE_REC


```sql
-- ============================================================
-- INP_QCTAG_DX_TYPE_REC 医疗服务质量安全 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_DX_TYPE_REC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径依据: 01 质量指标核查协作医疗服务与年度改进目标ODS_SQL补全.xlsx
--           医疗服务能力与医院质量安全指标 第6行 收治病种数量（ICD-10四位亚目数量）
--           指标编码 MR_MRA_RCD_DRG_DCNT_ICD10_4DIGIT，产品编码 HSI03034660
-- 事实粒度: 一行一份最新有效病案首页的一条主要诊断记录
--           主键 INP_DX_TYPE_REC_ID = ods_win60.mahp_dmts_icd_diagnosis.mahp_dmts_icd_diagnosis_id
-- 说明: 病案首页按医院＋就诊ID取 MODIFIED_AT 倒序、MAHP_DMTS_ID 倒序的第一份有效首页（IS_DEL=0），
--       再取其 IS_DEL=0 且 DIAGNOSIS_TYPE_CODE=957005 的主要诊断记录；
--       病种编号按 ODS_SQL 口径规范化：UPPER(TRIM(DIAGNOSIS_NO)) 去点号，合法字母加三位数字起始取前四位为亚目。
--       病案来源由原患者住院诊断（inp_patient_enc_diagnosis）改为本行 ODS_SQL 指定的病案首页诊断。
--       受影响键按就诊范围回集全部病案首页，保证首页被新版本替代后旧首页的病种行仍可被清理。
-- 重生成: 2026-11-23 按《通用ETL抽取模板规则.md》重生成；
--         实际收治标志沿用本表既有口径（首次入病房时间非空为是），当前记录状态按元数据值域输出启用。
-- 校验: 静态结构校验通过；HOSPITAL_HDW_GA2604 事务内执行（未来水位空批、全量批、合成样例、
--       首页替换与诊断删除清理、幂等重跑）全部通过后回滚。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_00_changed;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_00_changed
(
encounter_id numeric,
hospital_soid numeric
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_00_changed
(
encounter_id,
hospital_soid
)
SELECT DISTINCT
ie.encounter_id AS encounter_id,
ie.hospital_soid AS hospital_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main m
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = m.mahp_dmts_id
AND d.hospital_soid = m.hospital_soid
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_00_key
ON tmp.tmp_inp_qctag_dx_type_rec_00_changed (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_00_key;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_00_key
(
INP_DX_TYPE_REC_ID varchar(64),
source_diagnosis_id numeric,
source_mahp_dmts_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
source_hospital_area_id numeric,
source_first_admitted_to_ward_at timestamp,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_00_key
(
INP_DX_TYPE_REC_ID,
source_diagnosis_id,
source_mahp_dmts_id,
source_encounter_id,
source_hospital_soid,
source_hospital_area_id,
source_first_admitted_to_ward_at,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(d.mahp_dmts_icd_diagnosis_id AS VARCHAR) AS INP_DX_TYPE_REC_ID,
d.mahp_dmts_icd_diagnosis_id AS source_diagnosis_id,
m.mahp_dmts_id AS source_mahp_dmts_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
ie.source_hospital_area_id AS source_hospital_area_id,
ie.first_admitted_to_ward_at AS source_first_admitted_to_ward_at,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_inp_qctag_dx_type_rec_00_changed c
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = c.encounter_id
AND ie.hospital_soid = c.hospital_soid
INNER JOIN ods_win60.mahp_dmts_main m
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = m.mahp_dmts_id
AND d.hospital_soid = m.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_00k_key
ON tmp.tmp_inp_qctag_dx_type_rec_00_key (INP_DX_TYPE_REC_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_00k_enc
ON tmp.tmp_inp_qctag_dx_type_rec_00_key (source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_main;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_main
(
INP_DX_TYPE_REC_ID varchar(64),
source_diagnosis_id numeric,
source_mahp_dmts_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
source_hospital_area_id numeric,
source_first_admitted_to_ward_at timestamp,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_main
(
INP_DX_TYPE_REC_ID,
source_diagnosis_id,
source_mahp_dmts_id,
source_encounter_id,
source_hospital_soid,
source_hospital_area_id,
source_first_admitted_to_ward_at,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
k.INP_DX_TYPE_REC_ID AS INP_DX_TYPE_REC_ID,
k.source_diagnosis_id AS source_diagnosis_id,
k.source_mahp_dmts_id AS source_mahp_dmts_id,
k.source_encounter_id AS source_encounter_id,
k.source_hospital_soid AS source_hospital_soid,
k.source_hospital_area_id AS source_hospital_area_id,
k.source_first_admitted_to_ward_at AS source_first_admitted_to_ward_at,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_inp_qctag_dx_type_rec_00_key k
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_main_key
ON tmp.tmp_inp_qctag_dx_type_rec_main (INP_DX_TYPE_REC_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_main_enc
ON tmp.tmp_inp_qctag_dx_type_rec_main (source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate
(
mahp_dmts_id numeric,
encounter_id numeric,
hospital_soid numeric,
rec_date timestamp,
home_modified_at timestamp
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate
(
mahp_dmts_id,
encounter_id,
hospital_soid,
rec_date,
home_modified_at
)
SELECT DISTINCT
m.mahp_dmts_id AS mahp_dmts_id,
m.encounter_id AS encounter_id,
m.hospital_soid AS hospital_soid,
COALESCE(m.discharged_at,
     m.discharged_date) AS rec_date,
m.modified_at AS home_modified_at
FROM tmp.tmp_inp_qctag_dx_type_rec_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON m.encounter_id = k.source_encounter_id
AND m.hospital_soid = k.source_hospital_soid
WHERE
m.is_del = 0
AND m.hospital_soid IS NOT NULL
AND m.encounter_id IS NOT NULL
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_01_key
ON tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_02_home_rank;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_02_home_rank
(
mahp_dmts_id numeric,
encounter_id numeric,
hospital_soid numeric,
rec_date timestamp,
home_rn bigint
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_02_home_rank
(
mahp_dmts_id,
encounter_id,
hospital_soid,
rec_date,
home_rn
)
SELECT
h.mahp_dmts_id AS mahp_dmts_id,
h.encounter_id AS encounter_id,
h.hospital_soid AS hospital_soid,
h.rec_date AS rec_date,
ROW_NUMBER() OVER (
PARTITION BY h.hospital_soid,
     h.encounter_id
ORDER BY h.home_modified_at DESC NULLS LAST,
     h.mahp_dmts_id DESC
) AS home_rn
FROM tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate h
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_03_home;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_03_home
(
mahp_dmts_id numeric,
encounter_id numeric,
hospital_soid numeric,
rec_date timestamp
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_03_home
(
mahp_dmts_id,
encounter_id,
hospital_soid,
rec_date
)
SELECT
r.mahp_dmts_id AS mahp_dmts_id,
r.encounter_id AS encounter_id,
r.hospital_soid AS hospital_soid,
r.rec_date AS rec_date
FROM tmp.tmp_inp_qctag_dx_type_rec_02_home_rank r
WHERE
r.home_rn = 1
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_03_key
ON tmp.tmp_inp_qctag_dx_type_rec_03_home (mahp_dmts_id,
     encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_04_dx;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_04_dx
(
INP_DX_TYPE_REC_ID varchar(64),
REC_DATE timestamp,
DX_TYPE_CODE varchar(64),
DX_TYPE_NO varchar(64),
DX_TYPE_NAME varchar(128),
DX_4DIGIT_NO varchar(64),
REAL_ADMIT_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
SOURCE_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_04_dx
(
INP_DX_TYPE_REC_ID,
REC_DATE,
DX_TYPE_CODE,
DX_TYPE_NO,
DX_TYPE_NAME,
DX_4DIGIT_NO,
REAL_ADMIT_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
SOURCE_TABLE_CREATED_AT
)
SELECT
k.INP_DX_TYPE_REC_ID AS INP_DX_TYPE_REC_ID,
h.rec_date AS REC_DATE,
UPPER(TRIM(d.diagnosis_no)) AS DX_TYPE_CODE,
REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[.]',
     '',
     'g') AS DX_TYPE_NO,
d.diagnosis_name AS DX_TYPE_NAME,
CASE
WHEN REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[.]',
     '',
     'g') ~ '^[A-Z][0-9]{3}'
THEN LEFT(REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[.]',
     '',
     'g'),
     4)
ELSE NULL
END AS DX_4DIGIT_NO,
CASE
WHEN k.source_first_admitted_to_ward_at IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS REAL_ADMIT_FLAG,
'1' AS CURRENT_STATUS,
CAST(k.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(k.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.SYS_SOID AS SYS_SOID,
CAST(d.is_del AS SMALLINT) AS IS_DEL,
COALESCE(d.created_at,
     d.lake_modified_at) AS CREATED_AT,
COALESCE(d.modified_at,
     d.lake_modified_at) AS MODIFIED_AT,
CAST(d.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_dx_type_rec_main k
INNER JOIN tmp.tmp_inp_qctag_dx_type_rec_03_home h
ON h.mahp_dmts_id = k.source_mahp_dmts_id
AND h.encounter_id = k.source_encounter_id
AND h.hospital_soid = k.source_hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_icd_diagnosis_id = k.source_diagnosis_id
AND d.mahp_dmts_id = k.source_mahp_dmts_id
AND d.hospital_soid = k.source_hospital_soid
WHERE
d.is_del = 0
AND CAST(d.diagnosis_type_code AS VARCHAR) = '957005'
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_99_final;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_99_final
(
INP_DX_TYPE_REC_ID varchar(64),
REC_DATE timestamp,
DX_TYPE_CODE varchar(64),
DX_TYPE_NO varchar(64),
DX_TYPE_NAME varchar(128),
DX_4DIGIT_NO varchar(64),
REAL_ADMIT_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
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
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_99_final
(
INP_DX_TYPE_REC_ID,
REC_DATE,
DX_TYPE_CODE,
DX_TYPE_NO,
DX_TYPE_NAME,
DX_4DIGIT_NO,
REAL_ADMIT_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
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
x.INP_DX_TYPE_REC_ID AS INP_DX_TYPE_REC_ID,
x.REC_DATE AS REC_DATE,
x.DX_TYPE_CODE AS DX_TYPE_CODE,
x.DX_TYPE_NO AS DX_TYPE_NO,
x.DX_TYPE_NAME AS DX_TYPE_NAME,
x.DX_4DIGIT_NO AS DX_4DIGIT_NO,
x.REAL_ADMIT_FLAG AS REAL_ADMIT_FLAG,
x.CURRENT_STATUS AS CURRENT_STATUS,
x.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
x.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
x.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
x.HOSPITAL_SOID AS HOSPITAL_SOID,
x.SYS_SOID AS SYS_SOID,
x.IS_DEL AS IS_DEL,
x.CREATED_AT AS CREATED_AT,
x.MODIFIED_AT AS MODIFIED_AT,
'ODS' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
x.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_dx_type_rec_04_dx x
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_99_key
ON tmp.tmp_inp_qctag_dx_type_rec_99_final (INP_DX_TYPE_REC_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DELETE 
FROM public.INP_QCTAG_DX_TYPE_REC t
USING tmp.tmp_inp_qctag_dx_type_rec_main m
WHERE
t.INP_DX_TYPE_REC_ID = m.INP_DX_TYPE_REC_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.INP_QCTAG_DX_TYPE_REC
(
INP_DX_TYPE_REC_ID,
REC_DATE,
DX_TYPE_CODE,
DX_TYPE_NO,
DX_TYPE_NAME,
DX_4DIGIT_NO,
REAL_ADMIT_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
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
f.INP_DX_TYPE_REC_ID AS INP_DX_TYPE_REC_ID,
     -- 住院病种快照记录ID
f.REC_DATE AS REC_DATE,
     -- 登记日期
f.DX_TYPE_CODE AS DX_TYPE_CODE,
     -- 病种代码
f.DX_TYPE_NO AS DX_TYPE_NO,
     -- 病种编号
f.DX_TYPE_NAME AS DX_TYPE_NAME,
     -- 病种名称
f.DX_4DIGIT_NO AS DX_4DIGIT_NO,
     -- ICD10四位亚目编码
f.REAL_ADMIT_FLAG AS REAL_ADMIT_FLAG,
     -- 实际收治标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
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
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_dx_type_rec_99_final f
;
COMMIT;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_99_final;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_04_dx;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_03_home;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_02_home_rank;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_main;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_00_key;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_00_changed;
```

