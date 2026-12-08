# 作业: 放射性粒子植入治疗技术_60 - SQL脚本

共 3 个子作业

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

## 子作业 2 (job503459942645622786 - RAD_IMPL_QCTAG_FU_PLAN_60)

目标表：PUBLIC.RAD_IMPL_QCTAG_FU_PLAN


```sql
-- ============================================================
-- RAD_IMPL_QCTAG_FU_PLAN 抽取脚本
-- 专业: 放射性粒子植入技术
-- 目标表: public.RAD_IMPL_QCTAG_FU_PLAN (放射性粒子技术_植入随访计划)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 
UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- FIELD_GAPS: FU_ENC_* uses followup record_code proxy,
     not separate encounter
-- 修订版（2026-11-11）：①四档随访窗对齐节点区间直分决议（与 FOLLOWUP 同口径）——
--   30D=(0,
    30]、3M=(30,
    90]、6M=(90,
    180]、1Y=(180,
    365] 天，半开区间无缝不重叠
--   （原中点容差窗 20-40/75-105/150-210/335-395 作废）；
-- ②createtime2 
CASE 分支删除（开发库 th_busi_operation_info 无此列，保留 createtime 链）。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_fu_plan_main;
CREATE TABLE tmp.tmp_rad_impl_qctag_fu_plan_main
(
ENCOUNTER_ID varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_rad_impl_qctag_fu_plan_main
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
0::numeric AS death_flag,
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
     pp.is_delete,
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
     pp.is_delete,
     0) = 0 
AND COALESCE(vr.lake_del_flag,
     vr.is_delete,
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
     pp.is_delete,
     0) = 0 
AND COALESCE(sp.lake_del_flag,
     sp.is_delete,
     0) = 0 
AND org.id IS NOT NULL 
AND sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_rad_impl_qctag_fu_plan_main_key
ON tmp.tmp_rad_impl_qctag_fu_plan_main
(
ENCOUNTER_ID,
source_encounter_id,
source_hospital_soid,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
);
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_fu_plan_01_proc;
CREATE TABLE tmp.tmp_rad_impl_qctag_fu_plan_01_proc
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
PROCEDURE_ID varchar(64),
     PROCEDURE_AT timestamp,
     BSEED_TREAT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rad_impl_qctag_fu_plan_01_proc
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
CAST(COALESCE(surg.clibasic_surg_enc_info_id,
     oi.cli_order_item_id) AS VARCHAR),
COALESCE(surg.surgery_start_at,
     o.start_at),
CASE 
WHEN (LOWER(COALESCE(surg.surgery_name,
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
THEN '98175' 
ELSE '98176' 
END
FROM tmp.tmp_rad_impl_qctag_fu_plan_main m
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
0::numeric AS death_flag,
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
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_fu_plan_01_plan;
CREATE TABLE tmp.tmp_rad_impl_qctag_fu_plan_01_plan
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
FU_PLAN_AT timestamp,
     FU_PLAN_ID varchar(128),
     FU_PLAN_STATUS_NO varchar(64),
     FU_PLAN_STATUS_NAME varchar(128),
DEATH_FLAG varchar(8),
     DEATH_AT timestamp,
FU_WIN_FLAG varchar(8),
     FU_ENC_ID varchar(64),
     FOLLOWUP_AT timestamp,
FU_WIN_30D_FLAG varchar(8),
     FU_ENC_30D_ID varchar(64),
     FOLLOWUP_30D_AT timestamp,
FU_WIN_3M_FLAG varchar(8),
     FU_ENC_3M_ID varchar(64),
     FOLLOWUP_3M_AT timestamp,
FU_WIN_6M_FLAG varchar(8),
     FU_ENC_6M_ID varchar(64),
     FOLLOWUP_6M_AT timestamp,
FU_WIN_1Y_FLAG varchar(8),
     FU_ENC_1Y_ID varchar(64),
     FOLLOWUP_1Y_AT timestamp,
FU_WIN_2M_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rad_impl_qctag_fu_plan_01_plan
SELECT m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
MIN(COALESCE(pp.visit_date::TIMESTAMP,
     pp.create_time)) FU_PLAN_AT,
MAX(pp.plan_patient_code) FU_PLAN_ID,
MAX(CAST(COALESCE(pp.exec_status,
     pp.visit_status) AS VARCHAR)) FU_PLAN_STATUS_NO,
MAX(COALESCE(pp.plan_name,
     sp.plan_name)) FU_PLAN_STATUS_NAME,
CASE 
WHEN MAX(
CASE 
WHEN ie.discharge_outcome_code IN (136571) 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END DEATH_FLAG,
MAX(
CASE 
WHEN ie.discharge_outcome_code IN (136571) 
THEN ie.discharged_from_hospital_at 
END) DEATH_AT,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) IS NOT NULL 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END FU_WIN_FLAG,
MAX(COALESCE(vr.record_code,
     pp.plan_patient_code)) FU_ENC_ID,
MAX(COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP)) FOLLOWUP_AT,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '30 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END FU_WIN_30D_FLAG,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '30 days' 
THEN COALESCE(vr.record_code,
     pp.plan_patient_code) 
END) FU_ENC_30D_ID,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '30 days' 
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) 
END) FOLLOWUP_30D_AT,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT + INTERVAL '30 days' 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '90 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END FU_WIN_3M_FLAG,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT + INTERVAL '30 days' 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '90 days' 
THEN COALESCE(vr.record_code,
     pp.plan_patient_code) 
END) FU_ENC_3M_ID,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT + INTERVAL '30 days' 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '90 days' 
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) 
END) FOLLOWUP_3M_AT,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT + INTERVAL '90 days' 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '180 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END FU_WIN_6M_FLAG,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT + INTERVAL '90 days' 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '180 days' 
THEN COALESCE(vr.record_code,
     pp.plan_patient_code) 
END) FU_ENC_6M_ID,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT + INTERVAL '90 days' 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '180 days' 
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) 
END) FOLLOWUP_6M_AT,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT + INTERVAL '180 days' 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '365 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END FU_WIN_1Y_FLAG,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT + INTERVAL '180 days' 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '365 days' 
THEN COALESCE(vr.record_code,
     pp.plan_patient_code) 
END) FU_ENC_1Y_ID,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT + INTERVAL '180 days' 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '365 days' 
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) 
END) FOLLOWUP_1Y_AT,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) > p.PROCEDURE_AT + INTERVAL '30 days' 
AND COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '60 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END FU_WIN_2M_FLAG
FROM tmp.tmp_rad_impl_qctag_fu_plan_main m
INNER JOIN tmp.tmp_rad_impl_qctag_fu_plan_01_proc p ON m.ENCOUNTER_ID = p.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID 
AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp ON pp.plan_code = sp.plan_code
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     pp.is_delete,
     0) = 0
AND (vr.id IS NULL 
OR COALESCE(vr.lake_del_flag,
     vr.is_delete,
     0) = 0)
AND (sp.id IS NULL 
OR COALESCE(sp.lake_del_flag,
     sp.is_delete,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
;
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_fu_plan_99_final;
CREATE TABLE tmp.tmp_rad_impl_qctag_fu_plan_99_final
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
PROCEDURE_AT TIMESTAMP,
FU_PLAN_AT TIMESTAMP,
FU_PLAN_ID varchar(128),
FU_PLAN_STATUS_NO varchar(64),
FU_PLAN_STATUS_NAME varchar(128),
PROCEDURE_ID varchar(64),
BSEED_TREAT_FLAG varchar(8),
DEATH_FLAG varchar(8),
DEATH_AT TIMESTAMP,
FU_WIN_FLAG varchar(8),
FU_ENC_ID varchar(64),
FOLLOWUP_AT TIMESTAMP,
FU_WIN_30D_FLAG varchar(8),
FU_ENC_30D_ID varchar(64),
FOLLOWUP_30D_AT TIMESTAMP,
FU_WIN_3M_FLAG varchar(8),
FU_ENC_3M_ID varchar(64),
FOLLOWUP_3M_AT TIMESTAMP,
FU_WIN_6M_FLAG varchar(8),
FU_ENC_6M_ID varchar(64),
FOLLOWUP_6M_AT TIMESTAMP,
FU_WIN_1Y_FLAG varchar(8),
FU_ENC_1Y_ID varchar(64),
FOLLOWUP_1Y_AT TIMESTAMP,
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
LOCAL_TABLE_CREATED_AT varchar(64),
FU_WIN_2M_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rad_impl_qctag_fu_plan_99_final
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
PROCEDURE_AT,
FU_PLAN_AT,
FU_PLAN_ID,
FU_PLAN_STATUS_NO,
FU_PLAN_STATUS_NAME,
PROCEDURE_ID,
BSEED_TREAT_FLAG,
DEATH_FLAG,
DEATH_AT,
FU_WIN_FLAG,
FU_ENC_ID,
FOLLOWUP_AT,
FU_WIN_30D_FLAG,
FU_ENC_30D_ID,
FOLLOWUP_30D_AT,
FU_WIN_3M_FLAG,
FU_ENC_3M_ID,
FOLLOWUP_3M_AT,
FU_WIN_6M_FLAG,
FU_ENC_6M_ID,
FOLLOWUP_6M_AT,
FU_WIN_1Y_FLAG,
FU_ENC_1Y_ID,
FOLLOWUP_1Y_AT,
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
FU_WIN_2M_FLAG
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
p.PROCEDURE_AT AS PROCEDURE_AT,
     -- 治疗执行时间
pl.FU_PLAN_AT AS FU_PLAN_AT,
     -- FU_PLAN_AT
pl.FU_PLAN_ID AS FU_PLAN_ID,
     -- FU_PLAN_ID
pl.FU_PLAN_STATUS_NO AS FU_PLAN_STATUS_NO,
     -- FU_PLAN_STATUS_NO
pl.FU_PLAN_STATUS_NAME AS FU_PLAN_STATUS_NAME,
     -- FU_PLAN_STATUS_NAME
p.PROCEDURE_ID AS PROCEDURE_ID,
     -- 治疗操作ID
p.BSEED_TREAT_FLAG AS BSEED_TREAT_FLAG,
     -- 放射性粒子植入治疗标志
pl.DEATH_FLAG AS DEATH_FLAG,
     -- DEATH_FLAG
pl.DEATH_AT AS DEATH_AT,
     -- DEATH_AT
pl.FU_WIN_FLAG AS FU_WIN_FLAG,
     -- FU_WIN_FLAG
pl.FU_ENC_ID AS FU_ENC_ID,
     -- FU_ENC_ID
pl.FOLLOWUP_AT AS FOLLOWUP_AT,
     -- FOLLOWUP_AT
pl.FU_WIN_30D_FLAG AS FU_WIN_30D_FLAG,
     -- FU_WIN_30D_FLAG
pl.FU_ENC_30D_ID AS FU_ENC_30D_ID,
     -- FU_ENC_30D_ID
pl.FOLLOWUP_30D_AT AS FOLLOWUP_30D_AT,
     -- FOLLOWUP_30D_AT
pl.FU_WIN_3M_FLAG AS FU_WIN_3M_FLAG,
     -- FU_WIN_3M_FLAG
pl.FU_ENC_3M_ID AS FU_ENC_3M_ID,
     -- FU_ENC_3M_ID
pl.FOLLOWUP_3M_AT AS FOLLOWUP_3M_AT,
     -- FOLLOWUP_3M_AT
pl.FU_WIN_6M_FLAG AS FU_WIN_6M_FLAG,
     -- FU_WIN_6M_FLAG
pl.FU_ENC_6M_ID AS FU_ENC_6M_ID,
     -- FU_ENC_6M_ID
pl.FOLLOWUP_6M_AT AS FOLLOWUP_6M_AT,
     -- FOLLOWUP_6M_AT
pl.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG,
     -- FU_WIN_1Y_FLAG
pl.FU_ENC_1Y_ID AS FU_ENC_1Y_ID,
     -- FU_ENC_1Y_ID
pl.FOLLOWUP_1Y_AT AS FOLLOWUP_1Y_AT,
     -- FOLLOWUP_1Y_AT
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
COALESCE(pl.FOLLOWUP_AT,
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
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT,
     -- 本地表创建时间
pl.FU_WIN_2M_FLAG AS FU_WIN_2M_FLAG
FROM tmp.tmp_rad_impl_qctag_fu_plan_main m
INNER JOIN ods_win60.inpatient_encounter ie ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN tmp.tmp_rad_impl_qctag_fu_plan_01_proc p ON m.ENCOUNTER_ID = p.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID 
AND m.SYS_SOID = p.SYS_SOID
LEFT JOIN tmp.tmp_rad_impl_qctag_fu_plan_01_plan pl ON m.ENCOUNTER_ID = pl.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = pl.HOSP_SCOPE_SOID 
AND m.SYS_SOID = pl.SYS_SOID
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
FROM public.RAD_IMPL_QCTAG_FU_PLAN t
USING tmp.tmp_rad_impl_qctag_fu_plan_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.RAD_IMPL_QCTAG_FU_PLAN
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
PROCEDURE_AT,
     -- 治疗执行时间
FU_PLAN_AT,
     -- FU_PLAN_AT
FU_PLAN_ID,
     -- FU_PLAN_ID
FU_PLAN_STATUS_NO,
     -- FU_PLAN_STATUS_NO
FU_PLAN_STATUS_NAME,
     -- FU_PLAN_STATUS_NAME
PROCEDURE_ID,
     -- 治疗操作ID
BSEED_TREAT_FLAG,
     -- 放射性粒子植入治疗标志
DEATH_FLAG,
     -- DEATH_FLAG
DEATH_AT,
     -- DEATH_AT
FU_WIN_FLAG,
     -- FU_WIN_FLAG
FU_ENC_ID,
     -- FU_ENC_ID
FOLLOWUP_AT,
     -- FOLLOWUP_AT
FU_WIN_30D_FLAG,
     -- FU_WIN_30D_FLAG
FU_ENC_30D_ID,
     -- FU_ENC_30D_ID
FOLLOWUP_30D_AT,
     -- FOLLOWUP_30D_AT
FU_WIN_3M_FLAG,
     -- FU_WIN_3M_FLAG
FU_ENC_3M_ID,
     -- FU_ENC_3M_ID
FOLLOWUP_3M_AT,
     -- FOLLOWUP_3M_AT
FU_WIN_6M_FLAG,
     -- FU_WIN_6M_FLAG
FU_ENC_6M_ID,
     -- FU_ENC_6M_ID
FOLLOWUP_6M_AT,
     -- FOLLOWUP_6M_AT
FU_WIN_1Y_FLAG,
     -- FU_WIN_1Y_FLAG
FU_ENC_1Y_ID,
     -- FU_ENC_1Y_ID
FOLLOWUP_1Y_AT,
     -- FOLLOWUP_1Y_AT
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
LOCAL_TABLE_CREATED_AT,
     -- 本地表创建时间
FU_WIN_2M_FLAG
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
f.PROCEDURE_AT AS PROCEDURE_AT,
     -- 治疗执行时间
f.FU_PLAN_AT AS FU_PLAN_AT,
     -- FU_PLAN_AT
f.FU_PLAN_ID AS FU_PLAN_ID,
     -- FU_PLAN_ID
f.FU_PLAN_STATUS_NO AS FU_PLAN_STATUS_NO,
     -- FU_PLAN_STATUS_NO
f.FU_PLAN_STATUS_NAME AS FU_PLAN_STATUS_NAME,
     -- FU_PLAN_STATUS_NAME
f.PROCEDURE_ID AS PROCEDURE_ID,
     -- 治疗操作ID
f.BSEED_TREAT_FLAG AS BSEED_TREAT_FLAG,
     -- 放射性粒子植入治疗标志
f.DEATH_FLAG AS DEATH_FLAG,
     -- DEATH_FLAG
f.DEATH_AT AS DEATH_AT,
     -- DEATH_AT
f.FU_WIN_FLAG AS FU_WIN_FLAG,
     -- FU_WIN_FLAG
f.FU_ENC_ID AS FU_ENC_ID,
     -- FU_ENC_ID
f.FOLLOWUP_AT AS FOLLOWUP_AT,
     -- FOLLOWUP_AT
f.FU_WIN_30D_FLAG AS FU_WIN_30D_FLAG,
     -- FU_WIN_30D_FLAG
f.FU_ENC_30D_ID AS FU_ENC_30D_ID,
     -- FU_ENC_30D_ID
f.FOLLOWUP_30D_AT AS FOLLOWUP_30D_AT,
     -- FOLLOWUP_30D_AT
f.FU_WIN_3M_FLAG AS FU_WIN_3M_FLAG,
     -- FU_WIN_3M_FLAG
f.FU_ENC_3M_ID AS FU_ENC_3M_ID,
     -- FU_ENC_3M_ID
f.FOLLOWUP_3M_AT AS FOLLOWUP_3M_AT,
     -- FOLLOWUP_3M_AT
f.FU_WIN_6M_FLAG AS FU_WIN_6M_FLAG,
     -- FU_WIN_6M_FLAG
f.FU_ENC_6M_ID AS FU_ENC_6M_ID,
     -- FU_ENC_6M_ID
f.FOLLOWUP_6M_AT AS FOLLOWUP_6M_AT,
     -- FOLLOWUP_6M_AT
f.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG,
     -- FU_WIN_1Y_FLAG
f.FU_ENC_1Y_ID AS FU_ENC_1Y_ID,
     -- FU_ENC_1Y_ID
f.FOLLOWUP_1Y_AT AS FOLLOWUP_1Y_AT,
     -- FOLLOWUP_1Y_AT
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT,
     -- 本地表创建时间
f.FU_WIN_2M_FLAG AS FU_WIN_2M_FLAG
FROM tmp.tmp_rad_impl_qctag_fu_plan_99_final f
;
```

