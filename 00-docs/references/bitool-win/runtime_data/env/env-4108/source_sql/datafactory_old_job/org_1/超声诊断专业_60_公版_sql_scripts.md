# 作业: 超声诊断专业_60_公版 - SQL脚本

共 5 个子作业

## 子作业 1 (job530353506308096 - DICT_EXAM_INST_60)

目标表：PUBLIC.DICT_EXAM_INST


```sql
-- ============================================================
-- DICT_EXAM_INST 医技检查超声质控专业 HDW 抽取脚本
-- 目标表: public.DICT_EXAM_INST
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_ris）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: 41 PL_60408-超声检查质量 模型「B、字典表 1. DICT_EXAM_INST（字典-检查仪器）」，需求 206938 为其新增
--           DEPT_ID/DEPT_NO/DEPT_NAME、DEVICE_TYPE_NO/DEVICE_TYPE_NAME、INSPECTION_DATE、NEXT_INSPECTION_DATE、USE_STATUS_NO
-- 目标契约: HOSPITAL_HDW_GA2604 public.dict_exam_inst，现场 27 字段（serial_no 为自增序列），
--           主键 exam_inst_id + sys_soid + hospital_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 本次重生成说明（按通用 ETL 抽取模板规则重构，替换旧 ods_win60.EXAM_* 三表口径）:
-- 1. 源表改为现场实际存在的 ods_wn_ris.exam_equipment、ods_wn_ris.exam_category_equipment、
--    ods_wn_ris.exam_category。GA2604 下 ods_win60 无 EXAM_* 表族（to_regclass 返回空），
--    旧脚本引用该表族必然报 UndefinedTable。
-- 2. 装载范围固定为超声仪器：exam_equipment.system_source_no = 'UIS'，与同主题 REQ、RPT、EQU
--    标签脚本的 UIS 圈定一致，也与 5X 同名作业按 RIS_CS 子系统圈定超声的口径一致。
-- 3. 主键口径：exam_inst_id 取 exam_equipment_id 文本，sys_soid 固定 'WIN60'，
--    hospital_soid 取 public.basedata_organization.id（源 hospital_soid 与 org.code 等值，
--    并按 org.is_del = '0' 过滤启用机构）。
-- 4. 设备类型：本表只装 UIS 仪器，DEVICE_TYPE_NO 固定 '03'、DEVICE_TYPE_NAME 固定 '超声成像'，
--    取值来自目标表元数据值域 03:超声成像，且与旧 60 脚本 UIS 映射 '03'、5X 同名作业 RIS_CS
--    映射 '03' 一致。
-- 5. 管理科室：沿用旧 60 脚本的字段来源 exam_category.exec_dept_id/no/name，经
--    exam_category_equipment 关联。同一仪器命中多个不同管理科室时不写入科室三字段，
--    避免以任一科室冒充设备管理科室。
-- 6. 增量：主临时表按参与表分三段捕获（equipment 主段、category_equipment 段、category 段），
--    每段不超过 4 张 ODS 表。源端逻辑删除的仪器仍进入主键集合，先删目标旧行、再由业务层
--    is_del 过滤决定不写回，修复旧脚本 
WHERE is_del = 0 使已删除仪器残留目标表的问题。
-- ============================================================
-- UNMAPPED_FIELDS：PINYIN、WUBI、INSPECTION_DATE、NEXT_INSPECTION_DATE、USE_STATUS_NO。
-- PINYIN 拼音、WUBI 五笔：ODS 仪器台账无拼音与五笔字段，旧脚本写空，本脚本不写入目标列。
-- INSPECTION_DATE 质检日期、NEXT_INSPECTION_DATE 下次质检日期：仪器台账无质检日期字段，
--   旧脚本写 2026-01-01 与 2099-01-01 属编造数据，本脚本不写入，缺口见覆盖说明。
-- USE_STATUS_NO 设备状态：exam_equipment 无设备状态字段，旧脚本固定 '1'，本脚本不写入。
-- ============================================================
-- SOURCE_GAP 与口径说明：
-- 1. 现场 ods_wn_ris.exam_equipment、exam_category、exam_category_equipment 均为 0 行，
--    脚本可正常执行但结果为空，属 ODS 数据面缺口，不是脚本逻辑问题。
-- 2. exam_equipment.hospital_soid 现场取值 991827、992152，其中 992152 未登记在
--    public.basedata_organization，而 HOSPITAL_SOID 是目标表主键组成，未登记启用机构的
--    仪器不进入本表，缺口见覆盖说明第 5 节。
-- 3. 科室来源为“检查类别执行科室”，与目标字段“管理科室”的语义差异见覆盖说明第 5 节。
-- 4. 目标 HOSPITAL_SOID 字段类型为 varchar，源 hospital_soid 为 numeric，
--    主临时表统一物化为文本后由下游临时表透传。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_dict_exam_inst_main;
CREATE TABLE tmp.tmp_dict_exam_inst_main
(
exam_inst_id varchar(64),
exam_equipment_id numeric,
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_dict_exam_inst_main
(
exam_inst_id,
exam_equipment_id,
hospital_soid,
hosp_scope_soid,
sys_soid
)
SELECT DISTINCT
CAST(a.exam_equipment_id AS varchar(64)) AS exam_inst_id,
a.exam_equipment_id AS exam_equipment_id,
CAST(org.id AS varchar(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
'WN_USS' AS sys_soid
FROM ods_wn_ris.exam_equipment a
INNER JOIN public.basedata_organization org
ON CAST(a.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
a.system_source_no = 'UIS'
AND a.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(a.exam_equipment_id AS varchar(64)) AS exam_inst_id,
a.exam_equipment_id AS exam_equipment_id,
CAST(org.id AS varchar(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
'WN_USS' AS sys_soid
FROM ods_wn_ris.exam_equipment a
INNER JOIN ods_wn_ris.exam_category_equipment e
ON a.exam_equipment_id = e.exam_equipment_id
INNER JOIN public.basedata_organization org
ON CAST(a.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
a.system_source_no = 'UIS'
AND e.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(a.exam_equipment_id AS varchar(64)) AS exam_inst_id,
a.exam_equipment_id AS exam_equipment_id,
CAST(org.id AS varchar(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
'WN_USS' AS sys_soid
FROM ods_wn_ris.exam_category c
INNER JOIN ods_wn_ris.exam_category_equipment e
ON c.exam_category_id = e.exam_category_id
INNER JOIN ods_wn_ris.exam_equipment a
ON e.exam_equipment_id = a.exam_equipment_id
INNER JOIN public.basedata_organization org
ON CAST(a.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
a.system_source_no = 'UIS'
AND c.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_dict_exam_inst_main_key
ON tmp.tmp_dict_exam_inst_main
(
exam_inst_id,
sys_soid,
hospital_soid
);
CREATE INDEX idx_tmp_dict_exam_inst_main_equipment
ON tmp.tmp_dict_exam_inst_main
(
exam_equipment_id
);
DROP TABLE IF EXISTS tmp.tmp_dict_exam_inst_01_base;
CREATE TABLE tmp.tmp_dict_exam_inst_01_base
(
exam_inst_id varchar(64),
exam_inst_no varchar(64),
exam_inst_name varchar(128),
device_type_no varchar(32),
device_type_name varchar(64),
current_status varchar(64),
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_dict_exam_inst_01_base
(
exam_inst_id,
exam_inst_no,
exam_inst_name,
device_type_no,
device_type_name,
current_status,
hospital_soid,
hosp_scope_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at
)
SELECT
m.exam_inst_id AS exam_inst_id,
CAST(a.exam_equipment_id AS varchar(64)) AS exam_inst_no,
a.equipment_name AS exam_inst_name,
'03' AS device_type_no,
'超声成像' AS device_type_name,
'1' AS current_status,
m.hospital_soid AS hospital_soid,
m.hosp_scope_soid AS hosp_scope_soid,
m.sys_soid AS sys_soid,
CAST(a.is_del AS smallint) AS is_del,
a.created_at AS created_at,
a.modified_at AS modified_at,
CAST(a.lake_modified_at AS varchar(64)) AS source_table_created_at
FROM tmp.tmp_dict_exam_inst_main m
INNER JOIN ods_wn_ris.exam_equipment a
ON m.exam_equipment_id = a.exam_equipment_id
WHERE
a.system_source_no = 'UIS'
AND a.is_del = 0
;
CREATE INDEX idx_tmp_dict_exam_inst_01_key
ON tmp.tmp_dict_exam_inst_01_base
(
exam_inst_id
);
DROP TABLE IF EXISTS tmp.tmp_dict_exam_inst_02_dept;
CREATE TABLE tmp.tmp_dict_exam_inst_02_dept
(
exam_inst_id varchar(64),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64)
);
INSERT INTO tmp.tmp_dict_exam_inst_02_dept
(
exam_inst_id,
dept_id,
dept_no,
dept_name
)
SELECT DISTINCT
m.exam_inst_id AS exam_inst_id,
CAST(c.exec_dept_id AS varchar(64)) AS dept_id,
CAST(c.exec_dept_no AS varchar(32)) AS dept_no,
CAST(c.exec_dept_name AS varchar(64)) AS dept_name
FROM tmp.tmp_dict_exam_inst_main m
INNER JOIN ods_wn_ris.exam_category_equipment e
ON m.exam_equipment_id = e.exam_equipment_id
INNER JOIN ods_wn_ris.exam_category c
ON e.exam_category_id = c.exam_category_id
WHERE
e.is_del = 0
AND c.is_del = 0
AND c.exec_dept_id IS NOT NULL
;
CREATE INDEX idx_tmp_dict_exam_inst_02_key
ON tmp.tmp_dict_exam_inst_02_dept
(
exam_inst_id
);
DROP TABLE IF EXISTS tmp.tmp_dict_exam_inst_03_dept_uniq;
CREATE TABLE tmp.tmp_dict_exam_inst_03_dept_uniq
(
exam_inst_id varchar(64),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64)
);
INSERT INTO tmp.tmp_dict_exam_inst_03_dept_uniq
(
exam_inst_id,
dept_id,
dept_no,
dept_name
)
SELECT
d.exam_inst_id AS exam_inst_id,
CAST(MIN(d.dept_id) AS varchar(64)) AS dept_id,
CAST(MIN(d.dept_no) AS varchar(32)) AS dept_no,
CAST(MIN(d.dept_name) AS varchar(64)) AS dept_name
FROM tmp.tmp_dict_exam_inst_02_dept d
GROUP BY
d.exam_inst_id
HAVING
COUNT(DISTINCT d.dept_id) = 1
;
CREATE INDEX idx_tmp_dict_exam_inst_03_key
ON tmp.tmp_dict_exam_inst_03_dept_uniq
(
exam_inst_id
);
DROP TABLE IF EXISTS tmp.tmp_dict_exam_inst_final;
CREATE TABLE tmp.tmp_dict_exam_inst_final
(
exam_inst_id varchar(64),
exam_inst_no varchar(64),
exam_inst_name varchar(128),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
device_type_no varchar(32),
device_type_name varchar(64),
current_status varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
hosp_scope_soid varchar(64),
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_dict_exam_inst_final
(
exam_inst_id,
exam_inst_no,
exam_inst_name,
dept_id,
dept_no,
dept_name,
device_type_no,
device_type_name,
current_status,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
hosp_scope_soid,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
b.exam_inst_id AS exam_inst_id,
b.exam_inst_no AS exam_inst_no,
b.exam_inst_name AS exam_inst_name,
d.dept_id AS dept_id,
d.dept_no AS dept_no,
d.dept_name AS dept_name,
b.device_type_no AS device_type_no,
b.device_type_name AS device_type_name,
b.current_status AS current_status,
b.hospital_soid AS hospital_soid,
b.sys_soid AS sys_soid,
b.is_del AS is_del,
b.created_at AS created_at,
b.modified_at AS modified_at,
b.hosp_scope_soid AS hosp_scope_soid,
'EXAM_EQUIPMENT' AS sys_data_source,
'0' AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
b.source_table_created_at AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar(64)) AS local_table_created_at
FROM tmp.tmp_dict_exam_inst_01_base b
LEFT JOIN tmp.tmp_dict_exam_inst_03_dept_uniq d
ON b.exam_inst_id = d.exam_inst_id
;
CREATE INDEX idx_tmp_dict_exam_inst_final_key
ON tmp.tmp_dict_exam_inst_final
(
exam_inst_id,
sys_soid,
hospital_soid
);
DELETE 
FROM public.DICT_EXAM_INST t
USING tmp.tmp_dict_exam_inst_main m
WHERE
t.exam_inst_id = m.exam_inst_id
AND t.sys_soid = m.sys_soid
AND t.hospital_soid = m.hospital_soid
;
INSERT INTO public.DICT_EXAM_INST
(
exam_inst_id,
exam_inst_no,
exam_inst_name,
dept_id,
dept_no,
dept_name,
device_type_no,
device_type_name,
current_status,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
hosp_scope_soid,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
f.exam_inst_id AS exam_inst_id,
     -- 检查仪器ID，取 exam_equipment_id 文本
f.exam_inst_no AS exam_inst_no,
     -- 检查仪器编码，沿用旧 60 脚本口径取设备标识
f.exam_inst_name AS exam_inst_name,
     -- 检查仪器名称，取仪器台账名称
f.dept_id AS dept_id,
     -- 管理科室标识，取检查类别执行科室，多科室冲突时不写入
f.dept_no AS dept_no,
     -- 管理科室编码，取检查类别执行科室编码
f.dept_name AS dept_name,
     -- 管理科室名称，取检查类别执行科室名称
f.device_type_no AS device_type_no,
     -- 设备类型编码，03 表示超声成像
f.device_type_name AS device_type_name,
     -- 设备类型名称，超声成像
f.current_status AS current_status,
     -- 当前记录状态，1 表示启用
f.hospital_soid AS hospital_soid,
     -- 医院SOID，取机构字典 id
f.sys_soid AS sys_soid,
     -- 系统SOID，固定 WIN60
f.is_del AS is_del,
     -- 逻辑删除，取仪器台账删除标志
f.created_at AS created_at,
     -- 源创建日期时间
f.modified_at AS modified_at,
     -- 源修改日期时间
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID，取机构字典 id
f.sys_data_source AS sys_data_source,
     -- 系统数据来源，标识来自仪器台账
f.is_sync AS is_sync,
     -- 是否同步，控制字段
f.local_created_at AS local_created_at,
     -- 本地创建时间
f.local_modified_at AS local_modified_at,
     -- 本地修改时间
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间，取仪器台账 lake_modified_at
f.local_table_created_at AS local_table_created_at -- 本地表创建时间
FROM tmp.tmp_dict_exam_inst_final f
;
DROP TABLE IF EXISTS tmp.tmp_dict_exam_inst_final;
DROP TABLE IF EXISTS tmp.tmp_dict_exam_inst_03_dept_uniq;
DROP TABLE IF EXISTS tmp.tmp_dict_exam_inst_02_dept;
DROP TABLE IF EXISTS tmp.tmp_dict_exam_inst_01_base;
DROP TABLE IF EXISTS tmp.tmp_dict_exam_inst_main;
```

## 子作业 2 (job515838787864487938 - MEDTECH_RIS_QCTAG_EQU_USS_60_公版)

目标表：PUBLIC.MEDTECH_RIS_QCTAG_EQU_USS


