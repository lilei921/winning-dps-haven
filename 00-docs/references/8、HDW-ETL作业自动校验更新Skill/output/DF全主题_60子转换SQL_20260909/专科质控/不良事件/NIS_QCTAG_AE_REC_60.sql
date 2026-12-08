

-- group: QC-不良事件



-- job_id: 501379028843227139



-- job_name: NIS_QCTAG_AE_REC_不良事件来源



-- job_update_time: 2026-06-24 20:40:37



-- exported_at: 2026-07-07T10:28:05







-- ============================================================================





-- NIS_QCTAG_AE_REC 护理专项_不良事件 数据抽取SQL





-- 数据库：PostgreSQL | 创建：2026-05-25 | 修复：2026-06-13





-- 说明：





--   - 源表：AERS_EVENT + AERS_EVENTITEM





--   - 逻辑主键：NIS_AE_REC_ID（E.ID）





--   - FLAG 字段：VARCHAR(8) 枚举 98175=是 / 98176=否





--   - 仅护理事件：E.SJLX = '1'





--   - 修复：E.SJEJLX 和 E.YYDM 是 numeric 类型，直接关联





-- ============================================================================











SET search_path TO ods, tmp, public;











-- ============================================================================





-- Step 1: 创建临时主表，抽取源数据





-- ============================================================================





DROP TABLE IF EXISTS tmp.tmp_nis_qctag_ae_rec_main;











CREATE TABLE tmp.tmp_nis_qctag_ae_rec_main AS





SELECT DISTINCT





    E.ID AS NIS_AE_REC_ID





FROM ods_blsj.AERS_EVENT E





LEFT JOIN ods_blsj.AERS_EVENTITEM EI ON EI.ID = E.SJEJLX





WHERE E.SJLX::text = '1'





    AND (E.lake_modified_at::TIMESTAMP > ${QCTAG_INCREMENT_TIME} 





         OR EI.lake_modified_at::TIMESTAMP > ${QCTAG_INCREMENT_TIME});











-- ============================================================================





-- Step 2: 创建数据临时表





-- ============================================================================





DROP TABLE IF EXISTS tmp.tmp_nis_qctag_ae_rec;











CREATE TABLE IF NOT EXISTS tmp.tmp_nis_qctag_ae_rec (





    NIS_AE_REC_ID varchar(64) NOT NULL,





    PERSON_ID varchar(64) NULL,





    ENCOUNTER_ID varchar(64) NULL,





    ENCOUNTER_TYPE_CODE varchar(64) NULL,





    ENCOUNTER_TYPE_NO varchar(64) NULL,





    ENCOUNTER_TYPE_NAME varchar(128) NULL,





    WARD_ID varchar(64) NULL,





    WARD_NO varchar(32) NULL,





    WARD_NAME varchar(64) NULL,





    DEPT_ID varchar(64) NULL,





    DEPT_NO varchar(32) NULL,





    DEPT_NAME varchar(64) NULL,





    ADVERSE_EVENT_ID varchar(64) NULL,





    AE_TYPE_CODE varchar(64) NULL,





    AE_TYPE_NO varchar(64) NULL,





    AE_TYPE_NAME varchar(128) NULL,





    AE_NURSING_EVENT_ID varchar(64) NULL,





    AE_OCCURRED_AT TIMESTAMP NULL,





    FIRST_REPORT_AT TIMESTAMP NULL,





    AE_DESC varchar(512) NULL,





    INJURY_LEVEL_NO varchar(64) NULL,





    INJURY_LEVEL_DESC varchar(256) NULL,





    FALL_FLAG varchar(8) NULL,





    FALL_INJURY_FLAG varchar(8) NULL,





    PRESSURE_INJURY_FLAG varchar(8) NULL,





    PRESSURE_INJURY_GE_STAGE2_FLAG varchar(8) NULL,





    PRESSURE_INJURY_STAGE_NO varchar(64) NULL,





    PRESSURE_INJURY_STAGE_NAME varchar(128) NULL,





    UNPLANNED_EXTUB_TRACHEAL_FLAG varchar(8) NULL,





    UNPLANNED_EXTUB_GI_FLAG varchar(8) NULL,





    UNPLANNED_EXTUB_URINARY_FLAG varchar(8) NULL,





    UNPLANNED_EXTUB_CVC_FLAG varchar(8) NULL,





    UNPLANNED_EXTUB_PICC_FLAG varchar(8) NULL,





    CURRENT_STATUS varchar(64) NULL,





    HOSP_SCOPE_SOID varchar(64) NOT NULL,





    HOSPITAL_SOID varchar(64) NULL,





    SYS_SOID varchar(64) NOT NULL,





    IS_DEL SMALLINT NULL,





    CREATED_AT TIMESTAMP NULL,



    MODIFIED_AT TIMESTAMP NULL,



    LAKE_MODIFIED_AT TIMESTAMP NULL



);











