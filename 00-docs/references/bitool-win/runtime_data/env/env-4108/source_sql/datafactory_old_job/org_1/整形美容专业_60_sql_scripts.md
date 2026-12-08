# 作业: 整形美容专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500795834561456130 - OPER_PLST_QCTAG_RPT_60)

目标表：PUBLIC.OPER_PLST_QCTAG_RPT


```sql
-- ==============================================================================
-- OPER_PLST_QCTAG_RPT 整形美容专业 60 HDW 抽取脚本
-- 目标表: public.OPER_PLST_QCTAG_RPT （整形美容专业_手术质控明细）
-- 指标基线: 整形美容专业.xlsx（Sheet1 ODS_SQL 列，24 条指标）
-- 源库: ods_win60.mahp_dmts_icd_operation、ods_win60.mahp_dmts_main、ods_win60.inpatient_encounter、ods_win60.inp_cli_order、ods_win60.inp_cli_order_item、ods_win60.inpatient_emr_set、ods_win60.inpatient_emr_content、ods_win60.inp_patient_enc_diagnosis、ods_yg.report_infect_base_info、ods_yg.report_fill_main_info、public.value_set、public.basedata_organization
-- 目标库: public
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- FLAG 口径: PLAS_SURG_DEPT_FLAG、I_INCISION_SURG_FLAG、IMPLANT_SURG_FLAG、FLAP_SURG_FLAG、REVISION_SURG_FLAG、BLEPHARO_FLAG、HAIR_TRANS_FLAG、VAG_TIGHTEN_FLAG、PROPH_ABX_FLAG、WOUND_HEAL_A_FLAG、SSI_30D_FLAG、EARLY_FOLLICULITIS_FLAG、RECTAL_INJURY_FLAG、FLAP_VASC_CRISIS_FLAG、VASC_CRISIS_IDENT_48H_FLAG 共 15 个
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量（含 inpatient_encounter 就诊主档）；flag 字段按 98175=是、98176=否 输出，STATISTIC_FLAG 同样取 98175；不使用通配字段、公共表表达式和派生子查询。
-- 口径基线 24 条指标折为 8 组分子分母，逐组落在 flag 上，一台手术一行
-- 术式清单逐字取自基线 ODS_SQL，未做同义扩展
-- 切口等级Ⅰ类码值 136611、愈合等级甲级码值 399629278
-- 病历正文改用 inpatient_emr_content.inp_emr_content_plain_text，模板标识取 inpatient_emr_set
-- 时间窗 毛囊炎 术后 0-10 天（BETWEEN 0 
AND 10）、手术部位感染 0-30 天（BETWEEN 0 
AND 30）、血管危象早期识别 0-48 小时（BETWEEN 0 
AND 48）
-- 2026-11-24 v5 修复：267302 SSI 时间窗补下限；267303 阴道紧缩术/缩窄术并存；267304 血管危象 48h 补下限 + 锚点改文书书写时间 + 去按小时取整
-- 2026-11-24 v6 修复：267304 去掉 CAST(... AS INTEGER) 的四舍五入，48h 上界改 numeric 精确比较（48:00 含、48:00:01 起排除）
-- 院感段按 fill_main_id / visit_no 等值关联，感染次数按报告卡+感染部位+感染日期去重，不做笛卡尔积
-- ==============================================================================
-- ------------------------------------------------------------
-- 00 主临时表: 整形美容手术增量 key（一台手术一行）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_oper_plst_qctag_rpt_main;
CREATE TABLE tmp.tmp_oper_plst_qctag_rpt_main
(
SOURCE_SURG_ID varchar(64),
SOURCE_SURG_ID_NUM numeric(19,
     0),
SOURCE_MAHP_DMTS_ID numeric(19,
     0),
SOURCE_ENCOUNTER_ID numeric(19,
     0),
SOURCE_HOSPITAL_SOID numeric(19,
     0),
SURG_AT timestamp,
OPER_PLST_RPT_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_oper_plst_qctag_rpt_main
(
SOURCE_SURG_ID,
SOURCE_SURG_ID_NUM,
SOURCE_MAHP_DMTS_ID,
SOURCE_ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SURG_AT,
OPER_PLST_RPT_ID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(surg.mahp_dmts_icd_operation_id AS VARCHAR) AS SOURCE_SURG_ID,
surg.mahp_dmts_icd_operation_id AS SOURCE_SURG_ID_NUM,
surg.mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
dm.encounter_id AS SOURCE_ENCOUNTER_ID,
surg.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(surg.operation_performed_at,
     surg.operation_start_at) AS SURG_AT,
CAST(surg.mahp_dmts_icd_operation_id AS VARCHAR) AS OPER_PLST_RPT_ID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_icd_operation surg
INNER JOIN ods_win60.mahp_dmts_main dm
ON surg.mahp_dmts_id = dm.mahp_dmts_id
AND surg.hospital_soid = dm.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(surg.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
surg.is_del = 0
AND dm.is_del = 0
AND surg.operation_category_code IN (957347,
     957348)
AND ((
surg.operation_name LIKE '%重睑术%'
OR surg.operation_name LIKE '%睑袋成形术%'
OR surg.operation_name LIKE '%脂肪抽吸术%'
OR surg.operation_name LIKE '%吸脂填充术%'
OR surg.operation_name LIKE '%面部提拉术%'
OR surg.operation_name LIKE '%假体隆乳术%'
OR surg.operation_name LIKE '%乳房再造术%'
OR surg.operation_name LIKE '%体表良恶性肿瘤切除术%'
OR surg.operation_name LIKE '%瘢痕修整术%'
OR surg.operation_name LIKE '%毛发移植术%'
OR surg.operation_no IN ('08.8902')
)
OR (
surg.operation_name LIKE '%乳腺癌术后扩张器乳房再造术%'
OR surg.operation_name LIKE '%乳腺癌术后假体乳房再造术%'
OR surg.operation_name LIKE '%假体隆乳术%'
OR surg.operation_name LIKE '%假体隆鼻术%'
OR surg.operation_name LIKE '%假体隆鼻基底术%'
OR surg.operation_name LIKE '%假体隆颏术%'
OR surg.operation_name LIKE '%具有金属植入体的骨性轮廓重塑术%'
)
OR (
surg.operation_name LIKE '%毛发移植%'
OR surg.operation_no IN ('86.6400')
)
OR (
surg.operation_name LIKE '%重睑术%'
OR surg.operation_no IN ('08.8902')
)
OR (
-- TFS 267303: 与 GRP_E 值段保持一致，否则「阴道紧缩术」命中的手术不会进入重算范围
surg.operation_name LIKE '%阴道缩窄术%'
OR surg.operation_name LIKE '%阴道紧缩术%'
OR surg.operation_no IN ('70.7903')
)
OR (
surg.operation_name LIKE '%游离%皮瓣移植术%'
OR surg.operation_name LIKE '%带蒂%皮瓣移植术%'
OR surg.operation_no IN ('18.7900x009',
     '86.700x0013',
     '86.7300x004',
     '27.5700x006',
     '27.5703',
     '86.7300x003',
     '86.7400x026',
     '86.7403')
)
)
AND (
surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR dm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR EXISTS (
SELECT 1
FROM ods_win60.inp_cli_order_item oi
WHERE oi.encounter_id = dm.encounter_id
AND oi.hospital_soid = surg.hospital_soid
AND oi.is_del = 0
AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1
FROM ods_win60.inp_cli_order od
WHERE od.encounter_id = dm.encounter_id
AND od.hospital_soid = surg.hospital_soid
AND od.is_del = 0
AND od.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1
FROM ods_win60.inpatient_emr_set ies
WHERE ies.encounter_id = dm.encounter_id
AND ies.hospital_soid = surg.hospital_soid
AND ies.is_del = 0
AND ies.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1
FROM ods_win60.inpatient_emr_content ec
WHERE ec.encounter_id = dm.encounter_id
AND ec.hospital_soid = surg.hospital_soid
AND ec.is_del = 0
AND ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis dx
WHERE dx.encounter_id = dm.encounter_id
AND dx.hospital_soid = surg.hospital_soid
AND dx.is_del = 0
AND dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1
FROM ods_win60.inpatient_encounter ie_inc
WHERE ie_inc.encounter_id = dm.encounter_id
AND ie_inc.hospital_soid = surg.hospital_soid
AND ie_inc.is_del = 0
AND ie_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1
FROM ods_yg.report_infect_base_info inf
INNER JOIN ods_yg.report_fill_main_info fm
ON inf.fill_main_id = fm.id
WHERE fm.visit_no = CAST(dm.encounter_id AS VARCHAR)
AND (
inf.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR fm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
)
)
;
DROP INDEX IF EXISTS tmp.idx_tmp_oper_plst_qctag_rpt_main;
CREATE INDEX idx_tmp_oper_plst_qctag_rpt_main ON tmp.tmp_oper_plst_qctag_rpt_main
(
SOURCE_SURG_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 01 手术明细: 病案首页手术 + 就诊主档 + 术式分组命中
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_oper_plst_qctag_rpt_00_surg;
CREATE TABLE tmp.tmp_oper_plst_qctag_rpt_00_surg
(
SOURCE_SURG_ID varchar(64),
SOURCE_ENCOUNTER_ID numeric(19,
     0),
SOURCE_HOSPITAL_SOID numeric(19,
     0),
OPER_PLST_RPT_ID varchar(64),
PERSON_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
GENDER_CODE varchar(64),
GENDER_NO varchar(32),
GENDER_NAME varchar(64),
SURG_DEPT_ID varchar(64),
SURG_DEPT_NO varchar(32),
SURG_DEPT_NAME varchar(64),
SURGEON_ID varchar(64),
SURGEON_NO varchar(64),
SURGEON_NAME varchar(128),
SURG_START_AT timestamp,
SURG_END_AT timestamp,
SURG_OPRT_CODE varchar(64),
SURG_OPRT_NO varchar(128),
SURG_OPRT_NAME varchar(256),
SURGERY_LEVEL_CODE varchar(64),
SURGERY_LEVEL_NO varchar(64),
SURGERY_LEVEL_NAME varchar(128),
SURG_INCISION_CODE varchar(64),
SURG_INCISION_NO varchar(64),
SURG_INCISION_NAME varchar(128),
INCISION_GRADE_CODE varchar(64),
INCISION_GRADE_NO varchar(64),
INCISION_GRADE_NAME varchar(128),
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
LOCAL_TABLE_CREATED_AT varchar(64),
GRP_A_HIT integer,
GRP_B_HIT integer,
GRP_C_HIT integer,
GRP_D_HIT integer,
GRP_E_HIT integer,
GRP_F_HIT integer,
INCISION_I_HIT integer,
HEAL_A_HIT integer
);
INSERT INTO tmp.tmp_oper_plst_qctag_rpt_00_surg
(
SOURCE_SURG_ID,
SOURCE_ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
OPER_PLST_RPT_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
SURG_DEPT_ID,
SURG_DEPT_NO,
SURG_DEPT_NAME,
SURGEON_ID,
SURGEON_NO,
SURGEON_NAME,
SURG_START_AT,
SURG_END_AT,
SURG_OPRT_CODE,
SURG_OPRT_NO,
SURG_OPRT_NAME,
SURGERY_LEVEL_CODE,
SURGERY_LEVEL_NO,
SURGERY_LEVEL_NAME,
SURG_INCISION_CODE,
SURG_INCISION_NO,
SURG_INCISION_NAME,
INCISION_GRADE_CODE,
INCISION_GRADE_NO,
INCISION_GRADE_NAME,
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
GRP_A_HIT,
GRP_B_HIT,
GRP_C_HIT,
GRP_D_HIT,
GRP_E_HIT,
GRP_F_HIT,
INCISION_I_HIT,
HEAL_A_HIT
)
SELECT
m.SOURCE_SURG_ID AS SOURCE_SURG_ID,
-- SOURCE_SURG_ID
m.SOURCE_ENCOUNTER_ID AS SOURCE_ENCOUNTER_ID,
-- SOURCE_ENCOUNTER_ID
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
-- SOURCE_HOSPITAL_SOID
m.OPER_PLST_RPT_ID AS OPER_PLST_RPT_ID,
-- 主键 病案首页手术记录ID
CAST(COALESCE(ie.person_id,
     dm.person_id) AS VARCHAR) AS PERSON_ID,
-- 患者ID
CAST(m.SOURCE_ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
-- 就诊ID 病案首页主表
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
-- 就诊类型编码
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
-- 就诊类型序号 值集
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
-- 就诊类型名称 值集
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
-- 性别编码
gender_vs.value_no AS GENDER_NO,
-- 性别序号 值集
gender_vs.value_desc AS GENDER_NAME,
-- 性别名称 值集
COALESCE(CAST(surg.oper_dept_id AS VARCHAR),
     CAST(ie.current_dept_id AS VARCHAR)) AS SURG_DEPT_ID,
-- 手术科室ID
COALESCE(CAST(surg.oper_dept_no AS VARCHAR),
     CAST(ie.current_dept_no AS VARCHAR)) AS SURG_DEPT_NO,
-- 手术科室编码
COALESCE(CAST(surg.oper_dept_name AS VARCHAR),
     CAST(ie.current_dept_name AS VARCHAR)) AS SURG_DEPT_NAME,
-- 手术科室名称
CAST(surg.surgeon_id AS VARCHAR) AS SURGEON_ID,
-- 手术医师ID
surg.surgeon_no AS SURGEON_NO,
-- 手术医师工号
surg.surgeon_name AS SURGEON_NAME,
-- 手术医师姓名
COALESCE(surg.operation_performed_at,
     surg.operation_start_at) AS SURG_START_AT,
-- 手术开始时间
COALESCE(surg.operation_end_at,
     surg.operation_performed_at,
     surg.operation_start_at) AS SURG_END_AT,
-- 手术结束时间
CAST(surg.mahp_dmts_icd_operation_id AS VARCHAR) AS SURG_OPRT_CODE,
-- 手术操作ID 病案首页手术主键
surg.operation_no AS SURG_OPRT_NO,
-- 手术操作编码 ICD-9-CM-3
surg.operation_name AS SURG_OPRT_NAME,
-- 手术操作名称
CAST(surg.operation_grade_code AS VARCHAR) AS SURGERY_LEVEL_CODE,
-- 手术等级编码
COALESCE(surg_level_vs.value_no,
     surg.operation_grade_no) AS SURGERY_LEVEL_NO,
-- 手术等级序号 值集
COALESCE(surg_level_vs.value_desc,
     surg.operation_grade_name) AS SURGERY_LEVEL_NAME,
-- 手术等级名称 值集
CAST(surg.incision_grade_code AS VARCHAR) AS SURG_INCISION_CODE,
-- 切口等级编码 136611 为Ⅰ类切口
COALESCE(inc_vs.value_no,
     surg.incision_grade_no) AS SURG_INCISION_NO,
-- 切口等级序号 值集
COALESCE(inc_vs.value_desc,
     surg.incision_grade_name) AS SURG_INCISION_NAME,
-- 切口等级名称 值集
CAST(surg.healing_grade_code AS VARCHAR) AS INCISION_GRADE_CODE,
-- 愈合等级编码 399629278 为甲级
COALESCE(grade_vs.value_no,
     surg.healing_grade_no) AS INCISION_GRADE_NO,
-- 愈合等级序号 值集
COALESCE(grade_vs.value_desc,
     surg.healing_grade_name) AS INCISION_GRADE_NAME,
-- 愈合等级名称 值集
CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
-- 当前状态 就诊住院状态
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
-- 院区ID
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
-- 院区编码
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 机构范围SOID 取 basedata_organization.id
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
-- 院区归属 取 basedata_organization.id
m.SYS_SOID AS SYS_SOID,
-- 系统标识 常量 WIN60
CAST(surg.is_del AS SMALLINT) AS IS_DEL,
-- 删除标志 取源表 is_del
COALESCE(surg.created_at,
     ie.created_at) AS CREATED_AT,
-- 创建时间 取源表 created_at
COALESCE(surg.modified_at,
     ie.modified_at) AS MODIFIED_AT,
-- 修改时间 取源表 modified_at
'WIN60' AS SYS_DATA_SOURCE,
-- 数据来源 常量 WIN60
'0' AS IS_SYNC,
-- 同步标志 常量 0
clock_timestamp() AS LOCAL_CREATED_AT,
-- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
-- 本地修改时间
TO_CHAR(surg.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
-- 源表更新时间 取 lake_modified_at
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT,
-- 本地表生成时间
CASE
WHEN (
surg.operation_name LIKE '%重睑术%'
OR surg.operation_name LIKE '%睑袋成形术%'
OR surg.operation_name LIKE '%脂肪抽吸术%'
OR surg.operation_name LIKE '%吸脂填充术%'
OR surg.operation_name LIKE '%面部提拉术%'
OR surg.operation_name LIKE '%假体隆乳术%'
OR surg.operation_name LIKE '%乳房再造术%'
OR surg.operation_name LIKE '%体表良恶性肿瘤切除术%'
OR surg.operation_name LIKE '%瘢痕修整术%'
OR surg.operation_name LIKE '%毛发移植术%'
OR surg.operation_no IN ('08.8902')
)
THEN 1
ELSE 0
END AS GRP_A_HIT,
-- GRP_A_HIT
CASE
WHEN (
surg.operation_name LIKE '%乳腺癌术后扩张器乳房再造术%'
OR surg.operation_name LIKE '%乳腺癌术后假体乳房再造术%'
OR surg.operation_name LIKE '%假体隆乳术%'
OR surg.operation_name LIKE '%假体隆鼻术%'
OR surg.operation_name LIKE '%假体隆鼻基底术%'
OR surg.operation_name LIKE '%假体隆颏术%'
OR surg.operation_name LIKE '%具有金属植入体的骨性轮廓重塑术%'
)
THEN 1
ELSE 0
END AS GRP_B_HIT,
-- GRP_B_HIT
CASE
WHEN (
surg.operation_name LIKE '%毛发移植%'
OR surg.operation_no IN ('86.6400')
)
THEN 1
ELSE 0
END AS GRP_C_HIT,
-- GRP_C_HIT
CASE
WHEN (
surg.operation_name LIKE '%重睑术%'
OR surg.operation_no IN ('08.8902')
)
THEN 1
ELSE 0
END AS GRP_D_HIT,
-- GRP_D_HIT
CASE
WHEN (
-- TFS 267303: 标签需求写「阴道紧缩术」、术式清单/码表写「阴道缩窄术」，两种命名并存，任一命中即算
surg.operation_name LIKE '%阴道缩窄术%'
OR surg.operation_name LIKE '%阴道紧缩术%'
OR surg.operation_no IN ('70.7903')
)
THEN 1
ELSE 0
END AS GRP_E_HIT,
-- GRP_E_HIT
CASE
WHEN (
surg.operation_name LIKE '%游离%皮瓣移植术%'
OR surg.operation_name LIKE '%带蒂%皮瓣移植术%'
OR surg.operation_no IN ('18.7900x009',
     '86.700x0013',
     '86.7300x004',
     '27.5700x006',
     '27.5703',
     '86.7300x003',
     '86.7400x026',
     '86.7403')
)
THEN 1
ELSE 0
END AS GRP_F_HIT,
-- GRP_F_HIT
CASE
WHEN surg.incision_grade_code = 136611
THEN 1
ELSE 0
END AS INCISION_I_HIT,
-- INCISION_I_HIT
CASE
WHEN surg.healing_grade_code = 399629278
THEN 1
ELSE 0
END AS HEAL_A_HIT
-- HEAL_A_HIT
FROM tmp.tmp_oper_plst_qctag_rpt_main m
INNER JOIN ods_win60.mahp_dmts_icd_operation surg
ON m.SOURCE_MAHP_DMTS_ID = surg.mahp_dmts_id
AND m.SOURCE_SURG_ID_NUM = surg.mahp_dmts_icd_operation_id
INNER JOIN ods_win60.mahp_dmts_main dm
ON m.SOURCE_MAHP_DMTS_ID = dm.mahp_dmts_id
AND m.SOURCE_HOSPITAL_SOID = dm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set surg_level_vs
ON CAST(surg.operation_grade_code AS VARCHAR) = surg_level_vs.value_id
LEFT JOIN public.value_set inc_vs
ON CAST(surg.incision_grade_code AS VARCHAR) = inc_vs.value_id
LEFT JOIN public.value_set grade_vs
ON CAST(surg.healing_grade_code AS VARCHAR) = grade_vs.value_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
;
DROP INDEX IF EXISTS tmp.idx_tmp_oper_plst_qctag_rpt_00_surg;
CREATE INDEX idx_tmp_oper_plst_qctag_rpt_00_surg ON tmp.tmp_oper_plst_qctag_rpt_00_surg
(
SOURCE_SURG_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 02 预防性抗菌药物: 已执行医嘱 + 用药意图属预防类（含全部子类）
--    + 给药途径属全身给药（TFS 267252）
--    口径依据: 抗菌药物使用方式包括 口服、肌肉注射、静脉滴注、静脉注射 "等全身给药"
--    途径取值: inp_cli_order.dosage_route_code -> value_set(value_id)
--              值集 code_system_id = '97829'（给药途径，152 条标准取值）
--    判定: 白名单。仅保留全身给药途径；局部/腔道/外用/雾化/冲洗/透析/造影等一律排除
--          鼻饲/管饲/胃注/胃管注入/造瘘管灌入 属口服的替代方式（经胃肠道吸收），计入
--          途径编码为空时保留，避免明细未落导致分子被误杀
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_oper_plst_qctag_rpt_01_abx;
CREATE TABLE tmp.tmp_oper_plst_qctag_rpt_01_abx
(
SOURCE_SURG_ID varchar(64),
SOURCE_ENCOUNTER_ID numeric(19,
     0),
SOURCE_HOSPITAL_SOID numeric(19,
     0),
ABX_ORDER_CNT numeric(19,
     0),
ABX_HIT integer
);
INSERT INTO tmp.tmp_oper_plst_qctag_rpt_01_abx
(
SOURCE_SURG_ID,
SOURCE_ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ABX_ORDER_CNT,
ABX_HIT
)
SELECT
m.SOURCE_SURG_ID AS SOURCE_SURG_ID,
m.SOURCE_ENCOUNTER_ID AS SOURCE_ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
COUNT(DISTINCT oi.cli_order_item_id) AS ABX_ORDER_CNT,
CASE
WHEN COUNT(DISTINCT oi.cli_order_item_id) > 0
THEN 1
ELSE 0
END AS ABX_HIT
FROM tmp.tmp_oper_plst_qctag_rpt_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.SOURCE_ENCOUNTER_ID = oi.encounter_id
AND m.SOURCE_HOSPITAL_SOID = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order od
ON oi.cli_order_id = od.cli_order_id
AND oi.hospital_soid = od.hospital_soid
LEFT JOIN public.value_set intent_vs
ON CAST(oi.drug_use_intention_code AS VARCHAR) = intent_vs.value_id
-- 给药途径: 医嘱级 dosage_route_code 翻译成名称，限定给药途径标准值集 97829
LEFT JOIN public.value_set route_vs
ON CAST(od.dosage_route_code AS VARCHAR) = route_vs.value_id
AND route_vs.code_system_id = '97829'
WHERE
oi.is_del = 0
AND od.is_del = 0
AND od.cli_order_status = 399303726
AND (
oi.drug_use_intention_code IN (383940,
     1000091,
     399622463,
     399622464,
     399622465)
OR intent_vs.parent_value_id IN ('383940',
     '1000091',
     '399622463',
     '399622464',
     '399622465')
)
-- 给药途径: 只保留全身给药。白名单按 97829 值集实际取值列举
AND (
route_vs.value_id IS NULL                                    -- 途径未填/未匹配: 保留，不误杀
OR route_vs.value_desc IN (
-- 静脉/血管内给药
'静滴',
     '续静滴',
     '静推',
     '静注',
     '静脉冲入',
     '泵入',
     '入壶',
     '体外循环用药',
-- 口服及经胃肠道给药（含管饲等口服替代方式）
'口服',
     '冲服',
     '嚼服',
     '吞服',
     '泡服',
     '煎服',
     '研粉',
     '代茶饮',
'鼻饲',
     '管饲',
     '胃注',
     '胃管注入',
     '造瘘管灌入',
-- 注射类全身给药
'肌肉注射',
     '皮下注射',
     '舌下用药',
     '含化',
     '含服',
     '注射',
-- 无法判定但非明确的局部给药
'其他',
     '其他用药途径',
     '术中用药'
)
)
GROUP BY
m.SOURCE_SURG_ID,
m.SOURCE_ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
;
DROP INDEX IF EXISTS tmp.idx_tmp_oper_plst_qctag_rpt_01_abx;
CREATE INDEX idx_tmp_oper_plst_qctag_rpt_01_abx ON tmp.tmp_oper_plst_qctag_rpt_01_abx
(
SOURCE_SURG_ID,
SOURCE_HOSPITAL_SOID
);
-- ------------------------------------------------------------
-- 03 病历正文: 毛囊炎 / 二次手术修复 / 皮瓣血管危象
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_oper_plst_qctag_rpt_02_emr;
CREATE TABLE tmp.tmp_oper_plst_qctag_rpt_02_emr
(
SOURCE_SURG_ID varchar(64),
SOURCE_ENCOUNTER_ID numeric(19,
     0),
SOURCE_HOSPITAL_SOID numeric(19,
     0),
FOLLICULITIS_HIT integer,
REVISION_HIT integer,
VASC_EMR_HIT integer,
VASC_EMR_48H_HIT integer
);
INSERT INTO tmp.tmp_oper_plst_qctag_rpt_02_emr
(
SOURCE_SURG_ID,
SOURCE_ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
FOLLICULITIS_HIT,
REVISION_HIT,
VASC_EMR_HIT,
VASC_EMR_48H_HIT
)
SELECT
m.SOURCE_SURG_ID AS SOURCE_SURG_ID,
m.SOURCE_ENCOUNTER_ID AS SOURCE_ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
MAX(
CASE
WHEN (ies.inp_mrt_id = 2061289970286460928 
OR ies.inp_emr_set_title = '术后病程记录')
AND ec.inp_emr_content_plain_text LIKE '%毛囊炎%'
AND (CAST(ies.created_at AS DATE) - CAST(m.SURG_AT AS DATE)) BETWEEN 0 
AND 10
THEN 1
ELSE 0
END) AS FOLLICULITIS_HIT,
MAX(
CASE
WHEN (ies.inp_mrt_id = 2061320209632854016 
OR ies.inp_emr_set_title = '手术记录')
AND ec.inp_emr_content_plain_text LIKE '%二次手术修复%'
THEN 1
ELSE 0
END) AS REVISION_HIT,
MAX(
CASE
WHEN ies.inp_emr_set_title = '皮瓣血管危象评估表'
AND ec.inp_emr_content_plain_text LIKE '%皮瓣血管危象%'
AND ec.inp_emr_content_plain_text NOT LIKE '%无%皮瓣血管危象%'
AND ec.inp_emr_content_plain_text NOT LIKE '%未发生%皮瓣血管危象%'
THEN 1
ELSE 0
END) AS VASC_EMR_HIT,
MAX(
CASE
WHEN ies.inp_emr_set_title = '皮瓣血管危象评估表'
AND ec.inp_emr_content_plain_text LIKE '%皮瓣血管危象%'
AND ec.inp_emr_content_plain_text NOT LIKE '%无%皮瓣血管危象%'
AND ec.inp_emr_content_plain_text NOT LIKE '%未发生%皮瓣血管危象%'
-- TFS 267304: ① 时间窗补下限 >= 0；② 去掉 date_trunc('hour') 按小时取整
--             （原写法两侧都截到小时，实际窗口会放宽到 48h59m，超出 48 小时口径）
--             ③ 锚点优先取文书书写时间（更贴近危象实际记录时点），依次回退到文书创建时间
-- TFS 267304 v6: 去掉 CAST(... AS INTEGER)——PG 的 numeric→integer 是四舍五入不是截断，
--                会把 48:00~48:30 的记录算成 48 而误计入，窗口仍比 48 小时宽 30 分钟。
--                改为 numeric 精确比较（EXTRACT(EPOCH ...)/3600 在 PG 15 返回 numeric，无浮点误差）
AND (EXTRACT(EPOCH 
FROM (
COALESCE(ies.emr_set_author_at,
     ies.inp_emr_set_created_at,
     ies.created_at)
- m.SURG_AT)) / 3600) BETWEEN 0 
AND 48
THEN 1
ELSE 0
END) AS VASC_EMR_48H_HIT
FROM tmp.tmp_oper_plst_qctag_rpt_main m
INNER JOIN ods_win60.inpatient_emr_set ies
ON m.SOURCE_ENCOUNTER_ID = ies.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ies.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec
ON ies.inp_emr_set_id = ec.inp_emr_set_id
AND ies.hospital_soid = ec.hospital_soid
WHERE
ies.is_del = 0
AND ec.is_del = 0
GROUP BY
m.SOURCE_SURG_ID,
m.SOURCE_ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
;
DROP INDEX IF EXISTS tmp.idx_tmp_oper_plst_qctag_rpt_02_emr;
CREATE INDEX idx_tmp_oper_plst_qctag_rpt_02_emr ON tmp.tmp_oper_plst_qctag_rpt_02_emr
(
SOURCE_SURG_ID,
SOURCE_HOSPITAL_SOID
);
-- ------------------------------------------------------------
-- 04 诊断: 直肠损伤 / 皮瓣血管危象（入院病情为无，即院内新发）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_oper_plst_qctag_rpt_03_dx;
CREATE TABLE tmp.tmp_oper_plst_qctag_rpt_03_dx
(
SOURCE_SURG_ID varchar(64),
SOURCE_ENCOUNTER_ID numeric(19,
     0),
SOURCE_HOSPITAL_SOID numeric(19,
     0),
RECTAL_HIT integer,
VASC_DX_HIT integer
);
INSERT INTO tmp.tmp_oper_plst_qctag_rpt_03_dx
(
SOURCE_SURG_ID,
SOURCE_ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
RECTAL_HIT,
VASC_DX_HIT
)
SELECT
m.SOURCE_SURG_ID AS SOURCE_SURG_ID,
m.SOURCE_ENCOUNTER_ID AS SOURCE_ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
MAX(
CASE
WHEN dx.diagnosis_no IN ('S36.601',
     'S36.611',
     'N82.303',
     'K62.500x001')
AND dx.admission_condition_code = 64642
THEN 1
ELSE 0
END) AS RECTAL_HIT,
MAX(
CASE
WHEN dx.diagnosis_no IN ('I73.903',
     'T81.700x005')
AND dx.admission_condition_code = 64642
THEN 1
ELSE 0
END) AS VASC_DX_HIT
FROM tmp.tmp_oper_plst_qctag_rpt_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.SOURCE_ENCOUNTER_ID = dx.encounter_id
AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
WHERE
dx.is_del = 0
GROUP BY
m.SOURCE_SURG_ID,
m.SOURCE_ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
;
DROP INDEX IF EXISTS tmp.idx_tmp_oper_plst_qctag_rpt_03_dx;
CREATE INDEX idx_tmp_oper_plst_qctag_rpt_03_dx ON tmp.tmp_oper_plst_qctag_rpt_03_dx
(
SOURCE_SURG_ID,
SOURCE_HOSPITAL_SOID
);
-- ------------------------------------------------------------
-- 05 院感: 手术部位感染（表浅切口 / 深部切口 / 器官腔隙）且术后 30 天内
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_oper_plst_qctag_rpt_04_infect;
CREATE TABLE tmp.tmp_oper_plst_qctag_rpt_04_infect
(
SOURCE_SURG_ID varchar(64),
SOURCE_ENCOUNTER_ID numeric(19,
     0),
SOURCE_HOSPITAL_SOID numeric(19,
     0),
SSI_INFECT_CNT numeric(19,
     0),
SSI_HIT integer
);
INSERT INTO tmp.tmp_oper_plst_qctag_rpt_04_infect
(
SOURCE_SURG_ID,
SOURCE_ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SSI_INFECT_CNT,
SSI_HIT
)
SELECT
m.SOURCE_SURG_ID AS SOURCE_SURG_ID,
m.SOURCE_ENCOUNTER_ID AS SOURCE_ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
-- 感染例次：同一就诊、同一感染部位、同一感染日期算一次（消除重复填报与一对多放大）
COUNT(DISTINCT COALESCE(inf.pat_infect_date,
     '') || '#' || COALESCE(CAST(inf.pat_infect_part_code AS VARCHAR),
     '')) AS SSI_INFECT_CNT,
CASE
WHEN COUNT(DISTINCT COALESCE(inf.pat_infect_date,
     '') || '#' || COALESCE(CAST(inf.pat_infect_part_code AS VARCHAR),
     '')) > 0
THEN 1
ELSE 0
END AS SSI_HIT
FROM tmp.tmp_oper_plst_qctag_rpt_main m
INNER JOIN ods_yg.report_fill_main_info fm
ON fm.visit_no = CAST(m.SOURCE_ENCOUNTER_ID AS VARCHAR)
INNER JOIN ods_yg.report_infect_base_info inf
ON inf.fill_main_id = fm.id
WHERE
COALESCE(fm.has_delete,
     0) = 0
AND COALESCE(fm.lake_del_flag,
     0) = 0
AND COALESCE(inf.lake_del_flag,
     0) = 0
AND inf.pat_infect_part_name IN ('表浅手术切口感染',
     '深部手术切口感染',
     '器官(或腔隙)感染')
-- TFS 267302: 时间窗必须带下限 >= 0，否则感染日期早于手术日期（负天数，如术前带入或历史院感记录被关联）
--             同样满足 <= 30，会被误计入「术后 30 天内手术部位感染」
AND (
CASE 
WHEN inf.pat_infect_date ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN CAST(NULLIF(TRIM(inf.pat_infect_date),
     '') AS DATE) 
END - CAST(m.SURG_AT AS DATE)) BETWEEN 0 
AND 30
GROUP BY
m.SOURCE_SURG_ID,
m.SOURCE_ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
;
DROP INDEX IF EXISTS tmp.idx_tmp_oper_plst_qctag_rpt_04_infect;
CREATE INDEX idx_tmp_oper_plst_qctag_rpt_04_infect ON tmp.tmp_oper_plst_qctag_rpt_04_infect
(
SOURCE_SURG_ID,
SOURCE_HOSPITAL_SOID
);
-- ------------------------------------------------------------
-- 06 汇总: 15 个 flag 合成（flag 即指标命中标志，报表层按 flag 计数）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_oper_plst_qctag_rpt_99_final;
CREATE TABLE tmp.tmp_oper_plst_qctag_rpt_99_final
(
OPER_PLST_RPT_ID varchar(64),
PERSON_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
GENDER_CODE varchar(64),
GENDER_NO varchar(32),
GENDER_NAME varchar(64),
SURG_DEPT_ID varchar(64),
SURG_DEPT_NO varchar(32),
SURG_DEPT_NAME varchar(64),
SURGEON_ID varchar(64),
SURGEON_NO varchar(64),
SURGEON_NAME varchar(128),
SURG_START_AT timestamp,
SURG_END_AT timestamp,
SURG_OPRT_CODE varchar(64),
SURG_OPRT_NO varchar(128),
SURG_OPRT_NAME varchar(256),
SURGERY_LEVEL_CODE varchar(64),
SURGERY_LEVEL_NO varchar(64),
SURGERY_LEVEL_NAME varchar(128),
SURG_INCISION_CODE varchar(64),
SURG_INCISION_NO varchar(64),
SURG_INCISION_NAME varchar(128),
INCISION_GRADE_CODE varchar(64),
INCISION_GRADE_NO varchar(64),
INCISION_GRADE_NAME varchar(128),
STATISTIC_FLAG varchar(8),
STAT_DATE date,
PLAS_SURG_DEPT_FLAG varchar(8),
I_INCISION_SURG_FLAG varchar(8),
IMPLANT_SURG_FLAG varchar(8),
FLAP_SURG_FLAG varchar(8),
REVISION_SURG_FLAG varchar(8),
BLEPHARO_FLAG varchar(8),
HAIR_TRANS_FLAG varchar(8),
VAG_TIGHTEN_FLAG varchar(8),
PROPH_ABX_FLAG varchar(8),
WOUND_HEAL_A_FLAG varchar(8),
SSI_30D_FLAG varchar(8),
EARLY_FOLLICULITIS_FLAG varchar(8),
RECTAL_INJURY_FLAG varchar(8),
FLAP_VASC_CRISIS_FLAG varchar(8),
VASC_CRISIS_IDENT_48H_FLAG varchar(8),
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
INSERT INTO tmp.tmp_oper_plst_qctag_rpt_99_final
(
OPER_PLST_RPT_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
SURG_DEPT_ID,
SURG_DEPT_NO,
SURG_DEPT_NAME,
SURGEON_ID,
SURGEON_NO,
SURGEON_NAME,
SURG_START_AT,
SURG_END_AT,
SURG_OPRT_CODE,
SURG_OPRT_NO,
SURG_OPRT_NAME,
SURGERY_LEVEL_CODE,
SURGERY_LEVEL_NO,
SURGERY_LEVEL_NAME,
SURG_INCISION_CODE,
SURG_INCISION_NO,
SURG_INCISION_NAME,
INCISION_GRADE_CODE,
INCISION_GRADE_NO,
INCISION_GRADE_NAME,
STATISTIC_FLAG,
STAT_DATE,
PLAS_SURG_DEPT_FLAG,
I_INCISION_SURG_FLAG,
IMPLANT_SURG_FLAG,
FLAP_SURG_FLAG,
REVISION_SURG_FLAG,
BLEPHARO_FLAG,
HAIR_TRANS_FLAG,
VAG_TIGHTEN_FLAG,
PROPH_ABX_FLAG,
WOUND_HEAL_A_FLAG,
SSI_30D_FLAG,
EARLY_FOLLICULITIS_FLAG,
RECTAL_INJURY_FLAG,
FLAP_VASC_CRISIS_FLAG,
VASC_CRISIS_IDENT_48H_FLAG,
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
s.OPER_PLST_RPT_ID AS OPER_PLST_RPT_ID,
-- 主键 病案首页手术记录ID
COALESCE(s.PERSON_ID,
     s.ENCOUNTER_ID) AS PERSON_ID,
-- 患者ID
s.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID 病案首页主表
COALESCE(s.ENCOUNTER_TYPE_CODE,
     '0') AS ENCOUNTER_TYPE_CODE,
-- 就诊类型编码
COALESCE(s.ENCOUNTER_TYPE_NO,
     '0') AS ENCOUNTER_TYPE_NO,
-- 就诊类型序号 值集
COALESCE(s.ENCOUNTER_TYPE_NAME,
     '未记录') AS ENCOUNTER_TYPE_NAME,
-- 就诊类型名称 值集
COALESCE(s.GENDER_CODE,
     '0') AS GENDER_CODE,
-- 性别编码
COALESCE(s.GENDER_NO,
     '0') AS GENDER_NO,
-- 性别序号 值集
COALESCE(s.GENDER_NAME,
     '未记录') AS GENDER_NAME,
-- 性别名称 值集
COALESCE(s.SURG_DEPT_ID,
     '0') AS SURG_DEPT_ID,
-- 手术科室ID
COALESCE(s.SURG_DEPT_NO,
     s.SURG_DEPT_ID,
     '0') AS SURG_DEPT_NO,
-- 手术科室编码
COALESCE(s.SURG_DEPT_NAME,
     '未记录') AS SURG_DEPT_NAME,
-- 手术科室名称
COALESCE(s.SURGEON_ID,
     '0') AS SURGEON_ID,
-- 手术医师ID
COALESCE(s.SURGEON_NO,
     s.SURGEON_ID,
     '0') AS SURGEON_NO,
-- 手术医师工号
COALESCE(s.SURGEON_NAME,
     '未记录') AS SURGEON_NAME,
-- 手术医师姓名
COALESCE(s.SURG_START_AT,
     s.CREATED_AT) AS SURG_START_AT,
-- 手术开始时间
COALESCE(s.SURG_END_AT,
     s.SURG_START_AT,
     s.CREATED_AT) AS SURG_END_AT,
-- 手术结束时间
COALESCE(s.SURG_OPRT_CODE,
     s.OPER_PLST_RPT_ID) AS SURG_OPRT_CODE,
-- 手术操作ID 病案首页手术主键
COALESCE(s.SURG_OPRT_NO,
     s.SURG_OPRT_CODE,
     s.OPER_PLST_RPT_ID) AS SURG_OPRT_NO,
-- 手术操作编码 ICD-9-CM-3
COALESCE(s.SURG_OPRT_NAME,
     '未记录') AS SURG_OPRT_NAME,
-- 手术操作名称
COALESCE(s.SURGERY_LEVEL_CODE,
     '0') AS SURGERY_LEVEL_CODE,
-- 手术等级编码
COALESCE(s.SURGERY_LEVEL_NO,
     s.SURGERY_LEVEL_CODE,
     '0') AS SURGERY_LEVEL_NO,
-- 手术等级序号 值集
COALESCE(s.SURGERY_LEVEL_NAME,
     '未记录') AS SURGERY_LEVEL_NAME,
-- 手术等级名称 值集
COALESCE(s.SURG_INCISION_CODE,
     '0') AS SURG_INCISION_CODE,
-- 切口等级编码 136611 为Ⅰ类切口
COALESCE(s.SURG_INCISION_NO,
     s.SURG_INCISION_CODE,
     '0') AS SURG_INCISION_NO,
-- 切口等级序号 值集
COALESCE(s.SURG_INCISION_NAME,
     '未记录') AS SURG_INCISION_NAME,
-- 切口等级名称 值集
COALESCE(s.INCISION_GRADE_CODE,
     '0') AS INCISION_GRADE_CODE,
-- 愈合等级编码 399629278 为甲级
COALESCE(s.INCISION_GRADE_NO,
     s.INCISION_GRADE_CODE,
     '0') AS INCISION_GRADE_NO,
-- 愈合等级序号 值集
COALESCE(s.INCISION_GRADE_NAME,
     '未记录') AS INCISION_GRADE_NAME,
-- 愈合等级名称 值集
'98175' AS STATISTIC_FLAG,
-- 统计标志 常量 98175 是（HDW 层 flag 值域统一 98175=是 / 98176=否）
CAST(COALESCE(s.SURG_START_AT,
     s.CREATED_AT) AS DATE) AS STAT_DATE,
-- 统计日期 取手术日期
CASE
WHEN COALESCE(s.GRP_A_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS PLAS_SURG_DEPT_FLAG,
-- 标志 整形美容科手术 指标6分母口径 10大术式清单
CASE
WHEN COALESCE(s.GRP_A_HIT,
     0) = 1 
AND COALESCE(s.INCISION_I_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS I_INCISION_SURG_FLAG,
-- 标志 整形美容Ⅰ类切口手术 指标3分母口径 10大术式且切口等级Ⅰ类
CASE
WHEN COALESCE(s.GRP_B_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS IMPLANT_SURG_FLAG,
-- 标志 假体植入手术 指标9分母口径 假体植入7术式清单
CASE
WHEN COALESCE(s.GRP_F_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS FLAP_SURG_FLAG,
-- 标志 皮瓣移植术 指标24分母口径 游离或带蒂皮瓣移植术清单
CASE
WHEN COALESCE(s.GRP_D_HIT,
     0) = 1 
AND COALESCE(e.REVISION_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS REVISION_SURG_FLAG,
-- 标志 重睑术后二次手术 指标14分子口径 重睑术且手术记录含二次手术修复
CASE
WHEN COALESCE(s.GRP_D_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS BLEPHARO_FLAG,
-- 标志 重睑术 指标15分母口径 重睑术清单
CASE
WHEN COALESCE(s.GRP_C_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS HAIR_TRANS_FLAG,
-- 标志 毛发移植术 指标12分母口径 毛发移植清单
CASE
WHEN COALESCE(s.GRP_E_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS VAG_TIGHTEN_FLAG,
-- 标志 阴道紧缩术 指标18分母口径 阴道缩窄术清单
CASE
WHEN COALESCE(s.GRP_A_HIT,
     0) = 1 
AND COALESCE(o.ABX_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS PROPH_ABX_FLAG,
-- 标志 围手术期预防性抗菌药物使用 指标2分子口径 10大术式且存在已执行预防用药医嘱
CASE
WHEN COALESCE(s.GRP_A_HIT,
     0) = 1 
AND COALESCE(s.HEAL_A_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS WOUND_HEAL_A_FLAG,
-- 标志 切口甲级愈合 指标5分子口径 10大术式且愈合等级为甲
CASE
WHEN COALESCE(s.GRP_B_HIT,
     0) = 1 
AND COALESCE(i.SSI_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SSI_30D_FLAG,
-- 标志 假体植入术后30天内手术部位感染 指标8分子口径 院感报告感染部位为手术切口
CASE
WHEN COALESCE(s.GRP_C_HIT,
     0) = 1 
AND COALESCE(e.FOLLICULITIS_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS EARLY_FOLLICULITIS_FLAG,
-- 标志 毛发移植术后早期毛囊炎 指标11分子口径 术后病程记录正文含毛囊炎
CASE
WHEN COALESCE(s.GRP_E_HIT,
     0) = 1 
AND COALESCE(d.RECTAL_HIT,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS RECTAL_INJURY_FLAG,
-- 标志 阴道紧缩术后直肠损伤 指标17分子口径 诊断直肠损伤且入院病情为无
CASE
WHEN COALESCE(s.GRP_F_HIT,
     0) = 1 
AND (COALESCE(e.VASC_EMR_HIT,
     0) = 1 
OR COALESCE(d.VASC_DX_HIT,
     0) = 1) 
THEN '98175'
ELSE '98176'
END AS FLAP_VASC_CRISIS_FLAG,
-- 标志 皮瓣移植术后血管危象 指标21与23分子口径 病历或诊断命中血管危象
CASE
WHEN COALESCE(s.GRP_F_HIT,
     0) = 1 
AND (COALESCE(e.VASC_EMR_48H_HIT,
     0) = 1 
OR COALESCE(d.VASC_DX_HIT,
     0) = 1) 
THEN '98175'
ELSE '98176'
END AS VASC_CRISIS_IDENT_48H_FLAG,
-- 标志 皮瓣移植术后48小时内识别血管危象 指标20分子口径 病历命中且48小时内或诊断命中
COALESCE(s.CURRENT_STATUS,
     '0') AS CURRENT_STATUS,
-- 当前状态 就诊住院状态
COALESCE(s.HOSPITAL_AREA_ID,
     '0') AS HOSPITAL_AREA_ID,
-- 院区ID
COALESCE(s.HOSPITAL_AREA_NO,
     s.HOSPITAL_AREA_ID,
     '0') AS HOSPITAL_AREA_NO,
-- 院区编码
COALESCE(s.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
-- 机构范围SOID 取 basedata_organization.id
CASE 
WHEN s.HOSPITAL_SOID IS NOT NULL 
THEN s.HOSPITAL_SOID 
ELSE '0' 
END AS HOSPITAL_SOID,
-- 院区归属 取 basedata_organization.id
s.SYS_SOID AS SYS_SOID,
-- 系统标识 常量 WIN60
COALESCE(s.IS_DEL,
     0) AS IS_DEL,
-- 删除标志 取源表 is_del
COALESCE(s.CREATED_AT,
     clock_timestamp()) AS CREATED_AT,
-- 创建时间 取源表 created_at
COALESCE(s.MODIFIED_AT,
     clock_timestamp()) AS MODIFIED_AT,
-- 修改时间 取源表 modified_at
COALESCE(s.SYS_DATA_SOURCE,
     'WIN60') AS SYS_DATA_SOURCE,
-- 数据来源 常量 WIN60
COALESCE(s.IS_SYNC,
     '0') AS IS_SYNC,
-- 同步标志 常量 0
COALESCE(s.LOCAL_CREATED_AT,
     clock_timestamp()) AS LOCAL_CREATED_AT,
-- 本地创建时间
COALESCE(s.LOCAL_MODIFIED_AT,
     clock_timestamp()) AS LOCAL_MODIFIED_AT,
-- 本地修改时间
s.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
-- 源表更新时间 取 lake_modified_at
COALESCE(s.LOCAL_TABLE_CREATED_AT,
     TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS')) AS LOCAL_TABLE_CREATED_AT
-- 本地表生成时间
FROM tmp.tmp_oper_plst_qctag_rpt_00_surg s
LEFT JOIN tmp.tmp_oper_plst_qctag_rpt_01_abx o
ON s.SOURCE_SURG_ID = o.SOURCE_SURG_ID
AND s.SOURCE_HOSPITAL_SOID = o.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_oper_plst_qctag_rpt_02_emr e
ON s.SOURCE_SURG_ID = e.SOURCE_SURG_ID
AND s.SOURCE_HOSPITAL_SOID = e.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_oper_plst_qctag_rpt_03_dx d
ON s.SOURCE_SURG_ID = d.SOURCE_SURG_ID
AND s.SOURCE_HOSPITAL_SOID = d.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_oper_plst_qctag_rpt_04_infect i
ON s.SOURCE_SURG_ID = i.SOURCE_SURG_ID
AND s.SOURCE_HOSPITAL_SOID = i.SOURCE_HOSPITAL_SOID
;
DROP INDEX IF EXISTS tmp.idx_tmp_oper_plst_qctag_rpt_99_final;
CREATE INDEX idx_tmp_oper_plst_qctag_rpt_99_final ON tmp.tmp_oper_plst_qctag_rpt_99_final
(
OPER_PLST_RPT_ID,
SYS_SOID,
HOSP_SCOPE_SOID
);
-- ------------------------------------------------------------
-- 07 落库: 先按主键删除再插入 public.OPER_PLST_QCTAG_RPT
-- ------------------------------------------------------------
DELETE 
FROM public.OPER_PLST_QCTAG_RPT t
USING tmp.tmp_oper_plst_qctag_rpt_99_final f
WHERE
t.OPER_PLST_RPT_ID = f.OPER_PLST_RPT_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.OPER_PLST_QCTAG_RPT
(
OPER_PLST_RPT_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
SURG_DEPT_ID,
SURG_DEPT_NO,
SURG_DEPT_NAME,
SURGEON_ID,
SURGEON_NO,
SURGEON_NAME,
SURG_START_AT,
SURG_END_AT,
SURG_OPRT_CODE,
SURG_OPRT_NO,
SURG_OPRT_NAME,
SURGERY_LEVEL_CODE,
SURGERY_LEVEL_NO,
SURGERY_LEVEL_NAME,
SURG_INCISION_CODE,
SURG_INCISION_NO,
SURG_INCISION_NAME,
INCISION_GRADE_CODE,
INCISION_GRADE_NO,
INCISION_GRADE_NAME,
STATISTIC_FLAG,
STAT_DATE,
PLAS_SURG_DEPT_FLAG,
I_INCISION_SURG_FLAG,
IMPLANT_SURG_FLAG,
FLAP_SURG_FLAG,
REVISION_SURG_FLAG,
BLEPHARO_FLAG,
HAIR_TRANS_FLAG,
VAG_TIGHTEN_FLAG,
PROPH_ABX_FLAG,
WOUND_HEAL_A_FLAG,
SSI_30D_FLAG,
EARLY_FOLLICULITIS_FLAG,
RECTAL_INJURY_FLAG,
FLAP_VASC_CRISIS_FLAG,
VASC_CRISIS_IDENT_48H_FLAG,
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
f.OPER_PLST_RPT_ID,
f.PERSON_ID,
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.GENDER_CODE,
f.GENDER_NO,
f.GENDER_NAME,
f.SURG_DEPT_ID,
f.SURG_DEPT_NO,
f.SURG_DEPT_NAME,
f.SURGEON_ID,
f.SURGEON_NO,
f.SURGEON_NAME,
f.SURG_START_AT,
f.SURG_END_AT,
f.SURG_OPRT_CODE,
f.SURG_OPRT_NO,
f.SURG_OPRT_NAME,
f.SURGERY_LEVEL_CODE,
f.SURGERY_LEVEL_NO,
f.SURGERY_LEVEL_NAME,
f.SURG_INCISION_CODE,
f.SURG_INCISION_NO,
f.SURG_INCISION_NAME,
f.INCISION_GRADE_CODE,
f.INCISION_GRADE_NO,
f.INCISION_GRADE_NAME,
f.STATISTIC_FLAG,
f.STAT_DATE,
f.PLAS_SURG_DEPT_FLAG,
f.I_INCISION_SURG_FLAG,
f.IMPLANT_SURG_FLAG,
f.FLAP_SURG_FLAG,
f.REVISION_SURG_FLAG,
f.BLEPHARO_FLAG,
f.HAIR_TRANS_FLAG,
f.VAG_TIGHTEN_FLAG,
f.PROPH_ABX_FLAG,
f.WOUND_HEAL_A_FLAG,
f.SSI_30D_FLAG,
f.EARLY_FOLLICULITIS_FLAG,
f.RECTAL_INJURY_FLAG,
f.FLAP_VASC_CRISIS_FLAG,
f.VASC_CRISIS_IDENT_48H_FLAG,
f.CURRENT_STATUS,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT,
f.SYS_DATA_SOURCE,
f.IS_SYNC,
f.LOCAL_CREATED_AT,
f.LOCAL_MODIFIED_AT,
f.SOURCE_TABLE_CREATED_AT,
f.LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_oper_plst_qctag_rpt_99_final f
;
```

