# 作业: 病理专业_60_公版 - SQL脚本

共 5 个子作业

## 子作业 1 (job516174222662821891 - MEDTECH_PIS_QCTAG_60_re)

目标表：PUBLIC.MEDTECH_PIS_QCTAG


```sql
-- ============================================================
-- MEDTECH_PIS_QCTAG 医技检查病理质控专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_PIS_QCTAG（病理质量标签表_抽查质控统计）
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_ris）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_病理专业ODS_SQL补全.xlsx 病理专业!T26:T27 与 T29:T37（ODS_SQL 列）
-- 目标契约: HOSPITAL_HDW_GA2604 public.medtech_pis_qctag，现场 48 字段，主键 lab_sqc_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 本次重生成（按通用 ETL 抽取模板规则重构，替换旧 DF 作业报告粒度口径）:
-- 1. 行粒度改为一行一次病理质控活动（室内质控、室间质评或抽查复核），与指标清单一致：
--    事实粒度=一行一次质评/一次质控，唯一键=eqa_id/qc_id，统计时间=质评/质控完成时间。
-- 2. 质控源改为 ODS_SQL 列指定的 ods_wn_ris.pis_common_qc_result（病理质控填报通用表），
--    取代旧作业从 public.medtech_ris_pathol_exam、public.pis_specimen、public.pis_section 取数的派生层口径。
-- 3. 质控类型映射（ODS_SQL 逐行注释）：QC_TYPE_NO 3=免疫组化染色室间质评、4=分子病理室间质评、
--    6=分子病理检测室内质控、7=细胞学抽查复核，其余类型（1、2 人员数）不进入本表。
-- 4. 主临时表只捕获 ods_wn_ris.pis_common_qc_result 的 lake_modified_at 增量，单段查询 1 张 ODS 源表，
--    下游业务临时表全部从主临时表驱动，未使用派生表子查询，未使用公共表表达式，未使用通配字段。
-- 5. 院区与机构字典回连键在临时表中先物化文本，关联条件内不做类型转换；source_table_created_at 取源表 lake_modified_at。
-- ============================================================
-- 指标口径实现（病理专业!ODS_SQL T26:T27 与 T29:T37）:
-- EQC_FLAG            QC_TYPE_NO IN ('3',
    '4') 记 98175，室间质评参加标志，否则 98176
-- SQC_FLAG            QC_TYPE_NO = '7' 记 98175，细胞学抽查复核标志，否则 98176
-- IQC_FLAG            QC_TYPE_NO = '6' 记 98175，分子病理检测室内质控标志，否则 98176
-- QC_PASS_FLAG        QC_TYPE_NO IN ('3',
    '4') 且 DENOMINATOR>0 且 NUMERATOR>=DENOMINATOR 记 98175，室间质评合格
--                     QC_TYPE_NO = '6' 且 DENOMINATOR>0 且 NUMERATOR>=DENOMINATOR 记 98175，室内质控合格
--                     其余记 98176
-- QC_DIAG_CONS_FLAG   QC_TYPE_NO = '7' 且 DENOMINATOR>0 且 NUMERATOR>=DENOMINATOR 记 98175，否则 98176
-- PATHOL_EXAM_TYPE_*  QC_TYPE_NO = '7' 取 public.value_set 399627060 细胞病理（编码 2）
--                     QC_TYPE_NO IN ('4',
    '6') 取同一字典的分子病理，字典缺值时回退无关联占位 '-1'
--                     其余按无关联占位 '-1'
-- STAIN_METHOD_*      QC_TYPE_NO = '3' 取 public.value_set 399630642 免疫组化（编码 1），其余按无关联占位 '-1'
-- STAIN_IHC_FLAG      QC_TYPE_NO = '3' 记 98175，免疫组化室间质评对应染色方式为免疫组化
-- STAIN_HE_FLAG       QC_TYPE_NO = '3' 记 98176，免疫组化室间质评记录不为 HE 染色
-- CPD_PATHOL_DX_FLAG  QC_TYPE_NO = '7' 记 98175，细胞学抽查复核对应细胞病理诊断
-- MPD_PATHOL_DX_FLAG  QC_TYPE_NO IN ('4',
    '6') 记 98175，分子病理室间质评与分子病理室内质控对应分子病理诊断
-- ============================================================
-- 指标归属更正（2026-11-18 复核）：指标清单第 26、27 行
-- RATE_PAT_PDX_RPT_RPTD_CNT_MOL_IQC_PASS 与 PAT_PDX_RPT_RPTD_CNT_MOL_IQC_PASS（分子病理检测室内质控合格率与合格报告数）
-- 原在 xlsx 中登记为 MEDTECH_PIS_QCTAG_RPT + LAB_SQC_FLAG/LAB_SQC_PASS_FLAG，经复核不成立：
-- 该两行 ODS_SQL 取 pis_common_qc_result.QC_TYPE_NO = '6' 月度质控填报，属质控记录粒度，
-- 且 MEDTECH_PIS_QCTAG_RPT 的 LAB_SQC_FLAG/LAB_SQC_PASS_FLAG 在病理标签文档中定义为抽查质控标志与抽查质控诊断符合标志。
-- 现按质控族一致性归入本表：IQC_FLAG（室内质控标志）与 QC_PASS_FLAG（质控合格标志），分子维度用 MPD_PATHOL_DX_FLAG
-- 与 PATHOL_EXAM_TYPE_CODE 表达。第 28 行「同期分子病理检测报告总数」仍属报告粒度，保留在 MEDTECH_PIS_QCTAG_RPT。
-- ============================================================
-- 无源占位：以下报告级维度列在质控填报表无对应字段，按病理专业既有无关联占位约定输出，
-- ID 类为 '-1'，时间列为 TIMESTAMP '1970-01-01 00:00:00'，不代表业务真实值：
-- MEDTECH_RIS_PATHOL_EXAM_ID  病理检查标识，质控活动无报告级来源
-- PERSON_ID、ENCOUNTER_ID、ENCOUNTER_TYPE_CODE、ENCOUNTER_TYPE_NO、ENCOUNTER_TYPE_NAME  质控活动无患者与就诊级来源
-- REQ_DEPT_ID、REQ_DEPT_NO、REQ_DEPT_NAME、REQ_AT  质控活动无申请单级来源
-- PIS_SPECIMEN_ID、PIS_SECTION_ID  质控填报表无标本与切片级来源
-- ============================================================
-- 待补标志：以下标志在指标清单与现场 ODS 结构中均无对应口径证据，暂写字符 0，
-- 表示口径待补，不等于枚举否值 98176：
-- SURG_QUICK_PATHOL_DX_FLAG  术中快速病理诊断标志，本表质控类型不含术中快速口径
-- HPD_PATHOL_DX_FLAG         组织病理诊断标志，本批质控类型未确认组织病理口径
-- SLICE_QUALIFIED_FLAG、SLICE_EXCELLENT_FLAG  切片合格与优良，本表无单张切片评价明细
-- STAIN_QUALIFIED_FLAG、STAIN_EXCELLENT_FLAG  染色合格与优良，本表无单张切片染色评价明细
-- ============================================================
-- 字典缺口：指标清单依赖 DICT_PAT_TYPE 病理类型，现场 public.value_set 399627060 仅含
-- 常规病理、细胞病理、快速病理、其他，无“分子病理”取值，故 QC_TYPE_NO IN ('4',
    '6') 的病理类型列
-- 按无关联占位 '-1' 输出，字典补齐后由同一关联自动回填（脚本已预置分子病理字典关联）。
-- 口径缺口：室间质评与抽查复核的按轮次、组织单位、正式成绩明细在现场 ODS 无结构化表，
-- 本表只承载可核验的参加标志、合格标志、符合标志与完成时间，次数仍以源表 NUMERATOR、DENOMINATOR 汇总。
-- ============================================================
-- ========== 00 病理质控活动增量主集合 ==========
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_main;
CREATE TABLE tmp.tmp_medtech_pis_qctag_main
(
lab_sqc_id varchar(64),
qc_result_id numeric(20),
hospital_soid_text varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_main
(
lab_sqc_id,
qc_result_id,
hospital_soid_text,
hosp_scope_soid,
sys_soid
)
SELECT DISTINCT
CAST(q.pis_common_qc_result_id AS VARCHAR(64)) AS lab_sqc_id,
q.pis_common_qc_result_id AS qc_result_id,
CAST(q.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'Miis60Pro' AS sys_soid
FROM ods_wn_ris.pis_common_qc_result q
LEFT JOIN public.basedata_organization org
ON CAST(q.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
q.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_medtech_pis_qctag_01_key ON tmp.tmp_medtech_pis_qctag_main(lab_sqc_id,
     sys_soid,
     hosp_scope_soid);
-- ========== 01 质控活动标签取数（从主临时表驱动回源取业务字段） ==========
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_01_qc;
CREATE TABLE tmp.tmp_medtech_pis_qctag_01_qc
(
lab_sqc_id varchar(64),
qc_result_id numeric(20),
qc_type_no varchar(2),
numerator numeric,
denominator numeric,
qc_year_month varchar(8),
qc_complete_at timestamp,
hospital_soid_text varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
lake_modified_at timestamp,
pathol_exam_type_code varchar(64),
pathol_exam_type_name varchar(64),
stain_method_code varchar(64),
stain_method_name varchar(64)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_01_qc
(
lab_sqc_id,
qc_result_id,
qc_type_no,
numerator,
denominator,
qc_year_month,
qc_complete_at,
hospital_soid_text,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
lake_modified_at,
pathol_exam_type_code,
pathol_exam_type_name,
stain_method_code,
stain_method_name
)
SELECT
m.lab_sqc_id AS lab_sqc_id,
     -- 实验室质控标识，取质控填报记录主键
q.pis_common_qc_result_id AS qc_result_id,
     -- 质控填报记录原始主键，用于回连与增量重算
q.qc_type_no AS qc_type_no,
     -- 质控类型代码，3=免疫组化室间质评、4=分子病理室间质评、6=分子病理检测室内质控、7=细胞学抽查复核
COALESCE(q.numerator,
     0) AS numerator,
     -- 分子，室间质评为合格次数，室内质控为合格检测数，抽查复核为诊断符合份数
COALESCE(q.denominator,
     0) AS denominator,
     -- 分母，室间质评为参加次数，室内质控为检测总数，抽查复核为抽查份数
q.qc_year_month AS qc_year_month,
     -- 质控归属年月
COALESCE(q.modified_at,
     q.created_at) AS qc_complete_at,
     -- 质控完成时间，取填报记录最后修改时间
m.hospital_soid_text AS hospital_soid_text,
     -- 源机构代码文本，仅作院区与机构字典回连键
m.hospital_soid_text AS hospital_area_id,
     -- 院区标识，填报表仅提供机构代码，按机构代码保留文本
m.hospital_soid_text AS hospital_area_no,
     -- 院区编码，填报表仅提供机构代码，按机构代码保留文本
m.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID，取机构字典 id
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
     -- 医院SOID，取院区字典 id
m.sys_soid AS sys_soid,
     -- 系统SOID
CAST(q.is_del AS SMALLINT) AS is_del,
     -- 逻辑删除
q.created_at AS created_at,
     -- 质控填报记录创建时间
q.modified_at AS modified_at,
     -- 质控填报记录最后修改时间
q.lake_modified_at AS lake_modified_at,
     -- 源端湖更新时间
CASE
WHEN q.qc_type_no = '7' 
THEN pat_type_vs.value_no
WHEN q.qc_type_no IN ('4',
     '6') 
THEN COALESCE(mol_type_vs.value_no,
     '-1')
ELSE '-1'
END AS pathol_exam_type_code,
     -- 病理类型代码，细胞学抽查取字典编码，分子病理室间质评与室内质控取分子病理字典
CASE
WHEN q.qc_type_no = '7' 
THEN pat_type_vs.value_desc
WHEN q.qc_type_no IN ('4',
     '6') 
THEN COALESCE(mol_type_vs.value_desc,
     '-1')
ELSE '-1'
END AS pathol_exam_type_name,
     -- 病理类型名称，细胞学抽查取字典名称，分子病理室间质评与室内质控取分子病理字典
CASE 
WHEN q.qc_type_no = '3' 
THEN stain_vs.value_no 
ELSE '-1' 
END AS stain_method_code,
     -- 染色方式代码，免疫组化室间质评取字典编码
CASE 
WHEN q.qc_type_no = '3' 
THEN stain_vs.value_desc 
ELSE '-1' 
END AS stain_method_name -- 染色方式名称，免疫组化室间质评取字典名称
FROM tmp.tmp_medtech_pis_qctag_main m
INNER JOIN ods_wn_ris.pis_common_qc_result q
ON m.qc_result_id = q.pis_common_qc_result_id
LEFT JOIN public.basedata_organization hos
ON m.hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.value_set pat_type_vs
ON pat_type_vs.code_system_id = '399627060'
AND pat_type_vs.value_desc = '细胞病理'
AND pat_type_vs.is_del = '0'
LEFT JOIN public.value_set mol_type_vs
ON mol_type_vs.code_system_id = '399627060'
AND mol_type_vs.value_desc = '分子病理'
AND mol_type_vs.is_del = '0'
LEFT JOIN public.value_set stain_vs
ON stain_vs.code_system_id = '399630642'
AND stain_vs.value_desc = '免疫组化'
AND stain_vs.is_del = '0'
WHERE
q.qc_type_no IN ('3',
     '4',
     '6',
     '7')
;
CREATE INDEX idx_tmp_medtech_pis_qctag_01_qc_key ON tmp.tmp_medtech_pis_qctag_01_qc(lab_sqc_id,
     sys_soid,
     hosp_scope_soid);
-- ========== 99 业务结果宽表 ==========
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_99_final;
CREATE TABLE tmp.tmp_medtech_pis_qctag_99_final
(
lab_sqc_id varchar(64),
iqc_flag varchar(8),
sqc_flag varchar(8),
eqc_flag varchar(8),
qc_complete_at timestamp,
qc_pass_flag varchar(8),
qc_diag_cons_flag varchar(8),
medtech_ris_pathol_exam_id varchar(64),
person_id varchar(64),
encounter_id varchar(64),
encounter_type_code_plc varchar(64),
encounter_type_no_plc varchar(64),
encounter_type_name_plc varchar(128),
req_dept_id varchar(64),
req_dept_no varchar(64),
req_dept_name varchar(128),
req_at timestamp,
pathol_exam_type_code varchar(64),
pathol_exam_type_name varchar(64),
pis_specimen_id varchar(64),
pis_section_id varchar(64),
surg_quick_pathol_dx_flag varchar(8),
hpd_pathol_dx_flag varchar(8),
cpd_pathol_dx_flag varchar(8),
mpd_pathol_dx_flag varchar(8),
slice_qualified_flag varchar(8),
slice_excellent_flag varchar(8),
stain_method_code varchar(64),
stain_method_name varchar(64),
stain_ihc_flag varchar(8),
stain_he_flag varchar(8),
stain_qualified_flag varchar(8),
stain_excellent_flag varchar(8),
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
INSERT INTO tmp.tmp_medtech_pis_qctag_99_final
(
lab_sqc_id,
iqc_flag,
sqc_flag,
eqc_flag,
qc_complete_at,
qc_pass_flag,
qc_diag_cons_flag,
medtech_ris_pathol_exam_id,
person_id,
encounter_id,
encounter_type_code_plc,
encounter_type_no_plc,
encounter_type_name_plc,
req_dept_id,
req_dept_no,
req_dept_name,
req_at,
pathol_exam_type_code,
pathol_exam_type_name,
pis_specimen_id,
pis_section_id,
surg_quick_pathol_dx_flag,
hpd_pathol_dx_flag,
cpd_pathol_dx_flag,
mpd_pathol_dx_flag,
slice_qualified_flag,
slice_excellent_flag,
stain_method_code,
stain_method_name,
stain_ihc_flag,
stain_he_flag,
stain_qualified_flag,
stain_excellent_flag,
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
i.lab_sqc_id AS lab_sqc_id,
     -- 实验室质控标识
CASE 
WHEN i.qc_type_no = '6' 
THEN '98175' 
ELSE '98176' 
END AS iqc_flag,
     -- 室内质控标志，分子病理检测室内质控（QC_TYPE_NO=6）记是
CASE 
WHEN i.qc_type_no = '7' 
THEN '98175' 
ELSE '98176' 
END AS sqc_flag,
     -- 抽查质控标志，细胞学抽查复核记是
CASE 
WHEN i.qc_type_no IN ('3',
     '4') 
THEN '98175' 
ELSE '98176' 
END AS eqc_flag,
     -- 室间质评参加标志，免疫组化与分子病理室间质评记是
i.qc_complete_at AS qc_complete_at,
     -- 质控完成时间
CASE
WHEN i.qc_type_no IN ('3',
     '4')
AND i.denominator > 0
AND i.numerator >= i.denominator
THEN '98175'
WHEN i.qc_type_no = '6'
AND i.denominator > 0
AND i.numerator >= i.denominator
THEN '98175'
ELSE '98176'
END AS qc_pass_flag,
     -- 质控合格标志，室间质评与分子病理室内质控本期全部合格记是
CASE 
WHEN i.qc_type_no = '7' 
AND i.denominator > 0 
AND i.numerator >= i.denominator 
THEN '98175' 
ELSE '98176' 
END AS qc_diag_cons_flag,
     -- 质控诊断符合标志，细胞学抽查诊断全部符合记是
'-1' AS medtech_ris_pathol_exam_id,
     -- 病理检查标识，质控填报表无报告级来源，无关联占位
'-1' AS person_id,
     -- 个人信息标识，质控活动无患者级来源，无关联占位
'-1' AS encounter_id,
     -- 就诊标识，质控活动无就诊级来源，无关联占位
'-1' AS encounter_type_code_plc,
     -- 就诊类型代码，质控活动无就诊级来源，无关联占位
'-1' AS encounter_type_no_plc,
     -- 就诊类型编码，质控活动无就诊级来源，无关联占位
'-1' AS encounter_type_name_plc,
     -- 就诊类型名称，质控活动无就诊级来源，无关联占位
'-1' AS req_dept_id,
     -- 申请科室标识，质控活动无申请单级来源，无关联占位
'-1' AS req_dept_no,
     -- 申请科室编码，质控活动无申请单级来源，无关联占位
'-1' AS req_dept_name,
     -- 申请科室名称，质控活动无申请单级来源，无关联占位
TIMESTAMP '1970-01-01 00:00:00' AS req_at,
     -- 申请时间，质控活动无申请时间来源，无关联占位时间戳
i.pathol_exam_type_code AS pathol_exam_type_code,
     -- 病理类型代码
i.pathol_exam_type_name AS pathol_exam_type_name,
     -- 病理类型名称
'-1' AS pis_specimen_id,
     -- 病理标本标识，质控填报表无标本级来源，无关联占位
'-1' AS pis_section_id,
     -- 病理切片标识，质控填报表无切片级来源，无关联占位
'0' AS surg_quick_pathol_dx_flag,
     -- 术中快速病理诊断标志，本批质控类型无术中快速口径，口径待补
'0' AS hpd_pathol_dx_flag,
     -- 组织病理诊断标志，本批质控类型未确认组织病理口径，口径待补
CASE 
WHEN i.qc_type_no = '7' 
THEN '98175' 
ELSE '0' 
END AS cpd_pathol_dx_flag,
     -- 细胞病理诊断标志，细胞学抽查复核记是
CASE 
WHEN i.qc_type_no IN ('4',
     '6') 
THEN '98175' 
ELSE '0' 
END AS mpd_pathol_dx_flag,
     -- 分子病理诊断标志，分子病理室间质评与分子病理室内质控记是
'0' AS slice_qualified_flag,
     -- 切片合格标志，本表无单张切片评价明细，口径待补
'0' AS slice_excellent_flag,
     -- 切片优良标志，本表无单张切片评价明细，口径待补
i.stain_method_code AS stain_method_code,
     -- 染色方式代码
i.stain_method_name AS stain_method_name,
     -- 染色方式名称
CASE 
WHEN i.qc_type_no = '3' 
THEN '98175' 
ELSE '0' 
END AS stain_ihc_flag,
     -- 免疫组化染色标志，免疫组化室间质评记是
CASE 
WHEN i.qc_type_no = '3' 
THEN '98176' 
ELSE '0' 
END AS stain_he_flag,
     -- HE染色标志，免疫组化室间质评记录非HE染色
'0' AS stain_qualified_flag,
     -- 染色合格标志，本表无单张切片染色评价明细，口径待补
'0' AS stain_excellent_flag,
     -- 染色优良标志，本表无单张切片染色评价明细，口径待补
'1' AS current_status,
     -- 当前记录状态，有效
i.hospital_area_id AS hospital_area_id,
     -- 院区标识
i.hospital_area_no AS hospital_area_no,
     -- 院区编码
i.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
i.hospital_soid AS hospital_soid,
     -- 医院SOID
i.sys_soid AS sys_soid,
     -- 系统SOID
i.is_del AS is_del,
     -- 逻辑删除
i.created_at AS created_at,
     -- 原始创建时间
i.modified_at AS modified_at,
     -- 原始修改时间
'WN_RIS' AS sys_data_source,
     -- 数据来源系统，病理 RIS
'0' AS is_sync,
     -- 同步标志
CURRENT_TIMESTAMP AS local_created_at,
     -- 本地创建时间
CURRENT_TIMESTAMP AS local_modified_at,
     -- 本地修改时间
CAST(i.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
     -- 源表湖更新时间
CAST(CURRENT_TIMESTAMP AS VARCHAR(64)) AS local_table_created_at -- 本地表创建时间
FROM tmp.tmp_medtech_pis_qctag_01_qc i
;
CREATE INDEX idx_tmp_medtech_pis_qctag_99_key ON tmp.tmp_medtech_pis_qctag_99_final(lab_sqc_id,
     sys_soid,
     hosp_scope_soid);
-- ========== 删除本批增量范围内的历史行 ==========
DELETE 
FROM public.MEDTECH_PIS_QCTAG t
USING tmp.tmp_medtech_pis_qctag_main m
WHERE
t.lab_sqc_id = m.lab_sqc_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
-- ========== 写入目标表 ==========
INSERT INTO public.MEDTECH_PIS_QCTAG
(
lab_sqc_id,
iqc_flag,
sqc_flag,
eqc_flag,
qc_complete_at,
qc_pass_flag,
qc_diag_cons_flag,
medtech_ris_pathol_exam_id,
person_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
req_dept_id,
req_dept_no,
req_dept_name,
req_at,
pathol_exam_type_code,
pathol_exam_type_name,
pis_specimen_id,
pis_section_id,
surg_quick_pathol_dx_flag,
hpd_pathol_dx_flag,
cpd_pathol_dx_flag,
mpd_pathol_dx_flag,
slice_qualified_flag,
slice_excellent_flag,
stain_method_code,
stain_method_name,
stain_ihc_flag,
stain_he_flag,
stain_qualified_flag,
stain_excellent_flag,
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
f.lab_sqc_id AS lab_sqc_id,
     -- 实验室质控标识
f.iqc_flag AS iqc_flag,
     -- 室内质控标志
f.sqc_flag AS sqc_flag,
     -- 抽查质控标志
f.eqc_flag AS eqc_flag,
     -- 室间质评参加标志
f.qc_complete_at AS qc_complete_at,
     -- 质控完成时间
f.qc_pass_flag AS qc_pass_flag,
     -- 质控合格标志
f.qc_diag_cons_flag AS qc_diag_cons_flag,
     -- 质控诊断符合标志
f.medtech_ris_pathol_exam_id AS medtech_ris_pathol_exam_id,
     -- 病理检查标识
f.person_id AS person_id,
     -- 个人信息标识
f.encounter_id AS encounter_id,
     -- 就诊标识
f.encounter_type_code_plc AS encounter_type_code,
     -- 就诊类型代码
f.encounter_type_no_plc AS encounter_type_no,
     -- 就诊类型编码
f.encounter_type_name_plc AS encounter_type_name,
     -- 就诊类型名称
f.req_dept_id AS req_dept_id,
     -- 申请科室标识
f.req_dept_no AS req_dept_no,
     -- 申请科室编码
f.req_dept_name AS req_dept_name,
     -- 申请科室名称
f.req_at AS req_at,
     -- 申请时间
f.pathol_exam_type_code AS pathol_exam_type_code,
     -- 病理类型代码
f.pathol_exam_type_name AS pathol_exam_type_name,
     -- 病理类型名称
f.pis_specimen_id AS pis_specimen_id,
     -- 病理标本标识
f.pis_section_id AS pis_section_id,
     -- 病理切片标识
f.surg_quick_pathol_dx_flag AS surg_quick_pathol_dx_flag,
     -- 术中快速病理诊断标志
f.hpd_pathol_dx_flag AS hpd_pathol_dx_flag,
     -- 组织病理诊断标志
f.cpd_pathol_dx_flag AS cpd_pathol_dx_flag,
     -- 细胞病理诊断标志
f.mpd_pathol_dx_flag AS mpd_pathol_dx_flag,
     -- 分子病理诊断标志
f.slice_qualified_flag AS slice_qualified_flag,
     -- 切片合格标志
f.slice_excellent_flag AS slice_excellent_flag,
     -- 切片优良标志
f.stain_method_code AS stain_method_code,
     -- 染色方式代码
f.stain_method_name AS stain_method_name,
     -- 染色方式名称
f.stain_ihc_flag AS stain_ihc_flag,
     -- 免疫组化染色标志
f.stain_he_flag AS stain_he_flag,
     -- HE染色标志
f.stain_qualified_flag AS stain_qualified_flag,
     -- 染色合格标志
f.stain_excellent_flag AS stain_excellent_flag,
     -- 染色优良标志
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
     -- 原始创建时间
f.modified_at AS modified_at,
     -- 原始修改时间
f.sys_data_source AS sys_data_source,
     -- 数据来源系统
f.is_sync AS is_sync,
     -- 同步标志
f.local_created_at AS local_created_at,
     -- 本地创建时间
f.local_modified_at AS local_modified_at,
     -- 本地修改时间
f.source_table_created_at AS source_table_created_at,
     -- 源表湖更新时间
f.local_table_created_at AS local_table_created_at -- 本地表创建时间
FROM tmp.tmp_medtech_pis_qctag_99_final f
WHERE
COALESCE(f.is_del,
     0) = 0
;
-- ========== 清理临时表 ==========
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_99_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_01_qc;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_main;
```

