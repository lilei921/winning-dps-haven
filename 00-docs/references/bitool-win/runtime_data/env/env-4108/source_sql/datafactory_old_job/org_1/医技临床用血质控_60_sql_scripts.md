# 作业: 医技临床用血质控_60 - SQL脚本

共 7 个子作业

## 子作业 1 (job516162856031873030 - BLD_LAB_DICT_ITEM_60_公版)

目标表：PUBLIC.BLD_LAB_DICT_ITEM


```sql
-- ============================================================
-- BLD_LAB_DICT_ITEM 临床用血专业60 HDW 抽取脚本
-- 目标表: public.BLD_LAB_DICT_ITEM
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu，本专科使用 ods_wn_lis）
-- 目标库: public
-- 规则: 主临时表捕获实际参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ODS_SQL_REF: 临床用血!S16/S17/S19/S20 输血相容性检测项目 IQC/EQA 指标
-- ODS_SQL_MAPPED: bt_compat_flag ← LIS_INSTITEM.BTCOMPATIBILITY = '1'
-- ODS_SQL_MAPPED: iqc_done_flag ← BTCOMPATIBILITY = '1' 
AND IQCFLAG = '1'
-- ODS_SQL_MAPPED: eqc_join_flag ← BTCOMPATIBILITY = '1' 
AND EQAFLAG = '1'
-- ODS_SQL_MAPPED: eqc_spec_inst_flag ← BTCOMPATIBILITY = '1'
-- ODS_SQL_MAPPED: stop_flag ← LIS_ITEM.STOPFLAG（0=在用→98176）
-- ODS_SQL_MAPPED: dept_id/dept_no/dept_name ← LIS_INSTRUMENT.DEPTNO 关联 ods_wn_lis.sys_dept（deptid/deptcode/deptname），不再把科室编号写入科室标识列
-- ODS_SQL_MAPPED: bld_dept_flag ← LIS_INSTRUMENT.SUBSYSCODE = 'BIS' 判定，不再写固定常量
-- 机构院区: public.basedata_organization 一律 
LEFT JOIN，is_del = '0' 放 ON；未登记机构以 'UNMAPPED_' + 机构代码（机构代码为空时取 UNKNOWN）落入 hosp_scope_soid，
--           不静默丢弃（原 
INNER JOIN 会把 btcompatibility='1' 且机构未登记的项目全部过滤），也不使用与真实机构 id 冲突的固定常量
-- 说明: inst_id 取 LIS_INSTITEM.INSTID，未绑定仪器的项目统一落哨兵 '-1'；源 INSTID 为整型，'-1' 与真实仪器标识不会同值，
--       该哨兵为既有目标表主键口径的一部分，本次不改变取值，避免换值后产生孤儿行，已在交付说明登记
-- 说明: item_id 与 item_no 同取 LIS_ITEM.ITEMCODE。源模型无独立项目标识/编码列，LIS_ITEM 无代理键且 ITEMNUM 只有 2125 个
--       不同值（非唯一编码），故不臆造拆分；指标侧按 item_id 去重，不依赖 item_no
-- 口径说明: eqc_spec_inst_flag 按业务目录口径判定「该项目是否属于室间质评机构开设的输血相容性检测项目目录」，不再用 BTCOMPATIBILITY 代理：
--           ① 本项目在本机构已有室间质评登记（LIS_INSTITEM.EQAFLAG = '1'）→ 98175，这是「质评机构确实开设该项目」的直接证据
--           ② 项目名称命中室间质评输血相容性检测目录（ABO 血型/正反定型、RhD/RH 血型、抗体筛查、不规则抗体、交叉配血、抗体鉴定、抗人球蛋白）→ 98175
--           ③ 排除非目录条目：产前/新生儿溶血专项（丈夫/妻子/母亲/新生儿 血型）、血小板抗体筛查、间接抗人球蛋白（方法学）与 ABO 分型试剂行（抗A/抗B/A细胞/B细胞）→ 98176
--           ④ 其余 → 98176
--           与 ODS_SQL 的差异: S20 原文为 BTCOMPATIBILITY = '1' 代理，本条按 BUG 要求改为目录口径，需业务确认后反向修订 ODS_SQL S20
--           ODS_SQL_MAPPED 保留原映射行仅用于回溯，实际实现以本段口径为准
-- 口径说明: target_value 取（项目 + 仪器）最新 startdate 的 ods_wn_lis.qc_testtarget.target（质控靶值口径，业务需确认是否等同指标'目标值'），
--           无质控靶值记录时输出 NULL。原 0 AS target_value 属定值占位，下游会把 0 当真实靶值统计，本次取消
-- 口径说明: cv_need_flag 三态输出，不再把'未登记'当成'否'：
--           ① qc_itemtea 有该项目+仪器记录且 CV1/CV2/CV3 任一已配置 → 98175
--           ② qc_itemtea 有记录但三个 CV 均未配置 → 98176（有证据的'未设要求'）
--           ③ qc_itemtea 无该记录，或项目未绑定仪器 → NULL（无证据，不得当作'否'）
--           与临床检验同名列 MEDTECH_LAB_DICT_ITEM.cv_need_flag 同一数据源（该脚本为二态，本脚本按 BUG 要求收紧为三态）
-- 口径说明: interlab_flag 源模型无字段（lis_item / lis_institem / qc_itemtea / qc_testtarget 均无实验室间比对配置列），
--           输出 NULL::VARCHAR(8) 表示未实现，不再写固定 98176 冒充「否」
-- 口径说明: no_eqc_flag 源模型无字段（无室间质评计划目录），输出 NULL::VARCHAR(8) 表示未实现，不再写固定 98176 冒充「否」
-- PENDING_CONFIRMATION: interlab_flag - 指标侧不得引用，须待 LIS 实验室间比对配置落库后回填
-- PENDING_CONFIRMATION: no_eqc_flag - 指标侧不得引用，须待室间质评计划目录结构化后回填
-- WARN: eqc_spec_inst_flag 为业务目录口径（不是源字段直取），目录清单与排除规则须由输血科/质评负责人确认后再定版
-- WARN: qc_testtarget / qc_itemtea 无 hospitalcode 列，只能按 (itemcode,
     instid) 关联；GA2604 实测 instid 不跨机构重号，
--       若后续环境出现同号，须先在上游 ODS 补 hospitalcode 再启用这两列
-- WARN: GA2604 现场 ods_wn_lis.sys_dept 为空表，dept_id/dept_no/dept_name 暂为 NULL，科室字典到数后自动生效
-- WARN: 删除与插入未在脚本内包裹事务，脚本按单任务串行执行，失败窗口由调度平台事务或重跑补偿
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_bld_lab_dict_item_main;
CREATE TABLE tmp.tmp_bld_lab_dict_item_main
(
inst_id varchar(64),
item_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
source_hospitalcode varchar(64),
source_itemcode varchar(64),
source_instid integer
);
INSERT INTO tmp.tmp_bld_lab_dict_item_main
(
inst_id,
item_id,
sys_soid,
hosp_scope_soid,
source_hospitalcode,
source_itemcode,
source_instid
)
SELECT DISTINCT
COALESCE(R.instid::VARCHAR,
     '-1') AS inst_id,
L.itemcode AS item_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(bop.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(L.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
L.hospitalcode AS source_hospitalcode,
L.itemcode AS source_itemcode,
COALESCE(R.instid,
     -1) AS source_instid
FROM ods_wn_lis.lis_item L
LEFT JOIN ods_wn_lis.lis_institem R
ON L.itemcode = R.itemcode
AND L.hospitalcode = R.hospitalcode
LEFT JOIN public.basedata_organization bop
ON L.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE
(
L.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
COALESCE(R.instid::VARCHAR,
     '-1') AS inst_id,
L.itemcode AS item_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(bop.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(L.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
L.hospitalcode AS source_hospitalcode,
L.itemcode AS source_itemcode,
COALESCE(R.instid,
     -1) AS source_instid
FROM ods_wn_lis.lis_item L
LEFT JOIN ods_wn_lis.lis_institem R
ON L.itemcode = R.itemcode
AND L.hospitalcode = R.hospitalcode
LEFT JOIN public.basedata_organization bop
ON L.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE
(
R.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
COALESCE(R.instid::VARCHAR,
     '-1') AS inst_id,
L.itemcode AS item_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(bop.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(L.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
L.hospitalcode AS source_hospitalcode,
L.itemcode AS source_itemcode,
COALESCE(R.instid,
     -1) AS source_instid
FROM ods_wn_lis.lis_item L
LEFT JOIN ods_wn_lis.lis_institem R
ON L.itemcode = R.itemcode
AND L.hospitalcode = R.hospitalcode
LEFT JOIN ods_wn_lis.lis_instrument I
ON R.instid = I.instid
AND R.hospitalcode = I.hospitalcode
LEFT JOIN public.basedata_organization bop
ON L.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE
(
I.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
COALESCE(R.instid::VARCHAR,
     '-1') AS inst_id,
L.itemcode AS item_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(bop.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(L.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
L.hospitalcode AS source_hospitalcode,
L.itemcode AS source_itemcode,
COALESCE(R.instid,
     -1) AS source_instid
FROM ods_wn_lis.lis_item L
LEFT JOIN ods_wn_lis.lis_institem R
ON L.itemcode = R.itemcode
AND L.hospitalcode = R.hospitalcode
LEFT JOIN ods_wn_lis.lis_instrument I
ON R.instid = I.instid
AND R.hospitalcode = I.hospitalcode
LEFT JOIN ods_wn_lis.sys_dept DPT
ON I.deptno = DPT.deptcode
AND I.hospitalcode = DPT.hospitalcode
LEFT JOIN public.basedata_organization bop
ON L.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE
(
DPT.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
COALESCE(R.instid::VARCHAR,
     '-1') AS inst_id,
L.itemcode AS item_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(bop.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(L.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
L.hospitalcode AS source_hospitalcode,
L.itemcode AS source_itemcode,
COALESCE(R.instid,
     -1) AS source_instid
FROM ods_wn_lis.qc_testtarget QT
INNER JOIN ods_wn_lis.lis_institem R
ON QT.itemcode = R.itemcode
AND QT.instid = R.instid
INNER JOIN ods_wn_lis.lis_item L
ON R.itemcode = L.itemcode
AND R.hospitalcode = L.hospitalcode
LEFT JOIN public.basedata_organization bop
ON L.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE
(
QT.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
COALESCE(R.instid::VARCHAR,
     '-1') AS inst_id,
L.itemcode AS item_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(bop.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(L.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
L.hospitalcode AS source_hospitalcode,
L.itemcode AS source_itemcode,
COALESCE(R.instid,
     -1) AS source_instid
FROM ods_wn_lis.qc_itemtea TEA
INNER JOIN ods_wn_lis.lis_institem R
ON TEA.itemcode = R.itemcode
AND TEA.instid = R.instid
INNER JOIN ods_wn_lis.lis_item L
ON R.itemcode = L.itemcode
AND R.hospitalcode = L.hospitalcode
LEFT JOIN public.basedata_organization bop
ON L.hospitalcode = bop.code
AND bop.is_del = '0'
WHERE
(
TEA.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_bld_lab_dict_item_main_key ON tmp.tmp_bld_lab_dict_item_main (inst_id,
     item_id,
     sys_soid,
     hosp_scope_soid);
CREATE INDEX idx_tmp_bld_lab_dict_item_main_source_key ON tmp.tmp_bld_lab_dict_item_main (source_hospitalcode,
     source_itemcode,
     source_instid);
DROP TABLE IF EXISTS tmp.tmp_bld_lab_dict_item_00_qt_latest;
CREATE TABLE tmp.tmp_bld_lab_dict_item_00_qt_latest
(
itemcode varchar(64),
instid integer,
target numeric
);
INSERT INTO tmp.tmp_bld_lab_dict_item_00_qt_latest
(
itemcode,
instid,
target
)
SELECT DISTINCT ON (QT.itemcode,
     QT.instid)
QT.itemcode,
QT.instid,
QT.target
FROM ods_wn_lis.qc_testtarget QT
WHERE
COALESCE(QT.lake_del_flag,
     0) = 0
ORDER BY
QT.itemcode,
QT.instid,
QT.startdate DESC,
QT.testid DESC
;
CREATE INDEX idx_tmp_bld_lab_dict_item_00_qt_latest_key ON tmp.tmp_bld_lab_dict_item_00_qt_latest (itemcode,
     instid);
DROP TABLE IF EXISTS tmp.tmp_bld_lab_dict_item_00_qc_cv;
CREATE TABLE tmp.tmp_bld_lab_dict_item_00_qc_cv
(
itemcode varchar(64),
instid integer,
cv_need_flag varchar(8)
);
INSERT INTO tmp.tmp_bld_lab_dict_item_00_qc_cv
(
itemcode,
instid,
cv_need_flag
)
SELECT
TEA.itemcode,
TEA.instid,
CASE
WHEN MAX(
CASE
WHEN COALESCE(TEA.cv1,
     '') <> '' 
OR COALESCE(TEA.cv2,
     '') <> '' 
OR COALESCE(TEA.cv3,
     '') <> '' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS cv_need_flag
FROM ods_wn_lis.qc_itemtea TEA
WHERE
COALESCE(TEA.lake_del_flag,
     0) = 0
GROUP BY
TEA.itemcode,
TEA.instid
;
CREATE INDEX idx_tmp_bld_lab_dict_item_00_qc_cv_key ON tmp.tmp_bld_lab_dict_item_00_qc_cv (itemcode,
     instid);
DROP TABLE IF EXISTS tmp.tmp_bld_lab_dict_item_01_base;
CREATE TABLE tmp.tmp_bld_lab_dict_item_01_base
(
inst_id varchar(64),
inst_no varchar(64),
inst_name varchar(128),
item_id varchar(64),
item_no varchar(64),
item_name varchar(128),
dept_id varchar(64),
dept_no varchar(64),
dept_name varchar(128),
bt_compat_flag varchar(8),
bld_dept_flag varchar(8),
iqc_req_flag varchar(8),
iqc_done_flag varchar(8),
eqc_spec_inst_flag varchar(8),
eqc_join_flag varchar(8),
target_value numeric(9,
    2),
cv_need_flag varchar(8),
stop_flag varchar(8),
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
INSERT INTO tmp.tmp_bld_lab_dict_item_01_base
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
bld_dept_flag,
iqc_req_flag,
iqc_done_flag,
eqc_spec_inst_flag,
eqc_join_flag,
target_value,
cv_need_flag,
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
local_table_created_at
)
SELECT
COALESCE(R.INSTID::VARCHAR,
     '-1') AS inst_id,
I.INSTCODE AS inst_no,
I.INSTNAME AS inst_name,
L.ITEMCODE AS item_id,
L.ITEMCODE AS item_no,
L.ITEMNAME AS item_name,
CAST(DPT.DEPTID AS VARCHAR(64)) AS dept_id,
DPT.DEPTCODE AS dept_no,
CAST(DPT.DEPTNAME AS VARCHAR(128)) AS dept_name,
CASE 
WHEN R.BTCOMPATIBILITY ='1' 
THEN '98175' 
ELSE '98176' 
END AS bt_compat_flag,
CASE
WHEN COALESCE(I.SUBSYSCODE,
     '') = 'BIS' 
THEN '98175'
ELSE '98176'
END AS bld_dept_flag,
CASE 
WHEN R.iqcflag ='1' 
THEN '98175' 
ELSE '98176' 
END AS iqc_req_flag,
CASE
WHEN R.BTCOMPATIBILITY = '1' 
AND R.IQCFLAG = '1' 
THEN '98175'
ELSE '98176'
END AS iqc_done_flag,
CASE
WHEN COALESCE(R.EQAFLAG,
     '') = '1' 
THEN '98175'
WHEN COALESCE(L.ITEMNAME,
     '') ~* '(丈夫|妻子|母亲|新生儿|血小板|间接抗人球|抗A|抗B|A细胞|B细胞)' 
THEN '98176'
WHEN COALESCE(L.ITEMNAME,
     '') ~* '(ABO|RhD|RH血型|抗体筛查|不规则抗体|交叉配血|配血|抗体鉴定|抗人球)' 
THEN '98175'
ELSE '98176'
END AS eqc_spec_inst_flag,
CASE
WHEN R.BTCOMPATIBILITY = '1' 
AND R.EQAFLAG = '1' 
THEN '98175'
ELSE '98176'
END AS eqc_join_flag,
CAST(QT.target AS NUMERIC(9,
    2)) AS target_value,
CASE
WHEN R.instid IS NULL 
THEN NULL::VARCHAR(8)
ELSE QCV.cv_need_flag
END AS cv_need_flag,
CASE 
WHEN L.STOPFLAG = '0' 
THEN '98176' 
ELSE '98175' 
END AS stop_flag,
CASE 
WHEN L.STOPFLAG = '0' 
THEN '1' 
ELSE '2' 
END AS current_status,
m.hosp_scope_soid AS hosp_scope_soid,
m.hosp_scope_soid AS hospital_soid,
'WN_SX'::VARCHAR(64) AS sys_soid,
COALESCE(L.lake_del_flag,
     0)::SMALLINT AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
'WN_SX'::VARCHAR(32) AS sys_data_source,
'0'::VARCHAR(8) AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
CAST(L.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
CAST(NOW() AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_bld_lab_dict_item_main m
INNER JOIN ods_wn_lis.LIS_ITEM L
ON m.source_itemcode = L.itemcode
AND m.source_hospitalcode = L.hospitalcode
LEFT JOIN ods_wn_lis.LIS_INSTITEM R
ON L.itemcode = R.itemcode
AND L.hospitalcode = R.hospitalcode
AND m.source_instid = R.instid
LEFT JOIN ods_wn_lis.LIS_INSTRUMENT I
ON R.instid = I.instid
AND R.hospitalcode = I.hospitalcode
LEFT JOIN ods_wn_lis.SYS_DEPT DPT
ON I.deptno = DPT.deptcode
AND I.hospitalcode = DPT.hospitalcode
LEFT JOIN tmp.tmp_bld_lab_dict_item_00_qt_latest QT
ON L.itemcode = QT.itemcode
AND R.instid = QT.instid
LEFT JOIN tmp.tmp_bld_lab_dict_item_00_qc_cv QCV
ON L.itemcode = QCV.itemcode
AND R.instid = QCV.instid
;
CREATE INDEX idx_tmp_bld_lab_dict_item_01_base_key ON tmp.tmp_bld_lab_dict_item_01_base (inst_id,
     item_id,
     sys_soid,
     hosp_scope_soid);
DROP TABLE IF EXISTS tmp.tmp_bld_lab_dict_item_final;
CREATE TABLE tmp.tmp_bld_lab_dict_item_final
(
inst_id varchar(64),
inst_no varchar(64),
inst_name varchar(128),
item_id varchar(64),
item_no varchar(64),
item_name varchar(128),
dept_id varchar(64),
dept_no varchar(64),
dept_name varchar(128),
bt_compat_flag varchar(8),
bld_dept_flag varchar(8),
iqc_req_flag varchar(8),
iqc_done_flag varchar(8),
eqc_spec_inst_flag varchar(8),
eqc_join_flag varchar(8),
target_value numeric(9,
    2),
cv_need_flag varchar(8),
stop_flag varchar(8),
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
INSERT INTO tmp.tmp_bld_lab_dict_item_final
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
bld_dept_flag,
iqc_req_flag,
iqc_done_flag,
eqc_spec_inst_flag,
eqc_join_flag,
target_value,
cv_need_flag,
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
local_table_created_at
)
SELECT
b.inst_id AS inst_id,
b.inst_no AS inst_no,
b.inst_name AS inst_name,
b.item_id AS item_id,
b.item_no AS item_no,
b.item_name AS item_name,
b.dept_id AS dept_id,
b.dept_no AS dept_no,
b.dept_name AS dept_name,
b.bt_compat_flag AS bt_compat_flag,
b.bld_dept_flag AS bld_dept_flag,
b.iqc_req_flag AS iqc_req_flag,
b.iqc_done_flag AS iqc_done_flag,
b.eqc_spec_inst_flag AS eqc_spec_inst_flag,
b.eqc_join_flag AS eqc_join_flag,
b.target_value AS target_value,
b.cv_need_flag AS cv_need_flag,
b.stop_flag AS stop_flag,
b.current_status AS current_status,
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
b.local_table_created_at AS local_table_created_at
FROM tmp.tmp_bld_lab_dict_item_01_base b
;
DELETE 
FROM public.bld_lab_dict_item t
USING tmp.tmp_bld_lab_dict_item_main m
WHERE
t.inst_id = m.inst_id
AND t.item_id = m.item_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.bld_lab_dict_item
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
bld_dept_flag,
iqc_req_flag,
iqc_done_flag,
eqc_spec_inst_flag,
eqc_join_flag,
target_value,
cv_need_flag,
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
local_table_created_at
)
SELECT
f.inst_id AS inst_id,
     -- 仪器标识
f.inst_no AS inst_no,
     -- 仪器编码
f.inst_name AS inst_name,
     -- 仪器名称
f.item_id AS item_id,
     -- 项目标识
f.item_no AS item_no,
     -- 项目编码
f.item_name AS item_name,
     -- 项目名称
f.dept_id AS dept_id,
     -- 科室标识
f.dept_no AS dept_no,
     -- 科室编码-冗
f.dept_name AS dept_name,
     -- 科室名称-冗
f.bt_compat_flag AS bt_compat_flag,
     -- 血型相容性标识
f.bld_dept_flag AS bld_dept_flag,
     -- 输血科标志
f.iqc_req_flag AS iqc_req_flag,
     -- 应开展室内质控标志
f.iqc_done_flag AS iqc_done_flag,
     -- 开展室内质控标志
f.eqc_spec_inst_flag AS eqc_spec_inst_flag,
     -- 特定机构开展室间质控项目标志
f.eqc_join_flag AS eqc_join_flag,
     -- 参与室间质控项目标志
f.target_value AS target_value,
     -- 目标值
f.cv_need_flag AS cv_need_flag,
     -- 对室内质控项目变异系数有要求标志
f.stop_flag AS stop_flag,
     -- 停用标志
f.current_status AS current_status,
     -- 当前状态
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
f.hospital_soid AS hospital_soid,
     -- 医院SOID
f.sys_soid AS sys_soid,
     -- 系统SOID
f.is_del AS is_del,
     -- 逻辑删除
f.created_at AS created_at,
     -- 创建日期时间
f.modified_at AS modified_at,
     -- 最后修改日期时间
f.sys_data_source AS sys_data_source,
     -- 数据来源标识（区分表内数据来源）
f.is_sync AS is_sync,
     -- 有效性标记（数据同步需求）
f.local_created_at AS local_created_at,
     -- 本地记录创建时间（数据同步需求）
f.local_modified_at AS local_modified_at,
     -- 本地记录修改时间（数据同步需求）
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间（源端主表 lake_modified_at）
f.local_table_created_at AS local_table_created_at -- 本地表更新时间（数据同步需求）
FROM tmp.tmp_bld_lab_dict_item_final f
;
```

