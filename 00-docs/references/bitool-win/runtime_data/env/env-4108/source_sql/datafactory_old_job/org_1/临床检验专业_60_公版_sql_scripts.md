# 作业: 临床检验专业_60_公版 - SQL脚本

共 16 个子作业

## 子作业 1 (job516932997355137026 - MEDTECH_LAB_DICT_BARCODE_GROUP_60_公版)

目标表：PUBLIC.MEDTECH_LAB_DICT_BARCODE_GROUP


```sql
-- ============================================================
-- MEDTECH_LAB_DICT_BARCODE_GROUP 临床检验专业60 HDW字典表抽取脚本
-- 业务基线: 医技检验质控作业组 MEDTECH_LAB_DICT_BARCODE_GROUP job_id 493922866833618946
-- 目标契约: HOSPITAL_HDW_GA2604 public 实时元数据
-- 源表: ods_wn_lis.lis_barexamclass   旧库源表: lis_barexamclass
-- 字典过滤: 源表全量（旧作业口径）
-- 装载口径: 按 lake_modified_at 增量捕获主键，先按主键删除再插入
-- 空源保护: 源端无增量记录时主键临时表为空，不会删除目标存量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_barcode_group_main;
CREATE TABLE tmp.tmp_medtech_lab_dict_barcode_group_main
(
barcode_group_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
PRIMARY KEY (barcode_group_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_barcode_group_main
(
barcode_group_id,
sys_soid,
hosp_scope_soid
)
SELECT DISTINCT
src.barexamcode::varchar(64) AS barcode_group_id,
'WN_LIS' AS sys_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid
FROM ods_wn_lis.lis_barexamclass src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_barcode_group_final;
CREATE TABLE tmp.tmp_medtech_lab_dict_barcode_group_final
(
barcode_group_id varchar(64),
barcode_group_no varchar(64),
barcode_group_name varchar(128),
remark varchar(2000),
current_status varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (barcode_group_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_barcode_group_final
(
barcode_group_id,
barcode_group_no,
barcode_group_name,
remark,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at,
local_table_created_at
)
SELECT DISTINCT
src.barexamcode::varchar(64) AS barcode_group_id,
src.barexamcode::varchar(64) AS barcode_group_no,
src.barexamname::varchar(128) AS barcode_group_name,
src.barnotice::varchar(2000) AS remark,
'1'::varchar(64) AS current_status,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
bop.id AS hospital_soid,
'WN_LIS' AS sys_soid,
COALESCE(src.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
CAST(src.lake_modified_at AS varchar(64)) AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM ods_wn_lis.lis_barexamclass src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DELETE 
FROM public.MEDTECH_LAB_DICT_BARCODE_GROUP t
USING tmp.tmp_medtech_lab_dict_barcode_group_main m
WHERE
t.barcode_group_id = m.barcode_group_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_LAB_DICT_BARCODE_GROUP
(
barcode_group_id,
barcode_group_no,
barcode_group_name,
remark,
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
f.barcode_group_id AS barcode_group_id,
f.barcode_group_no AS barcode_group_no,
f.barcode_group_name AS barcode_group_name,
f.remark AS remark,
f.current_status AS current_status,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_lab_dict_barcode_group_final f
INNER JOIN tmp.tmp_medtech_lab_dict_barcode_group_main m
ON f.barcode_group_id = m.barcode_group_id
AND f.sys_soid = m.sys_soid
AND f.hosp_scope_soid = m.hosp_scope_soid
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_barcode_group_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_barcode_group_main;
```

## 子作业 2 (job516932993060169734 - MEDTECH_LAB_DICT_INST_GROUP_60_公版)

目标表：PUBLIC.MEDTECH_LAB_DICT_INST_GROUP


```sql
-- ============================================================
-- MEDTECH_LAB_DICT_INST_GROUP 临床检验专业60 HDW字典表抽取脚本
-- 业务基线: 医技检验质控作业组 MEDTECH_LAB_DICT_INST_GROUP job_id 493922654232737795
-- 目标契约: HOSPITAL_HDW_GA2604 public 实时元数据
-- 源表: ods_wn_lis.slave   旧库源表: slave
-- 字典过滤: src.subsyscode IN ('LIMS',
     'BIS') 
AND src.classcode = '工作组'
-- 装载口径: 按 lake_modified_at 增量捕获主键，先按主键删除再插入
-- 空源保护: 源端无增量记录时主键临时表为空，不会删除目标存量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_inst_group_main;
CREATE TABLE tmp.tmp_medtech_lab_dict_inst_group_main
(
inst_group_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
PRIMARY KEY (inst_group_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_inst_group_main
(
inst_group_id,
sys_soid,
hosp_scope_soid
)
SELECT DISTINCT
src.slaveno::varchar(64) AS inst_group_id,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '工作组'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_inst_group_final;
CREATE TABLE tmp.tmp_medtech_lab_dict_inst_group_final
(
inst_group_id varchar(64),
inst_group_no varchar(64),
inst_group_name varchar(2000),
remark varchar(2000),
current_status varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (inst_group_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_inst_group_final
(
inst_group_id,
inst_group_no,
inst_group_name,
remark,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at,
local_table_created_at
)
SELECT DISTINCT
src.slaveno::varchar(64) AS inst_group_id,
src.slaveno::varchar(64) AS inst_group_no,
src.slavename::varchar(2000) AS inst_group_name,
src.remark::varchar(2000) AS remark,
CASE 
WHEN COALESCE(src.stopflag,
     '0') = '0' 
THEN '1' 
ELSE '2' 
END::varchar(64) AS current_status,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
bop.id AS hospital_soid,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(src.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
CAST(src.lake_modified_at AS varchar(64)) AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '工作组'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DELETE 
FROM public.MEDTECH_LAB_DICT_INST_GROUP t
USING tmp.tmp_medtech_lab_dict_inst_group_main m
WHERE
t.inst_group_id = m.inst_group_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_LAB_DICT_INST_GROUP
(
inst_group_id,
inst_group_no,
inst_group_name,
remark,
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
f.inst_group_id AS inst_group_id,
f.inst_group_no AS inst_group_no,
f.inst_group_name AS inst_group_name,
f.remark AS remark,
f.current_status AS current_status,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_lab_dict_inst_group_final f
INNER JOIN tmp.tmp_medtech_lab_dict_inst_group_main m
ON f.inst_group_id = m.inst_group_id
AND f.sys_soid = m.sys_soid
AND f.hosp_scope_soid = m.hosp_scope_soid
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_inst_group_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_inst_group_main;
```

## 子作业 3 (job516932999502620682 - MEDTECH_LAB_DICT_ITEM_60_公版)

目标表：PUBLIC.MEDTECH_LAB_DICT_ITEM


```sql
-- ============================================================
-- MEDTECH_LAB_DICT_ITEM 临床检验专业60 HDW抽取脚本
-- 业务基线: 临床检验!S30:S38（ODS_SQL 列）+ 同名60基线脚本
-- 目标契约: HOSPITAL_HDW_GA2604 实时元数据
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- 未知业务事实以NULL::类型表示，不以固定值冒充实现
-- 口径说明: EQA 类 flag（eqc_spec_inst_flag/eqc_join_flag/no_eqc_flag/alt_evaluation_flag）在 ODS_SQL 列 S31/S32/S34/S35/S37/S38 明示为手工统计、无 ODS_SQL，保持 NULL
-- 口径说明: iqc_req_flag 应开展条件标志取 lis_item 与 lis_institem 双 STOPFLAG=0（对应 S26 应开展检验项目数）
-- 口径说明: iqc_done_flag 室内质控开展标志取 qc_testtarget 存在该项目+仪器靶值记录（对应 S25 开展室内质控的检验项目数）
-- 口径说明: cv_need_flag 变异系数有要求标志取 qc_itemtea 的 CV1/CV2/CV3 任一已配置（对应 S29）
-- 口径说明: lab_dept_flag 检验科标志按院区非空判定（源数据来自检验 LIS，院区非空即归属检验科）
-- 口径说明: target_value 取该项目+仪器最新 startdate 的 qc_testtarget.target
-- PENDING_CONFIRMATION: bt_compat_flag - 业务口径未闭环
-- PENDING_CONFIRMATION: eqc_join_flag - 手工统计无 ODS_SQL
-- PENDING_CONFIRMATION: eqc_spec_inst_flag - 手工统计无 ODS_SQL
-- PENDING_CONFIRMATION: interlab_flag - 业务口径未闭环
-- PENDING_CONFIRMATION: no_eqc_flag - 手工统计无 ODS_SQL
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_item_00_dept;
CREATE TABLE tmp.tmp_medtech_lab_dict_item_00_dept
(
deptid_text varchar(64),
hospitalcode varchar(64),
deptcode varchar(64),
deptname varchar(128),
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lab_dict_item_00_dept
(
deptid_text,
hospitalcode,
deptcode,
deptname,
lake_modified_at,
lake_del_flag
)
SELECT
CAST(dept.deptid AS varchar) AS deptid_text,
dept.hospitalcode,
dept.deptcode,
dept.deptname,
dept.lake_modified_at,
dept.lake_del_flag
FROM ods_wn_lis.sys_dept dept;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_item_00_qt_latest;
CREATE TABLE tmp.tmp_medtech_lab_dict_item_00_qt_latest
(
itemcode varchar(64),
instid integer,
target numeric(14,
    4),
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lab_dict_item_00_qt_latest
(
itemcode,
instid,
target,
lake_modified_at,
lake_del_flag
)
SELECT DISTINCT ON (qt.itemcode,
     qt.instid)
qt.itemcode,
qt.instid,
qt.target,
qt.lake_modified_at,
qt.lake_del_flag
FROM ods_wn_lis.qc_testtarget qt
ORDER BY
qt.itemcode,
qt.instid,
qt.startdate DESC;
-- group: QC-临床检验专业
-- job_id: 493920893296146434
-- job_name: MEDTECH_LAB_DICT_ITEM_60
-- job_update_time: 2026-07-06 15:47:31
-- exported_at: 2026-07-07T10:28:09
-- ============================================================
-- MEDTECH_LAB_DICT_ITEM FIXED SQL
-- Generated: Database-verified column additions
-- Timestamp: 2026-06-13
-- ============================================================
-- ============================================================
-- MEDTECH_LAB_DICT_ITEM 医技检验质控 HDW 抽取脚本
-- 目标表：public.medtech_lab_dict_item
-- 源库：ods
-- 目标库：public
-- 规则：主临时表按 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量主键，临时表显式建表并显式列投影
-- ============================================================
DROP TABLE
IF EXISTS tmp.tmp_medtech_lab_dict_item_main;
CREATE TABLE
tmp.tmp_medtech_lab_dict_item_main (
inst_id varchar(64),
item_id varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
PRIMARY KEY (inst_id,
     item_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_item_main
(
inst_id,
item_id,
hosp_scope_soid,
sys_soid
)
SELECT
DISTINCT COALESCE(r.instid:: varchar,
     '-1') || '_' || COALESCE(bop.code,
     l.hospitalcode) AS inst_id,
l.itemcode AS item_id,
CAST(COALESCE(bop.parent_id,
     bop.id,
     '1') AS varchar) AS hosp_scope_soid,
'WN_LIS' AS sys_soid
FROM
ods_wn_lis.lis_item l
LEFT JOIN public.basedata_organization bop ON (l.hospitalcode = bop.code)
AND bop.is_del = '0'
LEFT JOIN ods_wn_lis.lis_institem r ON (
l.itemcode = r.itemcode
AND l.hospitalcode = r.hospitalcode
)
LEFT JOIN ods_wn_lis.lis_instrument i ON (
r.instid = i.instid
AND r.hospitalcode = i.hospitalcode
)
LEFT JOIN tmp.tmp_medtech_lab_dict_item_00_qt_latest qt ON (
qt.itemcode = l.itemcode
AND qt.instid = i.instid
)
WHERE
l.itemcode IS NOT NULL
AND l.itemcode <> ''
AND (
l.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR i.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR EXISTS (
SELECT 1 
FROM ods_wn_lis.qc_testtarget qt_inc
WHERE qt_inc.itemcode = l.itemcode
AND qt_inc.instid = i.instid
AND qt_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1 
FROM ods_wn_lis.qc_itemtea tea_inc
WHERE tea_inc.itemcode = l.itemcode
AND tea_inc.instid = i.instid
AND tea_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1 
FROM tmp.tmp_medtech_lab_dict_item_00_dept dept_inc
WHERE dept_inc.hospitalcode = i.hospitalcode
AND dept_inc.deptid_text IN (i.deptno)
AND dept_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
);
DROP TABLE
IF EXISTS tmp.tmp_medtech_lab_dict_item_final;
CREATE TABLE
tmp.tmp_medtech_lab_dict_item_final (
current_status smallint,
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
dept_id varchar(64),
dept_no varchar(64),
dept_name varchar(64),
inst_id varchar(64),
inst_no varchar(64),
inst_name varchar(128),
item_id varchar(64),
item_no varchar(64),
item_name varchar(128),
iqc_req_flag varchar(8),
iqc_done_flag varchar(8),
eqc_spec_inst_flag varchar(8),
eqc_join_flag varchar(8),
lab_dept_flag varchar(8),
target_value varchar(512),
cv_need_flag varchar(8),
interlab_flag varchar(8),
no_eqc_flag varchar(8),
stop_flag varchar(8),
local_table_created_at timestamp,
source_table_created_at timestamp,
bt_compat_flag varchar(8),
PRIMARY KEY (inst_id,
     item_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_item_final
(
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
dept_id,
dept_no,
dept_name,
inst_id,
inst_no,
inst_name,
item_id,
item_no,
item_name,
iqc_req_flag,
iqc_done_flag,
eqc_spec_inst_flag,
eqc_join_flag,
lab_dept_flag,
target_value,
cv_need_flag,
interlab_flag,
no_eqc_flag,
stop_flag,
local_table_created_at,
source_table_created_at,
bt_compat_flag
)
SELECT
CASE
WHEN l.stopflag = '0' 
THEN 1
ELSE 2
END AS current_status,
COALESCE(bop.parent_id,
     bop.id,
     '1') AS hosp_scope_soid,
bop.id AS hospital_soid,
'WN_LIS' AS sys_soid,
COALESCE(l.lake_del_flag,
     0)::smallint AS is_del,
${QCTAG_INCREMENT_TIME} AS created_at,
${QCTAG_INCREMENT_TIME} AS modified_at,
COALESCE(sys_dept.deptcode,
     i.deptno) AS dept_id,
COALESCE(sys_dept.deptcode,
     i.deptno) AS dept_no,
sys_dept.deptname AS dept_name,
COALESCE(r.instid:: varchar,
     '-1') || '_' || COALESCE(bop.code,
     l.hospitalcode) AS inst_id,
i.instcode AS inst_no,
i.instname AS inst_name,
l.itemcode AS item_id,
l.itemcode AS item_no,
l.itemname AS item_name,
CASE
WHEN r.instid IS NULL 
THEN NULL::varchar(8)
WHEN COALESCE(r.stopflag,
     '') = '0' 
AND COALESCE(l.stopflag,
     '') = '0' 
THEN '98175'
ELSE '98176'
END AS iqc_req_flag,
CASE
WHEN i.instid IS NULL 
THEN NULL::varchar(8)
WHEN EXISTS (
select 1 from ods_wn_lis.lis_institem b,
    ods_wn_lis.lis_instrument c,
    ods_wn_lis.qc_testtarget d
where l.itemcode = b.itemcode and l.hospitalcode = b.hospitalcode
and b.instid = c.instid and b.hospitalcode = c.hospitalcode
and d.itemcode = l.itemcode and c.instid = d.instid
) 
THEN '98175'
ELSE '98176'
END AS iqc_done_flag,
NULL::varchar(8) AS eqc_spec_inst_flag,
NULL::varchar(8) AS eqc_join_flag,
CASE
WHEN COALESCE(l.hospitalcode,
     '') <> '' 
THEN '98175'
ELSE '98176'
END AS lab_dept_flag,
qt.target:: varchar AS target_value,
CASE
WHEN i.instid IS NULL 
THEN NULL::varchar(8)
WHEN EXISTS (
SELECT 1 
FROM ods_wn_lis.qc_itemtea tea_need
WHERE tea_need.itemcode = l.itemcode
AND tea_need.instid = i.instid
AND (
COALESCE(tea_need.cv1,
     '') <> ''
OR COALESCE(tea_need.cv2,
     '') <> ''
OR COALESCE(tea_need.cv3,
     '') <> ''
)
) 
THEN '98175'
ELSE '98176'
END AS cv_need_flag,
NULL::varchar(8) AS interlab_flag,
NULL::varchar(8) AS no_eqc_flag,
CASE
WHEN l.stopflag = '0' 
THEN '1'
ELSE '2'
END AS stop_flag,
${QCTAG_INCREMENT_TIME} AS local_table_created_at,
l.lake_modified_at AS source_table_created_at,
NULL::varchar(8) AS bt_compat_flag -- PENDING_CONFIRMATION: Need KB from blood type dictionary
FROM
ods_wn_lis.lis_item l
LEFT JOIN public.basedata_organization bop ON (l.hospitalcode = bop.code)
AND bop.is_del = '0'
LEFT JOIN ods_wn_lis.lis_institem r ON (
l.itemcode = r.itemcode
AND l.hospitalcode = r.hospitalcode
)
LEFT JOIN ods_wn_lis.lis_instrument i ON (
r.instid = i.instid
AND r.hospitalcode = i.hospitalcode
)
LEFT JOIN tmp.tmp_medtech_lab_dict_item_00_dept sys_dept ON i.deptno = sys_dept.deptid_text
AND i.hospitalcode = sys_dept.hospitalcode
LEFT JOIN tmp.tmp_medtech_lab_dict_item_00_qt_latest qt ON (
qt.itemcode = l.itemcode
AND qt.instid = i.instid
)
WHERE
l.itemcode IS NOT NULL
AND l.itemcode <> ''
AND (
l.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR i.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR EXISTS (
SELECT 1 
FROM ods_wn_lis.qc_testtarget qt_inc
WHERE qt_inc.itemcode = l.itemcode
AND qt_inc.instid = i.instid
AND qt_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1 
FROM ods_wn_lis.qc_itemtea tea_inc
WHERE tea_inc.itemcode = l.itemcode
AND tea_inc.instid = i.instid
AND tea_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1 
FROM tmp.tmp_medtech_lab_dict_item_00_dept dept_inc
WHERE dept_inc.hospitalcode = i.hospitalcode
AND dept_inc.deptid_text IN (i.deptno)
AND dept_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
);
DELETE 
FROM
public.medtech_lab_dict_item t USING tmp.tmp_medtech_lab_dict_item_main m
WHERE
t.inst_id = m.inst_id
AND t.item_id = m.item_id
AND t.hosp_scope_soid = m.hosp_scope_soid
AND t.sys_soid = m.sys_soid;
INSERT INTO public.MEDTECH_LAB_DICT_ITEM
(
inst_id,
inst_no,
inst_name,
item_id,
item_no,
item_name,
dept_id,
dept_no,
dept_name,
bt_compat_flag,
lab_dept_flag,
iqc_req_flag,
iqc_done_flag,
eqc_spec_inst_flag,
eqc_join_flag,
target_value,
cv_need_flag,
interlab_flag,
no_eqc_flag,
stop_flag,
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
local_table_created_at,
alt_evaluation_flag
)
SELECT
f.inst_id AS inst_id,
f.inst_no AS inst_no,
f.inst_name AS inst_name,
f.item_id AS item_id,
f.item_no AS item_no,
f.item_name AS item_name,
f.dept_id AS dept_id,
f.dept_no AS dept_no,
f.dept_name AS dept_name,
f.bt_compat_flag AS bt_compat_flag,
f.lab_dept_flag AS lab_dept_flag,
f.iqc_req_flag AS iqc_req_flag,
f.iqc_done_flag AS iqc_done_flag,
f.eqc_spec_inst_flag AS eqc_spec_inst_flag,
f.eqc_join_flag AS eqc_join_flag,
f.target_value AS target_value,
f.cv_need_flag AS cv_need_flag,
f.interlab_flag AS interlab_flag,
f.no_eqc_flag AS no_eqc_flag,
f.stop_flag AS stop_flag,
f.current_status AS current_status,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
${QCTAG_INCREMENT_TIME} AS local_created_at,
${QCTAG_INCREMENT_TIME} AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at,
NULL::varchar(8) AS alt_evaluation_flag
FROM
tmp.tmp_medtech_lab_dict_item_final f
INNER JOIN tmp.tmp_medtech_lab_dict_item_main m ON f.inst_id = m.inst_id
AND f.item_id = m.item_id
AND f.hosp_scope_soid = m.hosp_scope_soid
AND f.sys_soid = m.sys_soid
ORDER BY
f.inst_id,
f.item_id,
f.hosp_scope_soid,
f.sys_soid;
DROP TABLE
IF EXISTS tmp.tmp_medtech_lab_dict_item_final;
DROP TABLE
IF EXISTS tmp.tmp_medtech_lab_dict_item_main;
```

## 子作业 4 (job516932990912686086 - MEDTECH_LAB_DICT_PAT_PROP_60_公版)

目标表：PUBLIC.MEDTECH_LAB_DICT_PAT_PROP


```sql
-- ============================================================
-- MEDTECH_LAB_DICT_PAT_PROP 临床检验专业60 HDW字典表抽取脚本
-- 业务基线: 医技检验质控作业组 MEDTECH_LAB_DICT_PAT_PROP job_id 493922151721564162
-- 目标契约: HOSPITAL_HDW_GA2604 public 实时元数据
-- 源表: ods_wn_lis.slave   旧库源表: slave
-- 字典过滤: src.subsyscode IN ('LIMS',
     'BIS') 
AND src.classcode = '病人特征'
-- 装载口径: 按 lake_modified_at 增量捕获主键，先按主键删除再插入
-- 空源保护: 源端无增量记录时主键临时表为空，不会删除目标存量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_pat_prop_main;
CREATE TABLE tmp.tmp_medtech_lab_dict_pat_prop_main
(
pat_prop_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
PRIMARY KEY (pat_prop_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_pat_prop_main
(
pat_prop_id,
sys_soid,
hosp_scope_soid
)
SELECT DISTINCT
src.slaveno::varchar(64) AS pat_prop_id,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '病人特征'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_pat_prop_final;
CREATE TABLE tmp.tmp_medtech_lab_dict_pat_prop_final
(
pat_prop_id varchar(64),
pat_prop_no varchar(64),
pat_prop_name varchar(2000),
remark varchar(2000),
current_status varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (pat_prop_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_pat_prop_final
(
pat_prop_id,
pat_prop_no,
pat_prop_name,
remark,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at,
local_table_created_at
)
SELECT DISTINCT
src.slaveno::varchar(64) AS pat_prop_id,
src.slaveno::varchar(64) AS pat_prop_no,
src.slavename::varchar(2000) AS pat_prop_name,
src.remark::varchar(2000) AS remark,
CASE 
WHEN COALESCE(src.stopflag,
     '0') = '0' 
THEN '1' 
ELSE '2' 
END::varchar(64) AS current_status,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
bop.id AS hospital_soid,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(src.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
CAST(src.lake_modified_at AS varchar(64)) AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '病人特征'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DELETE 
FROM public.MEDTECH_LAB_DICT_PAT_PROP t
USING tmp.tmp_medtech_lab_dict_pat_prop_main m
WHERE
t.pat_prop_id = m.pat_prop_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_LAB_DICT_PAT_PROP
(
pat_prop_id,
pat_prop_no,
pat_prop_name,
remark,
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
f.pat_prop_id AS pat_prop_id,
f.pat_prop_no AS pat_prop_no,
f.pat_prop_name AS pat_prop_name,
f.remark AS remark,
f.current_status AS current_status,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_lab_dict_pat_prop_final f
INNER JOIN tmp.tmp_medtech_lab_dict_pat_prop_main m
ON f.pat_prop_id = m.pat_prop_id
AND f.sys_soid = m.sys_soid
AND f.hosp_scope_soid = m.hosp_scope_soid
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_pat_prop_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_pat_prop_main;
```

## 子作业 5 (job516932999502620679 - MEDTECH_LAB_DICT_QT_WORK_GROUP_60_公版)

目标表：PUBLIC.MEDTECH_LAB_DICT_QT_WORK_GROUP


```sql
-- ============================================================
-- MEDTECH_LAB_DICT_QT_WORK_GROUP 临床检验专业60 HDW字典表抽取脚本
-- 业务基线: 医技检验质控作业组 MEDTECH_LAB_DICT_QT_WORK_GROUP job_id 494828168629708803
-- 目标契约: HOSPITAL_HDW_GA2604 public 实时元数据
-- 源表: ods_wn_lis.lis_qt_dimension   旧库源表: lis_qt_dimension
-- 字典过滤: src.dimensioncode = 'PROFESSIONALGROUP' 
AND src.hospitalcode <> 'FACTORYDEFAULT'
-- 装载口径: 按 lake_modified_at 增量捕获主键，先按主键删除再插入
-- 空源保护: 源端无增量记录时主键临时表为空，不会删除目标存量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_qt_work_group_main;
CREATE TABLE tmp.tmp_medtech_lab_dict_qt_work_group_main
(
qt_work_group_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
PRIMARY KEY (qt_work_group_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_qt_work_group_main
(
qt_work_group_id,
sys_soid,
hosp_scope_soid
)
SELECT DISTINCT
src.itemcode::varchar(64) AS qt_work_group_id,
'WN_LIS' AS sys_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid
FROM ods_wn_lis.lis_qt_dimension src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.dimensioncode = 'PROFESSIONALGROUP'
AND src.hospitalcode <> 'FACTORYDEFAULT'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_qt_work_group_final;
CREATE TABLE tmp.tmp_medtech_lab_dict_qt_work_group_final
(
qt_work_group_id varchar(64),
qt_work_group_no varchar(64),
qt_work_group_name varchar(128),
remark varchar(2000),
current_status varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (qt_work_group_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_qt_work_group_final
(
qt_work_group_id,
qt_work_group_no,
qt_work_group_name,
remark,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at,
local_table_created_at
)
SELECT DISTINCT
src.itemcode::varchar(64) AS qt_work_group_id,
src.itemcode::varchar(64) AS qt_work_group_no,
src.itemname::varchar(128) AS qt_work_group_name,
NULL::varchar(2000) AS remark,
CASE 
WHEN COALESCE(src.stopflag,
     '0') = '0' 
THEN '1' 
ELSE '2' 
END::varchar(64) AS current_status,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
bop.id AS hospital_soid,
'WN_LIS' AS sys_soid,
COALESCE(src.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
CAST(src.lake_modified_at AS varchar(64)) AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM ods_wn_lis.lis_qt_dimension src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.dimensioncode = 'PROFESSIONALGROUP'
AND src.hospitalcode <> 'FACTORYDEFAULT'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DELETE 
FROM public.MEDTECH_LAB_DICT_QT_WORK_GROUP t
USING tmp.tmp_medtech_lab_dict_qt_work_group_main m
WHERE
t.qt_work_group_id = m.qt_work_group_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_LAB_DICT_QT_WORK_GROUP
(
qt_work_group_id,
qt_work_group_no,
qt_work_group_name,
remark,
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
f.qt_work_group_id AS qt_work_group_id,
f.qt_work_group_no AS qt_work_group_no,
f.qt_work_group_name AS qt_work_group_name,
f.remark AS remark,
f.current_status AS current_status,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_lab_dict_qt_work_group_final f
INNER JOIN tmp.tmp_medtech_lab_dict_qt_work_group_main m
ON f.qt_work_group_id = m.qt_work_group_id
AND f.sys_soid = m.sys_soid
AND f.hosp_scope_soid = m.hosp_scope_soid
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_qt_work_group_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_qt_work_group_main;
```

