# 作业: 医院感染专业质控_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job498994415755847683 - HAI_QCTAG_PAT_REC_60)

目标表：PUBLIC.HAI_QCTAG_PAT_REC


```sql
-- ============================================================================
-- HAI_QCTAG_PAT_REC · 院感专项_患者在院台账（HDW 抽取脚本 · 60 版）
-- 口径基线：医院感染管理.xlsx ODS_SQL 列
--   09 IP_WDT_MON_BED_DAY      实际占用总床日数（分母）
--   12 IP_WDT_MON_BED_DAY_NEO  新生儿在院占用床日数（分母）
--   27 IP_WDT_STP_ITM_DAY_VC   血管导管累计使用天数
--   30 IP_WDT_STP_ITM_DAY_VENT 有创呼吸机累计使用天数
--   33 IP_WDT_STP_ITM_DAY_UC   导尿管累计使用天数
-- 源表：ods_yg.inpat_record_in_hospital（在院记录，0003-001 在院 / 0003-002 离院）
--       ods_yg.inpat_record_pipe（管路使用记录）
--       ods_yg.inpat_baby_weight_info（新生儿出生体重登记）
--       ods_yg.report_fill_main_info（院感报告卡，现患标志）
--       ods_ygjck.hmdb_patient_visit（患者就诊主档）
--       ods_yg.sys_org_info / public.dict_dept / public.value_set / public.basedata_organization
-- 结构：main → 01_rec → 02_visit → 03_pipe → 04_day → 04b_newborn → 05a_card → 05_hai_prev
--       → 99_final → DELETE + INSERT
-- ----------------------------------------------------------------------------
-- 口径要点：
--   一行 = 一位患者 × 一个在院日 × 一条在院记录（HAI_PAT_REC_ID 拼接时已含 record_type）
--   OPEN_BED_FLAG（住院日统计标志）= 当日存在 0003-001 且当日无 0003-002（净占床）
--     「实际占用总床日数」= 本表 open_bed_flag = 是 的行数
--     注意：同一在院日可能有多条 record_type（0003-001 入院 / 0003-002 出院 / 0002-010 管路等），
--     「住院序号+日期」并不唯一，唯一粒度是 visit_no + record_date + record_type。
--     【2026-11-19 修复 TFS 266404】04_day 原先只有 (visit_no,
     record_date) 两列，
--     99_final 也只按这两列 
LEFT JOIN，同一在院日会被放大成「当日 record_type 条数」倍行，
--     同一 HAI_PAT_REC_ID 重复 → 目标唯一索引 (hai_pat_rec_id,
     sys_soid,
     hosp_scope_soid) 冲突、
--     任务执行失败；即便入库，open_bed_flag = 是 的行数也被同倍放大，实际占用总床日数虚高。
--     现 04_day 增加 record_type 列，建表 / 插入 / 关联三处同步带出，并按三列关联。
--   INP_DAYS = 该在院日占用床日数（净占床 1，否则 0）
--   新生儿 = 在 ods_yg.inpat_baby_weight_info 有出生体重登记（同机构 + 同住院序号）
--   管路使用日：当日存在对应管路记录即计 1，用于血管导管 / 呼吸机 / 导尿管累计使用天数
-- ============================================================================
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_pat_rec_main;
CREATE TABLE tmp.tmp_hai_qctag_pat_rec_main
(
visit_no VARCHAR(64),
record_date TIMESTAMP,
record_type VARCHAR(32)
);
INSERT INTO tmp.tmp_hai_qctag_pat_rec_main
(
visit_no,
record_date,
record_type
)
SELECT DISTINCT
CAST(h.visit_no AS VARCHAR(64)) AS visit_no,
h.record_date AS record_date,
CAST(h.record_type AS VARCHAR(32)) AS record_type
FROM ods_yg.inpat_record_in_hospital h
WHERE h.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(h.lake_del_flag,
     0) = 0
;
-- ----------------------------------------------------------------------------
-- 01 在院记录明细
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_pat_rec_01_rec;
CREATE TABLE tmp.tmp_hai_qctag_pat_rec_01_rec
(
visit_no VARCHAR(64),
record_date TIMESTAMP,
record_type VARCHAR(32),
enter_ward_flag INTEGER,
org_code VARCHAR(32),
ward_code VARCHAR(32),
bed_no VARCHAR(32),
hospital_soid VARCHAR(64),
hospital_area_id VARCHAR(64),
lake_modified_at TIMESTAMP
);
INSERT INTO tmp.tmp_hai_qctag_pat_rec_01_rec
(
visit_no,
record_date,
record_type,
enter_ward_flag,
org_code,
ward_code,
bed_no,
hospital_soid,
hospital_area_id,
lake_modified_at
)
SELECT
CAST(h.visit_no AS VARCHAR(64)) AS visit_no,
h.record_date AS record_date,
CAST(h.record_type AS VARCHAR(32)) AS record_type,
h.enter_ward_flag AS enter_ward_flag,
CAST(h.org_code AS VARCHAR(32)) AS org_code,
CAST(h.ward_code AS VARCHAR(32)) AS ward_code,
CAST(h.bed_no AS VARCHAR(32)) AS bed_no,
CAST(h.hospital_soid AS VARCHAR(64)) AS hospital_soid,
CAST(h.branch_id AS VARCHAR(64)) AS hospital_area_id,
h.lake_modified_at AS lake_modified_at
-- TFS 270461：源表 ods_yg.inpat_record_in_hospital 存在 (visit_no,
     record_date,
     record_type)
--   三列完全重复的行（现场实测 30 组 × 3 行）。main 已按三列 DISTINCT，但再 
JOIN 回源表时
--   会把 DISTINCT 的收敛效果抵消，01_rec 同键放大 3 倍 → hai_pat_rec_id 重复。
--   修法：关联前用 ROW_NUMBER 按三列取一条（lake_modified_at 最新，即当日最终床位状态）。
FROM (
SELECT h0.*,
ROW_NUMBER() OVER (PARTITION BY h0.visit_no,
     h0.record_date,
     h0.record_type
ORDER BY h0.lake_modified_at DESC NULLS LAST) AS rn
FROM tmp.tmp_hai_qctag_pat_rec_main m
INNER JOIN ods_yg.inpat_record_in_hospital h0
ON h0.visit_no = m.visit_no
AND h0.record_date = m.record_date
AND h0.record_type = m.record_type
WHERE COALESCE(h0.lake_del_flag,
     0) = 0
) h
WHERE h.rn = 1
;
CREATE INDEX idx_hai_pat_rec_01_rec ON tmp.tmp_hai_qctag_pat_rec_01_rec (visit_no,
     record_date);
-- ----------------------------------------------------------------------------
-- 02 就诊主档（患者 / 入出院时间 / 主治科室 / 护理等级）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_pat_rec_02_visit;
CREATE TABLE tmp.tmp_hai_qctag_pat_rec_02_visit
(
visit_no VARCHAR(64),
person_id VARCHAR(64),
birth_date TIMESTAMP,
in_ward_at TIMESTAMP,
out_ward_at TIMESTAMP,
in_dept_no VARCHAR(64),
tend_grade VARCHAR(64),
encounter_type_code VARCHAR(64)
);
INSERT INTO tmp.tmp_hai_qctag_pat_rec_02_visit
(
visit_no,
person_id,
birth_date,
in_ward_at,
out_ward_at,
in_dept_no,
tend_grade,
encounter_type_code
)
-- TFS 270461：02_visit 必须每 visit 恒 1 行。本表 8 列全部是「就诊级」属性（无日期列），
--   但上游 tmp_..._main 是按「visit × 在院日 × 记录类型」出行的，原写法没有去重，
--   导致同一 visit 在 02_visit 里堆了 N 行（本单现场该患者住院 69 天 → 69 行），
--   99_final 用 
INNER JOIN v ON v.visit_no = d.visit_no 关联后按 N 倍放大，
--   hai_pat_rec_id 大量重复 → 违反目标唯一索引 pk_c7017401001。
--   修法：DISTINCT ON (visit_no) 收敛为 1 行，排序按入病区时间取最新一条，口径不变。
SELECT DISTINCT ON (CAST(v.encounter_id AS VARCHAR(64)))
CAST(v.encounter_id AS VARCHAR(64)) AS visit_no,
CAST(v.pat_id AS VARCHAR(64)) AS person_id,
v.birth_date AS birth_date,
v.in_ward_at AS in_ward_at,
v.out_ward_at AS out_ward_at,
CAST(v.in_dept_no AS VARCHAR(64)) AS in_dept_no,
CAST(v.tend_grade AS VARCHAR(64)) AS tend_grade,
CAST('145235' AS VARCHAR(64)) AS encounter_type_code
FROM tmp.tmp_hai_qctag_pat_rec_main m
INNER JOIN ods_ygjck.hmdb_patient_visit v
ON v.encounter_id = m.visit_no
WHERE COALESCE(v.has_used,
     1) = 1
ORDER BY CAST(v.encounter_id AS VARCHAR(64)),
     v.in_ward_at DESC NULLS LAST
;
CREATE INDEX idx_hai_pat_rec_02_visit ON tmp.tmp_hai_qctag_pat_rec_02_visit (visit_no);
-- ----------------------------------------------------------------------------
-- 03 管路使用标志（按 患者 × 在院日 透视成一行）
--   0002-008 导尿管 / 0002-009 呼吸机 / 0002-010 血管导管 / 0002-071 胃管
--   memo 细分：0002-044/045/046 CVC、0002-049 PICC、0002-075 输液港、
--              0002-100 脐静脉、0002-047 气管插管
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_pat_rec_03_pipe;
CREATE TABLE tmp.tmp_hai_qctag_pat_rec_03_pipe
(
visit_no VARCHAR(64),
record_date TIMESTAMP,
vessel_cath_flag VARCHAR(8),
cvc_flag VARCHAR(8),
picc_flag VARCHAR(8),
port_flag VARCHAR(8),
uvc_flag VARCHAR(8),
catheter_flag VARCHAR(8),
ventilator_flag VARCHAR(8),
tracheal_tube_flag VARCHAR(8),
gastric_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_pat_rec_03_pipe
(
visit_no,
record_date,
vessel_cath_flag,
cvc_flag,
picc_flag,
port_flag,
uvc_flag,
catheter_flag,
ventilator_flag,
tracheal_tube_flag,
gastric_flag
)
SELECT
CAST(p.visit_no AS VARCHAR(64)) AS visit_no,
p.record_date AS record_date,
CAST(
CASE 
WHEN MAX(
CASE 
WHEN p.record_type = '0002-010' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS vessel_cath_flag,
CAST(
CASE 
WHEN MAX(
CASE 
WHEN p.record_type = '0002-010' 
AND p.memo IN ('0002-044',
     '0002-045',
     '0002-046') 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS cvc_flag,
CAST(
CASE 
WHEN MAX(
CASE 
WHEN p.record_type = '0002-010' 
AND p.memo = '0002-049' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS picc_flag,
CAST(
CASE 
WHEN MAX(
CASE 
WHEN p.record_type = '0002-010' 
AND p.memo = '0002-075' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS port_flag,
CAST(
CASE 
WHEN MAX(
CASE 
WHEN p.record_type = '0002-010' 
AND p.memo = '0002-100' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS uvc_flag,
CAST(
CASE 
WHEN MAX(
CASE 
WHEN p.record_type = '0002-008' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS catheter_flag,
CAST(
CASE 
WHEN MAX(
CASE 
WHEN p.record_type = '0002-009' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS ventilator_flag,
CAST(
CASE 
WHEN MAX(
CASE 
WHEN p.record_type = '0002-009' 
AND p.memo = '0002-047' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS tracheal_tube_flag,
CAST(
CASE 
WHEN MAX(
CASE 
WHEN p.record_type = '0002-071' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS gastric_flag
FROM tmp.tmp_hai_qctag_pat_rec_main m
INNER JOIN ods_yg.inpat_record_pipe p
ON p.visit_no = m.visit_no
AND p.record_date = m.record_date
WHERE COALESCE(p.lake_del_flag,
     0) = 0
GROUP BY p.visit_no,
     p.record_date
;
CREATE INDEX idx_hai_pat_rec_03_pipe ON tmp.tmp_hai_qctag_pat_rec_03_pipe (visit_no,
     record_date);
-- ----------------------------------------------------------------------------
-- 04 在院日标志（净占床 / 入科 / 离院 / 床日）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_pat_rec_04_day;
CREATE TABLE tmp.tmp_hai_qctag_pat_rec_04_day
(
visit_no VARCHAR(64),
record_date TIMESTAMP,
record_type VARCHAR(32),
admitted_flag VARCHAR(8),
admitted_to_ward_flag VARCHAR(8),
discharge_flag VARCHAR(8),
open_bed_flag VARCHAR(8),
inp_days NUMERIC(9,
     2)
);
INSERT INTO tmp.tmp_hai_qctag_pat_rec_04_day
(
visit_no,
record_date,
record_type,
admitted_flag,
admitted_to_ward_flag,
discharge_flag,
open_bed_flag,
inp_days
)
-- 【2026-11-26 · TFS 266408 问题6 决策】以下 admitted_flag 与 admitted_to_ward_flag 表达式完全相同：
--   两列均取「record_type='0003-001' 且 enter_ward_flag=1」，本版把「入院」与「入病区」合并判定。
--   已核查下游 DWS 模型：未引用 HAI_QCTAG_PAT_REC 的这两个字段，故本版**不拆分、保持现状**，
--   admitted_to_ward_flag 暂时视为冗余列，与 admitted_flag 同值。
--   待现场验证时按源端「入院 / 入病区」事件定义再调整（若 record_type 存在独立入病区类型，
--   则 admitted_to_ward_flag 改取该类型；若下游开始引用，须先拆分再开放使用）。
SELECT
CAST(h.visit_no AS VARCHAR(64)) AS visit_no,
h.record_date AS record_date,
CAST(h.record_type AS VARCHAR(32)) AS record_type,
CAST(
CASE 
WHEN h.record_type = '0003-001' 
AND COALESCE(h.enter_ward_flag,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS admitted_flag,
CAST(
CASE 
WHEN h.record_type = '0003-001' 
AND COALESCE(h.enter_ward_flag,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS admitted_to_ward_flag,
CAST(
CASE
WHEN h.record_type = '0003-002' 
THEN '98175'
WHEN COALESCE(h.has_discharge,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS discharge_flag,
CAST(
CASE
WHEN h.record_type = '0003-001'
AND COALESCE(h.has_discharge,
     0) = 0
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS open_bed_flag,
CAST(
CASE
WHEN h.record_type = '0003-001'
AND COALESCE(h.has_discharge,
     0) = 0
THEN 1
ELSE 0
END AS NUMERIC(9,
     2)
) AS inp_days
FROM
(
SELECT
src.visit_no,
src.record_date,
src.record_type,
src.enter_ward_flag,
MAX(
CASE 
WHEN src.record_type = '0003-002' 
THEN 1 
ELSE 0 
END)
OVER (PARTITION BY src.visit_no,
     src.record_date) AS has_discharge
FROM
(
-- TFS 270461：同 01_rec，源表三列重复会让 04_day 在同键上放大 3 倍，
--   99_final 按三列关联 04_day 后继续放大 → hai_pat_rec_id 重复。
--   修法：关联前 ROW_NUMBER 按三列取一条（lake_modified_at 最新）。
SELECT
d0.visit_no,
d0.record_date,
d0.record_type,
d0.enter_ward_flag
FROM (
SELECT h0.*,
ROW_NUMBER() OVER (PARTITION BY h0.visit_no,
     h0.record_date,
     h0.record_type
ORDER BY h0.lake_modified_at DESC NULLS LAST) AS rn
FROM tmp.tmp_hai_qctag_pat_rec_main m
INNER JOIN ods_yg.inpat_record_in_hospital h0
ON h0.visit_no = m.visit_no
AND h0.record_date = m.record_date
AND h0.record_type = m.record_type
WHERE COALESCE(h0.lake_del_flag,
     0) = 0
) d0
WHERE d0.rn = 1
) src
) h
;
CREATE INDEX idx_hai_pat_rec_04_day ON tmp.tmp_hai_qctag_pat_rec_04_day (visit_no,
     record_date,
     record_type);
-- ----------------------------------------------------------------------------
-- 05a 院感报告卡感染期（供现患标志用）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_pat_rec_05a_card;
CREATE TABLE tmp.tmp_hai_qctag_pat_rec_05a_card
(
visit_no VARCHAR(64),
infect_begin_at DATE,
infect_end_at DATE
);
INSERT INTO tmp.tmp_hai_qctag_pat_rec_05a_card
(
visit_no,
infect_begin_at,
infect_end_at
)
SELECT DISTINCT
CAST(f.visit_no AS VARCHAR(64)) AS visit_no,
CAST(f.record_date AS DATE) AS infect_begin_at,
CAST(COALESCE(f.report_date,
     f.record_date) AS DATE) AS infect_end_at
FROM tmp.tmp_hai_qctag_pat_rec_main m
INNER JOIN ods_yg.report_fill_main_info f
ON f.visit_no = m.visit_no
WHERE f.card_code = 'YG001'
AND f.card_status = 2
AND COALESCE(f.has_delete,
     0) = 0
AND COALESCE(f.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_hai_pat_rec_05a_card ON tmp.tmp_hai_qctag_pat_rec_05a_card (visit_no);
-- ----------------------------------------------------------------------------
-- 05 医院感染现患标志（在院当日是否处于某张已审核院感报告卡的感染期内）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_pat_rec_05_hai_prev;
CREATE TABLE tmp.tmp_hai_qctag_pat_rec_05_hai_prev
(
visit_no VARCHAR(64),
record_date TIMESTAMP,
hai_prev_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_pat_rec_05_hai_prev
(
visit_no,
record_date,
hai_prev_flag
)
SELECT
d.visit_no AS visit_no,
d.record_date AS record_date,
CAST(
CASE
WHEN MAX(
CASE
WHEN CAST(d.record_date AS DATE) >= c.infect_begin_at
AND CAST(d.record_date AS DATE) <= c.infect_end_at
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS hai_prev_flag
FROM tmp.tmp_hai_qctag_pat_rec_01_rec d
LEFT JOIN tmp.tmp_hai_qctag_pat_rec_05a_card c
ON c.visit_no = d.visit_no
GROUP BY d.visit_no,
     d.record_date
;
CREATE INDEX idx_hai_pat_rec_05_prev ON tmp.tmp_hai_qctag_pat_rec_05_hai_prev (visit_no,
     record_date);
-- ----------------------------------------------------------------------------
-- 04b 新生儿标志（在出生体重登记表中存在同机构同住院序号的记录）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_pat_rec_04b_newborn;
CREATE TABLE tmp.tmp_hai_qctag_pat_rec_04b_newborn
(
visit_no VARCHAR(64),
newborn_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_pat_rec_04b_newborn
(
visit_no,
newborn_flag
)
SELECT
CAST(w.visit_no AS VARCHAR(64)) AS visit_no,
CAST('98175' AS VARCHAR(8)) AS newborn_flag
FROM tmp.tmp_hai_qctag_pat_rec_main m
INNER JOIN ods_yg.inpat_baby_weight_info w
ON w.visit_no = m.visit_no
WHERE COALESCE(w.lake_del_flag,
     0) = 0
GROUP BY w.visit_no
;
CREATE INDEX idx_hai_pat_rec_04b_newborn ON tmp.tmp_hai_qctag_pat_rec_04b_newborn (visit_no);
-- ----------------------------------------------------------------------------
-- 99 最终结果（列名与目标表一一对应）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_pat_rec_99_final;
CREATE TABLE tmp.tmp_hai_qctag_pat_rec_99_final
(
hai_pat_rec_id VARCHAR(64),
rec_date TIMESTAMP,
person_id VARCHAR(64),
newborn_flag VARCHAR(8),
encounter_id VARCHAR(64),
encounter_type_code VARCHAR(64),
encounter_type_no VARCHAR(64),
encounter_type_name VARCHAR(128),
census_date TIMESTAMP,
admitted_flag VARCHAR(8),
admitted_to_ward_flag VARCHAR(8),
discharge_flag VARCHAR(8),
ward_id VARCHAR(64),
ward_no VARCHAR(32),
ward_name VARCHAR(64),
dept_id VARCHAR(64),
dept_no VARCHAR(32),
dept_name VARCHAR(64),
bed_id VARCHAR(64),
bed_no VARCHAR(32),
open_bed_flag VARCHAR(8),
inp_days NUMERIC(9,
     2),
nurs_level_code VARCHAR(64),
nurs_level_no VARCHAR(32),
nurs_level_name VARCHAR(64),
vessel_cath_flag VARCHAR(8),
cvc_flag VARCHAR(8),
picc_flag VARCHAR(8),
port_flag VARCHAR(8),
uvc_flag VARCHAR(8),
catheter_flag VARCHAR(8),
ventilator_flag VARCHAR(8),
tracheal_tube_flag VARCHAR(8),
gastric_flag VARCHAR(8),
enteral_flag VARCHAR(8),
physical_restraint_flag VARCHAR(8),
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
hai_prev_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_pat_rec_99_final
(
hai_pat_rec_id,
rec_date,
person_id,
newborn_flag,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
census_date,
admitted_flag,
admitted_to_ward_flag,
discharge_flag,
ward_id,
ward_no,
ward_name,
dept_id,
dept_no,
dept_name,
bed_id,
bed_no,
open_bed_flag,
inp_days,
nurs_level_code,
nurs_level_no,
nurs_level_name,
vessel_cath_flag,
cvc_flag,
picc_flag,
port_flag,
uvc_flag,
catheter_flag,
ventilator_flag,
tracheal_tube_flag,
gastric_flag,
enteral_flag,
physical_restraint_flag,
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
hai_prev_flag
)
SELECT
CAST(CONCAT(d.visit_no,
     TO_CHAR(d.record_date,
     'YYYYMMDD'),
     d.record_type) AS VARCHAR(64)) AS hai_pat_rec_id,
d.record_date AS rec_date,
COALESCE(v.person_id,
     d.visit_no) AS person_id,
COALESCE(nb.newborn_flag,
     '98176') AS newborn_flag,
d.visit_no AS encounter_id,
v.encounter_type_code AS encounter_type_code,
CAST(et.value_no AS VARCHAR(64)) AS encounter_type_no,
CAST(et.value_desc AS VARCHAR(128)) AS encounter_type_name,
d.record_date AS census_date,
COALESCE(y.admitted_flag,
     '98176') AS admitted_flag,
COALESCE(y.admitted_to_ward_flag,
     '98176') AS admitted_to_ward_flag,
COALESCE(y.discharge_flag,
     '98176') AS discharge_flag,
COALESCE(CAST(wo.id AS VARCHAR(64)),
     d.ward_code,
     '0') AS ward_id,
COALESCE(d.ward_code,
     '0') AS ward_no,
COALESCE(CAST(wo.name AS VARCHAR(64)),
     '未知病区') AS ward_name,
COALESCE(CAST(dd.dept_id AS VARCHAR(64)),
     CAST(ddx.dept_id AS VARCHAR(64)),
     v.in_dept_no,
     '0') AS dept_id,
COALESCE(CAST(dd.dept_no AS VARCHAR(32)),
     CAST(ddx.dept_no AS VARCHAR(32)),
     v.in_dept_no,
     '0') AS dept_no,
COALESCE(CAST(dd.dept_name AS VARCHAR(64)),
     CAST(ddx.dept_name AS VARCHAR(64)),
     '未知科室') AS dept_name,
COALESCE(d.bed_no,
     '0') AS bed_id,
COALESCE(d.bed_no,
     '0') AS bed_no,
COALESCE(y.open_bed_flag,
     '98176') AS open_bed_flag,
COALESCE(y.inp_days,
     0) AS inp_days,
COALESCE(v.tend_grade,
     '0') AS nurs_level_code,
CAST(COALESCE(v.tend_grade,
     '0') AS VARCHAR(32)) AS nurs_level_no,
COALESCE(v.tend_grade,
     '0') AS nurs_level_name,
COALESCE(p.vessel_cath_flag,
     '98176') AS vessel_cath_flag,
COALESCE(p.cvc_flag,
     '98176') AS cvc_flag,
COALESCE(p.picc_flag,
     '98176') AS picc_flag,
COALESCE(p.port_flag,
     '98176') AS port_flag,
COALESCE(p.uvc_flag,
     '98176') AS uvc_flag,
COALESCE(p.catheter_flag,
     '98176') AS catheter_flag,
COALESCE(p.ventilator_flag,
     '98176') AS ventilator_flag,
COALESCE(p.tracheal_tube_flag,
     '98176') AS tracheal_tube_flag,
COALESCE(p.gastric_flag,
     '98176') AS gastric_flag,
CAST('98176' AS VARCHAR(8)) AS enteral_flag,
CAST('98176' AS VARCHAR(8)) AS physical_restraint_flag,
CAST(
CASE 
WHEN d.record_type = '0003-002' 
THEN '2' 
ELSE '1' 
END AS VARCHAR(64)) AS current_status,
COALESCE(CAST(hos.id AS VARCHAR(64)),
     CAST(org.id AS VARCHAR(64))) AS hospital_area_id,
d.hospital_area_id AS hospital_area_no,
CAST(org.id AS VARCHAR(64)) AS hosp_scope_soid,
COALESCE(CAST(hos.id AS VARCHAR(64)),
     CAST(org.id AS VARCHAR(64))) AS hospital_soid,
CAST('USS_YG60' AS VARCHAR(64)) AS sys_soid,
CAST(0 AS SMALLINT) AS is_del,
d.record_date AS created_at,
d.record_date AS modified_at,
CAST('YG60' AS VARCHAR(32)) AS sys_data_source,
CAST('0' AS VARCHAR(8)) AS is_sync,
d.record_date AS local_created_at,
d.record_date AS local_modified_at,
TO_CHAR(d.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS source_table_created_at,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS local_table_created_at,
COALESCE(hp.hai_prev_flag,
     '98176') AS hai_prev_flag
FROM tmp.tmp_hai_qctag_pat_rec_01_rec d
INNER JOIN tmp.tmp_hai_qctag_pat_rec_02_visit v
ON v.visit_no = d.visit_no
LEFT JOIN public.value_set et
ON CAST(v.encounter_type_code AS VARCHAR) = et.value_id
AND et.code_system_id = '97746'
AND et.is_del = '0'
LEFT JOIN tmp.tmp_hai_qctag_pat_rec_03_pipe p
ON p.visit_no = d.visit_no 
AND p.record_date = d.record_date
-- 04_day 必须按 (visit_no,
     record_date,
     record_type) 三列关联：
--   04_day 的粒度就是「在院日 × 记录类型」，只按前两列关联会按当日 record_type 条数放大，
--   同一 hai_pat_rec_id 出现多行 → 目标唯一索引冲突（TFS 266404）。
--   record_type 两侧都做 COALESCE 兜空串：源里若有 NULL，等值关联会整行失配，
--   使 99_final 的 y.* 全部落到 COALESCE 默认值（标志退化成否、床日退化成 0），
--   属于静默丢数，比放大更难发现。
LEFT JOIN tmp.tmp_hai_qctag_pat_rec_04_day y
ON y.visit_no = d.visit_no
AND y.record_date = d.record_date
AND COALESCE(y.record_type,
     '') = COALESCE(d.record_type,
     '')
LEFT JOIN tmp.tmp_hai_qctag_pat_rec_05_hai_prev hp
ON hp.visit_no = d.visit_no 
AND hp.record_date = d.record_date
LEFT JOIN tmp.tmp_hai_qctag_pat_rec_04b_newborn nb
ON nb.visit_no = d.visit_no
LEFT JOIN ods_yg.sys_org_info wo
ON d.ward_code = wo.code 
AND wo.org_cls = 2 
AND wo.has_delete = 0
-- TFS 266405：dict_dept 原先只按 dept_no + is_del 关联，同一 dept_no 若在两个
--   hosp_scope_soid 下各有一条（跨机构域同名科室），关联后就变成 2 行；
--   放大行主键相同、dept_id/dept_name 不同 → INSERT 违反目标唯一索引（TFS 266412 的主键约束报错）。
--   修法：① org 提前到 dd 之前，用它算出「行所属机构域」；
--        ② dd 先按 (dept_no,
     hosp_scope_soid) 聚合成唯一一行，再按机构域精确关联；
--        ③ 再挂一支按 dept_no 收敛的 ddx 兜底（仅当精确关联未命中时生效）。
--   这样无论字典侧是否有该机构域，关联结果都恒 <= 1 行，结构上不可能再放大。
LEFT JOIN public.basedata_organization org
ON CAST(d.hospital_soid AS VARCHAR) = org.code 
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
ON v.in_dept_no = dd.dept_no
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
AND v.in_dept_no = ddx.dept_no
LEFT JOIN public.basedata_organization hos
ON CAST(d.hospital_area_id AS VARCHAR) = hos.code 
AND hos.is_del = '0'
;
-- ----------------------------------------------------------------------------
-- 落库
-- ----------------------------------------------------------------------------
-- TFS 266408 问题1：删除键补齐机构域，与目标唯一索引
--   (业务ID,
     sys_soid,
     hosp_scope_soid) 三列对齐。原写法只按前两列删除，
--   同一业务 ID 跨机构域出现时会先删掉其他机构域的行、再只插回一行。
DELETE 
FROM public.HAI_QCTAG_PAT_REC t
USING tmp.tmp_hai_qctag_pat_rec_99_final f
WHERE
t.HAI_PAT_REC_ID = f.hai_pat_rec_id
AND t.SYS_SOID = f.sys_soid
AND t.HOSP_SCOPE_SOID = f.hosp_scope_soid
;
INSERT INTO public.HAI_QCTAG_PAT_REC
(
HAI_PAT_REC_ID,
REC_DATE,
PERSON_ID,
NEWBORN_FLAG,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
CENSUS_DATE,
ADMITTED_FLAG,
ADMITTED_TO_WARD_FLAG,
DISCHARGE_FLAG,
WARD_ID,
WARD_NO,
WARD_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
BED_ID,
BED_NO,
OPEN_BED_FLAG,
INP_DAYS,
NURS_LEVEL_CODE,
NURS_LEVEL_NO,
NURS_LEVEL_NAME,
VESSEL_CATH_FLAG,
CVC_FLAG,
PICC_FLAG,
PORT_FLAG,
UVC_FLAG,
CATHETER_FLAG,
VENTILATOR_FLAG,
TRACHEAL_TUBE_FLAG,
GASTRIC_FLAG,
ENTERAL_FLAG,
PHYSICAL_RESTRAINT_FLAG,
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
HAI_PREV_FLAG
)
SELECT
f.hai_pat_rec_id AS HAI_PAT_REC_ID,
f.rec_date AS REC_DATE,
f.person_id AS PERSON_ID,
f.newborn_flag AS NEWBORN_FLAG,
f.encounter_id AS ENCOUNTER_ID,
f.encounter_type_code AS ENCOUNTER_TYPE_CODE,
f.encounter_type_no AS ENCOUNTER_TYPE_NO,
f.encounter_type_name AS ENCOUNTER_TYPE_NAME,
f.census_date AS CENSUS_DATE,
f.admitted_flag AS ADMITTED_FLAG,
f.admitted_to_ward_flag AS ADMITTED_TO_WARD_FLAG,
f.discharge_flag AS DISCHARGE_FLAG,
f.ward_id AS WARD_ID,
f.ward_no AS WARD_NO,
f.ward_name AS WARD_NAME,
f.dept_id AS DEPT_ID,
f.dept_no AS DEPT_NO,
f.dept_name AS DEPT_NAME,
f.bed_id AS BED_ID,
f.bed_no AS BED_NO,
f.open_bed_flag AS OPEN_BED_FLAG,
f.inp_days AS INP_DAYS,
f.nurs_level_code AS NURS_LEVEL_CODE,
f.nurs_level_no AS NURS_LEVEL_NO,
f.nurs_level_name AS NURS_LEVEL_NAME,
f.vessel_cath_flag AS VESSEL_CATH_FLAG,
f.cvc_flag AS CVC_FLAG,
f.picc_flag AS PICC_FLAG,
f.port_flag AS PORT_FLAG,
f.uvc_flag AS UVC_FLAG,
f.catheter_flag AS CATHETER_FLAG,
f.ventilator_flag AS VENTILATOR_FLAG,
f.tracheal_tube_flag AS TRACHEAL_TUBE_FLAG,
f.gastric_flag AS GASTRIC_FLAG,
f.enteral_flag AS ENTERAL_FLAG,
f.physical_restraint_flag AS PHYSICAL_RESTRAINT_FLAG,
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
f.hai_prev_flag AS HAI_PREV_FLAG
FROM tmp.tmp_hai_qctag_pat_rec_99_final f
;
```