## 子作业 2 (job516162862474323970 - BLD_QCTAG_BG_TYPING_60_公版)

目标表：PUBLIC.BLD_QCTAG_BG_TYPING


```sql
-- ============================================================
-- BLD_QCTAG_BG_TYPING 临床用血专业 HDW 抽取脚本
-- 目标表: public.BLD_QCTAG_BG_TYPING
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn60/ods_wn_lis/ods_wn_sm/ods_wn_icu，本表使用 ods_wn_lis）
-- 目标库: public
-- 规则: 主临时表捕获实际参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务口径: outputs\01 质量指标核查协作_临床用血ODS_SQL补全.xlsx 临床用血!S13 受血者血液标本复查血型数（TRN_BRS_COL_SPEC_CNT_RECHECK）
-- ODS_SQL_SCOPE: ods_wn_lis.lis_list 关联 ods_wn_lis.lis_instrument（instid 与 hospitalcode 等值且 subsyscode='BIS'），再限 status>=60（血型鉴定/备血发血等输血科 BIS 子系统标本）
-- ODS_SQL_MAPPED: recipient_flag ← 排除血袋/供血者/献血来源标本（98176），其余 98175，与 BLD_QCTAG_SAMPLE 同名 flag 口径一致
-- ODS_SQL_MAPPED: bty_recheck_flag ← lis_list.redo<>0 或 lis_result.redo<>0（血型复查状态=已完成）
-- ODS_SQL_MAPPED: 血型结果按 ODS 字典项目代码取值，ABO血型=01061001、ABO正定型=01061002、ABO反定型=01061005、RH(D)=01061008
-- ODS_SQL_MAPPED: specimen_no/barcode ← 与 BLD_QCTAG_SAMPLE 统一，specimen_no 取 COALESCE(sample_no,
    samplecode)、barcode 取 COALESCE(techno,
    sample_no,
    applyno)
-- ODS_SQL_MAPPED: encounter_type_code ← wardorreg 0 门诊 138138、1 住院 145235、2 急诊 138139、3 体检 138140，未命中输出 NULL
-- 值域: 是否标志 98174、就诊类型 97746、ABO血型 12635、RhD血型 12668 均取自 public.value_set 现场核实（138138 门诊、145235 住院、57605 A型、64243 阴性 等）
-- 说明: 时间窗口（exectime 起止）属指标配置口径，标签表只做增量重建，不做统计窗口裁剪
-- 机构院区: public.basedata_organization 一律 
LEFT JOIN，is_del = '0' 放 ON；未登记机构以 'UNMAPPED_' + 机构代码（机构代码为空时取 UNKNOWN）落入 hosp_scope_soid，
--           不静默丢弃，也不使用与真实机构 id 冲突的固定常量（原 COALESCE(org.id,
    '1') 与 code='10' 的真实机构 id='1' 撞车，已废止）
-- WARN: 院区维度在 LIS 源不可得，hospital_soid 取机构标识、hospital_area_id/hospital_area_no 不在本表结构内，指标侧不得以院区维度下钻
-- WARN: is_del 下传 lis_list.lake_del_flag，与 BLD_QCTAG_SAMPLE/BLD_QCTAG_REQ/BLD_QCTAG_TRANSFUSION 口径一致，不在 
WHERE 中过滤删除行
-- WARN: 删除与插入未在脚本内包裹事务，脚本按单任务串行执行，失败窗口由调度平台事务或重跑补偿
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_bg_typing_main;
CREATE TABLE tmp.tmp_bld_qctag_bg_typing_main
(
bld_qctag_bg_typing_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
source_applyno numeric,
source_hospitalcode varchar(64)
);
INSERT INTO tmp.tmp_bld_qctag_bg_typing_main
(
bld_qctag_bg_typing_id,
sys_soid,
hosp_scope_soid,
source_applyno,
source_hospitalcode
)
SELECT DISTINCT
CAST(LIS.applyno AS VARCHAR(64)) AS bld_qctag_bg_typing_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(org.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(LIS.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
LIS.applyno AS source_applyno,
LIS.hospitalcode AS source_hospitalcode
FROM ods_wn_lis.lis_list LIS
LEFT JOIN public.basedata_organization org
ON LIS.hospitalcode = org.code
AND org.is_del = '0'
WHERE
LIS.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(LIS.applyno AS VARCHAR(64)) AS bld_qctag_bg_typing_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(org.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(LIS.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
LIS.applyno AS source_applyno,
LIS.hospitalcode AS source_hospitalcode
FROM ods_wn_lis.lis_list LIS
INNER JOIN ods_wn_lis.lis_instrument BINS
ON LIS.instid = BINS.instid
AND LIS.hospitalcode = BINS.hospitalcode
LEFT JOIN public.basedata_organization org
ON LIS.hospitalcode = org.code
AND org.is_del = '0'
WHERE
BINS.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(LIS.applyno AS VARCHAR(64)) AS bld_qctag_bg_typing_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(org.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(LIS.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
LIS.applyno AS source_applyno,
LIS.hospitalcode AS source_hospitalcode
FROM ods_wn_lis.lis_list LIS
INNER JOIN ods_wn_lis.lis_result RES
ON LIS.hospitalcode = RES.hospitalcode
AND LIS.applyno = RES.applyno
LEFT JOIN public.basedata_organization org
ON LIS.hospitalcode = org.code
AND org.is_del = '0'
WHERE
RES.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(LIS.applyno AS VARCHAR(64)) AS bld_qctag_bg_typing_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(org.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(LIS.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
LIS.applyno AS source_applyno,
LIS.hospitalcode AS source_hospitalcode
FROM ods_wn_lis.lis_list LIS
INNER JOIN ods_wn_lis.sys_dept DEPT
ON LIS.execdeptcode = DEPT.deptcode
AND LIS.hospitalcode = DEPT.hospitalcode
LEFT JOIN public.basedata_organization org
ON LIS.hospitalcode = org.code
AND org.is_del = '0'
WHERE
DEPT.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_bld_qctag_bg_typing_main_key ON tmp.tmp_bld_qctag_bg_typing_main (bld_qctag_bg_typing_id,
     sys_soid,
     hosp_scope_soid);
CREATE INDEX idx_tmp_bld_qctag_bg_typing_main_source_key ON tmp.tmp_bld_qctag_bg_typing_main (source_applyno,
     source_hospitalcode);
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_bg_typing_01_result_agg;
CREATE TABLE tmp.tmp_bld_qctag_bg_typing_01_result_agg
(
hospitalcode varchar(64),
applyno numeric,
abo_result varchar(4000),
rhd_result varchar(4000),
abo_forward_cnt bigint,
abo_reverse_cnt bigint,
redo_cnt bigint
);
INSERT INTO tmp.tmp_bld_qctag_bg_typing_01_result_agg
(
hospitalcode,
applyno,
abo_result,
rhd_result,
abo_forward_cnt,
abo_reverse_cnt,
redo_cnt
)
SELECT
LIS.hospitalcode AS hospitalcode,
LIS.applyno AS applyno,
MAX(
CASE 
WHEN RES.itemcode = '01061001' 
THEN RES.result 
END) AS abo_result,
MAX(
CASE 
WHEN RES.itemcode = '01061008' 
THEN RES.result 
END) AS rhd_result,
SUM(
CASE 
WHEN RES.itemcode = '01061002' 
THEN 1 
ELSE 0 
END) AS abo_forward_cnt,
SUM(
CASE 
WHEN RES.itemcode = '01061005' 
THEN 1 
ELSE 0 
END) AS abo_reverse_cnt,
SUM(
CASE 
WHEN COALESCE(RES.redo,
     0) <> 0 
THEN 1 
ELSE 0 
END) AS redo_cnt
FROM tmp.tmp_bld_qctag_bg_typing_main m
INNER JOIN ods_wn_lis.lis_list LIS
ON m.source_applyno = LIS.applyno
AND m.source_hospitalcode = LIS.hospitalcode
INNER JOIN ods_wn_lis.lis_result RES
ON LIS.hospitalcode = RES.hospitalcode
AND LIS.applyno = RES.applyno
WHERE
COALESCE(RES.lake_del_flag,
     0) = 0
GROUP BY
LIS.hospitalcode,
LIS.applyno
;
CREATE INDEX idx_tmp_bld_qctag_bg_typing_01_key ON tmp.tmp_bld_qctag_bg_typing_01_result_agg (hospitalcode,
     applyno);
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_bg_typing_02_base;
CREATE TABLE tmp.tmp_bld_qctag_bg_typing_02_base
(
bld_qctag_bg_typing_id varchar(64),
barcode varchar(64),
specimen_id varchar(64),
specimen_no varchar(64),
specimen_name varchar(128),
person_id varchar(64),
recipient_flag varchar(8),
bld_donor_flag varchar(8),
encounter_id varchar(64),
encounter_type_code varchar(64),
age_month smallint,
bg_typing_at timestamp,
bg_typing_dept_id varchar(64),
bg_typing_dept_no varchar(64),
bg_typing_dept_name varchar(128),
bty_recheck_flag varchar(8),
abo_fr_test_flag varchar(8),
abo_bld_type_code varchar(64),
rhd_bld_type_code varchar(64),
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
INSERT INTO tmp.tmp_bld_qctag_bg_typing_02_base
(
bld_qctag_bg_typing_id,
barcode,
specimen_id,
specimen_no,
specimen_name,
person_id,
recipient_flag,
bld_donor_flag,
encounter_id,
encounter_type_code,
age_month,
bg_typing_at,
bg_typing_dept_id,
bg_typing_dept_no,
bg_typing_dept_name,
bty_recheck_flag,
abo_fr_test_flag,
abo_bld_type_code,
rhd_bld_type_code,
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
m.bld_qctag_bg_typing_id AS bld_qctag_bg_typing_id,
CAST(COALESCE(NULLIF(CAST(LIS.techno AS VARCHAR(64)),
     ''),
     NULLIF(LIS.sample_no,
     ''),
     CAST(LIS.applyno AS VARCHAR(64))) AS VARCHAR(64)) AS barcode,
LIS.samplecode AS specimen_id,
COALESCE(LIS.sample_no,
     LIS.samplecode) AS specimen_no,
LIS.samplename AS specimen_name,
CAST(NULLIF(TRIM(LIS.patientid),
     '') AS VARCHAR(64)) AS person_id,
CASE
WHEN COALESCE(LIS.samplename,
     '') LIKE '%血袋%'
OR COALESCE(LIS.samplename,
     '') LIKE '%供血者%'
OR COALESCE(LIS.samplename,
     '') LIKE '%献血%'
OR COALESCE(LIS.collectsource,
     '') LIKE '%血袋%'
OR COALESCE(LIS.collectsource,
     '') LIKE '%供血者%'
OR COALESCE(LIS.collectsource,
     '') LIKE '%献血%'
THEN '98176'
ELSE '98175'
END AS recipient_flag,
CASE
WHEN COALESCE(LIS.samplename,
     '') LIKE '%血袋%'
OR COALESCE(LIS.samplename,
     '') LIKE '%供血者%'
OR COALESCE(LIS.samplename,
     '') LIKE '%献血%'
OR COALESCE(LIS.collectsource,
     '') LIKE '%血袋%'
OR COALESCE(LIS.collectsource,
     '') LIKE '%供血者%'
OR COALESCE(LIS.collectsource,
     '') LIKE '%献血%'
THEN '98175'
ELSE '98176'
END AS bld_donor_flag,
CAST(NULLIF(TRIM(LIS.cureno),
     '') AS VARCHAR(64)) AS encounter_id,
CASE
WHEN COALESCE(LIS.wardorreg,
     '') = '1' 
THEN '145235'
WHEN COALESCE(LIS.wardorreg,
     '') = '2' 
THEN '138139'
WHEN COALESCE(LIS.wardorreg,
     '') = '3' 
THEN '138140'
WHEN COALESCE(LIS.wardorreg,
     '') = '0' 
THEN '138138'
ELSE NULL::VARCHAR(64)
END AS encounter_type_code,
CASE
WHEN LIS.birthday IS NOT NULL
AND LIS.exectime IS NOT NULL
THEN (
(
EXTRACT(YEAR 
FROM LIS.exectime)
- EXTRACT(YEAR 
FROM LIS.birthday)
) * 12
+ (
EXTRACT(MONTH 
FROM LIS.exectime)
- EXTRACT(MONTH 
FROM LIS.birthday)
)
- 
CASE
WHEN EXTRACT(DAY 
FROM LIS.exectime)
< EXTRACT(DAY 
FROM LIS.birthday)
THEN 1
ELSE 0
END
)
WHEN COALESCE(LIS.ageunit,
     '') LIKE '%岁%'
THEN COALESCE(LIS.age,
     0) * 12
WHEN COALESCE(LIS.ageunit,
     '') LIKE '%月%'
THEN COALESCE(LIS.age,
     0)
WHEN COALESCE(LIS.ageunit,
     '') LIKE '%天%'
THEN 0
WHEN COALESCE(LIS.ageunit,
     '') LIKE '%日%'
THEN 0
WHEN COALESCE(LIS.ageunit,
     '') LIKE '%周%'
THEN 0
ELSE NULL
END AS age_month,
LIS.exectime AS bg_typing_at,
CAST(DEPT.deptid AS VARCHAR(64)) AS bg_typing_dept_id,
DEPT.deptcode AS bg_typing_dept_no,
CAST(DEPT.deptname AS VARCHAR(128)) AS bg_typing_dept_name,
CASE
WHEN COALESCE(LIS.redo,
     0) <> 0
OR COALESCE(AGG.redo_cnt,
     0) > 0
THEN '98175'
ELSE '98176'
END AS bty_recheck_flag,
CASE
WHEN COALESCE(AGG.abo_forward_cnt,
     0) > 0
AND COALESCE(AGG.abo_reverse_cnt,
     0) > 0
THEN '98175'
ELSE '98176'
END AS abo_fr_test_flag,
CASE
WHEN AGG.abo_result IS NULL 
THEN '399467538'
WHEN UPPER(TRIM(AGG.abo_result)) IN ('AB',
     'AB型') 
THEN '57608'
WHEN UPPER(TRIM(AGG.abo_result)) IN ('A',
     'A型') 
THEN '57605'
WHEN UPPER(TRIM(AGG.abo_result)) IN ('B',
     'B型') 
THEN '57606'
WHEN UPPER(TRIM(AGG.abo_result)) IN ('O',
     'O型') 
THEN '57607'
ELSE '57609'
END AS abo_bld_type_code,
CASE
WHEN AGG.rhd_result IS NULL 
THEN '136235'
WHEN TRIM(AGG.rhd_result) LIKE '%阳%' 
THEN '136233'
WHEN TRIM(AGG.rhd_result) LIKE '%阴%' 
THEN '64243'
WHEN UPPER(TRIM(AGG.rhd_result)) IN ('+',
     'POS',
     'POSITIVE',
     'D+') 
THEN '136233'
WHEN UPPER(TRIM(AGG.rhd_result)) IN ('-',
     'NEG',
     'NEGATIVE',
     'D-') 
THEN '64243'
ELSE '136234'
END AS rhd_bld_type_code,
'1' AS current_status,
m.hosp_scope_soid AS hosp_scope_soid,
m.hosp_scope_soid AS hospital_soid,
'WN_SX' AS sys_soid,
CAST(COALESCE(LIS.lake_del_flag,
     0) AS SMALLINT) AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
'WN_SX' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
CAST(LIS.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
CAST(NOW() AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_bld_qctag_bg_typing_main m
INNER JOIN ods_wn_lis.lis_list LIS
ON m.source_applyno = LIS.applyno
AND m.source_hospitalcode = LIS.hospitalcode
INNER JOIN ods_wn_lis.lis_instrument BINS
ON LIS.instid = BINS.instid
AND LIS.hospitalcode = BINS.hospitalcode
LEFT JOIN ods_wn_lis.sys_dept DEPT
ON LIS.execdeptcode = DEPT.deptcode
AND LIS.hospitalcode = DEPT.hospitalcode
LEFT JOIN tmp.tmp_bld_qctag_bg_typing_01_result_agg AGG
ON LIS.hospitalcode = AGG.hospitalcode
AND LIS.applyno = AGG.applyno
WHERE
BINS.subsyscode = 'BIS'
AND LIS.status >= 60
;
CREATE INDEX idx_tmp_bld_qctag_bg_typing_02_key ON tmp.tmp_bld_qctag_bg_typing_02_base (bld_qctag_bg_typing_id,
     sys_soid,
     hosp_scope_soid);
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_bg_typing_99_final;
CREATE TABLE tmp.tmp_bld_qctag_bg_typing_99_final
(
bld_qctag_bg_typing_id varchar(64),
barcode varchar(64),
specimen_id varchar(64),
specimen_no varchar(64),
specimen_name varchar(128),
person_id varchar(64),
recipient_flag varchar(8),
bld_donor_flag varchar(8),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
age_month smallint,
ge4m_flag varchar(8),
bg_typing_at timestamp,
bg_typing_dept_id varchar(64),
bg_typing_dept_no varchar(64),
bg_typing_dept_name varchar(128),
bty_recheck_flag varchar(8),
abo_fr_test_flag varchar(8),
abo_bld_type_code varchar(64),
abo_bld_type_no varchar(64),
abo_bld_type_name varchar(128),
rhd_bld_type_code varchar(64),
rhd_bld_type_no varchar(64),
rhd_bld_type_name varchar(128),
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
INSERT INTO tmp.tmp_bld_qctag_bg_typing_99_final
(
bld_qctag_bg_typing_id,
barcode,
specimen_id,
specimen_no,
specimen_name,
person_id,
recipient_flag,
bld_donor_flag,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
age_month,
ge4m_flag,
bg_typing_at,
bg_typing_dept_id,
bg_typing_dept_no,
bg_typing_dept_name,
bty_recheck_flag,
abo_fr_test_flag,
abo_bld_type_code,
abo_bld_type_no,
abo_bld_type_name,
rhd_bld_type_code,
rhd_bld_type_no,
rhd_bld_type_name,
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
b.bld_qctag_bg_typing_id AS bld_qctag_bg_typing_id,
b.barcode AS barcode,
b.specimen_id AS specimen_id,
b.specimen_no AS specimen_no,
b.specimen_name AS specimen_name,
b.person_id AS person_id,
b.recipient_flag AS recipient_flag,
b.bld_donor_flag AS bld_donor_flag,
b.encounter_id AS encounter_id,
b.encounter_type_code AS encounter_type_code,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
b.age_month AS age_month,
CASE
WHEN COALESCE(b.age_month,
     0) >= 4 
THEN '98175'
ELSE '98176'
END AS ge4m_flag,
b.bg_typing_at AS bg_typing_at,
b.bg_typing_dept_id AS bg_typing_dept_id,
b.bg_typing_dept_no AS bg_typing_dept_no,
b.bg_typing_dept_name AS bg_typing_dept_name,
b.bty_recheck_flag AS bty_recheck_flag,
b.abo_fr_test_flag AS abo_fr_test_flag,
b.abo_bld_type_code AS abo_bld_type_code,
abo_vs.value_no AS abo_bld_type_no,
abo_vs.value_desc AS abo_bld_type_name,
b.rhd_bld_type_code AS rhd_bld_type_code,
rhd_vs.value_no AS rhd_bld_type_no,
rhd_vs.value_desc AS rhd_bld_type_name,
b.current_status AS current_status,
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
b.local_table_created_at AS local_table_created_at
FROM tmp.tmp_bld_qctag_bg_typing_02_base b
LEFT JOIN public.value_set enc_type_vs
ON CAST(b.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set abo_vs
ON CAST(b.abo_bld_type_code AS VARCHAR) = abo_vs.value_id
LEFT JOIN public.value_set rhd_vs
ON CAST(b.rhd_bld_type_code AS VARCHAR) = rhd_vs.value_id
;
DELETE 
FROM public.bld_qctag_bg_typing t
USING tmp.tmp_bld_qctag_bg_typing_main m
WHERE
t.bld_qctag_bg_typing_id = m.bld_qctag_bg_typing_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.bld_qctag_bg_typing
(
-- 血型鉴定记录标识
bld_qctag_bg_typing_id,
-- 标本条码
barcode,
-- 标本标识
specimen_id,
-- 标本编号
specimen_no,
-- 标本名称
specimen_name,
-- 患者标识
person_id,
-- 受血者标本标志
recipient_flag,
-- 供血者标本标志
bld_donor_flag,
-- 就诊标识
encounter_id,
-- 就诊类型代码
encounter_type_code,
-- 就诊类型编号
encounter_type_no,
-- 就诊类型名称
encounter_type_name,
-- 月龄
age_month,
-- 满4月龄标志
ge4m_flag,
-- 血型鉴定时间
bg_typing_at,
-- 血型鉴定科室标识
bg_typing_dept_id,
-- 血型鉴定科室编号
bg_typing_dept_no,
-- 血型鉴定科室名称
bg_typing_dept_name,
-- 血型复查标志
bty_recheck_flag,
-- ABO正反定型完成标志
abo_fr_test_flag,
-- ABO血型代码
abo_bld_type_code,
-- ABO血型编号
abo_bld_type_no,
-- ABO血型名称
abo_bld_type_name,
-- RhD血型代码
rhd_bld_type_code,
-- RhD血型编号
rhd_bld_type_no,
-- RhD血型名称
rhd_bld_type_name,
-- 当前状态
current_status,
-- 医疗业务数据应用范围标识
hosp_scope_soid,
-- 院区标识
hospital_soid,
-- 系统标识
sys_soid,
-- 删除标识
is_del,
-- 记录创建时间
created_at,
-- 记录修改时间
modified_at,
-- 数据来源标识
sys_data_source,
-- 有效性标记
is_sync,
-- 本地记录创建时间
local_created_at,
-- 本地记录修改时间
local_modified_at,
-- 源表更新时间
source_table_created_at,
-- 本地表更新时间
local_table_created_at
)
SELECT
f.bld_qctag_bg_typing_id AS bld_qctag_bg_typing_id,
     -- 血型鉴定记录标识，取检验申请号
f.barcode AS barcode,
     -- 标本条码，取检验流水号
f.specimen_id AS specimen_id,
     -- 标本标识，取标本代码
f.specimen_no AS specimen_no,
     -- 标本编号，优先取标本号
f.specimen_name AS specimen_name,
     -- 标本名称
f.person_id AS person_id,
     -- 患者标识
f.recipient_flag AS recipient_flag,
     -- 受血者标本标志，98175=是
f.bld_donor_flag AS bld_donor_flag,
     -- 供血者标本标志，98175=是
f.encounter_id AS encounter_id,
     -- 就诊标识
f.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码，按门诊住院标志转换
f.encounter_type_no AS encounter_type_no,
     -- 就诊类型编号，取 public.value_set 字典编号
f.encounter_type_name AS encounter_type_name,
     -- 就诊类型名称，取 public.value_set 字典名称
f.age_month AS age_month,
     -- 月龄，按出生日期与鉴定时间推算
f.ge4m_flag AS ge4m_flag,
     -- 满4月龄标志，98175=是
f.bg_typing_at AS bg_typing_at,
     -- 血型鉴定时间，取检验执行时间
f.bg_typing_dept_id AS bg_typing_dept_id,
     -- 血型鉴定科室标识
f.bg_typing_dept_no AS bg_typing_dept_no,
     -- 血型鉴定科室编号
f.bg_typing_dept_name AS bg_typing_dept_name,
     -- 血型鉴定科室名称
f.bty_recheck_flag AS bty_recheck_flag,
     -- 血型复查标志，98175=已复查
f.abo_fr_test_flag AS abo_fr_test_flag,
     -- ABO正反定型完成标志，98175=正反定型均完成
f.abo_bld_type_code AS abo_bld_type_code,
     -- ABO血型代码
f.abo_bld_type_no AS abo_bld_type_no,
     -- ABO血型编号，取字典编号
f.abo_bld_type_name AS abo_bld_type_name,
     -- ABO血型名称，取字典名称
f.rhd_bld_type_code AS rhd_bld_type_code,
     -- RhD血型代码
f.rhd_bld_type_no AS rhd_bld_type_no,
     -- RhD血型编号，取字典编号
f.rhd_bld_type_name AS rhd_bld_type_name,
     -- RhD血型名称，取字典名称
f.current_status AS current_status,
     -- 当前状态，沿用同主题标签表有效记录常量 1
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗业务数据应用范围标识，取机构字典标识
f.hospital_soid AS hospital_soid,
     -- 院区标识，按检验机构代码映射机构字典标识
f.sys_soid AS sys_soid,
     -- 系统标识
f.is_del AS is_del,
     -- 删除标识
f.created_at AS created_at,
     -- 记录创建时间
f.modified_at AS modified_at,
     -- 记录修改时间
f.sys_data_source AS sys_data_source,
     -- 数据来源标识
f.is_sync AS is_sync,
     -- 有效性标记
f.local_created_at AS local_created_at,
     -- 本地记录创建时间
f.local_modified_at AS local_modified_at,
     -- 本地记录修改时间
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间，取源端主表 lake_modified_at
f.local_table_created_at AS local_table_created_at -- 本地表更新时间
FROM tmp.tmp_bld_qctag_bg_typing_99_final f
;
```