## 子作业 6 (job516932990912686091 - MEDTECH_LAB_DICT_SAMPLE_DESC_60_公版)

目标表：PUBLIC.MEDTECH_LAB_DICT_SAMPLE_DESC


```sql
-- ============================================================
-- MEDTECH_LAB_DICT_SAMPLE_DESC 临床检验专业60 HDW字典表抽取脚本
-- 业务基线: 医技检验质控作业组 MEDTECH_LAB_DICT_SAMPLE_DESC job_id 493922280570583042
-- 目标契约: HOSPITAL_HDW_GA2604 public 实时元数据
-- 源表: ods_wn_lis.slave   旧库源表: slave
-- 字典过滤: src.subsyscode IN ('LIMS',
     'BIS') 
AND src.classcode = '标本说明'
-- 装载口径: 按 lake_modified_at 增量捕获主键，先按主键删除再插入
-- 空源保护: 源端无增量记录时主键临时表为空，不会删除目标存量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_sample_desc_main;
CREATE TABLE tmp.tmp_medtech_lab_dict_sample_desc_main
(
sample_desc_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
PRIMARY KEY (sample_desc_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_sample_desc_main
(
sample_desc_id,
sys_soid,
hosp_scope_soid
)
SELECT DISTINCT
src.slaveno::varchar(64) AS sample_desc_id,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '标本说明'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_sample_desc_final;
CREATE TABLE tmp.tmp_medtech_lab_dict_sample_desc_final
(
sample_desc_id varchar(64),
sample_desc_no varchar(64),
sample_desc_name varchar(2000),
remark varchar(2000),
current_status varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (sample_desc_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_sample_desc_final
(
sample_desc_id,
sample_desc_no,
sample_desc_name,
remark,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at,
local_table_created_at
)
SELECT DISTINCT
src.slaveno::varchar(64) AS sample_desc_id,
src.slaveno::varchar(64) AS sample_desc_no,
src.slavename::varchar(2000) AS sample_desc_name,
src.remark::varchar(2000) AS remark,
CASE 
WHEN COALESCE(src.stopflag,
     '0') = '0' 
THEN '1' 
ELSE '2' 
END::varchar(64) AS current_status,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
bop.id AS hospital_soid,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(src.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
CAST(src.lake_modified_at AS varchar(64)) AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '标本说明'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DELETE 
FROM public.MEDTECH_LAB_DICT_SAMPLE_DESC t
USING tmp.tmp_medtech_lab_dict_sample_desc_main m
WHERE
t.sample_desc_id = m.sample_desc_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_LAB_DICT_SAMPLE_DESC
(
sample_desc_id,
sample_desc_no,
sample_desc_name,
remark,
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
f.sample_desc_id AS sample_desc_id,
f.sample_desc_no AS sample_desc_no,
f.sample_desc_name AS sample_desc_name,
f.remark AS remark,
f.current_status AS current_status,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_lab_dict_sample_desc_final f
INNER JOIN tmp.tmp_medtech_lab_dict_sample_desc_main m
ON f.sample_desc_id = m.sample_desc_id
AND f.sys_soid = m.sys_soid
AND f.hosp_scope_soid = m.hosp_scope_soid
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_sample_desc_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_sample_desc_main;
```

## 子作业 7 (job516933001650104322 - MEDTECH_LAB_DICT_SPECIMEN_60_公版)

目标表：PUBLIC.MEDTECH_LAB_DICT_SPECIMEN


```sql
-- ============================================================
-- MEDTECH_LAB_DICT_SPECIMEN 临床检验专业60 HDW字典表抽取脚本
-- 业务基线: 医技检验质控作业组 MEDTECH_LAB_DICT_SPECIMEN job_id 494874792647190531
-- 目标契约: HOSPITAL_HDW_GA2604 public 实时元数据
-- 源表: ods_wn_lis.slave   旧库源表: slave
-- 字典过滤: src.subsyscode IN ('LIMS',
     'BIS') 
AND src.classcode = '标本种类'
-- 装载口径: 按 lake_modified_at 增量捕获主键，先按主键删除再插入
-- 空源保护: 源端无增量记录时主键临时表为空，不会删除目标存量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_specimen_main;
CREATE TABLE tmp.tmp_medtech_lab_dict_specimen_main
(
specimen_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
PRIMARY KEY (specimen_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_specimen_main
(
specimen_id,
sys_soid,
hosp_scope_soid
)
SELECT DISTINCT
src.slaveno::varchar(64) AS specimen_id,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '标本种类'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_specimen_final;
CREATE TABLE tmp.tmp_medtech_lab_dict_specimen_final
(
specimen_id varchar(64),
specimen_no varchar(64),
specimen_name varchar(2000),
current_status varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (specimen_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_specimen_final
(
specimen_id,
specimen_no,
specimen_name,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at,
local_table_created_at
)
SELECT DISTINCT
src.slaveno::varchar(64) AS specimen_id,
src.slaveno::varchar(64) AS specimen_no,
src.slavename::varchar(2000) AS specimen_name,
CASE 
WHEN COALESCE(src.stopflag,
     '0') = '0' 
THEN '1' 
ELSE '2' 
END::varchar(64) AS current_status,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
bop.id AS hospital_soid,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(src.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
CAST(src.lake_modified_at AS varchar(64)) AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '标本种类'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DELETE 
FROM public.MEDTECH_LAB_DICT_SPECIMEN t
USING tmp.tmp_medtech_lab_dict_specimen_main m
WHERE
t.specimen_id = m.specimen_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_LAB_DICT_SPECIMEN
(
specimen_id,
specimen_no,
specimen_name,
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
f.specimen_id AS specimen_id,
f.specimen_no AS specimen_no,
f.specimen_name AS specimen_name,
f.current_status AS current_status,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_lab_dict_specimen_final f
INNER JOIN tmp.tmp_medtech_lab_dict_specimen_main m
ON f.specimen_id = m.specimen_id
AND f.sys_soid = m.sys_soid
AND f.hosp_scope_soid = m.hosp_scope_soid
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_specimen_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_specimen_main;
```

## 子作业 8 (job516933001650104326 - MEDTECH_LAB_DICT_SPECIMEN_TYPE_60_公版)

目标表：PUBLIC.MEDTECH_LAB_DICT_SPECIMEN_TYPE


```sql
-- ============================================================
-- MEDTECH_LAB_DICT_SPECIMEN_TYPE 临床检验专业60 HDW字典表抽取脚本
-- 业务基线: 医技检验质控作业组 MEDTECH_LAB_DICT_SPECIMEN_TYPE job_id 494875692442839043
-- 目标契约: HOSPITAL_HDW_GA2604 public 实时元数据
-- 源表: ods_wn_lis.slave   旧库源表: slave
-- 字典过滤: src.subsyscode IN ('LIMS',
     'BIS') 
AND src.classcode = '标本分类'
-- 装载口径: 按 lake_modified_at 增量捕获主键，先按主键删除再插入
-- 空源保护: 源端无增量记录时主键临时表为空，不会删除目标存量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_specimen_type_main;
CREATE TABLE tmp.tmp_medtech_lab_dict_specimen_type_main
(
specimen_type_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
PRIMARY KEY (specimen_type_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_specimen_type_main
(
specimen_type_id,
sys_soid,
hosp_scope_soid
)
SELECT DISTINCT
src.slaveno::varchar(64) AS specimen_type_id,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '标本分类'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_specimen_type_final;
CREATE TABLE tmp.tmp_medtech_lab_dict_specimen_type_final
(
specimen_type_id varchar(64),
specimen_type_no varchar(64),
specimen_type_name varchar(2000),
current_status varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (specimen_type_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_specimen_type_final
(
specimen_type_id,
specimen_type_no,
specimen_type_name,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at,
local_table_created_at
)
SELECT DISTINCT
src.slaveno::varchar(64) AS specimen_type_id,
src.slaveno::varchar(64) AS specimen_type_no,
src.slavename::varchar(2000) AS specimen_type_name,
CASE 
WHEN COALESCE(src.stopflag,
     '0') = '0' 
THEN '1' 
ELSE '2' 
END::varchar(64) AS current_status,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
bop.id AS hospital_soid,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(src.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
CAST(src.lake_modified_at AS varchar(64)) AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '标本分类'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DELETE 
FROM public.MEDTECH_LAB_DICT_SPECIMEN_TYPE t
USING tmp.tmp_medtech_lab_dict_specimen_type_main m
WHERE
t.specimen_type_id = m.specimen_type_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_LAB_DICT_SPECIMEN_TYPE
(
specimen_type_id,
specimen_type_no,
specimen_type_name,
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
f.specimen_type_id AS specimen_type_id,
f.specimen_type_no AS specimen_type_no,
f.specimen_type_name AS specimen_type_name,
f.current_status AS current_status,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_lab_dict_specimen_type_final f
INNER JOIN tmp.tmp_medtech_lab_dict_specimen_type_main m
ON f.specimen_type_id = m.specimen_type_id
AND f.sys_soid = m.sys_soid
AND f.hosp_scope_soid = m.hosp_scope_soid
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_specimen_type_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_specimen_type_main;
```

## 子作业 9 (job516932993060169730 - MEDTECH_LAB_DICT_TEST_CAT_60_公版)

目标表：PUBLIC.MEDTECH_LAB_DICT_TEST_CAT


```sql
-- ============================================================
-- MEDTECH_LAB_DICT_TEST_CAT 临床检验专业60 HDW字典表抽取脚本
-- 业务基线: 医技检验质控作业组 MEDTECH_LAB_DICT_TEST_CAT job_id 493922478139078658
-- 目标契约: HOSPITAL_HDW_GA2604 public 实时元数据
-- 源表: ods_wn_lis.slave   旧库源表: slave
-- 字典过滤: src.subsyscode IN ('LIMS',
     'BIS') 
AND src.classcode = '检验分类'
-- 装载口径: 按 lake_modified_at 增量捕获主键，先按主键删除再插入
-- 空源保护: 源端无增量记录时主键临时表为空，不会删除目标存量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_cat_main;
CREATE TABLE tmp.tmp_medtech_lab_dict_test_cat_main
(
test_cat_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
PRIMARY KEY (test_cat_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_test_cat_main
(
test_cat_id,
sys_soid,
hosp_scope_soid
)
SELECT DISTINCT
src.slaveno::varchar(64) AS test_cat_id,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '检验分类'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_cat_final;
CREATE TABLE tmp.tmp_medtech_lab_dict_test_cat_final
(
test_cat_id varchar(64),
test_cat_no varchar(64),
test_cat_name varchar(2000),
remark varchar(2000),
current_status varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (test_cat_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_test_cat_final
(
test_cat_id,
test_cat_no,
test_cat_name,
remark,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at,
local_table_created_at
)
SELECT DISTINCT
src.slaveno::varchar(64) AS test_cat_id,
src.slaveno::varchar(64) AS test_cat_no,
src.slavename::varchar(2000) AS test_cat_name,
src.remark::varchar(2000) AS remark,
CASE 
WHEN COALESCE(src.stopflag,
     '0') = '0' 
THEN '1' 
ELSE '2' 
END::varchar(64) AS current_status,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
bop.id AS hospital_soid,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(src.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
CAST(src.lake_modified_at AS varchar(64)) AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM ods_wn_lis.slave src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE src.subsyscode IN ('LIMS',
     'BIS')
AND src.classcode = '检验分类'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DELETE 
FROM public.MEDTECH_LAB_DICT_TEST_CAT t
USING tmp.tmp_medtech_lab_dict_test_cat_main m
WHERE
t.test_cat_id = m.test_cat_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_LAB_DICT_TEST_CAT
(
test_cat_id,
test_cat_no,
test_cat_name,
remark,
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
f.test_cat_id AS test_cat_id,
f.test_cat_no AS test_cat_no,
f.test_cat_name AS test_cat_name,
f.remark AS remark,
f.current_status AS current_status,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_lab_dict_test_cat_final f
INNER JOIN tmp.tmp_medtech_lab_dict_test_cat_main m
ON f.test_cat_id = m.test_cat_id
AND f.sys_soid = m.sys_soid
AND f.hosp_scope_soid = m.hosp_scope_soid
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_cat_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_cat_main;
```

## 子作业 10 (job516932995207653377 - MEDTECH_LAB_DICT_TEST_CHARGE_SET_60_公版)

目标表：PUBLIC.MEDTECH_LAB_DICT_TEST_CHARGE_SET


```sql
-- ============================================================
-- MEDTECH_LAB_DICT_TEST_CHARGE_SET 临床检验专业60 HDW字典表抽取脚本
-- 业务基线: 医技检验质控作业组 MEDTECH_LAB_DICT_TEST_CHARGE_SET job_id 493922755164469250
-- 目标契约: HOSPITAL_HDW_GA2604 public 实时元数据
-- 源表: ods_wn_lis.lis_hisitem   旧库源表: lis_hisitem
-- 字典过滤: COALESCE(src.materialflag,
     '') IN ('',
     '0') 
AND src.barcodeflag = '1' 
AND src.itemtype <> '9'
-- 装载口径: 按 lake_modified_at 增量捕获主键，先按主键删除再插入
-- 空源保护: 源端无增量记录时主键临时表为空，不会删除目标存量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_charge_set_main;
CREATE TABLE tmp.tmp_medtech_lab_dict_test_charge_set_main
(
his_charging_item_group_id varchar(512),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
PRIMARY KEY (his_charging_item_group_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_test_charge_set_main
(
his_charging_item_group_id,
sys_soid,
hosp_scope_soid
)
SELECT DISTINCT
src.lisordercode::varchar(512) AS his_charging_item_group_id,
'WN_LIS' AS sys_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid
FROM ods_wn_lis.lis_hisitem src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE COALESCE(src.materialflag,
     '') IN ('',
     '0')
AND src.barcodeflag = '1'
AND src.itemtype <> '9'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_charge_set_final;
CREATE TABLE tmp.tmp_medtech_lab_dict_test_charge_set_final
(
his_charging_item_group_id varchar(512),
his_charging_item_group_no varchar(512),
his_charging_item_group_name varchar(4000),
remark varchar(2000),
current_status varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (his_charging_item_group_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_test_charge_set_final
(
his_charging_item_group_id,
his_charging_item_group_no,
his_charging_item_group_name,
remark,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at,
local_table_created_at
)
SELECT DISTINCT
src.lisordercode::varchar(512) AS his_charging_item_group_id,
src.lisordercode::varchar(512) AS his_charging_item_group_no,
src.hisordername::varchar(4000) AS his_charging_item_group_name,
NULL::varchar(2000) AS remark,
CASE 
WHEN COALESCE(src.stopflag,
     '0') = '0' 
THEN '1' 
ELSE '2' 
END::varchar(64) AS current_status,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
bop.id AS hospital_soid,
'WN_LIS' AS sys_soid,
COALESCE(src.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
CAST(src.lake_modified_at AS varchar(64)) AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM ods_wn_lis.lis_hisitem src
INNER JOIN public.basedata_organization bop
ON src.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE COALESCE(src.materialflag,
     '') IN ('',
     '0')
AND src.barcodeflag = '1'
AND src.itemtype <> '9'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DELETE 
FROM public.MEDTECH_LAB_DICT_TEST_CHARGE_SET t
USING tmp.tmp_medtech_lab_dict_test_charge_set_main m
WHERE
t.his_charging_item_group_id = m.his_charging_item_group_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_LAB_DICT_TEST_CHARGE_SET
(
his_charging_item_group_id,
his_charging_item_group_no,
his_charging_item_group_name,
remark,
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
f.his_charging_item_group_id AS his_charging_item_group_id,
f.his_charging_item_group_no AS his_charging_item_group_no,
f.his_charging_item_group_name AS his_charging_item_group_name,
f.remark AS remark,
f.current_status AS current_status,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_lab_dict_test_charge_set_final f
INNER JOIN tmp.tmp_medtech_lab_dict_test_charge_set_main m
ON f.his_charging_item_group_id = m.his_charging_item_group_id
AND f.sys_soid = m.sys_soid
AND f.hosp_scope_soid = m.hosp_scope_soid
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_charge_set_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_charge_set_main;
```

## 子作业 11 (job516932999502620674 - MEDTECH_LAB_DICT_UNQUAL_SPC_GROUP_60_公版)

目标表：PUBLIC.MEDTECH_LAB_DICT_UNQUAL_SPC_GROUP


```sql
-- ============================================================
-- MEDTECH_LAB_DICT_UNQUAL_SPC_GROUP 临床检验专业60 HDW字典表抽取脚本
-- 业务基线: 医技检验质控作业组 MEDTECH_LAB_DICT_UNQUAL_SPC_GROUP job_id 493922948437997570
-- 目标契约: HOSPITAL_HDW_GA2604 public 实时元数据
-- 源表: ods_wn_lis.slave_p   旧库源表: slave_p
-- 字典过滤: src.classcode = '标本不合格分类'
-- 装载口径: 按 lake_modified_at 增量捕获主键，先按主键删除再插入
-- 空源保护: 源端无增量记录时主键临时表为空，不会删除目标存量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_unqual_spc_group_00_org_map;
CREATE TABLE tmp.tmp_medtech_lab_dict_unqual_spc_group_00_org_map
(
hosp_scope_soid varchar(64),
hospital_soid varchar(64)
);
INSERT INTO tmp.tmp_medtech_lab_dict_unqual_spc_group_00_org_map
(
hosp_scope_soid,
hospital_soid
)
SELECT
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
MIN(bop.id) AS hospital_soid
FROM public.basedata_organization bop
WHERE bop.is_del = '0'
AND (
bop.code IN (
SELECT hospitalcode 
FROM ods_wn_lis.lis_item)
OR bop.code IN (
SELECT hospitalcode 
FROM ods_wn_lis.lis_instrument)
OR bop.code IN (
SELECT hospitalcode 
FROM ods_wn_lis.lis_institem)
OR bop.code IN (
SELECT hospitalcode 
FROM ods_wn_lis.slave)
)
GROUP BY COALESCE(bop.parent_id,
     bop.id)
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_unqual_spc_group_main;
CREATE TABLE tmp.tmp_medtech_lab_dict_unqual_spc_group_main
(
unqual_spc_group_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
PRIMARY KEY (unqual_spc_group_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_unqual_spc_group_main
(
unqual_spc_group_id,
sys_soid,
hosp_scope_soid
)
SELECT DISTINCT
src.slaveno::varchar(64) AS unqual_spc_group_id,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
org_map.hosp_scope_soid AS hosp_scope_soid
FROM ods_wn_lis.slave_p src
CROSS 
JOIN tmp.tmp_medtech_lab_dict_unqual_spc_group_00_org_map org_map
WHERE src.classcode = '标本不合格分类'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_unqual_spc_group_final;
CREATE TABLE tmp.tmp_medtech_lab_dict_unqual_spc_group_final
(
unqual_spc_group_id varchar(64),
unqual_spc_group_no varchar(64),
unqual_spc_group_name varchar(2000),
remark varchar(2000),
current_status varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (unqual_spc_group_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lab_dict_unqual_spc_group_final
(
unqual_spc_group_id,
unqual_spc_group_no,
unqual_spc_group_name,
remark,
current_status,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at,
local_table_created_at
)
SELECT DISTINCT
src.slaveno::varchar(64) AS unqual_spc_group_id,
src.slaveno::varchar(64) AS unqual_spc_group_no,
src.slavename::varchar(2000) AS unqual_spc_group_name,
src.remark::varchar(2000) AS remark,
'1'::varchar(64) AS current_status,
org_map.hosp_scope_soid AS hosp_scope_soid,
org_map.hospital_soid AS hospital_soid,
CASE 
WHEN src.subsyscode = 'BIS' 
THEN 'WN_SX' 
ELSE 'WN_LIS' 
END AS sys_soid,
COALESCE(src.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
CAST(src.lake_modified_at AS varchar(64)) AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM ods_wn_lis.slave_p src
CROSS 
JOIN tmp.tmp_medtech_lab_dict_unqual_spc_group_00_org_map org_map
WHERE src.classcode = '标本不合格分类'
AND src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DELETE 
FROM public.MEDTECH_LAB_DICT_UNQUAL_SPC_GROUP t
USING tmp.tmp_medtech_lab_dict_unqual_spc_group_main m
WHERE
t.unqual_spc_group_id = m.unqual_spc_group_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_LAB_DICT_UNQUAL_SPC_GROUP
(
unqual_spc_group_id,
unqual_spc_group_no,
unqual_spc_group_name,
remark,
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
f.unqual_spc_group_id AS unqual_spc_group_id,
f.unqual_spc_group_no AS unqual_spc_group_no,
f.unqual_spc_group_name AS unqual_spc_group_name,
f.remark AS remark,
f.current_status AS current_status,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_lab_dict_unqual_spc_group_final f
INNER JOIN tmp.tmp_medtech_lab_dict_unqual_spc_group_main m
ON f.unqual_spc_group_id = m.unqual_spc_group_id
AND f.sys_soid = m.sys_soid
AND f.hosp_scope_soid = m.hosp_scope_soid
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_unqual_spc_group_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_unqual_spc_group_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_unqual_spc_group_00_org_map;
```

## 子作业 12 (job535988756144128 - medtech_lis_item_meas_abn_rpt)

目标表：PUBLIC.MEDTECH_LIS_ITEM_MEAS_ABN_RPT


