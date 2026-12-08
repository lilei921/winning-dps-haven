# 作业: 放射性粒子植入治疗技术_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job503459852451309570 - RAD_IMPL_QCTAG_FOLLOWUP_60)

目标表：PUBLIC.RAD_IMPL_QCTAG_FOLLOWUP


```sql
-- 修订版（2026-11-10）：在修订草稿基础上完成随访类指标 5/6/7/8 的口径改造，仍未实库编译与跑数验收。
-- 主要修订：随访结果按"同一条已执行计划随访记录"取值，不再分别 MAX 拼行；
-- 无随访计划病例改由治疗+就诊表驱动 
LEFT JOIN 输出；RECIST 文本代理收紧字段与正则；
-- 生存/随访窗口按节点区间直分（2026-11-11 决议：2月=(0,
    60]、6月=(60,
    180]、1年=(180,
    365]天，不设容差）；
-- 指标7 患者随访率/失访（2026-11-11 决议）：严格按指南随访国际标准节点网格——半年内每2个月1次、
--          半年至2年每3个月1次、2年至5年每半年1次、5年后每年1次，任一到期节点窗缺访即失访；
-- 分母口径：随访率/有效率/生存率分母剔除已确认死亡（DEATH_AT 非空）病例（2026-11-11 决议）。
-- 死亡=患者级任何住院出院转归死亡＋随访文本兜底（2026-11-11 决议B）。
-- 已知局限：RECIST 仍为文本代理（词表已扩、证据源已扩至医技/影像/病历）；院外死亡无登记结构化源，由随访结案/备注文本近似（见表格补充说明）。
-- ============================================================
-- RAD_IMPL_QCTAG_FOLLOWUP 抽取脚本
-- 专业: 放射性粒子植入技术
-- 目标表: public.RAD_IMPL_QCTAG_FOLLOWUP (放射性粒子技术_植入随访报告)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 
UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- FIELD_GAPS: RECIST text proxy,
     UPLOAD_* no ODS；
--             失访=任一成熟观察窗内无已执行随访（2026-11-11 决议A）
--             死亡=患者级任何住院出院转归死亡＋随访文本兜底（2026-11-11 决议B）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_followup_main;
CREATE TABLE tmp.tmp_rad_impl_qctag_followup_main
(
ENCOUNTER_ID varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_rad_impl_qctag_followup_main
(
ENCOUNTER_ID,
source_encounter_id,
source_hospital_soid,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
NULL::numeric AS encounter_type_code,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS modified_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag
FROM ods_wn_sm.th_busi_operation_info op
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = ie.biz_role_id
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(pp.lake_del_flag,
     0) = 0 
AND COALESCE(pp.is_delete,
     0) = 0 
AND org.id IS NOT NULL 
AND pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = ie.biz_role_id
INNER JOIN ods_sf.p_visit_record vr ON pp.plan_patient_code = vr.biz_code
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(pp.lake_del_flag,
     0) = 0 
AND COALESCE(pp.is_delete,
     0) = 0 
AND COALESCE(vr.lake_del_flag,
     0) = 0 
AND COALESCE(vr.is_delete,
     0) = 0 
AND org.id IS NOT NULL 
AND vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = ie.biz_role_id
INNER JOIN ods_sf.p_specialized_plan sp ON pp.plan_code = sp.plan_code
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(pp.lake_del_flag,
     0) = 0 
AND COALESCE(pp.is_delete,
     0) = 0 
AND COALESCE(sp.lake_del_flag,
     0) = 0 
AND COALESCE(sp.is_delete,
     0) = 0 
AND org.id IS NOT NULL 
AND sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_rad_impl_qctag_followup_main_key
ON tmp.tmp_rad_impl_qctag_followup_main
(
ENCOUNTER_ID,
source_encounter_id,
source_hospital_soid,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
);
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_followup_01_proc;
CREATE TABLE tmp.tmp_rad_impl_qctag_followup_01_proc
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
PROCEDURE_ID varchar(64),
     PROCEDURE_AT timestamp,
     BSEED_TREAT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rad_impl_qctag_followup_01_proc
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
CAST(COALESCE(surg.clibasic_surg_enc_info_id,
     oi.cli_order_item_id) AS VARCHAR),
COALESCE(surg.surgery_start_at,
     o.start_at)
,
CASE 
WHEN (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(粒子|brachy|92[.]?27)'
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(粒子|brachy|近距离|放射性粒子)'
OR REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') ~ '^9227'
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     ''),
     '.',
     '') ~ '^9227') 
THEN '98175' 
ELSE '98176' 
END
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
NULL::numeric AS encounter_type_code,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS modified_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag
FROM ods_wn_sm.th_busi_operation_info op
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (surg.clibasic_surg_enc_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(粒子|brachy|92[.]?27)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(粒子|brachy|近距离|放射性|植入)' 
OR REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') ~ '^9227' 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     ''),
     '.',
     '') ~ '^9227')
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
     COALESCE(surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
;
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_followup_01_fu;
CREATE TABLE tmp.tmp_rad_impl_qctag_followup_01_fu
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
FOLLOWUP_AT timestamp,
     FOLLOWUP_ID varchar(128),
     FOLLOWUP_STATUS_NO varchar(64),
FOLLOWUP_STATUS_NAME varchar(128),
     RECIST_RESULT_NO varchar(64),
FUP_30D_WIN_FLAG varchar(8),
     DEATH_30D_FLAG varchar(8),
     FUP_DONE_FLAG varchar(8),
FUP_2M_WIN_FLAG varchar(8),
     SURV_2M_FLAG varchar(8),
     FUP_6M_WIN_FLAG varchar(8),
SURV_6M_FLAG varchar(8),
     FUP_1Y_WIN_FLAG varchar(8),
     SURV_1Y_FLAG varchar(8),
BSEED_EFF_FLAG varchar(8),
     LOST_FOLLOW_FLAG varchar(8),
     DEATH_AT timestamp
);
-- 01_fu 随访结果归集（2026-11-10 改版）：
--   1) FOLLOWUP_AT/ID/状态/疗效取自最近一条已执行计划随访记录（fu_latest），不再对四个字段分别 MAX 拼行（R01/P2）；
--   2) 驱动表改为 01_proc×就诊表 
LEFT JOIN 随访记录，无随访计划的病例同样输出行，窗口标志照常判定（P5）；
--   3) 生存窗口按期次对齐：窗内须有已执行的计划随访记录（P6/P12）；
--   4) RECIST 疗效判定（2026-11-11 决议C）：词表扩充（口语表述+否定排除，中文去 \m 词边界依赖）；
--      证据源扩充——随访记录之外增加医技报告/影像检查报告/住院病历全文（术后30~365天窗，含门诊复诊），
--      就诊级疗效=随访记录与文书证据的并集；门诊病历关联键待摸底暂不接入（局限）；
--   5) 死亡=患者级任何住院出院转归死亡（最早一次死亡出院时间，修复再入院死亡漏计）
--      ＋随访文本兜底（结案原因/异常处理意见/备注命中死亡词、不限执行状态，2026-11-11 决议B）。
INSERT INTO tmp.tmp_rad_impl_qctag_followup_01_fu
WITH fu_rec AS (
-- 记录级：每条已执行的计划随访记录一行，日期、编码、状态、疗效取自同一条记录
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
p.PROCEDURE_AT,
COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP) AS FU_AT,
COALESCE(vr.record_code,
     pp.plan_patient_code) AS FOLLOWUP_ID,
COALESCE(vr.exec_status,
     pp.exec_status) AS EXEC_ST,
x.t AS RECIST_TXT,
-- 2026-11-11 决议C 扩词表：中文术语不再依赖 \m 词边界（DB locale 依赖，纯中文相邻汉字会漏匹配），
-- 口语表述扩充（完全消融/病灶消失/病灶缩小/控制良好等）；否定表述排除（「未见进展」不再误判 PD）；
-- SD 由宽泛的「稳定」收紧为疾病/病情/病灶/肿瘤稳定，避免「生命体征稳定」误命中。
CASE
WHEN x.t ~ '完全缓解|完全反应|完全消融|病灶消失|肿瘤消失|\mcr\M'
AND x.t !~ '(未|无|没有)见?(完全缓解|完全消融|病灶消失|肿瘤消失)' 
THEN 'CR'
WHEN x.t ~ '部分缓解|部分反应|病灶缩小|肿瘤缩小|较前缩小|\mpr\M'
AND x.t !~ '(未|无|没有)见?(部分缓解|病灶缩小|肿瘤缩小)' 
THEN 'PR'
WHEN x.t ~ '疾病稳定|病情稳定|病灶稳定|肿瘤稳定|控制良好|控制尚可|\msd\M'
AND x.t !~ '(未|无|没有)见?(疾病稳定|病情稳定|病灶稳定|肿瘤稳定)' 
THEN 'SD'
WHEN x.t ~ '进展|\mpd\M'
AND x.t !~ '(未|无|没有)见?进展' 
THEN 'PD'
END AS RECIST
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p
ON m.ENCOUNTER_ID = p.ENCOUNTER_ID
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
CROSS 
JOIN LATERAL (
SELECT LOWER(COALESCE(vr.remark,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' '
|| COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.remark,
     '')) AS t
) x
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0 
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0          -- 非暂存
AND COALESCE(vr.exec_status,
     pp.exec_status) = 1   -- 已执行（记录表优先，计划表兜底）
AND COALESCE(vr.biz_type,
     1) = 1                   -- 计划随访（记录表 biz_type，仅记录表有）
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP) IS NOT NULL
AND (vr.id IS NULL 
OR (COALESCE(vr.lake_del_flag,
     0) = 0 
AND COALESCE(vr.is_delete,
     0) = 0))
AND (sp.id IS NULL 
OR (COALESCE(sp.lake_del_flag,
     0) = 0 
AND COALESCE(sp.is_delete,
     0) = 0))
),
fu_latest AS (
-- 就诊级：取最近一条已执行随访记录，日期/编码/状态/疗效同源输出（R01 复核标准）
SELECT DISTINCT ON (ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID)
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
     FU_AT,
     FOLLOWUP_ID,
     EXEC_ST,
     RECIST
FROM fu_rec
ORDER BY ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
     FU_AT DESC NULLS LAST,
     FOLLOWUP_ID DESC
),
fu_agg AS (
-- 就诊级：各随访窗口内是否有已执行记录、疗效是否达到 CR/PR/SD（RECIST 有效）
-- 窗口按节点区间直分（2026-11-11 决议）：2月=(0,
    60]、6月=(60,
    180]、1年=(180,
    365]天，不设容差
SELECT
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
bool_or(FU_AT >= PROCEDURE_AT 
AND FU_AT <= PROCEDURE_AT + INTERVAL '30 days') AS FU_IN_30D,
bool_or(FU_AT > PROCEDURE_AT 
AND FU_AT <= PROCEDURE_AT + INTERVAL '60 days') AS FU_IN_2M,
bool_or(FU_AT > PROCEDURE_AT + INTERVAL '60 days' 
AND FU_AT <= PROCEDURE_AT + INTERVAL '180 days') AS FU_IN_6M,
bool_or(FU_AT > PROCEDURE_AT + INTERVAL '180 days' 
AND FU_AT <= PROCEDURE_AT + INTERVAL '365 days') AS FU_IN_1Y,
bool_or(RECIST IN ('CR',
     'PR',
     'SD')) AS EFF_ANY
FROM fu_rec
GROUP BY ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID
),
eff_src AS (
-- 疗效文本证据扩源（2026-11-11 决议C）：除随访记录外，增加三类结构化文书全文——
--   ①医技报告 medtech_report（conclusion/evaluation_content/病理诊断描述，含门诊复诊）；
--   ②影像检查报告 exam_task→exam_report（所见/结论全文，RECIST 金标准来源，含门诊复诊）；
--   ③住院病历 inpatient_emr_record→inpatient_emr_content（病历全文，本次及后续住院）。
-- 时间窗限定术后 30~365 天：排除手术记录等本次住院即刻文书（「消融满意」≠疗效评价），
-- 上界对齐 1 年随访窗，避免多年后其他病史文本误命中。门诊病历（emr_record_content）
-- 与就诊表的关联键待摸底，本轮不接入，列为局限。
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
p.PROCEDURE_AT,
LOWER(COALESCE(mr.conclusion,
     '') || ' ' || COALESCE(mr.evaluation_content,
     '') || ' '
|| COALESCE(mr.pathology_diagnosis_desc,
     '') || ' ' || COALESCE(mr.iscn_desc,
     '')) AS t
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p
ON m.ENCOUNTER_ID = p.ENCOUNTER_ID
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie2
ON ie2.biz_role_id = ie.biz_role_id
AND ie2.hospital_soid = ie.hospital_soid
AND COALESCE(ie2.lake_del_flag,
     0) = 0
AND ie2.discharged_from_hospital_at >= p.PROCEDURE_AT + INTERVAL '30 days'
AND ie2.discharged_from_hospital_at <= p.PROCEDURE_AT + INTERVAL '365 days'
INNER JOIN ods_win60.medtech_report mr
ON mr.encounter_id = ie2.encounter_id
AND mr.hospital_soid = ie2.hospital_soid
AND COALESCE(mr.is_del,
     0) = 0
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
     p.PROCEDURE_AT,
LOWER(COALESCE(mr.conclusion,
     '') || ' ' || COALESCE(mr.evaluation_content,
     '') || ' '
|| COALESCE(mr.pathology_diagnosis_desc,
     '') || ' ' || COALESCE(mr.iscn_desc,
     '')) AS t
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p
ON m.ENCOUNTER_ID = p.ENCOUNTER_ID
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.outpatient_encounter oe2
ON oe2.biz_role_id = ie.biz_role_id
AND oe2.hospital_soid = ie.hospital_soid
AND COALESCE(oe2.lake_del_flag,
     0) = 0
AND oe2.visited_at >= p.PROCEDURE_AT + INTERVAL '30 days'
AND oe2.visited_at <= p.PROCEDURE_AT + INTERVAL '365 days'
INNER JOIN ods_win60.medtech_report mr
ON mr.encounter_id = oe2.encounter_id
AND mr.hospital_soid = oe2.hospital_soid
AND COALESCE(mr.is_del,
     0) = 0
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
     p.PROCEDURE_AT,
LOWER(COALESCE(er.EXAM_RESULT,
     '') || ' ' || COALESCE(er.EXAM_FINDINGS,
     '')) AS t
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p
ON m.ENCOUNTER_ID = p.ENCOUNTER_ID
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie2
ON ie2.biz_role_id = ie.biz_role_id
AND ie2.hospital_soid = ie.hospital_soid
AND COALESCE(ie2.lake_del_flag,
     0) = 0
AND ie2.discharged_from_hospital_at >= p.PROCEDURE_AT + INTERVAL '30 days'
AND ie2.discharged_from_hospital_at <= p.PROCEDURE_AT + INTERVAL '365 days'
/*    
INNER JOIN ods_wn_ris.exam_task et2
ON et2.exam_encounter_id = ie2.encounter_id
AND et2.hospital_soid = ie2.hospital_soid
AND COALESCE(et2.is_del,
     0) = 0 
AND COALESCE(et2.lake_del_flag,
     0) = 0 */
INNER JOIN public.MEDTECH_RIS_REPORT_RESULT er
ON er.ENCOUNTER_ID = m.ENCOUNTER_ID
AND er.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND er.SYS_SOID = m.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
     p.PROCEDURE_AT,
LOWER(COALESCE(er.EXAM_RESULT,
     '') || ' ' || COALESCE(er.EXAM_FINDINGS,
     '')) AS t
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p
ON m.ENCOUNTER_ID = p.ENCOUNTER_ID
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.outpatient_encounter oe2
ON oe2.biz_role_id = ie.biz_role_id
AND oe2.hospital_soid = ie.hospital_soid
AND COALESCE(oe2.lake_del_flag,
     0) = 0
AND oe2.visited_at >= p.PROCEDURE_AT + INTERVAL '30 days'
AND oe2.visited_at <= p.PROCEDURE_AT + INTERVAL '365 days'
/*   
INNER JOIN ods_wn_ris.exam_task et2
ON et2.exam_encounter_id = oe2.encounter_id
AND et2.hospital_soid = oe2.hospital_soid
AND COALESCE(et2.is_del,
     0) = 0 
AND COALESCE(et2.lake_del_flag,
     0) = 0 */
INNER JOIN public.MEDTECH_RIS_REPORT_RESULT er
ON er.ENCOUNTER_ID = m.ENCOUNTER_ID
AND er.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND er.SYS_SOID = m.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
     p.PROCEDURE_AT,
LOWER(COALESCE(ic.inp_emr_content_plain_text,
     '')) AS t
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p
ON m.ENCOUNTER_ID = p.ENCOUNTER_ID
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie2
ON ie2.biz_role_id = ie.biz_role_id
AND ie2.hospital_soid = ie.hospital_soid
AND COALESCE(ie2.lake_del_flag,
     0) = 0
AND ie2.discharged_from_hospital_at >= p.PROCEDURE_AT + INTERVAL '30 days'
AND ie2.discharged_from_hospital_at <= p.PROCEDURE_AT + INTERVAL '365 days'
INNER JOIN ods_win60.inpatient_emr_record imr
ON imr.encounter_id = ie2.encounter_id
AND imr.hospital_soid = ie2.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ic
ON ic.inp_emr_record_id = imr.inp_emr_record_id
AND ic.hospital_soid = imr.hospital_soid
AND ic.modified_at >= p.PROCEDURE_AT + INTERVAL '30 days'
AND ic.modified_at <= p.PROCEDURE_AT + INTERVAL '365 days'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
),
eff_txt AS (
-- 疗效文本证据分类：与 fu_rec 同一套 RECIST 词表（2026-11-11 决议C）
SELECT
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
CASE
WHEN t ~ '完全缓解|完全反应|完全消融|病灶消失|肿瘤消失|\mcr\M'
AND t !~ '(未|无|没有)见?(完全缓解|完全消融|病灶消失|肿瘤消失)' 
THEN 'CR'
WHEN t ~ '部分缓解|部分反应|病灶缩小|肿瘤缩小|较前缩小|\mpr\M'
AND t !~ '(未|无|没有)见?(部分缓解|病灶缩小|肿瘤缩小)' 
THEN 'PR'
WHEN t ~ '疾病稳定|病情稳定|病灶稳定|肿瘤稳定|控制良好|控制尚可|\msd\M'
AND t !~ '(未|无|没有)见?(疾病稳定|病情稳定|病灶稳定|肿瘤稳定)' 
THEN 'SD'
WHEN t ~ '进展|\mpd\M'
AND t !~ '(未|无|没有)见?进展' 
THEN 'PD'
END AS RECIST
FROM eff_src
WHERE t IS NOT NULL 
AND t <> ''
),
eff_agg AS (
-- 就诊级：任一文书证据疗效达 CR/PR/SD（与随访记录 EFF_ANY 并集）
SELECT
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
bool_or(RECIST IN ('CR',
     'PR',
     'SD')) AS EFF_TXT_ANY
FROM eff_txt
WHERE RECIST IS NOT NULL
GROUP BY ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID
),
fu_death_txt AS (
-- 随访文本死亡兜底（2026-11-11 决议B）：结案原因/异常处理意见/计划备注/随访记录备注命中死亡词。
-- 不限执行状态——死亡结案的记录 exec_status=3 已结案，若沿用 fu_rec 的已执行过滤会漏掉。
-- DEATH_AT 用结案时间/随访时间近似（无死亡登记结构化源）。
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
COALESCE(pp.close_time::TIMESTAMP,
     vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP) AS TXT_DEATH_AT
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p
ON m.ENCOUNTER_ID = p.ENCOUNTER_ID
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
CROSS 
JOIN LATERAL (
SELECT LOWER(COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' '
|| COALESCE(pp.remark,
     '') || ' ' || COALESCE(vr.remark,
     '')) AS t
) x
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0 
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND (vr.id IS NULL 
OR (COALESCE(vr.lake_del_flag,
     0) = 0 
AND COALESCE(vr.is_delete,
     0) = 0))
AND x.t ~ '(死亡|去世|病故|身亡|离世)'
AND x.t !~ '(未|无|没有)死?亡|死亡风险|死亡例'
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
     TXT_DEATH_AT NULLS LAST
),
pat_death AS (
-- 患者级院内死亡（2026-11-11 决议B 的 A 部分）：同患者任意一次住院出院转归=死亡均计入，
-- 取最早一次死亡出院时间，修复「再入院院内死亡漏计」漏洞。
SELECT ie.biz_role_id,
     ie.hospital_soid,
MIN(ie.discharged_from_hospital_at) AS HOSP_DEATH_AT
FROM ods_win60.inpatient_encounter ie
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND ie.discharge_outcome_code IN (136571) -- (136571,
     64594) 改为 (136571) by 20261130
AND ie.discharged_from_hospital_at IS NOT NULL
GROUP BY ie.biz_role_id,
     ie.hospital_soid
),
drv AS (
-- 驱动行：治疗+就诊，一次输出一行（无随访计划也保留，P5）
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
     m.source_encounter_id,
     m.source_hospital_soid
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p
ON m.ENCOUNTER_ID = p.ENCOUNTER_ID
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
AND m.SYS_SOID = p.SYS_SOID
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
),
fu_node_grid AS (
-- 指标7 随访节点网格（2026-11-11 决议，严格按指南随访国际标准）：治疗后半年内每2个月1次
-- （节点 2/4/6 月）、半年至2年每3个月1次（9/12/15/18/21/24 月）、2年至5年每半年1次
-- （30/36/42/48/54/60 月）、5年后每年1次（72 月起，无终点，按 +365 天外推 50 年覆盖任意统计时点）。
-- 节点天数换算：2/4/6/9 月=60/120/180/270 天、12 月=365 天，其后每3个月+91 天（24 月=730）、
-- 每半年+183 天（60 月=1828）、每年+365 天。
SELECT unnest(ARRAY[60,
     120,
     180,
     270,
     365,
     456,
     547,
     638,
     730,
     913,
     1096,
     1279,
     1462,
     1645,
     1828]) AS node_day
UNION ALL
SELECT 1828 + 365 * ks.k 
FROM generate_series(1,
     50) AS ks(k)
),
fu_node_win AS (
-- 节点区间直分：每个节点的随访窗=(上一节点日,
     本节点日]，首窗=(0,
     60]
SELECT node_day,
COALESCE(LAG(node_day) OVER (
ORDER BY node_day),
     0) AS prev_day
FROM fu_node_grid
),
fu_lost AS (
-- 失访（2026-11-11 指标7 决议，严格按指南随访国际标准）：逐节点窗判定——
-- 节点窗已到期（治疗时点+节点日 ≤ 运行时点）且窗内无任何已执行计划随访，且窗内未死亡
-- （死亡=患者级院内死亡∪随访文本兜底；窗内死亡归死亡、不归失访）→ 该窗缺访；
-- 任一窗缺访即失访（LOST_ANY=true）。随访率=无失访治疗数/进入随访考核期且未死亡治疗数。
SELECT
b.ENCOUNTER_ID,
     b.HOSP_SCOPE_SOID,
     b.SYS_SOID,
bool_or(
b.PROCEDURE_AT + w.node_day * INTERVAL '1 day' <= clock_timestamp()
AND (b.DEATH_AT IS NULL 
OR b.DEATH_AT > b.PROCEDURE_AT + w.node_day * INTERVAL '1 day')
AND NOT EXISTS (
SELECT 1 
FROM fu_rec r
WHERE r.ENCOUNTER_ID = b.ENCOUNTER_ID
AND r.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
AND r.SYS_SOID = b.SYS_SOID
AND r.FU_AT > b.PROCEDURE_AT + w.prev_day * INTERVAL '1 day'
AND r.FU_AT <= b.PROCEDURE_AT + w.node_day * INTERVAL '1 day'
)
) AS LOST_ANY
FROM (
SELECT d.ENCOUNTER_ID,
     d.HOSP_SCOPE_SOID,
     d.SYS_SOID,
     p.PROCEDURE_AT,
LEAST(pd.HOSP_DEATH_AT,
     fdt.TXT_DEATH_AT) AS DEATH_AT
FROM drv d
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p
ON d.ENCOUNTER_ID = p.ENCOUNTER_ID
AND d.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
AND d.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON d.source_encounter_id = ie.encounter_id
AND d.source_hospital_soid = ie.hospital_soid
LEFT JOIN pat_death pd
ON ie.biz_role_id = pd.biz_role_id
AND ie.hospital_soid = pd.hospital_soid
LEFT JOIN fu_death_txt fdt
ON d.ENCOUNTER_ID = fdt.ENCOUNTER_ID
AND d.HOSP_SCOPE_SOID = fdt.HOSP_SCOPE_SOID
AND d.SYS_SOID = fdt.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
) b
CROSS 
JOIN fu_node_win w
GROUP BY b.ENCOUNTER_ID,
     b.HOSP_SCOPE_SOID,
     b.SYS_SOID
)
SELECT
d.ENCOUNTER_ID,
d.HOSP_SCOPE_SOID,
d.SYS_SOID,
f.FU_AT AS FOLLOWUP_AT,
f.FOLLOWUP_ID AS FOLLOWUP_ID,
CAST(f.EXEC_ST AS VARCHAR) AS FOLLOWUP_STATUS_NO,
CASE f.EXEC_ST
WHEN 0 
THEN '未执行' 
WHEN 1 
THEN '已执行' 
WHEN 2 
THEN '已过期' 
WHEN 3 
THEN '已结案'
END AS FOLLOWUP_STATUS_NAME,
f.RECIST AS RECIST_RESULT_NO,
-- 30 天窗内有随访记录
CASE 
WHEN COALESCE(a.FU_IN_30D,
     false) 
THEN '98175' 
ELSE '98176' 
END AS FUP_30D_WIN_FLAG,
-- 术后 30 天内死亡（2026-11-11 决议B）：患者级任何住院死亡出院转归或随访文本死亡兜底，
-- 死亡时间落在治疗时间 ~ +30 天区间内（保留 R02 下界）
CASE 
WHEN LEAST(pd.HOSP_DEATH_AT,
     fdt.TXT_DEATH_AT) >= p.PROCEDURE_AT
AND LEAST(pd.HOSP_DEATH_AT,
     fdt.TXT_DEATH_AT) <= p.PROCEDURE_AT + INTERVAL '30 days'
THEN '98175' 
ELSE '98176' 
END AS DEATH_30D_FLAG,
-- 随访完成：存在已执行的计划随访记录
CASE 
WHEN f.FU_AT IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS FUP_DONE_FLAG,
CASE 
WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '60 days' 
THEN '98175' 
ELSE '98176' 
END AS FUP_2M_WIN_FLAG,
-- 2 月存活：观察期成熟、未在窗内死亡（患者级死亡+文本兜底）、窗内（0-60 天）有已执行随访
CASE 
WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '60 days'
AND (LEAST(pd.HOSP_DEATH_AT,
     fdt.TXT_DEATH_AT) IS NULL
OR LEAST(pd.HOSP_DEATH_AT,
     fdt.TXT_DEATH_AT) > p.PROCEDURE_AT + INTERVAL '60 days')
AND COALESCE(a.FU_IN_2M,
     false)
THEN '98175' 
ELSE '98176' 
END AS SURV_2M_FLAG,
CASE 
WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '180 days' 
THEN '98175' 
ELSE '98176' 
END AS FUP_6M_WIN_FLAG,
-- 6 月存活：观察期成熟、未在窗内死亡（患者级死亡+文本兜底）、窗内（60-180 天）有已执行随访
CASE 
WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '180 days'
AND (LEAST(pd.HOSP_DEATH_AT,
     fdt.TXT_DEATH_AT) IS NULL
OR LEAST(pd.HOSP_DEATH_AT,
     fdt.TXT_DEATH_AT) > p.PROCEDURE_AT + INTERVAL '180 days')
AND COALESCE(a.FU_IN_6M,
     false)
THEN '98175' 
ELSE '98176' 
END AS SURV_6M_FLAG,
CASE 
WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '365 days' 
THEN '98175' 
ELSE '98176' 
END AS FUP_1Y_WIN_FLAG,
-- 1 年存活：观察期成熟、未在窗内死亡（患者级死亡+文本兜底）、窗内（180-365 天）有已执行随访
CASE 
WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '365 days'
AND (LEAST(pd.HOSP_DEATH_AT,
     fdt.TXT_DEATH_AT) IS NULL
OR LEAST(pd.HOSP_DEATH_AT,
     fdt.TXT_DEATH_AT) > p.PROCEDURE_AT + INTERVAL '365 days')
AND COALESCE(a.FU_IN_1Y,
     false)
THEN '98175' 
ELSE '98176' 
END AS SURV_1Y_FLAG,
-- 治疗有效：随访记录 RECIST 达 CR/PR/SD，或文书证据（医技/影像/病历文本）达 CR/PR/SD（2026-11-11 决议C 并集）
CASE 
WHEN COALESCE(a.EFF_ANY,
     false) 
OR COALESCE(e.EFF_TXT_ANY,
     false)
THEN '98175' 
ELSE '98176' 
END AS BSEED_EFF_FLAG,
-- 失访（2026-11-11 指标7 决议，严格按指南随访国际标准）：按国际标准节点网格逐窗判定
-- （半年内每2月1次/半年至2年每3月1次/2年至5年每半年1次/5年后每年1次），
-- 任一到期节点窗内无已执行计划随访即失访；窗内死亡（患者级+文本兜底，决议B）归死亡、不归失访。
CASE 
WHEN COALESCE(fl.LOST_ANY,
     false) 
THEN '98175' 
ELSE '98176'
END AS LOST_FOLLOW_FLAG,
-- 死亡时间（2026-11-11 决议B）：院内死亡取最早死亡出院时间，随访文本死亡取结案/随访时间，取两者最早
LEAST(pd.HOSP_DEATH_AT,
     fdt.TXT_DEATH_AT) AS DEATH_AT
FROM drv d
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p
ON d.ENCOUNTER_ID = p.ENCOUNTER_ID
AND d.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
AND d.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON d.source_encounter_id = ie.encounter_id
AND d.source_hospital_soid = ie.hospital_soid
LEFT JOIN fu_latest f
ON d.ENCOUNTER_ID = f.ENCOUNTER_ID
AND d.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND d.SYS_SOID = f.SYS_SOID
LEFT JOIN fu_agg a
ON d.ENCOUNTER_ID = a.ENCOUNTER_ID
AND d.HOSP_SCOPE_SOID = a.HOSP_SCOPE_SOID
AND d.SYS_SOID = a.SYS_SOID
LEFT JOIN eff_agg e
ON d.ENCOUNTER_ID = e.ENCOUNTER_ID
AND d.HOSP_SCOPE_SOID = e.HOSP_SCOPE_SOID
AND d.SYS_SOID = e.SYS_SOID
LEFT JOIN pat_death pd
ON ie.biz_role_id = pd.biz_role_id
AND ie.hospital_soid = pd.hospital_soid
LEFT JOIN fu_death_txt fdt
ON d.ENCOUNTER_ID = fdt.ENCOUNTER_ID
AND d.HOSP_SCOPE_SOID = fdt.HOSP_SCOPE_SOID
AND d.SYS_SOID = fdt.SYS_SOID
LEFT JOIN fu_lost fl
ON d.ENCOUNTER_ID = fl.ENCOUNTER_ID
AND d.HOSP_SCOPE_SOID = fl.HOSP_SCOPE_SOID
AND d.SYS_SOID = fl.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
;
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_followup_99_final;
CREATE TABLE tmp.tmp_rad_impl_qctag_followup_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE DATE,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
PROCEDURE_ID varchar(64),
PROCEDURE_AT TIMESTAMP,
FOLLOWUP_AT TIMESTAMP,
FOLLOWUP_ID varchar(128),
FOLLOWUP_SOURCE varchar(64),
FOLLOWUP_STATUS_NO varchar(64),
FOLLOWUP_STATUS_NAME varchar(128),
RECIST_RESULT_NO varchar(64),
BSEED_TREAT_FLAG varchar(8),
BSEED_FUP_WIN_FLAG varchar(8),
BSEED_EFF_FLAG varchar(8),
FUP_30D_WIN_FLAG varchar(8),
DEATH_30D_FLAG varchar(8),
FUP_DONE_FLAG varchar(8),
FUP_2M_WIN_FLAG varchar(8),
SURV_2M_FLAG varchar(8),
FUP_6M_WIN_FLAG varchar(8),
SURV_6M_FLAG varchar(8),
FUP_1Y_WIN_FLAG varchar(8),
SURV_1Y_FLAG varchar(8),
EFFECT_FOLLOW_FLAG varchar(8),
LOST_FOLLOW_FLAG varchar(8),
DEATH_AT TIMESTAMP,
UPLOAD_FLAG varchar(8),
UPLOAD_RECV_ORG varchar(128),
UPLOAD_AT TIMESTAMP,
UPLOAD_RPT_ID varchar(64),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE varchar(32),
IS_SYNC varchar(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT varchar(64),
LOCAL_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_rad_impl_qctag_followup_99_final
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
FOLLOWUP_STATUS_NO,
FOLLOWUP_STATUS_NAME,
RECIST_RESULT_NO,
BSEED_TREAT_FLAG,
BSEED_FUP_WIN_FLAG,
BSEED_EFF_FLAG,
FUP_30D_WIN_FLAG,
DEATH_30D_FLAG,
FUP_DONE_FLAG,
FUP_2M_WIN_FLAG,
SURV_2M_FLAG,
FUP_6M_WIN_FLAG,
SURV_6M_FLAG,
FUP_1Y_WIN_FLAG,
SURV_1Y_FLAG,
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
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
     -- 患者ID
ie.full_name AS FULL_NAME,
     -- 患者姓名
CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
     -- 出生日期
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
     -- 性别代码
gender_vs.value_no AS GENDER_NO,
     -- 性别编号
gender_vs.value_desc AS GENDER_NAME,
     -- 性别名称
p.PROCEDURE_ID AS PROCEDURE_ID,
     -- 治疗操作ID
p.PROCEDURE_AT AS PROCEDURE_AT,
     -- 治疗执行时间
fu.FOLLOWUP_AT AS FOLLOWUP_AT,
     -- FOLLOWUP_AT
fu.FOLLOWUP_ID AS FOLLOWUP_ID,
     -- FOLLOWUP_ID
'FOLLOWUP_MGMT' AS FOLLOWUP_SOURCE,
     -- FOLLOWUP_SOURCE
fu.FOLLOWUP_STATUS_NO AS FOLLOWUP_STATUS_NO,
     -- FOLLOWUP_STATUS_NO
fu.FOLLOWUP_STATUS_NAME AS FOLLOWUP_STATUS_NAME,
     -- FOLLOWUP_STATUS_NAME
fu.RECIST_RESULT_NO AS RECIST_RESULT_NO,
     -- RECIST_RESULT_NO
p.BSEED_TREAT_FLAG AS BSEED_TREAT_FLAG,
     -- 放射性粒子植入治疗标志
fu.FUP_DONE_FLAG AS BSEED_FUP_WIN_FLAG,
     -- BSEED_FUP_WIN_FLAG
fu.BSEED_EFF_FLAG AS BSEED_EFF_FLAG,
     -- BSEED_EFF_FLAG
fu.FUP_30D_WIN_FLAG AS FUP_30D_WIN_FLAG,
     -- FUP_30D_WIN_FLAG
fu.DEATH_30D_FLAG AS DEATH_30D_FLAG,
     -- DEATH_30D_FLAG
fu.FUP_DONE_FLAG AS FUP_DONE_FLAG,
     -- FUP_DONE_FLAG
fu.FUP_2M_WIN_FLAG AS FUP_2M_WIN_FLAG,
     -- FUP_2M_WIN_FLAG
fu.SURV_2M_FLAG AS SURV_2M_FLAG,
     -- SURV_2M_FLAG
fu.FUP_6M_WIN_FLAG AS FUP_6M_WIN_FLAG,
     -- FUP_6M_WIN_FLAG
fu.SURV_6M_FLAG AS SURV_6M_FLAG,
     -- SURV_6M_FLAG
fu.FUP_1Y_WIN_FLAG AS FUP_1Y_WIN_FLAG,
     -- FUP_1Y_WIN_FLAG
fu.SURV_1Y_FLAG AS SURV_1Y_FLAG,
     -- SURV_1Y_FLAG
fu.BSEED_EFF_FLAG AS EFFECT_FOLLOW_FLAG,
     -- EFFECT_FOLLOW_FLAG
fu.LOST_FOLLOW_FLAG AS LOST_FOLLOW_FLAG,
     -- LOST_FOLLOW_FLAG
fu.DEATH_AT AS DEATH_AT,
     -- DEATH_AT
'98176' AS UPLOAD_FLAG,
     -- UPLOAD_FLAG
CAST('未上报' AS VARCHAR) AS UPLOAD_RECV_ORG,
     -- UPLOAD_RECV_ORG
ie.discharged_from_hospital_at AS UPLOAD_AT,
     -- UPLOAD_AT
fu.FOLLOWUP_ID AS UPLOAD_RPT_ID,
     -- UPLOAD_RPT_ID
CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
     -- 当前状态
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
     -- 院区ID
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
     -- 院区编号
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
m.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
m.SYS_SOID AS SYS_SOID,
     -- 系统SOID
CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL,
     -- 删除标志
COALESCE(ie.created_at,
     ie.lake_modified_at) AS CREATED_AT,
     -- 创建时间
COALESCE(fu.FOLLOWUP_AT,
     ie.modified_at,
     ie.lake_modified_at,
     clock_timestamp()) AS MODIFIED_AT,
     -- 修改时间
'ODS' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
     -- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p ON m.ENCOUNTER_ID = p.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID 
AND m.SYS_SOID = p.SYS_SOID
LEFT JOIN tmp.tmp_rad_impl_qctag_followup_01_fu fu ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = fu.HOSP_SCOPE_SOID 
AND m.SYS_SOID = fu.SYS_SOID
LEFT JOIN public.value_set enc_type_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
;
DELETE 
FROM public.RAD_IMPL_QCTAG_FOLLOWUP t
USING tmp.tmp_rad_impl_qctag_followup_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.RAD_IMPL_QCTAG_FOLLOWUP
(
ENCOUNTER_ID,
     -- 就诊ID
ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
PERSON_ID,
     -- 患者ID
FULL_NAME,
     -- 患者姓名
BIRTH_DATE,
     -- 出生日期
GENDER_CODE,
     -- 性别代码
GENDER_NO,
     -- 性别编号
GENDER_NAME,
     -- 性别名称
PROCEDURE_ID,
     -- 治疗操作ID
PROCEDURE_AT,
     -- 治疗执行时间
FOLLOWUP_AT,
     -- FOLLOWUP_AT
FOLLOWUP_ID,
     -- FOLLOWUP_ID
FOLLOWUP_SOURCE,
     -- FOLLOWUP_SOURCE
FOLLOWUP_STATUS_NO,
     -- FOLLOWUP_STATUS_NO
FOLLOWUP_STATUS_NAME,
     -- FOLLOWUP_STATUS_NAME
RECIST_RESULT_NO,
     -- RECIST_RESULT_NO
BSEED_TREAT_FLAG,
     -- 放射性粒子植入治疗标志
BSEED_FUP_WIN_FLAG,
     -- BSEED_FUP_WIN_FLAG
BSEED_EFF_FLAG,
     -- BSEED_EFF_FLAG
FUP_30D_WIN_FLAG,
     -- FUP_30D_WIN_FLAG
DEATH_30D_FLAG,
     -- DEATH_30D_FLAG
FUP_DONE_FLAG,
     -- FUP_DONE_FLAG
FUP_2M_WIN_FLAG,
     -- FUP_2M_WIN_FLAG
SURV_2M_FLAG,
     -- SURV_2M_FLAG
FUP_6M_WIN_FLAG,
     -- FUP_6M_WIN_FLAG
SURV_6M_FLAG,
     -- SURV_6M_FLAG
FUP_1Y_WIN_FLAG,
     -- FUP_1Y_WIN_FLAG
SURV_1Y_FLAG,
     -- SURV_1Y_FLAG
EFFECT_FOLLOW_FLAG,
     -- EFFECT_FOLLOW_FLAG
LOST_FOLLOW_FLAG,
     -- LOST_FOLLOW_FLAG
DEATH_AT,
     -- DEATH_AT
UPLOAD_FLAG,
     -- UPLOAD_FLAG
UPLOAD_RECV_ORG,
     -- UPLOAD_RECV_ORG
UPLOAD_AT,
     -- UPLOAD_AT
UPLOAD_RPT_ID,
     -- UPLOAD_RPT_ID
CURRENT_STATUS,
     -- 当前状态
HOSPITAL_AREA_ID,
     -- 院区ID
HOSPITAL_AREA_NO,
     -- 院区编号
HOSP_SCOPE_SOID,
     -- 医院范围SOID
HOSPITAL_SOID,
     -- 医院SOID
SYS_SOID,
     -- 系统SOID
IS_DEL,
     -- 删除标志
CREATED_AT,
     -- 创建时间
MODIFIED_AT,
     -- 修改时间
SYS_DATA_SOURCE,
     -- 系统数据来源
IS_SYNC,
     -- 同步标志
LOCAL_CREATED_AT,
     -- 本地创建时间
LOCAL_MODIFIED_AT,
     -- 本地修改时间
SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者ID
f.FULL_NAME AS FULL_NAME,
     -- 患者姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编号
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.PROCEDURE_ID AS PROCEDURE_ID,
     -- 治疗操作ID
f.PROCEDURE_AT AS PROCEDURE_AT,
     -- 治疗执行时间
f.FOLLOWUP_AT AS FOLLOWUP_AT,
     -- FOLLOWUP_AT
f.FOLLOWUP_ID AS FOLLOWUP_ID,
     -- FOLLOWUP_ID
f.FOLLOWUP_SOURCE AS FOLLOWUP_SOURCE,
     -- FOLLOWUP_SOURCE
f.FOLLOWUP_STATUS_NO AS FOLLOWUP_STATUS_NO,
     -- FOLLOWUP_STATUS_NO
f.FOLLOWUP_STATUS_NAME AS FOLLOWUP_STATUS_NAME,
     -- FOLLOWUP_STATUS_NAME
f.RECIST_RESULT_NO AS RECIST_RESULT_NO,
     -- RECIST_RESULT_NO
f.BSEED_TREAT_FLAG AS BSEED_TREAT_FLAG,
     -- 放射性粒子植入治疗标志
f.BSEED_FUP_WIN_FLAG AS BSEED_FUP_WIN_FLAG,
     -- BSEED_FUP_WIN_FLAG
f.BSEED_EFF_FLAG AS BSEED_EFF_FLAG,
     -- BSEED_EFF_FLAG
f.FUP_30D_WIN_FLAG AS FUP_30D_WIN_FLAG,
     -- FUP_30D_WIN_FLAG
f.DEATH_30D_FLAG AS DEATH_30D_FLAG,
     -- DEATH_30D_FLAG
f.FUP_DONE_FLAG AS FUP_DONE_FLAG,
     -- FUP_DONE_FLAG
f.FUP_2M_WIN_FLAG AS FUP_2M_WIN_FLAG,
     -- FUP_2M_WIN_FLAG
f.SURV_2M_FLAG AS SURV_2M_FLAG,
     -- SURV_2M_FLAG
f.FUP_6M_WIN_FLAG AS FUP_6M_WIN_FLAG,
     -- FUP_6M_WIN_FLAG
f.SURV_6M_FLAG AS SURV_6M_FLAG,
     -- SURV_6M_FLAG
f.FUP_1Y_WIN_FLAG AS FUP_1Y_WIN_FLAG,
     -- FUP_1Y_WIN_FLAG
f.SURV_1Y_FLAG AS SURV_1Y_FLAG,
     -- SURV_1Y_FLAG
f.EFFECT_FOLLOW_FLAG AS EFFECT_FOLLOW_FLAG,
     -- EFFECT_FOLLOW_FLAG
f.LOST_FOLLOW_FLAG AS LOST_FOLLOW_FLAG,
     -- LOST_FOLLOW_FLAG
f.DEATH_AT AS DEATH_AT,
     -- DEATH_AT
f.UPLOAD_FLAG AS UPLOAD_FLAG,
     -- UPLOAD_FLAG
f.UPLOAD_RECV_ORG AS UPLOAD_RECV_ORG,
     -- UPLOAD_RECV_ORG
f.UPLOAD_AT AS UPLOAD_AT,
     -- UPLOAD_AT
f.UPLOAD_RPT_ID AS UPLOAD_RPT_ID,
     -- UPLOAD_RPT_ID
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区ID
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编号
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC AS IS_SYNC,
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_rad_impl_qctag_followup_99_final f
;
```

