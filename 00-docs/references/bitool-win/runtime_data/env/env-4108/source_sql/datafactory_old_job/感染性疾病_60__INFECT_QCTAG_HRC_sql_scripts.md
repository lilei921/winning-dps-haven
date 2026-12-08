# 作业: 感染性疾病_60 - SQL脚本

共 1 个子作业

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