-- ============================================================================





-- Step 3: 插入数据到临时表





-- ============================================================================





INSERT INTO tmp.tmp_nis_qctag_ae_rec (





    NIS_AE_REC_ID,





    PERSON_ID,





    ENCOUNTER_ID,





    ENCOUNTER_TYPE_CODE,





    ENCOUNTER_TYPE_NO,





    ENCOUNTER_TYPE_NAME,





    WARD_ID,





    WARD_NO,





    WARD_NAME,





    DEPT_ID,





    DEPT_NO,





    DEPT_NAME,





    ADVERSE_EVENT_ID,





    AE_TYPE_CODE,





    AE_TYPE_NO,





    AE_TYPE_NAME,





    AE_NURSING_EVENT_ID,





    AE_OCCURRED_AT,





    FIRST_REPORT_AT,





    AE_DESC,





    INJURY_LEVEL_NO,





    INJURY_LEVEL_DESC,





    FALL_FLAG,





    FALL_INJURY_FLAG,





    PRESSURE_INJURY_FLAG,





    PRESSURE_INJURY_GE_STAGE2_FLAG,





    PRESSURE_INJURY_STAGE_NO,





    PRESSURE_INJURY_STAGE_NAME,





    UNPLANNED_EXTUB_TRACHEAL_FLAG,





    UNPLANNED_EXTUB_GI_FLAG,





    UNPLANNED_EXTUB_URINARY_FLAG,





    UNPLANNED_EXTUB_CVC_FLAG,





    UNPLANNED_EXTUB_PICC_FLAG,





    CURRENT_STATUS,





    HOSP_SCOPE_SOID,





    HOSPITAL_SOID,





    SYS_SOID,





    IS_DEL,





    CREATED_AT,



    MODIFIED_AT,



    LAKE_MODIFIED_AT



)





