# 作业: 感染性疾病_60 - SQL脚本

共 3 个子作业

## 子作业 1 (job500791176669423618 - INFECT_QCTAG_HRC_60)

目标表：PUBLIC.INFECT_QCTAG_HRC


```sql
-- ============================================================
-- INFECT_QCTAG_HRC 感染性疾病专业HDW抽取脚本
-- 目标表：public.infect_qctag_hrc
-- PUBLIC_AUDIT_SOURCE: public.hrp_empl.local_table_created_at
-- 数据源：HRP人事任职（public.hrp_empl）；AERS职业暴露（ods_blsj）；公共组织；目标库：public。
-- ============================================================
-- ============================================================
-- 00 机构范围
-- ============================================================
-- 00.01 快照机构范围
-- 取数与判定：从 HRP 提取非空源机构，按有效组织字典唯一映射正式机构。
-- 输出与用途：写入和清退共用本批机构集合；无可确认机构时不清退。
-- 临时表：tmp_infect_qctag_hrc_main
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_main;
CREATE TABLE tmp.tmp_infect_qctag_hrc_main
(
HOSPITAL_SOID_TEXT varchar(64),
HOSP_SCOPE_SOID varchar(64)
)
DISTRIBUTED BY (hosp_scope_soid);
INSERT INTO tmp.tmp_infect_qctag_hrc_main
(
HOSPITAL_SOID_TEXT,
HOSP_SCOPE_SOID
)
SELECT
staff.hospital_soid AS hospital_soid_text,
MIN(CAST(org.id AS VARCHAR)) AS hosp_scope_soid
FROM
public.hrp_empl AS staff
INNER JOIN public.basedata_organization AS org
ON org.code = staff.hospital_soid
AND org.is_del = '0'
WHERE
NULLIF(TRIM(staff.hospital_soid),
     '') IS NOT NULL
GROUP BY staff.hospital_soid
HAVING COUNT(DISTINCT org.id) = 1
;
-- 多个源机构指向同一个正式机构时停止，避免清退和人员键串机构。
CREATE UNIQUE INDEX idx_infect_hrc_scope_org ON tmp.tmp_infect_qctag_hrc_main (hosp_scope_soid);
-- 00.02 AERS 源机构映射
-- 取数与判定：按事件医院代码 yydm 查医院字典，jgbm 为机构码，soid 为院区码。
-- 输出与用途：同一医院代码只接受一个有效机构归属，未识别或冲突事件不关联人员。
-- 临时表：tmp_infect_qctag_hrc_00_aers_hospital
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_00_aers_hospital;
CREATE TABLE tmp.tmp_infect_qctag_hrc_00_aers_hospital
(
AERS_HOSPITAL_CODE varchar(64),
HOSPITAL_SOID_TEXT varchar(64)
);
INSERT INTO tmp.tmp_infect_qctag_hrc_00_aers_hospital
(
AERS_HOSPITAL_CODE,
HOSPITAL_SOID_TEXT
)
SELECT
dict.yydm AS aers_hospital_code,
MIN(dict.jgbm) AS hospital_soid_text
FROM
ods_blsj.aers_yydmk AS dict
WHERE
NULLIF(TRIM(dict.yydm),
     '') IS NOT NULL
AND NULLIF(TRIM(dict.jgbm),
     '') IS NOT NULL
AND COALESCE(dict.lake_del_flag,
     0) = 0
GROUP BY dict.yydm
HAVING COUNT(DISTINCT dict.jgbm) = 1
;
-- ============================================================
-- 01 任职版本
-- ============================================================
-- 01.01 HRP任职版本
-- 取数与判定：读取HRP原任职资料，按人员和机构排序版本，并保留姓名、科室和审计字段。
-- 输出与用途：一次取数同时承接护士范围、任职时间和原快照展示字段。
-- 临时表：tmp_infect_qctag_hrc_02_staff_hrp_staff_versions
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_02_staff_hrp_staff_versions;
CREATE TABLE tmp.tmp_infect_qctag_hrc_02_staff_hrp_staff_versions
(
CREATED_AT timestamp,
DEPT_NAME varchar(128),
DEPT_NO varchar(64),
EMPL_ID varchar(64),
EMPL_NAME varchar(128),
EMPL_TYPE_CODE varchar(64),
HOSPITAL_SOID varchar(64),
IDCARD_NO varchar(32),
IS_DEL smallint,
LOCAL_TABLE_CREATED_AT varchar(64),
MODIFIED_AT timestamp,
STAFF_NO varchar(64),
VERSION_AT timestamp,
VERSION_RANK bigint,
WORK_END_DATE timestamp,
WORK_START_DATE timestamp
);
INSERT INTO tmp.tmp_infect_qctag_hrc_02_staff_hrp_staff_versions
(
CREATED_AT,
DEPT_NAME,
DEPT_NO,
EMPL_ID,
EMPL_NAME,
EMPL_TYPE_CODE,
HOSPITAL_SOID,
IDCARD_NO,
IS_DEL,
LOCAL_TABLE_CREATED_AT,
MODIFIED_AT,
STAFF_NO,
VERSION_AT,
VERSION_RANK,
WORK_END_DATE,
WORK_START_DATE
)
SELECT
staff.created_at,
staff.dept_name,
staff.dept_no,
staff.empl_id,
staff.empl_name,
staff.empl_type_code,
staff.hospital_soid,
NULLIF(TRIM(staff.idcard_no),
     '') AS idcard_no,
staff.is_del,
staff.local_table_created_at,
staff.modified_at,
NULLIF(TRIM(staff.empl_no),
     '') AS staff_no,
COALESCE(staff.modified_at,
     staff.created_at) AS version_at,
DENSE_RANK() OVER (
PARTITION BY staff.hospital_soid,
     staff.empl_id
ORDER BY COALESCE(staff.modified_at,
     staff.created_at) DESC
) AS version_rank,
staff.work_end_date,
staff.work_start_date
FROM
tmp.tmp_infect_qctag_hrc_main AS main
INNER JOIN public.hrp_empl AS staff
ON staff.hospital_soid = main.hospital_soid_text
WHERE
NULLIF(TRIM(staff.empl_id),
     '') IS NOT NULL
;
-- ============================================================
-- 02 有效护士资料
-- ============================================================
-- 02.01 有效任职资料
-- 取数与判定：先确定同步数据中的最新版，再核运行时点；冲突身份或任职资料不作已确认有效人员。
-- 输出与用途：保留护士类型和有效任职起止日，供期间交集与本人暴露关联。
-- 临时表：tmp_infect_qctag_hrc_02_staff_hrp_current_staff
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_02_staff_hrp_current_staff;
CREATE TABLE tmp.tmp_infect_qctag_hrc_02_staff_hrp_current_staff
(
CREATED_AT timestamp,
DELETED_FLAG varchar(8),
DEPT_NAME varchar(128),
DEPT_NO varchar(64),
EMPL_ID varchar(64),
EMPL_NAME varchar(128),
EMPL_TYPE_CODE varchar(64),
HOSPITAL_SOID varchar(64),
LOCAL_TABLE_CREATED_AT varchar(64),
MODIFIED_AT timestamp,
STAFF_NO varchar(64),
WORK_END_DATE date,
WORK_START_DATE date
);
INSERT INTO tmp.tmp_infect_qctag_hrc_02_staff_hrp_current_staff
(
CREATED_AT,
DELETED_FLAG,
DEPT_NAME,
DEPT_NO,
EMPL_ID,
EMPL_NAME,
EMPL_TYPE_CODE,
HOSPITAL_SOID,
LOCAL_TABLE_CREATED_AT,
MODIFIED_AT,
STAFF_NO,
WORK_END_DATE,
WORK_START_DATE
)
SELECT
MAX(staff.created_at) AS created_at,
MIN(CAST(staff.is_del AS VARCHAR)) AS deleted_flag,
MAX(staff.dept_name) AS dept_name,
MAX(staff.dept_no) AS dept_no,
staff.empl_id,
MAX(staff.empl_name) AS empl_name,
MIN(staff.empl_type_code) AS empl_type_code,
staff.hospital_soid,
MAX(staff.local_table_created_at) AS local_table_created_at,
MAX(staff.modified_at) AS modified_at,
MAX(staff.staff_no) AS staff_no,
MIN(CAST(staff.work_end_date AS DATE)) AS work_end_date,
MIN(CAST(staff.work_start_date AS DATE)) AS work_start_date
FROM
tmp.tmp_infect_qctag_hrc_02_staff_hrp_staff_versions AS staff
WHERE
staff.version_rank = 1
AND staff.version_at <= LOCALTIMESTAMP
GROUP BY
staff.hospital_soid,
staff.empl_id
HAVING
COUNT(
DISTINCT (staff.empl_type_code,
     staff.is_del,
     staff.work_start_date,
     staff.work_end_date)
) = 1
AND COUNT(DISTINCT staff.staff_no) <= 1
AND COUNT(DISTINCT staff.idcard_no) <= 1
;
-- ============================================================
-- 03 本人暴露
-- ============================================================
-- 03.01 年内本人职业暴露证据
-- 取数与判定：先按机构、事件状态、职业安全明细及同步时间筛选，再按发生时间保留快照所属年度年初至昨日的事件。
-- 输出与用途：职业安全明细只校验存在，避免重复明细放大后续文本切句。
-- 临时表：tmp_infect_qctag_hrc_02_staff_ytd_aers_event
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_02_staff_ytd_aers_event;
CREATE TABLE tmp.tmp_infect_qctag_hrc_02_staff_ytd_aers_event
(
HOSPITAL_SOID varchar(64),
EVENT_ID varchar(9),
OCCURRED_AT timestamp,
EVENT_TEXT text
)
DISTRIBUTED BY (event_id);
INSERT INTO tmp.tmp_infect_qctag_hrc_02_staff_ytd_aers_event
(
HOSPITAL_SOID,
EVENT_ID,
OCCURRED_AT,
EVENT_TEXT
)
SELECT
main.hospital_soid_text AS hospital_soid,
aers_event.id AS event_id,
CAST(NULLIF(TRIM(aers_event.fsrq),
     '') AS TIMESTAMP) AS occurred_at,
aers_event.jgms AS event_text
FROM
tmp.tmp_infect_qctag_hrc_main AS main
INNER JOIN tmp.tmp_infect_qctag_hrc_00_aers_hospital AS bridge
ON bridge.hospital_soid_text = main.hospital_soid_text
INNER JOIN ods_blsj.aers_event AS aers_event
ON aers_event.yydm = bridge.aers_hospital_code
WHERE
CAST(aers_event.sjlx AS VARCHAR) = '3'
AND aers_event.status IN ('20',
     '40',
     '50',
     '60',
     '70')
AND aers_event.lake_del_flag = 0
AND aers_event.lake_modified_at <= LOCALTIMESTAMP
AND CAST(NULLIF(TRIM(aers_event.fsrq),
     '') AS TIMESTAMP) >= DATE_TRUNC('YEAR',
     CURRENT_DATE - 1)
AND CAST(NULLIF(TRIM(aers_event.fsrq),
     '') AS TIMESTAMP) < CURRENT_DATE
AND EXISTS (
SELECT 1
FROM ods_blsj.aers_ywblsj_zyaq AS detail
WHERE detail.eventid = aers_event.id
AND detail.lake_del_flag = 0
AND detail.lake_modified_at <= LOCALTIMESTAMP
)
;
-- 取数与判定：按已筛事件匹配当事人，沿用原本人暴露文本判定。
-- 输出与用途：排除代报、处置人及否定描述。
-- 临时表：tmp_infect_qctag_hrc_02_staff_exposure_evidence
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_02_staff_exposure_evidence;
CREATE TABLE tmp.tmp_infect_qctag_hrc_02_staff_exposure_evidence
(
HOSPITAL_SOID varchar,
OCCURRED_AT timestamp,
VALUE_CODE varchar(32)
);
INSERT INTO tmp.tmp_infect_qctag_hrc_02_staff_exposure_evidence
(
HOSPITAL_SOID,
OCCURRED_AT,
VALUE_CODE
)
SELECT
aers_event.hospital_soid,
aers_event.occurred_at,
aers_event_litigant.dsrid AS value_code
FROM
tmp.tmp_infect_qctag_hrc_main AS main
INNER JOIN tmp.tmp_infect_qctag_hrc_02_staff_ytd_aers_event AS aers_event
ON aers_event.hospital_soid = main.hospital_soid_text
INNER JOIN ods_blsj.aers_event_litigant AS aers_event_litigant
ON aers_event.event_id = aers_event_litigant.eventid
WHERE
(
aers_event_litigant.lake_del_flag = 0
AND aers_event_litigant.lake_modified_at <= LOCALTIMESTAMP
AND NULLIF(TRIM(aers_event_litigant.dsrid),
     '') IS NOT NULL
AND EXISTS(
SELECT
1
FROM REGEXP_SPLIT_TO_TABLE(COALESCE(aers_event.event_text,
     ''),
     (e'[。；' || CHR(59) || E'\r\n]+')) AS phrase
WHERE
phrase ~ '^[[:space:]]*(工号|职工编号|人员编号)[：:]?[[:space:]]*'
AND aers_event_litigant.dsrid = ANY(
REGEXP_SPLIT_TO_ARRAY(phrase,
     '[^A-Za-z0-9_./-]+')
)
AND REGEXP_REPLACE(phrase,
     '^[[:space:]]*(工号|职工编号|人员编号)[：:]?[[:space:]]*',
     '',
     'g') LIKE aers_event_litigant.dsrid || '%'
AND SUBSTRING(phrase 
FROM POSITION(aers_event_litigant.dsrid IN phrase) + LENGTH(aers_event_litigant.dsrid)) ~ '^[[:space:]，,
    :：]*.{0,
    20}(被.{0,
    8}(针刺|刺伤|割伤)|血液.{0,
    8}(溅入|接触)|体液.{0,
    8}(溅入|接触)|接触.{0,
    8}(血液|体液))'
AND phrase ~ '(血液|体液|血性|血污染|污染针|污染锐器)'
AND phrase ~ '(刺伤|割伤|针刺|黏膜|粘膜|结膜|眼|口腔|破损皮肤|破损处)'
AND NOT phrase ~ '(未接触|未发生|无暴露|未暴露|未刺伤|完整皮肤|报告人|发现人|代报|处置人)'
)
)
;
-- 03.02 任职期内本人暴露
-- 取数与判定：按机构、工号和事件日匹配任职段，仅保留能唯一确认的职工 ID。
-- 输出与用途：事件一旦归到职工 ID，后续不再用工号回接，避免工号复用误标。
-- 临时表：tmp_infect_qctag_hrc_02_staff_identified_exposure
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_02_staff_identified_exposure;
CREATE TABLE tmp.tmp_infect_qctag_hrc_02_staff_identified_exposure
(
HOSPITAL_SOID varchar(64),
EMPL_ID varchar(64)
)
DISTRIBUTED BY (hospital_soid,
     empl_id);
INSERT INTO tmp.tmp_infect_qctag_hrc_02_staff_identified_exposure
(
HOSPITAL_SOID,
EMPL_ID
)
SELECT
exposure.hospital_soid,
MIN(staff.empl_id) AS empl_id
FROM
tmp.tmp_infect_qctag_hrc_02_staff_exposure_evidence AS exposure
INNER JOIN tmp.tmp_infect_qctag_hrc_02_staff_hrp_current_staff AS staff
ON staff.hospital_soid = exposure.hospital_soid
AND staff.staff_no = exposure.value_code
WHERE
staff.deleted_flag = '0'
AND CAST(exposure.occurred_at AS DATE) >= staff.work_start_date
AND (
staff.work_end_date IS NULL
OR CAST(exposure.occurred_at AS DATE) <= staff.work_end_date
)
GROUP BY
exposure.hospital_soid,
exposure.value_code,
exposure.occurred_at
HAVING
COUNT(DISTINCT staff.empl_id) = 1
;
-- 03.03 年内暴露职工
-- 按源机构和职工 ID 去重，供昨日快照一次关联。
-- 临时表：tmp_infect_qctag_hrc_02_staff_ytd_exposure
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_02_staff_ytd_exposure;
CREATE TABLE tmp.tmp_infect_qctag_hrc_02_staff_ytd_exposure
(
HOSPITAL_SOID varchar(64),
EMPL_ID varchar(64)
)
DISTRIBUTED BY (hospital_soid,
     empl_id);
INSERT INTO tmp.tmp_infect_qctag_hrc_02_staff_ytd_exposure
(
HOSPITAL_SOID,
EMPL_ID
)
SELECT DISTINCT
hospital_soid,
empl_id
FROM
tmp.tmp_infect_qctag_hrc_02_staff_identified_exposure
;
-- ============================================================
-- 09 最终结果与写入
-- ============================================================
-- 09.01 最终结果
-- 取数与判定：按原正式列顺序组合本批基础字段及标签；未命中标志沿原合同处理。
-- 输出与用途：后续在同一事务内清退本批旧键并写入，正式表和字段不变。
-- 临时表：tmp_infect_qctag_hrc_99_final
-- 人员：按HRP有效任职资料输出原昨日快照，期间护士人数仍需按任职段与统计期相交计算。
-- 暴露：bbe_flag只表示当年年初至昨日截止的本人有效暴露，不累计为任意期间人数。
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_99_final;
CREATE TABLE tmp.tmp_infect_qctag_hrc_99_final
(
REPORT_DETAIL_ID varchar(64),
STAT_DATE_AT varchar(8),
STAT_TYPE_NO varchar(64),
STAT_TYPE_NAME varchar(64),
STAT_SOURCE_NO varchar(64),
STAT_SOURCE_NAME varchar(64),
STAT_DAT_VER timestamp,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
EMPLOYEE_ID varchar(64),
EMPLOYEE_NO varchar(64),
EMPLOYEE_NAME varchar(128),
BBE_FLAG varchar(8),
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
INSERT INTO tmp.tmp_infect_qctag_hrc_99_final
(
REPORT_DETAIL_ID,
STAT_DATE_AT,
STAT_TYPE_NO,
STAT_TYPE_NAME,
STAT_SOURCE_NO,
STAT_SOURCE_NAME,
STAT_DAT_VER,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
EMPLOYEE_ID,
EMPLOYEE_NO,
EMPLOYEE_NAME,
BBE_FLAG,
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
staff_hrp_current_staff.empl_id || '|' || main.hosp_scope_soid || '|' || TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') || '|WIN60' AS report_detail_id,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS stat_date_at,
CAST('01' AS VARCHAR) AS stat_type_no,
CAST('日快照' AS VARCHAR) AS stat_type_name,
CAST('01' AS VARCHAR) AS stat_source_no,
CAST('人事任职及职业暴露' AS VARCHAR) AS stat_source_name,
CURRENT_TIMESTAMP AS stat_dat_ver,
CAST(NULL AS VARCHAR(64)) AS dept_id,
staff_hrp_current_staff.dept_no AS dept_no,
staff_hrp_current_staff.dept_name AS dept_name,
staff_hrp_current_staff.empl_id AS employee_id,
staff_hrp_current_staff.staff_no AS employee_no,
staff_hrp_current_staff.empl_name AS employee_name,
CASE 
WHEN exposure.empl_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS bbe_flag,
CAST(NULL AS VARCHAR(64)) AS hospital_area_id,
CAST(NULL AS VARCHAR(64)) AS hospital_area_no,
main.hosp_scope_soid AS hosp_scope_soid,
CAST(NULL AS VARCHAR(64)) AS hospital_soid,
CAST('WIN60' AS VARCHAR) AS sys_soid,
CAST(0 AS SMALLINT) AS is_del,
staff_hrp_current_staff.created_at AS created_at,
staff_hrp_current_staff.modified_at AS modified_at,
CAST('HRP/AERS' AS VARCHAR) AS sys_data_source,
CAST('0' AS VARCHAR) AS is_sync,
CLOCK_TIMESTAMP() AS local_created_at,
CLOCK_TIMESTAMP() AS local_modified_at,
staff_hrp_current_staff.local_table_created_at AS source_table_created_at,
CAST(CLOCK_TIMESTAMP() AS VARCHAR) AS local_table_created_at
FROM
tmp.tmp_infect_qctag_hrc_02_staff_hrp_current_staff AS staff_hrp_current_staff
INNER JOIN tmp.tmp_infect_qctag_hrc_main AS main
ON main.hospital_soid_text = staff_hrp_current_staff.hospital_soid
LEFT JOIN tmp.tmp_infect_qctag_hrc_02_staff_ytd_exposure AS exposure
ON exposure.hospital_soid = staff_hrp_current_staff.hospital_soid
AND exposure.empl_id = staff_hrp_current_staff.empl_id
WHERE
staff_hrp_current_staff.empl_type_code = '253535'
AND staff_hrp_current_staff.deleted_flag = '0'
AND staff_hrp_current_staff.work_start_date IS NOT NULL
AND (
staff_hrp_current_staff.work_end_date IS NULL
OR staff_hrp_current_staff.work_end_date >= staff_hrp_current_staff.work_start_date
)
;
-- ============================================================
-- 10 清退与写入
-- 清退范围：本批受影响就诊/患者的原机构、系统及业务键；人员作业重建昨日快照。
-- 写入结果：按原正式列顺序写入；清退、插入与键检查在同一事务内提交。
-- ============================================================
DELETE 
FROM public.infect_qctag_hrc AS target
USING tmp.tmp_infect_qctag_hrc_main AS main
WHERE target.sys_soid = 'WIN60'
AND target.stat_date_at = TO_CHAR(CURRENT_DATE - 1,
    'YYYYMMDD')
AND target.hosp_scope_soid = main.hosp_scope_soid
;
INSERT INTO public.infect_qctag_hrc
(
REPORT_DETAIL_ID,
     -- 报告明细标识
STAT_DATE_AT,
     -- 报告统计日期（系统昨日，YYYYMMDD）
STAT_TYPE_NO,
     -- 统计报告类型编号
STAT_TYPE_NAME,
     -- 统计报告类型名称
STAT_SOURCE_NO,
     -- 统计数据来源编号
STAT_SOURCE_NAME,
     -- 统计数据来源名称
STAT_DAT_VER,
     -- 数据刷新时间戳
DEPT_ID,
     -- 科室标识
DEPT_NO,
     -- 科室编号
DEPT_NAME,
     -- 科室名称
EMPLOYEE_ID,
     -- 员工标识
EMPLOYEE_NO,
     -- 员工编号
EMPLOYEE_NAME,
     -- 员工姓名
BBE_FLAG,
     -- 当年年初至昨日末本人血源性职业暴露标志
HOSPITAL_AREA_ID,
     -- 院区标识
HOSPITAL_AREA_NO,
     -- 院区编号
HOSP_SCOPE_SOID,
     -- 医疗机构SOID（源机构码唯一映射有效org.id）
HOSPITAL_SOID,
     -- 院区SOID（当前无已核实来源，保留空值）
SYS_SOID,
     -- 系统SOID
IS_DEL,
     -- 逻辑删除
CREATED_AT,
     -- 创建时间
MODIFIED_AT,
     -- 最后修改时间
SYS_DATA_SOURCE,
     -- 系统数据来源
IS_SYNC,
     -- 同步标志
LOCAL_CREATED_AT,
     -- 本地创建时间
LOCAL_MODIFIED_AT,
     -- 本地修改时间
SOURCE_TABLE_CREATED_AT,
     -- 源端审计时间（HRP的local_table_created_at）
LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
final.report_detail_id AS report_detail_id,
final.stat_date_at AS stat_date_at,
final.stat_type_no AS stat_type_no,
final.stat_type_name AS stat_type_name,
final.stat_source_no AS stat_source_no,
final.stat_source_name AS stat_source_name,
final.stat_dat_ver AS stat_dat_ver,
final.dept_id AS dept_id,
final.dept_no AS dept_no,
final.dept_name AS dept_name,
final.employee_id AS employee_id,
final.employee_no AS employee_no,
final.employee_name AS employee_name,
final.bbe_flag AS bbe_flag,
final.hospital_area_id AS hospital_area_id,
final.hospital_area_no AS hospital_area_no,
final.hosp_scope_soid AS hosp_scope_soid,
final.hospital_soid AS hospital_soid,
final.sys_soid AS sys_soid,
final.is_del AS is_del,
final.created_at AS created_at,
final.modified_at AS modified_at,
final.sys_data_source AS sys_data_source,
final.is_sync AS is_sync,
final.local_created_at AS local_created_at,
final.local_modified_at AS local_modified_at,
final.source_table_created_at AS source_table_created_at,
final.local_table_created_at AS local_table_created_at
FROM
tmp.tmp_infect_qctag_hrc_99_final AS final
;
COMMIT;
```

## 子作业 2 (job500791176669423620 - INFECT_QCTAG_INP_ENC_60)

目标表：PUBLIC.INFECT_QCTAG_INP_ENC