```sql
-- ============================================================
-- MEDTECH_RIS_QCTAG_EQU_USS 超声诊断专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_RIS_QCTAG_EQU_USS（检查质量标签表_超声设备统计）
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_ris）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；本表无 flag 字段，台数计数按 NUMERIC(9,
    2) 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_超声诊断ODS_SQL补全.xlsx 超声诊断!S10 与 S11（ODS_SQL 列），复合比率指标见 S9
-- 目标契约: HOSPITAL_HDW_GA2604 public.medtech_ris_qctag_equ_uss，现场 26 字段，主键 report_detail_id + stat_date_at + hosp_scope_soid + sys_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 本次重生成（按通用 ETL 抽取模板规则重构，替换旧 ods_win60.exam_* 口径）:
-- 1. 来源严格取 ODS_SQL 列指定的 ods_wn_ris.exam_equipment、ods_wn_ris.exam_task、ods_wn_ris.exam_report，
--    并逐表在 GA2604 现场 information_schema 核验列名、类型与增量列。
-- 2. 事实粒度: 一行 = 一个院区在一个统计日的超声仪器台数统计，台数由设备明细聚合得到。
-- 3. 主临时表按参与源表分段 
UNION，每段 ODS 源表不超过 4 张，全部从仪器台账取院区 key。
-- 4. 下游业务临时表全部从主临时表驱动，无派生表子查询，无公共表表达式，无通配字段。
-- 5. 机构字段: RIS 源只提供机构代码 hospital_soid，按 public.basedata_organization 映射。
-- ============================================================
-- 指标口径实现（超声诊断!ODS_SQL S10、S11）:
-- TOT_USS_EQU_INUSE   EQP_EMM_RCD_EQP_CNT_USX 本机构在用超声仪器总数
--                     取 ods_wn_ris.exam_equipment 中 is_del = 0 且 system_source_no = 'UIS' 的超声仪器，每台计 1
--                     ODS_SQL 口径: 
WHERE IS_DEL=0 
AND SYSTEM_SOURCE_NO='UIS' 
AND HOSPITAL_SOID=@hospcode
-- TOT_USS_EQU_QCDONE  EQP_EMM_RCD_EQP_CNT_USX_QCHK 完成质检超声仪器数
--                     同一台超声仪器在统计年度内存在已审核超声报告即记 1 台，报告侧条件与 ODS_SQL 完全一致:
--                     exam_task.is_del = 0、exam_task.exam_task_status >= 50、
--                     exam_task.encounter_type_no IN ('138138',
    '138139',
    '145235')、exam_report.is_del = 0，
--                     且 exam_task 与仪器台账的 system_source_no、hospital_soid、exam_equipment_id 三者对齐
-- RATE_EQP_EMM_RCD_EQP_CNT_USX_QCHK 超声仪器质检率为复合指标，由下游按
-- SUM(TOT_USS_EQU_QCDONE) / SUM(TOT_USS_EQU_INUSE) 汇总计算，本表不输出比率字段。
-- ============================================================
-- STAT_GRAIN_DECISION: 目标表 REPORT_DETAIL_ID 允许按科室与院区合成，指标清单的分析维度为“院区；设备类型”，
-- 且 ODS_SQL 分子分母都是机构级设备台数、不带科室分组，因此本脚本按“院区 + 统计日”一行输出，
-- REPORT_DETAIL_ID 固定为 'USS_EQU_' 拼接源机构代码 hospital_soid，STAT_DATE_AT 取当日 YYYYMMDD。
-- ============================================================
-- STAT_PERIOD_DECISION: ODS_SQL 中 @BeginTime=2026-01-01、@EndTime=2026-12-31 是统计期参数落地常量，
-- 指标口径为“单位时间内”的年度质检，且本表是当日快照统计，因此年度窗口按
-- DATE_TRUNC('year',
     CURRENT_DATE) 至次年初动态计算，2026 年运行结果与 ODS_SQL 口径一致，跨年度不冻结。
-- 如需固定年度，只需替换 review_at 的两处年度边界表达式。
-- ============================================================
-- HOSP_PARAM_DECISION: ODS_SQL 的 @hospcode='992152' 是机构参数落地值，本脚本不写死机构常量，
-- 改为 exam_equipment.hospital_soid 关联 public.basedata_organization 生成机构与院区字段，
-- 字典取不到时 HOSP_SCOPE_SOID 回退 '1'，与通用模板机构规则一致。
-- ============================================================
-- INCREMENT_DECISION: 参与取数的三张 ODS 业务表均纳入主临时表增量水位。
-- exam_equipment 变化影响在用台数，exam_task 与 exam_report 变化影响质检完成台数，
-- 因此按三张表分段捕获院区 key，任一表增量都会重算对应院区的整批台数。
-- public.basedata_organization 为公共机构字典，不纳入增量水位。
-- ============================================================
-- UNMAPPED_FIELDS: DEPT_ID、DEPT_NO、DEPT_NAME。
-- ODS_SQL 指定的 ods_wn_ris.exam_equipment 只有仪器台账字段，没有管理科室字段（该科室口径原属 DICT_EXAM_INST 字典），
-- 现场 ods_wn_ris.dept.deptno 与 exam_task.exec_dept_no 全部不匹配，
-- public.dict_dept 的科室标识与 exam_task.exec_dept_id 不在同一标识空间，
-- ods_win60.organization 与 public.dict_exam_inst 均为空表，
-- 无法取得可复核的管理科室来源，按显式类型空值输出且不以检查执行科室冒充管理科室，缺口见覆盖说明。
-- ============================================================
-- SOURCE_GAP:
-- 1. 现场 ods_wn_ris.exam_equipment 当前为 0 行，脚本可正常执行但结果为空，属数据面缺口。
-- 2. 标签需求列的“年度质检合格标志”原始口径为设备管理系统本年度质检结果=合格，
--    ODS_SQL 列以“本年度存在已审核超声报告”作为质检完成的替代口径，本脚本按要求以 ODS_SQL 列为准。
-- 3. ods_wn_ris 现场另有 exam_qc_record（检查质控记录），未在 ODS_SQL 中出现，
--    本脚本不替换来源，仅作为后续质检口径升级的候选证据。
-- 4. references/ods-schema-routing.json 仍把 EXAM_EQUIPMENT、EXAM_TASK、EXAM_REPORT 登记在 ods_win60，
--    现场 HOSPITAL_HDW_GA2604 经 to_regclass 核验三张表只存在于 ods_wn_ris，ods_win60 同名表不存在，
--    故本脚本按现场写 ods_wn_ris，静态校验使用 --source-schema-override ods_wn_ris，
--    并在本文件上跳过 apply_source_schema_routing.py 以免被改回不存在的 ods_win60 表。
-- 5. ODS_SQL 未对 exam_equipment 增加 visible_flag、lake_del_flag 过滤，本脚本保持同一口径，仅使用 is_del = 0。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_equ_uss_main;
CREATE TABLE tmp.tmp_medtech_ris_qctag_equ_uss_main
(
report_detail_id varchar(64),
stat_date_at varchar(8),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
hospital_soid numeric,
hospital_soid_text varchar(64)
);
INSERT INTO tmp.tmp_medtech_ris_qctag_equ_uss_main
(
report_detail_id,
stat_date_at,
hosp_scope_soid,
sys_soid,
hospital_soid,
hospital_soid_text
)
SELECT DISTINCT
CAST('USS_EQU_' || CAST(eq.hospital_soid AS VARCHAR(64)) AS VARCHAR(64)) AS report_detail_id,
-- 报告明细标识，院区维度合成
TO_CHAR(CURRENT_DATE,
     'YYYYMMDD') AS stat_date_at,
-- 报告统计日期，当日 YYYYMMDD
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
-- 医疗机构SOID，机构字典 id，取不到回退 1
'WN_USS' AS sys_soid,
-- 系统SOID，与现场超声标签表同族口径
eq.hospital_soid AS hospital_soid,
-- 源机构代码，保留为下游回连键
CAST(eq.hospital_soid AS VARCHAR(64)) AS hospital_soid_text
-- 源机构代码文本，用于院区字段输出
FROM ods_wn_ris.exam_equipment eq
LEFT JOIN public.basedata_organization org
ON CAST(eq.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
eq.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST('USS_EQU_' || CAST(eq.hospital_soid AS VARCHAR(64)) AS VARCHAR(64)) AS report_detail_id,
-- 报告明细标识，院区维度合成
TO_CHAR(CURRENT_DATE,
     'YYYYMMDD') AS stat_date_at,
-- 报告统计日期，当日 YYYYMMDD
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
-- 医疗机构SOID，机构字典 id，取不到回退 1
'WN_USS' AS sys_soid,
-- 系统SOID，与现场超声标签表同族口径
eq.hospital_soid AS hospital_soid,
-- 源机构代码，保留为下游回连键
CAST(eq.hospital_soid AS VARCHAR(64)) AS hospital_soid_text
-- 源机构代码文本，用于院区字段输出
FROM ods_wn_ris.exam_equipment eq
INNER JOIN ods_wn_ris.exam_task et
ON et.exam_equipment_id = eq.exam_equipment_id
LEFT JOIN public.basedata_organization org
ON CAST(eq.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
et.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST('USS_EQU_' || CAST(eq.hospital_soid AS VARCHAR(64)) AS VARCHAR(64)) AS report_detail_id,
-- 报告明细标识，院区维度合成
TO_CHAR(CURRENT_DATE,
     'YYYYMMDD') AS stat_date_at,
-- 报告统计日期，当日 YYYYMMDD
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
-- 医疗机构SOID，机构字典 id，取不到回退 1
'WN_USS' AS sys_soid,
-- 系统SOID，与现场超声标签表同族口径
eq.hospital_soid AS hospital_soid,
-- 源机构代码，保留为下游回连键
CAST(eq.hospital_soid AS VARCHAR(64)) AS hospital_soid_text
-- 源机构代码文本，用于院区字段输出
FROM ods_wn_ris.exam_equipment eq
INNER JOIN ods_wn_ris.exam_task et
ON et.exam_equipment_id = eq.exam_equipment_id
INNER JOIN ods_wn_ris.exam_report r
ON r.exam_task_id = et.exam_task_id
LEFT JOIN public.basedata_organization org
ON CAST(eq.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_medtech_ris_qctag_equ_uss_main_key
ON tmp.tmp_medtech_ris_qctag_equ_uss_main
(
report_detail_id,
stat_date_at,
hosp_scope_soid,
sys_soid
);
CREATE INDEX idx_tmp_medtech_ris_qctag_equ_uss_main_hosp
ON tmp.tmp_medtech_ris_qctag_equ_uss_main
(
hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_equ_uss_01_equ;
CREATE TABLE tmp.tmp_medtech_ris_qctag_equ_uss_01_equ
(
report_detail_id varchar(64),
stat_date_at varchar(8),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
hospital_soid_text varchar(64),
exam_equipment_id numeric,
inuse_qty numeric(9,
    2),
equipment_lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_ris_qctag_equ_uss_01_equ
(
report_detail_id,
stat_date_at,
hosp_scope_soid,
sys_soid,
hospital_soid_text,
exam_equipment_id,
inuse_qty,
equipment_lake_modified_at
)
SELECT
m.report_detail_id AS report_detail_id,
-- 报告明细标识，透传主临时表
m.stat_date_at AS stat_date_at,
-- 报告统计日期，透传主临时表
m.hosp_scope_soid AS hosp_scope_soid,
-- 医疗机构SOID，透传主临时表
m.sys_soid AS sys_soid,
-- 系统SOID，透传主临时表
m.hospital_soid_text AS hospital_soid_text,
-- 源机构代码文本，透传主临时表
eq.exam_equipment_id AS exam_equipment_id,
-- 检查仪器标识，台账主键
CAST(1 AS NUMERIC(9,
    2)) AS inuse_qty,
-- 在用台数计数，一台超声仪器计 1
eq.lake_modified_at AS equipment_lake_modified_at
-- 仪器台账更新时间，用于源表更新时间字段
FROM tmp.tmp_medtech_ris_qctag_equ_uss_main m
INNER JOIN ods_wn_ris.exam_equipment eq
ON m.hospital_soid = eq.hospital_soid
WHERE
eq.is_del = 0
AND eq.system_source_no = 'UIS'
;
CREATE INDEX idx_tmp_medtech_ris_qctag_equ_uss_01_equ_key
ON tmp.tmp_medtech_ris_qctag_equ_uss_01_equ
(
report_detail_id,
stat_date_at,
hosp_scope_soid,
sys_soid
);
CREATE INDEX idx_tmp_medtech_ris_qctag_equ_uss_01_equ_inst
ON tmp.tmp_medtech_ris_qctag_equ_uss_01_equ
(
report_detail_id,
exam_equipment_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_equ_uss_02_qc;
CREATE TABLE tmp.tmp_medtech_ris_qctag_equ_uss_02_qc
(
report_detail_id varchar(64),
stat_date_at varchar(8),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
exam_equipment_id numeric,
qc_done_qty numeric(9,
    2)
);
INSERT INTO tmp.tmp_medtech_ris_qctag_equ_uss_02_qc
(
report_detail_id,
stat_date_at,
hosp_scope_soid,
sys_soid,
exam_equipment_id,
qc_done_qty
)
SELECT
m.report_detail_id AS report_detail_id,
-- 报告明细标识，透传主临时表
m.stat_date_at AS stat_date_at,
-- 报告统计日期，透传主临时表
m.hosp_scope_soid AS hosp_scope_soid,
-- 医疗机构SOID，透传主临时表
m.sys_soid AS sys_soid,
-- 系统SOID，透传主临时表
eq.exam_equipment_id AS exam_equipment_id,
-- 检查仪器标识，台账主键
CAST(1 AS NUMERIC(9,
    2)) AS qc_done_qty
-- 完成质检台数计数，年度内存在已审核报告即计 1
FROM tmp.tmp_medtech_ris_qctag_equ_uss_main m
INNER JOIN ods_wn_ris.exam_equipment eq
ON m.hospital_soid = eq.hospital_soid
INNER JOIN ods_wn_ris.exam_task et
ON et.exam_equipment_id = eq.exam_equipment_id
AND et.hospital_soid = eq.hospital_soid
AND et.system_source_no = eq.system_source_no
INNER JOIN ods_wn_ris.exam_report r
ON r.exam_task_id = et.exam_task_id
WHERE
eq.is_del = 0
AND eq.system_source_no = 'UIS'
AND et.is_del = 0
AND r.is_del = 0
AND et.exam_task_status >= 50
AND et.encounter_type_no IN ('138138',
     '138139',
     '145235')
AND r.review_at >= DATE_TRUNC('year',
     CURRENT_DATE)
AND r.review_at < DATE_TRUNC('year',
     CURRENT_DATE) + INTERVAL '1 year'
GROUP BY
m.report_detail_id,
m.stat_date_at,
m.hosp_scope_soid,
m.sys_soid,
eq.exam_equipment_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_equ_uss_02_qc_key
ON tmp.tmp_medtech_ris_qctag_equ_uss_02_qc
(
report_detail_id,
stat_date_at,
hosp_scope_soid,
sys_soid
);
CREATE INDEX idx_tmp_medtech_ris_qctag_equ_uss_02_qc_inst
ON tmp.tmp_medtech_ris_qctag_equ_uss_02_qc
(
report_detail_id,
exam_equipment_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_equ_uss_03_stat;
CREATE TABLE tmp.tmp_medtech_ris_qctag_equ_uss_03_stat
(
report_detail_id varchar(64),
stat_date_at varchar(8),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
hospital_soid_text varchar(64),
tot_uss_equ_inuse numeric(9,
    2),
tot_uss_equ_qcdone numeric(9,
    2),
source_lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_ris_qctag_equ_uss_03_stat
(
report_detail_id,
stat_date_at,
hosp_scope_soid,
sys_soid,
hospital_soid_text,
tot_uss_equ_inuse,
tot_uss_equ_qcdone,
source_lake_modified_at
)
SELECT
b.report_detail_id AS report_detail_id,
-- 报告明细标识，院区维度
b.stat_date_at AS stat_date_at,
-- 报告统计日期
b.hosp_scope_soid AS hosp_scope_soid,
-- 医疗机构SOID
b.sys_soid AS sys_soid,
-- 系统SOID
b.hospital_soid_text AS hospital_soid_text,
-- 源机构代码文本
CAST(COUNT(DISTINCT b.exam_equipment_id) AS NUMERIC(9,
    2)) AS tot_uss_equ_inuse,
-- 在用超声仪器总数，按仪器台账去重计数
CAST(COUNT(DISTINCT q.exam_equipment_id) AS NUMERIC(9,
    2)) AS tot_uss_equ_qcdone,
-- 完成质检仪器数，取年度内有已审核报告的仪器去重计数
MAX(b.equipment_lake_modified_at) AS source_lake_modified_at
-- 源表更新时间，取院区范围内仪器台账最新 lake_modified_at
FROM tmp.tmp_medtech_ris_qctag_equ_uss_01_equ b
LEFT JOIN tmp.tmp_medtech_ris_qctag_equ_uss_02_qc q
ON b.report_detail_id = q.report_detail_id
AND b.stat_date_at = q.stat_date_at
AND b.hosp_scope_soid = q.hosp_scope_soid
AND b.sys_soid = q.sys_soid
AND b.exam_equipment_id = q.exam_equipment_id
GROUP BY
b.report_detail_id,
b.stat_date_at,
b.hosp_scope_soid,
b.sys_soid,
b.hospital_soid_text
;
CREATE INDEX idx_tmp_medtech_ris_qctag_equ_uss_03_stat_key
ON tmp.tmp_medtech_ris_qctag_equ_uss_03_stat
(
report_detail_id,
stat_date_at,
hosp_scope_soid,
sys_soid
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_equ_uss_final;
CREATE TABLE tmp.tmp_medtech_ris_qctag_equ_uss_final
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
tot_uss_equ_inuse numeric(9,
    2),
tot_uss_equ_qcdone numeric(9,
    2),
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
INSERT INTO tmp.tmp_medtech_ris_qctag_equ_uss_final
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
tot_uss_equ_inuse,
tot_uss_equ_qcdone,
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
s.report_detail_id AS report_detail_id,
-- 报告明细标识，院区维度合成
s.stat_date_at AS stat_date_at,
-- 报告统计日期，当日 YYYYMMDD
CAST('01' AS VARCHAR(64)) AS stat_type_no,
-- 统计报告类型编码，01 日报
CAST('日报' AS VARCHAR(64)) AS stat_type_name,
-- 统计报告类型名称
CAST('01' AS VARCHAR(64)) AS stat_source_no,
-- 统计数据来源编码，01 业务定期汇总
CAST('业务定期汇总' AS VARCHAR(64)) AS stat_source_name,
-- 统计数据来源名称
CURRENT_TIMESTAMP AS stat_dat_ver,
-- 报告刷新时间戳
NULL::VARCHAR(64) AS dept_id,
-- 科室标识，仪器台账无管理科室来源，缺口见文件头
NULL::VARCHAR(32) AS dept_no,
-- 科室编码，仪器台账无管理科室来源，缺口见文件头
NULL::VARCHAR(64) AS dept_name,
-- 科室名称，仪器台账无管理科室来源，缺口见文件头
s.tot_uss_equ_inuse AS tot_uss_equ_inuse,
-- 在用超声仪器总数，台数计数
s.tot_uss_equ_qcdone AS tot_uss_equ_qcdone,
-- 完成质检仪器数，台数计数
s.hospital_soid_text AS hospital_area_id,
-- 院区标识，RIS 源只提供机构代码，按机构代码保留文本
s.hospital_soid_text AS hospital_area_no,
-- 院区编码，同院区标识
s.hosp_scope_soid AS hosp_scope_soid,
-- 医疗机构SOID，取机构字典 id，取不到回退 1
s.hosp_scope_soid AS hospital_soid,
-- 医院SOID，RIS 源只提供机构代码，与机构字典 id 同源
s.sys_soid AS sys_soid,
-- 系统SOID
CAST(0 AS SMALLINT) AS is_del,
-- 逻辑删除
CURRENT_TIMESTAMP AS created_at,
-- 创建日期时间
CURRENT_TIMESTAMP AS modified_at,
-- 最后修改日期时间
CAST('USS_ODS_WN_V2' AS VARCHAR(32)) AS sys_data_source,
-- 数据来源标识
CAST('0' AS VARCHAR(8)) AS is_sync,
-- 有效性标记
CURRENT_TIMESTAMP AS local_created_at,
-- 本地记录创建时间
CURRENT_TIMESTAMP AS local_modified_at,
-- 本地记录修改时间
CAST(s.source_lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
-- 源表更新时间，取院区范围内仪器台账最新 lake_modified_at
CAST(CURRENT_TIMESTAMP AS VARCHAR(64)) AS local_table_created_at
-- 本地记录更新时间
FROM tmp.tmp_medtech_ris_qctag_equ_uss_03_stat s
;
CREATE INDEX idx_tmp_medtech_ris_qctag_equ_uss_final_key
ON tmp.tmp_medtech_ris_qctag_equ_uss_final
(
report_detail_id,
stat_date_at,
hosp_scope_soid,
sys_soid
);
DELETE 
FROM public.MEDTECH_RIS_QCTAG_EQU_USS t
USING tmp.tmp_medtech_ris_qctag_equ_uss_main m
WHERE
t.report_detail_id = m.report_detail_id
AND t.stat_date_at = m.stat_date_at
AND t.hosp_scope_soid = m.hosp_scope_soid
AND t.sys_soid = m.sys_soid
;
INSERT INTO public.MEDTECH_RIS_QCTAG_EQU_USS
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
tot_uss_equ_inuse,
tot_uss_equ_qcdone,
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
     -- 报告明细标识，院区维度合成
f.stat_date_at AS stat_date_at,
     -- 报告统计日期，当日 YYYYMMDD
f.stat_type_no AS stat_type_no,
     -- 统计报告类型编码，01 日报
f.stat_type_name AS stat_type_name,
     -- 统计报告类型名称
f.stat_source_no AS stat_source_no,
     -- 统计数据来源编码，01 业务定期汇总
f.stat_source_name AS stat_source_name,
     -- 统计数据来源名称
f.stat_dat_ver AS stat_dat_ver,
     -- 报告刷新时间戳
f.dept_id AS dept_id,
     -- 科室标识，仪器台账无管理科室来源
f.dept_no AS dept_no,
     -- 科室编码，仪器台账无管理科室来源
f.dept_name AS dept_name,
     -- 科室名称，仪器台账无管理科室来源
f.tot_uss_equ_inuse AS tot_uss_equ_inuse,
     -- 在用超声仪器总数
f.tot_uss_equ_qcdone AS tot_uss_equ_qcdone,
     -- 完成质检仪器数
f.hospital_area_id AS hospital_area_id,
     -- 院区标识，保留源机构代码文本
f.hospital_area_no AS hospital_area_no,
     -- 院区编码，保留源机构代码文本
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
f.hospital_soid AS hospital_soid,
     -- 医院SOID，机构字典 id 同源
f.sys_soid AS sys_soid,
     -- 系统SOID
f.is_del AS is_del,
     -- 逻辑删除
f.created_at AS created_at,
     -- 创建日期时间
f.modified_at AS modified_at,
     -- 最后修改日期时间
f.sys_data_source AS sys_data_source,
     -- 数据来源标识
f.is_sync AS is_sync,
     -- 有效性标记
f.local_created_at AS local_created_at,
     -- 本地记录创建时间
f.local_modified_at AS local_modified_at,
     -- 本地记录修改时间
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间
f.local_table_created_at AS local_table_created_at -- 本地记录更新时间
FROM tmp.tmp_medtech_ris_qctag_equ_uss_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_equ_uss_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_equ_uss_03_stat;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_equ_uss_02_qc;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_equ_uss_01_equ;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_equ_uss_main;
```