## 子作业 3 (job516162849589422082 - BLD_QCTAG_DISPENSE_60_公版)

目标表：PUBLIC.BLD_QCTAG_DISPENSE


```sql
-- 临床用血 HDW ETL：血液发放统计
-- 主数据源：ods_wn_lis.xk_provideblood
-- 增量参数：${TIMESTAMP}
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_dispense_main;
CREATE TABLE tmp.tmp_bld_qctag_dispense_main
(
bld_dispense_id numeric,
     hosp_scope_soid varchar(64),
     sys_soid varchar(64),
encounter_type_code varchar(64),
     source_table_created_at timestamp
);
INSERT INTO tmp.tmp_bld_qctag_dispense_main
SELECT DISTINCT
p.serialno,
     org.id::varchar,
     'WN_SX',
CASE 
WHEN x.wardorreg = '0' 
THEN '138138'
WHEN x.wardorreg = '1' 
THEN '145235'
WHEN x.wardorreg = '2' 
THEN '138139'
WHEN x.wardorreg = '3' 
THEN '138140'
ELSE '138141' 
END,
p.lake_modified_at
FROM ods_wn_lis.xk_provideblood p
INNER JOIN ods_wn_lis.xk_list x
ON p.applyno = x.applyno 
AND p.hospitalcode = x.hospitalcode
INNER JOIN ods_wn_lis.xk_bloodinout bi
ON p.bloodinoutid = bi.bloodinoutid 
AND p.hospitalcode = bi.hospitalcode
LEFT JOIN ods_wn_lis.xk_bloodbreeddic bd
ON bi.bloodbreedid = bd.bloodbreedid 
AND bi.hospitalcode = bd.hospitalcode
INNER JOIN public.basedata_organization org
ON x.hospitalcode = org.code 
AND org.is_del = '0'
WHERE p.serialno IS NOT NULL
AND (p.lake_modified_at >= ${TIMESTAMP}
OR x.lake_modified_at >= ${TIMESTAMP}
OR bi.lake_modified_at >= ${TIMESTAMP}
OR bd.lake_modified_at >= ${TIMESTAMP});
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_dispense_final;
CREATE TABLE tmp.tmp_bld_qctag_dispense_final
(
bld_dispense_id varchar(64),
     person_id varchar(64),
     encounter_id varchar(64),
encounter_type_code varchar(64),
     encounter_type_no varchar(64),
     encounter_type_name varchar(128),
recheck_flag varchar(8),
     recheck_pass_flag varchar(8),
     recheck_at timestamp,
bld_crossmatching_test_flag varchar(8),
     bld_crossmatching_test_at timestamp,
     bld_disp_at timestamp,
component_code varchar(64),
     component_no varchar(64),
     component_name varchar(128),
bld_dispense_unit_qty numeric(9,
    2),
     bld_dispense_ml_vol numeric(9,
    2),
     bld_receive_at timestamp,
current_status varchar(64),
     hosp_scope_soid varchar(64),
     hospital_soid varchar(64),
     sys_soid varchar(64),
is_del smallint,
     created_at timestamp,
     modified_at timestamp,
     sys_data_source varchar(64),
     is_sync smallint,
local_created_at timestamp,
     local_modified_at timestamp,
     source_table_created_at timestamp,
     local_table_created_at timestamp
);
INSERT INTO tmp.tmp_bld_qctag_dispense_final
SELECT
m.bld_dispense_id::varchar,
     x.patientid,
     x.cureno,
     m.encounter_type_code,
     vs.value_no,
     vs.value_desc,
CASE 
WHEN COALESCE(TRIM(x.reverifycode),
     '') <> '' 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN COALESCE(TRIM(x.reverifycode),
     '') <> ''
AND COALESCE(TRIM(x.reverifybloodtype),
     '') <> '' 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN COALESCE(TRIM(x.reverifycode),
     '') <> '' 
THEN p.crossconfigtime 
ELSE p.sendbloodtime 
END,
CASE 
WHEN p.listtype = '1' 
THEN '98176' 
ELSE '98175' 
END,
p.crossconfigtime,
     p.sendbloodtime,
     p.componentcode,
     p.componentcode,
     bd.bloodbreedname,
bi.amount::numeric(9,
    2),
     bi.mlamount::numeric(9,
    2),
     p.takebloodftime,
CASE 
WHEN COALESCE(p.cancelstatus,
     '0') IN ('1',
     '2') 
THEN '2' 
ELSE '1' 
END,
m.hosp_scope_soid,
     org.id::varchar,
     m.sys_soid,
CASE 
WHEN COALESCE(p.lake_del_flag,
     0) = 1 
THEN 1 
ELSE 0 
END,
now(),
     now(),
     'WN_SX',
     0,
     now(),
     now(),
     m.source_table_created_at,
     now()
FROM tmp.tmp_bld_qctag_dispense_main m
INNER JOIN ods_wn_lis.xk_provideblood p
ON m.bld_dispense_id = p.serialno
INNER JOIN ods_wn_lis.xk_list x
ON p.applyno = x.applyno 
AND p.hospitalcode = x.hospitalcode
INNER JOIN ods_wn_lis.xk_bloodinout bi
ON p.bloodinoutid = bi.bloodinoutid 
AND p.hospitalcode = bi.hospitalcode
LEFT JOIN ods_wn_lis.xk_bloodbreeddic bd
ON bi.bloodbreedid = bd.bloodbreedid 
AND bi.hospitalcode = bd.hospitalcode
INNER JOIN public.basedata_organization org
ON x.hospitalcode = org.code 
AND org.is_del = '0'
LEFT JOIN public.value_set vs
ON CAST(m.encounter_type_code AS VARCHAR) = vs.value_id
WHERE vs.code_system_id = '97746' 
AND vs.is_del = '0';
DELETE 
FROM public.bld_qctag_dispense t
USING tmp.tmp_bld_qctag_dispense_main m
WHERE t.bld_dispense_id = m.bld_dispense_id::varchar
AND t.hosp_scope_soid = m.hosp_scope_soid
AND t.sys_soid = m.sys_soid;
INSERT INTO public.bld_qctag_dispense
(
bld_dispense_id,
     person_id,
     encounter_id,
     encounter_type_code,
     encounter_type_no,
     encounter_type_name,
recheck_flag,
     recheck_pass_flag,
     recheck_at,
     bld_crossmatching_test_flag,
     bld_crossmatching_test_at,
bld_disp_at,
     component_code,
     component_no,
     component_name,
     bld_dispense_unit_qty,
bld_dispense_ml_vol,
     bld_receive_at,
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
f.bld_dispense_id,
     f.person_id,
     f.encounter_id,
     f.encounter_type_code,
     f.encounter_type_no,
     f.encounter_type_name,
f.recheck_flag,
     f.recheck_pass_flag,
     f.recheck_at,
     f.bld_crossmatching_test_flag,
     f.bld_crossmatching_test_at,
f.bld_disp_at,
     f.component_code,
     f.component_no,
     f.component_name,
     f.bld_dispense_unit_qty,
f.bld_dispense_ml_vol,
     f.bld_receive_at,
     f.current_status,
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
FROM tmp.tmp_bld_qctag_dispense_final f;
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_dispense_final;
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_dispense_main;
```