```sql
-- ============================================================
-- MEDTECH_LIS_ITEM_MEAS_ABN_RPT 临床检验专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_LIS_ITEM_MEAS_ABN_RPT
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_lis）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
-- 业务基线: outputs/01 质量指标核查协作_临床检验ODS_SQL补全.xlsx 临床检验!S28（ODS_SQL 列）
-- 指标: LAB_SPT_TST_ITM_DCNT_OFR_IQC_CV_FAIL 室内质控变异系数高于要求的检验项目数
-- 目标契约: HOSPITAL_HDW_GA2604 public.MEDTECH_LIS_ITEM_MEAS_ABN_RPT（DDL 34 字段）
--   主键 REPORT_DETAIL_ID + STAT_DATE_AT + SYS_SOID + HOSP_SCOPE_SOID
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 一、ODS_SQL 分步对照（临床检验!S28 ODS_SQL）
--   ODS_SQL 语句                                    ->  本脚本实现
--   --------------------------------------------        ------------------------------------------------
--   v_qc_testtarget 展开（有效期＝下一条靶值起点）    ->  _00_lot + _00_tt + _00_tt_end + _00_tt_lot（步骤 0）
--   target 非空、各源 lake_del_flag = 0 过滤          ->  _00_tt_end、_01_lot、_02_qcres 的条件（步骤 0）
--   #lotInfoAndResultTemp 建表并灌数                  ->  _01_lot 的 CREATE 与 INSERT（步骤 1）
--   delete 未配置各水平允许 CV 的批次                 ->  DELETE 条件 teacvtemp 为空（步骤 1.1）
--   delete 无 TEACV 且 TEACVTEMP 含 "/" 的批次        ->  DELETE 条件 teacv 为空且 teacvtemp 含 "/"（步骤 1.2）
--   update TEACV = TEACVTEMP（无 "/"）                ->  UPDATE 无 "/" 分支（步骤 1.3）
--   update TEACV = (1/2) * TEACV（含 "/"）            ->  UPDATE 含 "/" 分支（步骤 1.4）
--   #QcResultList 建表并灌数                          ->  _02_qcres（步骤 2）
--   update 2.1 AVGTARGET                              ->  _03_cv 的 AVG（步骤 2.1）
--   update 2.2 AVGSD、TESTCOUNT                       ->  _03_cv 的 STDDEV_SAMP、COUNT（步骤 2.2）
--   update 2.3 AVGCV = 100*SD/均值                    ->  _04_lot_cv 的 AVGCV 表达式（步骤 2.3）
--   LotCvGroup 按 INSTID/ITEMCODE/LEVELCODE 取 MAX    ->  _04_lot_cv 的 
GROUP BY 与 MAX（步骤 3）
--   
WHERE COMBINEDCV > convert(numeric(9,
    2),
    TEACV)    ->  _04_lot_cv 的 
HAVING（步骤 3.1）
--   select COUNT(DISTINCT ITEMCODE + INSTID)          ->  明细落表，分子计数口径见第五节注释
-- ============================================================
-- 二、口径要点（与 ODS_SQL 逐条一致）
-- 1. 输出粒度：INSTID + ITEMCODE + LEVELCODE，各批次（TESTID）先算累计 CV 再取 MAX。
-- 2. 靶值有效期：现场无 V_QC_TESTTARGET 视图，按 ODS_SQL 展开为
--    qc_testtarget + qc_lot，有效期取「同项目同仪器同质控品下一条 target 非空靶值的 startdate」，
--    无下一条按 2100-01-01 兜底。qc_testtarget.enddate 原列不参与判断，与 ODS_SQL 一致。
-- 3. 靶值有效性：qc_testtarget.target IS NOT NULL，且 qc_testtarget、qc_lot、qc_lotbaseinfo、
--    qc_result、qc_lotitem、lis_institem、qc_itemtea、lis_instrument 均要求 lake_del_flag = 0。
-- 4. TEACV、TEACVTEMP 按源脚本 VARCHAR(20) 定义保留为字符型；
--    TEACVTEMP 取 QC_ITEMTEA 的水平 CV：LEVELCODE=1 取 CV1、=2 取 CV2、其余取 CV3。
-- 5. 步骤 1.4 与源脚本完全一致：源脚本用
--    CONVERT(NUMERIC,
    STUFF('1/2',
    2,
    2,
    '')) / CONVERT(NUMERIC,
    STUFF('1/2',
    1,
    2,
    ''))，恒等于 1/2，
--    本脚本按 1/2 落地，未改写源脚本的固定比例；另加数值型守卫避免脏数据中断作业。
-- 6. 质控结果有效条件：步骤 1 用 COALESCE(qc_result.status,
    0) = 0，步骤 2 用 <> 1。
-- 7. 靶值统计方式 SNZK_1002：源脚本先赋默认值 2 再读系统设置，本脚本按默认值 2 落地，
--    即 COALESCE(qc_result.qc3sd,
    0) = 0。若院方设置 1 或 3，需改 _02_qcres 的状态条件。
-- 8. 质控值取值：QC_LOTITEM.LOG10FLAG = 1 取 QC_RESULT.LOG10VALUE，否则取 USERVALUE。
-- 9. 多批次合并 SJFX_0009：源脚本本段只实现「同项目+仪器+水平取 MAX(AVGCV)」分支，
--    样本量加权与方差加权 pooled 公式在其存储过程中未落地，本脚本同样只做 MAX，不补未实现分支。
-- 10. 明细分支不含检验科与应开展业务过滤，本脚本严格保持不加。ODS_SQL 同一单元格中的
--     检验科标志（sys_dept.deptname）与应开展条件标志（lis_item.stopflag）属于分子计数语句的分支，
--     不在本明细表落地。
-- 11. 源脚本按 @sBegTime、@sEndTime、@sHospCode 固定统计期与单一机构取数；本抽取为增量脚本，
--     按 lake_modified_at 增量捕获后不做固定统计期与单机构裁剪，统计期由 BI 侧按 STAT_DATE_AT
--     与检测日期还原，机构由 HOSPITAL_SOID、HOSP_SCOPE_SOID 还原。
-- 12. 源脚本用 UPDATE 回填 #lotInfoAndResultTemp 的 AVGTARGET、AVGSD、TESTCOUNT、AVGCV；
--     本脚本按模板禁止派生表子查询的要求，改为独立临时表 03_cv 等价承载，未改变计算口径。
-- 13. LEVELNAME 严格按 ODS_SQL 的 
CASE 输出：1=低、2=中、3=高，其余水平无枚举值输出空值。
-- ============================================================
-- 三、字段类型差异处理（先物化，不在 
JOIN ON 内转换）
--   qc_result.lotid、qc_lot.lotid 为整型，qc_testtarget.lotid 为字符型；
--   qc_lotbaseinfo.lotbaseid 为整型，qc_testtarget.lotbaseid 与 qc_lotitem.lotbaseid 为字符型。
--   差异在 _00_ 上游临时表物化为 lot_id_text、lot_base_id_text 后再等值关联。
-- ============================================================
-- SOURCE_NOTE（现场 HOSPITAL_HDW_GA2604 ods_wn_lis 逐表核验字段数）:
--   qc_result 33、qc_testtarget 17、qc_lot 14、qc_lotbaseinfo 25、qc_lotitem 38、
--   qc_itemtea 20、lis_institem 92、lis_instrument 141、qc_losecontrol 36、sys_dept 21，
--   均带 lake_modified_at 与 lake_del_flag。
--   v_qc_testtarget 为视图（现场未部署），本脚本按组成拆解为 qc_testtarget + qc_lot + qc_lotbaseinfo。
-- ============================================================
-- NOT_DEPLOYED: 目标表 public.MEDTECH_LIS_ITEM_MEAS_ABN_RPT 当前在现场 GA2604 尚未创建
--   （需求号 266173，DDL 随 PL_61118_V24_20240102 提供）。上线前需先执行该 DDL。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lot;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lot
(
hospital_code varchar(64),
lot_id_text varchar(64),
lot_base_id_text varchar(64),
level_code integer,
lake_del_flag integer,
lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lot
(
hospital_code,
lot_id_text,
lot_base_id_text,
level_code,
lake_del_flag,
lake_modified_at
)
SELECT
CAST(ql.hospitalcode AS VARCHAR(64)) AS hospital_code,
CAST(ql.lotid AS VARCHAR(64)) AS lot_id_text,
CAST(ql.lotbaseid AS VARCHAR(64)) AS lot_base_id_text,
ql.levelcode AS level_code,
ql.lake_del_flag AS lake_del_flag,
ql.lake_modified_at AS lake_modified_at
FROM ods_wn_lis.qc_lot ql
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_01_lot_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lot
(
hospital_code,
lot_id_text,
lot_base_id_text
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotbase;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotbase
(
lot_base_id_text varchar(64),
lot_base_name varchar(128),
lot_base_code varchar(64),
lake_del_flag integer,
lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotbase
(
lot_base_id_text,
lot_base_name,
lot_base_code,
lake_del_flag,
lake_modified_at
)
SELECT
CAST(lb.lotbaseid AS VARCHAR(64)) AS lot_base_id_text,
CAST(lb.lotbasename AS VARCHAR(128)) AS lot_base_name,
CAST(lb.lotbasecode AS VARCHAR(64)) AS lot_base_code,
lb.lake_del_flag AS lake_del_flag,
lb.lake_modified_at AS lake_modified_at
FROM ods_wn_lis.qc_lotbaseinfo lb
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_02_lotbase_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotbase
(
lot_base_id_text
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt
(
test_id integer,
item_code varchar(64),
inst_id integer,
lot_id_text varchar(64),
lot_base_id_text varchar(64),
start_at timestamp,
target_value numeric,
lake_del_flag integer,
lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt
(
test_id,
item_code,
inst_id,
lot_id_text,
lot_base_id_text,
start_at,
target_value,
lake_del_flag,
lake_modified_at
)
SELECT
tt.testid AS test_id,
CAST(tt.itemcode AS VARCHAR(64)) AS item_code,
tt.instid AS inst_id,
CAST(tt.lotid AS VARCHAR(64)) AS lot_id_text,
CAST(tt.lotbaseid AS VARCHAR(64)) AS lot_base_id_text,
tt.startdate AS start_at,
tt.target AS target_value,
tt.lake_del_flag AS lake_del_flag,
tt.lake_modified_at AS lake_modified_at
FROM ods_wn_lis.qc_testtarget tt
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_03_tt_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt
(
test_id
);
-- ============================================================
-- 步骤 0：靶值有效期（V_QC_TESTTARGET 展开）
--   仅取 target 非空且未逻辑删除的靶值，按项目+仪器+质控品排序取下一个起始日期为有效期终点
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_end;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_end
(
test_id integer,
end_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_end
(
test_id,
end_at
)
SELECT
t.test_id AS test_id,
COALESCE(
LEAD(t.start_at) OVER (
PARTITION BY t.item_code,
     t.inst_id,
     t.lot_id_text,
     t.lot_base_id_text
ORDER BY t.start_at,
     t.test_id
),
CAST('2100-01-01 00:00:00' AS timestamp)
) AS end_at
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt t
WHERE
t.target_value IS NOT NULL
AND COALESCE(t.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_04_tt_end_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_end
(
test_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_lot;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_lot
(
test_id integer,
hospital_code varchar(64),
item_code varchar(64),
inst_id integer,
lot_id_text varchar(64),
lot_base_id_text varchar(64),
lot_base_name varchar(128),
lot_base_code varchar(64),
level_code integer,
start_at timestamp,
end_at timestamp,
lot_del_flag integer,
lotbase_del_flag integer,
lake_modified_at timestamp,
lot_lake_modified_at timestamp,
lotbase_lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_lot
(
test_id,
hospital_code,
item_code,
inst_id,
lot_id_text,
lot_base_id_text,
lot_base_name,
lot_base_code,
level_code,
start_at,
end_at,
lot_del_flag,
lotbase_del_flag,
lake_modified_at,
lot_lake_modified_at,
lotbase_lake_modified_at
)
SELECT
t.test_id AS test_id,
ml.hospital_code AS hospital_code,
t.item_code AS item_code,
t.inst_id AS inst_id,
t.lot_id_text AS lot_id_text,
t.lot_base_id_text AS lot_base_id_text,
lb.lot_base_name AS lot_base_name,
lb.lot_base_code AS lot_base_code,
COALESCE(ml.level_code,
     0) AS level_code,
t.start_at AS start_at,
e.end_at AS end_at,
ml.lake_del_flag AS lot_del_flag,
lb.lake_del_flag AS lotbase_del_flag,
t.lake_modified_at AS lake_modified_at,
ml.lake_modified_at AS lot_lake_modified_at,
lb.lake_modified_at AS lotbase_lake_modified_at
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt t
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_end e
ON e.test_id = t.test_id
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lot ml
ON ml.lot_id_text = t.lot_id_text
AND ml.lot_base_id_text = t.lot_base_id_text
LEFT JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotbase lb
ON lb.lot_base_id_text = t.lot_base_id_text
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_05_tt_lot_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_lot
(
item_code,
inst_id,
hospital_code,
level_code
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_qr;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_00_qr
(
result_no integer,
hospital_code varchar(64),
item_code varchar(64),
inst_id integer,
lot_id_text varchar(64),
test_date date,
user_value numeric(14,
    4),
log10_value numeric(14,
    4),
status_code integer,
qc_status integer,
qc3sd integer,
lake_del_flag integer,
lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_00_qr
(
result_no,
hospital_code,
item_code,
inst_id,
lot_id_text,
test_date,
user_value,
log10_value,
status_code,
qc_status,
qc3sd,
lake_del_flag,
lake_modified_at
)
SELECT
qr.resultno AS result_no,
CAST(qr.hospitalcode AS VARCHAR(64)) AS hospital_code,
CAST(qr.itemcode AS VARCHAR(64)) AS item_code,
qr.instid AS inst_id,
CAST(qr.lotid AS VARCHAR(64)) AS lot_id_text,
qr.testdate AS test_date,
qr.uservalue AS user_value,
qr.log10value AS log10_value,
qr.status AS status_code,
qr.qcstatus AS qc_status,
qr.qc3sd AS qc3sd,
qr.lake_del_flag AS lake_del_flag,
qr.lake_modified_at AS lake_modified_at
FROM ods_wn_lis.qc_result qr
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_06_qr_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_00_qr
(
hospital_code,
item_code,
inst_id,
lot_id_text
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotitem;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotitem
(
hospital_code varchar(64),
item_code varchar(64),
inst_id integer,
lot_base_id_text varchar(64),
item_no varchar(64),
item_name varchar(128),
pre_value varchar(60),
log10_flag integer,
lake_del_flag integer,
lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotitem
(
hospital_code,
item_code,
inst_id,
lot_base_id_text,
item_no,
item_name,
pre_value,
log10_flag,
lake_del_flag,
lake_modified_at
)
SELECT
CAST(li.hospitalcode AS VARCHAR(64)) AS hospital_code,
CAST(li.itemcode AS VARCHAR(64)) AS item_code,
li.instid AS inst_id,
CAST(li.lotbaseid AS VARCHAR(64)) AS lot_base_id_text,
CAST(li.itemnum AS VARCHAR(64)) AS item_no,
CAST(li.itemname AS VARCHAR(128)) AS item_name,
CAST(li.prevalue AS VARCHAR(60)) AS pre_value,
li.log10flag AS log10_flag,
li.lake_del_flag AS lake_del_flag,
li.lake_modified_at AS lake_modified_at
FROM ods_wn_lis.qc_lotitem li
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_07_lotitem_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotitem
(
hospital_code,
item_code,
inst_id,
lot_base_id_text
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_institem;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_00_institem
(
hospital_code varchar(64),
item_code varchar(64),
inst_id integer,
lake_del_flag integer,
lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_00_institem
(
hospital_code,
item_code,
inst_id,
lake_del_flag,
lake_modified_at
)
SELECT
CAST(si.hospitalcode AS VARCHAR(64)) AS hospital_code,
CAST(si.itemcode AS VARCHAR(64)) AS item_code,
si.instid AS inst_id,
si.lake_del_flag AS lake_del_flag,
si.lake_modified_at AS lake_modified_at
FROM ods_wn_lis.lis_institem si
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_08_institem_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_00_institem
(
hospital_code,
item_code,
inst_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_ins;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_00_ins
(
inst_id integer,
hospital_code varchar(64),
inst_code varchar(64),
inst_name varchar(128),
dept_no_text varchar(64),
lake_del_flag integer,
lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_00_ins
(
inst_id,
hospital_code,
inst_code,
inst_name,
dept_no_text,
lake_del_flag,
lake_modified_at
)
SELECT
it.instid AS inst_id,
CAST(it.hospitalcode AS VARCHAR(64)) AS hospital_code,
CAST(it.instcode AS VARCHAR(64)) AS inst_code,
CAST(it.instname AS VARCHAR(128)) AS inst_name,
CAST(it.deptno AS VARCHAR(64)) AS dept_no_text,
it.lake_del_flag AS lake_del_flag,
it.lake_modified_at AS lake_modified_at
FROM ods_wn_lis.lis_instrument it
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_09_ins_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_00_ins
(
hospital_code,
inst_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lose;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lose
(
result_no integer,
operator_code varchar(60),
lake_del_flag integer,
lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lose
(
result_no,
operator_code,
lake_del_flag,
lake_modified_at
)
SELECT
lc.resultno AS result_no,
CAST(lc.operatorcode AS VARCHAR(60)) AS operator_code,
lc.lake_del_flag AS lake_del_flag,
lc.lake_modified_at AS lake_modified_at
FROM ods_wn_lis.qc_losecontrol lc
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_10_lose_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lose
(
result_no
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_dept;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_00_dept
(
hospital_code varchar(64),
dept_id_text varchar(64),
dept_code varchar(64),
dept_name varchar(128),
lake_del_flag integer,
lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_00_dept
(
hospital_code,
dept_id_text,
dept_code,
dept_name,
lake_del_flag,
lake_modified_at
)
SELECT
CAST(sd.hospitalcode AS VARCHAR(64)) AS hospital_code,
CAST(sd.deptid AS VARCHAR(64)) AS dept_id_text,
CAST(sd.deptcode AS VARCHAR(64)) AS dept_code,
CAST(sd.deptname AS VARCHAR(128)) AS dept_name,
sd.lake_del_flag AS lake_del_flag,
sd.lake_modified_at AS lake_modified_at
FROM ods_wn_lis.sys_dept sd
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_11_dept_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_00_dept
(
hospital_code,
dept_id_text
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_main;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_main
(
report_detail_id varchar(64),
stat_date_at varchar(8),
item_code varchar(64),
inst_id integer,
level_code integer,
hospital_soid_text varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_main
(
report_detail_id,
stat_date_at,
item_code,
inst_id,
level_code,
hospital_soid_text,
hosp_scope_soid,
hospital_soid,
sys_soid
)
SELECT
'CVABN_' || LEFT(t.item_code,
     30) || '_' || CAST(t.inst_id AS VARCHAR(20)) || '_' || CAST(COALESCE(t.level_code,
     0) AS VARCHAR(20)) AS report_detail_id,
CAST(TO_CHAR(MAX(t.start_at),
     'YYYYMMDD') AS VARCHAR(8)) AS stat_date_at,
t.item_code AS item_code,
t.inst_id AS inst_id,
COALESCE(t.level_code,
     0) AS level_code,
t.hospital_code AS hospital_soid_text,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
'WN_LIS' AS sys_soid
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_lot t
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_qr r
ON r.hospital_code = t.hospital_code
AND r.inst_id = t.inst_id
AND r.item_code = t.item_code
AND r.lot_id_text = t.lot_id_text
AND r.test_date >= t.start_at
AND r.test_date < t.end_at
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotitem li
ON li.hospital_code = t.hospital_code
AND li.inst_id = t.inst_id
AND li.item_code = t.item_code
AND li.lot_base_id_text = t.lot_base_id_text
INNER JOIN ods_wn_lis.qc_itemtea ia
ON ia.instid = t.inst_id
AND ia.itemcode = t.item_code
LEFT JOIN public.basedata_organization org
ON t.hospital_code = org.code
AND org.is_del = '0'
LEFT JOIN public.basedata_organization hos
ON t.hospital_code = hos.code
AND hos.is_del = '0'
WHERE
(
t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lot_lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lotbase_lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR li.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ia.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
GROUP BY
t.item_code,
t.inst_id,
COALESCE(t.level_code,
     0),
t.hospital_code,
org.id,
hos.id
UNION
SELECT
'CVABN_' || LEFT(t.item_code,
     30) || '_' || CAST(t.inst_id AS VARCHAR(20)) || '_' || CAST(COALESCE(t.level_code,
     0) AS VARCHAR(20)) AS report_detail_id,
CAST(TO_CHAR(MAX(t.start_at),
     'YYYYMMDD') AS VARCHAR(8)) AS stat_date_at,
t.item_code AS item_code,
t.inst_id AS inst_id,
COALESCE(t.level_code,
     0) AS level_code,
t.hospital_code AS hospital_soid_text,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
'WN_LIS' AS sys_soid
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_lot t
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_qr r
ON r.hospital_code = t.hospital_code
AND r.inst_id = t.inst_id
AND r.item_code = t.item_code
AND r.lot_id_text = t.lot_id_text
AND r.test_date >= t.start_at
AND r.test_date < t.end_at
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_institem si
ON si.hospital_code = t.hospital_code
AND si.inst_id = t.inst_id
AND si.item_code = t.item_code
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lose lc
ON lc.result_no = r.result_no
LEFT JOIN public.basedata_organization org
ON t.hospital_code = org.code
AND org.is_del = '0'
LEFT JOIN public.basedata_organization hos
ON t.hospital_code = hos.code
AND hos.is_del = '0'
WHERE
(
t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lot_lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lotbase_lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR si.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR lc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
GROUP BY
t.item_code,
t.inst_id,
COALESCE(t.level_code,
     0),
t.hospital_code,
org.id,
hos.id
UNION
SELECT
'CVABN_' || LEFT(t.item_code,
     30) || '_' || CAST(t.inst_id AS VARCHAR(20)) || '_' || CAST(COALESCE(t.level_code,
     0) AS VARCHAR(20)) AS report_detail_id,
CAST(TO_CHAR(MAX(t.start_at),
     'YYYYMMDD') AS VARCHAR(8)) AS stat_date_at,
t.item_code AS item_code,
t.inst_id AS inst_id,
COALESCE(t.level_code,
     0) AS level_code,
t.hospital_code AS hospital_soid_text,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
'WN_LIS' AS sys_soid
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_lot t
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_qr r
ON r.hospital_code = t.hospital_code
AND r.inst_id = t.inst_id
AND r.item_code = t.item_code
AND r.lot_id_text = t.lot_id_text
AND r.test_date >= t.start_at
AND r.test_date < t.end_at
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_ins ins
ON ins.hospital_code = t.hospital_code
AND ins.inst_id = t.inst_id
LEFT JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_dept dd
ON dd.hospital_code = ins.hospital_code
AND dd.dept_id_text = ins.dept_no_text
LEFT JOIN public.basedata_organization org
ON t.hospital_code = org.code
AND org.is_del = '0'
LEFT JOIN public.basedata_organization hos
ON t.hospital_code = hos.code
AND hos.is_del = '0'
WHERE
(
t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lot_lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lotbase_lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ins.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR dd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
GROUP BY
t.item_code,
t.inst_id,
COALESCE(t.level_code,
     0),
t.hospital_code,
org.id,
hos.id
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_12_main_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_main
(
report_detail_id,
stat_date_at,
sys_soid,
hosp_scope_soid
);
-- ============================================================
-- 步骤 1：#lotInfoAndResultTemp 建表并灌数
--   ODS_SQL 列：LOTBASENAME、LOTBASECODE、TESTID、ITEMCODE、ITEMNAME、LEVELCODE、INSTID、TEACV、TEACVTEMP
--   本脚本另带 report_detail_id、hospital_code、stat_date_at、机构与系统字段，用于主键与增量回连
--   源侧有效性：qc_result.status = 0，靶值、批号、批号基础信息、质控项目、项目-仪器、仪器均未逻辑删除
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_01_lot;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_01_lot
(
report_detail_id varchar(64),
hospital_code varchar(64),
stat_date_at varchar(8),
lot_base_name varchar(128),
lot_base_code varchar(64),
test_id integer,
item_code varchar(64),
item_no varchar(64),
item_name varchar(128),
level_code integer,
inst_id integer,
teacv varchar(20),
teacvtemp varchar(20),
hospital_soid_text varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_01_lot
(
report_detail_id,
hospital_code,
stat_date_at,
lot_base_name,
lot_base_code,
test_id,
item_code,
item_no,
item_name,
level_code,
inst_id,
teacv,
teacvtemp,
hospital_soid_text,
hosp_scope_soid,
hospital_soid,
sys_soid
)
SELECT DISTINCT
m.report_detail_id AS report_detail_id,
v.hospital_code AS hospital_code,
m.stat_date_at AS stat_date_at,
v.lot_base_name AS lot_base_name,
v.lot_base_code AS lot_base_code,
v.test_id AS test_id,
v.item_code AS item_code,
b.item_no AS item_no,
b.item_name AS item_name,
v.level_code AS level_code,
v.inst_id AS inst_id,
CAST(i.teacv AS VARCHAR(20)) AS teacv,
CASE
WHEN v.level_code = 1 
THEN CAST(i.cv1 AS VARCHAR(20))
WHEN v.level_code = 2 
THEN CAST(i.cv2 AS VARCHAR(20))
ELSE CAST(i.cv3 AS VARCHAR(20))
END AS teacvtemp,
m.hospital_soid_text AS hospital_soid_text,
m.hosp_scope_soid AS hosp_scope_soid,
m.hospital_soid AS hospital_soid,
m.sys_soid AS sys_soid
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_main m
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_lot v
ON m.item_code = v.item_code
AND m.inst_id = v.inst_id
AND m.hospital_soid_text = v.hospital_code
AND m.level_code = v.level_code
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_qr a
ON a.hospital_code = v.hospital_code
AND a.item_code = v.item_code
AND a.inst_id = v.inst_id
AND a.lot_id_text = v.lot_id_text
AND a.test_date >= v.start_at
AND a.test_date < v.end_at
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotitem b
ON b.hospital_code = v.hospital_code
AND b.item_code = v.item_code
AND b.inst_id = v.inst_id
AND b.lot_base_id_text = v.lot_base_id_text
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_institem c
ON c.hospital_code = b.hospital_code
AND c.item_code = b.item_code
AND c.inst_id = b.inst_id
INNER JOIN ods_wn_lis.qc_itemtea i
ON i.itemcode = a.item_code
AND i.instid = a.inst_id
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_ins it
ON it.hospital_code = c.hospital_code
AND it.inst_id = c.inst_id
WHERE
COALESCE(a.status_code,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(it.lake_del_flag,
     0) = 0
AND COALESCE(v.lot_del_flag,
     0) = 0
AND COALESCE(v.lotbase_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_13_lot_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_01_lot
(
report_detail_id,
test_id
);
-- ============================================================
-- 步骤 1.1：删除没有配置目标各水平允许 CV 的批次，即 TEACVTEMP 为空
-- ============================================================
DELETE 
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_01_lot
WHERE
COALESCE(teacvtemp,
     '') = ''
;
-- ============================================================
-- 步骤 1.2：删除没有配置 TEACV 且 TEACVTEMP 为分母形式的批次
-- ============================================================
DELETE 
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_01_lot
WHERE
COALESCE(teacv,
     '') = ''
AND STRPOS(teacvtemp,
     '/') > 0
;
-- ============================================================
-- 步骤 1.3：TEACVTEMP 为数值形式时，目标 CV 取 TEACVTEMP
-- ============================================================
UPDATE tmp.tmp_medtech_lis_item_meas_abn_rpt_01_lot
SET teacv = teacvtemp
WHERE
STRPOS(teacvtemp,
     '/') <= 0
;
-- ============================================================
-- 步骤 1.4：TEACVTEMP 为分母形式时，目标 CV = (1/2) × TEACV
--   与源脚本 STUFF('1/2',
    2,
    2,
    '') / STUFF('1/2',
    1,
    2,
    '') 的固定比例一致
--   数值型守卫仅跳过无法转换的脏数据，避免作业中断
-- ============================================================
UPDATE tmp.tmp_medtech_lis_item_meas_abn_rpt_01_lot
SET teacv = CAST(CAST(CAST(1 AS NUMERIC(18,
    2)) / CAST(2 AS NUMERIC(18,
    2)) * CAST(teacv AS NUMERIC(18,
    2)) AS NUMERIC(18,
    2)) AS VARCHAR(20))
WHERE
STRPOS(teacvtemp,
     '/') > 0
AND teacv ~ '^[0-9]+(\.[0-9]+)?$'
;
-- ============================================================
-- 步骤 2：#QcResultList 建表并灌数
--   ODS_SQL 列：USERVALUE、ITEMCODE、QCSTATUS、STATUS、TESTID、PREVALUE、OPERATORCODE
--   与 ODS_SQL 一致：本步骤独立按质控结果重新关联靶值、质控品项目、项目-仪器、仪器、质控项目，
--   不受步骤 1.1、1.2 剔除影响，保证同一 TESTID 的均值与标准差覆盖全部有效质控结果
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_02_qcres;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_02_qcres
(
test_id integer,
item_code varchar(64),
qc_status integer,
status_code integer,
user_value numeric(14,
    4),
pre_value varchar(60),
operator_code varchar(60),
source_lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_02_qcres
(
test_id,
item_code,
qc_status,
status_code,
user_value,
pre_value,
operator_code,
source_lake_modified_at
)
SELECT
v.test_id AS test_id,
a.item_code AS item_code,
a.qc_status AS qc_status,
a.status_code AS status_code,
CASE
WHEN COALESCE(b.log10_flag,
     0) = 1 
THEN a.log10_value
ELSE a.user_value
END AS user_value,
b.pre_value AS pre_value,
CASE
WHEN COALESCE(d.lake_del_flag,
     0) = 0 
THEN d.operator_code
END AS operator_code,
a.lake_modified_at AS source_lake_modified_at
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_main m
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_lot v
ON m.item_code = v.item_code
AND m.inst_id = v.inst_id
AND m.hospital_soid_text = v.hospital_code
AND m.level_code = v.level_code
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_qr a
ON a.hospital_code = v.hospital_code
AND a.item_code = v.item_code
AND a.inst_id = v.inst_id
AND a.lot_id_text = v.lot_id_text
AND a.test_date >= v.start_at
AND a.test_date < v.end_at
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotitem b
ON b.hospital_code = v.hospital_code
AND b.item_code = v.item_code
AND b.inst_id = v.inst_id
AND b.lot_base_id_text = v.lot_base_id_text
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_institem c
ON c.hospital_code = b.hospital_code
AND c.item_code = b.item_code
AND c.inst_id = b.inst_id
INNER JOIN ods_wn_lis.qc_itemtea i
ON i.itemcode = a.item_code
AND i.instid = a.inst_id
INNER JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_ins it
ON it.hospital_code = c.hospital_code
AND it.inst_id = c.inst_id
LEFT JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lose d
ON d.result_no = a.result_no
WHERE
COALESCE(a.status_code,
     0) <> 1
AND COALESCE(a.qc3sd,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(it.lake_del_flag,
     0) = 0
AND COALESCE(v.lot_del_flag,
     0) = 0
AND COALESCE(v.lotbase_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_14_qcres_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_02_qcres
(
test_id
);
-- ============================================================
-- 步骤 2.1、2.2：按 TESTID 计算 AVGTARGET、AVGSD、TESTCOUNT
--   2.2 的 TESTCOUNT 为源脚本样本量中间列，本脚本按 ODS_SQL 保留，不参与超标判断
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_03_cv;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_03_cv
(
test_id integer,
avg_target numeric(14,
    4),
avg_sd numeric(18,
    4),
test_count integer,
source_lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_03_cv
(
test_id,
avg_target,
avg_sd,
test_count,
source_lake_modified_at
)
SELECT
q.test_id AS test_id,
AVG(q.user_value) AS avg_target,
STDDEV_SAMP(q.user_value) AS avg_sd,
COUNT(q.user_value) AS test_count,
MAX(q.source_lake_modified_at) AS source_lake_modified_at
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_02_qcres q
GROUP BY
q.test_id
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_15_cv_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_03_cv
(
test_id
);
-- ============================================================
-- 步骤 2.3、3、3.1：计算 AVGCV，按项目加仪器加水平合并取最大值，并筛选超标
--   2.3  AVGTARGET = 0 或 AVGSD 为空时 AVGCV 记 0
--   2.3  AVGCV = 100 × AVGSD / AVGTARGET，按 ODS_SQL 取 decimal(14,
    3)
--   3    
GROUP BY INSTID、ITEMCODE、LEVELCODE、TEACV，MAX(AVGCV) 为 COMBINEDCV
--   3.1  COMBINEDCV > 目标 CV（目标 CV 按 numeric(9,
    2) 折算）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_04_lot_cv;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_04_lot_cv
(
report_detail_id varchar(64),
stat_date_at varchar(8),
inst_id integer,
inst_code varchar(64),
inst_name varchar(128),
dept_no varchar(64),
dept_name varchar(128),
item_code varchar(64),
item_no varchar(64),
item_name varchar(128),
level_code integer,
teacv numeric(14,
    2),
combined_cv numeric(14,
    3),
hospital_soid_text varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
source_lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_04_lot_cv
(
report_detail_id,
stat_date_at,
inst_id,
inst_code,
inst_name,
dept_no,
dept_name,
item_code,
item_no,
item_name,
level_code,
teacv,
combined_cv,
hospital_soid_text,
hosp_scope_soid,
hospital_soid,
sys_soid,
source_lake_modified_at
)
SELECT
l.report_detail_id AS report_detail_id,
l.stat_date_at AS stat_date_at,
l.inst_id AS inst_id,
MAX(ins.inst_code) AS inst_code,
MAX(ins.inst_name) AS inst_name,
MAX(dd.dept_code) AS dept_no,
MAX(dd.dept_name) AS dept_name,
l.item_code AS item_code,
MAX(l.item_no) AS item_no,
MAX(l.item_name) AS item_name,
l.level_code AS level_code,
CAST(l.teacv AS NUMERIC(14,
    2)) AS teacv,
MAX(
CASE
WHEN COALESCE(cv.avg_target,
     0) = 0 
OR cv.avg_sd IS NULL 
THEN CAST(0 AS NUMERIC(14,
    3))
ELSE CAST(100 * cv.avg_sd / cv.avg_target AS NUMERIC(14,
    3))
END
) AS combined_cv,
l.hospital_soid_text AS hospital_soid_text,
l.hosp_scope_soid AS hosp_scope_soid,
l.hospital_soid AS hospital_soid,
l.sys_soid AS sys_soid,
MAX(cv.source_lake_modified_at) AS source_lake_modified_at
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_01_lot l
LEFT JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_ins ins
ON ins.hospital_code = l.hospital_code
AND ins.inst_id = l.inst_id
LEFT JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_00_dept dd
ON dd.hospital_code = ins.hospital_code
AND dd.dept_id_text = ins.dept_no_text
LEFT JOIN tmp.tmp_medtech_lis_item_meas_abn_rpt_03_cv cv
ON cv.test_id = l.test_id
WHERE
l.teacv ~ '^[0-9]+(\.[0-9]+)?$'
GROUP BY
l.report_detail_id,
l.stat_date_at,
l.inst_id,
l.item_code,
l.level_code,
l.teacv,
l.hospital_soid_text,
l.hosp_scope_soid,
l.hospital_soid,
l.sys_soid
HAVING
MAX(
CASE
WHEN COALESCE(cv.avg_target,
     0) = 0 
OR cv.avg_sd IS NULL 
THEN CAST(0 AS NUMERIC(14,
    3))
ELSE CAST(100 * cv.avg_sd / cv.avg_target AS NUMERIC(14,
    3))
END
) > CAST(l.teacv AS NUMERIC(9,
    2))
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_16_lot_cv_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_04_lot_cv
(
report_detail_id,
stat_date_at,
sys_soid,
hosp_scope_soid
);
-- ============================================================
-- 步骤 4：目标字段结果集
--   ODS_SQL 输出：INSTID、INSTNAME、ITEMCODE、ITEMNAME、LEVELNAME、TEACV、AVGCV
--   分子计数口径说明（ODS_SQL 末段）：同一项目任一仪器任一水平超标只计 1 次的写法为
--   COUNT(DISTINCT itemcode || instid)，本表按标签要求落超标明细，计数由 BI 侧按同样口径汇总
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_final;
CREATE TABLE tmp.tmp_medtech_lis_item_meas_abn_rpt_final
(
report_detail_id varchar(64),
stat_date_at varchar(8),
stat_type_no varchar(64),
stat_type_name varchar(64),
stat_source_no varchar(64),
stat_source_name varchar(64),
stat_dat_ver timestamp,
dept_id varchar(64),
dept_no varchar(64),
dept_name varchar(128),
inst_id varchar(64),
inst_name varchar(128),
inst_code varchar(64),
item_id varchar(64),
item_no varchar(64),
item_name varchar(128),
levelname varchar(20),
target_value varchar(20),
avgcv_value varchar(20),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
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
INSERT INTO tmp.tmp_medtech_lis_item_meas_abn_rpt_final
(
report_detail_id,
stat_date_at,
stat_type_no,
stat_type_name,
stat_source_no,
stat_source_name,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
inst_id,
inst_name,
inst_code,
item_id,
item_no,
item_name,
levelname,
target_value,
avgcv_value,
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
local_table_created_at
)
SELECT
g.report_detail_id AS report_detail_id,
g.stat_date_at AS stat_date_at,
'01' AS stat_type_no,
'日报' AS stat_type_name,
'01' AS stat_source_no,
'业务定期汇总' AS stat_source_name,
NOW() AS stat_dat_ver,
g.dept_no AS dept_id,
g.dept_no AS dept_no,
g.dept_name AS dept_name,
CAST(g.inst_id AS VARCHAR(64)) AS inst_id,
g.inst_name AS inst_name,
g.inst_code AS inst_code,
g.item_code AS item_id,
g.item_no AS item_no,
g.item_name AS item_name,
CASE
WHEN g.level_code = 1 
THEN '低'
WHEN g.level_code = 2 
THEN '中'
WHEN g.level_code = 3 
THEN '高'
END AS levelname,
CAST(g.teacv AS VARCHAR(20)) AS target_value,
CAST(ROUND(g.combined_cv,
     2) AS VARCHAR(20)) AS avgcv_value,
'1' AS current_status,
g.hospital_soid_text AS hospital_area_id,
g.hospital_soid_text AS hospital_area_no,
g.hosp_scope_soid AS hosp_scope_soid,
g.hospital_soid AS hospital_soid,
g.sys_soid AS sys_soid,
CAST(0 AS SMALLINT) AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
CAST(g.source_lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
CAST(NOW() AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_04_lot_cv g
;
CREATE INDEX idx_tmp_medtech_lis_item_meas_abn_rpt_17_final_key
ON tmp.tmp_medtech_lis_item_meas_abn_rpt_final
(
report_detail_id,
stat_date_at,
sys_soid,
hosp_scope_soid
);
DELETE 
FROM public.MEDTECH_LIS_ITEM_MEAS_ABN_RPT t
USING tmp.tmp_medtech_lis_item_meas_abn_rpt_main m
WHERE
t.REPORT_DETAIL_ID = m.report_detail_id
AND t.STAT_DATE_AT = m.stat_date_at
AND t.SYS_SOID = m.sys_soid
AND t.HOSP_SCOPE_SOID = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_LIS_ITEM_MEAS_ABN_RPT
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
INST_ID,
INST_NAME,
INST_CODE,
ITEM_ID,
ITEM_NO,
ITEM_NAME,
LEVELNAME,
TARGET_VALUE,
AVGCV_VALUE,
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
f.report_detail_id AS REPORT_DETAIL_ID,
     -- 报告明细标识，按项目加仪器加质控水平合成
f.stat_date_at AS STAT_DATE_AT,
     -- 报告统计日期，取靶值批次生效起始日期 YYYYMMDD
f.stat_type_no AS STAT_TYPE_NO,
     -- 统计报告类型编码，01 日报
f.stat_type_name AS STAT_TYPE_NAME,
     -- 统计报告类型名称
f.stat_source_no AS STAT_SOURCE_NO,
     -- 统计数据来源编码，01 业务定期汇总
f.stat_source_name AS STAT_SOURCE_NAME,
     -- 统计数据来源名称
f.stat_dat_ver AS STAT_DAT_VER,
     -- 报告刷新时间戳
f.dept_id AS DEPT_ID,
     -- 科室标识，取仪器所属科室编码
f.dept_no AS DEPT_NO,
     -- 科室编码
f.dept_name AS DEPT_NAME,
     -- 科室名称
f.inst_id AS INST_ID,
     -- 仪器标识，取检测系统主键
f.inst_name AS INST_NAME,
     -- 仪器名称
f.inst_code AS INST_CODE,
     -- 仪器代码
f.item_id AS ITEM_ID,
     -- 项目标识，取检验项目代码
f.item_no AS ITEM_NO,
     -- 项目编码
f.item_name AS ITEM_NAME,
     -- 项目名称
f.levelname AS LEVELNAME,
     -- 偏差水平，1低 2中 3高，其余水平无枚举值
f.target_value AS TARGET_VALUE,
     -- 目标值，TEACV 折算后的水平 CV 要求
f.avgcv_value AS AVGCV_VALUE,
     -- 平均CV值，合并 CV 最大值
f.current_status AS CURRENT_STATUS,
     -- 当前记录状态，1 启用
f.hospital_area_id AS HOSPITAL_AREA_ID,
     -- 院区标识，保留源机构代码文本
f.hospital_area_no AS HOSPITAL_AREA_NO,
     -- 院区编码
f.hosp_scope_soid AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID，取机构字典主键
f.hospital_soid AS HOSPITAL_SOID,
     -- 医院SOID，取院区字典主键
f.sys_soid AS SYS_SOID,
     -- 系统SOID
f.is_del AS IS_DEL,
     -- 逻辑删除
f.created_at AS CREATED_AT,
     -- 创建日期时间
f.modified_at AS MODIFIED_AT,
     -- 最后修改日期时间
f.sys_data_source AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.is_sync AS IS_SYNC,
     -- 是否同步
f.local_created_at AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.local_modified_at AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.source_table_created_at AS SOURCE_TABLE_CREATED_AT,
     -- 源表更新时间，取质控结果源表湖更新时间
f.local_table_created_at AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_medtech_lis_item_meas_abn_rpt_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_04_lot_cv;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_03_cv;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_02_qcres;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_01_lot;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_dept;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lose;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_ins;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_institem;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotitem;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_qr;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_lot;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt_end;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_tt;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lotbase;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_meas_abn_rpt_00_lot;
```