## 子作业 3 (job503460013512583170 - RAD_IMPL_QCTAG_SURG_RPT_60)

目标表：PUBLIC.RAD_IMPL_QCTAG_SURG_RPT


```sql
-- ============================================================
-- RAD_IMPL_QCTAG_SURG_RPT 抽取脚本（病案首页版）
-- 专业: 放射性粒子植入技术
-- 目标表: public.RAD_IMPL_QCTAG_SURG_RPT (放射性粒子技术_植入手术报告)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 
UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
--
-- ==================== 病案版变更说明（相对原版） ====================
-- 1. 并发症12项flag(01_cx) 全量切换为病案首页诊断取数:
--    数据源 inp_patient_enc_diagnosis(HIS临床诊断) -> MAHP_DMTS_ICD_DIAGNOSIS(病案首页编码诊断)
--    - 跨就诊取数: 按病案 PERSON_ID 关联患者全部住院病案,
     修复"术后再入院并发症漏采"
--    - 同次住院诊断: 诊断类型=并发症(1/138533)直判,
     或入院病情='4'/'无'(住院期间新发),
     或T81手术操作并发症族编码
--    - 再入院诊断: 入院日期落在 [植入手术日,
     植入手术日+30天](日期级比较,
     含术日,
     不限入院病情)
--    - 编码字典: 按专家口径补齐 T81.1/T81.4/S27.1/J95.8/J70.x/N30.4/K52.0/K62.7/L58/L59/K22.3 等（2026-11-12 去T80族：仅保留手术操作相关T81）
-- 2. 病例识别与锚点(01_proc):
--    新增病案首页手术表(MAHP_DMTS_ICD_OPERATION)专家六码精确匹配(92.2700x002/92.2702-06)或粒子植入手术名称,
--    与原手术管理/医嘱关键词识别取并集；锚点优先级: 病案植入手术时间 > 手术管理时间 > 医嘱时间
-- 3. 主诊断与部位分母(01_pdx): 切换为病案首页主要诊断(DIAGNOSIS_TYPE_NO=5/138537),
     编码段口径不变
-- 4. main(增量捕获)/01_emr(指标1-3文书抽取)/99_final/public落库: 与原版结构一致,
     目标表结构不变
--
-- 值域说明: 诊断类型 DIAGNOSIS_TYPE_NO（数据治理平台诊断类型值域,
     兼容存"值"与存"值标识"两种形式）:
--           1/138533=并发症(含术后,
    麻醉)  2/138534=附属诊断  3/138535=损伤与中毒原因
--           4/138536=院内感染  5/138537=主要诊断  6/138538=其他诊断
--           (值域共9条,
     截图含6条,
     其余3条未含——脚本逻辑不依赖值域穷举,
     不受影响)
--           入院病情 ADMISSION_CONDITION 1=有 2=临床未确定 3=情况不明 4=无(住院期间新发)（沿用脚本库现行用法）
--           注意: CVD_QCTAG_INP_PCI_60.sql 按 TYPE_NO='1'=主要诊断/'2'=其他 使用,
     与本值域矛盾,
     提示该脚本口径待核
-- FIELD_GAPS: TPS numeric fields,
     INDIC_CORR 9-item proxy,
     lesion metrics EMR regex
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_main;
CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_main
(
ENCOUNTER_ID varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_main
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
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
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
     pp.is_delete,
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
     pp.is_delete,
     0) = 0 
AND COALESCE(vr.lake_del_flag,
     vr.is_delete,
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
     pp.is_delete,
     0) = 0 
AND COALESCE(sp.lake_del_flag,
     sp.is_delete,
     0) = 0 
AND org.id IS NOT NULL 
AND sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_rad_impl_qctag_surg_rpt_main_key
ON tmp.tmp_rad_impl_qctag_surg_rpt_main
(
ENCOUNTER_ID,
source_encounter_id,
source_hospital_soid,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ============================================================
-- 01_mahp 病案首页桥接表（新增）
-- 就诊 -> 病案首页主表(MAHP_DMTS_MAIN),
     取病案ID/患者ID/出入院日期/离院方式
-- 用途: ① 01_pdx/01_cx 病案诊断取数的入口 ② 跨就诊按病案PERSON_ID拼装并发症
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp;
CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp
(
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
MAHP_DMTS_ID varchar(64),
MAHP_HOSPITAL_SOID varchar(64),
MAHP_PERSON_ID varchar(64),
MAHP_ADMITTED_DATE timestamp,
MAHP_DISCHARGED_DATE timestamp,
MAHP_DISCHARGE_TYPE_NAME varchar(128)
);
INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
MAHP_DMTS_ID,
     MAHP_HOSPITAL_SOID,
     MAHP_PERSON_ID,
MAHP_ADMITTED_DATE,
     MAHP_DISCHARGED_DATE,
     MAHP_DISCHARGE_TYPE_NAME
)
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
CAST(a.MAHP_DMTS_ID AS VARCHAR),
CAST(a.HOSPITAL_SOID AS VARCHAR),
CAST(a.PERSON_ID AS VARCHAR),
CAST(a.ADMITTED_DATE AS TIMESTAMP),
CAST(a.DISCHARGED_DATE AS TIMESTAMP),
CAST(a.DISCHARGE_TYPE_NAME AS VARCHAR)
FROM tmp.tmp_rad_impl_qctag_surg_rpt_main m
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m.source_encounter_id = a.ENCOUNTER_ID
AND m.source_hospital_soid = a.HOSPITAL_SOID
WHERE COALESCE(CAST(a.IS_DEL AS VARCHAR),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
CAST(a.DISCHARGED_DATE AS TIMESTAMP) DESC NULLS LAST
;
CREATE INDEX idx_tmp_rad_impl_qctag_surg_rpt_01_mahp_key
ON tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ============================================================
-- 01_mahp_op 病案首页植入手术表（新增）
-- 病案首页手术表(MAHP_DMTS_ICD_OPERATION)按专家口径六码精确匹配:
-- 92.2700x002 / 92.2702-92.2706 (去点后 922700X002 / 922702-922706),
     辅以粒子植入手术名称
-- 用途: ① 粒子植入病例识别(与原关键词识别取并集) ② 植入手术时间锚点(优先级最高)
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp_op;
CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp_op
(
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
MAHP_SEED_OPER_NO varchar(64),
MAHP_SEED_OPER_NAME varchar(256),
MAHP_SEED_OPER_AT timestamp
);
INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp_op
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
MAHP_SEED_OPER_NO,
     MAHP_SEED_OPER_NAME,
     MAHP_SEED_OPER_AT
)
SELECT DISTINCT ON (mh.ENCOUNTER_ID,
     mh.HOSP_SCOPE_SOID,
     mh.SYS_SOID)
mh.ENCOUNTER_ID,
     mh.HOSP_SCOPE_SOID,
     mh.SYS_SOID,
CAST(op.OPERATION_NO AS VARCHAR),
CAST(op.OPERATION_NAME AS VARCHAR),
CAST(op.OPERATION_START_AT AS TIMESTAMP)
FROM tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp mh
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS VARCHAR) = mh.MAHP_DMTS_ID
AND CAST(op.HOSPITAL_SOID AS VARCHAR) = mh.MAHP_HOSPITAL_SOID
WHERE REPLACE(UPPER(CAST(COALESCE(op.OPERATION_NO,
     '') AS VARCHAR)),
     '.',
     '') ~ '^9227(00X002|0[2-6])$'
OR COALESCE(CAST(op.OPERATION_NAME AS VARCHAR),
     '') ~ '(放射性粒子|粒子植入|粒子)'
ORDER BY mh.ENCOUNTER_ID,
     mh.HOSP_SCOPE_SOID,
     mh.SYS_SOID,
CAST(op.OPERATION_START_AT AS TIMESTAMP) ASC NULLS LAST
;
CREATE INDEX idx_tmp_rad_impl_qctag_surg_rpt_01_mahp_op_key
ON tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp_op
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_01_proc;
CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_01_proc
(
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
PROCEDURE_ID varchar(64),
PROCEDURE_AT timestamp,
BSEED_TREAT_FLAG varchar(8),
TREAT_MODE_ID varchar(64),
TREAT_MODE_NO varchar(128),
TREAT_MODE_NAME varchar(256)
);
-- ============================================================
-- 01_proc 粒子植入判定（病案版修改点）
-- 识别 = 病案六码/粒子手术名称(01_mahp_op) 
OR 原手术管理/医嘱关键词（并集）
-- 锚点优先级 = 病案植入手术时间 > 手术管理手术时间 > 医嘱开始时间
-- ============================================================
INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_01_proc
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
PROCEDURE_ID,
     PROCEDURE_AT,
     BSEED_TREAT_FLAG,
TREAT_MODE_ID,
     TREAT_MODE_NO,
     TREAT_MODE_NAME
)
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
CASE 
WHEN mop.MAHP_SEED_OPER_NO IS NOT NULL 
THEN mop.MAHP_SEED_OPER_NO
ELSE CAST(COALESCE(surg.clibasic_surg_enc_info_id,
     oi.cli_order_item_id) AS VARCHAR) 
END,
COALESCE(mop.MAHP_SEED_OPER_AT,
     surg.surgery_start_at,
     o.start_at),
CASE 
WHEN (mop.MAHP_SEED_OPER_NO IS NOT NULL
OR LOWER(COALESCE(surg.surgery_name,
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
END,
CAST(cs.cs_id AS VARCHAR),
     cs.cs_no,
     cs.cs_name
FROM tmp.tmp_rad_impl_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp_op mop
ON m.ENCOUNTER_ID = mop.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = mop.HOSP_SCOPE_SOID 
AND m.SYS_SOID = mop.SYS_SOID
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
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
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
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
LEFT JOIN ods_win60.clinical_service cs
ON oi.cs_id = cs.cs_id 
AND oi.hospital_soid = cs.hospital_soid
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
AND (cs.cs_id IS NULL 
OR COALESCE(cs.lake_del_flag,
     cs.is_del,
     0) = 0)
AND (mop.MAHP_SEED_OPER_NO IS NOT NULL 
OR LOWER(COALESCE(surg.surgery_name,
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
CASE 
WHEN mop.MAHP_SEED_OPER_AT IS NOT NULL 
THEN 1 
ELSE 0 
END DESC,
COALESCE(mop.MAHP_SEED_OPER_AT,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
;
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_01_pdx;
CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_01_pdx
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
PRIMARY_DIAG_NO varchar(64),
     PRIMARY_DIAG_NAME varchar(128),
LUNG_SOLI_TUM_FLAG varchar(8),
     SUPERF_TUM_FLAG varchar(8),
     BONE_ADJ_TUM_FLAG varchar(8),
PELV_SOLI_TUM_FLAG varchar(8),
     ABD_ORG_TUM_FLAG varchar(8),
     INTRA_CRA_TUM_FLAG varchar(8)
);
-- ============================================================
-- 01_pdx 主诊断与部位分母（病案版修改点）
-- 数据源切换: HIS临床诊断(diagnosis_pri_sec_code=98451) -> 病案首页主要诊断(DIAGNOSIS_TYPE_NO=5/138537,
     值域截图口径)
-- 六个部位分母的 ICD-10 编码段与原版一致（转移瘤C78/C79是否纳入待口径确认,
     暂不变更）
-- 无病案首页的就诊: 主诊断为空,
     部位分母flag落98176
-- ============================================================
INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_01_pdx
SELECT m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
MAX(
CASE 
WHEN COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') IN ('5',
     '138537') 
THEN CAST(dx.DIAGNOSIS_NO AS VARCHAR) 
END),
MAX(
CASE 
WHEN COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') IN ('5',
     '138537') 
THEN CAST(dx.DIAGNOSIS_NAME AS VARCHAR) 
END),
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') IN ('5',
     '138537') 
AND UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) SIMILAR TO 'C34%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') IN ('5',
     '138537') 
AND (UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) SIMILAR TO 'C4[34]%' 
OR UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) SIMILAR TO 'D04%') 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') IN ('5',
     '138537') 
AND UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) SIMILAR TO 'C4[01]%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') IN ('5',
     '138537') 
AND (UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) SIMILAR TO 'C5[1-8]%' 
OR UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) SIMILAR TO 'C6[1-3]%') 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') IN ('5',
     '138537') 
AND (UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) SIMILAR TO 'C1[5-9]%' 
OR UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) SIMILAR TO 'C2[0-6]%') 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') IN ('5',
     '138537') 
AND (UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) SIMILAR TO 'C7[0-2]%' 
OR UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) SIMILAR TO 'D3[23]%') 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END
FROM tmp.tmp_rad_impl_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = mh.HOSP_SCOPE_SOID 
AND m.SYS_SOID = mh.SYS_SOID
LEFT JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx
ON CAST(dx.MAHP_DMTS_ID AS VARCHAR) = mh.MAHP_DMTS_ID
AND CAST(dx.HOSPITAL_SOID AS VARCHAR) = mh.MAHP_HOSPITAL_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
;
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_01_emr;
CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_01_emr
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
PRE_TPS_FIN_FLAG varchar(8),
     POST_DOSI_VERI_FIN_FLAG varchar(8),
TPS_PLAN_NO varchar(64),
     TPS_PLAN_AT timestamp,
POST_DOSIM_VERIFY_NO varchar(64),
     POST_DOSIM_VERIFY_AT timestamp,
KPS_SCORE numeric(9,
    2),
     EXP_SURV_MON numeric(9,
    2),
TUM_MAX_DIA_CM numeric(9,
    2),
     META_LES_CNT numeric(9,
    2),
     MAX_META_DIA_CM numeric(9,
    2),
TARGET_VOLUME_CM3 numeric(9,
    2),
     PRESCRIPTION_DOSE_GY numeric(9,
    2),
     SEED_ACTIVITY_MBQ numeric(9,
    2),
INDIC_CORR_FLAG varchar(8),
     INTERV_OPER_FLAG varchar(8),
-- ===== v1 指标1（适应证）分项留痕：仅落 tmp 供核查追溯，不写入 public =====
IND_G1_1_FLAG varchar(8),
     IND_G1_2_FLAG varchar(8),
     IND_G1_3_FLAG varchar(8),
IND_G2_4_FLAG varchar(8),
     IND_G2_5_FLAG varchar(8),
     IND_G2_6_FLAG varchar(8),
IND_G2_7_FLAG varchar(8),
     IND_G2_8_FLAG varchar(8),
     IND_G2_9_FLAG varchar(8),
IND_G1_CNT numeric(9,
    0),
     IND_G2_CNT numeric(9,
    0),
INDIC_UNASSESSED_FLAG varchar(8)
);
-- ============================================================
-- 01_emr 文书类指标抽取
-- 【v1 指标1 适应证改版】原逻辑 = KPS>=70 
AND 任一关键词 -> 专家9项分组判定
--   第一组 ①局部晚期/无手术机会(前列腺癌除外) ②肿瘤最大径<=7cm ③复发或转移灶<=5个且单个<=5cm  —— 满足>=2
--   第二组 ④KPS>=70 ⑤经皮穿刺路径可到达 ⑥空腔脏器(食管/胆管/门静脉等)恶性梗阻 ⑦无严重穿刺禁忌证 ⑧预期生存>=3个月 ⑨患者拒绝其他治疗 —— 满足>=3
--   两组同时达标 -> INDIC_CORR_FLAG=98175，否则 98176
--   分项 flag / 组内计数 / 不可评估标记 仅落 tmp 供核查追溯，不写入 public
-- 已知缺口(详见 Excel「指标1_改版说明」)：
--   ⑤ 由手术结果反推（已实施粒子植入即视为路径可达），非文书证据
--   ①⑥⑨ 为文本关键词代理，非结构化
--   前列腺癌仅按病案主要诊断 C61* 判定
--   无法证伪的项置 NULL(未知)，不计入达标数；G1_KNOWN<2 或 G2_KNOWN<3 时置 INDIC_UNASSESSED_FLAG=98175
-- 指标2(术前TPS)/指标3(术后剂量验证) 抽取口径与原版完全一致，本次未改
-- ============================================================
WITH src AS (
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
COALESCE(pd.PRIMARY_DIAG_NO,
     '') AS PRIMARY_DIAG_NO,
COALESCE(es.inp_emr_set_created_at,
     es.created_at) AS EMR_AT,
es.inp_emr_set_title AS EMR_TITLE,
LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) AS TXT,
LOWER(COALESCE(oi.order_item_content,
     '')) AS OI_TXT,
-- 指标2/3：严格术前/术后（与原版逐字等价）
CASE 
WHEN COALESCE(es.inp_emr_set_created_at,
     es.created_at) < p.PROCEDURE_AT 
THEN 1 
ELSE 0 
END AS PRE_OK,
CASE 
WHEN COALESCE(es.inp_emr_set_created_at,
     es.created_at) >= p.PROCEDURE_AT 
THEN 1 
ELSE 0 
END AS POST_OK,
-- 指标1：宽松术前（创建时间缺失时按术前纳入，避免整体漏抽）
CASE 
WHEN p.PROCEDURE_AT IS NULL
OR COALESCE(es.inp_emr_set_created_at,
     es.created_at) IS NULL
OR COALESCE(es.inp_emr_set_created_at,
     es.created_at) < p.PROCEDURE_AT 
THEN 1 
ELSE 0 
END AS PRE_OK_LOOSE
FROM tmp.tmp_rad_impl_qctag_surg_rpt_main m
INNER JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_proc p
ON m.ENCOUNTER_ID = p.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID 
AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_pdx pd
ON m.ENCOUNTER_ID = pd.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = pd.HOSP_SCOPE_SOID 
AND m.SYS_SOID = pd.SYS_SOID
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (es.inp_emr_set_id IS NULL 
OR COALESCE(es.lake_del_flag,
     0) = 0)
AND (ec.inp_emr_set_id IS NULL 
OR COALESCE(ec.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
),
ev AS (
SELECT
s.ENCOUNTER_ID,
     s.HOSP_SCOPE_SOID,
     s.SYS_SOID,
MAX(s.PRIMARY_DIAG_NO) AS PRIMARY_DIAG_NO,
-- ===== 指标2 术前制订治疗计划（2026-11-11 按指南定义收紧）=====
-- 指南：术前用「放射性粒子植入治疗计划系统(TPS)」完成计划制订，计划含靶区设计、处方剂量、粒子活度等。
-- 文本代理两级判据（同文书命中任一即计）：
--   层1强证据：明确使用计划系统——tps / 计划系统（加否定+将来时排除，「拟行TPS引导下植入」是打算不是已完成的计划）
--   层2要素佐证：体现计划核心要素——靶区设计/勾画、处方剂量、粒子活度、「治疗计划+制订/完成/设计」动作表述
--   原「治疗计划」泛词单独命中不再计（病程顺带提及不算制订）。
CASE 
WHEN MAX(
CASE 
WHEN s.PRE_OK = 1 
AND (
(s.TXT ~ '(tps|计划系统)'
AND s.TXT !~ '(拟|考虑|准备|建议|需|应|待|未见|未行|未予|无)\s*.{0,
    4}(tps|计划系统)')
OR (s.TXT ~ '(靶区[^。]{0,
    10}(设计|勾画)|处方剂量|粒子活度|粒活度|治疗计划[^。]{0,
    4}(制订|完成|设计))'
AND s.TXT !~ '(未见|未行|未予|无)\s*.{0,
    4}(靶区|处方剂量|粒子活度|治疗计划)'
AND s.TXT !~ '(拟|需|应|待|考虑|准备)\s*.{0,
    6}(靶区|处方剂量|粒子活度|制订治疗计划)')
) 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PRE_TPS_FIN_FLAG,
-- ===== 指标3 术后放射剂量验证（2026-11-11 按指南定义收紧）=====
-- 指南：术后行影像学检查，并经 TPS 完成放射剂量验证。验证报告本身基于术后影像产出，
-- 文本命中验证动作即隐含影像检查；原「术后剂量」泛词删除（会误命中"术后剂量调整"等非验证表述），
-- 词表收窄为：剂量验证/验证剂量/dosimetry/TPS与验证的组合表述，加否定排除。
CASE 
WHEN MAX(
CASE 
WHEN s.POST_OK = 1
AND s.TXT ~ '(剂量验证|验证剂量|dosimetry|(tps|计划系统)[^。]{0,
    10}(剂量|验证))'
AND s.TXT !~ '(未见|未行|未予|未做|无)\s*.{0,
    4}(剂量验证|dosimetry)'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS POST_DOSI_VERI_FIN_FLAG,
MAX(
CASE 
WHEN s.TXT ~ '(tps|计划系统)'
AND s.TXT !~ '(拟|考虑|准备|建议|需|应|待|未见|未行|未予|无)\s*.{0,
    4}(tps|计划系统)'
THEN LEFT(s.EMR_TITLE,
     64) 
END) AS TPS_PLAN_NO,
MIN(
CASE 
WHEN s.TXT ~ '(tps|计划系统)'
AND s.TXT !~ '(拟|考虑|准备|建议|需|应|待|未见|未行|未予|无)\s*.{0,
    4}(tps|计划系统)'
THEN s.EMR_AT 
END) AS TPS_PLAN_AT,
MAX(
CASE 
WHEN s.TXT ~ '(剂量验证|验证剂量|dosimetry|(tps|计划系统)[^。]{0,
    10}(剂量|验证))'
AND s.TXT !~ '(未见|未行|未予|未做|无)\s*.{0,
    4}(剂量验证|dosimetry)'
THEN LEFT(s.EMR_TITLE,
     64) 
END) AS POST_DOSIM_VERIFY_NO,
MIN(
CASE 
WHEN s.TXT ~ '(剂量验证|验证剂量|dosimetry|(tps|计划系统)[^。]{0,
    10}(剂量|验证))'
AND s.TXT !~ '(未见|未行|未予|未做|无)\s*.{0,
    4}(剂量验证|dosimetry)'
THEN s.EMR_AT 
END) AS POST_DOSIM_VERIFY_AT,
-- ===== 指标1 数值抽取（正则加固 + 限定术前）=====
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '(kps|karnofsky|卡氏|卡诺夫斯基)'
THEN CAST(substring(s.TXT from '(?:kps|karnofsky|卡氏|卡诺夫斯基)[^0-9]{0,
    10}([0-9]{2,
    3})') AS NUMERIC) 
END) AS KPS_RAW,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '(预期生存|预计生存|生存期|生存时间)'
THEN CAST(substring(s.TXT from '(?:预期生存|预计生存|生存期|生存时间)[^0-9]{0,
    10}([0-9]{1,
    2}(?:\.[0-9])?)[^0-9]{0,
    3}月') AS NUMERIC) 
END) AS SURV_RAW,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '(肿瘤|病灶|肿块|瘤体)'
THEN CAST(substring(s.TXT from '(?:肿瘤|病灶|肿块|瘤体)[^0-9]{0,
    14}([0-9]{1,
    2}(?:\.[0-9]{1,
    2})?)\s*(?:cm|厘米)') AS NUMERIC) 
END) AS TUM_RAW,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '(转移灶|转移淋巴结|转移瘤)'
THEN CAST(substring(s.TXT from '(?:转移灶|转移淋巴结|转移瘤)[^0-9]{0,
    14}([0-9]{1,
    2})\s*(?:个|枚|处)') AS NUMERIC) 
END) AS META_CNT_RAW,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '直径'
THEN CAST(substring(s.TXT from '直径[^0-9]{0,
    8}([0-9]{1,
    2}(?:\.[0-9]{1,
    2})?)') AS NUMERIC) 
END) AS META_DIA_RAW,
-- ===== 计划辅助字段（口径同原版，未加术前限制）=====
MAX(
CASE 
WHEN s.TXT ~ '靶区' 
THEN CAST(substring(s.TXT from '靶区[^0-9]{0,
    8}([0-9]{1,
    3}\.?[0-9]{0,
    2})') AS NUMERIC) 
END) AS TARGET_VOLUME_RAW,
MAX(
CASE 
WHEN s.TXT ~ '处方' 
THEN CAST(substring(s.TXT from '处方[^0-9]{0,
    8}([0-9]{1,
    3}\.?[0-9]{0,
    2})\s*gy') AS NUMERIC) 
END) AS DOSE_RAW,
MAX(
CASE 
WHEN s.TXT ~ '活度' 
THEN CAST(substring(s.TXT from '活度[^0-9]{0,
    8}([0-9]{1,
    4}\.?[0-9]{0,
    2})') AS NUMERIC) 
END) AS ACTIVITY_RAW,
-- ===== 指标1 文本命中（限定术前）=====
MAX(
CASE 
WHEN s.TXT ~ '(经皮|穿刺|介入)' 
OR s.OI_TXT ~ '(经皮|穿刺|介入)' 
THEN 1 
ELSE 0 
END) AS TXT_INTERV_HIT,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '前列腺' 
THEN 1 
ELSE 0 
END) AS TXT_PROSTATE_HIT,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '(局部晚期|无手术机会|不可切除|无法手术|不能手术|失去手术机会|手术切除困难|不宜手术)' 
THEN 1 
ELSE 0 
END) AS TXT_LOCAL_ADV_HIT,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '(复发|转移)' 
THEN 1 
ELSE 0 
END) AS TXT_RECUR_HIT,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '梗阻' 
THEN 1 
ELSE 0 
END) AS TXT_OBSTRUCT_HIT,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '(食管|胆管|胆道|门静脉|十二指肠|气管|支气管|结肠|直肠)' 
THEN 1 
ELSE 0 
END) AS TXT_CAVITY_HIT,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '(禁忌|禁忌证|禁忌症)' 
THEN 1 
ELSE 0 
END) AS TXT_CONTRA_HIT,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '(无[^。；\n]{0,
    6}禁忌|未见禁忌|排除禁忌|禁忌[证症]?无|不存在禁忌)' 
THEN 1 
ELSE 0 
END) AS TXT_CONTRA_NEG_HIT,
MAX(
CASE 
WHEN s.PRE_OK_LOOSE = 1 
AND s.TXT ~ '(拒绝|不同意|放弃|不接受)' 
THEN 1 
ELSE 0 
END) AS TXT_REFUSE_HIT
FROM src s
GROUP BY s.ENCOUNTER_ID,
     s.HOSP_SCOPE_SOID,
     s.SYS_SOID
),
ev2 AS (
SELECT
e.*,
CASE 
WHEN e.KPS_RAW      BETWEEN 0   
AND 100 
THEN e.KPS_RAW      
END AS KPS_VAL,
CASE 
WHEN e.SURV_RAW     BETWEEN 1   
AND 120 
THEN e.SURV_RAW     
END AS SURV_VAL,
CASE 
WHEN e.TUM_RAW      BETWEEN 0.1 
AND 30  
THEN e.TUM_RAW      
END AS TUM_VAL,
CASE 
WHEN e.META_CNT_RAW BETWEEN 0   
AND 99  
THEN e.META_CNT_RAW 
END AS META_CNT_VAL,
CASE 
WHEN e.META_DIA_RAW BETWEEN 0.1 
AND 30  
THEN e.META_DIA_RAW 
END AS META_DIA_VAL
FROM ev e
),
ev3 AS (
SELECT
v.*,
-- ① 局部晚期/无手术机会（前列腺癌除外）
CASE 
WHEN v.PRIMARY_DIAG_NO ~* '^C61' 
OR v.TXT_PROSTATE_HIT = 1 
THEN '98176'
WHEN v.TXT_LOCAL_ADV_HIT = 1 
THEN '98175'
ELSE NULL 
END AS IND_G1_1_FLAG,
-- ② 肿瘤最大径 <= 7cm
CASE 
WHEN v.TUM_VAL IS NULL 
THEN NULL
WHEN v.TUM_VAL <= 7 
THEN '98175' 
ELSE '98176' 
END AS IND_G1_2_FLAG,
-- ③ 复发/转移灶 <= 5个 且 单个 <= 5cm
CASE 
WHEN v.META_CNT_VAL IS NULL 
THEN NULL
WHEN v.META_CNT_VAL <= 5 
AND (v.META_DIA_VAL IS NULL 
OR v.META_DIA_VAL <= 5) 
THEN '98175'
ELSE '98176' 
END AS IND_G1_3_FLAG,
-- ④ KPS >= 70
CASE 
WHEN v.KPS_VAL IS NULL 
THEN NULL
WHEN v.KPS_VAL >= 70 
THEN '98175' 
ELSE '98176' 
END AS IND_G2_4_FLAG,
-- ⑤ 经皮穿刺路径可到达（结果反推）
CASE 
WHEN v.TXT_INTERV_HIT = 1 
THEN '98175' 
ELSE NULL 
END AS IND_G2_5_FLAG,
-- ⑥ 空腔脏器（食管/胆管/门静脉等）恶性梗阻
CASE 
WHEN v.TXT_OBSTRUCT_HIT = 1 
AND v.TXT_CAVITY_HIT = 1 
THEN '98175'
WHEN v.TXT_OBSTRUCT_HIT = 1 
THEN '98176'
ELSE NULL 
END AS IND_G2_6_FLAG,
-- ⑦ 无严重穿刺禁忌证（先看否定表述，再看是否提到禁忌）
CASE 
WHEN v.TXT_CONTRA_NEG_HIT = 1 
THEN '98175'
WHEN v.TXT_CONTRA_HIT = 1 
THEN '98176'
ELSE NULL 
END AS IND_G2_7_FLAG,
-- ⑧ 预期生存 >= 3个月
CASE 
WHEN v.SURV_VAL IS NULL 
THEN NULL
WHEN v.SURV_VAL >= 3 
THEN '98175' 
ELSE '98176' 
END AS IND_G2_8_FLAG,
-- ⑨ 患者拒绝其他治疗
CASE 
WHEN v.TXT_REFUSE_HIT = 1 
THEN '98175' 
ELSE NULL 
END AS IND_G2_9_FLAG
FROM ev2 v
),
ev4 AS (
SELECT
w.*,
(
CASE 
WHEN w.IND_G1_1_FLAG = '98175' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G1_2_FLAG = '98175' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G1_3_FLAG = '98175' 
THEN 1 
ELSE 0 
END) AS G1_CNT,
(
CASE 
WHEN w.IND_G2_4_FLAG = '98175' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G2_5_FLAG = '98175' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G2_6_FLAG = '98175' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G2_7_FLAG = '98175' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G2_8_FLAG = '98175' 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G2_9_FLAG = '98175' 
THEN 1 
ELSE 0 
END) AS G2_CNT,
(
CASE 
WHEN w.IND_G1_1_FLAG IS NOT NULL 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G1_2_FLAG IS NOT NULL 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G1_3_FLAG IS NOT NULL 
THEN 1 
ELSE 0 
END) AS G1_KNOWN,
(
CASE 
WHEN w.IND_G2_4_FLAG IS NOT NULL 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G2_5_FLAG IS NOT NULL 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G2_6_FLAG IS NOT NULL 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G2_7_FLAG IS NOT NULL 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G2_8_FLAG IS NOT NULL 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN w.IND_G2_9_FLAG IS NOT NULL 
THEN 1 
ELSE 0 
END) AS G2_KNOWN
FROM ev3 w
)
INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_01_emr
(ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
PRE_TPS_FIN_FLAG,
     POST_DOSI_VERI_FIN_FLAG,
     TPS_PLAN_NO,
     TPS_PLAN_AT,
     POST_DOSIM_VERIFY_NO,
     POST_DOSIM_VERIFY_AT,
KPS_SCORE,
     EXP_SURV_MON,
     TUM_MAX_DIA_CM,
     META_LES_CNT,
     MAX_META_DIA_CM,
TARGET_VOLUME_CM3,
     PRESCRIPTION_DOSE_GY,
     SEED_ACTIVITY_MBQ,
INDIC_CORR_FLAG,
     INTERV_OPER_FLAG,
IND_G1_1_FLAG,
     IND_G1_2_FLAG,
     IND_G1_3_FLAG,
     IND_G2_4_FLAG,
     IND_G2_5_FLAG,
     IND_G2_6_FLAG,
     IND_G2_7_FLAG,
     IND_G2_8_FLAG,
     IND_G2_9_FLAG,
IND_G1_CNT,
     IND_G2_CNT,
     INDIC_UNASSESSED_FLAG)
SELECT
f.ENCOUNTER_ID,
     f.HOSP_SCOPE_SOID,
     f.SYS_SOID,
f.PRE_TPS_FIN_FLAG,
     f.POST_DOSI_VERI_FIN_FLAG,
f.TPS_PLAN_NO,
     f.TPS_PLAN_AT,
     f.POST_DOSIM_VERIFY_NO,
     f.POST_DOSIM_VERIFY_AT,
f.KPS_VAL,
     f.SURV_VAL,
     f.TUM_VAL,
     f.META_CNT_VAL,
     f.META_DIA_VAL,
f.TARGET_VOLUME_RAW,
     f.DOSE_RAW,
     f.ACTIVITY_RAW,
CASE 
WHEN f.G1_CNT >= 2 
AND f.G2_CNT >= 3 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN f.TXT_INTERV_HIT = 1 
THEN '98175' 
ELSE '98176' 
END,
f.IND_G1_1_FLAG,
     f.IND_G1_2_FLAG,
     f.IND_G1_3_FLAG,
     f.IND_G2_4_FLAG,
     f.IND_G2_5_FLAG,
f.IND_G2_6_FLAG,
     f.IND_G2_7_FLAG,
     f.IND_G2_8_FLAG,
     f.IND_G2_9_FLAG,
f.G1_CNT,
     f.G2_CNT,
CASE 
WHEN f.G1_KNOWN < 2 
OR f.G2_KNOWN < 3 
THEN '98175' 
ELSE '98176' 
END
FROM ev4 f
;
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_01_cx;
CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_01_cx
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
CMPL_FLAG varchar(8),
     PUNC_MAIN_COMP_FLAG varchar(8),
     PUNC_INFECT_FLAG varchar(8),
PUNC_BLEED_FLAG varchar(8),
     PUNC_PNEU_FLAG varchar(8),
     PUNC_NERVE_INJ_FLAG varchar(8),
RAD_MAIN_COMP_FLAG varchar(8),
     RAD_SKIN_ULC_FLAG varchar(8),
     RAD_PNEU_FLAG varchar(8),
RAD_MYEL_FLAG varchar(8),
     RAD_CYST_FLAG varchar(8),
     RAD_ENTER_FLAG varchar(8),
RAD_BRAIN_NEC_FLAG varchar(8),
     COMPLICATION_NO varchar(64),
     COMPL_OCCUR_TIME timestamp,
CMPL_TYPE_NO varchar(64),
     CMPL_TYPE_NAME varchar(128)
);
-- ============================================================
-- 01_cx 并发症判定（病案版核心重写）
-- 数据源: 病案首页诊断表(MAHP_DMTS_ICD_DIAGNOSIS) × 病案首页主表(MAHP_DMTS_MAIN)
-- 取数范围（满足其一）:
--   范围1 同次住院病案: 本次植入就诊的病案(MAHP_DMTS_ID桥接),
     诊断须满足其一:
--        诊断类型=并发症(含术后,
    麻醉)(1/138533)
--        或 (入院病情='4'/'无' 且 诊断类型=其他诊断(6/138538))（住院期间新发）
--        或 编码属T81手术操作并发症族（T80输血输液族已去除,
     2026-11-12）
--   范围2 术后30天内再入院病案: 按病案PERSON_ID关联同患者其他住院,
--        入院日期 ∈ [植入手术日,
     植入手术日+30天]（日期级比较,
     含术日,
     不限入院病情）
-- 类型直判(编码员已判定的现成维度,
     叠加于编码/名称字典规则之上):
--   诊断类型=院内感染(4/138536) 直判通道已删除（2026-11-12 用户决议）:
--   感染仅按编码字典(T814操作后感染)＋名称关键词(感染/脓胸/败血症/脓毒)判定,
     院内感染类型不再直判。
--   诊断类型=并发症(1/138533) → CMPL_FLAG 直判命中(计入总并发症)
--   穿刺/放射两个分组总flag仍由字典规则分类(类型=并发症但字典不匹配时,
     只计入CMPL总口径)
-- 匹配规则: 编码字典(去点前缀匹配) 
OR 名称关键词,
     详见各flag的CASE表达式
-- 无病案首页/无命中诊断的就诊: 全部flag落98176
-- 发生时间口径: 同次住院取该次出院日期(上界近似),
     再入院取再入院入院日期(近似)
-- ============================================================
INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_01_cx
SELECT
f.ENCOUNTER_ID,
     f.HOSP_SCOPE_SOID,
     f.SYS_SOID,
CASE 
WHEN MAX(
CASE 
WHEN GREATEST(f.r_infect,
     f.r_bleed,
     f.r_pneu,
     f.r_nerve,
     f.r_skin,
     f.r_rpneu,
     f.r_myel,
     f.r_cyst,
     f.r_enter,
     f.r_brain,
     f.r_esoph,
     f.t_comp) = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(
CASE 
WHEN GREATEST(f.r_infect,
     f.r_bleed,
     f.r_pneu,
     f.r_nerve) = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(f.r_infect) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(f.r_bleed) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(f.r_pneu) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(f.r_nerve) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(
CASE 
WHEN GREATEST(f.r_skin,
     f.r_rpneu,
     f.r_myel,
     f.r_cyst,
     f.r_enter,
     f.r_brain,
     f.r_esoph) = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(f.r_skin) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(f.r_rpneu) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(f.r_myel) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(f.r_cyst) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(f.r_enter) = 1 
THEN '98175' 
ELSE '98176' 
END,
CASE 
WHEN MAX(f.r_brain) = 1 
THEN '98175' 
ELSE '98176' 
END,
MAX(
CASE 
WHEN GREATEST(f.r_infect,
     f.r_bleed,
     f.r_pneu,
     f.r_nerve,
     f.r_skin,
     f.r_rpneu,
     f.r_myel,
     f.r_cyst,
     f.r_enter,
     f.r_brain,
     f.r_esoph,
     f.t_comp) = 1 
THEN f.dx_no 
END),
MIN(
CASE 
WHEN GREATEST(f.r_infect,
     f.r_bleed,
     f.r_pneu,
     f.r_nerve,
     f.r_skin,
     f.r_rpneu,
     f.r_myel,
     f.r_cyst,
     f.r_enter,
     f.r_brain,
     f.r_esoph,
     f.t_comp) = 1 
THEN f.occur_time 
END),
MAX(
CASE 
WHEN GREATEST(f.r_infect,
     f.r_bleed,
     f.r_pneu,
     f.r_nerve,
     f.r_skin,
     f.r_rpneu,
     f.r_myel,
     f.r_cyst,
     f.r_enter,
     f.r_brain,
     f.r_esoph,
     f.t_comp) = 1 
THEN f.dx_no 
END),
MAX(
CASE 
WHEN GREATEST(f.r_infect,
     f.r_bleed,
     f.r_pneu,
     f.r_nerve,
     f.r_skin,
     f.r_rpneu,
     f.r_myel,
     f.r_cyst,
     f.r_enter,
     f.r_brain,
     f.r_esoph,
     f.t_comp) = 1 
THEN f.dx_nm 
END)
FROM (
SELECT
r.ENCOUNTER_ID,
     r.HOSP_SCOPE_SOID,
     r.SYS_SOID,
r.dx_no,
     r.dx_nm,
     r.occur_time,
CASE 
WHEN r.dx_type IN ('1',
     '138533') 
THEN 1 
ELSE 0 
END AS t_comp,
CASE 
WHEN r.dxno SIMILAR TO 'T814%' 
OR r.dxnm LIKE '%感染%' 
OR r.dxnm LIKE '%脓胸%' 
OR r.dxnm LIKE '%败血症%' 
OR r.dxnm LIKE '%脓毒%' 
THEN 1 
ELSE 0 
END AS r_infect,
CASE 
WHEN r.dxno SIMILAR TO 'T810%' 
OR r.dxno SIMILAR TO 'R58%' 
OR r.dxno SIMILAR TO 'J942%' 
OR r.dxno SIMILAR TO 'K661%' 
OR r.dxnm LIKE '%出血%' 
OR r.dxnm LIKE '%血胸%' 
OR r.dxnm LIKE '%血腹%' 
OR r.dxnm LIKE '%血肿%' 
THEN 1 
ELSE 0 
END AS r_bleed,
CASE 
WHEN r.dxno SIMILAR TO 'S27[12]%' 
OR r.dxno SIMILAR TO 'J958%' 
OR r.dxno SIMILAR TO 'J93%' 
OR r.dxnm LIKE '%气胸%' 
THEN 1 
ELSE 0 
END AS r_pneu,
CASE 
WHEN r.dxno SIMILAR TO 'T811%' 
OR r.dxno SIMILAR TO 'G54%' 
OR r.dxno SIMILAR TO 'G5[6-8]%' 
OR r.dxnm ~ '神经.*(损伤|损害|麻痹)' 
THEN 1 
ELSE 0 
END AS r_nerve,
CASE 
WHEN r.dxno SIMILAR TO 'L58%' 
OR r.dxno SIMILAR TO 'L59%' 
OR r.dxno SIMILAR TO 'L984%' 
OR r.dxnm LIKE '%皮肤%溃疡%' 
OR r.dxnm LIKE '%放射性%皮肤%' 
OR r.dxnm LIKE '%放射性%皮炎%' 
OR r.dxnm LIKE '%放射性%溃疡%' 
OR r.dxnm LIKE '%照射%皮炎%' 
THEN 1 
ELSE 0 
END AS r_skin,
CASE 
WHEN r.dxno SIMILAR TO 'J70[019]%' 
OR r.dxnm LIKE '%放射性%肺%' 
OR r.dxnm LIKE '%放疗%肺%' 
OR r.dxnm LIKE '%照射%肺%' 
THEN 1 
ELSE 0 
END AS r_rpneu,
CASE 
WHEN r.dxnm LIKE '%放射性%脊髓%' 
OR r.dxnm LIKE '%放疗%脊髓%' 
OR r.dxnm LIKE '%照射%脊髓%' 
OR r.dxnm LIKE '%辐射%脊髓%' 
THEN 1 
ELSE 0 
END AS r_myel,
CASE 
WHEN r.dxno SIMILAR TO 'N304%' 
OR r.dxnm LIKE '%放射性%膀胱%' 
THEN 1 
ELSE 0 
END AS r_cyst,
CASE 
WHEN r.dxno SIMILAR TO 'K520%' 
OR r.dxno SIMILAR TO 'K627%' 
OR r.dxnm LIKE '%放射性%肠%' 
OR r.dxnm LIKE '%放疗%肠%' 
OR r.dxnm LIKE '%照射%肠%' 
THEN 1 
ELSE 0 
END AS r_enter,
CASE 
WHEN r.dxnm LIKE '%脑坏死%' 
OR r.dxnm LIKE '%放射性%脑%' 
OR r.dxnm LIKE '%放疗%脑%' 
OR r.dxnm LIKE '%辐射%脑%' 
THEN 1 
ELSE 0 
END AS r_brain,
CASE 
WHEN r.dxno SIMILAR TO 'K223%' 
OR r.dxnm ~ '(食管|食道)穿孔' 
THEN 1 
ELSE 0 
END AS r_esoph
FROM (
SELECT
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) AS dxno,
COALESCE(CAST(dx.DIAGNOSIS_NAME AS VARCHAR),
     '') AS dxnm,
COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') AS dx_type,
CAST(dx.DIAGNOSIS_NO AS VARCHAR) AS dx_no,
CAST(dx.DIAGNOSIS_NAME AS VARCHAR) AS dx_nm,
CASE 
WHEN CAST(mdx.MAHP_DMTS_ID AS VARCHAR) IS DISTINCT 
FROM mh.MAHP_DMTS_ID
THEN CAST(mdx.ADMITTED_DATE AS TIMESTAMP)
ELSE CAST(mdx.DISCHARGED_DATE AS TIMESTAMP) 
END AS occur_time
FROM tmp.tmp_rad_impl_qctag_surg_rpt_main m
INNER JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_proc p
ON m.ENCOUNTER_ID = p.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID 
AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = mh.HOSP_SCOPE_SOID 
AND m.SYS_SOID = mh.SYS_SOID
LEFT JOIN ods_win60.MAHP_DMTS_MAIN mdx
ON COALESCE(CAST(mdx.IS_DEL AS VARCHAR),
     '0') = '0'
AND (
CAST(mdx.MAHP_DMTS_ID AS VARCHAR) = mh.MAHP_DMTS_ID
OR (
mh.MAHP_PERSON_ID IS NOT NULL
AND CAST(mdx.PERSON_ID AS VARCHAR) = mh.MAHP_PERSON_ID
AND CAST(mdx.ENCOUNTER_ID AS VARCHAR) IS DISTINCT 
FROM m.ENCOUNTER_ID
AND p.PROCEDURE_AT IS NOT NULL
AND CAST(mdx.ADMITTED_DATE AS DATE) >= CAST(p.PROCEDURE_AT AS DATE)
AND CAST(mdx.ADMITTED_DATE AS DATE) <= CAST(p.PROCEDURE_AT AS DATE) + 30
)
)
LEFT JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx
ON CAST(dx.MAHP_DMTS_ID AS VARCHAR) = CAST(mdx.MAHP_DMTS_ID AS VARCHAR)
AND CAST(dx.HOSPITAL_SOID AS VARCHAR) = CAST(mdx.HOSPITAL_SOID AS VARCHAR)
AND (
CAST(mdx.MAHP_DMTS_ID AS VARCHAR) IS DISTINCT 
FROM mh.MAHP_DMTS_ID
OR COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') IN ('1',
     '138533') -- 并发症(含术后,
    麻醉)
OR ( COALESCE(CAST(dx.ADMISSION_CONDITION_NO AS VARCHAR),
     '') = '4'
AND COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') IN ('6',
     '138538') ) -- 住院期间新发 且 其他诊断
OR ( COALESCE(CAST(dx.ADMISSION_CONDITION_NAME AS VARCHAR),
     '') = '无'
AND COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS VARCHAR),
     '') IN ('6',
     '138538') ) -- 住院期间新发 且 其他诊断
OR UPPER(REPLACE(CAST(COALESCE(dx.DIAGNOSIS_NO,
     '') AS VARCHAR),
     '.',
     '')) SIMILAR TO 'T81%'
)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
) r
) f
GROUP BY f.ENCOUNTER_ID,
     f.HOSP_SCOPE_SOID,
     f.SYS_SOID
;
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_99_final;
CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_99_final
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
RECORD_AT TIMESTAMP,
ADMIT_AT TIMESTAMP,
ADMIT_DEPT_ID varchar(64),
ADMIT_DEPT_NO varchar(32),
ADMIT_DEPT_NAME varchar(64),
DISCHARGE_AT TIMESTAMP,
DISCH_DEPT_ID varchar(64),
DISCH_DEPT_NO varchar(32),
DISCH_DEPT_NAME varchar(64),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128),
PROCEDURE_ID varchar(64),
PROCEDURE_AT TIMESTAMP,
TREAT_MODE_ID varchar(64),
TREAT_MODE_NO varchar(128),
TREAT_MODE_NAME varchar(256),
BSEED_TREAT_FLAG varchar(8),
TPS_PLAN_NO varchar(64),
TPS_PLAN_AT TIMESTAMP,
TARGET_VOLUME_CM3 numeric(9,
    2),
PRESCRIPTION_DOSE_GY numeric(9,
    2),
SEED_ACTIVITY_MBQ numeric(9,
    2),
POST_DOSIM_VERIFY_NO varchar(64),
POST_DOSIM_VERIFY_AT TIMESTAMP,
TUM_MAX_DIA_CM numeric(9,
    2),
META_LES_CNT numeric(9,
    2),
MAX_META_DIA_CM numeric(9,
    2),
KPS_SCORE numeric(9,
    2),
EXP_SURV_MON numeric(9,
    2),
COMPLICATION_NO varchar(64),
COMPL_OCCUR_TIME TIMESTAMP,
CMPL_TYPE_NO varchar(64),
CMPL_TYPE_NAME varchar(128),
CMPL_FLAG varchar(8),
LUNG_SOLI_TUM_FLAG varchar(8),
SUPERF_TUM_FLAG varchar(8),
BONE_ADJ_TUM_FLAG varchar(8),
PELV_SOLI_TUM_FLAG varchar(8),
ABD_ORG_TUM_FLAG varchar(8),
INTRA_CRA_TUM_FLAG varchar(8),
INTERV_OPER_FLAG varchar(8),
INDIC_CORR_FLAG varchar(8),
PRE_TPS_FIN_FLAG varchar(8),
POST_DOSI_VERI_FIN_FLAG varchar(8),
PUNC_MAIN_COMP_FLAG varchar(8),
PUNC_INFECT_FLAG varchar(8),
PUNC_BLEED_FLAG varchar(8),
PUNC_PNEU_FLAG varchar(8),
PUNC_NERVE_INJ_FLAG varchar(8),
RAD_MAIN_COMP_FLAG varchar(8),
RAD_SKIN_ULC_FLAG varchar(8),
RAD_PNEU_FLAG varchar(8),
RAD_MYEL_FLAG varchar(8),
RAD_CYST_FLAG varchar(8),
RAD_ENTER_FLAG varchar(8),
RAD_BRAIN_NEC_FLAG varchar(8),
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
INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_99_final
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
RECORD_AT,
ADMIT_AT,
ADMIT_DEPT_ID,
ADMIT_DEPT_NO,
ADMIT_DEPT_NAME,
DISCHARGE_AT,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
PROCEDURE_ID,
PROCEDURE_AT,
TREAT_MODE_ID,
TREAT_MODE_NO,
TREAT_MODE_NAME,
BSEED_TREAT_FLAG,
TPS_PLAN_NO,
TPS_PLAN_AT,
TARGET_VOLUME_CM3,
PRESCRIPTION_DOSE_GY,
SEED_ACTIVITY_MBQ,
POST_DOSIM_VERIFY_NO,
POST_DOSIM_VERIFY_AT,
TUM_MAX_DIA_CM,
META_LES_CNT,
MAX_META_DIA_CM,
KPS_SCORE,
EXP_SURV_MON,
COMPLICATION_NO,
COMPL_OCCUR_TIME,
CMPL_TYPE_NO,
CMPL_TYPE_NAME,
CMPL_FLAG,
LUNG_SOLI_TUM_FLAG,
SUPERF_TUM_FLAG,
BONE_ADJ_TUM_FLAG,
PELV_SOLI_TUM_FLAG,
ABD_ORG_TUM_FLAG,
INTRA_CRA_TUM_FLAG,
INTERV_OPER_FLAG,
INDIC_CORR_FLAG,
PRE_TPS_FIN_FLAG,
POST_DOSI_VERI_FIN_FLAG,
PUNC_MAIN_COMP_FLAG,
PUNC_INFECT_FLAG,
PUNC_BLEED_FLAG,
PUNC_PNEU_FLAG,
PUNC_NERVE_INJ_FLAG,
RAD_MAIN_COMP_FLAG,
RAD_SKIN_ULC_FLAG,
RAD_PNEU_FLAG,
RAD_MYEL_FLAG,
RAD_CYST_FLAG,
RAD_ENTER_FLAG,
RAD_BRAIN_NEC_FLAG,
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
COALESCE(p.PROCEDURE_AT,
     ie.first_admitted_to_ward_at) AS RECORD_AT,
     -- 记录时间
ie.first_admitted_to_ward_at AS ADMIT_AT,
     -- 入院时间
CAST(ie.adm_dept_id AS VARCHAR) AS ADMIT_DEPT_ID,
     -- 入院科室ID
adm_org.org_no AS ADMIT_DEPT_NO,
     -- 入院科室编号
adm_org.org_name AS ADMIT_DEPT_NAME,
     -- 入院科室名称
ie.discharged_from_hospital_at AS DISCHARGE_AT,
     -- 出院时间
CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
     -- 出院科室ID
cur_org.org_no AS DISCH_DEPT_NO,
     -- 出院科室编号
cur_org.org_name AS DISCH_DEPT_NAME,
     -- 出院科室名称
CAST(ie.discharged_from_hosp_by AS VARCHAR) AS ATTENDING_DOCTOR_ID,
     -- 主治医生ID
att.employee_no AS ATTENDING_DOCTOR_NO,
     -- 主治医生编号
att.employee_name AS ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
pdx.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主要诊断编号
pdx.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主要诊断名称
p.PROCEDURE_ID AS PROCEDURE_ID,
     -- 治疗操作ID
p.PROCEDURE_AT AS PROCEDURE_AT,
     -- 治疗执行时间
p.TREAT_MODE_ID AS TREAT_MODE_ID,
     -- 治疗方式ID
p.TREAT_MODE_NO AS TREAT_MODE_NO,
     -- 治疗方式编号
p.TREAT_MODE_NAME AS TREAT_MODE_NAME,
     -- 治疗方式名称
p.BSEED_TREAT_FLAG AS BSEED_TREAT_FLAG,
     -- 放射性粒子植入治疗标志
emr.TPS_PLAN_NO AS TPS_PLAN_NO,
     -- TPS_PLAN_NO
emr.TPS_PLAN_AT AS TPS_PLAN_AT,
     -- TPS_PLAN_AT
emr.TARGET_VOLUME_CM3 AS TARGET_VOLUME_CM3,
     -- TARGET_VOLUME_CM3
emr.PRESCRIPTION_DOSE_GY AS PRESCRIPTION_DOSE_GY,
     -- PRESCRIPTION_DOSE_GY
emr.SEED_ACTIVITY_MBQ AS SEED_ACTIVITY_MBQ,
     -- SEED_ACTIVITY_MBQ
emr.POST_DOSIM_VERIFY_NO AS POST_DOSIM_VERIFY_NO,
     -- POST_DOSIM_VERIFY_NO
emr.POST_DOSIM_VERIFY_AT AS POST_DOSIM_VERIFY_AT,
     -- POST_DOSIM_VERIFY_AT
emr.TUM_MAX_DIA_CM AS TUM_MAX_DIA_CM,
     -- TUM_MAX_DIA_CM
emr.META_LES_CNT AS META_LES_CNT,
     -- META_LES_CNT
emr.MAX_META_DIA_CM AS MAX_META_DIA_CM,
     -- MAX_META_DIA_CM
emr.KPS_SCORE AS KPS_SCORE,
     -- KPS_SCORE
emr.EXP_SURV_MON AS EXP_SURV_MON,
     -- EXP_SURV_MON
cx.COMPLICATION_NO AS COMPLICATION_NO,
     -- COMPLICATION_NO
cx.COMPL_OCCUR_TIME AS COMPL_OCCUR_TIME,
     -- COMPL_OCCUR_TIME
cx.CMPL_TYPE_NO AS CMPL_TYPE_NO,
     -- CMPL_TYPE_NO
cx.CMPL_TYPE_NAME AS CMPL_TYPE_NAME,
     -- CMPL_TYPE_NAME
cx.CMPL_FLAG AS CMPL_FLAG,
     -- CMPL_FLAG
pdx.LUNG_SOLI_TUM_FLAG AS LUNG_SOLI_TUM_FLAG,
     -- LUNG_SOLI_TUM_FLAG
pdx.SUPERF_TUM_FLAG AS SUPERF_TUM_FLAG,
     -- SUPERF_TUM_FLAG
pdx.BONE_ADJ_TUM_FLAG AS BONE_ADJ_TUM_FLAG,
     -- BONE_ADJ_TUM_FLAG
pdx.PELV_SOLI_TUM_FLAG AS PELV_SOLI_TUM_FLAG,
     -- PELV_SOLI_TUM_FLAG
pdx.ABD_ORG_TUM_FLAG AS ABD_ORG_TUM_FLAG,
     -- ABD_ORG_TUM_FLAG
pdx.INTRA_CRA_TUM_FLAG AS INTRA_CRA_TUM_FLAG,
     -- INTRA_CRA_TUM_FLAG
emr.INTERV_OPER_FLAG AS INTERV_OPER_FLAG,
     -- INTERV_OPER_FLAG
emr.INDIC_CORR_FLAG AS INDIC_CORR_FLAG,
     -- INDIC_CORR_FLAG
emr.PRE_TPS_FIN_FLAG AS PRE_TPS_FIN_FLAG,
     -- PRE_TPS_FIN_FLAG
emr.POST_DOSI_VERI_FIN_FLAG AS POST_DOSI_VERI_FIN_FLAG,
     -- POST_DOSI_VERI_FIN_FLAG
cx.PUNC_MAIN_COMP_FLAG AS PUNC_MAIN_COMP_FLAG,
     -- PUNC_MAIN_COMP_FLAG
cx.PUNC_INFECT_FLAG AS PUNC_INFECT_FLAG,
     -- PUNC_INFECT_FLAG
cx.PUNC_BLEED_FLAG AS PUNC_BLEED_FLAG,
     -- PUNC_BLEED_FLAG
cx.PUNC_PNEU_FLAG AS PUNC_PNEU_FLAG,
     -- PUNC_PNEU_FLAG
cx.PUNC_NERVE_INJ_FLAG AS PUNC_NERVE_INJ_FLAG,
     -- PUNC_NERVE_INJ_FLAG
cx.RAD_MAIN_COMP_FLAG AS RAD_MAIN_COMP_FLAG,
     -- RAD_MAIN_COMP_FLAG
cx.RAD_SKIN_ULC_FLAG AS RAD_SKIN_ULC_FLAG,
     -- RAD_SKIN_ULC_FLAG
cx.RAD_PNEU_FLAG AS RAD_PNEU_FLAG,
     -- RAD_PNEU_FLAG
cx.RAD_MYEL_FLAG AS RAD_MYEL_FLAG,
     -- RAD_MYEL_FLAG
cx.RAD_CYST_FLAG AS RAD_CYST_FLAG,
     -- RAD_CYST_FLAG
cx.RAD_ENTER_FLAG AS RAD_ENTER_FLAG,
     -- RAD_ENTER_FLAG
cx.RAD_BRAIN_NEC_FLAG AS RAD_BRAIN_NEC_FLAG,
     -- RAD_BRAIN_NEC_FLAG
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
COALESCE(ie.modified_at,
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
FROM tmp.tmp_rad_impl_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_proc p
ON m.ENCOUNTER_ID = p.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID 
AND m.SYS_SOID = p.SYS_SOID
LEFT JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_pdx pdx
ON m.ENCOUNTER_ID = pdx.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = pdx.HOSP_SCOPE_SOID 
AND m.SYS_SOID = pdx.SYS_SOID
LEFT JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_emr emr
ON m.ENCOUNTER_ID = emr.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID 
AND m.SYS_SOID = emr.SYS_SOID
LEFT JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_cx cx
ON m.ENCOUNTER_ID = cx.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = cx.HOSP_SCOPE_SOID 
AND m.SYS_SOID = cx.SYS_SOID
LEFT JOIN ods_win60.organization adm_org ON ie.adm_dept_id = adm_org.org_id
LEFT JOIN ods_win60.organization cur_org ON ie.current_dept_id = cur_org.org_id
LEFT JOIN ods_win60.employee_info att ON ie.discharged_from_hosp_by = att.employee_id 
AND ie.hospital_soid = att.hospital_soid
LEFT JOIN public.value_set enc_type_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND m.HOSP_SCOPE_SOID IS NOT NULL
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
;
DELETE 
FROM public.RAD_IMPL_QCTAG_SURG_RPT t
USING tmp.tmp_rad_impl_qctag_surg_rpt_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.RAD_IMPL_QCTAG_SURG_RPT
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
RECORD_AT,
     -- 记录时间
ADMIT_AT,
     -- 入院时间
ADMIT_DEPT_ID,
     -- 入院科室ID
ADMIT_DEPT_NO,
     -- 入院科室编号
ADMIT_DEPT_NAME,
     -- 入院科室名称
DISCHARGE_AT,
     -- 出院时间
DISCH_DEPT_ID,
     -- 出院科室ID
DISCH_DEPT_NO,
     -- 出院科室编号
DISCH_DEPT_NAME,
     -- 出院科室名称
ATTENDING_DOCTOR_ID,
     -- 主治医生ID
ATTENDING_DOCTOR_NO,
     -- 主治医生编号
ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
PRIMARY_DIAG_NO,
     -- 主要诊断编号
PRIMARY_DIAG_NAME,
     -- 主要诊断名称
PROCEDURE_ID,
     -- 治疗操作ID
PROCEDURE_AT,
     -- 治疗执行时间
TREAT_MODE_ID,
     -- 治疗方式ID
TREAT_MODE_NO,
     -- 治疗方式编号
TREAT_MODE_NAME,
     -- 治疗方式名称
BSEED_TREAT_FLAG,
     -- 放射性粒子植入治疗标志
TPS_PLAN_NO,
     -- TPS_PLAN_NO
TPS_PLAN_AT,
     -- TPS_PLAN_AT
TARGET_VOLUME_CM3,
     -- TARGET_VOLUME_CM3
PRESCRIPTION_DOSE_GY,
     -- PRESCRIPTION_DOSE_GY
SEED_ACTIVITY_MBQ,
     -- SEED_ACTIVITY_MBQ
POST_DOSIM_VERIFY_NO,
     -- POST_DOSIM_VERIFY_NO
POST_DOSIM_VERIFY_AT,
     -- POST_DOSIM_VERIFY_AT
TUM_MAX_DIA_CM,
     -- TUM_MAX_DIA_CM
META_LES_CNT,
     -- META_LES_CNT
MAX_META_DIA_CM,
     -- MAX_META_DIA_CM
KPS_SCORE,
     -- KPS_SCORE
EXP_SURV_MON,
     -- EXP_SURV_MON
COMPLICATION_NO,
     -- COMPLICATION_NO
COMPL_OCCUR_TIME,
     -- COMPL_OCCUR_TIME
CMPL_TYPE_NO,
     -- CMPL_TYPE_NO
CMPL_TYPE_NAME,
     -- CMPL_TYPE_NAME
CMPL_FLAG,
     -- CMPL_FLAG
LUNG_SOLI_TUM_FLAG,
     -- LUNG_SOLI_TUM_FLAG
SUPERF_TUM_FLAG,
     -- SUPERF_TUM_FLAG
BONE_ADJ_TUM_FLAG,
     -- BONE_ADJ_TUM_FLAG
PELV_SOLI_TUM_FLAG,
     -- PELV_SOLI_TUM_FLAG
ABD_ORG_TUM_FLAG,
     -- ABD_ORG_TUM_FLAG
INTRA_CRA_TUM_FLAG,
     -- INTRA_CRA_TUM_FLAG
INTERV_OPER_FLAG,
     -- INTERV_OPER_FLAG
INDIC_CORR_FLAG,
     -- INDIC_CORR_FLAG
PRE_TPS_FIN_FLAG,
     -- PRE_TPS_FIN_FLAG
POST_DOSI_VERI_FIN_FLAG,
     -- POST_DOSI_VERI_FIN_FLAG
PUNC_MAIN_COMP_FLAG,
     -- PUNC_MAIN_COMP_FLAG
PUNC_INFECT_FLAG,
     -- PUNC_INFECT_FLAG
PUNC_BLEED_FLAG,
     -- PUNC_BLEED_FLAG
PUNC_PNEU_FLAG,
     -- PUNC_PNEU_FLAG
PUNC_NERVE_INJ_FLAG,
     -- PUNC_NERVE_INJ_FLAG
RAD_MAIN_COMP_FLAG,
     -- RAD_MAIN_COMP_FLAG
RAD_SKIN_ULC_FLAG,
     -- RAD_SKIN_ULC_FLAG
RAD_PNEU_FLAG,
     -- RAD_PNEU_FLAG
RAD_MYEL_FLAG,
     -- RAD_MYEL_FLAG
RAD_CYST_FLAG,
     -- RAD_CYST_FLAG
RAD_ENTER_FLAG,
     -- RAD_ENTER_FLAG
RAD_BRAIN_NEC_FLAG,
     -- RAD_BRAIN_NEC_FLAG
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
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
     -- 入院科室ID
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
     -- 入院科室编号
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
     -- 入院科室名称
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室ID
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编号
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
     -- 主治医生ID
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
     -- 主治医生编号
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主要诊断编号
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主要诊断名称
f.PROCEDURE_ID AS PROCEDURE_ID,
     -- 治疗操作ID
f.PROCEDURE_AT AS PROCEDURE_AT,
     -- 治疗执行时间
f.TREAT_MODE_ID AS TREAT_MODE_ID,
     -- 治疗方式ID
f.TREAT_MODE_NO AS TREAT_MODE_NO,
     -- 治疗方式编号
f.TREAT_MODE_NAME AS TREAT_MODE_NAME,
     -- 治疗方式名称
f.BSEED_TREAT_FLAG AS BSEED_TREAT_FLAG,
     -- 放射性粒子植入治疗标志
f.TPS_PLAN_NO AS TPS_PLAN_NO,
     -- TPS_PLAN_NO
f.TPS_PLAN_AT AS TPS_PLAN_AT,
     -- TPS_PLAN_AT
f.TARGET_VOLUME_CM3 AS TARGET_VOLUME_CM3,
     -- TARGET_VOLUME_CM3
f.PRESCRIPTION_DOSE_GY AS PRESCRIPTION_DOSE_GY,
     -- PRESCRIPTION_DOSE_GY
f.SEED_ACTIVITY_MBQ AS SEED_ACTIVITY_MBQ,
     -- SEED_ACTIVITY_MBQ
f.POST_DOSIM_VERIFY_NO AS POST_DOSIM_VERIFY_NO,
     -- POST_DOSIM_VERIFY_NO
f.POST_DOSIM_VERIFY_AT AS POST_DOSIM_VERIFY_AT,
     -- POST_DOSIM_VERIFY_AT
f.TUM_MAX_DIA_CM AS TUM_MAX_DIA_CM,
     -- TUM_MAX_DIA_CM
f.META_LES_CNT AS META_LES_CNT,
     -- META_LES_CNT
f.MAX_META_DIA_CM AS MAX_META_DIA_CM,
     -- MAX_META_DIA_CM
f.KPS_SCORE AS KPS_SCORE,
     -- KPS_SCORE
f.EXP_SURV_MON AS EXP_SURV_MON,
     -- EXP_SURV_MON
f.COMPLICATION_NO AS COMPLICATION_NO,
     -- COMPLICATION_NO
f.COMPL_OCCUR_TIME AS COMPL_OCCUR_TIME,
     -- COMPL_OCCUR_TIME
f.CMPL_TYPE_NO AS CMPL_TYPE_NO,
     -- CMPL_TYPE_NO
f.CMPL_TYPE_NAME AS CMPL_TYPE_NAME,
     -- CMPL_TYPE_NAME
f.CMPL_FLAG AS CMPL_FLAG,
     -- CMPL_FLAG
f.LUNG_SOLI_TUM_FLAG AS LUNG_SOLI_TUM_FLAG,
     -- LUNG_SOLI_TUM_FLAG
f.SUPERF_TUM_FLAG AS SUPERF_TUM_FLAG,
     -- SUPERF_TUM_FLAG
f.BONE_ADJ_TUM_FLAG AS BONE_ADJ_TUM_FLAG,
     -- BONE_ADJ_TUM_FLAG
f.PELV_SOLI_TUM_FLAG AS PELV_SOLI_TUM_FLAG,
     -- PELV_SOLI_TUM_FLAG
f.ABD_ORG_TUM_FLAG AS ABD_ORG_TUM_FLAG,
     -- ABD_ORG_TUM_FLAG
f.INTRA_CRA_TUM_FLAG AS INTRA_CRA_TUM_FLAG,
     -- INTRA_CRA_TUM_FLAG
f.INTERV_OPER_FLAG AS INTERV_OPER_FLAG,
     -- INTERV_OPER_FLAG
f.INDIC_CORR_FLAG AS INDIC_CORR_FLAG,
     -- INDIC_CORR_FLAG
f.PRE_TPS_FIN_FLAG AS PRE_TPS_FIN_FLAG,
     -- PRE_TPS_FIN_FLAG
f.POST_DOSI_VERI_FIN_FLAG AS POST_DOSI_VERI_FIN_FLAG,
     -- POST_DOSI_VERI_FIN_FLAG
f.PUNC_MAIN_COMP_FLAG AS PUNC_MAIN_COMP_FLAG,
     -- PUNC_MAIN_COMP_FLAG
f.PUNC_INFECT_FLAG AS PUNC_INFECT_FLAG,
     -- PUNC_INFECT_FLAG
f.PUNC_BLEED_FLAG AS PUNC_BLEED_FLAG,
     -- PUNC_BLEED_FLAG
f.PUNC_PNEU_FLAG AS PUNC_PNEU_FLAG,
     -- PUNC_PNEU_FLAG
f.PUNC_NERVE_INJ_FLAG AS PUNC_NERVE_INJ_FLAG,
     -- PUNC_NERVE_INJ_FLAG
f.RAD_MAIN_COMP_FLAG AS RAD_MAIN_COMP_FLAG,
     -- RAD_MAIN_COMP_FLAG
f.RAD_SKIN_ULC_FLAG AS RAD_SKIN_ULC_FLAG,
     -- RAD_SKIN_ULC_FLAG
f.RAD_PNEU_FLAG AS RAD_PNEU_FLAG,
     -- RAD_PNEU_FLAG
f.RAD_MYEL_FLAG AS RAD_MYEL_FLAG,
     -- RAD_MYEL_FLAG
f.RAD_CYST_FLAG AS RAD_CYST_FLAG,
     -- RAD_CYST_FLAG
f.RAD_ENTER_FLAG AS RAD_ENTER_FLAG,
     -- RAD_ENTER_FLAG
f.RAD_BRAIN_NEC_FLAG AS RAD_BRAIN_NEC_FLAG,
     -- RAD_BRAIN_NEC_FLAG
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
FROM tmp.tmp_rad_impl_qctag_surg_rpt_99_final f
;
```