## 子作业 4 (job516162856031873026 - BLD_QCTAG_HRC_60_公版)

目标表：PUBLIC.BLD_QCTAG_HRC


```sql
-- ============================================================
-- BLD_QCTAG_HRC 临床用血专业60 HDW 抽取脚本
-- 目标表: public.BLD_QCTAG_HRC
-- 源库: HDW source schema（默认 ods，命中路由清单后本脚本源表为 ods_wn_lis.sys_users）
-- 目标库: public
-- 规则: BLD_QCTAG_HRC 按前一日快照重建且 STAT_DATE_AT=CURRENT_DATE-1；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ODS_SQL_REF: 临床用血!S7 输血科（血库）专职专业技术人员数（HR_HCM_MGT_DOC_S_DCNT_BK）
-- ODS_SQL_MAPPED: prof_tech_staff_flag ← ods_wn_lis.sys_users.qualification 含岗位类别 '0003'（专业技术）→ 98175，否则 98176
-- ODS_SQL_MAPPED: bld_tech_id ← sys_users.userid，bld_tech_no ← sys_users.usercode，bld_tech_name ← sys_users.username
-- ODS_SQL_MAPPED: dept_id ← sys_users.deptid
-- ODS_SQL_MAPPED: hosp_scope_soid / hospital_soid / hospital_area_id ← public.basedata_organization.id，按 sys_users.hospitalcode 映射
-- ODS_SQL_MAPPED: hospital_area_no ← sys_users.hospitalcode（源侧机构院区编码文本）
-- ODS_SQL_MAPPED: source_table_created_at ← sys_users.lake_modified_at
-- PENDING_CONFIRMATION: bld_qctag_hrc.dept_no - GA2604 的 ods_wn_lis.sys_dept 为空表，缺 deptid 到科室编码的字典证据，按显式类型空值输出
-- PENDING_CONFIRMATION: bld_qctag_hrc.dept_name - GA2604 的 ods_wn_lis.sys_dept 为空表，缺 deptid 到科室名称的字典证据，按显式类型空值输出
-- WARN: GA2604 中 ods_win60.employee_info、ods_win60.organization_x_employee、ods_win60.organization 均为空表，人员配置三表口径无法产出人员
-- WARN: 按 S7 行人工审查备注（重做，严格按照ODS取），本脚本人员范围改用 S7 指定的 ods_wn_lis.sys_users，不再回退人员配置三表
-- WARN: 输血科科室条件未在 ODS 侧结构化，sys_users 无科室名称，人员范围由 sys_users 全部在册用户表达，专职标志由 qualification 区分，科室过滤待 sys_dept 接入后补充
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_hrc_main;
CREATE TABLE tmp.tmp_bld_qctag_hrc_main
(
report_detail_id varchar(64),
stat_date_at varchar(8),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
source_user_id integer,
source_hospitalcode varchar(64)
);
INSERT INTO tmp.tmp_bld_qctag_hrc_main
(
report_detail_id,
stat_date_at,
hosp_scope_soid,
sys_soid,
source_user_id,
source_hospitalcode
)
SELECT DISTINCT
CONCAT_WS('_',
     CAST(SU.userid AS VARCHAR(64)),
     SU.hospitalcode) AS report_detail_id,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')::VARCHAR(8) AS stat_date_at,
CAST(bop.id AS VARCHAR(64)) AS hosp_scope_soid,
'WN_SX' AS sys_soid,
SU.userid AS source_user_id,
SU.hospitalcode AS source_hospitalcode
FROM ods_wn_lis.sys_users SU
INNER JOIN public.basedata_organization bop
ON SU.hospitalcode = bop.code
AND bop.is_del = '0'
;
CREATE INDEX idx_tmp_bld_qctag_hrc_main_key ON tmp.tmp_bld_qctag_hrc_main (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid);
CREATE INDEX idx_tmp_bld_qctag_hrc_main_source_key ON tmp.tmp_bld_qctag_hrc_main (source_user_id);
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_hrc_01_base;
CREATE TABLE tmp.tmp_bld_qctag_hrc_01_base
(
report_detail_id varchar(64),
stat_date_at varchar(8),
stat_type_no varchar(64),
stat_type_name varchar(64),
stat_source_no varchar(64),
stat_source_name varchar(64),
stat_dat_ver timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
bld_tech_id varchar(64),
bld_tech_no varchar(64),
bld_tech_name varchar(128),
prof_tech_staff_flag varchar(8),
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
INSERT INTO tmp.tmp_bld_qctag_hrc_01_base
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
bld_tech_id,
bld_tech_no,
bld_tech_name,
prof_tech_staff_flag,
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
m.report_detail_id AS report_detail_id,
m.stat_date_at AS stat_date_at,
'03'::VARCHAR(64) AS stat_type_no,
'年报'::VARCHAR(64) AS stat_type_name,
'01'::VARCHAR(64) AS stat_source_no,
'业务定期汇总'::VARCHAR(64) AS stat_source_name,
NOW() AS stat_dat_ver,
CASE
WHEN COALESCE(SU.deptid,
     0) > 0 
THEN CAST(SU.deptid AS VARCHAR(64))
ELSE NULL::VARCHAR(64)
END AS dept_id,
NULL::VARCHAR(32) AS dept_no,
NULL::VARCHAR(64) AS dept_name,
CAST(SU.userid AS VARCHAR(64)) AS bld_tech_id,
SU.usercode AS bld_tech_no,
SU.username AS bld_tech_name,
CASE
WHEN POSITION('0003' IN COALESCE(SU.qualification,
     '')) > 0 
THEN '98175'::VARCHAR(8)
ELSE '98176'::VARCHAR(8)
END AS prof_tech_staff_flag,
CAST(bop.id AS VARCHAR(64)) AS hospital_area_id,
CAST(bop.code AS VARCHAR(64)) AS hospital_area_no,
CAST(bop.id AS VARCHAR(64)) AS hosp_scope_soid,
CAST(bop.id AS VARCHAR(64)) AS hospital_soid,
m.sys_soid AS sys_soid,
0::SMALLINT AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
'WN_SX'::VARCHAR(32) AS sys_data_source,
'0'::VARCHAR(8) AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
CAST(SU.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
CAST(NOW() AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_bld_qctag_hrc_main m
INNER JOIN ods_wn_lis.sys_users SU
ON m.source_user_id = SU.userid
INNER JOIN public.basedata_organization bop
ON SU.hospitalcode = bop.code
AND bop.is_del = '0'
;
CREATE INDEX idx_tmp_bld_qctag_hrc_01_base_key ON tmp.tmp_bld_qctag_hrc_01_base (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid);
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_hrc_final;
CREATE TABLE tmp.tmp_bld_qctag_hrc_final
(
report_detail_id varchar(64),
stat_date_at varchar(8),
stat_type_no varchar(64),
stat_type_name varchar(64),
stat_source_no varchar(64),
stat_source_name varchar(64),
stat_dat_ver timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
bld_tech_id varchar(64),
bld_tech_no varchar(64),
bld_tech_name varchar(128),
prof_tech_staff_flag varchar(8),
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
INSERT INTO tmp.tmp_bld_qctag_hrc_final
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
bld_tech_id,
bld_tech_no,
bld_tech_name,
prof_tech_staff_flag,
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
b.report_detail_id AS report_detail_id,
b.stat_date_at AS stat_date_at,
b.stat_type_no AS stat_type_no,
b.stat_type_name AS stat_type_name,
b.stat_source_no AS stat_source_no,
b.stat_source_name AS stat_source_name,
b.stat_dat_ver AS stat_dat_ver,
b.dept_id AS dept_id,
b.dept_no AS dept_no,
b.dept_name AS dept_name,
b.bld_tech_id AS bld_tech_id,
b.bld_tech_no AS bld_tech_no,
b.bld_tech_name AS bld_tech_name,
b.prof_tech_staff_flag AS prof_tech_staff_flag,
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
b.local_table_created_at AS local_table_created_at
FROM tmp.tmp_bld_qctag_hrc_01_base b
;
DELETE 
FROM public.bld_qctag_hrc t
WHERE t.stat_date_at = TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')
AND t.sys_soid = 'WN_SX'
AND t.sys_data_source = 'WN_SX'
;
INSERT INTO public.bld_qctag_hrc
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
bld_tech_id,
bld_tech_no,
bld_tech_name,
prof_tech_staff_flag,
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
f.report_detail_id AS report_detail_id,
     -- 报告明细标识
f.stat_date_at AS stat_date_at,
     -- 报告统计日期
f.stat_type_no AS stat_type_no,
     -- 统计报告类型编码
f.stat_type_name AS stat_type_name,
     -- 统计报告类型名称
f.stat_source_no AS stat_source_no,
     -- 统计数据来源编码
f.stat_source_name AS stat_source_name,
     -- 统计数据来源名称
f.stat_dat_ver AS stat_dat_ver,
     -- 报告刷新时间戳
f.dept_id AS dept_id,
     -- 科室标识
f.dept_no AS dept_no,
     -- 科室编码-冗
f.dept_name AS dept_name,
     -- 科室名称-冗
f.bld_tech_id AS bld_tech_id,
     -- 输血专职医生标识
f.bld_tech_no AS bld_tech_no,
     -- 输血专职医生编码
f.bld_tech_name AS bld_tech_name,
     -- 输血专职医生姓名
f.prof_tech_staff_flag AS prof_tech_staff_flag,
     -- 专职专业技术人员标志
f.hospital_area_id AS hospital_area_id,
     -- 院区标识
f.hospital_area_no AS hospital_area_no,
     -- 院区编码
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
f.hospital_soid AS hospital_soid,
     -- 医院SOID
f.sys_soid AS sys_soid,
     -- 系统SOID
f.is_del AS is_del,
     -- 逻辑删除
f.created_at AS created_at,
     -- 创建日期时间
f.modified_at AS modified_at,
     -- 最后修改日期时间
f.sys_data_source AS sys_data_source,
     -- 数据来源标识（区分表内数据来源）
f.is_sync AS is_sync,
     -- 有效性标记（数据同步需求）
f.local_created_at AS local_created_at,
     -- 本地记录创建时间（数据同步需求）
f.local_modified_at AS local_modified_at,
     -- 本地记录修改时间（数据同步需求）
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间（源端主表 lake_modified_at）
f.local_table_created_at AS local_table_created_at -- 本地表更新时间（数据同步需求）
FROM tmp.tmp_bld_qctag_hrc_final f
;
```

## 子作业 5 (job516162847441938434 - BLD_QCTAG_REQ_60_公版)

目标表：PUBLIC.BLD_QCTAG_REQ