```sql
-- ============================================================
-- INFECT_QCTAG_INP_ENC 感染性疾病专业HDW抽取脚本
-- 目标表：public.infect_qctag_inp_enc
-- 数据源：Win60住院就诊、诊断、医嘱、病历及药品映射；LIS/微生物；公共组织/字典；目标库：public。
-- ============================================================
-- ============================================================
-- 00 增量与正式键
-- ============================================================
-- 00.01a 业务源变更就诊键
-- 先按各来源修改时间收集受影响的源医院和就诊号，保留删除及映射变更触发。
-- 临时表：tmp_infect_qctag_inp_enc_00_changed_encounters
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_00_changed_encounters;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_00_changed_encounters
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0)
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_00_changed_encounters
(
HOSPITAL_SOID,
ENCOUNTER_ID
)
SELECT
inp_cli_order.hospital_soid,
inp_cli_order.encounter_id
FROM ods_win60.basic_data_mapping AS basic_data_mapping
CROSS 
JOIN ods_win60.inp_cli_order_item AS inp_cli_order_item
CROSS 
JOIN ods_win60.inp_cli_order AS inp_cli_order
WHERE
basic_data_mapping.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND inp_cli_order_item.hospital_soid = inp_cli_order.hospital_soid
AND inp_cli_order_item.cli_order_id = inp_cli_order.cli_order_id
AND basic_data_mapping.hospital_soid = inp_cli_order_item.hospital_soid
AND basic_data_mapping.his_basic_data_id = inp_cli_order_item.cs_id
UNION
SELECT
inp_cli_order.hospital_soid,
inp_cli_order.encounter_id
FROM ods_win60.inp_cli_order AS inp_cli_order
WHERE
inp_cli_order.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
inp_cli_order.hospital_soid,
inp_cli_order.encounter_id
FROM ods_win60.inp_cli_order_item AS inp_cli_order_item
CROSS 
JOIN ods_win60.inp_cli_order AS inp_cli_order
WHERE
inp_cli_order_item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND inp_cli_order_item.hospital_soid = inp_cli_order.hospital_soid
AND inp_cli_order_item.cli_order_id = inp_cli_order.cli_order_id
UNION
SELECT
inp_patient_enc_diagnosis.hospital_soid,
inp_patient_enc_diagnosis.encounter_id
FROM ods_win60.inp_patient_enc_diagnosis AS inp_patient_enc_diagnosis
WHERE
inp_patient_enc_diagnosis.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
inpatient_emr_set.hospital_soid,
inpatient_emr_set.encounter_id
FROM ods_win60.inpatient_emr_content AS inpatient_emr_content
CROSS 
JOIN ods_win60.inpatient_emr_set AS inpatient_emr_set
WHERE
inpatient_emr_content.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND inpatient_emr_content.hospital_soid = inpatient_emr_set.hospital_soid
AND inpatient_emr_content.inp_emr_set_id = inpatient_emr_set.inp_emr_set_id
UNION
SELECT
inpatient_emr_set.hospital_soid,
inpatient_emr_set.encounter_id
FROM ods_win60.inpatient_emr_set AS inpatient_emr_set
WHERE
inpatient_emr_set.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
inp_cli_order.hospital_soid,
inp_cli_order.encounter_id
FROM ods_win60.med_insur_basic_data AS med_insur_basic_data
CROSS 
JOIN ods_win60.inp_cli_order_item AS inp_cli_order_item
CROSS 
JOIN ods_win60.inp_cli_order AS inp_cli_order
CROSS 
JOIN ods_win60.basic_data_mapping AS basic_data_mapping
WHERE
med_insur_basic_data.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND inp_cli_order_item.hospital_soid = inp_cli_order.hospital_soid
AND inp_cli_order_item.cli_order_id = inp_cli_order.cli_order_id
AND basic_data_mapping.hospital_soid = inp_cli_order_item.hospital_soid
AND basic_data_mapping.his_basic_data_id = inp_cli_order_item.cs_id
AND med_insur_basic_data.hospital_soid = basic_data_mapping.hospital_soid
AND med_insur_basic_data.med_insur_basic_data_id = basic_data_mapping.med_insur_basic_data_id
UNION
SELECT
inp_cli_order.hospital_soid,
inp_cli_order.encounter_id
FROM ods_win60.med_insur_medicine AS med_insur_medicine
CROSS 
JOIN ods_win60.inp_cli_order_item AS inp_cli_order_item
CROSS 
JOIN ods_win60.inp_cli_order AS inp_cli_order
CROSS 
JOIN ods_win60.basic_data_mapping AS basic_data_mapping
WHERE
med_insur_medicine.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND inp_cli_order_item.hospital_soid = inp_cli_order.hospital_soid
AND inp_cli_order_item.cli_order_id = inp_cli_order.cli_order_id
AND basic_data_mapping.hospital_soid = inp_cli_order_item.hospital_soid
AND basic_data_mapping.his_basic_data_id = inp_cli_order_item.cs_id
AND med_insur_medicine.hospital_soid = basic_data_mapping.hospital_soid
AND med_insur_medicine.med_insur_basic_data_id = basic_data_mapping.med_insur_basic_data_id
UNION
SELECT
inp_cli_order.hospital_soid,
inp_cli_order.encounter_id
FROM ods_win60.medicine AS medicine
CROSS 
JOIN ods_win60.inp_cli_order_item AS inp_cli_order_item
CROSS 
JOIN ods_win60.inp_cli_order AS inp_cli_order
WHERE
medicine.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND inp_cli_order_item.hospital_soid = inp_cli_order.hospital_soid
AND inp_cli_order_item.cli_order_id = inp_cli_order.cli_order_id
AND medicine.hospital_soid = inp_cli_order_item.hospital_soid
AND medicine.cs_id = inp_cli_order_item.cs_id
UNION
SELECT
inp_cli_order.hospital_soid,
inp_cli_order.encounter_id
FROM ods_win60.medicine_detail AS medicine_detail
CROSS 
JOIN ods_win60.inp_cli_order_item AS inp_cli_order_item
CROSS 
JOIN ods_win60.inp_cli_order AS inp_cli_order
CROSS 
JOIN ods_win60.medicine AS medicine
WHERE
medicine_detail.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND inp_cli_order_item.hospital_soid = inp_cli_order.hospital_soid
AND inp_cli_order_item.cli_order_id = inp_cli_order.cli_order_id
AND medicine_detail.hospital_soid = medicine.hospital_soid
AND medicine_detail.medicine_id = medicine.medicine_id
AND medicine.hospital_soid = inp_cli_order_item.hospital_soid
AND medicine.cs_id = inp_cli_order_item.cs_id
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_00_changed_encounters;
-- 00.01b 检验变更关联键
-- LIS 收集医院内就诊号和患者号，微生物只收集医院内就诊号；各路去重。
-- 临时表：tmp_infect_qctag_inp_enc_00_changed_lab_keys
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_00_changed_lab_keys;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_00_changed_lab_keys
(
HOSPITAL_SOID numeric(19,
    0),
KEY_KIND text,
BUSINESS_KEY numeric(19,
    0)
)
DISTRIBUTED BY (hospital_soid,
    business_key);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_00_changed_lab_keys
(
HOSPITAL_SOID,
KEY_KIND,
BUSINESS_KEY
)
SELECT
CASE 
WHEN lis_list.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(lis_list.hospitalcode AS numeric(19,
    0)) 
END,
key_type.kind,
CASE 
WHEN (
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST((
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) AS numeric(19,
    0)) 
END
FROM ods_wn_lis.lis_item AS lis_item
CROSS 
JOIN ods_wn_lis.lis_list AS lis_list
INNER JOIN ods_wn_lis.lis_result AS lis_result
ON lis_result.hospitalcode = lis_list.hospitalcode
AND lis_result.applyno = lis_list.applyno
AND lis_result.itemcode = lis_item.itemcode
CROSS 
JOIN UNNEST(ARRAY['E',
     'P']) AS key_type(kind)
WHERE
lis_item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND lis_item.hospitalcode = lis_list.hospitalcode
AND lis_list.hospitalcode IS NOT NULL
AND 
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END IS NOT NULL
UNION
SELECT
CASE 
WHEN lis_list.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(lis_list.hospitalcode AS numeric(19,
    0)) 
END,
key_type.kind,
CASE 
WHEN (
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST((
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) AS numeric(19,
    0)) 
END
FROM ods_wn_lis.lis_list AS lis_list
CROSS 
JOIN UNNEST(ARRAY['E',
     'P']) AS key_type(kind)
WHERE
lis_list.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND lis_list.hospitalcode IS NOT NULL
AND 
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END IS NOT NULL
UNION
SELECT
CASE 
WHEN lis_list.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(lis_list.hospitalcode AS numeric(19,
    0)) 
END,
key_type.kind,
CASE 
WHEN (
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST((
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) AS numeric(19,
    0)) 
END
FROM ods_wn_lis.lis_result AS lis_result
CROSS 
JOIN ods_wn_lis.lis_list AS lis_list
CROSS 
JOIN UNNEST(ARRAY['E',
     'P']) AS key_type(kind)
WHERE
lis_result.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND lis_result.hospitalcode = lis_list.hospitalcode
AND lis_result.applyno = lis_list.applyno
AND lis_list.hospitalcode IS NOT NULL
AND 
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_appraisalorganism AS mis_appraisalorganism
CROSS 
JOIN ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_appraisalorganism.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND CAST(mis_appraisalorganism.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_culture AS mis_culture
CROSS 
JOIN ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_culture.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND CAST(mis_culture.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_cultureresult AS mis_cultureresult
CROSS 
JOIN ods_wn_lis.mis_culture AS mis_culture
CROSS 
JOIN ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_cultureresult.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND CAST(mis_cultureresult.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_cultureresult.cultureid = mis_culture.cultureid
AND CAST(mis_culture.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_report AS mis_report
CROSS 
JOIN ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_report.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND CAST(mis_report.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_sample.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_tentative AS mis_tentative
CROSS 
JOIN ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_tentative.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND CAST(mis_tentative.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_00_changed_lab_keys;
-- 00.01 增量范围
-- 取数与判定：按源医院和就诊号或患者号匹配本批变更，保留实际就诊键及原机构映射。
-- 输出与用途：为后续重算与旧结果清退提供范围。
-- 临时表：tmp_infect_qctag_inp_enc_main
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_main;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_main
(
RAW_HOSPITAL_SOID numeric(19,
    0),
HOSPITAL_SOID_TEXT varchar(64),
RAW_PERSON_ID numeric(19,
    0),
RAW_ENCOUNTER_ID numeric(19,
    0),
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_AREA_TEXT varchar(64),
HOSP_SCOPE_SOID varchar,
PERSON_ID_TEXT varchar(64)
)
DISTRIBUTED BY (raw_hospital_soid,
    raw_encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_main
(
RAW_HOSPITAL_SOID,
HOSPITAL_SOID_TEXT,
RAW_PERSON_ID,
RAW_ENCOUNTER_ID,
ENCOUNTER_ID_TEXT,
HOSPITAL_AREA_TEXT,
HOSP_SCOPE_SOID,
PERSON_ID_TEXT
)
SELECT DISTINCT
inpatient_encounter.hospital_soid AS raw_hospital_soid,
CAST(inpatient_encounter.hospital_soid AS VARCHAR) AS hospital_soid_text,
inpatient_encounter.person_id AS raw_person_id,
inpatient_encounter.encounter_id AS raw_encounter_id,
CAST(inpatient_encounter.encounter_id AS VARCHAR) AS encounter_id_text,
CAST(inpatient_encounter.source_hospital_area_id AS VARCHAR) AS hospital_area_text,
CAST(COALESCE(
(
SELECT
org.id
FROM public.basedata_organization AS org
WHERE
org.code = CAST(inpatient_encounter.hospital_soid AS VARCHAR)
AND org.is_del = '0'
),
'1'
) AS VARCHAR) AS hosp_scope_soid,
CAST(inpatient_encounter.person_id AS VARCHAR) AS person_id_text
FROM
ods_win60.inpatient_encounter AS inpatient_encounter
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_00_changed_encounters AS changed
ON changed.hospital_soid = inpatient_encounter.hospital_soid
AND changed.encounter_id = inpatient_encounter.encounter_id
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_00_changed_lab_keys AS lab_visit
ON lab_visit.hospital_soid = inpatient_encounter.hospital_soid
AND lab_visit.key_kind = 'E'
AND lab_visit.business_key = inpatient_encounter.encounter_id
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_00_changed_lab_keys AS lab_person
ON lab_person.hospital_soid = inpatient_encounter.hospital_soid
AND lab_person.key_kind = 'P'
AND lab_person.business_key = inpatient_encounter.person_id
WHERE
inpatient_encounter.hospital_soid IS NOT NULL
AND inpatient_encounter.encounter_id IS NOT NULL
AND (
inpatient_encounter.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR changed.hospital_soid IS NOT NULL
OR lab_visit.hospital_soid IS NOT NULL
OR lab_person.hospital_soid IS NOT NULL
)
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_main;
-- 00.02 正式键归属核验
-- 取数与判定：核同号就诊或患者在不同源医院映射到机构键后的归属。
-- 输出与用途：同一正式键出现多源归属时由唯一索引拒绝并回滚。
-- 临时表：tmp_infect_qctag_inp_enc_00_key_ownership
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_00_key_ownership;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_00_key_ownership
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID_TEXT varchar(64),
HOSP_SCOPE_SOID varchar(255)
)
DISTRIBUTED BY (encounter_id_text,
    hosp_scope_soid);
-- 分布键说明：Greenplum唯一索引必须包含全部分布键；本表按唯一索引的业务键及机构键分布，保留跨源正式键冲突校验。
INSERT INTO tmp.tmp_infect_qctag_inp_enc_00_key_ownership
(
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID
)
SELECT DISTINCT
other.hospital_soid,
CAST(other.encounter_id AS VARCHAR) AS encounter_id_text,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS hosp_scope_soid
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN ods_win60.inpatient_encounter AS other
ON other.encounter_id = main.raw_encounter_id
LEFT JOIN public.basedata_organization AS org
ON CAST(other.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
;
-- ============================================================
-- 01 基础资料
-- ============================================================
-- 01.01 基础就诊
-- 取数与判定：只读取本脚本对应的住院或门诊主表；映射有效机构、院区和字典。
-- 输出与用途：保留原就诊粒度、原字段取值及供判定使用的原始键和时间。
-- 临时表：tmp_infect_qctag_inp_enc_01_base
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_01_base;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_01_base
(
ADMITTED_AT timestamp,
BIRTH_DATE timestamp,
CREATED_AT timestamp,
CURRENT_STATUS varchar(64),
DEPT_ID varchar(64),
DEPT_NAME varchar(256),
DEPT_NO varchar(64),
DISCHARGE_OUTCOME_CODE varchar(64),
DISCHARGE_OUTCOME_NAME varchar(512),
DISCHARGE_OUTCOME_NO varchar(256),
DISCHARGED_AT timestamp,
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NAME varchar(512),
ENCOUNTER_TYPE_NO varchar(256),
FULL_NAME varchar(256),
HOSP_SCOPE_SOID varchar(255),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSPITAL_SOID varchar(255),
IS_DEL smallint,
IS_SYNC varchar(1),
LOCAL_CREATED_AT timestamp with time zone,
LOCAL_MODIFIED_AT timestamp with time zone,
LOCAL_TABLE_CREATED_AT varchar,
MODIFIED_AT timestamp,
PERSON_ID varchar(64),
RAW_ADMITTED_AT timestamp,
RAW_ENCOUNTER_ID numeric(19,
    0),
RAW_HOSPITAL_SOID numeric(19,
    0),
RAW_PERSON_ID numeric(19,
    0),
SOURCE_TABLE_CREATED_AT varchar,
STAT_DATE date,
SYS_DATA_SOURCE varchar(3),
SYS_SOID varchar(5),
SOURCE_HOSPITAL_TEXT varchar(64),
SCOPE_ENCOUNTER_TYPE varchar(8)
)
DISTRIBUTED BY (raw_hospital_soid,
    raw_encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_01_base
(
ADMITTED_AT,
BIRTH_DATE,
CREATED_AT,
CURRENT_STATUS,
DEPT_ID,
DEPT_NAME,
DEPT_NO,
DISCHARGE_OUTCOME_CODE,
DISCHARGE_OUTCOME_NAME,
DISCHARGE_OUTCOME_NO,
DISCHARGED_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NAME,
ENCOUNTER_TYPE_NO,
FULL_NAME,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSPITAL_SOID,
IS_DEL,
IS_SYNC,
LOCAL_CREATED_AT,
LOCAL_MODIFIED_AT,
LOCAL_TABLE_CREATED_AT,
MODIFIED_AT,
PERSON_ID,
RAW_ADMITTED_AT,
RAW_ENCOUNTER_ID,
RAW_HOSPITAL_SOID,
RAW_PERSON_ID,
SOURCE_TABLE_CREATED_AT,
STAT_DATE,
SYS_DATA_SOURCE,
SYS_SOID,
SOURCE_HOSPITAL_TEXT,
SCOPE_ENCOUNTER_TYPE
)
SELECT
source.first_admitted_to_ward_at AS admitted_at,
source.birth_date AS birth_date,
source.created_at AS created_at,
CAST(source.inpatient_status AS VARCHAR) AS current_status,
CAST(source.current_dept_id AS VARCHAR) AS dept_id,
source.current_dept_name AS dept_name,
source.current_dept_no AS dept_no,
CAST(source.discharge_outcome_code AS VARCHAR) AS discharge_outcome_code,
disc_vs.value_desc AS discharge_outcome_name,
disc_vs.value_no AS discharge_outcome_no,
source.discharged_from_hospital_at AS discharged_at,
main.encounter_id_text AS encounter_id,
CAST(source.encounter_type_code AS VARCHAR) AS encounter_type_code,
enc_vs.value_desc AS encounter_type_name,
enc_vs.value_no AS encounter_type_no,
source.full_name AS full_name,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS hosp_scope_soid,
main.hospital_area_text AS hospital_area_id,
main.hospital_area_text AS hospital_area_no,
hos.id AS hospital_soid,
CAST(0 AS SMALLINT) AS is_del,
CAST('0' AS VARCHAR) AS is_sync,
CLOCK_TIMESTAMP() AS local_created_at,
CLOCK_TIMESTAMP() AS local_modified_at,
CAST(CLOCK_TIMESTAMP() AS VARCHAR) AS local_table_created_at,
source.modified_at AS modified_at,
CAST(source.person_id AS VARCHAR) AS person_id,
source.admitted_at AS raw_admitted_at,
main.raw_encounter_id AS raw_encounter_id,
main.raw_hospital_soid AS raw_hospital_soid,
source.person_id AS raw_person_id,
CAST(source.lake_modified_at AS VARCHAR) AS source_table_created_at,
CAST(source.discharged_from_hospital_at AS DATE) AS stat_date,
CAST('ODS' AS VARCHAR) AS sys_data_source,
CAST('WIN60' AS VARCHAR) AS sys_soid,
CAST(main.raw_hospital_soid AS VARCHAR) AS source_hospital_text,
CAST('INP' AS VARCHAR) AS scope_encounter_type
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN ods_win60.inpatient_encounter AS source
ON source.hospital_soid = main.raw_hospital_soid
AND source.encounter_id = main.raw_encounter_id
LEFT JOIN public.basedata_organization AS org
ON main.hospital_soid_text = org.code 
AND org.is_del = '0'
LEFT JOIN public.basedata_organization AS hos
ON main.hospital_area_text = hos.code 
AND hos.is_del = '0'
LEFT JOIN public.value_set AS enc_vs
ON CAST(source.encounter_type_code AS VARCHAR) = enc_vs.value_id
LEFT JOIN public.value_set AS disc_vs
ON CAST(source.discharge_outcome_code AS VARCHAR) = disc_vs.value_id
WHERE
source.is_del = 0 
AND COALESCE(source.lake_del_flag,
     0) = 0
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_01_base;
-- ============================================================
-- 02 诊断与适用范围
-- ============================================================
-- 02.01 诊断记录
-- 取数与判定：读取有效诊断并归一编码；同时保留主诊断优先级、日期与腹泻排除条件。
-- 输出与用途：为疾病FLAG和主诊断字段共用同一批诊断事实。
-- 临时表：tmp_infect_qctag_inp_enc_02_diagnosis_records
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_02_diagnosis_records;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_02_diagnosis_records
(
DIAGNOSIS_CODE numeric(19,
    0),
DIAGNOSIS_DATE timestamp,
DIAGNOSIS_DESC varchar(2048),
DIAGNOSIS_NO text,
DIARRHEA_EXCLUSION_OK boolean,
ENCOUNTER_ID numeric(19,
    0),
HOSPITAL_SOID numeric(19,
    0),
PRIMARY_DIAGNOSIS boolean,
RAW_DIAGNOSIS_NO varchar(512),
RN bigint
);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_02_diagnosis_records
(
DIAGNOSIS_CODE,
DIAGNOSIS_DATE,
DIAGNOSIS_DESC,
DIAGNOSIS_NO,
DIARRHEA_EXCLUSION_OK,
ENCOUNTER_ID,
HOSPITAL_SOID,
PRIMARY_DIAGNOSIS,
RAW_DIAGNOSIS_NO,
RN
)
SELECT
dx.diagnosis_code,
dx.diagnosis_date,
dx.diagnosis_desc,
UPPER(TRIM(dx.diagnosis_no)) AS diagnosis_no,
(
NOT COALESCE(dx.diagnosis_prefix_name,
     '') ~ '(疑似|待排|排除|考虑)'
AND NOT COALESCE(dx.diagnosis_suffix_name,
     '') ~ '(疑似|待排|排除|考虑)'
AND NOT COALESCE(dx.diagnosis_desc,
     '') ~ '(疑似|待排|已排除|非感染性)(为|诊断|的|感染性|急性|细菌性|病毒性|[:：[:space:]]){0,
    3}(腹泻|霍乱|伤寒|痢疾|胃肠炎|小肠炎|结肠炎|肠炎)|(腹泻|霍乱|伤寒|痢疾|胃肠炎|小肠炎|结肠炎|肠炎)[?？]'
AND NOT COALESCE(dx.diagnosis_desc,
     '') ~ '(未见|否认|没有|不伴|无)(明显|相关|感染性|急性|持续性|水样|血性|黏液性){0,
    3}(腹泻|霍乱|伤寒|痢疾|胃肠炎|小肠炎|结肠炎|肠炎)'
) AS diarrhea_exclusion_ok,
dx.encounter_id AS encounter_id,
dx.hospital_soid,
(
dx.diagnosis_pri_sec_code = 98451
) AS primary_diagnosis,
dx.diagnosis_no AS raw_diagnosis_no,
ROW_NUMBER() OVER (
PARTITION BY dx.hospital_soid,
     dx.encounter_id
ORDER BY 
CASE 
WHEN dx.diagnosis_pri_sec_code = 98451 
THEN 0 
ELSE 1 
END,
     COALESCE(dx.seq_no,
     999999),
     dx.diagnosis_no
) AS rn
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN ods_win60.inp_patient_enc_diagnosis AS dx
ON main.raw_hospital_soid = dx.hospital_soid
AND main.raw_encounter_id = dx.encounter_id
WHERE
dx.is_del = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0
;
-- 02.02 诊断标签
-- 取数与判定：按就诊汇总流感、感染性腹泻与HCV诊断；主诊断另按已确认代码优先选取。
-- 输出与用途：输出本就诊诊断FLAG及主诊断代码、编码和名称。
-- 临时表：tmp_infect_qctag_inp_enc_02_diagnosis
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_02_diagnosis;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_02_diagnosis
(
DIARR_DIAG_FLAG varchar(8),
ENCOUNTER_ID numeric(19,
    0),
FLU_DIAG_FLAG varchar(8),
HCV_DIAG_FLAG varchar(8),
HOSPITAL_SOID numeric(19,
    0),
MAIN_DX_CODE numeric(19,
    0),
MAIN_DX_NAME varchar(2048),
MAIN_DX_NO text
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_02_diagnosis
(
DIARR_DIAG_FLAG,
ENCOUNTER_ID,
FLU_DIAG_FLAG,
HCV_DIAG_FLAG,
HOSPITAL_SOID,
MAIN_DX_CODE,
MAIN_DX_NAME,
MAIN_DX_NO
)
SELECT
CASE
WHEN BOOL_OR(
(
SUBSTRING(diagnosis_no 
FROM 1 FOR 3) BETWEEN 'A00' 
AND 'A09'
AND diagnosis_no NOT LIKE 'A02.1%'
AND diagnosis_no NOT LIKE 'A02.2%'
AND NOT diagnosis_no ~ '^A06[.][4-8]'
)
AND diarrhea_exclusion_ok
)
THEN '98175'
ELSE '98176'
END AS diarr_diag_flag,
encounter_id,
CASE
WHEN BOOL_OR(SUBSTRING(raw_diagnosis_no 
FROM 1 FOR 3) IN ('J09',
     'J10',
     'J11'))
THEN '98175'
ELSE '98176'
END AS flu_diag_flag,
CASE
WHEN BOOL_OR(diagnosis_no LIKE 'B17.1%' 
OR diagnosis_no LIKE 'B18.2%')
THEN '98175'
ELSE '98176'
END AS hcv_diag_flag,
hospital_soid,
MAX(
CASE 
WHEN rn = 1 
AND primary_diagnosis 
THEN diagnosis_code 
END) AS main_dx_code,
MAX(
CASE 
WHEN rn = 1 
AND primary_diagnosis 
THEN diagnosis_desc 
END) AS main_dx_name,
MAX(
CASE 
WHEN rn = 1 
AND primary_diagnosis 
THEN diagnosis_no 
END) AS main_dx_no
FROM
tmp.tmp_infect_qctag_inp_enc_02_diagnosis_records
GROUP BY
hospital_soid,
encounter_id
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_02_diagnosis;
-- 02.03 住院流感范围
-- 取数与判定：筛选本批有效住院流感就诊，保留本项入出院时间与转归。
-- 输出与用途：为重症及死亡证据提供住院窗口。
-- 临时表：tmp_infect_qctag_inp_enc_09_severe_death_flu_visits
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_09_severe_death_flu_visits;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_09_severe_death_flu_visits
(
ADMITTED_AT timestamp,
DISCHARGE_OUTCOME_CODE numeric(19,
    0),
DISCHARGED_AT timestamp,
ENCOUNTER_ID numeric(19,
    0),
HOSPITAL_SOID numeric(19,
    0),
PERSON_ID numeric(19,
    0)
);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_09_severe_death_flu_visits
(
ADMITTED_AT,
DISCHARGE_OUTCOME_CODE,
DISCHARGED_AT,
ENCOUNTER_ID,
HOSPITAL_SOID,
PERSON_ID
)
SELECT DISTINCT
inpatient.admitted_at,
inpatient.discharge_outcome_code,
inpatient.discharged_from_hospital_at AS discharged_at,
inpatient.encounter_id,
inpatient.hospital_soid,
inpatient.person_id
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN ods_win60.inpatient_encounter AS inpatient
ON main.raw_hospital_soid = inpatient.hospital_soid
AND main.raw_encounter_id = inpatient.encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_02_diagnosis AS diagnosis
ON diagnosis.hospital_soid = inpatient.hospital_soid
AND diagnosis.encounter_id = inpatient.encounter_id
AND diagnosis.flu_diag_flag = '98175'
WHERE
inpatient.hospital_soid = inpatient.hospital_soid
AND inpatient.is_del = 0
AND COALESCE(inpatient.lake_del_flag,
     0) = 0
AND inpatient.discharged_from_hospital_at >= CAST('-infinity' AS TIMESTAMP)
AND inpatient.discharged_from_hospital_at IS NOT NULL
;
-- ============================================================
-- 03 医嘱与治疗事实
-- ============================================================
-- 03.01 公共药品分类
-- 取数与判定：按受影响医院准备药品档案和药品明细，保留原有效性与抗菌等级所需字段。
-- 输出与用途：供抗菌治疗及药品分类判定复用，不因患者数重复展开目录。
-- 临时表：tmp_infect_qctag_inp_enc_03_medicine_source
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_03_medicine_source;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_03_medicine_source
(
P_CS_ID numeric(19,
    0),
P_HOSPITAL_SOID numeric(19,
    0)
)
DISTRIBUTED BY (p_hospital_soid,
    p_cs_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_03_medicine_source
(
P_CS_ID,
P_HOSPITAL_SOID
)
SELECT DISTINCT
medicine_detail.cs_id,
medicine_detail.hospital_soid
FROM
ods_win60.medicine AS medicine_detail
INNER JOIN ods_win60.medicine_detail AS detail
ON medicine_detail.hospital_soid = detail.hospital_soid
AND medicine_detail.medicine_id = detail.medicine_id
WHERE
(
(
(
medicine_detail.is_del = 0
AND COALESCE(medicine_detail.lake_del_flag,
     0) = 0
AND detail.antibactrl_level_code IN (138399,
     138400,
     138401,
     399632529,
     399632530)
)
AND detail.is_del = 0
AND COALESCE(detail.lake_del_flag,
     0) = 0
)
AND (
detail.hospital_soid = medicine_detail.hospital_soid
AND detail.medicine_id = medicine_detail.medicine_id
)
)
AND EXISTS(
SELECT 1
FROM tmp.tmp_infect_qctag_inp_enc_main AS main
WHERE main.raw_hospital_soid = medicine_detail.hospital_soid
)
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_03_medicine_source;
-- 03.02 公共医嘱明细
-- 取数与判定：医嘱主表与项目按医院及医嘱键关联，只准备一次本批明细。
-- 输出与用途：各指标继续分别检查有效状态、删除、用途、途径和时间条件。
-- 临时表：tmp_infect_qctag_inp_enc_03_order_source
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_03_order_source;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_03_order_source
(
P_CLI_ORDER_GROUP_NO numeric(38,
    0),
P_CLI_ORDER_ID numeric(19,
    0),
P_CLI_ORDER_SCENARIO_CODE numeric(19,
    0),
P_CLI_ORDER_STATUS numeric(19,
    0),
P_CREATED_AT timestamp,
P_DAYS_OF_USE numeric(38,
    0),
P_DOSAGE_ROUTE_CODE numeric(19,
    0),
P_ENCOUNTER_ID numeric(19,
    0),
P_HOSPITAL_SOID numeric(19,
    0),
P_IS_DEL numeric(6,
    0),
P_LAKE_DEL_FLAG integer,
P_MODIFIED_AT timestamp,
P_PRESCRIBED_AT timestamp,
P_START_AT timestamp,
P_TERMINATED_AT timestamp,
D_ADVICE varchar(512),
D_CLI_ORDER_ID numeric(19,
    0),
D_CLI_ORDER_ITEM_ID numeric(19,
    0),
D_CREATED_AT timestamp,
D_CS_ID numeric(19,
    0),
D_CS_NAME varchar(256),
D_DOSAGE_ROUTE_CODE numeric(19,
    0),
D_DRUG_USE_INTENTION_CODE numeric(19,
    0),
D_ENCOUNTER_ID numeric(19,
    0),
D_GOODS_NAME varchar(256),
D_HOSPITAL_SOID numeric(19,
    0),
D_IS_DEL numeric(6,
    0),
D_LAKE_DEL_FLAG integer,
D_MODIFIED_AT timestamp,
D_ORDER_ITEM_CONTENT varchar(512)
)
DISTRIBUTED BY (p_hospital_soid,
    p_encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_03_order_source
(
P_CLI_ORDER_GROUP_NO,
P_CLI_ORDER_ID,
P_CLI_ORDER_SCENARIO_CODE,
P_CLI_ORDER_STATUS,
P_CREATED_AT,
P_DAYS_OF_USE,
P_DOSAGE_ROUTE_CODE,
P_ENCOUNTER_ID,
P_HOSPITAL_SOID,
P_IS_DEL,
P_LAKE_DEL_FLAG,
P_MODIFIED_AT,
P_PRESCRIBED_AT,
P_START_AT,
P_TERMINATED_AT,
D_ADVICE,
D_CLI_ORDER_ID,
D_CLI_ORDER_ITEM_ID,
D_CREATED_AT,
D_CS_ID,
D_CS_NAME,
D_DOSAGE_ROUTE_CODE,
D_DRUG_USE_INTENTION_CODE,
D_ENCOUNTER_ID,
D_GOODS_NAME,
D_HOSPITAL_SOID,
D_IS_DEL,
D_LAKE_DEL_FLAG,
D_MODIFIED_AT,
D_ORDER_ITEM_CONTENT
)
SELECT
p.cli_order_group_no AS p_cli_order_group_no,
p.cli_order_id AS p_cli_order_id,
p.cli_order_scenario_code AS p_cli_order_scenario_code,
p.cli_order_status AS p_cli_order_status,
p.created_at AS p_created_at,
p.days_of_use AS p_days_of_use,
p.dosage_route_code AS p_dosage_route_code,
p.encounter_id AS p_encounter_id,
p.hospital_soid AS p_hospital_soid,
p.is_del AS p_is_del,
p.lake_del_flag AS p_lake_del_flag,
p.modified_at AS p_modified_at,
p.prescribed_at AS p_prescribed_at,
p.start_at AS p_start_at,
p.terminated_at AS p_terminated_at,
d.advice AS d_advice,
d.cli_order_id AS d_cli_order_id,
d.cli_order_item_id AS d_cli_order_item_id,
d.created_at AS d_created_at,
d.cs_id AS d_cs_id,
d.cs_name AS d_cs_name,
d.dosage_route_code AS d_dosage_route_code,
d.drug_use_intention_code AS d_drug_use_intention_code,
d.encounter_id AS d_encounter_id,
d.goods_name AS d_goods_name,
d.hospital_soid AS d_hospital_soid,
d.is_del AS d_is_del,
d.lake_del_flag AS d_lake_del_flag,
d.modified_at AS d_modified_at,
d.order_item_content AS d_order_item_content
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN ods_win60.inp_cli_order AS p
ON main.raw_hospital_soid = p.hospital_soid
AND main.raw_encounter_id = p.encounter_id
INNER JOIN ods_win60.inp_cli_order_item AS d
ON p.hospital_soid = d.hospital_soid 
AND p.cli_order_id = d.cli_order_id
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_03_order_source;
-- 03.03a HCV药名规范化
-- 按原有效医嘱条件取可能命名的药项，组分及完整复方共用同一规范化名称。
-- 临时表：tmp_infect_qctag_inp_enc_08_hcv_drug_name
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_name;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_name
(
ENCOUNTER_ID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8),
HOSPITAL_SOID numeric(19,
    0),
ORDER_ITEM_ID varchar(64),
PERSON_ID numeric(19,
    0),
PRESCRIBED_AT timestamp,
SCHEME_GROUP text,
TREATMENT_END timestamp,
TREATMENT_START timestamp,
DRUG_NAME text
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_name
(
ENCOUNTER_ID,
ENCOUNTER_TYPE,
HOSPITAL_SOID,
ORDER_ITEM_ID,
PERSON_ID,
PRESCRIBED_AT,
SCHEME_GROUP,
TREATMENT_END,
TREATMENT_START,
DRUG_NAME
)
SELECT
base.raw_encounter_id AS encounter_id,
CAST('INP' AS VARCHAR) AS encounter_type,
base.raw_hospital_soid AS hospital_soid,
CAST(order_detail.d_cli_order_item_id AS VARCHAR) AS order_item_id,
base.raw_person_id AS person_id,
order_detail.p_prescribed_at AS prescribed_at,
CASE
WHEN order_detail.p_cli_order_group_no > 0
THEN CAST('GROUP:' AS VARCHAR) || CAST(order_detail.p_cli_order_group_no AS VARCHAR) || ':' || CAST(CAST(order_detail.p_prescribed_at AS DATE) AS VARCHAR)
ELSE CAST('ORDER:' AS VARCHAR) || CAST(order_detail.p_cli_order_id AS VARCHAR)
END AS scheme_group,
CASE
WHEN order_detail.p_terminated_at IS NOT NULL 
AND order_detail.p_days_of_use > 0
THEN LEAST(
order_detail.p_terminated_at,
COALESCE(order_detail.p_start_at,
     order_detail.p_prescribed_at) + order_detail.p_days_of_use * INTERVAL '1 DAY'
)
WHEN order_detail.p_terminated_at IS NOT NULL
THEN order_detail.p_terminated_at
WHEN order_detail.p_days_of_use > 0
THEN COALESCE(order_detail.p_start_at,
     order_detail.p_prescribed_at) + order_detail.p_days_of_use * INTERVAL '1 DAY'
END AS treatment_end,
COALESCE(order_detail.p_start_at,
     order_detail.p_prescribed_at) AS treatment_start,
REGEXP_REPLACE(
CONCAT_WS(' ',
     medicine.commodity_name_chinese,
     order_detail.d_cs_name),
'[[:space:]（）()＋+/_－—-]',
'',
'g'
) AS drug_name
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_01_base AS base
ON main.raw_hospital_soid = base.raw_hospital_soid
AND main.raw_encounter_id = base.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_03_order_source AS order_detail
ON order_detail.p_hospital_soid = base.raw_hospital_soid
AND order_detail.p_encounter_id = base.raw_encounter_id
INNER JOIN ods_win60.medicine AS medicine
ON medicine.hospital_soid = order_detail.d_hospital_soid
AND medicine.cs_id = order_detail.d_cs_id
WHERE
(
(
(
(
(
order_detail.p_cli_order_status IN (98438,
     98435,
     399303726,
     959856,
     399014726,
     98442)
AND order_detail.p_prescribed_at IS NOT NULL
)
AND order_detail.p_is_del = 0
)
AND order_detail.d_is_del = 0
)
AND medicine.is_del = 0
)
AND base.raw_person_id IS NOT NULL
)
AND (
order_detail.d_hospital_soid = order_detail.p_hospital_soid
AND order_detail.d_cli_order_id = order_detail.p_cli_order_id
)
AND CONCAT_WS(' ',
     medicine.commodity_name_chinese,
     order_detail.d_cs_name) ~ '[韦索]'
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_name;
-- 03.03 HCV治疗药项
-- 取数与判定：保留有效医嘱及治疗时间，区分完整复方与各独立方案组分。
-- 输出与用途：为完整治疗方案匹配提供药项事实，单组分不直接作为完整治疗。
-- 临时表：tmp_infect_qctag_inp_enc_08_hcv_drug_antiviral_orders
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_antiviral_orders;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_antiviral_orders
(
COMPONENT varchar(3),
COMPOUND_SCHEME varchar(11),
ENCOUNTER_ID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8),
HOSPITAL_SOID numeric(19,
    0),
ORDER_ITEM_ID varchar(64),
PERSON_ID numeric(19,
    0),
PRESCRIBED_AT timestamp,
SCHEME_GROUP text,
TREATMENT_END timestamp,
TREATMENT_START timestamp
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_antiviral_orders
(
COMPONENT,
COMPOUND_SCHEME,
ENCOUNTER_ID,
ENCOUNTER_TYPE,
HOSPITAL_SOID,
ORDER_ITEM_ID,
PERSON_ID,
PRESCRIBED_AT,
SCHEME_GROUP,
TREATMENT_END,
TREATMENT_START
)
SELECT    
CASE
WHEN named.drug_name ~ '索磷布韦'
AND NOT named.drug_name ~ '(维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|拉维达韦|可洛派韦)'
THEN CAST('SOF' AS VARCHAR)
WHEN named.drug_name ~ '依米他韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|达诺瑞韦|拉维达韦|可洛派韦)'
THEN CAST('IMI' AS VARCHAR)
WHEN named.drug_name ~ '达诺瑞韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|拉维达韦|可洛派韦)'
THEN CAST('DAN' AS VARCHAR)
WHEN named.drug_name ~ '拉维达韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|可洛派韦)'
THEN CAST('RAV' AS VARCHAR)
WHEN named.drug_name ~ '可洛派韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|拉维达韦)'
THEN CAST('COB' AS VARCHAR)
END AS component,
CASE
WHEN (
named.drug_name ~ '索磷布韦'
AND named.drug_name ~ '维帕他韦'
AND named.drug_name ~ '伏西瑞韦'
)
OR named.drug_name ~ '索磷维伏'
THEN CAST('SOF_VEL_VOX' AS VARCHAR)
WHEN named.drug_name ~ '索磷布韦'
AND named.drug_name ~ '维帕他韦'
AND NOT named.drug_name ~ '伏西瑞韦'
THEN CAST('SOF_VEL' AS VARCHAR)
WHEN named.drug_name ~ '来迪派韦'
AND named.drug_name ~ '索磷布韦'
THEN CAST('LED_SOF' AS VARCHAR)
WHEN named.drug_name ~ '艾尔巴韦'
AND named.drug_name ~ '格拉瑞韦'
THEN CAST('EBR_GZR' AS VARCHAR)
END AS compound_scheme,
named.encounter_id,
named.encounter_type,
named.hospital_soid,
named.order_item_id,
named.person_id,
named.prescribed_at,
named.scheme_group,
named.treatment_end,
named.treatment_start
FROM
tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_name AS named
WHERE
(
named.drug_name ~ '索磷布韦'
AND NOT named.drug_name ~ '(维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|拉维达韦|可洛派韦)'
)
OR (
named.drug_name ~ '依米他韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|达诺瑞韦|拉维达韦|可洛派韦)'
)
OR (
named.drug_name ~ '达诺瑞韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|拉维达韦|可洛派韦)'
)
OR (
named.drug_name ~ '拉维达韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|可洛派韦)'
)
OR (
named.drug_name ~ '可洛派韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|拉维达韦)'
)
OR (
(
named.drug_name ~ '索磷布韦'
AND named.drug_name ~ '维帕他韦'
AND named.drug_name ~ '伏西瑞韦'
)
OR named.drug_name ~ '索磷维伏'
)
OR (
named.drug_name ~ '索磷布韦'
AND named.drug_name ~ '维帕他韦'
AND NOT named.drug_name ~ '伏西瑞韦'
)
OR (
named.drug_name ~ '来迪派韦'
AND named.drug_name ~ '索磷布韦'
)
OR (
named.drug_name ~ '艾尔巴韦'
AND named.drug_name ~ '格拉瑞韦'
)
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_antiviral_orders;
-- 03.04 HCV完整治疗方案
-- 取数与判定：按同医院同患者匹配完整复方或时间重叠的联合组分。
-- 输出与用途：输出符合SQL1的方案记录；下游报告归期与治疗关系仍按原边界验收。
-- 临时表：tmp_infect_qctag_inp_enc_08_hcv_drug_qualifying_therapy
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_qualifying_therapy;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_qualifying_therapy
(
HOSPITAL_SOID numeric(19,
    0),
PERSON_ID numeric(19,
    0),
PRESCRIBED_AT timestamp,
TREATMENT_START timestamp,
TREATMENT_END timestamp,
ENCOUNTER_ID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8)
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_qualifying_therapy
(
HOSPITAL_SOID,
PERSON_ID,
PRESCRIBED_AT,
TREATMENT_START,
TREATMENT_END,
ENCOUNTER_ID,
ENCOUNTER_TYPE
)
SELECT
medication.hospital_soid,
medication.person_id,
medication.prescribed_at,
medication.treatment_start,
medication.treatment_end,
medication.encounter_id,
medication.encounter_type
FROM
tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_antiviral_orders AS medication
WHERE
medication.compound_scheme IS NOT NULL
UNION ALL
SELECT
first_drug.hospital_soid,
first_drug.person_id,
GREATEST(first_drug.prescribed_at,
     second_drug.prescribed_at),
GREATEST(first_drug.treatment_start,
     second_drug.treatment_start),
LEAST(first_drug.treatment_end,
     second_drug.treatment_end),
first_drug.encounter_id,
first_drug.encounter_type
FROM
tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_antiviral_orders AS first_drug
INNER JOIN tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_antiviral_orders AS second_drug
ON second_drug.hospital_soid = first_drug.hospital_soid
AND second_drug.person_id = first_drug.person_id
AND second_drug.encounter_type = first_drug.encounter_type
AND second_drug.encounter_id = first_drug.encounter_id
AND second_drug.order_item_id <> first_drug.order_item_id
AND second_drug.component = 
CASE first_drug.component
WHEN 'IMI' 
THEN 'SOF'
WHEN 'DAN' 
THEN 'RAV'
WHEN 'COB' 
THEN 'SOF'
END
AND second_drug.scheme_group = first_drug.scheme_group
WHERE
(
first_drug.treatment_start < first_drug.treatment_end
AND second_drug.treatment_start < second_drug.treatment_end
AND GREATEST(first_drug.treatment_start,
     second_drug.treatment_start) < LEAST(first_drug.treatment_end,
     second_drug.treatment_end)
)
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_qualifying_therapy;
-- 03.05 重症及死亡证据
-- 取数与判定：合并有效医嘱和住院文书事实，分别核各来源的状态、删除与本次时间窗口。
-- 输出与用途：保留病重/病危及死亡的独立证据，不由疾病诊断直接推断。
-- 临时表：tmp_infect_qctag_inp_enc_09_severe_death_clinical_evidence
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_09_severe_death_clinical_evidence;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_09_severe_death_clinical_evidence
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0),
SEVERE_EVIDENCE boolean,
DEATH_EVIDENCE boolean
);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_09_severe_death_clinical_evidence
(
HOSPITAL_SOID,
ENCOUNTER_ID,
SEVERE_EVIDENCE,
DEATH_EVIDENCE
)
SELECT
visit.hospital_soid,
visit.encounter_id,
(
order_detail.d_cs_name ~ '病危|病重' 
OR order_detail.d_order_item_content ~ '病危|病重'
) AS severe_evidence,
(
order_detail.d_cs_name LIKE '%死亡%'
OR order_detail.d_order_item_content LIKE '%死亡%'
) AS death_evidence
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_09_severe_death_flu_visits AS visit
ON main.raw_hospital_soid = visit.hospital_soid
AND main.raw_encounter_id = visit.encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_03_order_source AS order_detail
ON order_detail.p_hospital_soid = visit.hospital_soid
AND order_detail.p_encounter_id = visit.encounter_id
WHERE
(
(
order_detail.d_encounter_id = visit.encounter_id
OR order_detail.d_encounter_id IS NULL
)
AND order_detail.p_is_del = 0
AND COALESCE(order_detail.p_lake_del_flag,
     0) = 0
AND order_detail.d_is_del = 0
AND COALESCE(order_detail.d_lake_del_flag,
     0) = 0
AND order_detail.p_cli_order_status IN (98435,
     399014726,
     959856,
     399303726,
     98442,
     98438)
AND order_detail.p_prescribed_at >= visit.admitted_at
AND order_detail.p_prescribed_at <= visit.discharged_at
AND order_detail.p_prescribed_at IS NOT NULL
AND COALESCE(order_detail.p_modified_at,
     order_detail.p_created_at,
     order_detail.p_prescribed_at) IS NOT NULL
AND COALESCE(order_detail.d_modified_at,
     order_detail.d_created_at,
     order_detail.p_prescribed_at) IS NOT NULL
)
AND (
order_detail.d_hospital_soid = order_detail.p_hospital_soid
AND order_detail.d_cli_order_id = order_detail.p_cli_order_id
)
UNION ALL
SELECT
visit.hospital_soid,
visit.encounter_id,
(
document.inp_emr_set_title LIKE '%病重%' 
OR document.inp_emr_set_title LIKE '%病危%'
) AS severe_evidence,
document.inp_emr_set_title LIKE '%死亡记录%' AS death_evidence
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_09_severe_death_flu_visits AS visit
ON main.raw_hospital_soid = visit.hospital_soid
AND main.raw_encounter_id = visit.encounter_id
INNER JOIN ods_win60.inpatient_emr_set AS document
ON document.hospital_soid = visit.hospital_soid
AND document.encounter_id = visit.encounter_id
WHERE
document.is_del = 0
AND COALESCE(document.lake_del_flag,
     0) = 0
AND document.inp_emr_set_created_at >= visit.admitted_at
AND document.inp_emr_set_created_at IS NOT NULL
AND COALESCE(document.modified_at,
     document.created_at,
     document.inp_emr_set_created_at) IS NOT NULL
;
-- ============================================================
-- 04 检验与时间判定
-- ============================================================
-- 04.01前置 公共LIS关联范围
-- 按同医院分别整理就诊键和患者键；同份报告两路同时命中时只保留原报告明细一次。
-- 临时表：tmp_infect_qctag_inp_enc_04_lis_scope_keys
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_04_lis_scope_keys;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_04_lis_scope_keys
(
HOSPITALCODE varchar(64),
KEY_KIND text,
BUSINESS_KEY varchar(64)
)
DISTRIBUTED BY (hospitalcode,
    business_key);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_04_lis_scope_keys
(
HOSPITALCODE,
KEY_KIND,
BUSINESS_KEY
)
SELECT
main.hospital_soid_text,
'E',
main.encounter_id_text
FROM tmp.tmp_infect_qctag_inp_enc_main AS main
WHERE main.encounter_id_text IS NOT NULL
UNION
SELECT
main.hospital_soid_text,
'P',
main.person_id_text
FROM tmp.tmp_infect_qctag_inp_enc_main AS main
WHERE main.person_id_text IS NOT NULL
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_04_lis_scope_keys;
-- 04.01 公共LIS报告明细
-- 取数与判定：按医院及申请号关联报告与结果；范围含本次就诊及受影响患者必要历史，存在判断避免多次就诊重复展开报告。
-- 输出与用途：各分支再按本次就诊或患者历史取值，分别保留发布、项目、结果和时间条件。
-- 临时表：tmp_infect_qctag_inp_enc_04_lis_source
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_04_lis_source;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_04_lis_source
(
P_APPLYNO numeric(18,
    0),
P_CURENO varchar(64),
P_HOSPITALCODE varchar(50),
P_LAKE_DEL_FLAG integer,
P_PATIENTID varchar(64),
P_PUBDATETIME timestamp(6) without time zone,
P_SAMPLENAME varchar(64),
P_SAMPLETIME timestamp(6) without time zone,
P_STATUS integer,
D_APPLYNO numeric(18,
    0),
D_HOSPITALCODE varchar(50),
D_ITEMCODE varchar(20),
D_ITEMNAME varchar(64),
D_LAKE_DEL_FLAG integer,
D_RESULT varchar(4000),
D_RESULTCHAR varchar(4000),
D_RESULTVALUE numeric(20,
    4)
)
DISTRIBUTED BY (p_hospitalcode,
    p_applyno);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_04_lis_source
(
P_APPLYNO,
P_CURENO,
P_HOSPITALCODE,
P_LAKE_DEL_FLAG,
P_PATIENTID,
P_PUBDATETIME,
P_SAMPLENAME,
P_SAMPLETIME,
P_STATUS,
D_APPLYNO,
D_HOSPITALCODE,
D_ITEMCODE,
D_ITEMNAME,
D_LAKE_DEL_FLAG,
D_RESULT,
D_RESULTCHAR,
D_RESULTVALUE
)
SELECT
p.applyno AS p_applyno,
p.cureno AS p_cureno,
p.hospitalcode AS p_hospitalcode,
p.lake_del_flag AS p_lake_del_flag,
p.patientid AS p_patientid,
p.pubdatetime AS p_pubdatetime,
p.samplename AS p_samplename,
p.sampletime AS p_sampletime,
p.status AS p_status,
d.applyno AS d_applyno,
d.hospitalcode AS d_hospitalcode,
d.itemcode AS d_itemcode,
d.itemname AS d_itemname,
d.lake_del_flag AS d_lake_del_flag,
d.result AS d_result,
d.resultchar AS d_resultchar,
d.resultvalue AS d_resultvalue
FROM
ods_wn_lis.lis_list AS p
INNER JOIN ods_wn_lis.lis_result AS d
ON p.hospitalcode = d.hospitalcode 
AND p.applyno = d.applyno
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_04_lis_scope_keys AS visit_scope
ON visit_scope.hospitalcode = p.hospitalcode
AND visit_scope.key_kind = 'E'
AND visit_scope.business_key = p.cureno
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_04_lis_scope_keys AS patient_scope
ON patient_scope.hospitalcode = p.hospitalcode
AND patient_scope.key_kind = 'P'
AND patient_scope.business_key = p.patientid
WHERE
visit_scope.hospitalcode IS NOT NULL 
OR patient_scope.hospitalcode IS NOT NULL
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_04_lis_source;
-- 04.01a 微生物申请医院归属
-- 按本批就诊汇总每个申请号出现的源医院；同号多个医院仍按原条件排除。
-- 临时表：tmp_infect_qctag_inp_enc_04_path_micro_hospitals
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_04_path_micro_hospitals;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_04_path_micro_hospitals
(
APPLYNO numeric(18,
    0),
FIRST_HOSPITAL varchar(50),
LAST_HOSPITAL varchar(50)
)
DISTRIBUTED BY (applyno);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_04_path_micro_hospitals
(
APPLYNO,
FIRST_HOSPITAL,
LAST_HOSPITAL
)
SELECT
sample.applyno,
MIN(sample.hospitalcode),
MAX(sample.hospitalcode)
FROM tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN ods_wn_lis.mis_sample AS sample
ON sample.hospitalcode = main.hospital_soid_text
AND sample.cureno = main.encounter_id_text
WHERE sample.applyno IS NOT NULL
GROUP BY sample.applyno
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_04_path_micro_hospitals;
-- 04.02 微生物标本报告
-- 取数与判定：按本次就诊关联微生物标本，保留标本、申请号、报告时间和有效状态。
-- 输出与用途：供培养、鉴定及镜检三条结果路径共用。
-- 临时表：tmp_infect_qctag_inp_enc_04_path_micro_reports
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_04_path_micro_reports;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_04_path_micro_reports
(
APPLYNO numeric(18,
    0),
ENCOUNTER_ID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8),
HOSPITAL_SOID numeric(19,
    0),
PROJECT_NAME text,
REPORTID integer,
RPTTYPE integer,
SAMPLENAME varchar(64)
);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_04_path_micro_reports
(
APPLYNO,
ENCOUNTER_ID,
ENCOUNTER_TYPE,
HOSPITAL_SOID,
PROJECT_NAME,
REPORTID,
RPTTYPE,
SAMPLENAME
)
SELECT
mis_sample.applyno,
base.raw_encounter_id AS encounter_id,
base.scope_encounter_type AS encounter_type,
base.raw_hospital_soid AS hospital_soid,
CONCAT_WS(' ',
     mis_sample.examname,
     mis_sample.reporttitle) AS project_name,
mis_report.reportid,
mis_report.rpttype,
mis_sample.samplename
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_01_base AS base
ON TRUE
INNER JOIN tmp.tmp_infect_qctag_inp_enc_02_diagnosis AS diagnosis
ON diagnosis.hospital_soid = base.raw_hospital_soid
AND diagnosis.encounter_id = base.raw_encounter_id
INNER JOIN ods_wn_lis.mis_sample AS mis_sample
ON mis_sample.hospitalcode = base.source_hospital_text
AND mis_sample.cureno = base.encounter_id
INNER JOIN ods_wn_lis.mis_report AS mis_report
ON mis_report.applyno = mis_sample.applyno
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_04_path_micro_hospitals AS observed
ON observed.applyno = mis_sample.applyno
WHERE
(
(
mis_sample.status = 60
AND mis_report.rptstatus >= 40
AND mis_report.rpttype IN (1,
     2,
     4)
AND COALESCE(mis_sample.lake_del_flag,
     0) = 0
AND COALESCE(mis_report.lake_del_flag,
     0) = 0
AND mis_report.updateflag = 0
AND mis_report.pubdatetime IS NOT NULL
AND (
base.scope_encounter_type = 'OUTP'
OR mis_sample.sampletime BETWEEN base.raw_admitted_at 
AND base.discharged_at
)
AND (
observed.applyno IS NULL
OR (observed.first_hospital = mis_sample.hospitalcode
AND observed.last_hospital = mis_sample.hospitalcode)
)
)
AND (
main.raw_hospital_soid = base.raw_hospital_soid
AND main.raw_encounter_id = base.raw_encounter_id
)
)
AND (
base.raw_person_id IS NOT NULL
AND base.discharged_at IS NOT NULL
AND diagnosis.diarr_diag_flag = '98175'
)
;
-- 04.03 微生物结果明细
-- 取数与判定：分别连接培养、鉴定和镜检结果；保留项目、标本、病原体和结果文本。
-- 输出与用途：合并同结构结果，后续按片段判阳性并排除污染及否定。
-- 临时表：tmp_infect_qctag_inp_enc_04_path_micro_items
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_04_path_micro_items;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_04_path_micro_items
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8),
ENCOUNTER_ID numeric(19,
    0),
SOURCE_KIND varchar(32),
PROJECT_NAME text,
SAMPLENAME varchar(64),
PATHOGEN_NAME varchar(2048),
RESULTCHAR text,
RESULT text
);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_04_path_micro_items
(
HOSPITAL_SOID,
ENCOUNTER_TYPE,
ENCOUNTER_ID,
SOURCE_KIND,
PROJECT_NAME,
SAMPLENAME,
PATHOGEN_NAME,
RESULTCHAR,
RESULT
)
SELECT
micro_reports.hospital_soid,
micro_reports.encounter_type,
micro_reports.encounter_id,
CAST('CULTURE' AS TEXT) AS source_kind,
micro_reports.project_name,
micro_reports.samplename,
mis_cultureresult.resultname AS pathogen_name,
UPPER(TRIM(COALESCE(mis_culture.result,
     ''))) AS resultchar,
UPPER(TRIM(COALESCE(mis_cultureresult.remark,
     ''))) AS result
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_04_path_micro_reports AS micro_reports
ON main.raw_hospital_soid = micro_reports.hospital_soid
AND main.raw_encounter_id = micro_reports.encounter_id
INNER JOIN ods_wn_lis.mis_culture AS mis_culture
ON mis_culture.applyno = micro_reports.applyno
AND mis_culture.cultureid = micro_reports.reportid
INNER JOIN ods_wn_lis.mis_cultureresult AS mis_cultureresult
ON mis_cultureresult.applyno = mis_culture.applyno
AND mis_cultureresult.cultureid = mis_culture.cultureid
WHERE
micro_reports.rpttype = 1
AND COALESCE(mis_culture.lake_del_flag,
     0) = 0
AND COALESCE(mis_cultureresult.lake_del_flag,
     0) = 0
AND mis_cultureresult.updateflag = 0
AND UPPER(TRIM(mis_culture.result)) IN ('1',
     '阳性',
     '阳性(+)',
     '阳性（+）',
     '+',
     'POSITIVE')
AND (
NULLIF(TRIM(mis_culture.polluteflag),
     '') IS NULL
OR UPPER(TRIM(mis_culture.polluteflag)) IN ('否',
     '非污染',
     '未污染',
     'NO',
     'FALSE')
)
UNION ALL
SELECT
micro_reports.hospital_soid,
micro_reports.encounter_type,
micro_reports.encounter_id,
CAST('IDENTIFICATION' AS TEXT),
micro_reports.project_name,
micro_reports.samplename,
mis_appraisalorganism.organismname,
CAST('' AS TEXT),
UPPER(TRIM(COALESCE(mis_appraisalorganism.result,
     '')))
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_04_path_micro_reports AS micro_reports
ON main.raw_hospital_soid = micro_reports.hospital_soid
AND main.raw_encounter_id = micro_reports.encounter_id
INNER JOIN ods_wn_lis.mis_appraisalorganism AS mis_appraisalorganism
ON mis_appraisalorganism.applyno = micro_reports.applyno
AND mis_appraisalorganism.appraisalorganismid = micro_reports.reportid
WHERE
micro_reports.rpttype = 4
AND mis_appraisalorganism.updateflag = 0
AND COALESCE(mis_appraisalorganism.lake_del_flag,
     0) = 0
UNION ALL
SELECT
micro_reports.hospital_soid,
micro_reports.encounter_type,
micro_reports.encounter_id,
CAST('SMEAR' AS TEXT),
micro_reports.project_name,
micro_reports.samplename,
mis_tentative.smearresult,
CAST('' AS TEXT),
CAST('' AS TEXT)
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_04_path_micro_reports AS micro_reports
ON main.raw_hospital_soid = micro_reports.hospital_soid
AND main.raw_encounter_id = micro_reports.encounter_id
INNER JOIN ods_wn_lis.mis_tentative AS mis_tentative
ON mis_tentative.applyno = micro_reports.applyno
AND mis_tentative.tentativeid = micro_reports.reportid
WHERE
micro_reports.rpttype = 2
AND mis_tentative.updateflag = 0
AND COALESCE(mis_tentative.lake_del_flag,
     0) = 0
;
-- 04.04 腹泻病原报告
-- 取数与判定：合并LIS与微生物结果，保留原项目、标本及就诊时间限制。
-- 输出与用途：为片段级病原阳性判定提供统一明细。
-- 临时表：tmp_infect_qctag_inp_enc_04_path_report_items
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_04_path_report_items;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_04_path_report_items
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8),
ENCOUNTER_ID numeric(19,
    0),
SOURCE_KIND varchar(32),
PROJECT_NAME text,
SAMPLENAME varchar(64),
PATHOGEN_NAME text,
RESULTCHAR text,
RESULT text
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_04_path_report_items
(
HOSPITAL_SOID,
ENCOUNTER_TYPE,
ENCOUNTER_ID,
SOURCE_KIND,
PROJECT_NAME,
SAMPLENAME,
PATHOGEN_NAME,
RESULTCHAR,
RESULT
)
SELECT
base.raw_hospital_soid AS hospital_soid,
base.scope_encounter_type AS encounter_type,
base.raw_encounter_id AS encounter_id,
CAST('LIS' AS TEXT) AS source_kind,
CONCAT_WS(' ',
     lis_item.itemname,
     lis_detail.d_itemname) AS project_name,
lis_detail.p_samplename AS samplename,
CAST(NULL AS TEXT) AS pathogen_name,
UPPER(TRIM(COALESCE(lis_detail.d_resultchar,
     ''))) AS resultchar,
UPPER(TRIM(COALESCE(lis_detail.d_result,
     ''))) AS result
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_01_base AS base
ON TRUE
INNER JOIN tmp.tmp_infect_qctag_inp_enc_02_diagnosis AS diagnosis
ON diagnosis.hospital_soid = base.raw_hospital_soid
AND diagnosis.encounter_id = base.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_04_lis_source AS lis_detail
ON lis_detail.p_hospitalcode = base.source_hospital_text
AND lis_detail.p_cureno = base.encounter_id
INNER JOIN ods_wn_lis.lis_item AS lis_item
ON lis_item.hospitalcode = lis_detail.d_hospitalcode
AND lis_item.itemcode = lis_detail.d_itemcode
WHERE
(
(
(
lis_detail.p_status = 60
AND COALESCE(lis_detail.p_lake_del_flag,
     0) = 0
AND COALESCE(lis_detail.d_lake_del_flag,
     0) = 0
AND COALESCE(lis_item.lake_del_flag,
     0) = 0
AND lis_detail.p_pubdatetime IS NOT NULL
AND (
base.scope_encounter_type = 'OUTP'
OR lis_detail.p_sampletime BETWEEN base.raw_admitted_at 
AND base.discharged_at
)
)
AND (
lis_detail.d_hospitalcode = lis_detail.p_hospitalcode
AND lis_detail.d_applyno = lis_detail.p_applyno
)
)
AND (
main.raw_hospital_soid = base.raw_hospital_soid
AND main.raw_encounter_id = base.raw_encounter_id
)
)
AND (
base.raw_person_id IS NOT NULL
AND base.discharged_at IS NOT NULL
AND diagnosis.diarr_diag_flag = '98175'
)
UNION ALL
SELECT
micro_items.hospital_soid,
micro_items.encounter_type,
micro_items.encounter_id,
micro_items.source_kind,
micro_items.project_name,
micro_items.samplename,
micro_items.pathogen_name,
micro_items.resultchar,
micro_items.result
FROM
tmp.tmp_infect_qctag_inp_enc_04_path_micro_items AS micro_items
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_04_path_report_items;
-- 04.04a HCV检验文本规范化
-- 有效报告的项目名和判定文本只规范化一次；本次就诊及患者历史共用。
-- 临时表：tmp_infect_qctag_inp_enc_07_hcv_lis_norm
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_07_hcv_lis_norm;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_07_hcv_lis_norm
(
P_HOSPITALCODE varchar(50),
P_CURENO varchar(64),
P_PATIENTID varchar(64),
P_APPLYNO numeric(18,
    0),
P_PUBDATETIME timestamp(6) without time zone,
NUMERIC_VALUE text,
PROJECT_NAME text,
RESULT_VALUE text,
QUALITATIVE_VALUE text,
RESULT_JUDGEMENT text,
QUALITATIVE_JUDGEMENT text
)
DISTRIBUTED BY (p_hospitalcode,
    p_patientid);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_07_hcv_lis_norm
(
P_HOSPITALCODE,
P_CURENO,
P_PATIENTID,
P_APPLYNO,
P_PUBDATETIME,
NUMERIC_VALUE,
PROJECT_NAME,
RESULT_VALUE,
QUALITATIVE_VALUE,
RESULT_JUDGEMENT,
QUALITATIVE_JUDGEMENT
)
SELECT
lis_detail.p_hospitalcode,
lis_detail.p_cureno,
lis_detail.p_patientid,
lis_detail.p_applyno,
lis_detail.p_pubdatetime,
UPPER(
REGEXP_REPLACE(COALESCE(CAST(lis_detail.d_resultvalue AS VARCHAR),
     ''),
     ('[[:space:]，,
    ；' || CHR(59) || ']'),
     '',
     'g')
) AS numeric_value,
UPPER(
REGEXP_REPLACE(COALESCE(lis_detail.d_itemname,
     ''),
     '[[:space:]（）()－—_/-]',
     '',
     'g')
) AS project_name,
UPPER(REGEXP_REPLACE(COALESCE(lis_detail.d_result,
     ''),
     ('[[:space:]，,
    ；' || CHR(59) || ']'),
     '',
     'g')) AS result_value,
UPPER(
REGEXP_REPLACE(COALESCE(lis_detail.d_resultchar,
     ''),
     ('[[:space:]，,
    ；' || CHR(59) || ']'),
     '',
     'g')
) AS qualitative_value,
TRIM(
REGEXP_REPLACE(
TRANSLATE(UPPER(TRIM(COALESCE(lis_detail.d_result,
     ''))),
     '（）＋',
     '()+'),
'^[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?[[:space:]]*[(](.*)[)]$',
e'\\3'
)
) AS result_judgement,
TRIM(
REGEXP_REPLACE(
TRANSLATE(UPPER(TRIM(COALESCE(lis_detail.d_resultchar,
     ''))),
     '（）＋',
     '()+'),
'^[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?[[:space:]]*[(](.*)[)]$',
e'\\3'
)
) AS qualitative_judgement
FROM
tmp.tmp_infect_qctag_inp_enc_04_lis_source AS lis_detail
WHERE
lis_detail.p_status = 60
AND lis_detail.p_pubdatetime IS NOT NULL
AND COALESCE(lis_detail.p_lake_del_flag,
     0) = 0
AND COALESCE(lis_detail.d_lake_del_flag,
     0) = 0
AND lis_detail.d_hospitalcode = lis_detail.p_hospitalcode
AND lis_detail.d_applyno = lis_detail.p_applyno
AND UPPER(lis_detail.d_itemname) ~ '[H丙]'
AND NOT CONCAT_WS(' ',
     lis_detail.d_result,
     lis_detail.d_resultchar) ~ '(待审核|待复核|待确认|可疑|无效|未完成|无法判定|检测失败|结果待出|污染|定植|无关感染|非本次|未用于本次)'
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_07_hcv_lis_norm;
-- 04.05 HCV报告解析
-- 取数与判定：保留有效正式报告，分别归一抗体/RNA项目、定性判定和定量原文。
-- 输出与用途：RNA完成、阳性及首阳判定共用解析结果；不跨项目套用定量规则。
-- 临时表：tmp_infect_qctag_inp_enc_07_hcv_valid_lis_results
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_07_hcv_valid_lis_results;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_07_hcv_valid_lis_results
(
APPLYNO varchar(64),
ENCOUNTER_ID numeric(19,
    0),
HOSPITAL_SOID numeric(19,
    0),
LIS_PATIENT_ID varchar(64),
NUMERIC_VALUE text,
PERSON_ID numeric(19,
    0),
PROJECT_KIND varchar(8),
PROJECT_NAME text,
QUALITATIVE_JUDGEMENT text,
QUALITATIVE_VALUE text,
REPORTED_AT timestamp(6) without time zone,
RESULT_JUDGEMENT text,
RESULT_VALUE text
)
DISTRIBUTED BY (hospital_soid,
    person_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_07_hcv_valid_lis_results
(
APPLYNO,
ENCOUNTER_ID,
HOSPITAL_SOID,
LIS_PATIENT_ID,
NUMERIC_VALUE,
PERSON_ID,
PROJECT_KIND,
PROJECT_NAME,
QUALITATIVE_JUDGEMENT,
QUALITATIVE_VALUE,
REPORTED_AT,
RESULT_JUDGEMENT,
RESULT_VALUE
)
SELECT
CAST(lis_detail.p_applyno AS VARCHAR) AS applyno,
base.raw_encounter_id AS encounter_id,
base.raw_hospital_soid AS hospital_soid,
CAST(lis_detail.p_patientid AS VARCHAR) AS lis_patient_id,
lis_detail.numeric_value AS numeric_value,
base.raw_person_id AS person_id,
CASE
WHEN (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY)'
AND NOT lis_detail.project_name ~ '(RNA|核酸|核糖核酸|抗原|基因|耐药)'
)
THEN CAST('AB' AS VARCHAR)
WHEN (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(RNA|核酸|核糖核酸)'
AND NOT lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY|抗原|分型|基因型|耐药)'
)
THEN CAST('RNA' AS VARCHAR)
END AS project_kind,
lis_detail.project_name AS project_name,
lis_detail.qualitative_judgement AS qualitative_judgement,
lis_detail.qualitative_value AS qualitative_value,
lis_detail.p_pubdatetime AS reported_at,
lis_detail.result_judgement AS result_judgement,
lis_detail.result_value AS result_value
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_01_base AS base
ON main.raw_hospital_soid = base.raw_hospital_soid
AND main.raw_encounter_id = base.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_07_hcv_lis_norm AS lis_detail
ON lis_detail.p_cureno = base.encounter_id
AND lis_detail.p_hospitalcode = base.source_hospital_text
WHERE
(
(
(
(
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY)'
AND NOT lis_detail.project_name ~ '(RNA|核酸|核糖核酸|抗原|基因|耐药)'
)
OR (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(RNA|核酸|核糖核酸)'
AND NOT lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY|抗原|分型|基因型|耐药)'
)
)
AND NOT lis_detail.result_value IN (
'待检',
'待检测',
'未检测',
'未检',
'待复核',
'待复查',
'待定',
'无效',
'取消',
'未完成',
'未定',
'无法判定',
'检测失败',
'结果待出'
)
AND NOT lis_detail.qualitative_value IN (
'待检',
'待检测',
'未检测',
'未检',
'待复核',
'待复查',
'待定',
'无效',
'取消',
'未完成',
'未定',
'无法判定',
'检测失败',
'结果待出'
)
)
)
AND base.raw_person_id IS NOT NULL
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_07_hcv_valid_lis_results;
-- 04.05a HCV历史患者键
-- 从本次抗体报告收集同源医院患者键，多个就诊共用一次历史回看。
-- 临时表：tmp_infect_qctag_inp_enc_07_hcv_history_patients
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_07_hcv_history_patients;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_07_hcv_history_patients
(
HOSPITAL_SOID numeric(19,
    0),
PERSON_ID numeric(19,
    0),
HOSPITALCODE varchar(64),
PATIENTID varchar(64)
)
DISTRIBUTED BY (hospital_soid,
    person_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_07_hcv_history_patients
(
HOSPITAL_SOID,
PERSON_ID,
HOSPITALCODE,
PATIENTID
)
SELECT DISTINCT
lookup_2_0.raw_hospital_soid,
lookup_2_0.raw_person_id,
lookup_2_0.hospital_soid_text,
CAST(lookup_2_0.raw_person_id AS VARCHAR)
FROM
tmp.tmp_infect_qctag_inp_enc_main AS lookup_2_0
WHERE
EXISTS(
SELECT
1
FROM tmp.tmp_infect_qctag_inp_enc_07_hcv_valid_lis_results AS current
WHERE
current.hospital_soid = lookup_2_0.raw_hospital_soid
AND current.person_id = lookup_2_0.raw_person_id
AND current.lis_patient_id = CAST(lookup_2_0.raw_person_id AS VARCHAR)
AND (
current.project_kind = 'AB'
AND (
current.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR current.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
)
)
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_07_hcv_history_patients;
-- 04.05b HCV患者历史首阳
-- 保持同院、同患者 LIS 身份及原有效抗体报告条件，按患者取最早阳性发布时点。
-- 临时表：tmp_infect_qctag_inp_enc_07_hcv_history_first
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_07_hcv_history_first;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_07_hcv_history_first
(
HOSPITAL_SOID numeric(19,
    0),
PERSON_ID numeric(19,
    0),
REPORTED_AT timestamp(6) without time zone
)
DISTRIBUTED BY (hospital_soid,
    person_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_07_hcv_history_first
(
HOSPITAL_SOID,
PERSON_ID,
REPORTED_AT
)
SELECT
patient.hospital_soid,
patient.person_id,
MIN(lis_detail.p_pubdatetime) AS reported_at
FROM
tmp.tmp_infect_qctag_inp_enc_07_hcv_history_patients AS patient
INNER JOIN tmp.tmp_infect_qctag_inp_enc_07_hcv_lis_norm AS lis_detail
ON lis_detail.p_hospitalcode = patient.hospitalcode
AND lis_detail.p_patientid = patient.patientid
WHERE
(
(
(
CASE
WHEN (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY)'
AND NOT lis_detail.project_name ~ '(RNA|核酸|核糖核酸|抗原|基因|耐药)'
)
THEN CAST('AB' AS VARCHAR)
WHEN (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(RNA|核酸|核糖核酸)'
AND NOT lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY|抗原|分型|基因型|耐药)'
)
THEN CAST('RNA' AS VARCHAR)
END = 'AB'
AND (
lis_detail.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR lis_detail.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
)
AND (
(
(
(
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY)'
AND NOT lis_detail.project_name ~ '(RNA|核酸|核糖核酸|抗原|基因|耐药)'
)
OR (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(RNA|核酸|核糖核酸)'
AND NOT lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY|抗原|分型|基因型|耐药)'
)
)
AND NOT lis_detail.result_value IN (
'待检',
'待检测',
'未检测',
'未检',
'待复核',
'待复查',
'待定',
'无效',
'取消',
'未完成',
'未定',
'无法判定',
'检测失败',
'结果待出'
)
AND NOT lis_detail.qualitative_value IN (
'待检',
'待检测',
'未检测',
'未检',
'待复核',
'待复查',
'待定',
'无效',
'取消',
'未完成',
'未定',
'无法判定',
'检测失败',
'结果待出'
)
)
)
)
)
GROUP BY patient.hospital_soid,
     patient.person_id
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_07_hcv_history_first;
-- 04.05c HCV RNA报告完成标志
-- 可判定结果按同院、患者、申请号及发布时点去重；保留原等值关联的空键行为。
-- 临时表：tmp_infect_qctag_inp_enc_07_hcv_rna_report
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_07_hcv_rna_report;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_07_hcv_rna_report
(
HOSPITAL_SOID numeric(19,
    0),
PERSON_ID numeric(19,
    0),
APPLYNO varchar(64),
REPORTED_AT timestamp(6) without time zone
)
DISTRIBUTED BY (hospital_soid,
    person_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_07_hcv_rna_report
(
HOSPITAL_SOID,
PERSON_ID,
APPLYNO,
REPORTED_AT
)
SELECT DISTINCT
detail.hospital_soid,
detail.person_id,
detail.applyno,
detail.reported_at
FROM
tmp.tmp_infect_qctag_inp_enc_07_hcv_valid_lis_results AS detail
WHERE
detail.hospital_soid IS NOT NULL
AND detail.person_id IS NOT NULL
AND detail.applyno IS NOT NULL
AND detail.reported_at IS NOT NULL
AND (
detail.project_kind = CAST('RNA' AS VARCHAR)
AND (
detail.result_value IN (
'阳性',
'阳性(+)',
'阳性（+）',
'陽性',
'+',
'POS',
'POSITIVE',
'检出',
'检测到',
'DETECTED',
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOTDETECTED',
'检出低于定量下限',
'检出低于定量限',
'已检出低于定量下限',
'已检出低于定量限',
'检测到低于定量下限',
'检测到低于定量限'
)
OR detail.qualitative_value IN (
'阳性',
'阳性(+)',
'阳性（+）',
'陽性',
'+',
'POS',
'POSITIVE',
'检出',
'检测到',
'DETECTED',
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOTDETECTED',
'检出低于定量下限',
'检出低于定量限',
'已检出低于定量下限',
'已检出低于定量限',
'检测到低于定量下限',
'检测到低于定量限'
)
OR detail.result_judgement IN (
'阳性',
'阳性(+)',
'阳性（+）',
'陽性',
'+',
'POS',
'POSITIVE',
'检出',
'检测到',
'DETECTED',
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOTDETECTED',
'检出低于定量下限',
'检出低于定量限',
'已检出低于定量下限',
'已检出低于定量限',
'检测到低于定量下限',
'检测到低于定量限'
)
OR detail.qualitative_judgement IN (
'阳性',
'阳性(+)',
'阳性（+）',
'陽性',
'+',
'POS',
'POSITIVE',
'检出',
'检测到',
'DETECTED',
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOTDETECTED',
'检出低于定量下限',
'检出低于定量限',
'已检出低于定量下限',
'已检出低于定量限',
'检测到低于定量下限',
'检测到低于定量限'
)
OR detail.result_value ~ '^[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?(IU/ML|COPIES/ML|拷贝/ML)?$'
OR detail.qualitative_value ~ '^[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?(IU/ML|COPIES/ML|拷贝/ML)?$'
OR detail.numeric_value ~ '^[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?(IU/ML|COPIES/ML|拷贝/ML)?$'
OR detail.result_value ~ '^(阴性|陰性|NEG|NEGATIVE|未检出|未检测到|NOTDETECTED)([（(].*[)）])?$'
OR detail.qualitative_value ~ '^(阴性|陰性|NEG|NEGATIVE|未检出|未检测到|NOTDETECTED)([（(].*[)）])?$'
)
)
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_07_hcv_rna_report;
-- 04.06 HCV检验标签
-- 取数与判定：分别判断首次抗体阳性、RNA完成和RNA阳性；纯定量限994494两个已确认项目。
-- 输出与用途：身份缺失的首次阳性保持未知，不用本次阳性代替历史首次。
-- 临时表：tmp_infect_qctag_inp_enc_07_hcv_flags
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_07_hcv_flags;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_07_hcv_flags
(
ENCOUNTER_ID numeric(19,
    0),
HCV_AB_FIRST_POS_FLAG varchar(8),
HCV_RNA_POS_FLAG varchar(8),
HCV_RNA_TEST_FLAG varchar(8),
HOSPITAL_SOID numeric(19,
    0)
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_07_hcv_flags
(
ENCOUNTER_ID,
HCV_AB_FIRST_POS_FLAG,
HCV_RNA_POS_FLAG,
HCV_RNA_TEST_FLAG,
HOSPITAL_SOID
)
SELECT
hcv_valid_lis_results.encounter_id,
CASE
WHEN BOOL_OR(
(
hcv_valid_lis_results.project_kind = 'AB'
AND (
hcv_valid_lis_results.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR hcv_valid_lis_results.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
)
)
THEN 
CASE
WHEN BOOL_OR(
(
hcv_valid_lis_results.project_kind = 'AB'
AND (
hcv_valid_lis_results.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR hcv_valid_lis_results.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
)
AND (
hcv_valid_lis_results.lis_patient_id IS NULL
OR hcv_valid_lis_results.lis_patient_id <> CAST(hcv_valid_lis_results.person_id AS VARCHAR)
)
)
THEN CAST(NULL AS VARCHAR)
ELSE 
CASE
WHEN MIN(
CASE
WHEN (
hcv_valid_lis_results.project_kind = 'AB'
AND (
hcv_valid_lis_results.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR hcv_valid_lis_results.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
)
THEN hcv_valid_lis_results.reported_at
END
) = MIN(history.reported_at)
THEN '98175'
ELSE '98176'
END
END
ELSE '98176'
END AS hcv_ab_first_pos_flag,
CASE
WHEN BOOL_OR(
(
(
hcv_valid_lis_results.project_kind = CAST('RNA' AS VARCHAR)
AND (
(
hcv_valid_lis_results.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR hcv_valid_lis_results.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
OR (
REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^(检出|检测到)[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
OR REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^(检出|检测到)[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
)
OR (
(
REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g') = ''
OR REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^[+]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
)
AND (
REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g') = ''
OR REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^[+]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
)
AND (
CASE
WHEN REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^[+]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
THEN CAST(SPLIT_PART(
REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g'),
'E',
1
) AS DECIMAL) > 0
ELSE FALSE
END
OR 
CASE
WHEN REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^[+]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
THEN CAST(SPLIT_PART(
REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g'),
'E',
1
) AS DECIMAL) > 0
ELSE FALSE
END
)
)
)
)
AND (
(
hcv_valid_lis_results.hospital_soid = 994494
AND hcv_valid_lis_results.project_name IN ('丙型肝炎病毒RNA',
     '高灵敏丙型肝炎病毒RNA')
)
OR hcv_valid_lis_results.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR hcv_valid_lis_results.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^(检出|检测到)[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
OR REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^(检出|检测到)[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
)
)
)
THEN '98175'
ELSE '98176'
END AS hcv_rna_pos_flag,
CASE
WHEN BOOL_OR(
(
hcv_valid_lis_results.project_kind = 'RNA'
AND rna.applyno IS NOT NULL
)
)
THEN '98175'
ELSE '98176'
END AS hcv_rna_test_flag,
hcv_valid_lis_results.hospital_soid
FROM
tmp.tmp_infect_qctag_inp_enc_07_hcv_valid_lis_results AS hcv_valid_lis_results
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_07_hcv_history_first AS history
ON history.hospital_soid = hcv_valid_lis_results.hospital_soid
AND history.person_id = hcv_valid_lis_results.person_id
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_07_hcv_rna_report AS rna
ON rna.hospital_soid = hcv_valid_lis_results.hospital_soid
AND rna.person_id = hcv_valid_lis_results.person_id
AND rna.applyno = hcv_valid_lis_results.applyno
AND rna.reported_at = hcv_valid_lis_results.reported_at
GROUP BY
hcv_valid_lis_results.hospital_soid,
hcv_valid_lis_results.encounter_id,
hcv_valid_lis_results.person_id
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_07_hcv_flags;
-- ============================================================
-- 05 标签汇总
-- ============================================================
-- 05.01a 流感病原最早正式阳性报告
-- 按原医院及就诊键汇总正式阳性报告发布时间，保留原项目、结果和有效状态条件。
-- 临时表：tmp_infect_qctag_inp_enc_05_flu_first_positive
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_05_flu_first_positive;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_05_flu_first_positive
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0),
FIRST_POSITIVE_PUB_AT timestamp
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_05_flu_first_positive
(
HOSPITAL_SOID,
ENCOUNTER_ID,
FIRST_POSITIVE_PUB_AT
)
SELECT
base_2.raw_hospital_soid AS hospital_soid,
base_2.raw_encounter_id AS encounter_id,
MIN(lis_detail.p_pubdatetime) AS first_positive_pub_at
FROM
tmp.tmp_infect_qctag_inp_enc_main AS lookup_1_0
INNER JOIN tmp.tmp_infect_qctag_inp_enc_01_base AS base_2
ON lookup_1_0.raw_hospital_soid = base_2.raw_hospital_soid
AND lookup_1_0.raw_encounter_id = base_2.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_04_lis_source AS lis_detail
ON lis_detail.p_hospitalcode = base_2.source_hospital_text
AND lis_detail.p_cureno = base_2.encounter_id
INNER JOIN ods_wn_lis.lis_item AS lookup_1_4
ON lookup_1_4.hospitalcode = lis_detail.d_hospitalcode
AND lookup_1_4.itemcode = lis_detail.d_itemcode
WHERE
(
(
(
lis_detail.p_status = 60
AND COALESCE(lis_detail.p_lake_del_flag,
     0) = 0
AND COALESCE(lis_detail.d_lake_del_flag,
     0) = 0
AND COALESCE(lookup_1_4.lake_del_flag,
     0) = 0
AND lookup_1_4.itemname ~ '(甲型流感|乙型流感|禽流感|H[0-9]+N[0-9]+|^流感病毒)'
AND lookup_1_4.itemname ~ '(抗原|核酸|RNA)'
AND NOT lookup_1_4.itemname ~ '(副流感|抗体|IgG|IgM|培养)'
AND (
UPPER(TRIM(lis_detail.d_resultchar)) IN ('阳性',
     '阳性(+)',
     '阳性（+）',
     '陽性',
     '+',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR UPPER(TRIM(lis_detail.d_result)) IN ('阳性',
     '阳性(+)',
     '阳性（+）',
     '陽性',
     '+',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
AND lis_detail.p_pubdatetime IS NOT NULL
)
)
AND (
lis_detail.d_hospitalcode = lis_detail.p_hospitalcode
AND lis_detail.d_applyno = lis_detail.p_applyno
)
)
AND base_2.raw_person_id IS NOT NULL
GROUP BY base_2.raw_hospital_soid,
     base_2.raw_encounter_id
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_05_flu_first_positive;
-- 05.01b 适用的抗流感药品
-- 在本批医院内按原医保药品编码及映射有效状态保留药品，医院与药品键只保留一行。
-- 临时表：tmp_infect_qctag_inp_enc_05_flu_drug_keys
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_05_flu_drug_keys;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_05_flu_drug_keys
(
HOSPITAL_SOID numeric(19,
    0),
CS_ID numeric(19,
    0)
)
DISTRIBUTED BY (hospital_soid,
    cs_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_05_flu_drug_keys
(
HOSPITAL_SOID,
CS_ID
)
SELECT DISTINCT
medicine.hospital_soid,
medicine.cs_id
FROM
ods_win60.medicine AS medicine
INNER JOIN ods_win60.basic_data_mapping AS mapping
ON mapping.hospital_soid = medicine.hospital_soid
AND mapping.his_basic_data_id = medicine.medicine_id
INNER JOIN ods_win60.med_insur_basic_data AS basic_data
ON basic_data.hospital_soid = mapping.hospital_soid
AND basic_data.med_insur_basic_data_id = mapping.med_insur_basic_data_id
INNER JOIN ods_win60.med_insur_medicine AS medicine_2
ON medicine_2.hospital_soid = basic_data.hospital_soid
AND medicine_2.med_insur_basic_data_id = basic_data.med_insur_basic_data_id
WHERE
(
(
(
(
medicine.is_del = 0
AND COALESCE(medicine.lake_del_flag,
     0) = 0
AND LEFT(medicine_2.med_insur_basic_data_no,
     10) IN (
'XJ05AHA218',
'XJ05AHZ005',
'XJ05AHP148',
'XJ05AHP119',
'XJ05AXM176',
'XJ05AXA011',
'XJ05AXF718'
)
)
AND mapping.basic_data_category_code = 399554837
AND mapping.is_del = 0
AND COALESCE(mapping.lake_del_flag,
     0) = 0
)
AND basic_data.is_del = 0
)
AND medicine_2.is_del = 0
)
AND medicine.cs_id IS NOT NULL
AND medicine.hospital_soid IN (
SELECT batch.raw_hospital_soid
FROM tmp.tmp_infect_qctag_inp_enc_main AS batch
)
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_05_flu_drug_keys;
-- 05.01 本次就诊抗流感标签
-- 取数与判定：复用预先汇总的有效药品和本次最早正式阳性报告，取最早开嘱并严格比较先后。
-- 输出与用途：一次输出原就诊用药及用药前阳性兼容FLAG；跨就诊七日病程由AV处理。
-- 临时表：tmp_infect_qctag_inp_enc_03_first_order
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_03_first_order;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_03_first_order
(
ENCOUNTER_ID numeric(19,
    0),
FIRST_PRESCRIBED_AT timestamp,
HOSPITAL_SOID numeric(19,
    0),
DRUG_FLAG varchar(8),
PREPATHPOS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_03_first_order
(
ENCOUNTER_ID,
FIRST_PRESCRIBED_AT,
HOSPITAL_SOID,
DRUG_FLAG,
PREPATHPOS_FLAG
)
SELECT
base.raw_encounter_id AS encounter_id,
MIN(order_detail.p_prescribed_at) AS first_prescribed_at,
base.raw_hospital_soid AS hospital_soid,
CAST('98175' AS VARCHAR) AS drug_flag,
CASE
WHEN MIN(flu_positive.first_positive_pub_at) < MIN(order_detail.p_prescribed_at)
THEN '98175'
ELSE '98176'
END AS prepathpos_flag
FROM
tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_01_base AS base
ON main.raw_hospital_soid = base.raw_hospital_soid
AND main.raw_encounter_id = base.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_03_order_source AS order_detail
ON order_detail.p_hospital_soid = base.raw_hospital_soid
AND order_detail.p_encounter_id = base.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_05_flu_drug_keys AS flu_drug
ON flu_drug.hospital_soid = order_detail.d_hospital_soid
AND flu_drug.cs_id = order_detail.d_cs_id
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_05_flu_first_positive AS flu_positive
ON flu_positive.hospital_soid = base.raw_hospital_soid
AND flu_positive.encounter_id = base.raw_encounter_id
WHERE
(
(
(
(
(
base.scope_encounter_type = 'INP'
AND order_detail.p_cli_order_status IN (98438,
     98435,
     399303726,
     959856,
     399014726,
     98442)
AND order_detail.p_prescribed_at IS NOT NULL
)
AND order_detail.p_is_del = 0
AND COALESCE(order_detail.p_lake_del_flag,
     0) = 0
)
AND order_detail.d_is_del = 0
AND COALESCE(order_detail.d_lake_del_flag,
     0) = 0
AND COALESCE(order_detail.d_cs_name,
     '') NOT LIKE '%皮试%'
)
AND (
order_detail.d_hospital_soid = order_detail.p_hospital_soid
AND order_detail.d_cli_order_id = order_detail.p_cli_order_id
)
)
)
AND base.raw_person_id IS NOT NULL
GROUP BY
base.raw_hospital_soid,
base.raw_encounter_id,
base.raw_person_id
;
-- 05.02 重症及死亡标签
-- 取数与判定：按本次住院分别汇总重症和死亡证据。
-- 输出与用途：输出原flu_sev_flag和inp_death_flag。
-- 临时表：tmp_infect_qctag_inp_enc_09_severity
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_09_severity;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_09_severity
(
ENCOUNTER_ID numeric(19,
    0),
FLU_SEV_FLAG varchar(8),
HOSPITAL_SOID numeric(19,
    0),
INP_DEATH_FLAG varchar(8)
);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_09_severity
(
ENCOUNTER_ID,
FLU_SEV_FLAG,
HOSPITAL_SOID,
INP_DEATH_FLAG
)
SELECT
encounter_id,
CASE 
WHEN BOOL_OR(severe_evidence) 
THEN '98175' 
ELSE '98176' 
END AS flu_sev_flag,
hospital_soid,
CASE 
WHEN BOOL_OR(death_evidence) 
THEN '98175' 
ELSE '98176' 
END AS inp_death_flag
FROM
tmp.tmp_infect_qctag_inp_enc_09_severe_death_clinical_evidence
GROUP BY
hospital_soid,
encounter_id
;
-- ============================================================
-- 09 最终结果与写入
-- ============================================================
-- 09.01a 腹泻病原检验分词
-- 保留符合原标本、项目和结果条件的分词片段，供腹泻病原标签判定。
-- 临时表：tmp_infect_qctag_inp_enc_09_path_fragments
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_09_path_fragments;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_09_path_fragments
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0),
SOURCE_KIND varchar(32),
FRAGMENT text
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_09_path_fragments
(
HOSPITAL_SOID,
ENCOUNTER_ID,
SOURCE_KIND,
FRAGMENT
)
SELECT
path_report_items.hospital_soid,
path_report_items.encounter_id,
path_report_items.source_kind,
result_fragment.fragment
FROM tmp.tmp_infect_qctag_inp_enc_04_path_report_items AS path_report_items
CROSS 
JOIN LATERAL REGEXP_SPLIT_TO_TABLE(
CASE
WHEN path_report_items.source_kind = 'LIS'
THEN CONCAT_WS(
'；',
CASE
WHEN path_report_items.resultchar IN ('阳性',
     '阳性(+)',
     '阳性（+）',
     '陽性',
     '+',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR path_report_items.result IN ('阳性',
     '阳性(+)',
     '阳性（+）',
     '陽性',
     '+',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
THEN path_report_items.project_name || '：阳性'
END,
path_report_items.resultchar,
path_report_items.result
)
ELSE CONCAT_WS('：',
     path_report_items.pathogen_name,
     path_report_items.result)
END,
(e'[，,
    ；' || CHR(59) || E'。\r\n]+')
) AS result_fragment(fragment)
WHERE
(
path_report_items.samplename ~ '(粪|大便|便标本|肛拭|直肠拭|血|血液|血清|血浆)'
AND path_report_items.project_name ~ '(核酸|RNA|DNA|PCR|抗原|抗体|IgM|IgA|培养|鉴定|病原|寄生虫|原虫|镜检|涂片)'
AND NOT path_report_items.project_name ~ '(白细胞|红细胞|潜血|隐血|钙卫蛋白|乳铁蛋白|降钙素原|C反应蛋白|IgG|IGG|免疫球蛋白G)'
AND NOT path_report_items.resultchar IN (
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOT DETECTED',
'NOTDETECTED',
'待审核',
'待复核',
'待确认',
'可疑',
'无效',
'未完成'
)
AND NOT path_report_items.result IN (
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOT DETECTED',
'NOTDETECTED',
'待审核',
'待复核',
'待确认',
'可疑',
'无效',
'未完成',
'污染',
'定植'
)
)
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_09_path_fragments;
-- 09.01b 住院补液与 ORS 病历分词
-- 共用腹泻诊断、病历状态、在院时间和实际给予条件，两个标签分别判定文本。
-- 临时表：tmp_infect_qctag_inp_enc_09_emr_phrases
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_09_emr_phrases;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_09_emr_phrases
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0),
PHRASE text
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_09_emr_phrases
(
HOSPITAL_SOID,
ENCOUNTER_ID,
PHRASE
)
SELECT
base_2.raw_hospital_soid,
base_2.raw_encounter_id,
phrase
FROM tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN ods_win60.inpatient_emr_set AS inpatient_emr_set
ON main.raw_hospital_soid = inpatient_emr_set.hospital_soid
AND main.raw_encounter_id = inpatient_emr_set.encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_01_base AS base_2
ON base_2.raw_hospital_soid = inpatient_emr_set.hospital_soid
AND base_2.raw_encounter_id = inpatient_emr_set.encounter_id
INNER JOIN ods_win60.inpatient_emr_content AS inpatient_emr_content
ON inpatient_emr_content.hospital_soid = inpatient_emr_set.hospital_soid
AND inpatient_emr_content.inp_emr_record_id = inpatient_emr_set.inp_emr_record_id
AND inpatient_emr_content.inp_emr_set_id = inpatient_emr_set.inp_emr_set_id
CROSS 
JOIN REGEXP_SPLIT_TO_TABLE(
REGEXP_REPLACE(
UPPER(COALESCE(inpatient_emr_content.inp_emr_content_plain_text,
     '')),
'[[:blank:]]+',
'',
'g'
),
(e'[。；' || CHR(59) || E'\r\n，,
    ]+|另(予以|给予|予|行|用)')
) AS emr_fragment(phrase)
INNER JOIN tmp.tmp_infect_qctag_inp_enc_02_diagnosis AS diarrhea
ON diarrhea.hospital_soid = base_2.raw_hospital_soid
AND diarrhea.encounter_id = base_2.raw_encounter_id
AND diarrhea.diarr_diag_flag = '98175'
WHERE
(
(
(
inpatient_emr_set.inp_emr_set_created_at >= base_2.raw_admitted_at
AND (
inpatient_emr_set.inp_emr_set_created_at <= base_2.discharged_at
OR base_2.discharged_at IS NULL
)
AND (
(
NOT phrase ~ '(拟|计划|建议|嘱咐|准备|将于|明日|尚待)'
AND phrase ~ '((已|实际|完成|正在)(给予|予以|饮用|服用|口服|饮入|摄入|鼻饲|喂入|用|饮|服|喂)|(给予|予以|予|饮用|服用|饮入|摄入|喂入))'
AND inpatient_emr_set.inp_emr_set_created_at <= base_2.discharged_at
AND inpatient_emr_set.inp_emr_set_created_at >= base_2.raw_admitted_at
)
)
)
AND (
(
inpatient_emr_set.inp_emr_status IN ('390030406',
     '390030407')
AND (
inpatient_emr_content.encounter_id = inpatient_emr_set.encounter_id
OR inpatient_emr_content.encounter_id IS NULL
)
AND inpatient_emr_content.is_del = 0
AND COALESCE(inpatient_emr_content.lake_del_flag,
     0) = 0
AND COALESCE(
inpatient_emr_content.modified_at,
inpatient_emr_content.created_at,
inpatient_emr_set.inp_emr_set_created_at
) IS NOT NULL
AND inpatient_emr_set.inp_emr_set_created_at IS NOT NULL
AND inpatient_emr_set.is_del = 0
AND COALESCE(inpatient_emr_set.lake_del_flag,
     0) = 0
AND COALESCE(
inpatient_emr_set.modified_at,
inpatient_emr_set.created_at,
inpatient_emr_set.inp_emr_set_created_at
) IS NOT NULL
)
AND base_2.scope_encounter_type = 'INP'
)
)
)
AND (
(
base_2.raw_person_id IS NOT NULL
AND base_2.discharged_at IS NOT NULL
)
)
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_09_emr_phrases;
-- 09.01c 住院标签证据
-- 补液和 ORS 共用医嘱与病历取数，两个抗菌药标签共用药品分类，各来源先按就诊汇总。
-- 临时表：tmp_infect_qctag_inp_enc_09_flag_hits
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_09_flag_hits;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_09_flag_hits
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0),
ABX_SYS_USE_FLAG smallint,
DIARR_PATHPOS_FLAG smallint,
FLUID_THER_FLAG smallint,
ORS_USE_FLAG smallint,
HCV_ANTIVIRAL_THER_FLAG smallint,
ABX_SYSTEMIC_FLAG smallint
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_09_flag_hits
(
HOSPITAL_SOID,
ENCOUNTER_ID,
ABX_SYS_USE_FLAG,
DIARR_PATHPOS_FLAG,
FLUID_THER_FLAG,
ORS_USE_FLAG,
HCV_ANTIVIRAL_THER_FLAG,
ABX_SYSTEMIC_FLAG
)
SELECT
result_fragment.hospital_soid AS hospital_soid,
result_fragment.encounter_id AS encounter_id,
0 AS abx_sys_use_flag,
1 AS diarr_pathpos_flag,
0 AS fluid_ther_flag,
0 AS ors_use_flag,
0 AS hcv_antiviral_ther_flag,
0 AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_inp_enc_09_path_fragments AS result_fragment
WHERE
(
(
TRIM(result_fragment.fragment) ~ '(霍乱|伤寒|副伤寒|沙门|志贺|痢疾杆菌|弯曲菌|耶尔森|艰难梭|艰难芽孢|产气荚膜|致泻大肠|致病性大肠|产毒性大肠|侵袭性大肠|出血性大肠|肠集聚性大肠|STEC|EPEC|ETEC|EIEC|EHEC|EAEC|副溶血性弧菌|气单胞菌|邻单胞菌|葡萄球菌肠毒素|蜡样芽孢|轮状病毒|诺如病毒|诺瓦克|札如病毒|星状病毒|肠道腺病毒|腺病毒40|腺病毒41|念珠菌|贾第|隐孢子|等孢|环孢子|微孢子|芽囊原虫|溶组织内阿米巴|痢疾阿米巴|小袋纤毛|肠道滴虫|肠道原虫|肠道寄生虫|腹泻病原|肠道病原)'
AND (
result_fragment.source_kind <> 'LIS'
OR TRIM(result_fragment.fragment) ~ '(检出|检测到|检测出|阳性|陽性|POSITIVE|DETECTED)'
)
AND NOT TRIM(result_fragment.fragment) ~ '(未检出|未检测到|未检测出|未见|未发现|未查见|未查到|阴性|陰性|待审核|待复核|待确认|可疑|无效|未完成|不能排除|疑似)'
AND NOT UPPER(TRIM(result_fragment.fragment)) ~ '(^|[^A-Z])(NEGATIVE|NOT[[:space:]]*DETECTED|NOT[[:space:]]+SEEN)([^A-Z]|$)'
AND NOT TRIM(result_fragment.fragment) ~ '(^|[：:（([:space:]])(污染|定植)([）)[:space:]]|$)|污染菌|定植菌|标本污染|判定为污染|考虑污染|提示污染|不能排除污染|[^非未无](污染|定植)$'
)
)
GROUP BY result_fragment.hospital_soid,
     result_fragment.encounter_id
UNION ALL
SELECT
order_detail.p_hospital_soid AS hospital_soid,
order_detail.p_encounter_id AS encounter_id,
0 AS abx_sys_use_flag,
0 AS diarr_pathpos_flag,
MAX(
CASE 
WHEN (
(
(
(
(
COALESCE(order_detail.p_start_at,
     order_detail.p_prescribed_at) >= base_2.raw_admitted_at
AND CONCAT_WS(
' ',
order_detail.d_cs_name,
order_detail.d_goods_name,
order_detail.d_order_item_content,
order_detail.d_advice
) ~* '(补液|口服补液|ORS|葡萄糖|氯化钠|林格|乳酸钠|碳酸氢钠|复方电解质|平衡盐|糖盐)'
AND (
COALESCE(order_detail.p_start_at,
     order_detail.p_prescribed_at) <= base_2.discharged_at
OR base_2.discharged_at IS NULL
)
AND NOT COALESCE(order_detail.d_advice,
     '') ~ '(宣教|计划|未实施|拒绝|未用|不用|不予|停用|普通饮水|溶媒|溶剂|载液|稀释|配药|冲管|封管|营养|输血)'
AND NOT COALESCE(order_detail.d_advice,
     '') ~ '(不|未|非|无需|无须|不需)(用于|作为|用作|以|予以|进行)?(预防脱水|防止脱水|防治脱水|纠正脱水|治疗脱水|补充水分|补充水电解质|纠正水电解质紊乱|纠正水电解质失衡)'
)
AND (
(
order_detail.p_cli_order_status IN (98438,
     98435,
     399303726,
     959856,
     399014726,
     98442)
AND order_detail.p_prescribed_at IS NOT NULL
AND (
order_detail.d_encounter_id = order_detail.p_encounter_id
OR order_detail.d_encounter_id IS NULL
)
AND order_detail.d_is_del = 0
AND COALESCE(order_detail.d_lake_del_flag,
     0) = 0
AND order_detail.p_is_del = 0
AND COALESCE(order_detail.p_lake_del_flag,
     0) = 0
)
AND base_2.scope_encounter_type = 'INP'
)
)
AND (
order_detail.d_hospital_soid = order_detail.p_hospital_soid
AND order_detail.d_cli_order_id = order_detail.p_cli_order_id
)
)
)
AND (
(
base_2.raw_person_id IS NOT NULL
AND base_2.discharged_at IS NOT NULL
)
)
) 
THEN 1 
ELSE 0 
END) AS fluid_ther_flag,
MAX(
CASE 
WHEN (
(
(
(
(
COALESCE(order_detail.p_start_at,
     order_detail.p_prescribed_at) >= base_2.raw_admitted_at
AND CONCAT_WS(
' ',
order_detail.d_cs_name,
order_detail.d_goods_name,
order_detail.d_order_item_content,
order_detail.d_advice
) ~* '(ORS|口服补液盐)'
AND (
COALESCE(order_detail.p_start_at,
     order_detail.p_prescribed_at) <= base_2.discharged_at
OR base_2.discharged_at IS NULL
)
AND NOT COALESCE(order_detail.d_advice,
     '') ~ '(宣教|计划|未实施|拒绝|未用|不用|不予|停用|普通饮水|溶媒|溶剂|载液|稀释|配药|冲管|封管|营养|输血)'
AND NOT COALESCE(order_detail.d_advice,
     '') ~ '(不|未|非|无需|无须|不需)(用于|作为|用作|以|予以|进行)?(预防脱水|防止脱水|防治脱水|纠正脱水|治疗脱水|补充水分|补充水电解质|纠正水电解质紊乱|纠正水电解质失衡)'
)
AND (
(
order_detail.p_cli_order_status IN (98438,
     98435,
     399303726,
     959856,
     399014726,
     98442)
AND COALESCE(order_detail.d_dosage_route_code,
     order_detail.p_dosage_route_code) IN (142435,
     951865,
     399201991,
     142447,
     951873,
     142460,
     973462,
     399585753,
     399585754)
AND order_detail.p_prescribed_at IS NOT NULL
AND (
order_detail.d_encounter_id = order_detail.p_encounter_id
OR order_detail.d_encounter_id IS NULL
)
AND order_detail.d_is_del = 0
AND COALESCE(order_detail.d_lake_del_flag,
     0) = 0
AND order_detail.p_is_del = 0
AND COALESCE(order_detail.p_lake_del_flag,
     0) = 0
)
AND base_2.scope_encounter_type = 'INP'
)
)
AND (
order_detail.d_hospital_soid = order_detail.p_hospital_soid
AND order_detail.d_cli_order_id = order_detail.p_cli_order_id
)
)
)
AND (
(
base_2.raw_person_id IS NOT NULL
AND base_2.discharged_at IS NOT NULL
)
)
) 
THEN 1 
ELSE 0 
END) AS ors_use_flag,
0 AS hcv_antiviral_ther_flag,
0 AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_03_order_source AS order_detail
ON main.raw_hospital_soid = order_detail.p_hospital_soid
AND main.raw_encounter_id = order_detail.p_encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_01_base AS base_2
ON base_2.raw_hospital_soid = order_detail.p_hospital_soid
AND base_2.raw_encounter_id = order_detail.p_encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_02_diagnosis AS diarrhea
ON diarrhea.hospital_soid = base_2.raw_hospital_soid
AND diarrhea.encounter_id = base_2.raw_encounter_id
AND diarrhea.diarr_diag_flag = '98175'
GROUP BY order_detail.p_hospital_soid,
     order_detail.p_encounter_id
UNION ALL
SELECT
hospital_soid AS hospital_soid,
encounter_id AS encounter_id,
0 AS abx_sys_use_flag,
0 AS diarr_pathpos_flag,
MAX(
CASE 
WHEN (
NOT phrase ~ '(米汤[样状]便|既往|入院前|来院前|居家|未饮|未服|拒服|未用|禁用|未能|没有|拒绝|停止|禁止|宣教|指导|教会|考虑|必要时|如果|普通饮食|普通饮水)'
AND phrase ~ '(口服补液盐|ORS|米汤加盐|盐糖水|糖盐水|糖盐液|补液|自制口服补液液|自制口服补液溶液|氯化钠|葡萄糖|复方电解质|平衡盐|林格)'
AND NOT phrase ~ ('(仅|单纯|只)(作|供|为|用于|作为|用作)?[^。；' || CHR(59) || '\r\n，,
    ]*(溶媒|溶剂|载液|稀释|配药|冲管|封管|营养|输血)')
AND NOT phrase ~ '(不|未|非|无需|无须|不需)(用于|作为|用作|以|予以|进行)?(预防脱水|防止脱水|防治脱水|纠正脱水|治疗脱水|补充水分|补充水电解质|纠正水电解质紊乱|纠正水电解质失衡)'
AND (
phrase ~ '(口服补液盐|ORS|补液)'
OR phrase ~ '(预防脱水|防止脱水|防治脱水|纠正脱水|治疗脱水|补充水分|补充水电解质|纠正水电解质紊乱|纠正水电解质失衡)'
)
) 
THEN 1 
ELSE 0 
END) AS fluid_ther_flag,
MAX(
CASE 
WHEN (
NOT phrase ~ '(米汤[样状]便|既往|入院前|来院前|居家|未饮|未服|拒服|未用|禁用|未能|没有|拒绝|停止|禁止|宣教|指导|教会|考虑|必要时|如果|普通饮食|普通饮水)'
AND REGEXP_REPLACE(UPPER(phrase),
     '(口服补液盐溶液|口服补液盐散|口服补液盐|ORS[ⅢⅡⅠI0-9]*)',
     '',
     'g') ~ '(口服|鼻饲|经.{0,
    2}胃管|经.{0,
    2}胃肠)'
AND NOT phrase ~ '(未|不|无|非|禁|禁止)(经)?(口服|鼻饲|胃管|胃肠)'
AND phrase ~ '(口服补液盐|ORS|口服补液盐散|口服补液盐溶液)'
AND NOT phrase ~ ('(仅|单纯|只)(作|供|为|用于|作为|用作)?[^。；' || CHR(59) || '\r\n，,
    ]*(溶媒|溶剂|载液|稀释|配药|冲管|封管|营养|输血)')
AND NOT phrase ~ '(不|未|非|无需|无须|不需)(用于|作为|用作|以|予以|进行)?(预防脱水|防止脱水|防治脱水|纠正脱水|治疗脱水|补充水分|补充水电解质|纠正水电解质紊乱|纠正水电解质失衡)'
) 
THEN 1 
ELSE 0 
END) AS ors_use_flag,
0 AS hcv_antiviral_ther_flag,
0 AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_inp_enc_09_emr_phrases
GROUP BY hospital_soid,
     encounter_id
UNION ALL
SELECT
hospital_soid AS hospital_soid,
encounter_id AS encounter_id,
0 AS abx_sys_use_flag,
0 AS diarr_pathpos_flag,
0 AS fluid_ther_flag,
0 AS ors_use_flag,
1 AS hcv_antiviral_ther_flag,
0 AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_inp_enc_08_hcv_drug_qualifying_therapy
GROUP BY hospital_soid,
     encounter_id
UNION ALL
SELECT
base_2.raw_hospital_soid AS hospital_soid,
base_2.raw_encounter_id AS encounter_id,
MAX(
CASE 
WHEN (
(
(
(
(
(
order_detail.p_is_del = 0
AND COALESCE(order_detail.p_lake_del_flag,
     0) = 0
AND order_detail.p_cli_order_status IN (98438,
     98435,
     399303726,
     959856,
     399014726,
     98442)
AND order_detail.d_drug_use_intention_code IN (383941,
     399566217,
     399566218)
AND COALESCE(order_detail.d_cs_name,
     '') NOT LIKE '%皮试%'
AND order_detail.p_prescribed_at >= base_2.raw_admitted_at
AND order_detail.p_prescribed_at <= base_2.discharged_at
AND order_detail.p_cli_order_scenario_code <> 399201295
)
AND order_detail.d_is_del = 0
AND COALESCE(order_detail.d_lake_del_flag,
     0) = 0
)
)
)
AND (
order_detail.d_hospital_soid = order_detail.p_hospital_soid
AND order_detail.d_cli_order_id = order_detail.p_cli_order_id
)
)
) 
THEN 1 
ELSE 0 
END) AS abx_sys_use_flag,
0 AS diarr_pathpos_flag,
0 AS fluid_ther_flag,
0 AS ors_use_flag,
0 AS hcv_antiviral_ther_flag,
MAX(
CASE 
WHEN (
(
(
(
(
(
(
base_2.scope_encounter_type = 'INP'
AND order_detail.p_cli_order_status IN (98438,
     98435,
     399303726,
     959856,
     399014726,
     98442)
AND order_detail.d_drug_use_intention_code IN (383941,
     399566217,
     399566218)
AND order_detail.p_prescribed_at >= base_2.raw_admitted_at
AND order_detail.p_prescribed_at <= base_2.discharged_at
AND order_detail.p_prescribed_at IS NOT NULL
)
AND order_detail.p_is_del = 0
AND COALESCE(order_detail.p_lake_del_flag,
     0) = 0
)
AND order_detail.d_is_del = 0
AND COALESCE(order_detail.d_lake_del_flag,
     0) = 0
AND COALESCE(order_detail.d_cs_name,
     '') NOT LIKE '%皮试%'
AND (
order_detail.d_encounter_id IS NULL
OR order_detail.d_encounter_id = order_detail.p_encounter_id
)
)
AND (
order_detail.d_hospital_soid = order_detail.p_hospital_soid
AND order_detail.d_cli_order_id = order_detail.p_cli_order_id
)
)
)
)
AND (
base_2.raw_person_id IS NOT NULL
AND base_2.discharged_at IS NOT NULL
)
) 
THEN 1 
ELSE 0 
END) AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_inp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_inp_enc_01_base AS base_2
ON main.raw_hospital_soid = base_2.raw_hospital_soid
AND main.raw_encounter_id = base_2.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_03_order_source AS order_detail
ON order_detail.p_hospital_soid = base_2.raw_hospital_soid
AND order_detail.p_encounter_id = base_2.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_inp_enc_03_medicine_source AS medicine_detail
ON medicine_detail.p_hospital_soid = order_detail.d_hospital_soid
AND medicine_detail.p_cs_id = order_detail.d_cs_id
GROUP BY base_2.raw_hospital_soid,
     base_2.raw_encounter_id
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_09_flag_hits;
-- 09.01d 住院标签汇总
-- 按源医院和原始就诊键合并各来源证据，每就诊只回接一行标签。
-- 临时表：tmp_infect_qctag_inp_enc_09_flags
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_09_flags;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_09_flags
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0),
ABX_SYS_USE_FLAG varchar(8),
DIARR_PATHPOS_FLAG varchar(8),
FLUID_THER_FLAG varchar(8),
ORS_USE_FLAG varchar(8),
HCV_ANTIVIRAL_THER_FLAG varchar(8),
ABX_SYSTEMIC_FLAG varchar(8)
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_inp_enc_09_flags
(
HOSPITAL_SOID,
ENCOUNTER_ID,
ABX_SYS_USE_FLAG,
DIARR_PATHPOS_FLAG,
FLUID_THER_FLAG,
ORS_USE_FLAG,
HCV_ANTIVIRAL_THER_FLAG,
ABX_SYSTEMIC_FLAG
)
SELECT
hits.hospital_soid,
hits.encounter_id,
CASE 
WHEN MAX(hits.abx_sys_use_flag) = 1 
THEN '98175' 
ELSE '98176' 
END AS abx_sys_use_flag,
CASE 
WHEN MAX(hits.diarr_pathpos_flag) = 1 
THEN '98175' 
ELSE '98176' 
END AS diarr_pathpos_flag,
CASE 
WHEN MAX(hits.fluid_ther_flag) = 1 
THEN '98175' 
ELSE '98176' 
END AS fluid_ther_flag,
CASE 
WHEN MAX(hits.ors_use_flag) = 1 
THEN '98175' 
ELSE '98176' 
END AS ors_use_flag,
CASE 
WHEN MAX(hits.hcv_antiviral_ther_flag) = 1 
THEN '98175' 
ELSE '98176' 
END AS hcv_antiviral_ther_flag,
CASE 
WHEN MAX(hits.abx_systemic_flag) = 1 
THEN '98175' 
ELSE '98176' 
END AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_inp_enc_09_flag_hits AS hits
GROUP BY hits.hospital_soid,
     hits.encounter_id
;
ANALYZE tmp.tmp_infect_qctag_inp_enc_09_flags;
-- 09.01 最终结果
-- 取数与判定：按原正式列顺序组合本批基础字段及标签；未命中标志沿原合同处理。
-- 输出与用途：后续在同一事务内清退本批旧键并写入，正式表和字段不变。
-- 临时表：tmp_infect_qctag_inp_enc_99_final
-- 补液：共用本次腹泻范围；医嘱与病历两路取证，住院病历要求规定的实际给予叙述，排除仅计划/建议、否定、拒用、载液及冲管等。
-- ORS：医嘱保留九码口服/肠内途径；病历核给药途径及否定，不将该门槛套给补液分母。
-- 抗菌药：按有效医嘱及抗菌分类判定；住院流感治疗用途另按原三码，门诊不追加该限制。
-- 病原：LIS及微生物结果按片段匹配病原与阳性，排除未检出、污染、定植和无关感染。
-- HCV：RNA完成与阳性分开；首次抗体阳性核同院必要历史，身份缺失保持NULL。
-- HCV治疗：完整复方或满足时间重叠的联合组分；单个组分不代替完整方案。
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_99_final;
CREATE TABLE tmp.tmp_infect_qctag_inp_enc_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
ADMITTED_AT timestamp,
DISCHARGED_AT timestamp,
STAT_DATE date,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
MAIN_DX_CODE varchar(64),
MAIN_DX_NO varchar(64),
MAIN_DX_NAME varchar(256),
DISCHARGE_OUTCOME_CODE varchar(64),
DISCHARGE_OUTCOME_NO varchar(64),
DISCHARGE_OUTCOME_NAME varchar(128),
FLU_DIAG_FLAG varchar(8),
FLU_ANTIVIRAL_DRUG_FLAG varchar(8),
FLU_ANTIVIRAL_PREPATHPOS_FLAG varchar(8),
FLU_SEV_FLAG varchar(8),
ABX_SYS_USE_FLAG varchar(8),
DIARR_DIAG_FLAG varchar(8),
DIARR_PATHPOS_FLAG varchar(8),
FLUID_THER_FLAG varchar(8),
ORS_USE_FLAG varchar(8),
HCV_DIAG_FLAG varchar(8),
HCV_AB_FIRST_POS_FLAG varchar(8),
HCV_RNA_TEST_FLAG varchar(8),
HCV_RNA_POS_FLAG varchar(8),
HCV_ANTIVIRAL_THER_FLAG varchar(8),
ABX_SYSTEMIC_FLAG varchar(8),
INP_DEATH_FLAG varchar(8),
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
INSERT INTO tmp.tmp_infect_qctag_inp_enc_99_final
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
ADMITTED_AT,
DISCHARGED_AT,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
MAIN_DX_CODE,
MAIN_DX_NO,
MAIN_DX_NAME,
DISCHARGE_OUTCOME_CODE,
DISCHARGE_OUTCOME_NO,
DISCHARGE_OUTCOME_NAME,
FLU_DIAG_FLAG,
FLU_ANTIVIRAL_DRUG_FLAG,
FLU_ANTIVIRAL_PREPATHPOS_FLAG,
FLU_SEV_FLAG,
ABX_SYS_USE_FLAG,
DIARR_DIAG_FLAG,
DIARR_PATHPOS_FLAG,
FLUID_THER_FLAG,
ORS_USE_FLAG,
HCV_DIAG_FLAG,
HCV_AB_FIRST_POS_FLAG,
HCV_RNA_TEST_FLAG,
HCV_RNA_POS_FLAG,
HCV_ANTIVIRAL_THER_FLAG,
ABX_SYSTEMIC_FLAG,
INP_DEATH_FLAG,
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
base.encounter_id AS encounter_id,
base.encounter_type_code AS encounter_type_code,
base.encounter_type_no AS encounter_type_no,
base.encounter_type_name AS encounter_type_name,
base.person_id AS person_id,
base.full_name AS full_name,
base.birth_date AS birth_date,
base.admitted_at AS admitted_at,
base.discharged_at AS discharged_at,
base.stat_date AS stat_date,
base.dept_id AS dept_id,
base.dept_no AS dept_no,
base.dept_name AS dept_name,
diagnosis.main_dx_code AS main_dx_code,
diagnosis.main_dx_no AS main_dx_no,
diagnosis.main_dx_name AS main_dx_name,
base.discharge_outcome_code AS discharge_outcome_code,
base.discharge_outcome_no AS discharge_outcome_no,
base.discharge_outcome_name AS discharge_outcome_name,
COALESCE(diagnosis.flu_diag_flag,
     '98176') AS flu_diag_flag,
COALESCE(av.drug_flag,
     '98176') AS flu_antiviral_drug_flag,
COALESCE(av.prepathpos_flag,
     '98176') AS flu_antiviral_prepathpos_flag,
COALESCE(severity.flu_sev_flag,
     '98176') AS flu_sev_flag,
COALESCE(flags.abx_sys_use_flag,
     '98176') AS abx_sys_use_flag,
COALESCE(diagnosis.diarr_diag_flag,
     '98176') AS diarr_diag_flag,
COALESCE(flags.diarr_pathpos_flag,
     '98176') AS diarr_pathpos_flag,
COALESCE(flags.fluid_ther_flag,
     '98176') AS fluid_ther_flag,
COALESCE(flags.ors_use_flag,
     '98176') AS ors_use_flag,
COALESCE(diagnosis.hcv_diag_flag,
     '98176') AS hcv_diag_flag,
CASE 
WHEN hcv.encounter_id IS NULL 
THEN '98176' 
ELSE hcv.hcv_ab_first_pos_flag 
END AS hcv_ab_first_pos_flag,
COALESCE(hcv.hcv_rna_test_flag,
     '98176') AS hcv_rna_test_flag,
COALESCE(hcv.hcv_rna_pos_flag,
     '98176') AS hcv_rna_pos_flag,
COALESCE(flags.hcv_antiviral_ther_flag,
     '98176') AS hcv_antiviral_ther_flag,
COALESCE(flags.abx_systemic_flag,
     '98176') AS abx_systemic_flag,
COALESCE(severity.inp_death_flag,
     '98176') AS inp_death_flag,
base.current_status AS current_status,
base.hospital_area_id AS hospital_area_id,
base.hospital_area_no AS hospital_area_no,
base.hosp_scope_soid AS hosp_scope_soid,
base.hospital_soid AS hospital_soid,
base.sys_soid AS sys_soid,
base.is_del AS is_del,
base.created_at AS created_at,
base.modified_at AS modified_at,
base.sys_data_source AS sys_data_source,
base.is_sync AS is_sync,
base.local_created_at AS local_created_at,
base.local_modified_at AS local_modified_at,
base.source_table_created_at AS source_table_created_at,
base.local_table_created_at AS local_table_created_at
FROM
tmp.tmp_infect_qctag_inp_enc_01_base AS base
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_02_diagnosis AS diagnosis
ON diagnosis.hospital_soid = base.raw_hospital_soid
AND diagnosis.encounter_id = base.raw_encounter_id
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_03_first_order AS av
ON av.hospital_soid = base.raw_hospital_soid
AND av.encounter_id = base.raw_encounter_id
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_07_hcv_flags AS hcv
ON hcv.hospital_soid = base.raw_hospital_soid
AND hcv.encounter_id = base.raw_encounter_id
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_09_severity AS severity
ON severity.hospital_soid = base.raw_hospital_soid
AND severity.encounter_id = base.raw_encounter_id
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_09_flags AS flags
ON flags.hospital_soid = base.raw_hospital_soid
AND flags.encounter_id = base.raw_encounter_id
;
-- 写入前核验：同一正式键若来自多个源医院，拒绝本事务，避免清退其他医院结果。
CREATE UNIQUE INDEX idx_inp_ownership ON tmp.tmp_infect_qctag_inp_enc_00_key_ownership (encounter_id_text,
    hosp_scope_soid);
-- ============================================================
-- 10 清退与写入
-- 清退范围：本批受影响就诊/患者的原机构、系统及业务键；人员作业重建昨日快照。
-- 写入结果：按原正式列顺序写入；清退、插入与键检查在同一事务内提交。
-- ============================================================
DELETE 
FROM public.infect_qctag_inp_enc target USING tmp.tmp_infect_qctag_inp_enc_main scope 
WHERE target.sys_soid='WIN60' 
AND target.encounter_id=scope.encounter_id_text 
AND target.hosp_scope_soid=scope.hosp_scope_soid;
INSERT INTO public.infect_qctag_inp_enc
(
ENCOUNTER_ID,
     -- 就诊标识
ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
PERSON_ID,
     -- 患者信息标识
FULL_NAME,
     -- 姓名
BIRTH_DATE,
     -- 出生日期
ADMITTED_AT,
     -- 入院时间
DISCHARGED_AT,
     -- 出院时间
STAT_DATE,
     -- 统计日期（实际出院日）
DEPT_ID,
     -- 科室标识
DEPT_NO,
     -- 科室编号
DEPT_NAME,
     -- 科室名称
MAIN_DX_CODE,
     -- 主要诊断代码
MAIN_DX_NO,
     -- 主要诊断编号
MAIN_DX_NAME,
     -- 主要诊断名称
DISCHARGE_OUTCOME_CODE,
     -- 出院转归代码
DISCHARGE_OUTCOME_NO,
     -- 出院转归编号
DISCHARGE_OUTCOME_NAME,
     -- 出院转归名称
FLU_DIAG_FLAG,
     -- 流感诊断标志
FLU_ANTIVIRAL_DRUG_FLAG,
     -- 使用抗流感病毒药物标志
FLU_ANTIVIRAL_PREPATHPOS_FLAG,
     -- 抗流感病毒药物使用前病原学诊断阳性标志
FLU_SEV_FLAG,
     -- 流感重症标志
ABX_SYS_USE_FLAG,
     -- 住院全身抗菌治疗标志（含本项治疗用途筛选）
DIARR_DIAG_FLAG,
     -- 感染性腹泻诊断标志
DIARR_PATHPOS_FLAG,
     -- 感染性腹泻病原学诊断阳性标志
FLUID_THER_FLAG,
     -- 行补液治疗标志（普通补液不限定ORS途径）
ORS_USE_FLAG,
     -- 口服补液盐使用标志（按本项途径及文书规则）
HCV_DIAG_FLAG,
     -- 丙肝诊断标志
HCV_AB_FIRST_POS_FLAG,
     -- 首次HCV抗体阳性标志（沿现有患者映射；身份不明为NULL）
HCV_RNA_TEST_FLAG,
     -- 本次就诊HCV-RNA检测完成标志（阴性也算完成）
HCV_RNA_POS_FLAG,
     -- HCV-RNA阳性标志
HCV_ANTIVIRAL_THER_FLAG,
     -- 本次完整抗病毒方案有效开嘱标志（不代表实际给药或完成疗程）
ABX_SYSTEMIC_FLAG,
     -- 全身抗菌药物使用标志（按本项有效医嘱条件）
INP_DEATH_FLAG,
     -- 住院死亡标志
CURRENT_STATUS,
     -- 当前记录状态
HOSPITAL_AREA_ID,
     -- 院区标识
HOSPITAL_AREA_NO,
     -- 院区编号
HOSP_SCOPE_SOID,
     -- 医疗机构SOID（源机构码映射org.id，缺失回退1）
HOSPITAL_SOID,
     -- 院区SOID（源院区码映射hos.id）
SYS_SOID,
     -- 系统SOID
IS_DEL,
     -- 逻辑删除
CREATED_AT,
     -- 创建时间
MODIFIED_AT,
     -- 最后修改时间
SYS_DATA_SOURCE,
     -- 系统数据来源
IS_SYNC,
     -- 同步标志
LOCAL_CREATED_AT,
     -- 本地创建时间
LOCAL_MODIFIED_AT,
     -- 本地修改时间
SOURCE_TABLE_CREATED_AT,
     -- 源端审计时间（主就诊表lake_modified_at）
LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
final.encounter_id AS encounter_id,
final.encounter_type_code AS encounter_type_code,
final.encounter_type_no AS encounter_type_no,
final.encounter_type_name AS encounter_type_name,
final.person_id AS person_id,
final.full_name AS full_name,
final.birth_date AS birth_date,
final.admitted_at AS admitted_at,
final.discharged_at AS discharged_at,
final.stat_date AS stat_date,
final.dept_id AS dept_id,
final.dept_no AS dept_no,
final.dept_name AS dept_name,
final.main_dx_code AS main_dx_code,
final.main_dx_no AS main_dx_no,
final.main_dx_name AS main_dx_name,
final.discharge_outcome_code AS discharge_outcome_code,
final.discharge_outcome_no AS discharge_outcome_no,
final.discharge_outcome_name AS discharge_outcome_name,
final.flu_diag_flag AS flu_diag_flag,
final.flu_antiviral_drug_flag AS flu_antiviral_drug_flag,
final.flu_antiviral_prepathpos_flag AS flu_antiviral_prepathpos_flag,
final.flu_sev_flag AS flu_sev_flag,
final.abx_sys_use_flag AS abx_sys_use_flag,
final.diarr_diag_flag AS diarr_diag_flag,
final.diarr_pathpos_flag AS diarr_pathpos_flag,
final.fluid_ther_flag AS fluid_ther_flag,
final.ors_use_flag AS ors_use_flag,
final.hcv_diag_flag AS hcv_diag_flag,
final.hcv_ab_first_pos_flag AS hcv_ab_first_pos_flag,
final.hcv_rna_test_flag AS hcv_rna_test_flag,
final.hcv_rna_pos_flag AS hcv_rna_pos_flag,
final.hcv_antiviral_ther_flag AS hcv_antiviral_ther_flag,
final.abx_systemic_flag AS abx_systemic_flag,
final.inp_death_flag AS inp_death_flag,
final.current_status AS current_status,
final.hospital_area_id AS hospital_area_id,
final.hospital_area_no AS hospital_area_no,
final.hosp_scope_soid AS hosp_scope_soid,
final.hospital_soid AS hospital_soid,
final.sys_soid AS sys_soid,
final.is_del AS is_del,
final.created_at AS created_at,
final.modified_at AS modified_at,
final.sys_data_source AS sys_data_source,
final.is_sync AS is_sync,
final.local_created_at AS local_created_at,
final.local_modified_at AS local_modified_at,
final.source_table_created_at AS source_table_created_at,
final.local_table_created_at AS local_table_created_at
FROM
tmp.tmp_infect_qctag_inp_enc_99_final AS final
;
COMMIT;
```

