# 作业: 门诊管理_60 - SQL脚本

共 5 个子作业

## 子作业 1 (job501329769863309315 - CRV_QCTAG_RPT_60)

目标表：PUBLIC.CRV_QCTAG_RPT


```sql
DROP TABLE IF EXISTS tmp.tmp_crv_qctag_rpt_main;
CREATE TABLE tmp.tmp_crv_qctag_rpt_main
(
cv_report_id varchar(64),
report_no varchar(64),
sub_report_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_crv_qctag_rpt_main
(
cv_report_id,
report_no,
sub_report_no,
hosp_scope_soid,
hospital_soid,
sys_soid
)
SELECT DISTINCT
p.CV_REPORT_ID || '_' || p.LIS_CV_DETAIL_ID AS cv_report_id,
p.CV_REPORT_ID AS report_no,
p.LIS_CV_DETAIL_ID AS sub_report_no,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS hosp_scope_soid,
CAST(COALESCE(hos.id,
     org.id,
     '1') AS VARCHAR) AS hospital_soid,
'WIN60' AS sys_soid
FROM public.CV_DETAIL_LIS p
INNER JOIN public.CV_REPORT q
ON p.CV_REPORT_ID=q.CV_REPORT_ID and q.ENCOUNTER_TYPE_NO = '1'
LEFT JOIN public.basedata_organization hos
ON p.HOSPITAL_SOID = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON p.HOSPITAL_SOID = org.code
AND org.is_del = '0'
WHERE
p.modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_crv_qctag_rpt_main_key ON tmp.tmp_crv_qctag_rpt_main (cv_report_id,
     sys_soid,
     hosp_scope_soid);
DROP TABLE IF EXISTS tmp.tmp_crv_qctag_rpt_01_base;
CREATE TABLE tmp.tmp_crv_qctag_rpt_01_base
(
cv_report_id varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
encounter_id varchar(64),
person_id varchar(64),
full_name varchar(128),
gender_code varchar(64),
encounter_type_code varchar(64),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
critical_item_no varchar(64),
critical_item_name varchar(128),
critical_at timestamp,
notify_at timestamp,
treat_at timestamp,
notify_30min_hit smallint,
micro_hit smallint,
critical_type_no varchar(64),
current_status varchar(64),
created_at timestamp,
lake_modified_at timestamp,
is_del smallint
);
INSERT INTO tmp.tmp_crv_qctag_rpt_01_base
(
cv_report_id,
hosp_scope_soid,
hospital_soid,
sys_soid,
encounter_id,
person_id,
full_name,
gender_code,
encounter_type_code,
dept_id,
dept_no,
dept_name,
critical_item_no,
critical_item_name,
critical_at,
notify_at,
treat_at,
notify_30min_hit,
micro_hit,
critical_type_no,
current_status,
created_at,
lake_modified_at,
is_del
)
SELECT
m.cv_report_id AS cv_report_id,
m.hosp_scope_soid AS hosp_scope_soid,
m.hospital_soid AS hospital_soid,
m.sys_soid AS sys_soid,
p.ENCOUNTER_ID AS encounter_id,
p.person_id AS person_id,
per.full_name AS full_name,
per.gender_code   AS gender_code,
'138138'  AS encounter_type_code,
    --'门诊'
p.INPATIENT_DEPT_ID AS dept_id,
p.INPATIENT_DEPT_NO AS dept_no,
p.INPATIENT_DEPT_NAME AS dept_name,
COALESCE(q.LABTEST_INDEX_CODE,
     q.LABTEST_INDEX_NO) AS critical_item_no,
q.LABTEST_INDEX_NAME AS critical_item_name,
p.CV_REPORT_CREATED_AT AS critical_at,
p.CLI_ACCEPTED_AT AS notify_at,
p.CLI_ACCEPTED_AT AS treat_at,
CASE
WHEN p.CV_REPORT_CREATED_AT IS NOT NULL
AND COALESCE(p.CLI_ACCEPTED_AT,
     cvlog.ACTION_AT) IS NOT NULL
AND p.CV_REPORT_CREATED_AT >=  cvlog.ACTION_AT
AND p.CV_REPORT_CREATED_AT <=  cvlog.ACTION_AT  + INTERVAL '30 minutes'
THEN 1
ELSE 0
END AS notify_30min_hit,
CASE
WHEN COALESCE(q.LABTEST_INDEX_NAME,
     '') ~ '(微生物|培养|细菌|真菌)' 
THEN 1
ELSE 0
END AS micro_hit,
COALESCE(q.LABTEST_INDEX_CODE,
     q.LABTEST_INDEX_NO) AS critical_type_no,
COALESCE(cvlog.CV_ACTIVITY_CODE,
     '1') AS current_status,
p.CREATED_AT  AS created_at,
p.MODIFIED_AT AS lake_modified_at,
COALESCE(per.lake_del_flag,
     p.IS_DEL,
    0) AS is_del
-- reportno 与 subreportno 均可能为空，回连主临时表使用空安全等值，避免 NULL 关联丢行
FROM tmp.tmp_crv_qctag_rpt_main m
INNER JOIN public.CV_REPORT p
ON p.CV_REPORT_ID =m.report_no
INNER JOIN public.CV_DETAIL_LIS q
ON m.sub_report_no =q.LIS_CV_DETAIL_ID
INNER JOIN ods_win60.outpatient_encounter enc
ON p.encounter_id=cast(enc.encounter_id as varchar)
INNER JOIN ods_win60.person per
ON enc.person_id=per.person_id
LEFT JOIN  public.CV_REPORT_ACTION_LOG cvlog
ON p.CV_REPORT_ID=cast(cvlog.CV_REPORT_ID as varchar)
WHERE
p.ENCOUNTER_TYPE_NO = '1'
AND COALESCE(per.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_crv_qctag_rpt_01_key ON tmp.tmp_crv_qctag_rpt_01_base (cv_report_id,
     sys_soid,
     hosp_scope_soid);
DROP TABLE IF EXISTS tmp.tmp_crv_qctag_rpt_02_case;
CREATE TABLE tmp.tmp_crv_qctag_rpt_02_case
(
cv_report_id varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
encounter_id varchar(64),
person_id varchar(64),
full_name varchar(128),
gender_code varchar(64),
encounter_type_code varchar(64),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
critical_item_no varchar(64),
critical_item_name varchar(128),
critical_at timestamp,
notify_at timestamp,
treat_at timestamp,
notify_30min_hit smallint,
micro_hit smallint,
critical_type_no varchar(64),
current_status varchar(64),
created_at timestamp,
lake_modified_at timestamp,
is_del smallint
);
INSERT INTO tmp.tmp_crv_qctag_rpt_02_case
(
cv_report_id,
hosp_scope_soid,
hospital_soid,
sys_soid,
encounter_id,
person_id,
full_name,
gender_code,
encounter_type_code,
dept_id,
dept_no,
dept_name,
critical_item_no,
critical_item_name,
critical_at,
notify_at,
treat_at,
notify_30min_hit,
micro_hit,
critical_type_no,
current_status,
created_at,
lake_modified_at,
is_del
)
SELECT
b.cv_report_id AS cv_report_id,
b.hosp_scope_soid AS hosp_scope_soid,
MAX(b.hospital_soid) AS hospital_soid,
b.sys_soid AS sys_soid,
MAX(b.encounter_id) AS encounter_id,
MAX(b.person_id) AS person_id,
MAX(b.full_name) AS full_name,
MAX(b.gender_code) AS gender_code,
MAX(b.encounter_type_code) AS encounter_type_code,
MAX(b.dept_id) AS dept_id,
MAX(b.dept_no) AS dept_no,
MAX(b.dept_name) AS dept_name,
MAX(b.critical_item_no) AS critical_item_no,
MAX(b.critical_item_name) AS critical_item_name,
MIN(b.critical_at) AS critical_at,
MIN(b.notify_at) AS notify_at,
MIN(b.treat_at) AS treat_at,
MAX(b.notify_30min_hit) AS notify_30min_hit,
MAX(b.micro_hit) AS micro_hit,
MAX(b.critical_type_no) AS critical_type_no,
MAX(b.current_status) AS current_status,
MIN(b.created_at) AS created_at,
MAX(b.lake_modified_at) AS lake_modified_at,
MAX(b.is_del) AS is_del
FROM tmp.tmp_crv_qctag_rpt_01_base b
GROUP BY
b.cv_report_id,
b.hosp_scope_soid,
b.sys_soid
;
CREATE INDEX idx_tmp_crv_qctag_rpt_02_key ON tmp.tmp_crv_qctag_rpt_02_case (cv_report_id,
     sys_soid,
     hosp_scope_soid);
DROP TABLE IF EXISTS tmp.tmp_crv_qctag_rpt_99_final;
CREATE TABLE tmp.tmp_crv_qctag_rpt_99_final
(
cv_report_id varchar(64),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
inp_critical_flag varchar(8),
op_critical_flag varchar(8),
er_critical_flag varchar(8),
critical_item_no varchar(64),
critical_item_name varchar(128),
critical_at timestamp,
notify_at timestamp,
treat_at timestamp,
critical_rpt_cost_min numeric(9,
    2),
notify_30min_flag varchar(8),
critical_type_no varchar(64),
critical_type_name varchar(128),
lab_critical_flag varchar(8),
lab_critical_rpt_id varchar(64),
exam_critical_flag varchar(8),
exam_critical_rpt_id varchar(64),
micro_critical_flag varchar(8),
micro_critical_rpt_id varchar(64),
today_treat_flag varchar(8),
current_status varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_crv_qctag_rpt_99_final
(
cv_report_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
gender_code,
gender_no,
gender_name,
dept_id,
dept_no,
dept_name,
inp_critical_flag,
op_critical_flag,
er_critical_flag,
critical_item_no,
critical_item_name,
critical_at,
notify_at,
treat_at,
critical_rpt_cost_min,
notify_30min_flag,
critical_type_no,
critical_type_name,
lab_critical_flag,
lab_critical_rpt_id,
exam_critical_flag,
exam_critical_rpt_id,
micro_critical_flag,
micro_critical_rpt_id,
today_treat_flag,
current_status,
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
local_table_created_at
)
SELECT
c.cv_report_id AS CV_REPORT_ID,
     -- 危急值报告标识，reportno 加 subreportno
c.encounter_id AS ENCOUNTER_ID,
     -- 就诊标识，取 hospno 或申请单号
c.encounter_type_code AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码，按 97746 值域由病人类型名称换算
enc_vs.value_no AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码，取 value_set.value_no
enc_vs.value_desc AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称，取 value_set.value_desc
c.person_id AS PERSON_ID,
     -- 个人信息标识，取卡号或保管号
c.full_name AS FULL_NAME,
     -- 姓名
c.gender_code AS GENDER_CODE,
     -- 性别代码，按 12535 值域由 sexdesc 换算
gender_vs.value_no AS GENDER_NO,
     -- 性别编码，取 value_set.value_no
gender_vs.value_desc AS GENDER_NAME,
     -- 性别名称，取 value_set.value_desc
c.dept_id AS DEPT_ID,
     -- 科室标识
c.dept_no AS DEPT_NO,
     -- 科室编码
c.dept_name AS DEPT_NAME,
     -- 科室名称
'98176' AS INP_CRITICAL_FLAG,
     -- 住院患者危急值标志，本版口径仅覆盖门诊，恒为否
'98175' AS OP_CRITICAL_FLAG,
     -- 门诊患者危急值标志，行集即门诊危急值，恒为是
'98176' AS ER_CRITICAL_FLAG,
     -- 急诊患者危急值标志，本版口径不含急诊，恒为否
c.critical_item_no AS CRITICAL_ITEM_NO,
     -- 危急值项目编号，取 examcode
c.critical_item_name AS CRITICAL_ITEM_NAME,
     -- 危急值项目名称，取 examname
c.critical_at AS CRITICAL_AT,
     -- 危急值发现时间，取最早 COALESCE(firstchecktime,
     exectime)
c.notify_at AS NOTIFY_AT,
     -- 通报时间，取最早 calldate，无呼叫记录时为空
c.treat_at AS TREAT_AT,
     -- 危急值处置时间，取最早 handletime
ROUND((EXTRACT(EPOCH 
FROM (c.notify_at - c.critical_at)) / 60.0)::numeric,
     2) AS CRITICAL_RPT_COST_MIN,
     -- 危急值报告耗时分钟数，通报时间减发现时间
CASE
WHEN c.notify_30min_hit = 1 
THEN '98175'
ELSE '98176'
END AS NOTIFY_30MIN_FLAG,
     -- 危急值30分钟内通报完成标志，任一子报告达标即为是
c.critical_type_no AS CRITICAL_TYPE_NO,
     -- 危急值来源类型编码，取 subsyscode
CASE
WHEN c.critical_type_no = 'BIS' 
THEN '检验危急值-BIS'
ELSE 'LIS检验'
END AS CRITICAL_TYPE_NAME,
     -- 危急值来源类型名称
'98175' AS LAB_CRITICAL_FLAG,
     -- 检验危急值事件标志，源表即检验危急值，恒为是
c.cv_report_id AS LAB_CRITICAL_RPT_ID,
     -- 检验危急值报告标识
'98176' AS EXAM_CRITICAL_FLAG,
     -- 检查危急值事件标志，本版未纳入检查侧来源，恒为否
'NA' AS EXAM_CRITICAL_RPT_ID,
     -- 检查危急值报告标识，无检查侧来源时按 NA 占位
CASE
WHEN c.micro_hit = 1 
THEN '98175'
ELSE '98176'
END AS MICRO_CRITICAL_FLAG,
     -- 微生物危急值事件标志，按检验组或项目名称命中微生物关键词
CASE
WHEN c.micro_hit = 1 
THEN c.cv_report_id
ELSE 'NA'
END AS MICRO_CRITICAL_RPT_ID,
     -- 微生物危急值报告标识
CASE
WHEN c.treat_at IS NOT NULL
AND c.critical_at IS NOT NULL
AND CAST(c.treat_at AS DATE) = CAST(c.critical_at AS DATE)
THEN '98175'
ELSE '98176'
END AS TODAY_TREAT_FLAG,
     -- 当日处置标志，处置日与发现日同日为是
c.current_status AS CURRENT_STATUS,
     -- 当前记录状态，取源危急值状态，空值按启用
c.hosp_scope_soid AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID，取 basedata_organization.id
c.hospital_soid AS HOSPITAL_SOID,
     -- 医院SOID，取 basedata_organization.id
c.sys_soid AS SYS_SOID,
     -- 系统SOID
c.is_del AS IS_DEL,
     -- 逻辑删除
c.created_at AS CREATED_AT,
     -- 创建日期时间，按业务日期回退出结果时间与首检时间
c.lake_modified_at AS MODIFIED_AT,
     -- 最后修改日期时间，取源表 lake_modified_at
'DV_QT_PANIC_LIST' AS SYS_DATA_SOURCE,
     -- 数据来源标识
'0' AS IS_SYNC,
     -- 有效性标记
clock_timestamp() AS LOCAL_CREATED_AT,
     -- 本地记录创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
     -- 本地记录修改时间
TO_CHAR(c.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
     -- 原表记录更新时间
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地记录更新时间
FROM tmp.tmp_crv_qctag_rpt_02_case c
LEFT JOIN public.value_set enc_vs
ON CAST(c.encounter_type_code AS VARCHAR) = enc_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(c.gender_code AS VARCHAR) = gender_vs.value_id
;
DELETE 
FROM public.CRV_QCTAG_RPT t
USING tmp.tmp_crv_qctag_rpt_main m
WHERE
t.CV_REPORT_ID = m.cv_report_id
AND t.SYS_SOID = m.sys_soid
AND t.HOSP_SCOPE_SOID = m.hosp_scope_soid
;
INSERT INTO public.CRV_QCTAG_RPT
(
CV_REPORT_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
INP_CRITICAL_FLAG,
OP_CRITICAL_FLAG,
ER_CRITICAL_FLAG,
CRITICAL_ITEM_NO,
CRITICAL_ITEM_NAME,
CRITICAL_AT,
NOTIFY_AT,
TREAT_AT,
CRITICAL_RPT_COST_MIN,
NOTIFY_30MIN_FLAG,
CRITICAL_TYPE_NO,
CRITICAL_TYPE_NAME,
LAB_CRITICAL_FLAG,
LAB_CRITICAL_RPT_ID,
EXAM_CRITICAL_FLAG,
EXAM_CRITICAL_RPT_ID,
MICRO_CRITICAL_FLAG,
MICRO_CRITICAL_RPT_ID,
TODAY_TREAT_FLAG,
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
f.CV_REPORT_ID AS CV_REPORT_ID,
f.ENCOUNTER_ID AS ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
f.PERSON_ID AS PERSON_ID,
f.FULL_NAME AS FULL_NAME,
f.GENDER_CODE AS GENDER_CODE,
f.GENDER_NO AS GENDER_NO,
f.GENDER_NAME AS GENDER_NAME,
f.DEPT_ID AS DEPT_ID,
f.DEPT_NO AS DEPT_NO,
f.DEPT_NAME AS DEPT_NAME,
f.INP_CRITICAL_FLAG AS INP_CRITICAL_FLAG,
f.OP_CRITICAL_FLAG AS OP_CRITICAL_FLAG,
f.ER_CRITICAL_FLAG AS ER_CRITICAL_FLAG,
f.CRITICAL_ITEM_NO AS CRITICAL_ITEM_NO,
f.CRITICAL_ITEM_NAME AS CRITICAL_ITEM_NAME,
f.CRITICAL_AT AS CRITICAL_AT,
f.NOTIFY_AT AS NOTIFY_AT,
f.TREAT_AT AS TREAT_AT,
f.CRITICAL_RPT_COST_MIN AS CRITICAL_RPT_COST_MIN,
f.NOTIFY_30MIN_FLAG AS NOTIFY_30MIN_FLAG,
f.CRITICAL_TYPE_NO AS CRITICAL_TYPE_NO,
f.CRITICAL_TYPE_NAME AS CRITICAL_TYPE_NAME,
f.LAB_CRITICAL_FLAG AS LAB_CRITICAL_FLAG,
f.LAB_CRITICAL_RPT_ID AS LAB_CRITICAL_RPT_ID,
f.EXAM_CRITICAL_FLAG AS EXAM_CRITICAL_FLAG,
f.EXAM_CRITICAL_RPT_ID AS EXAM_CRITICAL_RPT_ID,
f.MICRO_CRITICAL_FLAG AS MICRO_CRITICAL_FLAG,
f.MICRO_CRITICAL_RPT_ID AS MICRO_CRITICAL_RPT_ID,
f.TODAY_TREAT_FLAG AS TODAY_TREAT_FLAG,
f.CURRENT_STATUS AS CURRENT_STATUS,
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
f.HOSPITAL_SOID AS HOSPITAL_SOID,
f.SYS_SOID AS SYS_SOID,
f.IS_DEL AS IS_DEL,
f.CREATED_AT AS CREATED_AT,
f.MODIFIED_AT AS MODIFIED_AT,
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
f.IS_SYNC AS IS_SYNC,
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_crv_qctag_rpt_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_crv_qctag_rpt_99_final;
DROP TABLE IF EXISTS tmp.tmp_crv_qctag_rpt_02_case;
DROP TABLE IF EXISTS tmp.tmp_crv_qctag_rpt_01_base;
DROP TABLE IF EXISTS tmp.tmp_crv_qctag_rpt_main;
```