## 子作业 13 (job516932988765202435 - MEDTECH_LIS_ITEM_MEASURED_60_公版)

目标表：PUBLIC.MEDTECH_LIS_ITEM_MEASURED


```sql
-- ============================================================
-- MEDTECH_LIS_ITEM_MEASURED 临床检验专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_LIS_ITEM_MEASURED
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_lis）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 目标表业务名: 检验质量标签表_项目测量记录（目标契约以 HOSPITAL_HDW_GA2604 实时元数据为准）
-- 业务基线: 01 质量指标核查协作_临床检验ODS_SQL补全.xlsx 临床检验 ODS_SQL 列 S24-S29
-- 覆盖指标: RATE_LAB_SPT_ORD_ITM_DCNT_OFR_IQC、LAB_SPT_ORD_ITM_DCNT_OFR_IQC、LAB_SPT_ORD_ITM_DCNT_OFR、RATE_LAB_SPT_TST_ITM_DCNT_OFR_IQC_CV_FAIL、LAB_SPT_TST_ITM_DCNT_OFR_IQC_CV_FAIL、LAB_SPT_TST_ITM_DCNT_OFR_IQC_CV_REQ
-- 事实粒度: 一行一次室内质控测量（QC_RESULT.RESULTNO × 当日在效质控靶值 QC_TESTTARGET.TESTID）
-- 口径说明: 质控时间落在靶值启用区间 startdate 到下一档 startdate 之间时匹配该 TESTID（对应 S28 的 tt_seq / vt）
-- 口径说明: CV_VALUE 为实测 CV，取 100 乘样本标准差除以均值，样本剔除 status 为 1 与 3SD 剔除行（对应 S28 的 qc_res / res_stat / cv_calc）
-- 口径说明: TARGET_VALUE 为该质控水平的允许 CV，取 QC_ITEMTEA 按质控品水平对应的 CV1/CV2/CV3，分数形式乘 TEACV（对应 S28 的 lot_cv）
-- 口径说明: 实测 CV 与允许 CV 同表同行存放，CV_FAIL_FLAG 按 cv_value 大于 target_value 判定「任一水平超过要求」（对应 S28 的 lot_cv_group 判定）
-- 口径说明: CV_NEED_FLAG 取 QC_ITEMTEA 的 CV1/CV2/CV3 任一已配置（对应 S29）
-- 口径说明: LAB_DEPT_FLAG 检验科标志按院区非空判定（源数据来自检验 LIS，院区非空即归属检验科，对应检验科标志=是）
-- 口径说明: CURRENT_STATUS 取应开展条件，即 lis_item 与 lis_institem 均处于启用（对应 S26）
-- 目标表无列提示: IQC_REQ_FLAG 应开展标志与 IQC_DONE_FLAG 室内质控开展标志在本目标表无对应列，相关口径由 MEDTECH_LAB_DICT_ITEM 承载
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_org;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_00_org
(
org_code varchar(255),
org_id varchar(64),
org_parent_id varchar(64)
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_00_org
(
org_code,
org_id,
org_parent_id
)
SELECT DISTINCT ON (bop.code)
bop.code AS org_code,
bop.id AS org_id,
bop.parent_id AS org_parent_id
FROM public.basedata_organization bop
WHERE
bop.is_del = '0'
ORDER BY
bop.code,
bop.id DESC
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_lot;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_00_lot
(
hospitalcode varchar(64),
lotid_int integer,
lotbaseid_int integer,
levelcode integer,
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_00_lot
(
hospitalcode,
lotid_int,
lotbaseid_int,
levelcode,
lake_modified_at,
lake_del_flag
)
SELECT DISTINCT ON (lot.lotid)
lot.hospitalcode AS hospitalcode,
lot.lotid AS lotid_int,
lot.lotbaseid AS lotbaseid_int,
lot.levelcode AS levelcode,
lot.lake_modified_at AS lake_modified_at,
lot.lake_del_flag AS lake_del_flag
FROM ods_wn_lis.qc_lot lot
ORDER BY
lot.lotid,
lot.lake_modified_at DESC
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_lotitem;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_00_lotitem
(
hospitalcode varchar(64),
lotbaseid_int integer,
instid integer,
itemcode varchar(64),
log10flag integer,
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_00_lotitem
(
hospitalcode,
lotbaseid_int,
instid,
itemcode,
log10flag,
lake_modified_at,
lake_del_flag
)
SELECT DISTINCT ON (loti.hospitalcode,
     loti.lotbaseid,
     loti.instid,
     loti.itemcode)
loti.hospitalcode AS hospitalcode,
CASE
WHEN loti.lotbaseid ~ '^[0-9]+$' 
THEN CAST(loti.lotbaseid AS integer)
END AS lotbaseid_int,
loti.instid AS instid,
loti.itemcode AS itemcode,
loti.log10flag AS log10flag,
loti.lake_modified_at AS lake_modified_at,
loti.lake_del_flag AS lake_del_flag
FROM ods_wn_lis.qc_lotitem loti
ORDER BY
loti.hospitalcode,
loti.lotbaseid,
loti.instid,
loti.itemcode,
loti.lake_modified_at DESC
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_target_raw;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_00_target_raw
(
testid_int integer,
testid_text varchar(64),
instid integer,
itemcode varchar(64),
lotid_int integer,
lotbaseid_int integer,
startdate timestamp,
qc_target numeric(14,
    4),
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_00_target_raw
(
testid_int,
testid_text,
instid,
itemcode,
lotid_int,
lotbaseid_int,
startdate,
qc_target,
lake_modified_at,
lake_del_flag
)
SELECT
tt.testid AS testid_int,
CAST(tt.testid AS VARCHAR) AS testid_text,
tt.instid AS instid,
tt.itemcode AS itemcode,
CASE
WHEN tt.lotid ~ '^[0-9]+$' 
THEN CAST(tt.lotid AS integer)
END AS lotid_int,
CASE
WHEN tt.lotbaseid ~ '^[0-9]+$' 
THEN CAST(tt.lotbaseid AS integer)
END AS lotbaseid_int,
tt.startdate AS startdate,
tt.target AS qc_target,
tt.lake_modified_at AS lake_modified_at,
tt.lake_del_flag AS lake_del_flag
FROM ods_wn_lis.qc_testtarget tt
WHERE
tt.target IS NOT NULL
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_target_base;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_00_target_base
(
hospitalcode varchar(64),
instid integer,
itemcode varchar(64),
lotid_int integer,
lotbaseid_int integer,
levelcode integer,
testid_int integer,
testid_text varchar(64),
startdate timestamp,
qc_target numeric(14,
    4),
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_00_target_base
(
hospitalcode,
instid,
itemcode,
lotid_int,
lotbaseid_int,
levelcode,
testid_int,
testid_text,
startdate,
qc_target,
lake_modified_at,
lake_del_flag
)
SELECT DISTINCT
lot.hospitalcode AS hospitalcode,
tr.instid AS instid,
tr.itemcode AS itemcode,
tr.lotid_int AS lotid_int,
COALESCE(tr.lotbaseid_int,
     lot.lotbaseid_int) AS lotbaseid_int,
lot.levelcode AS levelcode,
tr.testid_int AS testid_int,
tr.testid_text AS testid_text,
tr.startdate AS startdate,
tr.qc_target AS qc_target,
tr.lake_modified_at AS lake_modified_at,
tr.lake_del_flag AS lake_del_flag
FROM tmp.tmp_medtech_lis_item_measured_00_target_raw tr
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_lot lot
ON tr.lotid_int = lot.lotid_int
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_target;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_00_target
(
hospitalcode varchar(64),
instid integer,
itemcode varchar(64),
lotid_int integer,
lotbaseid_int integer,
levelcode integer,
testid_int integer,
testid_text varchar(64),
startdate timestamp,
enddate timestamp,
qc_target numeric(14,
    4)
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_00_target
(
hospitalcode,
instid,
itemcode,
lotid_int,
lotbaseid_int,
levelcode,
testid_int,
testid_text,
startdate,
enddate,
qc_target
)
SELECT
tb.hospitalcode AS hospitalcode,
tb.instid AS instid,
tb.itemcode AS itemcode,
tb.lotid_int AS lotid_int,
tb.lotbaseid_int AS lotbaseid_int,
tb.levelcode AS levelcode,
tb.testid_int AS testid_int,
tb.testid_text AS testid_text,
tb.startdate AS startdate,
COALESCE(
LEAD(tb.startdate) OVER (
PARTITION BY tb.hospitalcode,
     tb.instid,
     tb.itemcode,
     tb.lotid_int
ORDER BY tb.startdate,
     tb.testid_int
),
CAST('2100-01-01 00:00:00' AS timestamp)
) AS enddate,
tb.qc_target AS qc_target
FROM tmp.tmp_medtech_lis_item_measured_00_target_base tb
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_tea;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_00_tea
(
instid integer,
itemcode varchar(64),
level_cv1 numeric(9,
    2),
level_cv2 numeric(9,
    2),
level_cv3 numeric(9,
    2),
cv_need_flag varchar(8),
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_00_tea
(
instid,
itemcode,
level_cv1,
level_cv2,
level_cv3,
cv_need_flag,
lake_modified_at,
lake_del_flag
)
SELECT
tea.instid AS instid,
tea.itemcode AS itemcode,
MIN(
CASE
WHEN tea.cv1 ~ '^[0-9]+(\.[0-9]+)?$' 
THEN CAST(tea.cv1 AS numeric(9,
    2))
WHEN tea.cv1 ~ '^[0-9]+/[0-9]+$' 
AND tea.teacv ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(CAST(split_part(tea.cv1,
     '/',
     1) AS numeric) / CAST(split_part(tea.cv1,
     '/',
     2) AS numeric) * CAST(tea.teacv AS numeric(9,
    2)) AS numeric(9,
    2))
END
) AS level_cv1,
MIN(
CASE
WHEN tea.cv2 ~ '^[0-9]+(\.[0-9]+)?$' 
THEN CAST(tea.cv2 AS numeric(9,
    2))
WHEN tea.cv2 ~ '^[0-9]+/[0-9]+$' 
AND tea.teacv ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(CAST(split_part(tea.cv2,
     '/',
     1) AS numeric) / CAST(split_part(tea.cv2,
     '/',
     2) AS numeric) * CAST(tea.teacv AS numeric(9,
    2)) AS numeric(9,
    2))
END
) AS level_cv2,
MIN(
CASE
WHEN tea.cv3 ~ '^[0-9]+(\.[0-9]+)?$' 
THEN CAST(tea.cv3 AS numeric(9,
    2))
WHEN tea.cv3 ~ '^[0-9]+/[0-9]+$' 
AND tea.teacv ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(CAST(split_part(tea.cv3,
     '/',
     1) AS numeric) / CAST(split_part(tea.cv3,
     '/',
     2) AS numeric) * CAST(tea.teacv AS numeric(9,
    2)) AS numeric(9,
    2))
END
) AS level_cv3,
CASE
WHEN SUM(
CASE
WHEN COALESCE(tea.cv1,
     '') <> '' 
OR COALESCE(tea.cv2,
     '') <> '' 
OR COALESCE(tea.cv3,
     '') <> '' 
THEN 1
ELSE 0
END
) > 0 
THEN '98175'
ELSE '98176'
END AS cv_need_flag,
MAX(tea.lake_modified_at) AS lake_modified_at,
MAX(COALESCE(tea.lake_del_flag,
     0)) AS lake_del_flag
FROM ods_wn_lis.qc_itemtea tea
WHERE
tea.instid IS NOT NULL
AND tea.itemcode IS NOT NULL
GROUP BY
tea.instid,
tea.itemcode
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_dept;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_00_dept
(
deptid_int integer,
deptid_text varchar(64),
hospitalcode varchar(64),
deptcode varchar(64),
deptname varchar(128),
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_00_dept
(
deptid_int,
deptid_text,
hospitalcode,
deptcode,
deptname,
lake_modified_at,
lake_del_flag
)
SELECT DISTINCT ON (sd.hospitalcode,
     sd.deptid)
sd.deptid AS deptid_int,
CAST(sd.deptid AS VARCHAR) AS deptid_text,
sd.hospitalcode AS hospitalcode,
sd.deptcode AS deptcode,
sd.deptname AS deptname,
sd.lake_modified_at AS lake_modified_at,
sd.lake_del_flag AS lake_del_flag
FROM ods_wn_lis.sys_dept sd
ORDER BY
sd.hospitalcode,
sd.deptid,
sd.lake_modified_at DESC
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_qc;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_00_qc
(
resultno_int integer,
resultno_text varchar(64),
testid_int integer,
testid_text varchar(64),
hospitalcode varchar(64),
instid integer,
itemcode varchar(64),
lotid_int integer,
lotbaseid_int integer,
levelcode integer,
testdate date,
qc_at timestamp,
uservalue_adj numeric(20,
    6),
qc_target numeric(14,
    4),
status integer,
qcstatus integer,
qc3sd integer,
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_00_qc
(
resultno_int,
resultno_text,
testid_int,
testid_text,
hospitalcode,
instid,
itemcode,
lotid_int,
lotbaseid_int,
levelcode,
testdate,
qc_at,
uservalue_adj,
qc_target,
status,
qcstatus,
qc3sd,
hosp_scope_soid,
hospital_soid,
lake_modified_at,
lake_del_flag
)
SELECT
qc.resultno AS resultno_int,
CAST(qc.resultno AS VARCHAR) AS resultno_text,
t.testid_int AS testid_int,
t.testid_text AS testid_text,
qc.hospitalcode AS hospitalcode,
qc.instid AS instid,
qc.itemcode AS itemcode,
qc.lotid AS lotid_int,
t.lotbaseid_int AS lotbaseid_int,
t.levelcode AS levelcode,
qc.testdate AS testdate,
CAST(qc.testdate AS TIMESTAMP) AS qc_at,
CASE
WHEN COALESCE(loti.log10flag,
     0) = 1 
THEN qc.log10value
ELSE qc.uservalue
END AS uservalue_adj,
t.qc_target AS qc_target,
qc.status AS status,
qc.qcstatus AS qcstatus,
qc.qc3sd AS qc3sd,
COALESCE(org.org_parent_id,
     org.org_id,
     '1') AS hosp_scope_soid,
org.org_id AS hospital_soid,
qc.lake_modified_at AS lake_modified_at,
qc.lake_del_flag AS lake_del_flag
FROM ods_wn_lis.qc_result qc
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_target t
ON qc.hospitalcode = t.hospitalcode
AND qc.instid = t.instid
AND qc.itemcode = t.itemcode
AND qc.lotid = t.lotid_int
AND qc.testdate >= t.startdate
AND qc.testdate < t.enddate
LEFT JOIN tmp.tmp_medtech_lis_item_measured_00_lotitem loti
ON t.lotbaseid_int = loti.lotbaseid_int
AND t.hospitalcode = loti.hospitalcode
AND t.instid = loti.instid
AND t.itemcode = loti.itemcode
LEFT JOIN tmp.tmp_medtech_lis_item_measured_00_org org
ON qc.hospitalcode = org.org_code
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_cv;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_00_cv
(
testid_int integer,
sample_cnt integer,
avg_value numeric(20,
    6),
sd_value numeric(20,
    6),
cv_value numeric(9,
    2)
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_00_cv
(
testid_int,
sample_cnt,
avg_value,
sd_value,
cv_value
)
SELECT
c.testid_int AS testid_int,
COUNT(*) AS sample_cnt,
CAST(AVG(c.uservalue_adj) AS numeric(20,
    6)) AS avg_value,
CAST(STDDEV_SAMP(c.uservalue_adj) AS numeric(20,
    6)) AS sd_value,
CAST(
CASE
WHEN AVG(c.uservalue_adj) = 0 
OR STDDEV_SAMP(c.uservalue_adj) IS NULL 
THEN 0
ELSE 100 * STDDEV_SAMP(c.uservalue_adj) / AVG(c.uservalue_adj)
END AS numeric(9,
    2)
) AS cv_value
FROM tmp.tmp_medtech_lis_item_measured_00_qc c
WHERE
COALESCE(c.status,
     0) <> 1
AND COALESCE(c.qc3sd,
     0) = 0
GROUP BY
c.testid_int
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_main;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_main
(
item_measured_id varchar(64),
test_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64)
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_main
(
item_measured_id,
test_id,
sys_soid,
hosp_scope_soid
)
SELECT DISTINCT
c.resultno_text AS item_measured_id,
c.testid_text AS test_id,
'WN_LIS' AS sys_soid,
c.hosp_scope_soid AS hosp_scope_soid
FROM ods_wn_lis.qc_result qc
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_qc c
ON c.resultno_int = qc.resultno
WHERE
qc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
c.resultno_text AS item_measured_id,
c.testid_text AS test_id,
'WN_LIS' AS sys_soid,
c.hosp_scope_soid AS hosp_scope_soid
FROM ods_wn_lis.qc_testtarget tt
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_qc c
ON c.testid_int = tt.testid
WHERE
tt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
c.resultno_text AS item_measured_id,
c.testid_text AS test_id,
'WN_LIS' AS sys_soid,
c.hosp_scope_soid AS hosp_scope_soid
FROM ods_wn_lis.qc_lot lot
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_qc c
ON c.lotid_int = lot.lotid
AND c.hospitalcode = lot.hospitalcode
WHERE
lot.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
c.resultno_text AS item_measured_id,
c.testid_text AS test_id,
'WN_LIS' AS sys_soid,
c.hosp_scope_soid AS hosp_scope_soid
FROM tmp.tmp_medtech_lis_item_measured_00_lotitem loti
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_qc c
ON c.lotbaseid_int = loti.lotbaseid_int
AND c.hospitalcode = loti.hospitalcode
AND c.instid = loti.instid
AND c.itemcode = loti.itemcode
WHERE
loti.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
c.resultno_text AS item_measured_id,
c.testid_text AS test_id,
'WN_LIS' AS sys_soid,
c.hosp_scope_soid AS hosp_scope_soid
FROM ods_wn_lis.qc_itemtea tea
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_qc c
ON c.itemcode = tea.itemcode
AND c.instid = tea.instid
WHERE
tea.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
c.resultno_text AS item_measured_id,
c.testid_text AS test_id,
'WN_LIS' AS sys_soid,
c.hosp_scope_soid AS hosp_scope_soid
FROM ods_wn_lis.lis_item it
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_qc c
ON c.itemcode = it.itemcode
AND c.hospitalcode = it.hospitalcode
WHERE
it.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
c.resultno_text AS item_measured_id,
c.testid_text AS test_id,
'WN_LIS' AS sys_soid,
c.hosp_scope_soid AS hosp_scope_soid
FROM ods_wn_lis.lis_instrument li
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_qc c
ON c.instid = li.instid
AND c.hospitalcode = li.hospitalcode
WHERE
li.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
c.resultno_text AS item_measured_id,
c.testid_text AS test_id,
'WN_LIS' AS sys_soid,
c.hosp_scope_soid AS hosp_scope_soid
FROM ods_wn_lis.lis_institem si
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_qc c
ON c.instid = si.instid
AND c.hospitalcode = si.hospitalcode
AND c.itemcode = si.itemcode
WHERE
si.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
c.resultno_text AS item_measured_id,
c.testid_text AS test_id,
'WN_LIS' AS sys_soid,
c.hosp_scope_soid AS hosp_scope_soid
FROM tmp.tmp_medtech_lis_item_measured_00_dept dept
INNER JOIN ods_wn_lis.lis_instrument li
ON li.deptno = dept.deptid_text
AND li.hospitalcode = dept.hospitalcode
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_qc c
ON c.instid = li.instid
AND c.hospitalcode = li.hospitalcode
WHERE
dept.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_medtech_lis_item_measured_01_key ON tmp.tmp_medtech_lis_item_measured_main (item_measured_id);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_01_base;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_01_base
(
item_measured_id varchar(64),
test_id varchar(64),
sys_soid varchar(64),
hospitalcode varchar(64),
instid integer,
itemcode varchar(64),
qc_at timestamp,
levelcode integer,
dept_id varchar(64),
dept_no varchar(64),
dept_name varchar(128),
inst_code varchar(64),
inst_name varchar(128),
item_name varchar(128),
lab_dept_flag varchar(8),
target_cv numeric(9,
    2),
cv_value numeric(9,
    2),
cv_need_flag varchar(8),
cv_fail_flag varchar(8),
current_status varchar(8),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lis_item_measured_01_base
(
item_measured_id,
test_id,
sys_soid,
hospitalcode,
instid,
itemcode,
qc_at,
levelcode,
dept_id,
dept_no,
dept_name,
inst_code,
inst_name,
item_name,
lab_dept_flag,
target_cv,
cv_value,
cv_need_flag,
cv_fail_flag,
current_status,
hosp_scope_soid,
hospital_soid,
lake_modified_at,
lake_del_flag
)
SELECT
m.item_measured_id AS item_measured_id,
m.test_id AS test_id,
'WN_LIS' AS sys_soid,
c.hospitalcode AS hospitalcode,
c.instid AS instid,
c.itemcode AS itemcode,
c.qc_at AS qc_at,
c.levelcode AS levelcode,
COALESCE(dept.deptcode,
     li.deptno) AS dept_id,
COALESCE(dept.deptcode,
     li.deptno) AS dept_no,
dept.deptname AS dept_name,
li.instcode AS inst_code,
li.instname AS inst_name,
it.itemname AS item_name,
CASE
WHEN COALESCE(c.hospitalcode,
     '') <> '' 
THEN '98175'
ELSE '98176'
END AS lab_dept_flag,
CASE c.levelcode
WHEN 1 
THEN tea.level_cv1
WHEN 2 
THEN tea.level_cv2
ELSE tea.level_cv3
END AS target_cv,
cv.cv_value AS cv_value,
CASE
WHEN tea.cv_need_flag = '98175' 
THEN '98175'
ELSE '98176'
END AS cv_need_flag,
CASE
WHEN cv.cv_value IS NOT NULL
AND (
CASE c.levelcode
WHEN 1 
THEN tea.level_cv1
WHEN 2 
THEN tea.level_cv2
ELSE tea.level_cv3
END
) IS NOT NULL
AND cv.cv_value > (
CASE c.levelcode
WHEN 1 
THEN tea.level_cv1
WHEN 2 
THEN tea.level_cv2
ELSE tea.level_cv3
END
)
THEN '98175'
ELSE '98176'
END AS cv_fail_flag,
CASE
WHEN COALESCE(CAST(it.stopflag AS VARCHAR),
     '') = '0' 
AND COALESCE(CAST(si.stopflag AS VARCHAR),
     '') = '0' 
THEN '1'
ELSE '2'
END AS current_status,
c.hosp_scope_soid AS hosp_scope_soid,
c.hospital_soid AS hospital_soid,
c.lake_modified_at AS lake_modified_at,
c.lake_del_flag AS lake_del_flag
FROM tmp.tmp_medtech_lis_item_measured_main m
INNER JOIN tmp.tmp_medtech_lis_item_measured_00_qc c
ON m.item_measured_id = c.resultno_text
AND m.test_id = c.testid_text
INNER JOIN ods_wn_lis.lis_instrument li
ON c.instid = li.instid
AND c.hospitalcode = li.hospitalcode
INNER JOIN ods_wn_lis.lis_item it
ON c.itemcode = it.itemcode
AND c.hospitalcode = it.hospitalcode
LEFT JOIN ods_wn_lis.lis_institem si
ON c.instid = si.instid
AND c.hospitalcode = si.hospitalcode
AND c.itemcode = si.itemcode
LEFT JOIN tmp.tmp_medtech_lis_item_measured_00_dept dept
ON li.deptno = dept.deptid_text
AND li.hospitalcode = dept.hospitalcode
LEFT JOIN tmp.tmp_medtech_lis_item_measured_00_tea tea
ON c.itemcode = tea.itemcode
AND c.instid = tea.instid
LEFT JOIN tmp.tmp_medtech_lis_item_measured_00_cv cv
ON c.testid_int = cv.testid_int
;
CREATE INDEX idx_tmp_medtech_lis_item_measured_02_key ON tmp.tmp_medtech_lis_item_measured_01_base (item_measured_id);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_99_final;
CREATE TABLE tmp.tmp_medtech_lis_item_measured_99_final
(
item_measured_id varchar(64),
dept_id varchar(64),
dept_no varchar(64),
dept_name varchar(128),
inst_id varchar(64),
inst_name varchar(128),
inst_code varchar(64),
item_id varchar(64),
item_no varchar(64),
item_name varchar(128),
qc_at timestamp,
test_id varchar(64),
lab_dept_flag varchar(8),
target_value numeric(9,
    2),
cv_value numeric(9,
    2),
cv_need_flag varchar(8),
cv_fail_flag varchar(8),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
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
INSERT INTO tmp.tmp_medtech_lis_item_measured_99_final
(
item_measured_id,
dept_id,
dept_no,
dept_name,
inst_id,
inst_name,
inst_code,
item_id,
item_no,
item_name,
qc_at,
test_id,
lab_dept_flag,
target_value,
cv_value,
cv_need_flag,
cv_fail_flag,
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
local_table_created_at
)
SELECT
b.item_measured_id AS item_measured_id,
b.dept_id AS dept_id,
b.dept_no AS dept_no,
b.dept_name AS dept_name,
CAST(b.instid AS VARCHAR) || '_' || b.hospitalcode AS inst_id,
b.inst_name AS inst_name,
b.inst_code AS inst_code,
b.itemcode AS item_id,
b.itemcode AS item_no,
b.item_name AS item_name,
b.qc_at AS qc_at,
b.test_id AS test_id,
b.lab_dept_flag AS lab_dept_flag,
CAST(b.target_cv AS numeric(9,
    2)) AS target_value,
CAST(b.cv_value AS numeric(9,
    2)) AS cv_value,
b.cv_need_flag AS cv_need_flag,
b.cv_fail_flag AS cv_fail_flag,
b.current_status AS current_status,
b.hospitalcode AS hospital_area_id,
b.hospitalcode AS hospital_area_no,
b.hosp_scope_soid AS hosp_scope_soid,
b.hospital_soid AS hospital_soid,
b.sys_soid AS sys_soid,
CAST(COALESCE(b.lake_del_flag,
     0) AS smallint) AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
TO_CHAR(b.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS.US') AS source_table_created_at,
TO_CHAR(NOW(),
     'YYYY-MM-DD HH24:MI:SS.US') AS local_table_created_at
FROM tmp.tmp_medtech_lis_item_measured_01_base b
;
DELETE 
FROM public.medtech_lis_item_measured t
USING tmp.tmp_medtech_lis_item_measured_main m
WHERE
t.item_measured_id = m.item_measured_id
AND t.test_id = m.test_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.medtech_lis_item_measured
(
item_measured_id,
dept_id,
dept_no,
dept_name,
inst_id,
inst_name,
inst_code,
item_id,
item_no,
item_name,
qc_at,
test_id,
lab_dept_flag,
target_value,
cv_value,
cv_need_flag,
cv_fail_flag,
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
local_table_created_at
)
SELECT
f.item_measured_id AS item_measured_id,
     -- 检验项目测量标识，取质控结果号
f.dept_id AS dept_id,
     -- 科室标识，取仪器归属科室编码
f.dept_no AS dept_no,
     -- 科室编码
f.dept_name AS dept_name,
     -- 科室名称，取 LIS 科室字典
f.inst_id AS inst_id,
     -- 仪器标识，仪器ID与机构代码组合
f.inst_name AS inst_name,
     -- 仪器名称
f.inst_code AS inst_code,
     -- 仪器代码
f.item_id AS item_id,
     -- 项目标识，取检验项目代码
f.item_no AS item_no,
     -- 项目编码
f.item_name AS item_name,
     -- 项目名称
f.qc_at AS qc_at,
     -- 质控时间，取质控结果质控日期
f.test_id AS test_id,
     -- 质控测试ID，取质控靶值主键
f.lab_dept_flag AS lab_dept_flag,
     -- 检验科标志，院区非空判定，98175 是 98176 否
f.target_value AS target_value,
     -- 目标值，取该质控水平允许的变异系数
f.cv_value AS cv_value,
     -- CV结果值，100 乘样本标准差除以均值
f.cv_need_flag AS cv_need_flag,
     -- 对室内质控项目变异系数有要求标志，98175 是 98176 否
f.cv_fail_flag AS cv_fail_flag,
     -- 室内质控变异系数不合格标志，实测 CV 高于允许 CV 为 98175
f.current_status AS current_status,
     -- 当前记录状态，1 启用 2 停用
f.hospital_area_id AS hospital_area_id,
     -- 院区标识，取 LIS 机构代码
f.hospital_area_no AS hospital_area_no,
     -- 院区编码
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID，取主数据机构上级标识
f.hospital_soid AS hospital_soid,
     -- 医院SOID，取主数据机构标识
f.sys_soid AS sys_soid,
     -- 系统SOID
f.is_del AS is_del,
     -- 逻辑删除
f.created_at AS created_at,
     -- 创建日期时间
f.modified_at AS modified_at,
     -- 最后修改日期时间
f.sys_data_source AS sys_data_source,
     -- 数据来源系统
f.is_sync AS is_sync,
     -- 是否同步
f.local_created_at AS local_created_at,
     -- 本地创建日期时间
f.local_modified_at AS local_modified_at,
     -- 本地修改日期时间
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间
f.local_table_created_at AS local_table_created_at -- 本地表创建日期时间
FROM tmp.tmp_medtech_lis_item_measured_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_99_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_01_base;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_cv;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_qc;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_dept;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_tea;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_target;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_target_base;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_target_raw;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_lotitem;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_lot;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_item_measured_00_org;
```