SELECT





    E.ID AS NIS_AE_REC_ID,





    E.PATID AS PERSON_ID,





    E.ZYH AS ENCOUNTER_ID,





    CASE E.BRJZXS





        WHEN '0' THEN '138138'





        WHEN '3' THEN '138139'





        WHEN '1' THEN '145235'





        ELSE '138141'





    END AS ENCOUNTER_TYPE_CODE,





    CASE E.BRJZXS





        WHEN '0' THEN '1'





        WHEN '3' THEN '2'





        WHEN '1' THEN '4'





        ELSE ''





    END AS ENCOUNTER_TYPE_NO,





    CASE E.BRJZXS





        WHEN '0' THEN '门诊'





        WHEN '1' THEN '住院'





        WHEN '3' THEN '急诊'





        ELSE '其他'





    END AS ENCOUNTER_TYPE_NAME,





    '' AS WARD_ID,





    COALESCE(E.SJFSBQDM, E.SBRBQDM) AS WARD_NO,





    COALESCE(E.SJFSBQ, E.SBRBQ) AS WARD_NAME,





    '' AS DEPT_ID,





    COALESCE(E.SJFSKSDM, E.SBRKSDM) AS DEPT_NO,





    COALESCE(E.SJFSKS, E.SBRKS) AS DEPT_NAME,





    E.ID AS ADVERSE_EVENT_ID,





    CASE





        WHEN EI.NAME LIKE '%烧烫伤%' THEN '399203137'





        WHEN EI.NAME LIKE '%意外拔管%' THEN '399203138'





        WHEN EI.NAME LIKE '%跌倒%' OR EI.NAME LIKE '%坠床%' THEN '399203139'





        WHEN EI.NAME LIKE '%约束%' THEN '399203140'





        WHEN EI.NAME LIKE '%医护安全%' THEN '399203143'





        WHEN EI.NAME LIKE '%导管%' THEN '399203144'





        ELSE ''





    END AS AE_TYPE_CODE,





    CASE





        WHEN EI.NAME LIKE '%烧烫伤%' THEN '1'





        WHEN EI.NAME LIKE '%意外拔管%' THEN '2'





        WHEN EI.NAME LIKE '%跌倒%' OR EI.NAME LIKE '%坠床%' THEN '3'





        WHEN EI.NAME LIKE '%约束%' THEN '4'





        WHEN EI.NAME LIKE '%医护安全%' THEN '5'





        WHEN EI.NAME LIKE '%导管%' THEN '6'





        ELSE ''





    END AS AE_TYPE_NO,





    EI.NAME AS AE_TYPE_NAME,





    E.ID AS AE_NURSING_EVENT_ID,





    NULLIF(E.FSRQ, '')::timestamp AS AE_OCCURRED_AT,





    NULLIF(E.SBRQ, '')::timestamp AS FIRST_REPORT_AT,





    '' AS AE_DESC,





    E.SJYZCD AS INJURY_LEVEL_NO,





    CASE E.SJYZCD





        WHEN '1' THEN 'A级：客观环境或条件可能引发不良事件（不良事件隐患）'





        WHEN '2' THEN 'B级：不良事件发生但未累及患者'





        WHEN '3' THEN 'C级：不良事件累及到患者但没有造成伤害'





        WHEN '4' THEN 'D级：不良事件累及到患者需要进行监测以确保患者不被伤害，或需通过干预阻止伤害发生'





        WHEN '5' THEN 'E级：不良事件造成患者暂时性伤害并需要进行治疗或干预'





        WHEN '6' THEN 'F级：不良事件造成患者暂时性伤害并需要住院或延长住院时间'





        WHEN '7' THEN 'G级：不良事件造成患者永久性伤害'





        WHEN '8' THEN 'H级：不良事件发生并导致患者需要治疗挽救生命'





        WHEN '9' THEN 'I级：不良事件发生导致患者死亡'





        WHEN '10' THEN '无法确定'





        ELSE ''





    END AS INJURY_LEVEL_DESC,





    CASE





        WHEN EI.NAME LIKE '%跌倒%' OR EI.NAME LIKE '%坠床%' THEN '98175'





        ELSE '98176'





    END AS FALL_FLAG,





    CASE





        WHEN EI.NAME LIKE '%跌倒%' OR EI.NAME LIKE '%坠床%' THEN '98175'





        ELSE '98176'





    END AS FALL_INJURY_FLAG,





    CASE





        WHEN EI.NAME LIKE '%压疮%' THEN '98175'





        ELSE '98176'





    END AS PRESSURE_INJURY_FLAG,





    CASE





        WHEN EI.NAME LIKE '%压疮%' THEN '98175'





        ELSE '98176'





    END AS PRESSURE_INJURY_GE_STAGE2_FLAG,





    '' AS PRESSURE_INJURY_STAGE_NO,





    '' AS PRESSURE_INJURY_STAGE_NAME,





    CASE





        WHEN EI.NAME LIKE '%气管%' AND EI.NAME LIKE '%拔管%' THEN '98175'





        ELSE '98176'





    END AS UNPLANNED_EXTUB_TRACHEAL_FLAG,





    CASE





        WHEN EI.NAME LIKE '%胃肠%' AND EI.NAME LIKE '%拔管%' THEN '98175'





        ELSE '98176'





    END AS UNPLANNED_EXTUB_GI_FLAG,





    CASE





        WHEN EI.NAME LIKE '%导尿%' AND EI.NAME LIKE '%拔管%' THEN '98175'





        ELSE '98176'





    END AS UNPLANNED_EXTUB_URINARY_FLAG,





    CASE





        WHEN EI.NAME LIKE '%CVC%' AND EI.NAME LIKE '%拔管%' THEN '98175'





        ELSE '98176'





    END AS UNPLANNED_EXTUB_CVC_FLAG,





    CASE





        WHEN EI.NAME LIKE '%PICC%' AND EI.NAME LIKE '%拔管%' THEN '98175'





        ELSE '98176'





    END AS UNPLANNED_EXTUB_PICC_FLAG,





    '1' AS CURRENT_STATUS,





    COALESCE(BO.id, COALESCE(YY.SOID, '1')) AS HOSP_SCOPE_SOID,





    COALESCE(BO.id, COALESCE(YY.SOID, '1')) AS HOSPITAL_SOID,





    'AERS' AS SYS_SOID,





    0 AS IS_DEL,





    now() AS CREATED_AT,



    now() AS MODIFIED_AT,



    E.lake_modified_at::TIMESTAMP AS LAKE_MODIFIED_AT



FROM tmp.tmp_nis_qctag_ae_rec_main main





INNER JOIN ods_blsj.AERS_EVENT E ON main.NIS_AE_REC_ID = E.ID





LEFT JOIN ods_blsj.AERS_EVENTITEM EI ON EI.ID = E.SJEJLX





LEFT JOIN ods_blsj.AERS_YYDMK YY ON E.YYDM = YY.YYDM





LEFT JOIN public.basedata_organization BO ON COALESCE(YY.SOID, '1') = BO.code





    AND BO.is_del='0'