## 子作业 2 (job501350327724271619 - OUTP_QCTAG_CHEMO_REC_60)

目标表：PUBLIC.OUTP_QCTAG_CHEMO_REC


```sql
-- 验证范围：实库逐语句EXPLAIN通过；未执行目标表写入。
-- 数据限制：抽样100条HDW检验报告，患者ID/病历号未匹配本库Win60患者；投产前需核对跨来源患者映射。
-- 2026-12-01 医技来源替换；目标字段及其他业务域逻辑沿用原脚本。
BEGIN;
-- ============================================================
-- OUTP_QCTAG_CHEMO_REC 门诊管理专业 HDW 抽取脚本
-- 目标表: public.OUTP_QCTAG_CHEMO_REC
-- 来源: 非医技业务维持原来源；检验使用 public.medtech_lis_report / medtech_lis_report_result。
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径: ODS_SQL 来自 01 质量指标核查协作_门诊管理ODS_SQL补全.xlsx
--       门诊管理!U15 记录完整（CHEMO_CMP_FLAG）
--       门诊管理!U16 化疗就诊人次分母（CHEMO_FLAG）
--       门诊管理!U18 严重不良反应（CHEMO_SAE_FLAG）
--       门诊管理!U21 静脉治疗相关不良事件（IV_ADR_FLAG）
--       门诊管理!U22 静脉治疗分母（IV_TREATMENT_FLAG）
-- ============================================================
-- AERS 事件按门诊号（mzh）回连就诊时，win60 就诊主键为 numeric、AERS 门诊号为 varchar。
-- 为满足关联条件只用原始字段比较的约束，先行生成键规范化预表，供主临时表捕获 AERS 增量。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_00_aers_key;
CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_00_aers_key
(
MZH_TEXT varchar(64),
MZH_NUM numeric(19,
    0),
PATID varchar(64)
);
INSERT INTO tmp.tmp_outp_qctag_chemo_rec_00_aers_key
(
MZH_TEXT,
MZH_NUM,
PATID
)
SELECT DISTINCT
CAST(ev.mzh AS VARCHAR(64)) AS MZH_TEXT,
CASE
WHEN ev.mzh ~ '^[0-9]+$' 
THEN CAST(ev.mzh AS NUMERIC(19,
    0))
END AS MZH_NUM,
ev.patid AS PATID
FROM ods_blsj.aers_event ev
WHERE
ev.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ev.mzh AS VARCHAR(64)) AS MZH_TEXT,
CASE
WHEN ev.mzh ~ '^[0-9]+$' 
THEN CAST(ev.mzh AS NUMERIC(19,
    0))
END AS MZH_NUM,
ev.patid AS PATID
FROM ods_blsj.aers_blfy_yp adr
INNER JOIN ods_blsj.aers_event ev
ON adr.eventid = ev.id
WHERE
adr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ev.mzh AS VARCHAR(64)) AS MZH_TEXT,
CASE
WHEN ev.mzh ~ '^[0-9]+$' 
THEN CAST(ev.mzh AS NUMERIC(19,
    0))
END AS MZH_NUM,
ev.patid AS PATID
FROM ods_blsj.aers_ywbl_hl_sy sy
INNER JOIN ods_blsj.aers_event ev
ON sy.eventid = ev.id
WHERE
sy.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ev.mzh AS VARCHAR(64)) AS MZH_TEXT,
CASE
WHEN ev.mzh ~ '^[0-9]+$' 
THEN CAST(ev.mzh AS NUMERIC(19,
    0))
END AS MZH_NUM,
ev.patid AS PATID
FROM ods_blsj.aers_blfy_sx sx
INNER JOIN ods_blsj.aers_event ev
ON sx.eventid = ev.id
WHERE
sx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_00_aers_key_1 ON tmp.tmp_outp_qctag_chemo_rec_00_aers_key
(
MZH_NUM
);
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_00_aers_key_2 ON tmp.tmp_outp_qctag_chemo_rec_00_aers_key
(
MZH_TEXT
);
-- 主临时表：只保存目标主键（就诊、机构、系统），并保留就诊数值键用于与 win60 源表直接比较。
-- 增量分段均不超过 4 张 ODS 业务表。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_main;
CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_main
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric(19,
    0),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_outp_qctag_chemo_rec_main
(
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
enc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
INNER JOIN ods_win60.outpatient_record rec
ON enc.encounter_id = rec.encounter_id
AND enc.hospital_soid = rec.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
rec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
INNER JOIN ods_win60.clinical_order_item item
ON enc.encounter_id = item.encounter_id
AND enc.hospital_soid = item.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
INNER JOIN ods_win60.clinical_order ord
ON enc.encounter_id = ord.encounter_id
AND enc.hospital_soid = ord.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ord.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
INNER JOIN ods_win60.person pm
ON enc.person_id = pm.person_id
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
pm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
INNER JOIN ods_win60.person pm
ON enc.person_id = pm.person_id
-- HDW 的 person_id 为患者标识；原 patientid 的门诊号分支改由 mrn 对应。
INNER JOIN public.medtech_lis_report lst
ON (lst.person_id = CAST(enc.person_id AS VARCHAR(64))
OR lst.mrn = pm.person_no 
OR lst.mrn = pm.omrn)
LEFT JOIN public.medtech_lis_report_result res
ON res.medtech_rpt_id = lst.medtech_rpt_id
AND res.hospital_soid = lst.hospital_soid
AND res.sys_soid = lst.sys_soid
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
GREATEST(lst.local_modified_at,
     lst.modified_at,
     lst.created_at) >= ${QCTAG_INCREMENT_TIME}
OR GREATEST(res.local_modified_at,
     res.modified_at,
     res.created_at) >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
INNER JOIN ods_sf.p_visit_record vr
ON vr.biz_patid = enc.person_id
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
INNER JOIN tmp.tmp_outp_qctag_chemo_rec_00_aers_key aek
ON aek.MZH_NUM = enc.encounter_id
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
enc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_main_key ON tmp.tmp_outp_qctag_chemo_rec_main
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- 门诊就诊基础信息：人员、就诊类型、性别、科室、医生、机构与院区。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_01_enc;
CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_01_enc
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric(19,
    0),
PERSON_ID_NUM numeric(19,
    0),
PERSON_ID_TEXT varchar(64),
HOSPITAL_SOID_NUM numeric(19,
    0),
encounter_type_code varchar(64),
ENCOUNTER_TYPE_NO_TEXT varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PATIENT_NAME varchar(128),
REC_FULL_NAME varchar(256),
BIRTH_DATE timestamp,
gender_code varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
RECORD_AT timestamp,
VISIT_AT timestamp,
VISIT_DATE date,
DEPT_ID varchar(64),
DEPT_NO varchar(64),
DEPT_NAME varchar(256),
DOCTOR_ID varchar(64),
DOCTOR_NO varchar(64),
DOCTOR_NAME varchar(128),
CURRENT_STATUS varchar(128),
HOSPITAL_AREA_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_outp_qctag_chemo_rec_01_enc
(
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
PERSON_ID_NUM,
PERSON_ID_TEXT,
HOSPITAL_SOID_NUM,
encounter_type_code,
ENCOUNTER_TYPE_NO_TEXT,
ENCOUNTER_TYPE_NAME,
PATIENT_NAME,
REC_FULL_NAME,
BIRTH_DATE,
gender_code,
GENDER_NO,
GENDER_NAME,
RECORD_AT,
VISIT_AT,
VISIT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
DOCTOR_ID,
DOCTOR_NO,
DOCTOR_NAME,
CURRENT_STATUS,
HOSPITAL_AREA_SOID,
HOSP_SCOPE_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
enc.person_id AS PERSON_ID_NUM,
CAST(enc.person_id AS VARCHAR(64)) AS PERSON_ID_TEXT,
enc.hospital_soid AS HOSPITAL_SOID_NUM,
CAST(enc.encounter_type_code AS VARCHAR(64)) AS encounter_type_code,
COALESCE(et.value_no,
     CAST(enc.encounter_type_code AS VARCHAR(64))) AS ENCOUNTER_TYPE_NO_TEXT,
COALESCE(et.value_desc,
     CAST(enc.encounter_type_code AS VARCHAR(64))) AS ENCOUNTER_TYPE_NAME,
enc.patient_name AS PATIENT_NAME,
rec.full_name AS REC_FULL_NAME,
rec.birth_date AS BIRTH_DATE,
CAST(rec.gender_code AS VARCHAR(64)) AS gender_code,
gvs.value_no AS GENDER_NO,
gvs.value_desc AS GENDER_NAME,
COALESCE(
enc.visited_at,
enc.first_visited_at,
enc.scheduled_at,
enc.created_at
) AS RECORD_AT,
COALESCE(
enc.visited_at,
enc.first_visited_at,
enc.scheduled_at,
enc.created_at
) AS VISIT_AT,
CAST(
COALESCE(
enc.visited_at,
enc.first_visited_at,
enc.scheduled_at,
enc.created_at
) AS DATE
) AS VISIT_DATE,
COALESCE(
CAST(enc.first_visited_dept_id AS VARCHAR(64)),
CAST(enc.visited_dept_id AS VARCHAR(64)),
CAST(enc.enc_dept_id AS VARCHAR(64)),
'NA'
) AS DEPT_ID,
COALESCE(
enc.first_visited_dept_no,
enc.visited_dept_no,
enc.enc_dept_no,
'NA'
) AS DEPT_NO,
COALESCE(
enc.first_visited_dept_name,
enc.visited_dept_name,
enc.enc_dept_name,
'NA'
) AS DEPT_NAME,
COALESCE(
CAST(enc.first_visited_doctor_id AS VARCHAR(64)),
CAST(enc.visited_doctor_id AS VARCHAR(64)),
CAST(enc.scheduled_doctor_id AS VARCHAR(64)),
CAST(enc.shift_doctor_id AS VARCHAR(64)),
'NA'
) AS DOCTOR_ID,
COALESCE(
enc.first_visited_doctor_no,
enc.visited_doctor_no,
enc.scheduled_doctor_no,
enc.shift_doctor_no,
'NA'
) AS DOCTOR_NO,
COALESCE(
enc.first_visited_doctor_name,
enc.visited_doctor_name,
enc.scheduled_doctor_name,
enc.shift_doctor_name,
'NA'
) AS DOCTOR_NAME,
COALESCE(enc.encounter_status_des,
     'NA') AS CURRENT_STATUS,
CAST(
COALESCE(
hos.id,
org.id,
'1'
) AS VARCHAR(64)
) AS HOSPITAL_AREA_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
CAST(COALESCE(enc.is_del,
     0) AS smallint) AS IS_DEL,
COALESCE(enc.created_at,
     enc.modified_at,
     clock_timestamp()) AS CREATED_AT,
COALESCE(enc.modified_at,
     enc.created_at,
     clock_timestamp()) AS MODIFIED_AT,
enc.lake_modified_at AS LAKE_MODIFIED_AT
FROM tmp.tmp_outp_qctag_chemo_rec_main m
INNER JOIN ods_win60.outpatient_encounter enc
ON m.ENCOUNTER_ID_NUM = enc.encounter_id
LEFT JOIN ods_win60.outpatient_record rec
ON enc.encounter_id = rec.encounter_id
AND enc.hospital_soid = rec.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(enc.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
LEFT JOIN public.value_set et
ON CAST(enc.encounter_type_code AS VARCHAR) = et.value_id
LEFT JOIN public.value_set gvs
ON CAST(rec.gender_code AS VARCHAR) = gvs.value_id
WHERE
enc.is_del = 0
AND (
enc.lake_del_flag = 0
OR enc.lake_del_flag IS NULL
)
AND (
rec.lake_del_flag = 0
OR rec.lake_del_flag IS NULL
)
AND enc.encounter_type_code IN (138138,
     399624566)
AND COALESCE(enc.encounter_status,
     0) <> 152679
;
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_01_enc_1 ON tmp.tmp_outp_qctag_chemo_rec_01_enc
(
ENCOUNTER_ID
);
-- 患者主索引：供跨域检验报告按 person_no 或 omrn 回连。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_02_pat;
CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_02_pat
(
ENCOUNTER_ID varchar(64),
PERSON_ID_NUM numeric(19,
    0),
PERSON_NO varchar(64),
OMRN varchar(64)
);
INSERT INTO tmp.tmp_outp_qctag_chemo_rec_02_pat
(
ENCOUNTER_ID,
PERSON_ID_NUM,
PERSON_NO,
OMRN
)
SELECT DISTINCT
e.ENCOUNTER_ID AS ENCOUNTER_ID,
e.PERSON_ID_NUM AS PERSON_ID_NUM,
pm.person_no AS PERSON_NO,
pm.omrn AS OMRN
FROM tmp.tmp_outp_qctag_chemo_rec_main m
INNER JOIN tmp.tmp_outp_qctag_chemo_rec_01_enc e
ON m.ENCOUNTER_ID = e.ENCOUNTER_ID
LEFT JOIN ods_win60.person pm
ON pm.person_id = e.PERSON_ID_NUM
AND pm.is_del = 0
AND pm.lake_del_flag IS NOT DISTINCT 
FROM 0
;
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_02_pat_1 ON tmp.tmp_outp_qctag_chemo_rec_02_pat
(
ENCOUNTER_ID,
PERSON_ID_NUM
);
-- 化疗医嘱明细：显式拼接医嘱文本，供 TNM 分期、化疗方案、化疗反应判定复用。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_03_ord_text;
CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_03_ord_text
(
ENCOUNTER_ID varchar(64),
CLI_ORDER_ITEM_ID numeric(19,
    0),
CHEMO_DRUG_FLAG numeric(19,
    0),
ORDER_TEXT varchar(2048)
);
INSERT INTO tmp.tmp_outp_qctag_chemo_rec_03_ord_text
(
ENCOUNTER_ID,
CLI_ORDER_ITEM_ID,
CHEMO_DRUG_FLAG,
ORDER_TEXT
)
SELECT DISTINCT
e.ENCOUNTER_ID AS ENCOUNTER_ID,
it.cli_order_item_id AS CLI_ORDER_ITEM_ID,
it.chemotherapy_drug_flag AS CHEMO_DRUG_FLAG,
LEFT(
concat_ws(
' ',
it.cs_name,
it.cli_order_item_content,
it.cs_set_name,
it.advice,
ord.clinical_notes,
CAST(ord.dosage_route_code AS VARCHAR(64))
),
2048
) AS ORDER_TEXT
FROM tmp.tmp_outp_qctag_chemo_rec_main m
INNER JOIN tmp.tmp_outp_qctag_chemo_rec_01_enc e
ON m.ENCOUNTER_ID = e.ENCOUNTER_ID
INNER JOIN ods_win60.clinical_order_item it
ON it.encounter_id = e.ENCOUNTER_ID_NUM
AND it.hospital_soid = e.HOSPITAL_SOID_NUM
LEFT JOIN ods_win60.clinical_order ord
ON ord.cli_order_id = it.cli_order_id
AND ord.hospital_soid = it.hospital_soid
AND ord.lake_del_flag IS NOT DISTINCT 
FROM 0
WHERE
it.is_del = 0
AND (
it.lake_del_flag = 0
OR it.lake_del_flag IS NULL
)
;
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_03_ord_text_1 ON tmp.tmp_outp_qctag_chemo_rec_03_ord_text
(
ENCOUNTER_ID
);
-- 化疗医嘱要素汇总：化疗医嘱、TNM 分期、化疗方案、化疗反应。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_04_ord;
CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_04_ord
(
ENCOUNTER_ID varchar(64),
CHEMO_CNT numeric(19,
    0),
TNM_CNT numeric(19,
    0),
REACTION_CNT numeric(19,
    0),
REGIMEN_TEXT varchar(1024),
REACTION_TEXT varchar(1024)
);
INSERT INTO tmp.tmp_outp_qctag_chemo_rec_04_ord
(
ENCOUNTER_ID,
CHEMO_CNT,
TNM_CNT,
REACTION_CNT,
REGIMEN_TEXT,
REACTION_TEXT
)
SELECT
t.ENCOUNTER_ID AS ENCOUNTER_ID,
COUNT(*) FILTER (
WHERE
COALESCE(t.CHEMO_DRUG_FLAG,
     0) = 98175
OR t.ORDER_TEXT ~* '(抗肿瘤化学药物配置)'
) AS CHEMO_CNT,
COUNT(*) FILTER (
WHERE
t.ORDER_TEXT ~* '(TNM|分期)'
) AS TNM_CNT,
COUNT(*) FILTER (
WHERE
t.ORDER_TEXT ~* '(反应|不良|毒性)'
) AS REACTION_CNT,
MAX(LEFT(t.ORDER_TEXT,
     1024)) FILTER (
WHERE
COALESCE(t.CHEMO_DRUG_FLAG,
     0) = 98175
OR t.ORDER_TEXT ~* '(抗肿瘤化学药物配置)'
) AS REGIMEN_TEXT,
MAX(LEFT(t.ORDER_TEXT,
     1024)) FILTER (
WHERE
t.ORDER_TEXT ~* '(反应|不良|毒性)'
) AS REACTION_TEXT
FROM tmp.tmp_outp_qctag_chemo_rec_03_ord_text t
GROUP BY
t.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_04_ord_1 ON tmp.tmp_outp_qctag_chemo_rec_04_ord
(
ENCOUNTER_ID
);
-- 辅助检验检查：就诊前7天至后30天（不含终点）；按HDW报告标识去重，有结果才计数。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_05_lis;
CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_05_lis
(
ENCOUNTER_ID varchar(64),
LIS_REPORT_CNT numeric(19,
    0),
LIS_LAST_REPORT_AT timestamp
);
INSERT INTO tmp.tmp_outp_qctag_chemo_rec_05_lis
(
ENCOUNTER_ID,
LIS_REPORT_CNT,
LIS_LAST_REPORT_AT
)
SELECT
e.ENCOUNTER_ID AS ENCOUNTER_ID,
COUNT(DISTINCT lst.medtech_rpt_id) FILTER (
WHERE
res.labtest_result IS NOT NULL
) AS LIS_REPORT_CNT,
MAX(lst.report_at) AS LIS_LAST_REPORT_AT
FROM tmp.tmp_outp_qctag_chemo_rec_main m
INNER JOIN tmp.tmp_outp_qctag_chemo_rec_01_enc e
ON m.ENCOUNTER_ID = e.ENCOUNTER_ID
LEFT JOIN tmp.tmp_outp_qctag_chemo_rec_02_pat pm
ON pm.ENCOUNTER_ID = e.ENCOUNTER_ID
AND pm.PERSON_ID_NUM = e.PERSON_ID_NUM
INNER JOIN public.medtech_lis_report lst
ON (lst.person_id = e.PERSON_ID_TEXT
OR lst.mrn = pm.PERSON_NO 
OR lst.mrn = pm.OMRN)
LEFT JOIN public.medtech_lis_report_result res
ON res.medtech_rpt_id = lst.medtech_rpt_id
AND res.hospital_soid = lst.hospital_soid
AND res.sys_soid = lst.sys_soid
AND res.is_del IS NOT DISTINCT 
FROM 0
WHERE
(
lst.is_del = 0
OR lst.is_del IS NULL
)
AND lst.report_at IS NOT NULL
AND lst.report_at >= e.VISIT_AT - INTERVAL '7 day'
AND lst.report_at < e.VISIT_AT + INTERVAL '30 day'
GROUP BY
e.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_05_lis_1 ON tmp.tmp_outp_qctag_chemo_rec_05_lis
(
ENCOUNTER_ID
);
-- 随访建议：就诊日至 +30 天内存在随访记录。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_06_fu;
CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_06_fu
(
ENCOUNTER_ID varchar(64),
FU_CNT numeric(19,
    0),
LAST_FU_DATE date
);
INSERT INTO tmp.tmp_outp_qctag_chemo_rec_06_fu
(
ENCOUNTER_ID,
FU_CNT,
LAST_FU_DATE
)
SELECT
e.ENCOUNTER_ID AS ENCOUNTER_ID,
COUNT(*) AS FU_CNT,
MAX(vr.visit_date) AS LAST_FU_DATE
FROM tmp.tmp_outp_qctag_chemo_rec_main m
INNER JOIN tmp.tmp_outp_qctag_chemo_rec_01_enc e
ON m.ENCOUNTER_ID = e.ENCOUNTER_ID
INNER JOIN ods_sf.p_visit_record vr
ON vr.biz_patid = e.PERSON_ID_NUM
AND vr.is_delete IS NOT DISTINCT 
FROM 0
AND vr.lake_del_flag IS NOT DISTINCT 
FROM 0
WHERE
vr.visit_date >= e.VISIT_DATE
AND vr.visit_date <= e.VISIT_DATE + 30
GROUP BY
e.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_06_fu_1 ON tmp.tmp_outp_qctag_chemo_rec_06_fu
(
ENCOUNTER_ID
);
-- 化疗严重不良反应：门诊号或患者号关联，就诊日起 +30 天内、存在药品不良反应明细的事件。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_07_sae;
CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_07_sae
(
ENCOUNTER_ID varchar(64),
SAE_CNT numeric(19,
    0),
ADR_REL_CNT numeric(19,
    0),
ADR_GRADE numeric(6,
    0)
);
INSERT INTO tmp.tmp_outp_qctag_chemo_rec_07_sae
(
ENCOUNTER_ID,
SAE_CNT,
ADR_REL_CNT,
ADR_GRADE
)
SELECT
e.ENCOUNTER_ID AS ENCOUNTER_ID,
COUNT(*) FILTER (
WHERE
ev.blsjdj IN ('1',
     '2')
) AS SAE_CNT,
COUNT(*) AS ADR_REL_CNT,
MAX(
CASE
WHEN ev.blsjdj IN ('1',
     '2') 
THEN CAST(ev.blsjdj AS NUMERIC(6,
    0))
END
) AS ADR_GRADE
FROM tmp.tmp_outp_qctag_chemo_rec_main m
INNER JOIN tmp.tmp_outp_qctag_chemo_rec_01_enc e
ON m.ENCOUNTER_ID = e.ENCOUNTER_ID
INNER JOIN ods_blsj.aers_event ev
ON (
ev.mzh = e.ENCOUNTER_ID
OR ev.patid = e.PERSON_ID_TEXT
)
AND ev.lake_del_flag IS NOT DISTINCT 
FROM 0
INNER JOIN ods_blsj.aers_blfy_yp adr
ON adr.eventid = ev.id
AND adr.lake_del_flag IS NOT DISTINCT 
FROM 0
WHERE
(
CASE
WHEN ev.fsrq ~ '^\d{4}-\d{2}-\d{2}' 
THEN CAST(SUBSTRING(ev.fsrq 
FROM 1 FOR 10) AS DATE)
END
) >= e.VISIT_DATE
AND (
CASE
WHEN ev.fsrq ~ '^\d{4}-\d{2}-\d{2}' 
THEN CAST(SUBSTRING(ev.fsrq 
FROM 1 FOR 10) AS DATE)
END
) <= e.VISIT_DATE + 30
GROUP BY
e.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_07_sae_1 ON tmp.tmp_outp_qctag_chemo_rec_07_sae
(
ENCOUNTER_ID
);
-- 静脉治疗相关不良事件：药物外渗或 INS 静脉炎分级大于等于 2 级，排除输血相关事件。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_08_ivae;
CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_08_ivae
(
ENCOUNTER_ID varchar(64),
IV_ADR_CNT numeric(19,
    0),
PHLEBITIS_GRADE varchar(32),
IV_ADR_TYPE_NAME varchar(64)
);
INSERT INTO tmp.tmp_outp_qctag_chemo_rec_08_ivae
(
ENCOUNTER_ID,
IV_ADR_CNT,
PHLEBITIS_GRADE,
IV_ADR_TYPE_NAME
)
SELECT
e.ENCOUNTER_ID AS ENCOUNTER_ID,
COUNT(*) AS IV_ADR_CNT,
MAX(
CASE
WHEN sy.jmyjb ~ '^[0-9]+$' 
THEN sy.jmyjb
END
) AS PHLEBITIS_GRADE,
CASE
WHEN MAX(
CASE
WHEN NULLIF(TRIM(sy.bfz),
     '') IS NOT NULL 
THEN 1
ELSE 0
END
) = 1
AND MAX(
CASE
WHEN sy.jmyjb ~ '^[0-9]+$'
AND CAST(sy.jmyjb AS NUMERIC) >= 2 
THEN 1
ELSE 0
END
) = 1 
THEN '药物外渗及静脉炎'
WHEN MAX(
CASE
WHEN NULLIF(TRIM(sy.bfz),
     '') IS NOT NULL 
THEN 1
ELSE 0
END
) = 1 
THEN '药物外渗'
WHEN MAX(
CASE
WHEN sy.jmyjb ~ '^[0-9]+$'
AND CAST(sy.jmyjb AS NUMERIC) >= 2 
THEN 1
ELSE 0
END
) = 1 
THEN '静脉炎'
ELSE 'NA'
END AS IV_ADR_TYPE_NAME
FROM tmp.tmp_outp_qctag_chemo_rec_main m
INNER JOIN tmp.tmp_outp_qctag_chemo_rec_01_enc e
ON m.ENCOUNTER_ID = e.ENCOUNTER_ID
INNER JOIN ods_blsj.aers_event ev
ON (
ev.mzh = e.ENCOUNTER_ID
OR ev.patid = e.PERSON_ID_TEXT
)
AND ev.lake_del_flag IS NOT DISTINCT 
FROM 0
INNER JOIN ods_blsj.aers_ywbl_hl_sy sy
ON sy.eventid = ev.id
AND sy.lake_del_flag IS NOT DISTINCT 
FROM 0
LEFT JOIN ods_blsj.aers_blfy_sx sx
ON sx.eventid = ev.id
AND sx.lake_del_flag IS NOT DISTINCT 
FROM 0
WHERE
sx.eventid IS NULL
AND (
ev.mzh = e.ENCOUNTER_ID
OR ev.patid = e.PERSON_ID_TEXT
)
AND (
(
sy.jmyjb ~ '^[0-9]+$'
AND CAST(sy.jmyjb AS NUMERIC) >= 2
)
OR NULLIF(TRIM(sy.bfz),
     '') IS NOT NULL
)
AND (
CASE
WHEN ev.fsrq ~ '^\d{4}-\d{2}-\d{2}' 
THEN CAST(SUBSTRING(ev.fsrq 
FROM 1 FOR 10) AS DATE)
END
) >= e.VISIT_DATE
AND (
CASE
WHEN ev.fsrq ~ '^\d{4}-\d{2}-\d{2}' 
THEN CAST(SUBSTRING(ev.fsrq 
FROM 1 FOR 10) AS DATE)
END
) <= e.VISIT_DATE + 7
GROUP BY
e.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_08_ivae_1 ON tmp.tmp_outp_qctag_chemo_rec_08_ivae
(
ENCOUNTER_ID
);
-- 业务结果临时表：按门诊化疗就诊粒度组装目标字段。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_final;
CREATE TABLE tmp.tmp_outp_qctag_chemo_rec_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
RECORD_AT timestamp,
VISIT_AT timestamp,
DEPT_ID varchar(64),
DEPT_NO varchar(64),
DEPT_NAME varchar(256),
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
INSERT INTO tmp.tmp_outp_qctag_chemo_rec_final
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
SELECT
b.ENCOUNTER_ID AS ENCOUNTER_ID,
b.encounter_type_code AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO_TEXT AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID_TEXT AS PERSON_ID,
COALESCE(b.REC_FULL_NAME,
     b.PATIENT_NAME,
     'NA') AS FULL_NAME,
CAST(b.BIRTH_DATE AS DATE) AS BIRTH_DATE,
b.gender_code AS GENDER_CODE,
COALESCE(b.GENDER_NO,
     b.gender_code,
     'NA') AS GENDER_NO,
COALESCE(b.GENDER_NAME,
     b.gender_code,
     'NA') AS GENDER_NAME,
b.RECORD_AT AS RECORD_AT,
b.VISIT_AT AS VISIT_AT,
b.DEPT_ID AS DEPT_ID,
b.DEPT_NO AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.DOCTOR_ID AS DOCTOR_ID,
b.DOCTOR_NO AS DOCTOR_NO,
b.DOCTOR_NAME AS DOCTOR_NAME,
CASE
WHEN COALESCE(o.TNM_CNT,
     0) > 0 
THEN 'TNM'
ELSE 'NA'
END AS CHEMO_TNM_CODE,
CASE
WHEN COALESCE(o.TNM_CNT,
     0) > 0 
THEN 'TNM'
ELSE 'NA'
END AS CHEMO_TNM_NO,
COALESCE(
NULLIF(o.REGIMEN_TEXT,
     ''),
'未见结构化化疗方案记录'
) AS CHEMO_REGIMEN,
COALESCE(
NULLIF(o.REACTION_TEXT,
     ''),
'未见结构化化疗反应记录'
) AS CHEMO_REACTION,
CASE
WHEN COALESCE(li.LIS_REPORT_CNT,
     0) > 0 
THEN concat(
'时间窗内检验报告 ',
CAST(li.LIS_REPORT_CNT AS VARCHAR(32)),
' 份，最近报告时间 ',
COALESCE(
TO_CHAR(li.LIS_LAST_REPORT_AT,
     'YYYY-MM-DD HH24:MI:SS'),
'NA'
)
)
ELSE '时间窗内未见检验报告'
END AS CHEMO_LAB,
CASE
WHEN COALESCE(fu.FU_CNT,
     0) > 0 
THEN concat(
'时间窗内随访记录 ',
CAST(fu.FU_CNT AS VARCHAR(32)),
' 次，最近随访日期 ',
COALESCE(
TO_CHAR(fu.LAST_FU_DATE,
     'YYYY-MM-DD'),
'NA'
)
)
ELSE '时间窗内未见随访记录'
END AS CHEMO_FOLLOWUP,
CASE
WHEN COALESCE(o.CHEMO_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS CHEMO_FLAG,
'98176' AS CHEMO_CONSENT_FLAG,
CASE
WHEN COALESCE(o.TNM_CNT,
     0) > 0
AND COALESCE(o.CHEMO_CNT,
     0) > 0
AND COALESCE(o.REACTION_CNT,
     0) > 0
AND COALESCE(li.LIS_REPORT_CNT,
     0) > 0
AND COALESCE(fu.FU_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS CHEMO_CMP_FLAG,
CASE
WHEN COALESCE(sa.SAE_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS CHEMO_SAE_FLAG,
COALESCE(CAST(sa.ADR_GRADE AS VARCHAR(64)),
     '0') AS CHEMO_ADR_GRADE_NO,
CASE
WHEN COALESCE(sa.ADR_REL_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS ADR_TREAT_REL_FLAG,
CASE
WHEN COALESCE(o.CHEMO_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS IV_TREATMENT_FLAG,
CASE
WHEN COALESCE(iv.IV_ADR_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS IV_ADR_FLAG,
COALESCE(iv.IV_ADR_TYPE_NAME,
     '未见静脉治疗相关不良事件') AS IV_ADR_TYPE_NAME,
COALESCE(iv.PHLEBITIS_GRADE,
     '0') AS PHLEBITIS_GRADE_NO,
b.CURRENT_STATUS AS CURRENT_STATUS,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_AREA_SOID AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
COALESCE(b.IS_DEL,
     0) AS IS_DEL,
b.CREATED_AT AS CREATED_AT,
b.MODIFIED_AT AS MODIFIED_AT,
'CLINICAL_ORDER_ITEM' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
TO_CHAR(b.LAKE_MODIFIED_AT,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_outp_qctag_chemo_rec_01_enc b
LEFT JOIN tmp.tmp_outp_qctag_chemo_rec_04_ord o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
LEFT JOIN tmp.tmp_outp_qctag_chemo_rec_05_lis li
ON b.ENCOUNTER_ID = li.ENCOUNTER_ID
LEFT JOIN tmp.tmp_outp_qctag_chemo_rec_06_fu fu
ON b.ENCOUNTER_ID = fu.ENCOUNTER_ID
LEFT JOIN tmp.tmp_outp_qctag_chemo_rec_07_sae sa
ON b.ENCOUNTER_ID = sa.ENCOUNTER_ID
LEFT JOIN tmp.tmp_outp_qctag_chemo_rec_08_ivae iv
ON b.ENCOUNTER_ID = iv.ENCOUNTER_ID
WHERE
COALESCE(o.CHEMO_CNT,
     0) > 0
;
CREATE INDEX idx_tmp_outp_qctag_chemo_rec_final_1 ON tmp.tmp_outp_qctag_chemo_rec_final
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID
);
DELETE 
FROM public.OUTP_QCTAG_CHEMO_REC t
USING tmp.tmp_outp_qctag_chemo_rec_main m
WHERE
t.ENCOUNTER_ID = m.ENCOUNTER_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.OUTP_QCTAG_CHEMO_REC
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
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
f.PERSON_ID AS PERSON_ID,
f.FULL_NAME AS FULL_NAME,
f.BIRTH_DATE AS BIRTH_DATE,
f.GENDER_CODE AS GENDER_CODE,
f.GENDER_NO AS GENDER_NO,
f.GENDER_NAME AS GENDER_NAME,
f.RECORD_AT AS RECORD_AT,
f.VISIT_AT AS VISIT_AT,
f.DEPT_ID AS DEPT_ID,
f.DEPT_NO AS DEPT_NO,
f.DEPT_NAME AS DEPT_NAME,
f.DOCTOR_ID AS DOCTOR_ID,
f.DOCTOR_NO AS DOCTOR_NO,
f.DOCTOR_NAME AS DOCTOR_NAME,
f.CHEMO_TNM_CODE AS CHEMO_TNM_CODE,
f.CHEMO_TNM_NO AS CHEMO_TNM_NO,
f.CHEMO_REGIMEN AS CHEMO_REGIMEN,
f.CHEMO_REACTION AS CHEMO_REACTION,
f.CHEMO_LAB AS CHEMO_LAB,
f.CHEMO_FOLLOWUP AS CHEMO_FOLLOWUP,
f.CHEMO_FLAG AS CHEMO_FLAG,
f.CHEMO_CONSENT_FLAG AS CHEMO_CONSENT_FLAG,
f.CHEMO_CMP_FLAG AS CHEMO_CMP_FLAG,
f.CHEMO_SAE_FLAG AS CHEMO_SAE_FLAG,
f.CHEMO_ADR_GRADE_NO AS CHEMO_ADR_GRADE_NO,
f.ADR_TREAT_REL_FLAG AS ADR_TREAT_REL_FLAG,
f.IV_TREATMENT_FLAG AS IV_TREATMENT_FLAG,
f.IV_ADR_FLAG AS IV_ADR_FLAG,
f.IV_ADR_TYPE_NAME AS IV_ADR_TYPE_NAME,
f.PHLEBITIS_GRADE_NO AS PHLEBITIS_GRADE_NO,
f.CURRENT_STATUS AS CURRENT_STATUS,
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
f.HOSPITAL_SOID AS HOSPITAL_SOID,
f.SYS_SOID AS SYS_SOID,
f.IS_DEL AS IS_DEL,
f.CREATED_AT AS CREATED_AT,
f.MODIFIED_AT AS MODIFIED_AT,
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
f.IS_SYNC AS IS_SYNC,
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_outp_qctag_chemo_rec_final f
;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_final;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_08_ivae;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_07_sae;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_06_fu;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_05_lis;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_04_ord;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_03_ord_text;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_02_pat;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_01_enc;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_main;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_chemo_rec_00_aers_key;
COMMIT;
```