## 子作业 2 (job516174220515338243 - MEDTECH_PIS_QCTAG_HRC_60_re)

目标表：PUBLIC.MEDTECH_PIS_QCTAG_HRC


```sql
-- ============================================================
-- MEDTECH_PIS_QCTAG_HRC 医技检查病理质控专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_PIS_QCTAG_HRC（病理质量标签表_专职人力统计）
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_ris）
-- 目标库: public
-- 规则: _HRC 按快照重建且 STAT_DATE_AT 取 CURRENT_DATE - 1；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_病理专业ODS_SQL补全.xlsx 病理专业!T3 与 T6（ODS_SQL 列）
-- 目标契约: HOSPITAL_HDW_GA2604 public.medtech_pis_qctag_hrc，现场 31 字段，主键 report_detail_id + stat_date_at + sys_soid + hosp_scope_soid
-- ============================================================
-- 指标口径实现（病理专业!ODS_SQL T3、T6 与标签列 T21）:
-- HR_HCM_MGT_DOC_S_DCNT_MD   病理医师人数     来源 ods_wn_ris.pis_common_qc_result，QC_TYPE_NO = '1'
-- HR_HCM_MGT_DOC_S_DCNT_TEC  病理技术人员数   来源 ods_wn_ris.pis_common_qc_result，QC_TYPE_NO = '2'
-- PATH_DEPT_FLAG             病理科标志       填报记录 QC_TYPE_NO IN ('1',
    '2') 记 98175，其余记 98176
-- FULL_DOCTOR_FLAG           专职医师人员标志 QC_TYPE_NO = '1' 的填报记录记 98175，QC_TYPE_NO = '2' 记 98176
-- FULL_TECH_FLAG             专职技术人员标志 QC_TYPE_NO = '2' 的填报记录记 98175，QC_TYPE_NO = '1' 记 98176
-- ============================================================
-- SNAPSHOT_DECISION: 本表为 _HRC 快照表，按通用模板第 13 节不设 lake_modified_at 增量水位。
-- STAT_DATE_AT 统一取 TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')，最终 DELETE 先按该快照日清理本系统旧行，再整批重建。
-- ============================================================
-- STAT_PERIOD_DECISION: ODS_SQL 中的统计起止日期 2026-01-01 与 2026-12-31 是指标期参数落地，
-- 不属于标签表范围条件。标签表只承载填报记录及其标志，统计期由下游指标按 qc_year_month 过滤，
-- 因此本脚本不写死年度日期常量，避免跨年度重跑时漏数。
-- ============================================================
-- UNMAPPED_FIELDS：DEPT_ID、DEPT_NO、DEPT_NAME、PIS_TECH_ID、PIS_TECH_NO、PIS_TECH_NAME。
-- ODS_SQL 指定的 ods_wn_ris.pis_common_qc_result 为填报记录粒度，只有分子、分母、机构与质量年月字段，
-- 没有科室标识与人员标识字段，现场 PIS 侧也没有填报记录到科室、人员的结构化关联键，
-- 按显式类型空值输出，缺口见覆盖报告。不拿填报人 created_name 冒充病理专职人员。
-- ============================================================
-- PENDING_CONFIRMATION:
-- 1. 指标清单_V1.2 把 HR_HCM_MGT_DOC_S_DCNT_MD 与 HR_HCM_MGT_DOC_S_DCNT_TEC 的事实粒度记为一行一名职工、
--    源系统记为 HIS.HR_STAFF；ODS_SQL 列实际落地为质控填报通用表的月度汇总记录，二者粒度不一致。
--    本脚本严格按 ODS_SQL 列生成，不混用人事名册来源。如需人员名册粒度，需另行补齐人事来源后再生成。
-- 2. GA2604 现场 ods_win60.employee_info、organization_x_employee、organization 三张人员配置表均为空，
--    通用模板第 13 节的 Win60 人员配置口径当前无法产出人员，故本表人员范围以 PIS 质控填报记录表达。
-- 3. ods_wn_ris.pis_common_qc_result 现场为 0 行，脚本可正常执行但结果为空，属数据面缺口。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_hrc_main;
CREATE TABLE tmp.tmp_medtech_pis_qctag_hrc_main
(
report_detail_id varchar(64),
stat_date_at varchar(8),
sys_soid varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
hospital_soid_text varchar(64),
pis_common_qc_result_id numeric
);
INSERT INTO tmp.tmp_medtech_pis_qctag_hrc_main
(
report_detail_id,
stat_date_at,
sys_soid,
hosp_scope_soid,
hospital_soid,
hospital_soid_text,
pis_common_qc_result_id
)
SELECT DISTINCT
CAST(q.pis_common_qc_result_id AS VARCHAR(64)) AS report_detail_id,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS stat_date_at,
'WN_RIS' AS sys_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hospital_soid,
CAST(q.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
q.pis_common_qc_result_id AS pis_common_qc_result_id
FROM ods_wn_ris.pis_common_qc_result q
LEFT JOIN public.basedata_organization org
ON CAST(q.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
q.is_del = 0
AND q.qc_type_no IN ('1',
     '2')
;
CREATE INDEX idx_tmp_medtech_pis_qctag_hrc_main_key ON tmp.tmp_medtech_pis_qctag_hrc_main (report_detail_id,
     stat_date_at,
     sys_soid,
     hosp_scope_soid);
CREATE INDEX idx_tmp_medtech_pis_qctag_hrc_main_src_key ON tmp.tmp_medtech_pis_qctag_hrc_main (pis_common_qc_result_id);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_hrc_01_base;
CREATE TABLE tmp.tmp_medtech_pis_qctag_hrc_01_base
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
pis_tech_id varchar(64),
pis_tech_no varchar(64),
pis_tech_name varchar(128),
full_tech_flag varchar(8),
full_doctor_flag varchar(8),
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
path_dept_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_hrc_01_base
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
pis_tech_id,
pis_tech_no,
pis_tech_name,
full_tech_flag,
full_doctor_flag,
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
path_dept_flag
)
SELECT
m.report_detail_id AS report_detail_id,
m.stat_date_at AS stat_date_at,
'02' AS stat_type_no,
CAST('月报' AS VARCHAR(64)) AS stat_type_name,
'01' AS stat_source_no,
CAST('业务定期汇总' AS VARCHAR(64)) AS stat_source_name,
CURRENT_TIMESTAMP AS stat_dat_ver,
NULL::VARCHAR(64) AS dept_id,
NULL::VARCHAR(32) AS dept_no,
NULL::VARCHAR(64) AS dept_name,
NULL::VARCHAR(64) AS pis_tech_id,
NULL::VARCHAR(64) AS pis_tech_no,
NULL::VARCHAR(128) AS pis_tech_name,
CASE
WHEN q.qc_type_no = '2' 
THEN '98175'
ELSE '98176'
END AS full_tech_flag,
CASE
WHEN q.qc_type_no = '1' 
THEN '98175'
ELSE '98176'
END AS full_doctor_flag,
'1' AS current_status,
m.hospital_soid_text AS hospital_area_id,
m.hospital_soid_text AS hospital_area_no,
m.hosp_scope_soid AS hosp_scope_soid,
m.hospital_soid AS hospital_soid,
m.sys_soid AS sys_soid,
CAST(0 AS SMALLINT) AS is_del,
q.created_at AS created_at,
q.modified_at AS modified_at,
'WN_RIS' AS sys_data_source,
'0' AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
q.modified_at AS local_modified_at,
CAST(q.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS VARCHAR(64)) AS local_table_created_at,
CASE
WHEN q.qc_type_no IN ('1',
     '2') 
THEN '98175'
ELSE '98176'
END AS path_dept_flag
FROM tmp.tmp_medtech_pis_qctag_hrc_main m
INNER JOIN ods_wn_ris.pis_common_qc_result q
ON m.pis_common_qc_result_id = q.pis_common_qc_result_id
WHERE
q.is_del = 0
;
CREATE INDEX idx_tmp_medtech_pis_qctag_hrc_01_base_key ON tmp.tmp_medtech_pis_qctag_hrc_01_base (report_detail_id,
     stat_date_at,
     sys_soid,
     hosp_scope_soid);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_hrc_final;
CREATE TABLE tmp.tmp_medtech_pis_qctag_hrc_final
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
pis_tech_id varchar(64),
pis_tech_no varchar(64),
pis_tech_name varchar(128),
full_tech_flag varchar(8),
full_doctor_flag varchar(8),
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
path_dept_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_hrc_final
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
pis_tech_id,
pis_tech_no,
pis_tech_name,
full_tech_flag,
full_doctor_flag,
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
path_dept_flag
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
b.pis_tech_id AS pis_tech_id,
b.pis_tech_no AS pis_tech_no,
b.pis_tech_name AS pis_tech_name,
b.full_tech_flag AS full_tech_flag,
b.full_doctor_flag AS full_doctor_flag,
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
b.path_dept_flag AS path_dept_flag
FROM tmp.tmp_medtech_pis_qctag_hrc_01_base b
;
DELETE 
FROM public.medtech_pis_qctag_hrc
WHERE
STAT_DATE_AT = TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')
AND SYS_SOID = 'WN_RIS'
;
INSERT INTO public.medtech_pis_qctag_hrc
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
pis_tech_id,
pis_tech_no,
pis_tech_name,
full_tech_flag,
full_doctor_flag,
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
path_dept_flag
)
SELECT
f.report_detail_id AS report_detail_id,
     -- 报告明细标识，取质控填报记录主键
f.stat_date_at AS stat_date_at,
     -- 报告统计日期，取快照日 CURRENT_DATE - 1
f.stat_type_no AS stat_type_no,
     -- 统计报告类型编码，02 为月报
f.stat_type_name AS stat_type_name,
     -- 统计报告类型名称
f.stat_source_no AS stat_source_no,
     -- 统计数据来源编码
f.stat_source_name AS stat_source_name,
     -- 统计数据来源名称
f.stat_dat_ver AS stat_dat_ver,
     -- 报告刷新时间戳
f.dept_id AS dept_id,
     -- 科室标识，填报记录无科室来源
f.dept_no AS dept_no,
     -- 科室编码，填报记录无科室来源
f.dept_name AS dept_name,
     -- 科室名称，填报记录无科室来源
f.pis_tech_id AS pis_tech_id,
     -- 病理专职人员标识，填报记录无人员来源
f.pis_tech_no AS pis_tech_no,
     -- 病理专职人员编码，填报记录无人员来源
f.pis_tech_name AS pis_tech_name,
     -- 病理专职人员姓名，填报记录无人员来源
f.full_tech_flag AS full_tech_flag,
     -- 专职技术人员标志 98175 是 98176 否
f.full_doctor_flag AS full_doctor_flag,
     -- 专职医师人员标志 98175 是 98176 否
f.current_status AS current_status,
     -- 当前记录状态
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
     -- 创建日期时间，取填报记录创建时间
f.modified_at AS modified_at,
     -- 最后修改日期时间，取填报记录修改时间
f.sys_data_source AS sys_data_source,
     -- 数据来源标识
f.is_sync AS is_sync,
     -- 有效性标记
f.local_created_at AS local_created_at,
     -- 本地记录创建时间
f.local_modified_at AS local_modified_at,
     -- 本地记录修改时间
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间，取填报表 lake_modified_at
f.local_table_created_at AS local_table_created_at,
     -- 本地表更新时间
f.path_dept_flag AS path_dept_flag -- 病理科标志 98175 是 98176 否
FROM tmp.tmp_medtech_pis_qctag_hrc_final f
;
```