WHERE E.SJLX::text = '1';











-- ============================================================================





-- Step 4: 删除目标表已存在的记录





-- ============================================================================





DELETE FROM public.NIS_QCTAG_AE_REC T





USING tmp.tmp_nis_qctag_ae_rec D





WHERE T.NIS_AE_REC_ID = D.NIS_AE_REC_ID





    AND T.SYS_SOID = D.SYS_SOID





    AND T.HOSP_SCOPE_SOID = D.HOSP_SCOPE_SOID;











-- ============================================================================





-- Step 5: 全量插入新记录





-- ============================================================================





INSERT INTO public.NIS_QCTAG_AE_REC (





    NIS_AE_REC_ID,





    PERSON_ID,





    ENCOUNTER_ID,





    ENCOUNTER_TYPE_CODE,





    ENCOUNTER_TYPE_NO,





    ENCOUNTER_TYPE_NAME,





    WARD_ID,





    WARD_NO,





    WARD_NAME,





    DEPT_ID,





    DEPT_NO,





    DEPT_NAME,





    ADVERSE_EVENT_ID,





    AE_TYPE_CODE,





    AE_TYPE_NO,





    AE_TYPE_NAME,





    AE_NURSING_EVENT_ID,





    AE_OCCURRED_AT,





    FIRST_REPORT_AT,





    AE_DESC,





    INJURY_LEVEL_NO,





    INJURY_LEVEL_DESC,





    FALL_FLAG,





    FALL_INJURY_FLAG,





    PRESSURE_INJURY_FLAG,





    PRESSURE_INJURY_GE_STAGE2_FLAG,





    PRESSURE_INJURY_STAGE_NO,





    PRESSURE_INJURY_STAGE_NAME,





    UNPLANNED_EXTUB_TRACHEAL_FLAG,





    UNPLANNED_EXTUB_GI_FLAG,





    UNPLANNED_EXTUB_URINARY_FLAG,





    UNPLANNED_EXTUB_CVC_FLAG,





    UNPLANNED_EXTUB_PICC_FLAG,





    CURRENT_STATUS,





    HOSP_SCOPE_SOID,





    HOSPITAL_SOID,





    SYS_SOID,





    IS_DEL,





    CREATED_AT,





    MODIFIED_AT,





    LOCAL_TABLE_CREATED_AT,



    SOURCE_TABLE_CREATED_AT



)





SELECT





    NIS_AE_REC_ID,





    PERSON_ID,





    ENCOUNTER_ID,





    ENCOUNTER_TYPE_CODE,





    ENCOUNTER_TYPE_NO,





    ENCOUNTER_TYPE_NAME,





    WARD_ID,





    WARD_NO,





    WARD_NAME,





    DEPT_ID,





    DEPT_NO,





    DEPT_NAME,





    ADVERSE_EVENT_ID,





    AE_TYPE_CODE,





    AE_TYPE_NO,





    AE_TYPE_NAME,





    AE_NURSING_EVENT_ID,





    AE_OCCURRED_AT,





    FIRST_REPORT_AT,





    AE_DESC,





    INJURY_LEVEL_NO,





    INJURY_LEVEL_DESC,





    FALL_FLAG,





    FALL_INJURY_FLAG,





    PRESSURE_INJURY_FLAG,





    PRESSURE_INJURY_GE_STAGE2_FLAG,





    PRESSURE_INJURY_STAGE_NO,





    PRESSURE_INJURY_STAGE_NAME,





    UNPLANNED_EXTUB_TRACHEAL_FLAG,





    UNPLANNED_EXTUB_GI_FLAG,





    UNPLANNED_EXTUB_URINARY_FLAG,





    UNPLANNED_EXTUB_CVC_FLAG,





    UNPLANNED_EXTUB_PICC_FLAG,





    CURRENT_STATUS,





    HOSP_SCOPE_SOID,





    HOSPITAL_SOID,





    SYS_SOID,





    IS_DEL,





    NOW() AS CREATED_AT,





    NOW() AS MODIFIED_AT,





    CURRENT_TIMESTAMP AS LOCAL_TABLE_CREATED_AT,



    D.LAKE_MODIFIED_AT AS SOURCE_TABLE_CREATED_AT



FROM tmp.tmp_nis_qctag_ae_rec D;











-- ============================================================================





-- Step 6: 清理临时表





-- ============================================================================





DROP TABLE IF EXISTS tmp.tmp_nis_qctag_ae_rec;





DROP TABLE IF EXISTS tmp.tmp_nis_qctag_ae_rec_main;



