# 作业: 病案管理专业_60 - SQL脚本

共 2 个子作业

## 子作业 1 (job500790493769623555 - MAHP_QCTAG_ARCHIVE_60)

目标表：PUBLIC.MAHP_QCTAG_ARCHIVE


```sql
-- ============================================================
-- MAHP_QCTAG_ARCHIVE 病案管理 HDW 抽取脚本
-- 目标表: public.MAHP_QCTAG_ARCHIVE
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_ris）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径: outputs/01 质量指标核查协作_病案管理ODS_SQL补全.xlsx 病案管理页 ODS_SQL 列（2026-11-24 校验版）
-- 生成: hdw-etl-generator 通用ETL抽取模板规则
-- 优化: 2026-11-30（修复 Greenplum 段 OOM：failed to acquire resources / Out of memory）
--   1) 主临时表增量捕获原为 55 分支单条 
UNION，执行计划 271 个 slice；拆为 4 条分组 INSERT
--      落到轻量变更表 tmp_mahp_qctag_archive_chg，再 1 条语句回连主表做院区/机构映射，slice 数降到几十；
--   2) 13-03 偏移维表、20-10 规则维表改为 DISTRIBUTED REPLICATED，并以显式 ON 条件替代 CROSS 
JOIN；
--   3) 新增变更表落表后 ANALYZE，避免无统计导致执行计划选错连接方式。
-- ============================================================
-- ============================================================
-- 2026-12-01 医技表 HDW 切换说明（ODS 域 -> public HDW 中间表）
-- ------------------------------------------------------------
-- 1) 已切换：
--    ods_win60.medtech_report               -> public.medtech_ris_report / public.medtech_mis_report
--    ods_win60.medtech_report_type          -> public.medtech_dict_rpt_type
--    ods_win60.medtech_ris_report_result    -> public.medtech_ris_report_result
--    ods_win60.medtech_mis_report           -> public.medtech_mis_report_result
--    ods_win60.medtech_report_clinical_order-> public.medtech_ris_rpt_x_clin_order（仅变更识别；报告-医嘱关联改用 clin_order_item_no）
--    ods_wn_ris.exam_charge_item/exam_task  -> public.medtech_ris_report
-- 2) 字段映射（依据 DF“WiNEX-检查信息 / 5X-检查6.0 / 5X-检验6.0”抽取脚本）：
--    medtech_rpt_name -> medtech_rpt_title；ext_medtech_rpt_name -> exam_ext_name
--    release_at -> public_at（RIS）/ publish_at（MIS）
--    medtech_rpt_status 仍取 432962/436610/867698
--    lake_modified_at -> modified_at；lake_del_flag -> is_del
--    exam_position/pathology_diagnosis_desc -> medtech_ris_report_result.exam_position/exam_findings
--    exam_order_item_no -> clin_order_item_no；register_at -> sign_at
-- 3) 待确认 / HDW 缺失字段（保留等价兜底逻辑）：
--    a) medtech_report_clinical_order.exec_order_id 在 HDW 关系表中无对应字段；
--       改用 report.clin_order_item_no 直连 inp_cli_order_item.cli_order_item_id。
--    b) medtech_report_type.medtech_rpt_type_alias / ext_medtech_report_type_name / medtech_class_code
--       未进入 medtech_dict_rpt_type；类别识别改用 type_name + medtech_rpt_title + exam_ext_name。
--    c) medtech_report.medtech_class_code 在 HDW 无对应字段；按目标表（RIS/MIS）天然分域，取消该过滤。
--    d) medtech_report.pathology_diagnosis_desc / exam_position 已下沉到结果表，见第 2 条。
-- ============================================================
-- >>> core_main.sql
-- 主临时表：捕获参与源表增量对应的病案首页 key，并映射院区/机构
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_main;
CREATE TABLE tmp.tmp_mahp_qctag_archive_main
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID varchar(64),
HOSPITAL_SOID_SRC numeric,
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
-- ---------------------------------------------------------------------
-- 增量候选捕获（拆分版）
-- 说明：原实现把 55 个来源分支合并成 1 条 
UNION 语句，执行计划产生 271 个 slice。
--       Greenplum 在创建 gang 时按 slice 预留 vmem，超过资源组内存配额后报
--       "failed to acquire resources on one or more segments / Out of memory"。
--       这里先按来源分组，把发生变化的 (encounter_id,
     hospital_soid) 落到轻量变更表，
--       再一次性回连 mahp_dmts_main 做院区/机构映射；单条语句 slice 数控制在几十以内。
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_chg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_chg
(
ENCOUNTER_ID numeric,
HOSPITAL_SOID numeric
) DISTRIBUTED REPLICATED;
-- 1) 主表 + 直接带 encounter_id/hospital_soid 的来源表：只做单表增量扫描
INSERT INTO tmp.tmp_mahp_qctag_archive_chg
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL
AND hm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t
WHERE t.modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t
WHERE t.modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME};
-- 2) 病案首页子表（按 mahp_dmts_id 关联主表）
INSERT INTO tmp.tmp_mahp_qctag_archive_chg
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid
WHERE x.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid
WHERE x.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid
WHERE x.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid
WHERE x.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid
WHERE x.lake_modified_at >= ${QCTAG_INCREMENT_TIME};
-- 3) 两级关联来源：由带 encounter_id 的业务表出发，关联下游明细表判断增量
INSERT INTO tmp.tmp_mahp_qctag_archive_chg
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT rhb2.encounter_id,
     rhb2.hospital_soid
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid
WHERE ea1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR rhb2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid
WHERE pa1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR pl2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid
WHERE emp1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ipa2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid
WHERE mrr1.modified_at >= ${QCTAG_INCREMENT_TIME}
OR mr2.modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid
WHERE mis1.modified_at >= ${QCTAG_INCREMENT_TIME}
OR mr3.modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid
WHERE mro1.modified_at >= ${QCTAG_INCREMENT_TIME}
OR mr4.modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid
WHERE eoi1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ci2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid
WHERE epr1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ci3.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR eoi2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid
WHERE ear1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ci4.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR eoi3.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR epr2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid
WHERE md1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ci5.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR eoi4.lake_modified_at >= ${QCTAG_INCREMENT_TIME};
-- 4) 两级关联来源（续）：医嘱/账单/质控等下游明细表
INSERT INTO tmp.tmp_mahp_qctag_archive_chg
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT co2.encounter_id,
     co2.hospital_soid
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid
WHERE oto1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR co2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid
WHERE oti1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR co3.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oto2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid
WHERE pos1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ci6.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid
WHERE oie1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ci7.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid
WHERE ibdd1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ibd2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid
WHERE chg1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ibd3.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid
WHERE chc1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ibd4.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid
WHERE qcs1.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR qcb2.lake_modified_at >= ${QCTAG_INCREMENT_TIME};
ANALYZE tmp.tmp_mahp_qctag_archive_chg;
-- 5) 变更 key 去重后回连主表，映射院区/机构，写入主临时表
INSERT INTO tmp.tmp_mahp_qctag_archive_main
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID,
HOSPITAL_SOID_SRC,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
hm.encounter_id AS MAHP_ID_SRC,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
hm.hospital_soid AS HOSPITAL_SOID_SRC,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM tmp.tmp_mahp_qctag_archive_chg
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
LEFT JOIN public.basedata_organization hos
ON CAST(hm.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(hm.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE hm.encounter_id IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_main_key
ON tmp.tmp_mahp_qctag_archive_main (MAHP_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
CREATE INDEX idx_tmp_mahp_qctag_archive_main_ods_key
ON tmp.tmp_mahp_qctag_archive_main (MAHP_ID_SRC,
     HOSPITAL_SOID_SRC);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_hm_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_hm_cand
(
MAHP_ID varchar(64),
MAHP_DMTS_ID numeric,
HOSPITAL_SOID_SRC numeric,
ADMITTED_AT timestamp,
DISCHARGED_AT timestamp,
DISCHARGED_DATE timestamp,
MAHP_NO varchar(32),
INPATIENT_COUNT numeric,
INPAT_SEQ_NO varchar(64),
MAHP_ARCHIVED_NO varchar(32),
PERSON_ID numeric,
FULL_NAME varchar(256),
ADMITTED_DEPT_ID numeric,
ADMITTED_DEPT_NO varchar(32),
ADMITTED_DEPT_NAME varchar(128),
DISCHARGED_DEPT_ID numeric,
DISCHARGED_DEPT_NO varchar(32),
DISCHARGED_DEPT_NAME varchar(128),
DISCHARGE_TYPE_CODE numeric,
DISCHARGE_TYPE_NAME varchar(128),
PATIENT_INPAT_STATUS numeric,
MAHP_STATUS numeric,
PAPERLESS_ARCHIVED_FLAG numeric,
FIRST_SUBMIT_AT timestamp,
QC_AT timestamp,
CODER_ID numeric,
CODER_NAME varchar(128),
LAKE_MODIFIED_AT timestamp,
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_hm_cand
(
MAHP_ID,
MAHP_DMTS_ID,
HOSPITAL_SOID_SRC,
ADMITTED_AT,
DISCHARGED_AT,
DISCHARGED_DATE,
MAHP_NO,
INPATIENT_COUNT,
INPAT_SEQ_NO,
MAHP_ARCHIVED_NO,
PERSON_ID,
FULL_NAME,
ADMITTED_DEPT_ID,
ADMITTED_DEPT_NO,
ADMITTED_DEPT_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
DISCHARGE_TYPE_CODE,
DISCHARGE_TYPE_NAME,
PATIENT_INPAT_STATUS,
MAHP_STATUS,
PAPERLESS_ARCHIVED_FLAG,
FIRST_SUBMIT_AT,
QC_AT,
CODER_ID,
CODER_NAME,
LAKE_MODIFIED_AT,
RN
)
SELECT
m.MAHP_ID,
hm.mahp_dmts_id,
hm.hospital_soid,
COALESCE(hm.admitted_at,
     hm.admitted_date),
COALESCE(hm.discharged_at,
     hm.discharged_date),
hm.discharged_date,
hm.mahp_no,
hm.inpatient_count,
hm.inpat_seq_no,
hm.mahp_archived_no,
hm.person_id,
hm.full_name,
hm.admitted_dept_id,
hm.admitted_dept_no,
hm.admitted_dept_name,
hm.discharged_dept_id,
hm.discharged_dept_no,
hm.discharged_dept_name,
hm.discharge_type_code,
hm.discharge_type_name,
hm.patient_inpat_status,
hm.mahp_status,
hm.paperless_archived_flag,
hm.first_submit_at,
hm.qc_at,
hm.coder_id,
hm.coder_name,
hm.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0;
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_hm;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_hm
(
MAHP_ID varchar(64),
MAHP_DMTS_ID numeric,
HOSPITAL_SOID_SRC numeric,
ADMITTED_AT timestamp,
DISCHARGED_AT timestamp,
DISCHARGED_DATE timestamp,
MAHP_NO varchar(32),
INPATIENT_COUNT numeric,
INPAT_SEQ_NO varchar(64),
MAHP_ARCHIVED_NO varchar(32),
PERSON_ID numeric,
FULL_NAME varchar(256),
ADMITTED_DEPT_ID numeric,
ADMITTED_DEPT_NO varchar(32),
ADMITTED_DEPT_NAME varchar(128),
DISCHARGED_DEPT_ID numeric,
DISCHARGED_DEPT_NO varchar(32),
DISCHARGED_DEPT_NAME varchar(128),
DISCHARGE_TYPE_CODE numeric,
DISCHARGE_TYPE_NAME varchar(128),
PATIENT_INPAT_STATUS numeric,
MAHP_STATUS numeric,
PAPERLESS_ARCHIVED_FLAG numeric,
FIRST_SUBMIT_AT timestamp,
QC_AT timestamp,
CODER_ID numeric,
CODER_NAME varchar(128),
LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_hm
(
MAHP_ID,
MAHP_DMTS_ID,
HOSPITAL_SOID_SRC,
ADMITTED_AT,
DISCHARGED_AT,
DISCHARGED_DATE,
MAHP_NO,
INPATIENT_COUNT,
INPAT_SEQ_NO,
MAHP_ARCHIVED_NO,
PERSON_ID,
FULL_NAME,
ADMITTED_DEPT_ID,
ADMITTED_DEPT_NO,
ADMITTED_DEPT_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
DISCHARGE_TYPE_CODE,
DISCHARGE_TYPE_NAME,
PATIENT_INPAT_STATUS,
MAHP_STATUS,
PAPERLESS_ARCHIVED_FLAG,
FIRST_SUBMIT_AT,
QC_AT,
CODER_ID,
CODER_NAME,
LAKE_MODIFIED_AT
)
SELECT
c.MAHP_ID,
c.MAHP_DMTS_ID,
c.HOSPITAL_SOID_SRC,
c.ADMITTED_AT,
c.DISCHARGED_AT,
c.DISCHARGED_DATE,
c.MAHP_NO,
c.INPATIENT_COUNT,
c.INPAT_SEQ_NO,
c.MAHP_ARCHIVED_NO,
c.PERSON_ID,
c.FULL_NAME,
c.ADMITTED_DEPT_ID,
c.ADMITTED_DEPT_NO,
c.ADMITTED_DEPT_NAME,
c.DISCHARGED_DEPT_ID,
c.DISCHARGED_DEPT_NO,
c.DISCHARGED_DEPT_NAME,
c.DISCHARGE_TYPE_CODE,
c.DISCHARGE_TYPE_NAME,
c.PATIENT_INPAT_STATUS,
c.MAHP_STATUS,
c.PAPERLESS_ARCHIVED_FLAG,
c.FIRST_SUBMIT_AT,
c.QC_AT,
c.CODER_ID,
c.CODER_NAME,
c.LAKE_MODIFIED_AT
FROM tmp.tmp_mahp_qctag_archive_00_hm_cand c
WHERE
c.RN = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_hm_key
ON tmp.tmp_mahp_qctag_archive_00_hm (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_rhb_text;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_rhb_text
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
INP_RHB_RECORD_ID varchar(50),
SEALED_AT timestamp,
CURRENT_INP_EMR_ARCHIVE_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_rhb_text
(
MAHP_ID,
HOSPITAL_SOID_SRC,
INP_RHB_RECORD_ID,
SEALED_AT,
CURRENT_INP_EMR_ARCHIVE_ID
)
SELECT
m.MAHP_ID,
rhb.hospital_soid,
CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID,
rhb.sealed_at,
rhb.current_inp_emr_archive_id
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_rhb_text_key
ON tmp.tmp_mahp_qctag_archive_00_rhb_text (MAHP_ID);
CREATE INDEX idx_tmp_mahp_qctag_archive_00_rhb_text_rhb
ON tmp.tmp_mahp_qctag_archive_00_rhb_text (INP_RHB_RECORD_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_arch_pl;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_arch_pl
(
MAHP_ID varchar(64),
ARCHIVED_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_arch_pl
(
MAHP_ID,
ARCHIVED_AT
)
SELECT
m.MAHP_ID,
MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_arch_pl_key
ON tmp.tmp_mahp_qctag_archive_00_arch_pl (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_arch_emr;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_arch_emr
(
MAHP_ID varchar(64),
ARCHIVED_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_arch_emr
(
MAHP_ID,
ARCHIVED_AT
)
SELECT
t.MAHP_ID,
MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM tmp.tmp_mahp_qctag_archive_00_rhb_text t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_arch_emr_key
ON tmp.tmp_mahp_qctag_archive_00_arch_emr (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_arch;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_arch
(
MAHP_ID varchar(64),
ARCHIVED_AT timestamp,
IS_ARCHIVED smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_arch
(
MAHP_ID,
ARCHIVED_AT,
IS_ARCHIVED
)
SELECT
m.MAHP_ID,
CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_arch_pl p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_arch_emr e
ON m.MAHP_ID = e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_arch_key
ON tmp.tmp_mahp_qctag_archive_00_arch (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_doc_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_doc_cand
(
MAHP_ID varchar(64),
EMPLOYEE_ID numeric,
EMPLOYEE_NO varchar(64),
EMPLOYEE_NAME varchar(128),
PARTICIPANT_AT timestamp,
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_doc_cand
(
MAHP_ID,
EMPLOYEE_ID,
EMPLOYEE_NO,
EMPLOYEE_NAME,
PARTICIPANT_AT,
RN
)
SELECT
m.MAHP_ID,
ip.employee_id,
emp.employee_no,
CAST(LEFT(emp.employee_name,
     128) AS VARCHAR) AS EMPLOYEE_NAME,
ip.participant_at,
ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY ip.participant_at DESC NULLS LAST,
     ip.inpat_participant_id DESC
) AS RN
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_participant ip
ON m.MAHP_ID_SRC = ip.encounter_id
AND ip.inpat_participant_type_code = 1000096
AND ip.is_del = 0
LEFT JOIN ods_win60.employee_info emp
ON ip.employee_id = emp.employee_id
WHERE
COALESCE(ip.lake_del_flag,
     0) = 0;
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_doc
(
MAHP_ID varchar(64),
EMPLOYEE_ID numeric,
EMPLOYEE_NO varchar(64),
EMPLOYEE_NAME varchar(128)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_doc
(
MAHP_ID,
EMPLOYEE_ID,
EMPLOYEE_NO,
EMPLOYEE_NAME
)
SELECT
c.MAHP_ID,
c.EMPLOYEE_ID,
c.EMPLOYEE_NO,
c.EMPLOYEE_NAME
FROM tmp.tmp_mahp_qctag_archive_00_doc_cand c
WHERE
c.RN = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_doc_key
ON tmp.tmp_mahp_qctag_archive_00_doc (MAHP_ID);
-- >>> core_dims.sql
-- 00 患者人口学信息（病案首页患者表优先，住院就诊表兜底）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_patient_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_patient_raw
(
MAHP_ID varchar(64),
BIRTH_DATE timestamp,
GENDER_CODE numeric,
SRC_RANK integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_patient_raw
(
MAHP_ID,
BIRTH_DATE,
GENDER_CODE,
SRC_RANK
)
SELECT
m.MAHP_ID,
pt.birth_date,
pt.gender_code,
1 AS SRC_RANK
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_patient pt
ON h.MAHP_DMTS_ID = pt.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = pt.hospital_soid
WHERE
COALESCE(pt.is_del,
     0) = 0
AND COALESCE(pt.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.MAHP_ID,
ie.birth_date,
ie.gender_code,
2 AS SRC_RANK
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
WHERE
COALESCE(ie.is_del,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0;
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_patient_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_patient_cand
(
MAHP_ID varchar(64),
BIRTH_DATE timestamp,
GENDER_CODE numeric,
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_patient_cand
(
MAHP_ID,
BIRTH_DATE,
GENDER_CODE,
RN
)
SELECT
r.MAHP_ID,
r.BIRTH_DATE,
r.GENDER_CODE,
ROW_NUMBER() OVER (
PARTITION BY r.MAHP_ID
ORDER BY r.SRC_RANK ASC
) AS RN
FROM tmp.tmp_mahp_qctag_archive_00_patient_raw r;
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_patient;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_patient
(
MAHP_ID varchar(64),
BIRTH_DATE timestamp,
GENDER_CODE numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_patient
(
MAHP_ID,
BIRTH_DATE,
GENDER_CODE
)
SELECT
c.MAHP_ID,
c.BIRTH_DATE,
c.GENDER_CODE
FROM tmp.tmp_mahp_qctag_archive_00_patient_cand c
WHERE
c.RN = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_patient_key
ON tmp.tmp_mahp_qctag_archive_00_patient (MAHP_ID);
-- 00 就诊类型字典（门诊就诊表与住院就诊表两条来源，字典值域 97746，住院缺省 145235）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_enc_type_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_enc_type_raw
(
MAHP_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
SRC_RANK integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_enc_type_raw
(
MAHP_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
SRC_RANK
)
SELECT
m.MAHP_ID,
CAST(A.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
D.value_no AS ENCOUNTER_TYPE_NO,
D.value_desc AS ENCOUNTER_TYPE_NAME,
1 AS SRC_RANK
FROM ods_win60.outpatient_encounter A
INNER JOIN tmp.tmp_mahp_qctag_archive_main m
ON m.MAHP_ID_SRC = A.encounter_id
AND m.HOSPITAL_SOID_SRC = A.hospital_soid
LEFT JOIN public.value_set D
ON CAST(A.encounter_type_code AS VARCHAR) = D.value_id
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.MAHP_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
E.value_no AS ENCOUNTER_TYPE_NO,
E.value_desc AS ENCOUNTER_TYPE_NAME,
2 AS SRC_RANK
FROM ods_win60.inpatient_encounter ie
INNER JOIN tmp.tmp_mahp_qctag_archive_main m
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN public.value_set E
ON CAST(ie.encounter_type_code AS VARCHAR) = E.value_id
WHERE
COALESCE(ie.is_del,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.MAHP_ID,
'145235' AS ENCOUNTER_TYPE_CODE,
F.value_no AS ENCOUNTER_TYPE_NO,
F.value_desc AS ENCOUNTER_TYPE_NAME,
3 AS SRC_RANK
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN public.value_set F
ON '145235' = F.value_id;
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_enc_type_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_enc_type_cand
(
MAHP_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_enc_type_cand
(
MAHP_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
RN
)
SELECT
r.MAHP_ID,
r.ENCOUNTER_TYPE_CODE,
r.ENCOUNTER_TYPE_NO,
r.ENCOUNTER_TYPE_NAME,
ROW_NUMBER() OVER (
PARTITION BY r.MAHP_ID
ORDER BY r.SRC_RANK ASC
) AS RN
FROM tmp.tmp_mahp_qctag_archive_00_enc_type_raw r;
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_enc_type;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_enc_type
(
MAHP_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_enc_type
(
MAHP_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME
)
SELECT
c.MAHP_ID,
c.ENCOUNTER_TYPE_CODE,
c.ENCOUNTER_TYPE_NO,
c.ENCOUNTER_TYPE_NAME
FROM tmp.tmp_mahp_qctag_archive_00_enc_type_cand c
WHERE
c.RN = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_enc_type_key
ON tmp.tmp_mahp_qctag_archive_00_enc_type (MAHP_ID);
-- >>> core_base.sql
-- 01 目标基础信息层
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_01_base;
CREATE TABLE tmp.tmp_mahp_qctag_archive_01_base
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
MAHP_DMTS_ID numeric,
INPATIENT_COUNT integer,
MAHP_NO varchar(32),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
INPAT_SEQ_NO varchar(64),
MAHP_ARCHIVED_NO varchar(32),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
MAHP_ARCHIVE_AT timestamp,
ADMIT_AT timestamp,
ADMIT_DEPT_ID varchar(64),
ADMIT_DEPT_NO varchar(32),
ADMIT_DEPT_NAME varchar(64),
DISCHARGE_AT timestamp,
DISCH_DEPT_ID varchar(64),
DISCH_DEPT_NO varchar(32),
DISCH_DEPT_NAME varchar(64),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
CURRENT_STATUS varchar(64),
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
LOS_HOURS numeric,
IS_DEATH smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_01_base
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
MAHP_DMTS_ID,
INPATIENT_COUNT,
MAHP_NO,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
INPAT_SEQ_NO,
MAHP_ARCHIVED_NO,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
MAHP_ARCHIVE_AT,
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
CURRENT_STATUS,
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
LOS_HOURS,
IS_DEATH
)
SELECT
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
h.MAHP_DMTS_ID,
CAST(COALESCE(h.INPATIENT_COUNT,
     ie.hospitalization_times,
     1) AS INTEGER) AS INPATIENT_COUNT,
CAST(COALESCE(h.MAHP_NO,
     ie.case_no) AS VARCHAR) AS MAHP_NO,
CAST(m.MAHP_ID_SRC AS VARCHAR) AS ENCOUNTER_ID,
e.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
e.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
e.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(h.INPAT_SEQ_NO,
     ie.inpat_enc_reg_seq_no) AS VARCHAR) AS INPAT_SEQ_NO,
CAST(h.MAHP_ARCHIVED_NO AS VARCHAR) AS MAHP_ARCHIVED_NO,
CAST(COALESCE(h.PERSON_ID,
     ie.person_id) AS VARCHAR) AS PERSON_ID,
CAST(LEFT(COALESCE(h.FULL_NAME,
     ie.full_name),
     128) AS VARCHAR) AS FULL_NAME,
CAST(p.BIRTH_DATE AS DATE) AS BIRTH_DATE,
CAST(p.GENDER_CODE AS VARCHAR) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
a.ARCHIVED_AT AS MAHP_ARCHIVE_AT,
COALESCE(ie.first_admitted_to_ward_at,
     h.ADMITTED_AT) AS ADMIT_AT,
CAST(h.ADMITTED_DEPT_ID AS VARCHAR) AS ADMIT_DEPT_ID,
CAST(h.ADMITTED_DEPT_NO AS VARCHAR) AS ADMIT_DEPT_NO,
CAST(LEFT(h.ADMITTED_DEPT_NAME,
     64) AS VARCHAR) AS ADMIT_DEPT_NAME,
COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
CAST(h.DISCHARGED_DEPT_ID AS VARCHAR) AS DISCH_DEPT_ID,
CAST(h.DISCHARGED_DEPT_NO AS VARCHAR) AS DISCH_DEPT_NO,
CAST(LEFT(h.DISCHARGED_DEPT_NAME,
     64) AS VARCHAR) AS DISCH_DEPT_NAME,
CAST(COALESCE(d.EMPLOYEE_ID,
     hm.attending_doct_id) AS VARCHAR) AS ATTENDING_DOCTOR_ID,
CAST(COALESCE(d.EMPLOYEE_NO,
     hm.attending_doct_no) AS VARCHAR) AS ATTENDING_DOCTOR_NO,
CAST(COALESCE(d.EMPLOYEE_NAME,
     hm.attending_doct_name) AS VARCHAR) AS ATTENDING_DOCTOR_NAME,
'1' AS CURRENT_STATUS,
m.HOSP_SCOPE_SOID,
m.HOSPITAL_SOID,
m.SYS_SOID,
CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL,
CAST(COALESCE(hm.created_at,
     h.ADMITTED_AT) AS TIMESTAMP) AS CREATED_AT,
CAST(COALESCE(hm.modified_at,
     h.LAKE_MODIFIED_AT) AS TIMESTAMP) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(h.LAKE_MODIFIED_AT AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT,
CASE
WHEN COALESCE(ie.first_admitted_to_ward_at,
     h.ADMITTED_AT) IS NOT NULL
AND COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) IS NOT NULL
THEN
ROUND(
CAST(
EXTRACT(
EPOCH 
FROM (
COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT)
- COALESCE(ie.first_admitted_to_ward_at,
     h.ADMITTED_AT)
)
) / 3600.0 AS NUMERIC
),
2
)
ELSE NULL
END AS LOS_HOURS,
CASE
WHEN h.DISCHARGE_TYPE_CODE = 1
OR COALESCE(h.DISCHARGE_TYPE_NAME,
     '') LIKE '%死亡%'
THEN 1
ELSE 0
END AS IS_DEATH
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_patient p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_enc_type e
ON m.MAHP_ID = e.MAHP_ID
LEFT JOIN public.value_set gender_vs
ON CAST(p.GENDER_CODE AS VARCHAR) = gender_vs.value_id
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_arch a
ON m.MAHP_ID = a.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_doc d
ON m.MAHP_ID = d.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_01_key
ON tmp.tmp_mahp_qctag_archive_01_base (MAHP_ID);
-- >>> frag_core_diag.sql
-- 02 主要诊断与诊断符合 / 恶性肿瘤标志
-- 依据 ODS_SQL row066/row067（DX_CORR）、row069/row070（DX_CD_CORR）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_02_cli_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_02_cli_raw
(
MAHP_ID varchar(64),
DIAG_NO varchar(200),
DIAG_NAME varchar(500)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_02_cli_raw
(
MAHP_ID,
DIAG_NO,
DIAG_NAME
)
SELECT
m.MAHP_ID,
NULLIF(UPPER(TRIM(CAST(d.diagnosis_no AS VARCHAR))),
     '') AS DIAG_NO,
NULLIF(TRIM(d.diagnosis_name),
     '') AS DIAG_NAME
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis d
ON h.MAHP_DMTS_ID = d.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND d.diagnosis_type_code = 957005;
CREATE INDEX idx_tmp_mahp_qctag_archive_02_cli_raw_key
ON tmp.tmp_mahp_qctag_archive_02_cli_raw (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_02_icd_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_02_icd_raw
(
MAHP_ID varchar(64),
DIAG_NO varchar(200),
DIAG_NAME varchar(500),
DIAG_TYPE_CODE numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_02_icd_raw
(
MAHP_ID,
DIAG_NO,
DIAG_NAME,
DIAG_TYPE_CODE
)
SELECT
m.MAHP_ID,
NULLIF(UPPER(TRIM(CAST(d.diagnosis_no AS VARCHAR))),
     '') AS DIAG_NO,
NULLIF(TRIM(d.diagnosis_name),
     '') AS DIAG_NAME,
d.diagnosis_type_code
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON h.MAHP_DMTS_ID = d.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_02_icd_raw_key
ON tmp.tmp_mahp_qctag_archive_02_icd_raw (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_02_cli_sum;
CREATE TABLE tmp.tmp_mahp_qctag_archive_02_cli_sum
(
MAHP_ID varchar(64),
CODE_CNT bigint,
DIAG_NO varchar(200),
NAME_CNT bigint,
DIAG_NAME varchar(500),
COMP_ROWS bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_02_cli_sum
(
MAHP_ID,
CODE_CNT,
DIAG_NO,
NAME_CNT,
DIAG_NAME,
COMP_ROWS
)
SELECT
r.MAHP_ID,
COUNT(DISTINCT r.DIAG_NO) AS CODE_CNT,
MIN(r.DIAG_NO) AS DIAG_NO,
COUNT(DISTINCT r.DIAG_NAME) AS NAME_CNT,
MIN(r.DIAG_NAME) AS DIAG_NAME,
COUNT(
CASE 
WHEN r.DIAG_NO IS NOT NULL 
AND r.DIAG_NAME IS NOT NULL 
THEN 1 
END) AS COMP_ROWS
FROM tmp.tmp_mahp_qctag_archive_02_cli_raw r
GROUP BY
r.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_02_cli_sum_key
ON tmp.tmp_mahp_qctag_archive_02_cli_sum (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_02_icd_sum;
CREATE TABLE tmp.tmp_mahp_qctag_archive_02_icd_sum
(
MAHP_ID varchar(64),
CODE_CNT bigint,
DIAG_NO varchar(200),
NAME_CNT bigint,
DIAG_NAME varchar(500),
COMP_ROWS bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_02_icd_sum
(
MAHP_ID,
CODE_CNT,
DIAG_NO,
NAME_CNT,
DIAG_NAME,
COMP_ROWS
)
SELECT
r.MAHP_ID,
COUNT(DISTINCT r.DIAG_NO) AS CODE_CNT,
MIN(r.DIAG_NO) AS DIAG_NO,
COUNT(DISTINCT r.DIAG_NAME) AS NAME_CNT,
MIN(r.DIAG_NAME) AS DIAG_NAME,
COUNT(
CASE 
WHEN r.DIAG_NO IS NOT NULL 
AND r.DIAG_NAME IS NOT NULL 
THEN 1 
END) AS COMP_ROWS
FROM tmp.tmp_mahp_qctag_archive_02_icd_raw r
WHERE
r.DIAG_TYPE_CODE = 957005
GROUP BY
r.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_02_icd_sum_key
ON tmp.tmp_mahp_qctag_archive_02_icd_sum (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_02_malig;
CREATE TABLE tmp.tmp_mahp_qctag_archive_02_malig
(
MAHP_ID varchar(64),
MALIG_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_02_malig
(
MAHP_ID,
MALIG_FLAG
)
SELECT
r.MAHP_ID,
CASE
WHEN MAX(
CASE
WHEN r.DIAG_NO ~ '^C[0-9][0-9]'
OR r.DIAG_NO ~ '^D0[0-9]'
OR COALESCE(r.DIAG_NAME,
     '') LIKE '%恶性肿瘤%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS MALIG_FLAG
FROM tmp.tmp_mahp_qctag_archive_02_icd_raw r
GROUP BY
r.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_02_malig_key
ON tmp.tmp_mahp_qctag_archive_02_malig (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_02_diag;
CREATE TABLE tmp.tmp_mahp_qctag_archive_02_diag
(
MAHP_ID varchar(64),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(2048),
DX_CORR_FLAG varchar(8),
DX_CD_CORR_FLAG varchar(8),
MALIG_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_02_diag
(
MAHP_ID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
DX_CORR_FLAG,
DX_CD_CORR_FLAG,
MALIG_FLAG
)
SELECT
m.MAHP_ID,
CAST(COALESCE(i.DIAG_NO,
     c.DIAG_NO) AS VARCHAR) AS PRIMARY_DIAG_NO,
CAST(COALESCE(i.DIAG_NAME,
     c.DIAG_NAME) AS VARCHAR) AS PRIMARY_DIAG_NAME,
CASE
WHEN c.CODE_CNT = 1
AND c.NAME_CNT = 1
AND c.COMP_ROWS > 0
AND i.CODE_CNT = 1
AND i.NAME_CNT = 1
AND i.COMP_ROWS > 0
AND c.DIAG_NO = i.DIAG_NO
AND c.DIAG_NAME = i.DIAG_NAME
THEN '98175'
ELSE '98176'
END AS DX_CORR_FLAG,
CASE
WHEN c.CODE_CNT = 1
AND c.COMP_ROWS > 0
AND i.CODE_CNT = 1
AND i.COMP_ROWS > 0
AND c.DIAG_NO = i.DIAG_NO
THEN '98175'
ELSE '98176'
END AS DX_CD_CORR_FLAG,
COALESCE(g.MALIG_FLAG,
     '98176') AS MALIG_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_02_cli_sum c
ON m.MAHP_ID = c.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_02_icd_sum i
ON m.MAHP_ID = i.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_02_malig g
ON m.MAHP_ID = g.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_02_key
ON tmp.tmp_mahp_qctag_archive_02_diag (MAHP_ID);
-- >>> frag_core_surg.sql
-- 03 主要手术与手术标志 / 手术符合标志
-- 依据 ODS_SQL row047（SURG 分母）、row072/row073（SURG_CORR）、row075/row076（SURG_CD_CORR）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_03_cli_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_03_cli_raw
(
MAHP_ID varchar(64),
ROW_ID numeric,
SEQ_NO numeric,
OP_NO varchar(200),
OP_NAME varchar(500),
IS_SURG_INT smallint,
IS_PRI smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_03_cli_raw
(
MAHP_ID,
ROW_ID,
SEQ_NO,
OP_NO,
OP_NAME,
IS_SURG_INT,
IS_PRI
)
SELECT
m.MAHP_ID,
o.mahp_dmts_clini_operation_id AS ROW_ID,
o.seq_no,
NULLIF(UPPER(TRIM(CAST(o.operation_no AS VARCHAR))),
     '') AS OP_NO,
NULLIF(TRIM(o.operation_name),
     '') AS OP_NAME,
CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT,
CASE
WHEN o.primary_operation_flag = 254615
OR o.primary_operation_no = '1'
THEN 1
ELSE 0
END AS IS_PRI
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL);
CREATE INDEX idx_tmp_mahp_qctag_archive_03_cli_raw_key
ON tmp.tmp_mahp_qctag_archive_03_cli_raw (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_03_icd_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_03_icd_raw
(
MAHP_ID varchar(64),
ROW_ID numeric,
SEQ_NO numeric,
OP_NO varchar(200),
OP_NAME varchar(500),
IS_SURG_INT smallint,
IS_PRI smallint,
SURGEON_ID numeric,
SURGEON_NO varchar(64),
SURGEON_NAME varchar(128)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_03_icd_raw
(
MAHP_ID,
ROW_ID,
SEQ_NO,
OP_NO,
OP_NAME,
IS_SURG_INT,
IS_PRI,
SURGEON_ID,
SURGEON_NO,
SURGEON_NAME
)
SELECT
m.MAHP_ID,
o.mahp_dmts_icd_operation_id AS ROW_ID,
o.seq_no,
NULLIF(UPPER(TRIM(CAST(o.operation_no AS VARCHAR))),
     '') AS OP_NO,
NULLIF(TRIM(o.operation_name),
     '') AS OP_NAME,
CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT,
CASE
WHEN o.primary_operation_flag = 254615
OR o.primary_operation_no = '1'
THEN 1
ELSE 0
END AS IS_PRI,
o.surgeon_id,
CAST(o.surgeon_no AS VARCHAR) AS SURGEON_NO,
CAST(o.surgeon_name AS VARCHAR) AS SURGEON_NAME
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL);
CREATE INDEX idx_tmp_mahp_qctag_archive_03_icd_raw_key
ON tmp.tmp_mahp_qctag_archive_03_icd_raw (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_03_cli_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_03_cli_cand
(
MAHP_ID varchar(64),
ROW_ID numeric,
SEQ_NO numeric,
OP_NO varchar(200),
OP_NAME varchar(500),
IS_SURG_INT smallint,
IS_PRI smallint,
RN_FB bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_03_cli_cand
(
MAHP_ID,
ROW_ID,
SEQ_NO,
OP_NO,
OP_NAME,
IS_SURG_INT,
IS_PRI,
RN_FB
)
SELECT
r.MAHP_ID,
r.ROW_ID,
r.SEQ_NO,
r.OP_NO,
r.OP_NAME,
r.IS_SURG_INT,
r.IS_PRI,
ROW_NUMBER() OVER (
PARTITION BY r.MAHP_ID
ORDER BY r.IS_PRI DESC,
     r.IS_SURG_INT DESC,
     r.SEQ_NO ASC NULLS LAST,
     r.ROW_ID ASC
) AS RN_FB
FROM tmp.tmp_mahp_qctag_archive_03_cli_raw r;
CREATE INDEX idx_tmp_mahp_qctag_archive_03_cli_cand_key
ON tmp.tmp_mahp_qctag_archive_03_cli_cand (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_03_icd_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_03_icd_cand
(
MAHP_ID varchar(64),
ROW_ID numeric,
SEQ_NO numeric,
OP_NO varchar(200),
OP_NAME varchar(500),
IS_SURG_INT smallint,
IS_PRI smallint,
SURGEON_ID numeric,
SURGEON_NO varchar(64),
SURGEON_NAME varchar(128),
RN_FB bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_03_icd_cand
(
MAHP_ID,
ROW_ID,
SEQ_NO,
OP_NO,
OP_NAME,
IS_SURG_INT,
IS_PRI,
SURGEON_ID,
SURGEON_NO,
SURGEON_NAME,
RN_FB
)
SELECT
r.MAHP_ID,
r.ROW_ID,
r.SEQ_NO,
r.OP_NO,
r.OP_NAME,
r.IS_SURG_INT,
r.IS_PRI,
r.SURGEON_ID,
r.SURGEON_NO,
r.SURGEON_NAME,
ROW_NUMBER() OVER (
PARTITION BY r.MAHP_ID
ORDER BY r.IS_PRI DESC,
     r.IS_SURG_INT DESC,
     r.SEQ_NO ASC NULLS LAST,
     r.ROW_ID ASC
) AS RN_FB
FROM tmp.tmp_mahp_qctag_archive_03_icd_raw r;
CREATE INDEX idx_tmp_mahp_qctag_archive_03_icd_cand_key
ON tmp.tmp_mahp_qctag_archive_03_icd_cand (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_03_cli_sum;
CREATE TABLE tmp.tmp_mahp_qctag_archive_03_cli_sum
(
MAHP_ID varchar(64),
HAS_SI smallint,
MAIN_OK smallint,
MAIN_OP_NO varchar(200),
MAIN_OP_NAME varchar(500)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_03_cli_sum
(
MAHP_ID,
HAS_SI,
MAIN_OK,
MAIN_OP_NO,
MAIN_OP_NAME
)
SELECT
c.MAHP_ID,
MAX(c.IS_SURG_INT) AS HAS_SI,
CASE
WHEN COUNT(
CASE 
WHEN c.IS_PRI = 1 
THEN 1 
END) > 0 
THEN
CASE
WHEN COUNT(DISTINCT 
CASE 
WHEN c.IS_PRI = 1 
THEN c.OP_NO 
END) = 1
AND COUNT(DISTINCT 
CASE 
WHEN c.IS_PRI = 1 
THEN c.OP_NAME 
END) = 1
AND COUNT(
CASE 
WHEN c.IS_PRI = 1 
AND c.OP_NO IS NOT NULL 
AND c.OP_NAME IS NOT NULL 
THEN 1 
END) > 0
THEN 1
ELSE 0
END
ELSE
CASE
WHEN MAX(
CASE 
WHEN c.RN_FB = 1 
THEN c.OP_NO 
END) IS NOT NULL
AND MAX(
CASE 
WHEN c.RN_FB = 1 
THEN c.OP_NAME 
END) IS NOT NULL
THEN 1
ELSE 0
END
END AS MAIN_OK,
CASE
WHEN COUNT(
CASE 
WHEN c.IS_PRI = 1 
THEN 1 
END) > 0
THEN MIN(
CASE 
WHEN c.IS_PRI = 1 
THEN c.OP_NO 
END)
ELSE MAX(
CASE 
WHEN c.RN_FB = 1 
THEN c.OP_NO 
END)
END AS MAIN_OP_NO,
CASE
WHEN COUNT(
CASE 
WHEN c.IS_PRI = 1 
THEN 1 
END) > 0
THEN MIN(
CASE 
WHEN c.IS_PRI = 1 
THEN c.OP_NAME 
END)
ELSE MAX(
CASE 
WHEN c.RN_FB = 1 
THEN c.OP_NAME 
END)
END AS MAIN_OP_NAME
FROM tmp.tmp_mahp_qctag_archive_03_cli_cand c
GROUP BY
c.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_03_cli_sum_key
ON tmp.tmp_mahp_qctag_archive_03_cli_sum (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_03_icd_sum;
CREATE TABLE tmp.tmp_mahp_qctag_archive_03_icd_sum
(
MAHP_ID varchar(64),
HAS_SI smallint,
MAIN_OK smallint,
MAIN_OP_NO varchar(200),
MAIN_OP_NAME varchar(500)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_03_icd_sum
(
MAHP_ID,
HAS_SI,
MAIN_OK,
MAIN_OP_NO,
MAIN_OP_NAME
)
SELECT
c.MAHP_ID,
MAX(c.IS_SURG_INT) AS HAS_SI,
CASE
WHEN COUNT(
CASE 
WHEN c.IS_PRI = 1 
THEN 1 
END) > 0 
THEN
CASE
WHEN COUNT(DISTINCT 
CASE 
WHEN c.IS_PRI = 1 
THEN c.OP_NO 
END) = 1
AND COUNT(DISTINCT 
CASE 
WHEN c.IS_PRI = 1 
THEN c.OP_NAME 
END) = 1
AND COUNT(
CASE 
WHEN c.IS_PRI = 1 
AND c.OP_NO IS NOT NULL 
AND c.OP_NAME IS NOT NULL 
THEN 1 
END) > 0
THEN 1
ELSE 0
END
ELSE
CASE
WHEN MAX(
CASE 
WHEN c.RN_FB = 1 
THEN c.OP_NO 
END) IS NOT NULL
AND MAX(
CASE 
WHEN c.RN_FB = 1 
THEN c.OP_NAME 
END) IS NOT NULL
THEN 1
ELSE 0
END
END AS MAIN_OK,
CASE
WHEN COUNT(
CASE 
WHEN c.IS_PRI = 1 
THEN 1 
END) > 0
THEN MIN(
CASE 
WHEN c.IS_PRI = 1 
THEN c.OP_NO 
END)
ELSE MAX(
CASE 
WHEN c.RN_FB = 1 
THEN c.OP_NO 
END)
END AS MAIN_OP_NO,
CASE
WHEN COUNT(
CASE 
WHEN c.IS_PRI = 1 
THEN 1 
END) > 0
THEN MIN(
CASE 
WHEN c.IS_PRI = 1 
THEN c.OP_NAME 
END)
ELSE MAX(
CASE 
WHEN c.RN_FB = 1 
THEN c.OP_NAME 
END)
END AS MAIN_OP_NAME
FROM tmp.tmp_mahp_qctag_archive_03_icd_cand c
GROUP BY
c.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_03_icd_sum_key
ON tmp.tmp_mahp_qctag_archive_03_icd_sum (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_03_surg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_03_surg
(
MAHP_ID varchar(64),
SURGEON_ID varchar(64),
SURGEON_NO varchar(64),
SURGEON_NAME varchar(128),
SURG_FLAG varchar(8),
SURG_CORR_FLAG varchar(8),
SURG_CD_CORR_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_03_surg
(
MAHP_ID,
SURGEON_ID,
SURGEON_NO,
SURGEON_NAME,
SURG_FLAG,
SURG_CORR_FLAG,
SURG_CD_CORR_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1
THEN CAST(ic.SURGEON_ID AS VARCHAR)
ELSE NULL
END AS SURGEON_ID,
CASE
WHEN COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1
THEN CAST(ic.SURGEON_NO AS VARCHAR)
ELSE NULL
END AS SURGEON_NO,
CASE
WHEN COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1
THEN CAST(ic.SURGEON_NAME AS VARCHAR)
ELSE NULL
END AS SURGEON_NAME,
CASE
WHEN COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_FLAG,
CASE
WHEN (COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1)
AND COALESCE(cs.MAIN_OK,
     0) = 1
AND COALESCE(isu.MAIN_OK,
     0) = 1
AND cs.MAIN_OP_NO = isu.MAIN_OP_NO
AND cs.MAIN_OP_NAME = isu.MAIN_OP_NAME
THEN '98175'
ELSE '98176'
END AS SURG_CORR_FLAG,
CASE
WHEN (COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1)
AND COALESCE(cs.MAIN_OK,
     0) = 1
AND COALESCE(isu.MAIN_OK,
     0) = 1
AND cs.MAIN_OP_NO = isu.MAIN_OP_NO
THEN '98175'
ELSE '98176'
END AS SURG_CD_CORR_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_03_cli_sum cs
ON m.MAHP_ID = cs.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_03_icd_sum isu
ON m.MAHP_ID = isu.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_03_icd_cand ic
ON m.MAHP_ID = ic.MAHP_ID
AND ic.RN_FB = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_03_key
ON tmp.tmp_mahp_qctag_archive_03_surg (MAHP_ID);
-- >>> frag_exam.sql
-- ============================================================================
-- MAHP_QCTAG_ARCHIVE 分片：检查类记录符合（CT/MRI、病理、细菌培养）
-- 输出表
--   tmp.tmp_mahp_qctag_archive_04_exam  CTMRI_EXAM_FLAG  PATH_EXAM_FLAG
--   tmp.tmp_mahp_qctag_archive_05_ctmri CTMRI_COMP_FLAG
--   tmp.tmp_mahp_qctag_archive_06_path  PATH_COMP_FLAG
--   tmp.tmp_mahp_qctag_archive_07_bac   BAC_CULTURE_FLAG BAC_COMP_FLAG
-- 依据行：row027/row028/row029（CT/MRI）、row030/row031/row032（病理）、
--         row033/row034/row035（细菌培养）
-- ============================================================================
-- ----------------------------------------------------------------------------
-- 第01步：正式住院 CT/MRI 报告队列（分母，动态识别类别，含 PET/CT，排除 POCT/OCT/ECT/SPECT）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_04_ctmri_rpt;
CREATE TABLE tmp.tmp_mahp_qctag_archive_04_ctmri_rpt
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
CLIN_ORDER_ITEM_NO varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_04_ctmri_rpt
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
CLIN_ORDER_ITEM_NO
)
SELECT DISTINCT
m.MAHP_ID,
CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
CASE 
WHEN r.encounter_id ~ '^[0-9]+$' 
THEN r.encounter_id::numeric 
END AS ENCOUNTER_ID,
CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS MEDTECH_RPT_ID,
CAST(LEFT(r.clin_order_item_no,
     64) AS VARCHAR(64)) AS CLIN_ORDER_ITEM_NO
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN public.medtech_ris_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
LEFT JOIN public.medtech_dict_rpt_type t
ON t.medtech_rpt_type_id = r.medtech_rpt_type_id
AND COALESCE(t.is_del,
     0) = 0
INNER JOIN ods_win60.inpatient_encounter e
ON CAST(e.hospital_soid AS VARCHAR) = r.hospital_soid
AND CAST(e.encounter_id AS VARCHAR) = r.encounter_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.medtech_rpt_status IN ('432962',
     '436610',
     '867698')
AND r.public_at IS NOT NULL
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND (
UPPER(
COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '')
|| ' ' || COALESCE(r.medtech_rpt_title,
     '')
|| ' ' || COALESCE(r.exam_ext_name,
     '')
) ~ '(^|[^A-Z])(CT|MRI|MR)([^A-Z]|$)'
OR COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '') LIKE '%磁共振%'
OR COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '') LIKE '%核磁%'
OR COALESCE(r.medtech_rpt_title,
     '') LIKE '%磁共振%'
OR COALESCE(r.medtech_rpt_title,
     '') LIKE '%核磁%'
OR COALESCE(r.exam_ext_name,
     '') LIKE '%磁共振%'
OR COALESCE(r.exam_ext_name,
     '') LIKE '%核磁%'
);
CREATE INDEX idx_tmp_mahp_qctag_archive_04_ctmri_rpt_key
ON tmp.tmp_mahp_qctag_archive_04_ctmri_rpt (MAHP_ID);
CREATE INDEX idx_tmp_mahp_qctag_archive_04_ctmri_rpt_rpt
ON tmp.tmp_mahp_qctag_archive_04_ctmri_rpt (MEDTECH_RPT_ID,
     HOSPITAL_SOID_SRC);
-- ----------------------------------------------------------------------------
-- 第02步：正式住院病理报告队列（分母，动态识别“病理”/PIS/PATHOLOGY 类别）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_04_path_rpt;
CREATE TABLE tmp.tmp_mahp_qctag_archive_04_path_rpt
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
CLIN_ORDER_ITEM_NO varchar(64),
RPT_POS_CLEAN text,
PATHOLOGY_DIAGNOSIS_DESC varchar(4000)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_04_path_rpt
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
CLIN_ORDER_ITEM_NO,
RPT_POS_CLEAN,
PATHOLOGY_DIAGNOSIS_DESC
)
SELECT DISTINCT
m.MAHP_ID,
CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
CASE 
WHEN r.encounter_id ~ '^[0-9]+$' 
THEN r.encounter_id::numeric 
END AS ENCOUNTER_ID,
CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS MEDTECH_RPT_ID,
CAST(LEFT(r.clin_order_item_no,
     64) AS VARCHAR(64)) AS CLIN_ORDER_ITEM_NO,
REGEXP_REPLACE(COALESCE(rc.exam_position,
     ''),
     '[[:space:]]',
     '',
     'g') AS RPT_POS_CLEAN,
CAST(LEFT(rc.exam_findings,
     4000) AS VARCHAR(4000)) AS PATHOLOGY_DIAGNOSIS_DESC
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN public.medtech_ris_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
LEFT JOIN public.medtech_dict_rpt_type t
ON t.medtech_rpt_type_id = r.medtech_rpt_type_id
AND COALESCE(t.is_del,
     0) = 0
LEFT JOIN (
SELECT
medtech_rpt_id,
hospital_soid,
MAX(exam_position) AS exam_position,
MAX(exam_findings) AS exam_findings
FROM public.medtech_ris_report_result
WHERE COALESCE(is_del,
     0) = 0
GROUP BY
medtech_rpt_id,
hospital_soid
) rc
ON rc.medtech_rpt_id = r.medtech_rpt_id
AND rc.hospital_soid = r.hospital_soid
INNER JOIN ods_win60.inpatient_encounter e
ON CAST(e.hospital_soid AS VARCHAR) = r.hospital_soid
AND CAST(e.encounter_id AS VARCHAR) = r.encounter_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.medtech_rpt_status IN ('432962',
     '436610',
     '867698')
AND r.public_at IS NOT NULL
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND (
COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '') LIKE '%病理%'
OR COALESCE(r.medtech_rpt_title,
     '') LIKE '%病理%'
OR COALESCE(r.exam_ext_name,
     '') LIKE '%病理%'
OR UPPER(
COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '')
|| ' ' || COALESCE(r.exam_ext_name,
     '')
) ~ '(^|[^A-Z])(PIS|PATHOLOGY)([^A-Z]|$)'
);
CREATE INDEX idx_tmp_mahp_qctag_archive_04_path_rpt_key
ON tmp.tmp_mahp_qctag_archive_04_path_rpt (MAHP_ID);
CREATE INDEX idx_tmp_mahp_qctag_archive_04_path_rpt_rpt
ON tmp.tmp_mahp_qctag_archive_04_path_rpt (MEDTECH_RPT_ID,
     HOSPITAL_SOID_SRC);
-- ----------------------------------------------------------------------------
-- 第03步：CT/MRI 报告按住院汇总（分母事件是否存在）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_04_ctmri_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_04_ctmri_enc
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
RPT_CNT numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_04_ctmri_enc
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
RPT_CNT
)
SELECT
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID,
COUNT(*) AS RPT_CNT
FROM tmp.tmp_mahp_qctag_archive_04_ctmri_rpt p
GROUP BY
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_04_ctmri_enc_key
ON tmp.tmp_mahp_qctag_archive_04_ctmri_enc (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第04步：病理报告按住院汇总（分母事件是否存在）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_04_path_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_04_path_enc
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
RPT_CNT numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_04_path_enc
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
RPT_CNT
)
SELECT
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID,
COUNT(*) AS RPT_CNT
FROM tmp.tmp_mahp_qctag_archive_04_path_rpt p
GROUP BY
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_04_path_enc_key
ON tmp.tmp_mahp_qctag_archive_04_path_enc (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第05步：输出 04 检查类事件标志（存在正式CT/MRI报告=98175，存在正式病理报告=98175）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_04_exam;
CREATE TABLE tmp.tmp_mahp_qctag_archive_04_exam
(
MAHP_ID varchar(64),
CTMRI_EXAM_FLAG varchar(8),
PATH_EXAM_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_04_exam
(
MAHP_ID,
CTMRI_EXAM_FLAG,
PATH_EXAM_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN COALESCE(c.RPT_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS CTMRI_EXAM_FLAG,
CASE
WHEN COALESCE(p.RPT_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS PATH_EXAM_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_04_ctmri_enc c
ON m.MAHP_ID = c.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_04_path_enc p
ON m.MAHP_ID = p.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_04_exam_key
ON tmp.tmp_mahp_qctag_archive_04_exam (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第06步：在职 RIS 检查结论（去空白判断前的有效结论行，供 CT/MRI 与病理共用）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_04_ris_result;
CREATE TABLE tmp.tmp_mahp_qctag_archive_04_ris_result
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
MEDTECH_RPT_ID numeric,
MEDTECH_RPT_RESULT_ID numeric,
EXAM_RESULT text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_04_ris_result
(
MAHP_ID,
HOSPITAL_SOID_SRC,
MEDTECH_RPT_ID,
MEDTECH_RPT_RESULT_ID,
EXAM_RESULT
)
SELECT DISTINCT
m.MAHP_ID,
CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS MEDTECH_RPT_ID,
CASE 
WHEN rr.medtech_rpt_result_id ~ '^[0-9]+$' 
THEN rr.medtech_rpt_result_id::numeric 
END AS MEDTECH_RPT_RESULT_ID,
COALESCE(rr.exam_result,
     rr.exam_findings) AS EXAM_RESULT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN public.medtech_ris_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
INNER JOIN public.medtech_ris_report_result rr
ON rr.hospital_soid = r.hospital_soid
AND rr.medtech_rpt_id = r.medtech_rpt_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND COALESCE(rr.exam_result,
     rr.exam_findings) IS NOT NULL
AND LENGTH(REGEXP_REPLACE(COALESCE(rr.exam_result,
     rr.exam_findings),
     '[[:space:]]',
     '',
     'g')) > 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_04_ris_result_key
ON tmp.tmp_mahp_qctag_archive_04_ris_result (MEDTECH_RPT_ID,
     HOSPITAL_SOID_SRC);
-- ----------------------------------------------------------------------------
-- 第07步：CT/MRI 报告对应有效住院医嘱项（报告->医嘱桥->执行项目->医嘱项->父医嘱非作废）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_05_ctmri_ord;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_05_ctmri_ord
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
CLI_ORDER_ID numeric,
CLI_ORDER_ITEM_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_05_ctmri_ord
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
CLI_ORDER_ID,
CLI_ORDER_ITEM_ID
)
SELECT DISTINCT
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID,
p.MEDTECH_RPT_ID,
i.cli_order_id AS CLI_ORDER_ID,
i.cli_order_item_id AS CLI_ORDER_ITEM_ID
FROM tmp.tmp_mahp_qctag_archive_04_ctmri_rpt p
INNER JOIN ods_win60.inp_cli_order_item i
ON i.hospital_soid = p.HOSPITAL_SOID_SRC
AND i.cli_order_item_id = 
CASE 
WHEN p.CLIN_ORDER_ITEM_NO ~ '^[0-9]+$' 
THEN p.CLIN_ORDER_ITEM_NO::numeric 
END
AND i.encounter_id = p.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status <> 98440
);
CREATE INDEX idx_tmp_mahp_qctag_archive_05_ctmri_ord_key
ON tmp.tmp_mahp_qctag_archive_00_05_ctmri_ord (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第08步：涉检住院的已提交未作废 12 类病程文书头
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_05_ctmri_emr_set;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_05_ctmri_emr_set
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
INP_EMR_SET_ID numeric,
INP_EMR_RECORD_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_05_ctmri_emr_set
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
INP_EMR_SET_ID,
INP_EMR_RECORD_ID
)
SELECT
e.MAHP_ID,
e.HOSPITAL_SOID_SRC,
e.ENCOUNTER_ID,
s.inp_emr_set_id AS INP_EMR_SET_ID,
s.inp_emr_record_id AS INP_EMR_RECORD_ID
FROM tmp.tmp_mahp_qctag_archive_04_ctmri_enc e
INNER JOIN ods_win60.inpatient_emr_set s
ON s.hospital_soid = e.HOSPITAL_SOID_SRC
AND s.encounter_id = e.ENCOUNTER_ID
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND (
s.inp_emr_status IS NULL
OR s.inp_emr_status <> 960076
)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND s.emr_document_concept_id IN (
399001365,
399001367,
399001369,
399001371,
399001373,
399001375,
399001377,
399001379,
399001381,
399001383,
399001385,
399001387
);
CREATE INDEX idx_tmp_mahp_qctag_archive_05_ctmri_emr_set_key
ON tmp.tmp_mahp_qctag_archive_00_05_ctmri_emr_set (MAHP_ID,
     ENCOUNTER_ID);
-- ----------------------------------------------------------------------------
-- 第09步：病程引用医嘱（优先 order_item_id，空回退 order_id）且正文去空白完整包含 RIS 结论
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_05_ctmri_match;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_05_ctmri_match
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_05_ctmri_match
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID
)
SELECT DISTINCT
o.MAHP_ID,
o.HOSPITAL_SOID_SRC,
o.ENCOUNTER_ID,
o.MEDTECH_RPT_ID
FROM tmp.tmp_mahp_qctag_archive_00_05_ctmri_emr_set d
INNER JOIN ods_win60.inp_emr_set_quote_cli_order q
ON q.hospital_soid = d.HOSPITAL_SOID_SRC
AND q.encounter_id = d.ENCOUNTER_ID
AND q.inp_emr_set_id = d.INP_EMR_SET_ID
INNER JOIN tmp.tmp_mahp_qctag_archive_00_05_ctmri_ord o
ON o.HOSPITAL_SOID_SRC = q.hospital_soid
AND o.ENCOUNTER_ID = q.encounter_id
AND 
CASE
WHEN q.order_item_id IS NOT NULL
AND q.order_item_id = o.CLI_ORDER_ITEM_ID
AND 
CASE 
WHEN q.order_id IS NULL 
THEN 1 
WHEN q.order_id = o.CLI_ORDER_ID 
THEN 1 
ELSE 0 
END = 1
THEN 1
WHEN q.order_item_id IS NULL
AND q.order_id = o.CLI_ORDER_ID
THEN 1
ELSE 0
END = 1
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = d.HOSPITAL_SOID_SRC
AND c.encounter_id = d.ENCOUNTER_ID
AND c.inp_emr_set_id = d.INP_EMR_SET_ID
AND c.inp_emr_record_id = d.INP_EMR_RECORD_ID
INNER JOIN tmp.tmp_mahp_qctag_archive_04_ris_result rr
ON rr.HOSPITAL_SOID_SRC = o.HOSPITAL_SOID_SRC
AND rr.MEDTECH_RPT_ID = o.MEDTECH_RPT_ID
WHERE
COALESCE(q.is_del,
     0) = 0
AND COALESCE(q.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND c.inp_emr_content_plain_text IS NOT NULL
AND STRPOS(
REGEXP_REPLACE(c.inp_emr_content_plain_text,
     '[[:space:]]',
     '',
     'g'),
REGEXP_REPLACE(rr.EXAM_RESULT,
     '[[:space:]]',
     '',
     'g')
) > 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_05_ctmri_match_key
ON tmp.tmp_mahp_qctag_archive_00_05_ctmri_match (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第10步：每份 CT/MRI 报告是否存在非空 RIS 结论
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_05_ctmri_cf;
CREATE TABLE tmp.tmp_mahp_qctag_archive_05_ctmri_cf
(
MAHP_ID varchar(64),
MEDTECH_RPT_ID numeric,
CONTENT_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_05_ctmri_cf
(
MAHP_ID,
MEDTECH_RPT_ID,
CONTENT_FLAG
)
SELECT
pr.MAHP_ID,
pr.MEDTECH_RPT_ID,
MAX(
CASE
WHEN rr.MEDTECH_RPT_RESULT_ID IS NOT NULL
AND LENGTH(REGEXP_REPLACE(rr.EXAM_RESULT,
     '[[:space:]]',
     '',
     'g')) > 0
THEN 1
ELSE 0
END
) AS CONTENT_FLAG
FROM tmp.tmp_mahp_qctag_archive_04_ctmri_rpt pr
INNER JOIN tmp.tmp_mahp_qctag_archive_04_ris_result rr
ON rr.MAHP_ID = pr.MAHP_ID
AND rr.MEDTECH_RPT_ID = pr.MEDTECH_RPT_ID
GROUP BY
pr.MAHP_ID,
pr.MEDTECH_RPT_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_05_ctmri_cf_key
ON tmp.tmp_mahp_qctag_archive_05_ctmri_cf (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第11步：每份 CT/MRI 报告是否存在同住院非作废医嘱
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_05_ctmri_of;
CREATE TABLE tmp.tmp_mahp_qctag_archive_05_ctmri_of
(
MAHP_ID varchar(64),
MEDTECH_RPT_ID numeric,
ORDER_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_05_ctmri_of
(
MAHP_ID,
MEDTECH_RPT_ID,
ORDER_FLAG
)
SELECT
o.MAHP_ID,
o.MEDTECH_RPT_ID,
1 AS ORDER_FLAG
FROM tmp.tmp_mahp_qctag_archive_00_05_ctmri_ord o
GROUP BY
o.MAHP_ID,
o.MEDTECH_RPT_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_05_ctmri_of_key
ON tmp.tmp_mahp_qctag_archive_05_ctmri_of (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第12步：报告粒度证据（结论、医嘱、完整对应）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_05_ctmri_rev;
CREATE TABLE tmp.tmp_mahp_qctag_archive_05_ctmri_rev
(
MAHP_ID varchar(64),
MEDTECH_RPT_ID numeric,
CONTENT_FLAG numeric,
ORDER_FLAG numeric,
MATCHED_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_05_ctmri_rev
(
MAHP_ID,
MEDTECH_RPT_ID,
CONTENT_FLAG,
ORDER_FLAG,
MATCHED_FLAG
)
SELECT
p.MAHP_ID,
p.MEDTECH_RPT_ID,
COALESCE(cf.CONTENT_FLAG,
     0) AS CONTENT_FLAG,
CASE
WHEN of.ORDER_FLAG IS NOT NULL 
THEN 1
ELSE 0
END AS ORDER_FLAG,
CASE
WHEN mm.MEDTECH_RPT_ID IS NOT NULL 
THEN 1
ELSE 0
END AS MATCHED_FLAG
FROM tmp.tmp_mahp_qctag_archive_04_ctmri_rpt p
LEFT JOIN tmp.tmp_mahp_qctag_archive_05_ctmri_cf cf
ON cf.MAHP_ID = p.MAHP_ID
AND cf.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_05_ctmri_of of
ON of.MAHP_ID = p.MAHP_ID
AND of.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_05_ctmri_match mm
ON mm.MAHP_ID = p.MAHP_ID
AND mm.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_05_ctmri_rev_key
ON tmp.tmp_mahp_qctag_archive_05_ctmri_rev (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第13步：住院粒度 MIN(报告符合) —— 同住院全部正式 CT/MRI 报告均满足才为 1
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_05_ctmri_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_05_ctmri_enc
(
MAHP_ID varchar(64),
REPORT_CNT numeric,
MATCHED_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_05_ctmri_enc
(
MAHP_ID,
REPORT_CNT,
MATCHED_FLAG
)
SELECT
r.MAHP_ID,
COUNT(*) AS REPORT_CNT,
MIN(r.MATCHED_FLAG) AS MATCHED_FLAG
FROM tmp.tmp_mahp_qctag_archive_05_ctmri_rev r
GROUP BY
r.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_05_ctmri_enc_key
ON tmp.tmp_mahp_qctag_archive_05_ctmri_enc (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第14步：输出 05 CT/MRI 记录符合标志
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_05_ctmri;
CREATE TABLE tmp.tmp_mahp_qctag_archive_05_ctmri
(
MAHP_ID varchar(64),
CTMRI_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_05_ctmri
(
MAHP_ID,
CTMRI_COMP_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN e.MATCHED_FLAG = 1 
THEN '98175'
ELSE '98176'
END AS CTMRI_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_05_ctmri_enc e
ON m.MAHP_ID = e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_05_ctmri_key
ON tmp.tmp_mahp_qctag_archive_05_ctmri (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第15步：病理报告对应有效住院医嘱项
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_06_path_ord;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_06_path_ord
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
CLI_ORDER_ID numeric,
CLI_ORDER_ITEM_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_06_path_ord
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
CLI_ORDER_ID,
CLI_ORDER_ITEM_ID
)
SELECT DISTINCT
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID,
p.MEDTECH_RPT_ID,
i.cli_order_id AS CLI_ORDER_ID,
i.cli_order_item_id AS CLI_ORDER_ITEM_ID
FROM tmp.tmp_mahp_qctag_archive_04_path_rpt p
INNER JOIN ods_win60.inp_cli_order_item i
ON i.hospital_soid = p.HOSPITAL_SOID_SRC
AND i.cli_order_item_id = 
CASE 
WHEN p.CLIN_ORDER_ITEM_NO ~ '^[0-9]+$' 
THEN p.CLIN_ORDER_ITEM_NO::numeric 
END
AND i.encounter_id = p.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status <> 98440
);
CREATE INDEX idx_tmp_mahp_qctag_archive_06_path_ord_key
ON tmp.tmp_mahp_qctag_archive_00_06_path_ord (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第16步：涉检住院的已提交未作废文书正文（一般手术记录 399001282 + 12 类病程）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_06_path_docs;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_06_path_docs
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
INP_EMR_SET_ID numeric,
DOC_KIND varchar(16),
BODY_TEXT text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_06_path_docs
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
INP_EMR_SET_ID,
DOC_KIND,
BODY_TEXT
)
SELECT
e.MAHP_ID,
e.HOSPITAL_SOID_SRC,
e.ENCOUNTER_ID,
s.inp_emr_set_id AS INP_EMR_SET_ID,
CASE
WHEN s.emr_document_concept_id = 399001282 
THEN 'SURGERY'
ELSE 'PROGRESS'
END AS DOC_KIND,
REGEXP_REPLACE(COALESCE(c.inp_emr_content_plain_text,
     ''),
     '[[:space:]]',
     '',
     'g') AS BODY_TEXT
FROM tmp.tmp_mahp_qctag_archive_04_path_enc e
INNER JOIN ods_win60.inpatient_emr_set s
ON s.hospital_soid = e.HOSPITAL_SOID_SRC
AND s.encounter_id = e.ENCOUNTER_ID
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
AND c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (
s.inp_emr_status IS NULL
OR s.inp_emr_status <> 960076
)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND s.emr_document_concept_id IN (
399001282,
399001365,
399001367,
399001369,
399001371,
399001373,
399001375,
399001377,
399001379,
399001381,
399001383,
399001385,
399001387
);
CREATE INDEX idx_tmp_mahp_qctag_archive_06_path_docs_key
ON tmp.tmp_mahp_qctag_archive_00_06_path_docs (MAHP_ID,
     DOC_KIND);
-- ----------------------------------------------------------------------------
-- 第17步：病理标本/采集部位在已提交一般手术记录正文中的匹配（按标本行汇总）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_06_path_sp;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_06_path_sp
(
MAHP_ID varchar(64),
MEDTECH_RPT_ID numeric,
PATHOL_ORDER_ITEM_SPECI_ID numeric,
SP_MATCHED numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_06_path_sp
(
MAHP_ID,
MEDTECH_RPT_ID,
PATHOL_ORDER_ITEM_SPECI_ID,
SP_MATCHED
)
SELECT
o.MAHP_ID,
o.MEDTECH_RPT_ID,
sp.pathol_order_item_speci_id AS PATHOL_ORDER_ITEM_SPECI_ID,
MAX(
CASE
WHEN d.BODY_TEXT IS NULL 
THEN 0
WHEN LENGTH(REGEXP_REPLACE(COALESCE(sp.speci_text,
     ''),
     '[[:space:]]',
     '',
     'g')) > 0
AND STRPOS(d.BODY_TEXT,
     REGEXP_REPLACE(COALESCE(sp.speci_text,
     ''),
     '[[:space:]]',
     '',
     'g')) > 0
THEN 1
WHEN LENGTH(REGEXP_REPLACE(COALESCE(sp.collection_body_site_text,
     ''),
     '[[:space:]]',
     '',
     'g')) > 0
AND STRPOS(d.BODY_TEXT,
     REGEXP_REPLACE(COALESCE(sp.collection_body_site_text,
     ''),
     '[[:space:]]',
     '',
     'g')) > 0
THEN 1
ELSE 0
END
) AS SP_MATCHED
FROM tmp.tmp_mahp_qctag_archive_00_06_path_ord o
INNER JOIN ods_win60.inp_pathology_order_item_sp sp
ON sp.hospital_soid = o.HOSPITAL_SOID_SRC
AND sp.cli_order_item_id = o.CLI_ORDER_ITEM_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_06_path_docs d
ON d.MAHP_ID = o.MAHP_ID
AND d.DOC_KIND = 'SURGERY'
WHERE
COALESCE(sp.is_del,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
GROUP BY
o.MAHP_ID,
o.MEDTECH_RPT_ID,
sp.pathol_order_item_speci_id;
CREATE INDEX idx_tmp_mahp_qctag_archive_06_path_sp_key
ON tmp.tmp_mahp_qctag_archive_00_06_path_sp (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第18步：报告粒度标本/部位全匹配（MIN）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_06_path_sp_agg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_06_path_sp_agg
(
MAHP_ID varchar(64),
MEDTECH_RPT_ID numeric,
ORDER_SP_ALL_MATCHED numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_06_path_sp_agg
(
MAHP_ID,
MEDTECH_RPT_ID,
ORDER_SP_ALL_MATCHED
)
SELECT
s.MAHP_ID,
s.MEDTECH_RPT_ID,
MIN(s.SP_MATCHED) AS ORDER_SP_ALL_MATCHED
FROM tmp.tmp_mahp_qctag_archive_00_06_path_sp s
GROUP BY
s.MAHP_ID,
s.MEDTECH_RPT_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_06_path_sp_agg_key
ON tmp.tmp_mahp_qctag_archive_06_path_sp_agg (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第19步：报告 exam_position 在已提交一般手术记录正文中的匹配（兜底路径）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_06_path_pos_agg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_06_path_pos_agg
(
MAHP_ID varchar(64),
MEDTECH_RPT_ID numeric,
RPT_POS_MATCHED numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_06_path_pos_agg
(
MAHP_ID,
MEDTECH_RPT_ID,
RPT_POS_MATCHED
)
SELECT
p.MAHP_ID,
p.MEDTECH_RPT_ID,
MAX(
CASE
WHEN LENGTH(p.RPT_POS_CLEAN) > 0
AND STRPOS(d.BODY_TEXT,
     p.RPT_POS_CLEAN) > 0
THEN 1
ELSE 0
END
) AS RPT_POS_MATCHED
FROM tmp.tmp_mahp_qctag_archive_04_path_rpt p
INNER JOIN tmp.tmp_mahp_qctag_archive_00_06_path_docs d
ON d.MAHP_ID = p.MAHP_ID
AND d.DOC_KIND = 'SURGERY'
WHERE
LENGTH(p.RPT_POS_CLEAN) > 0
GROUP BY
p.MAHP_ID,
p.MEDTECH_RPT_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_06_path_pos_agg_key
ON tmp.tmp_mahp_qctag_archive_06_path_pos_agg (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第20步：病理诊断去空白文本（COALESCE exam_result,
     pathology_diagnosis_desc）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_06_path_diag;
CREATE TABLE tmp.tmp_mahp_qctag_archive_06_path_diag
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
DIAG_CLEAN text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_06_path_diag
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
DIAG_CLEAN
)
SELECT
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID,
p.MEDTECH_RPT_ID,
REGEXP_REPLACE(
COALESCE(rr.EXAM_RESULT,
     p.PATHOLOGY_DIAGNOSIS_DESC,
     ''),
'[[:space:]]',
'',
'g'
) AS DIAG_CLEAN
FROM tmp.tmp_mahp_qctag_archive_04_path_rpt p
LEFT JOIN tmp.tmp_mahp_qctag_archive_04_ris_result rr
ON rr.MAHP_ID = p.MAHP_ID
AND rr.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_06_path_diag_key
ON tmp.tmp_mahp_qctag_archive_06_path_diag (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第21步：病理诊断在已提交 12 类病程正文中的完整匹配
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_06_path_diag_ev;
CREATE TABLE tmp.tmp_mahp_qctag_archive_06_path_diag_ev
(
MAHP_ID varchar(64),
MEDTECH_RPT_ID numeric,
DIAG_MATCHED_PROGRESS numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_06_path_diag_ev
(
MAHP_ID,
MEDTECH_RPT_ID,
DIAG_MATCHED_PROGRESS
)
SELECT
rd.MAHP_ID,
rd.MEDTECH_RPT_ID,
MAX(
CASE
WHEN LENGTH(rd.DIAG_CLEAN) > 0
AND STRPOS(d.BODY_TEXT,
     rd.DIAG_CLEAN) > 0
THEN 1
ELSE 0
END
) AS DIAG_MATCHED_PROGRESS
FROM tmp.tmp_mahp_qctag_archive_06_path_diag rd
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_06_path_docs d
ON d.MAHP_ID = rd.MAHP_ID
AND d.DOC_KIND = 'PROGRESS'
GROUP BY
rd.MAHP_ID,
rd.MEDTECH_RPT_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_06_path_diag_ev_key
ON tmp.tmp_mahp_qctag_archive_06_path_diag_ev (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第22步：住院是否存在已提交一般手术记录
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_06_path_hassurg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_06_path_hassurg
(
MAHP_ID varchar(64),
HAS_SURGERY_DOC numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_06_path_hassurg
(
MAHP_ID,
HAS_SURGERY_DOC
)
SELECT
d.MAHP_ID,
MAX(
CASE
WHEN d.DOC_KIND = 'SURGERY' 
THEN 1
ELSE 0
END
) AS HAS_SURGERY_DOC
FROM tmp.tmp_mahp_qctag_archive_00_06_path_docs d
GROUP BY
d.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_06_path_hassurg_key
ON tmp.tmp_mahp_qctag_archive_06_path_hassurg (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第23步：每份病理报告是否存在同住院非作废医嘱
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_06_path_of;
CREATE TABLE tmp.tmp_mahp_qctag_archive_06_path_of
(
MAHP_ID varchar(64),
MEDTECH_RPT_ID numeric,
ORDER_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_06_path_of
(
MAHP_ID,
MEDTECH_RPT_ID,
ORDER_FLAG
)
SELECT
o.MAHP_ID,
o.MEDTECH_RPT_ID,
1 AS ORDER_FLAG
FROM tmp.tmp_mahp_qctag_archive_00_06_path_ord o
GROUP BY
o.MAHP_ID,
o.MEDTECH_RPT_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_06_path_of_key
ON tmp.tmp_mahp_qctag_archive_06_path_of (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第24步：住院粒度 MIN(严格符合)：医嘱非作废 + 有一般手术记录 + 标本/部位匹配 + 病程含病理诊断
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_06_path_enc_ev;
CREATE TABLE tmp.tmp_mahp_qctag_archive_06_path_enc_ev
(
MAHP_ID varchar(64),
REPORT_CNT numeric,
STRICT_MATCHED_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_06_path_enc_ev
(
MAHP_ID,
REPORT_CNT,
STRICT_MATCHED_FLAG
)
SELECT
p.MAHP_ID,
COUNT(*) AS REPORT_CNT,
MIN(
CASE
WHEN of.ORDER_FLAG IS NOT NULL
AND COALESCE(df.HAS_SURGERY_DOC,
     0) = 1
AND (
COALESCE(se.ORDER_SP_ALL_MATCHED,
     0) = 1
OR COALESCE(pe.RPT_POS_MATCHED,
     0) = 1
)
AND COALESCE(de.DIAG_MATCHED_PROGRESS,
     0) = 1
THEN 1
ELSE 0
END
) AS STRICT_MATCHED_FLAG
FROM tmp.tmp_mahp_qctag_archive_04_path_rpt p
LEFT JOIN tmp.tmp_mahp_qctag_archive_06_path_of of
ON of.MAHP_ID = p.MAHP_ID
AND of.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_06_path_hassurg df
ON df.MAHP_ID = p.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_06_path_sp_agg se
ON se.MAHP_ID = p.MAHP_ID
AND se.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_06_path_pos_agg pe
ON pe.MAHP_ID = p.MAHP_ID
AND pe.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_06_path_diag_ev de
ON de.MAHP_ID = p.MAHP_ID
AND de.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
GROUP BY
p.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_06_path_enc_ev_key
ON tmp.tmp_mahp_qctag_archive_06_path_enc_ev (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第25步：输出 06 病理记录符合标志
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_06_path;
CREATE TABLE tmp.tmp_mahp_qctag_archive_06_path
(
MAHP_ID varchar(64),
PATH_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_06_path
(
MAHP_ID,
PATH_COMP_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN e.STRICT_MATCHED_FLAG = 1 
THEN '98175'
ELSE '98176'
END AS PATH_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_06_path_enc_ev e
ON m.MAHP_ID = e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_06_path_key
ON tmp.tmp_mahp_qctag_archive_06_path (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第26步：正式住院培养结果候选行（377039培养报告/377041鉴定阴性，排除涂片与单独药敏）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_07_bac_rows;
CREATE TABLE tmp.tmp_mahp_qctag_archive_07_bac_rows
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
MEDTECH_RPT_RESULT_ID numeric,
CLIN_ORDER_ITEM_NO varchar(64),
RES_CLEAN text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_07_bac_rows
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
MEDTECH_RPT_RESULT_ID,
CLIN_ORDER_ITEM_NO,
RES_CLEAN
)
SELECT
m.MAHP_ID,
CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
CASE 
WHEN r.encounter_id ~ '^[0-9]+$' 
THEN r.encounter_id::numeric 
END AS ENCOUNTER_ID,
CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS MEDTECH_RPT_ID,
CASE 
WHEN ms.medtech_rpt_result_id ~ '^[0-9]+$' 
THEN ms.medtech_rpt_result_id::numeric 
END AS MEDTECH_RPT_RESULT_ID,
CAST(LEFT(r.clin_order_item_no,
     64) AS VARCHAR(64)) AS CLIN_ORDER_ITEM_NO,
REGEXP_REPLACE(COALESCE(ms.mis_culture_result,
     ''),
     '[[:space:]]',
     '',
     'g') AS RES_CLEAN
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN public.medtech_mis_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
INNER JOIN public.medtech_mis_report_result ms
ON ms.hospital_soid = r.hospital_soid
AND ms.medtech_rpt_id = r.medtech_rpt_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.medtech_rpt_status IN ('432962',
     '436610',
     '867698')
AND r.publish_at IS NOT NULL
AND COALESCE(ms.is_del,
     0) = 0
AND (
ms.mis_rpt_type_code IN ('377039',
     '377041')
OR (
ms.mis_rpt_type_code IS NULL
AND LENGTH(BTRIM(COALESCE(ms.mis_culture_result,
     ''))) > 0
AND COALESCE(ms.mis_rpt_type_name,
     '') NOT LIKE '%涂片%'
AND COALESCE(ms.mis_rpt_type_name,
     '') NOT LIKE '%药敏%'
)
);
CREATE INDEX idx_tmp_mahp_qctag_archive_07_bac_rows_key
ON tmp.tmp_mahp_qctag_archive_07_bac_rows (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第27步：候选培养报告（报告粒度去重）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_07_bac_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_07_bac_cand
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
CLIN_ORDER_ITEM_NO varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_07_bac_cand
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
CLIN_ORDER_ITEM_NO
)
SELECT
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID,
p.MEDTECH_RPT_ID,
p.CLIN_ORDER_ITEM_NO
FROM tmp.tmp_mahp_qctag_archive_07_bac_rows p
GROUP BY
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID,
p.MEDTECH_RPT_ID,
p.CLIN_ORDER_ITEM_NO;
CREATE INDEX idx_tmp_mahp_qctag_archive_07_bac_cand_key
ON tmp.tmp_mahp_qctag_archive_07_bac_cand (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第28步：候选报告对应有效住院医嘱项（报告->医嘱桥->执行项目->医嘱项->父医嘱非作废）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_07_bac_ord;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_07_bac_ord
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
CLI_ORDER_ID numeric,
CLI_ORDER_ITEM_ID numeric,
CS_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_07_bac_ord
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
CLI_ORDER_ID,
CLI_ORDER_ITEM_ID,
CS_ID
)
SELECT DISTINCT
c.MAHP_ID,
c.HOSPITAL_SOID_SRC,
c.ENCOUNTER_ID,
c.MEDTECH_RPT_ID,
i.cli_order_id AS CLI_ORDER_ID,
i.cli_order_item_id AS CLI_ORDER_ITEM_ID,
i.cs_id AS CS_ID
FROM tmp.tmp_mahp_qctag_archive_07_bac_cand c
INNER JOIN ods_win60.inp_cli_order_item i
ON i.hospital_soid = c.HOSPITAL_SOID_SRC
AND i.cli_order_item_id = 
CASE 
WHEN c.CLIN_ORDER_ITEM_NO ~ '^[0-9]+$' 
THEN c.CLIN_ORDER_ITEM_NO::numeric 
END
AND i.encounter_id = c.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status <> 98440
);
CREATE INDEX idx_tmp_mahp_qctag_archive_07_bac_ord_key
ON tmp.tmp_mahp_qctag_archive_00_07_bac_ord (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第29步：医嘱项对应 clinical_service 并判定细菌培养项与非细菌混合项
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_07_bac_cs;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_07_bac_cs
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
CS_ID numeric,
CS_NAME varchar(512),
CS_TYPE_CODE numeric,
BACTERIAL_ITEM_FLAG numeric,
MIXED_ITEM_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_07_bac_cs
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
CS_ID,
CS_NAME,
CS_TYPE_CODE,
BACTERIAL_ITEM_FLAG,
MIXED_ITEM_FLAG
)
SELECT
o.MAHP_ID,
o.HOSPITAL_SOID_SRC,
o.ENCOUNTER_ID,
o.MEDTECH_RPT_ID,
cs.cs_id AS CS_ID,
cs.cs_name AS CS_NAME,
cs.cs_type_code AS CS_TYPE_CODE,
CASE
WHEN cs.cs_type_code IN (98071,
     98076)
AND (
COALESCE(cs.cs_name,
     '') LIKE '%培养%'
OR COALESCE(cs.cs_name,
     '') LIKE '%一般细菌%'
OR (
COALESCE(cs.cs_name,
     '') LIKE '%细菌%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%涂片%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%染色%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%抗原%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%抗体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%核酸%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%内毒素%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%计数%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%定量%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%阴道病%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%呼气%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%尿素%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%荧光%'
AND UPPER(COALESCE(cs.cs_name,
     '')) NOT LIKE '%PCR%'
)
)
AND NOT (
(
COALESCE(cs.cs_name,
     '') LIKE '%真菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%霉菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%念珠菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%隐球菌%'
)
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细菌%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%需氧%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%厌氧%'
)
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%支原体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%衣原体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%病毒%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%胚胎%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%囊胚%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细胞%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%染色体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%指示剂%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养液%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%肝炎%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%梅毒%'
AND NOT (
COALESCE(cs.cs_name,
     '') LIKE '%涂片%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养%'
)
AND NOT (
COALESCE(cs.cs_name,
     '') LIKE '%药敏%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细菌%'
)
THEN 1
ELSE 0
END AS BACTERIAL_ITEM_FLAG,
CASE
WHEN cs.cs_type_code NOT IN (98071,
     98076)
OR (
(
COALESCE(cs.cs_name,
     '') LIKE '%真菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%霉菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%念珠菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%隐球菌%'
)
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细菌%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%需氧%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%厌氧%'
)
OR COALESCE(cs.cs_name,
     '') LIKE '%支原体%'
OR COALESCE(cs.cs_name,
     '') LIKE '%衣原体%'
OR COALESCE(cs.cs_name,
     '') LIKE '%病毒%'
OR COALESCE(cs.cs_name,
     '') LIKE '%肝炎%'
OR COALESCE(cs.cs_name,
     '') LIKE '%梅毒%'
OR (
COALESCE(cs.cs_name,
     '') LIKE '%涂片%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养%'
)
THEN 1
ELSE 0
END AS MIXED_ITEM_FLAG
FROM tmp.tmp_mahp_qctag_archive_00_07_bac_ord o
INNER JOIN ods_win60.clinical_service cs
ON cs.hospital_soid = o.HOSPITAL_SOID_SRC
AND cs.cs_id = o.CS_ID
WHERE
COALESCE(cs.is_del,
     0) = 0
AND COALESCE(cs.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_07_bac_cs_key
ON tmp.tmp_mahp_qctag_archive_00_07_bac_cs (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第30步：报告粒度细菌培养标志与非细菌混合项目标志
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_07_bac_cls;
CREATE TABLE tmp.tmp_mahp_qctag_archive_07_bac_cls
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
BACTERIAL_FLAG numeric,
MIXED_PROJECT_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_07_bac_cls
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
BACTERIAL_FLAG,
MIXED_PROJECT_FLAG
)
SELECT
c.MAHP_ID,
c.HOSPITAL_SOID_SRC,
c.ENCOUNTER_ID,
c.MEDTECH_RPT_ID,
MAX(c.BACTERIAL_ITEM_FLAG) AS BACTERIAL_FLAG,
MAX(c.MIXED_ITEM_FLAG) AS MIXED_PROJECT_FLAG
FROM tmp.tmp_mahp_qctag_archive_00_07_bac_cs c
GROUP BY
c.MAHP_ID,
c.HOSPITAL_SOID_SRC,
c.ENCOUNTER_ID,
c.MEDTECH_RPT_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_07_bac_cls_key
ON tmp.tmp_mahp_qctag_archive_07_bac_cls (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第31步：已确认的细菌培养正式报告队列（同时作为培养检查事件与记录符合对象）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_07_bac_hcr;
CREATE TABLE tmp.tmp_mahp_qctag_archive_07_bac_hcr
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
MIXED_PROJECT_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_07_bac_hcr
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
MIXED_PROJECT_FLAG
)
SELECT
c.MAHP_ID,
c.HOSPITAL_SOID_SRC,
c.ENCOUNTER_ID,
c.MEDTECH_RPT_ID,
c.MIXED_PROJECT_FLAG
FROM tmp.tmp_mahp_qctag_archive_07_bac_cls c
WHERE
c.BACTERIAL_FLAG = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_07_bac_hcr_key
ON tmp.tmp_mahp_qctag_archive_07_bac_hcr (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第32步：细菌培养住院粒度去重（用于培养检查标志）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_07_bac_hcr_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_07_bac_hcr_enc
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
RPT_CNT numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_07_bac_hcr_enc
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
RPT_CNT
)
SELECT
h.MAHP_ID,
h.HOSPITAL_SOID_SRC,
h.ENCOUNTER_ID,
COUNT(*) AS RPT_CNT
FROM tmp.tmp_mahp_qctag_archive_07_bac_hcr h
GROUP BY
h.MAHP_ID,
h.HOSPITAL_SOID_SRC,
h.ENCOUNTER_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_07_bac_hcr_enc_key
ON tmp.tmp_mahp_qctag_archive_07_bac_hcr_enc (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第33步：涉检住院的已提交未作废 12 类病程正文（去空白）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_07_bac_docs;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_07_bac_docs
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
ENCOUNTER_ID numeric,
INP_EMR_SET_ID numeric,
BODY_TEXT text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_07_bac_docs
(
MAHP_ID,
HOSPITAL_SOID_SRC,
ENCOUNTER_ID,
INP_EMR_SET_ID,
BODY_TEXT
)
SELECT
e.MAHP_ID,
e.HOSPITAL_SOID_SRC,
e.ENCOUNTER_ID,
s.inp_emr_set_id AS INP_EMR_SET_ID,
REGEXP_REPLACE(COALESCE(c.inp_emr_content_plain_text,
     ''),
     '[[:space:]]',
     '',
     'g') AS BODY_TEXT
FROM tmp.tmp_mahp_qctag_archive_07_bac_hcr_enc e
INNER JOIN ods_win60.inpatient_emr_set s
ON s.hospital_soid = e.HOSPITAL_SOID_SRC
AND s.encounter_id = e.ENCOUNTER_ID
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
AND c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (
s.inp_emr_status IS NULL
OR s.inp_emr_status <> 960076
)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND s.emr_document_concept_id IN (
399001365,
399001367,
399001369,
399001371,
399001373,
399001375,
399001377,
399001379,
399001381,
399001383,
399001385,
399001387
);
CREATE INDEX idx_tmp_mahp_qctag_archive_07_bac_docs_key
ON tmp.tmp_mahp_qctag_archive_00_07_bac_docs (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第34步：每条培养结果去空白后是否完整出现在同住院已提交 12 类病程正文
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_07_bac_res_ev;
CREATE TABLE tmp.tmp_mahp_qctag_archive_07_bac_res_ev
(
MAHP_ID varchar(64),
MEDTECH_RPT_ID numeric,
MEDTECH_RPT_RESULT_ID numeric,
RESULT_MATCHED numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_07_bac_res_ev
(
MAHP_ID,
MEDTECH_RPT_ID,
MEDTECH_RPT_RESULT_ID,
RESULT_MATCHED
)
SELECT
h.MAHP_ID,
h.MEDTECH_RPT_ID,
mr.MEDTECH_RPT_RESULT_ID,
MAX(
CASE
WHEN h.MIXED_PROJECT_FLAG = 1
OR LENGTH(mr.RES_CLEAN) = 0
OR d.BODY_TEXT IS NULL
THEN 0
WHEN STRPOS(d.BODY_TEXT,
     mr.RES_CLEAN) > 0 
THEN 1
ELSE 0
END
) AS RESULT_MATCHED
FROM tmp.tmp_mahp_qctag_archive_07_bac_hcr h
INNER JOIN tmp.tmp_mahp_qctag_archive_07_bac_rows mr
ON mr.MAHP_ID = h.MAHP_ID
AND mr.MEDTECH_RPT_ID = h.MEDTECH_RPT_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_07_bac_docs d
ON d.MAHP_ID = h.MAHP_ID
GROUP BY
h.MAHP_ID,
h.MEDTECH_RPT_ID,
mr.MEDTECH_RPT_RESULT_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_07_bac_res_ev_key
ON tmp.tmp_mahp_qctag_archive_07_bac_res_ev (MAHP_ID,
     MEDTECH_RPT_ID);
-- ----------------------------------------------------------------------------
-- 第35步：住院粒度 MIN(培养结果符合) —— 同住院全部培养结果行均达标才为 1
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_07_bac_enc_ev;
CREATE TABLE tmp.tmp_mahp_qctag_archive_07_bac_enc_ev
(
MAHP_ID varchar(64),
REPORT_CNT numeric,
MATCHED_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_07_bac_enc_ev
(
MAHP_ID,
REPORT_CNT,
MATCHED_FLAG
)
SELECT
h.MAHP_ID,
COUNT(DISTINCT h.MEDTECH_RPT_ID) AS REPORT_CNT,
MIN(COALESCE(rm.RESULT_MATCHED,
     0)) AS MATCHED_FLAG
FROM tmp.tmp_mahp_qctag_archive_07_bac_hcr h
LEFT JOIN tmp.tmp_mahp_qctag_archive_07_bac_res_ev rm
ON rm.MAHP_ID = h.MAHP_ID
AND rm.MEDTECH_RPT_ID = h.MEDTECH_RPT_ID
GROUP BY
h.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_07_bac_enc_ev_key
ON tmp.tmp_mahp_qctag_archive_07_bac_enc_ev (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 第36步：输出 07 细菌培养检查标志与记录符合标志
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_07_bac;
CREATE TABLE tmp.tmp_mahp_qctag_archive_07_bac
(
MAHP_ID varchar(64),
BAC_CULTURE_FLAG varchar(8),
BAC_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_07_bac
(
MAHP_ID,
BAC_CULTURE_FLAG,
BAC_COMP_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN COALESCE(he.RPT_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS BAC_CULTURE_FLAG,
CASE
WHEN e.MATCHED_FLAG = 1 
THEN '98175'
ELSE '98176'
END AS BAC_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_07_bac_hcr_enc he
ON m.MAHP_ID = he.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_07_bac_enc_ev e
ON m.MAHP_ID = e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_07_bac_key
ON tmp.tmp_mahp_qctag_archive_07_bac (MAHP_ID);
-- >>> frag_treat.sql
-- ============================================================
-- 08 抗菌药物使用标志与记录符合标志
-- 依据 ODS_SQL row036 抗菌药物使用记录符合率（复合）、row037 分子病历数、row038 分母病历数
-- 分母 ATB_DRUG_FLAG：最新有效首页住院，整次住院非作废药品医嘱项中抗菌五级
--   医嘱快照优先、空时由 medicine_detail 目录补空、并排除 263885 等非抗菌分级
--   经 exec_order_item 到有效未撤销 exec_plan_result 到有 operated_at 的 exec_action_record 证实实际使用
-- 分子 ATB_COMP_FLAG：同住院全部实际使用抗菌医嘱项均在同住院已提交未作废12类病程当前正文
--   出现原药名或去括号规格与剂型前后缀后的通用名词干（长度大于等于2）
-- 统计期条件与固定机构条件已去除，改由公共层主临时表驱动
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_08_atb_med;
CREATE TABLE tmp.tmp_mahp_qctag_archive_08_atb_med
(
MAHP_ID varchar(64),
MEDICINE_ID numeric,
CATALOG_LEVEL numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_08_atb_med
(
MAHP_ID,
MEDICINE_ID,
CATALOG_LEVEL
)
SELECT
m.MAHP_ID,
e.medicine_id,
CASE
WHEN COUNT(DISTINCT md.antibactrl_level_code) = 1 
THEN MIN(md.antibactrl_level_code)
ELSE NULL
END AS CATALOG_LEVEL
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.exec_order_item e
ON e.hospital_soid = i.hospital_soid
AND e.cli_order_item_id = i.cli_order_item_id
INNER JOIN ods_win60.medicine_detail md
ON md.hospital_soid = e.hospital_soid
AND md.medicine_id = e.medicine_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND COALESCE(md.is_del,
     0) = 0
AND COALESCE(md.lake_del_flag,
     0) = 0
AND md.antibactrl_level_code IS NOT NULL
GROUP BY
m.MAHP_ID,
e.medicine_id;
CREATE INDEX idx_tmp_mahp_qctag_archive_08_atb_med_key
ON tmp.tmp_mahp_qctag_archive_08_atb_med (MAHP_ID,
     MEDICINE_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_08_atb_evid;
CREATE TABLE tmp.tmp_mahp_qctag_archive_08_atb_evid
(
MAHP_ID varchar(64),
EXEC_ORDER_ITEM_ID numeric,
EXEC_ORDER_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_08_atb_evid
(
MAHP_ID,
EXEC_ORDER_ITEM_ID,
EXEC_ORDER_ID
)
SELECT DISTINCT
m.MAHP_ID,
e.exec_order_item_id,
e.exec_order_id
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.exec_order_item e
ON e.hospital_soid = i.hospital_soid
AND e.cli_order_item_id = i.cli_order_item_id
INNER JOIN ods_win60.exec_plan_result pr
ON pr.hospital_soid = e.hospital_soid
AND pr.exec_order_item_id = e.exec_order_item_id
AND pr.exec_order_id = e.exec_order_id
INNER JOIN ods_win60.exec_action_record ar
ON ar.hospital_soid = pr.hospital_soid
AND ar.exec_action_record_id = pr.exec_action_record_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND COALESCE(pr.is_del,
     0) = 0
AND COALESCE(pr.lake_del_flag,
     0) = 0
AND pr.exec_revoke_id IS NULL
AND pr.exec_plan_result_status IN (399289221,
     399554507,
     399554508)
AND COALESCE(ar.is_del,
     0) = 0
AND COALESCE(ar.lake_del_flag,
     0) = 0
AND ar.operated_at IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_08_atb_evid_key
ON tmp.tmp_mahp_qctag_archive_08_atb_evid (MAHP_ID,
     EXEC_ORDER_ITEM_ID,
     EXEC_ORDER_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_08_atb_item_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_08_atb_item_raw
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ITEM_ID numeric,
MEDICINE_ID numeric,
CS_NAME varchar(256),
GOODS_NAME varchar(256),
MEDICINE_NAME varchar(256),
CS_TYPE_CODE numeric,
ANTIBACTRL_LEVEL_CODE numeric,
CATALOG_LEVEL numeric,
ORDER_STATUS_OK smallint,
EXEC_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_08_atb_item_raw
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ITEM_ID,
MEDICINE_ID,
CS_NAME,
GOODS_NAME,
MEDICINE_NAME,
CS_TYPE_CODE,
ANTIBACTRL_LEVEL_CODE,
CATALOG_LEVEL,
ORDER_STATUS_OK,
EXEC_FLAG
)
SELECT
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
i.cli_order_item_id,
MAX(e.medicine_id) AS MEDICINE_ID,
MAX(i.cs_name) AS CS_NAME,
MAX(i.goods_name) AS GOODS_NAME,
MAX(e.medicine_name) AS MEDICINE_NAME,
MAX(i.cs_type_code) AS CS_TYPE_CODE,
MAX(i.antibactrl_level_code) AS ANTIBACTRL_LEVEL_CODE,
MAX(md.CATALOG_LEVEL) AS CATALOG_LEVEL,
MAX(
CASE
WHEN o.cli_order_status IS NULL
OR o.cli_order_status NOT IN (98440,
     399679731)
THEN 1
ELSE 0
END) AS ORDER_STATUS_OK,
MAX(
CASE
WHEN ev.EXEC_ORDER_ITEM_ID IS NOT NULL 
THEN 1
ELSE 0
END) AS EXEC_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
INNER JOIN ods_win60.exec_order_item e
ON e.hospital_soid = i.hospital_soid
AND e.cli_order_item_id = i.cli_order_item_id
LEFT JOIN tmp.tmp_mahp_qctag_archive_08_atb_med md
ON md.MAHP_ID = m.MAHP_ID
AND md.MEDICINE_ID = e.medicine_id
LEFT JOIN tmp.tmp_mahp_qctag_archive_08_atb_evid ev
ON ev.MAHP_ID = m.MAHP_ID
AND ev.EXEC_ORDER_ITEM_ID = e.exec_order_item_id
AND ev.EXEC_ORDER_ID = e.exec_order_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
i.cli_order_item_id;
CREATE INDEX idx_tmp_mahp_qctag_archive_08_atb_item_raw_key
ON tmp.tmp_mahp_qctag_archive_08_atb_item_raw (MAHP_ID,
     CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_08_atb_item;
CREATE TABLE tmp.tmp_mahp_qctag_archive_08_atb_item
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ITEM_ID numeric,
CS_RAW varchar(256),
GOODS_RAW varchar(256),
MED_RAW varchar(256),
GEN_STEM_RAW varchar(256),
DRUG_KEY varchar(800)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_08_atb_item
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ITEM_ID,
CS_RAW,
GOODS_RAW,
MED_RAW,
GEN_STEM_RAW,
DRUG_KEY
)
SELECT
t.MAHP_ID,
t.MAHP_ID_SRC,
t.HOSPITAL_SOID_SRC,
t.CLI_ORDER_ITEM_ID,
BTRIM(COALESCE(t.CS_NAME,
     '')) AS CS_RAW,
BTRIM(COALESCE(t.GOODS_NAME,
     '')) AS GOODS_RAW,
BTRIM(COALESCE(t.MEDICINE_NAME,
     '')) AS MED_RAW,
REGEXP_REPLACE(
REGEXP_REPLACE(
REGEXP_REPLACE(
BTRIM(COALESCE(t.CS_NAME,
     t.MEDICINE_NAME,
     t.GOODS_NAME,
     '')),
'(\([^)]*\)|（[^）]*）|\[[^]]*\]|【[^】]*】)',
'',
'g'
),
'^(注射用|口服|外用|滴眼用|复方)',
''
),
'(氯化钠注射液|葡萄糖注射液|注射用无菌粉末|注射液|注射剂|干混悬剂|缓释胶囊|肠溶胶囊|硬胶囊|软胶囊|胶囊|分散片|缓释片|控释片|肠溶片|咀嚼片|薄膜衣片|糖衣片|片|颗粒剂|颗粒|口服溶液|口服液|混悬液|滴眼液|滴耳液|眼膏|软膏|乳膏|凝胶|喷雾剂|粉针|栓)$',
''
) AS GEN_STEM_RAW,
BTRIM(COALESCE(t.CS_NAME,
     ''))
|| '|' || BTRIM(COALESCE(t.GOODS_NAME,
     ''))
|| '|' || BTRIM(COALESCE(t.MEDICINE_NAME,
     '')) AS DRUG_KEY
FROM tmp.tmp_mahp_qctag_archive_08_atb_item_raw t
WHERE
t.ORDER_STATUS_OK = 1
AND t.EXEC_FLAG = 1
AND (
t.ANTIBACTRL_LEVEL_CODE IN (138399,
     138400,
     138401,
     399632529,
     399632530)
OR (
t.ANTIBACTRL_LEVEL_CODE IS NULL
AND t.CS_TYPE_CODE IN (98095,
     98096,
     98097)
)
)
AND COALESCE(t.ANTIBACTRL_LEVEL_CODE,
     t.CATALOG_LEVEL) IN (138399,
     138400,
     138401,
     399632529,
     399632530);
CREATE INDEX idx_tmp_mahp_qctag_archive_08_atb_item_key
ON tmp.tmp_mahp_qctag_archive_08_atb_item (MAHP_ID,
     CLI_ORDER_ITEM_ID);
CREATE INDEX idx_tmp_mahp_qctag_archive_08_atb_item_drug
ON tmp.tmp_mahp_qctag_archive_08_atb_item (MAHP_ID,
     DRUG_KEY);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_08_atb_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_08_atb_doc
(
MAHP_ID varchar(64),
INP_EMR_SET_ID numeric,
INP_EMR_RECORD_ID numeric,
BODY_TEXT text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_08_atb_doc
(
MAHP_ID,
INP_EMR_SET_ID,
INP_EMR_RECORD_ID,
BODY_TEXT
)
SELECT DISTINCT
t.MAHP_ID,
s.inp_emr_set_id,
s.inp_emr_record_id,
COALESCE(c.inp_emr_content_plain_text,
     '') AS BODY_TEXT
FROM tmp.tmp_mahp_qctag_archive_08_atb_item t
INNER JOIN ods_win60.inpatient_emr_set s
ON t.MAHP_ID_SRC = s.encounter_id
AND t.HOSPITAL_SOID_SRC = s.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
AND c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND s.emr_document_concept_id IN (
399001365,
399001367,
399001369,
399001371,
399001373,
399001375,
399001377,
399001379,
399001381,
399001383,
399001385,
399001387
);
CREATE INDEX idx_tmp_mahp_qctag_archive_08_atb_doc_key
ON tmp.tmp_mahp_qctag_archive_00_08_atb_doc (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_08_atb_drug;
CREATE TABLE tmp.tmp_mahp_qctag_archive_08_atb_drug
(
MAHP_ID varchar(64),
DRUG_KEY varchar(800),
CS_RAW varchar(256),
GOODS_RAW varchar(256),
MED_RAW varchar(256),
GEN_STEM varchar(256)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_08_atb_drug
(
MAHP_ID,
DRUG_KEY,
CS_RAW,
GOODS_RAW,
MED_RAW,
GEN_STEM
)
SELECT
u.MAHP_ID,
u.DRUG_KEY,
MAX(u.CS_RAW) AS CS_RAW,
MAX(u.GOODS_RAW) AS GOODS_RAW,
MAX(u.MED_RAW) AS MED_RAW,
MAX(
CASE
WHEN LENGTH(u.GEN_STEM_RAW) >= 2 
THEN u.GEN_STEM_RAW
ELSE NULL
END) AS GEN_STEM
FROM tmp.tmp_mahp_qctag_archive_08_atb_item u
GROUP BY
u.MAHP_ID,
u.DRUG_KEY;
CREATE INDEX idx_tmp_mahp_qctag_archive_08_atb_drug_key
ON tmp.tmp_mahp_qctag_archive_08_atb_drug (MAHP_ID,
     DRUG_KEY);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_08_atb_eval;
CREATE TABLE tmp.tmp_mahp_qctag_archive_08_atb_eval
(
MAHP_ID varchar(64),
DRUG_KEY varchar(800),
DRUG_MATCHED smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_08_atb_eval
(
MAHP_ID,
DRUG_KEY,
DRUG_MATCHED
)
SELECT
u.MAHP_ID,
u.DRUG_KEY,
MAX(
CASE
WHEN d.BODY_TEXT IS NULL 
THEN 0
WHEN LENGTH(u.CS_RAW) > 0 
AND STRPOS(d.BODY_TEXT,
     u.CS_RAW) > 0 
THEN 1
WHEN LENGTH(u.GOODS_RAW) > 0 
AND STRPOS(d.BODY_TEXT,
     u.GOODS_RAW) > 0 
THEN 1
WHEN LENGTH(u.MED_RAW) > 0 
AND STRPOS(d.BODY_TEXT,
     u.MED_RAW) > 0 
THEN 1
WHEN u.GEN_STEM IS NOT NULL 
AND STRPOS(d.BODY_TEXT,
     u.GEN_STEM) > 0 
THEN 1
ELSE 0
END) AS DRUG_MATCHED
FROM tmp.tmp_mahp_qctag_archive_08_atb_drug u
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_08_atb_doc d
ON d.MAHP_ID = u.MAHP_ID
GROUP BY
u.MAHP_ID,
u.DRUG_KEY;
CREATE INDEX idx_tmp_mahp_qctag_archive_08_atb_eval_key
ON tmp.tmp_mahp_qctag_archive_08_atb_eval (MAHP_ID,
     DRUG_KEY);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_08_atb_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_08_atb_enc
(
MAHP_ID varchar(64),
ITEM_CNT numeric,
MATCHED_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_08_atb_enc
(
MAHP_ID,
ITEM_CNT,
MATCHED_FLAG
)
SELECT
a.MAHP_ID,
COUNT(*) AS ITEM_CNT,
MIN(COALESCE(v.DRUG_MATCHED,
     0)) AS MATCHED_FLAG
FROM tmp.tmp_mahp_qctag_archive_08_atb_item a
LEFT JOIN tmp.tmp_mahp_qctag_archive_08_atb_eval v
ON v.MAHP_ID = a.MAHP_ID
AND v.DRUG_KEY = a.DRUG_KEY
GROUP BY
a.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_08_atb_enc_key
ON tmp.tmp_mahp_qctag_archive_08_atb_enc (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_08_atb;
CREATE TABLE tmp.tmp_mahp_qctag_archive_08_atb
(
MAHP_ID varchar(64),
ATB_DRUG_FLAG varchar(8),
ATB_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_08_atb
(
MAHP_ID,
ATB_DRUG_FLAG,
ATB_COMP_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN e.MAHP_ID IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ATB_DRUG_FLAG,
CASE
WHEN e.MATCHED_FLAG = 1 
THEN '98175'
ELSE '98176'
END AS ATB_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_08_atb_enc e
ON m.MAHP_ID = e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_08_atb_key
ON tmp.tmp_mahp_qctag_archive_08_atb (MAHP_ID);
-- ============================================================
-- 09 恶性肿瘤化学治疗标志与记录符合标志
-- 依据 ODS_SQL row039 恶性肿瘤化学治疗记录符合率（复合）、row040 分子病历数、row041 分母病历数
-- 分母 CHEMO_TREAT_FLAG：业务诊断命中 Z51.1 或 C00-C97 或 D00-D09（排除 152551 输入错误，不限主次）
--   且整次住院非作废西药医嘱中的化疗医嘱项经执行链证实实际执行
-- 分子 CHEMO_COMP_FLAG：同住院全部实际执行化疗医嘱项均在同住院已提交未作废12类病程当前正文
--   出现原药名或标准化通用成分名（长度大于等于2，拒绝化疗等泛词）
-- 细胞毒化疗通用成分目录按 ODS_SQL 内联的 52 种专用细胞毒药与 3 种多用途药原样保留为 SQL 条件
-- 统计期条件与固定机构条件已去除，改由公共层主临时表驱动
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_09_chemo_diag;
CREATE TABLE tmp.tmp_mahp_qctag_archive_09_chemo_diag
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
DIAGNOSIS_NO varchar(512),
DX_NORM varchar(512)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_09_chemo_diag
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
DIAGNOSIS_NO,
DX_NORM
)
SELECT
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
d.diagnosis_no,
REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[^A-Z0-9]',
     '',
     'g') AS DX_NORM
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON m.MAHP_ID_SRC = d.encounter_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.diagnosis_status IS NULL 
OR d.diagnosis_status <> 152551);
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_diag_key
ON tmp.tmp_mahp_qctag_archive_09_chemo_diag (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_09_chemo_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_09_chemo_enc
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
ENC_Z511_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_09_chemo_enc
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
ENC_Z511_FLAG
)
SELECT
d.MAHP_ID,
d.MAHP_ID_SRC,
d.HOSPITAL_SOID_SRC,
MAX(
CASE
WHEN SUBSTR(d.DX_NORM,
     1,
     4) = 'Z511' 
THEN 1
ELSE 0
END) AS ENC_Z511_FLAG
FROM tmp.tmp_mahp_qctag_archive_09_chemo_diag d
GROUP BY
d.MAHP_ID,
d.MAHP_ID_SRC,
d.HOSPITAL_SOID_SRC
HAVING
SUM(
CASE
WHEN (
(
d.DX_NORM ~ '^C[0-9]{2}'
AND SUBSTR(d.DX_NORM,
     1,
     3) BETWEEN 'C00' 
AND 'C97'
)
OR d.DX_NORM ~ '^D0[0-9]'
OR SUBSTR(d.DX_NORM,
     1,
     4) = 'Z511'
) 
THEN 1
ELSE 0
END) > 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_enc_key
ON tmp.tmp_mahp_qctag_archive_09_chemo_enc (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_09_chemo_onc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_09_chemo_onc
(
MAHP_ID varchar(64),
CLI_ORDER_ITEM_ID numeric,
ONC_CHEMO_METHOD smallint,
ONC_NONCHEMO_METHOD smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_09_chemo_onc
(
MAHP_ID,
CLI_ORDER_ITEM_ID,
ONC_CHEMO_METHOD,
ONC_NONCHEMO_METHOD
)
SELECT
m.MAHP_ID,
i.cli_order_item_id,
MAX(
CASE
WHEN oi.treatment_method_code = 138451 
THEN 1
ELSE 0
END) AS ONC_CHEMO_METHOD,
MAX(
CASE
WHEN oi.treatment_method_code IN (138449,
     138450,
     138452) 
THEN 1
ELSE 0
END) AS ONC_NONCHEMO_METHOD
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.onc_treatment_order oo
ON oo.hospital_soid = i.hospital_soid
AND oo.cli_order_id = i.cli_order_id
INNER JOIN ods_win60.onc_treatment_order_item oi
ON oi.onc_treatment_order_id = oo.onc_treatment_order_id
AND oi.hospital_soid = oo.hospital_soid
AND oi.cs_id = i.cs_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(oo.is_del,
     0) = 0
AND COALESCE(oo.lake_del_flag,
     0) = 0
AND (oo.cli_order_status IS NULL 
OR oo.cli_order_status NOT IN (98440,
     399679731))
AND COALESCE(oi.is_del,
     0) = 0
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
i.cli_order_item_id;
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_onc_key
ON tmp.tmp_mahp_qctag_archive_09_chemo_onc (MAHP_ID,
     CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_09_chemo_exec_item;
CREATE TABLE tmp.tmp_mahp_qctag_archive_09_chemo_exec_item
(
MAHP_ID varchar(64),
CLI_ORDER_ITEM_ID numeric,
MEDICINE_NAME varchar(256)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_09_chemo_exec_item
(
MAHP_ID,
CLI_ORDER_ITEM_ID,
MEDICINE_NAME
)
SELECT
m.MAHP_ID,
i.cli_order_item_id,
MAX(e.medicine_name) AS MEDICINE_NAME
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.exec_order_item e
ON e.hospital_soid = i.hospital_soid
AND e.cli_order_item_id = i.cli_order_item_id
INNER JOIN ods_win60.exec_plan_result pr
ON pr.hospital_soid = e.hospital_soid
AND pr.exec_order_item_id = e.exec_order_item_id
AND pr.exec_order_id = e.exec_order_id
INNER JOIN ods_win60.exec_action_record ar
ON ar.hospital_soid = pr.hospital_soid
AND ar.exec_action_record_id = pr.exec_action_record_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND COALESCE(pr.is_del,
     0) = 0
AND COALESCE(pr.lake_del_flag,
     0) = 0
AND pr.exec_revoke_id IS NULL
AND pr.exec_plan_result_status IN (399289221,
     399554507,
     399554508)
AND COALESCE(ar.is_del,
     0) = 0
AND COALESCE(ar.lake_del_flag,
     0) = 0
AND ar.operated_at IS NOT NULL
GROUP BY
m.MAHP_ID,
i.cli_order_item_id;
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_exec_item_key
ON tmp.tmp_mahp_qctag_archive_09_chemo_exec_item (MAHP_ID,
     CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_09_chemo_item_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_09_chemo_item_raw
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ITEM_ID numeric,
ENC_Z511_FLAG smallint,
CS_NAME varchar(256),
GOODS_NAME varchar(256),
CS_TYPE_CODE numeric,
TREAT_METHOD_CHEMO smallint,
TREAT_METHOD_NONCHEMO smallint,
ORDER_STATUS_OK smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_09_chemo_item_raw
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ITEM_ID,
ENC_Z511_FLAG,
CS_NAME,
GOODS_NAME,
CS_TYPE_CODE,
TREAT_METHOD_CHEMO,
TREAT_METHOD_NONCHEMO,
ORDER_STATUS_OK
)
SELECT
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
i.cli_order_item_id,
MAX(e.ENC_Z511_FLAG) AS ENC_Z511_FLAG,
MAX(i.cs_name) AS CS_NAME,
MAX(i.goods_name) AS GOODS_NAME,
MAX(i.cs_type_code) AS CS_TYPE_CODE,
MAX(
CASE
WHEN i.treatment_method_code = 138451
OR oni.ONC_CHEMO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_CHEMO,
MAX(
CASE
WHEN i.treatment_method_code IN (138449,
     138450,
     138452)
OR oni.ONC_NONCHEMO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_NONCHEMO,
MAX(
CASE
WHEN o.cli_order_status IS NULL
OR o.cli_order_status NOT IN (98440,
     399679731)
THEN 1
ELSE 0
END) AS ORDER_STATUS_OK
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_09_chemo_enc e
ON e.MAHP_ID = m.MAHP_ID
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
LEFT JOIN tmp.tmp_mahp_qctag_archive_09_chemo_onc oni
ON oni.MAHP_ID = m.MAHP_ID
AND oni.CLI_ORDER_ITEM_ID = i.cli_order_item_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
i.cli_order_item_id;
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_item_raw_key
ON tmp.tmp_mahp_qctag_archive_09_chemo_item_raw (MAHP_ID,
     CLI_ORDER_ITEM_ID);
-- 第06步：按目录顺序取首个命中的通用成分名
-- 注意异环磷酰胺排在环磷酰胺之前，避免异环磷酰胺被误判为环磷酰胺
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_09_chemo_item_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_09_chemo_item_cand
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ITEM_ID numeric,
ENC_Z511_FLAG smallint,
CS_RAW varchar(256),
GOODS_RAW varchar(256),
GENERIC_NAME varchar(64),
GEN_STEM_RAW varchar(256),
EXPLICIT_CHEMO_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_09_chemo_item_cand
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ITEM_ID,
ENC_Z511_FLAG,
CS_RAW,
GOODS_RAW,
GENERIC_NAME,
GEN_STEM_RAW,
EXPLICIT_CHEMO_FLAG
)
SELECT
t.MAHP_ID,
t.MAHP_ID_SRC,
t.HOSPITAL_SOID_SRC,
t.CLI_ORDER_ITEM_ID,
t.ENC_Z511_FLAG,
BTRIM(COALESCE(t.CS_NAME,
     '')) AS CS_RAW,
BTRIM(COALESCE(t.GOODS_NAME,
     '')) AS GOODS_RAW,
CASE
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%顺铂%' 
THEN '顺铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%卡铂%' 
THEN '卡铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%奥沙利铂%' 
THEN '奥沙利铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%洛铂%' 
THEN '洛铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%奈达铂%' 
THEN '奈达铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%紫杉醇%' 
THEN '紫杉醇'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%多西他赛%' 
THEN '多西他赛'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%卡巴他赛%' 
THEN '卡巴他赛'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%培美曲塞%' 
THEN '培美曲塞'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%吉西他滨%' 
THEN '吉西他滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%卡培他滨%' 
THEN '卡培他滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%氟尿嘧啶%' 
THEN '氟尿嘧啶'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替吉奥%' 
THEN '替吉奥'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替加氟%' 
THEN '替加氟'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%阿糖胞苷%' 
THEN '阿糖胞苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%雷替曲塞%' 
THEN '雷替曲塞'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%氟达拉滨%' 
THEN '氟达拉滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%克拉屈滨%' 
THEN '克拉屈滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%地西他滨%' 
THEN '地西他滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%阿扎胞苷%' 
THEN '阿扎胞苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%依托泊苷%' 
THEN '依托泊苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%伊立替康%' 
THEN '伊立替康'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%拓扑替康%' 
THEN '拓扑替康'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替尼泊苷%' 
THEN '替尼泊苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%表柔比星%' 
THEN '表柔比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%多柔比星%' 
THEN '多柔比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%吡柔比星%' 
THEN '吡柔比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%柔红霉素%' 
THEN '柔红霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%伊达比星%' 
THEN '伊达比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%米托蒽醌%' 
THEN '米托蒽醌'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%博来霉素%' 
THEN '博来霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%平阳霉素%' 
THEN '平阳霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%丝裂霉素%' 
THEN '丝裂霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%放线菌素D%' 
THEN '放线菌素D'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春新碱%' 
THEN '长春新碱'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春瑞滨%' 
THEN '长春瑞滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春地辛%' 
THEN '长春地辛'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春花碱%' 
THEN '长春花碱'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%高三尖杉酯碱%' 
THEN '高三尖杉酯碱'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%异环磷酰胺%' 
THEN '异环磷酰胺'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替莫唑胺%' 
THEN '替莫唑胺'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%达卡巴嗪%' 
THEN '达卡巴嗪'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%苯达莫司汀%' 
THEN '苯达莫司汀'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%苯丁酸氮芥%' 
THEN '苯丁酸氮芥'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%美法仑%' 
THEN '美法仑'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%白消安%' 
THEN '白消安'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%洛莫司汀%' 
THEN '洛莫司汀'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%司莫司汀%' 
THEN '司莫司汀'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%硼替佐米%' 
THEN '硼替佐米'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%门冬酰胺酶%' 
THEN '门冬酰胺酶'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%三氧化二砷%' 
THEN '三氧化二砷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%艾立布林%' 
THEN '艾立布林'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%甲氨蝶呤%' 
THEN '甲氨蝶呤'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%环磷酰胺%' 
THEN '环磷酰胺'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%羟基脲%' 
THEN '羟基脲'
ELSE NULL
END AS GENERIC_NAME,
REGEXP_REPLACE(
REGEXP_REPLACE(
REGEXP_REPLACE(
BTRIM(COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '')),
'(\([^)]*\)|（[^）]*）|\[[^]]*\]|【[^】]*】|★)',
'',
'g'
),
'^(注射用|口服|外用|复方)',
''
),
'(氯化钠注射液|葡萄糖注射液|注射用无菌粉末|注射液|注射剂|胶囊|分散片|缓释片|肠溶片|片|颗粒|口服液|粉针|栓)$',
''
) AS GEN_STEM_RAW,
t.TREAT_METHOD_CHEMO AS EXPLICIT_CHEMO_FLAG
FROM tmp.tmp_mahp_qctag_archive_09_chemo_item_raw t
WHERE
t.ORDER_STATUS_OK = 1
AND t.TREAT_METHOD_NONCHEMO = 0
AND t.CS_TYPE_CODE IN (98094,
     98095)
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%示踪%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%滴眼%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%眼膏%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%眼用%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%软膏%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%乳膏%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%洗剂%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%贴剂%';
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_item_cand_key
ON tmp.tmp_mahp_qctag_archive_09_chemo_item_cand (MAHP_ID,
     CLI_ORDER_ITEM_ID);
-- 第07步：证实实际执行并落实资格判定
-- 明确 138451 化疗方法的医嘱项直接纳入
-- 命中细胞毒通用成分的医嘱项纳入，其中甲氨蝶呤、环磷酰胺、羟基脲三种多用途药
-- 还须同住院业务诊断含 Z51.1，异环磷酰胺按目录属专用细胞毒药不在此三药之列
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_09_chemo_executed;
CREATE TABLE tmp.tmp_mahp_qctag_archive_09_chemo_executed
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ITEM_ID numeric,
CS_RAW varchar(256),
GOODS_RAW varchar(256),
MED_RAW varchar(256),
GENERIC_STEM varchar(256),
DRUG_KEY varchar(800)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_09_chemo_executed
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ITEM_ID,
CS_RAW,
GOODS_RAW,
MED_RAW,
GENERIC_STEM,
DRUG_KEY
)
SELECT
c.MAHP_ID,
c.MAHP_ID_SRC,
c.HOSPITAL_SOID_SRC,
c.CLI_ORDER_ITEM_ID,
c.CS_RAW,
c.GOODS_RAW,
BTRIM(COALESCE(x.MEDICINE_NAME,
     '')) AS MED_RAW,
COALESCE(
c.GENERIC_NAME,
CASE
WHEN LENGTH(c.GEN_STEM_RAW) >= 2 
THEN c.GEN_STEM_RAW
ELSE ''
END
) AS GENERIC_STEM,
c.CS_RAW
|| '|' || c.GOODS_RAW
|| '|' || BTRIM(COALESCE(x.MEDICINE_NAME,
     '')) AS DRUG_KEY
FROM tmp.tmp_mahp_qctag_archive_09_chemo_item_cand c
INNER JOIN tmp.tmp_mahp_qctag_archive_09_chemo_exec_item x
ON x.MAHP_ID = c.MAHP_ID
AND x.CLI_ORDER_ITEM_ID = c.CLI_ORDER_ITEM_ID
WHERE
c.EXPLICIT_CHEMO_FLAG = 1
OR (
c.GENERIC_NAME IS NOT NULL
AND (
c.GENERIC_NAME NOT IN ('甲氨蝶呤',
     '环磷酰胺',
     '羟基脲')
OR c.ENC_Z511_FLAG = 1
)
);
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_executed_key
ON tmp.tmp_mahp_qctag_archive_09_chemo_executed (MAHP_ID,
     DRUG_KEY);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_09_chemo_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_09_chemo_doc
(
MAHP_ID varchar(64),
INP_EMR_SET_ID numeric,
INP_EMR_RECORD_ID numeric,
BODY_TEXT text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_09_chemo_doc
(
MAHP_ID,
INP_EMR_SET_ID,
INP_EMR_RECORD_ID,
BODY_TEXT
)
SELECT DISTINCT
u.MAHP_ID,
s.inp_emr_set_id,
s.inp_emr_record_id,
COALESCE(c.inp_emr_content_plain_text,
     '') AS BODY_TEXT
FROM tmp.tmp_mahp_qctag_archive_09_chemo_executed u
INNER JOIN ods_win60.inpatient_emr_set s
ON u.MAHP_ID_SRC = s.encounter_id
AND u.HOSPITAL_SOID_SRC = s.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
AND c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND s.emr_document_concept_id IN (
399001365,
399001367,
399001369,
399001371,
399001373,
399001375,
399001377,
399001379,
399001381,
399001383,
399001385,
399001387
);
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_doc_key
ON tmp.tmp_mahp_qctag_archive_00_09_chemo_doc (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_09_chemo_drug;
CREATE TABLE tmp.tmp_mahp_qctag_archive_09_chemo_drug
(
MAHP_ID varchar(64),
DRUG_KEY varchar(800),
CS_RAW varchar(256),
GOODS_RAW varchar(256),
MED_RAW varchar(256),
GENERIC_STEM varchar(256)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_09_chemo_drug
(
MAHP_ID,
DRUG_KEY,
CS_RAW,
GOODS_RAW,
MED_RAW,
GENERIC_STEM
)
SELECT
u.MAHP_ID,
u.DRUG_KEY,
MAX(u.CS_RAW) AS CS_RAW,
MAX(u.GOODS_RAW) AS GOODS_RAW,
MAX(u.MED_RAW) AS MED_RAW,
MAX(u.GENERIC_STEM) AS GENERIC_STEM
FROM tmp.tmp_mahp_qctag_archive_09_chemo_executed u
GROUP BY
u.MAHP_ID,
u.DRUG_KEY;
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_drug_key
ON tmp.tmp_mahp_qctag_archive_09_chemo_drug (MAHP_ID,
     DRUG_KEY);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_09_chemo_eval;
CREATE TABLE tmp.tmp_mahp_qctag_archive_09_chemo_eval
(
MAHP_ID varchar(64),
DRUG_KEY varchar(800),
DRUG_MATCHED smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_09_chemo_eval
(
MAHP_ID,
DRUG_KEY,
DRUG_MATCHED
)
SELECT
u.MAHP_ID,
u.DRUG_KEY,
MAX(
CASE
WHEN d.BODY_TEXT IS NULL 
THEN 0
WHEN u.CS_RAW <> '' 
AND STRPOS(d.BODY_TEXT,
     u.CS_RAW) > 0 
THEN 1
WHEN u.GOODS_RAW <> '' 
AND STRPOS(d.BODY_TEXT,
     u.GOODS_RAW) > 0 
THEN 1
WHEN u.MED_RAW <> '' 
AND STRPOS(d.BODY_TEXT,
     u.MED_RAW) > 0 
THEN 1
WHEN u.GENERIC_STEM <> '' 
AND STRPOS(d.BODY_TEXT,
     u.GENERIC_STEM) > 0 
THEN 1
ELSE 0
END) AS DRUG_MATCHED
FROM tmp.tmp_mahp_qctag_archive_09_chemo_drug u
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_09_chemo_doc d
ON d.MAHP_ID = u.MAHP_ID
GROUP BY
u.MAHP_ID,
u.DRUG_KEY;
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_eval_key
ON tmp.tmp_mahp_qctag_archive_09_chemo_eval (MAHP_ID,
     DRUG_KEY);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_09_chemo_enc_ev;
CREATE TABLE tmp.tmp_mahp_qctag_archive_09_chemo_enc_ev
(
MAHP_ID varchar(64),
ITEM_CNT numeric,
MATCHED_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_09_chemo_enc_ev
(
MAHP_ID,
ITEM_CNT,
MATCHED_FLAG
)
SELECT
a.MAHP_ID,
COUNT(*) AS ITEM_CNT,
MIN(COALESCE(v.DRUG_MATCHED,
     0)) AS MATCHED_FLAG
FROM tmp.tmp_mahp_qctag_archive_09_chemo_executed a
LEFT JOIN tmp.tmp_mahp_qctag_archive_09_chemo_eval v
ON v.MAHP_ID = a.MAHP_ID
AND v.DRUG_KEY = a.DRUG_KEY
GROUP BY
a.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_enc_ev_key
ON tmp.tmp_mahp_qctag_archive_09_chemo_enc_ev (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_09_chemo;
CREATE TABLE tmp.tmp_mahp_qctag_archive_09_chemo
(
MAHP_ID varchar(64),
CHEMO_TREAT_FLAG varchar(8),
CHEMO_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_09_chemo
(
MAHP_ID,
CHEMO_TREAT_FLAG,
CHEMO_COMP_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN e.MAHP_ID IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS CHEMO_TREAT_FLAG,
CASE
WHEN e.MATCHED_FLAG = 1 
THEN '98175'
ELSE '98176'
END AS CHEMO_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_09_chemo_enc_ev e
ON m.MAHP_ID = e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_09_chemo_key
ON tmp.tmp_mahp_qctag_archive_09_chemo (MAHP_ID);
-- ============================================================
-- 10 恶性肿瘤放射治疗标志与记录符合标志
-- 依据 ODS_SQL row042 恶性肿瘤放射治疗记录符合率（复合）、row043 分子病历数、row044 分母病历数
-- 分母 RADIO_TREAT_FLAG：业务诊断命中 Z51.0 或 C00-C97 或 D00-D09（排除 152551 输入错误）
--   且整次住院非作废放疗治疗医嘱项经执行链证实实际执行
-- 分子 RADIO_COMP_FLAG：同住院全部实际放疗医嘱项均在同住院已提交未作废12类病程当前正文
--   出现原项目名、执行项目名或该项具体放疗技术词或缩写
-- 放疗项目规则与排除词按 ODS_SQL 内联正则原样保留为 SQL 条件
-- 统计期条件与固定机构条件已去除，改由公共层主临时表驱动
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_10_radio_diag;
CREATE TABLE tmp.tmp_mahp_qctag_archive_10_radio_diag
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
DIAGNOSIS_NO varchar(512),
DX_NORM varchar(512)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_10_radio_diag
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
DIAGNOSIS_NO,
DX_NORM
)
SELECT
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
d.diagnosis_no,
REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[^A-Z0-9]',
     '',
     'g') AS DX_NORM
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON m.MAHP_ID_SRC = d.encounter_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.diagnosis_status IS NULL 
OR d.diagnosis_status <> 152551);
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_diag_key
ON tmp.tmp_mahp_qctag_archive_10_radio_diag (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_10_radio_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_10_radio_enc
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_10_radio_enc
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC
)
SELECT
d.MAHP_ID,
d.MAHP_ID_SRC,
d.HOSPITAL_SOID_SRC
FROM tmp.tmp_mahp_qctag_archive_10_radio_diag d
GROUP BY
d.MAHP_ID,
d.MAHP_ID_SRC,
d.HOSPITAL_SOID_SRC
HAVING
SUM(
CASE
WHEN (
(
d.DX_NORM ~ '^C[0-9]{2}'
AND SUBSTR(d.DX_NORM,
     1,
     3) BETWEEN 'C00' 
AND 'C97'
)
OR d.DX_NORM ~ '^D0[0-9]'
OR SUBSTR(d.DX_NORM,
     1,
     4) = 'Z510'
) 
THEN 1
ELSE 0
END) > 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_enc_key
ON tmp.tmp_mahp_qctag_archive_10_radio_enc (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_10_radio_onc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_10_radio_onc
(
MAHP_ID varchar(64),
CLI_ORDER_ITEM_ID numeric,
ONC_RADIO_METHOD smallint,
ONC_NONRADIO_METHOD smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_10_radio_onc
(
MAHP_ID,
CLI_ORDER_ITEM_ID,
ONC_RADIO_METHOD,
ONC_NONRADIO_METHOD
)
SELECT
m.MAHP_ID,
i.cli_order_item_id,
MAX(
CASE
WHEN oi.treatment_method_code = 138450 
THEN 1
ELSE 0
END) AS ONC_RADIO_METHOD,
MAX(
CASE
WHEN oi.treatment_method_code IN (138449,
     138451,
     138452) 
THEN 1
ELSE 0
END) AS ONC_NONRADIO_METHOD
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.onc_treatment_order oo
ON oo.hospital_soid = i.hospital_soid
AND oo.cli_order_id = i.cli_order_id
INNER JOIN ods_win60.onc_treatment_order_item oi
ON oi.onc_treatment_order_id = oo.onc_treatment_order_id
AND oi.hospital_soid = oo.hospital_soid
AND oi.cs_id = i.cs_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(oo.is_del,
     0) = 0
AND COALESCE(oo.lake_del_flag,
     0) = 0
AND (oo.cli_order_status IS NULL 
OR oo.cli_order_status NOT IN (98440,
     399679731))
AND COALESCE(oi.is_del,
     0) = 0
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
i.cli_order_item_id;
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_onc_key
ON tmp.tmp_mahp_qctag_archive_10_radio_onc (MAHP_ID,
     CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_10_radio_exec_item;
CREATE TABLE tmp.tmp_mahp_qctag_archive_10_radio_exec_item
(
MAHP_ID varchar(64),
CLI_ORDER_ITEM_ID numeric,
EXEC_CS_NAME varchar(512)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_10_radio_exec_item
(
MAHP_ID,
CLI_ORDER_ITEM_ID,
EXEC_CS_NAME
)
SELECT
m.MAHP_ID,
i.cli_order_item_id,
MAX(e.cs_name) AS EXEC_CS_NAME
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.exec_order_item e
ON e.hospital_soid = i.hospital_soid
AND e.cli_order_item_id = i.cli_order_item_id
INNER JOIN ods_win60.exec_plan_result pr
ON pr.hospital_soid = e.hospital_soid
AND pr.exec_order_item_id = e.exec_order_item_id
AND pr.exec_order_id = e.exec_order_id
INNER JOIN ods_win60.exec_action_record ar
ON ar.hospital_soid = pr.hospital_soid
AND ar.exec_action_record_id = pr.exec_action_record_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND COALESCE(pr.is_del,
     0) = 0
AND COALESCE(pr.lake_del_flag,
     0) = 0
AND pr.exec_revoke_id IS NULL
AND pr.exec_plan_result_status IN (399289221,
     399554507,
     399554508)
AND COALESCE(ar.is_del,
     0) = 0
AND COALESCE(ar.lake_del_flag,
     0) = 0
AND ar.operated_at IS NOT NULL
GROUP BY
m.MAHP_ID,
i.cli_order_item_id;
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_exec_item_key
ON tmp.tmp_mahp_qctag_archive_10_radio_exec_item (MAHP_ID,
     CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_10_radio_item_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_10_radio_item_raw
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ITEM_ID numeric,
CS_NAME varchar(256),
CS_TYPE_CODE numeric,
TREAT_METHOD_RADIO smallint,
TREAT_METHOD_NONRADIO smallint,
ORDER_STATUS_OK smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_10_radio_item_raw
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ITEM_ID,
CS_NAME,
CS_TYPE_CODE,
TREAT_METHOD_RADIO,
TREAT_METHOD_NONRADIO,
ORDER_STATUS_OK
)
SELECT
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
i.cli_order_item_id,
MAX(i.cs_name) AS CS_NAME,
MAX(i.cs_type_code) AS CS_TYPE_CODE,
MAX(
CASE
WHEN i.treatment_method_code = 138450
OR oni.ONC_RADIO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_RADIO,
MAX(
CASE
WHEN i.treatment_method_code IN (138449,
     138451,
     138452)
OR oni.ONC_NONRADIO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_NONRADIO,
MAX(
CASE
WHEN o.cli_order_status IS NULL
OR o.cli_order_status NOT IN (98440,
     399679731)
THEN 1
ELSE 0
END) AS ORDER_STATUS_OK
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_10_radio_enc e
ON e.MAHP_ID = m.MAHP_ID
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
LEFT JOIN tmp.tmp_mahp_qctag_archive_10_radio_onc oni
ON oni.MAHP_ID = m.MAHP_ID
AND oni.CLI_ORDER_ITEM_ID = i.cli_order_item_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
i.cli_order_item_id;
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_item_raw_key
ON tmp.tmp_mahp_qctag_archive_10_radio_item_raw (MAHP_ID,
     CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_10_radio_item_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_10_radio_item_cand
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ITEM_ID numeric,
CS_NAME varchar(256),
CS_RAW varchar(256),
EXPLICIT_RADIO_FLAG smallint,
NON_RADIO_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_10_radio_item_cand
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ITEM_ID,
CS_NAME,
CS_RAW,
EXPLICIT_RADIO_FLAG,
NON_RADIO_FLAG
)
SELECT
t.MAHP_ID,
t.MAHP_ID_SRC,
t.HOSPITAL_SOID_SRC,
t.CLI_ORDER_ITEM_ID,
t.CS_NAME,
BTRIM(COALESCE(t.CS_NAME,
     '')) AS CS_RAW,
t.TREAT_METHOD_RADIO AS EXPLICIT_RADIO_FLAG,
t.TREAT_METHOD_NONRADIO AS NON_RADIO_FLAG
FROM tmp.tmp_mahp_qctag_archive_10_radio_item_raw t
WHERE
t.ORDER_STATUS_OK = 1
AND COALESCE(t.CS_NAME,
     '') !~ '(定位|模拟|计划|验证|监控|监测|复位|体膜|面罩|模具|铅模|勾画|剂量计算|透视|造影|对比剂|碘海醇|注射液|放疗后|修复|填充术|冠脉内|血管内|会诊|护理|宣教)'
AND (
t.TREAT_METHOD_RADIO = 1
OR (
t.CS_TYPE_CODE NOT IN (98094,
     98095,
     98133)
AND UPPER(COALESCE(t.CS_NAME,
     '')) ~ '(放疗|放射治疗|立体定向放射|直线加速器|后装|近距离治疗|放射性粒子植入|组织间粒子植入|伽马刀|伽玛刀|γ刀|射波刀|托姆刀|X-?刀|钴-?60|放免治疗|质子远距离|重离子|电子线照射|IMRT|VMAT|IGRT|SBRT|3D-?CRT|TOMO)'
)
);
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_item_cand_key
ON tmp.tmp_mahp_qctag_archive_10_radio_item_cand (MAHP_ID,
     CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_10_radio_item_exec;
CREATE TABLE tmp.tmp_mahp_qctag_archive_10_radio_item_exec
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ITEM_ID numeric,
CS_RAW varchar(256),
EXEC_RAW varchar(512),
TECH_TERM1 varchar(32),
TECH_TERM2 varchar(32),
ITEM_KEY varchar(800)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_10_radio_item_exec
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ITEM_ID,
CS_RAW,
EXEC_RAW,
TECH_TERM1,
TECH_TERM2,
ITEM_KEY
)
SELECT
c.MAHP_ID,
c.MAHP_ID_SRC,
c.HOSPITAL_SOID_SRC,
c.CLI_ORDER_ITEM_ID,
c.CS_RAW,
BTRIM(COALESCE(x.EXEC_CS_NAME,
     '')) AS EXEC_RAW,
CASE
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%VMAT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%容积%' 
THEN 'VMAT'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%IGRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%影像引导%' 
THEN 'IGRT'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%IMRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%调强%' 
THEN 'IMRT'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%3D-CRT%' 
OR UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%3DCRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%三维适形%' 
THEN '3D-CRT'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%SBRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%立体定向%' 
THEN 'SBRT'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%TOMO%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%螺旋断层%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%托姆刀%' 
THEN 'TOMO'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%伽马刀%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%伽玛刀%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%γ刀%' 
THEN '伽马刀'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%射波刀%' 
THEN '射波刀'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%X刀%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%X-刀%' 
THEN 'X刀'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%直线加速器%' 
THEN '直线加速器'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%后装%' 
THEN '后装'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%粒子%' 
THEN '粒子植入'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%近距离%' 
THEN '近距离'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%质子%' 
THEN '质子'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%重离子%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%碳离子%' 
THEN '重离子'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%钴-60%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%钴60%' 
THEN '钴-60'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%表浅%' 
THEN '表浅放'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%深部%' 
THEN '深部放'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%腔内%' 
THEN '腔内放'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%电子%' 
THEN '电子线'
ELSE ''
END AS TECH_TERM1,
CASE
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%VMAT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%容积%' 
THEN '容积'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%IGRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%影像引导%' 
THEN '影像引导'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%IMRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%调强%' 
THEN '调强'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%3D-CRT%' 
OR UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%3DCRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%三维适形%' 
THEN '适形'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%SBRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%立体定向%' 
THEN '立体定向'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%TOMO%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%螺旋断层%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%托姆刀%' 
THEN '螺旋断层'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%伽马刀%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%伽玛刀%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%γ刀%' 
THEN '伽玛刀'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%粒子%' 
THEN '粒子'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%重离子%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%碳离子%' 
THEN '碳离子'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%钴-60%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%钴60%' 
THEN '钴60'
ELSE ''
END AS TECH_TERM2,
c.CS_RAW
|| '|' || BTRIM(COALESCE(x.EXEC_CS_NAME,
     '')) AS ITEM_KEY
FROM tmp.tmp_mahp_qctag_archive_10_radio_item_cand c
INNER JOIN tmp.tmp_mahp_qctag_archive_10_radio_exec_item x
ON x.MAHP_ID = c.MAHP_ID
AND x.CLI_ORDER_ITEM_ID = c.CLI_ORDER_ITEM_ID
WHERE
c.NON_RADIO_FLAG = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_item_exec_key
ON tmp.tmp_mahp_qctag_archive_10_radio_item_exec (MAHP_ID,
     ITEM_KEY);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_10_radio_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_10_radio_doc
(
MAHP_ID varchar(64),
INP_EMR_SET_ID numeric,
INP_EMR_RECORD_ID numeric,
BODY_TEXT text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_10_radio_doc
(
MAHP_ID,
INP_EMR_SET_ID,
INP_EMR_RECORD_ID,
BODY_TEXT
)
SELECT DISTINCT
u.MAHP_ID,
s.inp_emr_set_id,
s.inp_emr_record_id,
COALESCE(c.inp_emr_content_plain_text,
     '') AS BODY_TEXT
FROM tmp.tmp_mahp_qctag_archive_10_radio_item_exec u
INNER JOIN ods_win60.inpatient_emr_set s
ON u.MAHP_ID_SRC = s.encounter_id
AND u.HOSPITAL_SOID_SRC = s.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
AND c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND s.emr_document_concept_id IN (
399001365,
399001367,
399001369,
399001371,
399001373,
399001375,
399001377,
399001379,
399001381,
399001383,
399001385,
399001387
);
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_doc_key
ON tmp.tmp_mahp_qctag_archive_00_10_radio_doc (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_10_radio_drug;
CREATE TABLE tmp.tmp_mahp_qctag_archive_10_radio_drug
(
MAHP_ID varchar(64),
ITEM_KEY varchar(800),
CS_RAW varchar(256),
EXEC_RAW varchar(512),
TECH_TERM1 varchar(32),
TECH_TERM2 varchar(32)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_10_radio_drug
(
MAHP_ID,
ITEM_KEY,
CS_RAW,
EXEC_RAW,
TECH_TERM1,
TECH_TERM2
)
SELECT
u.MAHP_ID,
u.ITEM_KEY,
MAX(u.CS_RAW) AS CS_RAW,
MAX(u.EXEC_RAW) AS EXEC_RAW,
MAX(u.TECH_TERM1) AS TECH_TERM1,
MAX(u.TECH_TERM2) AS TECH_TERM2
FROM tmp.tmp_mahp_qctag_archive_10_radio_item_exec u
GROUP BY
u.MAHP_ID,
u.ITEM_KEY;
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_drug_key
ON tmp.tmp_mahp_qctag_archive_10_radio_drug (MAHP_ID,
     ITEM_KEY);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_10_radio_eval;
CREATE TABLE tmp.tmp_mahp_qctag_archive_10_radio_eval
(
MAHP_ID varchar(64),
ITEM_KEY varchar(800),
ITEM_MATCHED smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_10_radio_eval
(
MAHP_ID,
ITEM_KEY,
ITEM_MATCHED
)
SELECT
u.MAHP_ID,
u.ITEM_KEY,
MAX(
CASE
WHEN d.BODY_TEXT IS NULL 
THEN 0
WHEN u.CS_RAW <> '' 
AND STRPOS(d.BODY_TEXT,
     u.CS_RAW) > 0 
THEN 1
WHEN u.EXEC_RAW <> '' 
AND STRPOS(d.BODY_TEXT,
     u.EXEC_RAW) > 0 
THEN 1
WHEN u.TECH_TERM1 <> '' 
AND STRPOS(d.BODY_TEXT,
     u.TECH_TERM1) > 0 
THEN 1
WHEN u.TECH_TERM2 <> '' 
AND STRPOS(d.BODY_TEXT,
     u.TECH_TERM2) > 0 
THEN 1
ELSE 0
END) AS ITEM_MATCHED
FROM tmp.tmp_mahp_qctag_archive_10_radio_drug u
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_10_radio_doc d
ON d.MAHP_ID = u.MAHP_ID
GROUP BY
u.MAHP_ID,
u.ITEM_KEY;
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_eval_key
ON tmp.tmp_mahp_qctag_archive_10_radio_eval (MAHP_ID,
     ITEM_KEY);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_10_radio_enc_ev;
CREATE TABLE tmp.tmp_mahp_qctag_archive_10_radio_enc_ev
(
MAHP_ID varchar(64),
ITEM_CNT numeric,
MATCHED_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_10_radio_enc_ev
(
MAHP_ID,
ITEM_CNT,
MATCHED_FLAG
)
SELECT
a.MAHP_ID,
COUNT(*) AS ITEM_CNT,
MIN(COALESCE(v.ITEM_MATCHED,
     0)) AS MATCHED_FLAG
FROM tmp.tmp_mahp_qctag_archive_10_radio_item_exec a
LEFT JOIN tmp.tmp_mahp_qctag_archive_10_radio_eval v
ON v.MAHP_ID = a.MAHP_ID
AND v.ITEM_KEY = a.ITEM_KEY
GROUP BY
a.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_enc_ev_key
ON tmp.tmp_mahp_qctag_archive_10_radio_enc_ev (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_10_radio;
CREATE TABLE tmp.tmp_mahp_qctag_archive_10_radio
(
MAHP_ID varchar(64),
RADIO_TREAT_FLAG varchar(8),
RADIO_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_10_radio
(
MAHP_ID,
RADIO_TREAT_FLAG,
RADIO_COMP_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN e.MAHP_ID IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS RADIO_TREAT_FLAG,
CASE
WHEN e.MATCHED_FLAG = 1 
THEN '98175'
ELSE '98176'
END AS RADIO_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_10_radio_enc_ev e
ON m.MAHP_ID = e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_10_radio_key
ON tmp.tmp_mahp_qctag_archive_10_radio (MAHP_ID);
-- >>> frag_mat.sql
-- 病案管理 植入物与临床用血标志分片
-- 口径来源：row048/row049/row050（植入物）与 row051/row052/row053（临床用血）
-- 说明：本文件仅包含 tmp 临时表 DDL、INSERT 与索引，不含脚本头和最终 public 插入
-- ============================================================
-- 一、植入物使用标志与记录符合标志
-- ============================================================
-- 11_01 器械账单行：主临时表驱动，关联器械条码、住院收费明细、收费项目与收费类目
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_11_dev;
CREATE TABLE tmp.tmp_mahp_qctag_archive_11_dev
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
INP_BILL_DETAIL_DEVICE_ID numeric,
BILLED_AT timestamp,
DI_CODE varchar(256),
NAT_CODE varchar(256),
CI_CAT_NAME varchar(128),
MATERIAL_NAME varchar(512)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_11_dev
(
MAHP_ID,
HOSPITAL_SOID_SRC,
HOSPITAL_SOID,
ENCOUNTER_ID,
INP_BILL_DETAIL_DEVICE_ID,
BILLED_AT,
DI_CODE,
NAT_CODE,
CI_CAT_NAME,
MATERIAL_NAME
)
SELECT
m.MAHP_ID,
m.HOSPITAL_SOID_SRC,
b.hospital_soid,
b.encounter_id,
d.inp_bill_detail_device_id,
b.billed_at,
NULLIF(TRIM(d.device_identifier),
     '') AS DI_CODE,
COALESCE(
NULLIF(TRIM(d.national_catalog_product_no),
     ''),
NULLIF(TRIM(ci.national_med_insur_no),
     '')
) AS NAT_CODE,
NULLIF(TRIM(cc.charging_item_category_name),
     '') AS CI_CAT_NAME,
COALESCE(
NULLIF(TRIM(d.local_product_name),
     ''),
NULLIF(TRIM(d.national_catalog_product_name),
     ''),
NULLIF(TRIM(b.billing_resource_name),
     '')
) AS MATERIAL_NAME
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_bill_detail b
ON m.MAHP_ID_SRC = b.encounter_id
AND m.HOSPITAL_SOID_SRC = b.hospital_soid
INNER JOIN ods_win60.inp_bill_detail_device d
ON b.inpatient_bill_detail_id = d.inpatient_bill_detail_id
LEFT JOIN ods_win60.charging_item ci
ON ci.charging_item_id = b.billing_resource_id
AND ci.is_del = 0
AND ci.lake_del_flag = 0
LEFT JOIN ods_win60.charging_item_category cc
ON cc.charging_item_category_id = b.charging_item_category_id
AND cc.is_del = 0
AND cc.lake_del_flag = 0
WHERE
b.is_del = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND b.calculate_direction_code = 399290432
AND COALESCE(b.refundable_retail_qty,
     b.retail_qty) > 0
AND d.is_del = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.barcode_status = 399573920 
OR d.barcode_status_des = '已绑定')
AND (d.valid_flag IS NULL 
OR d.valid_flag = 98175)
UNION ALL
SELECT
m.MAHP_ID,
m.HOSPITAL_SOID_SRC,
b.hospital_soid,
b.encounter_id,
d.inp_bill_detail_device_id,
b.billed_at,
NULLIF(TRIM(d.device_identifier),
     '') AS DI_CODE,
COALESCE(
NULLIF(TRIM(d.national_catalog_product_no),
     ''),
NULLIF(TRIM(ci.national_med_insur_no),
     '')
) AS NAT_CODE,
NULLIF(TRIM(cc.charging_item_category_name),
     '') AS CI_CAT_NAME,
COALESCE(
NULLIF(TRIM(d.local_product_name),
     ''),
NULLIF(TRIM(d.national_catalog_product_name),
     ''),
NULLIF(TRIM(b.billing_resource_name),
     '')
) AS MATERIAL_NAME
-- 反连接分支：账单行没有有效器械绑定行时仍纳入候选（原 
INNER JOIN 后判 IS NULL 恒 0 行，已改为 
LEFT JOIN 反连接）
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_bill_detail b
ON m.MAHP_ID_SRC = b.encounter_id
AND m.HOSPITAL_SOID_SRC = b.hospital_soid
LEFT JOIN ods_win60.inp_bill_detail_device d
ON b.inpatient_bill_detail_id = d.inpatient_bill_detail_id
AND d.is_del = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.barcode_status = 399573920 
OR d.barcode_status_des = '已绑定')
AND (d.valid_flag IS NULL 
OR d.valid_flag = 98175)
LEFT JOIN ods_win60.charging_item ci
ON ci.charging_item_id = b.billing_resource_id
AND ci.is_del = 0
AND ci.lake_del_flag = 0
LEFT JOIN ods_win60.charging_item_category cc
ON cc.charging_item_category_id = b.charging_item_category_id
AND cc.is_del = 0
AND cc.lake_del_flag = 0
WHERE
d.inpatient_bill_detail_id IS NOT NULL
AND b.is_del = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND b.calculate_direction_code = 399290432
AND COALESCE(b.refundable_retail_qty,
     b.retail_qty) > 0
AND d.is_del = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.barcode_status = 399573920 
OR d.barcode_status_des = '已绑定')
AND (d.valid_flag IS NULL 
OR d.valid_flag = 98175);
CREATE INDEX idx_tmp_mahp_qctag_archive_11_dev_key
ON tmp.tmp_mahp_qctag_archive_11_dev (MAHP_ID,
     INP_BILL_DETAIL_DEVICE_ID);
-- 11_02 植入物判定：有医保码时纯按国标 5 位植入码前缀，无医保码时回退院内分类与大类词，先剔除血管介入与手术辅助工具
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_11_item;
CREATE TABLE tmp.tmp_mahp_qctag_archive_11_item
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
INP_BILL_DETAIL_DEVICE_ID numeric,
BILLED_AT timestamp,
DI_CODE varchar(256),
NAT_CODE varchar(256),
MATERIAL_NAME varchar(512),
IS_IMPLANT smallint,
CLASS_REGEX varchar(512),
CORE_NAME varchar(512)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_11_item
(
MAHP_ID,
HOSPITAL_SOID_SRC,
HOSPITAL_SOID,
ENCOUNTER_ID,
INP_BILL_DETAIL_DEVICE_ID,
BILLED_AT,
DI_CODE,
NAT_CODE,
MATERIAL_NAME,
IS_IMPLANT,
CLASS_REGEX,
CORE_NAME
)
SELECT
x.MAHP_ID,
x.HOSPITAL_SOID_SRC,
x.HOSPITAL_SOID,
x.ENCOUNTER_ID,
x.INP_BILL_DETAIL_DEVICE_ID,
x.BILLED_AT,
x.DI_CODE,
x.NAT_CODE,
x.MATERIAL_NAME,
CASE
WHEN x.MATERIAL_NAME IS NULL 
THEN 0
WHEN x.MATERIAL_NAME ~ '(球囊|导丝|指引导管|造影导管|微导管|扩张导管|鞘管|导管鞘|抓捕器|取出器|手术器械|成套器械|辅助器械|注入套|搅拌器|调制器|混合器|推注器|注射枪|输送系统|推送器|扩张器|压迫器|牵引针|克氏针|斯氏针|导针|钻头|锯片|手术刀|引流术|术\(|手术\))' 
THEN 0
WHEN x.NAT_CODE IS NOT NULL 
THEN
CASE
WHEN UPPER(x.NAT_CODE) ~ '^(C010[1-5]|C020[1-6]|C030[1-9]|C031[1-5]|C032[0-9]|C0330|C034[0-9]|C040[1-7]|C050[1-5]|C060[1-9]|C0701|C080[12]|C120[1-5])' 
THEN 1
ELSE 0
END
WHEN x.CI_CAT_NAME LIKE '%植入%' 
THEN 1
WHEN x.MATERIAL_NAME ~ '(接骨板|锁定板|钢板|内固定|钉棒|螺钉|空心钉|锚钉|髓内钉|交锁钉|融合器|钛网|人工关节|股骨头|人工骨|骨水泥|人工晶状体|起搏器|除颤器|支架|瓣膜|封堵器|滤器|弹簧圈|人工血管|颅骨|分流阀|补片|输液港|假体)' 
THEN 1
ELSE 0
END AS IS_IMPLANT,
CASE
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C031[1245]' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(接骨板|锁定板|钢板|螺钉|空心钉|骨钉)' 
THEN '接骨板|锁定板|钢板|螺钉|空心钉|内固定'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C0313' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(髓内钉|髓内针|交锁钉)' 
THEN '髓内钉|髓内针|交锁钉|内固定'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C030[1-9]' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(锚钉|界面螺钉)' 
THEN '锚钉|螺钉|内固定|韧带|重建'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C032[0-9]' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(脊柱|钉棒|融合器|钛网|椎体)' 
THEN '脊柱|钉棒|螺钉|融合器|钛网|椎体|Cage|内固定'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C034[0-6]' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(关节|股骨头|股骨柄|髋臼|假体)' 
THEN '关节|股骨头|股骨柄|髋臼|假体|置换'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^(C0330|C034[7-9])' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(骨水泥|人工骨|骨修复)' 
THEN '骨水泥|人工骨|植骨|骨修复|填充'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C080[12]' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(晶状体|人工晶体)' 
THEN '人工晶体|晶状体|IOL'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C020[234]|^C010[1-4]' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(支架|弹簧圈)' 
THEN '支架|弹簧圈|栓塞|植入'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C020[156]' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(封堵器|滤器|覆膜支架)' 
THEN '封堵器|封堵|滤器|支架|瓣膜|栓塞'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C050[1-5]' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(起搏器|除颤器|瓣膜|人工血管)' 
THEN '起搏器|除颤器|ICD|CRT|电极|瓣膜|人工血管|封堵'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C040[1-7]' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(颅骨|钛网|钛板|分流|硬脑膜)' 
THEN '颅骨|钛网|钛板|颅骨锁|分流|硬脑膜|补片|内固定'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C120[1-5]' 
OR COALESCE(x.MATERIAL_NAME,
     '') ~ '(补片|疝修补)' 
THEN '补片|修补|疝'
WHEN UPPER(COALESCE(x.NAT_CODE,
     '')) ~ '^C060[1-9]|^C0701|^C0105' 
THEN '假体|耳蜗|输液港|PORT|种植体|植入'
ELSE '植入物|植入|内固定'
END AS CLASS_REGEX,
NULLIF(TRIM(REGEXP_REPLACE(x.MATERIAL_NAME,
     '^(\([^)]*\)|（[^）]*）)+|(\([^)]*\)|（[^）]*）)+$|系统$|组件$|套装$',
     '',
     'g')),
     '') AS CORE_NAME
FROM tmp.tmp_mahp_qctag_archive_11_dev x;
CREATE INDEX idx_tmp_mahp_qctag_archive_11_item_key
ON tmp.tmp_mahp_qctag_archive_11_item (MAHP_ID,
     INP_BILL_DETAIL_DEVICE_ID);
-- 11_03 使用植入物的住院队列：植入物分母
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_11_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_11_enc
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_11_enc
(
MAHP_ID,
HOSPITAL_SOID_SRC,
HOSPITAL_SOID,
ENCOUNTER_ID
)
SELECT DISTINCT
i.MAHP_ID,
i.HOSPITAL_SOID_SRC,
i.HOSPITAL_SOID,
i.ENCOUNTER_ID
FROM tmp.tmp_mahp_qctag_archive_11_item i
WHERE
i.IS_IMPLANT = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_11_enc_key
ON tmp.tmp_mahp_qctag_archive_11_enc (MAHP_ID);
-- 11_04 目标文书正文：已提交、非作废、正文非空的手术记录、病程与植入耗材文书
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_11_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_11_doc
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
INP_EMR_SET_ID numeric,
BODY_TEXT text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_11_doc
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
INP_EMR_SET_ID,
BODY_TEXT
)
SELECT
m.MAHP_ID,
e.HOSPITAL_SOID,
e.ENCOUNTER_ID,
s.inp_emr_set_id,
c.inp_emr_content_plain_text AS BODY_TEXT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_11_enc e
ON m.MAHP_ID = e.MAHP_ID
INNER JOIN ods_win60.inpatient_emr_set s
ON e.ENCOUNTER_ID = s.encounter_id
AND e.HOSPITAL_SOID = s.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content c
ON c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
AND c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
WHERE
s.is_del = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND c.is_del = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND (
s.emr_document_concept_id IN (399001282,
     399001365,
     399001367,
     399001369,
     399001371,
     399001373,
     399001375,
     399001377,
     399001379,
     399001381,
     399001383,
     399001385,
     399001387)
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%手术记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%植入%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%条码%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%耗材%'
)
AND c.inp_emr_content_plain_text IS NOT NULL
AND LENGTH(c.inp_emr_content_plain_text) > 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_11_doc_key
ON tmp.tmp_mahp_qctag_archive_11_doc (MAHP_ID,
     ENCOUNTER_ID);
-- 11_05 正式影像检查报告：已发布、已打印或已阅的检查类报告
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_11_img;
CREATE TABLE tmp.tmp_mahp_qctag_archive_11_img
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
MEDTECH_RPT_ID numeric,
INSPECTION_AT timestamp,
EXAM_FINDINGS text,
EXAM_RESULT text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_11_img
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
MEDTECH_RPT_ID,
INSPECTION_AT,
EXAM_FINDINGS,
EXAM_RESULT
)
SELECT
m.MAHP_ID,
e.HOSPITAL_SOID,
e.ENCOUNTER_ID,
CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS medtech_rpt_id,
r.inspection_at,
c.exam_findings,
c.exam_result
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_11_enc e
ON m.MAHP_ID = e.MAHP_ID
INNER JOIN public.medtech_ris_report r
ON CAST(e.ENCOUNTER_ID AS VARCHAR) = r.encounter_id
AND CAST(e.HOSPITAL_SOID AS VARCHAR) = r.hospital_soid
LEFT JOIN public.medtech_ris_report_result c
ON c.medtech_rpt_id = r.medtech_rpt_id
AND c.hospital_soid = r.hospital_soid
AND COALESCE(c.is_del,
     0) = 0
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.medtech_rpt_status IN ('432962',
     '436610',
     '867698')
AND r.public_at IS NOT NULL
AND UPPER(COALESCE(r.medtech_rpt_title,
     r.exam_ext_name,
     r.medtech_rpt_type_name,
     '')) ~ '(CT|MR|核磁|磁共振|DR|CR|X线|X光|普放|放射|平片|拍片|超声|彩超|B超|造影|DSA|PET|SPECT|ECT|影像|X-QUANG)'
AND NOT (COALESCE(r.medtech_rpt_title,
     r.exam_ext_name,
     r.medtech_rpt_type_name,
     '') ~ '(病理|胃镜|肠镜|内镜|支气管镜|心电|脑电|肌电|肺功能|体检)');
CREATE INDEX idx_tmp_mahp_qctag_archive_11_img_key
ON tmp.tmp_mahp_qctag_archive_11_img (MAHP_ID,
     ENCOUNTER_ID);
-- 11_06 器械行文书核验：正文含原品名、核心品名或定向植入大类词
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_11_item_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_11_item_doc
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
INP_BILL_DETAIL_DEVICE_ID numeric,
DOC_OK smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_11_item_doc
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
INP_BILL_DETAIL_DEVICE_ID,
DOC_OK
)
SELECT
i.MAHP_ID,
i.HOSPITAL_SOID,
i.ENCOUNTER_ID,
i.INP_BILL_DETAIL_DEVICE_ID,
MAX(
CASE
WHEN LENGTH(i.MATERIAL_NAME) > 0 
AND d.BODY_TEXT IS NOT NULL 
AND STRPOS(d.BODY_TEXT,
     i.MATERIAL_NAME) > 0 
THEN 1
WHEN LENGTH(i.CORE_NAME) >= 3 
AND d.BODY_TEXT IS NOT NULL 
AND STRPOS(d.BODY_TEXT,
     i.CORE_NAME) > 0 
THEN 1
WHEN d.INP_EMR_SET_ID IS NOT NULL 
AND d.BODY_TEXT ~ i.CLASS_REGEX 
THEN 1
ELSE 0
END
) AS DOC_OK
FROM tmp.tmp_mahp_qctag_archive_11_item i
LEFT JOIN tmp.tmp_mahp_qctag_archive_11_doc d
ON d.MAHP_ID = i.MAHP_ID
AND d.HOSPITAL_SOID = i.HOSPITAL_SOID
AND d.ENCOUNTER_ID = i.ENCOUNTER_ID
WHERE
i.IS_IMPLANT = 1
GROUP BY
i.MAHP_ID,
i.HOSPITAL_SOID,
i.ENCOUNTER_ID,
i.INP_BILL_DETAIL_DEVICE_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_11_item_doc_key
ON tmp.tmp_mahp_qctag_archive_11_item_doc (MAHP_ID,
     INP_BILL_DETAIL_DEVICE_ID);
-- 11_07 器械行术后影像核验：无术后影像不强求，有术后影像需含对应植入或术后描述
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_11_item_img;
CREATE TABLE tmp.tmp_mahp_qctag_archive_11_item_img
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
INP_BILL_DETAIL_DEVICE_ID numeric,
POST_IMG_CNT bigint,
POST_IMG_HIT smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_11_item_img
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
INP_BILL_DETAIL_DEVICE_ID,
POST_IMG_CNT,
POST_IMG_HIT
)
SELECT
i.MAHP_ID,
i.HOSPITAL_SOID,
i.ENCOUNTER_ID,
i.INP_BILL_DETAIL_DEVICE_ID,
COUNT(
CASE
WHEN r.MEDTECH_RPT_ID IS NOT NULL
AND (r.INSPECTION_AT IS NULL 
OR r.INSPECTION_AT >= i.BILLED_AT)
THEN 1
END
) AS POST_IMG_CNT,
MAX(
CASE
WHEN r.MEDTECH_RPT_ID IS NOT NULL
AND (r.INSPECTION_AT IS NULL 
OR r.INSPECTION_AT >= i.BILLED_AT)
AND (
(
LENGTH(i.MATERIAL_NAME) > 0
AND (
(r.EXAM_FINDINGS IS NOT NULL 
AND STRPOS(r.EXAM_FINDINGS,
     i.MATERIAL_NAME) > 0)
OR (r.EXAM_RESULT IS NOT NULL 
AND STRPOS(r.EXAM_RESULT,
     i.MATERIAL_NAME) > 0)
)
)
OR (
LENGTH(i.CORE_NAME) >= 3
AND (
(r.EXAM_FINDINGS IS NOT NULL 
AND STRPOS(r.EXAM_FINDINGS,
     i.CORE_NAME) > 0)
OR (r.EXAM_RESULT IS NOT NULL 
AND STRPOS(r.EXAM_RESULT,
     i.CORE_NAME) > 0)
)
)
OR (r.EXAM_FINDINGS IS NOT NULL 
AND r.EXAM_FINDINGS ~ (i.CLASS_REGEX || '|金属影|高密度影|内固定|术后改变|术后'))
OR (r.EXAM_RESULT IS NOT NULL 
AND r.EXAM_RESULT ~ (i.CLASS_REGEX || '|金属影|高密度影|内固定|术后改变|术后'))
)
THEN 1
ELSE 0
END
) AS POST_IMG_HIT
FROM tmp.tmp_mahp_qctag_archive_11_item i
LEFT JOIN tmp.tmp_mahp_qctag_archive_11_img r
ON r.MAHP_ID = i.MAHP_ID
AND r.HOSPITAL_SOID = i.HOSPITAL_SOID
AND r.ENCOUNTER_ID = i.ENCOUNTER_ID
WHERE
i.IS_IMPLANT = 1
GROUP BY
i.MAHP_ID,
i.HOSPITAL_SOID,
i.ENCOUNTER_ID,
i.INP_BILL_DETAIL_DEVICE_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_11_item_img_key
ON tmp.tmp_mahp_qctag_archive_11_item_img (MAHP_ID,
     INP_BILL_DETAIL_DEVICE_ID);
-- 11_08 住院级判定：同住院全部植入物绑定行均满足才计符合
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_11_enc_eval;
CREATE TABLE tmp.tmp_mahp_qctag_archive_11_enc_eval
(
MAHP_ID varchar(64),
IMPLANT_MAT smallint,
IMPLANT_COMP smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_11_enc_eval
(
MAHP_ID,
IMPLANT_MAT,
IMPLANT_COMP
)
SELECT
i.MAHP_ID,
1 AS IMPLANT_MAT,
MIN(
CASE
WHEN i.DI_CODE IS NOT NULL
AND COALESCE(de.DOC_OK,
     0) = 1
AND (COALESCE(ie.POST_IMG_CNT,
     0) = 0 
OR COALESCE(ie.POST_IMG_HIT,
     0) = 1)
THEN 1
ELSE 0
END
) AS IMPLANT_COMP
FROM tmp.tmp_mahp_qctag_archive_11_item i
LEFT JOIN tmp.tmp_mahp_qctag_archive_11_item_doc de
ON de.MAHP_ID = i.MAHP_ID
AND de.INP_BILL_DETAIL_DEVICE_ID = i.INP_BILL_DETAIL_DEVICE_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_11_item_img ie
ON ie.MAHP_ID = i.MAHP_ID
AND ie.INP_BILL_DETAIL_DEVICE_ID = i.INP_BILL_DETAIL_DEVICE_ID
WHERE
i.IS_IMPLANT = 1
GROUP BY
i.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_11_enc_eval_key
ON tmp.tmp_mahp_qctag_archive_11_enc_eval (MAHP_ID);
-- 11_implant 输出：每个 MAHP_ID 一行，无植入物时两标志均为 98176
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_11_implant;
CREATE TABLE tmp.tmp_mahp_qctag_archive_11_implant
(
MAHP_ID varchar(64),
IMPLANT_MAT_FLAG varchar(8),
IMPLANT_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_11_implant
(
MAHP_ID,
IMPLANT_MAT_FLAG,
IMPLANT_COMP_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN e.MAHP_ID IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS IMPLANT_MAT_FLAG,
CASE
WHEN COALESCE(e.IMPLANT_COMP,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS IMPLANT_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_11_enc_eval e
ON m.MAHP_ID = e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_11_implant_key
ON tmp.tmp_mahp_qctag_archive_11_implant (MAHP_ID);
-- ============================================================
-- 二、临床用血使用标志与记录符合标志
-- ============================================================
-- 12_01 正净量收费账单属性：主临时表驱动关联收费明细、收费项目与收费类目，按项目名与类目名识别血制品与自体排除项
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_bill_attr;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_bill_attr
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
BILLED_AT timestamp,
CALCULATE_DIRECTION_CODE numeric,
NET_QTY numeric,
BILL_NAME varchar(512),
IS_ALLO_BLOOD smallint,
IS_AUTO_BLOOD smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_bill_attr
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
BILLED_AT,
CALCULATE_DIRECTION_CODE,
NET_QTY,
BILL_NAME,
IS_ALLO_BLOOD,
IS_AUTO_BLOOD
)
SELECT
m.MAHP_ID,
b.hospital_soid,
b.encounter_id,
b.billed_at,
b.calculate_direction_code,
COALESCE(b.refundable_retail_qty,
     b.retail_qty) AS NET_QTY,
COALESCE(NULLIF(TRIM(b.billing_resource_name),
     ''),
     '空收费名') AS BILL_NAME,
CASE
WHEN COALESCE(ci.charging_item_name,
     '') ~ '(自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆)' 
THEN 0
WHEN cc.charging_item_category_name LIKE '%血%' 
THEN 1
WHEN COALESCE(ci.charging_item_name,
     '') ~ '(红细胞|冰冻血浆|新鲜.*血浆|灭活.*血浆|普通.*血浆|血小板|冷沉淀|全血)'
AND NOT (COALESCE(ci.charging_item_name,
     '') ~ '(富血小板血浆|PRP|自体|配血|血型|抗体|交叉|备血|输血器|输血前|查血|血常规|凝血|置换|滤过|白蛋白|球蛋白|计数|位相|网织|流变|形态|制备|套装|治疗术|回输|生成素|注射液|测定|检测|检查|检验)')
AND NOT (
COALESCE(cc.charging_item_category_name,
     '') NOT LIKE '%血%'
AND COALESCE(cc.charging_item_category_name,
     '') ~ '(化验|检验|检查|病理|卫材|材料|诊疗|治疗|西药|中药|成药|草药|护理|手术|麻醉)'
)
THEN 1
ELSE 0
END AS IS_ALLO_BLOOD,
CASE
WHEN COALESCE(ci.charging_item_name,
     '') ~ '(自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆)' 
THEN 1
ELSE 0
END AS IS_AUTO_BLOOD
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_bill_detail b
ON m.MAHP_ID_SRC = b.encounter_id
AND m.HOSPITAL_SOID_SRC = b.hospital_soid
LEFT JOIN ods_win60.charging_item ci
ON ci.charging_item_id = b.billing_resource_id
AND ci.is_del = 0
AND ci.lake_del_flag = 0
LEFT JOIN ods_win60.charging_item_category cc
ON cc.charging_item_category_id = b.charging_item_category_id
AND cc.is_del = 0
AND cc.lake_del_flag = 0
WHERE
b.is_del = 0
AND COALESCE(b.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_12_bill_attr_key
ON tmp.tmp_mahp_qctag_archive_12_bill_attr (MAHP_ID);
-- 12_02 护理输血执行记录：标识有效已开始事件与自体排除标志
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_nis;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_nis
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
TRANSFUSED_AT timestamp,
ENDED_AT timestamp,
VALID_EXE smallint,
AUTO_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_nis
(
MAHP_ID,
HOSPITAL_SOID_SRC,
HOSPITAL_SOID,
ENCOUNTER_ID,
TRANSFUSED_AT,
ENDED_AT,
VALID_EXE,
AUTO_FLAG
)
SELECT
m.MAHP_ID,
m.HOSPITAL_SOID_SRC,
n.hospital_soid,
n.encounter_id,
n.transfused_at,
n.ended_at,
CASE
WHEN n.transfused_at IS NOT NULL
AND n.mobile_blood_exe_status IN (399572811,
     399572812,
     399572813,
     399625615,
     399826636)
THEN 1
ELSE 0
END AS VALID_EXE,
CASE
WHEN COALESCE(n.component_name,
     '') LIKE '%自体%'
OR COALESCE(n.component_name,
     '') LIKE '%富血小板血浆%'
THEN 1
ELSE 0
END AS AUTO_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.nis_mobile_blood_exe n
ON m.MAHP_ID_SRC = n.encounter_id
AND m.HOSPITAL_SOID_SRC = n.hospital_soid
WHERE
n.is_del = 0
AND COALESCE(n.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_12_nis_key
ON tmp.tmp_mahp_qctag_archive_12_nis (MAHP_ID);
-- 12_03 正净量血费明细：筛选收费方向与净量并复核末级品名，区分异体血制品与指南自体及 PRP 排除项
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_bill_clean;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_bill_clean
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
BILLED_AT timestamp,
AUTO_FLAG smallint,
ALLO_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_bill_clean
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
BILLED_AT,
AUTO_FLAG,
ALLO_FLAG
)
SELECT
s.MAHP_ID,
s.HOSPITAL_SOID,
s.ENCOUNTER_ID,
s.BILLED_AT,
CASE
WHEN s.IS_AUTO_BLOOD = 1
OR s.BILL_NAME ~ '(自体|富血小板血浆|PRP)'
THEN 1
ELSE 0
END AS AUTO_FLAG,
CASE
WHEN s.IS_ALLO_BLOOD = 1
AND NOT (s.BILL_NAME ~ '(自体|富血小板血浆|PRP|配血|血型|抗体|交叉|备血|输血器|输血前|置换|滤过|白蛋白|球蛋白|制备|套装|治疗术|护理|输注|穿刺|计数|位相|网织)')
THEN 1
ELSE 0
END AS ALLO_FLAG
FROM tmp.tmp_mahp_qctag_archive_12_bill_attr s
WHERE
s.CALCULATE_DIRECTION_CODE = 399290432
AND s.NET_QTY > 0
AND (s.IS_AUTO_BLOOD = 1 
OR s.IS_ALLO_BLOOD = 1);
CREATE INDEX idx_tmp_mahp_qctag_archive_12_bill_clean_key
ON tmp.tmp_mahp_qctag_archive_12_bill_clean (MAHP_ID);
-- 12_04 指南整份排除的自体输血及自体富血小板血浆住院队列
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_auto_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_auto_enc
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_auto_enc
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID
)
SELECT DISTINCT
c.MAHP_ID,
c.HOSPITAL_SOID,
c.ENCOUNTER_ID
FROM tmp.tmp_mahp_qctag_archive_12_bill_clean c
WHERE
c.AUTO_FLAG = 1
UNION
SELECT DISTINCT
n.MAHP_ID,
n.HOSPITAL_SOID,
n.ENCOUNTER_ID
FROM tmp.tmp_mahp_qctag_archive_12_nis n
WHERE
n.AUTO_FLAG = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_12_auto_enc_key
ON tmp.tmp_mahp_qctag_archive_12_auto_enc (MAHP_ID);
-- 12_05 异体血制品账单汇总：首次与末次计费记账时间
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_bill_agg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_bill_agg
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
FIRST_BILL timestamp,
LAST_BILL timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_bill_agg
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
FIRST_BILL,
LAST_BILL
)
SELECT
c.MAHP_ID,
c.HOSPITAL_SOID,
c.ENCOUNTER_ID,
MIN(c.BILLED_AT) AS FIRST_BILL,
MAX(c.BILLED_AT) AS LAST_BILL
FROM tmp.tmp_mahp_qctag_archive_12_bill_clean c
WHERE
c.ALLO_FLAG = 1
GROUP BY
c.MAHP_ID,
c.HOSPITAL_SOID,
c.ENCOUNTER_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_12_bill_agg_key
ON tmp.tmp_mahp_qctag_archive_12_bill_agg (MAHP_ID);
-- 12_06 有效护理输血执行汇总：首次开始与末次结束时间
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_nis_agg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_nis_agg
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
FIRST_START timestamp,
LAST_END timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_nis_agg
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
FIRST_START,
LAST_END
)
SELECT
n.MAHP_ID,
n.HOSPITAL_SOID,
n.ENCOUNTER_ID,
MIN(n.TRANSFUSED_AT) AS FIRST_START,
MAX(COALESCE(n.ENDED_AT,
     n.TRANSFUSED_AT)) AS LAST_END
FROM tmp.tmp_mahp_qctag_archive_12_nis n
WHERE
n.VALID_EXE = 1
AND n.AUTO_FLAG = 0
GROUP BY
n.MAHP_ID,
n.HOSPITAL_SOID,
n.ENCOUNTER_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_12_nis_agg_key
ON tmp.tmp_mahp_qctag_archive_12_nis_agg (MAHP_ID);
-- 12_07 临床用血住院队列：账单并集护理执行，整份排除自体及 PRP，保留全血
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_denom;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_denom
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
FIRST_BLOOD_AT timestamp,
LAST_BLOOD_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_denom
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
FIRST_BLOOD_AT,
LAST_BLOOD_AT
)
SELECT
m.MAHP_ID,
CASE
WHEN bb.HOSPITAL_SOID IS NOT NULL 
THEN bb.HOSPITAL_SOID
WHEN nb.HOSPITAL_SOID IS NOT NULL 
THEN nb.HOSPITAL_SOID
ELSE m.HOSPITAL_SOID_SRC
END AS HOSPITAL_SOID,
COALESCE(bb.ENCOUNTER_ID,
     nb.ENCOUNTER_ID,
     m.MAHP_ID_SRC) AS ENCOUNTER_ID,
COALESCE(nb.FIRST_START,
     bb.FIRST_BILL) AS FIRST_BLOOD_AT,
COALESCE(nb.LAST_END,
     bb.LAST_BILL) AS LAST_BLOOD_AT
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_12_bill_agg bb
ON bb.MAHP_ID = m.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_12_nis_agg nb
ON nb.MAHP_ID = m.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_12_auto_enc a
ON a.MAHP_ID = m.MAHP_ID
WHERE
(bb.MAHP_ID IS NOT NULL 
OR nb.MAHP_ID IS NOT NULL)
AND a.MAHP_ID IS NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_12_denom_key
ON tmp.tmp_mahp_qctag_archive_12_denom (MAHP_ID);
-- 12_08 有效非作废输血医嘱：涵盖输血嘱托、静脉输血与输血类临床服务
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_order;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_order
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_order
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID
)
SELECT DISTINCT
t.MAHP_ID,
t.HOSPITAL_SOID,
t.ENCOUNTER_ID
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_12_denom t
ON m.MAHP_ID = t.MAHP_ID
INNER JOIN ods_win60.inp_cli_order_item i
ON t.ENCOUNTER_ID = i.encounter_id
AND t.HOSPITAL_SOID = i.hospital_soid
INNER JOIN ods_win60.clinical_service d
ON d.cs_id = i.cs_id
INNER JOIN ods_win60.inp_cli_order o
ON o.cli_order_id = i.cli_order_id
AND o.encounter_id = i.encounter_id
AND o.hospital_soid = i.hospital_soid
WHERE
i.is_del = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND d.is_del = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND o.is_del = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (d.cs_type_code IS NULL 
OR d.cs_type_code NOT IN (98071,
     98095,
     98096,
     98133))
AND (
d.cs_type_code = 399394359
OR (
COALESCE(d.cs_name,
     '') ~ '(输血嘱托|静脉输血|临床用血|输注红细胞|输注血浆|输注血小板|输注冷沉淀|输注全血|悬浮红细胞|去白红细胞|冰冻血浆|单采血小板|冷沉淀|输血)'
AND NOT (COALESCE(d.cs_name,
     '') ~ '(配血|血型|抗体|交叉|备血|输血器|输血前|自体|富血小板血浆|血浆置换|血浆滤过|分离器|计数|检测|绝对数|生成素|注射液|透析|血滤)')
)
)
AND (o.cli_order_status IS NULL 
OR o.cli_order_status NOT IN (98440,
     399679731));
CREATE INDEX idx_tmp_mahp_qctag_archive_12_order_key
ON tmp.tmp_mahp_qctag_archive_12_order (MAHP_ID);
-- 12_09 输血文书记录：逐文书标识输血同意书与输血病程或疗效记录
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_doc
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
INP_EMR_SET_ID numeric,
SUBMIT_AT timestamp,
HAS_CONS smallint,
HAS_REC smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_doc
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
INP_EMR_SET_ID,
SUBMIT_AT,
HAS_CONS,
HAS_REC
)
SELECT
m.MAHP_ID,
t.HOSPITAL_SOID,
t.ENCOUNTER_ID,
s.inp_emr_set_id,
COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS SUBMIT_AT,
CASE
WHEN s.emr_document_concept_id = 399001320
OR md.emr_mrt_monitor_no = 'SXTYS05'
OR (
COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%输血%'
AND COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%同意%'
)
THEN 1
ELSE 0
END AS HAS_CONS,
CASE
WHEN s.emr_document_concept_id = 399001290
OR md.emr_mrt_monitor_no IN ('SXBC001',
     'SXHBC02')
OR (
COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%输血%'
AND COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%病程%'
)
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%输血疗效%'
THEN 1
ELSE 0
END AS HAS_REC
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_12_denom t
ON m.MAHP_ID = t.MAHP_ID
INNER JOIN ods_win60.inpatient_emr_set s
ON t.ENCOUNTER_ID = s.encounter_id
AND t.HOSPITAL_SOID = s.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content c
ON c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
AND c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
LEFT JOIN ods_win60.emr_template_monitoring md
ON md.emr_mrt_monitor_id = s.inp_mrt_monitor_id
AND md.is_del = 0
AND md.lake_del_flag = 0
WHERE
s.is_del = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND c.is_del = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND c.inp_emr_content_plain_text IS NOT NULL
AND LENGTH(c.inp_emr_content_plain_text) > 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_12_doc_key
ON tmp.tmp_mahp_qctag_archive_12_doc (MAHP_ID,
     ENCOUNTER_ID);
-- 12_10 输血文书汇总：首同意书提交时间与末输血记录提交时间
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_doc_agg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_doc_agg
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
HAS_CONS smallint,
HAS_REC smallint,
FIRST_CONS_AT timestamp,
LAST_REC_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_doc_agg
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
HAS_CONS,
HAS_REC,
FIRST_CONS_AT,
LAST_REC_AT
)
SELECT
d.MAHP_ID,
d.HOSPITAL_SOID,
d.ENCOUNTER_ID,
MAX(d.HAS_CONS) AS HAS_CONS,
MAX(d.HAS_REC) AS HAS_REC,
MIN(
CASE
WHEN d.HAS_CONS = 1 
THEN d.SUBMIT_AT
END
) AS FIRST_CONS_AT,
MAX(
CASE
WHEN d.HAS_REC = 1 
THEN d.SUBMIT_AT
END
) AS LAST_REC_AT
FROM tmp.tmp_mahp_qctag_archive_12_doc d
GROUP BY
d.MAHP_ID,
d.HOSPITAL_SOID,
d.ENCOUNTER_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_12_doc_agg_key
ON tmp.tmp_mahp_qctag_archive_12_doc_agg (MAHP_ID);
-- 12_11 住院级判定：医嘱、同意书、病程记录与自然日时序同时满足
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_eval;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_eval
(
MAHP_ID varchar(64),
HOSPITAL_SOID numeric,
ENCOUNTER_ID numeric,
ENC_COMPLETE smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_eval
(
MAHP_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
ENC_COMPLETE
)
SELECT
t.MAHP_ID,
t.HOSPITAL_SOID,
t.ENCOUNTER_ID,
CASE
WHEN o.MAHP_ID IS NOT NULL
AND COALESCE(d.HAS_CONS,
     0) = 1
AND COALESCE(d.HAS_REC,
     0) = 1
AND DATE_TRUNC('day',
     d.FIRST_CONS_AT) <= DATE_TRUNC('day',
     t.FIRST_BLOOD_AT)
AND DATE_TRUNC('day',
     d.LAST_REC_AT) >= DATE_TRUNC('day',
     t.LAST_BLOOD_AT)
THEN 1
ELSE 0
END AS ENC_COMPLETE
FROM tmp.tmp_mahp_qctag_archive_12_denom t
LEFT JOIN tmp.tmp_mahp_qctag_archive_12_order o
ON o.MAHP_ID = t.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_12_doc_agg d
ON d.MAHP_ID = t.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_12_eval_key
ON tmp.tmp_mahp_qctag_archive_12_eval (MAHP_ID);
-- 12_blood 输出：每个 MAHP_ID 一行，无临床用血时两标志均为 98176
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_12_blood;
CREATE TABLE tmp.tmp_mahp_qctag_archive_12_blood
(
MAHP_ID varchar(64),
BLOOD_USE_FLAG varchar(8),
BLOOD_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_12_blood
(
MAHP_ID,
BLOOD_USE_FLAG,
BLOOD_COMP_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN e.MAHP_ID IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS BLOOD_USE_FLAG,
CASE
WHEN COALESCE(e.ENC_COMPLETE,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS BLOOD_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_12_eval e
ON m.MAHP_ID = e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_12_blood_key
ON tmp.tmp_mahp_qctag_archive_12_blood (MAHP_ID);
-- >>> frag_arch.sql
-- =====================================================================
-- MAHP_QCTAG_ARCHIVE 分片：归档与终末质控标志
--   13 归档标志与 2 个工作日归档标志
--   14 出院患者病历归档完整标志
--   15 甲级病历标志
-- 公共层依赖（只读）：tmp.tmp_mahp_qctag_archive_main、_00_hm、_00_arch、_00_arch_pl、_00_arch_emr
-- 依据 ODS_SQL 行：row056/062/065/068/071/080/086（归档病案数分母口径）
--                 row060/061（出院患者病历 2 日归档率）
--                 row063/064（出院患者病历归档完整率）
--                 row084/085/086（甲级病历率）
-- 说明：本文件只含本分片的 tmp 表，不含脚本头与最终 INSERT
-- =====================================================================
-- ---------------------------------------------------------------------
-- 13-01 法定节假日区间字典（国办发明电〔2024〕12 号、〔2025〕7 号）
--   区间内不计工作日，调休补班日见 13-02
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_13_01_holiday;
CREATE TABLE tmp.tmp_mahp_qctag_archive_13_01_holiday
(
START_DAY timestamp,
END_DAY timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_13_01_holiday
(
START_DAY,
END_DAY
)
VALUES
(TIMESTAMP '2025-01-01 00:00:00',
     TIMESTAMP '2025-01-01 00:00:00'),
(TIMESTAMP '2025-01-28 00:00:00',
     TIMESTAMP '2025-02-04 00:00:00'),
(TIMESTAMP '2025-04-04 00:00:00',
     TIMESTAMP '2025-04-06 00:00:00'),
(TIMESTAMP '2025-05-01 00:00:00',
     TIMESTAMP '2025-05-05 00:00:00'),
(TIMESTAMP '2025-05-31 00:00:00',
     TIMESTAMP '2025-06-02 00:00:00'),
(TIMESTAMP '2025-10-01 00:00:00',
     TIMESTAMP '2025-10-08 00:00:00'),
(TIMESTAMP '2026-01-01 00:00:00',
     TIMESTAMP '2026-01-03 00:00:00'),
(TIMESTAMP '2026-02-15 00:00:00',
     TIMESTAMP '2026-02-23 00:00:00'),
(TIMESTAMP '2026-04-04 00:00:00',
     TIMESTAMP '2026-04-06 00:00:00'),
(TIMESTAMP '2026-05-01 00:00:00',
     TIMESTAMP '2026-05-05 00:00:00'),
(TIMESTAMP '2026-06-19 00:00:00',
     TIMESTAMP '2026-06-21 00:00:00'),
(TIMESTAMP '2026-09-25 00:00:00',
     TIMESTAMP '2026-09-27 00:00:00'),
(TIMESTAMP '2026-10-01 00:00:00',
     TIMESTAMP '2026-10-07 00:00:00');
CREATE INDEX idx_tmp_mahp_qctag_archive_13_01_holiday_key
ON tmp.tmp_mahp_qctag_archive_13_01_holiday (START_DAY,
     END_DAY);
-- ---------------------------------------------------------------------
-- 13-02 周末调休补班日字典（单日，优先于节假日区间与周末规则）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_13_02_makeup;
CREATE TABLE tmp.tmp_mahp_qctag_archive_13_02_makeup
(
MAKEUP_DAY timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_13_02_makeup
(
MAKEUP_DAY
)
VALUES
(TIMESTAMP '2025-01-26 00:00:00'),
(TIMESTAMP '2025-02-08 00:00:00'),
(TIMESTAMP '2025-04-27 00:00:00'),
(TIMESTAMP '2025-09-28 00:00:00'),
(TIMESTAMP '2025-10-11 00:00:00'),
(TIMESTAMP '2026-01-04 00:00:00'),
(TIMESTAMP '2026-02-14 00:00:00'),
(TIMESTAMP '2026-02-28 00:00:00'),
(TIMESTAMP '2026-05-09 00:00:00'),
(TIMESTAMP '2026-09-20 00:00:00'),
(TIMESTAMP '2026-10-10 00:00:00');
CREATE INDEX idx_tmp_mahp_qctag_archive_13_02_makeup_key
ON tmp.tmp_mahp_qctag_archive_13_02_makeup (MAKEUP_DAY);
-- ---------------------------------------------------------------------
-- 13-03 出院次日起偏移天数清单（最长节假日区间 8 天，1 至 20 天足以覆盖第 2 个工作日）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_13_03_offset;
CREATE TABLE tmp.tmp_mahp_qctag_archive_13_03_offset
(
OFFSET_NO integer
) DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_mahp_qctag_archive_13_03_offset
(
OFFSET_NO
)
VALUES
(1),
(2),
(3),
(4),
(5),
(6),
(7),
(8),
(9),
(10),
(11),
(12),
(13),
(14),
(15),
(16),
(17),
(18),
(19),
(20);
CREATE INDEX idx_tmp_mahp_qctag_archive_13_03_offset_key
ON tmp.tmp_mahp_qctag_archive_13_03_offset (OFFSET_NO);
-- ---------------------------------------------------------------------
-- 13-04 出院日期事实表（一行一个 MAHP_ID，仅含有有效首页且出院时间非空的住院）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_13_04_day;
CREATE TABLE tmp.tmp_mahp_qctag_archive_13_04_day
(
MAHP_ID varchar(64),
DISCH_AT timestamp,
DAY_KEY timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_13_04_day
(
MAHP_ID,
DISCH_AT,
DAY_KEY
)
SELECT
m.MAHP_ID,
COALESCE(h.DISCHARGED_AT,
     h.DISCHARGED_DATE) AS DISCH_AT,
CAST(CAST(COALESCE(h.DISCHARGED_AT,
     h.DISCHARGED_DATE) AS DATE) AS TIMESTAMP) AS DAY_KEY
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON m.MAHP_ID = h.MAHP_ID
WHERE
COALESCE(h.DISCHARGED_AT,
     h.DISCHARGED_DATE) IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_13_04_day_key
ON tmp.tmp_mahp_qctag_archive_13_04_day (MAHP_ID);
CREATE INDEX idx_tmp_mahp_qctag_archive_13_04_day_day
ON tmp.tmp_mahp_qctag_archive_13_04_day (DAY_KEY);
-- ---------------------------------------------------------------------
-- 13-05 出院自然日去重（按自然日计算截止时点，避免重复展开）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_13_05_daydist;
CREATE TABLE tmp.tmp_mahp_qctag_archive_13_05_daydist
(
DAY_KEY timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_13_05_daydist
(
DAY_KEY
)
SELECT
d.DAY_KEY
FROM tmp.tmp_mahp_qctag_archive_13_04_day d
GROUP BY
d.DAY_KEY;
CREATE INDEX idx_tmp_mahp_qctag_archive_13_05_daydist_key
ON tmp.tmp_mahp_qctag_archive_13_05_daydist (DAY_KEY);
-- ---------------------------------------------------------------------
-- 13-06 出院自然日向前展开候选日（出院当天不计，从次日起枚举）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_13_06_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_13_06_cand
(
DAY_KEY timestamp,
OFFSET_NO integer,
CAND_DATE timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_13_06_cand
(
DAY_KEY,
OFFSET_NO,
CAND_DATE
)
SELECT
dd.DAY_KEY,
o.OFFSET_NO,
CAST(dd.DAY_KEY + o.OFFSET_NO * INTERVAL '1 day' AS TIMESTAMP) AS CAND_DATE
FROM tmp.tmp_mahp_qctag_archive_13_05_daydist dd
INNER JOIN tmp.tmp_mahp_qctag_archive_13_03_offset o
ON o.OFFSET_NO BETWEEN 1 
AND 20;
CREATE INDEX idx_tmp_mahp_qctag_archive_13_06_cand_key
ON tmp.tmp_mahp_qctag_archive_13_06_cand (DAY_KEY);
-- ---------------------------------------------------------------------
-- 13-07 候选日工作日判定与序号（补班优先、节假日次之、周一至周五默认）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_13_07_candwd;
CREATE TABLE tmp.tmp_mahp_qctag_archive_13_07_candwd
(
DAY_KEY timestamp,
OFFSET_NO integer,
CAND_DATE timestamp,
IS_WORKDAY smallint,
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_13_07_candwd
(
DAY_KEY,
OFFSET_NO,
CAND_DATE,
IS_WORKDAY,
RN
)
SELECT
c.DAY_KEY,
c.OFFSET_NO,
c.CAND_DATE,
CASE
WHEN mk.MAKEUP_DAY IS NOT NULL 
THEN 1
WHEN hol.START_DAY IS NOT NULL 
THEN 0
WHEN EXTRACT(ISODOW 
FROM c.CAND_DATE) <= 5 
THEN 1
ELSE 0
END AS IS_WORKDAY,
ROW_NUMBER() OVER (
PARTITION BY c.DAY_KEY
ORDER BY
CASE
WHEN mk.MAKEUP_DAY IS NOT NULL 
THEN 1
WHEN hol.START_DAY IS NOT NULL 
THEN 0
WHEN EXTRACT(ISODOW 
FROM c.CAND_DATE) <= 5 
THEN 1
ELSE 0
END DESC,
c.OFFSET_NO
) AS RN
FROM tmp.tmp_mahp_qctag_archive_13_06_cand c
LEFT JOIN tmp.tmp_mahp_qctag_archive_13_02_makeup mk
ON mk.MAKEUP_DAY = c.CAND_DATE
LEFT JOIN tmp.tmp_mahp_qctag_archive_13_01_holiday hol
ON hol.START_DAY <= c.CAND_DATE
AND hol.END_DAY >= c.CAND_DATE;
CREATE INDEX idx_tmp_mahp_qctag_archive_13_07_candwd_key
ON tmp.tmp_mahp_qctag_archive_13_07_candwd (DAY_KEY,
     RN);
-- ---------------------------------------------------------------------
-- 13-08 第 2 个工作日次日零点截止时点（严格小于比较）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_13_08_deadline;
CREATE TABLE tmp.tmp_mahp_qctag_archive_13_08_deadline
(
DAY_KEY timestamp,
WORKDAY2_AT timestamp,
DEADLINE timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_13_08_deadline
(
DAY_KEY,
WORKDAY2_AT,
DEADLINE
)
SELECT
w.DAY_KEY,
w.CAND_DATE AS WORKDAY2_AT,
CAST(w.CAND_DATE + INTERVAL '1 day' AS TIMESTAMP) AS DEADLINE
FROM tmp.tmp_mahp_qctag_archive_13_07_candwd w
WHERE
w.RN = 2
AND w.IS_WORKDAY = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_13_08_deadline_key
ON tmp.tmp_mahp_qctag_archive_13_08_deadline (DAY_KEY);
-- ---------------------------------------------------------------------
-- 13 输出表：归档标志与 2 个工作日归档标志
--   ARCHIVE_FLAG：按目标字段语义"归档完成标志"，仅当存在有效归档事件（无纸化 PL 或传统 EMR）且归档时点非空时记 98175
--                 同期出院病历总数（分母）由 ADS 按 DISCHARGE_AT 非空计数，不再由本标志承担
--   ARCH2D_FLAG：首次有效归档时点不早于出院时间且早于第 2 个工作日次日零点记 98175
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_13_arch;
CREATE TABLE tmp.tmp_mahp_qctag_archive_13_arch
(
MAHP_ID varchar(64),
ARCHIVE_FLAG varchar(8),
ARCH2D_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_13_arch
(
MAHP_ID,
ARCHIVE_FLAG,
ARCH2D_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG,
CASE
WHEN a.IS_ARCHIVED = 1
AND a.ARCHIVED_AT IS NOT NULL
AND dl.DEADLINE IS NOT NULL
AND a.ARCHIVED_AT >= d.DISCH_AT
AND a.ARCHIVED_AT < dl.DEADLINE 
THEN '98175'
ELSE '98176'
END AS ARCH2D_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_13_04_day d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_13_08_deadline dl
ON d.DAY_KEY = dl.DAY_KEY
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_arch a
ON m.MAHP_ID = a.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_13_arch_key
ON tmp.tmp_mahp_qctag_archive_13_arch (MAHP_ID);
-- ---------------------------------------------------------------------
-- 14-01 有效归档标志（无纸化首次有效归档，或传统 EMR 有效未撤销归档且归档时间非空）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_14_01_arch;
CREATE TABLE tmp.tmp_mahp_qctag_archive_14_01_arch
(
MAHP_ID varchar(64),
HAS_ARCH smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_14_01_arch
(
MAHP_ID,
HAS_ARCH
)
SELECT
m.MAHP_ID,
1 AS HAS_ARCH
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_arch_pl p
ON m.MAHP_ID = p.MAHP_ID
UNION
SELECT
m.MAHP_ID,
1 AS HAS_ARCH
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_arch_emr e
ON m.MAHP_ID = e.MAHP_ID
WHERE
e.ARCHIVED_AT IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_14_01_arch_key
ON tmp.tmp_mahp_qctag_archive_14_01_arch (MAHP_ID);
-- ---------------------------------------------------------------------
-- 14-02 有效护理记录标志（护理记录非作废，或无纸化 NIS 子系统已归档）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_14_02_nurse;
CREATE TABLE tmp.tmp_mahp_qctag_archive_14_02_nurse
(
MAHP_ID varchar(64),
HAS_NURSE smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_14_02_nurse
(
MAHP_ID,
HAS_NURSE
)
SELECT
m.MAHP_ID,
1 AS HAS_NURSE
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.chart_main c
ON m.MAHP_ID_SRC = c.encounter_id
AND m.HOSPITAL_SOID_SRC = c.hospital_soid
WHERE
COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (
c.chart_main_status IS NULL
OR c.chart_main_status <> 399297062
)
GROUP BY
m.MAHP_ID
UNION
SELECT
m.MAHP_ID,
1 AS HAS_NURSE
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.pl_biz_sys_archive b
ON m.MAHP_ID_SRC = b.encounter_id
AND m.HOSPITAL_SOID_SRC = b.hospital_soid
WHERE
COALESCE(b.is_del,
     0) = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND b.pl_biz_sys_no = 'NIS'
AND b.pl_biz_sys_archive_status = 1
GROUP BY
m.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_14_02_nurse_key
ON tmp.tmp_mahp_qctag_archive_14_02_nurse (MAHP_ID);
-- ---------------------------------------------------------------------
-- 14-03 有效医嘱事件（作废与取消医嘱排除，会诊与抢救场景按医嘱项目识别）
--   临床服务字典在本次取数内联，避免独立字典表脱离主临时表驱动
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_14_03_ordevt;
CREATE TABLE tmp.tmp_mahp_qctag_archive_14_03_ordevt
(
MAHP_ID varchar(64),
PRESCRIBED_AT timestamp,
IS_ORDER smallint,
IS_RESC smallint,
IS_CONSULT smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_14_03_ordevt
(
MAHP_ID,
PRESCRIBED_AT,
IS_ORDER,
IS_RESC,
IS_CONSULT
)
SELECT
m.MAHP_ID,
o.prescribed_at AS PRESCRIBED_AT,
1 AS IS_ORDER,
0 AS IS_RESC,
0 AS IS_CONSULT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_cli_order o
ON m.MAHP_ID_SRC = o.encounter_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status NOT IN (98440,
     399679731)
)
UNION ALL
SELECT
m.MAHP_ID,
o.prescribed_at AS PRESCRIBED_AT,
1 AS IS_ORDER,
CASE
WHEN COALESCE(cs.is_del,
     0) = 0
AND COALESCE(cs.lake_del_flag,
     0) = 0
AND (
(
cs.cs_name LIKE '%抢救%'
AND cs.cs_name NOT LIKE '%新生儿辐射%'
AND cs.cs_name NOT LIKE '%加收%'
)
OR (
cs.cs_name LIKE '%心肺复苏%'
AND cs.cs_name NOT LIKE '%加收%'
)
) 
THEN 1
ELSE 0
END AS IS_RESC,
CASE
WHEN COALESCE(cs.is_del,
     0) = 0
AND COALESCE(cs.lake_del_flag,
     0) = 0
AND cs.cs_name LIKE '%会诊%' 
THEN 1
ELSE 0
END AS IS_CONSULT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_cli_order o
ON m.MAHP_ID_SRC = o.encounter_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item i
ON i.cli_order_id = o.cli_order_id
AND i.encounter_id = o.encounter_id
AND i.hospital_soid = o.hospital_soid
LEFT JOIN ods_win60.clinical_service cs
ON cs.cs_id = i.cs_id
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status NOT IN (98440,
     399679731)
)
AND COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_14_03_ordevt_key
ON tmp.tmp_mahp_qctag_archive_14_03_ordevt (MAHP_ID);
-- ---------------------------------------------------------------------
-- 14-04 有效医嘱与抢救会诊场景标志（抢救医嘱需落在入院前 1 小时至出院后 1 小时窗内）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_14_04_ord;
CREATE TABLE tmp.tmp_mahp_qctag_archive_14_04_ord
(
MAHP_ID varchar(64),
HAS_ORD smallint,
NEED_RESC smallint,
NEED_CONS smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_14_04_ord
(
MAHP_ID,
HAS_ORD,
NEED_RESC,
NEED_CONS
)
SELECT
e.MAHP_ID,
MAX(e.IS_ORDER) AS HAS_ORD,
MAX(
CASE
WHEN e.IS_RESC = 1
AND (
e.PRESCRIBED_AT IS NULL
OR (
e.PRESCRIBED_AT <= h.DISCHARGED_AT + INTERVAL '1 hour'
AND (
h.ADMITTED_AT IS NULL
OR e.PRESCRIBED_AT >= h.ADMITTED_AT - INTERVAL '1 hour'
)
)
) 
THEN 1
ELSE 0
END
) AS NEED_RESC,
MAX(e.IS_CONSULT) AS NEED_CONS
FROM tmp.tmp_mahp_qctag_archive_14_03_ordevt e
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON e.MAHP_ID = h.MAHP_ID
GROUP BY
e.MAHP_ID,
h.DISCHARGED_AT,
h.ADMITTED_AT;
CREATE INDEX idx_tmp_mahp_qctag_archive_14_04_ord_key
ON tmp.tmp_mahp_qctag_archive_14_04_ord (MAHP_ID);
-- ---------------------------------------------------------------------
-- 14-05 洁净异体用血候选事件（正净量异体血账单，或护理已输血执行）
--   收费项目与收费分类的血液判定在本次取数内联，避免独立字典表脱离主临时表驱动
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_14_05_bloodcand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_14_05_bloodcand
(
MAHP_ID varchar(64),
ALLO_FLAG smallint,
AUTO_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_14_05_bloodcand
(
MAHP_ID,
ALLO_FLAG,
AUTO_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN ci.charging_item_id IS NOT NULL
AND COALESCE(ci.is_del,
     0) = 0
AND COALESCE(ci.lake_del_flag,
     0) = 0
AND COALESCE(ci.charging_item_name,
     '') ~ '自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆' 
THEN 0
WHEN cc.charging_item_category_id IS NOT NULL
AND COALESCE(cc.is_del,
     0) = 0
AND COALESCE(cc.lake_del_flag,
     0) = 0
AND cc.charging_item_category_name LIKE '%血%' 
THEN 1
WHEN ci.charging_item_id IS NOT NULL
AND COALESCE(ci.is_del,
     0) = 0
AND COALESCE(ci.lake_del_flag,
     0) = 0
AND COALESCE(ci.charging_item_name,
     '') ~ '红细胞|冰冻血浆|新鲜.*血浆|灭活.*血浆|普通.*血浆|血小板|冷沉淀|全血'
AND COALESCE(ci.charging_item_name,
     '') !~ '富血小板血浆|PRP|自体|配血|血型|抗体|交叉|备血|输血器|输血前|查血|血常规|凝血|置换|滤过|白蛋白|球蛋白|计数|位相|网织|流变|形态|制备|套装|治疗术|回输|生成素|注射液|测定|检测|检查|检验'
AND NOT (
cc.charging_item_category_id IS NOT NULL
AND COALESCE(cc.is_del,
     0) = 0
AND COALESCE(cc.lake_del_flag,
     0) = 0
AND cc.charging_item_category_name NOT LIKE '%血%'
AND COALESCE(cc.charging_item_category_name,
     '') ~ '化验|检验|检查|病理|卫材|材料|诊疗|治疗|西药|中药|成药|草药|护理|手术|麻醉'
) 
THEN 1
ELSE 0
END AS ALLO_FLAG,
CASE
WHEN ci.charging_item_id IS NOT NULL
AND COALESCE(ci.is_del,
     0) = 0
AND COALESCE(ci.lake_del_flag,
     0) = 0
AND COALESCE(ci.charging_item_name,
     '') ~ '自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆' 
THEN 1
ELSE 0
END AS AUTO_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_bill_detail b
ON m.MAHP_ID_SRC = b.encounter_id
AND m.HOSPITAL_SOID_SRC = b.hospital_soid
LEFT JOIN ods_win60.charging_item_category cc
ON cc.charging_item_category_id = b.charging_item_category_id
LEFT JOIN ods_win60.charging_item ci
ON ci.charging_item_id = b.billing_resource_id
WHERE
COALESCE(b.is_del,
     0) = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND b.calculate_direction_code = 399290432
AND COALESCE(b.refundable_retail_qty,
     b.retail_qty) > 0
AND (
(
ci.charging_item_id IS NOT NULL
AND COALESCE(ci.is_del,
     0) = 0
AND COALESCE(ci.lake_del_flag,
     0) = 0
AND COALESCE(ci.charging_item_name,
     '') ~ '自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆'
)
OR (
cc.charging_item_category_id IS NOT NULL
AND COALESCE(cc.is_del,
     0) = 0
AND COALESCE(cc.lake_del_flag,
     0) = 0
AND cc.charging_item_category_name LIKE '%血%'
)
OR (
ci.charging_item_id IS NOT NULL
AND COALESCE(ci.is_del,
     0) = 0
AND COALESCE(ci.lake_del_flag,
     0) = 0
AND COALESCE(ci.charging_item_name,
     '') ~ '红细胞|冰冻血浆|新鲜.*血浆|灭活.*血浆|普通.*血浆|血小板|冷沉淀|全血'
AND COALESCE(ci.charging_item_name,
     '') !~ '富血小板血浆|PRP|自体|配血|血型|抗体|交叉|备血|输血器|输血前|查血|血常规|凝血|置换|滤过|白蛋白|球蛋白|计数|位相|网织|流变|形态|制备|套装|治疗术|回输|生成素|注射液|测定|检测|检查|检验'
AND NOT (
cc.charging_item_category_id IS NOT NULL
AND COALESCE(cc.is_del,
     0) = 0
AND COALESCE(cc.lake_del_flag,
     0) = 0
AND cc.charging_item_category_name NOT LIKE '%血%'
AND COALESCE(cc.charging_item_category_name,
     '') ~ '化验|检验|检查|病理|卫材|材料|诊疗|治疗|西药|中药|成药|草药|护理|手术|麻醉'
)
)
)
UNION ALL
SELECT
m.MAHP_ID,
CASE
WHEN n.transfused_at IS NOT NULL
AND n.mobile_blood_exe_status IN (399572811,
     399572812,
     399572813,
     399625615,
     399826636) 
THEN 1
ELSE 0
END AS ALLO_FLAG,
CASE
WHEN COALESCE(n.component_name,
     '') LIKE '%自体%'
OR COALESCE(n.component_name,
     '') LIKE '%富血小板血浆%' 
THEN 1
ELSE 0
END AS AUTO_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.nis_mobile_blood_exe n
ON m.MAHP_ID_SRC = n.encounter_id
AND m.HOSPITAL_SOID_SRC = n.hospital_soid
WHERE
COALESCE(n.is_del,
     0) = 0
AND COALESCE(n.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_14_05_bloodcand_key
ON tmp.tmp_mahp_qctag_archive_14_05_bloodcand (MAHP_ID);
-- ---------------------------------------------------------------------
-- 14-06 洁净异体用血住院标志（正净量异体血且不含自体血与富血小板血浆）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_14_06_blood;
CREATE TABLE tmp.tmp_mahp_qctag_archive_14_06_blood
(
MAHP_ID varchar(64),
NEED_BLOOD smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_14_06_blood
(
MAHP_ID,
NEED_BLOOD
)
SELECT
c.MAHP_ID,
1 AS NEED_BLOOD
FROM tmp.tmp_mahp_qctag_archive_14_05_bloodcand c
GROUP BY
c.MAHP_ID
HAVING
MAX(c.ALLO_FLAG) = 1
AND MAX(c.AUTO_FLAG) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_14_06_blood_key
ON tmp.tmp_mahp_qctag_archive_14_06_blood (MAHP_ID);
-- ---------------------------------------------------------------------
-- 14-07 基础与专项病历模板监控码字典
--   由主临时表按病历集合裁出本期实际用到的监控码，保持主临时表驱动
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_14_07_mon;
CREATE TABLE tmp.tmp_mahp_qctag_archive_14_07_mon
(
EMR_MRT_MONITOR_ID numeric,
EMR_MRT_MONITOR_NO varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_14_07_mon
(
EMR_MRT_MONITOR_ID,
EMR_MRT_MONITOR_NO
)
SELECT
tm.emr_mrt_monitor_id,
tm.emr_mrt_monitor_no
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_emr_set s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
INNER JOIN ods_win60.emr_template_monitoring tm
ON tm.emr_mrt_monitor_id = s.inp_mrt_monitor_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(tm.is_del,
     0) = 0
AND COALESCE(tm.lake_del_flag,
     0) = 0
AND tm.emr_mrt_monitor_no IN (
'RYJL001',
     'ZCDCRY1',
     'RCJL024',
     'RJRCY01',
     'SWJL024',
     'SCBC001',
'CYXJ006',
     'CYBC002',
     'SWJL004',
     'SWTL002',
     'SWTLJL3',
'SSJL003',
     'SSTYS06',
     'SHSCBC4',
'SXTYS05',
     'SXBC001',
     'SXHBC02',
'QJJL001',
     'HZJL001',
     'HZJL002',
     'HZBC001'
)
GROUP BY
tm.emr_mrt_monitor_id,
tm.emr_mrt_monitor_no;
CREATE INDEX idx_tmp_mahp_qctag_archive_14_07_mon_key
ON tmp.tmp_mahp_qctag_archive_14_07_mon (EMR_MRT_MONITOR_ID);
-- ---------------------------------------------------------------------
-- 14-08 已提交非作废且正文非空的基础与专项文书标志
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_14_08_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_14_08_doc
(
MAHP_ID varchar(64),
D_ADMIT smallint,
D_FIRST smallint,
D_EXIT smallint,
D_DEAD_REC smallint,
D_DEAD_DISC smallint,
D_SURG_REC smallint,
D_SURG_CONS smallint,
D_POST_FIRST smallint,
D_BLD_CONS smallint,
D_BLD_REC smallint,
D_RESC_REC smallint,
D_CONS_REC smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_14_08_doc
(
MAHP_ID,
D_ADMIT,
D_FIRST,
D_EXIT,
D_DEAD_REC,
D_DEAD_DISC,
D_SURG_REC,
D_SURG_CONS,
D_POST_FIRST,
D_BLD_CONS,
D_BLD_REC,
D_RESC_REC,
D_CONS_REC
)
SELECT
m.MAHP_ID,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('RYJL001',
     'ZCDCRY1',
     'RCJL024',
     'RJRCY01',
     'SWJL024')
OR s.emr_document_concept_id IN (399001359,
     399001361,
     399001363)
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%入院记录%'
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%24小时内入%' 
THEN 1
ELSE 0
END
) AS D_ADMIT,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('SCBC001',
     'RCJL024',
     'RJRCY01',
     'SWJL024')
OR s.emr_document_concept_id IN (399001365,
     399001361,
     399001363)
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%首次病程%'
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%24小时内入%' 
THEN 1
ELSE 0
END
) AS D_FIRST,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('CYXJ006',
     'CYBC002',
     'RCJL024',
     'RJRCY01')
OR s.emr_document_concept_id IN (399001389,
     399001397,
     399001361)
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%出院记录%'
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%出院小结%'
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%24小时内入出院%' 
THEN 1
ELSE 0
END
) AS D_EXIT,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('SWJL004',
     'SWJL024')
OR s.emr_document_concept_id IN (399001391,
     399001363)
OR (
COALESCE(s.inp_emr_set_title,
     '') LIKE '%死亡记录%'
AND COALESCE(s.inp_emr_set_title,
     '') NOT LIKE '%讨论%'
) 
THEN 1
ELSE 0
END
) AS D_DEAD_REC,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('SWTL002',
     'SWTLJL3')
OR s.emr_document_concept_id = 399001393
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%死亡%讨论%' 
THEN 1
ELSE 0
END
) AS D_DEAD_DISC,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO = 'SSJL003'
OR s.emr_document_concept_id = 399001282
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%手术记录%' 
THEN 1
ELSE 0
END
) AS D_SURG_REC,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO = 'SSTYS06'
OR s.emr_document_concept_id = 399001316
OR (
COALESCE(s.inp_emr_set_title,
     '') LIKE '%手术%'
AND COALESCE(s.inp_emr_set_title,
     '') LIKE '%同意%'
) 
THEN 1
ELSE 0
END
) AS D_SURG_CONS,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO = 'SHSCBC4'
OR s.emr_document_concept_id = 399001387
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%术后首次病程%' 
THEN 1
ELSE 0
END
) AS D_POST_FIRST,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO = 'SXTYS05'
OR s.emr_document_concept_id = 399001320
OR (
COALESCE(s.inp_emr_set_title,
     '') LIKE '%输血%'
AND COALESCE(s.inp_emr_set_title,
     '') LIKE '%同意%'
) 
THEN 1
ELSE 0
END
) AS D_BLD_CONS,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('SXBC001',
     'SXHBC02')
OR s.emr_document_concept_id = 399001290
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%输血病程%'
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%输血疗效%' 
THEN 1
ELSE 0
END
) AS D_BLD_REC,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO = 'QJJL001'
OR s.emr_document_concept_id = 399001379
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%抢救%' 
THEN 1
ELSE 0
END
) AS D_RESC_REC,
MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('HZJL001',
     'HZJL002',
     'HZBC001')
OR s.emr_document_concept_id = 399001381
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%会诊%' 
THEN 1
ELSE 0
END
) AS D_CONS_REC
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_emr_set s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
LEFT JOIN tmp.tmp_mahp_qctag_archive_14_07_mon mnd
ON mnd.EMR_MRT_MONITOR_ID = s.inp_mrt_monitor_id
INNER JOIN ods_win60.inpatient_emr_content c
ON c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
AND c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (
s.inp_emr_status IS NULL
OR s.inp_emr_status <> 960076
)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND c.inp_emr_content_plain_text IS NOT NULL
AND LENGTH(c.inp_emr_content_plain_text) > 0
GROUP BY
m.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_14_08_doc_key
ON tmp.tmp_mahp_qctag_archive_14_08_doc (MAHP_ID);
-- ---------------------------------------------------------------------
-- 14-09 首页真手术 CAT2 患者标志（排除介入、诊断操作与治疗操作）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_14_09_surg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_14_09_surg
(
MAHP_ID varchar(64),
NEED_SURG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_14_09_surg
(
MAHP_ID,
NEED_SURG
)
SELECT
m.MAHP_ID,
1 AS NEED_SURG
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_operation op
ON h.MAHP_DMTS_ID = op.mahp_dmts_id
WHERE
COALESCE(op.is_del,
     0) = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND (
op.operation_no IS NOT NULL
OR op.operation_name IS NOT NULL
)
AND (
op.operation_category_no = '2'
OR (
op.operation_category_name LIKE '%手术%'
AND op.operation_category_name NOT LIKE '%操作%'
)
)
GROUP BY
m.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_14_09_surg_key
ON tmp.tmp_mahp_qctag_archive_14_09_surg (MAHP_ID);
-- ---------------------------------------------------------------------
-- 14-10 死亡离院标志（首页 discharge_type_no = 5 为死亡离院）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_14_10_death;
CREATE TABLE tmp.tmp_mahp_qctag_archive_14_10_death
(
MAHP_ID varchar(64),
IS_DEATH smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_14_10_death
(
MAHP_ID,
IS_DEATH
)
SELECT
m.MAHP_ID,
CASE
WHEN TRIM(hm.discharge_type_no) = '5' 
THEN 1
ELSE 0
END AS IS_DEATH
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid;
CREATE INDEX idx_tmp_mahp_qctag_archive_14_10_death_key
ON tmp.tmp_mahp_qctag_archive_14_10_death (MAHP_ID);
-- ---------------------------------------------------------------------
-- 14 输出表：出院患者病历归档完整标志
--   有效归档 + 有效医嘱 + 有效护理 + 基础三件套（死亡走死亡双文书）
--   + 真手术专项 + 洁净异体用血专项 + 抢救专项 + 会诊专项
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_14_archcomp;
CREATE TABLE tmp.tmp_mahp_qctag_archive_14_archcomp
(
MAHP_ID varchar(64),
ARCHIVE_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_14_archcomp
(
MAHP_ID,
ARCHIVE_COMP_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN COALESCE(ar.HAS_ARCH,
     0) = 1
AND COALESCE(od.HAS_ORD,
     0) = 1
AND COALESCE(nu.HAS_NURSE,
     0) = 1
AND COALESCE(dc.D_ADMIT,
     0) = 1
AND COALESCE(dc.D_FIRST,
     0) = 1
AND (
(
COALESCE(dt.IS_DEATH,
     0) = 0
AND COALESCE(dc.D_EXIT,
     0) = 1
)
OR (
COALESCE(dt.IS_DEATH,
     0) = 1
AND COALESCE(dc.D_DEAD_REC,
     0) = 1
AND COALESCE(dc.D_DEAD_DISC,
     0) = 1
)
)
AND (
COALESCE(sg.NEED_SURG,
     0) = 0
OR (
COALESCE(dc.D_SURG_REC,
     0) = 1
AND COALESCE(dc.D_SURG_CONS,
     0) = 1
AND COALESCE(dc.D_POST_FIRST,
     0) = 1
)
)
AND (
COALESCE(bl.NEED_BLOOD,
     0) = 0
OR (
COALESCE(dc.D_BLD_CONS,
     0) = 1
AND COALESCE(dc.D_BLD_REC,
     0) = 1
)
)
AND (
COALESCE(od.NEED_RESC,
     0) = 0
OR COALESCE(dc.D_RESC_REC,
     0) = 1
)
AND (
COALESCE(od.NEED_CONS,
     0) = 0
OR COALESCE(dc.D_CONS_REC,
     0) = 1
) 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_14_01_arch ar
ON m.MAHP_ID = ar.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_14_02_nurse nu
ON m.MAHP_ID = nu.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_14_04_ord od
ON m.MAHP_ID = od.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_14_06_blood bl
ON m.MAHP_ID = bl.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_14_08_doc dc
ON m.MAHP_ID = dc.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_14_09_surg sg
ON m.MAHP_ID = sg.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_14_10_death dt
ON m.MAHP_ID = dt.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_14_archcomp_key
ON tmp.tmp_mahp_qctag_archive_14_archcomp (MAHP_ID);
-- ---------------------------------------------------------------------
-- 15-01 有效已完成终末质控单候选（排除删除、取消与打回）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_15_01_bill;
CREATE TABLE tmp.tmp_mahp_qctag_archive_15_01_bill
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
EMR_QC_BILL_ID numeric,
EMR_QC_BILL_TYPE_CODE numeric,
EMR_QC_SYSTEM_RECORD_ID numeric,
SCORE numeric,
EVIDENCE_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_15_01_bill
(
MAHP_ID,
HOSPITAL_SOID_SRC,
EMR_QC_BILL_ID,
EMR_QC_BILL_TYPE_CODE,
EMR_QC_SYSTEM_RECORD_ID,
SCORE,
EVIDENCE_AT
)
SELECT
m.MAHP_ID,
m.HOSPITAL_SOID_SRC,
q.emr_qc_bill_id,
q.emr_qc_bill_type_code,
q.emr_qc_system_record_id,
q.score,
COALESCE(q.review_at,
     q.sent_at,
     q.modified_at,
     q.created_at) AS EVIDENCE_AT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.emr_qc_bill q
ON m.MAHP_ID_SRC = q.encounter_id
AND m.HOSPITAL_SOID_SRC = q.hospital_soid
WHERE
COALESCE(q.is_del,
     0) = 0
AND COALESCE(q.lake_del_flag,
     0) = 0
AND (
q.canceled_flag IS NULL
OR q.canceled_flag <> 98175
)
AND (
q.recall_flag IS NULL
OR q.recall_flag <> 98175
)
AND q.emr_qc_bill_type_code IN (399558097,
     399558098,
     399576443,
     399767193)
AND q.status_code IN (399790323,
     399558090);
CREATE INDEX idx_tmp_mahp_qctag_archive_15_01_bill_key
ON tmp.tmp_mahp_qctag_archive_15_01_bill (MAHP_ID);
-- ---------------------------------------------------------------------
-- 15-02 终末质控单候选排序（院级终末优先，同级按完成证据时间与主键倒序）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_15_02_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_15_02_cand
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
EMR_QC_BILL_ID numeric,
EMR_QC_BILL_TYPE_CODE numeric,
EMR_QC_SYSTEM_RECORD_ID numeric,
SCORE numeric,
EVIDENCE_AT timestamp,
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_15_02_cand
(
MAHP_ID,
HOSPITAL_SOID_SRC,
EMR_QC_BILL_ID,
EMR_QC_BILL_TYPE_CODE,
EMR_QC_SYSTEM_RECORD_ID,
SCORE,
EVIDENCE_AT,
RN
)
SELECT
b.MAHP_ID,
b.HOSPITAL_SOID_SRC,
b.EMR_QC_BILL_ID,
b.EMR_QC_BILL_TYPE_CODE,
b.EMR_QC_SYSTEM_RECORD_ID,
b.SCORE,
b.EVIDENCE_AT,
ROW_NUMBER() OVER (
PARTITION BY b.MAHP_ID
ORDER BY
CASE
WHEN b.EMR_QC_BILL_TYPE_CODE IN (399558098,
     399576443) 
THEN 0
ELSE 1
END,
b.EVIDENCE_AT DESC NULLS LAST,
b.EMR_QC_BILL_ID DESC
) AS RN
FROM tmp.tmp_mahp_qctag_archive_15_01_bill b;
CREATE INDEX idx_tmp_mahp_qctag_archive_15_02_cand_key
ON tmp.tmp_mahp_qctag_archive_15_02_cand (MAHP_ID,
     RN);
-- ---------------------------------------------------------------------
-- 15-03 采信终末质控单（每住院 1 张）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_15_03_bill;
CREATE TABLE tmp.tmp_mahp_qctag_archive_15_03_bill
(
MAHP_ID varchar(64),
HOSPITAL_SOID_SRC numeric,
EMR_QC_SYSTEM_RECORD_ID numeric,
SCORE numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_15_03_bill
(
MAHP_ID,
HOSPITAL_SOID_SRC,
EMR_QC_SYSTEM_RECORD_ID,
SCORE
)
SELECT
c.MAHP_ID,
c.HOSPITAL_SOID_SRC,
c.EMR_QC_SYSTEM_RECORD_ID,
c.SCORE
FROM tmp.tmp_mahp_qctag_archive_15_02_cand c
WHERE
c.RN = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_15_03_bill_key
ON tmp.tmp_mahp_qctag_archive_15_03_bill (MAHP_ID);
CREATE INDEX idx_tmp_mahp_qctag_archive_15_03_bill_rec
ON tmp.tmp_mahp_qctag_archive_15_03_bill (HOSPITAL_SOID_SRC,
     EMR_QC_SYSTEM_RECORD_ID);
-- ---------------------------------------------------------------------
-- 15-04 评分版本满分（同医院同评分版本唯一且无空的 sum_score）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_15_04_total;
CREATE TABLE tmp.tmp_mahp_qctag_archive_15_04_total
(
HOSPITAL_SOID_SRC numeric,
EMR_QC_SYSTEM_RECORD_ID numeric,
TOTAL_SCORE numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_15_04_total
(
HOSPITAL_SOID_SRC,
EMR_QC_SYSTEM_RECORD_ID,
TOTAL_SCORE
)
SELECT
m.HOSPITAL_SOID_SRC,
s.emr_qc_system_record_id,
CASE
WHEN COUNT(DISTINCT s.sum_score) = 1
AND COUNT(*) = COUNT(s.sum_score) 
THEN MIN(s.sum_score)
END AS TOTAL_SCORE
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_15_03_bill b
ON m.MAHP_ID = b.MAHP_ID
INNER JOIN ods_win60.emr_qc_system_score s
ON m.HOSPITAL_SOID_SRC = s.hospital_soid
AND s.emr_qc_system_record_id = b.EMR_QC_SYSTEM_RECORD_ID
WHERE
COALESCE(s.is_del,
     0) = 0
GROUP BY
m.HOSPITAL_SOID_SRC,
s.emr_qc_system_record_id;
CREATE INDEX idx_tmp_mahp_qctag_archive_15_04_total_key
ON tmp.tmp_mahp_qctag_archive_15_04_total (HOSPITAL_SOID_SRC,
     EMR_QC_SYSTEM_RECORD_ID);
-- ---------------------------------------------------------------------
-- 15 输出表：甲级病历标志
--   未折算百分制 score / sum_score * 100 严格大于 90 记 98175（恰好 90 不通过）
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_15_grade;
CREATE TABLE tmp.tmp_mahp_qctag_archive_15_grade
(
MAHP_ID varchar(64),
GRADE_A_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_15_grade
(
MAHP_ID,
GRADE_A_FLAG
)
SELECT
m.MAHP_ID,
CASE
WHEN t.TOTAL_SCORE > 0
AND b.SCORE / NULLIF(t.TOTAL_SCORE,
     0) * 100 > 90 
THEN '98175'
ELSE '98176'
END AS GRADE_A_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_15_03_bill b
ON m.MAHP_ID = b.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_15_04_total t
ON m.HOSPITAL_SOID_SRC = t.HOSPITAL_SOID_SRC
AND b.EMR_QC_SYSTEM_RECORD_ID = t.EMR_QC_SYSTEM_RECORD_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_15_grade_key
ON tmp.tmp_mahp_qctag_archive_15_grade (MAHP_ID);
-- >>> frag_emr.sql
-- ============================================================================
-- 病案管理 MAHP_QCTAG_ARCHIVE 分片 EMR
-- 16 病历时效标志（入院记录24h / 手术记录24h / 出院记录24h / 病案首页24h）
--    依据 ODS_SQL row015/016、row018/019、row021/022、row024/025
-- 17 医师查房记录完整标志
--    依据 ODS_SQL row054/055
-- 18 不合理复制病历标志
--    依据 ODS_SQL row078/079
-- 19 知情同意书存在与规范签署标志
--    依据 ODS_SQL row081/082/083
-- 说明：全部中间表按模板先 DROP IF EXISTS 再显式 CREATE 再 INSERT 
SELECT，索引齐全
--       不使用公共表表达式与 CTAS、子查询，窗口去重均落在独立候选临时表
-- ============================================================================
-- ----------------------------------------------------------------------------
-- 16.1 EMR 文书监控码字典：入院类、手术记录、出院类、病案首页
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_16_mon;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_16_mon
(
MON_ID numeric,
ADM_FLAG smallint,
SURG_FLAG smallint,
DIS_FLAG smallint,
FP_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_16_mon
(
MON_ID,
ADM_FLAG,
SURG_FLAG,
DIS_FLAG,
FP_FLAG
)
SELECT
t.emr_mrt_monitor_id AS MON_ID,
CASE
WHEN t.emr_mrt_monitor_no IN ('RYJL001',
     'ZCDCRY1',
     'RCJL024',
     'SWJL024',
     'RJRCY01') 
THEN 1
ELSE 0
END AS ADM_FLAG,
CASE
WHEN t.emr_mrt_monitor_no = 'SSJL003' 
THEN 1
ELSE 0
END AS SURG_FLAG,
CASE
WHEN t.emr_mrt_monitor_no IN ('CYXJ006',
     'RCJL024',
     'RJRCY01') 
THEN 1
ELSE 0
END AS DIS_FLAG,
CASE
WHEN t.emr_mrt_monitor_no = 'BASY001' 
THEN 1
ELSE 0
END AS FP_FLAG
FROM ods_win60.emr_template_monitoring t
WHERE
COALESCE(t.is_del,
     0) = 0
AND COALESCE(t.lake_del_flag,
     0) = 0
AND t.emr_mrt_monitor_no IN ('RYJL001',
     'ZCDCRY1',
     'RCJL024',
     'SWJL024',
     'RJRCY01',
     'SSJL003',
     'CYXJ006',
     'BASY001');
CREATE INDEX idx_tmp_mahp_qctag_archive_16_mon_key
ON tmp.tmp_mahp_qctag_archive_00_16_mon (MON_ID);
-- ----------------------------------------------------------------------------
-- 16.2 候选文书：主临时表驱动关联 EMR 文书集，保留监控码与标题供文书类别识别
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_16_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_16_doc
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
DOC_ID numeric,
SUBMIT_AT timestamp,
MON_ID numeric,
DOC_TITLE varchar(1024),
MON_ADM smallint,
MON_SURG smallint,
MON_DIS smallint,
MON_FP smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_16_doc
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
DOC_ID,
SUBMIT_AT,
MON_ID,
DOC_TITLE,
MON_ADM,
MON_SURG,
MON_DIS,
MON_FP
)
SELECT
m.MAHP_ID,
s.encounter_id AS ENCOUNTER_ID,
s.hospital_soid AS HOSPITAL_SOID_SRC,
s.inp_emr_set_id AS DOC_ID,
COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS SUBMIT_AT,
g.MON_ID,
COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') AS DOC_TITLE,
COALESCE(g.ADM_FLAG,
     0) AS MON_ADM,
COALESCE(g.SURG_FLAG,
     0) AS MON_SURG,
COALESCE(g.DIS_FLAG,
     0) AS MON_DIS,
COALESCE(g.FP_FLAG,
     0) AS MON_FP
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_emr_set s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_16_mon g
ON g.MON_ID = s.inp_mrt_monitor_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND (
g.MON_ID IS NOT NULL
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%入院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%入出院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%手术记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%出院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%出院小结%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%病案首页%'
);
CREATE INDEX idx_tmp_mahp_qctag_archive_16_doc_key
ON tmp.tmp_mahp_qctag_archive_16_doc (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 16.3 文书类别识别：监控码优先，监控码缺失时按标准标题兜底（排除片段与附页）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_16_doc_kind;
CREATE TABLE tmp.tmp_mahp_qctag_archive_16_doc_kind
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
DOC_ID numeric,
SUBMIT_AT timestamp,
IS_ADM smallint,
IS_SURG smallint,
IS_DIS smallint,
IS_FP smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_16_doc_kind
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
DOC_ID,
SUBMIT_AT,
IS_ADM,
IS_SURG,
IS_DIS,
IS_FP
)
SELECT
d.MAHP_ID,
d.ENCOUNTER_ID,
d.HOSPITAL_SOID_SRC,
d.DOC_ID,
d.SUBMIT_AT,
CASE
WHEN d.MON_ADM = 1 
THEN 1
WHEN d.MON_ID IS NULL
AND (d.DOC_TITLE LIKE '%入院记录%' 
OR d.DOC_TITLE LIKE '%入出院记录%')
AND d.DOC_TITLE NOT LIKE '%片段%' 
THEN 1
ELSE 0
END AS IS_ADM,
CASE
WHEN d.MON_SURG = 1 
THEN 1
WHEN d.MON_ID IS NULL 
AND d.DOC_TITLE LIKE '%手术记录%' 
THEN 1
ELSE 0
END AS IS_SURG,
CASE
WHEN d.MON_DIS = 1 
THEN 1
WHEN d.MON_ID IS NULL
AND (d.DOC_TITLE LIKE '%出院记录%' 
OR d.DOC_TITLE LIKE '%出院小结%') 
THEN 1
ELSE 0
END AS IS_DIS,
CASE
WHEN d.MON_FP = 1 
THEN 1
WHEN d.MON_ID IS NULL
AND d.DOC_TITLE LIKE '%病案首页%'
AND d.DOC_TITLE NOT LIKE '%附页%' 
THEN 1
ELSE 0
END AS IS_FP
FROM tmp.tmp_mahp_qctag_archive_16_doc d;
CREATE INDEX idx_tmp_mahp_qctag_archive_16_doc_kind_key
ON tmp.tmp_mahp_qctag_archive_16_doc_kind (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 16.4 术式类别字典：ICD 对应手术/介入类别，同码唯一非空才采信
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_16_surg_cat;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_16_surg_cat
(
ICD_NO varchar(200),
CATEGORY_CODE numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_16_surg_cat
(
ICD_NO,
CATEGORY_CODE
)
SELECT
NULLIF(TRIM(c.surgery_class_op_no),
     '') AS ICD_NO,
CASE
WHEN COUNT(DISTINCT COALESCE(
c.surgery_class_op_type_code,
CASE
WHEN c.surgery_class_op_type_name LIKE '%非手术%' 
THEN NULL
WHEN c.surgery_class_op_type_name LIKE '%诊断%操作%' 
THEN 957349
WHEN c.surgery_class_op_type_name LIKE '%治疗%操作%' 
THEN 957350
WHEN c.surgery_class_op_type_name LIKE '%介入%' 
THEN 957347
WHEN c.surgery_class_op_type_name LIKE '%手术%' 
THEN 957348
END
)) = 1
AND COUNT(*) = COUNT(COALESCE(
c.surgery_class_op_type_code,
CASE
WHEN c.surgery_class_op_type_name LIKE '%非手术%' 
THEN NULL
WHEN c.surgery_class_op_type_name LIKE '%诊断%操作%' 
THEN 957349
WHEN c.surgery_class_op_type_name LIKE '%治疗%操作%' 
THEN 957350
WHEN c.surgery_class_op_type_name LIKE '%介入%' 
THEN 957347
WHEN c.surgery_class_op_type_name LIKE '%手术%' 
THEN 957348
END
))
THEN MIN(COALESCE(
c.surgery_class_op_type_code,
CASE
WHEN c.surgery_class_op_type_name LIKE '%非手术%' 
THEN NULL
WHEN c.surgery_class_op_type_name LIKE '%诊断%操作%' 
THEN 957349
WHEN c.surgery_class_op_type_name LIKE '%治疗%操作%' 
THEN 957350
WHEN c.surgery_class_op_type_name LIKE '%介入%' 
THEN 957347
WHEN c.surgery_class_op_type_name LIKE '%手术%' 
THEN 957348
END
))
END AS CATEGORY_CODE
FROM ods_win60.surgery_classity_operate c
WHERE
COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND c.surgery_class_op_no IS NOT NULL
GROUP BY
NULLIF(TRIM(c.surgery_class_op_no),
     '');
CREATE INDEX idx_tmp_mahp_qctag_archive_16_surg_cat_key
ON tmp.tmp_mahp_qctag_archive_00_16_surg_cat (ICD_NO);
-- ----------------------------------------------------------------------------
-- 16.5 病历手术明细：主临时表驱动，透传出院时间供实际发生判定
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_16_surg_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_16_surg_raw
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
ORDER_ITEM_ID numeric,
ICD_NO varchar(200),
CATEGORY_CODE numeric,
PRIMARY_FLAG numeric,
SURGERY_DATE timestamp,
SURGERY_END_AT timestamp,
DISCHARGE_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_16_surg_raw
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
ORDER_ITEM_ID,
ICD_NO,
CATEGORY_CODE,
PRIMARY_FLAG,
SURGERY_DATE,
SURGERY_END_AT,
DISCHARGE_AT
)
SELECT
m.MAHP_ID,
s.encounter_id AS ENCOUNTER_ID,
s.hospital_soid AS HOSPITAL_SOID_SRC,
s.order_item_id AS ORDER_ITEM_ID,
NULLIF(TRIM(s.icd_no),
     '') AS ICD_NO,
s.operation_category_code AS CATEGORY_CODE,
s.primary_surgery_flag AS PRIMARY_FLAG,
s.surgery_date AS SURGERY_DATE,
s.surgery_end_at AS SURGERY_END_AT,
b.DISCHARGE_AT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_emr_surgery s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
INNER JOIN tmp.tmp_mahp_qctag_archive_01_base b
ON m.MAHP_ID = b.MAHP_ID
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND s.order_item_id IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_16_surg_raw_key
ON tmp.tmp_mahp_qctag_archive_16_surg_raw (MAHP_ID,
     ORDER_ITEM_ID);
-- ----------------------------------------------------------------------------
-- 16.6 手术台次口径：按住院与医嘱项归并台次，关联申请表补齐起止并判定是否实际发生
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_16_surg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_16_surg
(
MAHP_ID varchar(64),
ORDER_ITEM_ID numeric,
DISCHARGE_AT timestamp,
SURGERY_START_AT timestamp,
OPERATION_END_AT timestamp,
PERFORMED_FLAG smallint,
ELIGIBLE_FLAG smallint,
PRIMARY_ELIGIBLE_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_16_surg
(
MAHP_ID,
ORDER_ITEM_ID,
DISCHARGE_AT,
SURGERY_START_AT,
OPERATION_END_AT,
PERFORMED_FLAG,
ELIGIBLE_FLAG,
PRIMARY_ELIGIBLE_FLAG
)
SELECT
r.MAHP_ID,
r.ORDER_ITEM_ID,
MAX(r.DISCHARGE_AT) AS DISCHARGE_AT,
MIN(p.surgery_start_at) AS SURGERY_START_AT,
COALESCE(
MIN(p.surgery_end_at),
CASE 
WHEN COUNT(DISTINCT r.SURGERY_END_AT) = 1 
THEN MIN(r.SURGERY_END_AT) 
END
) AS OPERATION_END_AT,
MAX(
CASE
WHEN (p.surgery_start_at IS NOT NULL 
AND r.DISCHARGE_AT IS NOT NULL 
AND p.surgery_start_at <= r.DISCHARGE_AT) 
THEN 1
WHEN (p.surgery_end_at IS NOT NULL 
AND r.DISCHARGE_AT IS NOT NULL 
AND p.surgery_end_at <= r.DISCHARGE_AT) 
THEN 1
WHEN (r.SURGERY_DATE IS NOT NULL 
AND r.DISCHARGE_AT IS NOT NULL 
AND r.SURGERY_DATE <= r.DISCHARGE_AT) 
THEN 1
WHEN (r.SURGERY_END_AT IS NOT NULL 
AND r.DISCHARGE_AT IS NOT NULL 
AND r.SURGERY_END_AT <= r.DISCHARGE_AT) 
THEN 1
ELSE 0
END) AS PERFORMED_FLAG,
MAX(
CASE
WHEN COALESCE(r.CATEGORY_CODE,
     c.CATEGORY_CODE) IN (957347,
     957348) 
THEN 1
ELSE 0
END) AS ELIGIBLE_FLAG,
MAX(
CASE
WHEN r.PRIMARY_FLAG = 98175
AND COALESCE(r.CATEGORY_CODE,
     c.CATEGORY_CODE) IN (957347,
     957348) 
THEN 1
ELSE 0
END) AS PRIMARY_ELIGIBLE_FLAG
FROM tmp.tmp_mahp_qctag_archive_16_surg_raw r
LEFT JOIN ods_win60.inp_surgical_plan p
ON p.hospital_soid = r.HOSPITAL_SOID_SRC
AND p.encounter_id = r.ENCOUNTER_ID
AND p.cli_order_item_id = r.ORDER_ITEM_ID
AND p.is_del = 0
AND p.lake_del_flag = 0
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_16_surg_cat c
ON c.ICD_NO = r.ICD_NO
GROUP BY
r.MAHP_ID,
r.ORDER_ITEM_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_16_surg_key
ON tmp.tmp_mahp_qctag_archive_00_16_surg (MAHP_ID,
     ORDER_ITEM_ID);
-- ----------------------------------------------------------------------------
-- 16.7 手术记录文书时点：按草药关联医嘱项的手术记录文书首次提交时点
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_16_surg_doc_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_16_surg_doc_raw
(
MAHP_ID varchar(64),
ORDER_ITEM_ID numeric,
SUBMIT_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_16_surg_doc_raw
(
MAHP_ID,
ORDER_ITEM_ID,
SUBMIT_AT
)
SELECT
m.MAHP_ID,
s.order_item_id AS ORDER_ITEM_ID,
COALESCE(e.first_emr_set_submit_at,
     e.emr_set_submit_at) AS SUBMIT_AT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_emr_surgery s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
INNER JOIN ods_win60.inpatient_emr_set e
ON e.inp_emr_set_id = s.inp_emr_set_id
AND e.hospital_soid = s.hospital_soid
AND e.encounter_id = s.encounter_id
LEFT JOIN ods_win60.emr_template_monitoring t
ON t.emr_mrt_monitor_id = e.inp_mrt_monitor_id
AND t.is_del = 0
AND t.lake_del_flag = 0
AND t.emr_mrt_monitor_no = 'SSJL003'
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND s.order_item_id IS NOT NULL
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND (e.inp_emr_status IS NULL 
OR e.inp_emr_status <> 960076)
AND COALESCE(e.first_emr_set_submit_at,
     e.emr_set_submit_at) IS NOT NULL
AND (
t.emr_mrt_monitor_id IS NOT NULL
OR COALESCE(e.inp_emr_set_title,
     e.inp_emr_set_list_title,
     '') LIKE '%手术记录%'
);
CREATE INDEX idx_tmp_mahp_qctag_archive_16_surg_doc_raw_key
ON tmp.tmp_mahp_qctag_archive_16_surg_doc_raw (MAHP_ID,
     ORDER_ITEM_ID);
-- ----------------------------------------------------------------------------
-- 16.8 手术台次及时性：首次提交（空回退提交）落在术后 0 至 24 小时内
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_16_surg_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_16_surg_doc
(
MAHP_ID varchar(64),
ORDER_ITEM_ID numeric,
TIMELY_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_16_surg_doc
(
MAHP_ID,
ORDER_ITEM_ID,
TIMELY_FLAG
)
SELECT
o.MAHP_ID,
o.ORDER_ITEM_ID,
MAX(
CASE
WHEN o.DISCHARGE_AT IS NOT NULL
AND o.OPERATION_END_AT IS NOT NULL
AND (o.SURGERY_START_AT IS NULL 
OR o.OPERATION_END_AT >= o.SURGERY_START_AT)
AND o.OPERATION_END_AT <= o.DISCHARGE_AT
AND doc.SUBMIT_AT >= o.OPERATION_END_AT
AND doc.SUBMIT_AT <= o.OPERATION_END_AT + INTERVAL '24 hours' 
THEN 1
ELSE 0
END) AS TIMELY_FLAG
FROM tmp.tmp_mahp_qctag_archive_00_16_surg o
INNER JOIN tmp.tmp_mahp_qctag_archive_16_surg_doc_raw doc
ON doc.MAHP_ID = o.MAHP_ID
AND doc.ORDER_ITEM_ID = o.ORDER_ITEM_ID
GROUP BY
o.MAHP_ID,
o.ORDER_ITEM_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_16_surg_doc_key
ON tmp.tmp_mahp_qctag_archive_16_surg_doc (MAHP_ID,
     ORDER_ITEM_ID);
-- ----------------------------------------------------------------------------
-- 16.9 住院级手术记录 24h 判定：全部实际手术/介入台次均达标，且含主手术入分母
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_16_surg_eval;
CREATE TABLE tmp.tmp_mahp_qctag_archive_16_surg_eval
(
MAHP_ID varchar(64),
REQUIRED_CNT bigint,
TIMELY_CNT bigint,
PRIMARY_ELIGIBLE_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_16_surg_eval
(
MAHP_ID,
REQUIRED_CNT,
TIMELY_CNT,
PRIMARY_ELIGIBLE_FLAG
)
SELECT
o.MAHP_ID,
COUNT(*) AS REQUIRED_CNT,
COUNT(
CASE 
WHEN d.TIMELY_FLAG = 1 
THEN 1 
END) AS TIMELY_CNT,
MAX(o.PRIMARY_ELIGIBLE_FLAG) AS PRIMARY_ELIGIBLE_FLAG
FROM tmp.tmp_mahp_qctag_archive_00_16_surg o
LEFT JOIN tmp.tmp_mahp_qctag_archive_16_surg_doc d
ON d.MAHP_ID = o.MAHP_ID
AND d.ORDER_ITEM_ID = o.ORDER_ITEM_ID
WHERE
o.ELIGIBLE_FLAG = 1
AND o.PERFORMED_FLAG = 1
GROUP BY
o.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_16_surg_eval_key
ON tmp.tmp_mahp_qctag_archive_16_surg_eval (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 16.10 入院类与出院类文书 24h 判定
--       入院记录取首次入病区 0 至 24 小时，出院与首页取不晚于出院后 24 小时
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_16_doc_eval;
CREATE TABLE tmp.tmp_mahp_qctag_archive_16_doc_eval
(
MAHP_ID varchar(64),
ADM_OK smallint,
DIS_OK smallint,
FP_OK smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_16_doc_eval
(
MAHP_ID,
ADM_OK,
DIS_OK,
FP_OK
)
SELECT
d.MAHP_ID,
MAX(
CASE
WHEN d.IS_ADM = 1
AND d.SUBMIT_AT IS NOT NULL
AND b.ADMIT_AT IS NOT NULL
AND d.SUBMIT_AT >= b.ADMIT_AT
AND d.SUBMIT_AT <= b.ADMIT_AT + INTERVAL '24 hours' 
THEN 1
ELSE 0
END) AS ADM_OK,
MAX(
CASE
WHEN d.IS_DIS = 1
AND d.SUBMIT_AT IS NOT NULL
AND b.DISCHARGE_AT IS NOT NULL
AND d.SUBMIT_AT <= b.DISCHARGE_AT + INTERVAL '24 hours'
AND (
(b.ADMIT_AT IS NOT NULL 
AND b.ADMIT_AT <= b.DISCHARGE_AT 
AND d.SUBMIT_AT >= b.ADMIT_AT)
OR (b.ADMIT_AT IS NULL 
AND d.SUBMIT_AT >= b.DISCHARGE_AT)
) 
THEN 1
ELSE 0
END) AS DIS_OK,
MAX(
CASE
WHEN d.IS_FP = 1
AND d.SUBMIT_AT IS NOT NULL
AND b.DISCHARGE_AT IS NOT NULL
AND d.SUBMIT_AT <= b.DISCHARGE_AT + INTERVAL '24 hours'
AND (
(b.ADMIT_AT IS NOT NULL 
AND b.ADMIT_AT <= b.DISCHARGE_AT 
AND d.SUBMIT_AT >= b.ADMIT_AT)
OR (b.ADMIT_AT IS NULL 
AND d.SUBMIT_AT >= b.DISCHARGE_AT)
) 
THEN 1
ELSE 0
END) AS FP_OK
FROM tmp.tmp_mahp_qctag_archive_16_doc_kind d
INNER JOIN tmp.tmp_mahp_qctag_archive_01_base b
ON d.MAHP_ID = b.MAHP_ID
GROUP BY
d.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_16_doc_eval_key
ON tmp.tmp_mahp_qctag_archive_16_doc_eval (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 16.11 输出表 16：病历时效标志
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_16_24h;
CREATE TABLE tmp.tmp_mahp_qctag_archive_16_24h
(
MAHP_ID varchar(64),
ADM24H_FLAG varchar(8),
SURG_OPR24H_FLAG varchar(8),
DIS24H_FLAG varchar(8),
FP24H_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_16_24h
(
MAHP_ID,
ADM24H_FLAG,
SURG_OPR24H_FLAG,
DIS24H_FLAG,
FP24H_FLAG
)
SELECT
m.MAHP_ID,
CASE 
WHEN e.ADM_OK = 1 
THEN '98175' 
ELSE '98176' 
END AS ADM24H_FLAG,
CASE
WHEN s.REQUIRED_CNT > 0
AND s.PRIMARY_ELIGIBLE_FLAG = 1
AND s.TIMELY_CNT = s.REQUIRED_CNT 
THEN '98175'
ELSE '98176'
END AS SURG_OPR24H_FLAG,
CASE 
WHEN e.DIS_OK = 1 
THEN '98175' 
ELSE '98176' 
END AS DIS24H_FLAG,
CASE 
WHEN e.FP_OK = 1 
THEN '98175' 
ELSE '98176' 
END AS FP24H_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_16_doc_eval e
ON m.MAHP_ID = e.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_16_surg_eval s
ON m.MAHP_ID = s.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_16_24h_key
ON tmp.tmp_mahp_qctag_archive_16_24h (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 17.1 查房与病程监控码字典（首程、日常病程、各级查房）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_17_mon;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_17_mon
(
MON_ID numeric,
MON_CAT smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_17_mon
(
MON_ID,
MON_CAT
)
SELECT
t.emr_mrt_monitor_id AS MON_ID,
CASE
WHEN t.emr_mrt_monitor_no = 'SCBC001' 
THEN 10
WHEN t.emr_mrt_monitor_no IN ('RCBC001',
     'ZYSCF01') 
THEN 1
WHEN t.emr_mrt_monitor_no IN ('ZZCF001',
     'ZZCFSC2') 
THEN 2
WHEN t.emr_mrt_monitor_no IN ('FZRCF01',
     'FZRCFS2') 
THEN 31
WHEN t.emr_mrt_monitor_no IN ('ZRCF001',
     'ZRCFSC2',
     'KZRCF01') 
THEN 32
WHEN t.emr_mrt_monitor_no IN ('SJCF001',
     'SJCFSC2',
     'SHZDCF6',
     'SQZDCF5') 
THEN 4
ELSE 0
END AS MON_CAT
FROM ods_win60.emr_template_monitoring t
WHERE
COALESCE(t.is_del,
     0) = 0
AND COALESCE(t.lake_del_flag,
     0) = 0
AND (
t.emr_mrt_monitor_no IN ('SCBC001',
     'RCBC001',
     'ZYSCF01',
     'ZZCF001',
     'ZZCFSC2',
     'FZRCF01',
     'FZRCFS2',
     'ZRCF001',
     'ZRCFSC2',
     'KZRCF01',
     'SJCF001',
     'SJCFSC2',
     'SHZDCF6',
     'SQZDCF5')
OR t.emr_mrt_monitor_name LIKE '%查房%'
);
CREATE INDEX idx_tmp_mahp_qctag_archive_17_mon_key
ON tmp.tmp_mahp_qctag_archive_00_17_mon (MON_ID);
-- ----------------------------------------------------------------------------
-- 17.2 候选文书：主临时表驱动，保留提交时点、业务完成时点与文种类别
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_17_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_17_doc
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
DOC_ID numeric,
RECORD_ID numeric,
DOC_CAT smallint,
SUBMIT_AT timestamp,
BIZ_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_17_doc
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
DOC_ID,
RECORD_ID,
DOC_CAT,
SUBMIT_AT,
BIZ_AT
)
SELECT
m.MAHP_ID,
s.encounter_id AS ENCOUNTER_ID,
s.hospital_soid AS HOSPITAL_SOID_SRC,
s.inp_emr_set_id AS DOC_ID,
s.inp_emr_record_id AS RECORD_ID,
CASE
WHEN g.MON_CAT = 10
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%首次病程%' 
THEN 10
WHEN g.MON_CAT = 2
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%主治%' 
THEN 20
WHEN g.MON_CAT = 31
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%副主任%' 
THEN 31
WHEN g.MON_CAT = 32
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%主任%' 
THEN 32
WHEN g.MON_CAT = 4
OR s.emr_document_concept_id = 399001369
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%查房%' 
THEN 40
WHEN COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%会诊%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%报告反馈%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%输血%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%抗菌药物%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%危急值%' 
THEN 19
WHEN g.MON_CAT = 1
OR s.emr_document_concept_id = 399001367 
THEN 11
ELSE 0
END AS DOC_CAT,
COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS SUBMIT_AT,
COALESCE(s.emr_set_author_at,
     s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS BIZ_AT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_emr_set s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_17_mon g
ON g.MON_ID = s.inp_mrt_monitor_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND (
g.MON_ID IS NOT NULL
OR s.emr_document_concept_id IN (399001365,
     399001367,
     399001369)
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%查房%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%首次病程%'
);
CREATE INDEX idx_tmp_mahp_qctag_archive_17_doc_key
ON tmp.tmp_mahp_qctag_archive_17_doc (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 17.3 当前版本正文候选：按文书记录取最新内容版本
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_17_body_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_17_body_cand
(
MAHP_ID varchar(64),
DOC_ID numeric,
RECORD_ID numeric,
HAS_BODY smallint,
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_17_body_cand
(
MAHP_ID,
DOC_ID,
RECORD_ID,
HAS_BODY,
RN
)
SELECT
d.MAHP_ID,
d.DOC_ID,
d.RECORD_ID,
CASE
WHEN c.inp_emr_content_plain_text IS NOT NULL
AND CHAR_LENGTH(c.inp_emr_content_plain_text) > 0 
THEN 1
ELSE 0
END AS HAS_BODY,
ROW_NUMBER() OVER (
PARTITION BY d.MAHP_ID,
     d.DOC_ID,
     d.RECORD_ID
ORDER BY c.modified_at DESC NULLS LAST,
     c.inp_emr_content_id DESC
) AS RN
FROM tmp.tmp_mahp_qctag_archive_17_doc d
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = d.HOSPITAL_SOID_SRC
AND c.encounter_id = d.ENCOUNTER_ID
AND c.inp_emr_set_id = d.DOC_ID
AND c.inp_emr_record_id = d.RECORD_ID
WHERE
COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_17_body_cand_key
ON tmp.tmp_mahp_qctag_archive_00_17_body_cand (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 17.4 当前版本正文非空标志
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_17_body;
CREATE TABLE tmp.tmp_mahp_qctag_archive_17_body
(
MAHP_ID varchar(64),
DOC_ID numeric,
RECORD_ID numeric,
HAS_BODY smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_17_body
(
MAHP_ID,
DOC_ID,
RECORD_ID,
HAS_BODY
)
SELECT
c.MAHP_ID,
c.DOC_ID,
c.RECORD_ID,
c.HAS_BODY
FROM tmp.tmp_mahp_qctag_archive_00_17_body_cand c
WHERE
c.RN = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_17_body_key
ON tmp.tmp_mahp_qctag_archive_17_body (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 17.5 医师职级字典：employee_info 兜底（值域 97324 兼容 value_id 与 concept_id）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_17_emp;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_17_emp
(
EMPLOYEE_ID numeric,
EXPERTISE_CODE numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_17_emp
(
EMPLOYEE_ID,
EXPERTISE_CODE
)
SELECT
e.employee_id AS EMPLOYEE_ID,
e.expertise_code AS EXPERTISE_CODE
FROM ods_win60.employee_info e
WHERE
COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_17_emp_key
ON tmp.tmp_mahp_qctag_archive_00_17_emp (EMPLOYEE_ID);
-- ----------------------------------------------------------------------------
-- 17.6 医生电子签签署记录及签署职级
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_17_esign;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_17_esign
(
MAHP_ID varchar(64),
DOC_ID numeric,
SIGN_GRADE smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_17_esign
(
MAHP_ID,
DOC_ID,
SIGN_GRADE
)
SELECT
d.MAHP_ID,
d.DOC_ID,
CASE
WHEN COALESCE(x.expertise_code,
     e.EXPERTISE_CODE) IN (101739,
     399470998) 
THEN 32
WHEN COALESCE(x.expertise_code,
     e.EXPERTISE_CODE) IN (101740,
     399470999) 
THEN 31
WHEN COALESCE(x.expertise_code,
     e.EXPERTISE_CODE) IN (101741,
     399471000) 
THEN 20
WHEN COALESCE(x.expertise_code,
     e.EXPERTISE_CODE) IN (101742,
     101743,
     399471001) 
THEN 10
ELSE 0
END AS SIGN_GRADE
FROM tmp.tmp_mahp_qctag_archive_17_doc d
INNER JOIN ods_win60.inp_emr_set_esign x
ON x.hospital_soid = d.HOSPITAL_SOID_SRC
AND x.encounter_id = d.ENCOUNTER_ID
AND x.inp_emr_set_id = d.DOC_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_17_emp e
ON e.EMPLOYEE_ID = x.es_doctor_id
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0
AND x.es_doctor_id IS NOT NULL
AND x.signed_at IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_17_esign_key
ON tmp.tmp_mahp_qctag_archive_00_17_esign (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 17.7 CA 签署候选：每个签署人取当前版本最新成功动作
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_17_ca_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_17_ca_cand
(
MAHP_ID varchar(64),
DOC_ID numeric,
SIGN_GRADE smallint,
SIGNED_AT timestamp,
CA_ACTION_CODE numeric,
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_17_ca_cand
(
MAHP_ID,
DOC_ID,
SIGN_GRADE,
SIGNED_AT,
CA_ACTION_CODE,
RN
)
SELECT
d.MAHP_ID,
d.DOC_ID,
CASE
WHEN COALESCE(x.expertise_concept_id,
     e.EXPERTISE_CODE) IN (101739,
     399470998) 
THEN 32
WHEN COALESCE(x.expertise_concept_id,
     e.EXPERTISE_CODE) IN (101740,
     399470999) 
THEN 31
WHEN COALESCE(x.expertise_concept_id,
     e.EXPERTISE_CODE) IN (101741,
     399471000) 
THEN 20
WHEN COALESCE(x.expertise_concept_id,
     e.EXPERTISE_CODE) IN (101742,
     101743,
     399471001) 
THEN 10
ELSE 0
END AS SIGN_GRADE,
x.signed_at AS SIGNED_AT,
x.ca_action_code AS CA_ACTION_CODE,
ROW_NUMBER() OVER (
PARTITION BY d.MAHP_ID,
     d.DOC_ID,
     d.RECORD_ID,
     x.submit_by
ORDER BY COALESCE(x.signed_at,
     x.modified_at,
     x.created_at) DESC NULLS LAST,
     x.inp_emr_ca_signature_record_id DESC
) AS RN
FROM tmp.tmp_mahp_qctag_archive_17_doc d
INNER JOIN ods_win60.inp_emr_ca_signature_record x
ON x.hospital_soid = d.HOSPITAL_SOID_SRC
AND x.encounter_id = d.ENCOUNTER_ID
AND x.inp_emr_set_id = d.DOC_ID
AND x.inp_emr_record_id = d.RECORD_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_17_emp e
ON e.EMPLOYEE_ID = x.submit_by
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0
AND x.ca_success_flag IN (1,
     98175)
AND x.submit_by IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_17_ca_cand_key
ON tmp.tmp_mahp_qctag_archive_00_17_ca_cand (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 17.8 CA 有效签署：保留最新有效动作且动作属签署/签名/加签/审签通过
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_17_ca;
CREATE TABLE tmp.tmp_mahp_qctag_archive_17_ca
(
MAHP_ID varchar(64),
DOC_ID numeric,
SIGN_GRADE smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_17_ca
(
MAHP_ID,
DOC_ID,
SIGN_GRADE
)
SELECT
c.MAHP_ID,
c.DOC_ID,
c.SIGN_GRADE
FROM tmp.tmp_mahp_qctag_archive_00_17_ca_cand c
WHERE
c.RN = 1
AND c.SIGNED_AT IS NOT NULL
AND c.CA_ACTION_CODE IN (399542633,
     399631105,
     399631408,
     399542637);
CREATE INDEX idx_tmp_mahp_qctag_archive_17_ca_key
ON tmp.tmp_mahp_qctag_archive_17_ca (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 17.9 双源签署合并：同住院同文书的有效签署人数与最高签署职级
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_17_sign_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_17_sign_raw
(
MAHP_ID varchar(64),
DOC_ID numeric,
SIGN_GRADE smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_17_sign_raw
(
MAHP_ID,
DOC_ID,
SIGN_GRADE
)
SELECT
s.MAHP_ID,
s.DOC_ID,
s.SIGN_GRADE
FROM tmp.tmp_mahp_qctag_archive_00_17_esign s
UNION ALL
SELECT
c.MAHP_ID,
c.DOC_ID,
c.SIGN_GRADE
FROM tmp.tmp_mahp_qctag_archive_17_ca c;
CREATE INDEX idx_tmp_mahp_qctag_archive_17_sign_raw_key
ON tmp.tmp_mahp_qctag_archive_17_sign_raw (MAHP_ID,
     DOC_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_17_sign;
CREATE TABLE tmp.tmp_mahp_qctag_archive_17_sign
(
MAHP_ID varchar(64),
DOC_ID numeric,
HAS_SIGN smallint,
MAX_SIGN_GRADE smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_17_sign
(
MAHP_ID,
DOC_ID,
HAS_SIGN,
MAX_SIGN_GRADE
)
SELECT
s.MAHP_ID,
s.DOC_ID,
1 AS HAS_SIGN,
MAX(s.SIGN_GRADE) AS MAX_SIGN_GRADE
FROM tmp.tmp_mahp_qctag_archive_17_sign_raw s
GROUP BY
s.MAHP_ID,
s.DOC_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_17_sign_key
ON tmp.tmp_mahp_qctag_archive_17_sign (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 17.10 住院级查房完整判定（首程或洁净日常已提交且有正文与有效签署，
--        住院满 48 小时须首次上级查房 48 小时内主治及以上实签，
--        住院满 72 小时须主任或副主任或泛上级查房由副高及以上实签）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_17_eval;
CREATE TABLE tmp.tmp_mahp_qctag_archive_17_eval
(
MAHP_ID varchar(64),
WR_COMP_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_17_eval
(
MAHP_ID,
WR_COMP_FLAG
)
SELECT
h.MAHP_ID,
CASE
WHEN h.ADMIT_AT IS NOT NULL
AND h.DISCHARGE_AT IS NOT NULL
AND h.DISCHARGE_AT >= h.ADMIT_AT
AND MAX(
CASE
WHEN d.DOC_CAT IN (10,
     11)
AND COALESCE(b.HAS_BODY,
     0) = 1
AND d.SUBMIT_AT IS NOT NULL
AND COALESCE(g.HAS_SIGN,
     0) = 1 
THEN 1
ELSE 0
END) = 1
AND (
COALESCE(
h.LOS_HOURS,
CAST(EXTRACT(EPOCH 
FROM (h.DISCHARGE_AT - h.ADMIT_AT)) / 3600.0 AS NUMERIC)
) < 48
OR MIN(
CASE
WHEN d.DOC_CAT IN (20,
     31,
     32,
     40)
AND COALESCE(b.HAS_BODY,
     0) = 1
AND d.SUBMIT_AT IS NOT NULL
AND COALESCE(g.MAX_SIGN_GRADE,
     0) >= 20 
THEN d.BIZ_AT
END) <= h.ADMIT_AT + INTERVAL '48 hours'
)
AND (
COALESCE(
h.LOS_HOURS,
CAST(EXTRACT(EPOCH 
FROM (h.DISCHARGE_AT - h.ADMIT_AT)) / 3600.0 AS NUMERIC)
) < 72
OR MAX(
CASE
WHEN d.DOC_CAT IN (31,
     32,
     40)
AND COALESCE(b.HAS_BODY,
     0) = 1
AND d.SUBMIT_AT IS NOT NULL
AND COALESCE(g.MAX_SIGN_GRADE,
     0) >= 31 
THEN 1
ELSE 0
END) = 1
) 
THEN 1
ELSE 0
END AS WR_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_01_base h
LEFT JOIN tmp.tmp_mahp_qctag_archive_17_doc d
ON d.MAHP_ID = h.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_17_body b
ON b.MAHP_ID = d.MAHP_ID
AND b.DOC_ID = d.DOC_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_17_sign g
ON g.MAHP_ID = d.MAHP_ID
AND g.DOC_ID = d.DOC_ID
GROUP BY
h.MAHP_ID,
h.ADMIT_AT,
h.DISCHARGE_AT,
h.LOS_HOURS;
CREATE INDEX idx_tmp_mahp_qctag_archive_17_eval_key
ON tmp.tmp_mahp_qctag_archive_17_eval (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 17.11 输出表 17：医师查房记录完整标志
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_17_wr;
CREATE TABLE tmp.tmp_mahp_qctag_archive_17_wr
(
MAHP_ID varchar(64),
WR_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_17_wr
(
MAHP_ID,
WR_COMP_FLAG
)
SELECT
m.MAHP_ID,
CASE 
WHEN e.WR_COMP_FLAG = 1 
THEN '98175' 
ELSE '98176' 
END AS WR_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_17_eval e
ON m.MAHP_ID = e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_17_wr_key
ON tmp.tmp_mahp_qctag_archive_17_wr (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 18.1 病程类文书：主临时表驱动，按文书概念识别入院记录/首程/日常病程/上级查房
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_doc
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
DOC_ID numeric,
RECORD_ID numeric,
DOC_KIND varchar(8),
SUBMIT_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_doc
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
DOC_ID,
RECORD_ID,
DOC_KIND,
SUBMIT_AT
)
SELECT
m.MAHP_ID,
s.encounter_id AS ENCOUNTER_ID,
s.hospital_soid AS HOSPITAL_SOID_SRC,
s.inp_emr_set_id AS DOC_ID,
s.inp_emr_record_id AS RECORD_ID,
CASE
WHEN s.emr_document_concept_id = 399001359 
THEN 'ADMIT'
WHEN s.emr_document_concept_id = 399001365 
THEN 'FIRST'
WHEN s.emr_document_concept_id = 399001367 
THEN 'PROGRESS'
WHEN s.emr_document_concept_id = 399001369 
THEN 'ROUND'
ELSE 'OTHER'
END AS DOC_KIND,
COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS SUBMIT_AT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_emr_set s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND s.emr_document_concept_id IN (399001359,
     399001365,
     399001367,
     399001369)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_doc_key
ON tmp.tmp_mahp_qctag_archive_18_doc (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 18.2 文书序号：各类型首次文书序号与同住院病程份数
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_doc_rn;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_doc_rn
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
DOC_ID numeric,
RECORD_ID numeric,
DOC_KIND varchar(8),
SUBMIT_AT timestamp,
FIRST_RN bigint,
NOTE_CNT bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_doc_rn
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
DOC_ID,
RECORD_ID,
DOC_KIND,
SUBMIT_AT,
FIRST_RN,
NOTE_CNT
)
SELECT
d.MAHP_ID,
d.ENCOUNTER_ID,
d.HOSPITAL_SOID_SRC,
d.DOC_ID,
d.RECORD_ID,
d.DOC_KIND,
d.SUBMIT_AT,
ROW_NUMBER() OVER (
PARTITION BY d.MAHP_ID,
     d.DOC_KIND
ORDER BY d.SUBMIT_AT ASC,
     d.DOC_ID ASC
) AS FIRST_RN,
COUNT(
CASE 
WHEN d.DOC_KIND IN ('FIRST',
     'PROGRESS',
     'ROUND') 
THEN 1 
END) OVER (
PARTITION BY d.MAHP_ID
) AS NOTE_CNT
FROM tmp.tmp_mahp_qctag_archive_18_doc d;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_doc_rn_key
ON tmp.tmp_mahp_qctag_archive_18_doc_rn (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 18.3 当前版本正文候选：按文书取最新非空正文版本
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_18_cur_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_18_cur_cand
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
DOC_ID numeric,
RECORD_ID numeric,
DOC_KIND varchar(8),
FIRST_RN bigint,
NOTE_CNT bigint,
CONTENT_ID numeric,
RAW_LEN integer,
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_18_cur_cand
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
DOC_ID,
RECORD_ID,
DOC_KIND,
FIRST_RN,
NOTE_CNT,
CONTENT_ID,
RAW_LEN,
RN
)
SELECT
d.MAHP_ID,
d.ENCOUNTER_ID,
d.HOSPITAL_SOID_SRC,
d.DOC_ID,
d.RECORD_ID,
d.DOC_KIND,
d.FIRST_RN,
d.NOTE_CNT,
c.inp_emr_content_id AS CONTENT_ID,
CHAR_LENGTH(c.inp_emr_content_plain_text) AS RAW_LEN,
ROW_NUMBER() OVER (
PARTITION BY d.MAHP_ID,
     d.DOC_ID
ORDER BY c.modified_at DESC NULLS LAST,
     c.inp_emr_content_id DESC
) AS RN
FROM tmp.tmp_mahp_qctag_archive_18_doc_rn d
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = d.HOSPITAL_SOID_SRC
AND c.encounter_id = d.ENCOUNTER_ID
AND c.inp_emr_set_id = d.DOC_ID
AND c.inp_emr_record_id = d.RECORD_ID
WHERE
COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND c.inp_emr_content_plain_text IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_cur_cand_key
ON tmp.tmp_mahp_qctag_archive_00_18_cur_cand (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 18.4 当前版本正文主键与长度
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_cur;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_cur
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
DOC_ID numeric,
RECORD_ID numeric,
DOC_KIND varchar(8),
FIRST_RN bigint,
NOTE_CNT bigint,
CONTENT_ID numeric,
RAW_LEN integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_cur
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
DOC_ID,
RECORD_ID,
DOC_KIND,
FIRST_RN,
NOTE_CNT,
CONTENT_ID,
RAW_LEN
)
SELECT
c.MAHP_ID,
c.ENCOUNTER_ID,
c.HOSPITAL_SOID_SRC,
c.DOC_ID,
c.RECORD_ID,
c.DOC_KIND,
c.FIRST_RN,
c.NOTE_CNT,
c.CONTENT_ID,
c.RAW_LEN
FROM tmp.tmp_mahp_qctag_archive_00_18_cur_cand c
WHERE
c.RN = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_cur_key
ON tmp.tmp_mahp_qctag_archive_18_cur (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 18.5 病程全文归一：去除排版空白（含全角空格），取首/中/尾各 1000 字
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_18_note_norm;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_18_note_norm
(
MAHP_ID varchar(64),
DOC_ID numeric,
DOC_KIND varchar(8),
FIRST_RN bigint,
NOTE_CNT bigint,
RAW_LEN integer,
HEAD_NORM text,
MID_NORM text,
TAIL_NORM text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_18_note_norm
(
MAHP_ID,
DOC_ID,
DOC_KIND,
FIRST_RN,
NOTE_CNT,
RAW_LEN,
HEAD_NORM,
MID_NORM,
TAIL_NORM
)
SELECT
c.MAHP_ID,
c.DOC_ID,
c.DOC_KIND,
c.FIRST_RN,
c.NOTE_CNT,
c.RAW_LEN,
TRANSLATE(SUBSTRING(t.inp_emr_content_plain_text 
FROM 1 FOR 1000),
     'x ' || CHR(9) || CHR(10) || CHR(13) || '　',
     'x') AS HEAD_NORM,
CASE
WHEN c.RAW_LEN > 2000
THEN TRANSLATE(SUBSTRING(t.inp_emr_content_plain_text 
FROM CAST(FLOOR((c.RAW_LEN - 1000) / 2.0) AS INTEGER) + 1 FOR 1000),
     'x ' || CHR(9) || CHR(10) || CHR(13) || '　',
     'x')
ELSE ''
END AS MID_NORM,
CASE
WHEN c.RAW_LEN > 1000
THEN TRANSLATE(SUBSTRING(t.inp_emr_content_plain_text 
FROM c.RAW_LEN - 999 FOR 1000),
     'x ' || CHR(9) || CHR(10) || CHR(13) || '　',
     'x')
ELSE ''
END AS TAIL_NORM
FROM tmp.tmp_mahp_qctag_archive_18_cur c
INNER JOIN ods_win60.inpatient_emr_content t
ON t.inp_emr_content_id = c.CONTENT_ID
AND t.hospital_soid = c.HOSPITAL_SOID_SRC
WHERE
COALESCE(t.is_del,
     0) = 0
AND COALESCE(t.lake_del_flag,
     0) = 0
AND c.DOC_KIND IN ('FIRST',
     'PROGRESS',
     'ROUND')
AND c.RAW_LEN > 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_note_norm_key
ON tmp.tmp_mahp_qctag_archive_00_18_note_norm (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 18.6 去除首尾 24 字日期时间戳（兼容场景 2 与场景 4 的精简比较）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_note_nodt;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_note_nodt
(
MAHP_ID varchar(64),
DOC_ID numeric,
DOC_KIND varchar(8),
FIRST_RN bigint,
NOTE_CNT bigint,
RAW_LEN integer,
HEAD_NORM text,
MID_NORM text,
TAIL_NORM text,
NODT_HEAD text,
NODT_TAIL text
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_note_nodt
(
MAHP_ID,
DOC_ID,
DOC_KIND,
FIRST_RN,
NOTE_CNT,
RAW_LEN,
HEAD_NORM,
MID_NORM,
TAIL_NORM,
NODT_HEAD,
NODT_TAIL
)
SELECT
n.MAHP_ID,
n.DOC_ID,
n.DOC_KIND,
n.FIRST_RN,
n.NOTE_CNT,
n.RAW_LEN,
n.HEAD_NORM,
n.MID_NORM,
n.TAIL_NORM,
TRANSLATE(SUBSTRING(n.HEAD_NORM 
FROM 1 FOR 24),
     'x0123456789-/.:：年月日时分秒',
     'x') || SUBSTRING(n.HEAD_NORM 
FROM 25) AS NODT_HEAD,
CASE
WHEN LENGTH(n.TAIL_NORM) > 24
THEN SUBSTRING(n.TAIL_NORM 
FROM 1 FOR LENGTH(n.TAIL_NORM) - 24) || TRANSLATE(RIGHT(n.TAIL_NORM,
     24),
     'x0123456789-/.:：年月日时分秒',
     'x')
ELSE TRANSLATE(n.TAIL_NORM,
     'x0123456789-/.:：年月日时分秒',
     'x')
END AS NODT_TAIL
FROM tmp.tmp_mahp_qctag_archive_00_18_note_norm n;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_note_nodt_key
ON tmp.tmp_mahp_qctag_archive_18_note_nodt (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 18.7 病程特征哈希：首/中/尾三段与去时间戳三段，正文有效长度用于去噪门限
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_note_feat;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_note_feat
(
MAHP_ID varchar(64),
DOC_ID numeric,
DOC_KIND varchar(8),
FIRST_RN bigint,
NOTE_CNT bigint,
RAW_LEN integer,
HEAD_HASH varchar(64),
MID_HASH varchar(64),
TAIL_HASH varchar(64),
NODT_H_HASH varchar(64),
NODT_M_HASH varchar(64),
NODT_T_HASH varchar(64),
NODT_LEN integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_note_feat
(
MAHP_ID,
DOC_ID,
DOC_KIND,
FIRST_RN,
NOTE_CNT,
RAW_LEN,
HEAD_HASH,
MID_HASH,
TAIL_HASH,
NODT_H_HASH,
NODT_M_HASH,
NODT_T_HASH,
NODT_LEN
)
SELECT
n.MAHP_ID,
n.DOC_ID,
n.DOC_KIND,
n.FIRST_RN,
n.NOTE_CNT,
n.RAW_LEN,
COALESCE(MD5(NULLIF(n.HEAD_NORM,
     '')),
     'EMPTY') AS HEAD_HASH,
COALESCE(MD5(NULLIF(n.MID_NORM,
     '')),
     'EMPTY') AS MID_HASH,
COALESCE(MD5(NULLIF(n.TAIL_NORM,
     '')),
     'EMPTY') AS TAIL_HASH,
COALESCE(MD5(NULLIF(n.NODT_HEAD,
     '')),
     'EMPTY') AS NODT_H_HASH,
COALESCE(MD5(NULLIF(n.MID_NORM,
     '')),
     'EMPTY') AS NODT_M_HASH,
COALESCE(MD5(NULLIF(n.NODT_TAIL,
     '')),
     'EMPTY') AS NODT_T_HASH,
LENGTH(n.NODT_HEAD) AS NODT_LEN
FROM tmp.tmp_mahp_qctag_archive_18_note_nodt n;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_note_feat_key
ON tmp.tmp_mahp_qctag_archive_18_note_feat (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 18.8 目标段落提取：现病史/病例特点/拟诊分析/拟诊讨论，取首次入院记录与首次病程
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_18_sec_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_18_sec_raw
(
MAHP_ID varchar(64),
DOC_ID numeric,
DOC_KIND varchar(8),
SEC_ROLE varchar(16),
RAW_LEN integer,
HEAD_HASH varchar(64),
MID_HASH varchar(64),
TAIL_HASH varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_18_sec_raw
(
MAHP_ID,
DOC_ID,
DOC_KIND,
SEC_ROLE,
RAW_LEN,
HEAD_HASH,
MID_HASH,
TAIL_HASH
)
SELECT
c.MAHP_ID,
c.DOC_ID,
c.DOC_KIND,
CASE
WHEN z.inp_emr_section_concept_id = 390000202
OR (z.inp_emr_section_concept_id IS NULL 
AND LEFT(CAST(z.inp_emr_section_win_id AS VARCHAR),
     9) = '390000202') 
THEN 'HPI'
WHEN z.inp_emr_section_concept_id = 399301136
OR (z.inp_emr_section_concept_id IS NULL 
AND LEFT(CAST(z.inp_emr_section_win_id AS VARCHAR),
     9) = '399301136') 
THEN 'FEATURES'
WHEN z.inp_emr_section_concept_id = 399317396
OR (z.inp_emr_section_concept_id IS NULL 
AND LEFT(CAST(z.inp_emr_section_win_id AS VARCHAR),
     9) = '399317396') 
THEN 'DISC_396'
WHEN z.inp_emr_section_concept_id = 399760416
OR (z.inp_emr_section_concept_id IS NULL 
AND LEFT(CAST(z.inp_emr_section_win_id AS VARCHAR),
     9) = '399760416') 
THEN 'DISC_416'
ELSE 'OTHER'
END AS SEC_ROLE,
CHAR_LENGTH(z.inp_emr_section_plain_text) AS RAW_LEN,
COALESCE(MD5(NULLIF(TRANSLATE(SUBSTRING(z.inp_emr_section_plain_text 
FROM 1 FOR 1000),
     'x ' || CHR(9) || CHR(10) || CHR(13) || '　',
     'x'),
     '')),
     'EMPTY') AS HEAD_HASH,
COALESCE(MD5(NULLIF(
CASE
WHEN CHAR_LENGTH(z.inp_emr_section_plain_text) > 2000
THEN TRANSLATE(SUBSTRING(z.inp_emr_section_plain_text 
FROM CAST(FLOOR((CHAR_LENGTH(z.inp_emr_section_plain_text) - 1000) / 2.0) AS INTEGER) + 1 FOR 1000),
     'x ' || CHR(9) || CHR(10) || CHR(13) || '　',
     'x')
ELSE ''
END,
     '')),
     'EMPTY') AS MID_HASH,
COALESCE(MD5(NULLIF(
CASE
WHEN CHAR_LENGTH(z.inp_emr_section_plain_text) > 1000
THEN TRANSLATE(SUBSTRING(z.inp_emr_section_plain_text 
FROM CHAR_LENGTH(z.inp_emr_section_plain_text) - 999 FOR 1000),
     'x ' || CHR(9) || CHR(10) || CHR(13) || '　',
     'x')
ELSE ''
END,
     '')),
     'EMPTY') AS TAIL_HASH
FROM tmp.tmp_mahp_qctag_archive_18_cur c
INNER JOIN ods_win60.inpatient_emr_section z
ON z.inp_emr_content_id = c.CONTENT_ID
AND z.inp_emr_set_id = c.DOC_ID
AND z.encounter_id = c.ENCOUNTER_ID
AND z.hospital_soid = c.HOSPITAL_SOID_SRC
WHERE
COALESCE(z.is_del,
     0) = 0
AND COALESCE(z.lake_del_flag,
     0) = 0
AND c.DOC_KIND IN ('ADMIT',
     'FIRST')
AND c.FIRST_RN = 1
AND z.inp_emr_section_plain_text IS NOT NULL
AND CHAR_LENGTH(z.inp_emr_section_plain_text) > 0
AND (
z.inp_emr_section_concept_id IN (390000202,
     399301136,
     399317396,
     399760416)
OR (
z.inp_emr_section_concept_id IS NULL
AND LEFT(CAST(z.inp_emr_section_win_id AS VARCHAR),
     9) IN ('390000202',
     '399301136',
     '399317396',
     '399760416')
)
);
CREATE INDEX idx_tmp_mahp_qctag_archive_18_sec_raw_key
ON tmp.tmp_mahp_qctag_archive_00_18_sec_raw (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 18.9 段落唯一性计数：同文书同角色出现多段则不采信，避免歧义
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_sec_cnt;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_sec_cnt
(
MAHP_ID varchar(64),
DOC_ID numeric,
DOC_KIND varchar(8),
SEC_ROLE varchar(16),
RAW_LEN integer,
HEAD_HASH varchar(64),
MID_HASH varchar(64),
TAIL_HASH varchar(64),
CNT bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_sec_cnt
(
MAHP_ID,
DOC_ID,
DOC_KIND,
SEC_ROLE,
RAW_LEN,
HEAD_HASH,
MID_HASH,
TAIL_HASH,
CNT
)
SELECT
s.MAHP_ID,
s.DOC_ID,
s.DOC_KIND,
s.SEC_ROLE,
s.RAW_LEN,
s.HEAD_HASH,
s.MID_HASH,
s.TAIL_HASH,
COUNT(*) OVER (
PARTITION BY s.MAHP_ID,
     s.DOC_ID,
     s.SEC_ROLE
) AS CNT
FROM tmp.tmp_mahp_qctag_archive_00_18_sec_raw s;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_sec_cnt_key
ON tmp.tmp_mahp_qctag_archive_18_sec_cnt (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 18.10 唯一有效段落
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_sec;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_sec
(
MAHP_ID varchar(64),
DOC_ID numeric,
DOC_KIND varchar(8),
SEC_ROLE varchar(16),
RAW_LEN integer,
HEAD_HASH varchar(64),
MID_HASH varchar(64),
TAIL_HASH varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_sec
(
MAHP_ID,
DOC_ID,
DOC_KIND,
SEC_ROLE,
RAW_LEN,
HEAD_HASH,
MID_HASH,
TAIL_HASH
)
SELECT
s.MAHP_ID,
s.DOC_ID,
s.DOC_KIND,
s.SEC_ROLE,
s.RAW_LEN,
s.HEAD_HASH,
s.MID_HASH,
s.TAIL_HASH
FROM tmp.tmp_mahp_qctag_archive_18_sec_cnt s
WHERE
s.CNT = 1
AND s.SEC_ROLE <> 'OTHER';
CREATE INDEX idx_tmp_mahp_qctag_archive_18_sec_key
ON tmp.tmp_mahp_qctag_archive_18_sec (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 18.11 场景 1：首次病程病例特点等于首次入院记录现病史
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_s1;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_s1
(
MAHP_ID varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_s1
(
MAHP_ID
)
SELECT DISTINCT
x.MAHP_ID
FROM tmp.tmp_mahp_qctag_archive_18_sec x
INNER JOIN tmp.tmp_mahp_qctag_archive_18_sec y
ON y.MAHP_ID = x.MAHP_ID
AND y.DOC_KIND = 'ADMIT'
AND y.SEC_ROLE = 'HPI'
WHERE
x.DOC_KIND = 'FIRST'
AND x.SEC_ROLE = 'FEATURES'
AND x.HEAD_HASH = y.HEAD_HASH
AND x.MID_HASH = y.MID_HASH
AND x.TAIL_HASH = y.TAIL_HASH
AND ABS(x.RAW_LEN - y.RAW_LEN) <= 200;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_s1_key
ON tmp.tmp_mahp_qctag_archive_18_s1 (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 18.12 场景 2：首次上级查房全文等于首次病程全文
--        含去首尾 24 字日期时间戳且有效正文不少于 20 字的分支
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_s2;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_s2
(
MAHP_ID varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_s2
(
MAHP_ID
)
SELECT DISTINCT
x.MAHP_ID
FROM tmp.tmp_mahp_qctag_archive_18_note_feat x
INNER JOIN tmp.tmp_mahp_qctag_archive_18_note_feat y
ON y.MAHP_ID = x.MAHP_ID
AND y.DOC_KIND = 'ROUND'
AND y.FIRST_RN = 1
WHERE
x.DOC_KIND = 'FIRST'
AND x.FIRST_RN = 1
AND (
(
x.HEAD_HASH = y.HEAD_HASH
AND x.MID_HASH = y.MID_HASH
AND x.TAIL_HASH = y.TAIL_HASH
)
OR (
x.NODT_H_HASH = y.NODT_H_HASH
AND x.NODT_M_HASH = y.NODT_M_HASH
AND x.NODT_T_HASH = y.NODT_T_HASH
AND x.NODT_LEN >= 20
AND y.NODT_LEN >= 20
)
);
CREATE INDEX idx_tmp_mahp_qctag_archive_18_s2_key
ON tmp.tmp_mahp_qctag_archive_18_s2 (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 18.13 场景 3：首次病程拟诊分析或拟诊讨论等于病例特点
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_s3;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_s3
(
MAHP_ID varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_s3
(
MAHP_ID
)
SELECT DISTINCT
x.MAHP_ID
FROM tmp.tmp_mahp_qctag_archive_18_sec x
INNER JOIN tmp.tmp_mahp_qctag_archive_18_sec y
ON y.MAHP_ID = x.MAHP_ID
AND y.DOC_ID = x.DOC_ID
AND y.SEC_ROLE = 'FEATURES'
WHERE
x.DOC_KIND = 'FIRST'
AND x.SEC_ROLE IN ('DISC_396',
     'DISC_416')
AND x.HEAD_HASH = y.HEAD_HASH
AND x.MID_HASH = y.MID_HASH
AND x.TAIL_HASH = y.TAIL_HASH;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_s3_key
ON tmp.tmp_mahp_qctag_archive_18_s3 (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 18.14 场景 4：同住院两份及以上不同病程（首程/日常/查房）全文相同
--        含去首尾 24 字日期时间戳且有效正文不少于 20 字的分支
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_s4;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_s4
(
MAHP_ID varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_s4
(
MAHP_ID
)
SELECT
f.MAHP_ID
FROM tmp.tmp_mahp_qctag_archive_18_note_feat f
WHERE
f.DOC_KIND IN ('FIRST',
     'PROGRESS',
     'ROUND')
AND f.NOTE_CNT >= 2
GROUP BY
f.MAHP_ID,
f.HEAD_HASH,
f.MID_HASH,
f.TAIL_HASH
HAVING
COUNT(DISTINCT f.DOC_ID) > 1
UNION
SELECT
g.MAHP_ID
FROM tmp.tmp_mahp_qctag_archive_18_note_feat g
WHERE
g.DOC_KIND IN ('FIRST',
     'PROGRESS',
     'ROUND')
AND g.NOTE_CNT >= 2
AND g.NODT_LEN >= 20
GROUP BY
g.MAHP_ID,
g.NODT_H_HASH,
g.NODT_M_HASH,
g.NODT_T_HASH
HAVING
COUNT(DISTINCT g.DOC_ID) > 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_s4_key
ON tmp.tmp_mahp_qctag_archive_18_s4 (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 18.14A 场景 5 前置：同住院唯一有效业务出院主要诊断完整 ICD
--         口径：diagnosis_type_code=256917 出院诊断，主要诊断 98451（或为空时 138537）
--         排除 diagnosis_status=152551 输入错误，按住院归集唯一 ICD
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_18_enc_diag;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_18_enc_diag
(
MAHP_ID varchar(64),
ENC_ICD varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_18_enc_diag
(
MAHP_ID,
ENC_ICD
)
SELECT
m.MAHP_ID,
MIN(NULLIF(UPPER(TRIM(CAST(d.diagnosis_no AS VARCHAR))),
     '')) AS ENC_ICD
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON m.MAHP_ID_SRC = d.encounter_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND d.diagnosis_type_code = 256917
AND (
d.diagnosis_pri_sec_code = 98451
OR (
d.diagnosis_pri_sec_code IS NULL
AND d.diagnosis_type_code = 138537
)
)
AND (d.diagnosis_status IS NULL 
OR d.diagnosis_status <> 152551)
GROUP BY
m.MAHP_ID
HAVING
COUNT(DISTINCT NULLIF(UPPER(TRIM(CAST(d.diagnosis_no AS VARCHAR))),
     '')) = 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_18_enc_diag_key
ON tmp.tmp_mahp_qctag_archive_00_18_enc_diag (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 18.14B 场景 5 段落层：带文书科室与住院键的唯一病程段落
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_18_sec_dept;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_18_sec_dept
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
DOC_ID numeric,
DOC_KIND varchar(8),
SEC_ROLE varchar(16),
HEAD_HASH varchar(64),
MID_HASH varchar(64),
TAIL_HASH varchar(64),
DEPT_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_18_sec_dept
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
DOC_ID,
DOC_KIND,
SEC_ROLE,
HEAD_HASH,
MID_HASH,
TAIL_HASH,
DEPT_ID
)
SELECT
s.MAHP_ID,
d.ENCOUNTER_ID,
d.HOSPITAL_SOID_SRC,
s.DOC_ID,
s.DOC_KIND,
s.SEC_ROLE,
s.HEAD_HASH,
s.MID_HASH,
s.TAIL_HASH,
e.enc_dept_id AS DEPT_ID
FROM tmp.tmp_mahp_qctag_archive_18_sec s
INNER JOIN tmp.tmp_mahp_qctag_archive_18_doc d
ON d.MAHP_ID = s.MAHP_ID
AND d.DOC_ID = s.DOC_ID
INNER JOIN ods_win60.inpatient_emr_set e
ON e.inp_emr_set_id = d.DOC_ID
AND e.encounter_id = d.ENCOUNTER_ID
AND e.hospital_soid = d.HOSPITAL_SOID_SRC
AND e.is_del = 0
AND e.lake_del_flag = 0
WHERE
e.enc_dept_id IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_18_sec_dept_key
ON tmp.tmp_mahp_qctag_archive_00_18_sec_dept (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 18.14C 场景 5 分组：同院同科室同唯一出院主诊同段落角色的不同住院首程拟诊
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_s5_group;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_s5_group
(
HOSPITAL_SOID_SRC numeric,
DEPT_ID numeric,
ENC_ICD varchar(64),
SEC_ROLE varchar(16),
HEAD_HASH varchar(64),
MID_HASH varchar(64),
TAIL_HASH varchar(64),
ENC_CNT bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_s5_group
(
HOSPITAL_SOID_SRC,
DEPT_ID,
ENC_ICD,
SEC_ROLE,
HEAD_HASH,
MID_HASH,
TAIL_HASH,
ENC_CNT
)
SELECT
x.HOSPITAL_SOID_SRC,
x.DEPT_ID,
m.ENC_ICD,
x.SEC_ROLE,
x.HEAD_HASH,
x.MID_HASH,
x.TAIL_HASH,
COUNT(DISTINCT x.ENCOUNTER_ID) AS ENC_CNT
FROM tmp.tmp_mahp_qctag_archive_00_18_sec_dept x
INNER JOIN tmp.tmp_mahp_qctag_archive_00_18_enc_diag m
ON m.MAHP_ID = x.MAHP_ID
WHERE
x.DOC_KIND = 'FIRST'
AND x.SEC_ROLE IN ('DISC_396',
     'DISC_416')
AND x.DEPT_ID IS NOT NULL
GROUP BY
x.HOSPITAL_SOID_SRC,
x.DEPT_ID,
m.ENC_ICD,
x.SEC_ROLE,
x.HEAD_HASH,
x.MID_HASH,
x.TAIL_HASH
HAVING
COUNT(DISTINCT x.ENCOUNTER_ID) > 1;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_s5_group_key
ON tmp.tmp_mahp_qctag_archive_18_s5_group (HOSPITAL_SOID_SRC,
     DEPT_ID,
     SEC_ROLE);
-- ----------------------------------------------------------------------------
-- 18.14D 场景 5 命中：本期队列内同院同科室同唯一出院主诊的不同住院
--         首次病程拟诊分析/拟诊讨论全文相同
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_s5;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_s5
(
MAHP_ID varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_s5
(
MAHP_ID
)
SELECT DISTINCT
x.MAHP_ID
FROM tmp.tmp_mahp_qctag_archive_00_18_sec_dept x
INNER JOIN tmp.tmp_mahp_qctag_archive_00_18_enc_diag m
ON m.MAHP_ID = x.MAHP_ID
INNER JOIN tmp.tmp_mahp_qctag_archive_18_s5_group g
ON g.HOSPITAL_SOID_SRC = x.HOSPITAL_SOID_SRC
AND g.DEPT_ID = x.DEPT_ID
AND g.ENC_ICD = m.ENC_ICD
AND g.SEC_ROLE = x.SEC_ROLE
AND g.HEAD_HASH = x.HEAD_HASH
AND g.MID_HASH = x.MID_HASH
AND g.TAIL_HASH = x.TAIL_HASH
WHERE
x.DOC_KIND = 'FIRST'
AND x.SEC_ROLE IN ('DISC_396',
     'DISC_416')
AND x.DEPT_ID IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_s5_key
ON tmp.tmp_mahp_qctag_archive_18_s5 (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 18.15 五类场景并集：同住院多场景命中只计一份
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_hit;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_hit
(
MAHP_ID varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_hit
(
MAHP_ID
)
SELECT
s.MAHP_ID
FROM tmp.tmp_mahp_qctag_archive_18_s1 s
UNION
SELECT
s.MAHP_ID
FROM tmp.tmp_mahp_qctag_archive_18_s2 s
UNION
SELECT
s.MAHP_ID
FROM tmp.tmp_mahp_qctag_archive_18_s3 s
UNION
SELECT
s.MAHP_ID
FROM tmp.tmp_mahp_qctag_archive_18_s4 s
UNION
SELECT
s.MAHP_ID
FROM tmp.tmp_mahp_qctag_archive_18_s5 s;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_hit_key
ON tmp.tmp_mahp_qctag_archive_18_hit (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 18.16 输出表 18：不合理复制病历标志
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_18_cpy;
CREATE TABLE tmp.tmp_mahp_qctag_archive_18_cpy
(
MAHP_ID varchar(64),
CPY_ERR_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_18_cpy
(
MAHP_ID,
CPY_ERR_FLAG
)
SELECT
m.MAHP_ID,
CASE 
WHEN h.MAHP_ID IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS CPY_ERR_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_18_hit h
ON m.MAHP_ID = h.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_18_cpy_key
ON tmp.tmp_mahp_qctag_archive_18_cpy (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 19.1 有效告知书：主临时表驱动，6 类告知书概念或告知模板，排除作废
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_19_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_19_doc
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
DOC_ID numeric,
RECORD_ID numeric,
CONTENT_ID numeric,
HIST_SUBMIT_BY numeric,
WITHDRAWN_AT timestamp,
CONSENT_KIND smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_19_doc
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
DOC_ID,
RECORD_ID,
CONTENT_ID,
HIST_SUBMIT_BY,
WITHDRAWN_AT,
CONSENT_KIND
)
SELECT
m.MAHP_ID,
d.encounter_id AS ENCOUNTER_ID,
d.hospital_soid AS HOSPITAL_SOID_SRC,
d.inp_emr_set_id AS DOC_ID,
d.inp_emr_record_id AS RECORD_ID,
r.inp_emr_content_id AS CONTENT_ID,
r.submit_by AS HIST_SUBMIT_BY,
r.withdrawn_at AS WITHDRAWN_AT,
CASE
WHEN d.emr_document_concept_id = 399001316 
THEN 1
WHEN d.emr_document_concept_id = 399001318 
THEN 2
WHEN d.emr_document_concept_id = 399001320 
THEN 3
WHEN d.emr_document_concept_id = 399001322 
THEN 4
WHEN d.emr_document_concept_id = 399001324 
THEN 5
ELSE 6
END AS CONSENT_KIND
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN ods_win60.inpatient_emr_set d
ON m.MAHP_ID_SRC = d.encounter_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_record r
ON r.inp_emr_record_id = d.inp_emr_record_id
AND r.hospital_soid = d.hospital_soid
AND r.is_del = 0
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.inp_emr_status IS NULL 
OR d.inp_emr_status <> 960076)
AND (
d.emr_document_concept_id IN (399001316,
     399001318,
     399001320,
     399001322,
     399001324,
     399001326)
OR d.mrt_type_code = 399303382
);
CREATE INDEX idx_tmp_mahp_qctag_archive_19_doc_key
ON tmp.tmp_mahp_qctag_archive_19_doc (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 19.2 患方 CA 候选：当前版本每个签名位置取最新一条
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_pat_ca_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_pat_ca_cand
(
MAHP_ID varchar(64),
DOC_ID numeric,
RECORD_ID numeric,
SIGN_STATUS numeric,
SIGNED_AT timestamp,
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_pat_ca_cand
(
MAHP_ID,
DOC_ID,
RECORD_ID,
SIGN_STATUS,
SIGNED_AT,
RN
)
SELECT
d.MAHP_ID,
d.DOC_ID,
d.RECORD_ID,
x.sign_status AS SIGN_STATUS,
x.signed_at AS SIGNED_AT,
ROW_NUMBER() OVER (
PARTITION BY d.MAHP_ID,
     d.DOC_ID,
     d.RECORD_ID,
     x.sign_position
ORDER BY COALESCE(x.modified_at,
     x.created_at,
     x.signed_at) DESC NULLS LAST,
     x.emr_patient_ca_record_id DESC
) AS RN
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.inp_emr_patient_ca_record x
ON x.inp_emr_set_id = d.DOC_ID
AND x.inp_emr_record_id = d.RECORD_ID
AND x.encounter_id = d.ENCOUNTER_ID
AND x.hospital_soid = d.HOSPITAL_SOID_SRC
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_pat_ca_cand_key
ON tmp.tmp_mahp_qctag_archive_00_19_pat_ca_cand (MAHP_ID,
     DOC_ID,
     RECORD_ID);
-- ----------------------------------------------------------------------------
-- 19.3 患方 CA 已签事实：399687439 已签名
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_19_pat_ca;
CREATE TABLE tmp.tmp_mahp_qctag_archive_19_pat_ca
(
MAHP_ID varchar(64),
DOC_ID numeric,
RECORD_ID numeric,
PAT_CA_SIGNED smallint,
PAT_CA_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_19_pat_ca
(
MAHP_ID,
DOC_ID,
RECORD_ID,
PAT_CA_SIGNED,
PAT_CA_AT
)
SELECT
c.MAHP_ID,
c.DOC_ID,
c.RECORD_ID,
MAX(
CASE 
WHEN c.SIGN_STATUS = 399687439 
THEN 1 
ELSE 0 
END) AS PAT_CA_SIGNED,
MIN(
CASE 
WHEN c.SIGN_STATUS = 399687439 
AND c.SIGNED_AT IS NOT NULL 
THEN c.SIGNED_AT 
END) AS PAT_CA_AT
FROM tmp.tmp_mahp_qctag_archive_00_19_pat_ca_cand c
WHERE
c.RN = 1
GROUP BY
c.MAHP_ID,
c.DOC_ID,
c.RECORD_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_pat_ca_key
ON tmp.tmp_mahp_qctag_archive_19_pat_ca (MAHP_ID,
     DOC_ID,
     RECORD_ID);
-- ----------------------------------------------------------------------------
-- 19.4 医方 CA 候选：当前版本按签署人与元素组取最新一条
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_doc_ca_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_doc_ca_cand
(
MAHP_ID varchar(64),
DOC_ID numeric,
RECORD_ID numeric,
CA_SUCCESS_FLAG numeric,
CA_ACTION_CODE numeric,
SUBMIT_BY numeric,
SIGNED_AT timestamp,
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_doc_ca_cand
(
MAHP_ID,
DOC_ID,
RECORD_ID,
CA_SUCCESS_FLAG,
CA_ACTION_CODE,
SUBMIT_BY,
SIGNED_AT,
RN
)
SELECT
d.MAHP_ID,
d.DOC_ID,
d.RECORD_ID,
x.ca_success_flag AS CA_SUCCESS_FLAG,
x.ca_action_code AS CA_ACTION_CODE,
x.submit_by AS SUBMIT_BY,
x.signed_at AS SIGNED_AT,
ROW_NUMBER() OVER (
PARTITION BY d.MAHP_ID,
     d.DOC_ID,
     d.RECORD_ID,
     x.submit_by,
     x.data_element_group_no
ORDER BY COALESCE(x.modified_at,
     x.created_at,
     x.signed_at) DESC NULLS LAST,
     x.inp_emr_ca_signature_record_id DESC
) AS RN
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.inp_emr_ca_signature_record x
ON x.inp_emr_set_id = d.DOC_ID
AND x.inp_emr_record_id = d.RECORD_ID
AND x.encounter_id = d.ENCOUNTER_ID
AND x.hospital_soid = d.HOSPITAL_SOID_SRC
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0
AND x.ca_success_flag IN (1,
     98175)
AND x.submit_by IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_doc_ca_cand_key
ON tmp.tmp_mahp_qctag_archive_00_19_doc_ca_cand (MAHP_ID,
     DOC_ID,
     RECORD_ID);
-- ----------------------------------------------------------------------------
-- 19.5 医方 CA 正向签署：动作属签署/签名/加签
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_19_doc_ca;
CREATE TABLE tmp.tmp_mahp_qctag_archive_19_doc_ca
(
MAHP_ID varchar(64),
DOC_ID numeric,
RECORD_ID numeric,
DOC_CA_OK smallint,
DOC_CA_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_19_doc_ca
(
MAHP_ID,
DOC_ID,
RECORD_ID,
DOC_CA_OK,
DOC_CA_AT
)
SELECT
c.MAHP_ID,
c.DOC_ID,
c.RECORD_ID,
MAX(
CASE
WHEN c.CA_SUCCESS_FLAG IN (1,
     98175)
AND c.CA_ACTION_CODE IN (399542633,
     399631105,
     399631408)
AND c.SUBMIT_BY IS NOT NULL 
THEN 1
ELSE 0
END) AS DOC_CA_OK,
MIN(
CASE
WHEN c.CA_SUCCESS_FLAG IN (1,
     98175)
AND c.CA_ACTION_CODE IN (399542633,
     399631105,
     399631408)
AND c.SUBMIT_BY IS NOT NULL 
THEN c.SIGNED_AT
END) AS DOC_CA_AT
FROM tmp.tmp_mahp_qctag_archive_00_19_doc_ca_cand c
WHERE
c.RN = 1
GROUP BY
c.MAHP_ID,
c.DOC_ID,
c.RECORD_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_doc_ca_key
ON tmp.tmp_mahp_qctag_archive_19_doc_ca (MAHP_ID,
     DOC_ID,
     RECORD_ID);
-- ----------------------------------------------------------------------------
-- 19.6 医方电子签：当前历史未撤销且签署医师与提交人一致
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_esign;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_esign
(
MAHP_ID varchar(64),
DOC_ID numeric,
RECORD_ID numeric,
ESIGN_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_esign
(
MAHP_ID,
DOC_ID,
RECORD_ID,
ESIGN_AT
)
SELECT
d.MAHP_ID,
d.DOC_ID,
d.RECORD_ID,
MIN(x.signed_at) AS ESIGN_AT
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.inp_emr_set_esign x
ON x.inp_emr_set_id = d.DOC_ID
AND x.encounter_id = d.ENCOUNTER_ID
AND x.hospital_soid = d.HOSPITAL_SOID_SRC
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0
AND d.WITHDRAWN_AT IS NULL
AND x.es_doctor_id IS NOT NULL
AND x.signed_at IS NOT NULL
AND (d.HIST_SUBMIT_BY IS NULL 
OR d.HIST_SUBMIT_BY = x.es_doctor_id)
GROUP BY
d.MAHP_ID,
d.DOC_ID,
d.RECORD_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_esign_key
ON tmp.tmp_mahp_qctag_archive_00_19_esign (MAHP_ID,
     DOC_ID,
     RECORD_ID);
-- ----------------------------------------------------------------------------
-- 19.7 正文标准签名元素：患方签名值与日期、医方签名值与日期
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_body;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_body
(
MAHP_ID varchar(64),
DOC_ID numeric,
RECORD_ID numeric,
HAS_PAT_BODY_SIGN smallint,
HAS_PAT_BODY_DT smallint,
PAT_BODY_AT timestamp,
HAS_DOC_BODY_SIGN smallint,
HAS_DOC_BODY_DT smallint,
DOC_BODY_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_body
(
MAHP_ID,
DOC_ID,
RECORD_ID,
HAS_PAT_BODY_SIGN,
HAS_PAT_BODY_DT,
PAT_BODY_AT,
HAS_DOC_BODY_SIGN,
HAS_DOC_BODY_DT,
DOC_BODY_AT
)
SELECT
d.MAHP_ID,
d.DOC_ID,
d.RECORD_ID,
MAX(
CASE
WHEN e.inp_emr_data_element_win_id IN ('399556072',
     '399660559',
     '399576275')
AND LENGTH(TRIM(LEFT(COALESCE(e.inp_emr_data_element_value,
     ''),
     40))) > 0 
THEN 1
ELSE 0
END) AS HAS_PAT_BODY_SIGN,
MAX(
CASE
WHEN e.inp_emr_data_element_win_id IN ('399660558',
     '399336355',
     '399336333')
AND e.data_element_value_date IS NOT NULL 
THEN 1
ELSE 0
END) AS HAS_PAT_BODY_DT,
-- 患方签署日期：患者/家属两个数据元可能同时填写且日期不同，取最早一个，不要求日期唯一
CASE
WHEN COUNT(DISTINCT 
CASE
WHEN e.inp_emr_data_element_win_id IN ('399660558',
     '399336355',
     '399336333') 
THEN e.data_element_value_date
END) > 0
THEN MIN(
CASE
WHEN e.inp_emr_data_element_win_id IN ('399660558',
     '399336355',
     '399336333') 
THEN e.data_element_value_date
END)
END AS PAT_BODY_AT,
MAX(
CASE
WHEN e.inp_emr_data_element_win_id IN ('390000225',
     '399556070',
     '399323838',
     '399542293',
     '390000226')
AND LENGTH(TRIM(LEFT(COALESCE(e.inp_emr_data_element_value,
     ''),
     40))) > 0 
THEN 1
ELSE 0
END) AS HAS_DOC_BODY_SIGN,
MAX(
CASE
WHEN e.inp_emr_data_element_win_id = '399337056'
AND e.data_element_value_date IS NOT NULL 
THEN 1
ELSE 0
END) AS HAS_DOC_BODY_DT,
-- 医方签署日期：同一数据元可能多次填写，取最早一个，不要求日期唯一
CASE
WHEN COUNT(DISTINCT 
CASE
WHEN e.inp_emr_data_element_win_id = '399337056' 
THEN e.data_element_value_date
END) > 0
THEN MIN(
CASE
WHEN e.inp_emr_data_element_win_id = '399337056' 
THEN e.data_element_value_date
END)
END AS DOC_BODY_AT
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.inpatient_emr_section z
ON z.inp_emr_content_id = d.CONTENT_ID
AND z.inp_emr_set_id = d.DOC_ID
AND z.encounter_id = d.ENCOUNTER_ID
AND z.hospital_soid = d.HOSPITAL_SOID_SRC
INNER JOIN ods_win60.inp_emr_section_data_element e
ON e.inp_emr_set_id = z.inp_emr_set_id
AND e.inp_emr_section_id = z.inp_emr_section_id
AND e.encounter_id = z.encounter_id
AND e.hospital_soid = z.hospital_soid
WHERE
COALESCE(z.is_del,
     0) = 0
AND COALESCE(z.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND e.inp_emr_data_element_win_id IN (
'399556072',
     '399660559',
     '399576275',
'399660558',
     '399336355',
     '399336333',
'390000225',
     '399556070',
     '399323838',
     '399542293',
     '390000226',
'399337056'
)
GROUP BY
d.MAHP_ID,
d.DOC_ID,
d.RECORD_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_body_key
ON tmp.tmp_mahp_qctag_archive_00_19_body (MAHP_ID,
     DOC_ID,
     RECORD_ID);
-- ----------------------------------------------------------------------------
-- 19.8 输血医嘱桥：文书引用医嘱项解析临床医嘱主键
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_blood_link;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_blood_link
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
DOC_ID numeric,
CLI_ORDER_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_blood_link
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
DOC_ID,
CLI_ORDER_ID
)
SELECT
d.MAHP_ID,
d.ENCOUNTER_ID,
d.HOSPITAL_SOID_SRC,
d.DOC_ID,
CASE
WHEN q.order_item_id IS NULL 
THEN q.order_id
WHEN i.cli_order_item_id IS NOT NULL
AND (q.order_id IS NULL 
OR q.order_id = i.cli_order_id) 
THEN i.cli_order_id
END AS CLI_ORDER_ID
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.inp_emr_set_quote_cli_order q
ON q.inp_emr_set_id = d.DOC_ID
AND q.encounter_id = d.ENCOUNTER_ID
AND q.hospital_soid = d.HOSPITAL_SOID_SRC
AND q.is_del = 0
LEFT JOIN ods_win60.inp_cli_order_item i
ON i.cli_order_item_id = q.order_item_id
AND i.encounter_id = q.encounter_id
AND i.hospital_soid = q.hospital_soid
AND i.is_del = 0
WHERE
d.CONSENT_KIND = 3;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_blood_link_key
ON tmp.tmp_mahp_qctag_archive_00_19_blood_link (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 19.8 输血执行有效状态字典（先物化状态过滤，保留 
LEFT JOIN 语义）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_blood_exe;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_blood_exe
(
nis_mobile_blood_exe_id numeric,
encounter_id numeric,
hospital_soid numeric,
cli_order_id numeric,
transfused_at timestamp,
is_del numeric,
lake_del_flag integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_blood_exe
(
nis_mobile_blood_exe_id,
encounter_id,
hospital_soid,
cli_order_id,
transfused_at,
is_del,
lake_del_flag
)
SELECT
n.nis_mobile_blood_exe_id,
n.encounter_id,
n.hospital_soid,
n.cli_order_id,
n.transfused_at,
n.is_del,
COALESCE(n.lake_del_flag,
     0) AS lake_del_flag
FROM ods_win60.nis_mobile_blood_exe n
WHERE
n.mobile_blood_exe_status IN (399572811,
     399572812,
     399572813,
     399625615,
     399826636);
CREATE INDEX idx_tmp_mahp_qctag_archive_00_19_blood_exe_key
ON tmp.tmp_mahp_qctag_archive_00_19_blood_exe (encounter_id,
     hospital_soid,
     cli_order_id);
-- ----------------------------------------------------------------------------
-- 19.9 输血实际开始：取输血执行记录实际输血时间
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_blood;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_blood
(
MAHP_ID varchar(64),
DOC_ID numeric,
TARGET_LINKED smallint,
START_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_blood
(
MAHP_ID,
DOC_ID,
TARGET_LINKED,
START_AT
)
SELECT
d.MAHP_ID,
d.DOC_ID,
CASE 
WHEN n.nis_mobile_blood_exe_id IS NOT NULL 
THEN 1 
ELSE 0 
END AS TARGET_LINKED,
n.transfused_at AS START_AT
FROM tmp.tmp_mahp_qctag_archive_00_19_blood_link d
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_19_blood_exe n
ON n.encounter_id = d.ENCOUNTER_ID
AND n.hospital_soid = d.HOSPITAL_SOID_SRC
AND n.cli_order_id = d.CLI_ORDER_ID
AND n.is_del = 0
AND n.lake_del_flag = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_blood_key
ON tmp.tmp_mahp_qctag_archive_00_19_blood (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 19.10 特检特治医嘱项桥：文书引用医嘱项转医嘱项编号文本
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_ord_item;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_ord_item
(
MAHP_ID varchar(64),
ENCOUNTER_ID numeric,
HOSPITAL_SOID_SRC numeric,
DOC_ID numeric,
ORDER_ITEM_NO varchar(64),
CLI_ORDER_ITEM_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_ord_item
(
MAHP_ID,
ENCOUNTER_ID,
HOSPITAL_SOID_SRC,
DOC_ID,
ORDER_ITEM_NO,
CLI_ORDER_ITEM_ID
)
SELECT
d.MAHP_ID,
d.ENCOUNTER_ID,
d.HOSPITAL_SOID_SRC,
d.DOC_ID,
CAST(i.cli_order_item_id AS VARCHAR) AS ORDER_ITEM_NO,
i.cli_order_item_id AS CLI_ORDER_ITEM_ID
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.inp_order_item_emr_set r
ON r.inp_emr_set_id = d.DOC_ID
AND r.hospital_soid = d.HOSPITAL_SOID_SRC
AND r.is_del = 0
INNER JOIN ods_win60.inp_cli_order_item i
ON i.cli_order_item_id = r.cli_order_item_id
AND i.encounter_id = d.ENCOUNTER_ID
AND i.hospital_soid = d.HOSPITAL_SOID_SRC
AND i.is_del = 0
WHERE
d.CONSENT_KIND = 4;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_ord_item_key
ON tmp.tmp_mahp_qctag_archive_00_19_ord_item (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 19.11 检查登记时间字典：RIS 检查申请收费项对应检查任务登记时间
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_exam;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_exam
(
HOSPITAL_SOID_SRC numeric,
ORDER_ITEM_NO varchar(64),
REGISTER_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_exam
(
HOSPITAL_SOID_SRC,
ORDER_ITEM_NO,
REGISTER_AT
)
SELECT
CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
TRIM(r.clin_order_item_no) AS ORDER_ITEM_NO,
MIN(r.sign_at) AS REGISTER_AT
FROM public.medtech_ris_report r
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.clin_order_item_no IS NOT NULL
AND r.sign_at IS NOT NULL
GROUP BY
r.hospital_soid,
TRIM(r.clin_order_item_no);
CREATE INDEX idx_tmp_mahp_qctag_archive_19_exam_key
ON tmp.tmp_mahp_qctag_archive_00_19_exam (HOSPITAL_SOID_SRC,
     ORDER_ITEM_NO);
-- ----------------------------------------------------------------------------
-- 19.12 特检特治实际开始：检查登记时间
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_19_exam_link;
CREATE TABLE tmp.tmp_mahp_qctag_archive_19_exam_link
(
MAHP_ID varchar(64),
DOC_ID numeric,
TARGET_LINKED smallint,
START_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_19_exam_link
(
MAHP_ID,
DOC_ID,
TARGET_LINKED,
START_AT
)
SELECT
o.MAHP_ID,
o.DOC_ID,
1 AS TARGET_LINKED,
e.REGISTER_AT AS START_AT
FROM tmp.tmp_mahp_qctag_archive_00_19_ord_item o
INNER JOIN tmp.tmp_mahp_qctag_archive_00_19_exam e
ON e.HOSPITAL_SOID_SRC = o.HOSPITAL_SOID_SRC
AND e.ORDER_ITEM_NO = o.ORDER_ITEM_NO;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_exam_link_key
ON tmp.tmp_mahp_qctag_archive_19_exam_link (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 19.12A 特检特治住院高压氧执行节点：cycle_inp_exec_plan_status/hist
--         cycle_type_code=399672824 住院高压氧，node_type_code=399748992 执行节点
--         valid_flag=98175 有效，取每个执行计划最新节点并解析 executeStartAt
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_hbot_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_hbot_raw
(
MAHP_ID varchar(64),
STATUS_ID numeric,
CLI_ORDER_ITEM_ID numeric,
NODE_TYPE_CODE numeric,
VALID_FLAG numeric,
IS_DEL numeric,
NODE_CONTENT text,
MODIFIED_AT timestamp,
CREATED_AT timestamp,
SRC_PRI integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_hbot_raw
(
MAHP_ID,
STATUS_ID,
CLI_ORDER_ITEM_ID,
NODE_TYPE_CODE,
VALID_FLAG,
IS_DEL,
NODE_CONTENT,
MODIFIED_AT,
CREATED_AT,
SRC_PRI
)
SELECT
d.MAHP_ID,
s.cycle_inp_exec_plan_status_id AS STATUS_ID,
s.cli_order_item_id AS CLI_ORDER_ITEM_ID,
s.node_type_code AS NODE_TYPE_CODE,
s.valid_flag AS VALID_FLAG,
s.is_del AS IS_DEL,
LEFT(COALESCE(s.node_content,
     ''),
     1000) AS NODE_CONTENT,
s.modified_at AS MODIFIED_AT,
s.created_at AS CREATED_AT,
0 AS SRC_PRI
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.cycle_inp_exec_plan_status s
ON s.encounter_id = d.ENCOUNTER_ID
AND s.hospital_soid = d.HOSPITAL_SOID_SRC
AND s.cycle_type_code = 399672824
AND s.is_del = 0
AND s.lake_del_flag = 0
WHERE
d.CONSENT_KIND = 4
UNION ALL
SELECT
d.MAHP_ID,
h.cycle_inp_exec_plan_status_id AS STATUS_ID,
h.cli_order_item_id AS CLI_ORDER_ITEM_ID,
h.node_type_code AS NODE_TYPE_CODE,
h.valid_flag AS VALID_FLAG,
h.is_del AS IS_DEL,
LEFT(COALESCE(h.node_content,
     ''),
     1000) AS NODE_CONTENT,
h.modified_at AS MODIFIED_AT,
h.created_at AS CREATED_AT,
1 AS SRC_PRI
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.cycle_inp_exec_plan_hist h
ON h.encounter_id = d.ENCOUNTER_ID
AND h.hospital_soid = d.HOSPITAL_SOID_SRC
AND h.cycle_type_code = 399672824
AND h.is_del = 0
AND h.lake_del_flag = 0
WHERE
d.CONSENT_KIND = 4;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_19_hbot_raw_key
ON tmp.tmp_mahp_qctag_archive_00_19_hbot_raw (MAHP_ID,
     STATUS_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_hbot_cand;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_hbot_cand
(
MAHP_ID varchar(64),
STATUS_ID numeric,
CLI_ORDER_ITEM_ID numeric,
NODE_TYPE_CODE numeric,
VALID_FLAG numeric,
IS_DEL numeric,
START_STR varchar(32),
RN bigint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_hbot_cand
(
MAHP_ID,
STATUS_ID,
CLI_ORDER_ITEM_ID,
NODE_TYPE_CODE,
VALID_FLAG,
IS_DEL,
START_STR,
RN
)
SELECT
r.MAHP_ID,
r.STATUS_ID,
r.CLI_ORDER_ITEM_ID,
r.NODE_TYPE_CODE,
r.VALID_FLAG,
r.IS_DEL,
SUBSTRING(
r.NODE_CONTENT 
FROM '"executeStartAt"[[:space:]]*:[[:space:]]*"([0-9]{4}-[0-9]{2}-[0-9]{2}[T ][0-9]{2}:[0-9]{2}:[0-9]{2})'
) AS START_STR,
ROW_NUMBER() OVER (
PARTITION BY r.MAHP_ID,
     r.STATUS_ID
ORDER BY COALESCE(r.MODIFIED_AT,
     r.CREATED_AT) DESC NULLS LAST,
     r.SRC_PRI ASC
) AS RN
FROM tmp.tmp_mahp_qctag_archive_00_19_hbot_raw r;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_19_hbot_cand_key
ON tmp.tmp_mahp_qctag_archive_00_19_hbot_cand (MAHP_ID,
     STATUS_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_hbot;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_hbot
(
MAHP_ID varchar(64),
CLI_ORDER_ITEM_ID numeric,
HBOT_START_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_hbot
(
MAHP_ID,
CLI_ORDER_ITEM_ID,
HBOT_START_AT
)
SELECT
c.MAHP_ID,
c.CLI_ORDER_ITEM_ID,
MIN(
CAST(
TO_TIMESTAMP(REPLACE(c.START_STR,
     'T',
     ' '),
     'YYYY-MM-DD HH24:MI:SS') AS TIMESTAMP
)
) AS HBOT_START_AT
FROM tmp.tmp_mahp_qctag_archive_00_19_hbot_cand c
WHERE
c.RN = 1
AND c.IS_DEL = 0
AND c.NODE_TYPE_CODE = 399748992
AND c.VALID_FLAG = 98175
AND c.START_STR IS NOT NULL
GROUP BY
c.MAHP_ID,
c.CLI_ORDER_ITEM_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_19_hbot_key
ON tmp.tmp_mahp_qctag_archive_00_19_hbot (MAHP_ID,
     CLI_ORDER_ITEM_ID);
-- ----------------------------------------------------------------------------
-- 19.12B 特检特治实际开始：RIS 检查登记时间与高压氧 executeStartAt 合并
--         同一文书同一医嘱项按 COALESCE(检查登记时间,
     高压氧执行时间) 取值
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_special_link;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_special_link
(
MAHP_ID varchar(64),
DOC_ID numeric,
TARGET_LINKED smallint,
START_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_special_link
(
MAHP_ID,
DOC_ID,
TARGET_LINKED,
START_AT
)
SELECT
o.MAHP_ID,
o.DOC_ID,
CASE
WHEN e.ORDER_ITEM_NO IS NOT NULL 
OR h.CLI_ORDER_ITEM_ID IS NOT NULL 
THEN 1
ELSE 0
END AS TARGET_LINKED,
COALESCE(e.REGISTER_AT,
     h.HBOT_START_AT) AS START_AT
FROM tmp.tmp_mahp_qctag_archive_00_19_ord_item o
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_19_exam e
ON e.HOSPITAL_SOID_SRC = o.HOSPITAL_SOID_SRC
AND e.ORDER_ITEM_NO = o.ORDER_ITEM_NO
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_19_hbot h
ON h.MAHP_ID = o.MAHP_ID
AND h.CLI_ORDER_ITEM_ID = o.CLI_ORDER_ITEM_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_19_special_link_key
ON tmp.tmp_mahp_qctag_archive_00_19_special_link (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 19.12C 输血第二桥：文书临床医嘱桥 inp_emr_set_clinical_order -> exec_order
--         用于未在医嘱引用表绑定、但在文书临床医嘱桥绑定医嘱的输血告知书
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_blood2_key;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_blood2_key
(
MAHP_ID varchar(64),
DOC_ID numeric,
CLI_ORDER_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_blood2_key
(
MAHP_ID,
DOC_ID,
CLI_ORDER_ID
)
SELECT
d.MAHP_ID,
d.DOC_ID,
CASE
WHEN q.exec_order_id IS NULL 
THEN q.cli_order_id
WHEN e.exec_order_id IS NOT NULL
AND (q.cli_order_id IS NULL 
OR q.cli_order_id = e.cli_order_id)
THEN e.cli_order_id
END AS CLI_ORDER_ID
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.inp_emr_set_clinical_order q
ON q.inp_emr_set_id = d.DOC_ID
AND q.encounter_id = d.ENCOUNTER_ID
AND q.hospital_soid = d.HOSPITAL_SOID_SRC
AND q.is_del = 0
AND q.lake_del_flag = 0
LEFT JOIN ods_win60.exec_order e
ON e.exec_order_id = q.exec_order_id
AND e.encounter_id = q.encounter_id
AND e.hospital_soid = q.hospital_soid
AND e.is_del = 0
WHERE
d.CONSENT_KIND = 3;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_19_blood2_key_key
ON tmp.tmp_mahp_qctag_archive_00_19_blood2_key (MAHP_ID,
     DOC_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_blood2;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_blood2
(
MAHP_ID varchar(64),
DOC_ID numeric,
TARGET_LINKED smallint,
START_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_blood2
(
MAHP_ID,
DOC_ID,
TARGET_LINKED,
START_AT
)
SELECT
k.MAHP_ID,
k.DOC_ID,
CASE 
WHEN n.nis_mobile_blood_exe_id IS NOT NULL 
THEN 1 
ELSE 0 
END AS TARGET_LINKED,
n.transfused_at AS START_AT
FROM tmp.tmp_mahp_qctag_archive_00_19_blood2_key k
INNER JOIN tmp.tmp_mahp_qctag_archive_19_doc d
ON d.MAHP_ID = k.MAHP_ID
AND d.DOC_ID = k.DOC_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_19_blood_exe n
ON n.encounter_id = d.ENCOUNTER_ID
AND n.hospital_soid = d.HOSPITAL_SOID_SRC
AND n.cli_order_id = k.CLI_ORDER_ID
AND n.is_del = 0
AND n.lake_del_flag = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_00_19_blood2_key
ON tmp.tmp_mahp_qctag_archive_00_19_blood2 (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 19.13 文书关联诊疗台次：手术麻醉走病历手术记录与申请或反馈表
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_link;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_link
(
MAHP_ID varchar(64),
DOC_ID numeric,
TARGET_LINKED smallint,
START_AT timestamp,
START_CONFLICT smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_link
(
MAHP_ID,
DOC_ID,
TARGET_LINKED,
START_AT,
START_CONFLICT
)
SELECT
d.MAHP_ID,
d.DOC_ID,
CASE
WHEN p.cli_order_item_id IS NOT NULL 
OR f.cli_order_item_id IS NOT NULL 
THEN 1
ELSE 0
END AS TARGET_LINKED,
CASE
WHEN d.CONSENT_KIND = 1 
THEN COALESCE(f.surgery_start_at,
     p.surgery_start_at)
ELSE f.anesthesia_start_at
END AS START_AT,
CASE
WHEN d.CONSENT_KIND = 1
AND f.surgery_start_at IS NOT NULL
AND p.surgery_start_at IS NOT NULL
AND f.surgery_start_at <> p.surgery_start_at 
THEN 1
ELSE 0
END AS START_CONFLICT
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.inp_emr_surgery_record r
ON r.inp_emr_set_id = d.DOC_ID
AND r.encounter_id = d.ENCOUNTER_ID
AND r.hospital_soid = d.HOSPITAL_SOID_SRC
AND r.is_del = 0
LEFT JOIN ods_win60.inp_surgical_plan p
ON p.cli_order_item_id = r.order_item_id
AND p.encounter_id = d.ENCOUNTER_ID
AND p.hospital_soid = d.HOSPITAL_SOID_SRC
AND p.is_del = 0
AND p.cli_order_id = 
CASE 
WHEN r.order_id IS NULL 
THEN p.cli_order_id 
ELSE r.order_id 
END
LEFT JOIN ods_win60.inp_surgical_feedback f
ON f.cli_order_item_id = r.order_item_id
AND f.encounter_id = d.ENCOUNTER_ID
AND f.hospital_soid = d.HOSPITAL_SOID_SRC
AND f.is_del = 0
AND f.cli_order_id = 
CASE 
WHEN r.order_id IS NULL 
THEN f.cli_order_id 
ELSE r.order_id 
END
WHERE
d.CONSENT_KIND IN (1,
     2)
UNION ALL
SELECT
b.MAHP_ID,
b.DOC_ID,
b.TARGET_LINKED,
b.START_AT,
0 AS START_CONFLICT
FROM tmp.tmp_mahp_qctag_archive_00_19_blood b
UNION ALL
SELECT
e.MAHP_ID,
e.DOC_ID,
e.TARGET_LINKED,
e.START_AT,
0 AS START_CONFLICT
FROM tmp.tmp_mahp_qctag_archive_00_19_special_link e
UNION ALL
SELECT
b.MAHP_ID,
b.DOC_ID,
b.TARGET_LINKED,
b.START_AT,
0 AS START_CONFLICT
FROM tmp.tmp_mahp_qctag_archive_00_19_blood2 b;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_link_key
ON tmp.tmp_mahp_qctag_archive_00_19_link (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 19.14 文书级诊疗最早开始：未解析或时间冲突时标记为不可采信
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_19_trt_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_19_trt_doc
(
MAHP_ID varchar(64),
DOC_ID numeric,
DOC_TARGET_LINKED smallint,
DOC_TIME_UNRESOLVED smallint,
DOC_START_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_19_trt_doc
(
MAHP_ID,
DOC_ID,
DOC_TARGET_LINKED,
DOC_TIME_UNRESOLVED,
DOC_START_AT
)
SELECT
l.MAHP_ID,
l.DOC_ID,
MAX(l.TARGET_LINKED) AS DOC_TARGET_LINKED,
MAX(
CASE
WHEN l.START_AT IS NULL 
OR l.TARGET_LINKED = 0 
OR l.START_CONFLICT = 1 
THEN 1
ELSE 0
END) AS DOC_TIME_UNRESOLVED,
MIN(l.START_AT) AS DOC_START_AT
FROM tmp.tmp_mahp_qctag_archive_00_19_link l
GROUP BY
l.MAHP_ID,
l.DOC_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_trt_doc_key
ON tmp.tmp_mahp_qctag_archive_19_trt_doc (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 19.15 住院级诊疗最早开始候选：手术、麻醉、输血按同住院兜底
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_19_enc_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_19_enc_raw
(
MAHP_ID varchar(64),
CONSENT_KIND smallint,
START_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_19_enc_raw
(
MAHP_ID,
CONSENT_KIND,
START_AT
)
SELECT
d.MAHP_ID,
1 AS CONSENT_KIND,
MIN(f.surgery_start_at) AS START_AT
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.inp_surgical_feedback f
ON f.encounter_id = d.ENCOUNTER_ID
AND f.hospital_soid = d.HOSPITAL_SOID_SRC
AND f.is_del = 0
WHERE
d.CONSENT_KIND = 1
AND f.surgery_start_at IS NOT NULL
GROUP BY
d.MAHP_ID
UNION ALL
SELECT
d.MAHP_ID,
1 AS CONSENT_KIND,
MIN(p.surgery_start_at) AS START_AT
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.inp_surgical_plan p
ON p.encounter_id = d.ENCOUNTER_ID
AND p.hospital_soid = d.HOSPITAL_SOID_SRC
AND p.is_del = 0
WHERE
d.CONSENT_KIND = 1
AND p.surgery_start_at IS NOT NULL
GROUP BY
d.MAHP_ID
UNION ALL
SELECT
d.MAHP_ID,
2 AS CONSENT_KIND,
MIN(f.anesthesia_start_at) AS START_AT
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.inp_surgical_feedback f
ON f.encounter_id = d.ENCOUNTER_ID
AND f.hospital_soid = d.HOSPITAL_SOID_SRC
AND f.is_del = 0
WHERE
d.CONSENT_KIND = 2
AND f.anesthesia_start_at IS NOT NULL
GROUP BY
d.MAHP_ID
UNION ALL
SELECT
d.MAHP_ID,
3 AS CONSENT_KIND,
MIN(n.transfused_at) AS START_AT
FROM tmp.tmp_mahp_qctag_archive_19_doc d
INNER JOIN ods_win60.nis_mobile_blood_exe n
ON n.encounter_id = d.ENCOUNTER_ID
AND n.hospital_soid = d.HOSPITAL_SOID_SRC
AND n.is_del = 0
WHERE
d.CONSENT_KIND = 3
AND n.mobile_blood_exe_status IN (399572811,
     399572812,
     399572813,
     399625615,
     399826636)
AND n.transfused_at IS NOT NULL
GROUP BY
d.MAHP_ID
UNION ALL
SELECT
h.MAHP_ID,
4 AS CONSENT_KIND,
MIN(h.HBOT_START_AT) AS START_AT
FROM tmp.tmp_mahp_qctag_archive_00_19_hbot h
WHERE
h.HBOT_START_AT IS NOT NULL
GROUP BY
h.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_enc_raw_key
ON tmp.tmp_mahp_qctag_archive_00_19_enc_raw (MAHP_ID,
     CONSENT_KIND);
-- ----------------------------------------------------------------------------
-- 19.16 住院级诊疗最早实际开始（同住院同类别取最早）
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_19_trt_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_19_trt_enc
(
MAHP_ID varchar(64),
CONSENT_KIND smallint,
ENC_START_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_19_trt_enc
(
MAHP_ID,
CONSENT_KIND,
ENC_START_AT
)
SELECT
r.MAHP_ID,
r.CONSENT_KIND,
MIN(r.START_AT) AS ENC_START_AT
FROM tmp.tmp_mahp_qctag_archive_00_19_enc_raw r
GROUP BY
r.MAHP_ID,
r.CONSENT_KIND;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_trt_enc_key
ON tmp.tmp_mahp_qctag_archive_19_trt_enc (MAHP_ID,
     CONSENT_KIND);
-- ----------------------------------------------------------------------------
-- 19.17 逐份告知书判定：医患双签事实，前四类另需双签时间早于诊疗最早开始
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_19_doc_eval;
CREATE TABLE tmp.tmp_mahp_qctag_archive_19_doc_eval
(
MAHP_ID varchar(64),
DOC_ID numeric,
PASS_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_19_doc_eval
(
MAHP_ID,
DOC_ID,
PASS_FLAG
)
SELECT
d.MAHP_ID,
d.DOC_ID,
CASE
WHEN (
COALESCE(pc.PAT_CA_SIGNED,
     0) = 1
OR COALESCE(bs.HAS_PAT_BODY_SIGN,
     0) = 1
OR COALESCE(bs.HAS_PAT_BODY_DT,
     0) = 1
)
AND (
COALESCE(dc.DOC_CA_OK,
     0) = 1
OR de.ESIGN_AT IS NOT NULL
OR COALESCE(bs.HAS_DOC_BODY_SIGN,
     0) = 1
OR COALESCE(bs.HAS_DOC_BODY_DT,
     0) = 1
)
THEN
CASE
WHEN d.CONSENT_KIND IN (5,
     6) 
THEN 1
WHEN COALESCE(pc.PAT_CA_AT,
     bs.PAT_BODY_AT) IS NOT NULL
AND COALESCE(dc.DOC_CA_AT,
     de.ESIGN_AT,
     bs.DOC_BODY_AT) IS NOT NULL
AND (
(
td.DOC_TARGET_LINKED = 1
AND td.DOC_TIME_UNRESOLVED = 0
AND COALESCE(pc.PAT_CA_AT,
     bs.PAT_BODY_AT) < td.DOC_START_AT
AND COALESCE(dc.DOC_CA_AT,
     de.ESIGN_AT,
     bs.DOC_BODY_AT) < td.DOC_START_AT
)
OR (
td.DOC_ID IS NULL
AND te.ENC_START_AT IS NOT NULL
AND COALESCE(pc.PAT_CA_AT,
     bs.PAT_BODY_AT) < te.ENC_START_AT
AND COALESCE(dc.DOC_CA_AT,
     de.ESIGN_AT,
     bs.DOC_BODY_AT) < te.ENC_START_AT
)
) 
THEN 1
ELSE 0
END
ELSE 0
END AS PASS_FLAG
FROM tmp.tmp_mahp_qctag_archive_19_doc d
LEFT JOIN tmp.tmp_mahp_qctag_archive_19_pat_ca pc
ON pc.MAHP_ID = d.MAHP_ID
AND pc.DOC_ID = d.DOC_ID
AND pc.RECORD_ID = d.RECORD_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_19_doc_ca dc
ON dc.MAHP_ID = d.MAHP_ID
AND dc.DOC_ID = d.DOC_ID
AND dc.RECORD_ID = d.RECORD_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_19_esign de
ON de.MAHP_ID = d.MAHP_ID
AND de.DOC_ID = d.DOC_ID
AND de.RECORD_ID = d.RECORD_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_19_body bs
ON bs.MAHP_ID = d.MAHP_ID
AND bs.DOC_ID = d.DOC_ID
AND bs.RECORD_ID = d.RECORD_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_19_trt_doc td
ON td.MAHP_ID = d.MAHP_ID
AND td.DOC_ID = d.DOC_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_19_trt_enc te
ON te.MAHP_ID = d.MAHP_ID
AND te.CONSENT_KIND = d.CONSENT_KIND;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_doc_eval_key
ON tmp.tmp_mahp_qctag_archive_19_doc_eval (MAHP_ID,
     DOC_ID);
-- ----------------------------------------------------------------------------
-- 19.18 住院级汇总：告知书份数与是否全部规范签署
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_19_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_19_enc
(
MAHP_ID varchar(64),
CONSENT_DOC_CNT bigint,
ENC_PASS_FLAG smallint
);
INSERT INTO tmp.tmp_mahp_qctag_archive_19_enc
(
MAHP_ID,
CONSENT_DOC_CNT,
ENC_PASS_FLAG
)
SELECT
e.MAHP_ID,
COUNT(*) AS CONSENT_DOC_CNT,
MIN(e.PASS_FLAG) AS ENC_PASS_FLAG
FROM tmp.tmp_mahp_qctag_archive_19_doc_eval e
GROUP BY
e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_enc_key
ON tmp.tmp_mahp_qctag_archive_19_enc (MAHP_ID);
-- ----------------------------------------------------------------------------
-- 19.19 输出表 19：知情同意书存在标志与规范签署标志
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_19_ic;
CREATE TABLE tmp.tmp_mahp_qctag_archive_19_ic
(
MAHP_ID varchar(64),
IC_SIGN_EXISTS_FLAG varchar(8),
IC_SIGN_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_19_ic
(
MAHP_ID,
IC_SIGN_EXISTS_FLAG,
IC_SIGN_COMP_FLAG
)
SELECT
m.MAHP_ID,
CASE 
WHEN e.CONSENT_DOC_CNT > 0 
THEN '98175' 
ELSE '98176' 
END AS IC_SIGN_EXISTS_FLAG,
CASE 
WHEN e.ENC_PASS_FLAG = 1 
THEN '98175' 
ELSE '98176' 
END AS IC_SIGN_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_19_enc e
ON m.MAHP_ID = e.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_19_ic_key
ON tmp.tmp_mahp_qctag_archive_19_ic (MAHP_ID);
-- >>> frag_surg.sql
-- 20 手术相关记录完整 / 21 患者抢救记录及时完成
-- 依据 ODS_SQL row045/row046（SURG_RCD_COMP）、row057/row058/row059（RSC_COMP）
-- 加工层全部落 tmp 表 不使用公共表表达式与嵌套子查询
-- ============================================================
-- 20 手术相关记录完整率
-- ============================================================
-- 20-01 首页规范编码手术台次明细（957347 介入治疗 957348 手术）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_op_item;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_op_item
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
MAHP_DMTS_ID numeric,
SESSION_KEY varchar(64),
OP_START_AT timestamp,
OP_END_AT timestamp,
OP_LEVEL_CODE numeric,
EMERGENCY_OPERATION_FLAG numeric,
ANES_MODE_CODE numeric,
ADMITTED_AT timestamp,
DISCHARGE_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_20_op_item
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
MAHP_DMTS_ID,
SESSION_KEY,
OP_START_AT,
OP_END_AT,
OP_LEVEL_CODE,
EMERGENCY_OPERATION_FLAG,
ANES_MODE_CODE,
ADMITTED_AT,
DISCHARGE_AT
)
SELECT DISTINCT
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
h.MAHP_DMTS_ID,
CAST(
COALESCE(
CAST(mo.order_id AS VARCHAR),
CAST(mo.operating_table AS VARCHAR),
TO_CHAR(mo.operation_start_at,
     'YYYYMMDDHH24MI'),
TO_CHAR(DATE_TRUNC('day',
     mo.operation_performed_at),
     'YYYYMMDD'),
CAST(mo.mahp_dmts_icd_operation_id AS VARCHAR)
) AS VARCHAR
) AS SESSION_KEY,
COALESCE(mo.operation_start_at,
     mo.operation_performed_at) AS OP_START_AT,
COALESCE(mo.operation_end_at,
     mo.operation_start_at,
     mo.operation_performed_at) AS OP_END_AT,
mo.operation_grade_code AS OP_LEVEL_CODE,
mo.emergency_operation_flag AS EMERGENCY_OPERATION_FLAG,
mo.anes_mode_code AS ANES_MODE_CODE,
h.ADMITTED_AT,
h.DISCHARGED_AT AS DISCHARGE_AT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON h.MAHP_ID = m.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation mo
ON mo.mahp_dmts_id = h.MAHP_DMTS_ID
AND mo.hospital_soid = m.HOSPITAL_SOID_SRC
WHERE
COALESCE(mo.is_del,
     0) = 0
AND COALESCE(mo.lake_del_flag,
     0) = 0
AND mo.operation_category_code IN (957347,
     957348);
CREATE INDEX idx_tmp_mahp_qctag_archive_20_op_item_key
ON tmp.tmp_mahp_qctag_archive_20_op_item (MAHP_ID,
     SESSION_KEY);
-- 20-02 手术台次聚合（同院同住院同台次）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_op_agg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_op_agg
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
SESSION_KEY varchar(64),
ADMITTED_AT timestamp,
DISCHARGE_AT timestamp,
SURGERY_START_AT timestamp,
SURGERY_END_AT timestamp,
HOME_EMERG_FLAG numeric,
HOME_L4_FLAG numeric,
HOME_KNOWN_L_FLAG numeric,
LOCAL_FLAG numeric,
NONLOCAL_FLAG numeric,
HOME_NON_EMERG_FLAG numeric,
HOME_NON_L4_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_20_op_agg
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
SESSION_KEY,
ADMITTED_AT,
DISCHARGE_AT,
SURGERY_START_AT,
SURGERY_END_AT,
HOME_EMERG_FLAG,
HOME_L4_FLAG,
HOME_KNOWN_L_FLAG,
LOCAL_FLAG,
NONLOCAL_FLAG,
HOME_NON_EMERG_FLAG,
HOME_NON_L4_FLAG
)
SELECT
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
SESSION_KEY,
MAX(ADMITTED_AT) AS ADMITTED_AT,
MAX(DISCHARGE_AT) AS DISCHARGE_AT,
MIN(OP_START_AT) AS SURGERY_START_AT,
MAX(OP_END_AT) AS SURGERY_END_AT,
MAX(
CASE 
WHEN EMERGENCY_OPERATION_FLAG = 957634 
THEN 1 
ELSE 0 
END) AS HOME_EMERG_FLAG,
MAX(
CASE 
WHEN OP_LEVEL_CODE = 136619 
THEN 1 
ELSE 0 
END) AS HOME_L4_FLAG,
MAX(
CASE 
WHEN OP_LEVEL_CODE IN (64656,
     136617,
     136618,
     136619) 
THEN 1 
ELSE 0 
END) AS HOME_KNOWN_L_FLAG,
MAX(
CASE
WHEN ANES_MODE_CODE IN (136653,
     136658,
     136659)
OR ANES_MODE_CODE BETWEEN 399469315 
AND 399469319
THEN 1
ELSE 0
END
) AS LOCAL_FLAG,
MAX(
CASE
WHEN ANES_MODE_CODE = 64660
OR (ANES_MODE_CODE BETWEEN 136647 
AND 136665 
AND ANES_MODE_CODE NOT IN (136653,
     136658,
     136659))
OR ANES_MODE_CODE BETWEEN 399469295 
AND 399469314
OR ANES_MODE_CODE BETWEEN 399469320 
AND 399469324
THEN 1
ELSE 0
END
) AS NONLOCAL_FLAG,
-- "明确非急诊"：源值存在且不等于急诊码，用于区分"未知"与"明确非急诊"
MAX(
CASE
WHEN EMERGENCY_OPERATION_FLAG IS NOT NULL
AND EMERGENCY_OPERATION_FLAG <> 957634
THEN 1
ELSE 0
END
) AS HOME_NON_EMERG_FLAG,
-- "明确非四级"：手术级别存在且不等于四级码
MAX(
CASE
WHEN OP_LEVEL_CODE IS NOT NULL
AND OP_LEVEL_CODE <> 136619
THEN 1
ELSE 0
END
) AS HOME_NON_L4_FLAG
FROM tmp.tmp_mahp_qctag_archive_20_op_item
GROUP BY
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
SESSION_KEY;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_op_agg_key
ON tmp.tmp_mahp_qctag_archive_20_op_agg (MAHP_ID,
     SESSION_KEY);
-- 20-03 手术申请记录（补充急诊与手术级别属性、手术医嘱项）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_20_plan_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_20_plan_raw
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ITEM_ID numeric,
CLI_ORDER_ID numeric,
SURGERY_STATUS numeric,
SURGERY_CLASS_CODE numeric,
SURGERY_LEVEL_CODE numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_20_plan_raw
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
SURGERY_STATUS,
SURGERY_CLASS_CODE,
SURGERY_LEVEL_CODE
)
SELECT DISTINCT
o.MAHP_ID,
o.MAHP_ID_SRC,
o.HOSPITAL_SOID_SRC,
x.cli_order_item_id,
x.cli_order_id,
x.surgery_status,
x.surgery_class_code,
x.surgery_level_code
FROM tmp.tmp_mahp_qctag_archive_20_op_item o
INNER JOIN ods_win60.inp_surgical_plan x
ON x.encounter_id = o.MAHP_ID_SRC
AND x.hospital_soid = o.HOSPITAL_SOID_SRC
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_plan_raw_key
ON tmp.tmp_mahp_qctag_archive_00_20_plan_raw (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_plan_agg;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_plan_agg
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
PLAN_EMERG_FLAG numeric,
PLAN_NON_EMERG_FLAG numeric,
PLAN_L4_FLAG numeric,
PLAN_KNOWN_L_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_20_plan_agg
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
PLAN_EMERG_FLAG,
PLAN_NON_EMERG_FLAG,
PLAN_L4_FLAG,
PLAN_KNOWN_L_FLAG
)
SELECT
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
MAX(
CASE 
WHEN SURGERY_CLASS_CODE = 138380 
THEN 1 
ELSE 0 
END) AS PLAN_EMERG_FLAG,
MAX(
CASE 
WHEN SURGERY_CLASS_CODE IN (138378,
     138379) 
THEN 1 
ELSE 0 
END) AS PLAN_NON_EMERG_FLAG,
MAX(
CASE 
WHEN SURGERY_LEVEL_CODE = 136619 
THEN 1 
ELSE 0 
END) AS PLAN_L4_FLAG,
MAX(
CASE 
WHEN SURGERY_LEVEL_CODE IN (64656,
     136617,
     136618,
     136619) 
THEN 1 
ELSE 0 
END) AS PLAN_KNOWN_L_FLAG
FROM tmp.tmp_mahp_qctag_archive_00_20_plan_raw
WHERE
SURGERY_STATUS IS NULL
OR SURGERY_STATUS NOT IN (399554717,
     399554718)
GROUP BY
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_plan_agg_key
ON tmp.tmp_mahp_qctag_archive_20_plan_agg (MAHP_ID);
-- 20-04 台次范围（融合申请表急诊与四级属性、局麻判定）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_op_scope;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_op_scope
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
SESSION_KEY varchar(64),
ADMITTED_AT timestamp,
DISCHARGE_AT timestamp,
SURGERY_START_AT timestamp,
SURGERY_END_AT timestamp,
EMERGENCY_FLAG numeric,
LEVEL4_FLAG numeric,
LOCAL_FLAG numeric,
HOME_NON_EMERG_FLAG numeric,
HOME_NON_L4_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_20_op_scope
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
SESSION_KEY,
ADMITTED_AT,
DISCHARGE_AT,
SURGERY_START_AT,
SURGERY_END_AT,
EMERGENCY_FLAG,
LEVEL4_FLAG,
LOCAL_FLAG,
HOME_NON_EMERG_FLAG,
HOME_NON_L4_FLAG
)
SELECT
o.MAHP_ID,
o.MAHP_ID_SRC,
o.HOSPITAL_SOID_SRC,
o.SESSION_KEY,
o.ADMITTED_AT,
o.DISCHARGE_AT,
o.SURGERY_START_AT,
o.SURGERY_END_AT,
CASE
WHEN o.HOME_EMERG_FLAG = 1 
OR p.PLAN_EMERG_FLAG = 1 
THEN 1
WHEN o.HOME_NON_EMERG_FLAG = 1 
OR p.PLAN_NON_EMERG_FLAG = 1 
THEN 0
ELSE -1
END AS EMERGENCY_FLAG,
CASE
WHEN o.HOME_L4_FLAG = 1 
OR p.PLAN_L4_FLAG = 1 
THEN 1
WHEN o.HOME_NON_L4_FLAG = 1 
OR p.PLAN_KNOWN_L_FLAG = 1 
THEN 0
ELSE -1
END AS LEVEL4_FLAG,
CASE
WHEN o.NONLOCAL_FLAG = 1 
THEN 0
WHEN o.LOCAL_FLAG = 1 
THEN 1
ELSE -1
END AS LOCAL_FLAG,
o.HOME_NON_EMERG_FLAG AS HOME_NON_EMERG_FLAG,
o.HOME_NON_L4_FLAG AS HOME_NON_L4_FLAG
FROM tmp.tmp_mahp_qctag_archive_20_op_agg o
LEFT JOIN tmp.tmp_mahp_qctag_archive_20_plan_agg p
ON p.MAHP_ID_SRC = o.MAHP_ID_SRC
AND p.HOSPITAL_SOID_SRC = o.HOSPITAL_SOID_SRC;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_op_scope_key
ON tmp.tmp_mahp_qctag_archive_20_op_scope (MAHP_ID,
     SESSION_KEY);
-- 20-05 手术医嘱证据（手术医嘱类型或手术申请关联医嘱项 排除作废）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_plan_ordi;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_plan_ordi
(
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ITEM_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_20_plan_ordi
(
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ITEM_ID
)
SELECT DISTINCT
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ITEM_ID
FROM tmp.tmp_mahp_qctag_archive_00_20_plan_raw
WHERE
CLI_ORDER_ITEM_ID IS NOT NULL;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_plan_ordi_key
ON tmp.tmp_mahp_qctag_archive_20_plan_ordi (MAHP_ID_SRC,
     HOSPITAL_SOID_SRC,
     CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_20_ord_hit;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_20_ord_hit
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ID numeric,
CS_NAME varchar(256),
ORDER_ITEM_CONTENT varchar(512)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_20_ord_hit
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ID,
CS_NAME,
ORDER_ITEM_CONTENT
)
SELECT DISTINCT
o.MAHP_ID,
o.MAHP_ID_SRC,
o.HOSPITAL_SOID_SRC,
i.cli_order_id,
i.cs_name,
i.order_item_content
FROM tmp.tmp_mahp_qctag_archive_20_op_scope o
INNER JOIN ods_win60.inp_cli_order_item i
ON i.encounter_id = o.MAHP_ID_SRC
AND i.hospital_soid = o.HOSPITAL_SOID_SRC
LEFT JOIN tmp.tmp_mahp_qctag_archive_20_plan_ordi lp
ON lp.MAHP_ID_SRC = i.encounter_id
AND lp.HOSPITAL_SOID_SRC = i.hospital_soid
AND lp.CLI_ORDER_ITEM_ID = i.cli_order_item_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND (
i.cs_type_code = 98103
OR lp.CLI_ORDER_ITEM_ID IS NOT NULL
);
CREATE INDEX idx_tmp_mahp_qctag_archive_20_ord_hit_key
ON tmp.tmp_mahp_qctag_archive_00_20_ord_hit (MAHP_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_20_order_ev;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_20_order_ev
(
MAHP_ID varchar(64),
ORDER_FLAG numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_20_order_ev
(
MAHP_ID,
ORDER_FLAG
)
SELECT
h.MAHP_ID,
MAX(
CASE
WHEN LENGTH(TRIM(h.CS_NAME)) > 0 
AND LENGTH(TRIM(h.ORDER_ITEM_CONTENT)) > 0 
THEN 1
ELSE 0
END
) AS ORDER_FLAG
FROM tmp.tmp_mahp_qctag_archive_00_20_ord_hit h
INNER JOIN ods_win60.inp_cli_order x
ON x.cli_order_id = h.CLI_ORDER_ID
AND x.hospital_soid = h.HOSPITAL_SOID_SRC
AND x.encounter_id = h.MAHP_ID_SRC
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0
AND (
x.cli_order_status IS NULL
OR x.cli_order_status NOT IN (98440,
     399679731)
)
GROUP BY
h.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_order_ev_key
ON tmp.tmp_mahp_qctag_archive_00_20_order_ev (MAHP_ID);
-- 20-06 手术住院有效文书（已提交 非作废 正文非空）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_20_mon;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_20_mon
(
EMR_MRT_MONITOR_ID numeric,
MONITOR_NO varchar(32)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_20_mon
(
EMR_MRT_MONITOR_ID,
MONITOR_NO
)
SELECT
emr_mrt_monitor_id,
emr_mrt_monitor_no
FROM ods_win60.emr_template_monitoring
WHERE
COALESCE(is_del,
     0) = 0
AND COALESCE(lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_mon_key
ON tmp.tmp_mahp_qctag_archive_00_20_mon (EMR_MRT_MONITOR_ID);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_20_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_20_doc
(
MAHP_ID varchar(64),
INP_EMR_SET_ID numeric,
EMR_DOCUMENT_CONCEPT_ID numeric,
MONITOR_NO varchar(32),
DOC_TITLE varchar(256),
COMPLETED_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_20_doc
(
MAHP_ID,
INP_EMR_SET_ID,
EMR_DOCUMENT_CONCEPT_ID,
MONITOR_NO,
DOC_TITLE,
COMPLETED_AT
)
SELECT DISTINCT
o.MAHP_ID,
s.inp_emr_set_id,
s.emr_document_concept_id,
m.MONITOR_NO AS MONITOR_NO,
CAST(LEFT(COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     ''),
     256) AS VARCHAR) AS DOC_TITLE,
COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS COMPLETED_AT
FROM tmp.tmp_mahp_qctag_archive_20_op_scope o
INNER JOIN ods_win60.inpatient_emr_set s
ON s.encounter_id = o.MAHP_ID_SRC
AND s.hospital_soid = o.HOSPITAL_SOID_SRC
INNER JOIN ods_win60.inpatient_emr_content c
ON c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
AND c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_20_mon m
ON m.EMR_MRT_MONITOR_ID = s.inp_mrt_monitor_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND c.inp_emr_content_plain_text IS NOT NULL
AND LENGTH(c.inp_emr_content_plain_text) > 0;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_doc_key
ON tmp.tmp_mahp_qctag_archive_00_20_doc (MAHP_ID);
-- 20-07 文书类型小字典（标准监控码与概念编码）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_doc_type;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_doc_type
(
RULE_KEY varchar(32),
MONITOR_NO varchar(32),
CONCEPT_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_20_doc_type
(
RULE_KEY,
MONITOR_NO,
CONCEPT_ID
)
SELECT 'PRE_SUM',
     'SQTL001',
     399001385
UNION ALL 
SELECT 'PRE_SUM',
     'SQTLJL3',
     -99
UNION ALL 
SELECT 'PRE_SUM',
     'SQXJ004',
     399001383
UNION ALL 
SELECT 'SURG_REC',
     'SSJL003',
     399001282
UNION ALL 
SELECT 'SAFETY',
     'SSHCB01',
     -99
UNION ALL 
SELECT 'SAFETY',
     'SSWHCB5',
     -99
UNION ALL 
SELECT 'PRE_ROUND',
     'SQZDCF5',
     -99
UNION ALL 
SELECT 'RESCUE',
     'QJJL001',
     399001379
UNION ALL 
SELECT 'MDT',
     'SQDXK01',
     -99
UNION ALL 
SELECT 'FIRST_POST',
     'SHSCBC4',
     399001387
UNION ALL 
SELECT 'POST_ROUND',
     'SHZDCF6',
     -99
UNION ALL 
SELECT 'ANES_PRE',
     NULL::VARCHAR,
     399001284
UNION ALL 
SELECT 'ANES_REC',
     NULL::VARCHAR,
     399001286
UNION ALL 
SELECT 'ANES_POST',
     NULL::VARCHAR,
     399001288
UNION ALL 
SELECT 'DAY1',
     'SHBC001',
     399001367
UNION ALL 
SELECT 'DAY2',
     'SHBC002',
     399001367
UNION ALL 
SELECT 'DAY3',
     'SHBC003',
     399001367;
-- 20-08 文书分类（监控码与概念码优先 兼容规范标题识别）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_typed_doc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_typed_doc
(
MAHP_ID varchar(64),
INP_EMR_SET_ID numeric,
COMPLETED_AT timestamp,
RULE_KEY varchar(32)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_20_typed_doc
(
MAHP_ID,
INP_EMR_SET_ID,
COMPLETED_AT,
RULE_KEY
)
SELECT
d.MAHP_ID,
d.INP_EMR_SET_ID,
d.COMPLETED_AT,
t.RULE_KEY
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
INNER JOIN tmp.tmp_mahp_qctag_archive_20_doc_type t
ON d.MONITOR_NO = t.MONITOR_NO
UNION
SELECT
d.MAHP_ID,
d.INP_EMR_SET_ID,
d.COMPLETED_AT,
t.RULE_KEY
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
INNER JOIN tmp.tmp_mahp_qctag_archive_20_doc_type t
ON d.EMR_DOCUMENT_CONCEPT_ID = t.CONCEPT_ID
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'SURG_REC'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.DOC_TITLE LIKE '%手术记录%' 
AND d.DOC_TITLE NOT LIKE '%同意%'
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'PRE_SUM'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.DOC_TITLE LIKE '%术前小结%' 
OR d.DOC_TITLE LIKE '%术前讨论%'
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'FIRST_POST'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.DOC_TITLE LIKE '%术后首次%'
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'SAFETY'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.DOC_TITLE LIKE '%安全核查%'
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'ANES_PRE'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.MONITOR_NO = 'MZQXG01'
OR (d.DOC_TITLE LIKE '%麻醉%' 
AND (d.DOC_TITLE LIKE '%术前%' 
OR d.DOC_TITLE LIKE '%麻醉前%'))
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'ANES_POST'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.DOC_TITLE LIKE '%麻醉%' 
AND (d.DOC_TITLE LIKE '%术后%' 
OR d.DOC_TITLE LIKE '%麻醉后%')
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'ANES_REC'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.MONITOR_NO = 'MZXGJL1'
OR (d.DOC_TITLE LIKE '%麻醉记录%' 
AND d.DOC_TITLE NOT LIKE '%访视%' 
AND d.DOC_TITLE NOT LIKE '%同意%')
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'MDT'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.DOC_TITLE LIKE '%多学科%' 
OR UPPER(d.DOC_TITLE) LIKE '%MDT%'
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'PRE_ROUND'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.EMR_DOCUMENT_CONCEPT_ID = 399001369
OR d.DOC_TITLE LIKE '%术前%查房%'
OR d.DOC_TITLE LIKE '%主刀%查房%'
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'POST_ROUND'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.EMR_DOCUMENT_CONCEPT_ID = 399001369
OR d.DOC_TITLE LIKE '%术后%查房%'
OR d.DOC_TITLE LIKE '%主刀%查房%'
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'DAY1'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.MONITOR_NO = 'SHBC000' 
OR d.EMR_DOCUMENT_CONCEPT_ID IN (399001369,
     399001387)
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'DAY2'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.MONITOR_NO = 'SHBC000' 
OR d.EMR_DOCUMENT_CONCEPT_ID = 399001369
UNION
SELECT d.MAHP_ID,
     d.INP_EMR_SET_ID,
     d.COMPLETED_AT,
     'DAY3'
FROM tmp.tmp_mahp_qctag_archive_00_20_doc d
WHERE d.MONITOR_NO = 'SHBC000' 
OR d.EMR_DOCUMENT_CONCEPT_ID = 399001369;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_typed_doc_key
ON tmp.tmp_mahp_qctag_archive_20_typed_doc (MAHP_ID,
     RULE_KEY);
-- 20-09 按在院自然日与前后时序核验文书到位
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_doc_ok;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_doc_ok
(
MAHP_ID varchar(64),
SESSION_KEY varchar(64),
RULE_KEY varchar(32)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_20_doc_ok
(
MAHP_ID,
SESSION_KEY,
RULE_KEY
)
SELECT DISTINCT
o.MAHP_ID,
o.SESSION_KEY,
t.RULE_KEY
FROM tmp.tmp_mahp_qctag_archive_20_op_scope o
INNER JOIN tmp.tmp_mahp_qctag_archive_20_typed_doc t
ON t.MAHP_ID = o.MAHP_ID
WHERE
-- 时点缺失不得视为"已满足"：必须先有手术起止时点，再按窗口判定
(
t.RULE_KEY <> 'DAY1'
OR (
o.SURGERY_END_AT IS NOT NULL
AND DATE_TRUNC('day',
     t.COMPLETED_AT) = DATE_TRUNC('day',
     o.SURGERY_END_AT) + INTERVAL '1 day'
)
)
AND (
t.RULE_KEY <> 'DAY2'
OR (
o.SURGERY_END_AT IS NOT NULL
AND DATE_TRUNC('day',
     t.COMPLETED_AT) = DATE_TRUNC('day',
     o.SURGERY_END_AT) + INTERVAL '2 day'
)
)
AND (
t.RULE_KEY <> 'DAY3'
OR (
o.SURGERY_END_AT IS NOT NULL
AND DATE_TRUNC('day',
     t.COMPLETED_AT) = DATE_TRUNC('day',
     o.SURGERY_END_AT) + INTERVAL '3 day'
)
)
AND (
t.RULE_KEY <> 'POST_ROUND'
OR (
o.SURGERY_END_AT IS NOT NULL
AND DATE_TRUNC('day',
     t.COMPLETED_AT) >= DATE_TRUNC('day',
     o.SURGERY_END_AT)
AND DATE_TRUNC('day',
     t.COMPLETED_AT) <= DATE_TRUNC('day',
     o.SURGERY_END_AT) + INTERVAL '1 day'
)
)
AND (
t.RULE_KEY <> 'PRE_ROUND'
OR (
o.SURGERY_START_AT IS NOT NULL
AND DATE_TRUNC('day',
     t.COMPLETED_AT) <= DATE_TRUNC('day',
     o.SURGERY_START_AT)
)
);
CREATE INDEX idx_tmp_mahp_qctag_archive_20_doc_ok_key
ON tmp.tmp_mahp_qctag_archive_20_doc_ok (MAHP_ID,
     SESSION_KEY,
     RULE_KEY);
-- 20-10 15 项手术相关记录核查清单
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_rule;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_rule
(
RULE_KEY varchar(32),
DAY_NO integer
) DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_mahp_qctag_archive_20_rule
(
RULE_KEY,
DAY_NO
)
SELECT 'ORDER',
     0
UNION ALL 
SELECT 'PRE_SUM',
     0
UNION ALL 
SELECT 'SURG_REC',
     0
UNION ALL 
SELECT 'SAFETY',
     0
UNION ALL 
SELECT 'PRE_ROUND',
     0
UNION ALL 
SELECT 'RESCUE',
     0
UNION ALL 
SELECT 'MDT',
     0
UNION ALL 
SELECT 'FIRST_POST',
     0
UNION ALL 
SELECT 'DAY1',
     1
UNION ALL 
SELECT 'DAY2',
     2
UNION ALL 
SELECT 'DAY3',
     3
UNION ALL 
SELECT 'POST_ROUND',
     0
UNION ALL 
SELECT 'ANES_REC',
     0
UNION ALL 
SELECT 'ANES_PRE',
     0
UNION ALL 
SELECT 'ANES_POST',
     0;
-- 20-11 逐台逐项判定（1 已满足或不适用 0 缺失）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_req;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_req
(
MAHP_ID varchar(64),
SESSION_KEY varchar(64),
RULE_KEY varchar(32),
CHECK_STATE integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_20_req
(
MAHP_ID,
SESSION_KEY,
RULE_KEY,
CHECK_STATE
)
SELECT
o.MAHP_ID,
o.SESSION_KEY,
r.RULE_KEY,
CAST(
CASE
WHEN r.RULE_KEY = 'ORDER' 
THEN COALESCE(x.ORDER_FLAG,
     0)
WHEN r.RULE_KEY = 'PRE_ROUND' 
AND o.EMERGENCY_FLAG = 1 
THEN 1
WHEN r.RULE_KEY = 'RESCUE' 
AND o.EMERGENCY_FLAG = 0 
THEN 1
WHEN r.RULE_KEY = 'MDT' 
AND o.LEVEL4_FLAG = 0 
THEN 1
WHEN r.RULE_KEY IN ('ANES_REC',
     'ANES_PRE',
     'ANES_POST') 
AND o.LOCAL_FLAG = 1 
THEN 1
WHEN r.DAY_NO > 0
AND o.SURGERY_END_AT IS NOT NULL
AND (DATE_TRUNC('day',
     o.SURGERY_END_AT) + r.DAY_NO * INTERVAL '1 day') > DATE_TRUNC('day',
     o.DISCHARGE_AT)
THEN 1
WHEN de.MAHP_ID IS NOT NULL 
THEN 1
ELSE 0
END AS INTEGER
) AS CHECK_STATE
FROM tmp.tmp_mahp_qctag_archive_20_op_scope o
INNER JOIN tmp.tmp_mahp_qctag_archive_20_rule r
ON r.DAY_NO >= 0
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_20_order_ev x
ON x.MAHP_ID = o.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_20_doc_ok de
ON de.MAHP_ID = o.MAHP_ID
AND de.SESSION_KEY = o.SESSION_KEY
AND de.RULE_KEY = r.RULE_KEY;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_req_key
ON tmp.tmp_mahp_qctag_archive_20_req (MAHP_ID);
-- 20-12 同次住院全部手术全部适用项满足才计完整病历 1 份
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_enc
(
MAHP_ID varchar(64),
ENC_COMPLETE_FLAG integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_20_enc
(
MAHP_ID,
ENC_COMPLETE_FLAG
)
SELECT
MAHP_ID,
CAST(
CASE
WHEN SUM(
CASE 
WHEN CHECK_STATE <> 1 
THEN 1 
ELSE 0 
END) = 0 
THEN 1
ELSE 0
END AS INTEGER
) AS ENC_COMPLETE_FLAG
FROM tmp.tmp_mahp_qctag_archive_20_req
GROUP BY
MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_enc_key
ON tmp.tmp_mahp_qctag_archive_20_enc (MAHP_ID);
-- 20 输出表 手术相关记录完整标志
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_20_surgcomp;
CREATE TABLE tmp.tmp_mahp_qctag_archive_20_surgcomp
(
MAHP_ID varchar(64),
SURG_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_20_surgcomp
(
MAHP_ID,
SURG_COMP_FLAG
)
SELECT
m.MAHP_ID,
MAX(
CASE
WHEN e.ENC_COMPLETE_FLAG = 1 
THEN '98175'
ELSE '98176'
END
) AS SURG_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_20_enc e
ON e.MAHP_ID = m.MAHP_ID
GROUP BY
m.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_20_surgcomp_key
ON tmp.tmp_mahp_qctag_archive_20_surgcomp (MAHP_ID);
-- ============================================================
-- 21 患者抢救记录及时完成率
-- ============================================================
-- 21-01 抢救与心肺复苏诊疗服务小字典（排除新生儿辐射抢救与纯加收项）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_21_cs_dict;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_21_cs_dict
(
CS_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_21_cs_dict
(
CS_ID
)
SELECT DISTINCT
cs_id
FROM ods_win60.clinical_service
WHERE
COALESCE(is_del,
     0) = 0
AND COALESCE(lake_del_flag,
     0) = 0
AND (
(cs_name LIKE '%抢救%' 
AND cs_name NOT LIKE '%新生儿辐射%' 
AND cs_name NOT LIKE '%加收%')
OR (cs_name LIKE '%心肺复苏%' 
AND cs_name NOT LIKE '%加收%')
);
CREATE INDEX idx_tmp_mahp_qctag_archive_21_cs_dict_key
ON tmp.tmp_mahp_qctag_archive_00_21_cs_dict (CS_ID);
-- 21-02 抢救记录监控码小字典
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_21_mon_dict;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_21_mon_dict
(
EMR_MRT_MONITOR_ID numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_21_mon_dict
(
EMR_MRT_MONITOR_ID
)
SELECT DISTINCT
emr_mrt_monitor_id
FROM ods_win60.emr_template_monitoring
WHERE
COALESCE(is_del,
     0) = 0
AND COALESCE(lake_del_flag,
     0) = 0
AND (emr_mrt_monitor_no LIKE '%QJ%' 
OR emr_mrt_monitor_name LIKE '%抢救%');
CREATE INDEX idx_tmp_mahp_qctag_archive_21_mon_dict_key
ON tmp.tmp_mahp_qctag_archive_00_21_mon_dict (EMR_MRT_MONITOR_ID);
-- 21-03 在院期间（含入出院 1 小时补录容差）非作废抢救与心肺复苏父医嘱
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_21_ord_raw;
CREATE TABLE tmp.tmp_mahp_qctag_archive_21_ord_raw
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
CLI_ORDER_ID numeric,
PRESCRIBED_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_21_ord_raw
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
CLI_ORDER_ID,
PRESCRIBED_AT
)
SELECT
h.MAHP_ID,
m.MAHP_ID_SRC,
h.HOSPITAL_SOID_SRC,
o.cli_order_id,
MIN(o.prescribed_at) AS PRESCRIBED_AT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON h.MAHP_ID = m.MAHP_ID
INNER JOIN ods_win60.inp_cli_order_item i
ON i.encounter_id = m.MAHP_ID_SRC
AND i.hospital_soid = m.HOSPITAL_SOID_SRC
INNER JOIN tmp.tmp_mahp_qctag_archive_00_21_cs_dict cs
ON cs.CS_ID = i.cs_id
INNER JOIN ods_win60.inp_cli_order o
ON o.cli_order_id = i.cli_order_id
AND o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.cli_order_status IS NULL 
OR o.cli_order_status NOT IN (98440,
     399679731))
AND (
o.prescribed_at IS NULL
OR (
o.prescribed_at <= h.DISCHARGED_AT + INTERVAL '1 hour'
AND (h.ADMITTED_AT IS NULL 
OR o.prescribed_at >= h.ADMITTED_AT - INTERVAL '1 hour')
)
)
GROUP BY
h.MAHP_ID,
m.MAHP_ID_SRC,
h.HOSPITAL_SOID_SRC,
o.cli_order_id;
CREATE INDEX idx_tmp_mahp_qctag_archive_21_ord_raw_key
ON tmp.tmp_mahp_qctag_archive_21_ord_raw (MAHP_ID);
-- 21-04 6 小时窗口归并同次抢救事件
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_21_ord_ep;
CREATE TABLE tmp.tmp_mahp_qctag_archive_21_ord_ep
(
MAHP_ID varchar(64),
CLI_ORDER_ID numeric,
PRESCRIBED_AT timestamp,
IS_NEW_EP integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_21_ord_ep
(
MAHP_ID,
CLI_ORDER_ID,
PRESCRIBED_AT,
IS_NEW_EP
)
SELECT
MAHP_ID,
CLI_ORDER_ID,
PRESCRIBED_AT,
CAST(
CASE
WHEN LAG(PRESCRIBED_AT) OVER (PARTITION BY MAHP_ID 
ORDER BY PRESCRIBED_AT NULLS FIRST,
     CLI_ORDER_ID) IS NULL
OR PRESCRIBED_AT IS NULL
OR PRESCRIBED_AT > LAG(PRESCRIBED_AT) OVER (PARTITION BY MAHP_ID 
ORDER BY PRESCRIBED_AT NULLS FIRST,
     CLI_ORDER_ID) + INTERVAL '6 hours'
THEN 1
ELSE 0
END AS INTEGER
) AS IS_NEW_EP
FROM tmp.tmp_mahp_qctag_archive_21_ord_raw;
CREATE INDEX idx_tmp_mahp_qctag_archive_21_ord_ep_key
ON tmp.tmp_mahp_qctag_archive_21_ord_ep (MAHP_ID);
-- 21-05 分母住院与 6 小时归并抢救事件数
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_21_denom;
CREATE TABLE tmp.tmp_mahp_qctag_archive_21_denom
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
ADMITTED_AT timestamp,
DISCHARGE_AT timestamp,
RESCUE_EP_CNT numeric
);
INSERT INTO tmp.tmp_mahp_qctag_archive_21_denom
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
ADMITTED_AT,
DISCHARGE_AT,
RESCUE_EP_CNT
)
SELECT
h.MAHP_ID,
m.MAHP_ID_SRC,
h.HOSPITAL_SOID_SRC,
h.ADMITTED_AT,
h.DISCHARGED_AT AS DISCHARGE_AT,
SUM(e.IS_NEW_EP) AS RESCUE_EP_CNT
FROM tmp.tmp_mahp_qctag_archive_main m
INNER JOIN tmp.tmp_mahp_qctag_archive_00_hm h
ON h.MAHP_ID = m.MAHP_ID
INNER JOIN tmp.tmp_mahp_qctag_archive_21_ord_ep e
ON e.MAHP_ID = h.MAHP_ID
GROUP BY
h.MAHP_ID,
m.MAHP_ID_SRC,
h.HOSPITAL_SOID_SRC,
h.ADMITTED_AT,
h.DISCHARGED_AT;
CREATE INDEX idx_tmp_mahp_qctag_archive_21_denom_key
ON tmp.tmp_mahp_qctag_archive_21_denom (MAHP_ID);
-- 21-06 分母住院现存有效抢救记录与当前版本正文非空标识
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_21_emr;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_21_emr
(
MAHP_ID varchar(64),
MAHP_ID_SRC numeric,
HOSPITAL_SOID_SRC numeric,
INP_EMR_SET_ID numeric,
INP_EMR_CONTENT_ID numeric,
COMP_AT timestamp,
HAS_BODY integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_21_emr
(
MAHP_ID,
MAHP_ID_SRC,
HOSPITAL_SOID_SRC,
INP_EMR_SET_ID,
INP_EMR_CONTENT_ID,
COMP_AT,
HAS_BODY
)
SELECT DISTINCT
d.MAHP_ID,
d.MAHP_ID_SRC,
d.HOSPITAL_SOID_SRC,
s.inp_emr_set_id,
c.inp_emr_content_id,
COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS COMP_AT,
CAST(
CASE
WHEN c.inp_emr_content_plain_text IS NOT NULL
AND CHAR_LENGTH(c.inp_emr_content_plain_text) > 0
THEN 1
ELSE 0
END AS INTEGER
) AS HAS_BODY
FROM tmp.tmp_mahp_qctag_archive_21_denom d
INNER JOIN ods_win60.inpatient_emr_set s
ON s.encounter_id = d.MAHP_ID_SRC
AND s.hospital_soid = d.HOSPITAL_SOID_SRC
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_21_mon_dict m
ON m.EMR_MRT_MONITOR_ID = s.inp_mrt_monitor_id
LEFT JOIN ods_win60.inpatient_emr_content c
ON c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
AND c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND (
s.emr_document_concept_id = 399001379
OR m.EMR_MRT_MONITOR_ID IS NOT NULL
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%抢救%'
);
CREATE INDEX idx_tmp_mahp_qctag_archive_21_emr_key
ON tmp.tmp_mahp_qctag_archive_00_21_emr (MAHP_ID,
     INP_EMR_SET_ID);
-- 21-07 数据元 399336629 抢救结束日期时间唯一明确实值
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_00_21_doc_end;
CREATE TABLE tmp.tmp_mahp_qctag_archive_00_21_doc_end
(
MAHP_ID varchar(64),
INP_EMR_SET_ID numeric,
END_CNT numeric,
END_AT timestamp
);
INSERT INTO tmp.tmp_mahp_qctag_archive_00_21_doc_end
(
MAHP_ID,
INP_EMR_SET_ID,
END_CNT,
END_AT
)
SELECT
d.MAHP_ID,
d.INP_EMR_SET_ID,
COUNT(DISTINCT e.data_element_value_date) AS END_CNT,
CASE
WHEN COUNT(DISTINCT e.data_element_value_date) = 1 
THEN MAX(e.data_element_value_date)
END AS END_AT
FROM tmp.tmp_mahp_qctag_archive_00_21_emr d
INNER JOIN ods_win60.inpatient_emr_section s
ON s.inp_emr_set_id = d.INP_EMR_SET_ID
AND s.inp_emr_content_id = d.INP_EMR_CONTENT_ID
AND s.hospital_soid = d.HOSPITAL_SOID_SRC
AND s.encounter_id = d.MAHP_ID_SRC
INNER JOIN ods_win60.inp_emr_section_data_element e
ON e.inp_emr_set_id = s.inp_emr_set_id
AND e.inp_emr_section_id = s.inp_emr_section_id
AND e.hospital_soid = s.hospital_soid
AND e.encounter_id = s.encounter_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND (e.inp_emr_data_element_win_id = '399336629' 
OR e.inp_emr_data_elem_concept_id = 399336629)
AND e.data_element_value_date IS NOT NULL
GROUP BY
d.MAHP_ID,
d.INP_EMR_SET_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_21_doc_end_key
ON tmp.tmp_mahp_qctag_archive_00_21_doc_end (MAHP_ID,
     INP_EMR_SET_ID);
-- 21-08 逐份抢救记录及时性判定
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_21_doc_eval;
CREATE TABLE tmp.tmp_mahp_qctag_archive_21_doc_eval
(
MAHP_ID varchar(64),
INP_EMR_SET_ID numeric,
TIMELY_OK integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_21_doc_eval
(
MAHP_ID,
INP_EMR_SET_ID,
TIMELY_OK
)
SELECT
d.MAHP_ID,
d.INP_EMR_SET_ID,
CAST(
CASE
WHEN d.HAS_BODY = 1
AND d.COMP_AT IS NOT NULL
AND de.END_CNT = 1
AND de.END_AT <= h.DISCHARGE_AT + INTERVAL '2 hours'
AND (h.ADMITTED_AT IS NULL 
OR de.END_AT >= h.ADMITTED_AT - INTERVAL '2 hours')
AND d.COMP_AT >= de.END_AT
AND d.COMP_AT <= de.END_AT + INTERVAL '6 hours'
THEN 1
ELSE 0
END AS INTEGER
) AS TIMELY_OK
FROM tmp.tmp_mahp_qctag_archive_00_21_emr d
INNER JOIN tmp.tmp_mahp_qctag_archive_21_denom h
ON h.MAHP_ID = d.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_00_21_doc_end de
ON de.MAHP_ID = d.MAHP_ID
AND de.INP_EMR_SET_ID = d.INP_EMR_SET_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_21_doc_eval_key
ON tmp.tmp_mahp_qctag_archive_21_doc_eval (MAHP_ID);
-- 21-09 住院粒度判定（现存全部抢救记录均及时且份数不少于 6 小时归并事件数）
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_21_enc;
CREATE TABLE tmp.tmp_mahp_qctag_archive_21_enc
(
MAHP_ID varchar(64),
ENC_COMPLETE_FLAG integer
);
INSERT INTO tmp.tmp_mahp_qctag_archive_21_enc
(
MAHP_ID,
ENC_COMPLETE_FLAG
)
SELECT
h.MAHP_ID,
CAST(
CASE
WHEN COUNT(d.INP_EMR_SET_ID) > 0
AND COUNT(
CASE 
WHEN d.TIMELY_OK = 1 
THEN 1 
END) = COUNT(d.INP_EMR_SET_ID)
AND COUNT(d.INP_EMR_SET_ID) >= h.RESCUE_EP_CNT
THEN 1
ELSE 0
END AS INTEGER
) AS ENC_COMPLETE_FLAG
FROM tmp.tmp_mahp_qctag_archive_21_denom h
LEFT JOIN tmp.tmp_mahp_qctag_archive_21_doc_eval d
ON d.MAHP_ID = h.MAHP_ID
GROUP BY
h.MAHP_ID,
h.RESCUE_EP_CNT;
CREATE INDEX idx_tmp_mahp_qctag_archive_21_enc_key
ON tmp.tmp_mahp_qctag_archive_21_enc (MAHP_ID);
-- 21 输出表 抢救记录及时完成标志
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_21_rescue;
CREATE TABLE tmp.tmp_mahp_qctag_archive_21_rescue
(
MAHP_ID varchar(64),
RESCUE_TREAT_FLAG varchar(8),
RESCUE_COMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_archive_21_rescue
(
MAHP_ID,
RESCUE_TREAT_FLAG,
RESCUE_COMP_FLAG
)
SELECT
m.MAHP_ID,
MAX(
CASE 
WHEN d.MAHP_ID IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END) AS RESCUE_TREAT_FLAG,
MAX(
CASE
WHEN e.ENC_COMPLETE_FLAG = 1 
THEN '98175'
ELSE '98176'
END
) AS RESCUE_COMP_FLAG
FROM tmp.tmp_mahp_qctag_archive_main m
LEFT JOIN tmp.tmp_mahp_qctag_archive_21_denom d
ON d.MAHP_ID = m.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_21_enc e
ON e.MAHP_ID = m.MAHP_ID
GROUP BY
m.MAHP_ID;
CREATE INDEX idx_tmp_mahp_qctag_archive_21_rescue_key
ON tmp.tmp_mahp_qctag_archive_21_rescue (MAHP_ID);
-- >>> frag_tail.sql
-- 99 最终结果层
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_archive_99_final;
CREATE TABLE tmp.tmp_mahp_qctag_archive_99_final
(
MAHP_ID varchar(64),
INPATIENT_COUNT integer,
MAHP_NO varchar(32),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
INPAT_SEQ_NO varchar(64),
MAHP_ARCHIVED_NO varchar(32),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE DATE,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
MAHP_ARCHIVE_AT TIMESTAMP,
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
PRIMARY_DIAG_NAME varchar(2048),
SURGEON_ID varchar(64),
SURGEON_NO varchar(64),
SURGEON_NAME varchar(128),
CTMRI_EXAM_FLAG varchar(8),
CTMRI_COMP_FLAG varchar(8),
PATH_EXAM_FLAG varchar(8),
PATH_COMP_FLAG varchar(8),
BAC_CULTURE_FLAG varchar(8),
BAC_COMP_FLAG varchar(8),
ATB_DRUG_FLAG varchar(8),
ATB_COMP_FLAG varchar(8),
CHEMO_TREAT_FLAG varchar(8),
CHEMO_COMP_FLAG varchar(8),
RADIO_TREAT_FLAG varchar(8),
RADIO_COMP_FLAG varchar(8),
IMPLANT_MAT_FLAG varchar(8),
IMPLANT_COMP_FLAG varchar(8),
BLOOD_USE_FLAG varchar(8),
BLOOD_COMP_FLAG varchar(8),
RESCUE_TREAT_FLAG varchar(8),
RESCUE_COMP_FLAG varchar(8),
IC_SIGN_EXISTS_FLAG varchar(8),
IC_SIGN_COMP_FLAG varchar(8),
SURG_FLAG varchar(8),
SURG_COMP_FLAG varchar(8),
ARCHIVE_FLAG varchar(8),
ARCHIVE_COMP_FLAG varchar(8),
DX_CORR_FLAG varchar(8),
DX_CD_CORR_FLAG varchar(8),
SURG_CORR_FLAG varchar(8),
SURG_CD_CORR_FLAG varchar(8),
MALIG_FLAG varchar(8),
WR_COMP_FLAG varchar(8),
CPY_ERR_FLAG varchar(8),
GRADE_A_FLAG varchar(8),
ADM24H_FLAG varchar(8),
SURG_OPR24H_FLAG varchar(8),
DIS24H_FLAG varchar(8),
FP24H_FLAG varchar(8),
ARCH2D_FLAG varchar(8),
CURRENT_STATUS varchar(64),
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
INSERT INTO tmp.tmp_mahp_qctag_archive_99_final
(
MAHP_ID,
INPATIENT_COUNT,
MAHP_NO,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
INPAT_SEQ_NO,
MAHP_ARCHIVED_NO,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
MAHP_ARCHIVE_AT,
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
SURGEON_ID,
SURGEON_NO,
SURGEON_NAME,
CTMRI_EXAM_FLAG,
CTMRI_COMP_FLAG,
PATH_EXAM_FLAG,
PATH_COMP_FLAG,
BAC_CULTURE_FLAG,
BAC_COMP_FLAG,
ATB_DRUG_FLAG,
ATB_COMP_FLAG,
CHEMO_TREAT_FLAG,
CHEMO_COMP_FLAG,
RADIO_TREAT_FLAG,
RADIO_COMP_FLAG,
IMPLANT_MAT_FLAG,
IMPLANT_COMP_FLAG,
BLOOD_USE_FLAG,
BLOOD_COMP_FLAG,
RESCUE_TREAT_FLAG,
RESCUE_COMP_FLAG,
IC_SIGN_EXISTS_FLAG,
IC_SIGN_COMP_FLAG,
SURG_FLAG,
SURG_COMP_FLAG,
ARCHIVE_FLAG,
ARCHIVE_COMP_FLAG,
DX_CORR_FLAG,
DX_CD_CORR_FLAG,
SURG_CORR_FLAG,
SURG_CD_CORR_FLAG,
MALIG_FLAG,
WR_COMP_FLAG,
CPY_ERR_FLAG,
GRADE_A_FLAG,
ADM24H_FLAG,
SURG_OPR24H_FLAG,
DIS24H_FLAG,
FP24H_FLAG,
ARCH2D_FLAG,
CURRENT_STATUS,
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
b.MAHP_ID AS MAHP_ID,
b.INPATIENT_COUNT AS INPATIENT_COUNT,
b.MAHP_NO AS MAHP_NO,
b.ENCOUNTER_ID AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.INPAT_SEQ_NO AS INPAT_SEQ_NO,
b.MAHP_ARCHIVED_NO AS MAHP_ARCHIVED_NO,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
b.GENDER_NO AS GENDER_NO,
b.GENDER_NAME AS GENDER_NAME,
b.MAHP_ARCHIVE_AT AS MAHP_ARCHIVE_AT,
b.ADMIT_AT AS ADMIT_AT,
b.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
b.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
b.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
b.DISCHARGE_AT AS DISCHARGE_AT,
b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
b.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
b.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
b.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
d.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
d.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
s.SURGEON_ID AS SURGEON_ID,
s.SURGEON_NO AS SURGEON_NO,
s.SURGEON_NAME AS SURGEON_NAME,
COALESCE(ex.CTMRI_EXAM_FLAG,
     '98176') AS CTMRI_EXAM_FLAG,
COALESCE(ct.CTMRI_COMP_FLAG,
     '98176') AS CTMRI_COMP_FLAG,
COALESCE(ex.PATH_EXAM_FLAG,
     '98176') AS PATH_EXAM_FLAG,
COALESCE(pa.PATH_COMP_FLAG,
     '98176') AS PATH_COMP_FLAG,
COALESCE(ba.BAC_CULTURE_FLAG,
     '98176') AS BAC_CULTURE_FLAG,
COALESCE(ba.BAC_COMP_FLAG,
     '98176') AS BAC_COMP_FLAG,
COALESCE(at.ATB_DRUG_FLAG,
     '98176') AS ATB_DRUG_FLAG,
COALESCE(at.ATB_COMP_FLAG,
     '98176') AS ATB_COMP_FLAG,
COALESCE(ch.CHEMO_TREAT_FLAG,
     '98176') AS CHEMO_TREAT_FLAG,
COALESCE(ch.CHEMO_COMP_FLAG,
     '98176') AS CHEMO_COMP_FLAG,
COALESCE(ra.RADIO_TREAT_FLAG,
     '98176') AS RADIO_TREAT_FLAG,
COALESCE(ra.RADIO_COMP_FLAG,
     '98176') AS RADIO_COMP_FLAG,
COALESCE(im.IMPLANT_MAT_FLAG,
     '98176') AS IMPLANT_MAT_FLAG,
COALESCE(im.IMPLANT_COMP_FLAG,
     '98176') AS IMPLANT_COMP_FLAG,
COALESCE(bl.BLOOD_USE_FLAG,
     '98176') AS BLOOD_USE_FLAG,
COALESCE(bl.BLOOD_COMP_FLAG,
     '98176') AS BLOOD_COMP_FLAG,
COALESCE(rs.RESCUE_TREAT_FLAG,
     '98176') AS RESCUE_TREAT_FLAG,
COALESCE(rs.RESCUE_COMP_FLAG,
     '98176') AS RESCUE_COMP_FLAG,
COALESCE(ic.IC_SIGN_EXISTS_FLAG,
     '98176') AS IC_SIGN_EXISTS_FLAG,
COALESCE(ic.IC_SIGN_COMP_FLAG,
     '98176') AS IC_SIGN_COMP_FLAG,
COALESCE(s.SURG_FLAG,
     '98176') AS SURG_FLAG,
COALESCE(sc.SURG_COMP_FLAG,
     '98176') AS SURG_COMP_FLAG,
COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
COALESCE(ac.ARCHIVE_COMP_FLAG,
     '98176') AS ARCHIVE_COMP_FLAG,
COALESCE(d.DX_CORR_FLAG,
     '98176') AS DX_CORR_FLAG,
COALESCE(d.DX_CD_CORR_FLAG,
     '98176') AS DX_CD_CORR_FLAG,
COALESCE(s.SURG_CORR_FLAG,
     '98176') AS SURG_CORR_FLAG,
COALESCE(s.SURG_CD_CORR_FLAG,
     '98176') AS SURG_CD_CORR_FLAG,
COALESCE(d.MALIG_FLAG,
     '98176') AS MALIG_FLAG,
COALESCE(wr.WR_COMP_FLAG,
     '98176') AS WR_COMP_FLAG,
COALESCE(cp.CPY_ERR_FLAG,
     '98176') AS CPY_ERR_FLAG,
COALESCE(gr.GRADE_A_FLAG,
     '98176') AS GRADE_A_FLAG,
COALESCE(h24.ADM24H_FLAG,
     '98176') AS ADM24H_FLAG,
COALESCE(h24.SURG_OPR24H_FLAG,
     '98176') AS SURG_OPR24H_FLAG,
COALESCE(h24.DIS24H_FLAG,
     '98176') AS DIS24H_FLAG,
COALESCE(h24.FP24H_FLAG,
     '98176') AS FP24H_FLAG,
COALESCE(ar.ARCH2D_FLAG,
     '98176') AS ARCH2D_FLAG,
b.CURRENT_STATUS AS CURRENT_STATUS,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
b.CREATED_AT AS CREATED_AT,
b.MODIFIED_AT AS MODIFIED_AT,
b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
b.IS_SYNC AS IS_SYNC,
b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_mahp_qctag_archive_01_base b
LEFT JOIN tmp.tmp_mahp_qctag_archive_02_diag d
ON b.MAHP_ID = d.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_03_surg s
ON b.MAHP_ID = s.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_04_exam ex
ON b.MAHP_ID = ex.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_05_ctmri ct
ON b.MAHP_ID = ct.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_06_path pa
ON b.MAHP_ID = pa.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_07_bac ba
ON b.MAHP_ID = ba.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_08_atb at
ON b.MAHP_ID = at.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_09_chemo ch
ON b.MAHP_ID = ch.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_10_radio ra
ON b.MAHP_ID = ra.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_11_implant im
ON b.MAHP_ID = im.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_12_blood bl
ON b.MAHP_ID = bl.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_13_arch ar
ON b.MAHP_ID = ar.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_14_archcomp ac
ON b.MAHP_ID = ac.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_15_grade gr
ON b.MAHP_ID = gr.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_16_24h h24
ON b.MAHP_ID = h24.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_17_wr wr
ON b.MAHP_ID = wr.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_18_cpy cp
ON b.MAHP_ID = cp.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_19_ic ic
ON b.MAHP_ID = ic.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_20_surgcomp sc
ON b.MAHP_ID = sc.MAHP_ID
LEFT JOIN tmp.tmp_mahp_qctag_archive_21_rescue rs
ON b.MAHP_ID = rs.MAHP_ID
;
CREATE INDEX idx_tmp_mahp_qctag_archive_99_final_key
ON tmp.tmp_mahp_qctag_archive_99_final (MAHP_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.MAHP_QCTAG_ARCHIVE t
USING tmp.tmp_mahp_qctag_archive_main m
WHERE
t.MAHP_ID = m.MAHP_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID;
INSERT INTO public.MAHP_QCTAG_ARCHIVE
(
MAHP_ID,
-- 病案标识
INPATIENT_COUNT,
-- 住院次数
MAHP_NO,
-- 病案号
ENCOUNTER_ID,
-- 就诊标识
ENCOUNTER_TYPE_CODE,
-- 就诊类型代码 术语或枚举：97746
ENCOUNTER_TYPE_NO,
-- 就诊类型编码 术语或枚举：1：门诊，2：急诊，3：体检，4：住院，10：临床试验
ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
INPAT_SEQ_NO,
-- 住院流水号
MAHP_ARCHIVED_NO,
-- 归档号
PERSON_ID,
-- 个人信息标识 注释与示例：关联PERSON表
FULL_NAME,
-- 姓名
BIRTH_DATE,
-- 出生日期
GENDER_CODE,
-- 性别代码 术语或枚举：12535 注释与示例：50601：未知的性别，50602：男性，50603：女性，50604：未说明的性别
GENDER_NO,
-- 性别编码
GENDER_NAME,
-- 性别名称
MAHP_ARCHIVE_AT,
-- 病案归档时间
ADMIT_AT,
-- 入院时间
ADMIT_DEPT_ID,
-- 入院科室标识 注释与示例：关联字典表科室DICT_DEPT
ADMIT_DEPT_NO,
-- 入院科室编码 注释与示例：关联字典表科室DICT_DEPT
ADMIT_DEPT_NAME,
-- 入院科室名称
DISCHARGE_AT,
-- 出院时间
DISCH_DEPT_ID,
-- 出院科室标识 注释与示例：关联字典表科室DICT_DEPT
DISCH_DEPT_NO,
-- 出院科室编码 注释与示例：关联字典表科室DICT_DEPT
DISCH_DEPT_NAME,
-- 出院科室名称
ATTENDING_DOCTOR_ID,
-- 主治医生标识 注释与示例：关联DICT_EMPLOYEE字典-员工代码
ATTENDING_DOCTOR_NO,
-- 主治医生工号 注释与示例：关联DICT_EMPLOYEE字典-员工代码
ATTENDING_DOCTOR_NAME,
-- 主治医生姓名
PRIMARY_DIAG_NO,
-- 主诊断编码 注释与示例：ICD-10编码
PRIMARY_DIAG_NAME,
-- 主诊断名称 注释与示例：ICD-10诊断名称
SURGEON_ID,
-- 主刀医生代码 注释与示例：关联DICT_EMPLOYEE字典-员工代码
SURGEON_NO,
-- 主刀医生编码 注释与示例：关联DICT_EMPLOYEE字典-员工代码
SURGEON_NAME,
-- 主刀医生名称
CTMRI_EXAM_FLAG,
-- CT/MRI检查标志 术语或枚举：98175：是，98176：否
CTMRI_COMP_FLAG,
-- CT/MRI检查记录符合标志 术语或枚举：98175：是，98176：否
PATH_EXAM_FLAG,
-- 病理检查标志 术语或枚举：98175：是，98176：否
PATH_COMP_FLAG,
-- 病理检查记录符合标志 术语或枚举：98175：是，98176：否
BAC_CULTURE_FLAG,
-- 细菌培养检查标志 术语或枚举：98175：是，98176：否
BAC_COMP_FLAG,
-- 细菌培养检查记录符合标志 术语或枚举：98175：是，98176：否
ATB_DRUG_FLAG,
-- 抗菌药物使用标志 术语或枚举：98175：是，98176：否
ATB_COMP_FLAG,
-- 抗菌药物使用记录符合标志 术语或枚举：98175：是，98176：否
CHEMO_TREAT_FLAG,
-- 化学治疗标志 术语或枚举：98175：是，98176：否
CHEMO_COMP_FLAG,
-- 化学治疗记录符合标志 术语或枚举：98175：是，98176：否
RADIO_TREAT_FLAG,
-- 放射治疗标志 术语或枚举：98175：是，98176：否
RADIO_COMP_FLAG,
-- 放射治疗记录符合标志 术语或枚举：98175：是，98176：否
IMPLANT_MAT_FLAG,
-- 植入物使用标志 术语或枚举：98175：是，98176：否
IMPLANT_COMP_FLAG,
-- 植入物相关记录符合标志 术语或枚举：98175：是，98176：否
BLOOD_USE_FLAG,
-- 临床用血标志 术语或枚举：98175：是，98176：否
BLOOD_COMP_FLAG,
-- 临床用血相关记录符合标志 术语或枚举：98175：是，98176：否
RESCUE_TREAT_FLAG,
-- 接受抢救标志 术语或枚举：98175：是，98176：否
RESCUE_COMP_FLAG,
-- 抢救记录及时完成标志 术语或枚举：98175：是，98176：否
IC_SIGN_EXISTS_FLAG,
-- 存在知情同意书签署标志 术语或枚举：98175：是，98176：否
IC_SIGN_COMP_FLAG,
-- 知情同意书规范签署标志 术语或枚举：98175：是，98176：否
SURG_FLAG,
-- 手术标志 术语或枚举：98175：是，98176：否
SURG_COMP_FLAG,
-- 手术记录完整标志 术语或枚举：98175：是，98176：否
ARCHIVE_FLAG,
-- 归档完成标志 术语或枚举：98175：是，98176：否
ARCHIVE_COMP_FLAG,
-- 归档病历内容完整标志 术语或枚举：98175：是，98176：否
DX_CORR_FLAG,
-- 主要诊断填写正确标志 术语或枚举：98175：是，98176：否
DX_CD_CORR_FLAG,
-- 主要诊断编码正确标志 术语或枚举：98175：是，98176：否
SURG_CORR_FLAG,
-- 主要手术填写正确标志 术语或枚举：98175：是，98176：否
SURG_CD_CORR_FLAG,
-- 主要手术编码正确标志 术语或枚举：98175：是，98176：否
MALIG_FLAG,
-- 恶性肿瘤诊断标志 术语或枚举：98175：是，98176：否
WR_COMP_FLAG,
-- 医师查房记录完整标志 术语或枚举：98175：是，98176：否
CPY_ERR_FLAG,
-- 不合理复制病历内容标志 术语或枚举：98175：是，98176：否
GRADE_A_FLAG,
-- 甲级病历标志 术语或枚举：98175：是，98176：否
ADM24H_FLAG,
-- 入院记录24小时内完成标志 术语或枚举：98175：是，98176：否
SURG_OPR24H_FLAG,
-- 手术记录24小时内完成标志 术语或枚举：98175：是，98176：否
DIS24H_FLAG,
-- 出院记录24小时内完成标志 术语或枚举：98175：是，98176：否
FP24H_FLAG,
-- 病案首页24小时内完成标志 术语或枚举：98175：是，98176：否
ARCH2D_FLAG,
-- 2个工作日内归档完成标志 术语或枚举：98175：是，98176：否
CURRENT_STATUS,
-- 当前记录状态 术语或枚举：1：启用；2：停用
HOSP_SCOPE_SOID,
-- 医疗机构SOID 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
HOSPITAL_SOID,
-- 医院SOID 注释与示例：填写业务数据所属院区或医疗机构，能区分院区填院区，不能区分填医疗机构ID。
SYS_SOID,
-- 系统SOID
IS_DEL,
-- 逻辑删除
CREATED_AT,
-- 创建日期时间
MODIFIED_AT,
-- 最后修改日期时间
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
LOCAL_TABLE_CREATED_AT
-- 本地表创建时间
)
SELECT
f.MAHP_ID AS MAHP_ID,
-- 病案标识
f.INPATIENT_COUNT AS INPATIENT_COUNT,
-- 住院次数
f.MAHP_NO AS MAHP_NO,
-- 病案号
f.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
-- 就诊类型代码 术语或枚举：97746
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
-- 就诊类型编码 术语或枚举：1：门诊，2：急诊，3：体检，4：住院，10：临床试验
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
f.INPAT_SEQ_NO AS INPAT_SEQ_NO,
-- 住院流水号
f.MAHP_ARCHIVED_NO AS MAHP_ARCHIVED_NO,
-- 归档号
f.PERSON_ID AS PERSON_ID,
-- 个人信息标识 注释与示例：关联PERSON表
f.FULL_NAME AS FULL_NAME,
-- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
-- 出生日期
f.GENDER_CODE AS GENDER_CODE,
-- 性别代码 术语或枚举：12535 注释与示例：50601：未知的性别，50602：男性，50603：女性，50604：未说明的性别
f.GENDER_NO AS GENDER_NO,
-- 性别编码
f.GENDER_NAME AS GENDER_NAME,
-- 性别名称
f.MAHP_ARCHIVE_AT AS MAHP_ARCHIVE_AT,
-- 病案归档时间
f.ADMIT_AT AS ADMIT_AT,
-- 入院时间
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
-- 入院科室标识 注释与示例：关联字典表科室DICT_DEPT
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
-- 入院科室编码 注释与示例：关联字典表科室DICT_DEPT
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
-- 入院科室名称
f.DISCHARGE_AT AS DISCHARGE_AT,
-- 出院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
-- 出院科室标识 注释与示例：关联字典表科室DICT_DEPT
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
-- 出院科室编码 注释与示例：关联字典表科室DICT_DEPT
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
-- 出院科室名称
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
-- 主治医生标识 注释与示例：关联DICT_EMPLOYEE字典-员工代码
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
-- 主治医生工号 注释与示例：关联DICT_EMPLOYEE字典-员工代码
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
-- 主治医生姓名
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
-- 主诊断编码 注释与示例：ICD-10编码
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
-- 主诊断名称 注释与示例：ICD-10诊断名称
f.SURGEON_ID AS SURGEON_ID,
-- 主刀医生代码 注释与示例：关联DICT_EMPLOYEE字典-员工代码
f.SURGEON_NO AS SURGEON_NO,
-- 主刀医生编码 注释与示例：关联DICT_EMPLOYEE字典-员工代码
f.SURGEON_NAME AS SURGEON_NAME,
-- 主刀医生名称
f.CTMRI_EXAM_FLAG AS CTMRI_EXAM_FLAG,
-- CT/MRI检查标志 术语或枚举：98175：是，98176：否
f.CTMRI_COMP_FLAG AS CTMRI_COMP_FLAG,
-- CT/MRI检查记录符合标志 术语或枚举：98175：是，98176：否
f.PATH_EXAM_FLAG AS PATH_EXAM_FLAG,
-- 病理检查标志 术语或枚举：98175：是，98176：否
f.PATH_COMP_FLAG AS PATH_COMP_FLAG,
-- 病理检查记录符合标志 术语或枚举：98175：是，98176：否
f.BAC_CULTURE_FLAG AS BAC_CULTURE_FLAG,
-- 细菌培养检查标志 术语或枚举：98175：是，98176：否
f.BAC_COMP_FLAG AS BAC_COMP_FLAG,
-- 细菌培养检查记录符合标志 术语或枚举：98175：是，98176：否
f.ATB_DRUG_FLAG AS ATB_DRUG_FLAG,
-- 抗菌药物使用标志 术语或枚举：98175：是，98176：否
f.ATB_COMP_FLAG AS ATB_COMP_FLAG,
-- 抗菌药物使用记录符合标志 术语或枚举：98175：是，98176：否
f.CHEMO_TREAT_FLAG AS CHEMO_TREAT_FLAG,
-- 化学治疗标志 术语或枚举：98175：是，98176：否
f.CHEMO_COMP_FLAG AS CHEMO_COMP_FLAG,
-- 化学治疗记录符合标志 术语或枚举：98175：是，98176：否
f.RADIO_TREAT_FLAG AS RADIO_TREAT_FLAG,
-- 放射治疗标志 术语或枚举：98175：是，98176：否
f.RADIO_COMP_FLAG AS RADIO_COMP_FLAG,
-- 放射治疗记录符合标志 术语或枚举：98175：是，98176：否
f.IMPLANT_MAT_FLAG AS IMPLANT_MAT_FLAG,
-- 植入物使用标志 术语或枚举：98175：是，98176：否
f.IMPLANT_COMP_FLAG AS IMPLANT_COMP_FLAG,
-- 植入物相关记录符合标志 术语或枚举：98175：是，98176：否
f.BLOOD_USE_FLAG AS BLOOD_USE_FLAG,
-- 临床用血标志 术语或枚举：98175：是，98176：否
f.BLOOD_COMP_FLAG AS BLOOD_COMP_FLAG,
-- 临床用血相关记录符合标志 术语或枚举：98175：是，98176：否
f.RESCUE_TREAT_FLAG AS RESCUE_TREAT_FLAG,
-- 接受抢救标志 术语或枚举：98175：是，98176：否
f.RESCUE_COMP_FLAG AS RESCUE_COMP_FLAG,
-- 抢救记录及时完成标志 术语或枚举：98175：是，98176：否
f.IC_SIGN_EXISTS_FLAG AS IC_SIGN_EXISTS_FLAG,
-- 存在知情同意书签署标志 术语或枚举：98175：是，98176：否
f.IC_SIGN_COMP_FLAG AS IC_SIGN_COMP_FLAG,
-- 知情同意书规范签署标志 术语或枚举：98175：是，98176：否
f.SURG_FLAG AS SURG_FLAG,
-- 手术标志 术语或枚举：98175：是，98176：否
f.SURG_COMP_FLAG AS SURG_COMP_FLAG,
-- 手术记录完整标志 术语或枚举：98175：是，98176：否
f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
-- 归档完成标志 术语或枚举：98175：是，98176：否
f.ARCHIVE_COMP_FLAG AS ARCHIVE_COMP_FLAG,
-- 归档病历内容完整标志 术语或枚举：98175：是，98176：否
f.DX_CORR_FLAG AS DX_CORR_FLAG,
-- 主要诊断填写正确标志 术语或枚举：98175：是，98176：否
f.DX_CD_CORR_FLAG AS DX_CD_CORR_FLAG,
-- 主要诊断编码正确标志 术语或枚举：98175：是，98176：否
f.SURG_CORR_FLAG AS SURG_CORR_FLAG,
-- 主要手术填写正确标志 术语或枚举：98175：是，98176：否
f.SURG_CD_CORR_FLAG AS SURG_CD_CORR_FLAG,
-- 主要手术编码正确标志 术语或枚举：98175：是，98176：否
f.MALIG_FLAG AS MALIG_FLAG,
-- 恶性肿瘤诊断标志 术语或枚举：98175：是，98176：否
f.WR_COMP_FLAG AS WR_COMP_FLAG,
-- 医师查房记录完整标志 术语或枚举：98175：是，98176：否
f.CPY_ERR_FLAG AS CPY_ERR_FLAG,
-- 不合理复制病历内容标志 术语或枚举：98175：是，98176：否
f.GRADE_A_FLAG AS GRADE_A_FLAG,
-- 甲级病历标志 术语或枚举：98175：是，98176：否
f.ADM24H_FLAG AS ADM24H_FLAG,
-- 入院记录24小时内完成标志 术语或枚举：98175：是，98176：否
f.SURG_OPR24H_FLAG AS SURG_OPR24H_FLAG,
-- 手术记录24小时内完成标志 术语或枚举：98175：是，98176：否
f.DIS24H_FLAG AS DIS24H_FLAG,
-- 出院记录24小时内完成标志 术语或枚举：98175：是，98176：否
f.FP24H_FLAG AS FP24H_FLAG,
-- 病案首页24小时内完成标志 术语或枚举：98175：是，98176：否
f.ARCH2D_FLAG AS ARCH2D_FLAG,
-- 2个工作日内归档完成标志 术语或枚举：98175：是，98176：否
f.CURRENT_STATUS AS CURRENT_STATUS,
-- 当前记录状态 术语或枚举：1：启用；2：停用
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 医疗机构SOID 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
f.HOSPITAL_SOID AS HOSPITAL_SOID,
-- 医院SOID 注释与示例：填写业务数据所属院区或医疗机构，能区分院区填院区，不能区分填医疗机构ID。
f.SYS_SOID AS SYS_SOID,
-- 系统SOID
f.IS_DEL AS IS_DEL,
-- 逻辑删除
f.CREATED_AT AS CREATED_AT,
-- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
-- 最后修改日期时间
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
-- 本地表创建时间
FROM tmp.tmp_mahp_qctag_archive_99_final f;
```

## 子作业 2 (job500790493769623557 - MAHP_QCTAG_HRC_60)

目标表：PUBLIC.MAHP_QCTAG_HRC


```sql
-- ============================================================
-- MAHP_QCTAG_HRC 病案管理专业 HDW 抽取脚本
-- 目标表: public.MAHP_QCTAG_HRC（病案管理_人员配置统计）
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60）
-- 目标库: public
-- 规则: _HRC 按快照重建且 STAT_DATE_AT 取 CURRENT_DATE - 1；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_病案管理ODS_SQL补全.xlsx 病案管理!U6、U8、U9、U11、U12、U14（ODS_SQL 列）
-- 目标契约: HOSPITAL_HDW_GA2604 public.mahp_qctag_hrc，现场 34 字段，主键 report_detail_id + stat_date_at + hosp_scope_soid + sys_soid
-- ============================================================
-- 指标口径实现（ODS_SQL 列逐条对应）:
-- IP_ADMIN_FLAG 住院病案管理人员标志 U6、U8 启用且名称含病案的组织关联全员，缺入职日期时按离职黑名单兜底为 DATE '1900-01-01'
-- OP_ADMIN_FLAG 门诊病案管理人员标志 U9、U11 同上，缺入职日期时仅在职白名单 152437、399575142、399575143、399575144 兜底
-- CODER_FLAG 病案编码人员标志 U12、U14 USER_X_APP_ROLE.APP_ROLE_CODE = 399692944（ma08 病案编码录入员）且授权在快照日有效，ODS_SQL 明确不要求属病案科
-- ACTUAL_WORK_DURATION 实际工作月数 U6、U8、U9、U11 按快照日所在自然月，入离职日期与统计月取交集折算人月，入离职当天均计入，整月计 1 人月
-- ============================================================
-- SNAPSHOT_DECISION: 本表为 _HRC 快照表，按通用模板第 13 节不设 lake_modified_at 增量水位。
-- STAT_DATE_AT 统一取 TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')，最终 DELETE 先按该快照日清理本系统旧行，再整批重建。
-- ============================================================
-- SCOPE_DECISION: 行集按两段人员口径合并。
-- 第一段为启用且名称含病案的组织（ODS_SQL 已取消 ORG_TYPE_CODE 限制）关联的全员，缺入职日期时按住院离职黑名单兜底。
-- 第二段为持 ma08 病案编码角色且在快照日有效的员工，缺入职日期时按在职白名单兜底。
-- 因 ODS_SQL 明确编码人员分母不要求属病案科，非病案科室的编码人员以其所在科室单独成行，
-- 该行 IP_ADMIN_FLAG、OP_ADMIN_FLAG 输出 98176，由 CODER_FLAG 区分。
-- 目标表含科室字段，人员与科室按科室逐行展开，同一人多科室时各成一行，与目标粒度一致。
-- ============================================================
-- ORG_DECISION: 人员主表只有 hospital_soid，无独立院区字段。HOSPITAL_AREA_ID、HOSPITAL_AREA_NO 保留源机构编码文本，
-- HOSP_SCOPE_SOID 与 HOSPITAL_SOID 同源取 public.basedata_organization.id，未映射时统一回退 '1'。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_hrc_main;
CREATE TABLE tmp.tmp_mahp_qctag_hrc_main
(
report_detail_id varchar(64),
employee_id numeric,
org_id numeric,
hospital_soid numeric,
hospital_soid_text varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_hrc_main
(
report_detail_id,
employee_id,
org_id,
hospital_soid,
hospital_soid_text
)
SELECT DISTINCT
MD5(CAST(A.employee_id AS VARCHAR) || '|' || CAST(OXE.org_id AS VARCHAR) || '|' || CAST(A.hospital_soid AS VARCHAR) || '|' || TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') || '|' || 'WIN60') AS report_detail_id,
A.employee_id AS employee_id,
OXE.org_id AS org_id,
A.hospital_soid AS hospital_soid,
CAST(A.hospital_soid AS VARCHAR) AS hospital_soid_text
FROM ods_win60.employee_info A
INNER JOIN ods_win60.organization_x_employee OXE
ON OXE.employee_id = A.employee_id
AND OXE.hospital_soid = A.hospital_soid
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = OXE.org_id
AND DEPT.hospital_soid = A.hospital_soid
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
AND COALESCE(OXE.is_del,
     0) = 0
AND COALESCE(OXE.lake_del_flag,
     0) = 0
AND COALESCE(DEPT.is_del,
     0) = 0
AND COALESCE(DEPT.lake_del_flag,
     0) = 0
AND DEPT.org_status = 98360
AND DEPT.org_name LIKE '%病案%'
AND (
A.personal_work_start_date IS NOT NULL
OR (
A.employee_status = 98360
AND (
A.employment_status IS NULL
OR A.employment_status NOT IN (152438,
     152439,
     399575145,
     399575146,
     399575147,
     399575148,
     399575149,
     399575150,
     399681125,
     399915412)
)
)
)
AND (
A.personal_work_start_date IS NULL
OR CAST(A.personal_work_start_date AS DATE) <= CURRENT_DATE - 1
)
AND (
A.personal_work_end_date IS NULL
OR CAST(A.personal_work_end_date AS DATE) >= CURRENT_DATE - 1
)
UNION
SELECT DISTINCT
MD5(CAST(A.employee_id AS VARCHAR) || '|' || CAST(OXE.org_id AS VARCHAR) || '|' || CAST(A.hospital_soid AS VARCHAR) || '|' || TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') || '|' || 'WIN60') AS report_detail_id,
A.employee_id AS employee_id,
OXE.org_id AS org_id,
A.hospital_soid AS hospital_soid,
CAST(A.hospital_soid AS VARCHAR) AS hospital_soid_text
FROM ods_win60.employee_info A
INNER JOIN ods_win60.user_x_app_role R
ON R.user_id = A.user_id
AND R.hospital_soid = A.hospital_soid
INNER JOIN ods_win60.organization_x_employee OXE
ON OXE.employee_id = A.employee_id
AND OXE.hospital_soid = A.hospital_soid
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = OXE.org_id
AND DEPT.hospital_soid = A.hospital_soid
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
AND COALESCE(R.is_del,
     0) = 0
AND COALESCE(R.lake_del_flag,
     0) = 0
AND R.app_role_code = 399692944
AND (
R.activated_at IS NULL
OR R.activated_at < CURRENT_DATE
)
AND (
R.deactivated_at IS NULL
OR R.deactivated_at >= CURRENT_DATE - 1
)
AND COALESCE(OXE.is_del,
     0) = 0
AND COALESCE(OXE.lake_del_flag,
     0) = 0
AND COALESCE(DEPT.is_del,
     0) = 0
AND COALESCE(DEPT.lake_del_flag,
     0) = 0
AND DEPT.org_status = 98360
AND (
A.personal_work_start_date IS NOT NULL
OR (
A.employee_status = 98360
AND (
A.employment_status IS NULL
OR A.employment_status IN (152437,
     399575142,
     399575143,
     399575144)
)
)
)
AND (
A.personal_work_start_date IS NULL
OR CAST(A.personal_work_start_date AS DATE) <= CURRENT_DATE - 1
)
AND (
A.personal_work_end_date IS NULL
OR CAST(A.personal_work_end_date AS DATE) >= CURRENT_DATE - 1
)
;
DROP INDEX IF EXISTS tmp.idx_tmp_mahp_qctag_hrc_main_key;
CREATE INDEX idx_tmp_mahp_qctag_hrc_main_key
ON tmp.tmp_mahp_qctag_hrc_main
(
report_detail_id
);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_hrc_01_base;
CREATE TABLE tmp.tmp_mahp_qctag_hrc_01_base
(
report_detail_id varchar(64),
stat_date_at varchar(8),
stat_dat_ver timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
employee_id varchar(64),
employee_no varchar(64),
employee_name varchar(128),
empl_type_code varchar(64),
empl_type_no varchar(64),
empl_type_name varchar(128),
actual_work_duration numeric(9,
    2),
dept_case_flag varchar(8),
op_ok_flag varchar(8),
active_flag varchar(8),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64)
);
-- 按 report_detail_id + 机构 聚合：employee_info / organization_x_employee / organization 任一源表同键多行时
-- 只保留一行（取值取 MAX），避免目标主键 (REPORT_DETAIL_ID,
     STAT_DATE_AT,
     HOSP_SCOPE_SOID,
     SYS_SOID) 冲突
INSERT INTO tmp.tmp_mahp_qctag_hrc_01_base
(
report_detail_id,
stat_date_at,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
employee_id,
employee_no,
employee_name,
empl_type_code,
empl_type_no,
empl_type_name,
actual_work_duration,
dept_case_flag,
op_ok_flag,
active_flag,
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
m.report_detail_id AS report_detail_id,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS stat_date_at,
MAX(GREATEST(A.lake_modified_at,
     OXE.lake_modified_at,
     DEPT.lake_modified_at)) AS stat_dat_ver,
CAST(MAX(DEPT.org_id) AS VARCHAR(64)) AS dept_id,
CAST(LEFT(MAX(DEPT.org_no),
     32) AS VARCHAR(32)) AS dept_no,
CAST(LEFT(MAX(DEPT.org_name),
     64) AS VARCHAR(64)) AS dept_name,
CAST(MAX(A.employee_id) AS VARCHAR(64)) AS employee_id,
CAST(MAX(A.employee_no) AS VARCHAR(64)) AS employee_no,
CAST(LEFT(MAX(A.employee_name),
     128) AS VARCHAR(128)) AS employee_name,
CAST(MAX(A.employment_type_code) AS VARCHAR(64)) AS empl_type_code,
CAST(MAX(emp_type_vs.value_no) AS VARCHAR(64)) AS empl_type_no,
CAST(MAX(emp_type_vs.value_desc) AS VARCHAR(128)) AS empl_type_name,
MAX(ROUND(
CAST(
(
LEAST(
COALESCE(CAST(A.personal_work_end_date AS DATE),
     CAST(CAST(DATE_TRUNC('month',
     CURRENT_DATE - 1) AS DATE) + INTERVAL '1 month' AS DATE) - 1),
CAST(CAST(DATE_TRUNC('month',
     CURRENT_DATE - 1) AS DATE) + INTERVAL '1 month' AS DATE) - 1
)
- GREATEST(
COALESCE(CAST(A.personal_work_start_date AS DATE),
     DATE '1900-01-01'),
CAST(DATE_TRUNC('month',
     CURRENT_DATE - 1) AS DATE)
)
+ 1
) AS NUMERIC
)
/ (
CAST(CAST(DATE_TRUNC('month',
     CURRENT_DATE - 1) AS DATE) + INTERVAL '1 month' AS DATE)
- CAST(DATE_TRUNC('month',
     CURRENT_DATE - 1) AS DATE)
)
,
     2)) AS actual_work_duration,
MAX(
CASE
WHEN DEPT.org_name LIKE '%病案%' 
THEN '98175'
ELSE '98176'
END) AS dept_case_flag,
MAX(
CASE
WHEN DEPT.org_name LIKE '%病案%'
AND (
A.personal_work_start_date IS NOT NULL
OR (
A.employee_status = 98360
AND (
A.employment_status IS NULL
OR A.employment_status IN (152437,
     399575142,
     399575143,
     399575144)
)
)
)
THEN '98175'
ELSE '98176'
END) AS op_ok_flag,
MAX(
CASE
WHEN COALESCE(CAST(A.personal_work_start_date AS DATE),
     DATE '1900-01-01') <= CURRENT_DATE - 1
AND (
A.personal_work_end_date IS NULL
OR CAST(A.personal_work_end_date AS DATE) >= CURRENT_DATE - 1
)
THEN '98175'
ELSE '98176'
END) AS active_flag,
MAX(m.hospital_soid_text) AS hospital_area_id,
MAX(m.hospital_soid_text) AS hospital_area_no,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hospital_soid,
'WIN60' AS sys_soid,
MAX(A.created_at) AS created_at,
MAX(A.modified_at) AS modified_at,
CAST(MAX(A.lake_modified_at) AS VARCHAR(64)) AS source_table_created_at
FROM tmp.tmp_mahp_qctag_hrc_main m
INNER JOIN ods_win60.employee_info A
ON m.employee_id = A.employee_id
AND m.hospital_soid = A.hospital_soid
INNER JOIN ods_win60.organization_x_employee OXE
ON OXE.employee_id = A.employee_id
AND OXE.hospital_soid = A.hospital_soid
AND m.org_id = OXE.org_id
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = OXE.org_id
AND DEPT.hospital_soid = A.hospital_soid
LEFT JOIN public.value_set emp_type_vs
ON CAST(A.employment_type_code AS VARCHAR) = emp_type_vs.value_id
LEFT JOIN public.basedata_organization org
ON m.hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(OXE.is_del,
     0) = 0
AND COALESCE(DEPT.is_del,
     0) = 0
GROUP BY
m.report_detail_id,
org.id
;
DROP INDEX IF EXISTS tmp.idx_tmp_mahp_qctag_hrc_01_base_key;
CREATE INDEX idx_tmp_mahp_qctag_hrc_01_base_key
ON tmp.tmp_mahp_qctag_hrc_01_base
(
report_detail_id
);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_hrc_02_coder;
CREATE TABLE tmp.tmp_mahp_qctag_hrc_02_coder
(
report_detail_id varchar(64),
coder_flag varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_hrc_02_coder
(
report_detail_id,
coder_flag
)
SELECT DISTINCT
m.report_detail_id AS report_detail_id,
'98175' AS coder_flag
FROM tmp.tmp_mahp_qctag_hrc_main m
INNER JOIN ods_win60.employee_info A
ON m.employee_id = A.employee_id
AND m.hospital_soid = A.hospital_soid
INNER JOIN ods_win60.user_x_app_role R
ON R.user_id = A.user_id
AND R.hospital_soid = A.hospital_soid
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(R.is_del,
     0) = 0
AND COALESCE(R.lake_del_flag,
     0) = 0
AND R.app_role_code = 399692944
AND (
R.activated_at IS NULL
OR R.activated_at < CURRENT_DATE
)
AND (
R.deactivated_at IS NULL
OR R.deactivated_at >= CURRENT_DATE - 1
)
;
DROP INDEX IF EXISTS tmp.idx_tmp_mahp_qctag_hrc_02_coder_key;
CREATE INDEX idx_tmp_mahp_qctag_hrc_02_coder_key
ON tmp.tmp_mahp_qctag_hrc_02_coder
(
report_detail_id
);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_hrc_99_final;
CREATE TABLE tmp.tmp_mahp_qctag_hrc_99_final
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
employee_id varchar(64),
employee_no varchar(64),
employee_name varchar(128),
empl_type_code varchar(64),
empl_type_no varchar(64),
empl_type_name varchar(128),
actual_work_duration numeric(9,
    2),
ip_admin_flag varchar(8),
op_admin_flag varchar(8),
coder_flag varchar(8),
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
INSERT INTO tmp.tmp_mahp_qctag_hrc_99_final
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
employee_id,
employee_no,
employee_name,
empl_type_code,
empl_type_no,
empl_type_name,
actual_work_duration,
ip_admin_flag,
op_admin_flag,
coder_flag,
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
b.report_detail_id AS report_detail_id,
b.stat_date_at AS stat_date_at,
'01' AS stat_type_no,
'日报' AS stat_type_name,
'EMPLOYEE_INFO' AS stat_source_no,
'员工基础信息' AS stat_source_name,
b.stat_dat_ver AS stat_dat_ver,
b.dept_id AS dept_id,
b.dept_no AS dept_no,
b.dept_name AS dept_name,
b.employee_id AS employee_id,
b.employee_no AS employee_no,
b.employee_name AS employee_name,
b.empl_type_code AS empl_type_code,
b.empl_type_no AS empl_type_no,
b.empl_type_name AS empl_type_name,
b.actual_work_duration AS actual_work_duration,
b.dept_case_flag AS ip_admin_flag,
b.op_ok_flag AS op_admin_flag,
COALESCE(c.coder_flag,
     '98176') AS coder_flag,
b.hospital_area_id AS hospital_area_id,
b.hospital_area_no AS hospital_area_no,
b.hosp_scope_soid AS hosp_scope_soid,
b.hospital_soid AS hospital_soid,
b.sys_soid AS sys_soid,
CAST(0 AS SMALLINT) AS is_del,
b.created_at AS created_at,
b.modified_at AS modified_at,
'WIN60' AS sys_data_source,
'0' AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
b.source_table_created_at AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_mahp_qctag_hrc_01_base b
LEFT JOIN tmp.tmp_mahp_qctag_hrc_02_coder c
ON b.report_detail_id = c.report_detail_id
WHERE
b.active_flag = '98175'
;
DELETE 
FROM public.MAHP_QCTAG_HRC
WHERE
STAT_DATE_AT = TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')
AND SYS_SOID = 'WIN60'
;
INSERT INTO public.MAHP_QCTAG_HRC
(
REPORT_DETAIL_ID,
STAT_DATE_AT,
STAT_TYPE_NO,
STAT_TYPE_NAME,
STAT_SOURCE_NO,
STAT_SOURCE_NAME,
STAT_DAT_VER,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
EMPLOYEE_ID,
EMPLOYEE_NO,
EMPLOYEE_NAME,
EMPL_TYPE_CODE,
EMPL_TYPE_NO,
EMPL_TYPE_NAME,
ACTUAL_WORK_DURATION,
IP_ADMIN_FLAG,
OP_ADMIN_FLAG,
CODER_FLAG,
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
f.report_detail_id AS REPORT_DETAIL_ID,
     -- 统计明细ID，员工+科室+快照日+系统MD5
f.stat_date_at AS STAT_DATE_AT,
     -- 统计日期，取快照日 CURRENT_DATE - 1
f.stat_type_no AS STAT_TYPE_NO,
     -- 统计类型编号，01 为日报
f.stat_type_name AS STAT_TYPE_NAME,
     -- 统计类型名称
f.stat_source_no AS STAT_SOURCE_NO,
     -- 统计来源编号
f.stat_source_name AS STAT_SOURCE_NAME,
     -- 统计来源名称
f.stat_dat_ver AS STAT_DAT_VER,
     -- 统计数据版本时间，取参与源表 lake_modified_at 最大值
f.dept_id AS DEPT_ID,
     -- 科室ID，取组织字典 org_id
f.dept_no AS DEPT_NO,
     -- 科室编号，取组织字典 org_no
f.dept_name AS DEPT_NAME,
     -- 科室名称，取组织字典 org_name
f.employee_id AS EMPLOYEE_ID,
     -- 员工ID
f.employee_no AS EMPLOYEE_NO,
     -- 员工编号
f.employee_name AS EMPLOYEE_NAME,
     -- 员工姓名
f.empl_type_code AS EMPL_TYPE_CODE,
     -- 员工类型代码，取员工在职类别代码
f.empl_type_no AS EMPL_TYPE_NO,
     -- 员工类型编号，取公共值域 value_no
f.empl_type_name AS EMPL_TYPE_NAME,
     -- 员工类型名称，取公共值域 value_desc
f.actual_work_duration AS ACTUAL_WORK_DURATION,
     -- 实际工作时长/人月，按快照日所在自然月折算
f.ip_admin_flag AS IP_ADMIN_FLAG,
     -- 住院病案管理人员标志，98175=是，98176=否
f.op_admin_flag AS OP_ADMIN_FLAG,
     -- 门诊病案管理人员标志，98175=是，98176=否
f.coder_flag AS CODER_FLAG,
     -- 病案编码人员标志，98175=是，98176=否
f.hospital_area_id AS HOSPITAL_AREA_ID,
     -- 院区ID，人员主表无院区字段，保留源机构编码文本
f.hospital_area_no AS HOSPITAL_AREA_NO,
     -- 院区编号，保留源机构编码文本
f.hosp_scope_soid AS HOSP_SCOPE_SOID,
     -- 医院范围SOID，取机构字典 id 且缺失回退 1
f.hospital_soid AS HOSPITAL_SOID,
     -- 医院SOID，与医院范围SOID同源取机构字典 id
f.sys_soid AS SYS_SOID,
     -- 系统SOID
f.is_del AS IS_DEL,
     -- 删除标志
f.created_at AS CREATED_AT,
     -- 创建时间，取人员主表创建时间
f.modified_at AS MODIFIED_AT,
     -- 修改时间，取人员主表修改时间
f.sys_data_source AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.is_sync AS IS_SYNC,
     -- 同步标志
f.local_created_at AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.local_modified_at AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.source_table_created_at AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间，取人员主表 lake_modified_at
f.local_table_created_at AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_mahp_qctag_hrc_99_final f
;
```