## 子作业 3 (job516174207630436356 - MEDTECH_PIS_QCTAG_RPT_60_re)

目标表：PUBLIC.MEDTECH_PIS_QCTAG_RPT


```sql
-- ============================================================
-- MEDTECH_PIS_QCTAG_RPT 医技检查病理质控专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_PIS_QCTAG_RPT
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_ris）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_病理专业ODS_SQL补全.xlsx 病理专业!T17:T25 与 T38:T40（ODS_SQL 列）
--           T26、T27 已按 2026-11-18 复核结论归属 MEDTECH_PIS_QCTAG，不再计入本表
-- 目标契约: HOSPITAL_HDW_GA2604 public.medtech_pis_qctag_rpt，现场 42 字段，主键 pis_qctag_rpt_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 本次重生成（按通用 ETL 抽取模板规则重构，替换旧 ods_wn_ris.ris_list 口径）:
-- 1. 来源改为 ODS_SQL 列指定的 PIS 病理信息系统表，并逐表在现场 GA2604 ods_wn_ris 核验：
--    pis_exam_report、pis_exam_task、pis_exam_category、pis_flow、pis_registration、
--    pis_exam_task_relate、pis_exam_result。
-- 2. 报告粒度：一张主报告一行，主报告口径为 add_report_flag = 98176 且 report_status_no >= '50'。
-- 3. 主临时表按参与源表分段 
UNION，每段 ODS 源表不超过 4 张，全部从报告主表回连取 key 与机构。
-- 4. 下游业务临时表全部从主临时表驱动，未使用派生表子查询，未使用公共表表达式，未使用通配字段。
-- 5. 类型对齐目标：报告标识统一 CAST 转 varchar，source_table_created_at 取报告源表 lake_modified_at。
-- ============================================================
-- 指标口径实现（病理专业!ODS_SQL T17:T28 与 T38:T40）:
-- SURG_QUICK_PATHOL_DX_FLAG     报告类别 flow_no = 'frozen' 且主报告已完成，记 98175，否则 98176
-- HPD_PATHOL_DX_FLAG            报告类别 flow_no = 'biopsy' 且主报告已完成，记 98175，否则 98176
-- CPD_PATHOL_DX_FLAG            报告类别 flow_no = 'cytopathology' 且主报告已完成，记 98175，否则 98176
-- MPD_PATHOL_DX_FLAG            报告类别 flow_no = 'molecular' 且主报告已完成，记 98175，否则 98176
-- RELEASE_ON_TIME_FLAG          取 pis_exam_task.timely_report_qc_status 与 overdue_at：
--                               399629903 按 report.review_at 判定，399629904 按 report.publish_at 判定，
--                               完成时间小于等于 overdue_at 记 98175，超期记 98176，
--                               截止时间缺失或时限状态为空时记字符 0，表示待判定，按指标清单不直接计为不及时
-- SURG_QUICK_DX_X_PARAFFIN_FLAG 石蜡报告（flow_no = 'biopsy'）的检查任务经 pis_exam_task_relate 关联术中冰冻任务，
--                               且 pis_exam_result 存在 report_item_no = 'frozenAccordQc' 且结果 IN ('accord',
    'basicAccord')
--                               记录时记 98175，否则 98176
-- 主报告已完成口径沿用 ODS_SQL 原文：add_report_flag = 98176、report_status_no >= '50'，
-- 并保留及时状态限定（timely_report_qc_status 为空、不等于 399629904，或 report_status_no >= '60'）。
-- ============================================================
-- FLAG_ZERO_OVERRIDE：下列 flag 在指标清单与现场 PIS 结构中均无报告级结构化来源，
-- 按目标表值域（98175=是、98176=否）统一输出否值 98176，不做无证据的“是”判断，
-- 也不代表业务口径已闭环，字段口径仍待补：
-- PATHOL_DX_X_CLIN_FLAG   病理诊断与临床诊断代码符合标志，需病理诊断编码与临床诊断编码对照及质控判定
-- LAB_SQC_FLAG            抽查质控标志（病理标签文档口径，非室内质控）。指标清单中细胞学抽查类指标（第 35-37 行）
--                         落在 MEDTECH_PIS_QCTAG.SQC_FLAG / QC_DIAG_CONS_FLAG，本表没有对应的报告级指标
-- LAB_SQC_PASS_FLAG       抽查质控诊断符合标志，口径同上，本表没有对应的报告级指标
-- PATHOL_DX_FULL_FLAG     病理诊断填写完整标志，指标清单未给出完整性判定口径
-- PATHOL_DX_CODE_PASS_FLAG 病理诊断代码正确标志，需病理编码质控判定
-- LAB_SQC_DIAG_CONS_FLAG  现场目标表新增字段，病理标签文档与指标清单均无字段定义与口径
-- ============================================================
-- INDICATOR_ATTRIBUTION（2026-11-18 复核更正）：指标清单第 26、27 行
-- RATE_PAT_PDX_RPT_RPTD_CNT_MOL_IQC_PASS 与 PAT_PDX_RPT_RPTD_CNT_MOL_IQC_PASS（分子病理检测室内质控合格率与合格报告数）
-- 不属于本表，其标签表应为 MEDTECH_PIS_QCTAG，
-- 标签字段为 IQC_FLAG（室内质控标志）与 QC_PASS_FLAG（质控合格标志），分子病理由 PATHOL_EXAM_TYPE_CODE 区分。
-- 依据：该两行 ODS_SQL 取的是 pis_common_qc_result.QC_TYPE_NO = '6' 月度质控填报，属质控记录粒度而非报告粒度，
-- MEDTECH_PIS_QCTAG 主键为 lab_sqc_id、已含 iqc_flag/sqc_flag/eqc_flag/qc_pass_flag/qc_diag_cons_flag 质控标志组，
-- 同类第 29-37 行（室间质评、抽查质控）在清单中均归属该表。
-- 本表因此只保留第 28 行「同期分子病理检测报告总数」的 MPD_PATHOL_DX_FLAG，
-- 该标志同时作为第 26 行比率指标的分母来源，本表不再承载第 26、27 行的室内质控合格口径。
-- ============================================================
-- UNMAPPED_FIELDS：PATHOL_DX_CODE、PATHOL_DX_NO、PATHOL_DX_NAME。
-- 现场 PIS 仅有 pis_exam_report.diag_content 病理诊断自由文本，没有诊断编码字典落地，
-- 不按诊断名称猜测编码，本脚本不写入这三列（目标列允许为空），缺口见交付说明。
-- ============================================================
-- DICTIONARY_DECISION：pis_exam_category、pis_flow 为病理报告类别配置字典，与 public.value_set 同类处理，
-- 不纳入主临时表增量水位，字典调整需全量重跑；其余参与取数的 ODS 业务表全部纳入增量捕获。
-- ============================================================
-- SOURCE_GAP / PENDING_CONFIRMATION：
-- 1. MPD_PATHOL_DX_FLAG 按 pis_flow.flow_no = 'molecular' 的报告类型映射落地，服务第 28 行报告总数（即第 26 行比率的分母），
--    与 ODS_SQL 中 pis_common_qc_result 月度填报口径的报告级一致性待确认；
--    第 26、27 行室内质控合格口径已更正归属 MEDTECH_PIS_QCTAG（见 INDICATOR_ATTRIBUTION）。
-- 2. 补充报告（add_report_flag = 98175）是否独立成行，指标清单未明确，当前只落主报告，避免重复计数。
-- 3. PIS 各表 hospital_soid 为数值型，与 public.basedata_organization.code 的对应关系需现场核对，
--    机构字典取不到时 HOSP_SCOPE_SOID 按模板规则回退 '1'。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_main;
CREATE TABLE tmp.tmp_medtech_pis_qctag_rpt_main
(
pis_qctag_rpt_id varchar(64),
pis_exam_report_id numeric,
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_rpt_main
(
pis_qctag_rpt_id,
pis_exam_report_id,
hospital_soid,
hosp_scope_soid,
sys_soid
)
SELECT DISTINCT
CAST(rp.pis_exam_report_id AS varchar(64)) AS pis_qctag_rpt_id,
rp.pis_exam_report_id AS pis_exam_report_id,
CAST(org.id AS varchar(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
'WN_RIS' AS sys_soid
FROM ods_wn_ris.pis_exam_report rp
INNER JOIN ods_wn_ris.pis_exam_task t
ON rp.pis_exam_task_id = t.pis_exam_task_id
LEFT JOIN public.basedata_organization org
ON CAST(t.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
rp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(rp.pis_exam_report_id AS varchar(64)) AS pis_qctag_rpt_id,
rp.pis_exam_report_id AS pis_exam_report_id,
CAST(org.id AS varchar(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
'WN_RIS' AS sys_soid
FROM ods_wn_ris.pis_exam_report rp
INNER JOIN ods_wn_ris.pis_exam_task t
ON rp.pis_exam_task_id = t.pis_exam_task_id
INNER JOIN ods_wn_ris.pis_registration g
ON t.pis_registration_id = g.pis_registration_id
LEFT JOIN public.basedata_organization org
ON CAST(t.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
g.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(rp.pis_exam_report_id AS varchar(64)) AS pis_qctag_rpt_id,
rp.pis_exam_report_id AS pis_exam_report_id,
CAST(org.id AS varchar(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
'WN_RIS' AS sys_soid
FROM ods_wn_ris.pis_exam_report rp
INNER JOIN ods_wn_ris.pis_exam_task t
ON rp.pis_exam_task_id = t.pis_exam_task_id
INNER JOIN ods_wn_ris.pis_exam_task_relate tr
ON tr.source_pis_exam_task_id = t.pis_exam_task_id
LEFT JOIN public.basedata_organization org
ON CAST(t.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
tr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(rp.pis_exam_report_id AS varchar(64)) AS pis_qctag_rpt_id,
rp.pis_exam_report_id AS pis_exam_report_id,
CAST(org.id AS varchar(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
'WN_RIS' AS sys_soid
FROM ods_wn_ris.pis_exam_report rp
LEFT JOIN public.basedata_organization org
ON CAST(rp.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN ods_wn_ris.pis_exam_result er
ON er.pis_exam_report_id = rp.pis_exam_report_id
WHERE
er.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_medtech_pis_qctag_rpt_main_key
ON tmp.tmp_medtech_pis_qctag_rpt_main
(
pis_qctag_rpt_id,
sys_soid,
hosp_scope_soid
);
CREATE INDEX idx_tmp_medtech_pis_qctag_rpt_main_report
ON tmp.tmp_medtech_pis_qctag_rpt_main
(
pis_exam_report_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_01_base;
CREATE TABLE tmp.tmp_medtech_pis_qctag_rpt_01_base
(
pis_qctag_rpt_id varchar(64),
medtech_ris_pathol_exam_id varchar(64),
person_id varchar(64),
encounter_id varchar(64),
encounter_type_code varchar(64),
req_dept_id varchar(64),
req_dept_no varchar(64),
req_dept_name varchar(128),
req_at timestamp,
report_at timestamp,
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
INSERT INTO tmp.tmp_medtech_pis_qctag_rpt_01_base
(
pis_qctag_rpt_id,
medtech_ris_pathol_exam_id,
person_id,
encounter_id,
encounter_type_code,
req_dept_id,
req_dept_no,
req_dept_name,
req_at,
report_at,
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
m.pis_qctag_rpt_id AS pis_qctag_rpt_id,
-- 病理检查标识：与病理检查主表 MEDTECH_RIS_PATHOL_EXAM 同为报告粒度标识
CAST(rp.pis_exam_report_id AS varchar(64)) AS medtech_ris_pathol_exam_id,
CAST(g.patient_no AS varchar(64)) AS person_id,
CAST(g.encounter_no AS varchar(64)) AS encounter_id,
CAST(g.encounter_type_code AS varchar(64)) AS encounter_type_code,
CAST(g.apply_dept_id AS varchar(64)) AS req_dept_id,
CAST(g.apply_dept_no AS varchar(64)) AS req_dept_no,
CAST(g.apply_dept_name AS varchar(128)) AS req_dept_name,
g.apply_at AS req_at,
rp.publish_at AS report_at,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_id,
CAST(t.hospital_soid AS varchar(64)) AS hospital_area_no,
m.hosp_scope_soid AS hosp_scope_soid,
m.hospital_soid AS hospital_soid,
m.sys_soid AS sys_soid,
CAST(0 AS smallint) AS is_del,
rp.created_at AS created_at,
rp.modified_at AS modified_at,
'WN_RIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
CAST(rp.lake_modified_at AS varchar(64)) AS source_table_created_at,
CAST(NOW() AS varchar(64)) AS local_table_created_at
FROM tmp.tmp_medtech_pis_qctag_rpt_main m
INNER JOIN ods_wn_ris.pis_exam_report rp
ON m.pis_exam_report_id = rp.pis_exam_report_id
INNER JOIN ods_wn_ris.pis_exam_task t
ON rp.pis_exam_task_id = t.pis_exam_task_id
INNER JOIN ods_wn_ris.pis_registration g
ON t.pis_registration_id = g.pis_registration_id
WHERE
rp.is_del = 0
AND rp.add_report_flag = 98176
AND rp.report_status_no >= '50'
AND t.is_del = 0
AND g.is_del = 0
;
CREATE INDEX idx_tmp_medtech_pis_qctag_rpt_01_base_key
ON tmp.tmp_medtech_pis_qctag_rpt_01_base
(
pis_qctag_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_02_flow;
CREATE TABLE tmp.tmp_medtech_pis_qctag_rpt_02_flow
(
pis_qctag_rpt_id varchar(64),
flow_no varchar(32),
surg_quick_pathol_dx_flag varchar(8),
hpd_pathol_dx_flag varchar(8),
cpd_pathol_dx_flag varchar(8),
mpd_pathol_dx_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_rpt_02_flow
(
pis_qctag_rpt_id,
flow_no,
surg_quick_pathol_dx_flag,
hpd_pathol_dx_flag,
cpd_pathol_dx_flag,
mpd_pathol_dx_flag
)
SELECT
m.pis_qctag_rpt_id AS pis_qctag_rpt_id,
f.flow_no AS flow_no,
CASE
WHEN f.flow_no = 'frozen'
AND MAX(
CASE
WHEN rp.add_report_flag = 98176
AND rp.report_status_no >= '50'
AND (
t.timely_report_qc_status IS NULL
OR t.timely_report_qc_status <> 399629904
OR rp.report_status_no >= '60'
)
THEN 1
ELSE 0
END
) = 1
THEN '98175'
ELSE '98176'
END AS surg_quick_pathol_dx_flag,
CASE
WHEN f.flow_no = 'biopsy'
AND MAX(
CASE
WHEN rp.add_report_flag = 98176
AND rp.report_status_no >= '50'
AND (
t.timely_report_qc_status IS NULL
OR t.timely_report_qc_status <> 399629904
OR rp.report_status_no >= '60'
)
THEN 1
ELSE 0
END
) = 1
THEN '98175'
ELSE '98176'
END AS hpd_pathol_dx_flag,
CASE
WHEN f.flow_no = 'cytopathology'
AND MAX(
CASE
WHEN rp.add_report_flag = 98176
AND rp.report_status_no >= '50'
AND (
t.timely_report_qc_status IS NULL
OR t.timely_report_qc_status <> 399629904
OR rp.report_status_no >= '60'
)
THEN 1
ELSE 0
END
) = 1
THEN '98175'
ELSE '98176'
END AS cpd_pathol_dx_flag,
CASE
WHEN f.flow_no = 'molecular'
AND MAX(
CASE
WHEN rp.add_report_flag = 98176
AND rp.report_status_no >= '50'
AND (
t.timely_report_qc_status IS NULL
OR t.timely_report_qc_status <> 399629904
OR rp.report_status_no >= '60'
)
THEN 1
ELSE 0
END
) = 1
THEN '98175'
ELSE '98176'
END AS mpd_pathol_dx_flag
FROM tmp.tmp_medtech_pis_qctag_rpt_main m
INNER JOIN ods_wn_ris.pis_exam_report rp
ON m.pis_exam_report_id = rp.pis_exam_report_id
INNER JOIN ods_wn_ris.pis_exam_task t
ON rp.pis_exam_task_id = t.pis_exam_task_id
INNER JOIN ods_wn_ris.pis_exam_category c
ON t.pis_exam_category_id = c.pis_exam_category_id
INNER JOIN ods_wn_ris.pis_flow f
ON c.pis_flow_id = f.pis_flow_id
WHERE
rp.is_del = 0
AND rp.add_report_flag = 98176
AND rp.report_status_no >= '50'
AND t.is_del = 0
AND c.is_del = 0
AND f.is_del = 0
GROUP BY
m.pis_qctag_rpt_id,
f.flow_no
;
CREATE INDEX idx_tmp_medtech_pis_qctag_rpt_02_flow_key
ON tmp.tmp_medtech_pis_qctag_rpt_02_flow
(
pis_qctag_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_03_timely;
CREATE TABLE tmp.tmp_medtech_pis_qctag_rpt_03_timely
(
pis_qctag_rpt_id varchar(64),
release_on_time_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_rpt_03_timely
(
pis_qctag_rpt_id,
release_on_time_flag
)
SELECT
m.pis_qctag_rpt_id AS pis_qctag_rpt_id,
CASE
WHEN t.timely_report_qc_status = 399629903
AND t.overdue_at IS NULL
THEN '0'
WHEN t.timely_report_qc_status = 399629904
AND t.overdue_at IS NULL
THEN '0'
WHEN t.timely_report_qc_status = 399629903
AND rp.review_at IS NOT NULL
AND rp.review_at <= t.overdue_at
THEN '98175'
WHEN t.timely_report_qc_status = 399629904
AND rp.publish_at IS NOT NULL
AND rp.publish_at <= t.overdue_at
THEN '98175'
WHEN t.timely_report_qc_status = 399629903
THEN '98176'
WHEN t.timely_report_qc_status = 399629904
THEN '98176'
ELSE '0'
END AS release_on_time_flag
FROM tmp.tmp_medtech_pis_qctag_rpt_main m
INNER JOIN ods_wn_ris.pis_exam_report rp
ON m.pis_exam_report_id = rp.pis_exam_report_id
INNER JOIN ods_wn_ris.pis_exam_task t
ON rp.pis_exam_task_id = t.pis_exam_task_id
WHERE
rp.is_del = 0
AND t.is_del = 0
;
CREATE INDEX idx_tmp_medtech_pis_qctag_rpt_03_timely_key
ON tmp.tmp_medtech_pis_qctag_rpt_03_timely
(
pis_qctag_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_04_accord;
CREATE TABLE tmp.tmp_medtech_pis_qctag_rpt_04_accord
(
pis_qctag_rpt_id varchar(64),
surg_quick_dx_x_paraffin_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_rpt_04_accord
(
pis_qctag_rpt_id,
surg_quick_dx_x_paraffin_flag
)
SELECT
m.pis_qctag_rpt_id AS pis_qctag_rpt_id,
CASE
WHEN MAX(
CASE
WHEN er.report_item_result IN ('accord',
     'basicAccord')
THEN 1
ELSE 0
END
) = 1
THEN '98175'
ELSE '98176'
END AS surg_quick_dx_x_paraffin_flag
FROM tmp.tmp_medtech_pis_qctag_rpt_main m
INNER JOIN tmp.tmp_medtech_pis_qctag_rpt_02_flow f2
ON m.pis_qctag_rpt_id = f2.pis_qctag_rpt_id
AND f2.flow_no = 'biopsy'
INNER JOIN ods_wn_ris.pis_exam_report rp
ON m.pis_exam_report_id = rp.pis_exam_report_id
INNER JOIN ods_wn_ris.pis_exam_task t
ON rp.pis_exam_task_id = t.pis_exam_task_id
INNER JOIN ods_wn_ris.pis_exam_task_relate tr
ON tr.source_pis_exam_task_id = t.pis_exam_task_id
AND tr.is_del = 0
INNER JOIN ods_wn_ris.pis_exam_task ft
ON ft.pis_exam_task_id = tr.target_pis_exam_task_id
AND ft.is_del = 0
INNER JOIN ods_wn_ris.pis_exam_category fc
ON fc.pis_exam_category_id = ft.pis_exam_category_id
AND fc.is_del = 0
INNER JOIN ods_wn_ris.pis_flow ff
ON ff.pis_flow_id = fc.pis_flow_id
AND ff.is_del = 0
AND ff.flow_no = 'frozen'
LEFT JOIN ods_wn_ris.pis_exam_result er
ON er.pis_exam_report_id = rp.pis_exam_report_id
AND er.report_item_no = 'frozenAccordQc'
AND er.is_del = 0
WHERE
rp.is_del = 0
AND t.is_del = 0
GROUP BY
m.pis_qctag_rpt_id
;
CREATE INDEX idx_tmp_medtech_pis_qctag_rpt_04_accord_key
ON tmp.tmp_medtech_pis_qctag_rpt_04_accord
(
pis_qctag_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_05_enc_type;
CREATE TABLE tmp.tmp_medtech_pis_qctag_rpt_05_enc_type
(
pis_qctag_rpt_id varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_rpt_05_enc_type
(
pis_qctag_rpt_id,
encounter_type_no,
encounter_type_name
)
SELECT
b.pis_qctag_rpt_id AS pis_qctag_rpt_id,
MAX(
CASE
WHEN vs.code_system_id = '97746'
AND vs.is_del = 0
THEN SUBSTRING(vs.value_no,
     1,
     64)
END
) AS encounter_type_no,
MAX(
CASE
WHEN vs.code_system_id = '97746'
AND vs.is_del = 0
THEN SUBSTRING(vs.value_desc,
     1,
     128)
END
) AS encounter_type_name
FROM tmp.tmp_medtech_pis_qctag_rpt_01_base b
LEFT JOIN public.value_set vs
ON CAST(b.encounter_type_code AS VARCHAR) = vs.value_id
GROUP BY
b.pis_qctag_rpt_id
;
CREATE INDEX idx_tmp_medtech_pis_qctag_rpt_05_enc_type_key
ON tmp.tmp_medtech_pis_qctag_rpt_05_enc_type
(
pis_qctag_rpt_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_final;
CREATE TABLE tmp.tmp_medtech_pis_qctag_rpt_final
(
pis_qctag_rpt_id varchar(64),
medtech_ris_pathol_exam_id varchar(64),
person_id varchar(64),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
req_dept_id varchar(64),
req_dept_no varchar(64),
req_dept_name varchar(128),
req_at timestamp,
report_at timestamp,
surg_quick_pathol_dx_flag varchar(8),
hpd_pathol_dx_flag varchar(8),
cpd_pathol_dx_flag varchar(8),
mpd_pathol_dx_flag varchar(8),
release_on_time_flag varchar(8),
surg_quick_dx_x_paraffin_flag varchar(8),
pathol_dx_x_clin_flag varchar(8),
lab_sqc_flag varchar(8),
lab_sqc_pass_flag varchar(8),
pathol_dx_full_flag varchar(8),
pathol_dx_code_pass_flag varchar(8),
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
lab_sqc_diag_cons_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_rpt_final
(
pis_qctag_rpt_id,
medtech_ris_pathol_exam_id,
person_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
req_dept_id,
req_dept_no,
req_dept_name,
req_at,
report_at,
surg_quick_pathol_dx_flag,
hpd_pathol_dx_flag,
cpd_pathol_dx_flag,
mpd_pathol_dx_flag,
release_on_time_flag,
surg_quick_dx_x_paraffin_flag,
pathol_dx_x_clin_flag,
lab_sqc_flag,
lab_sqc_pass_flag,
pathol_dx_full_flag,
pathol_dx_code_pass_flag,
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
lab_sqc_diag_cons_flag
)
SELECT
b.pis_qctag_rpt_id AS pis_qctag_rpt_id,
b.medtech_ris_pathol_exam_id AS medtech_ris_pathol_exam_id,
b.person_id AS person_id,
b.encounter_id AS encounter_id,
b.encounter_type_code AS encounter_type_code,
e.encounter_type_no AS encounter_type_no,
e.encounter_type_name AS encounter_type_name,
b.req_dept_id AS req_dept_id,
b.req_dept_no AS req_dept_no,
b.req_dept_name AS req_dept_name,
b.req_at AS req_at,
b.report_at AS report_at,
COALESCE(f2.surg_quick_pathol_dx_flag,
     '98176') AS surg_quick_pathol_dx_flag,
COALESCE(f2.hpd_pathol_dx_flag,
     '98176') AS hpd_pathol_dx_flag,
COALESCE(f2.cpd_pathol_dx_flag,
     '98176') AS cpd_pathol_dx_flag,
COALESCE(f2.mpd_pathol_dx_flag,
     '98176') AS mpd_pathol_dx_flag,
COALESCE(t3.release_on_time_flag,
     '0') AS release_on_time_flag,
COALESCE(c4.surg_quick_dx_x_paraffin_flag,
     '98176') AS surg_quick_dx_x_paraffin_flag,
'98176' AS pathol_dx_x_clin_flag,
'98176' AS lab_sqc_flag,
'98176' AS lab_sqc_pass_flag,
'98176' AS pathol_dx_full_flag,
'98176' AS pathol_dx_code_pass_flag,
'1' AS current_status,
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
'98176' AS lab_sqc_diag_cons_flag
FROM tmp.tmp_medtech_pis_qctag_rpt_01_base b
LEFT JOIN tmp.tmp_medtech_pis_qctag_rpt_02_flow f2
ON b.pis_qctag_rpt_id = f2.pis_qctag_rpt_id
LEFT JOIN tmp.tmp_medtech_pis_qctag_rpt_03_timely t3
ON b.pis_qctag_rpt_id = t3.pis_qctag_rpt_id
LEFT JOIN tmp.tmp_medtech_pis_qctag_rpt_04_accord c4
ON b.pis_qctag_rpt_id = c4.pis_qctag_rpt_id
LEFT JOIN tmp.tmp_medtech_pis_qctag_rpt_05_enc_type e
ON b.pis_qctag_rpt_id = e.pis_qctag_rpt_id
;
CREATE INDEX idx_tmp_medtech_pis_qctag_rpt_final_key
ON tmp.tmp_medtech_pis_qctag_rpt_final
(
pis_qctag_rpt_id,
sys_soid,
hosp_scope_soid
);
DELETE 
FROM public.MEDTECH_PIS_QCTAG_RPT t
USING tmp.tmp_medtech_pis_qctag_rpt_main m
WHERE
t.pis_qctag_rpt_id = m.pis_qctag_rpt_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_PIS_QCTAG_RPT
(
pis_qctag_rpt_id,
medtech_ris_pathol_exam_id,
person_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
req_dept_id,
req_dept_no,
req_dept_name,
req_at,
report_at,
surg_quick_pathol_dx_flag,
hpd_pathol_dx_flag,
cpd_pathol_dx_flag,
mpd_pathol_dx_flag,
release_on_time_flag,
surg_quick_dx_x_paraffin_flag,
pathol_dx_x_clin_flag,
lab_sqc_flag,
lab_sqc_pass_flag,
pathol_dx_full_flag,
pathol_dx_code_pass_flag,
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
lab_sqc_diag_cons_flag
)
SELECT
f.pis_qctag_rpt_id AS pis_qctag_rpt_id,
     -- 检验报告质量管理标签ID
f.medtech_ris_pathol_exam_id AS medtech_ris_pathol_exam_id,
     -- 病理检查标识
f.person_id AS person_id,
     -- 个人信息标识
f.encounter_id AS encounter_id,
     -- 就诊标识
f.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
f.encounter_type_no AS encounter_type_no,
     -- 就诊类型编码
f.encounter_type_name AS encounter_type_name,
     -- 就诊类型名称
f.req_dept_id AS req_dept_id,
     -- 申请科室标识
f.req_dept_no AS req_dept_no,
     -- 申请科室编码
f.req_dept_name AS req_dept_name,
     -- 申请科室名称
f.req_at AS req_at,
     -- 申请时间
f.report_at AS report_at,
     -- 报告时间
f.surg_quick_pathol_dx_flag AS surg_quick_pathol_dx_flag,
     -- 术中快速病理诊断标志
f.hpd_pathol_dx_flag AS hpd_pathol_dx_flag,
     -- 组织病理诊断标志
f.cpd_pathol_dx_flag AS cpd_pathol_dx_flag,
     -- 细胞病理诊断标志
f.mpd_pathol_dx_flag AS mpd_pathol_dx_flag,
     -- 分子病理诊断标志
f.release_on_time_flag AS release_on_time_flag,
     -- 规定时间发布报告标志
f.surg_quick_dx_x_paraffin_flag AS surg_quick_dx_x_paraffin_flag,
     -- 术中快速诊断与石蜡诊断符合标志
f.pathol_dx_x_clin_flag AS pathol_dx_x_clin_flag,
     -- 病理诊断与临床诊断代码符合标志
f.lab_sqc_flag AS lab_sqc_flag,
     -- 抽查质控标志
f.lab_sqc_pass_flag AS lab_sqc_pass_flag,
     -- 抽查质控诊断符合标志
f.pathol_dx_full_flag AS pathol_dx_full_flag,
     -- 病理诊断填写完整标志
f.pathol_dx_code_pass_flag AS pathol_dx_code_pass_flag,
     -- 病理诊断代码正确标志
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
f.local_table_created_at AS local_table_created_at,
     -- 本地表创建时间
f.lab_sqc_diag_cons_flag AS lab_sqc_diag_cons_flag -- 抽查质控诊断符合标志（现场新增字段，口径待补）
FROM tmp.tmp_medtech_pis_qctag_rpt_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_01_base;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_02_flow;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_03_timely;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_04_accord;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_05_enc_type;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_rpt_main;
```