## 子作业 3 (job515839515861444610 - MEDTECH_RIS_QCTAG_HRC_USS_60_公版)

目标表：PUBLIC.MEDTECH_RIS_QCTAG_HRC_USS


```sql
-- ============================================================
-- MEDTECH_RIS_QCTAG_HRC_USS 医技检查超声质控专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_RIS_QCTAG_HRC_USS（检查质量标签表_超声人力统计）
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60 / ods_wn_ris）
-- 目标库: public
-- 规则: _HRC 按快照重建且 STAT_DATE_AT 取 CURRENT_DATE - 1；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_超声诊断ODS_SQL补全.xlsx 超声诊断!S6、S7、S8（ODS_SQL 列）
-- 目标契约: HOSPITAL_HDW_GA2604 public.medtech_ris_qctag_hrc_uss，现场 30 字段，主键 report_detail_id + stat_date_at + hosp_scope_soid + sys_soid
-- ============================================================
-- 指标口径实现（超声诊断!ODS_SQL S6、S7、S8，flag标签字段 T6、T8）:
-- AVG_EXM_USX_RPT_RPTD_CNT_WORKLOAD 超声医师月均工作量
--   口径 = 超声科年总工作量 / （超声医师数 × 12 个月），ODS_SQL 为 /（复合比率，无取数语句）。
--   本表按指标分析维度「院区、科室、报告医师」承载两个分母与分子分量：
--   DOCTOR_COUNT        医师人次计数，每名符合超声医师标志的医师计 1
--   INSPECTION_CASE_QTY 该医师统计日内发布的超声报告数
-- EXM_USX_RPT_RPTD_CNT 超声报告数
--   来源 ods_wn_ris.exam_task + ods_wn_ris.exam_report（ODS_SQL S7），
--   口径 exam_task_status >= 50 且 system_source_no = UIS 且 encounter_type_no 属于门诊、住院、急诊三值，
--   统计时间取 exam_report.public_at（报告发布时间）。
-- HR_HCM_MGT_DOC_S_DCNT_USX 超声医师人数
--   来源 ods_win60.employee_info + organization_x_employee + organization + employee_pro_qua_cet（ODS_SQL S8），
--   口径 科室名称含超声、岗位类别为医师、持有医师执业证书 399216421、统计年度内在职满 6 个月。
-- ============================================================
-- SNAPSHOT_DECISION: 本表为 _HRC 快照表，按通用模板第 13 节不设 lake_modified_at 增量水位。
-- STAT_DATE_AT 统一取 TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')，最终 DELETE 先按该快照日清理本系统旧行，再整批重建。
-- ============================================================
-- STAT_PERIOD_DECISION: ODS_SQL 中的统计起止日期 2026-01-01 与 2026-12-31 是指标期参数落地（:year_start、:end_date），
-- 不属于标签表范围条件。快照表以 CURRENT_DATE - 1 为统计日，年度在职满 6 个月窗口取 DATE_TRUNC('year',
     CURRENT_DATE)，
-- 因此脚本不写死年度常量，避免跨年度重跑时漏数。
-- ============================================================
-- SITE_HOSPITAL_SOID_DECISION: ODS_SQL S7 的 T.HOSPITAL_NO 在现场 ods_wn_ris.exam_task 全为 NULL，
-- 该条件恒不成立。本脚本按现场实际机构列 exam_task.hospital_soid 与人事主表 employee_info.hospital_soid 归口，
-- 机构与院区统一经 public.basedata_organization 映射，不保留恒不成立的 HOSPITAL_NO 等值条件。
-- ============================================================
-- PENDING_CONFIRMATION:
-- 1. GA2604 现场 ods_win60.employee_info、organization_x_employee、organization 三张人员配置表均为 0 行，
--    本表可正常执行但医师范围为空，属人事与组织镜像数据面缺口，不以报告医师反推冒充超声医师名册。
-- 2. ods_win60.organization 为空时无法复核 org_type_code 230267、152638 与 org_status 98360 值域，
--    该条件按通用模板第 13 节固定口径保留。
-- 3. 同一医师若同时归属多个超声科室，将按科室各生成一行，医师报告数不按科室拆分，避免拆分口径无证据。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_uss_main;
CREATE TABLE tmp.tmp_medtech_ris_qctag_hrc_uss_main
(
report_detail_id varchar(64),
stat_date_at varchar(8),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
hospital_soid_text varchar(64),
employee_id numeric,
org_id numeric
);
INSERT INTO tmp.tmp_medtech_ris_qctag_hrc_uss_main
(
report_detail_id,
stat_date_at,
sys_soid,
hosp_scope_soid,
hospital_soid,
hospital_soid_text,
employee_id,
org_id
)
SELECT DISTINCT
CAST(A.employee_id AS VARCHAR(64)) || '_' || CAST(DEPT.org_id AS VARCHAR(64)) AS report_detail_id,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS stat_date_at,
'WN_USS' AS sys_soid,
CAST(COALESCE(ORG.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
CAST(COALESCE(ORG.id,
     '1') AS VARCHAR(64)) AS hospital_soid,
CAST(A.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
A.employee_id AS employee_id,
DEPT.org_id AS org_id
FROM ods_win60.employee_info A
INNER JOIN ods_win60.organization_x_employee OXE
ON OXE.employee_id = A.employee_id
AND OXE.hospital_soid = A.hospital_soid
AND COALESCE(OXE.is_del,
     0) = 0
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = OXE.org_id
AND DEPT.hospital_soid = A.hospital_soid
AND CAST(DEPT.org_type_code AS VARCHAR) IN ('230267',
     '152638')
AND CAST(DEPT.org_status AS VARCHAR) = '98360'
AND COALESCE(DEPT.is_del,
     0) = 0
INNER JOIN ods_win60.employee_pro_qua_cet C
ON C.employee_id = A.employee_id
AND C.hospital_soid = A.hospital_soid
AND C.is_del = 0
AND C.pro_qua_cet_type_code = 399216421
LEFT JOIN public.basedata_organization ORG
ON CAST(A.hospital_soid AS VARCHAR) = ORG.code
AND ORG.is_del = '0'
WHERE
A.is_del = 0
AND DEPT.org_name LIKE '%超声%'
AND A.employment_type_code IN (152436,
     253530,
     253531)
AND TRIM(C.pro_qua_cet_no) IS NOT NULL
AND COALESCE(A.personal_work_start_date,
     A.created_at) IS NOT NULL
AND (A.personal_work_end_date IS NOT NULL 
OR A.employment_status = 152437)
AND (GREATEST(COALESCE(A.personal_work_start_date,
     A.created_at),
     CAST(DATE_TRUNC('year',
     CURRENT_DATE) AS TIMESTAMP)) + INTERVAL '6 month') <= (LEAST(COALESCE(A.personal_work_end_date,
     CAST(CURRENT_DATE AS TIMESTAMP)),
     CAST(CURRENT_DATE AS TIMESTAMP)) + INTERVAL '1 day')
;
CREATE INDEX idx_tmp_medtech_ris_qctag_hrc_uss_main_key ON tmp.tmp_medtech_ris_qctag_hrc_uss_main (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid);
CREATE INDEX idx_tmp_medtech_ris_qctag_hrc_uss_main_emp ON tmp.tmp_medtech_ris_qctag_hrc_uss_main (employee_id);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_uss_01_work;
CREATE TABLE tmp.tmp_medtech_ris_qctag_hrc_uss_01_work
(
report_detail_id varchar(64),
stat_date_at varchar(8),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
inspection_case_qty numeric(9,
    2)
);
INSERT INTO tmp.tmp_medtech_ris_qctag_hrc_uss_01_work
(
report_detail_id,
stat_date_at,
hosp_scope_soid,
sys_soid,
inspection_case_qty
)
SELECT
m.report_detail_id AS report_detail_id,
m.stat_date_at AS stat_date_at,
m.hosp_scope_soid AS hosp_scope_soid,
m.sys_soid AS sys_soid,
CAST(COUNT(R.exam_report_id) AS NUMERIC(9,
    2)) AS inspection_case_qty
FROM tmp.tmp_medtech_ris_qctag_hrc_uss_main m
INNER JOIN ods_wn_ris.exam_report R
ON R.reporter_by = m.employee_id
INNER JOIN ods_wn_ris.exam_task T
ON T.exam_task_id = R.exam_task_id
WHERE
R.is_del = 0
AND T.is_del = 0
AND T.exam_task_status >= 50
AND T.system_source_no = 'UIS'
AND T.encounter_type_no IN ('138138',
     '138139',
     '145235')
AND R.public_at >= CAST(CURRENT_DATE - 1 AS TIMESTAMP)
AND R.public_at < CAST(CURRENT_DATE AS TIMESTAMP)
GROUP BY
m.report_detail_id,
m.stat_date_at,
m.hosp_scope_soid,
m.sys_soid
;
CREATE INDEX idx_tmp_medtech_ris_qctag_hrc_uss_01_work_key ON tmp.tmp_medtech_ris_qctag_hrc_uss_01_work (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_uss_02_base;
CREATE TABLE tmp.tmp_medtech_ris_qctag_hrc_uss_02_base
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
inspection_by_no varchar(64),
inspection_by_name varchar(128),
inspection_case_qty numeric(9,
    2),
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
inspection_by_id varchar(64),
doctor_count numeric(19,
    0)
);
INSERT INTO tmp.tmp_medtech_ris_qctag_hrc_uss_02_base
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
inspection_by_no,
inspection_by_name,
inspection_case_qty,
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
inspection_by_id,
doctor_count
)
SELECT
m.report_detail_id AS report_detail_id,
m.stat_date_at AS stat_date_at,
'01' AS stat_type_no,
CAST('日报' AS VARCHAR(64)) AS stat_type_name,
'01' AS stat_source_no,
CAST('业务定期汇总' AS VARCHAR(64)) AS stat_source_name,
CURRENT_TIMESTAMP AS stat_dat_ver,
CAST(DEPT.org_id AS VARCHAR(64)) AS dept_id,
CAST(DEPT.org_no AS VARCHAR(32)) AS dept_no,
CAST(DEPT.org_name AS VARCHAR(64)) AS dept_name,
CAST(A.employee_no AS VARCHAR(64)) AS inspection_by_no,
CAST(A.employee_name AS VARCHAR(128)) AS inspection_by_name,
CAST(COALESCE(W.inspection_case_qty,
     0) AS NUMERIC(9,
    2)) AS inspection_case_qty,
m.hospital_soid_text AS hospital_area_id,
m.hospital_soid_text AS hospital_area_no,
m.hosp_scope_soid AS hosp_scope_soid,
m.hospital_soid AS hospital_soid,
m.sys_soid AS sys_soid,
CAST(A.is_del AS SMALLINT) AS is_del,
A.created_at AS created_at,
A.modified_at AS modified_at,
CAST('UIS' AS VARCHAR(32)) AS sys_data_source,
'0' AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
A.modified_at AS local_modified_at,
CAST(A.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS VARCHAR(64)) AS local_table_created_at,
CAST(A.employee_id AS VARCHAR(64)) AS inspection_by_id,
CAST(1 AS NUMERIC(19,
    0)) AS doctor_count
FROM tmp.tmp_medtech_ris_qctag_hrc_uss_main m
INNER JOIN ods_win60.employee_info A
ON A.employee_id = m.employee_id
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = m.org_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_hrc_uss_01_work W
ON m.report_detail_id = W.report_detail_id
AND m.stat_date_at = W.stat_date_at
AND m.hosp_scope_soid = W.hosp_scope_soid
AND m.sys_soid = W.sys_soid
;
CREATE INDEX idx_tmp_medtech_ris_qctag_hrc_uss_02_base_key ON tmp.tmp_medtech_ris_qctag_hrc_uss_02_base (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_uss_final;
CREATE TABLE tmp.tmp_medtech_ris_qctag_hrc_uss_final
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
inspection_by_no varchar(64),
inspection_by_name varchar(128),
inspection_case_qty numeric(9,
    2),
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
inspection_by_id varchar(64),
doctor_count numeric(19,
    0)
);
INSERT INTO tmp.tmp_medtech_ris_qctag_hrc_uss_final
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
inspection_by_no,
inspection_by_name,
inspection_case_qty,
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
inspection_by_id,
doctor_count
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
b.inspection_by_no AS inspection_by_no,
b.inspection_by_name AS inspection_by_name,
b.inspection_case_qty AS inspection_case_qty,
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
b.inspection_by_id AS inspection_by_id,
b.doctor_count AS doctor_count
FROM tmp.tmp_medtech_ris_qctag_hrc_uss_02_base b
;
DELETE 
FROM public.MEDTECH_RIS_QCTAG_HRC_USS
WHERE
STAT_DATE_AT = TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')
AND SYS_SOID = 'WN_USS'
;
INSERT INTO public.MEDTECH_RIS_QCTAG_HRC_USS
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
inspection_by_no,
inspection_by_name,
inspection_case_qty,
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
inspection_by_id,
doctor_count
)
SELECT
f.report_detail_id AS report_detail_id,
     -- 报告明细标识，医师标识与超声科室标识拼接
f.stat_date_at AS stat_date_at,
     -- 统计日期，取快照日 CURRENT_DATE 减 1 天
f.stat_type_no AS stat_type_no,
     -- 统计类型编码，01 为日报
f.stat_type_name AS stat_type_name,
     -- 统计类型名称
f.stat_source_no AS stat_source_no,
     -- 统计数据来源编码
f.stat_source_name AS stat_source_name,
     -- 统计数据来源名称
f.stat_dat_ver AS stat_dat_ver,
     -- 报告刷新时间戳
f.dept_id AS dept_id,
     -- 科室标识，取超声科室组织标识
f.dept_no AS dept_no,
     -- 科室编码
f.dept_name AS dept_name,
     -- 科室名称
f.inspection_by_no AS inspection_by_no,
     -- 检查医生编号
f.inspection_by_name AS inspection_by_name,
     -- 检查医生姓名
f.inspection_case_qty AS inspection_case_qty,
     -- 检查例数，该医师统计日发布的超声报告数
f.hospital_area_id AS hospital_area_id,
     -- 院区标识，保留源机构编码文本
f.hospital_area_no AS hospital_area_no,
     -- 院区编码，保留源机构编码文本
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
f.hospital_soid AS hospital_soid,
     -- 医院SOID
f.sys_soid AS sys_soid,
     -- 系统SOID
f.is_del AS is_del,
     -- 逻辑删除
f.created_at AS created_at,
     -- 创建日期时间，取人事主档创建时间
f.modified_at AS modified_at,
     -- 最后修改日期时间，取人事主档修改时间
f.sys_data_source AS sys_data_source,
     -- 数据来源标识，取超声检查业务系统 UIS
f.is_sync AS is_sync,
     -- 有效性标记
f.local_created_at AS local_created_at,
     -- 本地记录创建时间
f.local_modified_at AS local_modified_at,
     -- 本地记录修改时间
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间，取人事主档 lake_modified_at
f.local_table_created_at AS local_table_created_at,
     -- 本地表更新时间
f.inspection_by_id AS inspection_by_id,
     -- 检查医生标识
f.doctor_count AS doctor_count -- 医师人次计数，单名医师计 1
FROM tmp.tmp_medtech_ris_qctag_hrc_uss_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_uss_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_uss_01_work;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_uss_02_base;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_uss_final;
```