## 子作业 3 (job501375154782726147 - OUTP_QCTAG_ENC_60)

目标表：PUBLIC.OUTP_QCTAG_ENC


```sql
-- ============================================================
-- OUTP_QCTAG_ENC 门诊管理专业 HDW 抽取脚本
-- 目标表: public.OUTP_QCTAG_ENC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径: ODS_SQL 取自 01 质量指标核查协作_门诊管理ODS_SQL补全.xlsx
--       门诊管理!U3 使用电子病历的门诊就诊人次，对应 EMR_RECORD_FLAG
--       门诊管理!U4 门诊就诊人次分母，对应 VISIT_AT 归期与就诊有效性条件
--       门诊管理!U6 使用标准诊断的门诊就诊人次，对应 STD_DX_FLAG 与 PRIMARY_DIAG_NO/NAME
--       门诊管理!U7 门诊就诊人次分母
-- ============================================================
-- 行集范围: 门诊专项就诊登记全集，取未删除、且非未就诊状态的各类就诊。
-- 门诊类指标的“仅门诊类型 138138／399624566”属 BI 分子分母口径，
-- 由下游查询按 ENCOUNTER_TYPE_CODE 过滤。ETL 侧不裁剪就诊类型，
-- 以保证 EMER_FLAG、TRIAGE_FLAG 等门急诊分诊类字段可用，并覆盖现网同表已存在的
-- 门诊、急诊、体检、家床、互联网五类就诊。
-- 未就诊状态 152679 按 ODS_SQL 统一排除，其他就诊状态保留。
-- 主临时表: 只保存目标主键与回连源表所需的原始键，不承载业务明细。
-- 增量分段共 5 段，每段 ODS 业务表不超过 4 张。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_main;
CREATE TABLE tmp.tmp_outp_qctag_enc_main
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric(19,
    0),
HOSPITAL_SOID_SRC numeric(19,
    0),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_outp_qctag_enc_main
(
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
HOSPITAL_SOID_SRC,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
enc.hospital_soid AS HOSPITAL_SOID_SRC,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
enc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
enc.hospital_soid AS HOSPITAL_SOID_SRC,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
INNER JOIN ods_win60.outpatient_record rec
ON enc.encounter_id = rec.encounter_id
AND enc.hospital_soid = rec.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
rec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
enc.hospital_soid AS HOSPITAL_SOID_SRC,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
INNER JOIN ods_win60.emr_set es
ON es.encounter_id = enc.encounter_id
AND es.hospital_soid = enc.hospital_soid
INNER JOIN ods_win60.outp_emr_section sec
ON es.emr_id = sec.emr_id
AND es.hospital_soid = sec.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR sec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
enc.hospital_soid AS HOSPITAL_SOID_SRC,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
INNER JOIN ods_win60.diagnosis_encounter de
ON de.encounter_id = enc.encounter_id
AND de.hospital_soid = enc.hospital_soid
INNER JOIN ods_win60.diagnosis_principal dp
ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id
AND dp.hospital_soid = de.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR dp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
enc.hospital_soid AS HOSPITAL_SOID_SRC,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter enc
INNER JOIN ods_win60.clinical_order_item item
ON item.encounter_id = enc.encounter_id
AND item.hospital_soid = enc.hospital_soid
INNER JOIN ods_win60.drug_order dord
ON dord.cli_order_id = item.cli_order_id
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR dord.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_outp_qctag_enc_main_key ON tmp.tmp_outp_qctag_enc_main
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID
);
-- 门诊就诊基础信息: 人员、就诊类型、性别、科室、医生、机构院区与就诊属性类 flag。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_01_enc;
CREATE TABLE tmp.tmp_outp_qctag_enc_01_enc
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric(19,
    0),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
RECORD_AT timestamp,
VISIT_AT timestamp,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
DOCTOR_ID varchar(64),
DOCTOR_NO varchar(64),
DOCTOR_NAME varchar(128),
CURRENT_STATUS varchar(64),
PED_DEPT_FLAG varchar(8),
ENDO_DEPT_FLAG varchar(8),
NTR_DEPT_FLAG varchar(8),
OUTP_DOC_FLAG varchar(8),
INIT_VISIT_FLAG varchar(8),
REVISIT_FLAG varchar(8),
EMER_FLAG varchar(8),
SCHEDULED_APPOINTED_FLAG varchar(8),
ADDITIONAL_NUMBER_FLAG varchar(8),
REG_PERSON_CESHI_QTY smallint,
WAIT_DURATION_MIN numeric(9,
    2),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_outp_qctag_enc_01_enc
(
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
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
CURRENT_STATUS,
PED_DEPT_FLAG,
ENDO_DEPT_FLAG,
NTR_DEPT_FLAG,
OUTP_DOC_FLAG,
INIT_VISIT_FLAG,
REVISIT_FLAG,
EMER_FLAG,
SCHEDULED_APPOINTED_FLAG,
ADDITIONAL_NUMBER_FLAG,
REG_PERSON_CESHI_QTY,
WAIT_DURATION_MIN,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
CAST(enc.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
enc.encounter_id AS ENCOUNTER_ID_NUM,
CAST(enc.encounter_type_code AS VARCHAR(64)) AS ENCOUNTER_TYPE_CODE,
CAST(COALESCE(et.value_no,
     'NA') AS VARCHAR(64)) AS ENCOUNTER_TYPE_NO,
CAST(COALESCE(et.value_desc,
     enc.encounter_type_des,
     'NA') AS VARCHAR(128)) AS ENCOUNTER_TYPE_NAME,
CAST(enc.person_id AS VARCHAR(64)) AS PERSON_ID,
CAST(COALESCE(rec.full_name,
     enc.patient_name,
     'NA') AS VARCHAR(128)) AS FULL_NAME,
CAST(rec.birth_date AS DATE) AS BIRTH_DATE,
CAST(rec.gender_code AS VARCHAR(64)) AS GENDER_CODE,
CAST(COALESCE(gvs.value_no,
     'NA') AS VARCHAR(64)) AS GENDER_NO,
CAST(COALESCE(gvs.value_desc,
     rec.gender_des,
     'NA') AS VARCHAR(128)) AS GENDER_NAME,
COALESCE(
enc.visited_at,
enc.first_visited_at,
enc.scheduled_at,
enc.created_at
) AS RECORD_AT,
COALESCE(enc.visited_at,
     enc.first_visited_at) AS VISIT_AT,
CAST(
COALESCE(
CAST(enc.first_visited_dept_id AS VARCHAR(64)),
CAST(enc.visited_dept_id AS VARCHAR(64)),
CAST(enc.enc_dept_id AS VARCHAR(64)),
'NA'
) AS VARCHAR(64)
) AS DEPT_ID,
CAST(
COALESCE(
enc.first_visited_dept_no,
enc.visited_dept_no,
enc.enc_dept_no,
'NA'
) AS VARCHAR(32)
) AS DEPT_NO,
CAST(
COALESCE(
enc.first_visited_dept_name,
enc.visited_dept_name,
enc.enc_dept_name,
'NA'
) AS VARCHAR(64)
) AS DEPT_NAME,
CAST(
COALESCE(
CAST(enc.first_visited_doctor_id AS VARCHAR(64)),
CAST(enc.visited_doctor_id AS VARCHAR(64)),
CAST(enc.scheduled_doctor_id AS VARCHAR(64)),
CAST(enc.shift_doctor_id AS VARCHAR(64)),
'NA'
) AS VARCHAR(64)
) AS DOCTOR_ID,
CAST(
COALESCE(
enc.first_visited_doctor_no,
enc.visited_doctor_no,
enc.scheduled_doctor_no,
enc.shift_doctor_no,
'NA'
) AS VARCHAR(64)
) AS DOCTOR_NO,
CAST(
COALESCE(
enc.first_visited_doctor_name,
enc.visited_doctor_name,
enc.scheduled_doctor_name,
enc.shift_doctor_name,
'NA'
) AS VARCHAR(128)
) AS DOCTOR_NAME,
-- 当前记录状态按目标元数据值域 1=启用、2=停用输出。本脚本只加载未删除且有效的就诊记录，
-- 故统一取 1。源表 encounter_status_des 在现场大量回填为未就诊（与 encounter_status 不一致），
-- 不作为记录状态来源。
CAST('1' AS VARCHAR(64)) AS CURRENT_STATUS,
CASE
WHEN COALESCE(
enc.first_visited_dept_name,
enc.visited_dept_name,
enc.enc_dept_name,
''
) ~ '(儿科)' 
THEN '98175'
ELSE '98176'
END AS PED_DEPT_FLAG,
CASE
WHEN COALESCE(
enc.first_visited_dept_name,
enc.visited_dept_name,
enc.enc_dept_name,
''
) ~ '(内分泌)' 
THEN '98175'
ELSE '98176'
END AS ENDO_DEPT_FLAG,
CASE
WHEN COALESCE(
enc.first_visited_dept_name,
enc.visited_dept_name,
enc.enc_dept_name,
''
) ~ '(营养)' 
THEN '98175'
ELSE '98176'
END AS NTR_DEPT_FLAG,
CASE
WHEN COALESCE(enc.visited_doctor_id,
     enc.first_visited_doctor_id) IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS OUTP_DOC_FLAG,
CASE
WHEN ivs.value_desc = '初诊' 
THEN '98175'
ELSE '98176'
END AS INIT_VISIT_FLAG,
CASE
WHEN ivs.value_desc = '复诊' 
THEN '98175'
ELSE '98176'
END AS REVISIT_FLAG,
CASE
WHEN enc.encounter_type_code = 138139 
THEN '98175'
ELSE '98176'
END AS EMER_FLAG,
CASE
WHEN enc.scheduled_appointed_flag = 98175 
THEN '98175'
ELSE '98176'
END AS SCHEDULED_APPOINTED_FLAG,
CASE
WHEN enc.additional_number_flag = 98175 
THEN '98175'
ELSE '98176'
END AS ADDITIONAL_NUMBER_FLAG,
CAST(1 AS SMALLINT) AS REG_PERSON_CESHI_QTY,
CASE
WHEN enc.visited_at IS NOT NULL
AND enc.scheduled_at IS NOT NULL 
THEN CAST(
EXTRACT(
EPOCH
FROM
(enc.visited_at - enc.scheduled_at)
) / 60.0 AS NUMERIC(9,
    2)
)
ELSE CAST(0 AS NUMERIC(9,
    2))
END AS WAIT_DURATION_MIN,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
CAST(COALESCE(hos.id,
     org.id,
     '1') AS VARCHAR(64)) AS HOSPITAL_SOID,
CAST(COALESCE(enc.is_del,
     0) AS SMALLINT) AS IS_DEL,
COALESCE(enc.created_at,
     enc.modified_at,
     clock_timestamp()) AS CREATED_AT,
COALESCE(enc.modified_at,
     enc.created_at,
     clock_timestamp()) AS MODIFIED_AT,
enc.lake_modified_at AS LAKE_MODIFIED_AT
FROM tmp.tmp_outp_qctag_enc_main m
INNER JOIN ods_win60.outpatient_encounter enc
ON m.ENCOUNTER_ID_NUM = enc.encounter_id
LEFT JOIN ods_win60.outpatient_record rec
ON enc.encounter_id = rec.encounter_id
AND enc.hospital_soid = rec.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(enc.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(enc.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
LEFT JOIN public.value_set et
ON CAST(enc.encounter_type_code AS VARCHAR) = et.value_id
LEFT JOIN public.value_set gvs
ON CAST(rec.gender_code AS VARCHAR) = gvs.value_id
LEFT JOIN public.value_set ivs
ON CAST(enc.init_visit_flag AS VARCHAR) = ivs.value_id
WHERE
enc.is_del = 0
AND COALESCE(enc.lake_del_flag,
     0) = 0
AND COALESCE(rec.is_del,
     0) = 0
AND COALESCE(rec.lake_del_flag,
     0) = 0
AND COALESCE(enc.encounter_status,
     0) <> 152679
AND COALESCE(enc.visited_at,
     enc.first_visited_at) IS NOT NULL
;
CREATE INDEX idx_tmp_outp_qctag_enc_01_enc_1 ON tmp.tmp_outp_qctag_enc_01_enc
(
ENCOUNTER_ID
);
-- 电子病历使用标志: 按 ODS_SQL 门诊管理!U3，同一就诊存在结构化门诊电子病历记录，
-- 且四个正文字段任一非空即记是，一条就诊多套病历或多个章节只记一次。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_02_emr;
CREATE TABLE tmp.tmp_outp_qctag_enc_02_emr
(
ENCOUNTER_ID varchar(64)
);
INSERT INTO tmp.tmp_outp_qctag_enc_02_emr
(
ENCOUNTER_ID
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID
FROM tmp.tmp_outp_qctag_enc_main m
INNER JOIN ods_win60.emr_set es
ON m.ENCOUNTER_ID_NUM = es.encounter_id
AND m.HOSPITAL_SOID_SRC = es.hospital_soid
INNER JOIN ods_win60.outp_emr_section sec
ON es.emr_id = sec.emr_id
AND es.hospital_soid = sec.hospital_soid
WHERE
es.is_del = 0
AND COALESCE(es.lake_del_flag,
     0) = 0
AND sec.is_del = 0
AND COALESCE(sec.lake_del_flag,
     0) = 0
AND (
NULLIF(TRIM(sec.emr_section_plain_text),
     '') IS NOT NULL
OR NULLIF(TRIM(sec.emr_section_content),
     '') IS NOT NULL
OR NULLIF(TRIM(sec.emr_section_name),
     '') IS NOT NULL
OR NULLIF(TRIM(sec.emr_section_display_name),
     '') IS NOT NULL
)
;
CREATE INDEX idx_tmp_outp_qctag_enc_02_emr_1 ON tmp.tmp_outp_qctag_enc_02_emr
(
ENCOUNTER_ID
);
-- 标准诊断使用标志: 按 ODS_SQL 门诊管理!U6，遍历该次就诊的全部诊断记录
-- （主诊断与其他诊断），只要有一个诊断编码形似 ICD-10 规范编码即记是。
-- diagnosis_no 为可判定形态的字符型编码，diagnosis_code 是字典项 ID，不参与形态判定。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_03_std_dx;
CREATE TABLE tmp.tmp_outp_qctag_enc_03_std_dx
(
ENCOUNTER_ID varchar(64),
STD_DX_HIT numeric(19,
    0)
);
INSERT INTO tmp.tmp_outp_qctag_enc_03_std_dx
(
ENCOUNTER_ID,
STD_DX_HIT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
COUNT(*) AS STD_DX_HIT
FROM tmp.tmp_outp_qctag_enc_main m
INNER JOIN ods_win60.diagnosis_encounter de
ON m.ENCOUNTER_ID_NUM = de.encounter_id
AND m.HOSPITAL_SOID_SRC = de.hospital_soid
INNER JOIN ods_win60.diagnosis_principal dp
ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id
AND dp.hospital_soid = de.hospital_soid
WHERE
de.is_del = 0
AND COALESCE(de.lake_del_flag,
     0) = 0
AND dp.is_del = 0
AND COALESCE(dp.lake_del_flag,
     0) = 0
AND NULLIF(TRIM(dp.diagnosis_no),
     '') IS NOT NULL
AND dp.diagnosis_no ~ '^[A-Za-z][0-9]{2}'
GROUP BY
m.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_outp_qctag_enc_03_std_dx_1 ON tmp.tmp_outp_qctag_enc_03_std_dx
(
ENCOUNTER_ID
);
-- 主诊断: 同一就诊按诊断序号取首条结构化诊断，供主诊断编码与名称输出。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_04_pri_dx;
CREATE TABLE tmp.tmp_outp_qctag_enc_04_pri_dx
(
ENCOUNTER_ID varchar(64),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128)
);
INSERT INTO tmp.tmp_outp_qctag_enc_04_pri_dx
(
ENCOUNTER_ID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME
)
SELECT DISTINCT ON (m.ENCOUNTER_ID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(dp.diagnosis_no AS VARCHAR(64)) AS PRIMARY_DIAG_NO,
CAST(dp.diagnosis_desc AS VARCHAR(128)) AS PRIMARY_DIAG_NAME
FROM tmp.tmp_outp_qctag_enc_main m
INNER JOIN ods_win60.diagnosis_encounter de
ON m.ENCOUNTER_ID_NUM = de.encounter_id
AND m.HOSPITAL_SOID_SRC = de.hospital_soid
INNER JOIN ods_win60.diagnosis_principal dp
ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id
AND dp.hospital_soid = de.hospital_soid
WHERE
de.is_del = 0
AND COALESCE(de.lake_del_flag,
     0) = 0
AND dp.is_del = 0
AND COALESCE(dp.lake_del_flag,
     0) = 0
AND NULLIF(TRIM(dp.diagnosis_no),
     '') IS NOT NULL
ORDER BY
m.ENCOUNTER_ID,
COALESCE(dp.seq_no,
     999999),
dp.diagnosis_date,
dp.diagnosis_principal_id
;
CREATE INDEX idx_tmp_outp_qctag_enc_04_pri_dx_1 ON tmp.tmp_outp_qctag_enc_04_pri_dx
(
ENCOUNTER_ID
);
-- 门诊用药标志: 该次门诊存在未删除的药品医嘱明细，记是。
-- 药品医嘱按医嘱项目回连药品医嘱头 drug_order 判定，不做医嘱文本关键词匹配。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_05_med;
CREATE TABLE tmp.tmp_outp_qctag_enc_05_med
(
ENCOUNTER_ID varchar(64),
MED_CNT numeric(19,
    0)
);
INSERT INTO tmp.tmp_outp_qctag_enc_05_med
(
ENCOUNTER_ID,
MED_CNT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
COUNT(*) AS MED_CNT
FROM tmp.tmp_outp_qctag_enc_main m
INNER JOIN ods_win60.clinical_order_item item
ON m.ENCOUNTER_ID_NUM = item.encounter_id
AND m.HOSPITAL_SOID_SRC = item.hospital_soid
INNER JOIN ods_win60.drug_order dord
ON dord.cli_order_id = item.cli_order_id
WHERE
item.is_del = 0
AND COALESCE(item.lake_del_flag,
     0) = 0
AND dord.is_del = 0
AND COALESCE(dord.lake_del_flag,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_outp_qctag_enc_05_med_1 ON tmp.tmp_outp_qctag_enc_05_med
(
ENCOUNTER_ID
);
-- 业务结果临时表: 就诊粒度，覆盖目标表实库全部 56 列。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_final;
CREATE TABLE tmp.tmp_outp_qctag_enc_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
RECORD_AT timestamp,
VISIT_AT timestamp,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
DOCTOR_ID varchar(64),
DOCTOR_NO varchar(64),
DOCTOR_NAME varchar(128),
EMR_RECORD_FLAG varchar(8),
STD_DX_FLAG varchar(8),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128),
OUTP_MED_FLAG varchar(8),
NTR_DEPT_FLAG varchar(8),
NTR_OP_COMPLAINT_FLAG varchar(8),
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
LOCAL_TABLE_CREATED_AT varchar(64),
PED_DEPT_FLAG varchar(8),
NTR_EMM_FLAG varchar(8),
NTR_BCA_FLAG varchar(8),
CHIEF_DOC_FLAG varchar(8),
DEPUTY_CHIEF_DOC_FLAG varchar(8),
ATTENDING_DOC_FLAG varchar(8),
OUTP_DOC_FLAG varchar(8),
OUTP_SENIOR_DOC_FLAG varchar(8),
INIT_VISIT_FLAG varchar(8),
REVISIT_FLAG varchar(8),
EMER_FLAG varchar(8),
TRIAGE_FLAG varchar(8),
TRIAGE_LV4_FLAG varchar(8),
REG_PERSON_CESHI_QTY smallint,
WAIT_DURATION_MIN numeric(9,
    2),
SCHEDULED_APPOINTED_FLAG varchar(8),
ADDITIONAL_NUMBER_FLAG varchar(8),
ENDO_DEPT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_outp_qctag_enc_final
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
EMR_RECORD_FLAG,
STD_DX_FLAG,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
OUTP_MED_FLAG,
NTR_DEPT_FLAG,
NTR_OP_COMPLAINT_FLAG,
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
LOCAL_TABLE_CREATED_AT,
PED_DEPT_FLAG,
NTR_EMM_FLAG,
NTR_BCA_FLAG,
CHIEF_DOC_FLAG,
DEPUTY_CHIEF_DOC_FLAG,
ATTENDING_DOC_FLAG,
OUTP_DOC_FLAG,
OUTP_SENIOR_DOC_FLAG,
INIT_VISIT_FLAG,
REVISIT_FLAG,
EMER_FLAG,
TRIAGE_FLAG,
TRIAGE_LV4_FLAG,
REG_PERSON_CESHI_QTY,
WAIT_DURATION_MIN,
SCHEDULED_APPOINTED_FLAG,
ADDITIONAL_NUMBER_FLAG,
ENDO_DEPT_FLAG
)
SELECT
b.ENCOUNTER_ID AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
b.GENDER_NO AS GENDER_NO,
b.GENDER_NAME AS GENDER_NAME,
b.RECORD_AT AS RECORD_AT,
b.VISIT_AT AS VISIT_AT,
b.DEPT_ID AS DEPT_ID,
b.DEPT_NO AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.DOCTOR_ID AS DOCTOR_ID,
b.DOCTOR_NO AS DOCTOR_NO,
b.DOCTOR_NAME AS DOCTOR_NAME,
CASE
WHEN e.ENCOUNTER_ID IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS EMR_RECORD_FLAG,
CASE
WHEN COALESCE(dx.STD_DX_HIT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS STD_DX_FLAG,
COALESCE(pd.PRIMARY_DIAG_NO,
     'NA') AS PRIMARY_DIAG_NO,
COALESCE(pd.PRIMARY_DIAG_NAME,
     'NA') AS PRIMARY_DIAG_NAME,
CASE
WHEN COALESCE(md.MED_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS OUTP_MED_FLAG,
b.NTR_DEPT_FLAG AS NTR_DEPT_FLAG,
'98176' AS NTR_OP_COMPLAINT_FLAG,
b.CURRENT_STATUS AS CURRENT_STATUS,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
COALESCE(b.IS_DEL,
     0) AS IS_DEL,
b.CREATED_AT AS CREATED_AT,
b.MODIFIED_AT AS MODIFIED_AT,
'OUTPATIENT_ENCOUNTER' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
TO_CHAR(b.LAKE_MODIFIED_AT,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT,
b.PED_DEPT_FLAG AS PED_DEPT_FLAG,
'98176' AS NTR_EMM_FLAG,
'98176' AS NTR_BCA_FLAG,
'98176' AS CHIEF_DOC_FLAG,
'98176' AS DEPUTY_CHIEF_DOC_FLAG,
'98176' AS ATTENDING_DOC_FLAG,
b.OUTP_DOC_FLAG AS OUTP_DOC_FLAG,
'98176' AS OUTP_SENIOR_DOC_FLAG,
b.INIT_VISIT_FLAG AS INIT_VISIT_FLAG,
b.REVISIT_FLAG AS REVISIT_FLAG,
b.EMER_FLAG AS EMER_FLAG,
'98176' AS TRIAGE_FLAG,
'98176' AS TRIAGE_LV4_FLAG,
b.REG_PERSON_CESHI_QTY AS REG_PERSON_CESHI_QTY,
b.WAIT_DURATION_MIN AS WAIT_DURATION_MIN,
b.SCHEDULED_APPOINTED_FLAG AS SCHEDULED_APPOINTED_FLAG,
b.ADDITIONAL_NUMBER_FLAG AS ADDITIONAL_NUMBER_FLAG,
b.ENDO_DEPT_FLAG AS ENDO_DEPT_FLAG
FROM tmp.tmp_outp_qctag_enc_01_enc b
LEFT JOIN tmp.tmp_outp_qctag_enc_02_emr e
ON b.ENCOUNTER_ID = e.ENCOUNTER_ID
LEFT JOIN tmp.tmp_outp_qctag_enc_03_std_dx dx
ON b.ENCOUNTER_ID = dx.ENCOUNTER_ID
LEFT JOIN tmp.tmp_outp_qctag_enc_04_pri_dx pd
ON b.ENCOUNTER_ID = pd.ENCOUNTER_ID
LEFT JOIN tmp.tmp_outp_qctag_enc_05_med md
ON b.ENCOUNTER_ID = md.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_outp_qctag_enc_final_1 ON tmp.tmp_outp_qctag_enc_final
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID
);
DELETE 
FROM public.OUTP_QCTAG_ENC t
USING tmp.tmp_outp_qctag_enc_main m
WHERE
t.ENCOUNTER_ID = m.ENCOUNTER_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.OUTP_QCTAG_ENC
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
EMR_RECORD_FLAG,
STD_DX_FLAG,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
OUTP_MED_FLAG,
NTR_DEPT_FLAG,
NTR_OP_COMPLAINT_FLAG,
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
LOCAL_TABLE_CREATED_AT,
PED_DEPT_FLAG,
NTR_EMM_FLAG,
NTR_BCA_FLAG,
CHIEF_DOC_FLAG,
DEPUTY_CHIEF_DOC_FLAG,
ATTENDING_DOC_FLAG,
OUTP_DOC_FLAG,
OUTP_SENIOR_DOC_FLAG,
INIT_VISIT_FLAG,
REVISIT_FLAG,
EMER_FLAG,
TRIAGE_FLAG,
TRIAGE_LV4_FLAG,
REG_PERSON_CESHI_QTY,
WAIT_DURATION_MIN,
SCHEDULED_APPOINTED_FLAG,
ADDITIONAL_NUMBER_FLAG,
ENDO_DEPT_FLAG
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者ID
f.FULL_NAME AS FULL_NAME,
     -- 患者姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编号
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.VISIT_AT AS VISIT_AT,
     -- 就诊时间
f.DEPT_ID AS DEPT_ID,
     -- 科室ID
f.DEPT_NO AS DEPT_NO,
     -- 科室编号
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.DOCTOR_ID AS DOCTOR_ID,
     -- 医生ID
f.DOCTOR_NO AS DOCTOR_NO,
     -- 医生编号
f.DOCTOR_NAME AS DOCTOR_NAME,
     -- 医生姓名
f.EMR_RECORD_FLAG AS EMR_RECORD_FLAG,
     -- 电子病历使用标志，98175=是，98176=否
f.STD_DX_FLAG AS STD_DX_FLAG,
     -- 标准诊断使用标志，98175=是，98176=否
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主诊断编码
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主诊断名称
f.OUTP_MED_FLAG AS OUTP_MED_FLAG,
     -- 门诊用药标志，98175=是，98176=否
f.NTR_DEPT_FLAG AS NTR_DEPT_FLAG,
     -- 营养科门诊标志，98175=是，98176=否
f.NTR_OP_COMPLAINT_FLAG AS NTR_OP_COMPLAINT_FLAG,
     -- 营养科门诊主诉标志，98175=是，98176=否
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 数据来源标识
f.IS_SYNC AS IS_SYNC,
     -- 数据同步需求标记
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表记录更新时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT,
     -- 本地记录更新时间
f.PED_DEPT_FLAG AS PED_DEPT_FLAG,
     -- 儿科门诊标志，98175=是，98176=否
f.NTR_EMM_FLAG AS NTR_EMM_FLAG,
     -- 营养专项EMM标志，口径待补，98176=否
f.NTR_BCA_FLAG AS NTR_BCA_FLAG,
     -- 营养专项BCA标志，口径待补，98176=否
f.CHIEF_DOC_FLAG AS CHIEF_DOC_FLAG,
     -- 主任医师标志，口径待补，98176=否
f.DEPUTY_CHIEF_DOC_FLAG AS DEPUTY_CHIEF_DOC_FLAG,
     -- 副主任医师标志，口径待补，98176=否
f.ATTENDING_DOC_FLAG AS ATTENDING_DOC_FLAG,
     -- 主治医师标志，口径待补，98176=否
f.OUTP_DOC_FLAG AS OUTP_DOC_FLAG,
     -- 门诊医师标志，98175=是，98176=否
f.OUTP_SENIOR_DOC_FLAG AS OUTP_SENIOR_DOC_FLAG,
     -- 门诊资深医师标志，口径待补，98176=否
f.INIT_VISIT_FLAG AS INIT_VISIT_FLAG,
     -- 初诊标志，98175=是，98176=否
f.REVISIT_FLAG AS REVISIT_FLAG,
     -- 复诊标志，98175=是，98176=否
f.EMER_FLAG AS EMER_FLAG,
     -- 急诊标志，98175=是，98176=否
f.TRIAGE_FLAG AS TRIAGE_FLAG,
     -- 分诊标志，口径待补，98176=否
f.TRIAGE_LV4_FLAG AS TRIAGE_LV4_FLAG,
     -- 四级分诊标志，口径待补，98176=否
f.REG_PERSON_CESHI_QTY AS REG_PERSON_CESHI_QTY,
     -- 挂号人数测试数量
f.WAIT_DURATION_MIN AS WAIT_DURATION_MIN,
     -- 就诊等待时长(分钟)
f.SCHEDULED_APPOINTED_FLAG AS SCHEDULED_APPOINTED_FLAG,
     -- 预约就诊标志，98175=是，98176=否
f.ADDITIONAL_NUMBER_FLAG AS ADDITIONAL_NUMBER_FLAG,
     -- 加号就诊标志，98175=是，98176=否
f.ENDO_DEPT_FLAG AS ENDO_DEPT_FLAG -- 内分泌科标志，98175=是，98176=否
FROM tmp.tmp_outp_qctag_enc_final f
;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_final;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_05_med;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_04_pri_dx;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_03_std_dx;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_02_emr;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_01_enc;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_main;
```