```sql
-- ============================================================
-- BLD_QCTAG_REQ 临床用血质控 HDW 抽取脚本
-- 目标表: public.BLD_QCTAG_REQ
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_lis 等）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 驱动: lis_applysheetlist 申请单为驱动，
LEFT JOIN lis_applysheetitem 项目为补充，申请单不因缺少明细而丢失
-- 口径: fill_spec_flag 按 unqualifiedflag='1' 记 98176、其余记 98175；bld_eligible_flag 按 sheetstatus>=10 记 98175
-- 指标: TRN_BRS_AUD_RPTD_CNT_QUAL（分子）/ TRN_BRS_AUD_RPTD_CNT（分母）/ RATE_TRN_BRS_AUD_RPTD_CNT_QUAL
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_req_main;
CREATE TABLE tmp.tmp_bld_qctag_req_main
(
SHEET_NO_SRC NUMERIC(19,
    0),
SERIAL_NO_SRC INTEGER,
BLD_TRANSFUSION_REQ_ID VARCHAR(64),
REQ_ITEM_ID VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
SYS_SOID VARCHAR(64)
);
INSERT INTO tmp.tmp_bld_qctag_req_main
(
SHEET_NO_SRC,
SERIAL_NO_SRC,
BLD_TRANSFUSION_REQ_ID,
REQ_ITEM_ID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
a.sheetno AS SHEET_NO_SRC,
b.serialno AS SERIAL_NO_SRC,
CAST(a.sheetno AS VARCHAR(64)) AS BLD_TRANSFUSION_REQ_ID,
COALESCE(CAST(b.serialno AS VARCHAR(64)),
     CAST(a.sheetno AS VARCHAR(64)) || '-0') AS REQ_ITEM_ID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
'WN_SX' AS SYS_SOID
FROM ods_wn_lis.lis_applysheetlist a
LEFT JOIN ods_wn_lis.lis_applysheetitem b
ON a.sheetno = b.sheetno
LEFT JOIN ods_wn_lis.lis_item i
ON i.itemcode = b.lisordercode
AND i.hospitalcode = a.hospitalcode
LEFT JOIN public.basedata_organization org
ON a.hospitalcode = org.code
AND org.is_del = '0'
WHERE
(
a.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR b.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR i.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_bld_qctag_req_main_1_key ON tmp.tmp_bld_qctag_req_main (SHEET_NO_SRC,
     SERIAL_NO_SRC);
CREATE INDEX idx_tmp_bld_qctag_req_main_2_key ON tmp.tmp_bld_qctag_req_main (BLD_TRANSFUSION_REQ_ID,
     REQ_ITEM_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_req_01_base;
CREATE TABLE tmp.tmp_bld_qctag_req_01_base
(
BLD_TRANSFUSION_REQ_ID VARCHAR(64),
REQ_ITEM_ID VARCHAR(64),
PERSON_ID VARCHAR(64),
ENCOUNTER_ID VARCHAR(64),
ENCOUNTER_TYPE_CODE VARCHAR(64),
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
REQ_AT TIMESTAMP,
ITEM_CODE VARCHAR(64),
ITEM_NO VARCHAR(64),
ITEM_NAME VARCHAR(128),
ITEM_UNIT_QTY NUMERIC(9,
    2),
ITEM_ML_VOL VARCHAR(32),
FILL_SPEC_FLAG VARCHAR(8),
BLD_ELIGIBLE_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64),
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64)
);
INSERT INTO tmp.tmp_bld_qctag_req_01_base
(
BLD_TRANSFUSION_REQ_ID,
REQ_ITEM_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
REQ_AT,
ITEM_CODE,
ITEM_NO,
ITEM_NAME,
ITEM_UNIT_QTY,
ITEM_ML_VOL,
FILL_SPEC_FLAG,
BLD_ELIGIBLE_FLAG,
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
m.BLD_TRANSFUSION_REQ_ID AS BLD_TRANSFUSION_REQ_ID,
m.REQ_ITEM_ID AS REQ_ITEM_ID,
a.patientid AS PERSON_ID,
a.cureno AS ENCOUNTER_ID,
CASE
WHEN a.wardorreg = '1' 
THEN '145235'
WHEN a.wardorreg = '11' 
THEN '145235'
WHEN a.wardorreg = '0' 
THEN '138138'
WHEN a.wardorreg = '2' 
THEN '138139'
ELSE '138141'
END AS ENCOUNTER_TYPE_CODE,
CAST(enc_type_vs.value_no AS VARCHAR(64)) AS ENCOUNTER_TYPE_NO,
CAST(enc_type_vs.value_desc AS VARCHAR(128)) AS ENCOUNTER_TYPE_NAME,
COALESCE(a.applytime,
     a.sheetregtime,
     a.sheettime) AS REQ_AT,
b.lisordercode AS ITEM_CODE,
b.lisordercode AS ITEM_NO,
CAST(COALESCE(i.itemname,
     b.hisordername,
     b.applysheetitemname,
     '') AS VARCHAR(128)) AS ITEM_NAME,
CAST(b.itemqty AS NUMERIC(9,
    2)) AS ITEM_UNIT_QTY,
COALESCE(CAST(b.mlamount AS VARCHAR(32)),
     '0') AS ITEM_ML_VOL,
CASE
WHEN TRIM(COALESCE(a.unqualifiedflag,
     '')) = '1' 
THEN '98176'
ELSE '98175'
END AS FILL_SPEC_FLAG,
CASE
WHEN COALESCE(a.sheetstatus,
     0) >= 10 
THEN '98175'
ELSE '98176'
END AS BLD_ELIGIBLE_FLAG,
'1' AS CURRENT_STATUS,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(org.id AS VARCHAR(64)) AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
CURRENT_TIMESTAMP AS CREATED_AT,
CURRENT_TIMESTAMP AS MODIFIED_AT,
'WN_SX' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CURRENT_TIMESTAMP AS LOCAL_CREATED_AT,
CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT,
TO_CHAR(a.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(a.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_bld_qctag_req_main m
INNER JOIN ods_wn_lis.lis_applysheetlist a
ON m.SHEET_NO_SRC = a.sheetno
LEFT JOIN ods_wn_lis.lis_applysheetitem b
ON b.sheetno = a.sheetno
AND m.SERIAL_NO_SRC = b.serialno
LEFT JOIN ods_wn_lis.lis_item i
ON i.itemcode = b.lisordercode
AND i.hospitalcode = a.hospitalcode
LEFT JOIN public.basedata_organization org
ON a.hospitalcode = org.code
AND org.is_del = '0'
LEFT JOIN public.value_set enc_type_vs
ON 
CASE
WHEN a.wardorreg = '1' 
THEN '145235'
WHEN a.wardorreg = '11' 
THEN '145235'
WHEN a.wardorreg = '0' 
THEN '138138'
WHEN a.wardorreg = '2' 
THEN '138139'
ELSE '138141'
END = enc_type_vs.value_id
AND enc_type_vs.code_system_id = '97746'
AND enc_type_vs.is_del = '0'
WHERE
COALESCE(a.lake_del_flag,
     0) = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_bld_qctag_req_01_key ON tmp.tmp_bld_qctag_req_01_base (BLD_TRANSFUSION_REQ_ID,
     REQ_ITEM_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_req_final;
CREATE TABLE tmp.tmp_bld_qctag_req_final
(
BLD_TRANSFUSION_REQ_ID VARCHAR(64),
REQ_ITEM_ID VARCHAR(64),
PERSON_ID VARCHAR(64),
ENCOUNTER_ID VARCHAR(64),
ENCOUNTER_TYPE_CODE VARCHAR(64),
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
REQ_AT TIMESTAMP,
ITEM_CODE VARCHAR(64),
ITEM_NO VARCHAR(64),
ITEM_NAME VARCHAR(128),
ITEM_UNIT_QTY NUMERIC(9,
    2),
ITEM_ML_VOL VARCHAR(32),
FILL_SPEC_FLAG VARCHAR(8),
BLD_ELIGIBLE_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64),
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64)
);
INSERT INTO tmp.tmp_bld_qctag_req_final
(
BLD_TRANSFUSION_REQ_ID,
REQ_ITEM_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
REQ_AT,
ITEM_CODE,
ITEM_NO,
ITEM_NAME,
ITEM_UNIT_QTY,
ITEM_ML_VOL,
FILL_SPEC_FLAG,
BLD_ELIGIBLE_FLAG,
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
b.BLD_TRANSFUSION_REQ_ID AS BLD_TRANSFUSION_REQ_ID,
b.REQ_ITEM_ID AS REQ_ITEM_ID,
b.PERSON_ID AS PERSON_ID,
b.ENCOUNTER_ID AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.REQ_AT AS REQ_AT,
b.ITEM_CODE AS ITEM_CODE,
b.ITEM_NO AS ITEM_NO,
b.ITEM_NAME AS ITEM_NAME,
b.ITEM_UNIT_QTY AS ITEM_UNIT_QTY,
b.ITEM_ML_VOL AS ITEM_ML_VOL,
b.FILL_SPEC_FLAG AS FILL_SPEC_FLAG,
b.BLD_ELIGIBLE_FLAG AS BLD_ELIGIBLE_FLAG,
b.CURRENT_STATUS AS CURRENT_STATUS,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
b.CREATED_AT AS CREATED_AT,
b.MODIFIED_AT AS MODIFIED_AT,
b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
b.IS_SYNC AS IS_SYNC,
b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_bld_qctag_req_01_base b
;
DELETE 
FROM public.BLD_QCTAG_REQ t
USING tmp.tmp_bld_qctag_req_main m
WHERE
t.BLD_TRANSFUSION_REQ_ID = m.BLD_TRANSFUSION_REQ_ID
AND t.REQ_ITEM_ID = m.REQ_ITEM_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.BLD_QCTAG_REQ
(
BLD_TRANSFUSION_REQ_ID,
REQ_ITEM_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
REQ_AT,
ITEM_CODE,
ITEM_NO,
ITEM_NAME,
ITEM_UNIT_QTY,
ITEM_ML_VOL,
FILL_SPEC_FLAG,
BLD_ELIGIBLE_FLAG,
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
f.BLD_TRANSFUSION_REQ_ID AS BLD_TRANSFUSION_REQ_ID,
     -- 输血申请单标识
f.REQ_ITEM_ID AS REQ_ITEM_ID,
     -- 申请单项目标识
f.PERSON_ID AS PERSON_ID,
     -- 患者标识
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.REQ_AT AS REQ_AT,
     -- 申请时间
f.ITEM_CODE AS ITEM_CODE,
     -- 申请血液制品代码
f.ITEM_NO AS ITEM_NO,
     -- 申请血液制品编号
f.ITEM_NAME AS ITEM_NAME,
     -- 申请血液制品名称
f.ITEM_UNIT_QTY AS ITEM_UNIT_QTY,
     -- 申请数量
f.ITEM_ML_VOL AS ITEM_ML_VOL,
     -- 申请容量毫升数
f.FILL_SPEC_FLAG AS FILL_SPEC_FLAG,
     -- 申请单填写规范标志
f.BLD_ELIGIBLE_FLAG AS BLD_ELIGIBLE_FLAG,
     -- 符合用血条件标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构范围标识
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区标识
f.SYS_SOID AS SYS_SOID,
     -- 来源系统标识
f.IS_DEL AS IS_DEL,
     -- 逻辑删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 来源系统数据标识
f.IS_SYNC AS IS_SYNC,
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表变更时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表变更时间
FROM tmp.tmp_bld_qctag_req_final f
;
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_req_final;
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_req_01_base;
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_req_main;
```

## 子作业 6 (job516162853884389376 - BLD_QCTAG_SAMPLE_60_公版)

目标表：PUBLIC.BLD_QCTAG_SAMPLE


