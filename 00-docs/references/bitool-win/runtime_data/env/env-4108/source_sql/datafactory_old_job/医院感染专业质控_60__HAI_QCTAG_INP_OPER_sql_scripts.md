# 作业: 医院感染专业质控_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job498994823777740802 - HAI_QCTAG_INP_OPER_60)

目标表：PUBLIC.HAI_QCTAG_INP_OPER


```sql
-- ============================================================================
-- HAI_QCTAG_INP_OPER · 院感专项_住院手术记录（HDW 抽取脚本 · 60 版）
-- 口径基线：医院感染管理.xlsx ODS_SQL 列
--   20 SUR_IOP_OPR_SURG_CNT_CW1_ABX_PRV  预防性使用抗菌药物的 I 类切口手术台次
--   21 SUR_IOP_OPR_SURG_CNT_CW1          I 类切口手术台次
--   23 SUR_IOP_OPR_SURG_CNT_CW1_SSI      I 类切口手术部位感染台次
--   24 SUR_IOP_OPR_SURG_CNT_CW1          I 类切口手术台次（感染率分母）
-- 源表：ods_yg.inpat_operation_info_final（手术记录 · 切口等级 / 植入物 / 数据来源）
--       ods_yg.report_fill_main_info / report_infect_base_info
--       ods_yg.report_infect_operation_info（院感报告卡 · 手术关联）
--       ods_yg.inpat_record_antibiosis_medicine_use_info（抗菌药物使用明细）
--       ods_ygjck.hmdb_patient_visit / hmdb_patient_basic_info（患者主档）
--       public.dict_dept / dict_employee / value_set / basedata_organization
-- 结构：main → 01_base → 02_infect → 03_abx → 99_final → DELETE + INSERT
-- ----------------------------------------------------------------------------
-- 口径要点：
--   CW1_FLAG        incision = '0076-001'（I 类切口术语值，非旧版裸 '1'）
--   IMPLANT_FLAG    implant = '1'
--   INFECTED_FLAG   院感报告卡 YG001 已审核（card_status = 2），感染部位属
--                   007001 表浅切口 / 007002 深部切口 / 007003 器官腔隙，
--                   经 report_infect_operation_info 的 operation_num + visit_no
--                   关联到本次手术（#23 分子口径）
--   ABX_PREVENT_FLAG 本次手术存在 operation_flag = 1 且 purpose = 2
--                   的抗菌药物医嘱（围手术期预防用药）；「本次手术」由
--                   医嘱 OPERATION_BEGIN 与手术 begin_date 时间窗绑定（见 03 段注释）
--                   用药目的按「院感系统自带存储过程」参数说明（与 INP_ENC 统一）：
--                     1 = 治疗、2 = 预防、3 = 全部（不分目的）
--                   【2026-11-26 修复 · TFS 266406】原写 purpose IN (1,
     11,
     12)，
--                   依据旧注释引用的码表 383939（1 = 预防）——与 INP_ENC 已确认的
--                   「purpose = 1 为治疗」方向相反，会把治疗医嘱全部误计为预防用药。
--                   现统一为 purpose = 2（预防）；现场实测 purpose=2 共 15,
    992 行
--                   （静滴 14,
    906 / 口服 1,
    085 / 腹腔 1），可正常参与时间窗绑定。
--                   历史：2026-11-16 曾由 (0,
     2) 改为 (1,
     11,
     12)，本次回到 2 并去掉 11/12。
--   一行 = 一台手术（operation_num + visit_no 唯一）
--   增量与分母口径一致：data_source IN (1,
     2)（手术排班 / 手麻系统）
--   【2026-11-26 · TFS 266408 问题8】现场确认 data_source：1 = 手术排班（HIS）、2 = 手麻系统、
--     3 = 病案。本版仍只取 1/2：病案与手麻可能对同一台手术各留一条，直接纳入会重复计台次；
--     待现场「手麻 ∩ 病案」去重核查后，再决定是否扩为 IN (1,
    2,
    3)。
-- ----------------------------------------------------------------------------
-- 【现场适配点】
--   就诊类型：145235 = 住院，编号与名称经 public.value_set（97746）取，
--             不再硬编码 '4' / '住院'
--   手术等级 / 切口等级 / ASA 分级：源表只提供本地代码与名称，现场术语字典
--             （切口等级 98022、手术分级 399631989）尚未与 0076-xxx / 0077-xxx
--             建立映射，故 CODE 与 NO 暂取源表原值、NAME 取源表名称列。
--             字典打通后只需替换 99_final 中这三组列，不动业务口径。
--   ARTIFICIAL_IMPLANT_FLAG：源表 implant 仅区分是否植入物，未细分人工植入物，
--             统一置否（98176），待现场字典补充
--   新生儿标志：mother_encounter_id 或 mat_dlv_new_born_id 非空即置是
-- ----------------------------------------------------------------------------
-- 【现场数据现状（GA2604 实测，2026-11-12）】影响出数不影响逻辑正确性：
--   inpat_operation_info_final / report_fill_main_info / report_infect_base_info
--   / report_infect_operation_info / hmdb_patient_visit                    0 行
--   inpat_record_antibiosis_medicine_use_info                            100 行
-- ============================================================================
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_oper_main;
CREATE TABLE tmp.tmp_hai_qctag_inp_oper_main
(
operation_num VARCHAR(64),
visit_no VARCHAR(64),
hospital_soid VARCHAR(64),
hospital_area_id VARCHAR(64)
);
INSERT INTO tmp.tmp_hai_qctag_inp_oper_main
(
operation_num,
visit_no,
hospital_soid,
hospital_area_id
)
SELECT DISTINCT
CAST(o.operation_num AS VARCHAR(64)) AS operation_num,
CAST(o.visit_no AS VARCHAR(64)) AS visit_no,
CAST(o.hospital_soid AS VARCHAR(64)) AS hospital_soid,
CAST(o.branch_id AS VARCHAR(64)) AS hospital_area_id
FROM ods_yg.inpat_operation_info_final o
WHERE o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(o.lake_del_flag,
     0) = 0
AND o.data_source IN (1,
     2)
AND COALESCE(o.operation_num,
     '') <> ''
AND COALESCE(o.visit_no,
     '') <> ''
;
CREATE INDEX idx_hai_inp_oper_main ON tmp.tmp_hai_qctag_inp_oper_main (operation_num,
     visit_no);
-- ----------------------------------------------------------------------------
-- 01 手术基本信息（术者 / 科室 / 手术编码与名称 / 三组分级 / 切口与植入标志）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_oper_01_base;
CREATE TABLE tmp.tmp_hai_qctag_inp_oper_01_base
(
operation_num VARCHAR(64),
visit_no VARCHAR(64),
person_id VARCHAR(64),
newborn_flag VARCHAR(8),
full_name VARCHAR(128),
birth_date DATE,
record_at TIMESTAMP,
encounter_type_code VARCHAR(64),
dept_no VARCHAR(32),
dept_name VARCHAR(64),
surgeon_no VARCHAR(64),
surgeon_name VARCHAR(128),
anes_asa_grade_code VARCHAR(64),
anes_asa_grade_no VARCHAR(64),
anes_asa_grade_name VARCHAR(128),
surg_start_at TIMESTAMP,
surg_end_at TIMESTAMP,
surg_oprt_code VARCHAR(64),
surg_oprt_no VARCHAR(128),
surg_oprt_name VARCHAR(256),
surg_level_code VARCHAR(64),
surg_level_no VARCHAR(64),
surg_level_name VARCHAR(128),
incision_code VARCHAR(64),
incision_no VARCHAR(64),
incision_name VARCHAR(128),
cw1_flag VARCHAR(8),
implant_flag VARCHAR(8),
hospital_soid VARCHAR(64),
hospital_area_id VARCHAR(64),
lake_modified_at TIMESTAMP
);
INSERT INTO tmp.tmp_hai_qctag_inp_oper_01_base
(
operation_num,
visit_no,
person_id,
newborn_flag,
full_name,
birth_date,
record_at,
encounter_type_code,
dept_no,
dept_name,
surgeon_no,
surgeon_name,
anes_asa_grade_code,
anes_asa_grade_no,
anes_asa_grade_name,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_level_code,
surg_level_no,
surg_level_name,
incision_code,
incision_no,
incision_name,
cw1_flag,
implant_flag,
hospital_soid,
hospital_area_id,
lake_modified_at
)
SELECT
CAST(o.operation_num AS VARCHAR(64)) AS operation_num,
CAST(o.visit_no AS VARCHAR(64)) AS visit_no,
COALESCE(CAST(o.pat_id AS VARCHAR(64)),
     CAST(v.pat_id AS VARCHAR(64))) AS person_id,
CAST(
CASE
WHEN COALESCE(v.mother_encounter_id,
     '') <> '' 
THEN '98175'
WHEN COALESCE(v.mat_dlv_new_born_id,
     '') <> '' 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS newborn_flag,
CAST(COALESCE(b.pat_name,
     v.patient_name) AS VARCHAR(128)) AS full_name,
CAST(COALESCE(b.pat_birth,
     v.birth_date) AS DATE) AS birth_date,
COALESCE(v.out_ward_at,
     o.operation_date,
     o.begin_date) AS record_at,
CAST('145235' AS VARCHAR(64)) AS encounter_type_code,
CAST(o.dept_code AS VARCHAR(32)) AS dept_no,
CAST(o.dept_name AS VARCHAR(64)) AS dept_name,
CAST(o.surgeon_code AS VARCHAR(64)) AS surgeon_no,
CAST(o.surgeon_name AS VARCHAR(128)) AS surgeon_name,
CAST(o.anesthesia_level AS VARCHAR(64)) AS anes_asa_grade_code,
CAST(o.anesthesia_level AS VARCHAR(64)) AS anes_asa_grade_no,
CAST(COALESCE(NULLIF(TRIM(o.anesthesia_level_name),
     ''),
     o.anesthesia_name,
     '未分级') AS VARCHAR(128)) AS anes_asa_grade_name,
o.begin_date AS surg_start_at,
o.end_date AS surg_end_at,
CAST(o.operation_code AS VARCHAR(64)) AS surg_oprt_code,
CAST(o.operation_code AS VARCHAR(128)) AS surg_oprt_no,
CAST(o.operation_name AS VARCHAR(256)) AS surg_oprt_name,
CAST(o.operation_level AS VARCHAR(64)) AS surg_level_code,
CAST(o.operation_level AS VARCHAR(64)) AS surg_level_no,
CAST(COALESCE(NULLIF(TRIM(o.operation_level_name),
     ''),
     o.operation_level,
     '未分级') AS VARCHAR(128)) AS surg_level_name,
CAST(o.incision AS VARCHAR(64)) AS incision_code,
CAST(o.incision AS VARCHAR(64)) AS incision_no,
CAST(COALESCE(NULLIF(TRIM(o.incision_name),
     ''),
     o.incision,
     '未分级') AS VARCHAR(128)) AS incision_name,
CAST(
CASE
WHEN o.incision = '0076-001' 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS cw1_flag,
CAST(
CASE
WHEN o.implant = '1' 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS implant_flag,
CAST(o.hospital_soid AS VARCHAR(64)) AS hospital_soid,
CAST(o.branch_id AS VARCHAR(64)) AS hospital_area_id,
o.lake_modified_at AS lake_modified_at
FROM tmp.tmp_hai_qctag_inp_oper_main m
INNER JOIN ods_yg.inpat_operation_info_final o
ON o.operation_num = m.operation_num
AND o.visit_no = m.visit_no
LEFT JOIN ods_ygjck.hmdb_patient_visit v
ON v.encounter_id = m.visit_no
LEFT JOIN ods_ygjck.hmdb_patient_basic_info b
ON b.pat_id = v.pat_id
WHERE COALESCE(o.lake_del_flag,
     0) = 0
AND o.data_source IN (1,
     2)
;
CREATE INDEX idx_hai_inp_oper_01 ON tmp.tmp_hai_qctag_inp_oper_01_base (operation_num,
     visit_no);
-- ----------------------------------------------------------------------------
-- 02 手术部位感染标志（院感卡 YG001 已审核 · 切口类感染部位 · 按手术号关联）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_oper_02_infect;
CREATE TABLE tmp.tmp_hai_qctag_inp_oper_02_infect
(
operation_num VARCHAR(64),
visit_no VARCHAR(64),
infected_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_inp_oper_02_infect
(
operation_num,
visit_no,
infected_flag
)
SELECT DISTINCT
CAST(r.operation_num AS VARCHAR(64)) AS operation_num,
CAST(r.visit_no AS VARCHAR(64)) AS visit_no,
CAST('98175' AS VARCHAR(8)) AS infected_flag
FROM tmp.tmp_hai_qctag_inp_oper_main m
INNER JOIN ods_yg.report_infect_operation_info r
ON r.operation_num = m.operation_num
AND r.visit_no = m.visit_no
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = r.fill_main_id
INNER JOIN ods_yg.report_infect_base_info b
ON b.fill_main_id = f.id
WHERE f.card_code = 'YG001'
AND f.card_status = 2
AND COALESCE(f.has_delete,
     0) = 0
AND COALESCE(f.lake_del_flag,
     0) = 0
AND COALESCE(r.lake_del_flag,
     0) = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND b.pat_infect_part_code IN ('007001',
     '007002',
     '007003')
;
CREATE INDEX idx_hai_inp_oper_02 ON tmp.tmp_hai_qctag_inp_oper_02_infect (operation_num,
     visit_no);
-- ----------------------------------------------------------------------------
-- 03 预防性使用抗菌药物标志（本次手术 · 手术关联医嘱 · 预防用药目的）
--    【2026-11-16 修复 1】原按 a.visit_no 单键关联，一次住院多台 I 类切口手术时，
--    任一台的预防用药会摊到该次住院的全部手术上，ABX_PREVENT_FLAG 系统性虚高。
--    【2026-11-16 修复 2】现场确认源表 inpat_record_antibiosis_medicine_use_info
--    无 operation_num 列（只有 OPERATION_FLAG 标记「是否手术用药」），
--    无法用 visit_no + operation_num 双键直接定位。改用源表自带的手术时间列
--    OPERATION_BEGIN / OPERATION_END，与本次手术的 inpat_operation_info_final.begin_date
--    （已抽到 01_base.surg_start_at / surg_end_at）做时间窗匹配，把医嘱绑定到具体手术例次。
--    匹配优先级：
--      ① OPERATION_BEGIN 有值 → 与本次手术开始时间 ±1 小时比对
--        （两列同源同一台手术，正常应精确相等，±1h 仅容忍记录秒差与跨系统时点差）
--      ② OPERATION_BEGIN 为空 → 退化为用药时间（医嘱开始 / 执行 / 量化日期，取首个非空）
--        落在本次手术 [开始前 3 小时,
     结束后 3 小时] 内
--        （术前 3h 覆盖预防用药常见提前量，术后 3h 容忍术后续用）
--      ③ 本次手术 begin_date 为空 → 不做判定（保守，绝不摊给同次住院的其他手术）
--    说明：同一台手术匹配到多条医嘱不影响结果——本段只输出「是/否」并 
GROUP BY 去重。
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_oper_03_abx;
CREATE TABLE tmp.tmp_hai_qctag_inp_oper_03_abx
(
operation_num VARCHAR(64),
visit_no VARCHAR(64),
abx_prevent_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_inp_oper_03_abx
(
operation_num,
visit_no,
abx_prevent_flag
)
SELECT
m.operation_num AS operation_num,
m.visit_no AS visit_no,
CAST('98175' AS VARCHAR(8)) AS abx_prevent_flag
FROM tmp.tmp_hai_qctag_inp_oper_main m
INNER JOIN tmp.tmp_hai_qctag_inp_oper_01_base b
ON b.operation_num = m.operation_num
AND b.visit_no = m.visit_no
INNER JOIN ods_yg.inpat_record_antibiosis_medicine_use_info a
ON a.visit_no = m.visit_no
AND a.hospital_soid = m.hospital_soid
AND a.operation_flag = 1
AND b.surg_start_at IS NOT NULL
AND (
(
a.operation_begin IS NOT NULL
AND a.operation_begin >= b.surg_start_at - INTERVAL '1 hour'
AND a.operation_begin <= b.surg_start_at + INTERVAL '1 hour'
)
OR
(
a.operation_begin IS NULL
AND COALESCE(a.order_begin_date,
     a.execution_date,
     a.record_date)
>= b.surg_start_at - INTERVAL '3 hours'
AND COALESCE(a.order_begin_date,
     a.execution_date,
     a.record_date)
<= COALESCE(b.surg_end_at,
     b.surg_start_at) + INTERVAL '3 hours'
)
)
WHERE COALESCE(a.lake_del_flag,
     0) = 0
AND a.purpose = 2
GROUP BY m.operation_num,
     m.visit_no
;
CREATE INDEX idx_hai_inp_oper_03 ON tmp.tmp_hai_qctag_inp_oper_03_abx (operation_num,
     visit_no);
-- ----------------------------------------------------------------------------
-- 99 最终结果（列名与目标表一一对应）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_inp_oper_99_final;
CREATE TABLE tmp.tmp_hai_qctag_inp_oper_99_final
(
hai_inp_oper_id VARCHAR(64),
surg_exec_id VARCHAR(64),
encounter_id VARCHAR(64),
encounter_type_code VARCHAR(64),
encounter_type_no VARCHAR(64),
encounter_type_name VARCHAR(128),
person_id VARCHAR(64),
newborn_flag VARCHAR(8),
full_name VARCHAR(128),
birth_date DATE,
record_at TIMESTAMP,
dept_id VARCHAR(64),
dept_no VARCHAR(32),
dept_name VARCHAR(64),
surgeon_id VARCHAR(64),
surgeon_no VARCHAR(64),
surgeon_name VARCHAR(128),
anes_asa_grade_code VARCHAR(64),
anes_asa_grade_no VARCHAR(64),
anes_asa_grade_name VARCHAR(128),
surg_start_at TIMESTAMP,
surg_end_at TIMESTAMP,
surg_oprt_code VARCHAR(64),
surg_oprt_no VARCHAR(128),
surg_oprt_name VARCHAR(256),
surg_level_code VARCHAR(64),
surg_level_no VARCHAR(64),
surg_level_name VARCHAR(128),
surgical_incision_level_code VARCHAR(64),
surgical_incision_level_no VARCHAR(64),
surgical_incision_level_name VARCHAR(128),
cw1_flag VARCHAR(8),
implant_flag VARCHAR(8),
artificial_implant_flag VARCHAR(8),
infected_flag VARCHAR(8),
abx_prevent_flag VARCHAR(8),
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
local_table_created_at VARCHAR(64)
);
INSERT INTO tmp.tmp_hai_qctag_inp_oper_99_final
(
hai_inp_oper_id,
surg_exec_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
newborn_flag,
full_name,
birth_date,
record_at,
dept_id,
dept_no,
dept_name,
surgeon_id,
surgeon_no,
surgeon_name,
anes_asa_grade_code,
anes_asa_grade_no,
anes_asa_grade_name,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_level_code,
surg_level_no,
surg_level_name,
surgical_incision_level_code,
surgical_incision_level_no,
surgical_incision_level_name,
cw1_flag,
implant_flag,
artificial_implant_flag,
infected_flag,
abx_prevent_flag,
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
CAST(CONCAT(b.operation_num,
     b.visit_no) AS VARCHAR(64)) AS hai_inp_oper_id,
CAST(CONCAT(b.operation_num,
     b.visit_no) AS VARCHAR(64)) AS surg_exec_id,
b.visit_no AS encounter_id,
b.encounter_type_code AS encounter_type_code,
CAST(et.value_no AS VARCHAR(64)) AS encounter_type_no,
CAST(et.value_desc AS VARCHAR(128)) AS encounter_type_name,
COALESCE(b.person_id,
     b.visit_no) AS person_id,
COALESCE(b.newborn_flag,
     '98176') AS newborn_flag,
COALESCE(b.full_name,
     b.visit_no) AS full_name,
b.birth_date AS birth_date,
b.record_at AS record_at,
COALESCE(CAST(dd.dept_id AS VARCHAR(64)),
     CAST(ddx.dept_id AS VARCHAR(64)),
     b.dept_no) AS dept_id,
COALESCE(b.dept_no,
     CAST(dd.dept_no AS VARCHAR(32)),
     CAST(ddx.dept_no AS VARCHAR(32))) AS dept_no,
COALESCE(CAST(dd.dept_name AS VARCHAR(64)),
     CAST(ddx.dept_name AS VARCHAR(64)),
     b.dept_name,
     '未知科室') AS dept_name,
COALESCE(CAST(emp.employee_id AS VARCHAR(64)),
     b.surgeon_no) AS surgeon_id,
COALESCE(b.surgeon_no,
     CAST(emp.employee_no AS VARCHAR(64))) AS surgeon_no,
COALESCE(CAST(emp.employee_name AS VARCHAR(128)),
     b.surgeon_name,
     '未知医师') AS surgeon_name,
b.anes_asa_grade_code AS anes_asa_grade_code,
b.anes_asa_grade_no AS anes_asa_grade_no,
b.anes_asa_grade_name AS anes_asa_grade_name,
b.surg_start_at AS surg_start_at,
b.surg_end_at AS surg_end_at,
b.surg_oprt_code AS surg_oprt_code,
b.surg_oprt_no AS surg_oprt_no,
b.surg_oprt_name AS surg_oprt_name,
b.surg_level_code AS surg_level_code,
b.surg_level_no AS surg_level_no,
b.surg_level_name AS surg_level_name,
b.incision_code AS surgical_incision_level_code,
b.incision_no AS surgical_incision_level_no,
b.incision_name AS surgical_incision_level_name,
COALESCE(b.cw1_flag,
     '98176') AS cw1_flag,
COALESCE(b.implant_flag,
     '98176') AS implant_flag,
CAST('98176' AS VARCHAR(8)) AS artificial_implant_flag,
COALESCE(inf.infected_flag,
     '98176') AS infected_flag,
COALESCE(abx.abx_prevent_flag,
     '98176') AS abx_prevent_flag,
CAST('1' AS VARCHAR(64)) AS current_status,
COALESCE(CAST(hos.id AS VARCHAR(64)),
     CAST(org.id AS VARCHAR(64))) AS hospital_area_id,
b.hospital_area_id AS hospital_area_no,
CAST(org.id AS VARCHAR(64)) AS hosp_scope_soid,
COALESCE(CAST(hos.id AS VARCHAR(64)),
     CAST(org.id AS VARCHAR(64))) AS hospital_soid,
CAST('USS_YG60' AS VARCHAR(64)) AS sys_soid,
CAST(0 AS SMALLINT) AS is_del,
COALESCE(b.surg_start_at,
     b.record_at) AS created_at,
COALESCE(b.lake_modified_at,
     b.surg_start_at) AS modified_at,
CAST('YG60' AS VARCHAR(32)) AS sys_data_source,
CAST('0' AS VARCHAR(8)) AS is_sync,
COALESCE(b.surg_start_at,
     b.record_at) AS local_created_at,
COALESCE(b.lake_modified_at,
     b.surg_start_at) AS local_modified_at,
TO_CHAR(b.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS source_table_created_at,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS local_table_created_at
FROM tmp.tmp_hai_qctag_inp_oper_main m
INNER JOIN tmp.tmp_hai_qctag_inp_oper_01_base b
ON b.operation_num = m.operation_num
AND b.visit_no = m.visit_no
LEFT JOIN public.value_set et
ON CAST(b.encounter_type_code AS VARCHAR) = et.value_id
AND et.code_system_id = '97746'
AND et.is_del = '0'
-- TFS 266405：dict_dept 原先只按 dept_no + is_del 关联，同一 dept_no 若在两个
--   hosp_scope_soid 下各有一条（跨机构域同名科室），关联后就变成 2 行；
--   放大行主键相同、dept_id/dept_name 不同 → INSERT 违反目标唯一索引（TFS 266412 的主键约束报错）。
--   修法：① org 提前到 dict_dept 之前，用它算出「行所属机构域」；
--        ② 字典先按 (dept_no,
     hosp_scope_soid) 聚合成唯一一行，再按机构域精确关联；
--        ③ 再挂按 dept_no 收敛的 ddx 兜底（仅当精确关联未命中时生效）。
--   这样无论字典侧是否有该机构域，关联结果都恒 <= 1 行，结构上不可能再放大。
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
LEFT JOIN (
SELECT dept_no,
     hosp_scope_soid,
MIN(dept_id) AS dept_id,
MIN(dept_name) AS dept_name
FROM public.dict_dept
WHERE is_del = 0
GROUP BY dept_no,
     hosp_scope_soid
) dd
ON b.dept_no = dd.dept_no
AND dd.hosp_scope_soid = CAST(org.id AS VARCHAR(64))
LEFT JOIN (
SELECT dept_no,
MIN(dept_id) AS dept_id,
MIN(dept_name) AS dept_name
FROM public.dict_dept
WHERE is_del = 0
GROUP BY dept_no
) ddx
ON dd.dept_no IS NULL 
AND b.dept_no = ddx.dept_no
-- TFS 270461：dict_employee 为多来源共表（USS_YG60 / WIN60 / WN_SM / ALL / HIS / WN_LIS / WN_RIS），
--   同一工号在各来源下各存一条，直接按 employee_no 关联会把 1 行放大成多行，
--   导致 hai_inp_oper_id 重复，违反目标唯一索引 pk_c7017401004。
--   修法：① 限定 sys_soid（优先应用层 USS_YG60，取不到退 WIN60）；
--        ② DISTINCT ON (employee_no) 保证每个工号恒 1 行，结构上不再放大。
LEFT JOIN (
SELECT DISTINCT ON (employee_no)
employee_no,
employee_id,
employee_name
FROM public.dict_employee
WHERE is_del = 0
AND sys_soid IN ('USS_YG60',
     'WIN60')
ORDER BY employee_no,
(sys_soid = 'USS_YG60') DESC,
       -- 优先与应用层 sys_soid 一致的那份
serial_no DESC NULLS LAST       -- 同来源内取最新一条
) emp
ON b.surgeon_no = emp.employee_no
LEFT JOIN tmp.tmp_hai_qctag_inp_oper_02_infect inf
ON inf.operation_num = b.operation_num
AND inf.visit_no = b.visit_no
LEFT JOIN tmp.tmp_hai_qctag_inp_oper_03_abx abx
ON abx.operation_num = b.operation_num
AND abx.visit_no = b.visit_no
-- org 已提前到 dict_dept 之前（TFS 266405：需先取机构域才能按机构域关联科室字典）
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code 
AND hos.is_del = '0'
;
CREATE INDEX idx_hai_inp_oper_99 ON tmp.tmp_hai_qctag_inp_oper_99_final (hai_inp_oper_id);
-- ----------------------------------------------------------------------------
-- 落库
-- ----------------------------------------------------------------------------
-- TFS 266408 问题1：删除键补齐机构域，与目标唯一索引
--   (业务ID,
     sys_soid,
     hosp_scope_soid) 三列对齐。原写法只按前两列删除，
--   同一业务 ID 跨机构域出现时会先删掉其他机构域的行、再只插回一行。
DELETE 
FROM public.HAI_QCTAG_INP_OPER t
USING tmp.tmp_hai_qctag_inp_oper_99_final f
WHERE
t.HAI_INP_OPER_ID = f.hai_inp_oper_id
AND t.SYS_SOID = f.sys_soid
AND t.HOSP_SCOPE_SOID = f.hosp_scope_soid
;
INSERT INTO public.HAI_QCTAG_INP_OPER
(
HAI_INP_OPER_ID,
SURG_EXEC_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_FLAG,
FULL_NAME,
BIRTH_DATE,
RECORD_AT,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
SURGEON_ID,
SURGEON_NO,
SURGEON_NAME,
ANES_ASA_GRADE_CODE,
ANES_ASA_GRADE_NO,
ANES_ASA_GRADE_NAME,
SURG_START_AT,
SURG_END_AT,
SURG_OPRT_CODE,
SURG_OPRT_NO,
SURG_OPRT_NAME,
SURG_LEVEL_CODE,
SURG_LEVEL_NO,
SURG_LEVEL_NAME,
SURGICAL_INCISION_LEVEL_CODE,
SURGICAL_INCISION_LEVEL_NO,
SURGICAL_INCISION_LEVEL_NAME,
CW1_FLAG,
IMPLANT_FLAG,
ARTIFICIAL_IMPLANT_FLAG,
INFECTED_FLAG,
ABX_PREVENT_FLAG,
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
hai_inp_oper_id,
surg_exec_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
newborn_flag,
full_name,
birth_date,
record_at,
dept_id,
dept_no,
dept_name,
surgeon_id,
surgeon_no,
surgeon_name,
anes_asa_grade_code,
anes_asa_grade_no,
anes_asa_grade_name,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_level_code,
surg_level_no,
surg_level_name,
surgical_incision_level_code,
surgical_incision_level_no,
surgical_incision_level_name,
cw1_flag,
implant_flag,
artificial_implant_flag,
infected_flag,
abx_prevent_flag,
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
FROM tmp.tmp_hai_qctag_inp_oper_99_final
;
```