## 子作业 14 (job516932990912686083 - MEDTECH_LIS_QCTAG_PANIC_60_公版)

目标表：PUBLIC.MEDTECH_LIS_QCTAG_PANIC


```sql
-- ============================================================
-- MEDTECH_LIS_QCTAG_PANIC 临床检验专业60 HDW抽取脚本
-- 业务基线: 临床检验!S6:S48 与同名60基线脚本
-- 目标契约: HOSPITAL_HDW_GA2604 实时元数据
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- 未知业务事实以NULL::类型表示，不以固定值冒充实现
-- PENDING_CONFIRMATION: baby_flag - 业务口径未闭环
-- PENDING_CONFIRMATION: call_at - 源timestamp到实时varchar(8)的无损映射未闭环
-- ODS_SQL_EVIDENCE: 临床检验!S44/S45/S47 给出可执行口径，危急值三个 flag 已按该口径实现
-- PENDING_CONFIRMATION: current_status - 当前状态字典及来源未闭环
-- PENDING_CONFIRMATION: inst_iqc_flag - 业务口径未闭环
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_panic_00_dept;
CREATE TABLE tmp.tmp_medtech_lis_qctag_panic_00_dept
(
deptid_text varchar(64),
hospitalcode varchar(64),
deptcode varchar(64),
deptname varchar(128),
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lis_qctag_panic_00_dept
(
deptid_text,
hospitalcode,
deptcode,
deptname,
lake_modified_at,
lake_del_flag
)
SELECT
CAST(dept.deptid AS varchar) AS deptid_text,
dept.hospitalcode,
dept.deptcode,
dept.deptname,
dept.lake_modified_at,
dept.lake_del_flag
FROM ods_wn_lis.sys_dept dept;
-- group: QC-临床检验专业
-- job_id: 493921320645392386
-- job_name: MEDTECH_LIS_QCTAG_PANIC_60
-- job_update_time: 2026-07-06 19:01:45
-- exported_at: 2026-07-07T10:28:09
-- ============================================================
-- MEDTECH_LIS_QCTAG_PANIC 医技检验质控 HDW 抽取脚本
-- 目标表：public.medtech_lis_qctag_panic
-- 源库：ods
-- 目标库：public
-- 规则：主临时表按 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量主键，临时表显式建表并显式列投影
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_panic_main;
CREATE TABLE tmp.tmp_medtech_lis_qctag_panic_main
(
lis_qctag_panic_id varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
PRIMARY KEY (lis_qctag_panic_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lis_qctag_panic_main
(
lis_qctag_panic_id,
hosp_scope_soid,
sys_soid
)
SELECT DISTINCT
case when (t.qt_work_group_code is null or t.qt_pattype_code is null) then concat_ws('_',
     t.serialno::varchar,
     t.reportno::varchar) else concat_ws('_',
     t.serialno::varchar,
     t.reportno::varchar,
     t.qt_pattype_code,
     t.qt_work_group_code) end AS lis_qctag_panic_id,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
case when t.subsyscode='BIS' then 'WN_SX' else 'WN_LIS' end AS sys_soid
FROM ods_wn_lis.dv_qt_panic_list t left join public.basedata_organization bop on(t.hospitalcode = bop.code ) 
AND bop.is_del = '0'
left join ods_wn_lis.slave ss on(t.wardorreg=ss.slaveno and t.hospitalcode=ss.hospitalcode and t.subsyscode=ss.subsyscode and ss.classcode='病人类型')
LEFT JOIN public.value_set enc_type_vs
ON 
CASE
WHEN ss.slavename = '门诊' 
THEN '138138'
WHEN ss.slavename = '急诊' 
THEN '138139'
WHEN ss.slavename = '体检' 
THEN '138140'
WHEN ss.slavename = '住院' 
THEN '145235'
WHEN ss.slavename = '家床' 
THEN '145236'
ELSE '138141'
END = enc_type_vs.value_id
AND enc_type_vs.code_system_id = '97746'
AND enc_type_vs.is_del = '0'
WHERE
(
t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ss.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR EXISTS (
SELECT 1 
FROM tmp.tmp_medtech_lis_qctag_panic_00_dept dept_inc
WHERE dept_inc.hospitalcode = t.hospitalcode
AND dept_inc.deptid_text IN (t.execdeptcode,
     t.confirmdept,
     t.execconfirmdept)
AND dept_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
)
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_panic_final;
CREATE TABLE tmp.tmp_medtech_lis_qctag_panic_final
(
lis_qctag_panic_id varchar(64),
cv_report_no varchar(64),
qt_work_group_id varchar(32),
qt_work_group_no varchar(32),
qt_work_group_name varchar(64),
person_id varchar(64),
empi_id varchar(64),
baby_flag varchar(8),
newborn_no varchar(64),
pat_prop_id varchar(64),
pat_prop_no varchar(64),
pat_prop_name varchar(128),
qt_pat_type_no varchar(64),
qt_pat_type_name varchar(128),
phone varchar(64),
contact_addr_detail varchar(256),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
omrn varchar(64),
his_req_no varchar(64),
barcode varchar(64),
specimen_type_id varchar(64),
specimen_type_no varchar(64),
specimen_type_name varchar(128),
sample_desc_id varchar(64),
sample_desc_no varchar(64),
sample_desc_name varchar(128),
tech_no varchar(64),
exec_at timestamp,
exec_dept_id varchar(64),
exec_dept_no varchar(64),
exec_dept_name varchar(128),
test_cat_id varchar(64),
test_cat_no varchar(64),
test_cat_name varchar(128),
inst_id varchar(64),
inst_name varchar(128),
inst_group_id varchar(64),
inst_group_no varchar(64),
inst_group_name varchar(128),
inst_iqc_flag varchar(8),
medtech_rpt_id varchar(64),
medtech_rpt_no varchar(64),
medtech_rpt_type_no varchar(64),
medtech_rpt_type_name varchar(64),
busi_type_desc varchar(64),
busi_scene varchar(64),
cv_activity_code varchar(64),
cv_activity_no varchar(64),
cv_activity_name varchar(128),
cv_content varchar(2000),
diag_consist_flag varchar(8),
manual_flag varchar(8),
redo_flag varchar(8),
redo_at timestamp,
critical_at timestamp,
first_check_at timestamp,
publish_at timestamp,
audit_at timestamp,
web_pub_flag varchar(8),
phone_call_pub_flag varchar(8),
caller_by_no varchar(64),
caller_by_name varchar(128),
call_at timestamp,
ack_by_no varchar(64),
ack_by_name varchar(128),
ack_phone varchar(64),
ack_repeat_flag varchar(8),
out_rec_flag varchar(8),
confirm_dept_id varchar(64),
confirm_dept_no varchar(64),
confirm_dept_name varchar(128),
confirm_at timestamp,
notify_doctor_at timestamp,
handle_at timestamp,
handle_doc_no varchar(64),
handle_doc_name varchar(128),
phone_recall_flag varchar(8),
recall_status varchar(64),
recall_at timestamp,
recall_by_no varchar(64),
recall_by_name varchar(128),
recall_call_at timestamp,
recall_ack_phone varchar(64),
exec_confirm_at timestamp,
exec_confirm_desc varchar(256),
exec_confirm_dept_id varchar(64),
exec_confirm_dept_no varchar(64),
exec_confirm_dept_name varchar(128),
critical_need_circulate_flag varchar(8),
critical_circulate_flag varchar(8),
cv_report_ontime_item_flag varchar(8),
verify_flag varchar(8),
memo varchar(256),
serial_no integer,
ref_inst_code varchar(64),
test_inst_code varchar(64),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
local_table_created_at timestamp,
source_table_created_at timestamp,
exec_confirm_by_no varchar(32),
exec_confirm_by_name varchar(32),
specimen_id varchar(64),
specimen_no varchar(64),
specimen_name varchar(128),
card_no varchar(64),
PRIMARY KEY (lis_qctag_panic_id,
     sys_soid,
     hosp_scope_soid)
);
INSERT INTO tmp.tmp_medtech_lis_qctag_panic_final
(
lis_qctag_panic_id,
cv_report_no,
qt_work_group_id,
qt_work_group_no,
qt_work_group_name,
person_id,
empi_id,
baby_flag,
newborn_no,
pat_prop_id,
pat_prop_no,
pat_prop_name,
qt_pat_type_no,
qt_pat_type_name,
phone,
contact_addr_detail,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
omrn,
his_req_no,
barcode,
specimen_type_id,
specimen_type_no,
specimen_type_name,
sample_desc_id,
sample_desc_no,
sample_desc_name,
tech_no,
exec_at,
exec_dept_id,
exec_dept_no,
exec_dept_name,
test_cat_id,
test_cat_no,
test_cat_name,
inst_id,
inst_name,
inst_group_id,
inst_group_no,
inst_group_name,
inst_iqc_flag,
medtech_rpt_id,
medtech_rpt_no,
medtech_rpt_type_no,
medtech_rpt_type_name,
busi_type_desc,
busi_scene,
cv_activity_code,
cv_activity_no,
cv_activity_name,
cv_content,
diag_consist_flag,
manual_flag,
redo_flag,
redo_at,
critical_at,
first_check_at,
publish_at,
audit_at,
web_pub_flag,
phone_call_pub_flag,
caller_by_no,
caller_by_name,
call_at,
ack_by_no,
ack_by_name,
ack_phone,
ack_repeat_flag,
out_rec_flag,
confirm_dept_id,
confirm_dept_no,
confirm_dept_name,
confirm_at,
notify_doctor_at,
handle_at,
handle_doc_no,
handle_doc_name,
phone_recall_flag,
recall_status,
recall_at,
recall_by_no,
recall_by_name,
recall_call_at,
recall_ack_phone,
exec_confirm_at,
exec_confirm_desc,
exec_confirm_dept_id,
exec_confirm_dept_no,
exec_confirm_dept_name,
critical_need_circulate_flag,
critical_circulate_flag,
cv_report_ontime_item_flag,
verify_flag,
memo,
serial_no,
ref_inst_code,
test_inst_code,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
local_table_created_at,
source_table_created_at,
exec_confirm_by_no,
exec_confirm_by_name,
specimen_id,
specimen_no,
specimen_name,
card_no
)
SELECT
case when (t.qt_work_group_code is null or t.qt_pattype_code is null) then concat_ws('_',
     t.serialno::varchar,
     t.reportno::varchar) else concat_ws('_',
     t.serialno::varchar,
     t.reportno::varchar,
     t.qt_pattype_code,
     t.qt_work_group_code) end AS lis_qctag_panic_id,
t.reportno::varchar AS cv_report_no,
COALESCE(t.qt_work_group_code,
     '') AS qt_work_group_id,
COALESCE(t.qt_work_group_code,
     '') AS qt_work_group_no,
t.qt_work_group_name AS qt_work_group_name,
COALESCE(t.patname,
     '') AS person_id,
NULL::varchar(64) AS empi_id,
NULL::varchar(8) AS baby_flag,
NULL::varchar(64) AS newborn_no,
NULL::varchar(64) AS pat_prop_id,
NULL::varchar(64) AS pat_prop_no,
NULL::varchar(128) AS pat_prop_name,
t.qt_pattype_code AS qt_pat_type_no,
t.qt_pattype_name AS qt_pat_type_name,
NULL::varchar(64) AS phone,
NULL::varchar(256) AS contact_addr_detail,
COALESCE(t.hospno,
     t.orgapplyno,
     '') AS encounter_id,
case
when ss.slavename='门诊' then '138138'
when ss.slavename='急诊' then '138139'
when ss.slavename='体检' then '138140'
when ss.slavename='住院' then '145235'
when ss.slavename='家床' then '145236'
else '138141'
end AS encounter_type_code,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
t.hospno AS omrn,
t.orgapplyno AS his_req_no,
t.orgapplyno AS barcode,
t.mainsamplecode AS specimen_type_id,
t.mainsamplecode AS specimen_type_no,
t.mainsamplename AS specimen_type_name,
t.sampledesccode AS sample_desc_id,
t.sampledesccode AS sample_desc_no,
t.sampledescname AS sample_desc_name,
t.techno AS tech_no,
COALESCE(t.exectime,
     t.bussinessdate) AS exec_at,
COALESCE(sys_dept_exec.deptcode,
     t.execdeptcode) AS exec_dept_id,
COALESCE(sys_dept_exec.deptcode,
     t.execdeptcode) AS exec_dept_no,
t.execdeptname AS exec_dept_name,
t.examcode AS test_cat_id,
t.examcode AS test_cat_no,
t.examname AS test_cat_name,
COALESCE(t.instid::varchar,
     '') AS inst_id,
t.instname AS inst_name,
t.instgroupcode AS inst_group_id,
t.instgroupcode AS inst_group_no,
t.instgroupname AS inst_group_name,
NULL::varchar(8) AS inst_iqc_flag,
t.reportno::varchar AS medtech_rpt_id,
t.reportno::varchar AS medtech_rpt_no,
NULL::varchar(64) AS medtech_rpt_type_no,
NULL::varchar(64) AS medtech_rpt_type_name,
t.systype AS busi_type_desc,
t.bussinesstype AS busi_scene,
NULL::varchar(64) AS cv_activity_code,
NULL::varchar(64) AS cv_activity_no,
NULL::varchar(128) AS cv_activity_name,
t.reportdesc AS cv_content,
CASE 
WHEN t.diffwithclin = '1' 
THEN '98175' 
ELSE '98176' 
END AS diag_consist_flag,
CASE 
WHEN t.manualflag = '1' 
THEN '98175' 
ELSE '98176' 
END AS manual_flag,
CASE 
WHEN t.isredo = '1' 
THEN '98175' 
ELSE '98176' 
END AS redo_flag,
t.redotime AS redo_at,
t.firstchecktime AS critical_at,
t.firstchecktime AS first_check_at,
t.pubdate AS publish_at,
t.verifydate AS audit_at,
CASE 
WHEN t.webpub = '1' 
THEN '98175' 
ELSE '98176' 
END AS web_pub_flag,
CASE 
WHEN t.phonecallpub = '1' 
THEN '98175' 
ELSE '98176' 
END AS phone_call_pub_flag,
t.callercode AS caller_by_no,
t.callername AS caller_by_name,
t.calldate AS call_at,
t.ackperson AS ack_by_no,
t.ackpersonname AS ack_by_name,
t.ackphone AS ack_phone,
CASE 
WHEN t.ackrepeat = '1' 
THEN '98175' 
ELSE '98176' 
END AS ack_repeat_flag,
CASE 
WHEN t.outrecflag = '1' 
THEN '98175' 
ELSE '98176' 
END AS out_rec_flag,
COALESCE(sys_dept_confirm.deptcode,
     t.confirmdept) AS confirm_dept_id,
COALESCE(sys_dept_confirm.deptcode,
     t.confirmdept) AS confirm_dept_no,
t.confirmdeptname AS confirm_dept_name,
t.confirmdate AS confirm_at,
t.notifydoctortime AS notify_doctor_at,
t.handletime AS handle_at,
t.handledoccode AS handle_doc_no,
t.handledocname AS handle_doc_name,
CASE 
WHEN t.phonerecall = '1' 
THEN '98175' 
ELSE '98176' 
END AS phone_recall_flag,
t.recallstatus AS recall_status,
t.recalltime AS recall_at,
t.recalluser AS recall_by_no,
t.recallusername AS recall_by_name,
t.recalldate AS recall_call_at,
CAST(t.recallackphone AS varchar) AS recall_ack_phone,
t.execconfirmtime AS exec_confirm_at,
t.execconfirmmemo AS exec_confirm_desc,
COALESCE(sys_dept_exec_confirm.deptcode,
     t.execconfirmdept) AS exec_confirm_dept_id,
COALESCE(sys_dept_exec_confirm.deptcode,
     t.execconfirmdept) AS exec_confirm_dept_no,
t.execconfirmdeptname AS exec_confirm_dept_name,
-- ODS_SQL S45 分母 = 同期需通报危急值（未召回）
CASE 
WHEN COALESCE(t.recallstatus,
     '') <> '已召回' 
THEN '98175' 
ELSE '98176' 
END AS critical_need_circulate_flag,
-- ODS_SQL S44 分子 = 已通报危急值（未召回且状态为已发布/已接收/检验科确认/已确认）
CASE 
WHEN COALESCE(t.recallstatus,
     '') <> '已召回' 
AND t.status IN ('已发布',
     '已接收',
     '检验科确认',
     '已确认') 
THEN '98175' 
ELSE '98176' 
END AS critical_circulate_flag,
-- ODS_SQL S47 分子 = 通报及时（已通报且 PUBINTERVAL<=30 分钟）
CASE 
WHEN COALESCE(t.recallstatus,
     '') <> '已召回' 
AND t.status IN ('已发布',
     '已接收',
     '检验科确认',
     '已确认') 
AND t.pubinterval <= 30 
THEN '98175' 
ELSE '98176' 
END AS cv_report_ontime_item_flag,
CASE 
WHEN t.verifystatus = '1' 
THEN '98175' 
ELSE '98176' 
END AS verify_flag,
t.remark AS memo,
(t.serialno::int4)::integer AS serial_no,
t.srclab AS ref_inst_code,
t.targetlab AS test_inst_code,
NULL::varchar(64) AS current_status,
t.hospitalcode AS hospital_area_id,
t.hospitalcode AS hospital_area_no,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
bop.id AS hospital_soid,
case when t.subsyscode='BIS' then 'WN_SX' else 'WN_LIS' end AS sys_soid,
COALESCE(t.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
NOW() AS local_table_created_at,
t.lake_modified_at AS source_table_created_at,
t.execconfirmuser AS exec_confirm_by_no,
t.execconfirmusername AS exec_confirm_by_name,
t.samplecode AS specimen_id,
t.samplecode AS specimen_no,
t.samplename AS specimen_name,
t.cardno AS card_no
FROM ods_wn_lis.dv_qt_panic_list t left join public.basedata_organization bop on(t.hospitalcode = bop.code ) 
AND bop.is_del = '0'
left join ods_wn_lis.slave ss on(t.wardorreg=ss.slaveno and t.hospitalcode=ss.hospitalcode and t.subsyscode=ss.subsyscode and ss.classcode='病人类型')
LEFT JOIN public.value_set enc_type_vs
ON 
CASE
WHEN ss.slavename = '门诊' 
THEN '138138'
WHEN ss.slavename = '急诊' 
THEN '138139'
WHEN ss.slavename = '体检' 
THEN '138140'
WHEN ss.slavename = '住院' 
THEN '145235'
WHEN ss.slavename = '家床' 
THEN '145236'
ELSE '138141'
END = enc_type_vs.value_id
AND enc_type_vs.code_system_id = '97746'
AND enc_type_vs.is_del = '0'
LEFT JOIN tmp.tmp_medtech_lis_qctag_panic_00_dept sys_dept_exec
ON t.execdeptcode = sys_dept_exec.deptid_text
AND t.hospitalcode = sys_dept_exec.hospitalcode
LEFT JOIN tmp.tmp_medtech_lis_qctag_panic_00_dept sys_dept_confirm
ON t.confirmdept = sys_dept_confirm.deptid_text
AND t.hospitalcode = sys_dept_confirm.hospitalcode
LEFT JOIN tmp.tmp_medtech_lis_qctag_panic_00_dept sys_dept_exec_confirm
ON t.execconfirmdept = sys_dept_exec_confirm.deptid_text
AND t.hospitalcode = sys_dept_exec_confirm.hospitalcode
WHERE
(
t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ss.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR EXISTS (
SELECT 1 
FROM tmp.tmp_medtech_lis_qctag_panic_00_dept dept_inc
WHERE dept_inc.hospitalcode = t.hospitalcode
AND dept_inc.deptid_text IN (t.execdeptcode,
     t.confirmdept,
     t.execconfirmdept)
AND dept_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
)
;
DELETE 
FROM public.medtech_lis_qctag_panic t
USING tmp.tmp_medtech_lis_qctag_panic_main m
WHERE
t.lis_qctag_panic_id = m.lis_qctag_panic_id
AND t.hosp_scope_soid = m.hosp_scope_soid
AND t.sys_soid = m.sys_soid
;
INSERT INTO public.MEDTECH_LIS_QCTAG_PANIC
(
lis_qctag_panic_id,
cv_report_no,
qt_work_group_id,
qt_work_group_no,
qt_work_group_name,
person_id,
empi_id,
baby_flag,
newborn_no,
pat_prop_id,
pat_prop_no,
pat_prop_name,
qt_pat_type_no,
qt_pat_type_name,
phone,
contact_addr_detail,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
card_no,
omrn,
his_req_no,
barcode,
specimen_type_id,
specimen_type_no,
specimen_type_name,
specimen_id,
specimen_no,
specimen_name,
sample_desc_id,
sample_desc_no,
sample_desc_name,
tech_no,
exec_at,
exec_dept_id,
exec_dept_no,
exec_dept_name,
test_cat_id,
test_cat_no,
test_cat_name,
inst_id,
inst_name,
inst_group_id,
inst_group_no,
inst_group_name,
inst_iqc_flag,
medtech_rpt_id,
medtech_rpt_no,
medtech_rpt_type_no,
medtech_rpt_type_name,
busi_type_desc,
busi_scene,
cv_activity_code,
cv_activity_no,
cv_activity_name,
cv_content,
diag_consist_flag,
manual_flag,
redo_flag,
redo_at,
critical_at,
first_check_at,
publish_at,
audit_at,
web_pub_flag,
phone_call_pub_flag,
caller_by_no,
caller_by_name,
call_at,
ack_by_no,
ack_by_name,
ack_phone,
ack_repeat_flag,
out_rec_flag,
confirm_dept_id,
confirm_dept_no,
confirm_dept_name,
confirm_at,
notify_doctor_at,
handle_at,
handle_doc_no,
handle_doc_name,
phone_recall_flag,
recall_status,
recall_at,
recall_by_no,
recall_by_name,
recall_call_at,
recall_ack_phone,
exec_confirm_at,
exec_confirm_desc,
exec_confirm_dept_id,
exec_confirm_dept_no,
exec_confirm_dept_name,
exec_confirm_by_no,
exec_confirm_by_name,
critical_need_circulate_flag,
critical_circulate_flag,
cv_report_ontime_item_flag,
verify_flag,
memo,
serial_no,
ref_inst_code,
test_inst_code,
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
local_table_created_at
)
SELECT
f.lis_qctag_panic_id AS lis_qctag_panic_id,
f.cv_report_no AS cv_report_no,
f.qt_work_group_id AS qt_work_group_id,
f.qt_work_group_no AS qt_work_group_no,
f.qt_work_group_name AS qt_work_group_name,
f.person_id AS person_id,
f.empi_id AS empi_id,
f.baby_flag AS baby_flag,
f.newborn_no AS newborn_no,
f.pat_prop_id AS pat_prop_id,
f.pat_prop_no AS pat_prop_no,
f.pat_prop_name AS pat_prop_name,
f.qt_pat_type_no AS qt_pat_type_no,
f.qt_pat_type_name AS qt_pat_type_name,
f.phone AS phone,
f.contact_addr_detail AS contact_addr_detail,
f.encounter_id AS encounter_id,
f.encounter_type_code AS encounter_type_code,
f.encounter_type_no AS encounter_type_no,
f.encounter_type_name AS encounter_type_name,
f.card_no AS card_no,
f.omrn AS omrn,
f.his_req_no AS his_req_no,
f.barcode AS barcode,
f.specimen_type_id AS specimen_type_id,
f.specimen_type_no AS specimen_type_no,
f.specimen_type_name AS specimen_type_name,
f.specimen_id AS specimen_id,
f.specimen_no AS specimen_no,
f.specimen_name AS specimen_name,
f.sample_desc_id AS sample_desc_id,
f.sample_desc_no AS sample_desc_no,
f.sample_desc_name AS sample_desc_name,
f.tech_no AS tech_no,
f.exec_at AS exec_at,
f.exec_dept_id AS exec_dept_id,
f.exec_dept_no AS exec_dept_no,
f.exec_dept_name AS exec_dept_name,
f.test_cat_id AS test_cat_id,
f.test_cat_no AS test_cat_no,
f.test_cat_name AS test_cat_name,
f.inst_id AS inst_id,
f.inst_name AS inst_name,
f.inst_group_id AS inst_group_id,
f.inst_group_no AS inst_group_no,
f.inst_group_name AS inst_group_name,
f.inst_iqc_flag AS inst_iqc_flag,
f.medtech_rpt_id AS medtech_rpt_id,
f.medtech_rpt_no AS medtech_rpt_no,
f.medtech_rpt_type_no AS medtech_rpt_type_no,
f.medtech_rpt_type_name AS medtech_rpt_type_name,
f.busi_type_desc AS busi_type_desc,
f.busi_scene AS busi_scene,
f.cv_activity_code AS cv_activity_code,
f.cv_activity_no AS cv_activity_no,
f.cv_activity_name AS cv_activity_name,
f.cv_content AS cv_content,
f.diag_consist_flag AS diag_consist_flag,
f.manual_flag AS manual_flag,
f.redo_flag AS redo_flag,
f.redo_at AS redo_at,
f.critical_at AS critical_at,
f.first_check_at AS first_check_at,
f.publish_at AS publish_at,
f.audit_at AS audit_at,
f.web_pub_flag AS web_pub_flag,
f.phone_call_pub_flag AS phone_call_pub_flag,
f.caller_by_no AS caller_by_no,
f.caller_by_name AS caller_by_name,
NULL::varchar(8) AS call_at,
f.ack_by_no AS ack_by_no,
f.ack_by_name AS ack_by_name,
f.ack_phone AS ack_phone,
f.ack_repeat_flag AS ack_repeat_flag,
f.out_rec_flag AS out_rec_flag,
f.confirm_dept_id AS confirm_dept_id,
f.confirm_dept_no AS confirm_dept_no,
f.confirm_dept_name AS confirm_dept_name,
f.confirm_at AS confirm_at,
f.notify_doctor_at AS notify_doctor_at,
f.handle_at AS handle_at,
f.handle_doc_no AS handle_doc_no,
f.handle_doc_name AS handle_doc_name,
f.phone_recall_flag AS phone_recall_flag,
f.recall_status AS recall_status,
f.recall_at AS recall_at,
f.recall_by_no AS recall_by_no,
f.recall_by_name AS recall_by_name,
f.recall_call_at AS recall_call_at,
f.recall_ack_phone AS recall_ack_phone,
f.exec_confirm_at AS exec_confirm_at,
f.exec_confirm_desc AS exec_confirm_desc,
f.exec_confirm_dept_id AS exec_confirm_dept_id,
f.exec_confirm_dept_no AS exec_confirm_dept_no,
f.exec_confirm_dept_name AS exec_confirm_dept_name,
f.exec_confirm_by_no AS exec_confirm_by_no,
f.exec_confirm_by_name AS exec_confirm_by_name,
f.critical_need_circulate_flag AS critical_need_circulate_flag,
f.critical_circulate_flag AS critical_circulate_flag,
f.cv_report_ontime_item_flag AS cv_report_ontime_item_flag,
f.verify_flag AS verify_flag,
f.memo AS memo,
f.serial_no AS serial_no,
f.ref_inst_code AS ref_inst_code,
f.test_inst_code AS test_inst_code,
f.current_status AS current_status,
f.hospital_area_id AS hospital_area_id,
f.hospital_area_no AS hospital_area_no,
f.hosp_scope_soid AS hosp_scope_soid,
f.hospital_soid AS hospital_soid,
f.sys_soid AS sys_soid,
f.is_del AS is_del,
f.created_at AS created_at,
f.modified_at AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at AS source_table_created_at,
f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_lis_qctag_panic_final f
INNER JOIN tmp.tmp_medtech_lis_qctag_panic_main m
ON f.lis_qctag_panic_id = m.lis_qctag_panic_id
AND f.hosp_scope_soid = m.hosp_scope_soid
AND f.sys_soid = m.sys_soid
ORDER BY
f.lis_qctag_panic_id,
     f.hosp_scope_soid,
     f.sys_soid
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_panic_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_panic_main;
```

