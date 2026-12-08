# 作业: 肿瘤消融治疗技术_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job501355528929667074 - TUM_ABLAT_QCTAG_FU_PLAN_60)

目标表：PUBLIC.TUM_ABLAT_QCTAG_FU_PLAN


```sql
-- ============================================================
-- TUM_ABLAT_QCTAG_FU_PLAN 肿瘤消融治疗技术 60 HDW 抽取脚本
-- 目标表: public.TUM_ABLAT_QCTAG_FU_PLAN （肿瘤消融治疗技术_随访计划）
-- 指标基线: 肿瘤消融治疗技术.xlsx（Sheet1 ODS_SQL 列）
-- 源库: ods_win60.inpatient_encounter,
     inpatient_record,
     inpatient_participant,
     employee_info、ods_wn_sm.th_busi_operation_info、ods_sf.p_visit_plan_patient、p_visit_record、p_specialized_plan
-- 目标库: public
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- FLAG 口径: ABLT_FUP_PLAN_FLAG / FU_WIN_*_FLAG 按临床营养.xlsx 随访计划口径判定
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段、公共表表达式和派生子查询。
-- 行粒度: 一次消融就诊一行，主键 encounter_id。
-- 随访计划: 取随访管理三表中该患者角色的计划台账，计划时间取 pp.visit_date。
-- 窗口标志: FU_WIN_*_FLAG 表示该窗口已到期应随访（手术时间加窗口长度不晚于当前日期）。
-- 窗口随访: FOLLOWUP_*_AT 取该窗口内最早一次实际随访时间，FU_ENC_*_ID 取对应随访记录编号。
-- 增量: 主临时表同时捕获手术、就诊与随访三表的 lake_modified_at。
-- 表连接: 就诊与手麻记录为 
INNER JOIN ... ON（原为笛卡尔连接 + 
WHERE 等值过滤，语义等价但把笛卡尔去重完全交给优化器）。
-- 数据前置条件: 手麻记录 inhospitalno 必须能在 ods_win60.inpatient_encounter 命中就诊，且该就诊的 biz_role_id 能在随访三表命中。
--   关联键说明: inhospitalno 与 inpatient_encounter.encounter_id 同域（2026-11-16 业务库现场验证，
--   实测值 525071462164779009 两侧相等），键成立，无需改用 inpat_enc_reg_seq_no。
-- ============================================================
-- ------------------------------------------------------------
-- 00 主临时表: 消融就诊增量 key
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_fu_plan_main;
CREATE TABLE tmp.tmp_tum_ablat_qctag_fu_plan_main
(
SOURCE_ENCOUNTER_ID_NUM numeric(19,
     0),
ENCOUNTER_ID varchar(64),
PROCEDURE_ID varchar(64),
PROCEDURE_AT timestamp,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
BIZ_ROLE_ID_NUM numeric(19,
     0),
SURG_LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_tum_ablat_qctag_fu_plan_main
(
SOURCE_ENCOUNTER_ID_NUM,
ENCOUNTER_ID,
PROCEDURE_ID,
PROCEDURE_AT,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID,
BIZ_ROLE_ID_NUM,
SURG_LAKE_MODIFIED_AT
)
SELECT
ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(MIN(surg.regoptid) AS VARCHAR) AS PROCEDURE_ID,
MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID,
ie.biz_role_id AS BIZ_ROLE_ID_NUM,
MAX(surg.lake_modified_at) AS SURG_LAKE_MODIFIED_AT
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (
surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0
AND pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0
AND vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
-- 【2026-11-17 修复 S2-1】原写法没有关联任何就诊/患者：sp 全表任意一行被改过，
--   就让**所有**就诊同时通过 ⇒ 增量退化成"全量刷新"，S1-4 的冻结也被这个副作用掩盖着。
-- 现在把模板来源限定到「本患者自己的随访计划所引用的那几条模板」：
--   ie.biz_role_id → p_visit_plan_patient(pp_sp).biz_patid → pp_sp.plan_code → p_specialized_plan
-- 其它患者、其它专病的模板改动不再触发本患者重算。
-- 别名用 pp_sp，避免与上面那条 pp 的 EXISTS 混淆（作用域虽不同，读起来容易串）。
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0
AND sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_fu_plan_main;
CREATE INDEX idx_tmp_tum_ablat_qctag_fu_plan_main ON tmp.tmp_tum_ablat_qctag_fu_plan_main
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 01 基础信息: 就诊、患者、科室、主诊医生、入出院与主诊断
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_fu_plan_01_base;
CREATE TABLE tmp.tmp_tum_ablat_qctag_fu_plan_01_base
(
SOURCE_ENCOUNTER_ID_NUM numeric(19,
     0),
ENCOUNTER_ID varchar(64),
PROCEDURE_ID varchar(64),
PROCEDURE_AT timestamp,
SURG_LAKE_MODIFIED_AT timestamp,
BIZ_ROLE_ID_NUM numeric(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128),
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
HOSPITAL_STAY_DAYS numeric(9,
     2),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_tum_ablat_qctag_fu_plan_01_base
(
SOURCE_ENCOUNTER_ID_NUM,
ENCOUNTER_ID,
PROCEDURE_ID,
PROCEDURE_AT,
SURG_LAKE_MODIFIED_AT,
BIZ_ROLE_ID_NUM,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
ADMIT_AT,
DISCHARGE_AT,
HOSPITAL_STAY_DAYS,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.SOURCE_ENCOUNTER_ID_NUM AS SOURCE_ENCOUNTER_ID_NUM,
-- SOURCE_ENCOUNTER_ID_NUM
m.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
m.PROCEDURE_ID AS PROCEDURE_ID,
-- 治疗/手术记录ID
m.PROCEDURE_AT AS PROCEDURE_AT,
-- 治疗/手术时间
m.SURG_LAKE_MODIFIED_AT AS SURG_LAKE_MODIFIED_AT,
-- SURG_LAKE_MODIFIED_AT
m.BIZ_ROLE_ID_NUM AS BIZ_ROLE_ID_NUM,
-- BIZ_ROLE_ID_NUM
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
-- 就诊类型代码
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
-- 就诊类型编号
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
-- 患者ID
COALESCE(ie.full_name,
     ir.full_name) AS FULL_NAME,
-- 患者姓名
COALESCE(ie.birth_date,
     ir.birth_date) AS BIRTH_DATE,
-- 出生日期
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
-- 性别代码
gender_vs.value_no AS GENDER_NO,
-- 性别编号
gender_vs.value_desc AS GENDER_NAME,
-- 性别名称
CAST(ip.employee_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
-- 主诊医生ID
ip.employee_no AS ATTENDING_DOCTOR_NO,
-- 主诊医生编号
COALESCE(ip.employee_name,
     ei.employee_name) AS ATTENDING_DOCTOR_NAME,
-- 主诊医生姓名
dx.diagnosis_no AS PRIMARY_DIAG_NO,
-- 主要诊断编号
dx.diagnosis_desc AS PRIMARY_DIAG_NAME,
-- 主要诊断名称
ie.first_admitted_to_ward_at AS ADMIT_AT,
-- 入院时间
ie.discharged_from_hospital_at AS DISCHARGE_AT,
-- 出院时间
CASE
WHEN ie.discharged_from_hospital_at IS NOT NULL
AND ie.first_admitted_to_ward_at IS NOT NULL
THEN ROUND(CAST(EXTRACT(EPOCH 
FROM ie.discharged_from_hospital_at - ie.first_admitted_to_ward_at) / 86400.0 AS NUMERIC),
     2)
ELSE NULL::NUMERIC
END AS HOSPITAL_STAY_DAYS,
-- 住院天数
CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
-- 当前状态
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
-- 院区ID
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
-- 院区编号
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 院区归属机构ID
m.HOSPITAL_SOID AS HOSPITAL_SOID,
-- 医疗机构ID
m.SYS_SOID AS SYS_SOID
-- 系统标识
FROM tmp.tmp_tum_ablat_qctag_fu_plan_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
AND ir.lake_del_flag = 0
LEFT JOIN ods_win60.inpatient_participant ip
ON ie.encounter_id = ip.encounter_id
AND ip.inpat_participant_type_code = 1000096
LEFT JOIN ods_win60.employee_info ei
ON ip.employee_id = ei.employee_id
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND dx.diagnosis_pri_sec_code = 98451
AND dx.lake_del_flag = 0
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_fu_plan_01_base;
CREATE INDEX idx_tmp_tum_ablat_qctag_fu_plan_01_base ON tmp.tmp_tum_ablat_qctag_fu_plan_01_base
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 02 随访行: 随访管理三表按就诊物化（pp 计划患者、vr 随访记录、sp 专项计划）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_fu_plan_02_fu;
CREATE TABLE tmp.tmp_tum_ablat_qctag_fu_plan_02_fu
(
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
PROCEDURE_AT timestamp,
FOLLOWUP_AT timestamp,
FOLLOWUP_ID varchar(128),
FOLLOWUP_STATUS_NO varchar(64),
FOLLOWUP_TEXT varchar(1024),
PLAN_AT timestamp,
PLAN_ID varchar(128),
PLAN_STATUS_NO varchar(64)
);
INSERT INTO tmp.tmp_tum_ablat_qctag_fu_plan_02_fu
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
PROCEDURE_AT,
FOLLOWUP_AT,
FOLLOWUP_ID,
FOLLOWUP_STATUS_NO,
FOLLOWUP_TEXT,
PLAN_AT,
PLAN_ID,
PLAN_STATUS_NO
)
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
-- 【2026-11-17 修复 P0-12.2】随访日期只认「已执行」的计划。
-- 原写法第 3 个兜底值是 pp.visit_date（计划应随访日），未执行的计划也会得到一个日期，
-- 且常是未来日期 ⇒ ① 随访率/生存率虚高；② DEATH_AT 取到计划日；
-- ③ ABLT_FUP_REC_FLAG 因 FOLLOWUP_AT 恒非空而恒为「是」（P0-12.3）。
-- 这里保留计划行（不删行，避免 99_final 
LEFT JOIN 出来整行 NULL），只把未执行行的日期置空。
-- 状态比较用 VARCHAR：exec_status 若为字符型，直接 = 1 会报 operator does not exist。
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END AS FOLLOWUP_AT,
MAX(
CASE 
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.record_code,
     pp.plan_patient_code) 
END) AS FOLLOWUP_ID,
CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) AS FOLLOWUP_STATUS_NO,
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') AS FOLLOWUP_TEXT,
pp.visit_date::TIMESTAMP AS PLAN_AT,
CAST(pp.plan_patient_code AS VARCHAR) AS PLAN_ID,
CAST(pp.exec_status AS VARCHAR) AS PLAN_STATUS_NO
FROM tmp.tmp_tum_ablat_qctag_fu_plan_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
-- 【2026-11-17 修复 12.4-3】已删 / 已软删的随访记录视为「没有记录」。
-- 放 ON 而不是 
WHERE：放 
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
-- 就是这种写法），计划自身的 actual_visit_date 反而用不上。放 ON 后该记录不参与关联，
-- 计划行保留、日期可回落 pp.actual_visit_date，且已删备注不再污染 FOLLOWUP_TEXT。
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
-- 【2026-11-17 修复 12.4-4】已删模板不再提供 plan_name（同理放 ON，不连坐计划行）
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
-- 【2026-11-17 修复 12.4】补齐 RAD / HSCT 同批早已有的计划级过滤。
-- 原写法只有 pp.is_delete / vr.is_delete 两项，其余全缺（见校验报告 12.4）。
WHERE
-- 12.4-1 湖仓侧已删计划仍会参与随访
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
-- 12.4-2 医生暂存未提交的计划不是正式随访（暂存备注里的「死亡 / 失访」会污染文本判定）
AND COALESCE(pp.is_temporary_save,
     0) = 0
-- 12.4-5 专科计划排除：p_visit_plan_patient 是全院随访计划表，同一患者常同时挂着
--   高血压 / 糖尿病 / 体检等多条计划。不排除则
--   ① 慢病备注的「控制良好 / 稳定」命中消融疗效词表 ⇒ 局部有效率虚高；
--   ② 任意计划的随访日期都成为 FOLLOWUP_AT ⇒ 随访率虚高；
--   ③ 慢病备注里的「死亡」（如家族史）⇒ 患者被判死亡，生存率分母被剔除。
--   沿用 RAD:533 的排除法（不用白名单：白名单一旦与现场计划命名不符，会把真实随访全部滤掉，
--   随访率归零比原缺陷更难发现）。
--   比 RAD 多一层「保留闸」：计划名同时含消融 / 肿瘤类词时不排除，
--   避免「消融术后随访（高血压）」这类被误杀 —— 负向词表必须配一条「应保留」的判据，
--   否则只验证「该排的都排了」会漏掉反向误杀（同 11.7 的 (?<!头)颈部 教训）。
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_fu_plan_02_fu;
CREATE INDEX idx_tmp_tum_ablat_qctag_fu_plan_02_fu ON tmp.tmp_tum_ablat_qctag_fu_plan_02_fu
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 04 随访计划窗口: 计划台账与各窗口应随访/实际随访判定
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_fu_plan_04_plan;
CREATE TABLE tmp.tmp_tum_ablat_qctag_fu_plan_04_plan
(
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
FU_PLAN_AT timestamp,
FU_PLAN_ID varchar(128),
FU_PLAN_STATUS_NO varchar(64),
ABLT_FUP_PLAN_FLAG varchar(8),
FU_WIN_30D_FLAG varchar(8),
FU_ENC_30D_ID varchar(64),
FOLLOWUP_30D_AT timestamp,
FU_WIN_6M_FLAG varchar(8),
FU_ENC_6M_ID varchar(64),
FOLLOWUP_6M_AT timestamp,
FU_WIN_1Y_FLAG varchar(8),
FU_ENC_1Y_ID varchar(64),
FOLLOWUP_1Y_AT timestamp,
FU_WIN_2Y_FLAG varchar(8),
FU_ENC_2Y_ID varchar(64),
FOLLOWUP_2Y_AT timestamp,
FU_WIN_3Y_FLAG varchar(8),
FU_ENC_3Y_ID varchar(64),
FOLLOWUP_3Y_AT timestamp,
FU_WIN_5Y_FLAG varchar(8),
FU_ENC_5Y_ID varchar(64),
FOLLOWUP_5Y_AT timestamp
);
INSERT INTO tmp.tmp_tum_ablat_qctag_fu_plan_04_plan
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
FU_PLAN_AT,
FU_PLAN_ID,
FU_PLAN_STATUS_NO,
ABLT_FUP_PLAN_FLAG,
FU_WIN_30D_FLAG,
FU_ENC_30D_ID,
FOLLOWUP_30D_AT,
FU_WIN_6M_FLAG,
FU_ENC_6M_ID,
FOLLOWUP_6M_AT,
FU_WIN_1Y_FLAG,
FU_ENC_1Y_ID,
FOLLOWUP_1Y_AT,
FU_WIN_2Y_FLAG,
FU_ENC_2Y_ID,
FOLLOWUP_2Y_AT,
FU_WIN_3Y_FLAG,
FU_ENC_3Y_ID,
FOLLOWUP_3Y_AT,
FU_WIN_5Y_FLAG,
FU_ENC_5Y_ID,
FOLLOWUP_5Y_AT
)
SELECT
P.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
P.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 院区归属机构ID
P.SYS_SOID AS SYS_SOID,
-- 系统标识
MAX(P.PLAN_AT) AS FU_PLAN_AT,
-- 随访计划时间
MAX(P.PLAN_ID) AS FU_PLAN_ID,
-- 随访计划ID
MAX(P.PLAN_STATUS_NO) AS FU_PLAN_STATUS_NO,
-- 随访计划状态编号
'98175' AS ABLT_FUP_PLAN_FLAG,
-- 消融随访计划标志
CASE
WHEN P.PROCEDURE_AT + INTERVAL '30 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_30D_FLAG,
-- 30天随访计划窗口标志
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '30 days' 
THEN P.PLAN_ID 
END) AS FU_ENC_30D_ID,
-- 30天随访就诊ID
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '30 days' 
THEN P.FOLLOWUP_AT 
END) AS FOLLOWUP_30D_AT,
-- 30天随访时间
CASE
WHEN P.PROCEDURE_AT + INTERVAL '183 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_6M_FLAG,
-- 6个月随访计划窗口标志
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '183 days' 
THEN P.PLAN_ID 
END) AS FU_ENC_6M_ID,
-- 6个月随访就诊ID
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '183 days' 
THEN P.FOLLOWUP_AT 
END) AS FOLLOWUP_6M_AT,
-- 6个月随访时间
CASE
WHEN P.PROCEDURE_AT + INTERVAL '365 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_1Y_FLAG,
-- 1年随访计划窗口标志
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '365 days' 
THEN P.PLAN_ID 
END) AS FU_ENC_1Y_ID,
-- 1年随访就诊ID
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '365 days' 
THEN P.FOLLOWUP_AT 
END) AS FOLLOWUP_1Y_AT,
-- 1年随访时间
CASE
WHEN P.PROCEDURE_AT + INTERVAL '730 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_2Y_FLAG,
-- 2年随访计划窗口标志
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '730 days' 
THEN P.PLAN_ID 
END) AS FU_ENC_2Y_ID,
-- 2年随访就诊ID
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '730 days' 
THEN P.FOLLOWUP_AT 
END) AS FOLLOWUP_2Y_AT,
-- 2年随访时间
CASE
WHEN P.PROCEDURE_AT + INTERVAL '1095 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_3Y_FLAG,
-- 3年随访计划窗口标志
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '1095 days' 
THEN P.PLAN_ID 
END) AS FU_ENC_3Y_ID,
-- 3年随访就诊ID
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '1095 days' 
THEN P.FOLLOWUP_AT 
END) AS FOLLOWUP_3Y_AT,
-- 3年随访时间
CASE
WHEN P.PROCEDURE_AT + INTERVAL '1826 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_5Y_FLAG,
-- 5年随访计划窗口标志
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '1826 days' 
THEN P.PLAN_ID 
END) AS FU_ENC_5Y_ID,
-- 5年随访就诊ID
MIN(
CASE 
WHEN P.FOLLOWUP_AT <= P.PROCEDURE_AT + INTERVAL '1826 days' 
THEN P.FOLLOWUP_AT 
END) AS FOLLOWUP_5Y_AT
-- 5年随访时间
FROM tmp.tmp_tum_ablat_qctag_fu_plan_02_fu P
GROUP BY
P.ENCOUNTER_ID,
P.HOSP_SCOPE_SOID,
P.SYS_SOID,
P.PROCEDURE_AT
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_fu_plan_04_plan;
CREATE INDEX idx_tmp_tum_ablat_qctag_fu_plan_04_plan ON tmp.tmp_tum_ablat_qctag_fu_plan_04_plan
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 99 结果集: 合并基础信息与随访计划窗口
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_fu_plan_99_final;
CREATE TABLE tmp.tmp_tum_ablat_qctag_fu_plan_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
FU_PLAN_AT timestamp,
FU_PLAN_ID varchar(128),
FU_PLAN_STATUS_NO varchar(64),
FU_PLAN_STATUS_NAME varchar(128),
PROCEDURE_ID varchar(64),
PROCEDURE_AT timestamp,
ABLT_FUP_PLAN_FLAG varchar(8),
FU_WIN_30D_FLAG varchar(8),
FU_ENC_30D_ID varchar(64),
FOLLOWUP_30D_AT timestamp,
FU_WIN_6M_FLAG varchar(8),
FU_ENC_6M_ID varchar(64),
FOLLOWUP_6M_AT timestamp,
FU_WIN_1Y_FLAG varchar(8),
FU_ENC_1Y_ID varchar(64),
FOLLOWUP_1Y_AT timestamp,
FU_WIN_2Y_FLAG varchar(8),
FU_ENC_2Y_ID varchar(64),
FOLLOWUP_2Y_AT timestamp,
FU_WIN_3Y_FLAG varchar(8),
FU_ENC_3Y_ID varchar(64),
FOLLOWUP_3Y_AT timestamp,
FU_WIN_5Y_FLAG varchar(8),
FU_ENC_5Y_ID varchar(64),
FOLLOWUP_5Y_AT timestamp,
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
INSERT INTO tmp.tmp_tum_ablat_qctag_fu_plan_99_final
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
FU_PLAN_AT,
FU_PLAN_ID,
FU_PLAN_STATUS_NO,
FU_PLAN_STATUS_NAME,
PROCEDURE_ID,
PROCEDURE_AT,
ABLT_FUP_PLAN_FLAG,
FU_WIN_30D_FLAG,
FU_ENC_30D_ID,
FOLLOWUP_30D_AT,
FU_WIN_6M_FLAG,
FU_ENC_6M_ID,
FOLLOWUP_6M_AT,
FU_WIN_1Y_FLAG,
FU_ENC_1Y_ID,
FOLLOWUP_1Y_AT,
FU_WIN_2Y_FLAG,
FU_ENC_2Y_ID,
FOLLOWUP_2Y_AT,
FU_WIN_3Y_FLAG,
FU_ENC_3Y_ID,
FOLLOWUP_3Y_AT,
FU_WIN_5Y_FLAG,
FU_ENC_5Y_ID,
FOLLOWUP_5Y_AT,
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
B.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
B.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
-- 就诊类型代码
B.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
-- 就诊类型编号
B.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
B.PERSON_ID AS PERSON_ID,
-- 患者ID
B.FULL_NAME AS FULL_NAME,
-- 患者姓名
B.BIRTH_DATE AS BIRTH_DATE,
-- 出生日期
B.GENDER_CODE AS GENDER_CODE,
-- 性别代码
B.GENDER_NO AS GENDER_NO,
-- 性别编号
B.GENDER_NAME AS GENDER_NAME,
-- 性别名称
P.FU_PLAN_AT AS FU_PLAN_AT,
-- 随访计划时间
P.FU_PLAN_ID AS FU_PLAN_ID,
-- 随访计划ID
P.FU_PLAN_STATUS_NO AS FU_PLAN_STATUS_NO,
-- 随访计划状态编号
fu_status_vs.value_desc AS FU_PLAN_STATUS_NAME,
-- 随访计划状态名称
B.PROCEDURE_ID AS PROCEDURE_ID,
-- 治疗/手术记录ID
B.PROCEDURE_AT AS PROCEDURE_AT,
-- 治疗/手术时间
P.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
-- 消融随访计划标志
P.FU_WIN_30D_FLAG AS FU_WIN_30D_FLAG,
-- 30天随访计划窗口标志
P.FU_ENC_30D_ID AS FU_ENC_30D_ID,
-- 30天随访就诊ID
P.FOLLOWUP_30D_AT AS FOLLOWUP_30D_AT,
-- 30天随访时间
P.FU_WIN_6M_FLAG AS FU_WIN_6M_FLAG,
-- 6个月随访计划窗口标志
P.FU_ENC_6M_ID AS FU_ENC_6M_ID,
-- 6个月随访就诊ID
P.FOLLOWUP_6M_AT AS FOLLOWUP_6M_AT,
-- 6个月随访时间
P.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG,
-- 1年随访计划窗口标志
P.FU_ENC_1Y_ID AS FU_ENC_1Y_ID,
-- 1年随访就诊ID
P.FOLLOWUP_1Y_AT AS FOLLOWUP_1Y_AT,
-- 1年随访时间
P.FU_WIN_2Y_FLAG AS FU_WIN_2Y_FLAG,
-- 2年随访计划窗口标志
P.FU_ENC_2Y_ID AS FU_ENC_2Y_ID,
-- 2年随访就诊ID
P.FOLLOWUP_2Y_AT AS FOLLOWUP_2Y_AT,
-- 2年随访时间
P.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG,
-- 3年随访计划窗口标志
P.FU_ENC_3Y_ID AS FU_ENC_3Y_ID,
-- 3年随访就诊ID
P.FOLLOWUP_3Y_AT AS FOLLOWUP_3Y_AT,
-- 3年随访时间
P.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
-- 5年随访计划窗口标志
P.FU_ENC_5Y_ID AS FU_ENC_5Y_ID,
-- 5年随访就诊ID
P.FOLLOWUP_5Y_AT AS FOLLOWUP_5Y_AT,
-- 5年随访时间
B.CURRENT_STATUS AS CURRENT_STATUS,
-- 当前状态
B.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
-- 院区ID
B.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
-- 院区编号
B.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 院区归属机构ID
B.HOSPITAL_SOID AS HOSPITAL_SOID,
-- 医疗机构ID
B.SYS_SOID AS SYS_SOID,
-- 系统标识
0 AS IS_DEL,
-- 删除标志
COALESCE(B.PROCEDURE_AT,
     B.SURG_LAKE_MODIFIED_AT) AS CREATED_AT,
-- 创建时间
clock_timestamp() AS MODIFIED_AT,
-- 修改时间
'P_VISIT_PLAN_PATIENT' AS SYS_DATA_SOURCE,
-- 数据来源系统
'0' AS IS_SYNC,
-- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
-- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
-- 本地修改时间
CAST(B.SURG_LAKE_MODIFIED_AT AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
-- 源表创建时间
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
-- 本地表创建时间
FROM tmp.tmp_tum_ablat_qctag_fu_plan_01_base B
INNER JOIN tmp.tmp_tum_ablat_qctag_fu_plan_04_plan P
ON B.ENCOUNTER_ID = P.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = P.HOSP_SCOPE_SOID
AND B.SYS_SOID = P.SYS_SOID
LEFT JOIN public.value_set fu_status_vs
ON CAST(P.FU_PLAN_STATUS_NO AS VARCHAR) = fu_status_vs.value_id
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_fu_plan_99_final;
CREATE INDEX idx_tmp_tum_ablat_qctag_fu_plan_99_final ON tmp.tmp_tum_ablat_qctag_fu_plan_99_final
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- 目标表写入: 按主键删除已存在的同键记录，再整批插入
DELETE 
FROM public.TUM_ABLAT_QCTAG_FU_PLAN t
USING tmp.tmp_tum_ablat_qctag_fu_plan_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND     t.SYS_SOID = f.SYS_SOID
AND     t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.TUM_ABLAT_QCTAG_FU_PLAN
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
FU_PLAN_AT,
FU_PLAN_ID,
FU_PLAN_STATUS_NO,
FU_PLAN_STATUS_NAME,
PROCEDURE_ID,
PROCEDURE_AT,
ABLT_FUP_PLAN_FLAG,
FU_WIN_30D_FLAG,
FU_ENC_30D_ID,
FOLLOWUP_30D_AT,
FU_WIN_6M_FLAG,
FU_ENC_6M_ID,
FOLLOWUP_6M_AT,
FU_WIN_1Y_FLAG,
FU_ENC_1Y_ID,
FOLLOWUP_1Y_AT,
FU_WIN_2Y_FLAG,
FU_ENC_2Y_ID,
FOLLOWUP_2Y_AT,
FU_WIN_3Y_FLAG,
FU_ENC_3Y_ID,
FOLLOWUP_3Y_AT,
FU_WIN_5Y_FLAG,
FU_ENC_5Y_ID,
FOLLOWUP_5Y_AT,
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
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.PERSON_ID,
f.FULL_NAME,
f.BIRTH_DATE,
f.GENDER_CODE,
f.GENDER_NO,
f.GENDER_NAME,
f.FU_PLAN_AT,
f.FU_PLAN_ID,
f.FU_PLAN_STATUS_NO,
f.FU_PLAN_STATUS_NAME,
f.PROCEDURE_ID,
f.PROCEDURE_AT,
f.ABLT_FUP_PLAN_FLAG,
f.FU_WIN_30D_FLAG,
f.FU_ENC_30D_ID,
f.FOLLOWUP_30D_AT,
f.FU_WIN_6M_FLAG,
f.FU_ENC_6M_ID,
f.FOLLOWUP_6M_AT,
f.FU_WIN_1Y_FLAG,
f.FU_ENC_1Y_ID,
f.FOLLOWUP_1Y_AT,
f.FU_WIN_2Y_FLAG,
f.FU_ENC_2Y_ID,
f.FOLLOWUP_2Y_AT,
f.FU_WIN_3Y_FLAG,
f.FU_ENC_3Y_ID,
f.FOLLOWUP_3Y_AT,
f.FU_WIN_5Y_FLAG,
f.FU_ENC_5Y_ID,
f.FOLLOWUP_5Y_AT,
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
FROM tmp.tmp_tum_ablat_qctag_fu_plan_99_final f
;
-- ------------------------------------------------------------
-- 99b 到期回扫: FU_WIN_* 是「时间推移型」标志，不能挂在增量抽取上
--   【2026-11-17 修复 S1-4】
--   问题: FU_WIN_* = PROCEDURE_AT + N天 <= CURRENT_DATE，而该表达式只在这一行**被本次增量
--         重新抽到**时才求值。患者术后第 20 天被抽过一次、之后既无新就诊也无新随访/计划变更
--         ⇒ 该行永不重写，FU_WIN_30D_FLAG 永久停在 98176。而"到期该随访却没随访"的，
--         恰恰就是这批没有新活动的人 —— 标志与业务事实正好相反。
--   修法: 主流程跑完后，单独一条 UPDATE 重算全部存量行的 6 个到期标志（随调度每日跑一次）。
--   三点约束:
--     ① 只动 6 个 FU_WIN_*_FLAG，**不动 MODIFIED_AT / LOCAL_MODIFIED_AT**。否则全表每天变更，
--        下游按 MODIFIED_AT 增量抽取会被打成全量，代价远大于这条修复本身。
--     ② 
WHERE 只挑「与实际不符」的行（IS DISTINCT 
FROM），已正确的行不产生新版本，
--        日常增量通常只写几十到几百行。
--     ③ 这里必须用真实 CURRENT_DATE，不能参数化（与 P1-14「回刷幂等」的取向相反）——
--        到期判定本身就是随日历推移变化的，参数化会把"每天都该重算"这件事做没。
--   依赖: 必须先修 S2-1。S2-1 之前增量其实一直在退化成全量刷新，本标志靠那个副作用"碰巧"是新的；
--         修完 S2-1 后冻结会立刻显形，所以本条与 S2-1 必须同批上线。
-- ------------------------------------------------------------
UPDATE public.TUM_ABLAT_QCTAG_FU_PLAN t
SET FU_WIN_30D_FLAG = 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '30 days'   <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END,
FU_WIN_6M_FLAG  = 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '183 days'  <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END,
FU_WIN_1Y_FLAG  = 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '365 days'  <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END,
FU_WIN_2Y_FLAG  = 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '730 days'  <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END,
FU_WIN_3Y_FLAG  = 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '1095 days' <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END,
FU_WIN_5Y_FLAG  = 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '1826 days' <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END
WHERE t.PROCEDURE_AT IS NOT NULL
AND COALESCE(t.IS_DEL,
     0) = 0
AND (
t.FU_WIN_30D_FLAG IS DISTINCT 
FROM 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '30 days'   <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END
OR t.FU_WIN_6M_FLAG  IS DISTINCT 
FROM 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '183 days'  <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END
OR t.FU_WIN_1Y_FLAG  IS DISTINCT 
FROM 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '365 days'  <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END
OR t.FU_WIN_2Y_FLAG  IS DISTINCT 
FROM 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '730 days'  <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END
OR t.FU_WIN_3Y_FLAG  IS DISTINCT 
FROM 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '1095 days' <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END
OR t.FU_WIN_5Y_FLAG  IS DISTINCT 
FROM 
CASE 
WHEN t.PROCEDURE_AT + INTERVAL '1826 days' <= CURRENT_DATE 
THEN '98175' 
ELSE '98176' 
END
)
;
```