## 子作业 3 (job500791176669423622 - INFECT_QCTAG_OUTP_ENC_60)

目标表：PUBLIC.INFECT_QCTAG_OUTP_ENC


```sql
-- ============================================================
-- INFECT_QCTAG_OUTP_ENC 感染性疾病专业HDW抽取脚本
-- 目标表：public.infect_qctag_outp_enc
-- 数据源：Win60门诊就诊、诊断、医嘱、药嘱、病历及药品映射；LIS/微生物；公共组织/字典；目标库：public。
-- ============================================================
-- ============================================================
-- 00 增量与正式键
-- ============================================================
-- 00.01a 业务源变更就诊键
-- 先按各来源修改时间收集受影响的源医院和就诊号，保留删除及映射变更触发。
-- 临时表：tmp_infect_qctag_outp_enc_00_changed_encounters
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_00_changed_encounters;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_00_changed_encounters
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0)
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_00_changed_encounters
(
HOSPITAL_SOID,
ENCOUNTER_ID
)
SELECT
clinical_order.hospital_soid,
clinical_order.encounter_id
FROM ods_win60.basic_data_mapping AS basic_data_mapping
CROSS 
JOIN ods_win60.clinical_order_item AS clinical_order_item
CROSS 
JOIN ods_win60.clinical_order AS clinical_order
WHERE
basic_data_mapping.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND clinical_order_item.hospital_soid = clinical_order.hospital_soid
AND clinical_order_item.cli_order_id = clinical_order.cli_order_id
AND basic_data_mapping.hospital_soid = clinical_order_item.hospital_soid
AND basic_data_mapping.his_basic_data_id = clinical_order_item.cs_id
UNION
SELECT
clinical_order.hospital_soid,
clinical_order.encounter_id
FROM ods_win60.clinical_order AS clinical_order
WHERE
clinical_order.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
clinical_order.hospital_soid,
clinical_order.encounter_id
FROM ods_win60.clinical_order_item AS clinical_order_item
CROSS 
JOIN ods_win60.clinical_order AS clinical_order
WHERE
clinical_order_item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND clinical_order_item.hospital_soid = clinical_order.hospital_soid
AND clinical_order_item.cli_order_id = clinical_order.cli_order_id
UNION
SELECT
diagnosis_encounter.hospital_soid,
diagnosis_encounter.encounter_id
FROM ods_win60.diagnosis_encounter AS diagnosis_encounter
WHERE
diagnosis_encounter.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
diagnosis_encounter.hospital_soid,
diagnosis_encounter.encounter_id
FROM ods_win60.diagnosis_principal AS diagnosis_principal
CROSS 
JOIN ods_win60.diagnosis_encounter AS diagnosis_encounter
WHERE
diagnosis_principal.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND diagnosis_principal.hospital_soid = diagnosis_encounter.hospital_soid
AND diagnosis_principal.diagnosis_encounter_id = diagnosis_encounter.diagnosis_encounter_id
UNION
SELECT
clinical_order.hospital_soid,
clinical_order.encounter_id
FROM ods_win60.drug_order AS drug_order
CROSS 
JOIN ods_win60.clinical_order AS clinical_order
WHERE
drug_order.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND drug_order.hospital_soid = clinical_order.hospital_soid
AND drug_order.cli_order_id = clinical_order.cli_order_id
UNION
SELECT
emr_set.hospital_soid,
emr_set.encounter_id
FROM ods_win60.emr_record_content AS emr_record_content
CROSS 
JOIN ods_win60.emr_set AS emr_set
WHERE
emr_record_content.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND emr_record_content.hospital_soid = emr_set.hospital_soid
AND emr_record_content.emr_id = emr_set.emr_id
UNION
SELECT
emr_set.hospital_soid,
emr_set.encounter_id
FROM ods_win60.emr_set AS emr_set
WHERE
emr_set.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
clinical_order.hospital_soid,
clinical_order.encounter_id
FROM ods_win60.med_insur_basic_data AS med_insur_basic_data
CROSS 
JOIN ods_win60.clinical_order_item AS clinical_order_item
CROSS 
JOIN ods_win60.clinical_order AS clinical_order
CROSS 
JOIN ods_win60.basic_data_mapping AS basic_data_mapping
WHERE
med_insur_basic_data.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND clinical_order_item.hospital_soid = clinical_order.hospital_soid
AND clinical_order_item.cli_order_id = clinical_order.cli_order_id
AND basic_data_mapping.hospital_soid = clinical_order_item.hospital_soid
AND basic_data_mapping.his_basic_data_id = clinical_order_item.cs_id
AND med_insur_basic_data.hospital_soid = basic_data_mapping.hospital_soid
AND med_insur_basic_data.med_insur_basic_data_id = basic_data_mapping.med_insur_basic_data_id
UNION
SELECT
clinical_order.hospital_soid,
clinical_order.encounter_id
FROM ods_win60.med_insur_medicine AS med_insur_medicine
CROSS 
JOIN ods_win60.clinical_order_item AS clinical_order_item
CROSS 
JOIN ods_win60.clinical_order AS clinical_order
CROSS 
JOIN ods_win60.basic_data_mapping AS basic_data_mapping
WHERE
med_insur_medicine.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND clinical_order_item.hospital_soid = clinical_order.hospital_soid
AND clinical_order_item.cli_order_id = clinical_order.cli_order_id
AND basic_data_mapping.hospital_soid = clinical_order_item.hospital_soid
AND basic_data_mapping.his_basic_data_id = clinical_order_item.cs_id
AND med_insur_medicine.hospital_soid = basic_data_mapping.hospital_soid
AND med_insur_medicine.med_insur_basic_data_id = basic_data_mapping.med_insur_basic_data_id
UNION
SELECT
clinical_order.hospital_soid,
clinical_order.encounter_id
FROM ods_win60.medicine AS medicine
CROSS 
JOIN ods_win60.clinical_order_item AS clinical_order_item
CROSS 
JOIN ods_win60.clinical_order AS clinical_order
WHERE
medicine.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND clinical_order_item.hospital_soid = clinical_order.hospital_soid
AND clinical_order_item.cli_order_id = clinical_order.cli_order_id
AND medicine.hospital_soid = clinical_order_item.hospital_soid
AND medicine.cs_id = clinical_order_item.cs_id
UNION
SELECT
clinical_order.hospital_soid,
clinical_order.encounter_id
FROM ods_win60.medicine_detail AS medicine_detail
CROSS 
JOIN ods_win60.clinical_order_item AS clinical_order_item
CROSS 
JOIN ods_win60.clinical_order AS clinical_order
CROSS 
JOIN ods_win60.medicine AS medicine
WHERE
medicine_detail.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND clinical_order_item.hospital_soid = clinical_order.hospital_soid
AND clinical_order_item.cli_order_id = clinical_order.cli_order_id
AND medicine_detail.hospital_soid = medicine.hospital_soid
AND medicine_detail.medicine_id = medicine.medicine_id
AND medicine.hospital_soid = clinical_order_item.hospital_soid
AND medicine.cs_id = clinical_order_item.cs_id
UNION
SELECT
emr_set.hospital_soid,
emr_set.encounter_id
FROM ods_win60.outp_emr_section AS outp_emr_section
CROSS 
JOIN ods_win60.emr_set AS emr_set
WHERE
outp_emr_section.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND outp_emr_section.hospital_soid = emr_set.hospital_soid
AND outp_emr_section.emr_id = emr_set.emr_id
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_00_changed_encounters;
-- 00.01b 检验变更关联键
-- LIS 收集医院内就诊号和患者号，微生物只收集医院内就诊号；各路去重。
-- 临时表：tmp_infect_qctag_outp_enc_00_changed_lab_keys
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_00_changed_lab_keys;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_00_changed_lab_keys
(
HOSPITAL_SOID numeric(19,
    0),
KEY_KIND text,
BUSINESS_KEY numeric(19,
    0)
)
DISTRIBUTED BY (hospital_soid,
    business_key);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_00_changed_lab_keys
(
HOSPITAL_SOID,
KEY_KIND,
BUSINESS_KEY
)
SELECT
CASE 
WHEN lis_list.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(lis_list.hospitalcode AS numeric(19,
    0)) 
END,
key_type.kind,
CASE 
WHEN (
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST((
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) AS numeric(19,
    0)) 
END
FROM ods_wn_lis.lis_item AS lis_item
CROSS 
JOIN ods_wn_lis.lis_list AS lis_list
INNER JOIN ods_wn_lis.lis_result AS lis_result
ON lis_result.hospitalcode = lis_list.hospitalcode
AND lis_result.applyno = lis_list.applyno
AND lis_result.itemcode = lis_item.itemcode
CROSS 
JOIN UNNEST(ARRAY['E',
     'P']) AS key_type(kind)
WHERE
lis_item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND lis_item.hospitalcode = lis_list.hospitalcode
AND lis_list.hospitalcode IS NOT NULL
AND 
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END IS NOT NULL
UNION
SELECT
CASE 
WHEN lis_list.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(lis_list.hospitalcode AS numeric(19,
    0)) 
END,
key_type.kind,
CASE 
WHEN (
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST((
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) AS numeric(19,
    0)) 
END
FROM ods_wn_lis.lis_list AS lis_list
CROSS 
JOIN UNNEST(ARRAY['E',
     'P']) AS key_type(kind)
WHERE
lis_list.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND lis_list.hospitalcode IS NOT NULL
AND 
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END IS NOT NULL
UNION
SELECT
CASE 
WHEN lis_list.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(lis_list.hospitalcode AS numeric(19,
    0)) 
END,
key_type.kind,
CASE 
WHEN (
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST((
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END) AS numeric(19,
    0)) 
END
FROM ods_wn_lis.lis_result AS lis_result
CROSS 
JOIN ods_wn_lis.lis_list AS lis_list
CROSS 
JOIN UNNEST(ARRAY['E',
     'P']) AS key_type(kind)
WHERE
lis_result.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND lis_result.hospitalcode = lis_list.hospitalcode
AND lis_result.applyno = lis_list.applyno
AND lis_list.hospitalcode IS NOT NULL
AND 
CASE key_type.kind 
WHEN 'E' 
THEN lis_list.cureno 
ELSE lis_list.patientid 
END IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_appraisalorganism AS mis_appraisalorganism
CROSS 
JOIN ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_appraisalorganism.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND CAST(mis_appraisalorganism.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_culture AS mis_culture
CROSS 
JOIN ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_culture.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND CAST(mis_culture.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_cultureresult AS mis_cultureresult
CROSS 
JOIN ods_wn_lis.mis_culture AS mis_culture
CROSS 
JOIN ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_cultureresult.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND CAST(mis_cultureresult.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_cultureresult.cultureid = mis_culture.cultureid
AND CAST(mis_culture.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_report AS mis_report
CROSS 
JOIN ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_report.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND CAST(mis_report.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_sample.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
UNION
SELECT
CASE 
WHEN mis_sample.hospitalcode ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.hospitalcode AS numeric(19,
    0)) 
END,
'E',
CASE 
WHEN mis_sample.cureno ~ '^(0|-?[1-9][0-9]{0,
    18})$' 
THEN CAST(mis_sample.cureno AS numeric(19,
    0)) 
END
FROM ods_wn_lis.mis_tentative AS mis_tentative
CROSS 
JOIN ods_wn_lis.mis_sample AS mis_sample
WHERE
mis_tentative.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND CAST(mis_tentative.applyno AS VARCHAR) = CAST(mis_sample.applyno AS VARCHAR)
AND mis_sample.hospitalcode IS NOT NULL
AND mis_sample.cureno IS NOT NULL
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_00_changed_lab_keys;
-- 00.01 增量范围
-- 取数与判定：按源医院和就诊号或患者号匹配本批变更，保留实际就诊键及原机构映射。
-- 输出与用途：为后续重算与旧结果清退提供范围。
-- 临时表：tmp_infect_qctag_outp_enc_main
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_main;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_main
(
RAW_HOSPITAL_SOID numeric(19,
    0),
HOSPITAL_SOID_TEXT varchar(64),
RAW_PERSON_ID numeric(19,
    0),
RAW_ENCOUNTER_ID numeric(19,
    0),
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_AREA_TEXT varchar(64),
HOSP_SCOPE_SOID varchar,
PERSON_ID_TEXT varchar(64)
)
DISTRIBUTED BY (raw_hospital_soid,
    raw_encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_main
(
RAW_HOSPITAL_SOID,
HOSPITAL_SOID_TEXT,
RAW_PERSON_ID,
RAW_ENCOUNTER_ID,
ENCOUNTER_ID_TEXT,
HOSPITAL_AREA_TEXT,
HOSP_SCOPE_SOID,
PERSON_ID_TEXT
)
SELECT DISTINCT
outpatient_encounter.hospital_soid AS raw_hospital_soid,
CAST(outpatient_encounter.hospital_soid AS VARCHAR) AS hospital_soid_text,
outpatient_encounter.person_id AS raw_person_id,
outpatient_encounter.encounter_id AS raw_encounter_id,
CAST(outpatient_encounter.encounter_id AS VARCHAR) AS encounter_id_text,
CAST(outpatient_encounter.hospital_area_id AS VARCHAR) AS hospital_area_text,
CAST(COALESCE(
(
SELECT
org.id
FROM public.basedata_organization AS org
WHERE
org.code = CAST(outpatient_encounter.hospital_soid AS VARCHAR)
AND org.is_del = '0'
),
'1'
) AS VARCHAR) AS hosp_scope_soid,
CAST(outpatient_encounter.person_id AS VARCHAR) AS person_id_text
FROM
ods_win60.outpatient_encounter AS outpatient_encounter
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_00_changed_encounters AS changed
ON changed.hospital_soid = outpatient_encounter.hospital_soid
AND changed.encounter_id = outpatient_encounter.encounter_id
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_00_changed_lab_keys AS lab_visit
ON lab_visit.hospital_soid = outpatient_encounter.hospital_soid
AND lab_visit.key_kind = 'E'
AND lab_visit.business_key = outpatient_encounter.encounter_id
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_00_changed_lab_keys AS lab_person
ON lab_person.hospital_soid = outpatient_encounter.hospital_soid
AND lab_person.key_kind = 'P'
AND lab_person.business_key = outpatient_encounter.person_id
WHERE
outpatient_encounter.hospital_soid IS NOT NULL
AND outpatient_encounter.encounter_id IS NOT NULL
AND (
outpatient_encounter.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR changed.hospital_soid IS NOT NULL
OR lab_visit.hospital_soid IS NOT NULL
OR lab_person.hospital_soid IS NOT NULL
)
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_main;
-- 00.02 正式键归属核验
-- 取数与判定：核同号就诊或患者在不同源医院映射到机构键后的归属。
-- 输出与用途：同一正式键出现多源归属时由唯一索引拒绝并回滚。
-- 临时表：tmp_infect_qctag_outp_enc_00_key_ownership
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_00_key_ownership;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_00_key_ownership
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID_TEXT varchar(64),
HOSP_SCOPE_SOID varchar(255)
)
DISTRIBUTED BY (encounter_id_text,
    hosp_scope_soid);
-- 分布键说明：Greenplum唯一索引必须包含全部分布键；本表按唯一索引的业务键及机构键分布，保留跨源正式键冲突校验。
INSERT INTO tmp.tmp_infect_qctag_outp_enc_00_key_ownership
(
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID
)
SELECT DISTINCT
other.hospital_soid,
CAST(other.encounter_id AS VARCHAR) AS encounter_id_text,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS hosp_scope_soid
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN ods_win60.outpatient_encounter AS other
ON other.encounter_id = main.raw_encounter_id
LEFT JOIN public.basedata_organization AS org
ON CAST(other.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
;
-- ============================================================
-- 01 基础资料
-- ============================================================
-- 01.01 基础就诊
-- 取数与判定：只读取本脚本对应的住院或门诊主表；映射有效机构、院区和字典。
-- 输出与用途：保留原就诊粒度、原字段取值及供判定使用的原始键和时间。
-- 临时表：tmp_infect_qctag_outp_enc_01_base
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_01_base;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_01_base
(
BIRTH_DATE date,
CREATED_AT timestamp,
CURRENT_STATUS varchar(64),
DEPT_ID varchar(64),
DEPT_NAME varchar(256),
DEPT_NO varchar(64),
ENCOUNTER_END_AT timestamp,
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NAME varchar(512),
ENCOUNTER_TYPE_NO varchar(256),
FULL_NAME varchar(128),
HOSP_SCOPE_SOID varchar(255),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSPITAL_SOID varchar(255),
IS_DEL smallint,
IS_SYNC varchar(1),
LOCAL_CREATED_AT timestamp with time zone,
LOCAL_MODIFIED_AT timestamp with time zone,
LOCAL_TABLE_CREATED_AT varchar,
MODIFIED_AT timestamp,
PERSON_ID varchar(64),
RAW_ENCOUNTER_ID numeric(19,
    0),
RAW_HOSPITAL_SOID numeric(19,
    0),
RAW_PERSON_ID numeric(19,
    0),
SOURCE_TABLE_CREATED_AT varchar,
STAT_DATE date,
SYS_DATA_SOURCE varchar(3),
SYS_SOID varchar(5),
VISIT_TIME timestamp,
SOURCE_HOSPITAL_TEXT varchar(64),
SCOPE_ENCOUNTER_TYPE varchar(8)
)
DISTRIBUTED BY (raw_hospital_soid,
    raw_encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_01_base
(
BIRTH_DATE,
CREATED_AT,
CURRENT_STATUS,
DEPT_ID,
DEPT_NAME,
DEPT_NO,
ENCOUNTER_END_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NAME,
ENCOUNTER_TYPE_NO,
FULL_NAME,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSPITAL_SOID,
IS_DEL,
IS_SYNC,
LOCAL_CREATED_AT,
LOCAL_MODIFIED_AT,
LOCAL_TABLE_CREATED_AT,
MODIFIED_AT,
PERSON_ID,
RAW_ENCOUNTER_ID,
RAW_HOSPITAL_SOID,
RAW_PERSON_ID,
SOURCE_TABLE_CREATED_AT,
STAT_DATE,
SYS_DATA_SOURCE,
SYS_SOID,
VISIT_TIME,
SOURCE_HOSPITAL_TEXT,
SCOPE_ENCOUNTER_TYPE
)
SELECT
CAST(NULL AS DATE) AS birth_date,
source.created_at AS created_at,
CAST(source.encounter_status AS VARCHAR) AS current_status,
CAST(COALESCE(source.first_visited_dept_id,
     source.visited_dept_id,
     source.enc_dept_id) AS VARCHAR) AS dept_id,
COALESCE(source.first_visited_dept_name,
     source.visited_dept_name,
     source.enc_dept_name) AS dept_name,
COALESCE(source.first_visited_dept_no,
     source.visited_dept_no,
     source.enc_dept_no) AS dept_no,
source.last_finish_at AS encounter_end_at,
main.encounter_id_text AS encounter_id,
CAST(source.encounter_type_code AS VARCHAR) AS encounter_type_code,
enc_vs.value_desc AS encounter_type_name,
enc_vs.value_no AS encounter_type_no,
source.patient_name AS full_name,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS hosp_scope_soid,
main.hospital_area_text AS hospital_area_id,
main.hospital_area_text AS hospital_area_no,
hos.id AS hospital_soid,
CAST(0 AS SMALLINT) AS is_del,
CAST('0' AS VARCHAR) AS is_sync,
CLOCK_TIMESTAMP() AS local_created_at,
CLOCK_TIMESTAMP() AS local_modified_at,
CAST(CLOCK_TIMESTAMP() AS VARCHAR) AS local_table_created_at,
source.modified_at AS modified_at,
CAST(source.person_id AS VARCHAR) AS person_id,
main.raw_encounter_id AS raw_encounter_id,
main.raw_hospital_soid AS raw_hospital_soid,
source.person_id AS raw_person_id,
CAST(source.lake_modified_at AS VARCHAR) AS source_table_created_at,
CAST(COALESCE(source.first_visited_at,
     source.visited_at) AS DATE) AS stat_date,
CAST('ODS' AS VARCHAR) AS sys_data_source,
CAST('WIN60' AS VARCHAR) AS sys_soid,
COALESCE(source.first_visited_at,
     source.visited_at) AS visit_time,
CAST(main.raw_hospital_soid AS VARCHAR) AS source_hospital_text,
CAST('OUTP' AS VARCHAR) AS scope_encounter_type
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN ods_win60.outpatient_encounter AS source
ON source.hospital_soid = main.raw_hospital_soid
AND source.encounter_id = main.raw_encounter_id
LEFT JOIN public.basedata_organization AS org
ON main.hospital_soid_text = org.code 
AND org.is_del = '0'
LEFT JOIN public.basedata_organization AS hos
ON main.hospital_area_text = hos.code 
AND hos.is_del = '0'
LEFT JOIN public.value_set AS enc_vs
ON CAST(source.encounter_type_code AS VARCHAR) = enc_vs.value_id
WHERE
source.is_del = 0
AND COALESCE(source.lake_del_flag,
     0) = 0
AND source.cancelled_at IS NULL
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_01_base;
-- ============================================================
-- 02 诊断与适用范围
-- ============================================================
-- 02.01 诊断记录
-- 取数与判定：读取有效诊断并归一编码；同时保留主诊断优先级、日期与腹泻排除条件。
-- 输出与用途：为疾病FLAG和主诊断字段共用同一批诊断事实。
-- 临时表：tmp_infect_qctag_outp_enc_02_diagnosis_records
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_02_diagnosis_records;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_02_diagnosis_records
(
DIAGNOSIS_CODE numeric(19,
    0),
DIAGNOSIS_DATE timestamp,
DIAGNOSIS_DESC varchar(2048),
DIAGNOSIS_NO text,
DIARRHEA_EXCLUSION_OK boolean,
ENCOUNTER_ID numeric(19,
    0),
HOSPITAL_SOID numeric(19,
    0),
PRIMARY_DIAGNOSIS boolean,
RN bigint
);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_02_diagnosis_records
(
DIAGNOSIS_CODE,
DIAGNOSIS_DATE,
DIAGNOSIS_DESC,
DIAGNOSIS_NO,
DIARRHEA_EXCLUSION_OK,
ENCOUNTER_ID,
HOSPITAL_SOID,
PRIMARY_DIAGNOSIS,
RN
)
SELECT
dx.diagnosis_code,
dx.diagnosis_date,
dx.diagnosis_desc,
UPPER(TRIM(dx.diagnosis_no)) AS diagnosis_no,
(
NOT COALESCE(dx.diagnosis_prefix_name,
     '') ~ '(疑似|待排|排除|考虑)'
AND NOT COALESCE(dx.diagnosis_suffix_name,
     '') ~ '(疑似|待排|排除|考虑)'
AND NOT COALESCE(dx.diagnosis_desc,
     '') ~ '(疑似|待排|已排除|非感染性)(为|诊断|的|感染性|急性|细菌性|病毒性|[:：[:space:]]){0,
    3}(腹泻|霍乱|伤寒|痢疾|胃肠炎|小肠炎|结肠炎|肠炎)|(腹泻|霍乱|伤寒|痢疾|胃肠炎|小肠炎|结肠炎|肠炎)[?？]'
AND NOT COALESCE(dx.diagnosis_desc,
     '') ~ '(未见|否认|没有|不伴|无)(明显|相关|感染性|急性|持续性|水样|血性|黏液性){0,
    3}(腹泻|霍乱|伤寒|痢疾|胃肠炎|小肠炎|结肠炎|肠炎)'
) AS diarrhea_exclusion_ok,
de.encounter_id AS encounter_id,
dx.hospital_soid,
(
dx.diagnosis_pri_sec_code = 432176
) AS primary_diagnosis,
ROW_NUMBER() OVER (
PARTITION BY dx.hospital_soid,
     de.encounter_id
ORDER BY 
CASE 
WHEN dx.diagnosis_pri_sec_code = 432176 
THEN 0 
ELSE 1 
END,
     COALESCE(dx.seq_no,
     999999),
     dx.diagnosis_no
) AS rn
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN ods_win60.diagnosis_encounter AS de
ON main.raw_hospital_soid = de.hospital_soid
AND main.raw_encounter_id = de.encounter_id
INNER JOIN ods_win60.diagnosis_principal AS dx
ON de.hospital_soid = dx.hospital_soid
AND de.diagnosis_encounter_id = dx.diagnosis_encounter_id
WHERE
dx.is_del = 0
AND COALESCE(dx.lake_del_flag,
     0) = 0
AND de.is_del = 0
AND COALESCE(de.lake_del_flag,
     0) = 0
;
-- 02.02 诊断标签
-- 取数与判定：按就诊汇总流感、感染性腹泻与HCV诊断；主诊断另按已确认代码优先选取。
-- 输出与用途：输出本就诊诊断FLAG及主诊断代码、编码和名称。
-- 临时表：tmp_infect_qctag_outp_enc_02_diagnosis
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_02_diagnosis;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_02_diagnosis
(
DIARR_DIAG_FLAG varchar(8),
ENCOUNTER_ID numeric(19,
    0),
FLU_DIAG_FLAG varchar(8),
HCV_DIAG_FLAG varchar(8),
HOSPITAL_SOID numeric(19,
    0),
MAIN_DX_CODE numeric(19,
    0),
MAIN_DX_NAME varchar(2048),
MAIN_DX_NO text
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_02_diagnosis
(
DIARR_DIAG_FLAG,
ENCOUNTER_ID,
FLU_DIAG_FLAG,
HCV_DIAG_FLAG,
HOSPITAL_SOID,
MAIN_DX_CODE,
MAIN_DX_NAME,
MAIN_DX_NO
)
SELECT
CASE
WHEN BOOL_OR(
(
SUBSTRING(diagnosis_no 
FROM 1 FOR 3) BETWEEN 'A00' 
AND 'A09'
AND diagnosis_no NOT LIKE 'A02.1%'
AND diagnosis_no NOT LIKE 'A02.2%'
AND NOT diagnosis_no ~ '^A06[.][4-8]'
)
AND diarrhea_exclusion_ok
)
THEN '98175'
ELSE '98176'
END AS diarr_diag_flag,
encounter_id,
CASE
WHEN BOOL_OR(SUBSTRING(diagnosis_no 
FROM 1 FOR 3) IN ('J09',
     'J10',
     'J11'))
THEN '98175'
ELSE '98176'
END AS flu_diag_flag,
CASE
WHEN BOOL_OR(diagnosis_no LIKE 'B17.1%' 
OR diagnosis_no LIKE 'B18.2%')
THEN '98175'
ELSE '98176'
END AS hcv_diag_flag,
hospital_soid,
MAX(
CASE 
WHEN rn = 1 
AND primary_diagnosis 
THEN diagnosis_code 
END) AS main_dx_code,
MAX(
CASE 
WHEN rn = 1 
AND primary_diagnosis 
THEN diagnosis_desc 
END) AS main_dx_name,
MAX(
CASE 
WHEN rn = 1 
AND primary_diagnosis 
THEN diagnosis_no 
END) AS main_dx_no
FROM
tmp.tmp_infect_qctag_outp_enc_02_diagnosis_records
GROUP BY
hospital_soid,
encounter_id
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_02_diagnosis;
-- ============================================================
-- 03 医嘱与治疗事实
-- ============================================================
-- 03.01 公共给药途径
-- 取数与判定：经本批门诊医嘱主键读取药嘱途径，提前归一可空湖删除标志。
-- 输出与用途：供补液及ORS两处关联共用，未将ORS途径限制施加给补液分母。
-- 临时表：tmp_infect_qctag_outp_enc_03_drug_route
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_03_drug_route;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_03_drug_route
(
CLI_ORDER_ID numeric(19,
    0),
DOSAGE_ROUTE_CODE numeric(19,
    0),
HOSPITAL_SOID numeric(19,
    0),
IS_DEL numeric(6,
    0),
LAKE_DEL_FLAG_NORMALIZED integer,
LAKE_DEL_FLAG integer
);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_03_drug_route
(
CLI_ORDER_ID,
DOSAGE_ROUTE_CODE,
HOSPITAL_SOID,
IS_DEL,
LAKE_DEL_FLAG_NORMALIZED,
LAKE_DEL_FLAG
)
SELECT DISTINCT
drug_order.cli_order_id,
drug_order.dosage_route_code,
drug_order.hospital_soid,
drug_order.is_del,
COALESCE(drug_order.lake_del_flag,
     0) AS lake_del_flag_normalized,
drug_order.lake_del_flag
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN ods_win60.clinical_order AS driver_parent
ON main.raw_hospital_soid = driver_parent.hospital_soid
AND main.raw_encounter_id = driver_parent.encounter_id
INNER JOIN ods_win60.drug_order AS drug_order
ON drug_order.hospital_soid = driver_parent.hospital_soid
AND drug_order.cli_order_id = driver_parent.cli_order_id
;
-- 03.02 公共医嘱明细
-- 取数与判定：医嘱主表与项目按医院及医嘱键关联，只准备一次本批明细。
-- 输出与用途：各指标继续分别检查有效状态、删除、用途、途径和时间条件。
-- 临时表：tmp_infect_qctag_outp_enc_03_order_source
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_03_order_source;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_03_order_source
(
P_CANCELLED_AT timestamp,
P_CLI_ORDER_ID numeric(19,
    0),
P_CLI_ORDER_STATUS numeric(19,
    0),
P_DAYS_OF_USE numeric(38,
    0),
P_DOSAGE_ROUTE_CODE numeric(19,
    0),
P_ENCOUNTER_ID numeric(19,
    0),
P_HOSPITAL_SOID numeric(19,
    0),
P_IS_DEL numeric(6,
    0),
P_LAKE_DEL_FLAG integer,
P_PRESCRIBED_AT timestamp,
P_START_AT timestamp,
P_TERMINATED_AT timestamp,
D_ADVICE varchar(512),
D_CLI_ORDER_ID numeric(19,
    0),
D_CLI_ORDER_ITEM_CONTENT varchar(512),
D_CLI_ORDER_ITEM_ID numeric(19,
    0),
D_CS_ID numeric(19,
    0),
D_CS_NAME varchar(512),
D_ENCOUNTER_ID numeric(19,
    0),
D_HOSPITAL_SOID numeric(19,
    0),
D_IS_DEL numeric(6,
    0),
D_LAKE_DEL_FLAG integer
)
DISTRIBUTED BY (p_hospital_soid,
    p_encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_03_order_source
(
P_CANCELLED_AT,
P_CLI_ORDER_ID,
P_CLI_ORDER_STATUS,
P_DAYS_OF_USE,
P_DOSAGE_ROUTE_CODE,
P_ENCOUNTER_ID,
P_HOSPITAL_SOID,
P_IS_DEL,
P_LAKE_DEL_FLAG,
P_PRESCRIBED_AT,
P_START_AT,
P_TERMINATED_AT,
D_ADVICE,
D_CLI_ORDER_ID,
D_CLI_ORDER_ITEM_CONTENT,
D_CLI_ORDER_ITEM_ID,
D_CS_ID,
D_CS_NAME,
D_ENCOUNTER_ID,
D_HOSPITAL_SOID,
D_IS_DEL,
D_LAKE_DEL_FLAG
)
SELECT
p.cancelled_at AS p_cancelled_at,
p.cli_order_id AS p_cli_order_id,
p.cli_order_status AS p_cli_order_status,
p.days_of_use AS p_days_of_use,
p.dosage_route_code AS p_dosage_route_code,
p.encounter_id AS p_encounter_id,
p.hospital_soid AS p_hospital_soid,
p.is_del AS p_is_del,
p.lake_del_flag AS p_lake_del_flag,
p.prescribed_at AS p_prescribed_at,
p.start_at AS p_start_at,
p.terminated_at AS p_terminated_at,
d.advice AS d_advice,
d.cli_order_id AS d_cli_order_id,
d.cli_order_item_content AS d_cli_order_item_content,
d.cli_order_item_id AS d_cli_order_item_id,
d.cs_id AS d_cs_id,
d.cs_name AS d_cs_name,
d.encounter_id AS d_encounter_id,
d.hospital_soid AS d_hospital_soid,
d.is_del AS d_is_del,
d.lake_del_flag AS d_lake_del_flag
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN ods_win60.clinical_order AS p
ON main.raw_hospital_soid = p.hospital_soid
AND main.raw_encounter_id = p.encounter_id
INNER JOIN ods_win60.clinical_order_item AS d
ON p.hospital_soid = d.hospital_soid 
AND p.cli_order_id = d.cli_order_id
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_03_order_source;
-- 03.03a HCV药名规范化
-- 按原有效医嘱条件取可能命名的药项，组分及完整复方共用同一规范化名称。
-- 临时表：tmp_infect_qctag_outp_enc_08_hcv_drug_name
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_name;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_name
(
ENCOUNTER_ID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8),
HOSPITAL_SOID numeric(19,
    0),
ORDER_ITEM_ID varchar(64),
PERSON_ID numeric(19,
    0),
PRESCRIBED_AT timestamp,
SCHEME_GROUP varchar,
TREATMENT_END timestamp,
TREATMENT_START timestamp,
DRUG_NAME text
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_name
(
ENCOUNTER_ID,
ENCOUNTER_TYPE,
HOSPITAL_SOID,
ORDER_ITEM_ID,
PERSON_ID,
PRESCRIBED_AT,
SCHEME_GROUP,
TREATMENT_END,
TREATMENT_START,
DRUG_NAME
)
SELECT
base.raw_encounter_id AS encounter_id,
CAST('OUTP' AS VARCHAR) AS encounter_type,
base.raw_hospital_soid AS hospital_soid,
CAST(order_detail.d_cli_order_item_id AS VARCHAR) AS order_item_id,
base.raw_person_id AS person_id,
order_detail.p_prescribed_at AS prescribed_at,
CAST(NULL AS VARCHAR) AS scheme_group,
CASE
WHEN order_detail.p_terminated_at IS NOT NULL 
AND order_detail.p_days_of_use > 0
THEN LEAST(
order_detail.p_terminated_at,
COALESCE(order_detail.p_start_at,
     order_detail.p_prescribed_at) + order_detail.p_days_of_use * INTERVAL '1 DAY'
)
WHEN order_detail.p_terminated_at IS NOT NULL
THEN order_detail.p_terminated_at
WHEN order_detail.p_days_of_use > 0
THEN COALESCE(order_detail.p_start_at,
     order_detail.p_prescribed_at) + order_detail.p_days_of_use * INTERVAL '1 DAY'
END AS treatment_end,
COALESCE(order_detail.p_start_at,
     order_detail.p_prescribed_at) AS treatment_start,
REGEXP_REPLACE(
CONCAT_WS(' ',
     medicine.commodity_name_chinese,
     order_detail.d_cs_name),
'[[:space:]（）()＋+/_－—-]',
'',
'g'
) AS drug_name
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_outp_enc_01_base AS base
ON main.raw_hospital_soid = base.raw_hospital_soid
AND main.raw_encounter_id = base.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_outp_enc_03_order_source AS order_detail
ON order_detail.p_hospital_soid = base.raw_hospital_soid
AND order_detail.p_encounter_id = base.raw_encounter_id
INNER JOIN ods_win60.medicine AS medicine
ON medicine.hospital_soid = order_detail.d_hospital_soid
AND medicine.cs_id = order_detail.d_cs_id
WHERE
(
(
(
(
(
order_detail.p_cli_order_status IN (98438,
     98435,
     399303726,
     959856,
     399014726,
     98442)
AND order_detail.p_cancelled_at IS NULL
AND order_detail.p_prescribed_at IS NOT NULL
)
AND order_detail.p_is_del = 0
)
AND order_detail.d_is_del = 0
)
AND medicine.is_del = 0
)
AND base.raw_person_id IS NOT NULL
)
AND (
order_detail.d_hospital_soid = order_detail.p_hospital_soid
AND order_detail.d_cli_order_id = order_detail.p_cli_order_id
)
AND CONCAT_WS(' ',
     medicine.commodity_name_chinese,
     order_detail.d_cs_name) ~ '[韦索]'
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_name;
-- 03.03 HCV治疗药项
-- 取数与判定：保留有效医嘱及治疗时间，区分完整复方与各独立方案组分。
-- 输出与用途：为完整治疗方案匹配提供药项事实，单组分不直接作为完整治疗。
-- 临时表：tmp_infect_qctag_outp_enc_08_hcv_drug_antiviral_orders
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_antiviral_orders;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_antiviral_orders
(
COMPONENT varchar(3),
COMPOUND_SCHEME varchar(11),
ENCOUNTER_ID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8),
HOSPITAL_SOID numeric(19,
    0),
ORDER_ITEM_ID varchar(64),
PERSON_ID numeric(19,
    0),
PRESCRIBED_AT timestamp,
SCHEME_GROUP varchar,
TREATMENT_END timestamp,
TREATMENT_START timestamp
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_antiviral_orders
(
COMPONENT,
COMPOUND_SCHEME,
ENCOUNTER_ID,
ENCOUNTER_TYPE,
HOSPITAL_SOID,
ORDER_ITEM_ID,
PERSON_ID,
PRESCRIBED_AT,
SCHEME_GROUP,
TREATMENT_END,
TREATMENT_START
)
SELECT    
CASE
WHEN named.drug_name ~ '索磷布韦'
AND NOT named.drug_name ~ '(维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|拉维达韦|可洛派韦)'
THEN CAST('SOF' AS VARCHAR)
WHEN named.drug_name ~ '依米他韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|达诺瑞韦|拉维达韦|可洛派韦)'
THEN CAST('IMI' AS VARCHAR)
WHEN named.drug_name ~ '达诺瑞韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|拉维达韦|可洛派韦)'
THEN CAST('DAN' AS VARCHAR)
WHEN named.drug_name ~ '拉维达韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|可洛派韦)'
THEN CAST('RAV' AS VARCHAR)
WHEN named.drug_name ~ '可洛派韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|拉维达韦)'
THEN CAST('COB' AS VARCHAR)
END AS component,
CASE
WHEN (
named.drug_name ~ '索磷布韦'
AND named.drug_name ~ '维帕他韦'
AND named.drug_name ~ '伏西瑞韦'
)
OR named.drug_name ~ '索磷维伏'
THEN CAST('SOF_VEL_VOX' AS VARCHAR)
WHEN named.drug_name ~ '索磷布韦'
AND named.drug_name ~ '维帕他韦'
AND NOT named.drug_name ~ '伏西瑞韦'
THEN CAST('SOF_VEL' AS VARCHAR)
WHEN named.drug_name ~ '来迪派韦'
AND named.drug_name ~ '索磷布韦'
THEN CAST('LED_SOF' AS VARCHAR)
WHEN named.drug_name ~ '艾尔巴韦'
AND named.drug_name ~ '格拉瑞韦'
THEN CAST('EBR_GZR' AS VARCHAR)
END AS compound_scheme,
named.encounter_id,
named.encounter_type,
named.hospital_soid,
named.order_item_id,
named.person_id,
named.prescribed_at,
named.scheme_group,
named.treatment_end,
named.treatment_start
FROM
tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_name AS named
WHERE
(
named.drug_name ~ '索磷布韦'
AND NOT named.drug_name ~ '(维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|拉维达韦|可洛派韦)'
)
OR (
named.drug_name ~ '依米他韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|达诺瑞韦|拉维达韦|可洛派韦)'
)
OR (
named.drug_name ~ '达诺瑞韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|拉维达韦|可洛派韦)'
)
OR (
named.drug_name ~ '拉维达韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|可洛派韦)'
)
OR (
named.drug_name ~ '可洛派韦'
AND NOT named.drug_name ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|拉维达韦)'
)
OR (
(
named.drug_name ~ '索磷布韦'
AND named.drug_name ~ '维帕他韦'
AND named.drug_name ~ '伏西瑞韦'
)
OR named.drug_name ~ '索磷维伏'
)
OR (
named.drug_name ~ '索磷布韦'
AND named.drug_name ~ '维帕他韦'
AND NOT named.drug_name ~ '伏西瑞韦'
)
OR (
named.drug_name ~ '来迪派韦'
AND named.drug_name ~ '索磷布韦'
)
OR (
named.drug_name ~ '艾尔巴韦'
AND named.drug_name ~ '格拉瑞韦'
)
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_antiviral_orders;
-- 03.04 HCV完整治疗方案
-- 取数与判定：按同医院同患者匹配完整复方或时间重叠的联合组分。
-- 输出与用途：输出符合SQL1的方案记录；下游报告归期与治疗关系仍按原边界验收。
-- 临时表：tmp_infect_qctag_outp_enc_08_hcv_drug_qualifying_therapy
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_qualifying_therapy;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_qualifying_therapy
(
HOSPITAL_SOID numeric(19,
    0),
PERSON_ID numeric(19,
    0),
PRESCRIBED_AT timestamp,
TREATMENT_START timestamp,
TREATMENT_END timestamp,
ENCOUNTER_ID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8)
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_qualifying_therapy
(
HOSPITAL_SOID,
PERSON_ID,
PRESCRIBED_AT,
TREATMENT_START,
TREATMENT_END,
ENCOUNTER_ID,
ENCOUNTER_TYPE
)
SELECT
medication.hospital_soid,
medication.person_id,
medication.prescribed_at,
medication.treatment_start,
medication.treatment_end,
medication.encounter_id,
medication.encounter_type
FROM
tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_antiviral_orders AS medication
WHERE
medication.compound_scheme IS NOT NULL
UNION ALL
SELECT
first_drug.hospital_soid,
first_drug.person_id,
GREATEST(first_drug.prescribed_at,
     second_drug.prescribed_at),
GREATEST(first_drug.treatment_start,
     second_drug.treatment_start),
LEAST(first_drug.treatment_end,
     second_drug.treatment_end),
first_drug.encounter_id,
first_drug.encounter_type
FROM
tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_antiviral_orders AS first_drug
INNER JOIN tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_antiviral_orders AS second_drug
ON second_drug.hospital_soid = first_drug.hospital_soid
AND second_drug.person_id = first_drug.person_id
AND second_drug.encounter_type = first_drug.encounter_type
AND second_drug.encounter_id = first_drug.encounter_id
AND second_drug.order_item_id <> first_drug.order_item_id
AND second_drug.component = 
CASE first_drug.component
WHEN 'IMI' 
THEN 'SOF'
WHEN 'DAN' 
THEN 'RAV'
WHEN 'COB' 
THEN 'SOF'
END
WHERE
(
first_drug.treatment_start < first_drug.treatment_end
AND second_drug.treatment_start < second_drug.treatment_end
AND GREATEST(first_drug.treatment_start,
     second_drug.treatment_start) < LEAST(first_drug.treatment_end,
     second_drug.treatment_end)
)
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_qualifying_therapy;
-- ============================================================
-- 04 检验与时间判定
-- ============================================================
-- 04.01前置 公共LIS关联范围
-- 按同医院分别整理就诊键和患者键；同份报告两路同时命中时只保留原报告明细一次。
-- 临时表：tmp_infect_qctag_outp_enc_04_lis_scope_keys
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_04_lis_scope_keys;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_04_lis_scope_keys
(
HOSPITALCODE varchar(64),
KEY_KIND text,
BUSINESS_KEY varchar(64)
)
DISTRIBUTED BY (hospitalcode,
    business_key);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_04_lis_scope_keys
(
HOSPITALCODE,
KEY_KIND,
BUSINESS_KEY
)
SELECT
main.hospital_soid_text,
'E',
main.encounter_id_text
FROM tmp.tmp_infect_qctag_outp_enc_main AS main
WHERE main.encounter_id_text IS NOT NULL
UNION
SELECT
main.hospital_soid_text,
'P',
main.person_id_text
FROM tmp.tmp_infect_qctag_outp_enc_main AS main
WHERE main.person_id_text IS NOT NULL
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_04_lis_scope_keys;
-- 04.01 公共LIS报告明细
-- 取数与判定：按医院及申请号关联报告与结果；范围含本次就诊及受影响患者必要历史，存在判断避免多次就诊重复展开报告。
-- 输出与用途：各分支再按本次就诊或患者历史取值，分别保留发布、项目、结果和时间条件。
-- 临时表：tmp_infect_qctag_outp_enc_04_lis_source
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_04_lis_source;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_04_lis_source
(
P_APPLYNO numeric(18,
    0),
P_CURENO varchar(64),
P_HOSPITALCODE varchar(50),
P_LAKE_DEL_FLAG integer,
P_PATIENTID varchar(64),
P_PUBDATETIME timestamp(6) without time zone,
P_SAMPLENAME varchar(64),
P_SAMPLETIME timestamp(6) without time zone,
P_STATUS integer,
D_APPLYNO numeric(18,
    0),
D_HOSPITALCODE varchar(50),
D_ITEMCODE varchar(20),
D_ITEMNAME varchar(64),
D_LAKE_DEL_FLAG integer,
D_RESULT varchar(4000),
D_RESULTCHAR varchar(4000),
D_RESULTVALUE numeric(20,
    4)
)
DISTRIBUTED BY (p_hospitalcode,
    p_applyno);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_04_lis_source
(
P_APPLYNO,
P_CURENO,
P_HOSPITALCODE,
P_LAKE_DEL_FLAG,
P_PATIENTID,
P_PUBDATETIME,
P_SAMPLENAME,
P_SAMPLETIME,
P_STATUS,
D_APPLYNO,
D_HOSPITALCODE,
D_ITEMCODE,
D_ITEMNAME,
D_LAKE_DEL_FLAG,
D_RESULT,
D_RESULTCHAR,
D_RESULTVALUE
)
SELECT
p.applyno AS p_applyno,
p.cureno AS p_cureno,
p.hospitalcode AS p_hospitalcode,
p.lake_del_flag AS p_lake_del_flag,
p.patientid AS p_patientid,
p.pubdatetime AS p_pubdatetime,
p.samplename AS p_samplename,
p.sampletime AS p_sampletime,
p.status AS p_status,
d.applyno AS d_applyno,
d.hospitalcode AS d_hospitalcode,
d.itemcode AS d_itemcode,
d.itemname AS d_itemname,
d.lake_del_flag AS d_lake_del_flag,
d.result AS d_result,
d.resultchar AS d_resultchar,
d.resultvalue AS d_resultvalue
FROM
ods_wn_lis.lis_list AS p
INNER JOIN ods_wn_lis.lis_result AS d
ON p.hospitalcode = d.hospitalcode 
AND p.applyno = d.applyno
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_04_lis_scope_keys AS visit_scope
ON visit_scope.hospitalcode = p.hospitalcode
AND visit_scope.key_kind = 'E'
AND visit_scope.business_key = p.cureno
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_04_lis_scope_keys AS patient_scope
ON patient_scope.hospitalcode = p.hospitalcode
AND patient_scope.key_kind = 'P'
AND patient_scope.business_key = p.patientid
WHERE
visit_scope.hospitalcode IS NOT NULL 
OR patient_scope.hospitalcode IS NOT NULL
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_04_lis_source;
-- 04.01a 微生物申请医院归属
-- 按本批就诊汇总每个申请号出现的源医院；同号多个医院仍按原条件排除。
-- 临时表：tmp_infect_qctag_outp_enc_04_path_micro_hospitals
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_04_path_micro_hospitals;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_04_path_micro_hospitals
(
APPLYNO numeric(18,
    0),
FIRST_HOSPITAL varchar(50),
LAST_HOSPITAL varchar(50)
)
DISTRIBUTED BY (applyno);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_04_path_micro_hospitals
(
APPLYNO,
FIRST_HOSPITAL,
LAST_HOSPITAL
)
SELECT
sample.applyno,
MIN(sample.hospitalcode),
MAX(sample.hospitalcode)
FROM tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN ods_wn_lis.mis_sample AS sample
ON sample.hospitalcode = main.hospital_soid_text
AND sample.cureno = main.encounter_id_text
WHERE sample.applyno IS NOT NULL
GROUP BY sample.applyno
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_04_path_micro_hospitals;
-- 04.02 微生物标本报告
-- 取数与判定：按本次就诊关联微生物标本，保留标本、申请号、报告时间和有效状态。
-- 输出与用途：供培养、鉴定及镜检三条结果路径共用。
-- 临时表：tmp_infect_qctag_outp_enc_04_path_micro_reports
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_04_path_micro_reports;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_04_path_micro_reports
(
APPLYNO numeric(18,
    0),
ENCOUNTER_ID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8),
HOSPITAL_SOID numeric(19,
    0),
PROJECT_NAME text,
REPORTID integer,
RPTTYPE integer,
SAMPLENAME varchar(64)
);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_04_path_micro_reports
(
APPLYNO,
ENCOUNTER_ID,
ENCOUNTER_TYPE,
HOSPITAL_SOID,
PROJECT_NAME,
REPORTID,
RPTTYPE,
SAMPLENAME
)
SELECT
mis_sample.applyno,
base.raw_encounter_id AS encounter_id,
base.scope_encounter_type AS encounter_type,
base.raw_hospital_soid AS hospital_soid,
CONCAT_WS(' ',
     mis_sample.examname,
     mis_sample.reporttitle) AS project_name,
mis_report.reportid,
mis_report.rpttype,
mis_sample.samplename
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_outp_enc_01_base AS base
ON TRUE
INNER JOIN tmp.tmp_infect_qctag_outp_enc_02_diagnosis AS diagnosis
ON diagnosis.hospital_soid = base.raw_hospital_soid
AND diagnosis.encounter_id = base.raw_encounter_id
INNER JOIN ods_wn_lis.mis_sample AS mis_sample
ON mis_sample.hospitalcode = base.source_hospital_text
AND mis_sample.cureno = base.encounter_id
INNER JOIN ods_wn_lis.mis_report AS mis_report
ON mis_report.applyno = mis_sample.applyno
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_04_path_micro_hospitals AS observed
ON observed.applyno = mis_sample.applyno
WHERE
(
(
mis_sample.status = 60
AND mis_report.rptstatus = 2
AND mis_report.rpttype IN (1,
     2,
     4)
AND COALESCE(mis_sample.lake_del_flag,
     0) = 0
AND COALESCE(mis_report.lake_del_flag,
     0) = 0
AND mis_report.updateflag = 0
AND mis_report.pubdatetime IS NOT NULL
AND (
base.scope_encounter_type = 'OUTP'
OR mis_sample.sampletime BETWEEN base.visit_time 
AND base.encounter_end_at
)
AND (
observed.applyno IS NULL
OR (observed.first_hospital = mis_sample.hospitalcode
AND observed.last_hospital = mis_sample.hospitalcode)
)
)
AND (
main.raw_hospital_soid = base.raw_hospital_soid
AND main.raw_encounter_id = base.raw_encounter_id
)
)
AND (
base.raw_person_id IS NOT NULL
AND base.visit_time IS NOT NULL
AND diagnosis.diarr_diag_flag = '98175'
)
;
-- 04.03 微生物结果明细
-- 取数与判定：分别连接培养、鉴定和镜检结果；保留项目、标本、病原体和结果文本。
-- 输出与用途：合并同结构结果，后续按片段判阳性并排除污染及否定。
-- 临时表：tmp_infect_qctag_outp_enc_04_path_micro_items
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_04_path_micro_items;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_04_path_micro_items
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8),
ENCOUNTER_ID numeric(19,
    0),
SOURCE_KIND varchar(32),
PROJECT_NAME text,
SAMPLENAME varchar(64),
PATHOGEN_NAME varchar(2048),
RESULTCHAR text,
RESULT text
);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_04_path_micro_items
(
HOSPITAL_SOID,
ENCOUNTER_TYPE,
ENCOUNTER_ID,
SOURCE_KIND,
PROJECT_NAME,
SAMPLENAME,
PATHOGEN_NAME,
RESULTCHAR,
RESULT
)
SELECT
micro_reports.hospital_soid,
micro_reports.encounter_type,
micro_reports.encounter_id,
CAST('CULTURE' AS TEXT) AS source_kind,
micro_reports.project_name,
micro_reports.samplename,
mis_cultureresult.resultname AS pathogen_name,
UPPER(TRIM(COALESCE(mis_culture.result,
     ''))) AS resultchar,
UPPER(TRIM(COALESCE(mis_cultureresult.remark,
     ''))) AS result
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_outp_enc_04_path_micro_reports AS micro_reports
ON main.raw_hospital_soid = micro_reports.hospital_soid
AND main.raw_encounter_id = micro_reports.encounter_id
INNER JOIN ods_wn_lis.mis_culture AS mis_culture
ON mis_culture.applyno = micro_reports.applyno
AND mis_culture.cultureid = micro_reports.reportid
INNER JOIN ods_wn_lis.mis_cultureresult AS mis_cultureresult
ON mis_cultureresult.applyno = mis_culture.applyno
AND mis_cultureresult.cultureid = mis_culture.cultureid
WHERE
micro_reports.rpttype = 1
AND COALESCE(mis_culture.lake_del_flag,
     0) = 0
AND COALESCE(mis_cultureresult.lake_del_flag,
     0) = 0
AND mis_cultureresult.updateflag = 0
AND UPPER(TRIM(mis_culture.result)) IN ('1',
     '阳性',
     '阳性(+)',
     '阳性（+）',
     '+',
     'POSITIVE')
AND (
NULLIF(TRIM(mis_culture.polluteflag),
     '') IS NULL
OR UPPER(TRIM(mis_culture.polluteflag)) IN ('否',
     '非污染',
     '未污染',
     'NO',
     'FALSE')
)
UNION ALL
SELECT
micro_reports.hospital_soid,
micro_reports.encounter_type,
micro_reports.encounter_id,
CAST('IDENTIFICATION' AS TEXT),
micro_reports.project_name,
micro_reports.samplename,
mis_appraisalorganism.organismname,
CAST('' AS TEXT),
UPPER(TRIM(COALESCE(mis_appraisalorganism.result,
     '')))
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_outp_enc_04_path_micro_reports AS micro_reports
ON main.raw_hospital_soid = micro_reports.hospital_soid
AND main.raw_encounter_id = micro_reports.encounter_id
INNER JOIN ods_wn_lis.mis_appraisalorganism AS mis_appraisalorganism
ON mis_appraisalorganism.applyno = micro_reports.applyno
AND mis_appraisalorganism.appraisalorganismid = micro_reports.reportid
WHERE
micro_reports.rpttype = 4
AND mis_appraisalorganism.updateflag = 0
AND COALESCE(mis_appraisalorganism.lake_del_flag,
     0) = 0
UNION ALL
SELECT
micro_reports.hospital_soid,
micro_reports.encounter_type,
micro_reports.encounter_id,
CAST('SMEAR' AS TEXT),
micro_reports.project_name,
micro_reports.samplename,
mis_tentative.smearresult,
CAST('' AS TEXT),
CAST('' AS TEXT)
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_outp_enc_04_path_micro_reports AS micro_reports
ON main.raw_hospital_soid = micro_reports.hospital_soid
AND main.raw_encounter_id = micro_reports.encounter_id
INNER JOIN ods_wn_lis.mis_tentative AS mis_tentative
ON mis_tentative.applyno = micro_reports.applyno
AND mis_tentative.tentativeid = micro_reports.reportid
WHERE
micro_reports.rpttype = 2
AND mis_tentative.updateflag = 0
AND COALESCE(mis_tentative.lake_del_flag,
     0) = 0
;
-- 04.04 腹泻病原报告
-- 取数与判定：合并LIS与微生物结果，保留原项目、标本及就诊时间限制。
-- 输出与用途：为片段级病原阳性判定提供统一明细。
-- 临时表：tmp_infect_qctag_outp_enc_04_path_report_items
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_04_path_report_items;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_04_path_report_items
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_TYPE varchar(8),
ENCOUNTER_ID numeric(19,
    0),
SOURCE_KIND varchar(32),
PROJECT_NAME text,
SAMPLENAME varchar(64),
PATHOGEN_NAME text,
RESULTCHAR text,
RESULT text
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_04_path_report_items
(
HOSPITAL_SOID,
ENCOUNTER_TYPE,
ENCOUNTER_ID,
SOURCE_KIND,
PROJECT_NAME,
SAMPLENAME,
PATHOGEN_NAME,
RESULTCHAR,
RESULT
)
SELECT
base.raw_hospital_soid AS hospital_soid,
base.scope_encounter_type AS encounter_type,
base.raw_encounter_id AS encounter_id,
CAST('LIS' AS TEXT) AS source_kind,
CONCAT_WS(' ',
     lis_item.itemname,
     lis_detail.d_itemname) AS project_name,
lis_detail.p_samplename AS samplename,
CAST(NULL AS TEXT) AS pathogen_name,
UPPER(TRIM(COALESCE(lis_detail.d_resultchar,
     ''))) AS resultchar,
UPPER(TRIM(COALESCE(lis_detail.d_result,
     ''))) AS result
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_outp_enc_01_base AS base
ON TRUE
INNER JOIN tmp.tmp_infect_qctag_outp_enc_02_diagnosis AS diagnosis
ON diagnosis.hospital_soid = base.raw_hospital_soid
AND diagnosis.encounter_id = base.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_outp_enc_04_lis_source AS lis_detail
ON lis_detail.p_hospitalcode = base.source_hospital_text
AND lis_detail.p_cureno = base.encounter_id
INNER JOIN ods_wn_lis.lis_item AS lis_item
ON lis_item.hospitalcode = lis_detail.d_hospitalcode
AND lis_item.itemcode = lis_detail.d_itemcode
WHERE
(
(
(
lis_detail.p_status = 60
AND COALESCE(lis_detail.p_lake_del_flag,
     0) = 0
AND COALESCE(lis_detail.d_lake_del_flag,
     0) = 0
AND COALESCE(lis_item.lake_del_flag,
     0) = 0
AND lis_detail.p_pubdatetime IS NOT NULL
AND (
base.scope_encounter_type = 'OUTP'
OR lis_detail.p_sampletime BETWEEN base.visit_time 
AND base.encounter_end_at
)
)
AND (
lis_detail.d_hospitalcode = lis_detail.p_hospitalcode
AND lis_detail.d_applyno = lis_detail.p_applyno
)
)
AND (
main.raw_hospital_soid = base.raw_hospital_soid
AND main.raw_encounter_id = base.raw_encounter_id
)
)
AND (
base.raw_person_id IS NOT NULL
AND base.visit_time IS NOT NULL
AND diagnosis.diarr_diag_flag = '98175'
)
UNION ALL
SELECT
micro_items.hospital_soid,
micro_items.encounter_type,
micro_items.encounter_id,
micro_items.source_kind,
micro_items.project_name,
micro_items.samplename,
micro_items.pathogen_name,
micro_items.resultchar,
micro_items.result
FROM
tmp.tmp_infect_qctag_outp_enc_04_path_micro_items AS micro_items
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_04_path_report_items;
-- 04.04a HCV检验文本规范化
-- 有效报告的项目名和判定文本只规范化一次；本次就诊及患者历史共用。
-- 临时表：tmp_infect_qctag_outp_enc_07_hcv_lis_norm
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_07_hcv_lis_norm;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_07_hcv_lis_norm
(
P_HOSPITALCODE varchar(50),
P_CURENO varchar(64),
P_PATIENTID varchar(64),
P_APPLYNO numeric(18,
    0),
P_PUBDATETIME timestamp(6) without time zone,
NUMERIC_VALUE text,
PROJECT_NAME text,
RESULT_VALUE text,
QUALITATIVE_VALUE text,
RESULT_JUDGEMENT text,
QUALITATIVE_JUDGEMENT text
)
DISTRIBUTED BY (p_hospitalcode,
    p_patientid);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_07_hcv_lis_norm
(
P_HOSPITALCODE,
P_CURENO,
P_PATIENTID,
P_APPLYNO,
P_PUBDATETIME,
NUMERIC_VALUE,
PROJECT_NAME,
RESULT_VALUE,
QUALITATIVE_VALUE,
RESULT_JUDGEMENT,
QUALITATIVE_JUDGEMENT
)
SELECT
lis_detail.p_hospitalcode,
lis_detail.p_cureno,
lis_detail.p_patientid,
lis_detail.p_applyno,
lis_detail.p_pubdatetime,
UPPER(
REGEXP_REPLACE(COALESCE(CAST(lis_detail.d_resultvalue AS VARCHAR),
     ''),
     ('[[:space:]，,
    ；' || CHR(59) || ']'),
     '',
     'g')
) AS numeric_value,
UPPER(
REGEXP_REPLACE(COALESCE(lis_detail.d_itemname,
     ''),
     '[[:space:]（）()－—_/-]',
     '',
     'g')
) AS project_name,
UPPER(REGEXP_REPLACE(COALESCE(lis_detail.d_result,
     ''),
     ('[[:space:]，,
    ；' || CHR(59) || ']'),
     '',
     'g')) AS result_value,
UPPER(
REGEXP_REPLACE(COALESCE(lis_detail.d_resultchar,
     ''),
     ('[[:space:]，,
    ；' || CHR(59) || ']'),
     '',
     'g')
) AS qualitative_value,
TRIM(
REGEXP_REPLACE(
TRANSLATE(UPPER(TRIM(COALESCE(lis_detail.d_result,
     ''))),
     '（）＋',
     '()+'),
'^[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?[[:space:]]*[(](.*)[)]$',
e'\\3'
)
) AS result_judgement,
TRIM(
REGEXP_REPLACE(
TRANSLATE(UPPER(TRIM(COALESCE(lis_detail.d_resultchar,
     ''))),
     '（）＋',
     '()+'),
'^[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?[[:space:]]*[(](.*)[)]$',
e'\\3'
)
) AS qualitative_judgement
FROM
tmp.tmp_infect_qctag_outp_enc_04_lis_source AS lis_detail
WHERE
lis_detail.p_status = 60
AND lis_detail.p_pubdatetime IS NOT NULL
AND COALESCE(lis_detail.p_lake_del_flag,
     0) = 0
AND COALESCE(lis_detail.d_lake_del_flag,
     0) = 0
AND lis_detail.d_hospitalcode = lis_detail.p_hospitalcode
AND lis_detail.d_applyno = lis_detail.p_applyno
AND UPPER(lis_detail.d_itemname) ~ '[H丙]'
AND NOT CONCAT_WS(' ',
     lis_detail.d_result,
     lis_detail.d_resultchar) ~ '(待审核|待复核|待确认|可疑|无效|未完成|无法判定|检测失败|结果待出|污染|定植|无关感染|非本次|未用于本次)'
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_07_hcv_lis_norm;
-- 04.05 HCV报告解析
-- 取数与判定：保留有效正式报告，分别归一抗体/RNA项目、定性判定和定量原文。
-- 输出与用途：RNA完成、阳性及首阳判定共用解析结果；不跨项目套用定量规则。
-- 临时表：tmp_infect_qctag_outp_enc_07_hcv_valid_lis_results
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_07_hcv_valid_lis_results;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_07_hcv_valid_lis_results
(
APPLYNO varchar(64),
ENCOUNTER_ID numeric(19,
    0),
HOSPITAL_SOID numeric(19,
    0),
LIS_PATIENT_ID varchar(64),
NUMERIC_VALUE text,
PERSON_ID numeric(19,
    0),
PROJECT_KIND varchar(8),
PROJECT_NAME text,
QUALITATIVE_JUDGEMENT text,
QUALITATIVE_VALUE text,
REPORTED_AT timestamp(6) without time zone,
RESULT_JUDGEMENT text,
RESULT_VALUE text
)
DISTRIBUTED BY (hospital_soid,
    person_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_07_hcv_valid_lis_results
(
APPLYNO,
ENCOUNTER_ID,
HOSPITAL_SOID,
LIS_PATIENT_ID,
NUMERIC_VALUE,
PERSON_ID,
PROJECT_KIND,
PROJECT_NAME,
QUALITATIVE_JUDGEMENT,
QUALITATIVE_VALUE,
REPORTED_AT,
RESULT_JUDGEMENT,
RESULT_VALUE
)
SELECT
CAST(lis_detail.p_applyno AS VARCHAR) AS applyno,
base.raw_encounter_id AS encounter_id,
base.raw_hospital_soid AS hospital_soid,
CAST(lis_detail.p_patientid AS VARCHAR) AS lis_patient_id,
lis_detail.numeric_value AS numeric_value,
base.raw_person_id AS person_id,
CASE
WHEN (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY)'
AND NOT lis_detail.project_name ~ '(RNA|核酸|核糖核酸|抗原|基因|耐药)'
)
THEN CAST('AB' AS VARCHAR)
WHEN (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(RNA|核酸|核糖核酸)'
AND NOT lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY|抗原|分型|基因型|耐药)'
)
THEN CAST('RNA' AS VARCHAR)
END AS project_kind,
lis_detail.project_name AS project_name,
lis_detail.qualitative_judgement AS qualitative_judgement,
lis_detail.qualitative_value AS qualitative_value,
lis_detail.p_pubdatetime AS reported_at,
lis_detail.result_judgement AS result_judgement,
lis_detail.result_value AS result_value
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_outp_enc_01_base AS base
ON main.raw_hospital_soid = base.raw_hospital_soid
AND main.raw_encounter_id = base.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_outp_enc_07_hcv_lis_norm AS lis_detail
ON lis_detail.p_cureno = base.encounter_id
AND lis_detail.p_hospitalcode = base.source_hospital_text
WHERE
(
(
(
(
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY)'
AND NOT lis_detail.project_name ~ '(RNA|核酸|核糖核酸|抗原|基因|耐药)'
)
OR (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(RNA|核酸|核糖核酸)'
AND NOT lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY|抗原|分型|基因型|耐药)'
)
)
AND NOT lis_detail.result_value IN (
'待检',
'待检测',
'未检测',
'未检',
'待复核',
'待复查',
'待定',
'无效',
'取消',
'未完成',
'未定',
'无法判定',
'检测失败',
'结果待出'
)
AND NOT lis_detail.qualitative_value IN (
'待检',
'待检测',
'未检测',
'未检',
'待复核',
'待复查',
'待定',
'无效',
'取消',
'未完成',
'未定',
'无法判定',
'检测失败',
'结果待出'
)
)
)
AND base.raw_person_id IS NOT NULL
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_07_hcv_valid_lis_results;
-- 04.05a HCV历史患者键
-- 从本次抗体报告收集同源医院患者键，多个就诊共用一次历史回看。
-- 临时表：tmp_infect_qctag_outp_enc_07_hcv_history_patients
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_07_hcv_history_patients;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_07_hcv_history_patients
(
HOSPITAL_SOID numeric(19,
    0),
PERSON_ID numeric(19,
    0),
HOSPITALCODE varchar(64),
PATIENTID varchar(64)
)
DISTRIBUTED BY (hospital_soid,
    person_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_07_hcv_history_patients
(
HOSPITAL_SOID,
PERSON_ID,
HOSPITALCODE,
PATIENTID
)
SELECT DISTINCT
lookup_2_0.raw_hospital_soid,
lookup_2_0.raw_person_id,
lookup_2_0.hospital_soid_text,
CAST(lookup_2_0.raw_person_id AS VARCHAR)
FROM
tmp.tmp_infect_qctag_outp_enc_main AS lookup_2_0
WHERE
EXISTS(
SELECT
1
FROM tmp.tmp_infect_qctag_outp_enc_07_hcv_valid_lis_results AS current
WHERE
current.hospital_soid = lookup_2_0.raw_hospital_soid
AND current.person_id = lookup_2_0.raw_person_id
AND current.lis_patient_id = CAST(lookup_2_0.raw_person_id AS VARCHAR)
AND (
current.project_kind = 'AB'
AND (
current.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR current.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
)
)
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_07_hcv_history_patients;
-- 04.05b HCV患者历史首阳
-- 保持同院、同患者 LIS 身份及原有效抗体报告条件，按患者取最早阳性发布时点。
-- 临时表：tmp_infect_qctag_outp_enc_07_hcv_history_first
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_07_hcv_history_first;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_07_hcv_history_first
(
HOSPITAL_SOID numeric(19,
    0),
PERSON_ID numeric(19,
    0),
REPORTED_AT timestamp(6) without time zone
)
DISTRIBUTED BY (hospital_soid,
    person_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_07_hcv_history_first
(
HOSPITAL_SOID,
PERSON_ID,
REPORTED_AT
)
SELECT
patient.hospital_soid,
patient.person_id,
MIN(lis_detail.p_pubdatetime) AS reported_at
FROM
tmp.tmp_infect_qctag_outp_enc_07_hcv_history_patients AS patient
INNER JOIN tmp.tmp_infect_qctag_outp_enc_07_hcv_lis_norm AS lis_detail
ON lis_detail.p_hospitalcode = patient.hospitalcode
AND lis_detail.p_patientid = patient.patientid
WHERE
(
(
(
CASE
WHEN (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY)'
AND NOT lis_detail.project_name ~ '(RNA|核酸|核糖核酸|抗原|基因|耐药)'
)
THEN CAST('AB' AS VARCHAR)
WHEN (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(RNA|核酸|核糖核酸)'
AND NOT lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY|抗原|分型|基因型|耐药)'
)
THEN CAST('RNA' AS VARCHAR)
END = 'AB'
AND (
lis_detail.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR lis_detail.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
)
AND (
(
(
(
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY)'
AND NOT lis_detail.project_name ~ '(RNA|核酸|核糖核酸|抗原|基因|耐药)'
)
OR (
lis_detail.project_name ~ '(HCV|丙肝|丙型肝炎|HEPATITISC)'
AND lis_detail.project_name ~ '(RNA|核酸|核糖核酸)'
AND NOT lis_detail.project_name ~ '(抗体|ANTIHCV|HCVAB|ANTIBODY|抗原|分型|基因型|耐药)'
)
)
AND NOT lis_detail.result_value IN (
'待检',
'待检测',
'未检测',
'未检',
'待复核',
'待复查',
'待定',
'无效',
'取消',
'未完成',
'未定',
'无法判定',
'检测失败',
'结果待出'
)
AND NOT lis_detail.qualitative_value IN (
'待检',
'待检测',
'未检测',
'未检',
'待复核',
'待复查',
'待定',
'无效',
'取消',
'未完成',
'未定',
'无法判定',
'检测失败',
'结果待出'
)
)
)
)
)
GROUP BY patient.hospital_soid,
     patient.person_id
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_07_hcv_history_first;
-- 04.05c HCV RNA报告完成标志
-- 可判定结果按同院、患者、申请号及发布时点去重；保留原等值关联的空键行为。
-- 临时表：tmp_infect_qctag_outp_enc_07_hcv_rna_report
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_07_hcv_rna_report;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_07_hcv_rna_report
(
HOSPITAL_SOID numeric(19,
    0),
PERSON_ID numeric(19,
    0),
APPLYNO varchar(64),
REPORTED_AT timestamp(6) without time zone
)
DISTRIBUTED BY (hospital_soid,
    person_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_07_hcv_rna_report
(
HOSPITAL_SOID,
PERSON_ID,
APPLYNO,
REPORTED_AT
)
SELECT DISTINCT
detail.hospital_soid,
detail.person_id,
detail.applyno,
detail.reported_at
FROM
tmp.tmp_infect_qctag_outp_enc_07_hcv_valid_lis_results AS detail
WHERE
detail.hospital_soid IS NOT NULL
AND detail.person_id IS NOT NULL
AND detail.applyno IS NOT NULL
AND detail.reported_at IS NOT NULL
AND (
detail.project_kind = CAST('RNA' AS VARCHAR)
AND (
detail.result_value IN (
'阳性',
'阳性(+)',
'阳性（+）',
'陽性',
'+',
'POS',
'POSITIVE',
'检出',
'检测到',
'DETECTED',
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOTDETECTED',
'检出低于定量下限',
'检出低于定量限',
'已检出低于定量下限',
'已检出低于定量限',
'检测到低于定量下限',
'检测到低于定量限'
)
OR detail.qualitative_value IN (
'阳性',
'阳性(+)',
'阳性（+）',
'陽性',
'+',
'POS',
'POSITIVE',
'检出',
'检测到',
'DETECTED',
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOTDETECTED',
'检出低于定量下限',
'检出低于定量限',
'已检出低于定量下限',
'已检出低于定量限',
'检测到低于定量下限',
'检测到低于定量限'
)
OR detail.result_judgement IN (
'阳性',
'阳性(+)',
'阳性（+）',
'陽性',
'+',
'POS',
'POSITIVE',
'检出',
'检测到',
'DETECTED',
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOTDETECTED',
'检出低于定量下限',
'检出低于定量限',
'已检出低于定量下限',
'已检出低于定量限',
'检测到低于定量下限',
'检测到低于定量限'
)
OR detail.qualitative_judgement IN (
'阳性',
'阳性(+)',
'阳性（+）',
'陽性',
'+',
'POS',
'POSITIVE',
'检出',
'检测到',
'DETECTED',
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOTDETECTED',
'检出低于定量下限',
'检出低于定量限',
'已检出低于定量下限',
'已检出低于定量限',
'检测到低于定量下限',
'检测到低于定量限'
)
OR detail.result_value ~ '^[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?(IU/ML|COPIES/ML|拷贝/ML)?$'
OR detail.qualitative_value ~ '^[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?(IU/ML|COPIES/ML|拷贝/ML)?$'
OR detail.numeric_value ~ '^[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?(IU/ML|COPIES/ML|拷贝/ML)?$'
OR detail.result_value ~ '^(阴性|陰性|NEG|NEGATIVE|未检出|未检测到|NOTDETECTED)([（(].*[)）])?$'
OR detail.qualitative_value ~ '^(阴性|陰性|NEG|NEGATIVE|未检出|未检测到|NOTDETECTED)([（(].*[)）])?$'
)
)
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_07_hcv_rna_report;
-- 04.06 HCV检验标签
-- 取数与判定：分别判断首次抗体阳性、RNA完成和RNA阳性；纯定量限994494两个已确认项目。
-- 输出与用途：身份缺失的首次阳性保持未知，不用本次阳性代替历史首次。
-- 临时表：tmp_infect_qctag_outp_enc_07_hcv_flags
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_07_hcv_flags;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_07_hcv_flags
(
ENCOUNTER_ID numeric(19,
    0),
HCV_AB_FIRST_POS_FLAG varchar(8),
HCV_RNA_POS_FLAG varchar(8),
HCV_RNA_TEST_FLAG varchar(8),
HOSPITAL_SOID numeric(19,
    0)
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_07_hcv_flags
(
ENCOUNTER_ID,
HCV_AB_FIRST_POS_FLAG,
HCV_RNA_POS_FLAG,
HCV_RNA_TEST_FLAG,
HOSPITAL_SOID
)
SELECT
hcv_valid_lis_results.encounter_id,
CASE
WHEN BOOL_OR(
(
hcv_valid_lis_results.project_kind = 'AB'
AND (
hcv_valid_lis_results.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR hcv_valid_lis_results.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
)
)
THEN 
CASE
WHEN BOOL_OR(
(
hcv_valid_lis_results.project_kind = 'AB'
AND (
hcv_valid_lis_results.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR hcv_valid_lis_results.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
)
AND (
hcv_valid_lis_results.lis_patient_id IS NULL
OR hcv_valid_lis_results.lis_patient_id <> CAST(hcv_valid_lis_results.person_id AS VARCHAR)
)
)
THEN CAST(NULL AS VARCHAR)
ELSE 
CASE
WHEN MIN(
CASE
WHEN (
hcv_valid_lis_results.project_kind = 'AB'
AND (
hcv_valid_lis_results.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR hcv_valid_lis_results.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
)
THEN hcv_valid_lis_results.reported_at
END
) = MIN(history.reported_at)
THEN '98175'
ELSE '98176'
END
END
ELSE '98176'
END AS hcv_ab_first_pos_flag,
CASE
WHEN BOOL_OR(
(
(
hcv_valid_lis_results.project_kind = CAST('RNA' AS VARCHAR)
AND (
(
hcv_valid_lis_results.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR hcv_valid_lis_results.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
OR (
REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^(检出|检测到)[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
OR REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^(检出|检测到)[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
)
OR (
(
REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g') = ''
OR REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^[+]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
)
AND (
REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g') = ''
OR REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^[+]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
)
AND (
CASE
WHEN REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^[+]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
THEN CAST(SPLIT_PART(
REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g'),
'E',
1
) AS DECIMAL) > 0
ELSE FALSE
END
OR 
CASE
WHEN REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^[+]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
THEN CAST(SPLIT_PART(
REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g'),
'E',
1
) AS DECIMAL) > 0
ELSE FALSE
END
)
)
)
)
AND (
(
hcv_valid_lis_results.hospital_soid = 994494
AND hcv_valid_lis_results.project_name IN ('丙型肝炎病毒RNA',
     '高灵敏丙型肝炎病毒RNA')
)
OR hcv_valid_lis_results.qualitative_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR hcv_valid_lis_results.result_judgement IN ('阳性',
     '阳性(+)',
     '陽性',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR REGEXP_REPLACE(hcv_valid_lis_results.result_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^(检出|检测到)[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
OR REGEXP_REPLACE(hcv_valid_lis_results.qualitative_judgement,
     '[[:space:]]',
     '',
     'g') ~ '^(检出|检测到)[<>≤≥]?[0-9]+([.][0-9]+)?([E][+-]?[0-9]+)?$'
)
)
)
THEN '98175'
ELSE '98176'
END AS hcv_rna_pos_flag,
CASE
WHEN BOOL_OR(
(
hcv_valid_lis_results.project_kind = 'RNA'
AND rna.applyno IS NOT NULL
)
)
THEN '98175'
ELSE '98176'
END AS hcv_rna_test_flag,
hcv_valid_lis_results.hospital_soid
FROM
tmp.tmp_infect_qctag_outp_enc_07_hcv_valid_lis_results AS hcv_valid_lis_results
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_07_hcv_history_first AS history
ON history.hospital_soid = hcv_valid_lis_results.hospital_soid
AND history.person_id = hcv_valid_lis_results.person_id
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_07_hcv_rna_report AS rna
ON rna.hospital_soid = hcv_valid_lis_results.hospital_soid
AND rna.person_id = hcv_valid_lis_results.person_id
AND rna.applyno = hcv_valid_lis_results.applyno
AND rna.reported_at = hcv_valid_lis_results.reported_at
GROUP BY
hcv_valid_lis_results.hospital_soid,
hcv_valid_lis_results.encounter_id,
hcv_valid_lis_results.person_id
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_07_hcv_flags;
-- ============================================================
-- 05 标签汇总
-- ============================================================
-- 05.01a 流感病原最早正式阳性报告
-- 按原医院及就诊键汇总正式阳性报告发布时间，保留原项目、结果和有效状态条件。
-- 临时表：tmp_infect_qctag_outp_enc_05_flu_first_positive
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_05_flu_first_positive;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_05_flu_first_positive
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0),
FIRST_POSITIVE_PUB_AT timestamp
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_05_flu_first_positive
(
HOSPITAL_SOID,
ENCOUNTER_ID,
FIRST_POSITIVE_PUB_AT
)
SELECT
base_2.raw_hospital_soid AS hospital_soid,
base_2.raw_encounter_id AS encounter_id,
MIN(lis_detail.p_pubdatetime) AS first_positive_pub_at
FROM
tmp.tmp_infect_qctag_outp_enc_main AS lookup_1_0
INNER JOIN tmp.tmp_infect_qctag_outp_enc_01_base AS base_2
ON lookup_1_0.raw_hospital_soid = base_2.raw_hospital_soid
AND lookup_1_0.raw_encounter_id = base_2.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_outp_enc_04_lis_source AS lis_detail
ON lis_detail.p_hospitalcode = base_2.source_hospital_text
AND lis_detail.p_cureno = base_2.encounter_id
INNER JOIN ods_wn_lis.lis_item AS lookup_1_4
ON lookup_1_4.hospitalcode = lis_detail.d_hospitalcode
AND lookup_1_4.itemcode = lis_detail.d_itemcode
WHERE
(
(
(
lis_detail.p_status = 60
AND COALESCE(lis_detail.p_lake_del_flag,
     0) = 0
AND COALESCE(lis_detail.d_lake_del_flag,
     0) = 0
AND COALESCE(lookup_1_4.lake_del_flag,
     0) = 0
AND lookup_1_4.itemname ~ '(甲型流感|乙型流感|禽流感|H[0-9]+N[0-9]+|^流感病毒)'
AND lookup_1_4.itemname ~ '(抗原|核酸|RNA)'
AND NOT lookup_1_4.itemname ~ '(副流感|抗体|IgG|IgM|培养)'
AND (
UPPER(TRIM(lis_detail.d_resultchar)) IN ('阳性',
     '阳性(+)',
     '阳性（+）',
     '陽性',
     '+',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR UPPER(TRIM(lis_detail.d_result)) IN ('阳性',
     '阳性(+)',
     '阳性（+）',
     '陽性',
     '+',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
)
AND lis_detail.p_pubdatetime IS NOT NULL
)
)
AND (
lis_detail.d_hospitalcode = lis_detail.p_hospitalcode
AND lis_detail.d_applyno = lis_detail.p_applyno
)
)
AND base_2.raw_person_id IS NOT NULL
GROUP BY base_2.raw_hospital_soid,
     base_2.raw_encounter_id
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_05_flu_first_positive;
-- 05.01b 适用的抗流感药品
-- 在本批医院内按原医保药品编码及映射有效状态保留药品，医院与药品键只保留一行。
-- 临时表：tmp_infect_qctag_outp_enc_05_flu_drug_keys
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_05_flu_drug_keys;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_05_flu_drug_keys
(
HOSPITAL_SOID numeric(19,
    0),
CS_ID numeric(19,
    0)
)
DISTRIBUTED BY (hospital_soid,
    cs_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_05_flu_drug_keys
(
HOSPITAL_SOID,
CS_ID
)
SELECT DISTINCT
medicine.hospital_soid,
medicine.cs_id
FROM
ods_win60.medicine AS medicine
INNER JOIN ods_win60.basic_data_mapping AS mapping
ON mapping.hospital_soid = medicine.hospital_soid
AND mapping.his_basic_data_id = medicine.medicine_id
INNER JOIN ods_win60.med_insur_basic_data AS basic_data
ON basic_data.hospital_soid = mapping.hospital_soid
AND basic_data.med_insur_basic_data_id = mapping.med_insur_basic_data_id
INNER JOIN ods_win60.med_insur_medicine AS medicine_2
ON medicine_2.hospital_soid = basic_data.hospital_soid
AND medicine_2.med_insur_basic_data_id = basic_data.med_insur_basic_data_id
WHERE
(
(
(
(
medicine.is_del = 0
AND COALESCE(medicine.lake_del_flag,
     0) = 0
AND LEFT(medicine_2.med_insur_basic_data_no,
     10) IN (
'XJ05AHA218',
'XJ05AHZ005',
'XJ05AHP148',
'XJ05AHP119',
'XJ05AXM176',
'XJ05AXA011',
'XJ05AXF718'
)
)
AND mapping.basic_data_category_code = 399554837
AND mapping.is_del = 0
AND COALESCE(mapping.lake_del_flag,
     0) = 0
)
AND basic_data.is_del = 0
)
AND medicine_2.is_del = 0
)
AND medicine.cs_id IS NOT NULL
AND medicine.hospital_soid IN (
SELECT batch.raw_hospital_soid
FROM tmp.tmp_infect_qctag_outp_enc_main AS batch
)
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_05_flu_drug_keys;
-- 05.01 本次就诊抗流感标签
-- 取数与判定：复用预先汇总的有效药品和本次最早正式阳性报告，取最早开嘱并严格比较先后。
-- 输出与用途：一次输出原就诊用药及用药前阳性兼容FLAG；跨就诊七日病程由AV处理。
-- 临时表：tmp_infect_qctag_outp_enc_03_first_order
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_03_first_order;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_03_first_order
(
ENCOUNTER_ID numeric(19,
    0),
FIRST_PRESCRIBED_AT timestamp,
HOSPITAL_SOID numeric(19,
    0),
DRUG_FLAG varchar(8),
PREPATHPOS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_03_first_order
(
ENCOUNTER_ID,
FIRST_PRESCRIBED_AT,
HOSPITAL_SOID,
DRUG_FLAG,
PREPATHPOS_FLAG
)
SELECT
base.raw_encounter_id AS encounter_id,
MIN(order_detail.p_prescribed_at) AS first_prescribed_at,
base.raw_hospital_soid AS hospital_soid,
CAST('98175' AS VARCHAR) AS drug_flag,
CASE
WHEN MIN(flu_positive.first_positive_pub_at) < MIN(order_detail.p_prescribed_at)
THEN '98175'
ELSE '98176'
END AS prepathpos_flag
FROM
tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_outp_enc_01_base AS base
ON main.raw_hospital_soid = base.raw_hospital_soid
AND main.raw_encounter_id = base.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_outp_enc_03_order_source AS order_detail
ON order_detail.p_hospital_soid = base.raw_hospital_soid
AND order_detail.p_encounter_id = base.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_outp_enc_05_flu_drug_keys AS flu_drug
ON flu_drug.hospital_soid = order_detail.d_hospital_soid
AND flu_drug.cs_id = order_detail.d_cs_id
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_05_flu_first_positive AS flu_positive
ON flu_positive.hospital_soid = base.raw_hospital_soid
AND flu_positive.encounter_id = base.raw_encounter_id
WHERE
(
(
(
(
(
base.scope_encounter_type = 'OUTP'
AND order_detail.p_cli_order_status IN (98438,
     98435,
     399303726,
     959856,
     399014726,
     98442)
AND order_detail.p_prescribed_at IS NOT NULL
)
AND order_detail.p_is_del = 0
AND COALESCE(order_detail.p_lake_del_flag,
     0) = 0
)
AND order_detail.d_is_del = 0
AND COALESCE(order_detail.d_lake_del_flag,
     0) = 0
AND COALESCE(order_detail.d_cs_name,
     '') NOT LIKE '%皮试%'
)
AND (
order_detail.d_hospital_soid = order_detail.p_hospital_soid
AND order_detail.d_cli_order_id = order_detail.p_cli_order_id
)
)
)
AND base.raw_person_id IS NOT NULL
GROUP BY
base.raw_hospital_soid,
base.raw_encounter_id,
base.raw_person_id
;
-- ============================================================
-- 09 最终结果与写入
-- ============================================================
-- 09.01a 腹泻病原检验分词
-- 保留符合原标本、项目和结果条件的分词片段，供腹泻病原标签判定。
-- 临时表：tmp_infect_qctag_outp_enc_09_path_fragments
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_09_path_fragments;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_09_path_fragments
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0),
SOURCE_KIND varchar(32),
FRAGMENT text
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_09_path_fragments
(
HOSPITAL_SOID,
ENCOUNTER_ID,
SOURCE_KIND,
FRAGMENT
)
SELECT
path_report_items.hospital_soid,
path_report_items.encounter_id,
path_report_items.source_kind,
result_fragment.fragment
FROM tmp.tmp_infect_qctag_outp_enc_04_path_report_items AS path_report_items
CROSS 
JOIN LATERAL REGEXP_SPLIT_TO_TABLE(
CASE
WHEN path_report_items.source_kind = 'LIS'
THEN CONCAT_WS(
'；',
CASE
WHEN path_report_items.resultchar IN ('阳性',
     '阳性(+)',
     '阳性（+）',
     '陽性',
     '+',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
OR path_report_items.result IN ('阳性',
     '阳性(+)',
     '阳性（+）',
     '陽性',
     '+',
     'POS',
     'POSITIVE',
     '检出',
     '检测到',
     'DETECTED')
THEN path_report_items.project_name || '：阳性'
END,
path_report_items.resultchar,
path_report_items.result
)
ELSE CONCAT_WS('：',
     path_report_items.pathogen_name,
     path_report_items.result)
END,
(e'[，,
    ；' || CHR(59) || E'。\r\n]+')
) AS result_fragment(fragment)
WHERE
(
path_report_items.samplename ~ '(粪|大便|便标本|肛拭|直肠拭|血|血液|血清|血浆)'
AND path_report_items.project_name ~ '(核酸|RNA|DNA|PCR|抗原|抗体|IgM|IgA|培养|鉴定|病原|寄生虫|原虫|镜检|涂片)'
AND NOT path_report_items.project_name ~ '(白细胞|红细胞|潜血|隐血|钙卫蛋白|乳铁蛋白|降钙素原|C反应蛋白|IgG|IGG|免疫球蛋白G)'
AND NOT path_report_items.resultchar IN (
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOT DETECTED',
'NOTDETECTED',
'待审核',
'待复核',
'待确认',
'可疑',
'无效',
'未完成'
)
AND NOT path_report_items.result IN (
'阴性',
'陰性',
'NEG',
'NEGATIVE',
'未检出',
'未检测到',
'NOT DETECTED',
'NOTDETECTED',
'待审核',
'待复核',
'待确认',
'可疑',
'无效',
'未完成',
'污染',
'定植'
)
)
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_09_path_fragments;
-- 09.01b 门诊补液与 ORS 病历分词
-- 共用本次腹泻诊断、有效病历、指定章节和就诊时间；两个标签分别判定文本。
-- 临时表：tmp_infect_qctag_outp_enc_09_emr_phrases
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_09_emr_phrases;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_09_emr_phrases
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0),
PHRASE text
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_09_emr_phrases
(
HOSPITAL_SOID,
ENCOUNTER_ID,
PHRASE
)
SELECT
base_2.raw_hospital_soid,
base_2.raw_encounter_id,
phrase
FROM tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN ods_win60.emr_set AS emr_set
ON main.raw_hospital_soid = emr_set.hospital_soid
AND main.raw_encounter_id = emr_set.encounter_id
INNER JOIN tmp.tmp_infect_qctag_outp_enc_01_base AS base_2
ON base_2.raw_hospital_soid = emr_set.hospital_soid
AND base_2.raw_encounter_id = emr_set.encounter_id
INNER JOIN ods_win60.emr_record_content AS emr_record_content
ON emr_record_content.emr_id = emr_set.emr_id
AND emr_record_content.emr_set_id = emr_set.emr_set_id
AND emr_record_content.hospital_soid = emr_set.hospital_soid
INNER JOIN ods_win60.outp_emr_section AS outp_emr_section
ON emr_record_content.emr_id = outp_emr_section.emr_id
AND emr_record_content.emr_record_content_id = outp_emr_section.emr_record_content_id
AND emr_record_content.hospital_soid = outp_emr_section.hospital_soid
CROSS 
JOIN REGEXP_SPLIT_TO_TABLE(
REGEXP_REPLACE(UPPER(COALESCE(outp_emr_section.emr_section_plain_text,
     '')),
     '[[:blank:]]+',
     '',
     'g'),
(e'[。；' || CHR(59) || E'\r\n，,
    ]+|另(予以|给予|予|行|用)')
) AS emr_fragment(phrase)
INNER JOIN tmp.tmp_infect_qctag_outp_enc_02_diagnosis AS diarrhea
ON diarrhea.hospital_soid = base_2.raw_hospital_soid
AND diarrhea.encounter_id = base_2.raw_encounter_id
AND diarrhea.diarr_diag_flag = '98175'
WHERE
(
(
(
emr_set.created_at >= base_2.visit_time
AND (
emr_set.created_at <= base_2.encounter_end_at 
OR base_2.encounter_end_at IS NULL
)
)
AND (
(
(
emr_set.emr_status IN ('390030406',
     '390030407')
AND emr_record_content.is_del = 0
AND COALESCE(emr_record_content.lake_del_flag,
     0) = 0
AND COALESCE(emr_record_content.modified_at,
     emr_record_content.created_at,
     emr_set.created_at) IS NOT NULL
AND emr_set.created_at IS NOT NULL
AND emr_set.is_del = 0
AND COALESCE(emr_set.lake_del_flag,
     0) = 0
)
AND base_2.scope_encounter_type = 'OUTP'
)
AND outp_emr_section.emr_section_name IN ('处理意见',
     '治疗计划',
     '医嘱内容',
     '处置意见',
     '诊疗计划',
     '诊疗意见',
     '处置治疗',
     '处置计划',
     '处方信息')
AND outp_emr_section.is_del = 0
AND COALESCE(outp_emr_section.lake_del_flag,
     0) = 0
AND COALESCE(outp_emr_section.modified_at,
     outp_emr_section.created_at,
     emr_set.created_at) IS NOT NULL
)
)
)
AND (
(
base_2.raw_person_id IS NOT NULL
AND base_2.visit_time IS NOT NULL
)
)
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_09_emr_phrases;
-- 09.01c 门诊标签证据
-- 各来源先按源医院和原始就诊键汇总后写入；补液与 ORS 共用医嘱和病历取数，分别保留判定条件。
-- 临时表：tmp_infect_qctag_outp_enc_09_flag_hits
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_09_flag_hits;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_09_flag_hits
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0),
DIARR_PATHPOS_FLAG smallint,
FLUID_THER_FLAG smallint,
ORS_USE_FLAG smallint,
HCV_ANTIVIRAL_THER_FLAG smallint,
ABX_SYSTEMIC_FLAG smallint
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_09_flag_hits
(
HOSPITAL_SOID,
ENCOUNTER_ID,
DIARR_PATHPOS_FLAG,
FLUID_THER_FLAG,
ORS_USE_FLAG,
HCV_ANTIVIRAL_THER_FLAG,
ABX_SYSTEMIC_FLAG
)
SELECT
result_fragment.hospital_soid AS hospital_soid,
result_fragment.encounter_id AS encounter_id,
1 AS diarr_pathpos_flag,
0 AS fluid_ther_flag,
0 AS ors_use_flag,
0 AS hcv_antiviral_ther_flag,
0 AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_outp_enc_09_path_fragments AS result_fragment
WHERE
(
(
TRIM(result_fragment.fragment) ~ '(霍乱|伤寒|副伤寒|沙门|志贺|痢疾杆菌|弯曲菌|耶尔森|艰难梭|艰难芽孢|产气荚膜|致泻大肠|致病性大肠|产毒性大肠|侵袭性大肠|出血性大肠|肠集聚性大肠|STEC|EPEC|ETEC|EIEC|EHEC|EAEC|副溶血性弧菌|气单胞菌|邻单胞菌|葡萄球菌肠毒素|蜡样芽孢|轮状病毒|诺如病毒|诺瓦克|札如病毒|星状病毒|肠道腺病毒|腺病毒40|腺病毒41|念珠菌|贾第|隐孢子|等孢|环孢子|微孢子|芽囊原虫|溶组织内阿米巴|痢疾阿米巴|小袋纤毛|肠道滴虫|肠道原虫|肠道寄生虫|腹泻病原|肠道病原)'
AND (
result_fragment.source_kind <> 'LIS'
OR TRIM(result_fragment.fragment) ~ '(检出|检测到|检测出|阳性|陽性|POSITIVE|DETECTED)'
)
AND NOT TRIM(result_fragment.fragment) ~ '(未检出|未检测到|未检测出|未见|未发现|未查见|未查到|阴性|陰性|待审核|待复核|待确认|可疑|无效|未完成|不能排除|疑似)'
AND NOT UPPER(TRIM(result_fragment.fragment)) ~ '(^|[^A-Z])(NEGATIVE|NOT[[:space:]]*DETECTED|NOT[[:space:]]+SEEN)([^A-Z]|$)'
AND NOT TRIM(result_fragment.fragment) ~ '(^|[：:（([:space:]])(污染|定植)([）)[:space:]]|$)|污染菌|定植菌|标本污染|判定为污染|考虑污染|提示污染|不能排除污染|[^非未无](污染|定植)$'
)
)
GROUP BY 1,
     2
UNION ALL
SELECT
order_detail.p_hospital_soid AS hospital_soid,
order_detail.p_encounter_id AS encounter_id,
0 AS diarr_pathpos_flag,
MAX(
CASE 
WHEN (
(
(
(
(
order_detail.p_prescribed_at >= base_2.visit_time
AND CONCAT_WS(
' ',
order_detail.d_cs_name,
order_detail.d_cli_order_item_content,
order_detail.d_advice
) ~* '(补液|口服补液|ORS|葡萄糖|氯化钠|林格|乳酸钠|碳酸氢钠|复方电解质|平衡盐|糖盐)'
AND (
order_detail.p_prescribed_at <= base_2.encounter_end_at
OR base_2.encounter_end_at IS NULL
)
AND NOT COALESCE(order_detail.d_advice,
     '') ~ '(宣教|计划|未实施|拒绝|未用|不用|不予|停用|普通饮水|溶媒|溶剂|载液|稀释|配药|冲管|封管|营养|输血)'
AND NOT COALESCE(order_detail.d_advice,
     '') ~ '(不|未|非|无需|无须|不需)(用于|作为|用作|以|予以|进行)?(预防脱水|防止脱水|防治脱水|纠正脱水|治疗脱水|补充水分|补充水电解质|纠正水电解质紊乱|纠正水电解质失衡)'
)
AND (
(
main.raw_hospital_soid = order_detail.p_hospital_soid
AND order_detail.p_cli_order_status IN (98438,
     98435,
     399303726,
     959856,
     399014726,
     98442)
AND order_detail.p_prescribed_at IS NOT NULL
AND (
order_detail.d_encounter_id = order_detail.p_encounter_id
OR order_detail.d_encounter_id IS NULL
)
AND order_detail.d_is_del = 0
AND COALESCE(order_detail.d_lake_del_flag,
     0) = 0
AND order_detail.p_is_del = 0
AND COALESCE(order_detail.p_lake_del_flag,
     0) = 0
AND outpatient_encounter.is_del = 0
)
AND base_2.scope_encounter_type = 'OUTP'
)
)
AND (
order_detail.d_cli_order_id = order_detail.p_cli_order_id
AND order_detail.d_hospital_soid = order_detail.p_hospital_soid
)
)
)
AND (
(
base_2.raw_person_id IS NOT NULL
AND base_2.visit_time IS NOT NULL
)
)
) 
THEN 1 
ELSE 0 
END) AS fluid_ther_flag,
MAX(
CASE 
WHEN (
(
(
(
(
order_detail.p_prescribed_at >= base_2.visit_time
AND CONCAT_WS(
' ',
order_detail.d_cs_name,
order_detail.d_cli_order_item_content,
order_detail.d_advice
) ~* '(ORS|口服补液盐)'
AND (
order_detail.p_prescribed_at <= base_2.encounter_end_at
OR base_2.encounter_end_at IS NULL
)
AND NOT COALESCE(order_detail.d_advice,
     '') ~ '(宣教|计划|未实施|拒绝|未用|不用|不予|停用|普通饮水|溶媒|溶剂|载液|稀释|配药|冲管|封管|营养|输血)'
AND NOT COALESCE(order_detail.d_advice,
     '') ~ '(不|未|非|无需|无须|不需)(用于|作为|用作|以|予以|进行)?(预防脱水|防止脱水|防治脱水|纠正脱水|治疗脱水|补充水分|补充水电解质|纠正水电解质紊乱|纠正水电解质失衡)'
)
AND (
(
COALESCE(drug_order.dosage_route_code,
     order_detail.p_dosage_route_code) IN (
'142435',
'951865',
'399201991',
'142447',
'951873',
'142460',
'973462',
'399585753',
'399585754'
)
AND main.raw_hospital_soid = order_detail.p_hospital_soid
AND order_detail.p_cli_order_status IN (98438,
     98435,
     399303726,
     959856,
     399014726,
     98442)
AND order_detail.p_prescribed_at IS NOT NULL
AND (
order_detail.d_encounter_id = order_detail.p_encounter_id
OR order_detail.d_encounter_id IS NULL
)
AND order_detail.d_is_del = 0
AND COALESCE(order_detail.d_lake_del_flag,
     0) = 0
AND order_detail.p_is_del = 0
AND COALESCE(order_detail.p_lake_del_flag,
     0) = 0
AND outpatient_encounter.is_del = 0
)
AND base_2.scope_encounter_type = 'OUTP'
)
)
AND (
order_detail.d_cli_order_id = order_detail.p_cli_order_id
AND order_detail.d_hospital_soid = order_detail.p_hospital_soid
)
)
)
AND (
(
base_2.raw_person_id IS NOT NULL
AND base_2.visit_time IS NOT NULL
)
)
) 
THEN 1 
ELSE 0 
END) AS ors_use_flag,
0 AS hcv_antiviral_ther_flag,
0 AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_outp_enc_03_order_source AS order_detail
ON main.raw_hospital_soid = order_detail.p_hospital_soid
AND main.raw_encounter_id = order_detail.p_encounter_id
INNER JOIN tmp.tmp_infect_qctag_outp_enc_01_base AS base_2
ON base_2.raw_hospital_soid = order_detail.p_hospital_soid
AND base_2.raw_encounter_id = order_detail.p_encounter_id
INNER JOIN ods_win60.outpatient_encounter AS outpatient_encounter
ON order_detail.p_encounter_id = outpatient_encounter.encounter_id
AND order_detail.p_hospital_soid = outpatient_encounter.hospital_soid
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_03_drug_route AS drug_order
ON drug_order.cli_order_id = order_detail.p_cli_order_id
AND drug_order.hospital_soid = order_detail.p_hospital_soid
AND drug_order.is_del = 0
AND drug_order.lake_del_flag_normalized = 0
INNER JOIN tmp.tmp_infect_qctag_outp_enc_02_diagnosis AS diarrhea
ON diarrhea.hospital_soid = base_2.raw_hospital_soid
AND diarrhea.encounter_id = base_2.raw_encounter_id
AND diarrhea.diarr_diag_flag = '98175'
GROUP BY 1,
     2
UNION ALL
SELECT
hospital_soid AS hospital_soid,
encounter_id AS encounter_id,
0 AS diarr_pathpos_flag,
MAX(
CASE 
WHEN (
NOT phrase ~ '(米汤[样状]便|既往|入院前|来院前|居家|未饮|未服|拒服|未用|禁用|未能|没有|拒绝|停止|禁止|宣教|指导|教会|考虑|必要时|如果|普通饮食|普通饮水)'
AND phrase ~ '(口服补液盐|ORS|米汤加盐|盐糖水|糖盐水|糖盐液|补液|自制口服补液液|自制口服补液溶液|氯化钠|葡萄糖|复方电解质|平衡盐|林格)'
AND NOT phrase ~ ('(仅|单纯|只)(作|供|为|用于|作为|用作)?[^。；' || CHR(59) || '\r\n，,
    ]*(溶媒|溶剂|载液|稀释|配药|冲管|封管|营养|输血)')
AND NOT phrase ~ '(不|未|非|无需|无须|不需)(用于|作为|用作|以|予以|进行)?(预防脱水|防止脱水|防治脱水|纠正脱水|治疗脱水|补充水分|补充水电解质|纠正水电解质紊乱|纠正水电解质失衡)'
AND (
phrase ~ '(口服补液盐|ORS|补液)'
OR phrase ~ '(预防脱水|防止脱水|防治脱水|纠正脱水|治疗脱水|补充水分|补充水电解质|纠正水电解质紊乱|纠正水电解质失衡)'
)
) 
THEN 1 
ELSE 0 
END) AS fluid_ther_flag,
MAX(
CASE 
WHEN (
NOT phrase ~ '(米汤[样状]便|既往|入院前|来院前|居家|未饮|未服|拒服|未用|禁用|未能|没有|拒绝|停止|禁止|宣教|指导|教会|考虑|必要时|如果|普通饮食|普通饮水)'
AND REGEXP_REPLACE(UPPER(phrase),
     '(口服补液盐溶液|口服补液盐散|口服补液盐|ORS[ⅢⅡⅠI0-9]*)',
     '',
     'g') ~ '(口服|鼻饲|经.{0,
    2}胃管|经.{0,
    2}胃肠)'
AND NOT phrase ~ '(未|不|无|非|禁|禁止)(经)?(口服|鼻饲|胃管|胃肠)'
AND phrase ~ '(口服补液盐|ORS|口服补液盐散|口服补液盐溶液)'
AND NOT phrase ~ ('(仅|单纯|只)(作|供|为|用于|作为|用作)?[^。；' || CHR(59) || '\r\n，,
    ]*(溶媒|溶剂|载液|稀释|配药|冲管|封管|营养|输血)')
AND NOT phrase ~ '(不|未|非|无需|无须|不需)(用于|作为|用作|以|予以|进行)?(预防脱水|防止脱水|防治脱水|纠正脱水|治疗脱水|补充水分|补充水电解质|纠正水电解质紊乱|纠正水电解质失衡)'
) 
THEN 1 
ELSE 0 
END) AS ors_use_flag,
0 AS hcv_antiviral_ther_flag,
0 AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_outp_enc_09_emr_phrases
GROUP BY 1,
     2
UNION ALL
SELECT
hospital_soid AS hospital_soid,
encounter_id AS encounter_id,
0 AS diarr_pathpos_flag,
0 AS fluid_ther_flag,
0 AS ors_use_flag,
1 AS hcv_antiviral_ther_flag,
0 AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_outp_enc_08_hcv_drug_qualifying_therapy
GROUP BY 1,
     2
UNION ALL
SELECT
base_2.raw_hospital_soid AS hospital_soid,
base_2.raw_encounter_id AS encounter_id,
0 AS diarr_pathpos_flag,
0 AS fluid_ther_flag,
0 AS ors_use_flag,
0 AS hcv_antiviral_ther_flag,
1 AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_outp_enc_main AS main
INNER JOIN tmp.tmp_infect_qctag_outp_enc_01_base AS base_2
ON main.raw_hospital_soid = base_2.raw_hospital_soid
AND main.raw_encounter_id = base_2.raw_encounter_id
INNER JOIN tmp.tmp_infect_qctag_outp_enc_03_order_source AS order_detail
ON order_detail.p_hospital_soid = base_2.raw_hospital_soid
AND order_detail.p_encounter_id = base_2.raw_encounter_id
INNER JOIN ods_win60.medicine AS medicine
ON medicine.hospital_soid = order_detail.d_hospital_soid
AND medicine.cs_id = order_detail.d_cs_id
INNER JOIN ods_win60.medicine_detail AS detail
ON detail.hospital_soid = medicine.hospital_soid
AND detail.medicine_id = medicine.medicine_id
WHERE
(
(
(
(
(
(
base_2.scope_encounter_type = 'OUTP'
AND order_detail.p_cli_order_status IN (98438,
     98435,
     399303726,
     959856,
     399014726,
     98442)
AND order_detail.p_prescribed_at >= base_2.visit_time
AND order_detail.p_prescribed_at IS NOT NULL
)
AND order_detail.p_is_del = 0
AND COALESCE(order_detail.p_lake_del_flag,
     0) = 0
)
AND order_detail.d_is_del = 0
AND COALESCE(order_detail.d_lake_del_flag,
     0) = 0
AND COALESCE(order_detail.d_cs_name,
     '') NOT LIKE '%皮试%'
AND (
order_detail.d_encounter_id IS NULL
OR order_detail.d_encounter_id = order_detail.p_encounter_id
)
)
AND (
order_detail.d_hospital_soid = order_detail.p_hospital_soid
AND order_detail.d_cli_order_id = order_detail.p_cli_order_id
)
)
)
)
AND (
base_2.raw_person_id IS NOT NULL
AND base_2.visit_time IS NOT NULL
)
AND (
(
(
medicine.is_del = 0
AND COALESCE(medicine.lake_del_flag,
     0) = 0
AND detail.antibactrl_level_code IN (138399,
     138400,
     138401,
     399632529,
     399632530)
)
AND detail.is_del = 0
AND COALESCE(detail.lake_del_flag,
     0) = 0
)
)
GROUP BY 1,
     2
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_09_flag_hits;
-- 09.01d 门诊标签汇总
-- 各来源按源医院和原始就诊键汇总；重复医嘱、检验、病历或疗程只标记一次。
-- 临时表：tmp_infect_qctag_outp_enc_09_flags
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_09_flags;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_09_flags
(
HOSPITAL_SOID numeric(19,
    0),
ENCOUNTER_ID numeric(19,
    0),
DIARR_PATHPOS_FLAG varchar(8),
FLUID_THER_FLAG varchar(8),
ORS_USE_FLAG varchar(8),
HCV_ANTIVIRAL_THER_FLAG varchar(8),
ABX_SYSTEMIC_FLAG varchar(8)
)
DISTRIBUTED BY (hospital_soid,
    encounter_id);
INSERT INTO tmp.tmp_infect_qctag_outp_enc_09_flags
(
HOSPITAL_SOID,
ENCOUNTER_ID,
DIARR_PATHPOS_FLAG,
FLUID_THER_FLAG,
ORS_USE_FLAG,
HCV_ANTIVIRAL_THER_FLAG,
ABX_SYSTEMIC_FLAG
)
SELECT
hits.hospital_soid,
hits.encounter_id,
CASE 
WHEN MAX(hits.diarr_pathpos_flag) = 1 
THEN '98175' 
ELSE '98176' 
END AS diarr_pathpos_flag,
CASE 
WHEN MAX(hits.fluid_ther_flag) = 1 
THEN '98175' 
ELSE '98176' 
END AS fluid_ther_flag,
CASE 
WHEN MAX(hits.ors_use_flag) = 1 
THEN '98175' 
ELSE '98176' 
END AS ors_use_flag,
CASE 
WHEN MAX(hits.hcv_antiviral_ther_flag) = 1 
THEN '98175' 
ELSE '98176' 
END AS hcv_antiviral_ther_flag,
CASE 
WHEN MAX(hits.abx_systemic_flag) = 1 
THEN '98175' 
ELSE '98176' 
END AS abx_systemic_flag
FROM tmp.tmp_infect_qctag_outp_enc_09_flag_hits AS hits
GROUP BY hits.hospital_soid,
     hits.encounter_id
;
ANALYZE tmp.tmp_infect_qctag_outp_enc_09_flags;
-- 09.01 最终结果
-- 取数与判定：按原正式列顺序组合本批基础字段及标签；未命中标志沿原合同处理。
-- 输出与用途：后续在同一事务内清退本批旧键并写入，正式表和字段不变。
-- 临时表：tmp_infect_qctag_outp_enc_99_final
-- 补液：共用本次腹泻范围；医嘱与病历两路取证，病历允许符合条件的治疗计划等指定章节，不套入住院的实际给予叙述要求。
-- 补液排除：仍按本项规则排除否定、拒用、仅作载液或冲管等内容，不以章节名含“计划”直接排除。
-- ORS：医嘱保留九码口服/肠内途径；病历核给药途径及否定，不将该门槛套给补液分母。
-- 抗菌药：按有效医嘱及抗菌分类判定；住院流感治疗用途另按原三码，门诊不追加该限制。
-- 病原：LIS及微生物结果按片段匹配病原与阳性，排除未检出、污染、定植和无关感染。
-- HCV：RNA完成与阳性分开；首次抗体阳性核同院必要历史，身份缺失保持NULL。
-- HCV治疗：完整复方或满足时间重叠的联合组分；单个组分不代替完整方案。
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_outp_enc_99_final;
CREATE TABLE tmp.tmp_infect_qctag_outp_enc_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
VISIT_TIME timestamp,
STAT_DATE date,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
MAIN_DX_CODE varchar(64),
MAIN_DX_NO varchar(64),
MAIN_DX_NAME varchar(256),
FLU_DIAG_FLAG varchar(8),
FLU_ANTIVIRAL_DRUG_FLAG varchar(8),
FLU_ANTIVIRAL_PREPATHPOS_FLAG varchar(8),
DIARR_DIAG_FLAG varchar(8),
DIARR_PATHPOS_FLAG varchar(8),
FLUID_THER_FLAG varchar(8),
ORS_USE_FLAG varchar(8),
HCV_DIAG_FLAG varchar(8),
HCV_AB_FIRST_POS_FLAG varchar(8),
HCV_RNA_TEST_FLAG varchar(8),
HCV_RNA_POS_FLAG varchar(8),
HCV_ANTIVIRAL_THER_FLAG varchar(8),
ABX_SYSTEMIC_FLAG varchar(8),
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
INSERT INTO tmp.tmp_infect_qctag_outp_enc_99_final
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
VISIT_TIME,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
MAIN_DX_CODE,
MAIN_DX_NO,
MAIN_DX_NAME,
FLU_DIAG_FLAG,
FLU_ANTIVIRAL_DRUG_FLAG,
FLU_ANTIVIRAL_PREPATHPOS_FLAG,
DIARR_DIAG_FLAG,
DIARR_PATHPOS_FLAG,
FLUID_THER_FLAG,
ORS_USE_FLAG,
HCV_DIAG_FLAG,
HCV_AB_FIRST_POS_FLAG,
HCV_RNA_TEST_FLAG,
HCV_RNA_POS_FLAG,
HCV_ANTIVIRAL_THER_FLAG,
ABX_SYSTEMIC_FLAG,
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
base.encounter_id AS encounter_id,
base.encounter_type_code AS encounter_type_code,
base.encounter_type_no AS encounter_type_no,
base.encounter_type_name AS encounter_type_name,
base.person_id AS person_id,
base.full_name AS full_name,
base.birth_date AS birth_date,
base.visit_time AS visit_time,
base.stat_date AS stat_date,
base.dept_id AS dept_id,
base.dept_no AS dept_no,
base.dept_name AS dept_name,
diagnosis.main_dx_code AS main_dx_code,
diagnosis.main_dx_no AS main_dx_no,
diagnosis.main_dx_name AS main_dx_name,
COALESCE(diagnosis.flu_diag_flag,
     '98176') AS flu_diag_flag,
COALESCE(av.drug_flag,
     '98176') AS flu_antiviral_drug_flag,
COALESCE(av.prepathpos_flag,
     '98176') AS flu_antiviral_prepathpos_flag,
COALESCE(diagnosis.diarr_diag_flag,
     '98176') AS diarr_diag_flag,
COALESCE(flags.diarr_pathpos_flag,
     '98176') AS diarr_pathpos_flag,
COALESCE(flags.fluid_ther_flag,
     '98176') AS fluid_ther_flag,
COALESCE(flags.ors_use_flag,
     '98176') AS ors_use_flag,
COALESCE(diagnosis.hcv_diag_flag,
     '98176') AS hcv_diag_flag,
CASE 
WHEN hcv.encounter_id IS NULL 
THEN '98176' 
ELSE hcv.hcv_ab_first_pos_flag 
END AS hcv_ab_first_pos_flag,
COALESCE(hcv.hcv_rna_test_flag,
     '98176') AS hcv_rna_test_flag,
COALESCE(hcv.hcv_rna_pos_flag,
     '98176') AS hcv_rna_pos_flag,
COALESCE(flags.hcv_antiviral_ther_flag,
     '98176') AS hcv_antiviral_ther_flag,
COALESCE(flags.abx_systemic_flag,
     '98176') AS abx_systemic_flag,
base.current_status AS current_status,
base.hospital_area_id AS hospital_area_id,
base.hospital_area_no AS hospital_area_no,
base.hosp_scope_soid AS hosp_scope_soid,
base.hospital_soid AS hospital_soid,
base.sys_soid AS sys_soid,
base.is_del AS is_del,
base.created_at AS created_at,
base.modified_at AS modified_at,
base.sys_data_source AS sys_data_source,
base.is_sync AS is_sync,
base.local_created_at AS local_created_at,
base.local_modified_at AS local_modified_at,
base.source_table_created_at AS source_table_created_at,
base.local_table_created_at AS local_table_created_at
FROM
tmp.tmp_infect_qctag_outp_enc_01_base AS base
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_02_diagnosis AS diagnosis
ON diagnosis.hospital_soid = base.raw_hospital_soid
AND diagnosis.encounter_id = base.raw_encounter_id
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_03_first_order AS av
ON av.hospital_soid = base.raw_hospital_soid
AND av.encounter_id = base.raw_encounter_id
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_07_hcv_flags AS hcv
ON hcv.hospital_soid = base.raw_hospital_soid
AND hcv.encounter_id = base.raw_encounter_id
LEFT JOIN tmp.tmp_infect_qctag_outp_enc_09_flags AS flags
ON flags.hospital_soid = base.raw_hospital_soid
AND flags.encounter_id = base.raw_encounter_id
;
-- 写入前核验：同一正式键若来自多个源医院，拒绝本事务，避免清退其他医院结果。
CREATE UNIQUE INDEX idx_outp_ownership ON tmp.tmp_infect_qctag_outp_enc_00_key_ownership (encounter_id_text,
    hosp_scope_soid);
-- ============================================================
-- 10 清退与写入
-- 清退范围：本批受影响就诊/患者的原机构、系统及业务键；人员作业重建昨日快照。
-- 写入结果：按原正式列顺序写入；清退、插入与键检查在同一事务内提交。
-- ============================================================
DELETE 
FROM public.infect_qctag_outp_enc target USING tmp.tmp_infect_qctag_outp_enc_main scope 
WHERE target.sys_soid='WIN60' 
AND target.encounter_id=scope.encounter_id_text 
AND target.hosp_scope_soid=scope.hosp_scope_soid;
INSERT INTO public.infect_qctag_outp_enc
(
ENCOUNTER_ID,
     -- 就诊标识
ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
PERSON_ID,
     -- 患者信息标识
FULL_NAME,
     -- 姓名
BIRTH_DATE,
     -- 出生日期
VISIT_TIME,
     -- 就诊时间
STAT_DATE,
     -- 统计日期（门诊就诊日）
DEPT_ID,
     -- 科室标识
DEPT_NO,
     -- 科室编号
DEPT_NAME,
     -- 科室名称
MAIN_DX_CODE,
     -- 主要诊断代码
MAIN_DX_NO,
     -- 主要诊断编号
MAIN_DX_NAME,
     -- 主要诊断名称
FLU_DIAG_FLAG,
     -- 流感诊断标志
FLU_ANTIVIRAL_DRUG_FLAG,
     -- 使用抗流感病毒药物标志
FLU_ANTIVIRAL_PREPATHPOS_FLAG,
     -- 抗流感病毒药物使用前病原学诊断阳性标志
DIARR_DIAG_FLAG,
     -- 感染性腹泻诊断标志
DIARR_PATHPOS_FLAG,
     -- 感染性腹泻病原学诊断阳性标志
FLUID_THER_FLAG,
     -- 行补液治疗标志（普通补液不限定ORS途径）
ORS_USE_FLAG,
     -- 口服补液盐使用标志（按本项途径及文书规则）
HCV_DIAG_FLAG,
     -- 丙肝诊断标志
HCV_AB_FIRST_POS_FLAG,
     -- 首次HCV抗体阳性标志（沿现有患者映射；身份不明为NULL）
HCV_RNA_TEST_FLAG,
     -- 本次就诊HCV-RNA检测完成标志（阴性也算完成）
HCV_RNA_POS_FLAG,
     -- HCV-RNA阳性标志
HCV_ANTIVIRAL_THER_FLAG,
     -- 本次完整抗病毒方案有效开嘱标志（不代表实际给药或完成疗程）
ABX_SYSTEMIC_FLAG,
     -- 全身抗菌药物使用标志（按本项有效医嘱条件）
CURRENT_STATUS,
     -- 当前记录状态
HOSPITAL_AREA_ID,
     -- 院区标识
HOSPITAL_AREA_NO,
     -- 院区编号
HOSP_SCOPE_SOID,
     -- 医疗机构SOID（源机构码映射org.id，缺失回退1）
HOSPITAL_SOID,
     -- 院区SOID（源院区码映射hos.id）
SYS_SOID,
     -- 系统SOID
IS_DEL,
     -- 逻辑删除
CREATED_AT,
     -- 创建时间
MODIFIED_AT,
     -- 最后修改时间
SYS_DATA_SOURCE,
     -- 系统数据来源
IS_SYNC,
     -- 同步标志
LOCAL_CREATED_AT,
     -- 本地创建时间
LOCAL_MODIFIED_AT,
     -- 本地修改时间
SOURCE_TABLE_CREATED_AT,
     -- 源端审计时间（主就诊表lake_modified_at）
LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
final.encounter_id AS encounter_id,
final.encounter_type_code AS encounter_type_code,
final.encounter_type_no AS encounter_type_no,
final.encounter_type_name AS encounter_type_name,
final.person_id AS person_id,
final.full_name AS full_name,
final.birth_date AS birth_date,
final.visit_time AS visit_time,
final.stat_date AS stat_date,
final.dept_id AS dept_id,
final.dept_no AS dept_no,
final.dept_name AS dept_name,
final.main_dx_code AS main_dx_code,
final.main_dx_no AS main_dx_no,
final.main_dx_name AS main_dx_name,
final.flu_diag_flag AS flu_diag_flag,
final.flu_antiviral_drug_flag AS flu_antiviral_drug_flag,
final.flu_antiviral_prepathpos_flag AS flu_antiviral_prepathpos_flag,
final.diarr_diag_flag AS diarr_diag_flag,
final.diarr_pathpos_flag AS diarr_pathpos_flag,
final.fluid_ther_flag AS fluid_ther_flag,
final.ors_use_flag AS ors_use_flag,
final.hcv_diag_flag AS hcv_diag_flag,
final.hcv_ab_first_pos_flag AS hcv_ab_first_pos_flag,
final.hcv_rna_test_flag AS hcv_rna_test_flag,
final.hcv_rna_pos_flag AS hcv_rna_pos_flag,
final.hcv_antiviral_ther_flag AS hcv_antiviral_ther_flag,
final.abx_systemic_flag AS abx_systemic_flag,
final.current_status AS current_status,
final.hospital_area_id AS hospital_area_id,
final.hospital_area_no AS hospital_area_no,
final.hosp_scope_soid AS hosp_scope_soid,
final.hospital_soid AS hospital_soid,
final.sys_soid AS sys_soid,
final.is_del AS is_del,
final.created_at AS created_at,
final.modified_at AS modified_at,
final.sys_data_source AS sys_data_source,
final.is_sync AS is_sync,
final.local_created_at AS local_created_at,
final.local_modified_at AS local_modified_at,
final.source_table_created_at AS source_table_created_at,
final.local_table_created_at AS local_table_created_at
FROM
tmp.tmp_infect_qctag_outp_enc_99_final AS final
;
COMMIT;
```