## 子作业 4 (job533546276536320 - OUTP_QCTAG_LIS_SPEC_60)

目标表：PUBLIC.OUTP_QCTAG_LIS_SPEC


```sql
-- ============================================================
-- OUTP_QCTAG_LIS_SPEC 门诊管理专业 HDW 抽取脚本
-- 目标表: public.OUTP_QCTAG_LIS_SPEC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_lis）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径: 严格按桌面《01 质量指标核查协作.xlsx》门诊管理 ODS_SQL 列实现
--       R28 门诊静脉采血标本数（mjzbz = 1 门诊标本、采集方式为静脉采血）
--       R27 门诊静脉采血差错标本数（标本质控标志 qt_sample_flag / 差错原因 qt_reason_type 非空）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_lis_spec_main;
CREATE TABLE tmp.tmp_outp_qctag_lis_spec_main
(
LIS_SPEC_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
GENDER_CODE varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_outp_qctag_lis_spec_main
(
LIS_SPEC_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_NO,
GENDER_CODE,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
sl.MEDTECH_RPT_ID AS LIS_SPEC_ID,
sl.ENCOUNTER_ID AS ENCOUNTER_ID,
sl.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
sl.GENDER_CODE AS GENDER_CODE,
sl.HOSPITAL_SOID AS HOSPITAL_SOID,
sl.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
SYS_SOID AS SYS_SOID
FROM public.medtech_lis_report sl
WHERE sl.encounter_type_no='1'
and sl.modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_outp_qctag_lis_spec_main_key ON tmp.tmp_outp_qctag_lis_spec_main(LIS_SPEC_ID);
-- S99: 业务结果临时表
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_lis_spec_99_final;
CREATE TABLE tmp.tmp_outp_qctag_lis_spec_99_final
(
LIS_SPEC_ID varchar(64),
LIS_SPEC_BARCODE varchar(128),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
REQ_DEPT_ID varchar(64),
REQ_DEPT_NO varchar(32),
REQ_DEPT_NAME varchar(64),
COLLECT_DEPT_ID varchar(64),
COLLECT_DEPT_NO varchar(32),
COLLECT_DEPT_NAME varchar(64),
COLLECT_AT timestamp,
COLLECT_METHOD_CODE varchar(64),
COLLECT_METHOD_NO varchar(64),
COLLECT_METHOD_NAME varchar(128),
SPEC_TYPE_CODE varchar(64),
SPEC_TYPE_NO varchar(64),
SPEC_TYPE_NAME varchar(128),
IV_SPEC_COLLECT_FLAG varchar(8),
SPEC_ERROR_FLAG varchar(8),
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
INSERT INTO tmp.tmp_outp_qctag_lis_spec_99_final
(
LIS_SPEC_ID,
LIS_SPEC_BARCODE,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
REQ_DEPT_ID,
REQ_DEPT_NO,
REQ_DEPT_NAME,
COLLECT_DEPT_ID,
COLLECT_DEPT_NO,
COLLECT_DEPT_NAME,
COLLECT_AT,
COLLECT_METHOD_CODE,
COLLECT_METHOD_NO,
COLLECT_METHOD_NAME,
SPEC_TYPE_CODE,
SPEC_TYPE_NO,
SPEC_TYPE_NAME,
IV_SPEC_COLLECT_FLAG,
SPEC_ERROR_FLAG,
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
CAST(sl.MEDTECH_RPT_ID AS VARCHAR) AS LIS_SPEC_ID,
CAST(sl.LABTEST_BARCODE_NO AS VARCHAR) AS LIS_SPEC_BARCODE,
sl.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(sl.ENCOUNTER_TYPE_CODE AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
sl.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
sl.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
sl.PERSON_ID AS PERSON_ID,
sl.FULL_NAME AS FULL_NAME,
sl.GENDER_CODE AS GENDER_CODE,
gd_vs.value_no AS GENDER_NO,
gd_vs.value_desc AS GENDER_NAME,
sl.DEPT_ID AS REQ_DEPT_ID,
sl.DEPT_NO AS REQ_DEPT_NO,
sl.DEPT_NAME AS REQ_DEPT_NAME,
sl.EXEC_DEPT_ID AS COLLECT_DEPT_ID,
sl.EXEC_DEPT_NO AS COLLECT_DEPT_NO,
sl.EXEC_DEPT_NAME AS COLLECT_DEPT_NAME,
sl.SAMPLED_AT AS COLLECT_AT,
CAST('' AS VARCHAR) AS COLLECT_METHOD_CODE,
CAST('' AS VARCHAR) AS COLLECT_METHOD_NO,
CAST('' AS VARCHAR) AS COLLECT_METHOD_NAME,
CAST(sl.speci_no AS VARCHAR) AS SPEC_TYPE_CODE,
sl.speci_no AS SPEC_TYPE_NO,
COALESCE(sl.speci_name,
     '') AS SPEC_TYPE_NAME,
CASE 
WHEN  COALESCE(sl.speci_name,
     '') ~ '血'  and COALESCE(sl.speci_name,
     '') !~ '末梢血|脐带血'
THEN '98175' 
ELSE '98176' 
END AS IV_SPEC_COLLECT_FLAG,
CASE 
WHEN COALESCE(sl.speci_no,
     '') <> ''
OR COALESCE(sl.speci_name,
     '') <> ''
THEN '98175' 
ELSE '98176' 
END AS SPEC_ERROR_FLAG,
CAST(sl.IS_DEL AS VARCHAR) AS CURRENT_STATUS,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
sl.IS_DEL AS IS_DEL,
sl.CREATED_AT AS CREATED_AT,
sl.MODIFIED_AT AS MODIFIED_AT,
m.sys_soid AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
sl.CREATED_AT AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(sl.MODIFIED_AT AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_outp_qctag_lis_spec_main m
INNER JOIN public.medtech_lis_report sl
ON m.LIS_SPEC_ID = sl.MEDTECH_RPT_ID and m.sys_soid=sl.sys_soid and m.hospital_soid=sl.hospital_soid
LEFT JOIN public.value_set et_vs
ON CAST(sl.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gd_vs
ON CAST(m.GENDER_CODE AS VARCHAR) = gd_vs.value_id
;
CREATE INDEX idx_tmp_outp_qctag_lis_spec_99_key ON tmp.tmp_outp_qctag_lis_spec_99_final(LIS_SPEC_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DELETE 
FROM public.OUTP_QCTAG_LIS_SPEC t
USING tmp.tmp_outp_qctag_lis_spec_99_final f
WHERE
t.LIS_SPEC_ID = f.LIS_SPEC_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.OUTP_QCTAG_LIS_SPEC
(
LIS_SPEC_ID,
LIS_SPEC_BARCODE,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
REQ_DEPT_ID,
REQ_DEPT_NO,
REQ_DEPT_NAME,
COLLECT_DEPT_ID,
COLLECT_DEPT_NO,
COLLECT_DEPT_NAME,
COLLECT_AT,
COLLECT_METHOD_CODE,
COLLECT_METHOD_NO,
COLLECT_METHOD_NAME,
SPEC_TYPE_CODE,
SPEC_TYPE_NO,
SPEC_TYPE_NAME,
IV_SPEC_COLLECT_FLAG,
SPEC_ERROR_FLAG,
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
f.LIS_SPEC_ID AS LIS_SPEC_ID,
     -- 标本ID
f.LIS_SPEC_BARCODE AS LIS_SPEC_BARCODE,
     -- 标本条码
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者ID
f.FULL_NAME AS FULL_NAME,
     -- 患者姓名
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编号
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.REQ_DEPT_ID AS REQ_DEPT_ID,
     -- 申请科室ID
f.REQ_DEPT_NO AS REQ_DEPT_NO,
     -- 申请科室编号
f.REQ_DEPT_NAME AS REQ_DEPT_NAME,
     -- 申请科室名称
f.COLLECT_DEPT_ID AS COLLECT_DEPT_ID,
     -- 采集科室ID
f.COLLECT_DEPT_NO AS COLLECT_DEPT_NO,
     -- 采集科室编号
f.COLLECT_DEPT_NAME AS COLLECT_DEPT_NAME,
     -- 采集科室名称
f.COLLECT_AT AS COLLECT_AT,
     -- 采集时间
f.COLLECT_METHOD_CODE AS COLLECT_METHOD_CODE,
     -- 采集方式代码
f.COLLECT_METHOD_NO AS COLLECT_METHOD_NO,
     -- 采集方式编号
f.COLLECT_METHOD_NAME AS COLLECT_METHOD_NAME,
     -- 采集方式名称
f.SPEC_TYPE_CODE AS SPEC_TYPE_CODE,
     -- 标本类型代码
f.SPEC_TYPE_NO AS SPEC_TYPE_NO,
     -- 标本类型编号
f.SPEC_TYPE_NAME AS SPEC_TYPE_NAME,
     -- 标本类型名称
f.IV_SPEC_COLLECT_FLAG AS IV_SPEC_COLLECT_FLAG,
     -- 静脉采血标本标志
f.SPEC_ERROR_FLAG AS SPEC_ERROR_FLAG,
     -- 标本差错标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区SOID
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
FROM tmp.tmp_outp_qctag_lis_spec_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_lis_spec_99_final;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_lis_spec_00_enc;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_lis_spec_main;
```