```sql
-- ============================================================
-- BLD_QCTAG_SAMPLE 临床用血专业60 HDW 抽取脚本
-- 目标表: public.BLD_QCTAG_SAMPLE
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu，本专科使用 ods_wn_lis）
-- 目标库: public
-- 规则: 主临时表捕获实际参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- PENDING_CONFIRMATION: bld_qctag_sample.collect_type - LIS_LIST 现场字段中无可靠采集方式映射，按显式类型空值输出
-- PENDING_CONFIRMATION: bld_qctag_sample.recheck_at - 现场来源未提供可靠复检时间，按显式类型空值输出
-- ODS_SQL_REF: 临床用血!S14 同期接收的受血者血液标本总数（TRN_BRS_COL_SPEC_CNT）
-- ODS_SQL_MAPPED: 标本范围 ← ods_wn_lis.lis_list 
INNER JOIN ods_wn_lis.lis_instrument（instid 与 hospitalcode 等值），限 subsyscode = 'BIS' 且 status >= 60
-- ODS_SQL_MAPPED: recipient_flag ← 排除血袋/供血者/献血来源标本（98176），其余 98175，与 BLD_QCTAG_BG_TYPING 同名 flag 口径一致
-- ODS_SQL_MAPPED: bld_dispense_id ← ods_wn_lis.xk_provideblood.serialno，同一申请单多张发血单时取最大流水号，避免主键放大
-- ODS_SQL_MAPPED: bld_dept_flag ← 仪器子系统 subsyscode = 'BIS' 判定，不再写固定常量
-- ODS_SQL_MAPPED: encounter_type_code ← lis_list.wardorreg 0 门诊 138138、1 住院 145235、2 急诊 138139、3 体检 138140，未命中输出 NULL
-- ODS_SQL_MAPPED: specimen_no/barcode ← 与 BLD_QCTAG_BG_TYPING 统一，specimen_no 取 COALESCE(sample_no,
    samplecode)、barcode 取 COALESCE(techno,
    sample_no,
    applyno)
-- 机构院区: public.basedata_organization 一律 
LEFT JOIN，is_del = '0' 放 ON；未登记机构以 'UNMAPPED_' + 机构代码（机构代码为空时取 UNKNOWN）落入 hosp_scope_soid，
--           不静默丢弃，也不使用与真实机构 id 冲突的固定常量
-- WARN: 院区维度在 LIS 源不可得（basedata_organization.hospital_district_id 为空），hospital_area_id/hospital_area_no 输出空值、
--       hospital_soid 取机构标识，指标侧不得以院区维度下钻，有院区字段后立即改造
-- WARN: EXECTIME 统计区间属指标配置口径，标签表按 ODS_SQL 保留 BIS 子系统 status >= 60 的全量标本
-- ODS_SQL_MAPPED: recheck_pass_flag ← lis_list 复检事实判定：redo<>0 且 unqualifiedflag<>1 且 verifydate 非空 → 98175（复检已完成且复检后未判定不合格）
-- ODS_SQL_MAPPED: speci_type_error_flag ← lis_list.nopassreason 命中标本类型类不合格原因关键字 → 98175
-- ODS_SQL_MAPPED: container_error_flag ← lis_list.nopassreason 命中采集容器类不合格原因关键字 → 98175
-- ODS_SQL_MAPPED: volumn_error_flag ← lis_list.nopassreason 命中采集量（过多/不足）类不合格原因关键字 → 98175
-- ODS_SQL_MAPPED: anticoagulant_flag ← lis_list 标本类型结构化判定：samplename/sampledescname 含全血、血浆、抗凝，或 cup 含抗凝、EDTA、枸橼酸、肝素 → 98175
-- ODS_SQL_MAPPED: anticoagulant_fail_flag ← anticoagulant_flag=98175 且 lis_list.nopassreason 命中凝集类不合格原因关键字 → 98175
-- ODS_SQL_MAPPED: hemoculture_flag ← lis_list 标本类型/项目/仪器结构化判定：samplename/sampledescname/examname 含血培养，或含培养且含血 → 98175
-- ODS_SQL_MAPPED: hemoculture_fail_flag ← hemoculture_flag=98175 且 lis_list.nopassreason 命中污染类不合格原因关键字 → 98175
-- WARN: 上述 8 个质控标志已全部改为源数据判定，不再输出固定常量；其中 5 个依赖 lis_list.nopassreason 自由文本关键字归一，
--       关键字字典集中在 tmp.tmp_bld_qctag_sample_00_spc_qc 一站维护，业务方确认不合格原因字典后只需调整该处关键字，禁止回退为固定常量
-- WARN: lis_list 无 recheck_pass/speci_type_error/container/volumn/anticoagulant/hemoculture 结构化列；抗凝与血培养两个分母标志
--       走标本类型/容器/项目结构化判定，四个分子标志走不合格原因文本判定，口径需在交付说明中随指标一起说明
-- WARN: 微生物子系统 ods_wn_lis.mis_culture.polluteflag（血培养污染结构化标志）因微生物标本与检验标本主键关系未现场确认，本次暂未并入
--       hemoculture_fail_flag，确认 mis_sample/mis_culture 与 lis_list 的 applyno、instid 对应关系后可替换为结构化判定
-- WARN: 删除与插入未在脚本内包裹事务，脚本按单任务串行执行，失败窗口由调度平台事务或重跑补偿
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_sample_main;
CREATE TABLE tmp.tmp_bld_qctag_sample_main
(
bld_qctag_sample_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
source_applyno numeric,
source_hospitalcode varchar(64)
);
INSERT INTO tmp.tmp_bld_qctag_sample_main
(
bld_qctag_sample_id,
sys_soid,
hosp_scope_soid,
source_applyno,
source_hospitalcode
)
SELECT DISTINCT
LIS.applyno::VARCHAR(64) AS bld_qctag_sample_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(org.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(LIS.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
LIS.applyno AS source_applyno,
LIS.hospitalcode AS source_hospitalcode
FROM ods_wn_lis.lis_list LIS
LEFT JOIN public.basedata_organization org
ON LIS.hospitalcode = org.code
AND org.is_del = '0'
WHERE
(
LIS.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
LIS.applyno::VARCHAR(64) AS bld_qctag_sample_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(org.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(LIS.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
LIS.applyno AS source_applyno,
LIS.hospitalcode AS source_hospitalcode
FROM ods_wn_lis.lis_list LIS
INNER JOIN ods_wn_lis.lis_instrument BINS
ON LIS.instid = BINS.instid
AND LIS.hospitalcode = BINS.hospitalcode
LEFT JOIN public.basedata_organization org
ON LIS.hospitalcode = org.code
AND org.is_del = '0'
WHERE
(
BINS.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
LIS.applyno::VARCHAR(64) AS bld_qctag_sample_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(org.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(LIS.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
LIS.applyno AS source_applyno,
LIS.hospitalcode AS source_hospitalcode
FROM ods_wn_lis.lis_list LIS
LEFT JOIN ods_wn_lis.sys_dept DEPT
ON LIS.execdeptcode = DEPT.deptcode
AND LIS.hospitalcode = DEPT.hospitalcode
LEFT JOIN public.basedata_organization org
ON LIS.hospitalcode = org.code
AND org.is_del = '0'
WHERE
(
DEPT.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
LIS.applyno::VARCHAR(64) AS bld_qctag_sample_id,
'WN_SX' AS sys_soid,
CAST(COALESCE(org.id,
     'UNMAPPED_' || COALESCE(NULLIF(TRIM(LIS.hospitalcode),
     ''),
     'UNKNOWN')) AS VARCHAR(64)) AS hosp_scope_soid,
LIS.applyno AS source_applyno,
LIS.hospitalcode AS source_hospitalcode
FROM ods_wn_lis.lis_list LIS
LEFT JOIN ods_wn_lis.xk_provideblood PROD
ON LIS.applyno = PROD.applyno
AND LIS.hospitalcode = PROD.hospitalcode
LEFT JOIN public.basedata_organization org
ON LIS.hospitalcode = org.code
AND org.is_del = '0'
WHERE
(
PROD.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_bld_qctag_sample_main_key ON tmp.tmp_bld_qctag_sample_main (bld_qctag_sample_id,
     sys_soid,
     hosp_scope_soid);
CREATE INDEX idx_tmp_bld_qctag_sample_main_source_key ON tmp.tmp_bld_qctag_sample_main (source_applyno,
     source_hospitalcode);
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_sample_00_dispense;
CREATE TABLE tmp.tmp_bld_qctag_sample_00_dispense
(
hospitalcode varchar(64),
applyno numeric,
serialno numeric
);
INSERT INTO tmp.tmp_bld_qctag_sample_00_dispense
(
hospitalcode,
applyno,
serialno
)
SELECT
PROD.hospitalcode AS hospitalcode,
PROD.applyno AS applyno,
MAX(PROD.serialno) AS serialno
FROM tmp.tmp_bld_qctag_sample_main m
INNER JOIN ods_wn_lis.xk_provideblood PROD
ON m.source_applyno = PROD.applyno
AND m.source_hospitalcode = PROD.hospitalcode
GROUP BY
PROD.hospitalcode,
PROD.applyno
;
CREATE INDEX idx_tmp_bld_qctag_sample_00_dispense_key ON tmp.tmp_bld_qctag_sample_00_dispense (hospitalcode,
     applyno);
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_sample_00_spc_qc;
CREATE TABLE tmp.tmp_bld_qctag_sample_00_spc_qc
(
hospitalcode varchar(64),
applyno numeric,
recheck_pass_flag varchar(8),
speci_type_error_flag varchar(8),
container_error_flag varchar(8),
volumn_error_flag varchar(8),
anticoagulant_flag varchar(8),
anticoag_fail_hit smallint,
hemoculture_flag varchar(8),
hemoculture_pollute_hit smallint
);
INSERT INTO tmp.tmp_bld_qctag_sample_00_spc_qc
(
hospitalcode,
applyno,
recheck_pass_flag,
speci_type_error_flag,
container_error_flag,
volumn_error_flag,
anticoagulant_flag,
anticoag_fail_hit,
hemoculture_flag,
hemoculture_pollute_hit
)
SELECT
LIS.hospitalcode AS hospitalcode,
LIS.applyno AS applyno,
CASE
WHEN COALESCE(LIS.REDO,
     0) <> 0
AND COALESCE(LIS.UNQUALIFIEDFLAG,
     0) <> 1
AND LIS.VERIFYDATE IS NOT NULL
THEN '98175'
ELSE '98176'
END AS recheck_pass_flag,
CASE
WHEN COALESCE(LIS.NOPASSREASON,
     '') LIKE '%标本类型%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%标本种类%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%类型错误%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%标本错误%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%标本不符%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%标本与申请%'
THEN '98175'
ELSE '98176'
END AS speci_type_error_flag,
CASE
WHEN COALESCE(LIS.NOPASSREASON,
     '') LIKE '%容器%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%试管%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%采血管%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%采集管%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%标本管%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%抗凝管%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%管型%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%采血器%'
THEN '98175'
ELSE '98176'
END AS container_error_flag,
CASE
WHEN COALESCE(LIS.NOPASSREASON,
     '') LIKE '%量不足%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%量不够%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%量少%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%过少%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%量过多%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%标本量%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%采集量%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%采血量%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%容量不足%'
THEN '98175'
ELSE '98176'
END AS volumn_error_flag,
CASE
WHEN COALESCE(LIS.SAMPLENAME,
     '') LIKE '%全血%'
OR COALESCE(LIS.SAMPLENAME,
     '') LIKE '%血浆%'
OR COALESCE(LIS.SAMPLEDESCNAME,
     '') LIKE '%抗凝%'
OR COALESCE(LIS.SAMPLEDESCNAME,
     '') LIKE '%全血%'
OR COALESCE(LIS.SAMPLEDESCNAME,
     '') LIKE '%血浆%'
OR COALESCE(LIS.CUP,
     '') LIKE '%抗凝%'
OR COALESCE(LIS.CUP,
     '') LIKE '%EDTA%'
OR COALESCE(LIS.CUP,
     '') LIKE '%枸橼酸%'
OR COALESCE(LIS.CUP,
     '') LIKE '%肝素%'
THEN '98175'
ELSE '98176'
END AS anticoagulant_flag,
CASE
WHEN COALESCE(LIS.NOPASSREASON,
     '') LIKE '%凝集%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%凝血%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%凝块%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%凝固%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%有凝%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%抗凝不全%'
OR COALESCE(LIS.NOPASSREASON,
     '') LIKE '%纤维蛋白%'
THEN 1
ELSE 0
END AS anticoag_fail_hit,
CASE
WHEN COALESCE(LIS.SAMPLENAME,
     '') LIKE '%血培养%'
OR COALESCE(LIS.SAMPLEDESCNAME,
     '') LIKE '%血培养%'
OR COALESCE(LIS.EXAMNAME,
     '') LIKE '%血培养%'
OR (COALESCE(LIS.SAMPLENAME,
     '') LIKE '%培养%' 
AND COALESCE(LIS.SAMPLENAME,
     '') LIKE '%血%')
OR (COALESCE(LIS.EXAMNAME,
     '') LIKE '%培养%' 
AND COALESCE(LIS.EXAMNAME,
     '') LIKE '%血%')
OR (COALESCE(LIS.INSTNAME,
     '') LIKE '%培养%' 
AND COALESCE(LIS.INSTNAME,
     '') LIKE '%血%')
THEN '98175'
ELSE '98176'
END AS hemoculture_flag,
CASE
WHEN COALESCE(LIS.NOPASSREASON,
     '') LIKE '%污染%'
THEN 1
ELSE 0
END AS hemoculture_pollute_hit
FROM tmp.tmp_bld_qctag_sample_main m
INNER JOIN ods_wn_lis.LIS_LIST LIS
ON m.source_applyno = LIS.applyno
AND m.source_hospitalcode = LIS.hospitalcode
;
CREATE INDEX idx_tmp_bld_qctag_sample_00_spc_qc_key ON tmp.tmp_bld_qctag_sample_00_spc_qc (hospitalcode,
     applyno);
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_sample_01_base;
CREATE TABLE tmp.tmp_bld_qctag_sample_01_base
(
bld_qctag_sample_id varchar(64),
barcode varchar(64),
specimen_id varchar(64),
specimen_no varchar(64),
specimen_name varchar(128),
bld_dispense_id varchar(64),
person_id varchar(64),
recipient_flag varchar(8),
encounter_id varchar(64),
encounter_type_code varchar(64),
sampled_position_code varchar(64),
sampled_position_name varchar(128),
collect_source varchar(64),
collect_type varchar(256),
sampled_at timestamp,
sign_at timestamp,
exec_at timestamp,
exec_dept_id varchar(64),
exec_dept_no varchar(64),
exec_dept_name varchar(128),
recheck_flag varchar(8),
recheck_pass_flag varchar(8),
recheck_at timestamp,
recheck_doc_by varchar(64),
recheck_doc_by_no varchar(64),
recheck_doc_by_name varchar(128),
unqual_spc_flag varchar(8),
speci_type_error_flag varchar(8),
container_error_flag varchar(8),
volumn_error_flag varchar(8),
anticoagulant_flag varchar(8),
anticoagulant_fail_flag varchar(8),
hemoculture_flag varchar(8),
hemoculture_fail_flag varchar(8),
bld_dept_flag varchar(8),
publish_at timestamp,
memo varchar(256),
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
bld_donor_flag varchar(8),
cm_sample_flag varchar(8),
outsrc_sample_flag varchar(8)
);
INSERT INTO tmp.tmp_bld_qctag_sample_01_base
(
bld_qctag_sample_id,
barcode,
specimen_id,
specimen_no,
specimen_name,
bld_dispense_id,
person_id,
recipient_flag,
encounter_id,
encounter_type_code,
sampled_position_code,
sampled_position_name,
collect_source,
collect_type,
sampled_at,
sign_at,
exec_at,
exec_dept_id,
exec_dept_no,
exec_dept_name,
recheck_flag,
recheck_pass_flag,
recheck_at,
recheck_doc_by,
recheck_doc_by_no,
recheck_doc_by_name,
unqual_spc_flag,
speci_type_error_flag,
container_error_flag,
volumn_error_flag,
anticoagulant_flag,
anticoagulant_fail_flag,
hemoculture_flag,
hemoculture_fail_flag,
bld_dept_flag,
publish_at,
memo,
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
bld_donor_flag,
cm_sample_flag,
outsrc_sample_flag
)
SELECT
LIS.APPLYNO::VARCHAR AS bld_qctag_sample_id,
CAST(COALESCE(NULLIF(CAST(LIS.TECHNO AS VARCHAR(64)),
     ''),
     NULLIF(LIS.SAMPLE_NO,
     ''),
     CAST(LIS.APPLYNO AS VARCHAR(64))) AS VARCHAR(64)) AS barcode,
LIS.SAMPLECODE AS specimen_id,
COALESCE(LIS.SAMPLE_NO,
     LIS.SAMPLECODE) AS specimen_no,
LIS.SAMPLENAME AS specimen_name,
CAST(DISP.serialno AS VARCHAR(64)) AS bld_dispense_id,
CAST(NULLIF(TRIM(LIS.PATIENTID),
     '') AS VARCHAR(64)) AS person_id,
CASE
WHEN COALESCE(LIS.SAMPLENAME,
     '')    LIKE '%血袋%'
OR COALESCE(LIS.SAMPLENAME,
     '')    LIKE '%供血者%'
OR COALESCE(LIS.SAMPLENAME,
     '')    LIKE '%献血%'
OR COALESCE(LIS.COLLECTSOURCE,
     '') LIKE '%血袋%'
OR COALESCE(LIS.COLLECTSOURCE,
     '') LIKE '%供血者%'
OR COALESCE(LIS.COLLECTSOURCE,
     '') LIKE '%献血%'
THEN '98176'
ELSE '98175'
END AS recipient_flag,
CAST(NULLIF(TRIM(LIS.CURENO),
     '') AS VARCHAR(64)) AS encounter_id,
CASE
WHEN LIS.WARDORREG = '0' 
THEN '138138'
WHEN LIS.WARDORREG = '1' 
THEN '145235'
WHEN LIS.WARDORREG = '2' 
THEN '138139'
WHEN LIS.WARDORREG = '3' 
THEN '138140'
ELSE NULL::VARCHAR(64)
END AS encounter_type_code,
LIS.COLLECTPARTCODE AS sampled_position_code,
LIS.COLLECTPARTNAME AS sampled_position_name,
LIS.COLLECTSOURCE AS collect_source,
NULL::VARCHAR(256) AS collect_type,
LIS.SAMPLETIME AS sampled_at,
LIS.RECEIVETIME AS sign_at,
LIS.VERIFYDATE AS exec_at,
DEPT.DEPTID::VARCHAR AS exec_dept_id,
DEPT.DEPTCODE AS exec_dept_no,
DEPT.DEPTNAME AS exec_dept_name,
CASE
WHEN COALESCE(LIS.REDO,
     0) = 0 
THEN '98176'
ELSE '98175'
END AS recheck_flag,
COALESCE(QC.recheck_pass_flag,
     '98176') AS recheck_pass_flag,
NULL::TIMESTAMP AS recheck_at,
COALESCE(LIS.VERIFIERCODE,
     '') AS recheck_doc_by,
COALESCE(LIS.VERIFIERCODE,
     '') AS recheck_doc_by_no,
COALESCE(LIS.VERIFIERNAME,
     '') AS recheck_doc_by_name,
CASE
WHEN COALESCE(LIS.UNQUALIFIEDFLAG,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS unqual_spc_flag,
COALESCE(QC.speci_type_error_flag,
     '98176') AS speci_type_error_flag,
COALESCE(QC.container_error_flag,
     '98176') AS container_error_flag,
COALESCE(QC.volumn_error_flag,
     '98176') AS volumn_error_flag,
COALESCE(QC.anticoagulant_flag,
     '98176') AS anticoagulant_flag,
CASE
WHEN COALESCE(QC.anticoagulant_flag,
     '98176') = '98175'
AND COALESCE(QC.anticoag_fail_hit,
     0) = 1
THEN '98175'
ELSE '98176'
END AS anticoagulant_fail_flag,
COALESCE(QC.hemoculture_flag,
     '98176') AS hemoculture_flag,
CASE
WHEN COALESCE(QC.hemoculture_flag,
     '98176') = '98175'
AND COALESCE(QC.hemoculture_pollute_hit,
     0) = 1
THEN '98175'
ELSE '98176'
END AS hemoculture_fail_flag,
CASE
WHEN COALESCE(BINS.SUBSYSCODE,
     '') = 'BIS' 
THEN '98175'
ELSE '98176'
END AS bld_dept_flag,
LIS.PUBDATETIME AS publish_at,
LIS.REMARK AS memo,
'1' AS current_status,
NULL::VARCHAR(64) AS hospital_area_id,
NULL::VARCHAR(64) AS hospital_area_no,
m.hosp_scope_soid AS hosp_scope_soid,
m.hosp_scope_soid AS hospital_soid,
'WN_SX'::VARCHAR(64) AS sys_soid,
COALESCE(LIS.lake_del_flag,
     0)::SMALLINT AS is_del,
NOW() AS created_at,
NOW() AS modified_at,
'WN_SX'::VARCHAR(32) AS sys_data_source,
'0'::VARCHAR(8) AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
CAST(LIS.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
CAST(NOW() AS VARCHAR(64)) AS local_table_created_at,
CASE
WHEN COALESCE(LIS.SAMPLENAME,
     '')    LIKE '%血袋%'
OR COALESCE(LIS.SAMPLENAME,
     '')    LIKE '%供血者%'
OR COALESCE(LIS.SAMPLENAME,
     '')    LIKE '%献血%'
OR COALESCE(LIS.COLLECTSOURCE,
     '') LIKE '%血袋%'
OR COALESCE(LIS.COLLECTSOURCE,
     '') LIKE '%供血者%'
OR COALESCE(LIS.COLLECTSOURCE,
     '') LIKE '%献血%'
THEN '98175'
ELSE '98176'
END AS bld_donor_flag,
CASE
WHEN COALESCE(LIS.INSTNAME,
     '') LIKE '%交叉配血%'
OR COALESCE(LIS.INSTNAME,
     '') LIKE '%配血%'
THEN '98175'
ELSE '98176'
END AS cm_sample_flag,
CASE
WHEN COALESCE(TRIM(LIS.TARGETLAB),
     '') <> ''
AND COALESCE(TRIM(LIS.TARGETLAB),
     '') <> COALESCE(TRIM(LIS.SRCLAB),
     '')
THEN '98175'
ELSE '98176'
END AS outsrc_sample_flag
FROM tmp.tmp_bld_qctag_sample_main m
INNER JOIN ods_wn_lis.LIS_LIST LIS
ON m.source_applyno = LIS.applyno
AND m.source_hospitalcode = LIS.hospitalcode
INNER JOIN ods_wn_lis.lis_instrument BINS
ON LIS.INSTID = BINS.INSTID
AND LIS.hospitalcode = BINS.hospitalcode
AND BINS.subsyscode = 'BIS'
LEFT JOIN ods_wn_lis.SYS_DEPT DEPT
ON LIS.execdeptcode = DEPT.deptcode
AND LIS.hospitalcode = DEPT.hospitalcode
LEFT JOIN tmp.tmp_bld_qctag_sample_00_dispense DISP
ON LIS.hospitalcode = DISP.hospitalcode
AND LIS.applyno = DISP.applyno
LEFT JOIN tmp.tmp_bld_qctag_sample_00_spc_qc QC
ON LIS.hospitalcode = QC.hospitalcode
AND LIS.applyno = QC.applyno
WHERE
LIS.status >= 60
;
CREATE INDEX idx_tmp_bld_qctag_sample_01_base_key ON tmp.tmp_bld_qctag_sample_01_base (bld_qctag_sample_id,
     sys_soid,
     hosp_scope_soid);
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_sample_final;
CREATE TABLE tmp.tmp_bld_qctag_sample_final
(
bld_qctag_sample_id varchar(64),
barcode varchar(64),
specimen_id varchar(64),
specimen_no varchar(64),
specimen_name varchar(128),
bld_dispense_id varchar(64),
person_id varchar(64),
recipient_flag varchar(8),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
sampled_position_code varchar(64),
sampled_position_name varchar(128),
collect_source varchar(64),
collect_type varchar(256),
sampled_at timestamp,
sign_at timestamp,
exec_at timestamp,
exec_dept_id varchar(64),
exec_dept_no varchar(64),
exec_dept_name varchar(128),
recheck_flag varchar(8),
recheck_pass_flag varchar(8),
recheck_at timestamp,
recheck_doc_by varchar(64),
recheck_doc_by_no varchar(64),
recheck_doc_by_name varchar(128),
unqual_spc_flag varchar(8),
speci_type_error_flag varchar(8),
container_error_flag varchar(8),
volumn_error_flag varchar(8),
anticoagulant_flag varchar(8),
anticoagulant_fail_flag varchar(8),
hemoculture_flag varchar(8),
hemoculture_fail_flag varchar(8),
bld_dept_flag varchar(8),
publish_at timestamp,
memo varchar(256),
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
bld_donor_flag varchar(8),
cm_sample_flag varchar(8),
outsrc_sample_flag varchar(8)
);
INSERT INTO tmp.tmp_bld_qctag_sample_final
(
bld_qctag_sample_id,
barcode,
specimen_id,
specimen_no,
specimen_name,
bld_dispense_id,
person_id,
recipient_flag,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
sampled_position_code,
sampled_position_name,
collect_source,
collect_type,
sampled_at,
sign_at,
exec_at,
exec_dept_id,
exec_dept_no,
exec_dept_name,
recheck_flag,
recheck_pass_flag,
recheck_at,
recheck_doc_by,
recheck_doc_by_no,
recheck_doc_by_name,
unqual_spc_flag,
speci_type_error_flag,
container_error_flag,
volumn_error_flag,
anticoagulant_flag,
anticoagulant_fail_flag,
hemoculture_flag,
hemoculture_fail_flag,
bld_dept_flag,
publish_at,
memo,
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
bld_donor_flag,
cm_sample_flag,
outsrc_sample_flag
)
SELECT
b.bld_qctag_sample_id AS bld_qctag_sample_id,
b.barcode AS barcode,
b.specimen_id AS specimen_id,
b.specimen_no AS specimen_no,
b.specimen_name AS specimen_name,
b.bld_dispense_id AS bld_dispense_id,
b.person_id AS person_id,
b.recipient_flag AS recipient_flag,
b.encounter_id AS encounter_id,
b.encounter_type_code AS encounter_type_code,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
b.sampled_position_code AS sampled_position_code,
b.sampled_position_name AS sampled_position_name,
b.collect_source AS collect_source,
b.collect_type AS collect_type,
b.sampled_at AS sampled_at,
b.sign_at AS sign_at,
b.exec_at AS exec_at,
b.exec_dept_id AS exec_dept_id,
b.exec_dept_no AS exec_dept_no,
b.exec_dept_name AS exec_dept_name,
b.recheck_flag AS recheck_flag,
b.recheck_pass_flag AS recheck_pass_flag,
b.recheck_at AS recheck_at,
b.recheck_doc_by AS recheck_doc_by,
b.recheck_doc_by_no AS recheck_doc_by_no,
b.recheck_doc_by_name AS recheck_doc_by_name,
b.unqual_spc_flag AS unqual_spc_flag,
b.speci_type_error_flag AS speci_type_error_flag,
b.container_error_flag AS container_error_flag,
b.volumn_error_flag AS volumn_error_flag,
b.anticoagulant_flag AS anticoagulant_flag,
b.anticoagulant_fail_flag AS anticoagulant_fail_flag,
b.hemoculture_flag AS hemoculture_flag,
b.hemoculture_fail_flag AS hemoculture_fail_flag,
b.bld_dept_flag AS bld_dept_flag,
b.publish_at AS publish_at,
b.memo AS memo,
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
b.bld_donor_flag AS bld_donor_flag,
b.cm_sample_flag AS cm_sample_flag,
b.outsrc_sample_flag AS outsrc_sample_flag
FROM tmp.tmp_bld_qctag_sample_01_base b
LEFT JOIN public.value_set enc_type_vs
ON CAST(b.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
;
DELETE 
FROM public.bld_qctag_sample t
USING tmp.tmp_bld_qctag_sample_main m
WHERE
t.bld_qctag_sample_id = m.bld_qctag_sample_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.bld_qctag_sample
(
bld_qctag_sample_id,
barcode,
specimen_id,
specimen_no,
specimen_name,
bld_dispense_id,
person_id,
recipient_flag,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
sampled_position_code,
sampled_position_name,
collect_source,
collect_type,
sampled_at,
sign_at,
exec_at,
exec_dept_id,
exec_dept_no,
exec_dept_name,
recheck_flag,
recheck_pass_flag,
recheck_at,
recheck_doc_by,
recheck_doc_by_no,
recheck_doc_by_name,
unqual_spc_flag,
speci_type_error_flag,
container_error_flag,
volumn_error_flag,
anticoagulant_flag,
anticoagulant_fail_flag,
hemoculture_flag,
hemoculture_fail_flag,
bld_dept_flag,
publish_at,
memo,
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
bld_donor_flag,
cm_sample_flag,
outsrc_sample_flag
)
SELECT
f.bld_qctag_sample_id AS bld_qctag_sample_id,
     -- 输血检验标本管理标签ID
f.barcode AS barcode,
     -- 标本条形码
f.specimen_id AS specimen_id,
     -- 标本种类标识
f.specimen_no AS specimen_no,
     -- 标本种类编码
f.specimen_name AS specimen_name,
     -- 标本种类名称
f.bld_dispense_id AS bld_dispense_id,
     -- 发血单标识
f.person_id AS person_id,
     -- 患者标识
f.recipient_flag AS recipient_flag,
     -- 受血者标志
f.encounter_id AS encounter_id,
     -- 就诊标识
f.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
f.encounter_type_no AS encounter_type_no,
     -- 就诊类型编号
f.encounter_type_name AS encounter_type_name,
     -- 就诊类型名称
f.sampled_position_code AS sampled_position_code,
     -- 采集部位代码
f.sampled_position_name AS sampled_position_name,
     -- 采集部位名称
f.collect_source AS collect_source,
     -- 采集标本来源
f.collect_type AS collect_type,
     -- 采集方式 (检验所用)
f.sampled_at AS sampled_at,
     -- 采样时间
f.sign_at AS sign_at,
     -- 标本签收时间
f.exec_at AS exec_at,
     -- 执行时间
f.exec_dept_id AS exec_dept_id,
     -- 执行科室标识
f.exec_dept_no AS exec_dept_no,
     -- 执行科室编码
f.exec_dept_name AS exec_dept_name,
     -- 执行科室名称
f.recheck_flag AS recheck_flag,
     -- 复检标志
f.recheck_pass_flag AS recheck_pass_flag,
     -- 复检合格标志
f.recheck_at AS recheck_at,
     -- 复检时间
f.recheck_doc_by AS recheck_doc_by,
     -- 复检医生代码
f.recheck_doc_by_no AS recheck_doc_by_no,
     -- 复检医生编码-冗
f.recheck_doc_by_name AS recheck_doc_by_name,
     -- 复检医生名称-冗
f.unqual_spc_flag AS unqual_spc_flag,
     -- 不合格标本标志
f.speci_type_error_flag AS speci_type_error_flag,
     -- 标本类型错误标志
f.container_error_flag AS container_error_flag,
     -- 采集容器错误标志
f.volumn_error_flag AS volumn_error_flag,
     -- 采集量错误标志
f.anticoagulant_flag AS anticoagulant_flag,
     -- 需抗凝标本标志
f.anticoagulant_fail_flag AS anticoagulant_fail_flag,
     -- 抗凝标本凝集标志
f.hemoculture_flag AS hemoculture_flag,
     -- 血培养标志
f.hemoculture_fail_flag AS hemoculture_fail_flag,
     -- 血培养污染标志
f.bld_dept_flag AS bld_dept_flag,
     -- 输血科标志
f.publish_at AS publish_at,
     -- 发布时间
f.memo AS memo,
     -- 备注
f.current_status AS current_status,
     -- 当前状态
f.hospital_area_id AS hospital_area_id,
     -- 院区标识
f.hospital_area_no AS hospital_area_no,
     -- 院区编码
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
f.hospital_soid AS hospital_soid,
     -- 医院SOID
f.sys_soid AS sys_soid,
     -- 系统SOID
f.is_del AS is_del,
     -- 逻辑删除
f.created_at AS created_at,
     -- 创建日期时间
f.modified_at AS modified_at,
     -- 最后修改日期时间
f.sys_data_source AS sys_data_source,
     -- 数据来源标识（区分表内数据来源）
f.is_sync AS is_sync,
     -- 有效性标记（数据同步需求）
f.local_created_at AS local_created_at,
     -- 本地记录创建时间（数据同步需求）
f.local_modified_at AS local_modified_at,
     -- 本地记录修改时间（数据同步需求）
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间（源端主表 lake_modified_at）
f.local_table_created_at AS local_table_created_at,
     -- 本地表更新时间（数据同步需求）
f.bld_donor_flag AS bld_donor_flag,
     -- 供血者标本标志
f.cm_sample_flag AS cm_sample_flag,
     -- 交叉配血标本标志
f.outsrc_sample_flag AS outsrc_sample_flag -- 外送标本标志
FROM tmp.tmp_bld_qctag_sample_final f
;
```