## 子作业 4 (job515839668332783618 - MEDTECH_RIS_QCTAG_REQ_USS_60_公版)

目标表：PUBLIC.MEDTECH_RIS_QCTAG_REQ_USS


```sql
-- ============================================================
-- MEDTECH_RIS_QCTAG_REQ_USS 医技检查超声质控专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_RIS_QCTAG_REQ_USS
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_ris）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_超声诊断ODS_SQL补全.xlsx 超声诊断!S14（ODS_SQL 列，指标 EXM_USX_ORD_PAT_CNT_IP 临床开具住院超声检查申请单数）
-- 目标契约: HOSPITAL_HDW_GA2604 public.medtech_ris_qctag_req_uss，现场 29 字段，主键 medtech_ris_req_id + hosp_scope_soid + sys_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 本次重生成（按通用 ETL 抽取模板规则重构，替换旧 EXAM_CHARGE_ITEM 收费项目口径）:
-- 1. 来源改为 ODS_SQL 列指定的 ods_wn_ris.exam_task 与 ods_wn_ris.exam_report，两张表已在现场 GA2604
--    information_schema 逐表核验存在且带 lake_modified_at，ods_win60 下已无 EXAM_* 系列表。
-- 2. 行粒度：ODS_SQL 内层查询一行一次超声检查申请（检查任务关联报告），现场 exam_report 与 exam_task 为 1:1，
--    主键取源系统报告标识并沿用现网既有键值口径 'WN_RPT:' + exam_report_id，保证重跑幂等、不产生重复申请记录。
-- 3. 业务过滤沿用 ODS_SQL 原文：t.is_del = 0、r.is_del = 0、t.exam_task_status >= 50、
--    t.system_source_no = 'UIS'、t.encounter_type_no = '145235'（就诊类型字典 97746 住院）、
--    t.apply_at 非空、r.review_at 非空。ODS_SQL 中的 t.encounter_type_no IN ('138138',
    '138139',
    '145235')
--    与 t.encounter_type_no = '145235' 取交集后等价于只保留住院，本脚本按交集落地。
-- 4. ODS_SQL 中 @hospcode = '992152' 与 r.review_at 的统计期区间属于统计期绑定变量，抽取阶段不落地，
--    避免把脚本固定到单一机构或单一统计期。
-- 5. 主临时表按参与源表分段捕获增量，本表只有 exam_task、exam_report 两张业务源表，未超过 4 张，不再拆分。
-- ============================================================
-- 指标口径实现（超声诊断!S14）:
-- USS_REQ_FLAG        申请单存在开单时间（t.apply_at 非空）记 98175，否则 98176
-- COMP_REQ_FLAG       申请单已完成检查（t.exam_completion_at 非空）记 98175，否则 98176
-- COMP_48H_REQ_FLAG   报告审核发布时间 r.review_at 与开单时间 t.apply_at 相差不超过 2880 分钟（48 小时）记 98175，否则 98176
-- 报告状态三字段沿用目标表元数据值域与旧 60 脚本已验证映射：exam_task_status = 70 记已发布
-- （436610 / 7 / 已发布），其余记已送检（432961 / 10 / 已送检）。
-- 现场 7 条住院超声申请记录的 48 小时完成情况均为 98175，与 ODS_SQL 分母集合一致。
-- ============================================================
-- UNMAPPED_FIELDS：ENC_REG_SEQ_NO、HIS_REQ_NO。
-- ENC_REG_SEQ_NO 就诊登记流水号：现场 ods_wn_ris.exam_encounter.enc_reg_seq_no 全部为空，
-- 且 exam_task.exam_encounter_id 与 exam_encounter.exam_encounter_id 现场 0 行匹配，无可靠回连链路，
-- 目标列允许为空，本脚本不写入该列，缺口见覆盖说明。
-- HIS_REQ_NO His 申请单号：现场仅 ods_wn_ris.exam_charge_item.exam_requisition_no 承载，该表现场 0 行，
-- ODS_SQL 也未指定该表，为避免按收费项目放大申请单行集，本脚本不接入该表，缺口见覆盖说明。
-- ============================================================
-- SOURCE_GAP / 口径说明：
-- 1. 指标清单事实粒度为一行一次超声检查申请、唯一键 order_id，事件时间字段 order_create_time。
--    ODS_SQL 分母内连接 exam_report 并要求 review_at 非空，只统计已出报告的住院超声申请。
--    本脚本严格按 ODS_SQL 落地，未出报告的申请单不进入本表，口径差异已在覆盖说明中列明。
-- 2. 现场 ods_wn_ris.exam_task.hospital_soid 取值 991827、992152，其中 992152 未登记在
--    public.basedata_organization，HOSPITAL_SOID 落空、HOSP_SCOPE_SOID 按模板回退 '1'。
-- 3. REQ_AT 取开单时间 t.apply_at，INSPECTION_AT 取检查完成时间 t.exam_completion_at，
--    SOURCE_TABLE_CREATED_AT 取主源表 t.lake_modified_at。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_req_uss_main;
CREATE TABLE tmp.tmp_medtech_ris_qctag_req_uss_main
(
medtech_ris_req_id varchar(64),
exam_report_id numeric,
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_medtech_ris_qctag_req_uss_main
(
medtech_ris_req_id,
exam_report_id,
hospital_soid,
hosp_scope_soid,
sys_soid
)
SELECT DISTINCT
'WN_RPT:' || CAST(r.exam_report_id AS varchar(64)) AS medtech_ris_req_id,
r.exam_report_id AS exam_report_id,
CAST(org.id AS varchar(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
'WN_USS' AS sys_soid
FROM ods_wn_ris.exam_report r
INNER JOIN ods_wn_ris.exam_task t
ON r.exam_task_id = t.exam_task_id
LEFT JOIN public.basedata_organization org
ON CAST(t.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_medtech_ris_qctag_req_uss_main_key
ON tmp.tmp_medtech_ris_qctag_req_uss_main
(
medtech_ris_req_id,
sys_soid,
hosp_scope_soid
);
CREATE INDEX idx_tmp_medtech_ris_qctag_req_uss_main_report
ON tmp.tmp_medtech_ris_qctag_req_uss_main
(
exam_report_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_req_uss_01_req;
CREATE TABLE tmp.tmp_medtech_ris_qctag_req_uss_01_req
(
medtech_ris_req_id varchar(64),
exam_task_id numeric,
person_id varchar(64),
mrn varchar(64),
req_at timestamp,
inspection_at timestamp,
report_status_id varchar(64),
report_status_no varchar(64),
report_status_name varchar(128),
uss_req_flag varchar(8),
comp_req_flag varchar(8),
comp_48h_req_flag varchar(8),
current_status varchar(32),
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
source_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_medtech_ris_qctag_req_uss_01_req
(
medtech_ris_req_id,
exam_task_id,
person_id,
mrn,
req_at,
inspection_at,
report_status_id,
report_status_no,
report_status_name,
uss_req_flag,
comp_req_flag,
comp_48h_req_flag,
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
source_table_created_at
)
SELECT
m.medtech_ris_req_id AS medtech_ris_req_id,
t.exam_task_id AS exam_task_id,
t.patient_no AS person_id,
t.admission_number AS mrn,
t.apply_at AS req_at,
t.exam_completion_at AS inspection_at,
CASE
WHEN t.exam_task_status = 70 
THEN '436610'
ELSE '432961'
END AS report_status_id,
CASE
WHEN t.exam_task_status = 70 
THEN '7'
ELSE '10'
END AS report_status_no,
CASE
WHEN t.exam_task_status = 70 
THEN '已发布'
ELSE '已送检'
END AS report_status_name,
CASE
WHEN t.apply_at IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS uss_req_flag,
CASE
WHEN t.exam_completion_at IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS comp_req_flag,
CASE
WHEN (r.review_at - t.apply_at) <= INTERVAL '2880 minute' 
THEN '98175'
ELSE '98176'
END AS comp_48h_req_flag,
CASE
WHEN COALESCE(t.is_del,
     0) = 0 
THEN '0'
ELSE '1'
END AS current_status,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_no,
m.hosp_scope_soid AS hosp_scope_soid,
m.hospital_soid AS hospital_soid,
m.sys_soid AS sys_soid,
CAST(t.is_del AS smallint) AS is_del,
t.created_at AS created_at,
t.modified_at AS modified_at,
CASE
WHEN t.encounter_type_no = '145235' 
THEN 'WIN60_ZY'
ELSE 'WIN60_MZ'
END AS sys_data_source,
CASE
WHEN t.encounter_type_no = '145235' 
THEN '0'
ELSE '1'
END AS is_sync,
CAST(t.lake_modified_at AS varchar(64)) AS source_table_created_at
FROM tmp.tmp_medtech_ris_qctag_req_uss_main m
INNER JOIN ods_wn_ris.exam_report r
ON m.exam_report_id = r.exam_report_id
INNER JOIN ods_wn_ris.exam_task t
ON r.exam_task_id = t.exam_task_id
WHERE
t.is_del = 0
AND r.is_del = 0
AND t.exam_task_status >= 50
AND t.system_source_no = 'UIS'
AND t.encounter_type_no = '145235'
AND t.apply_at IS NOT NULL
AND r.review_at IS NOT NULL
;
CREATE INDEX idx_tmp_medtech_ris_qctag_req_uss_01_req_key
ON tmp.tmp_medtech_ris_qctag_req_uss_01_req
(
medtech_ris_req_id,
sys_soid,
hosp_scope_soid
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_req_uss_final;
CREATE TABLE tmp.tmp_medtech_ris_qctag_req_uss_final
(
medtech_ris_req_id varchar(64),
person_id varchar(64),
mrn varchar(64),
medtech_ris_req_no varchar(64),
medtech_rpt_status varchar(64),
medtech_rpt_status_no varchar(64),
medtech_rpt_status_name varchar(128),
uss_req_flag varchar(8),
req_at timestamp,
inspection_at timestamp,
comp_req_flag varchar(8),
comp_48h_req_flag varchar(8),
current_status varchar(32),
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
INSERT INTO tmp.tmp_medtech_ris_qctag_req_uss_final
(
medtech_ris_req_id,
person_id,
mrn,
medtech_ris_req_no,
medtech_rpt_status,
medtech_rpt_status_no,
medtech_rpt_status_name,
uss_req_flag,
req_at,
inspection_at,
comp_req_flag,
comp_48h_req_flag,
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
b.medtech_ris_req_id AS medtech_ris_req_id,
b.person_id AS person_id,
b.mrn AS mrn,
CAST(b.exam_task_id AS varchar(64)) AS medtech_ris_req_no,
b.report_status_id AS medtech_rpt_status,
b.report_status_no AS medtech_rpt_status_no,
b.report_status_name AS medtech_rpt_status_name,
b.uss_req_flag AS uss_req_flag,
b.req_at AS req_at,
b.inspection_at AS inspection_at,
b.comp_req_flag AS comp_req_flag,
b.comp_48h_req_flag AS comp_48h_req_flag,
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
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
b.source_table_created_at AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM tmp.tmp_medtech_ris_qctag_req_uss_01_req b
;
CREATE INDEX idx_tmp_medtech_ris_qctag_req_uss_final_key
ON tmp.tmp_medtech_ris_qctag_req_uss_final
(
medtech_ris_req_id,
sys_soid,
hosp_scope_soid
);
DELETE 
FROM public.MEDTECH_RIS_QCTAG_REQ_USS t
USING tmp.tmp_medtech_ris_qctag_req_uss_main m
WHERE
t.medtech_ris_req_id = m.medtech_ris_req_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_RIS_QCTAG_REQ_USS
(
medtech_ris_req_id,
person_id,
mrn,
medtech_ris_req_no,
medtech_rpt_status,
medtech_rpt_status_no,
medtech_rpt_status_name,
uss_req_flag,
req_at,
inspection_at,
comp_req_flag,
comp_48h_req_flag,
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
f.medtech_ris_req_id AS medtech_ris_req_id,
     -- 检查申请单标识
f.person_id AS person_id,
     -- 患者ID
f.mrn AS mrn,
     -- 门诊/住院病历号
f.medtech_ris_req_no AS medtech_ris_req_no,
     -- 源系统申请序号（取检查任务标识）
f.medtech_rpt_status AS medtech_rpt_status,
     -- 医技报告状态代码
f.medtech_rpt_status_no AS medtech_rpt_status_no,
     -- 医技报告状态编码
f.medtech_rpt_status_name AS medtech_rpt_status_name,
     -- 医技报告状态名称
f.uss_req_flag AS uss_req_flag,
     -- 超声申请单标志
f.req_at AS req_at,
     -- 申请日期
f.inspection_at AS inspection_at,
     -- 检查时间
f.comp_req_flag AS comp_req_flag,
     -- 申请单完成检查标志
f.comp_48h_req_flag AS comp_48h_req_flag,
     -- 申请单48小时内完成检查标志
f.current_status AS current_status,
     -- 当前记录状态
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
     -- 系统数据来源
f.is_sync AS is_sync,
     -- 是否同步
f.local_created_at AS local_created_at,
     -- 本地创建时间
f.local_modified_at AS local_modified_at,
     -- 本地修改时间
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间
f.local_table_created_at AS local_table_created_at -- 本地表创建时间
FROM tmp.tmp_medtech_ris_qctag_req_uss_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_req_uss_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_req_uss_01_req;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_req_uss_main;
```