## 子作业 5 (job501409593977989122 - OUTP_QCTAG_SHIFT_REC_60)

目标表：PUBLIC.OUTP_QCTAG_SHIFT_REC


```sql
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_main;
CREATE TABLE tmp.tmp_outp_qctag_shift_rec_main
(
SCHEDULE_ID varchar(64),
SCHEDULE_ID_NUM numeric(19,
    0),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_outp_qctag_shift_rec_main
(
SCHEDULE_ID,
SCHEDULE_ID_NUM,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(s.outp_sched_id AS VARCHAR(64)) AS SCHEDULE_ID,
s.outp_sched_id AS SCHEDULE_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outp_schedule s
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(s.outp_sched_id AS VARCHAR(64)) AS SCHEDULE_ID,
s.outp_sched_id AS SCHEDULE_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outp_schedule s
INNER JOIN ods_win60.outpatient_encounter enc
ON s.outp_sched_id = enc.enc_schedule_id
AND s.hospital_soid = enc.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR enc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(s.outp_sched_id AS VARCHAR(64)) AS SCHEDULE_ID,
s.outp_sched_id AS SCHEDULE_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outp_schedule s
INNER JOIN ods_win60.outp_doctor_schedule ds
ON s.outp_sched_id = ds.outp_sched_id
AND s.hospital_soid = ds.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ds.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(s.outp_sched_id AS VARCHAR(64)) AS SCHEDULE_ID,
s.outp_sched_id AS SCHEDULE_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outp_schedule s
INNER JOIN ods_win60.outp_doctor_schedule ds
ON s.outp_sched_id = ds.outp_sched_id
AND s.hospital_soid = ds.hospital_soid
INNER JOIN ods_win60.employee_info emp
ON emp.employee_id = ds.schedule_doctor_id
AND emp.hospital_soid = s.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ds.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(s.outp_sched_id AS VARCHAR(64)) AS SCHEDULE_ID,
s.outp_sched_id AS SCHEDULE_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outp_schedule s
INNER JOIN ods_win60.employee_info emp
ON emp.employee_id = s.ess_id
AND emp.hospital_soid = s.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(s.outp_sched_id AS VARCHAR(64)) AS SCHEDULE_ID,
s.outp_sched_id AS SCHEDULE_ID_NUM,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.outp_schedule s
INNER JOIN ods_win60.outp_schedule rs
ON rs.outp_sched_id = s.outp_replace_sched_id
AND rs.hospital_soid = s.hospital_soid
INNER JOIN ods_win60.outp_doctor_schedule rds
ON rds.outp_sched_id = rs.outp_sched_id
AND rds.hospital_soid = rs.hospital_soid
INNER JOIN ods_win60.employee_info remp
ON remp.employee_id = rds.schedule_doctor_id
AND remp.hospital_soid = rs.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR rs.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR rds.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR remp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_outp_qctag_shift_rec_main_key ON tmp.tmp_outp_qctag_shift_rec_main
(
SCHEDULE_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- 排班单元业务基础：排班日期、科室、午别、计划出诊、停诊、开放号源、替诊标识。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_01_sched;
CREATE TABLE tmp.tmp_outp_qctag_shift_rec_01_sched
(
SCHEDULE_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
SCHEDULE_DATE timestamp,
SCHEDULE_DATE_DAY date,
DEPT_ID varchar(64),
DEPT_NO varchar(64),
DEPT_NAME varchar(256),
ESS_ID_TEXT varchar(64),
NOON_TYPE_CODE_TEXT varchar(64),
NOON_TYPE_NO varchar(64),
NOON_TYPE_NAME varchar(128),
ENABLED_FLAG numeric(19,
    0),
RESOURCE_QTY numeric(6,
    0),
SCHEDULE_OPEN_CHANNELS varchar(1024),
OUTP_SVC_CLOSED_AT timestamp,
OUTP_SVC_CLOSED_REASON varchar(512),
OUTP_SVC_CLOSED_TYPE_TEXT varchar(64),
OUTP_SVC_CLOSED_NAME varchar(64),
OUTP_REPLACE_SCHED_ID_TEXT varchar(64),
SCHEDULE_STATUS_DES varchar(128),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_outp_qctag_shift_rec_01_sched
(
SCHEDULE_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
SCHEDULE_DATE,
SCHEDULE_DATE_DAY,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ESS_ID_TEXT,
NOON_TYPE_CODE_TEXT,
NOON_TYPE_NO,
NOON_TYPE_NAME,
ENABLED_FLAG,
RESOURCE_QTY,
SCHEDULE_OPEN_CHANNELS,
OUTP_SVC_CLOSED_AT,
OUTP_SVC_CLOSED_REASON,
OUTP_SVC_CLOSED_TYPE_TEXT,
OUTP_SVC_CLOSED_NAME,
OUTP_REPLACE_SCHED_ID_TEXT,
SCHEDULE_STATUS_DES,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
m.SCHEDULE_ID AS SCHEDULE_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
s.scheduled_date AS SCHEDULE_DATE,
CAST(s.scheduled_date AS DATE) AS SCHEDULE_DATE_DAY,
CAST(s.enc_dept_id AS VARCHAR(64)) AS DEPT_ID,
s.enc_dept_no AS DEPT_NO,
s.enc_dept_name AS DEPT_NAME,
CAST(s.ess_id AS VARCHAR(64)) AS ESS_ID_TEXT,
CAST(s.noon_type_code AS VARCHAR(64)) AS NOON_TYPE_CODE_TEXT,
nvs.value_no AS NOON_TYPE_NO,
nvs.value_desc AS NOON_TYPE_NAME,
s.enabled_flag AS ENABLED_FLAG,
s.resource_qty AS RESOURCE_QTY,
s.schedule_open_channels AS SCHEDULE_OPEN_CHANNELS,
s.outp_svc_closed_at AS OUTP_SVC_CLOSED_AT,
s.outp_svc_closed_reason AS OUTP_SVC_CLOSED_REASON,
CAST(s.outp_svc_closed_type_code AS VARCHAR(64)) AS OUTP_SVC_CLOSED_TYPE_TEXT,
s.outp_svc_closed_name AS OUTP_SVC_CLOSED_NAME,
CAST(s.outp_replace_sched_id AS VARCHAR(64)) AS OUTP_REPLACE_SCHED_ID_TEXT,
s.schedule_status_des AS SCHEDULE_STATUS_DES,
CAST(COALESCE(s.is_del,
     0) AS SMALLINT) AS IS_DEL,
s.created_at AS CREATED_AT,
s.modified_at AS MODIFIED_AT,
s.lake_modified_at AS LAKE_MODIFIED_AT
FROM tmp.tmp_outp_qctag_shift_rec_main m
INNER JOIN ods_win60.outp_schedule s
ON m.SCHEDULE_ID_NUM = s.outp_sched_id
LEFT JOIN public.value_set nvs
ON CAST(s.noon_type_code AS VARCHAR) = nvs.value_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_outp_qctag_shift_rec_01_sched_key ON tmp.tmp_outp_qctag_shift_rec_01_sched
(
SCHEDULE_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- 单元就诊聚合：MIN(visited_at) 代理开诊时刻、实际就诊条数、院区代码文本。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_02_enc;
CREATE TABLE tmp.tmp_outp_qctag_shift_rec_02_enc
(
SCHEDULE_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
ACTUAL_START_AT timestamp,
ACTUAL_VISIT_QTY numeric(19,
    0),
HOSPITAL_AREA_TEXT varchar(64)
);
INSERT INTO tmp.tmp_outp_qctag_shift_rec_02_enc
(
SCHEDULE_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
ACTUAL_START_AT,
ACTUAL_VISIT_QTY,
HOSPITAL_AREA_TEXT
)
SELECT
m.SCHEDULE_ID AS SCHEDULE_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
MIN(enc.visited_at) AS ACTUAL_START_AT,
COUNT(*) FILTER (
WHERE
enc.visited_at IS NOT NULL
OR enc.first_visited_at IS NOT NULL
) AS ACTUAL_VISIT_QTY,
MIN(CAST(enc.hospital_area_id AS VARCHAR(64))) AS HOSPITAL_AREA_TEXT
FROM tmp.tmp_outp_qctag_shift_rec_main m
INNER JOIN ods_win60.outpatient_encounter enc
ON m.SCHEDULE_ID_NUM = enc.enc_schedule_id
AND enc.is_del = 0
WHERE
COALESCE(enc.lake_del_flag,
     0) = 0
GROUP BY
m.SCHEDULE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
;
CREATE INDEX idx_tmp_outp_qctag_shift_rec_02_enc_key ON tmp.tmp_outp_qctag_shift_rec_02_enc
(
SCHEDULE_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- 医务人员与替诊医生明细：排班医生明细为主，出诊资源 ess_id 为兜底，替诊排班单独成行。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_03_doc_raw;
CREATE TABLE tmp.tmp_outp_qctag_shift_rec_03_doc_raw
(
SCHEDULE_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
DOCTOR_ROLE varchar(8),
DOCTOR_ID_TEXT varchar(64),
DOCTOR_NO varchar(64),
DOCTOR_NAME varchar(256)
);
INSERT INTO tmp.tmp_outp_qctag_shift_rec_03_doc_raw
(
SCHEDULE_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
DOCTOR_ROLE,
DOCTOR_ID_TEXT,
DOCTOR_NO,
DOCTOR_NAME
)
SELECT
m.SCHEDULE_ID AS SCHEDULE_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
'SELF' AS DOCTOR_ROLE,
CAST(ds.schedule_doctor_id AS VARCHAR(64)) AS DOCTOR_ID_TEXT,
emp.employee_no AS DOCTOR_NO,
emp.employee_name AS DOCTOR_NAME
FROM tmp.tmp_outp_qctag_shift_rec_main m
INNER JOIN ods_win60.outp_doctor_schedule ds
ON m.SCHEDULE_ID_NUM = ds.outp_sched_id
AND ds.is_del = 0
INNER JOIN ods_win60.employee_info emp
ON emp.employee_id = ds.schedule_doctor_id
AND emp.is_del = 0
WHERE
COALESCE(ds.lake_del_flag,
     0) = 0
AND COALESCE(emp.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.SCHEDULE_ID AS SCHEDULE_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
'ESS' AS DOCTOR_ROLE,
CAST(s.ess_id AS VARCHAR(64)) AS DOCTOR_ID_TEXT,
emp.employee_no AS DOCTOR_NO,
emp.employee_name AS DOCTOR_NAME
FROM tmp.tmp_outp_qctag_shift_rec_main m
INNER JOIN ods_win60.outp_schedule s
ON m.SCHEDULE_ID_NUM = s.outp_sched_id
AND s.is_del = 0
INNER JOIN ods_win60.employee_info emp
ON emp.employee_id = s.ess_id
AND emp.is_del = 0
WHERE
COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(emp.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.SCHEDULE_ID AS SCHEDULE_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
'REPL' AS DOCTOR_ROLE,
CAST(remp.employee_id AS VARCHAR(64)) AS DOCTOR_ID_TEXT,
remp.employee_no AS DOCTOR_NO,
remp.employee_name AS DOCTOR_NAME
FROM tmp.tmp_outp_qctag_shift_rec_main m
INNER JOIN ods_win60.outp_schedule s
ON m.SCHEDULE_ID_NUM = s.outp_sched_id
AND s.is_del = 0
INNER JOIN ods_win60.outp_schedule rs
ON rs.outp_sched_id = s.outp_replace_sched_id
AND rs.is_del = 0
INNER JOIN ods_win60.outp_doctor_schedule rds
ON rds.outp_sched_id = rs.outp_sched_id
AND rds.is_del = 0
INNER JOIN ods_win60.employee_info remp
ON remp.employee_id = rds.schedule_doctor_id
AND remp.is_del = 0
WHERE
COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(rs.lake_del_flag,
     0) = 0
AND COALESCE(rds.lake_del_flag,
     0) = 0
AND COALESCE(remp.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_outp_qctag_shift_rec_03_doc_raw_key ON tmp.tmp_outp_qctag_shift_rec_03_doc_raw
(
SCHEDULE_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- 医生与替诊医生汇总：一个排班单元只输出一行，多医生排班取最小值保证主键唯一。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_04_doc;
CREATE TABLE tmp.tmp_outp_qctag_shift_rec_04_doc
(
SCHEDULE_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
DOCTOR_ID varchar(64),
DOCTOR_NO varchar(64),
DOCTOR_NAME varchar(256),
SUBSTITUTE_DOC_NO varchar(64),
SUBSTITUTE_DOC_NAME varchar(256)
);
INSERT INTO tmp.tmp_outp_qctag_shift_rec_04_doc
(
SCHEDULE_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
DOCTOR_ID,
DOCTOR_NO,
DOCTOR_NAME,
SUBSTITUTE_DOC_NO,
SUBSTITUTE_DOC_NAME
)
SELECT
r.SCHEDULE_ID AS SCHEDULE_ID,
r.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
r.SYS_SOID AS SYS_SOID,
COALESCE(
MIN(
CASE 
WHEN r.DOCTOR_ROLE = 'SELF' 
THEN r.DOCTOR_ID_TEXT 
END),
MIN(
CASE 
WHEN r.DOCTOR_ROLE = 'ESS' 
THEN r.DOCTOR_ID_TEXT 
END)
) AS DOCTOR_ID,
COALESCE(
MIN(
CASE 
WHEN r.DOCTOR_ROLE = 'SELF' 
THEN r.DOCTOR_NO 
END),
MIN(
CASE 
WHEN r.DOCTOR_ROLE = 'ESS' 
THEN r.DOCTOR_NO 
END)
) AS DOCTOR_NO,
COALESCE(
MIN(
CASE 
WHEN r.DOCTOR_ROLE = 'SELF' 
THEN r.DOCTOR_NAME 
END),
MIN(
CASE 
WHEN r.DOCTOR_ROLE = 'ESS' 
THEN r.DOCTOR_NAME 
END)
) AS DOCTOR_NAME,
MIN(
CASE 
WHEN r.DOCTOR_ROLE = 'REPL' 
THEN r.DOCTOR_NO 
END) AS SUBSTITUTE_DOC_NO,
MIN(
CASE 
WHEN r.DOCTOR_ROLE = 'REPL' 
THEN r.DOCTOR_NAME 
END) AS SUBSTITUTE_DOC_NAME
FROM tmp.tmp_outp_qctag_shift_rec_03_doc_raw r
GROUP BY
r.SCHEDULE_ID,
r.HOSP_SCOPE_SOID,
r.SYS_SOID
;
CREATE INDEX idx_tmp_outp_qctag_shift_rec_04_doc_key ON tmp.tmp_outp_qctag_shift_rec_04_doc
(
SCHEDULE_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- 排班单元合并层：一个排班单元一行，补齐就诊时刻、医生、替诊与机构院区。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_05_unit;
CREATE TABLE tmp.tmp_outp_qctag_shift_rec_05_unit
(
SCHEDULE_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
SCHEDULE_DATE timestamp,
SCHEDULE_DATE_DAY date,
ACTUAL_START_AT timestamp,
DEPT_ID varchar(64),
DEPT_NO varchar(64),
DEPT_NAME varchar(256),
ESS_ID_TEXT varchar(64),
NOON_TYPE_CODE_TEXT varchar(64),
NOON_TYPE_NO varchar(64),
NOON_TYPE_NAME varchar(128),
DOCTOR_ID varchar(64),
DOCTOR_NO varchar(64),
DOCTOR_NAME varchar(256),
SUBSTITUTE_DOC_ID varchar(64),
SUBSTITUTE_DOC_NO varchar(64),
SUBSTITUTE_DOC_NAME varchar(256),
ENABLED_FLAG numeric(19,
    0),
RESOURCE_QTY numeric(6,
    0),
SCHEDULE_OPEN_CHANNELS varchar(1024),
OUTP_SVC_CLOSED_AT timestamp,
OUTP_SVC_CLOSED_REASON varchar(512),
OUTP_REPLACE_SCHED_ID_TEXT varchar(64),
STOP_REASON_CODE varchar(64),
STOP_REASON_NAME varchar(512),
CURRENT_STATUS varchar(128),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_outp_qctag_shift_rec_05_unit
(
SCHEDULE_ID,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
SCHEDULE_DATE,
SCHEDULE_DATE_DAY,
ACTUAL_START_AT,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ESS_ID_TEXT,
NOON_TYPE_CODE_TEXT,
NOON_TYPE_NO,
NOON_TYPE_NAME,
DOCTOR_ID,
DOCTOR_NO,
DOCTOR_NAME,
SUBSTITUTE_DOC_ID,
SUBSTITUTE_DOC_NO,
SUBSTITUTE_DOC_NAME,
ENABLED_FLAG,
RESOURCE_QTY,
SCHEDULE_OPEN_CHANNELS,
OUTP_SVC_CLOSED_AT,
OUTP_SVC_CLOSED_REASON,
OUTP_REPLACE_SCHED_ID_TEXT,
STOP_REASON_CODE,
STOP_REASON_NAME,
CURRENT_STATUS,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
s.SCHEDULE_ID AS SCHEDULE_ID,
s.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(COALESCE(hos.id,
     s.HOSP_SCOPE_SOID) AS VARCHAR(64)) AS HOSPITAL_SOID,
s.SYS_SOID AS SYS_SOID,
s.SCHEDULE_DATE AS SCHEDULE_DATE,
s.SCHEDULE_DATE_DAY AS SCHEDULE_DATE_DAY,
e.ACTUAL_START_AT AS ACTUAL_START_AT,
s.DEPT_ID AS DEPT_ID,
s.DEPT_NO AS DEPT_NO,
s.DEPT_NAME AS DEPT_NAME,
s.ESS_ID_TEXT AS ESS_ID_TEXT,
s.NOON_TYPE_CODE_TEXT AS NOON_TYPE_CODE_TEXT,
s.NOON_TYPE_NO AS NOON_TYPE_NO,
s.NOON_TYPE_NAME AS NOON_TYPE_NAME,
COALESCE(d.DOCTOR_ID,
     s.ESS_ID_TEXT) AS DOCTOR_ID,
d.DOCTOR_NO AS DOCTOR_NO,
d.DOCTOR_NAME AS DOCTOR_NAME,
s.OUTP_REPLACE_SCHED_ID_TEXT AS SUBSTITUTE_DOC_ID,
d.SUBSTITUTE_DOC_NO AS SUBSTITUTE_DOC_NO,
d.SUBSTITUTE_DOC_NAME AS SUBSTITUTE_DOC_NAME,
s.ENABLED_FLAG AS ENABLED_FLAG,
s.RESOURCE_QTY AS RESOURCE_QTY,
s.SCHEDULE_OPEN_CHANNELS AS SCHEDULE_OPEN_CHANNELS,
s.OUTP_SVC_CLOSED_AT AS OUTP_SVC_CLOSED_AT,
s.OUTP_SVC_CLOSED_REASON AS OUTP_SVC_CLOSED_REASON,
s.OUTP_REPLACE_SCHED_ID_TEXT AS OUTP_REPLACE_SCHED_ID_TEXT,
s.OUTP_SVC_CLOSED_TYPE_TEXT AS STOP_REASON_CODE,
COALESCE(
NULLIF(s.OUTP_SVC_CLOSED_NAME,
     ''),
NULLIF(s.OUTP_SVC_CLOSED_REASON,
     '')
) AS STOP_REASON_NAME,
s.SCHEDULE_STATUS_DES AS CURRENT_STATUS,
s.IS_DEL AS IS_DEL,
s.CREATED_AT AS CREATED_AT,
s.MODIFIED_AT AS MODIFIED_AT,
s.LAKE_MODIFIED_AT AS LAKE_MODIFIED_AT
FROM tmp.tmp_outp_qctag_shift_rec_01_sched s
LEFT JOIN tmp.tmp_outp_qctag_shift_rec_02_enc e
ON s.SCHEDULE_ID = e.SCHEDULE_ID
AND s.HOSP_SCOPE_SOID = e.HOSP_SCOPE_SOID
AND s.SYS_SOID = e.SYS_SOID
LEFT JOIN tmp.tmp_outp_qctag_shift_rec_04_doc d
ON s.SCHEDULE_ID = d.SCHEDULE_ID
AND s.HOSP_SCOPE_SOID = d.HOSP_SCOPE_SOID
AND s.SYS_SOID = d.SYS_SOID
LEFT JOIN public.basedata_organization hos
ON e.HOSPITAL_AREA_TEXT = hos.code
AND hos.is_del = '0'
;
CREATE INDEX idx_tmp_outp_qctag_shift_rec_05_unit_key ON tmp.tmp_outp_qctag_shift_rec_05_unit
(
SCHEDULE_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- 业务结果临时表：按排班单元粒度组装目标字段与全部 flag。
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_final;
CREATE TABLE tmp.tmp_outp_qctag_shift_rec_final
(
SCHEDULE_ID varchar(64),
SCHEDULE_DATE timestamp,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
DOCTOR_ID varchar(64),
DOCTOR_NO varchar(64),
DOCTOR_NAME varchar(128),
VISIT_DATE timestamp,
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
INSERT INTO tmp.tmp_outp_qctag_shift_rec_final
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
SELECT
u.SCHEDULE_ID AS SCHEDULE_ID,
     -- 排班ID
u.SCHEDULE_DATE AS SCHEDULE_DATE,
     -- 排班日期
COALESCE(u.DEPT_ID,
     'NA') AS DEPT_ID,
     -- 科室ID
COALESCE(LEFT(u.DEPT_NO,
     32),
     'NA') AS DEPT_NO,
     -- 科室编号
COALESCE(LEFT(u.DEPT_NAME,
     64),
     'NA') AS DEPT_NAME,
     -- 科室名称
COALESCE(u.DOCTOR_ID,
     'NA') AS DOCTOR_ID,
     -- 医生ID
COALESCE(u.DOCTOR_NO,
     'NA') AS DOCTOR_NO,
     -- 医生编号
COALESCE(LEFT(u.DOCTOR_NAME,
     128),
     'NA') AS DOCTOR_NAME,
     -- 医生姓名
CAST(
COALESCE(
CAST(u.ACTUAL_START_AT AS DATE),
u.SCHEDULE_DATE_DAY
) AS TIMESTAMP
) AS VISIT_DATE,
     -- 出诊日期，有就诊取该单元最早就诊日期，无就诊取排班日期
COALESCE(u.NOON_TYPE_CODE_TEXT,
     'NA') AS VISIT_PERIOD_CODE,
     -- 出诊时段代码
COALESCE(u.NOON_TYPE_NO,
     'NA') AS VISIT_PERIOD_NO,
     -- 出诊时段编号
COALESCE(LEFT(u.NOON_TYPE_NAME,
     128),
     'NA') AS VISIT_PERIOD_NAME,
     -- 出诊时段名称
CASE
WHEN COALESCE(u.ENABLED_FLAG,
     0) NOT IN (0,
     98176) 
THEN '98175'
ELSE '98176'
END AS SCHEDULED_FLAG,
     -- 计划出诊标志，98175=是，98176=否
CASE
WHEN COALESCE(u.RESOURCE_QTY,
     0) > 0
OR COALESCE(u.SCHEDULE_OPEN_CHANNELS,
     '') <> '' 
THEN '98175'
ELSE '98176'
END AS APPT_OPEN_FLAG,
     -- 开放预约标志，98175=是，98176=否
CASE
WHEN COALESCE(u.ENABLED_FLAG,
     0) NOT IN (0,
     98176)
AND u.OUTP_SVC_CLOSED_AT IS NULL 
THEN '98175'
ELSE '98176'
END AS ACTUAL_VISIT_FLAG,
     -- 实际出诊标志，98175=是，98176=否
CASE
WHEN COALESCE(u.ENABLED_FLAG,
     0) NOT IN (0,
     98176)
AND u.OUTP_SVC_CLOSED_AT IS NULL
AND u.NOON_TYPE_CODE_TEXT = '375566'
AND u.ACTUAL_START_AT <= CAST(u.SCHEDULE_DATE AS DATE) + TIME '08:30' + INTERVAL '30 minutes' 
THEN '98175'
WHEN COALESCE(u.ENABLED_FLAG,
     0) NOT IN (0,
     98176)
AND u.OUTP_SVC_CLOSED_AT IS NULL
AND u.NOON_TYPE_CODE_TEXT = '376486'
AND u.ACTUAL_START_AT <= CAST(u.SCHEDULE_DATE AS DATE) + TIME '14:30' + INTERVAL '30 minutes' 
THEN '98175'
ELSE '98176'
END AS ONTIME_FLAG,
     -- 准时出诊标志，98175=准时，98176=否或时点待判
u.SUBSTITUTE_DOC_ID AS SUBSTITUTE_DOC_ID,
     -- 替诊排班标识，为空即未安排替诊
CASE
WHEN u.OUTP_REPLACE_SCHED_ID_TEXT IS NULL 
THEN NULL
ELSE COALESCE(u.SUBSTITUTE_DOC_NO,
     'NA')
END AS SUBSTITUTE_DOC_NO,
     -- 替诊医生编号，未安排替诊时为空
CASE
WHEN u.OUTP_REPLACE_SCHED_ID_TEXT IS NULL 
THEN NULL
ELSE COALESCE(LEFT(u.SUBSTITUTE_DOC_NAME,
     128),
     'NA')
END AS SUBSTITUTE_DOC_NAME,
     -- 替诊医生姓名，未安排替诊时为空
CASE
WHEN COALESCE(u.ENABLED_FLAG,
     0) NOT IN (0,
     98176)
AND (
u.OUTP_SVC_CLOSED_AT IS NOT NULL
OR COALESCE(u.OUTP_SVC_CLOSED_REASON,
     '') <> ''
)
AND (
COALESCE(u.RESOURCE_QTY,
     0) > 0
OR COALESCE(u.SCHEDULE_OPEN_CHANNELS,
     '') <> ''
)
AND u.OUTP_REPLACE_SCHED_ID_TEXT IS NULL 
THEN '98175'
ELSE '98176'
END AS STOP_FLAG,
     -- 停诊标志，98175=停诊，98176=否
u.STOP_REASON_CODE AS STOP_REASON_CODE,
     -- 停诊原因代码，为空表示未停诊
LEFT(u.STOP_REASON_NAME,
     128) AS STOP_REASON_NAME,
     -- 停诊原因名称，为空表示未停诊
COALESCE(LEFT(u.CURRENT_STATUS,
     64),
     'NA') AS CURRENT_STATUS,
     -- 当前状态
u.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
u.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区SOID
u.SYS_SOID AS SYS_SOID,
     -- 系统SOID
COALESCE(u.IS_DEL,
     0) AS IS_DEL,
     -- 删除标志
COALESCE(u.CREATED_AT,
     u.LAKE_MODIFIED_AT) AS CREATED_AT,
     -- 创建时间
COALESCE(u.MODIFIED_AT,
     u.CREATED_AT,
     u.LAKE_MODIFIED_AT) AS MODIFIED_AT,
     -- 修改时间
'OUTP_SCHEDULE' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
     -- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
TO_CHAR(u.LAKE_MODIFIED_AT,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_outp_qctag_shift_rec_05_unit u
;
CREATE INDEX idx_tmp_outp_qctag_shift_rec_final_key ON tmp.tmp_outp_qctag_shift_rec_final
(
SCHEDULE_ID,
SYS_SOID,
HOSP_SCOPE_SOID
);
-- 最终删除：以主临时表驱动，覆盖本次增量范围内已不再命中的历史行。
DELETE 
FROM public.OUTP_QCTAG_SHIFT_REC t
USING tmp.tmp_outp_qctag_shift_rec_main m
WHERE
t.SCHEDULE_ID = m.SCHEDULE_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
-- 最终插入：字段顺序与实库 public.outp_qctag_shift_rec 完全一致。
INSERT INTO public.OUTP_QCTAG_SHIFT_REC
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
SELECT
f.SCHEDULE_ID AS SCHEDULE_ID,
     -- 排班ID
f.SCHEDULE_DATE AS SCHEDULE_DATE,
     -- 排班日期
f.DEPT_ID AS DEPT_ID,
     -- 科室ID
f.DEPT_NO AS DEPT_NO,
     -- 科室编号
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.DOCTOR_ID AS DOCTOR_ID,
     -- 医生ID
f.DOCTOR_NO AS DOCTOR_NO,
     -- 医生编号
f.DOCTOR_NAME AS DOCTOR_NAME,
     -- 医生姓名
f.VISIT_DATE AS VISIT_DATE,
     -- 出诊日期
f.VISIT_PERIOD_CODE AS VISIT_PERIOD_CODE,
     -- 出诊时段代码
f.VISIT_PERIOD_NO AS VISIT_PERIOD_NO,
     -- 出诊时段编号
f.VISIT_PERIOD_NAME AS VISIT_PERIOD_NAME,
     -- 出诊时段名称
f.SCHEDULED_FLAG AS SCHEDULED_FLAG,
     -- 计划出诊标志，98175=是，98176=否
f.APPT_OPEN_FLAG AS APPT_OPEN_FLAG,
     -- 开放预约标志，98175=是，98176=否
f.ACTUAL_VISIT_FLAG AS ACTUAL_VISIT_FLAG,
     -- 实际出诊标志，98175=是，98176=否
f.ONTIME_FLAG AS ONTIME_FLAG,
     -- 准时出诊标志，98175=准时，98176=否
f.SUBSTITUTE_DOC_ID AS SUBSTITUTE_DOC_ID,
     -- 替诊排班标识
f.SUBSTITUTE_DOC_NO AS SUBSTITUTE_DOC_NO,
     -- 替诊医生编号
f.SUBSTITUTE_DOC_NAME AS SUBSTITUTE_DOC_NAME,
     -- 替诊医生姓名
f.STOP_FLAG AS STOP_FLAG,
     -- 停诊标志，98175=停诊，98176=否
f.STOP_REASON_CODE AS STOP_REASON_CODE,
     -- 停诊原因代码
f.STOP_REASON_NAME AS STOP_REASON_NAME,
     -- 停诊原因名称
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC AS IS_SYNC,
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_outp_qctag_shift_rec_final f
;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_final;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_05_unit;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_04_doc;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_03_doc_raw;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_02_enc;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_01_sched;
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_main;
```