## 子作业 4 (job516174211925403650 - MEDTECH_PIS_QCTAG_SAMPLE_60_re)

目标表：PUBLIC.MEDTECH_PIS_QCTAG_SAMPLE


```sql
-- ============================================================
-- MEDTECH_PIS_QCTAG_SAMPLE 医技检查病理质控专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_PIS_QCTAG_SAMPLE
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_ris）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_病理专业ODS_SQL补全.xlsx 病理专业!T8:T10（ODS_SQL 列）
-- 目标契约: HOSPITAL_HDW_GA2604 public.medtech_pis_qctag_sample，现场 37 字段，主键 pis_qctag_sample_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 本次重生成（按通用 ETL 抽取模板规则重构，替换旧 ods_wn_ris.ris_list 口径）:
-- 1. 来源改为 ODS_SQL 列指定的 PIS 病理信息系统表，并逐表在现场 GA2604 ods_wn_ris 核验：
--    pis_specimen、pis_exam_task、pis_exam_category、pis_flow、pis_registration。
-- 2. 行粒度：一行一例病理标本，pis_qctag_sample_id 取 pis_specimen.pis_specimen_id，
--    与指标清单“事实粒度=一行一例标本、唯一键=specimen_id”一致。
-- 3. 主临时表按参与源表分段 
UNION，每段 ODS 源表不超过 4 张，两段均从标本表回连取 key 与机构。
--    第一段捕获 pis_specimen、pis_exam_task、pis_registration 增量。
--    第二段捕获 pis_specimen、pis_exam_task、pis_exam_category、pis_flow 增量。
-- 4. 下游业务临时表全部从主临时表驱动，未使用派生表子查询，未使用公共表表达式，未使用通配字段。
-- 5. 院区与机构字典回连键先在主临时表物化为 hospital_soid_text，
JOIN ON 内不做类型转换。
-- ============================================================
-- 指标口径实现（病理专业!ODS_SQL T9:T10）:
-- RECEIPTED_FLAG        病理标本登记标志，取已实际接收登记的标本：pis_specimen.receipted_at 非空，
--                       且拒收原因不在预登记/未见标本代码（399630027、399630028）内，
--                       且 pis_exam_task.exam_status_no 不是 10（未见标本），记 98175，否则 98176
-- STANDARD_FIX_FLAG     规范化固定标志，按 ODS_SQL 分子口径：pis_specimen.rejection_reason 为空，
--                       或不在不规范固定原因代码（399651613、399630029、399630030、399630031）内记 98175，
--                       否则 98176
-- SURG_QUICK_DX_FLAG    术中快速诊断标本，标本所属检查任务经 pis_exam_category 关联
--                       pis_flow.flow_no = 'frozen' 记 98175，否则 98176
-- HISTOPATHOLOGY_FLAG   组织病理诊断标本，flow_no = 'biopsy' 记 98175，否则 98176
-- CYTOPATHOLOGY_FLAG    细胞病理诊断标本，flow_no = 'cytopathology' 记 98175，否则 98176
-- REJECTION_FLAG        拒收标志，拒收原因非空且不属预登记/未见标本代码记 98175，否则 98176
-- QUALIFIED_FLAG        合格标志，已登记接收且无拒收原因记 98175，否则 98176
-- 反算口径（供 BI 还原 ODS_SQL 两个指标）:
--   病理标本采集数（分母）= RECEIPTED_FLAG = 98175 且 SURG_QUICK_DX_FLAG = 98176
--   规范化固定的标本采集数（分子）= 分母集合 且 STANDARD_FIX_FLAG = 98175
--   与 ODS_SQL 中 s.is_del = 0、t.exam_status_no <> '10'、f.flow_no <> 'frozen'、
--   拒收原因排除 399630027 与 399630028 的取数范围逐条对应，未扩大也未缩小口径。
-- ============================================================
-- FLAG_ZERO_OVERRIDE：下列 flag 在指标清单、标签需求清单和现场 PIS 结构中均无标本级口径证据，
-- 按病理专业既有约定暂写字符 0，表示口径待补，不等于枚举否值 98176：
-- QC_FLAG          抽查质控标本标志，现场无标本级抽查质控记录，pis_common_qc_result 仅为月度填报汇总
-- EMERGENCY_FLAG   急查标志，候选字段 pis_exam_task.priority_flag 的现场值域未取证（表内 0 行且无字典），
--                  按“无证据常量映射禁止”规则不落在未验证值域上，待值域确认后回填
-- ============================================================
-- DICTIONARY_DECISION：pis_exam_category、pis_flow 为病理报告类别与流程配置字典，
-- public.value_set 与 public.basedata_organization 为公共字典。
-- 上述配置字典仍纳入主临时表增量，保证类别或流程维护后对应标本 key 被重算，
-- public 字典表按模板规则不纳入主增量水位。
-- ============================================================
-- SOURCE_GAP / PENDING_CONFIRMATION：
-- 1. 统计归期字段：指标清单事件时间字段为 specimen_collect_time（COLLECTED_AT），
--    ODS_SQL 报表期过滤使用 pis_registration.registered_at。本抽取为增量取数不做固定统计期过滤，
--    两个时间字段均已落入目标表，归期口径待业务确认。
-- 2. 规范化固定：ODS_SQL 用拒收原因代码判定，现场 pis_getpart 另有 specimenfixation、
--    specimenfixquality 等固定质控字段，二者一致性待确认，本脚本严格按 ODS_SQL 落地。
-- 3. 固定方式：目标字段注释要求源于 MEDTECH_RIS_DICT_FIX_METHOD，现场该字典表当前 0 行，
--    按源端 pis_specimen.fixative_code、fixative_no、fixative_name 直接落地，字典到数后可再关联。
-- 4. 院区：PIS 仅提供 hospital_soid，无独立院区字段，HOSPITAL_AREA_ID 与 HOSPITAL_AREA_NO
--    保留源机构代码文本，HOSP_SCOPE_SOID 取机构字典 id，HOSPITAL_SOID 取院区字典 id。
-- 5. 逻辑删除：按 is_del = 0 取数，IS_DEL 输出 0，软删除标本由主临时表增量捕获后从目标表删除。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_main;
CREATE TABLE tmp.tmp_medtech_pis_qctag_sample_main
(
pis_qctag_sample_id varchar(64),
pis_specimen_id numeric,
hospital_soid_text varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_sample_main
(
pis_qctag_sample_id,
pis_specimen_id,
hospital_soid_text,
hosp_scope_soid,
sys_soid
)
SELECT DISTINCT
CAST(s.pis_specimen_id AS VARCHAR(64)) AS pis_qctag_sample_id,
s.pis_specimen_id AS pis_specimen_id,
CAST(s.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'Miis60Pro' AS sys_soid
FROM ods_wn_ris.pis_specimen s
INNER JOIN ods_wn_ris.pis_exam_task t
ON s.pis_exam_task_id = t.pis_exam_task_id
INNER JOIN ods_wn_ris.pis_registration g
ON t.pis_registration_id = g.pis_registration_id
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR g.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(s.pis_specimen_id AS VARCHAR(64)) AS pis_qctag_sample_id,
s.pis_specimen_id AS pis_specimen_id,
CAST(s.hospital_soid AS VARCHAR(64)) AS hospital_soid_text,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'Miis60Pro' AS sys_soid
FROM ods_wn_ris.pis_specimen s
INNER JOIN ods_wn_ris.pis_exam_task t
ON s.pis_exam_task_id = t.pis_exam_task_id
INNER JOIN ods_wn_ris.pis_exam_category c
ON t.pis_exam_category_id = c.pis_exam_category_id
INNER JOIN ods_wn_ris.pis_flow f
ON c.pis_flow_id = f.pis_flow_id
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR c.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR f.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_medtech_pis_qctag_sample_01_key
ON tmp.tmp_medtech_pis_qctag_sample_main
(
pis_qctag_sample_id,
sys_soid,
hosp_scope_soid
);
CREATE INDEX idx_tmp_medtech_pis_qctag_sample_02_specimen
ON tmp.tmp_medtech_pis_qctag_sample_main
(
pis_specimen_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_01_base;
CREATE TABLE tmp.tmp_medtech_pis_qctag_sample_01_base
(
pis_qctag_sample_id varchar(64),
pis_specimen_id varchar(64),
person_id varchar(64),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no_src varchar(64),
collected_at timestamp,
receipted_at timestamp,
registered_at timestamp,
rejection_reason varchar(128),
fixed_at timestamp,
fixative_code varchar(64),
fixative_no varchar(64),
fixative_name varchar(128),
exam_status_no varchar(32),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
lake_modified_at timestamp
);
INSERT INTO tmp.tmp_medtech_pis_qctag_sample_01_base
(
pis_qctag_sample_id,
pis_specimen_id,
person_id,
encounter_id,
encounter_type_code,
encounter_type_no_src,
collected_at,
receipted_at,
registered_at,
rejection_reason,
fixed_at,
fixative_code,
fixative_no,
fixative_name,
exam_status_no,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
m.pis_qctag_sample_id AS pis_qctag_sample_id,
CAST(s.pis_specimen_id AS VARCHAR(64)) AS pis_specimen_id,
CAST(g.patient_no AS VARCHAR(64)) AS person_id,
CAST(g.encounter_no AS VARCHAR(64)) AS encounter_id,
CAST(g.encounter_type_code AS VARCHAR(64)) AS encounter_type_code,
CAST(g.encounter_type_no AS VARCHAR(64)) AS encounter_type_no_src,
s.collected_at AS collected_at,
s.receipted_at AS receipted_at,
g.registered_at AS registered_at,
CAST(s.rejection_reason AS VARCHAR(128)) AS rejection_reason,
s.fixed_at AS fixed_at,
CAST(s.fixative_code AS VARCHAR(64)) AS fixative_code,
CAST(s.fixative_no AS VARCHAR(64)) AS fixative_no,
CAST(s.fixative_name AS VARCHAR(128)) AS fixative_name,
CAST(t.exam_status_no AS VARCHAR(32)) AS exam_status_no,
m.hospital_soid_text AS hospital_area_id,
m.hospital_soid_text AS hospital_area_no,
m.hosp_scope_soid AS hosp_scope_soid,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
m.sys_soid AS sys_soid,
CAST(0 AS SMALLINT) AS is_del,
s.created_at AS created_at,
s.modified_at AS modified_at,
s.lake_modified_at AS lake_modified_at
FROM tmp.tmp_medtech_pis_qctag_sample_main m
INNER JOIN ods_wn_ris.pis_specimen s
ON m.pis_specimen_id = s.pis_specimen_id
INNER JOIN ods_wn_ris.pis_exam_task t
ON s.pis_exam_task_id = t.pis_exam_task_id
INNER JOIN ods_wn_ris.pis_registration g
ON t.pis_registration_id = g.pis_registration_id
LEFT JOIN public.basedata_organization hos
ON m.hospital_soid_text = hos.code
AND hos.is_del = '0'
WHERE
s.is_del = 0
AND t.is_del = 0
AND g.is_del = 0
;
CREATE INDEX idx_tmp_medtech_pis_qctag_sample_03_base_key
ON tmp.tmp_medtech_pis_qctag_sample_01_base
(
pis_qctag_sample_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_02_flow;
CREATE TABLE tmp.tmp_medtech_pis_qctag_sample_02_flow
(
pis_qctag_sample_id varchar(64),
pis_specimen_id varchar(64),
flow_no varchar(32),
flow_name varchar(64),
surg_quick_dx_flag varchar(8),
histopathology_flag varchar(8),
cytopathology_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_sample_02_flow
(
pis_qctag_sample_id,
pis_specimen_id,
flow_no,
flow_name,
surg_quick_dx_flag,
histopathology_flag,
cytopathology_flag
)
SELECT
m.pis_qctag_sample_id AS pis_qctag_sample_id,
CAST(s.pis_specimen_id AS VARCHAR(64)) AS pis_specimen_id,
CAST(f.flow_no AS VARCHAR(32)) AS flow_no,
CAST(f.flow_name AS VARCHAR(64)) AS flow_name,
CASE 
WHEN f.flow_no = 'frozen' 
THEN '98175' 
ELSE '98176' 
END AS surg_quick_dx_flag,
CASE 
WHEN f.flow_no = 'biopsy' 
THEN '98175' 
ELSE '98176' 
END AS histopathology_flag,
CASE 
WHEN f.flow_no = 'cytopathology' 
THEN '98175' 
ELSE '98176' 
END AS cytopathology_flag
FROM tmp.tmp_medtech_pis_qctag_sample_main m
INNER JOIN ods_wn_ris.pis_specimen s
ON m.pis_specimen_id = s.pis_specimen_id
INNER JOIN ods_wn_ris.pis_exam_task t
ON s.pis_exam_task_id = t.pis_exam_task_id
INNER JOIN ods_wn_ris.pis_exam_category c
ON t.pis_exam_category_id = c.pis_exam_category_id
INNER JOIN ods_wn_ris.pis_flow f
ON c.pis_flow_id = f.pis_flow_id
WHERE
s.is_del = 0
AND t.is_del = 0
AND c.is_del = 0
AND f.is_del = 0
;
CREATE INDEX idx_tmp_medtech_pis_qctag_sample_04_flow_key
ON tmp.tmp_medtech_pis_qctag_sample_02_flow
(
pis_qctag_sample_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_03_flags;
CREATE TABLE tmp.tmp_medtech_pis_qctag_sample_03_flags
(
pis_qctag_sample_id varchar(64),
receipted_flag varchar(8),
rejection_flag varchar(8),
qualified_flag varchar(8),
standard_fix_flag varchar(8)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_sample_03_flags
(
pis_qctag_sample_id,
receipted_flag,
rejection_flag,
qualified_flag,
standard_fix_flag
)
SELECT
b.pis_qctag_sample_id AS pis_qctag_sample_id,
CASE
WHEN b.receipted_at IS NOT NULL
AND COALESCE(b.exam_status_no,
     '') <> '10'
AND (
b.rejection_reason IS NULL
OR b.rejection_reason NOT IN ('399630027',
     '399630028')
)
THEN '98175'
ELSE '98176'
END AS receipted_flag,
CASE
WHEN b.rejection_reason IS NOT NULL
AND b.rejection_reason <> ''
AND b.rejection_reason NOT IN ('399630027',
     '399630028')
THEN '98175'
ELSE '98176'
END AS rejection_flag,
CASE
WHEN b.receipted_at IS NOT NULL
AND COALESCE(b.exam_status_no,
     '') <> '10'
AND (b.rejection_reason IS NULL 
OR b.rejection_reason = '')
THEN '98175'
ELSE '98176'
END AS qualified_flag,
CASE
WHEN b.rejection_reason IS NULL
OR b.rejection_reason NOT IN ('399651613',
     '399630029',
     '399630030',
     '399630031')
THEN '98175'
ELSE '98176'
END AS standard_fix_flag
FROM tmp.tmp_medtech_pis_qctag_sample_01_base b
;
CREATE INDEX idx_tmp_medtech_pis_qctag_sample_05_flags_key
ON tmp.tmp_medtech_pis_qctag_sample_03_flags
(
pis_qctag_sample_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_04_enc_type;
CREATE TABLE tmp.tmp_medtech_pis_qctag_sample_04_enc_type
(
pis_qctag_sample_id varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_sample_04_enc_type
(
pis_qctag_sample_id,
encounter_type_no,
encounter_type_name
)
SELECT
b.pis_qctag_sample_id AS pis_qctag_sample_id,
MAX(
CASE
WHEN enc_vs.is_del = 0
AND enc_vs.code_system_id = '97746'
THEN CAST(enc_vs.value_no AS VARCHAR(64))
END
) AS encounter_type_no,
MAX(
CASE
WHEN enc_vs.is_del = 0
AND enc_vs.code_system_id = '97746'
THEN CAST(enc_vs.value_desc AS VARCHAR(128))
END
) AS encounter_type_name
FROM tmp.tmp_medtech_pis_qctag_sample_01_base b
LEFT JOIN public.value_set enc_vs
ON CAST(b.encounter_type_code AS VARCHAR) = enc_vs.value_id
GROUP BY
b.pis_qctag_sample_id
;
CREATE INDEX idx_tmp_medtech_pis_qctag_sample_06_enc_type_key
ON tmp.tmp_medtech_pis_qctag_sample_04_enc_type
(
pis_qctag_sample_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_final;
CREATE TABLE tmp.tmp_medtech_pis_qctag_sample_final
(
pis_qctag_sample_id varchar(64),
pis_specimen_id varchar(64),
person_id varchar(64),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
surg_quick_dx_flag varchar(8),
histopathology_flag varchar(8),
cytopathology_flag varchar(8),
qc_flag varchar(8),
collected_at timestamp,
receipted_flag varchar(8),
receipted_at timestamp,
emergency_flag varchar(8),
qualified_flag varchar(8),
rejection_flag varchar(8),
fixed_at timestamp,
fix_method_code varchar(64),
fix_method_no varchar(64),
fix_method_name varchar(128),
standard_fix_flag varchar(8),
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
INSERT INTO tmp.tmp_medtech_pis_qctag_sample_final
(
pis_qctag_sample_id,
pis_specimen_id,
person_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
surg_quick_dx_flag,
histopathology_flag,
cytopathology_flag,
qc_flag,
collected_at,
receipted_flag,
receipted_at,
emergency_flag,
qualified_flag,
rejection_flag,
fixed_at,
fix_method_code,
fix_method_no,
fix_method_name,
standard_fix_flag,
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
b.pis_qctag_sample_id AS pis_qctag_sample_id,
b.pis_specimen_id AS pis_specimen_id,
b.person_id AS person_id,
b.encounter_id AS encounter_id,
b.encounter_type_code AS encounter_type_code,
COALESCE(e.encounter_type_no,
     b.encounter_type_no_src) AS encounter_type_no,
e.encounter_type_name AS encounter_type_name,
COALESCE(f2.surg_quick_dx_flag,
     '98176') AS surg_quick_dx_flag,
COALESCE(f2.histopathology_flag,
     '98176') AS histopathology_flag,
COALESCE(f2.cytopathology_flag,
     '98176') AS cytopathology_flag,
'0' AS qc_flag,
b.collected_at AS collected_at,
COALESCE(sf.receipted_flag,
     '98176') AS receipted_flag,
COALESCE(b.receipted_at,
     b.registered_at) AS receipted_at,
'0' AS emergency_flag,
COALESCE(sf.qualified_flag,
     '98176') AS qualified_flag,
COALESCE(sf.rejection_flag,
     '98176') AS rejection_flag,
b.fixed_at AS fixed_at,
b.fixative_code AS fix_method_code,
b.fixative_no AS fix_method_no,
b.fixative_name AS fix_method_name,
COALESCE(sf.standard_fix_flag,
     '98176') AS standard_fix_flag,
'1' AS current_status,
b.hospital_area_id AS hospital_area_id,
b.hospital_area_no AS hospital_area_no,
b.hosp_scope_soid AS hosp_scope_soid,
b.hospital_soid AS hospital_soid,
b.sys_soid AS sys_soid,
b.is_del AS is_del,
b.created_at AS created_at,
b.modified_at AS modified_at,
'WN_RIS' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
CAST(b.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
CAST(NOW() AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_medtech_pis_qctag_sample_01_base b
LEFT JOIN tmp.tmp_medtech_pis_qctag_sample_02_flow f2
ON b.pis_qctag_sample_id = f2.pis_qctag_sample_id
LEFT JOIN tmp.tmp_medtech_pis_qctag_sample_03_flags sf
ON b.pis_qctag_sample_id = sf.pis_qctag_sample_id
LEFT JOIN tmp.tmp_medtech_pis_qctag_sample_04_enc_type e
ON b.pis_qctag_sample_id = e.pis_qctag_sample_id
;
CREATE INDEX idx_tmp_medtech_pis_qctag_sample_07_final_key
ON tmp.tmp_medtech_pis_qctag_sample_final
(
pis_qctag_sample_id,
sys_soid,
hosp_scope_soid
);
DELETE 
FROM public.MEDTECH_PIS_QCTAG_SAMPLE t
USING tmp.tmp_medtech_pis_qctag_sample_main m
WHERE
t.pis_qctag_sample_id = m.pis_qctag_sample_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_PIS_QCTAG_SAMPLE
(
pis_qctag_sample_id,
pis_specimen_id,
person_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
surg_quick_dx_flag,
histopathology_flag,
cytopathology_flag,
qc_flag,
collected_at,
receipted_flag,
receipted_at,
emergency_flag,
qualified_flag,
rejection_flag,
fixed_at,
fix_method_code,
fix_method_no,
fix_method_name,
standard_fix_flag,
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
f.pis_qctag_sample_id AS pis_qctag_sample_id,
     -- 病理标本管理标签ID，取标本主键
f.pis_specimen_id AS pis_specimen_id,
     -- 病理标本标识，关联 PIS_SPECIMEN
f.person_id AS person_id,
     -- 个人信息标识
f.encounter_id AS encounter_id,
     -- 就诊标识
f.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码，值域 97746
f.encounter_type_no AS encounter_type_no,
     -- 就诊类型编码，取公共值域 value_no
f.encounter_type_name AS encounter_type_name,
     -- 就诊类型名称，取公共值域 value_desc
f.surg_quick_dx_flag AS surg_quick_dx_flag,
     -- 术中快速诊断标本
f.histopathology_flag AS histopathology_flag,
     -- 组织病理诊断标本
f.cytopathology_flag AS cytopathology_flag,
     -- 细胞病理诊断标本
f.qc_flag AS qc_flag,
     -- 抽查质控标本标志，口径待补
f.collected_at AS collected_at,
     -- 离体日期时间
f.receipted_flag AS receipted_flag,
     -- 签收标志
f.receipted_at AS receipted_at,
     -- 签收日期
f.emergency_flag AS emergency_flag,
     -- 急查标志，口径待补
f.qualified_flag AS qualified_flag,
     -- 合格标志
f.rejection_flag AS rejection_flag,
     -- 拒收标志
f.fixed_at AS fixed_at,
     -- 固定日期时间
f.fix_method_code AS fix_method_code,
     -- 固定方式代码
f.fix_method_no AS fix_method_no,
     -- 固定方式编码
f.fix_method_name AS fix_method_name,
     -- 固定方式名称
f.standard_fix_flag AS standard_fix_flag,
     -- 规范化固定标志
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
     -- 源表更新时间，取标本源表湖更新时间
f.local_table_created_at AS local_table_created_at -- 本地表创建时间
FROM tmp.tmp_medtech_pis_qctag_sample_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_04_enc_type;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_03_flags;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_02_flow;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_01_base;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_sample_main;
```

