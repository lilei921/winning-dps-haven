# 作业: 医院感染专业质控_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job498994913972054018 - HAI_QCTAG_HHM_CHECK_60)

目标表：PUBLIC.HAI_QCTAG_HHM_CHECK


```sql
-- ============================================================================
-- HAI_QCTAG_HHM_CHECK · 院感专项_手卫生调查记录（HDW 抽取脚本 · 60 版）
-- 口径基线：医院感染管理.xlsx ODS_SQL 列
--   04 RATE_INF_ICS_MON_ITM_HH_ACT 手卫生依从率
--   05 INF_ICS_MON_ITM_CNT_HH_ACT  实际执行手卫生时机数（分子）
--   06 INF_ICS_MON_ITM_CNT_HH      应执行手卫生时机数（分母）
-- 源表：ods_yg.hhm_check_info（手卫生直接观察记录）
--       ods_yg.sys_infect_business_config（业务配置 0196：手卫生时机口径开关）
--       ods_yg.sys_org_info（ICU / NICU 重点科室判定）
-- 结构：main → 00_cfg → 01_chk → 02_keydept → 03_flag → 99_final → DELETE + INSERT
-- ----------------------------------------------------------------------------
-- 口径要点（对齐 ODS_SQL）：
--   分母 = 已提交（state=1）观察记录的全部时机，按 DATA_CODE 计数
--   分子 = 其中实际执行的时机：measure_code 非 0025-004（未执行），
--          且配置 0196=1 时 0025-003（未洗手/只戴手套）亦计为未执行
--   故 HH_OBSERVE_FLAG 承接「手卫生观察标志」，HH_EXECUTE_FLAG 承接「实际执行手卫生标志」
-- ============================================================================
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_hhm_check_main;
CREATE TABLE tmp.tmp_hai_qctag_hhm_check_main
(
hh_check_id INTEGER
);
INSERT INTO tmp.tmp_hai_qctag_hhm_check_main
(
hh_check_id
)
SELECT DISTINCT
h.id AS hh_check_id
FROM ods_yg.hhm_check_info h
WHERE h.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(h.lake_del_flag,
     0) = 0
;
-- ----------------------------------------------------------------------------
-- 00 业务配置：0196 手卫生时机口径开关（1 = 0025-003 计为未执行）
--   现场原始取值逻辑（院感系统 dbo.fun_get_config('0196')，2026-11-26 现场库实测）：
--     
SELECT A.HOSPITAL_SOID,
     A.PARAMS_CODE,
--            
CASE 
WHEN ISNULL(B.HOSPITAL_SOID,
    '')<>'' 
THEN B.PARAMS_VALUE
--                 
ELSE A.PARAMS_VALUE 
END AS PARAMS_VALUE
--     
FROM (
SELECT C.HOSPITAL_SOID,
     A.PARAMS_CODE,
     A.PARAMS_VALUE
--           
FROM SYS_CONFIG A CROSS 
JOIN SYS_HOSPITAL C
--           
WHERE A.PARAMS_CODE='0196' 
AND C.HAS_USED=1 
AND C.HOSPITAL_TYPE=1) A
--     
LEFT JOIN SYS_CONFIG_FOR_HOSPITAL B
--            ON A.PARAMS_CODE=B.PARAMS_CODE 
AND A.HOSPITAL_SOID=B.HOSPITAL_SOID
--     → 现场返回 PARAMS_VALUE = 0（HOSPITAL_SOID 993995）
--   ODS 层对应表 ods_yg.sys_infect_business_config，映射关系与坑（TFS 266408 问题3）：
--     · PARAMS_CODE 落在 type_code 列（现场实测 code 列全为空串），故 code / type_code 双列匹配
--     · PARAMS_VALUE 取值列现场未书面确认，按 name → extend_first → extend_second 依次取
--       「恰好等于 0 或 1」的那一列，避免把名称/备注当值
--     · 取不到（无配置行 / ODS 缺行）时兜底 '0'，与现场当前值一致，且保证本表恒 1 行
--       （03_flag 与 00_cfg 是 CROSS 
JOIN，空表会让整任务 0 行）
--   ⚠ 现场值 = 0 → 0025-003（只戴手套/未洗手）视为「已执行」，
--     与修复前脚本的默认 '0' 行为完全一致，故本次修复不改变 04/05 的数值；
--     仅保证「现场把 0196 改成 1」时脚本能跟随生效。
--   ⚠ 现场配置有医院级覆盖表 SYS_CONFIG_FOR_HOSPITAL，ODS 层无对应表，
--     当前单医院场景（全表值 0）不影响；多医院接入时需补该表的抽取。
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_hhm_check_00_cfg;
CREATE TABLE tmp.tmp_hai_qctag_hhm_check_00_cfg
(
cfg_0196 VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_hhm_check_00_cfg
(
cfg_0196
)
SELECT
CAST(COALESCE(MAX(t.cfg_val),
     '0') AS VARCHAR(8)) AS cfg_0196
FROM (
SELECT
CASE
WHEN TRIM(COALESCE(c.name,
     '')) IN ('0',
     '1') 
THEN TRIM(c.name)
WHEN TRIM(COALESCE(c.extend_first,
     '')) IN ('0',
     '1') 
THEN TRIM(c.extend_first)
WHEN TRIM(COALESCE(c.extend_second,
     '')) IN ('0',
     '1') 
THEN TRIM(c.extend_second)
END AS cfg_val
FROM ods_yg.sys_infect_business_config c
WHERE (TRIM(COALESCE(c.code,
     '')) = '0196' 
OR TRIM(COALESCE(c.type_code,
     '')) = '0196')
AND COALESCE(c.lake_del_flag,
     0) = 0
) t
;
-- ----------------------------------------------------------------------------
-- 01 观察记录明细
--    check_time 为 date 类型，与 RECORD_AT 同值
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_hhm_check_01_chk;
CREATE TABLE tmp.tmp_hai_qctag_hhm_check_01_chk
(
hh_check_id VARCHAR(64),
hh_check_no VARCHAR(64),
object_dept_code VARCHAR(64),
object_dept_name VARCHAR(128),
check_time TIMESTAMP,
profession_name VARCHAR(64),
indication_code VARCHAR(256),
indication_name VARCHAR(256),
measure_code VARCHAR(256),
measure_name VARCHAR(256),
result INTEGER,
has_question INTEGER,
answer INTEGER,
state INTEGER,
hospital_soid VARCHAR(64),
hospital_area_id VARCHAR(64),
lake_modified_at TIMESTAMP
);
INSERT INTO tmp.tmp_hai_qctag_hhm_check_01_chk
(
hh_check_id,
hh_check_no,
object_dept_code,
object_dept_name,
check_time,
profession_name,
indication_code,
indication_name,
measure_code,
measure_name,
result,
has_question,
answer,
state,
hospital_soid,
hospital_area_id,
lake_modified_at
)
SELECT
CAST(h.id AS VARCHAR(64)) AS hh_check_id,
CAST(h.data_code AS VARCHAR(64)) AS hh_check_no,
CAST(h.object_dept_code AS VARCHAR(64)) AS object_dept_code,
CAST(h.object_dept_name AS VARCHAR(128)) AS object_dept_name,
CAST(h.check_time AS TIMESTAMP) AS check_time,
CAST(h.profession_name AS VARCHAR(64)) AS profession_name,
CAST(h.indication_code AS VARCHAR(256)) AS indication_code,
CAST(h.indication_name AS VARCHAR(256)) AS indication_name,
CAST(h.measure_code AS VARCHAR(256)) AS measure_code,
CAST(h.measure_name AS VARCHAR(256)) AS measure_name,
h.result AS result,
h.has_question AS has_question,
h.answer AS answer,
h.state AS state,
CAST(h.hospital_soid AS VARCHAR(64)) AS hospital_soid,
CAST(h.branch_id AS VARCHAR(64)) AS hospital_area_id,
h.lake_modified_at AS lake_modified_at
FROM tmp.tmp_hai_qctag_hhm_check_main m
INNER JOIN ods_yg.hhm_check_info h
ON h.id = m.hh_check_id
WHERE COALESCE(h.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_hai_hhm_check_01_chk ON tmp.tmp_hai_qctag_hhm_check_01_chk (hh_check_id);
-- ----------------------------------------------------------------------------
-- 02 重点科室标志：ICU / NICU，或科室名称含「手术室」
--    门禁要求引用 ODS 的临时表必须由 main 驱动，故此处从 main 直接回溯观察记录
--    【2026-11-16 修复】原 
GROUP BY 带 o.icu_flag / o.nicu_flag，sys_org_info 同一 code
--    有多条有效行时（未过滤 has_delete）产出多行，使本表按 object_dept_code 不唯一，
--    下游 03/99 段 
LEFT JOIN 时放大整表行数（同 HAI_HHM_CHECK_ID 双行）。
--    改为：① 关联条件补 has_delete 过滤（同 PAT_REC 对 sys_org_info 的写法）；
--          ② 
GROUP BY 收敛到 object_dept_code 单键，科室名与 ICU/NICU 标志用 MAX 聚合。
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_hhm_check_02_keydept;
CREATE TABLE tmp.tmp_hai_qctag_hhm_check_02_keydept
(
object_dept_code VARCHAR(64),
key_dept_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_hhm_check_02_keydept
(
object_dept_code,
key_dept_flag
)
SELECT
CAST(h.object_dept_code AS VARCHAR(64)) AS object_dept_code,
CAST(
CASE
WHEN MAX(COALESCE(o.icu_flag,
     0)) = 1
OR MAX(COALESCE(o.nicu_flag,
     0)) = 1
OR MAX(
CASE 
WHEN h.object_dept_name LIKE '%手术室%' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS key_dept_flag
FROM tmp.tmp_hai_qctag_hhm_check_main m
INNER JOIN ods_yg.hhm_check_info h
ON h.id = m.hh_check_id
LEFT JOIN ods_yg.sys_org_info o
ON h.object_dept_code = o.code
AND COALESCE(o.has_delete,
     0) = 0
WHERE COALESCE(h.lake_del_flag,
     0) = 0
GROUP BY h.object_dept_code
;
CREATE INDEX idx_hai_hhm_check_02_keydept ON tmp.tmp_hai_qctag_hhm_check_02_keydept (object_dept_code);
-- ----------------------------------------------------------------------------
-- 03 标志汇总（一记录一行）
--    HH_OBSERVE_FLAG : 手卫生观察标志 → state = 1（观察表已提交）
--    HH_EXECUTE_FLAG : 实际执行手卫生标志 → 承担该时机且未被判未执行
--    HH_CORRECT_FLAG : 执行且结果正确（result = 1）
--    SURVEY_*_FLAG   : 调查执行 / 通过（问卷问题 / 回答）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_hhm_check_03_flag;
CREATE TABLE tmp.tmp_hai_qctag_hhm_check_03_flag
(
hh_check_id VARCHAR(64),
profession_no VARCHAR(64),
indication_no VARCHAR(64),
measure_no VARCHAR(64),
question_flag VARCHAR(8),
answer_flag VARCHAR(8),
hh_observe_flag VARCHAR(8),
hh_execute_flag VARCHAR(8),
hh_correct_flag VARCHAR(8),
survey_execute_flag VARCHAR(8),
survey_pass_flag VARCHAR(8),
current_status VARCHAR(64)
);
INSERT INTO tmp.tmp_hai_qctag_hhm_check_03_flag
(
hh_check_id,
profession_no,
indication_no,
measure_no,
question_flag,
answer_flag,
hh_observe_flag,
hh_execute_flag,
hh_correct_flag,
survey_execute_flag,
survey_pass_flag,
current_status
)
SELECT
c.hh_check_id AS hh_check_id,
CAST(
CASE c.profession_name
WHEN '医生' 
THEN '01'
WHEN '护士' 
THEN '02'
WHEN '技师' 
THEN '03'
WHEN '保洁' 
THEN '04'
WHEN '护工' 
THEN '05'
ELSE '09'
END AS VARCHAR(64)
) AS profession_no,
CAST(
CASE c.indication_code
WHEN '0024-001' 
THEN '01'
WHEN '0024-002' 
THEN '02'
WHEN '0024-003' 
THEN '03'
WHEN '0024-004' 
THEN '04'
WHEN '0024-005' 
THEN '05'
ELSE '09'
END AS VARCHAR(64)
) AS indication_no,
CAST(
CASE c.measure_code
WHEN '0025-001' 
THEN '02'
WHEN '0025-002' 
THEN '01'
WHEN '0025-003' 
THEN '02'
WHEN '0025-004' 
THEN '03'
ELSE '09'
END AS VARCHAR(64)
) AS measure_no,
CAST(
CASE 
WHEN c.has_question = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS question_flag,
CAST(
CASE 
WHEN c.answer = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS answer_flag,
CAST(
CASE 
WHEN c.state = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hh_observe_flag,
CAST(
CASE
WHEN c.state = 1
AND c.measure_code <> '0025-004'
AND NOT (cfg.cfg_0196 = '1' 
AND c.measure_code = '0025-003')
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS hh_execute_flag,
CAST(
CASE
WHEN c.state = 1
AND c.measure_code <> '0025-004'
AND NOT (cfg.cfg_0196 = '1' 
AND c.measure_code = '0025-003')
AND c.result = 1
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS hh_correct_flag,
CAST(
CASE
WHEN c.measure_code IN ('0025-001',
     '0025-002',
     '0025-003',
     '0025-004') 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS survey_execute_flag,
CAST(
CASE 
WHEN c.result = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS survey_pass_flag,
CAST(
CASE 
WHEN c.state = 1 
THEN '1' 
ELSE '2' 
END AS VARCHAR(64)) AS current_status
FROM tmp.tmp_hai_qctag_hhm_check_01_chk c
CROSS 
JOIN tmp.tmp_hai_qctag_hhm_check_00_cfg cfg
;
CREATE INDEX idx_hai_hhm_check_03_flag ON tmp.tmp_hai_qctag_hhm_check_03_flag (hh_check_id);
-- ----------------------------------------------------------------------------
-- 04 结果集（补齐院区 / 机构 / 系统列，供最终 INSERT 直取）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_hhm_check_04_result;
CREATE TABLE tmp.tmp_hai_qctag_hhm_check_04_result
(
hh_check_id VARCHAR(64),
hh_check_no VARCHAR(64),
object_dept_code VARCHAR(64),
object_dept_no VARCHAR(32),
object_dept_name VARCHAR(128),
check_time TIMESTAMP,
record_at TIMESTAMP,
profession_no VARCHAR(64),
profession_name VARCHAR(128),
indication_no VARCHAR(64),
indication_name VARCHAR(128),
measure_no VARCHAR(64),
measure_name VARCHAR(128),
question_flag VARCHAR(8),
answer_flag VARCHAR(8),
hh_observe_flag VARCHAR(8),
hh_execute_flag VARCHAR(8),
survey_execute_flag VARCHAR(8),
survey_pass_flag VARCHAR(8),
key_dept_flag VARCHAR(8),
current_status VARCHAR(64),
hospital_area_id VARCHAR(64),
hospital_area_no VARCHAR(64),
hosp_scope_soid VARCHAR(64),
hospital_soid VARCHAR(64),
sys_soid VARCHAR(64),
is_del SMALLINT,
created_at TIMESTAMP,
modified_at TIMESTAMP,
sys_data_source VARCHAR(32),
is_sync VARCHAR(8),
local_created_at TIMESTAMP,
local_modified_at TIMESTAMP,
source_table_created_at VARCHAR(64),
local_table_created_at VARCHAR(64),
hh_correct_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_hhm_check_04_result
(
hh_check_id,
hh_check_no,
object_dept_code,
object_dept_no,
object_dept_name,
check_time,
record_at,
profession_no,
profession_name,
indication_no,
indication_name,
measure_no,
measure_name,
question_flag,
answer_flag,
hh_observe_flag,
hh_execute_flag,
survey_execute_flag,
survey_pass_flag,
key_dept_flag,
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
local_table_created_at,
hh_correct_flag
)
SELECT
c.hh_check_id AS hh_check_id,
c.hh_check_no AS hh_check_no,
c.object_dept_code AS object_dept_code,
CAST(c.object_dept_code AS VARCHAR(32)) AS object_dept_no,
c.object_dept_name AS object_dept_name,
c.check_time AS check_time,
c.check_time AS record_at,
f.profession_no AS profession_no,
CAST(c.profession_name AS VARCHAR(128)) AS profession_name,
f.indication_no AS indication_no,
CAST(c.indication_name AS VARCHAR(128)) AS indication_name,
f.measure_no AS measure_no,
CAST(c.measure_name AS VARCHAR(128)) AS measure_name,
f.question_flag AS question_flag,
f.answer_flag AS answer_flag,
f.hh_observe_flag AS hh_observe_flag,
f.hh_execute_flag AS hh_execute_flag,
f.survey_execute_flag AS survey_execute_flag,
f.survey_pass_flag AS survey_pass_flag,
COALESCE(k.key_dept_flag,
     '98176') AS key_dept_flag,
f.current_status AS current_status,
COALESCE(CAST(hos.id AS VARCHAR(64)),
     CAST(org.id AS VARCHAR(64))) AS hospital_area_id,
c.hospital_area_id AS hospital_area_no,
CAST(org.id AS VARCHAR(64)) AS hosp_scope_soid,
COALESCE(CAST(hos.id AS VARCHAR(64)),
     CAST(org.id AS VARCHAR(64))) AS hospital_soid,
CAST('USS_YG60' AS VARCHAR(64)) AS sys_soid,
CAST(0 AS SMALLINT) AS is_del,
c.check_time AS created_at,
c.check_time AS modified_at,
CAST('YG60' AS VARCHAR(32)) AS sys_data_source,
CAST('0' AS VARCHAR(8)) AS is_sync,
c.check_time AS local_created_at,
c.check_time AS local_modified_at,
TO_CHAR(c.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS source_table_created_at,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS local_table_created_at,
f.hh_correct_flag AS hh_correct_flag
FROM tmp.tmp_hai_qctag_hhm_check_01_chk c
INNER JOIN tmp.tmp_hai_qctag_hhm_check_03_flag f
ON f.hh_check_id = c.hh_check_id
LEFT JOIN tmp.tmp_hai_qctag_hhm_check_02_keydept k
ON k.object_dept_code = c.object_dept_code
LEFT JOIN public.basedata_organization org
ON CAST(c.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
LEFT JOIN public.basedata_organization hos
ON CAST(c.hospital_area_id AS VARCHAR) = hos.code 
AND hos.is_del = '0'
;
-- ----------------------------------------------------------------------------
-- 99 最终结果（列名与目标表一一对应）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_hhm_check_99_final;
CREATE TABLE tmp.tmp_hai_qctag_hhm_check_99_final
(
hai_hhm_check_id VARCHAR(64),
hai_hhm_check_no VARCHAR(64),
object_dept_code VARCHAR(64),
object_dept_no VARCHAR(32),
object_dept_name VARCHAR(64),
check_time TIMESTAMP,
record_at TIMESTAMP,
profession_no VARCHAR(64),
profession_name VARCHAR(128),
indication_no VARCHAR(64),
indication_name VARCHAR(128),
measure_no VARCHAR(64),
measure_name VARCHAR(128),
question_flag VARCHAR(8),
answer_flag VARCHAR(8),
hh_observe_flag VARCHAR(8),
hh_execute_flag VARCHAR(8),
survey_execute_flag VARCHAR(8),
survey_pass_flag VARCHAR(8),
key_dept_flag VARCHAR(8),
current_status VARCHAR(64),
hospital_area_id VARCHAR(64),
hospital_area_no VARCHAR(64),
hosp_scope_soid VARCHAR(64),
hospital_soid VARCHAR(64),
sys_soid VARCHAR(64),
is_del SMALLINT,
created_at TIMESTAMP,
modified_at TIMESTAMP,
sys_data_source VARCHAR(32),
is_sync VARCHAR(8),
local_created_at TIMESTAMP,
local_modified_at TIMESTAMP,
source_table_created_at VARCHAR(64),
local_table_created_at VARCHAR(64),
hh_correct_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_hhm_check_99_final
(
hai_hhm_check_id,
hai_hhm_check_no,
object_dept_code,
object_dept_no,
object_dept_name,
check_time,
record_at,
profession_no,
profession_name,
indication_no,
indication_name,
measure_no,
measure_name,
question_flag,
answer_flag,
hh_observe_flag,
hh_execute_flag,
survey_execute_flag,
survey_pass_flag,
key_dept_flag,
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
local_table_created_at,
hh_correct_flag
)
SELECT
r.hh_check_id AS hai_hhm_check_id,
r.hh_check_no AS hai_hhm_check_no,
r.object_dept_code AS object_dept_code,
r.object_dept_no AS object_dept_no,
CAST(r.object_dept_name AS VARCHAR(64)) AS object_dept_name,
r.check_time AS check_time,
r.record_at AS record_at,
r.profession_no AS profession_no,
r.profession_name AS profession_name,
r.indication_no AS indication_no,
r.indication_name AS indication_name,
r.measure_no AS measure_no,
r.measure_name AS measure_name,
r.question_flag AS question_flag,
r.answer_flag AS answer_flag,
r.hh_observe_flag AS hh_observe_flag,
r.hh_execute_flag AS hh_execute_flag,
r.survey_execute_flag AS survey_execute_flag,
r.survey_pass_flag AS survey_pass_flag,
r.key_dept_flag AS key_dept_flag,
r.current_status AS current_status,
r.hospital_area_id AS hospital_area_id,
r.hospital_area_no AS hospital_area_no,
r.hosp_scope_soid AS hosp_scope_soid,
r.hospital_soid AS hospital_soid,
r.sys_soid AS sys_soid,
r.is_del AS is_del,
r.created_at AS created_at,
r.modified_at AS modified_at,
r.sys_data_source AS sys_data_source,
r.is_sync AS is_sync,
r.local_created_at AS local_created_at,
r.local_modified_at AS local_modified_at,
r.source_table_created_at AS source_table_created_at,
r.local_table_created_at AS local_table_created_at,
r.hh_correct_flag AS hh_correct_flag
FROM tmp.tmp_hai_qctag_hhm_check_04_result r
;
-- ----------------------------------------------------------------------------
-- 落库：先按主键删除，再整行写入
-- ----------------------------------------------------------------------------
-- TFS 266408 问题1：删除键补齐机构域，与目标唯一索引
--   (业务ID,
     sys_soid,
     hosp_scope_soid) 三列对齐。原写法只按前两列删除，
--   同一业务 ID 跨机构域出现时会先删掉其他机构域的行、再只插回一行。
DELETE 
FROM public.HAI_QCTAG_HHM_CHECK t
USING tmp.tmp_hai_qctag_hhm_check_99_final f
WHERE
t.HAI_HHM_CHECK_ID = f.hai_hhm_check_id
AND t.SYS_SOID = f.sys_soid
AND t.HOSP_SCOPE_SOID = f.hosp_scope_soid
;
INSERT INTO public.HAI_QCTAG_HHM_CHECK
(
HAI_HHM_CHECK_ID,
HAI_HHM_CHECK_NO,
OBJECT_DEPT_CODE,
OBJECT_DEPT_NO,
OBJECT_DEPT_NAME,
CHECK_TIME,
RECORD_AT,
PROFESSION_NO,
PROFESSION_NAME,
INDICATION_NO,
INDICATION_NAME,
MEASURE_NO,
MEASURE_NAME,
QUESTION_FLAG,
ANSWER_FLAG,
HH_OBSERVE_FLAG,
HH_EXECUTE_FLAG,
SURVEY_EXECUTE_FLAG,
SURVEY_PASS_FLAG,
KEY_DEPT_FLAG,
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
LOCAL_TABLE_CREATED_AT,
HH_CORRECT_FLAG
)
SELECT
f.hai_hhm_check_id AS HAI_HHM_CHECK_ID,
f.hai_hhm_check_no AS HAI_HHM_CHECK_NO,
f.object_dept_code AS OBJECT_DEPT_CODE,
f.object_dept_no AS OBJECT_DEPT_NO,
f.object_dept_name AS OBJECT_DEPT_NAME,
f.check_time AS CHECK_TIME,
f.record_at AS RECORD_AT,
f.profession_no AS PROFESSION_NO,
f.profession_name AS PROFESSION_NAME,
f.indication_no AS INDICATION_NO,
f.indication_name AS INDICATION_NAME,
f.measure_no AS MEASURE_NO,
f.measure_name AS MEASURE_NAME,
f.question_flag AS QUESTION_FLAG,
f.answer_flag AS ANSWER_FLAG,
f.hh_observe_flag AS HH_OBSERVE_FLAG,
f.hh_execute_flag AS HH_EXECUTE_FLAG,
f.survey_execute_flag AS SURVEY_EXECUTE_FLAG,
f.survey_pass_flag AS SURVEY_PASS_FLAG,
f.key_dept_flag AS KEY_DEPT_FLAG,
f.current_status AS CURRENT_STATUS,
f.hospital_area_id AS HOSPITAL_AREA_ID,
f.hospital_area_no AS HOSPITAL_AREA_NO,
f.hosp_scope_soid AS HOSP_SCOPE_SOID,
f.hospital_soid AS HOSPITAL_SOID,
f.sys_soid AS SYS_SOID,
f.is_del AS IS_DEL,
f.created_at AS CREATED_AT,
f.modified_at AS MODIFIED_AT,
f.sys_data_source AS SYS_DATA_SOURCE,
f.is_sync AS IS_SYNC,
f.local_created_at AS LOCAL_CREATED_AT,
f.local_modified_at AS LOCAL_MODIFIED_AT,
f.source_table_created_at AS SOURCE_TABLE_CREATED_AT,
f.local_table_created_at AS LOCAL_TABLE_CREATED_AT,
f.hh_correct_flag AS HH_CORRECT_FLAG
FROM tmp.tmp_hai_qctag_hhm_check_99_final f
;
```

