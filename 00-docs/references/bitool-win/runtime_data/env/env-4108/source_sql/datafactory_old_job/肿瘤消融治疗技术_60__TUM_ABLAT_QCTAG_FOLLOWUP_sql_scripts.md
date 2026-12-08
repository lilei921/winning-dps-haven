# 作业: 肿瘤消融治疗技术_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job501354977026369539 - TUM_ABLAT_QCTAG_FOLLOWUP_60)

目标表：PUBLIC.TUM_ABLAT_QCTAG_FOLLOWUP


```sql
-- ============================================================
-- TUM_ABLAT_QCTAG_FOLLOWUP 肿瘤消融治疗技术 60 HDW 抽取脚本
-- 目标表: public.TUM_ABLAT_QCTAG_FOLLOWUP （肿瘤消融治疗技术_随访记录）
-- 指标基线: 肿瘤消融治疗技术.xlsx（Sheet1 ODS_SQL 列）
-- 源库: ods_win60.inpatient_encounter,
     inpatient_record,
     inpatient_participant,
     employee_info,
     inpatient_emr_content、ods_wn_sm.th_busi_operation_info、ods_sf.p_visit_plan_patient、p_visit_record、p_specialized_plan
-- 目标库: public
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- FLAG 口径: ABLT_FUP_REC_FLAG / ABLT_LOC_CTRL_FLAG / FUP_*_WIN_FLAG / SURV_*_FLAG / DEATH_30D_FLAG / LOST_FOLLOW_FLAG 按临床营养.xlsx 随访口径判定
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段、公共表表达式和派生子查询。
-- 行粒度: 一次消融就诊一行，主键 encounter_id。同一就诊多次随访按窗口归并。
-- 随访窗口: 以消融手术时间 PROCEDURE_AT 起算，30天/6月/1年/2年/3年/5年。
--   窗口口径【2026-11-16 修复】: 各窗口为互斥区间，与 FOLLOWUP_WIN_NO 档位一一对齐 ——
--   30D=(手术日,
     +30]、6M=(+30,
     +183]、1Y=(+183,
     +365]、2Y=(+365,
     +730]、3Y=(+730,
     +1095]、5Y=(+1095,
     +1826]，
--   并统一补下界（FOLLOWUP_AT > PROCEDURE_AT），排除术前随访。
--   原判据只有上界「<= 手术 + N 天」，一次术后 30 天随访会同时命中全部六个窗口，
--   窗口标志退化为「是否有过任意一次随访」，5 年随访率被系统性高估。
-- 死亡口径【2026-11-16 修复】: DEATH_30D_FLAG 与 DEATH_AT 同口径，只认「死亡/病故/去世」；
--   自动出院（仍存活）与失访（联系不上）不再计入 30 天死亡，失访由 LOST_FOLLOW_FLAG 独立承载。
--   生存标志 SURV_* 同步收窄否定词表，避免存活患者因「自动出院」被判为未生存。
-- 下界补全【2026-11-18 修复 S2-2 / S2-3 / S2-4】（校验报告 3.2，第一批口径收口）:
--   S2-3 FOLLOWUP_WIN_NO / FOLLOWUP_WIN_NAME: 原只有上界，术前随访会落进 '30D' 档；
--        现先判「是否存在术后随访」，一条都没有则置 NULL，不再默认落到 30D 档。
--   S2-4 DEATH_AT: 原无时间界，可被术前随访（含既往史「父亲因病死亡」）取到；
--        现加 FOLLOWUP_AT > PROCEDURE_AT，与 DEATH_30D_FLAG 同源。
--   S2-2 ABLT_FUP_REC_FLAG: 原判据 FOLLOWUP_AT IS NOT NULL，术前随访也算「有随访记录」；
--        现同样加下界。至此 ABLT_FUP_REC_FLAG / FUP_*_WIN_FLAG / DEATH_*_FLAG / DEATH_AT /
--        FOLLOWUP_WIN_* 六个输出全部统一为「术后随访」口径。
--   未覆盖（留待第二批）: 同一患者两次消融时，晚于第二次手术的随访仍会同时计入第一次消融那一行，
--        需要「患者级下一次消融时间」才能截断，属结构改动，本批未做。
-- 随访来源: 统一使用随访管理三表 pp/vr/sp，按 pp.biz_patid = 就诊 biz_role_id 关联，不使用旧 followup 表。
-- 随访时间: 优先 vr.visit_date，其次 pp.actual_visit_date、pp.visit_date。
-- 局部控制: 病历正向命中完全消融/无强化/无活性且无否定表述。增强影像尚未接入，暂以病历文本判定。
-- 上报字段: 本脚本不构造上报数据，UPLOAD_FLAG 固定 98176，上报机构与报告ID 输出空值。
-- 增量: 主临时表同时捕获手术、就诊与随访三表的 lake_modified_at。
--   遗留（本次未改）: 03_locctrl 的局部控制文本取自 ods_win60.inpatient_emr_content（按 encounter_id），
--   该表未纳入增量 ⇒ ABLT_LOC_CTRL_FLAG 仍会在首次抽取后固定不动。待确认回刷范围后补 EXISTS，见校验报告 3.2。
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
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_main;
CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_main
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
INSERT INTO tmp.tmp_tum_ablat_qctag_followup_main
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
-- 【2026-11-17 修复 S1-5】补 eMR 为增量触发源。原 5 路（surg/ie/pp/vr/sp）里**没有病历**，
--   而 03_locctrl 的局部控制判定完全来自 inpatient_emr_content：
--   术后补写的复查 CT/MRI 报告若不改手术/就诊/随访/计划任何一张表，本行不会被重算，
--   ABLT_LOC_CTRL_FLAG 就停在首次抽取时的值（多数情况是 98176=否）。
--   关联用 encounter_id（与 03_locctrl 的关联键一致），走 lake_del_flag + lake_modified_at。
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec
WHERE ec.encounter_id = ie.encounter_id
AND COALESCE(ec.lake_del_flag,
     0) = 0
AND ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_followup_main;
CREATE INDEX idx_tmp_tum_ablat_qctag_followup_main ON tmp.tmp_tum_ablat_qctag_followup_main
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 01 基础信息: 就诊、患者、科室、主诊医生、入出院与主诊断
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_01_base;
CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_01_base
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
INSERT INTO tmp.tmp_tum_ablat_qctag_followup_01_base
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
FROM tmp.tmp_tum_ablat_qctag_followup_main m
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
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_followup_01_base;
CREATE INDEX idx_tmp_tum_ablat_qctag_followup_01_base ON tmp.tmp_tum_ablat_qctag_followup_01_base
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 02 随访行: 随访管理三表按就诊物化（pp 计划患者、vr 随访记录、sp 专项计划）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_02_fu;
CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_02_fu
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
INSERT INTO tmp.tmp_tum_ablat_qctag_followup_02_fu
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
FROM tmp.tmp_tum_ablat_qctag_followup_main m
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
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_followup_02_fu;
CREATE INDEX idx_tmp_tum_ablat_qctag_followup_02_fu ON tmp.tmp_tum_ablat_qctag_followup_02_fu
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 03 局部控制: 病历文本正向命中完全消融且无否定表述（增强影像尚未接入）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_03_locctrl;
CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_03_locctrl
(
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
ABLT_LOC_CTRL_FLAG varchar(8)
);
INSERT INTO tmp.tmp_tum_ablat_qctag_followup_03_locctrl
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
ABLT_LOC_CTRL_FLAG
)
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
CASE
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(完全消融|完全坏死|无强化|未见[^。；\x3b]{0,
    6}强化|无活性|未见[^。；\x3b]{0,
    6}活性|局部控制良好)' 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(不完全消融|未完全消融|部分消融|消融不全|有强化|强化明显|强化灶|活性灶|肿瘤复发|局部复发|复发灶)' 
THEN 1 
ELSE 0 
END) = 0 
THEN '98175'
ELSE '98176'
END AS ABLT_LOC_CTRL_FLAG
FROM tmp.tmp_tum_ablat_qctag_followup_main m
INNER JOIN ods_win60.inpatient_emr_content ec
ON m.SOURCE_ENCOUNTER_ID_NUM = ec.encounter_id
WHERE
COALESCE(ec.lake_del_flag,
     0) = 0
AND ec.inp_emr_content_plain_text ~* '(消融|强化|活性|坏死|复发)'
-- 【2026-11-17 修复 S1-5】限定术后文书。原来取该就诊的**全部**病历，
--   入院记录现病史里的「外院消融后仍见强化灶」「既往复发」会被判成本次局部未控制；
--   术前讨论里写的「拟行完全消融」也会被判成本次已达完全消融。
-- created_at 缺失时放行（
OR IS NULL）：审计列没同步不代表文书不可用，
--   若严格过滤，会造成整批局部控制标志退化为"否"，比原来的宽口径更糟。
AND (ec.created_at IS NULL 
OR ec.created_at >= m.PROCEDURE_AT)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_followup_03_locctrl;
CREATE INDEX idx_tmp_tum_ablat_qctag_followup_03_locctrl ON tmp.tmp_tum_ablat_qctag_followup_03_locctrl
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 04 随访窗口: 以手术时间起算的 30天/6月/1年/2年/3年/5年窗口判定
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_04_fu;
CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_04_fu
(
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
FOLLOWUP_AT timestamp,
FOLLOWUP_ID varchar(128),
FOLLOWUP_STATUS_NO varchar(64),
FOLLOWUP_WIN_NO varchar(16),
FOLLOWUP_WIN_NAME varchar(32),
ABLT_FUP_REC_FLAG varchar(8),
FUP_30D_WIN_FLAG varchar(8),
DEATH_30D_FLAG varchar(8),
LOST_FOLLOW_FLAG varchar(8),
DEATH_AT timestamp,
FUP_6M_WIN_FLAG varchar(8),
SURV_6M_FLAG varchar(8),
FUP_1Y_WIN_FLAG varchar(8),
SURV_1Y_FLAG varchar(8),
FUP_2Y_WIN_FLAG varchar(8),
SURV_2Y_FLAG varchar(8),
FUP_3Y_WIN_FLAG varchar(8),
SURV_3Y_FLAG varchar(8),
FUP_5Y_WIN_FLAG varchar(8),
SURV_5Y_FLAG varchar(8),
SURV_30D_FLAG varchar(8)
);
INSERT INTO tmp.tmp_tum_ablat_qctag_followup_04_fu
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
FOLLOWUP_AT,
FOLLOWUP_ID,
FOLLOWUP_STATUS_NO,
FOLLOWUP_WIN_NO,
FOLLOWUP_WIN_NAME,
ABLT_FUP_REC_FLAG,
FUP_30D_WIN_FLAG,
DEATH_30D_FLAG,
LOST_FOLLOW_FLAG,
DEATH_AT,
FUP_6M_WIN_FLAG,
SURV_6M_FLAG,
FUP_1Y_WIN_FLAG,
SURV_1Y_FLAG,
FUP_2Y_WIN_FLAG,
SURV_2Y_FLAG,
FUP_3Y_WIN_FLAG,
SURV_3Y_FLAG,
FUP_5Y_WIN_FLAG,
SURV_5Y_FLAG,
SURV_30D_FLAG
)
SELECT
F.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
F.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 院区归属机构ID
F.SYS_SOID AS SYS_SOID,
-- 系统标识
MAX(F.FOLLOWUP_AT) AS FOLLOWUP_AT,
-- 随访时间
MAX(F.FOLLOWUP_ID) AS FOLLOWUP_ID,
-- 随访记录ID
MAX(F.FOLLOWUP_STATUS_NO) AS FOLLOWUP_STATUS_NO,
-- 随访状态编号
CASE
WHEN MAX(F.FOLLOWUP_AT) IS NULL 
THEN NULL::VARCHAR(16)
-- 【2026-11-18 修复 S2-3】档位补下界：只认术后随访。
-- 原写法只有上界，术前随访（FOLLOWUP_AT <= PROCEDURE_AT，差值<0）同样命中 '30D'，
-- 与同块已修好的 FUP_*_WIN_FLAG（互斥区间 + 已补下界）形成两套口径。
-- 修法：先判「是否存在术后随访」，一条都没有则整档置 NULL（而不是落到 '30D'）；
-- 只要存在术后随访，MAX(FOLLOWUP_AT) 必然 > PROCEDURE_AT，后续分桶即可沿用原表达式，
-- 无需把 MAX(...) 重复七遍，也避免把「无随访」误判成「30 天档」。
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT 
THEN 1 
ELSE 0 
END) = 0 
THEN NULL::VARCHAR(16)
WHEN MAX(F.FOLLOWUP_AT) <= MAX(F.PROCEDURE_AT) + INTERVAL '30 days' 
THEN '30D'
WHEN MAX(F.FOLLOWUP_AT) <= MAX(F.PROCEDURE_AT) + INTERVAL '183 days' 
THEN '6M'
WHEN MAX(F.FOLLOWUP_AT) <= MAX(F.PROCEDURE_AT) + INTERVAL '365 days' 
THEN '1Y'
WHEN MAX(F.FOLLOWUP_AT) <= MAX(F.PROCEDURE_AT) + INTERVAL '730 days' 
THEN '2Y'
WHEN MAX(F.FOLLOWUP_AT) <= MAX(F.PROCEDURE_AT) + INTERVAL '1095 days' 
THEN '3Y'
ELSE '5Y'::VARCHAR(16)
END AS FOLLOWUP_WIN_NO,
-- 随访窗口编号
CASE
WHEN MAX(F.FOLLOWUP_AT) IS NULL 
THEN NULL::VARCHAR(32)
-- 【2026-11-18 修复 S2-3】同 FOLLOWUP_WIN_NO：无术后随访 → NULL，不落到 '30天'
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT 
THEN 1 
ELSE 0 
END) = 0 
THEN NULL::VARCHAR(32)
WHEN MAX(F.FOLLOWUP_AT) <= MAX(F.PROCEDURE_AT) + INTERVAL '30 days' 
THEN '30天'
WHEN MAX(F.FOLLOWUP_AT) <= MAX(F.PROCEDURE_AT) + INTERVAL '183 days' 
THEN '6个月'
WHEN MAX(F.FOLLOWUP_AT) <= MAX(F.PROCEDURE_AT) + INTERVAL '365 days' 
THEN '1年'
WHEN MAX(F.FOLLOWUP_AT) <= MAX(F.PROCEDURE_AT) + INTERVAL '730 days' 
THEN '2年'
WHEN MAX(F.FOLLOWUP_AT) <= MAX(F.PROCEDURE_AT) + INTERVAL '1095 days' 
THEN '3年'
ELSE '5年'::VARCHAR(32)
END AS FOLLOWUP_WIN_NAME,
-- 随访窗口名称
CASE
-- 【2026-11-18 修复 S2-2】补下界：只认本次消融之后的随访记录。
-- 原判据 FOLLOWUP_AT IS NOT NULL，术前随访（上一次消融的随访 / 术前评估）也算「有随访记录」，
-- 随访率分子虚高。下界与 FUP_*_WIN_FLAG、DEATH_30D_FLAG 统一为 > PROCEDURE_AT。
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ABLT_FUP_REC_FLAG,
-- 消融随访记录标志
CASE
-- 【2026-11-16 修复】区间化：术后 0 ~ 30 天（与 FOLLOWUP_WIN_NO='30D' 档位对齐）
-- 原判据只有上界，术前随访（差值<0）也会落进窗口，故补下界 FOLLOWUP_AT > PROCEDURE_AT
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '30 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_30D_WIN_FLAG,
-- 30天随访窗口标志
CASE
-- 【2026-11-16 修复】死亡只认死亡表述：病故/去世 补入词表；
-- 自动出院（患者/家属要求离院，仍存活）与失访（联系不上）不再计入 30 天死亡，
-- 失访由下方 LOST_FOLLOW_FLAG 独立承载。同时补下界，排除术前随访。
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '30 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS DEATH_30D_FLAG,
-- 30天内死亡标志
CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_TEXT ~ '(失访)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS LOST_FOLLOW_FLAG,
-- 失访标志
-- 【2026-11-18 修复 S2-4】补下界：死亡时间只取本次消融之后的随访表述。
-- 原写法无时间界，术前随访（含既往史「父亲因病死亡」「外院消融后死亡」）会被取到，
-- 且与 DEATH_30D_FLAG（已带上 > PROCEDURE_AT）不同源，出现「DEATH_AT 有值但 DEATH_30D_FLAG=否」。
-- 取 MIN 保持「首个死亡表述」语义，故仍用 MIN 而非 MAX。
MIN(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN F.FOLLOWUP_AT 
END) AS DEATH_AT,
-- 死亡时间
CASE
-- 【2026-11-16 修复】区间化：术后 30 ~ 183 天（与 FOLLOWUP_WIN_NO 档位对齐）
-- 原判据「<= 183 天」无下界，一次 30 天随访会同时命中 30D/6M/1Y/2Y/3Y/5Y 全部窗口
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '30 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '183 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_6M_WIN_FLAG,
-- 6个月随访窗口标志
CASE
-- 【2026-11-16】区间化 + 补下界：窗口 = 术后 30 ~ 183 天，死亡词表补「病故/去世」。
-- 【2026-11-17 修复 S1-3】原判据是「窗口内存在一条不含死亡词的随访」即判存活，两处硬伤：
--   ① 零随访（失访人群主体）被判成"未生存"，等于把随访率当生存率在报；
--   ② 同一窗口内一条写"死亡"、一条写"复查正常"⇒ DEATH_* 与 SURV_* 同时为"是"。
-- 现改为「死亡优先」两段式：
--   ① 术后至窗口末观察到死亡表述 → 98176（死亡判否，与 DEATH_* 互斥）。
--      死亡的下界取 PROCEDURE_AT 而非本窗口下界，这样更早窗口内的死亡会顺延到后续所有窗口
--      （30 天死亡的患者，6M/1Y 也不会被判成存活）；
--   ② 窗口内有随访、且截至窗口末未见死亡 → 98175（确认存活）；
--   ③ 零随访 → 98176（缺数据判否；本表 FLAG 只允许 98175/98176，不设「未知」值）。
-- ③ 与 ① 在数据层仍可区分：看 FUP_6M_WIN_FLAG（98176 = 窗口内无随访）与 DEATH_* 两列组合。
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '183 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176'
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '30 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '183 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS SURV_6M_FLAG,
-- 6个月生存标志
CASE
-- 【2026-11-16 修复】区间化：术后 183 ~ 365 天（与 FOLLOWUP_WIN_NO 档位对齐）
-- 原判据「<= 365 天」无下界，一次 30 天随访会同时命中 30D/6M/1Y/2Y/3Y/5Y 全部窗口
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '183 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '365 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_1Y_WIN_FLAG,
-- 1年随访窗口标志
CASE
-- 【2026-11-16】区间化 + 补下界：窗口 = 术后 183 ~ 365 天，死亡词表补「病故/去世」。
-- 【2026-11-17 修复 S1-3】原判据是「窗口内存在一条不含死亡词的随访」即判存活，两处硬伤：
--   ① 零随访（失访人群主体）被判成"未生存"，等于把随访率当生存率在报；
--   ② 同一窗口内一条写"死亡"、一条写"复查正常"⇒ DEATH_* 与 SURV_* 同时为"是"。
-- 现改为「死亡优先」两段式：
--   ① 术后至窗口末观察到死亡表述 → 98176（死亡判否，与 DEATH_* 互斥）。
--      死亡的下界取 PROCEDURE_AT 而非本窗口下界，这样更早窗口内的死亡会顺延到后续所有窗口
--      （30 天死亡的患者，6M/1Y 也不会被判成存活）；
--   ② 窗口内有随访、且截至窗口末未见死亡 → 98175（确认存活）；
--   ③ 零随访 → 98176（缺数据判否；本表 FLAG 只允许 98175/98176，不设「未知」值）。
-- ③ 与 ① 在数据层仍可区分：看 FUP_1Y_WIN_FLAG（98176 = 窗口内无随访）与 DEATH_* 两列组合。
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '365 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176'
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '183 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '365 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS SURV_1Y_FLAG,
-- 1年生存标志
CASE
-- 【2026-11-16 修复】区间化：术后 365 ~ 730 天（与 FOLLOWUP_WIN_NO 档位对齐）
-- 原判据「<= 730 天」无下界，一次 30 天随访会同时命中 30D/6M/1Y/2Y/3Y/5Y 全部窗口
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '365 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '730 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_2Y_WIN_FLAG,
-- 2年随访窗口标志
CASE
-- 【2026-11-16】区间化 + 补下界：窗口 = 术后 365 ~ 730 天，死亡词表补「病故/去世」。
-- 【2026-11-17 修复 S1-3】原判据是「窗口内存在一条不含死亡词的随访」即判存活，两处硬伤：
--   ① 零随访（失访人群主体）被判成"未生存"，等于把随访率当生存率在报；
--   ② 同一窗口内一条写"死亡"、一条写"复查正常"⇒ DEATH_* 与 SURV_* 同时为"是"。
-- 现改为「死亡优先」两段式：
--   ① 术后至窗口末观察到死亡表述 → 98176（死亡判否，与 DEATH_* 互斥）。
--      死亡的下界取 PROCEDURE_AT 而非本窗口下界，这样更早窗口内的死亡会顺延到后续所有窗口
--      （30 天死亡的患者，6M/1Y 也不会被判成存活）；
--   ② 窗口内有随访、且截至窗口末未见死亡 → 98175（确认存活）；
--   ③ 零随访 → 98176（缺数据判否；本表 FLAG 只允许 98175/98176，不设「未知」值）。
-- ③ 与 ① 在数据层仍可区分：看 FUP_2Y_WIN_FLAG（98176 = 窗口内无随访）与 DEATH_* 两列组合。
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '730 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176'
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '365 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '730 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS SURV_2Y_FLAG,
-- 2年生存标志
CASE
-- 【2026-11-16 修复】区间化：术后 730 ~ 1095 天（与 FOLLOWUP_WIN_NO 档位对齐）
-- 原判据「<= 1095 天」无下界，一次 30 天随访会同时命中 30D/6M/1Y/2Y/3Y/5Y 全部窗口
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '730 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1095 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_3Y_WIN_FLAG,
-- 3年随访窗口标志
CASE
-- 【2026-11-16】区间化 + 补下界：窗口 = 术后 730 ~ 1095 天，死亡词表补「病故/去世」。
-- 【2026-11-17 修复 S1-3】原判据是「窗口内存在一条不含死亡词的随访」即判存活，两处硬伤：
--   ① 零随访（失访人群主体）被判成"未生存"，等于把随访率当生存率在报；
--   ② 同一窗口内一条写"死亡"、一条写"复查正常"⇒ DEATH_* 与 SURV_* 同时为"是"。
-- 现改为「死亡优先」两段式：
--   ① 术后至窗口末观察到死亡表述 → 98176（死亡判否，与 DEATH_* 互斥）。
--      死亡的下界取 PROCEDURE_AT 而非本窗口下界，这样更早窗口内的死亡会顺延到后续所有窗口
--      （30 天死亡的患者，6M/1Y 也不会被判成存活）；
--   ② 窗口内有随访、且截至窗口末未见死亡 → 98175（确认存活）；
--   ③ 零随访 → 98176（缺数据判否；本表 FLAG 只允许 98175/98176，不设「未知」值）。
-- ③ 与 ① 在数据层仍可区分：看 FUP_3Y_WIN_FLAG（98176 = 窗口内无随访）与 DEATH_* 两列组合。
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1095 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176'
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '730 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1095 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS SURV_3Y_FLAG,
-- 3年生存标志
CASE
-- 【2026-11-16 修复】区间化：术后 1095 ~ 1826 天（与 FOLLOWUP_WIN_NO 档位对齐）
-- 原判据「<= 1826 天」无下界，一次 30 天随访会同时命中 30D/6M/1Y/2Y/3Y/5Y 全部窗口
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '1095 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1826 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_5Y_WIN_FLAG,
-- 5年随访窗口标志
CASE
-- 【2026-11-16】区间化 + 补下界：窗口 = 术后 1095 ~ 1826 天，死亡词表补「病故/去世」。
-- 【2026-11-17 修复 S1-3】原判据是「窗口内存在一条不含死亡词的随访」即判存活，两处硬伤：
--   ① 零随访（失访人群主体）被判成"未生存"，等于把随访率当生存率在报；
--   ② 同一窗口内一条写"死亡"、一条写"复查正常"⇒ DEATH_* 与 SURV_* 同时为"是"。
-- 现改为「死亡优先」两段式：
--   ① 术后至窗口末观察到死亡表述 → 98176（死亡判否，与 DEATH_* 互斥）。
--      死亡的下界取 PROCEDURE_AT 而非本窗口下界，这样更早窗口内的死亡会顺延到后续所有窗口
--      （30 天死亡的患者，6M/1Y 也不会被判成存活）；
--   ② 窗口内有随访、且截至窗口末未见死亡 → 98175（确认存活）；
--   ③ 零随访 → 98176（缺数据判否；本表 FLAG 只允许 98175/98176，不设「未知」值）。
-- ③ 与 ① 在数据层仍可区分：看 FUP_5Y_WIN_FLAG（98176 = 窗口内无随访）与 DEATH_* 两列组合。
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1826 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176'
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '1095 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1826 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS SURV_5Y_FLAG,
-- 5年生存标志
CASE
-- 【2026-11-16】区间化 + 补下界：窗口 = 术后 0 ~ 30 天，死亡词表补「病故/去世」。
-- 【2026-11-17 修复 S1-3】原判据是「窗口内存在一条不含死亡词的随访」即判存活，两处硬伤：
--   ① 零随访（失访人群主体）被判成"未生存"，等于把随访率当生存率在报；
--   ② 同一窗口内一条写"死亡"、一条写"复查正常"⇒ DEATH_* 与 SURV_* 同时为"是"。
-- 现改为「死亡优先」两段式：
--   ① 术后至窗口末观察到死亡表述 → 98176（死亡判否，与 DEATH_* 互斥）。
--      死亡的下界取 PROCEDURE_AT 而非本窗口下界，这样更早窗口内的死亡会顺延到后续所有窗口
--      （30 天死亡的患者，6M/1Y 也不会被判成存活）；
--   ② 窗口内有随访、且截至窗口末未见死亡 → 98175（确认存活）；
--   ③ 零随访 → 98176（缺数据判否；本表 FLAG 只允许 98175/98176，不设「未知」值）。
-- ③ 与 ① 在数据层仍可区分：看 FUP_30D_WIN_FLAG（98176 = 窗口内无随访）与 DEATH_* 两列组合。
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '30 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176'
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '30 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS SURV_30D_FLAG
-- SURV_30D_FLAG
FROM tmp.tmp_tum_ablat_qctag_followup_02_fu F
GROUP BY
F.ENCOUNTER_ID,
F.HOSP_SCOPE_SOID,
F.SYS_SOID
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_followup_04_fu;
CREATE INDEX idx_tmp_tum_ablat_qctag_followup_04_fu ON tmp.tmp_tum_ablat_qctag_followup_04_fu
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 99 结果集: 合并基础信息、随访窗口与局部控制
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_99_final;
CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_99_final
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
PROCEDURE_ID varchar(64),
PROCEDURE_AT timestamp,
FOLLOWUP_AT timestamp,
FOLLOWUP_ID varchar(128),
FOLLOWUP_SOURCE varchar(64),
FOLLOWUP_WIN_NO varchar(16),
FOLLOWUP_WIN_NAME varchar(32),
FOLLOWUP_STATUS_NO varchar(64),
FOLLOWUP_STATUS_NAME varchar(128),
ENH_IMG_RES_CODE varchar(64),
ENH_IMG_RES_NO varchar(64),
ENH_IMG_RES_NAME varchar(128),
ABLT_FUP_REC_FLAG varchar(8),
ABLT_LOC_CTRL_FLAG varchar(8),
FUP_30D_WIN_FLAG varchar(8),
DEATH_30D_FLAG varchar(8),
FUP_6M_WIN_FLAG varchar(8),
SURV_6M_FLAG varchar(8),
FUP_1Y_WIN_FLAG varchar(8),
SURV_1Y_FLAG varchar(8),
FUP_2Y_WIN_FLAG varchar(8),
SURV_2Y_FLAG varchar(8),
FUP_3Y_WIN_FLAG varchar(8),
SURV_3Y_FLAG varchar(8),
FUP_5Y_WIN_FLAG varchar(8),
SURV_5Y_FLAG varchar(8),
EFFECT_FOLLOW_FLAG varchar(8),
LOST_FOLLOW_FLAG varchar(8),
DEATH_AT timestamp,
UPLOAD_FLAG varchar(8),
UPLOAD_RECV_ORG varchar(128),
UPLOAD_AT timestamp,
UPLOAD_RPT_ID varchar(64),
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
INSERT INTO tmp.tmp_tum_ablat_qctag_followup_99_final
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
PROCEDURE_ID,
PROCEDURE_AT,
FOLLOWUP_AT,
FOLLOWUP_ID,
FOLLOWUP_SOURCE,
FOLLOWUP_WIN_NO,
FOLLOWUP_WIN_NAME,
FOLLOWUP_STATUS_NO,
FOLLOWUP_STATUS_NAME,
ENH_IMG_RES_CODE,
ENH_IMG_RES_NO,
ENH_IMG_RES_NAME,
ABLT_FUP_REC_FLAG,
ABLT_LOC_CTRL_FLAG,
FUP_30D_WIN_FLAG,
DEATH_30D_FLAG,
FUP_6M_WIN_FLAG,
SURV_6M_FLAG,
FUP_1Y_WIN_FLAG,
SURV_1Y_FLAG,
FUP_2Y_WIN_FLAG,
SURV_2Y_FLAG,
FUP_3Y_WIN_FLAG,
SURV_3Y_FLAG,
FUP_5Y_WIN_FLAG,
SURV_5Y_FLAG,
EFFECT_FOLLOW_FLAG,
LOST_FOLLOW_FLAG,
DEATH_AT,
UPLOAD_FLAG,
UPLOAD_RECV_ORG,
UPLOAD_AT,
UPLOAD_RPT_ID,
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
B.PROCEDURE_ID AS PROCEDURE_ID,
-- 治疗/手术记录ID
B.PROCEDURE_AT AS PROCEDURE_AT,
-- 治疗/手术时间
F.FOLLOWUP_AT AS FOLLOWUP_AT,
-- 随访时间
F.FOLLOWUP_ID AS FOLLOWUP_ID,
-- 随访记录ID
'ODS_SF' AS FOLLOWUP_SOURCE,
-- 随访来源
F.FOLLOWUP_WIN_NO AS FOLLOWUP_WIN_NO,
-- 随访窗口编号
F.FOLLOWUP_WIN_NAME AS FOLLOWUP_WIN_NAME,
-- 随访窗口名称
F.FOLLOWUP_STATUS_NO AS FOLLOWUP_STATUS_NO,
-- 随访状态编号
fu_status_vs.value_desc AS FOLLOWUP_STATUS_NAME,
-- 随访状态名称
NULL::VARCHAR(64) AS ENH_IMG_RES_CODE,
-- 增强影像结果代码
NULL::VARCHAR(64) AS ENH_IMG_RES_NO,
-- 增强影像结果编号
NULL::VARCHAR(128) AS ENH_IMG_RES_NAME,
-- 增强影像结果名称
-- 【2026-11-17 修复 N1】04_fu 是 
LEFT JOIN：患者若一条随访计划都没有（或计划全部被 12.4 的
-- 过滤剔除），02_fu/04_fu 无行 ⇒ 原写法直接透传 F.xxx，这 14 个 flag 会整片写成 NULL。
-- 后果：① 违背本表声明的「缺数据判否（98176）」；② 下游用 FLAG <> '98175' 统计「无随访」时，
-- NULL 行被静默排除、分母偏小；③ 与 TRT_RPT 的做法相反（那里每个 flag 都有 COALESCE(...,
    '98176')）。
-- DEATH_AT 是时间列，不兜常量，仍保留 NULL（「没有死亡时间」用 NULL 表达才是对的）。
COALESCE(F.ABLT_FUP_REC_FLAG,
     '98176') AS ABLT_FUP_REC_FLAG,
-- 消融随访记录标志
COALESCE(E.ABLT_LOC_CTRL_FLAG,
     '98176') AS ABLT_LOC_CTRL_FLAG,
-- 局部病灶有效控制标志
COALESCE(F.FUP_30D_WIN_FLAG,
     '98176') AS FUP_30D_WIN_FLAG,
-- 30天随访窗口标志
COALESCE(F.DEATH_30D_FLAG,
     '98176') AS DEATH_30D_FLAG,
-- 30天内死亡标志
COALESCE(F.FUP_6M_WIN_FLAG,
     '98176') AS FUP_6M_WIN_FLAG,
-- 6个月随访窗口标志
COALESCE(F.SURV_6M_FLAG,
     '98176') AS SURV_6M_FLAG,
-- 6个月生存标志
COALESCE(F.FUP_1Y_WIN_FLAG,
     '98176') AS FUP_1Y_WIN_FLAG,
-- 1年随访窗口标志
COALESCE(F.SURV_1Y_FLAG,
     '98176') AS SURV_1Y_FLAG,
-- 1年生存标志
COALESCE(F.FUP_2Y_WIN_FLAG,
     '98176') AS FUP_2Y_WIN_FLAG,
-- 2年随访窗口标志
COALESCE(F.SURV_2Y_FLAG,
     '98176') AS SURV_2Y_FLAG,
-- 2年生存标志
COALESCE(F.FUP_3Y_WIN_FLAG,
     '98176') AS FUP_3Y_WIN_FLAG,
-- 3年随访窗口标志
COALESCE(F.SURV_3Y_FLAG,
     '98176') AS SURV_3Y_FLAG,
-- 3年生存标志
COALESCE(F.FUP_5Y_WIN_FLAG,
     '98176') AS FUP_5Y_WIN_FLAG,
-- 5年随访窗口标志
COALESCE(F.SURV_5Y_FLAG,
     '98176') AS SURV_5Y_FLAG,
-- 5年生存标志
CASE
WHEN COALESCE(E.ABLT_LOC_CTRL_FLAG,
     '98176') = '98175' 
THEN '98175'
ELSE '98176'
END AS EFFECT_FOLLOW_FLAG,
-- 有效随访标志
COALESCE(F.LOST_FOLLOW_FLAG,
     '98176') AS LOST_FOLLOW_FLAG,
-- 失访标志
F.DEATH_AT AS DEATH_AT,
-- 死亡时间
'98176' AS UPLOAD_FLAG,
-- 上报标志
NULL::VARCHAR(128) AS UPLOAD_RECV_ORG,
-- 上报接收机构
NULL::TIMESTAMP AS UPLOAD_AT,
-- 上报时间
NULL::VARCHAR(128) AS UPLOAD_RPT_ID,
-- 上报报告ID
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
FROM tmp.tmp_tum_ablat_qctag_followup_01_base B
LEFT JOIN tmp.tmp_tum_ablat_qctag_followup_04_fu F
ON B.ENCOUNTER_ID = F.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = F.HOSP_SCOPE_SOID
AND B.SYS_SOID = F.SYS_SOID
LEFT JOIN tmp.tmp_tum_ablat_qctag_followup_03_locctrl E
ON B.ENCOUNTER_ID = E.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = E.HOSP_SCOPE_SOID
AND B.SYS_SOID = E.SYS_SOID
LEFT JOIN public.value_set fu_status_vs
ON CAST(F.FOLLOWUP_STATUS_NO AS VARCHAR) = fu_status_vs.value_id
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_followup_99_final;
CREATE INDEX idx_tmp_tum_ablat_qctag_followup_99_final ON tmp.tmp_tum_ablat_qctag_followup_99_final
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- 目标表写入: 按主键删除已存在的同键记录，再整批插入
DELETE 
FROM public.TUM_ABLAT_QCTAG_FOLLOWUP t
USING tmp.tmp_tum_ablat_qctag_followup_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND     t.SYS_SOID = f.SYS_SOID
AND     t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.TUM_ABLAT_QCTAG_FOLLOWUP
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
PROCEDURE_ID,
PROCEDURE_AT,
FOLLOWUP_AT,
FOLLOWUP_ID,
FOLLOWUP_SOURCE,
FOLLOWUP_WIN_NO,
FOLLOWUP_WIN_NAME,
FOLLOWUP_STATUS_NO,
FOLLOWUP_STATUS_NAME,
ENH_IMG_RES_CODE,
ENH_IMG_RES_NO,
ENH_IMG_RES_NAME,
ABLT_FUP_REC_FLAG,
ABLT_LOC_CTRL_FLAG,
FUP_30D_WIN_FLAG,
DEATH_30D_FLAG,
FUP_6M_WIN_FLAG,
SURV_6M_FLAG,
FUP_1Y_WIN_FLAG,
SURV_1Y_FLAG,
FUP_2Y_WIN_FLAG,
SURV_2Y_FLAG,
FUP_3Y_WIN_FLAG,
SURV_3Y_FLAG,
FUP_5Y_WIN_FLAG,
SURV_5Y_FLAG,
EFFECT_FOLLOW_FLAG,
LOST_FOLLOW_FLAG,
DEATH_AT,
UPLOAD_FLAG,
UPLOAD_RECV_ORG,
UPLOAD_AT,
UPLOAD_RPT_ID,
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
f.PROCEDURE_ID,
f.PROCEDURE_AT,
f.FOLLOWUP_AT,
f.FOLLOWUP_ID,
f.FOLLOWUP_SOURCE,
f.FOLLOWUP_WIN_NO,
f.FOLLOWUP_WIN_NAME,
f.FOLLOWUP_STATUS_NO,
f.FOLLOWUP_STATUS_NAME,
f.ENH_IMG_RES_CODE,
f.ENH_IMG_RES_NO,
f.ENH_IMG_RES_NAME,
f.ABLT_FUP_REC_FLAG,
f.ABLT_LOC_CTRL_FLAG,
f.FUP_30D_WIN_FLAG,
f.DEATH_30D_FLAG,
f.FUP_6M_WIN_FLAG,
f.SURV_6M_FLAG,
f.FUP_1Y_WIN_FLAG,
f.SURV_1Y_FLAG,
f.FUP_2Y_WIN_FLAG,
f.SURV_2Y_FLAG,
f.FUP_3Y_WIN_FLAG,
f.SURV_3Y_FLAG,
f.FUP_5Y_WIN_FLAG,
f.SURV_5Y_FLAG,
f.EFFECT_FOLLOW_FLAG,
f.LOST_FOLLOW_FLAG,
f.DEATH_AT,
f.UPLOAD_FLAG,
f.UPLOAD_RECV_ORG,
f.UPLOAD_AT,
f.UPLOAD_RPT_ID,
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
FROM tmp.tmp_tum_ablat_qctag_followup_99_final f
;
```