## 子作业 15 (job516932984470235139 - MEDTECH_LIS_QCTAG_RPT_60_公版)

目标表：PUBLIC.MEDTECH_LIS_QCTAG_RPT


```sql
-- ============================================================
-- MEDTECH_LIS_QCTAG_RPT 临床检验专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_LIS_QCTAG_RPT
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_lis）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_临床检验ODS_SQL补全.xlsx 临床检验!S39:S42
-- 目标契约: HOSPITAL_HDW_GA2604 public.medtech_lis_qctag_rpt，98 字段，主键 lis_qctag_rpt_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 本次重生成（按通用 ETL 抽取模板规则重构）：
-- 1. 主临时表按参与源表分段 
UNION，每段源表不超过 4 张，去掉 EXISTS 嵌套子查询。
-- 2. 下游业务临时表全部从主临时表驱动，报告明细、就诊类型字典、检验结果异常、危急值通报分表落地，
--    不在关联条件中写 
CASE、CAST 或函数，转换字段先在上游临时表物化。
-- 3. 类型修复：inst_id 由整数显式转字符，source_table_created_at / local_table_created_at 按目标 varchar(64) 输出，
--    超长文本按目标长度截断，避免目标表写入失败。
-- 4. TAT 口径改造：检验前周转时长与实验室内周转时长按指标清单发文说明的分段节点重算，
--    检验前周转 = 标本采集到实验室接收标本，实验室内周转 = 实验室收到标本到发送报告。
-- ============================================================
-- ODS_SQL 口径实现（临床检验!S39:S42）：
-- INCORRECT_RPT_FLAG  依据 S41「实验室发出的不正确检验报告数」，筛选条件与 S41 ODS_SQL 保持一致：
--                     recyclecontent LIKE '%回收原因%'，并要求 lake_del_flag = 0 排除已删除记录。
--                     '%回收原因%' 关键字取自 S41 ODS_SQL 原文，直接作为可执行条件使用，不留在注释里。
--                     现场回收原因清单确定后只替换该字面量，多个回收原因在该条件上用 
OR 并列追加。
-- CORRECT_FLAG        依据 S42「同期检验报告总数」，分母不做质量过滤，未删除报告全部计入。
-- S41、S42 ODS_SQL 的统计时间窗为报告发布时间 bussinessdate 区间，由主临时表增量水位承接。
-- S41、S42 ODS_SQL 的 HOSPITALCODE = '机构代码' 为作业机构参数，由机构字典映射和多机构调度承接。
-- 检验总周转时间第90百分位数（S39）本身是聚合口径，不是本表逐行字段，
-- 本表按 S39 ODS_SQL 确认的时效节点落地标本采集、实验室接收、报告发布三个时间点，
-- 以及由这三个时间点派生的检验前周转分钟数与实验室内周转分钟数。
-- S39 ODS_SQL 的同源事实表 ods_wn_lis.dv_qt_tat_list 的节点定义为 cy 采样、rk 入库接收、fb 发布，
-- 与本文 采样 sampletime、入库 receivetime、发布 pubdatetime 一一对应，本表按报告级时间点取值，不做项目级区间聚合。
-- 检验前周转终点取 receivetime（入库时间，即实验室接收标本），不再取 workersigntime（签收时间）。
-- ============================================================
-- SOURCE_GAP / PENDING_CONFIRMATION（缺结构化来源或口径未闭环，按目标类型输出未知值，不以固定值冒充实现）：
-- cbc_flag / abg_flag / e_exam_flag / submi_t_rpt_45m_flag / blood_culture_flag / lab_dept_flag / statistic_flag
-- critical_need_circulate_flag / cv_report_ontime_item_flag / current_status
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_main;
CREATE TABLE tmp.tmp_medtech_lis_qctag_rpt_main
(
lis_qctag_rpt_id varchar(64),
serial_no numeric,
applyno numeric,
hospitalcode varchar(50),
subsyscode varchar(20),
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_medtech_lis_qctag_rpt_main
(
lis_qctag_rpt_id,
serial_no,
applyno,
hospitalcode,
subsyscode,
hospital_soid,
hosp_scope_soid,
sys_soid
)
SELECT DISTINCT
CASE
WHEN t.qt_work_group_code IS NULL
OR t.qt_pattype_code IS NULL
THEN concat_ws('_',
     CAST(t.serialno AS varchar),
     CAST(t.applyno AS varchar))
ELSE concat_ws(
'_',
CAST(t.serialno AS varchar),
CAST(t.applyno AS varchar),
t.qt_pattype_code,
t.qt_work_group_code
)
END AS lis_qctag_rpt_id,
t.serialno AS serial_no,
t.applyno AS applyno,
t.hospitalcode AS hospitalcode,
t.subsyscode AS subsyscode,
bop.id AS hospital_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
CASE
WHEN t.subsyscode = 'BIS' 
THEN 'WN_SX'
ELSE 'WN_LIS'
END AS sys_soid
FROM ods_wn_lis.dv_qt_report_list t
LEFT JOIN public.basedata_organization bop
ON t.hospitalcode = bop.code
AND bop.is_del = '0'
LEFT JOIN ods_wn_lis.slave ss
ON t.wardorreg = ss.slaveno
AND t.hospitalcode = ss.hospitalcode
AND t.subsyscode = ss.subsyscode
AND ss.classcode = '病人类型'
WHERE
(
t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ss.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CASE
WHEN t.qt_work_group_code IS NULL
OR t.qt_pattype_code IS NULL
THEN concat_ws('_',
     CAST(t.serialno AS varchar),
     CAST(t.applyno AS varchar))
ELSE concat_ws(
'_',
CAST(t.serialno AS varchar),
CAST(t.applyno AS varchar),
t.qt_pattype_code,
t.qt_work_group_code
)
END AS lis_qctag_rpt_id,
t.serialno AS serial_no,
t.applyno AS applyno,
t.hospitalcode AS hospitalcode,
t.subsyscode AS subsyscode,
bop.id AS hospital_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
CASE
WHEN t.subsyscode = 'BIS' 
THEN 'WN_SX'
ELSE 'WN_LIS'
END AS sys_soid
FROM ods_wn_lis.dv_qt_report_list t
INNER JOIN ods_wn_lis.lis_result lr
ON t.applyno = lr.applyno
AND t.hospitalcode = lr.hospitalcode
LEFT JOIN public.basedata_organization bop
ON t.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE
lr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CASE
WHEN t.qt_work_group_code IS NULL
OR t.qt_pattype_code IS NULL
THEN concat_ws('_',
     CAST(t.serialno AS varchar),
     CAST(t.applyno AS varchar))
ELSE concat_ws(
'_',
CAST(t.serialno AS varchar),
CAST(t.applyno AS varchar),
t.qt_pattype_code,
t.qt_work_group_code
)
END AS lis_qctag_rpt_id,
t.serialno AS serial_no,
t.applyno AS applyno,
t.hospitalcode AS hospitalcode,
t.subsyscode AS subsyscode,
bop.id AS hospital_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
CASE
WHEN t.subsyscode = 'BIS' 
THEN 'WN_SX'
ELSE 'WN_LIS'
END AS sys_soid
FROM ods_wn_lis.dv_qt_report_list t
INNER JOIN ods_wn_lis.dv_qt_panic_list pl
ON t.applyno = pl.reportno
AND t.hospitalcode = pl.hospitalcode
LEFT JOIN public.basedata_organization bop
ON t.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE
pl.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_medtech_lis_qctag_rpt_main_key
ON tmp.tmp_medtech_lis_qctag_rpt_main
(
lis_qctag_rpt_id,
hosp_scope_soid,
sys_soid
);
CREATE INDEX idx_tmp_medtech_lis_qctag_rpt_main_rpt
ON tmp.tmp_medtech_lis_qctag_rpt_main
(
applyno,
hospitalcode
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_01_rpt;
CREATE TABLE tmp.tmp_medtech_lis_qctag_rpt_01_rpt
(
lis_qctag_rpt_id varchar(64),
medtech_rpt_id varchar(64),
medtech_rpt_no varchar(64),
qt_work_group_id varchar(64),
qt_work_group_no varchar(64),
qt_work_group_name varchar(128),
test_cat_id varchar(64),
test_cat_no varchar(64),
test_cat_name varchar(128),
person_id varchar(64),
empi_id varchar(64),
baby_flag varchar(8),
newborn_no varchar(64),
pat_prop_id varchar(64),
pat_prop_no varchar(64),
pat_prop_name varchar(128),
qt_pat_type_no varchar(64),
qt_pat_type_name varchar(128),
phone varchar(64),
contact_addr_detail varchar(256),
encounter_id varchar(64),
encounter_type_code varchar(64),
omrn varchar(64),
his_req_no varchar(64),
tech_no varchar(64),
sign_at timestamp,
specimen_type_id varchar(64),
specimen_type_no varchar(64),
specimen_type_name varchar(128),
specimen_id varchar(64),
specimen_no varchar(64),
specimen_name varchar(128),
sample_desc_id varchar(64),
sample_desc_no varchar(64),
sample_desc_name varchar(128),
attendant_sign_at timestamp,
group_sign_at timestamp,
group_sec_sign_at timestamp,
in_at timestamp,
inst_group_id varchar(64),
inst_group_no varchar(64),
inst_group_name varchar(128),
inst_id varchar(64),
inst_no varchar(64),
inst_name varchar(128),
first_pub_at timestamp,
publish_at timestamp,
recovery_flag varchar(8),
recovery_at timestamp,
recovery_by_no varchar(64),
recovery_by_name varchar(128),
pub_recovery numeric(9,
     2),
recovery_content varchar(256),
his_charging_item_group_id varchar(512),
his_charging_item_group_no varchar(512),
his_charging_item_group_name varchar(4000),
charge_amount numeric(9,
     2),
auto_verify_flag varchar(8),
critical_flag varchar(8),
incorrect_rpt_flag varchar(8),
correct_flag varchar(8),
critical_need_circulate_flag varchar(8),
cv_report_ontime_item_flag varchar(8),
urgent_flag varchar(8),
cbc_flag varchar(8),
abg_flag varchar(8),
e_exam_flag varchar(8),
submi_t_rpt_45m_flag varchar(8),
blood_culture_flag varchar(8),
biohazard_flag varchar(8),
lab_dept_flag varchar(8),
statistic_flag varchar(8),
qt_print_access_status varchar(8),
serial_no integer,
ref_inst_code varchar(64),
test_inst_code varchar(64),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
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
local_table_created_at varchar(64),
sampled_at timestamp,
pre_analytic_tat_min numeric(9,
     2),
intra_analytic_tat_min numeric(9,
     2)
);
INSERT INTO tmp.tmp_medtech_lis_qctag_rpt_01_rpt
(
lis_qctag_rpt_id,
medtech_rpt_id,
medtech_rpt_no,
qt_work_group_id,
qt_work_group_no,
qt_work_group_name,
test_cat_id,
test_cat_no,
test_cat_name,
person_id,
empi_id,
baby_flag,
newborn_no,
pat_prop_id,
pat_prop_no,
pat_prop_name,
qt_pat_type_no,
qt_pat_type_name,
phone,
contact_addr_detail,
encounter_id,
encounter_type_code,
omrn,
his_req_no,
tech_no,
sign_at,
specimen_type_id,
specimen_type_no,
specimen_type_name,
specimen_id,
specimen_no,
specimen_name,
sample_desc_id,
sample_desc_no,
sample_desc_name,
attendant_sign_at,
group_sign_at,
group_sec_sign_at,
in_at,
inst_group_id,
inst_group_no,
inst_group_name,
inst_id,
inst_no,
inst_name,
first_pub_at,
publish_at,
recovery_flag,
recovery_at,
recovery_by_no,
recovery_by_name,
pub_recovery,
recovery_content,
his_charging_item_group_id,
his_charging_item_group_no,
his_charging_item_group_name,
charge_amount,
auto_verify_flag,
critical_flag,
incorrect_rpt_flag,
correct_flag,
critical_need_circulate_flag,
cv_report_ontime_item_flag,
urgent_flag,
cbc_flag,
abg_flag,
e_exam_flag,
submi_t_rpt_45m_flag,
blood_culture_flag,
biohazard_flag,
lab_dept_flag,
statistic_flag,
qt_print_access_status,
serial_no,
ref_inst_code,
test_inst_code,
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
sampled_at,
pre_analytic_tat_min,
intra_analytic_tat_min
)
SELECT
m.lis_qctag_rpt_id AS lis_qctag_rpt_id,
CAST(t.applyno AS varchar) AS medtech_rpt_id,
CAST(t.applyno AS varchar) AS medtech_rpt_no,
COALESCE(t.qt_work_group_code,
     '') AS qt_work_group_id,
COALESCE(t.qt_work_group_code,
     '') AS qt_work_group_no,
COALESCE(t.qt_work_group_name,
     '') AS qt_work_group_name,
t.examcode AS test_cat_id,
t.examcode AS test_cat_no,
t.examname AS test_cat_name,
t.patientid AS person_id,
t.empiid AS empi_id,
CASE
WHEN COALESCE(t.babyflag,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS baby_flag,
t.yexh AS newborn_no,
SUBSTRING(t.patpropcode,
     1,
     64) AS pat_prop_id,
SUBSTRING(t.patpropcode,
     1,
     64) AS pat_prop_no,
t.patpropname AS pat_prop_name,
t.qt_pattype_code AS qt_pat_type_no,
t.qt_pattype_name AS qt_pat_type_name,
t.m_phone AS phone,
t.address AS contact_addr_detail,
t.cureno AS encounter_id,
CASE
WHEN ss.slavename = '门诊' 
THEN '138138'
WHEN ss.slavename = '急诊' 
THEN '138139'
WHEN ss.slavename = '体检' 
THEN '138140'
WHEN ss.slavename = '住院' 
THEN '145235'
WHEN ss.slavename = '家床' 
THEN '145236'
ELSE '138141'
END AS encounter_type_code,
t.hospno AS omrn,
t.orgapplyno AS his_req_no,
t.techno AS tech_no,
t.workersigntime AS sign_at,
t.mainsamplecode AS specimen_type_id,
t.mainsamplecode AS specimen_type_no,
t.mainsamplename AS specimen_type_name,
t.samplecode AS specimen_id,
t.samplecode AS specimen_no,
t.samplename AS specimen_name,
t.sampledesccode AS sample_desc_id,
t.sampledesccode AS sample_desc_no,
t.sampledescname AS sample_desc_name,
t.workersigntime AS attendant_sign_at,
t.groupsigntime AS group_sign_at,
t.groupsecsigntime AS group_sec_sign_at,
t.receivetime AS in_at,
t.instgroupcode AS inst_group_id,
t.instgroupcode AS inst_group_no,
t.instgroupname AS inst_group_name,
CAST(t.instid AS varchar) AS inst_id,
t.instcode AS inst_no,
t.instname AS inst_name,
t.firstpubtime AS first_pub_at,
t.pubdatetime AS publish_at,
CASE
WHEN COALESCE(t.recycleflag,
     0) <> 0 
THEN '98175'
ELSE '98176'
END AS recovery_flag,
t.recycletime AS recovery_at,
t.recycleuserid AS recovery_by_no,
t.recycleusername AS recovery_by_name,
CAST(t.pub_recycle AS numeric(9,
     2)) AS pub_recovery,
SUBSTRING(t.recyclecontent,
     1,
     256) AS recovery_content,
t.hisordercode AS his_charging_item_group_id,
t.hisordercode AS his_charging_item_group_no,
t.hisordername AS his_charging_item_group_name,
CAST(t.chargeamount AS numeric(9,
     2)) AS charge_amount,
CASE
WHEN t.autoverifyflag = '1' 
THEN '98175'
ELSE '98176'
END AS auto_verify_flag,
CASE
WHEN COALESCE(t.panicflag,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS critical_flag,
-- 报告不正确标志：回收原因：填写具体的回收原因，多个原因用OR链接
CASE
WHEN COALESCE(t.lake_del_flag,
     0) = 0
AND t.recyclecontent LIKE '%回收原因%'
THEN '98175'
ELSE '98176'
END AS incorrect_rpt_flag,
-- 报告正确标志：同期检验报告总数口径，未删除报告全部计入分母
CASE
WHEN COALESCE(t.lake_del_flag,
     0) = 0 
THEN '98175'
ELSE '98176'
END AS correct_flag,
NULL::varchar(8) AS critical_need_circulate_flag,
NULL::varchar(8) AS cv_report_ontime_item_flag,
CASE
WHEN COALESCE(t.mjzbz,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS urgent_flag,
NULL::varchar(8) AS cbc_flag,
NULL::varchar(8) AS abg_flag,
NULL::varchar(8) AS e_exam_flag,
NULL::varchar(8) AS submi_t_rpt_45m_flag,
NULL::varchar(8) AS blood_culture_flag,
CASE
WHEN COALESCE(t.biohazardflag,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS biohazard_flag,
NULL::varchar(8) AS lab_dept_flag,
NULL::varchar(8) AS statistic_flag,
CASE
WHEN COALESCE(t.qt_printaccess_status,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS qt_print_access_status,
CAST(t.serialno AS integer) AS serial_no,
t.srclab AS ref_inst_code,
t.targetlab AS test_inst_code,
NULL::varchar(64) AS current_status,
t.hospitalcode AS hospital_area_id,
t.hospitalcode AS hospital_area_no,
m.hosp_scope_soid AS hosp_scope_soid,
m.hospital_soid AS hospital_soid,
m.sys_soid AS sys_soid,
CAST(COALESCE(t.lake_del_flag,
     0) AS smallint) AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
CAST(t.lake_modified_at AS varchar) AS source_table_created_at,
CAST(NOW() AS varchar) AS local_table_created_at,
-- 标本采集时间：检验总周转时间与检验前周转时间的起点
t.sampletime AS sampled_at,
-- 检验前周转时长分钟数 = 实验室接收标本（入库时间）减去标本采集时间
CASE
WHEN t.receivetime IS NOT NULL
AND t.sampletime IS NOT NULL
AND t.receivetime >= t.sampletime
THEN CAST(EXTRACT(EPOCH 
FROM (t.receivetime - t.sampletime)) / 60 AS numeric(9,
     2))
ELSE NULL
END AS pre_analytic_tat_min,
-- 实验室内周转时长分钟数 = 报告发布时间减去实验室接收标本（入库时间）
CASE
WHEN t.pubdatetime IS NOT NULL
AND t.receivetime IS NOT NULL
AND t.pubdatetime >= t.receivetime
THEN CAST(EXTRACT(EPOCH 
FROM (t.pubdatetime - t.receivetime)) / 60 AS numeric(9,
     2))
ELSE NULL
END AS intra_analytic_tat_min
FROM tmp.tmp_medtech_lis_qctag_rpt_main m
INNER JOIN ods_wn_lis.dv_qt_report_list t
ON m.serial_no = t.serialno
AND m.applyno = t.applyno
AND m.hospitalcode = t.hospitalcode
LEFT JOIN ods_wn_lis.slave ss
ON t.wardorreg = ss.slaveno
AND t.hospitalcode = ss.hospitalcode
AND t.subsyscode = ss.subsyscode
AND ss.classcode = '病人类型'
;
CREATE INDEX idx_tmp_medtech_lis_qctag_rpt_01_rpt_key
ON tmp.tmp_medtech_lis_qctag_rpt_01_rpt
(
lis_qctag_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_02_enc_type;
CREATE TABLE tmp.tmp_medtech_lis_qctag_rpt_02_enc_type
(
lis_qctag_rpt_id varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128)
);
INSERT INTO tmp.tmp_medtech_lis_qctag_rpt_02_enc_type
(
lis_qctag_rpt_id,
encounter_type_no,
encounter_type_name
)
SELECT
b.lis_qctag_rpt_id AS lis_qctag_rpt_id,
MAX(
CASE
WHEN vs.code_system_id = '97746'
AND vs.is_del = 0
THEN vs.value_no
END
) AS encounter_type_no,
MAX(
CASE
WHEN vs.code_system_id = '97746'
AND vs.is_del = 0
THEN vs.value_desc
END
) AS encounter_type_name
FROM tmp.tmp_medtech_lis_qctag_rpt_01_rpt b
LEFT JOIN public.value_set vs
ON CAST(b.encounter_type_code AS VARCHAR) = vs.value_id
GROUP BY
b.lis_qctag_rpt_id
;
CREATE INDEX idx_tmp_medtech_lis_qctag_rpt_02_enc_type_key
ON tmp.tmp_medtech_lis_qctag_rpt_02_enc_type
(
lis_qctag_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_03_result;
CREATE TABLE tmp.tmp_medtech_lis_qctag_rpt_03_result
(
lis_qctag_rpt_id varchar(64),
abnormal_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_lis_qctag_rpt_03_result
(
lis_qctag_rpt_id,
abnormal_flag
)
SELECT
m.lis_qctag_rpt_id AS lis_qctag_rpt_id,
CASE
WHEN MAX(
CASE
WHEN lr.highlowflag IN ('H',
     'L',
     'HH',
     'LL',
     'A') 
THEN 1
ELSE 0
END
) = 1
THEN '98175'
ELSE '98176'
END AS abnormal_flag
FROM tmp.tmp_medtech_lis_qctag_rpt_main m
INNER JOIN ods_wn_lis.lis_result lr
ON m.applyno = lr.applyno
AND m.hospitalcode = lr.hospitalcode
WHERE
COALESCE(lr.lake_del_flag,
     0) = 0
GROUP BY
m.lis_qctag_rpt_id
;
CREATE INDEX idx_tmp_medtech_lis_qctag_rpt_03_result_key
ON tmp.tmp_medtech_lis_qctag_rpt_03_result
(
lis_qctag_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_04_panic;
CREATE TABLE tmp.tmp_medtech_lis_qctag_rpt_04_panic
(
lis_qctag_rpt_id varchar(64),
critical_circulate_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_lis_qctag_rpt_04_panic
(
lis_qctag_rpt_id,
critical_circulate_flag
)
SELECT
m.lis_qctag_rpt_id AS lis_qctag_rpt_id,
CASE
WHEN MAX(
CASE
WHEN pl.pubdate IS NOT NULL 
THEN 1
ELSE 0
END
) = 1
THEN '98175'
ELSE '98176'
END AS critical_circulate_flag
FROM tmp.tmp_medtech_lis_qctag_rpt_main m
INNER JOIN ods_wn_lis.dv_qt_panic_list pl
ON m.applyno = pl.reportno
AND m.hospitalcode = pl.hospitalcode
WHERE
COALESCE(pl.lake_del_flag,
     0) = 0
GROUP BY
m.lis_qctag_rpt_id
;
CREATE INDEX idx_tmp_medtech_lis_qctag_rpt_04_panic_key
ON tmp.tmp_medtech_lis_qctag_rpt_04_panic
(
lis_qctag_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_final;
CREATE TABLE tmp.tmp_medtech_lis_qctag_rpt_final
(
lis_qctag_rpt_id varchar(64),
medtech_rpt_id varchar(64),
medtech_rpt_no varchar(64),
qt_work_group_id varchar(64),
qt_work_group_no varchar(64),
qt_work_group_name varchar(128),
test_cat_id varchar(64),
test_cat_no varchar(64),
test_cat_name varchar(128),
person_id varchar(64),
empi_id varchar(64),
baby_flag varchar(8),
newborn_no varchar(64),
pat_prop_id varchar(64),
pat_prop_no varchar(64),
pat_prop_name varchar(128),
qt_pat_type_no varchar(64),
qt_pat_type_name varchar(128),
phone varchar(64),
contact_addr_detail varchar(256),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
omrn varchar(64),
his_req_no varchar(64),
tech_no varchar(64),
sign_at timestamp,
specimen_type_id varchar(64),
specimen_type_no varchar(64),
specimen_type_name varchar(128),
specimen_id varchar(64),
specimen_no varchar(64),
specimen_name varchar(128),
sample_desc_id varchar(64),
sample_desc_no varchar(64),
sample_desc_name varchar(128),
attendant_sign_at timestamp,
group_sign_at timestamp,
group_sec_sign_at timestamp,
in_at timestamp,
inst_group_id varchar(64),
inst_group_no varchar(64),
inst_group_name varchar(128),
inst_id varchar(64),
inst_no varchar(64),
inst_name varchar(128),
first_pub_at timestamp,
publish_at timestamp,
recovery_flag varchar(8),
recovery_at timestamp,
recovery_by_no varchar(64),
recovery_by_name varchar(128),
pub_recovery numeric(9,
     2),
recovery_content varchar(256),
his_charging_item_group_id varchar(512),
his_charging_item_group_no varchar(512),
his_charging_item_group_name varchar(4000),
charge_amount numeric(9,
     2),
auto_verify_flag varchar(8),
abnormal_flag varchar(8),
critical_flag varchar(8),
incorrect_rpt_flag varchar(8),
correct_flag varchar(8),
critical_need_circulate_flag varchar(8),
critical_circulate_flag varchar(8),
cv_report_ontime_item_flag varchar(8),
urgent_flag varchar(8),
cbc_flag varchar(8),
abg_flag varchar(8),
e_exam_flag varchar(8),
submi_t_rpt_45m_flag varchar(8),
blood_culture_flag varchar(8),
biohazard_flag varchar(8),
lab_dept_flag varchar(8),
statistic_flag varchar(8),
qt_print_access_status varchar(8),
serial_no integer,
ref_inst_code varchar(64),
test_inst_code varchar(64),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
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
local_table_created_at varchar(64),
sampled_at timestamp,
pre_analytic_tat_min numeric(9,
     2),
intra_analytic_tat_min numeric(9,
     2)
);
INSERT INTO tmp.tmp_medtech_lis_qctag_rpt_final
(
lis_qctag_rpt_id,
medtech_rpt_id,
medtech_rpt_no,
qt_work_group_id,
qt_work_group_no,
qt_work_group_name,
test_cat_id,
test_cat_no,
test_cat_name,
person_id,
empi_id,
baby_flag,
newborn_no,
pat_prop_id,
pat_prop_no,
pat_prop_name,
qt_pat_type_no,
qt_pat_type_name,
phone,
contact_addr_detail,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
omrn,
his_req_no,
tech_no,
sign_at,
specimen_type_id,
specimen_type_no,
specimen_type_name,
specimen_id,
specimen_no,
specimen_name,
sample_desc_id,
sample_desc_no,
sample_desc_name,
attendant_sign_at,
group_sign_at,
group_sec_sign_at,
in_at,
inst_group_id,
inst_group_no,
inst_group_name,
inst_id,
inst_no,
inst_name,
first_pub_at,
publish_at,
recovery_flag,
recovery_at,
recovery_by_no,
recovery_by_name,
pub_recovery,
recovery_content,
his_charging_item_group_id,
his_charging_item_group_no,
his_charging_item_group_name,
charge_amount,
auto_verify_flag,
abnormal_flag,
critical_flag,
incorrect_rpt_flag,
correct_flag,
critical_need_circulate_flag,
critical_circulate_flag,
cv_report_ontime_item_flag,
urgent_flag,
cbc_flag,
abg_flag,
e_exam_flag,
submi_t_rpt_45m_flag,
blood_culture_flag,
biohazard_flag,
lab_dept_flag,
statistic_flag,
qt_print_access_status,
serial_no,
ref_inst_code,
test_inst_code,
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
sampled_at,
pre_analytic_tat_min,
intra_analytic_tat_min
)
SELECT
b.lis_qctag_rpt_id AS lis_qctag_rpt_id,
b.medtech_rpt_id AS medtech_rpt_id,
b.medtech_rpt_no AS medtech_rpt_no,
b.qt_work_group_id AS qt_work_group_id,
b.qt_work_group_no AS qt_work_group_no,
b.qt_work_group_name AS qt_work_group_name,
b.test_cat_id AS test_cat_id,
b.test_cat_no AS test_cat_no,
b.test_cat_name AS test_cat_name,
b.person_id AS person_id,
b.empi_id AS empi_id,
b.baby_flag AS baby_flag,
b.newborn_no AS newborn_no,
b.pat_prop_id AS pat_prop_id,
b.pat_prop_no AS pat_prop_no,
b.pat_prop_name AS pat_prop_name,
b.qt_pat_type_no AS qt_pat_type_no,
b.qt_pat_type_name AS qt_pat_type_name,
b.phone AS phone,
b.contact_addr_detail AS contact_addr_detail,
b.encounter_id AS encounter_id,
b.encounter_type_code AS encounter_type_code,
d.encounter_type_no AS encounter_type_no,
d.encounter_type_name AS encounter_type_name,
b.omrn AS omrn,
b.his_req_no AS his_req_no,
b.tech_no AS tech_no,
b.sign_at AS sign_at,
b.specimen_type_id AS specimen_type_id,
b.specimen_type_no AS specimen_type_no,
b.specimen_type_name AS specimen_type_name,
b.specimen_id AS specimen_id,
b.specimen_no AS specimen_no,
b.specimen_name AS specimen_name,
b.sample_desc_id AS sample_desc_id,
b.sample_desc_no AS sample_desc_no,
b.sample_desc_name AS sample_desc_name,
b.attendant_sign_at AS attendant_sign_at,
b.group_sign_at AS group_sign_at,
b.group_sec_sign_at AS group_sec_sign_at,
b.in_at AS in_at,
b.inst_group_id AS inst_group_id,
b.inst_group_no AS inst_group_no,
b.inst_group_name AS inst_group_name,
b.inst_id AS inst_id,
b.inst_no AS inst_no,
b.inst_name AS inst_name,
b.first_pub_at AS first_pub_at,
b.publish_at AS publish_at,
b.recovery_flag AS recovery_flag,
b.recovery_at AS recovery_at,
b.recovery_by_no AS recovery_by_no,
b.recovery_by_name AS recovery_by_name,
b.pub_recovery AS pub_recovery,
b.recovery_content AS recovery_content,
b.his_charging_item_group_id AS his_charging_item_group_id,
b.his_charging_item_group_no AS his_charging_item_group_no,
b.his_charging_item_group_name AS his_charging_item_group_name,
b.charge_amount AS charge_amount,
b.auto_verify_flag AS auto_verify_flag,
COALESCE(r.abnormal_flag,
     '98176') AS abnormal_flag,
b.critical_flag AS critical_flag,
b.incorrect_rpt_flag AS incorrect_rpt_flag,
b.correct_flag AS correct_flag,
b.critical_need_circulate_flag AS critical_need_circulate_flag,
COALESCE(p.critical_circulate_flag,
     '98176') AS critical_circulate_flag,
b.cv_report_ontime_item_flag AS cv_report_ontime_item_flag,
b.urgent_flag AS urgent_flag,
b.cbc_flag AS cbc_flag,
b.abg_flag AS abg_flag,
b.e_exam_flag AS e_exam_flag,
b.submi_t_rpt_45m_flag AS submi_t_rpt_45m_flag,
b.blood_culture_flag AS blood_culture_flag,
b.biohazard_flag AS biohazard_flag,
b.lab_dept_flag AS lab_dept_flag,
b.statistic_flag AS statistic_flag,
b.qt_print_access_status AS qt_print_access_status,
b.serial_no AS serial_no,
b.ref_inst_code AS ref_inst_code,
b.test_inst_code AS test_inst_code,
b.current_status AS current_status,
b.hospital_area_id AS hospital_area_id,
b.hospital_area_no AS hospital_area_no,
b.hosp_scope_soid AS hosp_scope_soid,
b.hospital_soid AS hospital_soid,
b.sys_soid AS sys_soid,
b.is_del AS is_del,
b.created_at AS created_at,
b.modified_at AS modified_at,
b.sys_data_source AS sys_data_source,
b.is_sync AS is_sync,
b.local_created_at AS local_created_at,
b.local_modified_at AS local_modified_at,
b.source_table_created_at AS source_table_created_at,
b.local_table_created_at AS local_table_created_at,
b.sampled_at AS sampled_at,
b.pre_analytic_tat_min AS pre_analytic_tat_min,
b.intra_analytic_tat_min AS intra_analytic_tat_min
FROM tmp.tmp_medtech_lis_qctag_rpt_01_rpt b
LEFT JOIN tmp.tmp_medtech_lis_qctag_rpt_02_enc_type d
ON b.lis_qctag_rpt_id = d.lis_qctag_rpt_id
LEFT JOIN tmp.tmp_medtech_lis_qctag_rpt_03_result r
ON b.lis_qctag_rpt_id = r.lis_qctag_rpt_id
LEFT JOIN tmp.tmp_medtech_lis_qctag_rpt_04_panic p
ON b.lis_qctag_rpt_id = p.lis_qctag_rpt_id
;
CREATE INDEX idx_tmp_medtech_lis_qctag_rpt_final_key
ON tmp.tmp_medtech_lis_qctag_rpt_final
(
lis_qctag_rpt_id,
hosp_scope_soid,
sys_soid
);
DELETE 
FROM public.MEDTECH_LIS_QCTAG_RPT t
USING tmp.tmp_medtech_lis_qctag_rpt_main m
WHERE
t.lis_qctag_rpt_id = m.lis_qctag_rpt_id
AND t.hosp_scope_soid = m.hosp_scope_soid
AND t.sys_soid = m.sys_soid
;
INSERT INTO public.MEDTECH_LIS_QCTAG_RPT
(
lis_qctag_rpt_id,
medtech_rpt_id,
medtech_rpt_no,
qt_work_group_id,
qt_work_group_no,
qt_work_group_name,
test_cat_id,
test_cat_no,
test_cat_name,
person_id,
empi_id,
baby_flag,
newborn_no,
pat_prop_id,
pat_prop_no,
pat_prop_name,
qt_pat_type_no,
qt_pat_type_name,
phone,
contact_addr_detail,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
omrn,
his_req_no,
tech_no,
sign_at,
specimen_type_id,
specimen_type_no,
specimen_type_name,
specimen_id,
specimen_no,
specimen_name,
sample_desc_id,
sample_desc_no,
sample_desc_name,
attendant_sign_at,
group_sign_at,
group_sec_sign_at,
in_at,
inst_group_id,
inst_group_no,
inst_group_name,
inst_id,
inst_no,
inst_name,
first_pub_at,
publish_at,
recovery_flag,
recovery_at,
recovery_by_no,
recovery_by_name,
pub_recovery,
recovery_content,
his_charging_item_group_id,
his_charging_item_group_no,
his_charging_item_group_name,
charge_amount,
auto_verify_flag,
abnormal_flag,
critical_flag,
incorrect_rpt_flag,
correct_flag,
critical_need_circulate_flag,
critical_circulate_flag,
cv_report_ontime_item_flag,
urgent_flag,
cbc_flag,
abg_flag,
e_exam_flag,
submi_t_rpt_45m_flag,
blood_culture_flag,
biohazard_flag,
lab_dept_flag,
statistic_flag,
qt_print_access_status,
serial_no,
ref_inst_code,
test_inst_code,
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
sampled_at,
pre_analytic_tat_min,
intra_analytic_tat_min
)
SELECT
f.lis_qctag_rpt_id AS lis_qctag_rpt_id,
     -- 检验报告质量管理标签ID
f.medtech_rpt_id AS medtech_rpt_id,
     -- 医技报告标识
f.medtech_rpt_no AS medtech_rpt_no,
     -- 医技报告单号
f.qt_work_group_id AS qt_work_group_id,
     -- 质量指标专业组标识
f.qt_work_group_no AS qt_work_group_no,
     -- 质量指标专业组编码
f.qt_work_group_name AS qt_work_group_name,
     -- 质量指标专业组名称
f.test_cat_id AS test_cat_id,
     -- 检验分类标识
f.test_cat_no AS test_cat_no,
     -- 检验分类编码
f.test_cat_name AS test_cat_name,
     -- 检验分类名称
f.person_id AS person_id,
     -- 个人信息标识
f.empi_id AS empi_id,
     -- 患者主索引
f.baby_flag AS baby_flag,
     -- 婴儿标志
f.newborn_no AS newborn_no,
     -- 婴儿序号
f.pat_prop_id AS pat_prop_id,
     -- 病人特征标识
f.pat_prop_no AS pat_prop_no,
     -- 病人特征编码
f.pat_prop_name AS pat_prop_name,
     -- 病人特征名称
f.qt_pat_type_no AS qt_pat_type_no,
     -- 质量指标病人类型编码
f.qt_pat_type_name AS qt_pat_type_name,
     -- 质量指标病人类型名称
f.phone AS phone,
     -- 联系电话
f.contact_addr_detail AS contact_addr_detail,
     -- 联系人详细地址
f.encounter_id AS encounter_id,
     -- 就诊标识
f.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
f.encounter_type_no AS encounter_type_no,
     -- 就诊类型编码
f.encounter_type_name AS encounter_type_name,
     -- 就诊类型名称
f.omrn AS omrn,
     -- 门诊病历号
f.his_req_no AS his_req_no,
     -- HIS 申请单号
f.tech_no AS tech_no,
     -- 样本号
f.sign_at AS sign_at,
     -- 标本签收时间
f.specimen_type_id AS specimen_type_id,
     -- 标本大类标识
f.specimen_type_no AS specimen_type_no,
     -- 标本大类编码
f.specimen_type_name AS specimen_type_name,
     -- 标本大类名称
f.specimen_id AS specimen_id,
     -- 标本种类标识
f.specimen_no AS specimen_no,
     -- 标本种类编码
f.specimen_name AS specimen_name,
     -- 标本种类名称
f.sample_desc_id AS sample_desc_id,
     -- 标本说明标识
f.sample_desc_no AS sample_desc_no,
     -- 标本说明编码
f.sample_desc_name AS sample_desc_name,
     -- 标本说明名称
f.attendant_sign_at AS attendant_sign_at,
     -- 护工签收时间
f.group_sign_at AS group_sign_at,
     -- 小组签收时间
f.group_sec_sign_at AS group_sec_sign_at,
     -- 小组二级签收时间
f.in_at AS in_at,
     -- 入库时间
f.inst_group_id AS inst_group_id,
     -- 仪器工作组标识
f.inst_group_no AS inst_group_no,
     -- 仪器工作组编码
f.inst_group_name AS inst_group_name,
     -- 仪器工作组名称
f.inst_id AS inst_id,
     -- 仪器标识
f.inst_no AS inst_no,
     -- 仪器编码
f.inst_name AS inst_name,
     -- 仪器名称
f.first_pub_at AS first_pub_at,
     -- 首次发布时间
f.publish_at AS publish_at,
     -- 报告发布时间
f.recovery_flag AS recovery_flag,
     -- 回收标志
f.recovery_at AS recovery_at,
     -- 回收时间
f.recovery_by_no AS recovery_by_no,
     -- 回收人
f.recovery_by_name AS recovery_by_name,
     -- 回收人姓名
f.pub_recovery AS pub_recovery,
     -- 回收间隔
f.recovery_content AS recovery_content,
     -- 报告回收备注
f.his_charging_item_group_id AS his_charging_item_group_id,
     -- HIS 收费项目标识集合
f.his_charging_item_group_no AS his_charging_item_group_no,
     -- HIS 收费项目编码集合
f.his_charging_item_group_name AS his_charging_item_group_name,
     -- HIS 收费项目名称集合
f.charge_amount AS charge_amount,
     -- 收费金额
f.auto_verify_flag AS auto_verify_flag,
     -- 是否自动审核通过
f.abnormal_flag AS abnormal_flag,
     -- 异常标志
f.critical_flag AS critical_flag,
     -- 危急标志
f.incorrect_rpt_flag AS incorrect_rpt_flag,
     -- 报告不正确标志
f.correct_flag AS correct_flag,
     -- 报告正确标志
f.critical_need_circulate_flag AS critical_need_circulate_flag,
     -- 危急值需要通报标志
f.critical_circulate_flag AS critical_circulate_flag,
     -- 危急值通报标志
f.cv_report_ontime_item_flag AS cv_report_ontime_item_flag,
     -- 危急值通报及时标志
f.urgent_flag AS urgent_flag,
     -- 加急标志
f.cbc_flag AS cbc_flag,
     -- 血常规检验标志
f.abg_flag AS abg_flag,
     -- 动脉血气分析标志
f.e_exam_flag AS e_exam_flag,
     -- 病原学送检标志
f.submi_t_rpt_45m_flag AS submi_t_rpt_45m_flag,
     -- 45 分钟内报告发布标志
f.blood_culture_flag AS blood_culture_flag,
     -- 血培养标志
f.biohazard_flag AS biohazard_flag,
     -- 传染病标志
f.lab_dept_flag AS lab_dept_flag,
     -- 检验科标志
f.statistic_flag AS statistic_flag,
     -- 统计标志
f.qt_print_access_status AS qt_print_access_status,
     -- 打印预览标志
f.serial_no AS serial_no,
     -- 自增序列号
f.ref_inst_code AS ref_inst_code,
     -- 送检机构代码
f.test_inst_code AS test_inst_code,
     -- 检验机构代码
f.current_status AS current_status,
     -- 当前记录状态
f.hospital_area_id AS hospital_area_id,
     -- 院区标识
f.hospital_area_no AS hospital_area_no,
     -- 院区编码
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构 SOID
f.hospital_soid AS hospital_soid,
     -- 医院 SOID
f.sys_soid AS sys_soid,
     -- 系统 SOID
f.is_del AS is_del,
     -- 逻辑删除
f.created_at AS created_at,
     -- 创建日期时间
f.modified_at AS modified_at,
     -- 最后修改日期时间
f.sys_data_source AS sys_data_source,
     -- 系统数据来源
f.is_sync AS is_sync,
     -- 是否同步
f.local_created_at AS local_created_at,
     -- 本地创建时间
f.local_modified_at AS local_modified_at,
     -- 本地修改时间
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间
f.local_table_created_at AS local_table_created_at,
     -- 本地表创建时间
f.sampled_at AS sampled_at,
     -- 标本采集时间
f.pre_analytic_tat_min AS pre_analytic_tat_min,
     -- 检验前周转时长分钟数
f.intra_analytic_tat_min AS intra_analytic_tat_min -- 实验室内周转时长分钟数
FROM tmp.tmp_medtech_lis_qctag_rpt_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_01_rpt;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_02_enc_type;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_03_result;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_04_panic;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_main;
```