## 子作业 5 (job516174216220370946 - MEDTECH_PIS_QCTAG_SLICE_60_re)

目标表：PUBLIC.MEDTECH_PIS_QCTAG_SLICE


```sql
-- ============================================================
-- MEDTECH_PIS_QCTAG_SLICE 医技检查病理质控专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_PIS_QCTAG_SLICE
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_wn_ris）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_病理专业ODS_SQL补全.xlsx 病理专业!T11:T16（ODS_SQL 列）
-- 目标契约: HOSPITAL_HDW_GA2604 public.medtech_pis_qctag_slice，现场 36 字段，主键 pis_qctag_slice_id + hosp_scope_soid + sys_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 本次重生成（按通用 ETL 抽取模板规则重构，替换旧 ods_wn_ris.ris_list 口径）:
-- 1. 来源改为 ODS_SQL 列指定的 ods_wn_ris.pis_section，并逐表在现场 GA2604 核验:
--    pis_section、pis_exam_task、pis_registration、pis_getpartprocess。
-- 2. 事实粒度：一行一张切片，切片主键取 pis_section.pis_section_id。
-- 3. 患者与就诊字段经 pis_exam_task 回连 pis_registration，取 patient_no 与 encounter_no。
-- 4. 主临时表按参与源表分段 
UNION，每段 ODS 源表不超过 4 张，全部从切片主表回连取 key 与机构。
-- 5. 下游业务临时表全部从主临时表驱动，未使用派生表子查询，未使用公共表表达式，未使用通配字段。
-- 6. 机构字段：病理源只提供机构代码 hospital_soid，按 public.basedata_organization 映射。
-- ============================================================
-- 指标口径实现（病理专业!ODS_SQL T11:T16）:
-- STAIN_HE_FLAG          切片来源 section_source_code 属于常规、冰余、冰剩、补取、重取、重切、
--                        深切、薄切、连切、切全、质控重切，且已存在染色完成时间 stained_at 记 98175，否则 98176
--                        对应 PAT_PDX_TST_SLC_CNT_HE 同期 HE 染色切片总数
-- STAIN_IHC_FLAG         切片来源 section_source_code = 13 免疫组化切片，且已存在 stained_at 记 98175，否则 98176
--                        对应 PAT_PDX_TST_SLC_CNT_IHC 同期免疫组化染色切片总数
-- SLICE_EXCELLENT_FLAG   切片质量优良标志，按 ODS_SQL 分层阈值:
--                        HE 切片 section_qc_score >= 75 记 98175，免疫组化切片 section_qc_score >= 60 记 98175，
--                        未评价或未达标记 98176，
--                        对应 PAT_PDX_TST_SLC_CNT_HE_GOOD 与 PAT_PDX_TST_SLC_CNT_IHC_GOOD 的优良判定
-- 优良切片数由染色标志 = 98175 且切片质量优良标志 = 98175 联合命中，统计时间取染色完成时间 stained_at，
-- 与 ODS_SQL 的 STAINED_AT 归期条件和 SECTION_SOURCE_CODE 白名单一致。
-- ============================================================
-- FLAG_ZERO_OVERRIDE：下列 flag 在指标清单与现场病理结构中均无结构化判定口径，
-- 按病理专业既有约定暂写字符 0，表示口径待补，不等于枚举否值 98176：
-- FROZEN_SECTION_FLAG     冰冻切片标志，现场切片来源字典未落地，ODS_SQL 白名单未覆盖冰冻切片编码，
--                         不以编码推测冰冻切片，待切片来源字典确认后再补
-- SLICE_QUALIFIED_FLAG    切片质量合格标志，指标清单只定义优良阈值，未定义合格阈值
-- STAIN_QUALIFIED_FLAG    染色质量合格标志，指标清单与目标表文档均无判定口径
-- STAIN_EXCELLENT_FLAG    染色质量优良标志，同 STAIN_QUALIFIED_FLAG
-- ============================================================
-- DICTIONARY_DECISION：public.basedata_organization 与 public.value_set 为公共字典，
-- 不纳入主临时表增量水位，字典调整需全量重跑；其余参与取数的 ODS 业务表全部纳入增量捕获。
-- ============================================================
-- SOURCE_GAP / PENDING_CONFIRMATION：
-- 1. 切片优良按 ODS_SQL 阈值 75 与 60 落地，标签需求列的行业评分口径（五项评分、总分 90）
--    与 ODS_SQL 的 SECTION_QC_SCORE 阈值并存，本脚本按要求以 ODS_SQL 列为准。
-- 2. 载玻片编号取 pis_getpartprocess.barcode，关联键沿用旧 PIS_SECTION 脚本已核验的
--    PIS_SLIDE_ID 与 ProcessID、SLIDE_NO 与 Barcode 映射，现场两表当前为空，需源数据到数后复核命中率。
-- 3. ods_wn_ris.pis_section 尚未登记在 references/ods-schema-routing.json，现场已核验其位于 ods_wn_ris。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_slice_main;
CREATE TABLE tmp.tmp_medtech_pis_qctag_slice_main
(
pis_section_id numeric,
pis_qctag_slice_id varchar(64),
hospital_soid_text varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_slice_main
(
pis_section_id,
pis_qctag_slice_id,
hospital_soid_text,
hosp_scope_soid,
hospital_soid,
sys_soid
)
SELECT DISTINCT
s.pis_section_id AS pis_section_id,
CAST(s.pis_section_id AS varchar(64)) AS pis_qctag_slice_id,
CAST(s.hospital_soid AS varchar(64)) AS hospital_soid_text,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hospital_soid,
'WN_RIS' AS sys_soid
FROM ods_wn_ris.pis_section s
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
s.pis_section_id AS pis_section_id,
CAST(s.pis_section_id AS varchar(64)) AS pis_qctag_slice_id,
CAST(s.hospital_soid AS varchar(64)) AS hospital_soid_text,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hospital_soid,
'WN_RIS' AS sys_soid
FROM ods_wn_ris.pis_section s
INNER JOIN ods_wn_ris.pis_exam_task t
ON s.pis_exam_task_id = t.pis_exam_task_id
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
s.pis_section_id AS pis_section_id,
CAST(s.pis_section_id AS varchar(64)) AS pis_qctag_slice_id,
CAST(s.hospital_soid AS varchar(64)) AS hospital_soid_text,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hospital_soid,
'WN_RIS' AS sys_soid
FROM ods_wn_ris.pis_section s
INNER JOIN ods_wn_ris.pis_exam_task t
ON s.pis_exam_task_id = t.pis_exam_task_id
INNER JOIN ods_wn_ris.pis_registration g
ON t.pis_registration_id = g.pis_registration_id
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
g.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
s.pis_section_id AS pis_section_id,
CAST(s.pis_section_id AS varchar(64)) AS pis_qctag_slice_id,
CAST(s.hospital_soid AS varchar(64)) AS hospital_soid_text,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hosp_scope_soid,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS hospital_soid,
'WN_RIS' AS sys_soid
FROM ods_wn_ris.pis_section s
INNER JOIN ods_wn_ris.pis_getpartprocess pgp
ON pgp.processid = s.pis_slide_id
LEFT JOIN public.basedata_organization org
ON CAST(s.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
pgp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_medtech_pis_qctag_slice_main_key
ON tmp.tmp_medtech_pis_qctag_slice_main
(
pis_qctag_slice_id,
sys_soid,
hosp_scope_soid
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_slice_01_base;
CREATE TABLE tmp.tmp_medtech_pis_qctag_slice_01_base
(
pis_qctag_slice_id varchar(64),
pis_section_id varchar(64),
person_id varchar(64),
encounter_id varchar(64),
encounter_type_code varchar(64),
section_flag varchar(8),
frozen_section_flag varchar(8),
sliced_at timestamp,
stain_flag varchar(8),
stained_at timestamp,
sealed_at timestamp,
seq_no varchar(64),
slice_qualified_flag varchar(8),
slice_excellent_flag varchar(8),
stain_ihc_flag varchar(8),
stain_he_flag varchar(8),
stain_qualified_flag varchar(8),
stain_excellent_flag varchar(8),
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
INSERT INTO tmp.tmp_medtech_pis_qctag_slice_01_base
(
pis_qctag_slice_id,
pis_section_id,
person_id,
encounter_id,
encounter_type_code,
section_flag,
frozen_section_flag,
sliced_at,
stain_flag,
stained_at,
sealed_at,
seq_no,
slice_qualified_flag,
slice_excellent_flag,
stain_ihc_flag,
stain_he_flag,
stain_qualified_flag,
stain_excellent_flag,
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
CAST(s.pis_section_id AS varchar(64)) AS pis_qctag_slice_id,
-- 病理切片管理标签ID，切片粒度即 pis_section.pis_section_id
CAST(s.pis_section_id AS varchar(64)) AS pis_section_id,
-- 病理切片标识，与切片主表同一标识
CAST(g.patient_no AS varchar(64)) AS person_id,
-- 个人信息标识，取病理登记患者号
CAST(g.encounter_no AS varchar(64)) AS encounter_id,
-- 就诊标识，取病理登记就诊号
CAST(g.encounter_type_code AS varchar(64)) AS encounter_type_code,
-- 就诊类型代码，取病理登记就诊类型代码
'98175' AS section_flag,
-- 切片标志，pis_section 记录存在即为切片
'0' AS frozen_section_flag,
-- 冰冻切片标志，切片来源字典未落地，口径待补
s.sliced_at AS sliced_at,
-- 切片日期时间
CASE
WHEN s.stained_at IS NOT NULL
THEN '98175'
ELSE '98176'
END AS stain_flag,
-- 染色标志，存在染色完成时间即为已染色
s.stained_at AS stained_at,
-- 染色日期时间
s.sealed_at AS sealed_at,
-- 封片日期时间
CAST(s.seq_no AS varchar(64)) AS seq_no,
-- 序号
'0' AS slice_qualified_flag,
-- 切片质量合格标志，指标清单未定义合格阈值，口径待补
CASE
WHEN s.section_source_code = 13
AND s.section_qc_score >= 60
THEN '98175'
WHEN s.section_source_code IN (1,
     3,
     4,
     5,
     6,
     7,
     8,
     9,
     10,
     11,
     12)
AND s.section_qc_score >= 75
THEN '98175'
ELSE '98176'
END AS slice_excellent_flag,
-- 切片质量优良标志，免疫组化切片 60 分、HE 染色切片 75 分
CASE
WHEN s.section_source_code = 13
AND s.stained_at IS NOT NULL
THEN '98175'
ELSE '98176'
END AS stain_ihc_flag,
-- 免疫组化染色标志，切片来源 13 且已完成染色
CASE
WHEN s.section_source_code IN (1,
     3,
     4,
     5,
     6,
     7,
     8,
     9,
     10,
     11,
     12)
AND s.stained_at IS NOT NULL
THEN '98175'
ELSE '98176'
END AS stain_he_flag,
-- HE染色标志，常规制片来源且已完成染色
'0' AS stain_qualified_flag,
-- 染色质量合格标志，指标清单无判定口径，口径待补
'0' AS stain_excellent_flag,
-- 染色质量优良标志，指标清单无判定口径，口径待补
'1' AS current_status,
-- 当前记录状态
m.hospital_soid_text AS hospital_area_id,
-- 院区标识，源仅提供机构代码，按机构代码保留文本
m.hospital_soid_text AS hospital_area_no,
-- 院区编码，同院区标识
m.hosp_scope_soid AS hosp_scope_soid,
-- 医疗机构SOID，取机构字典 id，取不到回退 1
m.hospital_soid AS hospital_soid,
-- 医院SOID，病理源仅提供机构代码，与机构字典 id 同源
m.sys_soid AS sys_soid,
-- 系统SOID
CAST(
CASE 
WHEN s.is_del = 0 
THEN 0 
ELSE 1 
END AS smallint) AS is_del,
-- 逻辑删除，透传切片表删除状态
s.created_at AS created_at,
-- 创建日期时间
s.modified_at AS modified_at,
-- 最后修改日期时间
'WN_RIS' AS sys_data_source,
-- 系统数据来源
'0' AS is_sync,
-- 是否同步
CURRENT_TIMESTAMP AS local_created_at,
-- 本地创建时间
CURRENT_TIMESTAMP AS local_modified_at,
-- 本地修改时间
CAST(s.lake_modified_at AS varchar(64)) AS source_table_created_at,
-- 源表更新时间，取切片主表 lake_modified_at
CAST(CURRENT_TIMESTAMP AS varchar(64)) AS local_table_created_at
-- 本地表创建时间
FROM tmp.tmp_medtech_pis_qctag_slice_main m
INNER JOIN ods_wn_ris.pis_section s
ON m.pis_section_id = s.pis_section_id
LEFT JOIN ods_wn_ris.pis_exam_task t
ON s.pis_exam_task_id = t.pis_exam_task_id
LEFT JOIN ods_wn_ris.pis_registration g
ON t.pis_registration_id = g.pis_registration_id
;
CREATE INDEX idx_tmp_medtech_pis_qctag_slice_01_base_key
ON tmp.tmp_medtech_pis_qctag_slice_01_base
(
pis_qctag_slice_id,
sys_soid,
hosp_scope_soid
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_slice_02_slide_no;
CREATE TABLE tmp.tmp_medtech_pis_qctag_slice_02_slide_no
(
pis_qctag_slice_id varchar(64),
slide_no varchar(64)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_slice_02_slide_no
(
pis_qctag_slice_id,
slide_no
)
SELECT
m.pis_qctag_slice_id AS pis_qctag_slice_id,
MAX(CAST(pgp.barcode AS varchar(64))) AS slide_no
-- 载玻片编号，取制片过程条码，按切片聚合保证一行一张切片
FROM tmp.tmp_medtech_pis_qctag_slice_main m
INNER JOIN ods_wn_ris.pis_section s
ON m.pis_section_id = s.pis_section_id
LEFT JOIN ods_wn_ris.pis_getpartprocess pgp
ON pgp.processid = s.pis_slide_id
GROUP BY
m.pis_qctag_slice_id
;
CREATE INDEX idx_tmp_medtech_pis_qctag_slice_02_slide_no_key
ON tmp.tmp_medtech_pis_qctag_slice_02_slide_no
(
pis_qctag_slice_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_slice_03_enc_type;
CREATE TABLE tmp.tmp_medtech_pis_qctag_slice_03_enc_type
(
pis_qctag_slice_id varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128)
);
INSERT INTO tmp.tmp_medtech_pis_qctag_slice_03_enc_type
(
pis_qctag_slice_id,
encounter_type_no,
encounter_type_name
)
SELECT
b.pis_qctag_slice_id AS pis_qctag_slice_id,
MAX(
CASE
WHEN vs.code_system_id = '97746'
AND vs.is_del = 0
THEN SUBSTRING(vs.value_no,
     1,
     64)
END
) AS encounter_type_no,
-- 就诊类型编码，取值域表 value_no
MAX(
CASE
WHEN vs.code_system_id = '97746'
AND vs.is_del = 0
THEN SUBSTRING(vs.value_desc,
     1,
     128)
END
) AS encounter_type_name
-- 就诊类型名称，取值域表 value_desc
FROM tmp.tmp_medtech_pis_qctag_slice_01_base b
LEFT JOIN public.value_set vs
ON CAST(b.encounter_type_code AS VARCHAR) = vs.value_id
GROUP BY
b.pis_qctag_slice_id
;
CREATE INDEX idx_tmp_medtech_pis_qctag_slice_03_enc_type_key
ON tmp.tmp_medtech_pis_qctag_slice_03_enc_type
(
pis_qctag_slice_id
);
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_slice_final;
CREATE TABLE tmp.tmp_medtech_pis_qctag_slice_final
(
pis_qctag_slice_id varchar(64),
pis_section_id varchar(64),
person_id varchar(64),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
section_flag varchar(8),
frozen_section_flag varchar(8),
sliced_at timestamp,
stain_flag varchar(8),
stained_at timestamp,
sealed_at timestamp,
slide_no varchar(64),
seq_no varchar(64),
slice_qualified_flag varchar(8),
slice_excellent_flag varchar(8),
stain_ihc_flag varchar(8),
stain_he_flag varchar(8),
stain_qualified_flag varchar(8),
stain_excellent_flag varchar(8),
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
INSERT INTO tmp.tmp_medtech_pis_qctag_slice_final
(
pis_qctag_slice_id,
pis_section_id,
person_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
section_flag,
frozen_section_flag,
sliced_at,
stain_flag,
stained_at,
sealed_at,
slide_no,
seq_no,
slice_qualified_flag,
slice_excellent_flag,
stain_ihc_flag,
stain_he_flag,
stain_qualified_flag,
stain_excellent_flag,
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
b.pis_qctag_slice_id AS pis_qctag_slice_id,
b.pis_section_id AS pis_section_id,
b.person_id AS person_id,
b.encounter_id AS encounter_id,
b.encounter_type_code AS encounter_type_code,
e.encounter_type_no AS encounter_type_no,
e.encounter_type_name AS encounter_type_name,
b.section_flag AS section_flag,
b.frozen_section_flag AS frozen_section_flag,
b.sliced_at AS sliced_at,
b.stain_flag AS stain_flag,
b.stained_at AS stained_at,
b.sealed_at AS sealed_at,
sl.slide_no AS slide_no,
b.seq_no AS seq_no,
b.slice_qualified_flag AS slice_qualified_flag,
b.slice_excellent_flag AS slice_excellent_flag,
b.stain_ihc_flag AS stain_ihc_flag,
b.stain_he_flag AS stain_he_flag,
b.stain_qualified_flag AS stain_qualified_flag,
b.stain_excellent_flag AS stain_excellent_flag,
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
b.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_pis_qctag_slice_01_base b
LEFT JOIN tmp.tmp_medtech_pis_qctag_slice_02_slide_no sl
ON b.pis_qctag_slice_id = sl.pis_qctag_slice_id
LEFT JOIN tmp.tmp_medtech_pis_qctag_slice_03_enc_type e
ON b.pis_qctag_slice_id = e.pis_qctag_slice_id
;
CREATE INDEX idx_tmp_medtech_pis_qctag_slice_final_key
ON tmp.tmp_medtech_pis_qctag_slice_final
(
pis_qctag_slice_id,
sys_soid,
hosp_scope_soid
);
DELETE 
FROM public.MEDTECH_PIS_QCTAG_SLICE t
USING tmp.tmp_medtech_pis_qctag_slice_main m
WHERE
t.pis_qctag_slice_id = m.pis_qctag_slice_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.MEDTECH_PIS_QCTAG_SLICE
(
pis_qctag_slice_id,
pis_section_id,
person_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
section_flag,
frozen_section_flag,
sliced_at,
stain_flag,
stained_at,
sealed_at,
slide_no,
seq_no,
slice_qualified_flag,
slice_excellent_flag,
stain_ihc_flag,
stain_he_flag,
stain_qualified_flag,
stain_excellent_flag,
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
f.pis_qctag_slice_id AS pis_qctag_slice_id,
     -- 病理切片管理标签ID
f.pis_section_id AS pis_section_id,
     -- 病理切片标识
f.person_id AS person_id,
     -- 个人信息标识
f.encounter_id AS encounter_id,
     -- 就诊标识
f.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
f.encounter_type_no AS encounter_type_no,
     -- 就诊类型编码
f.encounter_type_name AS encounter_type_name,
     -- 就诊类型名称
f.section_flag AS section_flag,
     -- 切片标志
f.frozen_section_flag AS frozen_section_flag,
     -- 冰冻切片标志
f.sliced_at AS sliced_at,
     -- 切片日期时间
f.stain_flag AS stain_flag,
     -- 染色标志
f.stained_at AS stained_at,
     -- 染色日期时间
f.sealed_at AS sealed_at,
     -- 封片日期时间
f.slide_no AS slide_no,
     -- 载玻片编号
f.seq_no AS seq_no,
     -- 序号
f.slice_qualified_flag AS slice_qualified_flag,
     -- 切片质量合格标志
f.slice_excellent_flag AS slice_excellent_flag,
     -- 切片质量优良标志
f.stain_ihc_flag AS stain_ihc_flag,
     -- 免疫组化染色标志
f.stain_he_flag AS stain_he_flag,
     -- HE染色标志
f.stain_qualified_flag AS stain_qualified_flag,
     -- 染色质量合格标志
f.stain_excellent_flag AS stain_excellent_flag,
     -- 染色质量优良标志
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
FROM tmp.tmp_medtech_pis_qctag_slice_final f
WHERE
f.is_del = 0
;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_slice_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_slice_03_enc_type;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_slice_02_slide_no;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_slice_01_base;
DROP TABLE IF EXISTS tmp.tmp_medtech_pis_qctag_slice_main;
```