## 子作业 7 (job516162860326840321 - BLD_QCTAG_TRANSFUSION_60_公版)

目标表：PUBLIC.BLD_QCTAG_TRANSFUSION


```sql
-- ============================================================
-- BLD_QCTAG_TRANSFUSION 临床用血专业 HDW 抽取脚本
-- 目标表: public.BLD_QCTAG_TRANSFUSION
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu；本专科固定 ods_wn_lis）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径依据: 01 质量指标核查协作_临床用血ODS_SQL补全.xlsx[临床用血]页 ODS_SQL 列第 8/22/23/25/28/31/32/34 行
-- 口径依据: PL_60422_V24_20240102 数据库结构设计说明（TRANS_SCENE_NO 1 术中输血 2 病区用血 3 ICU 用血 4 急诊用血 5 门诊用血 6 产房或新生儿用血 7 介入手术室用血）
-- 口径依据: 指标清单_V1.2 第 20/23/26/27/29 行（手术患者用血标志、血品分类 全血或红细胞、输血类型 自体）
-- ODS_SQL_MAPPED: bld_tranfusion_id ← xk_provideblood.serialno，基础层限定 sendflag = 20 且 infusion_begtime 非空（已实际输注）
-- ODS_SQL_MAPPED: rbc_component_flag ← xk_bloodbreeddic.detailtypename 或 bloodbreedname 含“红细胞”或“全血”（对齐 ODS_SQL 第 32 行原文，血浆不入本 flag）
-- ODS_SQL_MAPPED: bld_dispense_unit_qty ← 按 ODS_SQL 第 8 行单位归一公式换算标准单位（unit = U 取 amount，其余取 uamount 或 amount 乘以品种 uamount）
-- ODS_SQL_MAPPED: adverse_report_flag、bld_adverse_reaction_flag ← xk_provideblood.adversereactionflag = 1
-- ODS_SQL_MAPPED: self_bld_flag ← xk_bloodinout.selfbloodid 非空（逐次发放级自体标识，替代血制品字典 selfblood）
-- ODS_SQL_MAPPED: surg_level_1..4_flag ← xk_list.surgeryflag = 1 且 operationlevel 命中对应手术级别值域
-- ODS_SQL_MAPPED: encounter_type_code ← xk_list.wardorreg 命中术语 97746 代码，编号与名称统一取 public.value_set
-- ODS_SQL_MAPPED: bld_crossmatching_test_flag ← xk_provideblood.crossconfigtime 或 maincrossresult1..3 非空，不再使用 listtype 判定
-- 机构院区: 主临时表各段关联 public.basedata_organization（is_del = '0' 放 ON），院区维度不可得时按元数据取机构 id。
-- WARN: 机构字典未登记代码时 HOSP_SCOPE_SOID、HOSPITAL_SOID 按模板默认 '1'。本环境 code = '10'（卫宁集团）的 id 同为 '1'，
--       与审核报告 P0-7 存在口径冲突，上线前须补齐机构映射并按覆盖报告附带的丢弃清单对账。
-- WARN: xk_provideblood.listtype = '1'、subsyscode = 'BIS'、xk_list.brlx = '1' 属指标口径范围条件，
--       标签表无对应字段承载，按 ODS_SQL 修改建议由指标配置侧回源过滤。
-- WARN: 输血不良反应上报标志与反应发生标志同源，xk_provideblood 无独立“是否上报”字段，属源模型限制。
-- WARN: 用血量单位归一依赖 xk_bloodinout.uamount 与 xk_bloodbreeddic.uamount，两者在 GA2604 当前无样本，上线前须实测。
-- ============================================================
-- ------------------------------------------------------------
-- 第 1 步：主临时表，只捕获增量 key（发血记录流水 + 目标主键）
-- 参与增量捕获的 ODS 表：xk_provideblood、xk_list、xk_bloodinout、xk_bloodbreeddic
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_transfusion_main;
CREATE TABLE tmp.tmp_bld_qctag_transfusion_main
(
bld_tranfusion_id varchar(64),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
source_serialno numeric,
source_hospitalcode varchar(64)
);
INSERT INTO tmp.tmp_bld_qctag_transfusion_main
(
bld_tranfusion_id,
sys_soid,
hosp_scope_soid,
hospital_soid,
source_serialno,
source_hospitalcode
)
SELECT DISTINCT
CAST(prod.serialno AS VARCHAR(64)) AS bld_tranfusion_id,
'WN_SX'                                                AS sys_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hospital_soid,
prod.serialno                                          AS source_serialno,
prod.hospitalcode                                      AS source_hospitalcode
FROM ods_wn_lis.xk_provideblood prod
LEFT JOIN public.basedata_organization org
ON prod.hospitalcode = org.code
AND org.is_del = '0'
WHERE
prod.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(prod.serialno AS VARCHAR(64)) AS bld_tranfusion_id,
'WN_SX'                                                AS sys_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hospital_soid,
prod.serialno                                          AS source_serialno,
prod.hospitalcode                                      AS source_hospitalcode
FROM ods_wn_lis.xk_provideblood prod
INNER JOIN ods_wn_lis.xk_list xk
ON prod.applyno = xk.applyno
AND prod.hospitalcode = xk.hospitalcode
LEFT JOIN public.basedata_organization org
ON prod.hospitalcode = org.code
AND org.is_del = '0'
WHERE
xk.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(prod.serialno AS VARCHAR(64)) AS bld_tranfusion_id,
'WN_SX'                                                AS sys_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hospital_soid,
prod.serialno                                          AS source_serialno,
prod.hospitalcode                                      AS source_hospitalcode
FROM ods_wn_lis.xk_provideblood prod
INNER JOIN ods_wn_lis.xk_bloodinout inout
ON prod.bloodinoutid = inout.bloodinoutid
LEFT JOIN public.basedata_organization org
ON prod.hospitalcode = org.code
AND org.is_del = '0'
WHERE
inout.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(prod.serialno AS VARCHAR(64)) AS bld_tranfusion_id,
'WN_SX'                                                AS sys_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hospital_soid,
prod.serialno                                          AS source_serialno,
prod.hospitalcode                                      AS source_hospitalcode
FROM ods_wn_lis.xk_provideblood prod
INNER JOIN ods_wn_lis.xk_bloodinout inout
ON prod.bloodinoutid = inout.bloodinoutid
INNER JOIN ods_wn_lis.xk_bloodbreeddic blooddic
ON inout.bloodbreedid = blooddic.bloodbreedid
LEFT JOIN public.basedata_organization org
ON prod.hospitalcode = org.code
AND org.is_del = '0'
WHERE
blooddic.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_bld_qctag_transfusion_1_key ON tmp.tmp_bld_qctag_transfusion_main (bld_tranfusion_id,
     sys_soid,
     hosp_scope_soid);
CREATE INDEX idx_tmp_bld_qctag_transfusion_2_src ON tmp.tmp_bld_qctag_transfusion_main (source_serialno,
     source_hospitalcode);
-- ------------------------------------------------------------
-- 第 2 步：申请单级去重（xk_list 同一申请单多行时逐列取最大值，避免 1:N 放大目标主键）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_transfusion_00_req;
CREATE TABLE tmp.tmp_bld_qctag_transfusion_00_req
(
source_hospitalcode varchar(64),
applyno numeric,
person_id varchar(64),
encounter_id varchar(64),
wardorreg varchar(20),
encounter_type_code varchar(64),
wardname varchar(64),
applydeptname varchar(64),
surgeryflag varchar(10),
operationlevel varchar(20),
serumantibody varchar(255)
);
INSERT INTO tmp.tmp_bld_qctag_transfusion_00_req
(
source_hospitalcode,
applyno,
person_id,
encounter_id,
wardorreg,
encounter_type_code,
wardname,
applydeptname,
surgeryflag,
operationlevel,
serumantibody
)
SELECT
xk.hospitalcode                                        AS source_hospitalcode,
xk.applyno                                             AS applyno,
MAX(xk.patientid) AS person_id,
MAX(xk.cureno) AS encounter_id,
MAX(xk.wardorreg) AS wardorreg,
MAX(
CASE
WHEN xk.wardorreg = '0' 
THEN '138138'
WHEN xk.wardorreg = '1' 
THEN '145235'
WHEN xk.wardorreg = '2' 
THEN '138139'
WHEN xk.wardorreg = '3' 
THEN '138140'
END
) AS encounter_type_code,
MAX(xk.wardname) AS wardname,
MAX(xk.applydeptname) AS applydeptname,
MAX(xk.surgeryflag) AS surgeryflag,
MAX(xk.operationlevel) AS operationlevel,
MAX(xk.serumantibody) AS serumantibody
FROM tmp.tmp_bld_qctag_transfusion_main m
INNER JOIN ods_wn_lis.xk_provideblood prod
ON m.source_serialno = prod.serialno
AND m.source_hospitalcode = prod.hospitalcode
INNER JOIN ods_wn_lis.xk_list xk
ON prod.applyno = xk.applyno
AND prod.hospitalcode = xk.hospitalcode
GROUP BY
xk.hospitalcode,
xk.applyno
;
CREATE INDEX idx_tmp_bld_qctag_transfusion_3_req_key ON tmp.tmp_bld_qctag_transfusion_00_req (source_hospitalcode,
     applyno);
-- ------------------------------------------------------------
-- 第 3 步：业务结果临时表（目标粒度 = 一行一袋血制品发血记录）
-- 承载 39 个目标字段，从主临时表驱动回源取数
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_bld_qctag_transfusion_01_base;
CREATE TABLE tmp.tmp_bld_qctag_transfusion_01_base
(
bld_tranfusion_id varchar(64),
person_id varchar(64),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
component_code varchar(64),
component_no varchar(64),
component_name varchar(128),
bld_dispense_unit_qty numeric,
bld_dispense_ml_vol numeric,
bld_tranfusion_start_at timestamp,
bld_tranfusion_end_at timestamp,
trans_scene_no varchar(64),
trans_scene_name varchar(128),
bld_crossmatching_test_flag varchar(8),
self_bld_flag varchar(8),
bld_adverse_reaction_flag varchar(8),
bld_adverse_reaction_at timestamp,
adverse_report_flag varchar(8),
surg_level_1_flag varchar(8),
surg_level_2_flag varchar(8),
surg_level_3_flag varchar(8),
surg_level_4_flag varchar(8),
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
local_table_created_at varchar(64),
rbc_component_flag varchar(8),
abscr_done_flag varchar(8)
);
INSERT INTO tmp.tmp_bld_qctag_transfusion_01_base
(
bld_tranfusion_id,
person_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
component_code,
component_no,
component_name,
bld_dispense_unit_qty,
bld_dispense_ml_vol,
bld_tranfusion_start_at,
bld_tranfusion_end_at,
trans_scene_no,
trans_scene_name,
bld_crossmatching_test_flag,
self_bld_flag,
bld_adverse_reaction_flag,
bld_adverse_reaction_at,
adverse_report_flag,
surg_level_1_flag,
surg_level_2_flag,
surg_level_3_flag,
surg_level_4_flag,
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
rbc_component_flag,
abscr_done_flag
)
SELECT DISTINCT
CAST(prod.serialno AS VARCHAR(64)) AS bld_tranfusion_id,
     -- 院内用血记录标识-取发血记录流水号
req.person_id                                          AS person_id,
     -- 个人信息标识-取申请单患者标识
req.encounter_id                                       AS encounter_id,
     -- 就诊标识-取申请单就诊号
req.encounter_type_code                                AS encounter_type_code,
     -- 就诊类型代码-术语 97746
enc_type_vs.value_no                                   AS encounter_type_no,
     -- 就诊类型编号-取 public.value_set
enc_type_vs.value_desc                                 AS encounter_type_name,
     -- 就诊类型名称-取 public.value_set
prod.componentcode                                     AS component_code,
     -- 成分码-取发血明细成分码
blooddic.bloodbreedcode                                AS component_no,
     -- 成分码编码-取血制品品种字典标准编码
blooddic.bloodbreedname                                AS component_name,
     -- 成分码名称-取血制品品种字典名称
CASE
WHEN UPPER(TRIM(inout.unit)) = 'U' 
THEN inout.amount
ELSE ROUND(
COALESCE(
NULLIF(inout.uamount,
     0),
inout.amount * COALESCE(NULLIF(blooddic.uamount,
     0),
     CAST(0.005 AS NUMERIC(10,
     4)))
),
4
)
END                                                    AS bld_dispense_unit_qty,
     -- 输血单位量-按 ODS_SQL 单位归一公式换算为标准单位
inout.mlamount                                         AS bld_dispense_ml_vol,
     -- 输血毫升量-取库内毫升量
prod.infusion_begtime                                  AS bld_tranfusion_start_at,
     -- 输血开始时间-取实际输注开始时间
prod.infusion_endtime                                  AS bld_tranfusion_end_at,
     -- 输血结束时间-取实际输注结束时间
CASE
WHEN req.wardorreg = '0' 
THEN '5'
WHEN req.surgeryflag in ('1',
    '是') 
THEN '1'
WHEN req.wardname LIKE '%ICU%' 
THEN '3'
WHEN req.wardorreg = '2' 
THEN '4'
WHEN req.wardname LIKE '%产房%'
OR req.wardname LIKE '%新生儿%' 
THEN '6'
WHEN req.wardname LIKE '%手术室%'
OR req.applydeptname LIKE '%介入%' 
THEN '7'
ELSE '2'
END                                                    AS trans_scene_no,
     -- 输血场景分类编码-元数据 1 术中 2 病区 3 ICU 4 急诊 5 门诊 6 产房或新生儿 7 介入手术室
CASE
WHEN req.wardorreg = '0' 
THEN '门诊用血'
WHEN req.surgeryflag in ('1',
    '是') 
THEN '术中输血'
WHEN req.wardname LIKE '%ICU%' 
THEN 'ICU 用血'
WHEN req.wardorreg = '2' 
THEN '急诊用血'
WHEN req.wardname LIKE '%产房%'
OR req.wardname LIKE '%新生儿%' 
THEN '产房或新生儿用血'
WHEN req.wardname LIKE '%手术室%'
OR req.applydeptname LIKE '%介入%' 
THEN '介入手术室用血'
ELSE '病区用血'
END                                                    AS trans_scene_name,
     -- 输血场景分类说明-与场景编码同一判定分支
CASE
WHEN prod.crossconfigtime IS NOT NULL 
THEN '98175'
WHEN NULLIF(TRIM(prod.maincrossresult1),
     '') IS NOT NULL 
THEN '98175'
WHEN NULLIF(TRIM(prod.maincrossresult2),
     '') IS NOT NULL 
THEN '98175'
WHEN NULLIF(TRIM(prod.maincrossresult3),
     '') IS NOT NULL 
THEN '98175'
ELSE '98176'
END                                                    AS bld_crossmatching_test_flag,
     -- 交叉配血试验标志-98175 是 98176 否
CASE
WHEN inout.selfbloodid IS NOT NULL 
THEN '98175'
ELSE '98176'
END                                                    AS self_bld_flag,
     -- 自体输血标志-98175 是 98176 否，取逐次发放自体血标识
CASE
WHEN prod.adversereactionflag = '1' 
THEN '98175'
ELSE '98176'
END                                                    AS bld_adverse_reaction_flag,
     -- 输血不良反应标志-98175 是 98176 否
prod.adversereactiontime                               AS bld_adverse_reaction_at,
     -- 输血反应时间-取发血记录反应时间
CASE
WHEN prod.adversereactionflag = '1' 
THEN '98175'
ELSE '98176'
END                                                    AS adverse_report_flag,
     -- 不良反应上报标志-98175 是 98176 否，源端与反应标志同源
CASE
WHEN req.surgeryflag in ('1',
    '是')
AND (
req.operationlevel like '%1%' or req.operationlevel like '%一%' or req.operationlevel like '%Ⅰ%'
) 
THEN '98175'
ELSE '98176'
END                                                    AS surg_level_1_flag,
     -- 手术等级1级标志-98175 是 98176 否
CASE
WHEN req.surgeryflag in ('1',
    '是')
AND (
req.operationlevel like '%2%' or req.operationlevel like '%二%' or req.operationlevel like '%Ⅱ%'
) 
THEN '98175'
ELSE '98176'
END                                                    AS surg_level_2_flag,
     -- 手术等级2级标志-98175 是 98176 否
CASE
WHEN req.surgeryflag in ('1',
    '是')
AND (
req.operationlevel like '%3%' or req.operationlevel like '%三%' or req.operationlevel like '%Ⅲ%'
) 
THEN '98175'
ELSE '98176'
END                                                    AS surg_level_3_flag,
     -- 手术等级3级标志-98175 是 98176 否
CASE
WHEN req.surgeryflag in ('1',
    '是')
AND (
req.operationlevel like '%4%' or req.operationlevel like '%四%' or req.operationlevel like '%Ⅳ%'
) 
THEN '98175'
ELSE '98176'
END                                                    AS surg_level_4_flag,
     -- 手术等级4级标志-98175 是 98176 否
'1'                                                    AS current_status,
     -- 当前记录状态-1 启用
m.hosp_scope_soid                                      AS hosp_scope_soid,
     -- 医疗机构SOID-由主临时表透传，保证删除与插入主键一致
m.hospital_soid                                        AS hospital_soid,
     -- 医院SOID-院区维度不可得时取医疗机构标识
m.sys_soid                                             AS sys_soid,
     -- 系统SOID
CAST(COALESCE(prod.lake_del_flag,
     0) AS SMALLINT) AS is_del,
     -- 逻辑删除-下传源端删除标志
NOW() AS created_at,
     -- 创建日期时间
NOW() AS modified_at,
     -- 最后修改日期时间
CAST('WN_SX' AS VARCHAR(32)) AS sys_data_source,
     -- 数据来源标识
CAST('0' AS VARCHAR(8)) AS is_sync,
     -- 有效性标记-数据同步需求
NOW() AS local_created_at,
     -- 本地记录创建时间
NOW() AS local_modified_at,
     -- 本地记录修改时间
CAST(prod.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
     -- 原表记录更新时间-取源端主表 lake_modified_at
CAST(NOW() AS VARCHAR(64)) AS local_table_created_at,
     -- 本地记录更新时间
CASE
WHEN COALESCE(blooddic.detailtypename,
     '') LIKE '%全血%' 
THEN '98175'
WHEN COALESCE(blooddic.bloodbreedname,
     '') LIKE '%全血%' 
THEN '98175'
WHEN COALESCE(blooddic.detailtypename,
     '') LIKE '%红细胞%' 
THEN '98175'
WHEN COALESCE(blooddic.bloodbreedname,
     '') LIKE '%红细胞%' 
THEN '98175'
ELSE '98176'
END                                                    AS rbc_component_flag,
     -- 红细胞类成分标志-血品分类含全血或红细胞
CASE
WHEN COALESCE(TRIM(req.serumantibody),
     '') <> ''
AND TRIM(req.serumantibody) NOT IN ('未查',
     '未做',
     '未检',
     '未检测',
     '-',
     '/') 
THEN '98175'
ELSE '98176'
END                                                    AS abscr_done_flag -- 输血前抗体筛检完成标志-98175 是 98176 否，占位值清单待实测
FROM tmp.tmp_bld_qctag_transfusion_main m
INNER JOIN ods_wn_lis.xk_provideblood prod
ON m.source_serialno = prod.serialno
AND m.source_hospitalcode = prod.hospitalcode
INNER JOIN ods_wn_lis.xk_bloodinout inout
ON prod.bloodinoutid = inout.bloodinoutid
LEFT JOIN tmp.tmp_bld_qctag_transfusion_00_req req
ON prod.applyno = req.applyno
AND prod.hospitalcode = req.source_hospitalcode
LEFT JOIN ods_wn_lis.xk_bloodbreeddic blooddic
ON inout.bloodbreedid = blooddic.bloodbreedid
LEFT JOIN public.value_set enc_type_vs
ON CAST(req.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
prod.infusion_begtime IS NOT NULL
AND prod.sendflag = 20
;
CREATE INDEX idx_tmp_bld_qctag_transfusion_4_base_key ON tmp.tmp_bld_qctag_transfusion_01_base (bld_tranfusion_id,
     sys_soid,
     hosp_scope_soid);
-- ------------------------------------------------------------
-- 第 4 步：按主临时表增量 key 删除历史行，再从业务结果临时表插入
-- ------------------------------------------------------------
DELETE 
FROM public.BLD_QCTAG_TRANSFUSION t
USING tmp.tmp_bld_qctag_transfusion_main m
WHERE
t.bld_tranfusion_id = m.bld_tranfusion_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.BLD_QCTAG_TRANSFUSION
(
bld_tranfusion_id,
person_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
component_code,
component_no,
component_name,
bld_dispense_unit_qty,
bld_dispense_ml_vol,
bld_tranfusion_start_at,
bld_tranfusion_end_at,
trans_scene_no,
trans_scene_name,
bld_crossmatching_test_flag,
self_bld_flag,
bld_adverse_reaction_flag,
bld_adverse_reaction_at,
adverse_report_flag,
surg_level_1_flag,
surg_level_2_flag,
surg_level_3_flag,
surg_level_4_flag,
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
rbc_component_flag,
abscr_done_flag
)
SELECT
f.bld_tranfusion_id                                    AS bld_tranfusion_id,
     -- 院内用血记录标识
f.person_id                                            AS person_id,
     -- 个人信息标识
f.encounter_id                                         AS encounter_id,
     -- 就诊标识
f.encounter_type_code                                  AS encounter_type_code,
     -- 就诊类型代码
f.encounter_type_no                                    AS encounter_type_no,
     -- 就诊类型编号
f.encounter_type_name                                  AS encounter_type_name,
     -- 就诊类型名称
f.component_code                                       AS component_code,
     -- 成分码
f.component_no                                         AS component_no,
     -- 成分码编码
f.component_name                                       AS component_name,
     -- 成分码名称
f.bld_dispense_unit_qty                                AS bld_dispense_unit_qty,
     -- 输血单位量
f.bld_dispense_ml_vol                                  AS bld_dispense_ml_vol,
     -- 输血毫升量
f.bld_tranfusion_start_at                              AS bld_tranfusion_start_at,
     -- 输血开始时间
f.bld_tranfusion_end_at                                AS bld_tranfusion_end_at,
     -- 输血结束时间
f.trans_scene_no                                       AS trans_scene_no,
     -- 输血场景分类编码
f.trans_scene_name                                     AS trans_scene_name,
     -- 输血场景分类说明
f.bld_crossmatching_test_flag                          AS bld_crossmatching_test_flag,
     -- 交叉配血试验标志
f.self_bld_flag                                        AS self_bld_flag,
     -- 自体输血标志
f.bld_adverse_reaction_flag                            AS bld_adverse_reaction_flag,
     -- 输血不良反应标志
f.bld_adverse_reaction_at                              AS bld_adverse_reaction_at,
     -- 输血反应时间
f.adverse_report_flag                                  AS adverse_report_flag,
     -- 不良反应上报标志
f.surg_level_1_flag                                    AS surg_level_1_flag,
     -- 手术等级1级标志
f.surg_level_2_flag                                    AS surg_level_2_flag,
     -- 手术等级2级标志
f.surg_level_3_flag                                    AS surg_level_3_flag,
     -- 手术等级3级标志
f.surg_level_4_flag                                    AS surg_level_4_flag,
     -- 手术等级4级标志
f.current_status                                       AS current_status,
     -- 当前记录状态
f.hosp_scope_soid                                      AS hosp_scope_soid,
     -- 医疗机构SOID
f.hospital_soid                                        AS hospital_soid,
     -- 医院SOID
f.sys_soid                                             AS sys_soid,
     -- 系统SOID
f.is_del                                               AS is_del,
     -- 逻辑删除
f.created_at                                           AS created_at,
     -- 创建日期时间
f.modified_at                                          AS modified_at,
     -- 最后修改日期时间
f.sys_data_source                                      AS sys_data_source,
     -- 数据来源标识
f.is_sync                                              AS is_sync,
     -- 有效性标记
f.local_created_at                                     AS local_created_at,
     -- 本地记录创建时间
f.local_modified_at                                    AS local_modified_at,
     -- 本地记录修改时间
f.source_table_created_at                              AS source_table_created_at,
     -- 原表记录更新时间
f.local_table_created_at                               AS local_table_created_at,
     -- 本地记录更新时间
f.rbc_component_flag                                   AS rbc_component_flag,
     -- 红细胞类成分标志
f.abscr_done_flag                                      AS abscr_done_flag -- 输血前抗体筛检完成标志
FROM tmp.tmp_bld_qctag_transfusion_01_base f
;
```