## 子作业 16 (job516932986617718785 - MEDTECH_LIS_QCTAG_SAMPLE_60_公版)

目标表：PUBLIC.MEDTECH_LIS_QCTAG_SAMPLE


```sql
-- ============================================================
-- MEDTECH_LIS_QCTAG_SAMPLE 临床检验专业60 HDW抽取脚本
-- 业务基线: 临床检验!S6:S48 与同名60基线脚本
-- 目标契约: HOSPITAL_HDW_GA2604 实时元数据
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- 未知业务事实以NULL::类型表示，不以固定值冒充实现
-- ODS_SQL_EVIDENCE: 临床检验!S7/S10/S13/S16/S17/S19/S20/S22 给出可执行口径，对应 flag 已按该口径实现
-- ODS_SQL_EVIDENCE: 标本不合格分类代码 01-24/90 取自 LIS 标本不合格分类字典（工作簿内嵌字典图）
-- PENDING_CONFIRMATION: current_status - 当前状态字典及来源未闭环
-- PENDING_CONFIRMATION: iv_spec_collect_flag - 业务口径未闭环
-- PENDING_CONFIRMATION: lab_dept_flag - 业务口径未闭环
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_sample_00_dept;
CREATE TABLE tmp.tmp_medtech_lis_qctag_sample_00_dept
(
deptid_text varchar(64),
hospitalcode varchar(64),
deptcode varchar(64),
deptname varchar(128),
lake_modified_at timestamp,
lake_del_flag integer
);
INSERT INTO tmp.tmp_medtech_lis_qctag_sample_00_dept
(
deptid_text,
hospitalcode,
deptcode,
deptname,
lake_modified_at,
lake_del_flag
)
SELECT
CAST(dept.deptid AS varchar) AS deptid_text,
dept.hospitalcode,
dept.deptcode,
dept.deptname,
dept.lake_modified_at,
dept.lake_del_flag
FROM ods_wn_lis.sys_dept dept;
-- group: QC-临床检验专业
-- job_id: 493921722224834562
-- job_name: MEDTECH_LIS_QCTAG_SAMPLE_60
-- job_update_time: 2026-07-06 15:47:23
-- exported_at: 2026-07-07T10:28:09
-- ============================================================
-- MEDTECH_LIS_QCTAG_SAMPLE 医技检验质控 HDW 抽取脚本（性能优化版）
-- 目标表：public.medtech_lis_qctag_sample
-- 源库：ods
-- 目标库：public
-- 优化要点：
-- 1. 移除不必要的 
LEFT JOIN slave，改用 
CASE 
WHEN 直接映射
-- 2. 
WHERE 条件避免 
OR，改用 EXISTS 检查增量
-- 3. 减少 DISTINCT 操作
-- 4. 优化报告表关联，只获取必要的 publish_at
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_sample_main;
CREATE TABLE tmp.tmp_medtech_lis_qctag_sample_main
(
lis_qctag_sample_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
PRIMARY KEY (lis_qctag_sample_id,
     sys_soid,
     hosp_scope_soid)
);
-- 优化：主临时表只从主表获取增量数据，避免 
OR 条件
INSERT INTO tmp.tmp_medtech_lis_qctag_sample_main
(
lis_qctag_sample_id,
sys_soid,
hosp_scope_soid
)
SELECT
CASE 
WHEN (t.qt_work_group_code IS NULL 
OR t.qt_pattype_code IS NULL 
OR t.txm IS NULL)
THEN concat_ws('_',
     t.serialno::varchar,
     t.orderno)
ELSE concat_ws('_',
     t.serialno::varchar,
     t.txm,
     t.qt_pattype_code,
     t.qt_work_group_code)
END AS lis_qctag_sample_id,
'WN_LIS' AS sys_soid,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid
FROM ods_wn_lis.dv_qt_sample_list t
LEFT JOIN public.value_set enc_type_vs
ON 
CASE
WHEN t.wardorregname = '门诊' 
THEN '138138'
WHEN t.wardorregname = '急诊' 
THEN '138139'
WHEN t.wardorregname = '体检' 
THEN '138140'
WHEN t.wardorregname = '住院' 
THEN '145235'
WHEN t.wardorregname = '家床' 
THEN '145236'
ELSE '138141'
END = enc_type_vs.value_id
AND enc_type_vs.code_system_id = '97746'
AND enc_type_vs.is_del = '0'
LEFT JOIN public.basedata_organization bop ON (t.hospitalcode = bop.code) 
AND bop.is_del = '0'
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR EXISTS (
SELECT 1 
FROM ods_wn_lis.dv_qt_report_list report_inc
WHERE report_inc.applyno = t.applyno
AND report_inc.hospitalcode = t.hospitalcode
AND report_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1 
FROM tmp.tmp_medtech_lis_qctag_sample_00_dept dept_inc
WHERE dept_inc.hospitalcode = t.hospitalcode
AND dept_inc.deptid_text IN (t.applydeptcode,
     t.ward,
     t.execdeptcode)
AND dept_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
-- 为临时表创建索引，加速后续关联
CREATE INDEX idx_tmp_sample_main_id ON tmp.tmp_medtech_lis_qctag_sample_main(lis_qctag_sample_id);
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_sample_final;
CREATE TABLE tmp.tmp_medtech_lis_qctag_sample_final
(
lis_qctag_sample_id varchar(64),
barcode varchar(64),
source_barcode varchar(64),
qt_work_group_id varchar(64),
qt_work_group_no varchar(64),
qt_work_group_name varchar(128),
specimen_type_id varchar(64),
specimen_type_no varchar(64),
specimen_type_name varchar(128),
sample_desc_id varchar(64),
sample_desc_no varchar(64),
sample_desc_name varchar(128),
person_id varchar(64),
empi_id varchar(64),
baby_flag varchar(8),
newborn_no varchar(64),
pat_prop_id varchar(64),
pat_prop_no varchar(64),
pat_prop_name varchar(128),
qt_pat_type_no varchar(64),
qt_pat_type_name varchar(128),
phone varchar(64),
contact_addr_detail varchar(256),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
omrn varchar(64),
his_req_no varchar(64),
sampled_position_code varchar(64),
sampled_position_name varchar(128),
collect_source varchar(64),
collect_type varchar(256),
bind_batch_no varchar(64),
barcode_group_no varchar(64),
unbind_flag varchar(8),
bind_at timestamp,
sample_place_no varchar(64),
sample_place_name varchar(256),
sample_mod_flag varchar(8),
sampled_at timestamp,
bc_set_no varchar(64),
nurse_confirm_batch_no varchar(64),
nurse_confirm_at timestamp,
attendant_batch_no varchar(64),
attendant_sign_at timestamp,
attendant_confirm_at timestamp,
sign_at timestamp,
sign_batch_no varchar(64),
sign_no varchar(64),
split_at timestamp,
group_barcode_count numeric(9,
    2),
group_barcode_no varchar(64),
prescribed_at timestamp,
req_dept_id varchar(64),
req_dept_no varchar(64),
req_dept_name varchar(128),
req_ward_id varchar(64),
req_ward_no varchar(64),
req_ward_name varchar(128),
exec_at timestamp,
exec_dept_id varchar(64),
exec_dept_no varchar(64),
exec_dept_name varchar(128),
inst_code_id varchar(64),
inst_group_id varchar(64),
inst_group_no varchar(64),
inst_group_name varchar(128),
his_charging_item_group_id varchar(512),
his_charging_item_group_no varchar(512),
his_charging_item_group_name varchar(4000),
labtest_item_group_no varchar(512),
charge_amount numeric(9,
    2),
unqual_spc_flag varchar(8),
unqual_reason_type varchar(64),
unqual_reason_type_name varchar(128),
unqual_reason_info varchar(256),
speci_type_error_flag varchar(8),
container_error_flag varchar(8),
volumn_error_flag varchar(8),
anticoagulant_flag varchar(8),
anticoagulant_fail_flag varchar(8),
hemoculture_flag varchar(8),
hemoculture_fail_flag varchar(8),
urgent_flag varchar(8),
infect_disease_flag varchar(8),
lab_dept_flag varchar(8),
multi_flag varchar(8),
multi_type varchar(32),
unqual_spc_group_id varchar(64),
unqual_spc_group_no varchar(64),
unqual_spc_group_name varchar(128),
operated_at timestamp,
qt_operate_type varchar(64),
publish_at timestamp,
memo varchar(256),
ref_inst_code varchar(64),
test_inst_code varchar(64),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
local_table_created_at varchar(64),
source_table_created_at varchar(64),
medtech_rpt_id varchar(64),
specimen_id varchar(64),
specimen_no varchar(64),
specimen_name varchar(128),
group_item_group_no varchar(64),
group_item_group_name varchar(128),
serial_no integer,
iv_spec_collect_flag varchar(8),
spec_error_flag varchar(8),
PRIMARY KEY (lis_qctag_sample_id,
     sys_soid,
     hosp_scope_soid)
);
-- 优化：直接从主表提取数据，使用子查询替代 
LEFT JOIN slave
INSERT INTO tmp.tmp_medtech_lis_qctag_sample_final
(
lis_qctag_sample_id,
barcode,
source_barcode,
qt_work_group_id,
qt_work_group_no,
qt_work_group_name,
specimen_type_id,
specimen_type_no,
specimen_type_name,
sample_desc_id,
sample_desc_no,
sample_desc_name,
person_id,
empi_id,
baby_flag,
newborn_no,
pat_prop_id,
pat_prop_no,
pat_prop_name,
qt_pat_type_no,
qt_pat_type_name,
phone,
contact_addr_detail,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
omrn,
his_req_no,
sampled_position_code,
sampled_position_name,
collect_source,
collect_type,
bind_batch_no,
barcode_group_no,
unbind_flag,
bind_at,
sample_place_no,
sample_place_name,
sample_mod_flag,
sampled_at,
bc_set_no,
nurse_confirm_batch_no,
nurse_confirm_at,
attendant_batch_no,
attendant_sign_at,
attendant_confirm_at,
sign_at,
sign_batch_no,
sign_no,
split_at,
group_barcode_count,
group_barcode_no,
prescribed_at,
req_dept_id,
req_dept_no,
req_dept_name,
req_ward_id,
req_ward_no,
req_ward_name,
exec_at,
exec_dept_id,
exec_dept_no,
exec_dept_name,
inst_code_id,
inst_group_id,
inst_group_no,
inst_group_name,
his_charging_item_group_id,
his_charging_item_group_no,
his_charging_item_group_name,
labtest_item_group_no,
charge_amount,
unqual_spc_flag,
unqual_reason_type,
unqual_reason_type_name,
unqual_reason_info,
speci_type_error_flag,
container_error_flag,
volumn_error_flag,
anticoagulant_flag,
anticoagulant_fail_flag,
hemoculture_flag,
hemoculture_fail_flag,
urgent_flag,
infect_disease_flag,
lab_dept_flag,
multi_flag,
multi_type,
unqual_spc_group_id,
unqual_spc_group_no,
unqual_spc_group_name,
operated_at,
qt_operate_type,
publish_at,
memo,
ref_inst_code,
test_inst_code,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
local_table_created_at,
source_table_created_at,
medtech_rpt_id,
specimen_id,
specimen_no,
specimen_name,
group_item_group_no,
group_item_group_name,
serial_no,
iv_spec_collect_flag,
spec_error_flag
)
SELECT
-- 主键
CASE 
WHEN (t.qt_work_group_code IS NULL 
OR t.qt_pattype_code IS NULL 
OR t.txm IS NULL)
THEN concat_ws('_',
     t.serialno::varchar,
     t.orderno)
ELSE concat_ws('_',
     t.serialno::varchar,
     t.txm,
     t.qt_pattype_code,
     t.qt_work_group_code)
END AS lis_qctag_sample_id,
-- 基本信息
COALESCE(t.txm,
     '') AS barcode,
t.srctxm AS source_barcode,
COALESCE(t.qt_work_group_code,
     '') AS qt_work_group_id,
COALESCE(t.qt_work_group_code,
     '') AS qt_work_group_no,
t.qt_work_group_name AS qt_work_group_name,
-- 标本信息
t.mainsamplecode AS specimen_type_id,
t.mainsamplecode AS specimen_type_no,
t.mainsamplename AS specimen_type_name,
t.sampledesccode AS sample_desc_id,
t.sampledesccode AS sample_desc_no,
t.sampledescname AS sample_desc_name,
-- 患者信息
COALESCE(t.patientid,
     '') AS person_id,
t.empiid AS empi_id,
CASE 
WHEN COALESCE(t.yexh,
     '') != '' 
THEN '98175' 
ELSE '98176' 
END AS baby_flag,
t.yexh AS newborn_no,
t.patpropcode AS pat_prop_id,
t.patpropcode AS pat_prop_no,
t.patpropname AS pat_prop_name,
t.qt_pattype_code AS qt_pat_type_no,
t.qt_pattype_name AS qt_pat_type_name,
t.m_phone AS phone,
t.address AS contact_addr_detail,
-- 就诊信息
COALESCE(t.cureno,
     '') AS encounter_id,
-- 优化：使用 
CASE 
WHEN 直接映射，避免 
JOIN slave 表
CASE t.wardorregname
WHEN '门诊' 
THEN '138138'
WHEN '急诊' 
THEN '138139'
WHEN '体检' 
THEN '138140'
WHEN '住院' 
THEN '145235'
WHEN '家床' 
THEN '145236'
ELSE '138141'
END AS encounter_type_code,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
t.hospno AS omrn,
t.hisapplyno AS his_req_no,
-- 采样信息
t.collectpartcode AS sampled_position_code,
t.collectpartname AS sampled_position_name,
t.collectsource AS collect_source,
t.collecttype AS collect_type,
t.cxbatchno AS bind_batch_no,
t.bargroupno AS barcode_group_no,
CASE 
WHEN COALESCE(t.qt_sample_status,
     0) = -1 
THEN '98175' 
ELSE '98176' 
END AS unbind_flag,
t.cxsj AS bind_at,
t.sampleplace AS sample_place_no,
t.sampleplacename AS sample_place_name,
CASE 
WHEN COALESCE(t.hasupdatedrawdate,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS sample_mod_flag,
t.drawdate AS sampled_at,
NULL::varchar(64) AS bc_set_no,
t.nurseconfirmbatchno AS nurse_confirm_batch_no,
t.nurseconfirmdate AS nurse_confirm_at,
t.workerbatchno AS attendant_batch_no,
t.workerdate AS attendant_sign_at,
t.workerdate2 AS attendant_confirm_at,
t.qssj AS sign_at,
t.qsbatchno AS sign_batch_no,
t.qsxh::varchar AS sign_no,
t.splitdate AS split_at,
t.groupbarcount::numeric(9,
    2) AS group_barcode_count,
NULL::varchar(64) AS group_barcode_no,
t.orderdate AS prescribed_at,
-- 科室信息
COALESCE(sys_dept_req.deptcode,
     t.applydeptcode) AS req_dept_id,
COALESCE(sys_dept_req.deptcode,
     t.applydeptcode) AS req_dept_no,
t.applydeptname AS req_dept_name,
COALESCE(sys_dept_ward.deptcode,
     t.ward) AS req_ward_id,
COALESCE(sys_dept_ward.deptcode,
     t.ward) AS req_ward_no,
t.wardname AS req_ward_name,
NULL::timestamp AS exec_at,
COALESCE(sys_dept_exec.deptcode,
     t.execdeptcode) AS exec_dept_id,
COALESCE(sys_dept_exec.deptcode,
     t.execdeptcode) AS exec_dept_no,
t.execdeptname AS exec_dept_name,
-- 仪器信息
t.rkinstid::varchar AS inst_code_id,
t.instgroupcode AS inst_group_id,
t.instgroupcode AS inst_group_no,
t.instgroupname AS inst_group_name,
-- 收费项目
t.hisordercode AS his_charging_item_group_id,
t.hisordercode AS his_charging_item_group_no,
t.hisordername AS his_charging_item_group_name,
t.groupitemcode AS labtest_item_group_no,
t.chargeamount AS charge_amount,
-- 质控标志
CASE 
WHEN COALESCE(t.qt_sample_flag,
     0) = -1 
THEN '98175' 
ELSE '98176' 
END AS unqual_spc_flag,
t.qt_reason_type AS unqual_reason_type,
t.qt_reason_typename AS unqual_reason_type_name,
t.qt_reason_info AS unqual_reason_info,
-- 不合格原因分类标志（ODS_SQL S7/S10/S13 -> 不合格分类代码 02/03/04）
CASE 
WHEN t.qt_reason_type ~ '(^|[^0-9])(02)([^0-9]|$)' 
THEN '98175' 
ELSE '98176' 
END AS speci_type_error_flag,
CASE 
WHEN t.qt_reason_type ~ '(^|[^0-9])(03)([^0-9]|$)' 
THEN '98175' 
ELSE '98176' 
END AS container_error_flag,
CASE 
WHEN t.qt_reason_type ~ '(^|[^0-9])(04)([^0-9]|$)' 
THEN '98175' 
ELSE '98176' 
END AS volumn_error_flag,
-- 抗凝标志（ODS_SQL S20 分母 = 需抗凝标本 NEEDANTIFREEZING=1）
CASE 
WHEN COALESCE(t.needantifreezing,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS anticoagulant_flag,
-- ODS_SQL S19 分子 = 凝集的抗凝标本（不合格分类 06 且需抗凝）
CASE 
WHEN t.qt_reason_type ~ '(^|[^0-9])(06)([^0-9]|$)' 
AND COALESCE(t.needantifreezing,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS anticoagulant_fail_flag,
-- 血培养标志（ODS_SQL S17 分母 = BAREXAMNAME 血培养组合，原值 微生物_血培养）
CASE 
WHEN COALESCE(t.barexamname,
     '') LIKE '%血培养%' 
THEN '98175' 
ELSE '98176' 
END AS hemoculture_flag,
-- ODS_SQL S16 分子 = 血培养污染（不合格分类 05）
CASE 
WHEN t.qt_reason_type ~ '(^|[^0-9])(05)([^0-9]|$)' 
THEN '98175' 
ELSE '98176' 
END AS hemoculture_fail_flag,
-- 其他标志
CASE 
WHEN COALESCE(t.mjzbz,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS urgent_flag,
CASE 
WHEN COALESCE(t.biohazardflag,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS infect_disease_flag,
NULL::varchar(8) AS lab_dept_flag,
CASE 
WHEN COALESCE(t.multiflag,
     0) != 0 
THEN '98175' 
ELSE '98176' 
END AS multi_flag,
COALESCE(t.multiflag,
     0)::varchar AS multi_type,
-- 不合格标本工作组
t.specexamgroupcode AS unqual_spc_group_id,
t.specexamgroupcode AS unqual_spc_group_no,
t.specexamgroupname AS unqual_spc_group_name,
-- 操作信息
t.qt_operate_time AS operated_at,
t.qt_operate_type AS qt_operate_type,
-- PENDING_CONFIRMATION: 多报告版本选择规则未闭环，保留原标量子查询且不宣称确定性
(
SELECT r.pubdatetime 
FROM ods_wn_lis.dv_qt_report_list r
WHERE r.applyno = t.applyno 
AND r.hospitalcode = t.hospitalcode
LIMIT 1) AS publish_at,
t.remark AS memo,
t.srclab AS ref_inst_code,
t.targetlab AS test_inst_code,
NULL::varchar(64) AS current_status,
-- 机构信息
t.hospitalcode AS hospital_area_id,
t.hospitalcode AS hospital_area_no,
COALESCE(bop.parent_id,
     bop.id) AS hosp_scope_soid,
bop.id AS hospital_soid,
'WN_LIS' AS sys_soid,
COALESCE(t.lake_del_flag,
     0)::smallint AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
NOW() AS local_table_created_at,
t.lake_modified_at AS source_table_created_at,
-- 关联信息
t.applyno::varchar AS medtech_rpt_id,
t.samplecode AS specimen_id,
t.samplecode AS specimen_no,
t.samplename AS specimen_name,
t.groupitemcode AS group_item_group_no,
t.groupitemname AS group_item_group_name,
t.serialno::integer AS serial_no,
case when t.drawdate IS NOT NULL 
AND t.samplename IN ('血清',
     '全血',
     '血浆',
     '血液') 
THEN '98175' 
ELSE '98176' 
END AS iv_spec_collect_flag,
-- ODS_SQL S22 分子 = 拒收的标本（命中标本不合格分类字典任一代码）
CASE 
WHEN t.qt_reason_type ~ '(^|[^0-9])(01|02|03|04|05|06|07|08|09|10|11|12|13|14|15|16|20|21|22|23|24|90)([^0-9]|$)' 
THEN '98175' 
ELSE '98176' 
END AS spec_error_flag
FROM ods_wn_lis.dv_qt_sample_list t
LEFT JOIN public.value_set enc_type_vs
ON 
CASE
WHEN t.wardorregname = '门诊' 
THEN '138138'
WHEN t.wardorregname = '急诊' 
THEN '138139'
WHEN t.wardorregname = '体检' 
THEN '138140'
WHEN t.wardorregname = '住院' 
THEN '145235'
WHEN t.wardorregname = '家床' 
THEN '145236'
ELSE '138141'
END = enc_type_vs.value_id
AND enc_type_vs.code_system_id = '97746'
AND enc_type_vs.is_del = '0'
LEFT JOIN public.basedata_organization bop ON (t.hospitalcode = bop.code) 
AND bop.is_del = '0'
LEFT JOIN tmp.tmp_medtech_lis_qctag_sample_00_dept sys_dept_req
ON t.applydeptcode = sys_dept_req.deptid_text
AND t.hospitalcode = sys_dept_req.hospitalcode
LEFT JOIN tmp.tmp_medtech_lis_qctag_sample_00_dept sys_dept_ward
ON t.ward = sys_dept_ward.deptid_text
AND t.hospitalcode = sys_dept_ward.hospitalcode
LEFT JOIN tmp.tmp_medtech_lis_qctag_sample_00_dept sys_dept_exec
ON t.execdeptcode = sys_dept_exec.deptid_text
AND t.hospitalcode = sys_dept_exec.hospitalcode
WHERE EXISTS (
SELECT 1
FROM tmp.tmp_medtech_lis_qctag_sample_main m
WHERE 
CASE 
WHEN (t.qt_work_group_code IS NULL 
OR t.qt_pattype_code IS NULL 
OR t.txm IS NULL)
THEN concat_ws('_',
     t.serialno::varchar,
     t.orderno)
ELSE concat_ws('_',
     t.serialno::varchar,
     t.txm,
     t.qt_pattype_code,
     t.qt_work_group_code)
END = m.lis_qctag_sample_id
AND 'WN_LIS' = m.sys_soid
AND COALESCE(bop.parent_id,
     bop.id) = m.hosp_scope_soid
)
AND ( t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR EXISTS (
SELECT 1 
FROM ods_wn_lis.dv_qt_report_list report_inc
WHERE report_inc.applyno = t.applyno
AND report_inc.hospitalcode = t.hospitalcode
AND report_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1 
FROM tmp.tmp_medtech_lis_qctag_sample_00_dept dept_inc
WHERE dept_inc.hospitalcode = t.hospitalcode
AND dept_inc.deptid_text IN (t.applydeptcode,
     t.ward,
     t.execdeptcode)
AND dept_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
)
;
-- 删除已存在的记录
DELETE 
FROM public.medtech_lis_qctag_sample t
USING tmp.tmp_medtech_lis_qctag_sample_main m
WHERE t.lis_qctag_sample_id = m.lis_qctag_sample_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
-- 插入最终数据（无需 DISTINCT ON，主键已唯一）
INSERT INTO public.MEDTECH_LIS_QCTAG_SAMPLE
(
lis_qctag_sample_id,
barcode,
source_barcode,
qt_work_group_id,
qt_work_group_no,
qt_work_group_name,
specimen_type_id,
specimen_type_no,
specimen_type_name,
specimen_id,
specimen_no,
specimen_name,
sample_desc_id,
sample_desc_no,
sample_desc_name,
medtech_rpt_id,
person_id,
empi_id,
baby_flag,
newborn_no,
pat_prop_id,
pat_prop_no,
pat_prop_name,
qt_pat_type_no,
qt_pat_type_name,
phone,
contact_addr_detail,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
omrn,
his_req_no,
sampled_position_code,
sampled_position_name,
collect_source,
collect_type,
bind_batch_no,
barcode_group_no,
unbind_flag,
bind_at,
sample_place_no,
sample_place_name,
sample_mod_flag,
sampled_at,
bc_set_no,
nurse_confirm_batch_no,
nurse_confirm_at,
attendant_batch_no,
attendant_sign_at,
attendant_confirm_at,
sign_at,
sign_batch_no,
sign_no,
split_at,
group_barcode_count,
group_barcode_no,
prescribed_at,
req_dept_id,
req_dept_no,
req_dept_name,
req_ward_id,
req_ward_no,
req_ward_name,
exec_at,
exec_dept_id,
exec_dept_no,
exec_dept_name,
inst_code_id,
inst_group_id,
inst_group_no,
inst_group_name,
group_item_group_no,
group_item_group_name,
his_charging_item_group_id,
his_charging_item_group_no,
his_charging_item_group_name,
labtest_item_group_no,
charge_amount,
iv_spec_collect_flag,
spec_error_flag,
unqual_spc_flag,
unqual_reason_type,
unqual_reason_type_name,
unqual_reason_info,
speci_type_error_flag,
container_error_flag,
volumn_error_flag,
anticoagulant_flag,
anticoagulant_fail_flag,
hemoculture_flag,
hemoculture_fail_flag,
urgent_flag,
infect_disease_flag,
lab_dept_flag,
multi_flag,
multi_type,
unqual_spc_group_id,
unqual_spc_group_no,
unqual_spc_group_name,
operated_at,
qt_operate_type,
publish_at,
memo,
serial_no,
ref_inst_code,
test_inst_code,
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
local_table_created_at
)
SELECT
f.lis_qctag_sample_id,
f.barcode,
f.source_barcode,
f.qt_work_group_id,
f.qt_work_group_no,
f.qt_work_group_name,
f.specimen_type_id,
f.specimen_type_no,
f.specimen_type_name,
f.specimen_id,
f.specimen_no,
f.specimen_name,
f.sample_desc_id,
f.sample_desc_no,
f.sample_desc_name,
f.medtech_rpt_id,
f.person_id,
f.empi_id,
f.baby_flag,
f.newborn_no,
f.pat_prop_id,
f.pat_prop_no,
f.pat_prop_name,
f.qt_pat_type_no,
f.qt_pat_type_name,
f.phone,
f.contact_addr_detail,
f.encounter_id,
f.encounter_type_code,
f.encounter_type_no,
f.encounter_type_name,
f.omrn,
f.his_req_no,
f.sampled_position_code,
f.sampled_position_name,
f.collect_source,
f.collect_type,
f.bind_batch_no,
f.barcode_group_no,
f.unbind_flag,
f.bind_at,
f.sample_place_no,
f.sample_place_name,
f.sample_mod_flag,
f.sampled_at,
f.bc_set_no,
f.nurse_confirm_batch_no,
f.nurse_confirm_at,
f.attendant_batch_no,
f.attendant_sign_at,
f.attendant_confirm_at,
f.sign_at,
f.sign_batch_no,
f.sign_no,
f.split_at,
f.group_barcode_count,
f.group_barcode_no,
f.prescribed_at,
f.req_dept_id,
f.req_dept_no,
f.req_dept_name,
f.req_ward_id,
f.req_ward_no,
f.req_ward_name,
f.exec_at,
f.exec_dept_id,
f.exec_dept_no,
f.exec_dept_name,
f.inst_code_id,
f.inst_group_id,
f.inst_group_no,
f.inst_group_name,
f.group_item_group_no,
f.group_item_group_name,
f.his_charging_item_group_id,
f.his_charging_item_group_no,
f.his_charging_item_group_name,
f.labtest_item_group_no,
f.charge_amount,
f.iv_spec_collect_flag,
f.spec_error_flag,
f.unqual_spc_flag,
f.unqual_reason_type,
f.unqual_reason_type_name,
f.unqual_reason_info,
f.speci_type_error_flag,
f.container_error_flag,
f.volumn_error_flag,
f.anticoagulant_flag,
f.anticoagulant_fail_flag,
f.hemoculture_flag,
f.hemoculture_fail_flag,
f.urgent_flag,
f.infect_disease_flag,
f.lab_dept_flag,
f.multi_flag,
f.multi_type,
f.unqual_spc_group_id,
f.unqual_spc_group_no,
f.unqual_spc_group_name,
f.operated_at,
f.qt_operate_type,
f.publish_at,
f.memo,
f.serial_no,
f.ref_inst_code,
f.test_inst_code,
f.current_status,
f.hospital_area_id,
f.hospital_area_no,
f.hosp_scope_soid,
f.hospital_soid,
f.sys_soid,
f.is_del,
f.created_at,
f.modified_at,
'WN_LIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
f.source_table_created_at,
f.local_table_created_at
FROM tmp.tmp_medtech_lis_qctag_sample_final f
INNER JOIN tmp.tmp_medtech_lis_qctag_sample_main m
ON f.lis_qctag_sample_id = m.lis_qctag_sample_id
AND m.sys_soid = 'WN_LIS'
AND f.hosp_scope_soid = m.hosp_scope_soid
;
-- 清理临时表
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_sample_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_sample_main;
```

