# 作业: 医院感染专业质控_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job498994664863950850 - HAI_QCTAG_CASE_RPT_60)

目标表：PUBLIC.HAI_QCTAG_CASE_RPT


```sql
-- ============================================================================
-- HAI_QCTAG_CASE_RPT · 院感专项_院内感染报病卡（HDW 抽取脚本 · 60 版）
-- 口径基线：医院感染管理.xlsx ODS_SQL 列
--   08 INF_ICS_MON_PAT_CNT_HAI       医院感染新发病例例次数（分子）
--   11 INF_ICS_MON_PAT_CNT_HAI_NEO   新生儿医院感染新发病例例次数（分子）
--   14 INF_ICS_MON_PAT_CNT_HAI_MDRO  特定多重耐药菌医院感染例次数（分子）
--   26/29/32 INF_ICS_MON_PAT_CNT_CLABSI / VAP / CAUTI（分子）
--   36/37/38 透析相关感染的住院 / 门诊拆分（分子）
-- 源表：ods_yg.report_fill_main_info（报告卡主表 YG001）
--       ods_yg.report_infect_base_info（感染部位 / 诊断 / 日期 / 危险因素）
--       ods_yg.report_fill_detail_info（卡片补充字段，含感染确认日期）
--       ods_yg.report_infect_lis_info（报告卡关联微生物结果）
--       ods_yg.inpat_microbial_result_record（微生物检出 + 耐药机制宽表）
--       ods_yg.inpat_baby_weight_info（新生儿识别）
--       ods_ygjck.hmdb_patient_visit / public.dict_dept / public.value_set
--       public.basedata_organization
-- 结构：main → 01_base → 02_confirm → 03_mdro_raw → 04_mdro → 05_strain → 99_final
-- ----------------------------------------------------------------------------
-- 口径要点：
--   入池 = CARD_CODE='YG001' 且 CARD_STATUS=2（已审核）且 HAS_DELETE=0
--   HAI_FLAG 恒为是；一卡 = 一次医院感染事件 = 1 例次，多部位卡不再排除
--     （2026-11-14 修订：对齐 xlsx ODS_SQL K9，旧版 PAT_INFECT_PART_CODE NOT LIKE '%,
    %'
--      会把多部位卡整张丢弃，导致分子少算；本脚本已按报告卡 ID 计次，不做部位拆分）
--   导管相关标志按感染部位 + 危险因素编码判定：
--     CLABSI=003002（导管相关血流感染），危险因素 0010-036 CVC / 0010-035 PICC /
--     0010-037 输液港 / 0010-039 脐静脉；VAP=001002；CAUTI=006001；血透相关=0010-025
--     多部位卡的 PAT_INFECT_PART_CODE 为逗号串（如 '003002,
    001002'），
--     故部位判定用 LIKE '%编码%' 包含匹配，等值匹配会漏置导管标志
--     目标表主键 = (report_fill_main_id,
     sys_soid,
     hosp_scope_soid)，一卡恒为一行，
--     下游按 COUNT(DISTINCT report_fill_main_id) 计例次，与 xlsx ODS_SQL K9 一致
--   MDRO：按 ods_yg.inpat_microbial_result_record 的耐药机制名称匹配六类目标菌
--     （MRSA / VRE / CRKP / CREC / CRPA / CRAB），并回连报告卡的微生物关联表
-- ============================================================================
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_case_rpt_main;
CREATE TABLE tmp.tmp_hai_qctag_case_rpt_main
(
report_fill_main_id NUMERIC,
visit_no VARCHAR(64)
);
INSERT INTO tmp.tmp_hai_qctag_case_rpt_main
(
report_fill_main_id,
visit_no
)
SELECT DISTINCT
f.id AS report_fill_main_id,
CAST(f.visit_no AS VARCHAR(64)) AS visit_no
FROM ods_yg.report_fill_main_info f
WHERE f.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND f.card_code = 'YG001'
AND f.card_status = 2
AND COALESCE(f.has_delete,
     0) = 0
AND COALESCE(f.lake_del_flag,
     0) = 0
;
-- ----------------------------------------------------------------------------
-- 01 报告卡主表 + 感染基础信息
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_case_rpt_01_base;
CREATE TABLE tmp.tmp_hai_qctag_case_rpt_01_base
(
report_fill_main_id VARCHAR(64),
encounter_id VARCHAR(64),
encounter_type_code VARCHAR(64),
person_id VARCHAR(64),
full_name VARCHAR(128),
birth_date DATE,
record_at TIMESTAMP,
infect_at DATE,
dept_code VARCHAR(64),
dept_name VARCHAR(64),
infect_diag_no VARCHAR(64),
infect_diag_name VARCHAR(128),
infect_part_code VARCHAR(64),
infect_part_name VARCHAR(128),
rsk_factor_code TEXT,
miss_flag INTEGER,
late_flag INTEGER,
report_date TIMESTAMP,
hospital_soid VARCHAR(64),
hospital_area_id VARCHAR(64),
lake_modified_at TIMESTAMP
);
INSERT INTO tmp.tmp_hai_qctag_case_rpt_01_base
(
report_fill_main_id,
encounter_id,
encounter_type_code,
person_id,
full_name,
birth_date,
record_at,
infect_at,
dept_code,
dept_name,
infect_diag_no,
infect_diag_name,
infect_part_code,
infect_part_name,
rsk_factor_code,
miss_flag,
late_flag,
report_date,
hospital_soid,
hospital_area_id,
lake_modified_at
)
SELECT
CAST(f.id AS VARCHAR(64)) AS report_fill_main_id,
CAST(f.visit_no AS VARCHAR(64)) AS encounter_id,
CAST('145235' AS VARCHAR(64)) AS encounter_type_code,
CAST(f.pat_id AS VARCHAR(64)) AS person_id,
CAST(b.pat_name AS VARCHAR(128)) AS full_name,
COALESCE(
CAST(v.birth_date AS DATE),
CAST(NULLIF(TRIM(b.pat_birth_date),
     '') AS DATE)
) AS birth_date,
f.record_date AS record_at,
CAST(NULLIF(TRIM(b.pat_infect_date),
     '') AS DATE) AS infect_at,
CAST(f.dept_code AS VARCHAR(64)) AS dept_code,
CAST(f.dept_name AS VARCHAR(64)) AS dept_name,
CAST(b.pat_infect_diag_code AS VARCHAR(64)) AS infect_diag_no,
CAST(b.pat_infect_diag_name AS VARCHAR(128)) AS infect_diag_name,
CAST(b.pat_infect_part_code AS VARCHAR(64)) AS infect_part_code,
CAST(b.pat_infect_part_name AS VARCHAR(128)) AS infect_part_name,
b.pat_rsk_factor_code AS rsk_factor_code,
f.miss_flag AS miss_flag,
f.late_flag AS late_flag,
f.report_date AS report_date,
CAST(f.hospital_soid AS VARCHAR(64)) AS hospital_soid,
CAST(f.branch_id AS VARCHAR(64)) AS hospital_area_id,
f.lake_modified_at AS lake_modified_at
FROM tmp.tmp_hai_qctag_case_rpt_main m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
INNER JOIN ods_yg.report_infect_base_info b
ON b.fill_main_id = f.id
LEFT JOIN ods_ygjck.hmdb_patient_visit v
ON v.encounter_id = f.visit_no
WHERE COALESCE(b.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_hai_case_rpt_01_base ON tmp.tmp_hai_qctag_case_rpt_01_base (report_fill_main_id);
-- ----------------------------------------------------------------------------
-- 02 感染确认日期（卡面补充字段优先，缺失回落到报告日期）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_case_rpt_02_confirm;
CREATE TABLE tmp.tmp_hai_qctag_case_rpt_02_confirm
(
report_fill_main_id VARCHAR(64),
pat_infect_confirm_date TIMESTAMP
);
INSERT INTO tmp.tmp_hai_qctag_case_rpt_02_confirm
(
report_fill_main_id,
pat_infect_confirm_date
)
SELECT
CAST(f.id AS VARCHAR(64)) AS report_fill_main_id,
COALESCE(
CAST(NULLIF(TRIM(MAX(d.value_name)),
     '') AS TIMESTAMP),
f.report_date
) AS pat_infect_confirm_date
FROM tmp.tmp_hai_qctag_case_rpt_main m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
LEFT JOIN ods_yg.report_fill_detail_info d
ON d.fill_main_id = f.id
AND d.column_name = 'PAT_INFECT_CONFIRM_DATE'
GROUP BY f.id,
     f.report_date
;
CREATE INDEX idx_hai_case_rpt_02_confirm ON tmp.tmp_hai_qctag_case_rpt_02_confirm (report_fill_main_id);
-- ----------------------------------------------------------------------------
-- 03 报告卡 × 目标耐药菌检出明细
--    微生物宽表一条 = 一次申请 × 一个检出菌，已带耐药机制名称
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_case_rpt_03_mdro_raw;
CREATE TABLE tmp.tmp_hai_qctag_case_rpt_03_mdro_raw
(
report_fill_main_id VARCHAR(64),
bacteria_no VARCHAR(64),
bacteria_name VARCHAR(1000),
resis_mechan_code VARCHAR(64),
resis_mechan_name VARCHAR(128),
mrsa_hit SMALLINT,
vre_hit SMALLINT,
crkp_hit SMALLINT,
crec_hit SMALLINT,
crpa_hit SMALLINT,
crab_hit SMALLINT
);
INSERT INTO tmp.tmp_hai_qctag_case_rpt_03_mdro_raw
(
report_fill_main_id,
bacteria_no,
bacteria_name,
resis_mechan_code,
resis_mechan_name,
mrsa_hit,
vre_hit,
crkp_hit,
crec_hit,
crpa_hit,
crab_hit
)
SELECT DISTINCT
CAST(l.fill_main_id AS VARCHAR(64)) AS report_fill_main_id,
CAST(mr.bacteria_no AS VARCHAR(64)) AS bacteria_no,
CAST(mr.bacteria_name AS VARCHAR(1000)) AS bacteria_name,
CAST(mr.resis_mechan_code AS VARCHAR(64)) AS resis_mechan_code,
CAST(mr.resis_mechan_name AS VARCHAR(128)) AS resis_mechan_name,
-- TFS 266407：现场 resis_mechan_name 实为「耐甲氧西林葡萄球菌」，不含"金黄色葡萄球"
--   连字，原写法 LIKE '%耐甲氧西林%金黄色葡萄球%' 使 mrsa_hit 恒为 0、#14 分子系统性少算。
--   改为「机制名 + 菌名」双条件，不依赖机制名里是否带菌名。
--   注：如需严格排除 MRCNS（表皮/溶血葡萄球菌），可追加 NOT LIKE '%表皮%' / NOT LIKE '%溶血%'。
CAST(
CASE 
WHEN mr.resis_mechan_name LIKE '%耐甲氧西林%'
AND mr.bacteria_name LIKE '%葡萄球%' 
THEN 1 
ELSE 0 
END AS SMALLINT) AS mrsa_hit,
-- TFS 266407：bacteria_name 常带血清型/株后缀（如「大肠埃希菌 O103」「霍乱弧菌O139血清型」），
--   原 IN 严格等值会漏判，统一改 LIKE 包含匹配。
CAST(
CASE
WHEN mr.resis_mechan_name LIKE '%耐万古霉素%肠球%'
AND (mr.bacteria_name LIKE '%屎肠球菌%' 
OR mr.bacteria_name LIKE '%粪肠球菌%')
THEN 1
ELSE 0
END AS SMALLINT
) AS vre_hit,
-- TFS 266407：碳青霉烯四类保留原「机制名含菌名」写法，另并上「机制名宽 + 菌名 LIKE」一支：
--   若现场机制名只写「耐碳青霉烯类」而不带菌名，原写法会恒 0，并集可兜住且不改变原有命中。
CAST(
CASE 
WHEN mr.resis_mechan_name LIKE '%耐碳青%烯%肺炎克雷伯%'
OR (mr.resis_mechan_name LIKE '%耐碳青%烯%'
AND mr.bacteria_name LIKE '%肺炎克雷伯%')
THEN 1 
ELSE 0 
END AS SMALLINT) AS crkp_hit,
CAST(
CASE 
WHEN mr.resis_mechan_name LIKE '%耐碳青%烯%大肠埃希%'
OR (mr.resis_mechan_name LIKE '%耐碳青%烯%'
AND mr.bacteria_name LIKE '%大肠埃希%')
THEN 1 
ELSE 0 
END AS SMALLINT) AS crec_hit,
CAST(
CASE 
WHEN mr.resis_mechan_name LIKE '%耐碳青%烯%铜绿假单胞%'
OR (mr.resis_mechan_name LIKE '%耐碳青%烯%'
AND mr.bacteria_name LIKE '%铜绿假单胞%')
THEN 1 
ELSE 0 
END AS SMALLINT) AS crpa_hit,
CAST(
CASE 
WHEN mr.resis_mechan_name LIKE '%耐碳青%烯%鲍曼不动杆%'
OR (mr.resis_mechan_name LIKE '%耐碳青%烯%'
AND mr.bacteria_name LIKE '%鲍曼不动杆%')
THEN 1 
ELSE 0 
END AS SMALLINT) AS crab_hit
FROM tmp.tmp_hai_qctag_case_rpt_main m
INNER JOIN ods_yg.report_infect_lis_info l
ON l.fill_main_id = m.report_fill_main_id
INNER JOIN ods_yg.inpat_microbial_result_record mr
ON mr.hospital_soid = l.hospital_soid
AND mr.visit_no = l.visit_no
AND mr.bacteria_code = l.bacteria_code
AND mr.apply_num = l.apply_num_unique
WHERE COALESCE(l.lake_del_flag,
     0) = 0
AND COALESCE(mr.lake_del_flag,
     0) = 0
AND COALESCE(mr.resis_mechan_name,
     '') <> ''
;
CREATE INDEX idx_hai_case_rpt_03_mdro ON tmp.tmp_hai_qctag_case_rpt_03_mdro_raw (report_fill_main_id);
-- ----------------------------------------------------------------------------
-- 04 MDRO 标志汇总（一卡一行）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_case_rpt_04_mdro;
CREATE TABLE tmp.tmp_hai_qctag_case_rpt_04_mdro
(
report_fill_main_id VARCHAR(64),
mdro_type_code VARCHAR(64),
mdro_type_name VARCHAR(128),
mdro_flag VARCHAR(8),
mrsa_flag VARCHAR(8),
vre_flag VARCHAR(8),
crkp_flag VARCHAR(8),
crec_flag VARCHAR(8),
crpa_flag VARCHAR(8),
crab_flag VARCHAR(8),
mdro_strain_count NUMERIC(9,
     2),
mdro_strain_desc VARCHAR(256)
);
INSERT INTO tmp.tmp_hai_qctag_case_rpt_04_mdro
(
report_fill_main_id,
mdro_type_code,
mdro_type_name,
mdro_flag,
mrsa_flag,
vre_flag,
crkp_flag,
crec_flag,
crpa_flag,
crab_flag,
mdro_strain_count,
mdro_strain_desc
)
SELECT
r.report_fill_main_id AS report_fill_main_id,
CAST(MAX(r.resis_mechan_code) AS VARCHAR(64)) AS mdro_type_code,
CAST(MAX(r.resis_mechan_name) AS VARCHAR(128)) AS mdro_type_name,
CAST(
CASE 
WHEN MAX(GREATEST(r.mrsa_hit,
     r.vre_hit,
     r.crkp_hit,
     r.crec_hit,
     r.crpa_hit,
     r.crab_hit)) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS mdro_flag,
CAST(
CASE 
WHEN MAX(r.mrsa_hit) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS mrsa_flag,
CAST(
CASE 
WHEN MAX(r.vre_hit) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS vre_flag,
CAST(
CASE 
WHEN MAX(r.crkp_hit) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS crkp_flag,
CAST(
CASE 
WHEN MAX(r.crec_hit) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS crec_flag,
CAST(
CASE 
WHEN MAX(r.crpa_hit) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS crpa_flag,
CAST(
CASE 
WHEN MAX(r.crab_hit) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS crab_flag,
CAST(COUNT(DISTINCT 
CASE 
WHEN GREATEST(r.mrsa_hit,
     r.vre_hit,
     r.crkp_hit,
     r.crec_hit,
     r.crpa_hit,
     r.crab_hit) = 1 
THEN r.bacteria_no 
END) AS NUMERIC(9,
     2)) AS mdro_strain_count,
CAST(
SUBSTRING(
array_to_string(array_agg(DISTINCT 
CASE 
WHEN GREATEST(r.mrsa_hit,
     r.vre_hit,
     r.crkp_hit,
     r.crec_hit,
     r.crpa_hit,
     r.crab_hit) = 1 
THEN r.bacteria_name 
END),
     ',
    '),
1,
     256
) AS VARCHAR(256)
) AS mdro_strain_desc
FROM tmp.tmp_hai_qctag_case_rpt_03_mdro_raw r
GROUP BY r.report_fill_main_id
;
CREATE INDEX idx_hai_case_rpt_04_mdro ON tmp.tmp_hai_qctag_case_rpt_04_mdro (report_fill_main_id);
-- ----------------------------------------------------------------------------
-- 05 感染菌株计数（报告卡关联微生物的检出菌去重数）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_case_rpt_05_strain;
CREATE TABLE tmp.tmp_hai_qctag_case_rpt_05_strain
(
report_fill_main_id VARCHAR(64),
inf_strain_count NUMERIC(9,
     2)
);
INSERT INTO tmp.tmp_hai_qctag_case_rpt_05_strain
(
report_fill_main_id,
inf_strain_count
)
SELECT
CAST(l.fill_main_id AS VARCHAR(64)) AS report_fill_main_id,
CAST(COUNT(DISTINCT l.bacteria_no) AS NUMERIC(9,
     2)) AS inf_strain_count
FROM tmp.tmp_hai_qctag_case_rpt_main m
INNER JOIN ods_yg.report_infect_lis_info l
ON l.fill_main_id = m.report_fill_main_id
WHERE COALESCE(l.has_bacteria_no,
     0) = 1
AND COALESCE(l.lake_del_flag,
     0) = 0
AND l.bacteria_no IS NOT NULL
GROUP BY l.fill_main_id
;
CREATE INDEX idx_hai_case_rpt_05_strain ON tmp.tmp_hai_qctag_case_rpt_05_strain (report_fill_main_id);
-- ----------------------------------------------------------------------------
-- 04b 新生儿标志（出生体重登记表中存在同机构同住院序号记录）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_case_rpt_04b_newborn;
CREATE TABLE tmp.tmp_hai_qctag_case_rpt_04b_newborn
(
visit_no VARCHAR(64),
newborn_flag VARCHAR(8)
);
INSERT INTO tmp.tmp_hai_qctag_case_rpt_04b_newborn
(
visit_no,
newborn_flag
)
SELECT
CAST(w.visit_no AS VARCHAR(64)) AS visit_no,
CAST('98175' AS VARCHAR(8)) AS newborn_flag
FROM tmp.tmp_hai_qctag_case_rpt_main m
INNER JOIN ods_yg.inpat_baby_weight_info w
ON w.visit_no = m.visit_no
WHERE COALESCE(w.lake_del_flag,
     0) = 0
GROUP BY w.visit_no
;
CREATE INDEX idx_hai_case_rpt_04b_newborn ON tmp.tmp_hai_qctag_case_rpt_04b_newborn (visit_no);
-- ----------------------------------------------------------------------------
-- 99 最终结果（列名与目标表一一对应）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_hai_qctag_case_rpt_99_final;
CREATE TABLE tmp.tmp_hai_qctag_case_rpt_99_final
(
report_fill_main_id VARCHAR(64),
encounter_id VARCHAR(64),
encounter_type_code VARCHAR(64),
encounter_type_no VARCHAR(64),
encounter_type_name VARCHAR(128),
person_id VARCHAR(64),
newborn_flag VARCHAR(8),
full_name VARCHAR(128),
birth_date DATE,
record_at TIMESTAMP,
biz_role_infect_at TIMESTAMP,
pat_infect_confirm_date TIMESTAMP,
dept_id VARCHAR(64),
dept_no VARCHAR(32),
dept_name VARCHAR(64),
infect_diag_no VARCHAR(64),
infect_diag_name VARCHAR(128),
infect_type_code VARCHAR(64),
infect_type_no VARCHAR(64),
infect_type_name VARCHAR(128),
infect_part_code VARCHAR(64),
infect_part_no VARCHAR(64),
infect_part_name VARCHAR(128),
hai_flag VARCHAR(8),
miss_flag VARCHAR(8),
late_flag VARCHAR(8),
clabsi_flag VARCHAR(8),
cvc_clabsi_flag VARCHAR(8),
picc_clabsi_flag VARCHAR(8),
port_clabsi_flag VARCHAR(8),
umbili_clabsi_flag VARCHAR(8),
vap_flag VARCHAR(8),
cauti_flag VARCHAR(8),
hd_infection_flag VARCHAR(8),
mdro_type_code VARCHAR(64),
mdro_type_name VARCHAR(128),
mdro_flag VARCHAR(8),
mrsa_flag VARCHAR(8),
vre_flag VARCHAR(8),
crkp_flag VARCHAR(8),
crec_flag VARCHAR(8),
crpa_flag VARCHAR(8),
crab_flag VARCHAR(8),
mdro_strain_count NUMERIC(9,
     2),
mdro_strain_desc VARCHAR(256),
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
inf_strain_count NUMERIC(9,
     2)
);
INSERT INTO tmp.tmp_hai_qctag_case_rpt_99_final
(
report_fill_main_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
newborn_flag,
full_name,
birth_date,
record_at,
biz_role_infect_at,
pat_infect_confirm_date,
dept_id,
dept_no,
dept_name,
infect_diag_no,
infect_diag_name,
infect_type_code,
infect_type_no,
infect_type_name,
infect_part_code,
infect_part_no,
infect_part_name,
hai_flag,
miss_flag,
late_flag,
clabsi_flag,
cvc_clabsi_flag,
picc_clabsi_flag,
port_clabsi_flag,
umbili_clabsi_flag,
vap_flag,
cauti_flag,
hd_infection_flag,
mdro_type_code,
mdro_type_name,
mdro_flag,
mrsa_flag,
vre_flag,
crkp_flag,
crec_flag,
crpa_flag,
crab_flag,
mdro_strain_count,
mdro_strain_desc,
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
inf_strain_count
)
SELECT
b.report_fill_main_id AS report_fill_main_id,
b.encounter_id AS encounter_id,
b.encounter_type_code AS encounter_type_code,
CAST(et.value_no AS VARCHAR(64)) AS encounter_type_no,
CAST(et.value_desc AS VARCHAR(128)) AS encounter_type_name,
b.person_id AS person_id,
COALESCE(nb.newborn_flag,
     '98176') AS newborn_flag,
b.full_name AS full_name,
b.birth_date AS birth_date,
b.record_at AS record_at,
CAST(b.infect_at AS TIMESTAMP) AS biz_role_infect_at,
COALESCE(c.pat_infect_confirm_date,
     b.report_date) AS pat_infect_confirm_date,
COALESCE(CAST(d.dept_id AS VARCHAR(64)),
     CAST(dx.dept_id AS VARCHAR(64)),
     b.dept_code) AS dept_id,
CAST(COALESCE(CAST(d.dept_no AS VARCHAR(32)),
     CAST(dx.dept_no AS VARCHAR(32)),
     b.dept_code) AS VARCHAR(32)) AS dept_no,
COALESCE(CAST(d.dept_name AS VARCHAR(64)),
     CAST(dx.dept_name AS VARCHAR(64)),
     b.dept_name) AS dept_name,
b.infect_diag_no AS infect_diag_no,
b.infect_diag_name AS infect_diag_name,
CAST('399203101' AS VARCHAR(64)) AS infect_type_code,
CAST('1' AS VARCHAR(64)) AS infect_type_no,
CAST('医院感染' AS VARCHAR(128)) AS infect_type_name,
b.infect_part_code AS infect_part_code,
b.infect_part_code AS infect_part_no,
b.infect_part_name AS infect_part_name,
CAST('98175' AS VARCHAR(8)) AS hai_flag,
CAST(
CASE 
WHEN COALESCE(b.miss_flag,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS miss_flag,
CAST(
CASE 
WHEN COALESCE(b.late_flag,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS late_flag,
CAST(
CASE 
WHEN COALESCE(b.infect_part_code,
     '') LIKE '%003002%' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS clabsi_flag,
CAST(
CASE 
WHEN COALESCE(b.infect_part_code,
     '') LIKE '%003002%' 
AND COALESCE(b.rsk_factor_code,
     '') LIKE '%0010-036%' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS cvc_clabsi_flag,
CAST(
CASE 
WHEN COALESCE(b.infect_part_code,
     '') LIKE '%003002%' 
AND COALESCE(b.rsk_factor_code,
     '') LIKE '%0010-035%' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS picc_clabsi_flag,
CAST(
CASE 
WHEN COALESCE(b.infect_part_code,
     '') LIKE '%003002%' 
AND COALESCE(b.rsk_factor_code,
     '') LIKE '%0010-037%' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS port_clabsi_flag,
CAST(
CASE 
WHEN COALESCE(b.infect_part_code,
     '') LIKE '%003002%' 
AND COALESCE(b.rsk_factor_code,
     '') LIKE '%0010-039%' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS umbili_clabsi_flag,
CAST(
CASE 
WHEN COALESCE(b.infect_part_code,
     '') LIKE '%001002%' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS vap_flag,
CAST(
CASE 
WHEN COALESCE(b.infect_part_code,
     '') LIKE '%006001%' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS cauti_flag,
CAST(
CASE 
WHEN COALESCE(b.rsk_factor_code,
     '') LIKE '%0010-025%' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_infection_flag,
COALESCE(md.mdro_type_code,
     '0') AS mdro_type_code,
COALESCE(md.mdro_type_name,
     '无') AS mdro_type_name,
COALESCE(md.mdro_flag,
     '98176') AS mdro_flag,
COALESCE(md.mrsa_flag,
     '98176') AS mrsa_flag,
COALESCE(md.vre_flag,
     '98176') AS vre_flag,
COALESCE(md.crkp_flag,
     '98176') AS crkp_flag,
COALESCE(md.crec_flag,
     '98176') AS crec_flag,
COALESCE(md.crpa_flag,
     '98176') AS crpa_flag,
COALESCE(md.crab_flag,
     '98176') AS crab_flag,
COALESCE(md.mdro_strain_count,
     0) AS mdro_strain_count,
COALESCE(md.mdro_strain_desc,
     '无') AS mdro_strain_desc,
CAST('1' AS VARCHAR(64)) AS current_status,
COALESCE(CAST(hos.id AS VARCHAR(64)),
     CAST(org.id AS VARCHAR(64))) AS hospital_area_id,
b.hospital_area_id AS hospital_area_no,
CAST(org.id AS VARCHAR(64)) AS hosp_scope_soid,
COALESCE(CAST(hos.id AS VARCHAR(64)),
     CAST(org.id AS VARCHAR(64))) AS hospital_soid,
CAST('USS_YG60' AS VARCHAR(64)) AS sys_soid,
CAST(0 AS SMALLINT) AS is_del,
b.record_at AS created_at,
b.record_at AS modified_at,
CAST('YG60' AS VARCHAR(32)) AS sys_data_source,
CAST('0' AS VARCHAR(8)) AS is_sync,
b.record_at AS local_created_at,
b.record_at AS local_modified_at,
TO_CHAR(b.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS source_table_created_at,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS local_table_created_at,
COALESCE(st.inf_strain_count,
     0) AS inf_strain_count
FROM tmp.tmp_hai_qctag_case_rpt_01_base b
LEFT JOIN public.value_set et
ON CAST(b.encounter_type_code AS VARCHAR) = et.value_id
AND et.code_system_id = '97746'
AND et.is_del = '0'
LEFT JOIN tmp.tmp_hai_qctag_case_rpt_02_confirm c
ON c.report_fill_main_id = b.report_fill_main_id
LEFT JOIN tmp.tmp_hai_qctag_case_rpt_04_mdro md
ON md.report_fill_main_id = b.report_fill_main_id
LEFT JOIN tmp.tmp_hai_qctag_case_rpt_05_strain st
ON st.report_fill_main_id = b.report_fill_main_id
LEFT JOIN tmp.tmp_hai_qctag_case_rpt_04b_newborn nb
ON nb.visit_no = b.encounter_id
-- TFS 266405：dict_dept 原先只按 dept_no + is_del 关联，同一 dept_no 若在两个
--   hosp_scope_soid 下各有一条（跨机构域同名科室），关联后就变成 2 行；
--   放大行主键相同、dept_id/dept_name 不同 → INSERT 违反目标唯一索引（TFS 266412 的主键约束报错）。
--   修法：① org 提前到 dict_dept 之前，用它算出「行所属机构域」；
--        ② 字典先按 (dept_no,
     hosp_scope_soid) 聚合成唯一一行，再按机构域精确关联；
--        ③ 再挂按 dept_no 收敛的 dx 兜底（仅当精确关联未命中时生效）。
--   这样无论字典侧是否有该机构域，关联结果都恒 <= 1 行，结构上不可能再放大。
--   注：本表字典别名沿用 d，兜底别名取 dx。
LEFT JOIN public.basedata_organization org
ON CAST(b.hospital_soid AS VARCHAR) = org.code 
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
) d
ON b.dept_code = d.dept_no
AND d.hosp_scope_soid = CAST(org.id AS VARCHAR(64))
LEFT JOIN (
SELECT dept_no,
MIN(dept_id) AS dept_id,
MIN(dept_name) AS dept_name
FROM public.dict_dept
WHERE is_del = 0
GROUP BY dept_no
) dx
ON d.dept_no IS NULL 
AND b.dept_code = dx.dept_no
LEFT JOIN public.basedata_organization hos
ON CAST(b.hospital_area_id AS VARCHAR) = hos.code 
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
FROM public.HAI_QCTAG_CASE_RPT t
USING tmp.tmp_hai_qctag_case_rpt_99_final f
WHERE
t.REPORT_FILL_MAIN_ID = f.report_fill_main_id
AND t.SYS_SOID = f.sys_soid
AND t.HOSP_SCOPE_SOID = f.hosp_scope_soid
;
INSERT INTO public.HAI_QCTAG_CASE_RPT
(
REPORT_FILL_MAIN_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_FLAG,
FULL_NAME,
BIRTH_DATE,
RECORD_AT,
BIZ_ROLE_INFECT_AT,
PAT_INFECT_CONFIRM_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
INFECT_DIAG_NO,
INFECT_DIAG_NAME,
INFECT_TYPE_CODE,
INFECT_TYPE_NO,
INFECT_TYPE_NAME,
INFECT_PART_CODE,
INFECT_PART_NO,
INFECT_PART_NAME,
HAI_FLAG,
MISS_FLAG,
LATE_FLAG,
CLABSI_FLAG,
CVC_CLABSI_FLAG,
PICC_CLABSI_FLAG,
PORT_CLABSI_FLAG,
UMBILI_CLABSI_FLAG,
VAP_FLAG,
CAUTI_FLAG,
HD_INFECTION_FLAG,
MDRO_TYPE_CODE,
MDRO_TYPE_NAME,
MDRO_FLAG,
MRSA_FLAG,
VRE_FLAG,
CRKP_FLAG,
CREC_FLAG,
CRPA_FLAG,
CRAB_FLAG,
MDRO_STRAIN_COUNT,
MDRO_STRAIN_DESC,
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
INF_STRAIN_COUNT
)
SELECT
f.report_fill_main_id AS REPORT_FILL_MAIN_ID,
f.encounter_id AS ENCOUNTER_ID,
f.encounter_type_code AS ENCOUNTER_TYPE_CODE,
f.encounter_type_no AS ENCOUNTER_TYPE_NO,
f.encounter_type_name AS ENCOUNTER_TYPE_NAME,
f.person_id AS PERSON_ID,
f.newborn_flag AS NEWBORN_FLAG,
f.full_name AS FULL_NAME,
f.birth_date AS BIRTH_DATE,
f.record_at AS RECORD_AT,
f.biz_role_infect_at AS BIZ_ROLE_INFECT_AT,
f.pat_infect_confirm_date AS PAT_INFECT_CONFIRM_DATE,
f.dept_id AS DEPT_ID,
f.dept_no AS DEPT_NO,
f.dept_name AS DEPT_NAME,
f.infect_diag_no AS INFECT_DIAG_NO,
f.infect_diag_name AS INFECT_DIAG_NAME,
f.infect_type_code AS INFECT_TYPE_CODE,
f.infect_type_no AS INFECT_TYPE_NO,
f.infect_type_name AS INFECT_TYPE_NAME,
f.infect_part_code AS INFECT_PART_CODE,
f.infect_part_no AS INFECT_PART_NO,
f.infect_part_name AS INFECT_PART_NAME,
f.hai_flag AS HAI_FLAG,
f.miss_flag AS MISS_FLAG,
f.late_flag AS LATE_FLAG,
f.clabsi_flag AS CLABSI_FLAG,
f.cvc_clabsi_flag AS CVC_CLABSI_FLAG,
f.picc_clabsi_flag AS PICC_CLABSI_FLAG,
f.port_clabsi_flag AS PORT_CLABSI_FLAG,
f.umbili_clabsi_flag AS UMBILI_CLABSI_FLAG,
f.vap_flag AS VAP_FLAG,
f.cauti_flag AS CAUTI_FLAG,
f.hd_infection_flag AS HD_INFECTION_FLAG,
f.mdro_type_code AS MDRO_TYPE_CODE,
f.mdro_type_name AS MDRO_TYPE_NAME,
f.mdro_flag AS MDRO_FLAG,
f.mrsa_flag AS MRSA_FLAG,
f.vre_flag AS VRE_FLAG,
f.crkp_flag AS CRKP_FLAG,
f.crec_flag AS CREC_FLAG,
f.crpa_flag AS CRPA_FLAG,
f.crab_flag AS CRAB_FLAG,
f.mdro_strain_count AS MDRO_STRAIN_COUNT,
f.mdro_strain_desc AS MDRO_STRAIN_DESC,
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
f.inf_strain_count AS INF_STRAIN_COUNT
FROM tmp.tmp_hai_qctag_case_rpt_99_final f
;
```