## 子作业 5 (job515839855163860994 - MEDTECH_RIS_QCTAG_RPT_USS_60_公版)

目标表：PUBLIC.MEDTECH_RIS_QCTAG_RPT_USS


```sql
-- ============================================================
-- MEDTECH_RIS_QCTAG_RPT_USS 超声诊断专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_RIS_QCTAG_RPT_USS
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_ris）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_超声诊断ODS_SQL补全.xlsx 超声诊断!S7、S12:S44（ODS_SQL 列）
--           S45:S50（甲状腺、卵巢附件 6 行）的 ODS_SQL 列仍为“/”，只有标签需求与三段式口径
-- 目标契约: HOSPITAL_HDW_GA2604 public.medtech_ris_qctag_rpt_uss，现场 54 字段
--           主键 medtech_rpt_id + hosp_scope_soid + sys_soid，约束 pk_c7010401002
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 本次重生成（按通用 ETL 抽取模板规则重构，替换旧脚本的 ods_win60 检查域表名与大写 TMP 临时表口径）:
-- 1. 来源改为 ODS_SQL 列指定的现场表，并逐表在 GA2604 information_schema 核验：
--    ods_wn_ris.exam_task、exam_report、exam_encounter、exam_critical_values、exam_register_item、
--    exam_qc_record、exam_diag_treat、exam_diag_treat_result。
--    现场 ods_win60 没有 EXAM_* 表，超声检查域与放射、内镜同域落在 ods_wn_ris（system_source_no = 'UIS' 区分超声）。
--    旧脚本里的 EXAM_REPORT、EXAM_TASK 等 ods_win60 表名在现场不存在，属历史路由错误，本轮按现场物理表改正。
-- 2. 报告粒度：一行一份超声检查报告。主键 medtech_rpt_id = 'WN:' || exam_report_id，
--    按现场目标表 23 行 WN 来源存量数据逐行回验（23/23 命中 exam_report_id，0 命中 exam_task_id），
--    重跑可替换同一报告的既有行，不会产生重复报告。
-- 3. 主临时表按参与源表分段 
UNION，每段 ODS 源表不超过 4 张，全部从 exam_task + exam_report 回连取 key 与机构。
-- 4. 下游业务临时表全部从主临时表驱动，未使用派生表子查询，未使用公共表表达式，未使用通配字段。
-- 5. 类型对齐目标：报告标识统一 CAST 转 varchar，source_table_created_at 取报告源表 lake_modified_at。
-- 6. 抽取层不按统计期裁剪行集，统计期与就诊类型过滤由 BI 侧完成；48 小时、10 分钟等业务时间窗保留。
-- ============================================================
-- 指标口径实现（超声诊断!ODS_SQL S7、S12:S44 与标签需求 S45:S50）:
-- EXAM_COMPLETE_48H_FLAG        S13：住院（encounter_type_no = '145235'）且 review_at - apply_at <= 2880 分钟记 98175
-- CRITICAL_FLAG                 S17：存在 exam_critical_values 记录且 critical_values_status >= 399282034 记 98175
-- CRITICAL_AT                   S17：上述记录的最小 created_at（危急值发现时间）
-- CRITICAL_CIRCULATE_FLAG       S16：上述记录存在 dept_confirm_at（科室确认）记 98175
-- CRITICAL_CIRCULATE_AT         S16：上述记录的最大 dept_confirm_at（通报完成时间）
-- CRITICAL_CIRCULATE_IN10M_FLAG S16：dept_confirm_at - publish_at <= 10 分钟记 98175
-- ABNORMAL_FLAG                无指标行且原脚本默认 98176，本轮补口径：按结构化阳性、结构化阴性、
--                              结论正常描述、结论异常描述的优先顺序判定，避免“未见明显异常”被异常词误判
-- POSITIVE_FLAG                 S25、S28：exam_report.neg_pos_code = '383927' 记 98175，其余（含空）记 98176
-- BREAST_FLAG                   S22、S23：检查项目或检查部位含乳腺记 98175
-- BREAST_LESION_FLG             S23：与 BREAST_FLAG 同口径（ODS_SQL 分母只按检查项目含乳腺圈定，见口径确认点 1）
-- BREAST_BIRADS_FLAG            S22：乳腺检查且报告结论含 BI-RADS 记 98175
-- CDU_BREASTMASS_DIAG_FLAG      S37、S38：乳腺检查且报告结论含占位记 98175
-- CDU_BREASTMASS_DIAG_VALID_FLAG S37：乳腺占位且乳腺占位诊断对照项 RXZWZDSFJG 为符合、基本符合记 98175
-- CDU_INTERPOSE_FLAG            S44：存在介入并发症结果项 CSJRZYBFZ 且结果非空记 98175
-- CDU_INTERPOSE_COM_FLAG        S43：CSJRZYBFZ 结果非空且不等于“无”记 98175
-- CDU_QUALIFIED_FLAG            S19：存在已完成报告质控记录（qc_status_finish、qc_category_bg、A/B/C 级）记 98175
-- CDU_PUERPERA_FLAG             S31、S32：检查项目或检查部位含“产前…筛选”记 98175
-- CDU_FETAL_ABN_FLAG            S31：结果项 TEZDZSXJX 命中 6 类重大致死性畸形记 98175
-- CDU_CAS50_FLAG                S40、S41：颈动脉检查且报告结论含狭窄记 98175
-- CDU_CAS50_DIAGFIT_FLAG        S40：颈动脉狭窄诊断对照项 JDMXZZDSFJG 为符合、基本符合记 98175
-- US_GS_MATCH_FLG               S34：诊断对照项 ZDFHSFJG 为符合、基本符合记 98175
-- GS_REF_FLAG                   S34、S35：诊断对照项 ZDFHSFJG 结果非空（有对照）记 98175
-- US_PATH_MATCH_FLG             S37：ZDFHSFJG、RXZWZDSFJG、JDMXZZDSFJG 任一为符合、基本符合记 98175
-- US_HAS_REF_DIAG_FLG           S34、S37、S40：ZDFHSFJG、RXZWZDSFJG、JDMXZZDSFJG 任一结果非空记 98175
-- CDU_THYR_EXAM_FLAG            S46、S47：检查项目或检查部位含甲状腺记 98175
-- CDU_THYR_NOD_FLAG             S46、S47：甲状腺检查且报告结论含结节、占位记 98175
-- CDU_OV_ADN_EXAM_FLAG          S49、S50：检查项目或检查部位含卵巢、附件记 98175
-- CDU_OV_ADN_LES_FLAG           S49、S50：卵巢附件检查且结论含卵巢附件病变描述记 98175
-- CDU_THYR_NOD_PATH_FLAG        S46、S47：甲状腺结节标志成立且患者存在病理主报告记 98175
-- CDU_THYR_DX_PATH_MATCH_FLAG   S46：甲状腺结节送病理成立且病理诊断含甲状腺记 98175
-- CDU_OV_ADN_LES_PATH_FLAG      S49、S50：卵巢附件病变标志成立且患者存在病理主报告记 98175
-- CDU_OV_ADN_DX_PATH_MATCH_FLAG S49：卵巢附件病变送病理成立且病理诊断含卵巢或附件记 98175
-- ============================================================
-- 口径确认点（需业务方复核，不阻断交付）:
-- 1. BREAST_LESION_FLG 与 BREAST_FLAG 同口径。S22、S23 的 ODS_SQL 分母只按检查项目含乳腺圈定，
--    未再按报告结论文本过滤“病变”，本脚本保持与已交付 ODS_SQL 一致，不自行增加结论文本条件。
-- 2. 非体检报告标志现场无结构化列。S25、S26 的 ODS_SQL 以就诊类型 in (门诊、急诊、住院) 实现，
--    本脚本在报告基础集合同样排除体检（138140），不新增目标列。
-- 3. 统计期条件（ODS_SQL 的 @BeginTime、@EndTime、public_at、review_at 区间）属 BI 统计期过滤，抽取层不落地。
-- 4. ODS_SQL 的 @hospcode 机构条件对应 exam_task.hospital_no，该字段现场 100% 为空，
--    原样落地会恒不返回数据；本脚本改为按 hospital_soid 关联 basedata_organization 生成机构字段，不作行过滤。
-- 5. 阴阳性标识为空的报告 POSITIVE_FLAG 记 98176（否），不参与阳性分子，避免污染阳性率。
-- 6. 危急值按 ODS_SQL 状态阈值 399282034 圈定，低于该阈值的记录视为未上报，不计入危急值标志。
-- 7. 甲状腺、卵巢附件 6 行的 ODS_SQL 为空，本脚本按标签需求落地 8 个标志：
--    检查部位与结论支撑 CDU_THYR_EXAM_FLAG、CDU_THYR_NOD_FLAG、CDU_OV_ADN_EXAM_FLAG、CDU_OV_ADN_LES_FLAG，
--    病理对照链路支撑 4 个送病理与病理一致标志，见 ORIGINAL_FLAG_LOGIC。
-- 8. 乳腺 BI-RADS 分级编码与说明无结构化来源：现场 exam_report 只有结论自由文本，
--    目标列 breast_birads_no、breast_birads_name 不写入（目标列允许为空），见 UNMAPPED_FIELDS。
-- ============================================================
-- UNMAPPED_FIELDS：breast_birads_no、breast_birads_name。
-- 指标清单只要求“乳腺病变超声报告中行 BI-RADS 分类”这一标志，未提供分级值域与来源字段，
-- 现场也无 BI-RADS 结构化列，故不按结论文本猜测分级，两个目标列不写入。
-- ============================================================
-- ORIGINAL_FLAG_LOGIC：本轮按原始 60 脚本补齐 5 个原默认值标签列，不再输出固定默认值。
-- 1. ABNORMAL_FLAG（原脚本固定 98176，无原始口径，本轮按报告结果自建口径）：
--    98175 = 结构化阳性（neg_pos_code = '383927'），或结论命中异常描述；
--    98176 = 结论为“未见异常”类正常描述、或未命中异常描述。
--    判定顺序固定为 结构化阳性、正常描述、异常描述、否值。
--    正常描述优先于异常词，保证“未见明显异常”“未见明确异常”不会被“异常”二字误判为阳性；
--    结论整体判为阴性（neg_pos_code = '383926'）但文本仍写明占位、狭窄、反流等异常描述的，
--    异常标志按报告内容记 98175，与阳性标志（严格取 383927）保持语义分工。
-- 2. CDU_THYR_NOD_PATH_FLAG（甲状腺结节送病理检查标志）：
--    甲状腺结节标志成立（检查项目含甲状腺且结论含结节、占位）且患者存在病理主报告记 98175。
-- 3. CDU_THYR_DX_PATH_MATCH_FLAG（甲状腺超声诊断与病理一致标志）：
--    甲状腺结节送病理成立且病理诊断 diag_content 含甲状腺记 98175。
-- 4. CDU_OV_ADN_LES_PATH_FLAG（卵巢附件病变送病理检查标志）：
--    卵巢附件病变标志成立（检查项目含卵巢、附件且结论含病变描述）且患者存在病理主报告记 98175。
-- 5. CDU_OV_ADN_DX_PATH_MATCH_FLAG（卵巢附件超声诊断与病理一致标志）：
--    卵巢附件病变送病理成立且病理诊断 diag_content 含卵巢或附件记 98175。
-- PATH_CHAIN_DECISION：病理对照沿用原始 60 脚本的链路与条件，并修正其关联缺陷。
-- 原始脚本用 pis_registration.pis_registration_id 直接等于 pis_exam_report.pis_exam_task_id，
-- 且用目标映射后的机构 id 比对源机构代码，两个条件都不成立，现场 0 行无法暴露。
-- 本轮改为 pis_registration 经 pis_exam_task 关联 pis_exam_report，三表均按 hospital_soid 同域等值，
-- 患者键取 pis_registration.hosp_no 与 exam_task.admission_number（同为病历号）。
-- 病理主报告口径 add_report_flag = 98176 且 report_status_no >= '50'，与病理专业 60 脚本一致。
-- 主报告有效性（is_del、报告状态、补充报告标记）在患者级聚合的 
CASE 内判定，
-- 病理记录被逻辑删除或状态回退时仍会产生患者 key，并以最新 lake_modified_at 触发该患者超声报告重算。
-- PATH_INCREMENT_DECISION：病理三表合计 3 张，再加 exam_task、exam_report 会超过主临时表单段 4 表上限，
-- 因此先独立构建患者级病理 key 临时表 _00_path，主临时表第 7 段由该 key 回连 exam_task、exam_report，
-- 以 path_lake_modified_at 承载病理三表增量，不把 5 张源表放进同一段。
-- 现场 pis_registration、pis_exam_task、pis_exam_report 当前均为 0 行，逻辑接入后当前结果为否值，
-- 病理数据面到数后自动生效，不再需要改脚本。
-- ============================================================
-- DICTIONARY_DECISION：public.basedata_organization 为机构主数据字典，不纳入主临时表增量。
-- 其余参与取数的 ODS 业务表全部纳入增量捕获。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_00_path;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_uss_00_path
(
hospital_soid numeric,
hospital_soid_text varchar(64),
mrn varchar(64),
has_path_report smallint,
has_thyr_path smallint,
has_ov_adn_path smallint,
path_lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_uss_00_path
(
hospital_soid,
hospital_soid_text,
mrn,
has_path_report,
has_thyr_path,
has_ov_adn_path,
path_lake_modified_at
)
SELECT
pr.hospital_soid AS hospital_soid,
     -- 源机构代码，与检查任务同域关联
CAST(pr.hospital_soid AS varchar(64)) AS hospital_soid_text,
     -- 源机构代码文本，用于下游病历号回连
pr.hosp_no AS mrn,
     -- 病理登记病历号，对应检查任务住院病历号
MAX(
CASE
WHEN pr.is_del = 0
AND pt.is_del = 0
AND prp.is_del = 0
AND prp.add_report_flag = 98176
AND prp.report_status_no >= '50'
THEN 1
ELSE 0
END
) AS has_path_report,
     -- 存在有效病理主报告计 1
MAX(
CASE
WHEN pr.is_del = 0
AND pt.is_del = 0
AND prp.is_del = 0
AND prp.add_report_flag = 98176
AND prp.report_status_no >= '50'
AND COALESCE(prp.diag_content,
     '') LIKE '%甲状腺%'
THEN 1
ELSE 0
END
) AS has_thyr_path,
     -- 有效病理主报告诊断含甲状腺计 1
MAX(
CASE
WHEN pr.is_del = 0
AND pt.is_del = 0
AND prp.is_del = 0
AND prp.add_report_flag = 98176
AND prp.report_status_no >= '50'
AND (
COALESCE(prp.diag_content,
     '') LIKE '%卵巢%'
OR COALESCE(prp.diag_content,
     '') LIKE '%附件%'
)
THEN 1
ELSE 0
END
) AS has_ov_adn_path,
     -- 有效病理主报告诊断含卵巢或附件计 1
MAX(GREATEST(pr.lake_modified_at,
     pt.lake_modified_at,
     prp.lake_modified_at)) AS path_lake_modified_at -- 病理三表最新更新时间，承载增量
FROM ods_wn_ris.pis_registration pr
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report prp
ON pt.pis_exam_task_id = prp.pis_exam_task_id
AND pt.hospital_soid = prp.hospital_soid
GROUP BY
pr.hospital_soid,
pr.hosp_no
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_00_path_key
ON tmp.tmp_medtech_ris_qctag_rpt_uss_00_path
(
hospital_soid,
mrn
);
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_00_path_mrn
ON tmp.tmp_medtech_ris_qctag_rpt_uss_00_path
(
mrn,
hospital_soid_text
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_main;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_uss_main
(
medtech_rpt_id varchar(64),
exam_report_id numeric,
exam_task_id numeric,
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_uss_main
(
medtech_rpt_id,
exam_report_id,
exam_task_id,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid
)
SELECT DISTINCT
'WN:' || CAST(r.exam_report_id AS varchar(64)) AS medtech_rpt_id,
r.exam_report_id AS exam_report_id,
t.exam_task_id AS exam_task_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_no,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
CAST(org.id AS varchar(64)) AS hospital_soid,
'WN_USS' AS sys_soid
FROM ods_wn_ris.exam_task t
INNER JOIN ods_wn_ris.exam_report r
ON r.exam_task_id = t.exam_task_id
LEFT JOIN public.basedata_organization org
ON CAST(t.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
'WN:' || CAST(r.exam_report_id AS varchar(64)) AS medtech_rpt_id,
r.exam_report_id AS exam_report_id,
t.exam_task_id AS exam_task_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_no,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
CAST(org.id AS varchar(64)) AS hospital_soid,
'WN_USS' AS sys_soid
FROM ods_wn_ris.exam_task t
INNER JOIN ods_wn_ris.exam_report r
ON r.exam_task_id = t.exam_task_id
INNER JOIN ods_wn_ris.exam_encounter e
ON e.exam_encounter_id = t.exam_encounter_id
LEFT JOIN public.basedata_organization org
ON CAST(t.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
e.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
'WN:' || CAST(r.exam_report_id AS varchar(64)) AS medtech_rpt_id,
r.exam_report_id AS exam_report_id,
t.exam_task_id AS exam_task_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_no,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
CAST(org.id AS varchar(64)) AS hospital_soid,
'WN_USS' AS sys_soid
FROM ods_wn_ris.exam_task t
INNER JOIN ods_wn_ris.exam_report r
ON r.exam_task_id = t.exam_task_id
INNER JOIN ods_wn_ris.exam_critical_values cv
ON cv.exam_task_id = t.exam_task_id
LEFT JOIN public.basedata_organization org
ON CAST(t.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
cv.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
'WN:' || CAST(r.exam_report_id AS varchar(64)) AS medtech_rpt_id,
r.exam_report_id AS exam_report_id,
t.exam_task_id AS exam_task_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_no,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
CAST(org.id AS varchar(64)) AS hospital_soid,
'WN_USS' AS sys_soid
FROM ods_wn_ris.exam_task t
INNER JOIN ods_wn_ris.exam_report r
ON r.exam_task_id = t.exam_task_id
INNER JOIN ods_wn_ris.exam_register_item ri
ON ri.exam_task_id = t.exam_task_id
LEFT JOIN public.basedata_organization org
ON CAST(t.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ri.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
'WN:' || CAST(r.exam_report_id AS varchar(64)) AS medtech_rpt_id,
r.exam_report_id AS exam_report_id,
t.exam_task_id AS exam_task_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_no,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
CAST(org.id AS varchar(64)) AS hospital_soid,
'WN_USS' AS sys_soid
FROM ods_wn_ris.exam_task t
INNER JOIN ods_wn_ris.exam_report r
ON r.exam_task_id = t.exam_task_id
INNER JOIN ods_wn_ris.exam_qc_record qc
ON qc.exam_task_id = t.exam_task_id
LEFT JOIN public.basedata_organization org
ON CAST(t.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
qc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
'WN:' || CAST(r.exam_report_id AS varchar(64)) AS medtech_rpt_id,
r.exam_report_id AS exam_report_id,
t.exam_task_id AS exam_task_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_no,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
CAST(org.id AS varchar(64)) AS hospital_soid,
'WN_USS' AS sys_soid
FROM ods_wn_ris.exam_task t
INNER JOIN ods_wn_ris.exam_report r
ON r.exam_task_id = t.exam_task_id
INNER JOIN ods_wn_ris.exam_diag_treat dt
ON dt.exam_task_id = t.exam_task_id
INNER JOIN ods_wn_ris.exam_diag_treat_result dtr
ON dtr.exam_diag_treat_id = dt.exam_diag_treat_id
LEFT JOIN public.basedata_organization org
ON CAST(t.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
dt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR dtr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
'WN:' || CAST(r.exam_report_id AS varchar(64)) AS medtech_rpt_id,
r.exam_report_id AS exam_report_id,
t.exam_task_id AS exam_task_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_no,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
CAST(org.id AS varchar(64)) AS hospital_soid,
'WN_USS' AS sys_soid
FROM tmp.tmp_medtech_ris_qctag_rpt_uss_00_path pk
INNER JOIN ods_wn_ris.exam_task t
ON pk.mrn = t.admission_number
AND pk.hospital_soid = t.hospital_soid
INNER JOIN ods_wn_ris.exam_report r
ON r.exam_task_id = t.exam_task_id
LEFT JOIN public.basedata_organization org
ON CAST(t.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
pk.path_lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_main_key
ON tmp.tmp_medtech_ris_qctag_rpt_uss_main
(
medtech_rpt_id,
sys_soid,
hosp_scope_soid
);
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_main_task
ON tmp.tmp_medtech_ris_qctag_rpt_uss_main
(
exam_task_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_01_base;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_uss_01_base
(
medtech_rpt_id varchar(64),
medtech_rpt_no varchar(64),
enc_reg_seq_no varchar(64),
mrn varchar(64),
exam_start_at timestamp,
exam_end_at timestamp,
exam_report_id numeric,
exam_task_id numeric,
encounter_type_no varchar(32),
apply_at timestamp,
review_at timestamp,
neg_pos_code varchar(10),
exam_conclusion_plain_text text,
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_uss_01_base
(
medtech_rpt_id,
medtech_rpt_no,
enc_reg_seq_no,
mrn,
exam_start_at,
exam_end_at,
exam_report_id,
exam_task_id,
encounter_type_no,
apply_at,
review_at,
neg_pos_code,
exam_conclusion_plain_text,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
created_at,
modified_at,
source_table_created_at
)
SELECT
m.medtech_rpt_id AS medtech_rpt_id,
m.medtech_rpt_id AS medtech_rpt_no,
e.enc_reg_seq_no AS enc_reg_seq_no,
CAST(NULLIF(t.admission_number,
     '') AS varchar(64)) AS mrn,
COALESCE(t.exam_start_at,
     t.register_at) AS exam_start_at,
t.exam_completion_at AS exam_end_at,
m.exam_report_id AS exam_report_id,
t.exam_task_id AS exam_task_id,
t.encounter_type_no AS encounter_type_no,
t.apply_at AS apply_at,
r.review_at AS review_at,
r.neg_pos_code AS neg_pos_code,
r.exam_conclusion_plain_text AS exam_conclusion_plain_text,
m.hospital_area_id AS hospital_area_id,
m.hospital_area_no AS hospital_area_no,
m.hosp_scope_soid AS hosp_scope_soid,
m.hospital_soid AS hospital_soid,
m.sys_soid AS sys_soid,
r.created_at AS created_at,
r.modified_at AS modified_at,
CAST(r.lake_modified_at AS varchar(64)) AS source_table_created_at
FROM tmp.tmp_medtech_ris_qctag_rpt_uss_main m
INNER JOIN ods_wn_ris.exam_report r
ON r.exam_report_id = m.exam_report_id
INNER JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = m.exam_task_id
LEFT JOIN ods_wn_ris.exam_encounter e
ON e.exam_encounter_id = t.exam_encounter_id
AND e.is_del = 0
WHERE
t.is_del = 0
AND r.is_del = 0
AND t.system_source_no = 'UIS'
AND t.exam_task_status >= 50
AND t.encounter_type_no IN ('138138',
     '138139',
     '145235')
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_01_base_key
ON tmp.tmp_medtech_ris_qctag_rpt_uss_01_base
(
medtech_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_02_item;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_uss_02_item
(
medtech_rpt_id varchar(64),
breast_item_flag smallint,
carotid_item_flag smallint,
thyroid_item_flag smallint,
ovary_item_flag smallint,
prenatal_item_flag smallint
);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_uss_02_item
(
medtech_rpt_id,
breast_item_flag,
carotid_item_flag,
thyroid_item_flag,
ovary_item_flag,
prenatal_item_flag
)
SELECT
m.medtech_rpt_id AS medtech_rpt_id,
MAX(
CASE
WHEN ri.exam_item_name LIKE '%乳腺%'
OR ri.position_name LIKE '%乳腺%'
THEN 1
ELSE 0
END
) AS breast_item_flag,
MAX(
CASE
WHEN ri.exam_item_name LIKE '%颈动脉%'
OR ri.position_name LIKE '%颈动脉%'
THEN 1
ELSE 0
END
) AS carotid_item_flag,
MAX(
CASE
WHEN ri.exam_item_name LIKE '%甲状腺%'
OR ri.position_name LIKE '%甲状腺%'
THEN 1
ELSE 0
END
) AS thyroid_item_flag,
MAX(
CASE
WHEN ri.exam_item_name LIKE '%卵巢%'
OR ri.exam_item_name LIKE '%附件%'
OR ri.position_name LIKE '%卵巢%'
OR ri.position_name LIKE '%附件%'
THEN 1
ELSE 0
END
) AS ovary_item_flag,
MAX(
CASE
WHEN ri.exam_item_name LIKE '%产前%筛选%'
OR ri.position_name LIKE '%产前%筛选%'
THEN 1
ELSE 0
END
) AS prenatal_item_flag
FROM tmp.tmp_medtech_ris_qctag_rpt_uss_main m
INNER JOIN ods_wn_ris.exam_register_item ri
ON ri.exam_task_id = m.exam_task_id
WHERE
ri.is_del = 0
GROUP BY
m.medtech_rpt_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_02_item_key
ON tmp.tmp_medtech_ris_qctag_rpt_uss_02_item
(
medtech_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_03_critical;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_uss_03_critical
(
medtech_rpt_id varchar(64),
critical_flag smallint,
critical_at timestamp,
circulate_flag smallint,
circulate_at timestamp,
in10m_flag smallint
);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_uss_03_critical
(
medtech_rpt_id,
critical_flag,
critical_at,
circulate_flag,
circulate_at,
in10m_flag
)
SELECT
m.medtech_rpt_id AS medtech_rpt_id,
MAX(
CASE
WHEN cv.critical_values_status >= 399282034
THEN 1
ELSE 0
END
) AS critical_flag,
MIN(
CASE
WHEN cv.critical_values_status >= 399282034
THEN cv.created_at
END
) AS critical_at,
MAX(
CASE
WHEN cv.critical_values_status >= 399282034
AND cv.dept_confirm_at IS NOT NULL
THEN 1
ELSE 0
END
) AS circulate_flag,
MAX(
CASE
WHEN cv.critical_values_status >= 399282034
THEN cv.dept_confirm_at
END
) AS circulate_at,
MAX(
CASE
WHEN cv.critical_values_status >= 399282034
AND cv.publish_at IS NOT NULL
AND cv.dept_confirm_at IS NOT NULL
AND (cv.dept_confirm_at - cv.publish_at) <= INTERVAL '10 minute'
THEN 1
ELSE 0
END
) AS in10m_flag
FROM tmp.tmp_medtech_ris_qctag_rpt_uss_main m
INNER JOIN ods_wn_ris.exam_critical_values cv
ON cv.exam_task_id = m.exam_task_id
WHERE
cv.is_del = 0
AND cv.system_source_no = 'UIS'
GROUP BY
m.medtech_rpt_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_03_critical_key
ON tmp.tmp_medtech_ris_qctag_rpt_uss_03_critical
(
medtech_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_04_qc;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_uss_04_qc
(
medtech_rpt_id varchar(64),
qualified_flag smallint
);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_uss_04_qc
(
medtech_rpt_id,
qualified_flag
)
SELECT
m.medtech_rpt_id AS medtech_rpt_id,
MAX(
CASE
WHEN qc.qc_record_status_no = 'qc_status_finish'
AND qc.qc_group_category_no = 'qc_category_bg'
AND qc.qc_group_evaluation_no IN ('qc_level_a',
     'qc_level_b',
     'qc_level_c')
THEN 1
ELSE 0
END
) AS qualified_flag
FROM tmp.tmp_medtech_ris_qctag_rpt_uss_main m
INNER JOIN ods_wn_ris.exam_qc_record qc
ON qc.exam_task_id = m.exam_task_id
WHERE
qc.is_del = 0
AND qc.system_source_no = 'UIS'
GROUP BY
m.medtech_rpt_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_04_qc_key
ON tmp.tmp_medtech_ris_qctag_rpt_uss_04_qc
(
medtech_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_05_dx;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_uss_05_dx
(
medtech_rpt_id varchar(64),
has_zd_ref smallint,
match_zd_ref smallint,
has_rx_ref smallint,
match_rx_ref smallint,
has_jdm_ref smallint,
match_jdm_ref smallint,
has_interpose smallint,
interpose_com smallint,
fetal_abn smallint
);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_uss_05_dx
(
medtech_rpt_id,
has_zd_ref,
match_zd_ref,
has_rx_ref,
match_rx_ref,
has_jdm_ref,
match_jdm_ref,
has_interpose,
interpose_com,
fetal_abn
)
SELECT
m.medtech_rpt_id AS medtech_rpt_id,
MAX(
CASE
WHEN dtr.diag_treat_item_no = 'ZDFHSFJG'
AND COALESCE(dtr.diag_treat_item_result,
     '') <> ''
THEN 1
ELSE 0
END
) AS has_zd_ref,
MAX(
CASE
WHEN dtr.diag_treat_item_no = 'ZDFHSFJG'
AND dtr.diag_treat_item_result IN ('符合',
     '基本符合')
THEN 1
ELSE 0
END
) AS match_zd_ref,
MAX(
CASE
WHEN dtr.diag_treat_item_no = 'RXZWZDSFJG'
AND COALESCE(dtr.diag_treat_item_result,
     '') <> ''
THEN 1
ELSE 0
END
) AS has_rx_ref,
MAX(
CASE
WHEN dtr.diag_treat_item_no = 'RXZWZDSFJG'
AND dtr.diag_treat_item_result IN ('符合',
     '基本符合')
THEN 1
ELSE 0
END
) AS match_rx_ref,
MAX(
CASE
WHEN dtr.diag_treat_item_no = 'JDMXZZDSFJG'
AND COALESCE(dtr.diag_treat_item_result,
     '') <> ''
THEN 1
ELSE 0
END
) AS has_jdm_ref,
MAX(
CASE
WHEN dtr.diag_treat_item_no = 'JDMXZZDSFJG'
AND dtr.diag_treat_item_result IN ('符合',
     '基本符合')
THEN 1
ELSE 0
END
) AS match_jdm_ref,
MAX(
CASE
WHEN dtr.diag_treat_item_no = 'CSJRZYBFZ'
AND COALESCE(dtr.diag_treat_item_result,
     '') <> ''
THEN 1
ELSE 0
END
) AS has_interpose,
MAX(
CASE
WHEN dtr.diag_treat_item_no = 'CSJRZYBFZ'
AND COALESCE(dtr.diag_treat_item_result,
     '') <> ''
AND dtr.diag_treat_item_result <> '无'
THEN 1
ELSE 0
END
) AS interpose_com,
MAX(
CASE
WHEN dtr.diag_treat_item_no = 'TEZDZSXJX'
AND dtr.diag_treat_item_result IN (
'无脑儿',
'严重脑膨出',
'严重的开放性脊柱裂',
'严重的胸腹壁缺损内脏外翻',
'单腔心',
'致死性软骨发育不全'
)
THEN 1
ELSE 0
END
) AS fetal_abn
FROM tmp.tmp_medtech_ris_qctag_rpt_uss_main m
INNER JOIN ods_wn_ris.exam_diag_treat dt
ON dt.exam_task_id = m.exam_task_id
INNER JOIN ods_wn_ris.exam_diag_treat_result dtr
ON dtr.exam_diag_treat_id = dt.exam_diag_treat_id
WHERE
dt.is_del = 0
AND dtr.is_del = 0
AND dtr.system_source_no = 'UIS'
GROUP BY
m.medtech_rpt_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_05_dx_key
ON tmp.tmp_medtech_ris_qctag_rpt_uss_05_dx
(
medtech_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_07_path;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_uss_07_path
(
medtech_rpt_id varchar(64),
thyr_nod_path smallint,
thyr_dx_path smallint,
ov_adn_les_path smallint,
ov_adn_dx_path smallint
);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_uss_07_path
(
medtech_rpt_id,
thyr_nod_path,
thyr_dx_path,
ov_adn_les_path,
ov_adn_dx_path
)
SELECT
b.medtech_rpt_id AS medtech_rpt_id,
     -- 医技报告标识
CASE
WHEN COALESCE(i.thyroid_item_flag,
     0) = 1
AND (
COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%结节%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%占位%'
)
AND COALESCE(pk.has_path_report,
     0) = 1
THEN 1
ELSE 0
END AS thyr_nod_path,
     -- 甲状腺结节送病理，甲状腺结节标志成立且患者存在病理主报告
CASE
WHEN COALESCE(i.thyroid_item_flag,
     0) = 1
AND (
COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%结节%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%占位%'
)
AND COALESCE(pk.has_path_report,
     0) = 1
AND COALESCE(pk.has_thyr_path,
     0) = 1
THEN 1
ELSE 0
END AS thyr_dx_path,
     -- 甲状腺诊断与病理一致，送病理成立且病理诊断含甲状腺
CASE
WHEN COALESCE(i.ovary_item_flag,
     0) = 1
AND (
COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%卵巢%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%附件%'
)
AND (
COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%病变%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%占位%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%囊肿%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%肿块%'
)
AND COALESCE(pk.has_path_report,
     0) = 1
THEN 1
ELSE 0
END AS ov_adn_les_path,
     -- 卵巢附件病变送病理，病变标志成立且患者存在病理主报告
CASE
WHEN COALESCE(i.ovary_item_flag,
     0) = 1
AND (
COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%卵巢%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%附件%'
)
AND (
COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%病变%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%占位%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%囊肿%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%肿块%'
)
AND COALESCE(pk.has_path_report,
     0) = 1
AND COALESCE(pk.has_ov_adn_path,
     0) = 1
THEN 1
ELSE 0
END AS ov_adn_dx_path -- 卵巢附件诊断与病理一致，送病理成立且病理诊断含卵巢或附件
FROM tmp.tmp_medtech_ris_qctag_rpt_uss_01_base b
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_uss_02_item i
ON i.medtech_rpt_id = b.medtech_rpt_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_uss_00_path pk
ON pk.mrn = b.mrn
AND pk.hospital_soid_text = b.hospital_area_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_07_path_key
ON tmp.tmp_medtech_ris_qctag_rpt_uss_07_path
(
medtech_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_06_flags;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_uss_06_flags
(
medtech_rpt_id varchar(64),
abnormal_flag varchar(8),
critical_flag varchar(8),
critical_at timestamp,
critical_circulate_flag varchar(8),
critical_circulate_at timestamp,
critical_circulate_in10m_flag varchar(8),
positive_flag varchar(8),
exam_complete_48h_flag varchar(8),
breast_flag varchar(8),
breast_lesion_flg varchar(8),
breast_birads_flag varchar(8),
cdu_breastmass_diag_flag varchar(8),
cdu_breastmass_diag_valid_flag varchar(8),
cdu_interpose_flag varchar(8),
cdu_interpose_com_flag varchar(8),
cdu_qualified_flag varchar(8),
cdu_puerpera_flag varchar(8),
cdu_fetal_abn_flag varchar(8),
cdu_cas50_flag varchar(8),
cdu_cas50_diagfit_flag varchar(8),
us_gs_match_flg varchar(8),
gs_ref_flag varchar(8),
us_path_match_flg varchar(8),
us_has_ref_diag_flg varchar(8),
cdu_thyr_exam_flag varchar(8),
cdu_thyr_nod_flag varchar(8),
cdu_thyr_nod_path_flag varchar(8),
cdu_thyr_dx_path_match_flag varchar(8),
cdu_ov_adn_exam_flag varchar(8),
cdu_ov_adn_les_flag varchar(8),
cdu_ov_adn_les_path_flag varchar(8),
cdu_ov_adn_dx_path_match_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_uss_06_flags
(
medtech_rpt_id,
abnormal_flag,
critical_flag,
critical_at,
critical_circulate_flag,
critical_circulate_at,
critical_circulate_in10m_flag,
positive_flag,
exam_complete_48h_flag,
breast_flag,
breast_lesion_flg,
breast_birads_flag,
cdu_breastmass_diag_flag,
cdu_breastmass_diag_valid_flag,
cdu_interpose_flag,
cdu_interpose_com_flag,
cdu_qualified_flag,
cdu_puerpera_flag,
cdu_fetal_abn_flag,
cdu_cas50_flag,
cdu_cas50_diagfit_flag,
us_gs_match_flg,
gs_ref_flag,
us_path_match_flg,
us_has_ref_diag_flg,
cdu_thyr_exam_flag,
cdu_thyr_nod_flag,
cdu_thyr_nod_path_flag,
cdu_thyr_dx_path_match_flag,
cdu_ov_adn_exam_flag,
cdu_ov_adn_les_flag,
cdu_ov_adn_les_path_flag,
cdu_ov_adn_dx_path_match_flag
)
SELECT
b.medtech_rpt_id AS medtech_rpt_id,
CASE
WHEN b.neg_pos_code = '383927'
THEN '98175'
WHEN COALESCE(b.exam_conclusion_plain_text,
     '') ~ '未见(明显|明确|明显性)?异常'
THEN '98176'
WHEN COALESCE(b.exam_conclusion_plain_text,
     '') ~ '异常|占位|结节|囊肿|肿块|肿物|肿瘤|结石|狭窄|钙化|积液|增厚|肿大|炎症|骨折|出血|血肿|破裂|扩张|反流|硬化|息肉|增生|病变|阳性|梗死|栓塞|脱位|疝|畸形|水肿|气胸|脓肿|包虫|赘生物|脱垂|肥大|闭锁'
THEN '98175'
ELSE '98176'
END AS abnormal_flag,
CASE
WHEN COALESCE(c.critical_flag,
     0) = 1
THEN '98175'
ELSE '98176'
END AS critical_flag,
c.critical_at AS critical_at,
CASE
WHEN COALESCE(c.circulate_flag,
     0) = 1
THEN '98175'
ELSE '98176'
END AS critical_circulate_flag,
c.circulate_at AS critical_circulate_at,
CASE
WHEN COALESCE(c.in10m_flag,
     0) = 1
THEN '98175'
ELSE '98176'
END AS critical_circulate_in10m_flag,
CASE
WHEN b.neg_pos_code = '383927'
THEN '98175'
ELSE '98176'
END AS positive_flag,
CASE
WHEN b.encounter_type_no = '145235'
AND b.apply_at IS NOT NULL
AND b.review_at IS NOT NULL
AND (b.review_at - b.apply_at) <= INTERVAL '2880 minute'
THEN '98175'
ELSE '98176'
END AS exam_complete_48h_flag,
CASE
WHEN COALESCE(i.breast_item_flag,
     0) = 1
THEN '98175'
ELSE '98176'
END AS breast_flag,
CASE
WHEN COALESCE(i.breast_item_flag,
     0) = 1
THEN '98175'
ELSE '98176'
END AS breast_lesion_flg,
CASE
WHEN COALESCE(i.breast_item_flag,
     0) = 1
AND COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%BI-RADS%'
THEN '98175'
ELSE '98176'
END AS breast_birads_flag,
CASE
WHEN COALESCE(i.breast_item_flag,
     0) = 1
AND COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%占位%'
THEN '98175'
ELSE '98176'
END AS cdu_breastmass_diag_flag,
CASE
WHEN COALESCE(i.breast_item_flag,
     0) = 1
AND COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%占位%'
AND COALESCE(d.match_rx_ref,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_breastmass_diag_valid_flag,
CASE
WHEN COALESCE(d.has_interpose,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_interpose_flag,
CASE
WHEN COALESCE(d.interpose_com,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_interpose_com_flag,
CASE
WHEN COALESCE(q.qualified_flag,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_qualified_flag,
CASE
WHEN COALESCE(i.prenatal_item_flag,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_puerpera_flag,
CASE
WHEN COALESCE(d.fetal_abn,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_fetal_abn_flag,
CASE
WHEN COALESCE(i.carotid_item_flag,
     0) = 1
AND COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%狭窄%'
THEN '98175'
ELSE '98176'
END AS cdu_cas50_flag,
CASE
WHEN COALESCE(d.match_jdm_ref,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_cas50_diagfit_flag,
CASE
WHEN COALESCE(d.match_zd_ref,
     0) = 1
THEN '98175'
ELSE '98176'
END AS us_gs_match_flg,
CASE
WHEN COALESCE(d.has_zd_ref,
     0) = 1
THEN '98175'
ELSE '98176'
END AS gs_ref_flag,
CASE
WHEN COALESCE(d.match_zd_ref,
     0) = 1
OR COALESCE(d.match_rx_ref,
     0) = 1
OR COALESCE(d.match_jdm_ref,
     0) = 1
THEN '98175'
ELSE '98176'
END AS us_path_match_flg,
CASE
WHEN COALESCE(d.has_zd_ref,
     0) = 1
OR COALESCE(d.has_rx_ref,
     0) = 1
OR COALESCE(d.has_jdm_ref,
     0) = 1
THEN '98175'
ELSE '98176'
END AS us_has_ref_diag_flg,
CASE
WHEN COALESCE(i.thyroid_item_flag,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_thyr_exam_flag,
CASE
WHEN COALESCE(i.thyroid_item_flag,
     0) = 1
AND (
COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%结节%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%占位%'
)
THEN '98175'
ELSE '98176'
END AS cdu_thyr_nod_flag,
CASE
WHEN COALESCE(p.thyr_nod_path,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_thyr_nod_path_flag,
CASE
WHEN COALESCE(p.thyr_dx_path,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_thyr_dx_path_match_flag,
CASE
WHEN COALESCE(i.ovary_item_flag,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_ov_adn_exam_flag,
CASE
WHEN COALESCE(i.ovary_item_flag,
     0) = 1
AND (
COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%卵巢%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%附件%'
)
AND (
COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%病变%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%占位%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%囊肿%'
OR COALESCE(b.exam_conclusion_plain_text,
     '') LIKE '%肿块%'
)
THEN '98175'
ELSE '98176'
END AS cdu_ov_adn_les_flag,
CASE
WHEN COALESCE(p.ov_adn_les_path,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_ov_adn_les_path_flag,
CASE
WHEN COALESCE(p.ov_adn_dx_path,
     0) = 1
THEN '98175'
ELSE '98176'
END AS cdu_ov_adn_dx_path_match_flag
FROM tmp.tmp_medtech_ris_qctag_rpt_uss_01_base b
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_uss_02_item i
ON i.medtech_rpt_id = b.medtech_rpt_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_uss_03_critical c
ON c.medtech_rpt_id = b.medtech_rpt_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_uss_04_qc q
ON q.medtech_rpt_id = b.medtech_rpt_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_uss_05_dx d
ON d.medtech_rpt_id = b.medtech_rpt_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_uss_07_path p
ON p.medtech_rpt_id = b.medtech_rpt_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_06_flags_key
ON tmp.tmp_medtech_ris_qctag_rpt_uss_06_flags
(
medtech_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_99_final;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_uss_99_final
(
medtech_rpt_id varchar(64),
medtech_rpt_no varchar(64),
enc_reg_seq_no varchar(64),
mrn varchar(64),
exam_start_at timestamp,
exam_end_at timestamp,
abnormal_flag varchar(8),
critical_flag varchar(8),
critical_at timestamp,
critical_circulate_flag varchar(8),
critical_circulate_at timestamp,
critical_circulate_in10m_flag varchar(8),
positive_flag varchar(8),
exam_complete_48h_flag varchar(8),
breast_flag varchar(8),
breast_lesion_flg varchar(8),
breast_birads_flag varchar(8),
cdu_breastmass_diag_flag varchar(8),
cdu_breastmass_diag_valid_flag varchar(8),
cdu_interpose_flag varchar(8),
cdu_interpose_com_flag varchar(8),
cdu_qualified_flag varchar(8),
cdu_puerpera_flag varchar(8),
cdu_fetal_abn_flag varchar(8),
cdu_cas50_flag varchar(8),
cdu_cas50_diagfit_flag varchar(8),
us_gs_match_flg varchar(8),
gs_ref_flag varchar(8),
us_path_match_flg varchar(8),
us_has_ref_diag_flg varchar(8),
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
cdu_thyr_exam_flag varchar(8),
cdu_thyr_nod_flag varchar(8),
cdu_thyr_nod_path_flag varchar(8),
cdu_thyr_dx_path_match_flag varchar(8),
cdu_ov_adn_exam_flag varchar(8),
cdu_ov_adn_les_flag varchar(8),
cdu_ov_adn_les_path_flag varchar(8),
cdu_ov_adn_dx_path_match_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_uss_99_final
(
medtech_rpt_id,
medtech_rpt_no,
enc_reg_seq_no,
mrn,
exam_start_at,
exam_end_at,
abnormal_flag,
critical_flag,
critical_at,
critical_circulate_flag,
critical_circulate_at,
critical_circulate_in10m_flag,
positive_flag,
exam_complete_48h_flag,
breast_flag,
breast_lesion_flg,
breast_birads_flag,
cdu_breastmass_diag_flag,
cdu_breastmass_diag_valid_flag,
cdu_interpose_flag,
cdu_interpose_com_flag,
cdu_qualified_flag,
cdu_puerpera_flag,
cdu_fetal_abn_flag,
cdu_cas50_flag,
cdu_cas50_diagfit_flag,
us_gs_match_flg,
gs_ref_flag,
us_path_match_flg,
us_has_ref_diag_flg,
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
cdu_thyr_exam_flag,
cdu_thyr_nod_flag,
cdu_thyr_nod_path_flag,
cdu_thyr_dx_path_match_flag,
cdu_ov_adn_exam_flag,
cdu_ov_adn_les_flag,
cdu_ov_adn_les_path_flag,
cdu_ov_adn_dx_path_match_flag
)
SELECT
b.medtech_rpt_id AS medtech_rpt_id,
b.medtech_rpt_no AS medtech_rpt_no,
b.enc_reg_seq_no AS enc_reg_seq_no,
b.mrn AS mrn,
b.exam_start_at AS exam_start_at,
b.exam_end_at AS exam_end_at,
f.abnormal_flag AS abnormal_flag,
f.critical_flag AS critical_flag,
f.critical_at AS critical_at,
f.critical_circulate_flag AS critical_circulate_flag,
f.critical_circulate_at AS critical_circulate_at,
f.critical_circulate_in10m_flag AS critical_circulate_in10m_flag,
f.positive_flag AS positive_flag,
f.exam_complete_48h_flag AS exam_complete_48h_flag,
f.breast_flag AS breast_flag,
f.breast_lesion_flg AS breast_lesion_flg,
f.breast_birads_flag AS breast_birads_flag,
f.cdu_breastmass_diag_flag AS cdu_breastmass_diag_flag,
f.cdu_breastmass_diag_valid_flag AS cdu_breastmass_diag_valid_flag,
f.cdu_interpose_flag AS cdu_interpose_flag,
f.cdu_interpose_com_flag AS cdu_interpose_com_flag,
f.cdu_qualified_flag AS cdu_qualified_flag,
f.cdu_puerpera_flag AS cdu_puerpera_flag,
f.cdu_fetal_abn_flag AS cdu_fetal_abn_flag,
f.cdu_cas50_flag AS cdu_cas50_flag,
f.cdu_cas50_diagfit_flag AS cdu_cas50_diagfit_flag,
f.us_gs_match_flg AS us_gs_match_flg,
f.gs_ref_flag AS gs_ref_flag,
f.us_path_match_flg AS us_path_match_flg,
f.us_has_ref_diag_flg AS us_has_ref_diag_flg,
b.hospital_area_id AS hospital_area_id,
b.hospital_area_no AS hospital_area_no,
b.hosp_scope_soid AS hosp_scope_soid,
b.hospital_soid AS hospital_soid,
b.sys_soid AS sys_soid,
CAST(0 AS smallint) AS is_del,
b.created_at AS created_at,
b.modified_at AS modified_at,
'USS_ODS_WN_V2' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
b.source_table_created_at AS source_table_created_at,
CAST(CAST(NOW() AS TIMESTAMP) AS varchar(64)) AS local_table_created_at,
f.cdu_thyr_exam_flag AS cdu_thyr_exam_flag,
f.cdu_thyr_nod_flag AS cdu_thyr_nod_flag,
f.cdu_thyr_nod_path_flag AS cdu_thyr_nod_path_flag,
f.cdu_thyr_dx_path_match_flag AS cdu_thyr_dx_path_match_flag,
f.cdu_ov_adn_exam_flag AS cdu_ov_adn_exam_flag,
f.cdu_ov_adn_les_flag AS cdu_ov_adn_les_flag,
f.cdu_ov_adn_les_path_flag AS cdu_ov_adn_les_path_flag,
f.cdu_ov_adn_dx_path_match_flag AS cdu_ov_adn_dx_path_match_flag
FROM tmp.tmp_medtech_ris_qctag_rpt_uss_01_base b
INNER JOIN tmp.tmp_medtech_ris_qctag_rpt_uss_06_flags f
ON f.medtech_rpt_id = b.medtech_rpt_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_uss_99_final_key
ON tmp.tmp_medtech_ris_qctag_rpt_uss_99_final
(
medtech_rpt_id,
sys_soid,
hosp_scope_soid
);
DELETE 
FROM public.MEDTECH_RIS_QCTAG_RPT_USS t
USING tmp.tmp_medtech_ris_qctag_rpt_uss_main m
WHERE
t.medtech_rpt_id = m.medtech_rpt_id
AND t.hosp_scope_soid = m.hosp_scope_soid
AND t.sys_soid = m.sys_soid
;
INSERT INTO public.MEDTECH_RIS_QCTAG_RPT_USS
(
medtech_rpt_id,
medtech_rpt_no,
enc_reg_seq_no,
mrn,
exam_start_at,
exam_end_at,
abnormal_flag,
critical_flag,
critical_at,
critical_circulate_flag,
critical_circulate_at,
critical_circulate_in10m_flag,
positive_flag,
exam_complete_48h_flag,
breast_flag,
breast_lesion_flg,
breast_birads_flag,
cdu_breastmass_diag_flag,
cdu_breastmass_diag_valid_flag,
cdu_interpose_flag,
cdu_interpose_com_flag,
cdu_qualified_flag,
cdu_puerpera_flag,
cdu_fetal_abn_flag,
cdu_cas50_flag,
cdu_cas50_diagfit_flag,
us_gs_match_flg,
gs_ref_flag,
us_path_match_flg,
us_has_ref_diag_flg,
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
cdu_thyr_exam_flag,
cdu_thyr_nod_flag,
cdu_thyr_nod_path_flag,
cdu_thyr_dx_path_match_flag,
cdu_ov_adn_exam_flag,
cdu_ov_adn_les_flag,
cdu_ov_adn_les_path_flag,
cdu_ov_adn_dx_path_match_flag
)
SELECT
f.medtech_rpt_id AS medtech_rpt_id,
     -- 医技报告标识
f.medtech_rpt_no AS medtech_rpt_no,
     -- 医技报告单号
f.enc_reg_seq_no AS enc_reg_seq_no,
     -- 就诊登记流水号
f.mrn AS mrn,
     -- 门诊住院病历号
f.exam_start_at AS exam_start_at,
     -- 检查开始时间
f.exam_end_at AS exam_end_at,
     -- 检查结束时间
f.abnormal_flag AS abnormal_flag,
     -- 异常标志
f.critical_flag AS critical_flag,
     -- 危急标志
f.critical_at AS critical_at,
     -- 危急值发现时间
f.critical_circulate_flag AS critical_circulate_flag,
     -- 危急值通报标志
f.critical_circulate_at AS critical_circulate_at,
     -- 危急值通报时间
f.critical_circulate_in10m_flag AS critical_circulate_in10m_flag,
     -- 危急值10分钟内通报标志
f.positive_flag AS positive_flag,
     -- 阳性标志
f.exam_complete_48h_flag AS exam_complete_48h_flag,
     -- 48小时内完成检查标志
f.breast_flag AS breast_flag,
     -- 乳腺超声标志
f.breast_lesion_flg AS breast_lesion_flg,
     -- 乳腺病变超声标志
f.breast_birads_flag AS breast_birads_flag,
     -- BIRADS分类标志
f.cdu_breastmass_diag_flag AS cdu_breastmass_diag_flag,
     -- 超声诊断乳腺占位诊断标志
f.cdu_breastmass_diag_valid_flag AS cdu_breastmass_diag_valid_flag,
     -- 超声诊断乳腺占位诊断正确标志
f.cdu_interpose_flag AS cdu_interpose_flag,
     -- 超声介入标志
f.cdu_interpose_com_flag AS cdu_interpose_com_flag,
     -- 超声介入并发症标志
f.cdu_qualified_flag AS cdu_qualified_flag,
     -- 报告合格标志
f.cdu_puerpera_flag AS cdu_puerpera_flag,
     -- 产检超声标志
f.cdu_fetal_abn_flag AS cdu_fetal_abn_flag,
     -- 超声查出胎儿重大致死性畸形标志
f.cdu_cas50_flag AS cdu_cas50_flag,
     -- 超声诊断颈动脉狭窄50%以上标志
f.cdu_cas50_diagfit_flag AS cdu_cas50_diagfit_flag,
     -- 颈动脉狭窄诊断符合标志
f.us_gs_match_flg AS us_gs_match_flg,
     -- 超声与金标准诊断符合标志
f.gs_ref_flag AS gs_ref_flag,
     -- 有金标诊断对照标志
f.us_path_match_flg AS us_path_match_flg,
     -- 超声与病理临床诊断符合标志
f.us_has_ref_diag_flg AS us_has_ref_diag_flg,
     -- 有病理或临床诊断对照标志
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
f.cdu_thyr_exam_flag AS cdu_thyr_exam_flag,
     -- 超声甲状腺检查标志
f.cdu_thyr_nod_flag AS cdu_thyr_nod_flag,
     -- 超声甲状腺结节诊断标志
f.cdu_thyr_nod_path_flag AS cdu_thyr_nod_path_flag,
     -- 甲状腺结节送病理检查标志
f.cdu_thyr_dx_path_match_flag AS cdu_thyr_dx_path_match_flag,
     -- 甲状腺超声诊断与病理一致标志
f.cdu_ov_adn_exam_flag AS cdu_ov_adn_exam_flag,
     -- 超声卵巢附件检查标志
f.cdu_ov_adn_les_flag AS cdu_ov_adn_les_flag,
     -- 超声卵巢附件病变诊断标志
f.cdu_ov_adn_les_path_flag AS cdu_ov_adn_les_path_flag,
     -- 卵巢附件病变送病理检查标志
f.cdu_ov_adn_dx_path_match_flag AS cdu_ov_adn_dx_path_match_flag -- 卵巢附件超声诊断与病理一致标志
FROM tmp.tmp_medtech_ris_qctag_rpt_uss_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_99_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_06_flags;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_07_path;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_05_dx;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_04_qc;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_03_critical;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_02_item;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_01_base;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_uss_00_path;
```

