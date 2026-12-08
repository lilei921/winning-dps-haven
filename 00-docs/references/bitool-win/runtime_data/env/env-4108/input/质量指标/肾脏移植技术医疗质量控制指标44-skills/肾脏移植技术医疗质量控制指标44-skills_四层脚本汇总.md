# 肾脏移植技术医疗质量控制指标44-skills 四层脚本汇总

- 画布名称：肾脏移植技术医疗质量控制指标44-skills
- screen_id：499325029414144001
- 画布 ID：499325029414144010
- 可生成口径数量（原子/派生）：31
- 四层全部生成指标数量：31
- 生成时间：2026-12-08 00:00:21

## HSI03033937_1 肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ktx_dis_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033946_1 肾脏移植手术上报数据完整度得分总和

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033946_1 (肾脏移植手术上报数据完整度得分总和)
-- 表名：ads_qc_ktx_rpt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(data_compl_score_sum) molecule_value from ads_qc_ktx_rpt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033946_1 (肾脏移植手术上报数据完整度得分总和)
-- 表名：DWS_QC_KTX_RPT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_QC_KTX_RPT_D.KTX_SURGERY_FLAG = 1 THEN COALESCE(DWS_QC_KTX_RPT_D.DATA_COMPLETENESS_SCORE,0) ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_QC_KTX_RPT_D DWS_QC_KTX_RPT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_QC_KTX_RPT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_QC_KTX_RPT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_QC_KTX_RPT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_QC_KTX_RPT_D.IS_DEL = 0
  AND DWS_QC_KTX_RPT_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033946_1 (肾脏移植手术上报数据完整度得分总和)
-- 数据来源：从 DWS 表 DWS_QC_KTX_RPT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN COALESCE(RTX_QCTAG_SURG_RPT.DATA_COMPL_SCORE,0) ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.UPLOAD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033946_1 (肾脏移植手术上报数据完整度得分总和)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    ie.discharged_from_hospital_at AS UPLOAD_AT,
    CAST(0 AS NUMERIC) AS DATA_COMPL_SCORE,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.UPLOAD_AT AS UPLOAD_AT,
    f.DATA_COMPL_SCORE AS DATA_COMPL_SCORE,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN COALESCE(TARGET_ROWS.DATA_COMPL_SCORE,0) ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.UPLOAD_AT BETWEEN @kssj AND @jssj;
```

## HSI03033951_1 肾脏移植受者随访质量得分总和

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033951_1 (肾脏移植受者随访质量得分总和)
-- 表名：ads_qc_ktx_fup_rpt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(fup_quality_score_sum) molecule_value from ads_qc_ktx_fup_rpt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033951_1 (肾脏移植受者随访质量得分总和)
-- 表名：DWS_QC_KTX_FUP_RPT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_QC_KTX_FUP_RPT_D.KTX_SURGERY_FLAG = 1 THEN COALESCE(DWS_QC_KTX_FUP_RPT_D.FOLLOW_UP_QUALITY_SCORE,0) ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_QC_KTX_FUP_RPT_D DWS_QC_KTX_FUP_RPT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_QC_KTX_FUP_RPT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_QC_KTX_FUP_RPT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_QC_KTX_FUP_RPT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_QC_KTX_FUP_RPT_D.IS_DEL = 0
  AND DWS_QC_KTX_FUP_RPT_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033951_1 (肾脏移植受者随访质量得分总和)
-- 数据来源：从 DWS 表 DWS_QC_KTX_FUP_RPT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_FOLLOWUP.RTX_SURGERY_FLAG = '98175' THEN COALESCE(RTX_QCTAG_FOLLOWUP.FU_QUAL_SCORE,0) ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_FOLLOWUP RTX_QCTAG_FOLLOWUP
  WHERE RTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND RTX_QCTAG_FOLLOWUP.UPLOAD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033951_1 (肾脏移植受者随访质量得分总和)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_FOLLOWUP_MAIN AS (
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
FROM ods_wn_sm.th_busi_operation_info op
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_FOLLOWUP_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.clibasic_surg_enc_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_FOLLOWUP_01_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    MAX(COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP)) AS FOLLOWUP_AT
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN TMP_RTX_QCTAG_FOLLOWUP_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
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
),
TMP_RTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    COALESCE(fu.FOLLOWUP_AT,
     ie.discharged_from_hospital_at) AS UPLOAD_AT,
    CAST(0 AS NUMERIC) AS FU_QUAL_SCORE,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_FOLLOWUP_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_FOLLOWUP_01_FU fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = fu.HOSP_SCOPE_SOID 
AND m.SYS_SOID = fu.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.UPLOAD_AT AS UPLOAD_AT,
    f.FU_QUAL_SCORE AS FU_QUAL_SCORE,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN COALESCE(TARGET_ROWS.FU_QUAL_SCORE,0) ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.UPLOAD_AT BETWEEN @kssj AND @jssj;
```

## HSI03033936_1 热缺血时间≤10分钟的肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033936_1 (热缺血时间≤10分钟的肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(warm_ischemia_le_10m_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033936_1 (热缺血时间≤10分钟的肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_DIS_D.WARM_ISCHEMIA_LE_10M_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033936_1 (热缺血时间≤10分钟的肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_SURG_RPT.WARM_ISCH_LE_10M_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033936_1 (热缺血时间≤10分钟的肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_01_EMR AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '热缺血[^0-9]{0,8}([0-9]{1,3})') AS NUMERIC) <= 10 
WHERE LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '热缺血[^0-9]{0,8}([0-9]|10)\s*(分钟|min)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS WARM_ISCH_LE_10M_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN ods_win60.exam_task et
ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
LEFT JOIN ods_win60.exam_report er
ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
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
AND (dx.patient_encounter_diagnosis_id IS NULL 
OR COALESCE(dx.lake_del_flag,
     0) = 0)
AND (et.exam_task_id IS NULL 
OR COALESCE(et.lake_del_flag,
     0) = 0)
AND (er.exam_report_id IS NULL 
OR COALESCE(er.lake_del_flag,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    emr.WARM_ISCH_LE_10M_FLAG AS WARM_ISCH_LE_10M_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_SURG_RPT_01_EMR emr
ON m.ENCOUNTER_ID = emr.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID 
AND m.SYS_SOID = emr.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.WARM_ISCH_LE_10M_FLAG AS WARM_ISCH_LE_10M_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.WARM_ISCH_LE_10M_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033937_1 肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ktx_dis_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033938_1 冷缺血时间≤24小时的肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033938_1 (冷缺血时间≤24小时的肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(cold_ischemia_le_24h_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033938_1 (冷缺血时间≤24小时的肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_DIS_D.COLD_ISCHEMIA_LE_24H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033938_1 (冷缺血时间≤24小时的肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_SURG_RPT.COLD_ISCH_LE_24H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033938_1 (冷缺血时间≤24小时的肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_01_EMR AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '冷缺血[^0-9]{0,8}([0-9]{1,3})') AS NUMERIC) <= 24 
WHERE LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '冷缺血[^0-9]{0,8}([0-9]|1[0-9]|2[0-4])\s*(小时|h)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS COLD_ISCH_LE_24H_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN ods_win60.exam_task et
ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
LEFT JOIN ods_win60.exam_report er
ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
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
AND (dx.patient_encounter_diagnosis_id IS NULL 
OR COALESCE(dx.lake_del_flag,
     0) = 0)
AND (et.exam_task_id IS NULL 
OR COALESCE(et.lake_del_flag,
     0) = 0)
AND (er.exam_report_id IS NULL 
OR COALESCE(er.lake_del_flag,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    emr.COLD_ISCH_LE_24H_FLAG AS COLD_ISCH_LE_24H_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_SURG_RPT_01_EMR emr
ON m.ENCOUNTER_ID = emr.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID 
AND m.SYS_SOID = emr.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.COLD_ISCH_LE_24H_FLAG AS COLD_ISCH_LE_24H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.COLD_ISCH_LE_24H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033937_1 肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ktx_dis_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033939_1 亲属活体肾脏移植捐献者术后30天内重大并发症人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033939_1 (亲属活体肾脏移植捐献者术后30天内重大并发症人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(donor_major_comp_30d_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033939_1 (亲属活体肾脏移植捐献者术后30天内重大并发症人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_DIS_D.LIVING_RELATED_DONOR_FLAG = 1 AND DWS_INP_KTX_DIS_D.DONOR_MAJOR_COMP_30D_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033939_1 (亲属活体肾脏移植捐献者术后30天内重大并发症人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_SURG_RPT.LIV_RELA_DONOR_FLAG = '98175' AND RTX_QCTAG_SURG_RPT.DONOR_MAJ_COMP_30D_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033939_1 (亲属活体肾脏移植捐献者术后30天内重大并发症人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_01_EMR AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(亲属|活体|living.*related|ld)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIV_RELA_DONOR_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '捐献者' 
AND (LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(死亡|大出血|2000|并发症)' 
OR UPPER(COALESCE(dx.diagnosis_no,
     '') || ' ' || COALESCE(dx.diagnosis_desc,
     '')) ~ '(死亡|大出血|T81|I46)') 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DONOR_MAJ_COMP_30D_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN ods_win60.exam_task et
ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
LEFT JOIN ods_win60.exam_report er
ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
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
AND (dx.patient_encounter_diagnosis_id IS NULL 
OR COALESCE(dx.lake_del_flag,
     0) = 0)
AND (et.exam_task_id IS NULL 
OR COALESCE(et.lake_del_flag,
     0) = 0)
AND (er.exam_report_id IS NULL 
OR COALESCE(er.lake_del_flag,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    emr.LIV_RELA_DONOR_FLAG AS LIV_RELA_DONOR_FLAG,
    emr.DONOR_MAJ_COMP_30D_FLAG AS DONOR_MAJ_COMP_30D_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_SURG_RPT_01_EMR emr
ON m.ENCOUNTER_ID = emr.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID 
AND m.SYS_SOID = emr.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.LIV_RELA_DONOR_FLAG AS LIV_RELA_DONOR_FLAG,
    f.DONOR_MAJ_COMP_30D_FLAG AS DONOR_MAJ_COMP_30D_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.LIV_RELA_DONOR_FLAG = '98175' AND TARGET_ROWS.DONOR_MAJ_COMP_30D_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033940_1 亲属活体肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033940_1 (亲属活体肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(living_related_donor_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033940_1 (亲属活体肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_DIS_D.LIVING_RELATED_DONOR_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033940_1 (亲属活体肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_SURG_RPT.LIV_RELA_DONOR_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033940_1 (亲属活体肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_01_EMR AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(亲属|活体|living.*related|ld)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIV_RELA_DONOR_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN ods_win60.exam_task et
ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
LEFT JOIN ods_win60.exam_report er
ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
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
AND (dx.patient_encounter_diagnosis_id IS NULL 
OR COALESCE(dx.lake_del_flag,
     0) = 0)
AND (et.exam_task_id IS NULL 
OR COALESCE(et.lake_del_flag,
     0) = 0)
AND (er.exam_report_id IS NULL 
OR COALESCE(er.lake_del_flag,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    emr.LIV_RELA_DONOR_FLAG AS LIV_RELA_DONOR_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_SURG_RPT_01_EMR emr
ON m.ENCOUNTER_ID = emr.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID 
AND m.SYS_SOID = emr.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.LIV_RELA_DONOR_FLAG AS LIV_RELA_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.LIV_RELA_DONOR_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033941_1 肾脏移植术后30天内全因死亡人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033941_1 (肾脏移植术后30天内全因死亡人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(death_30d_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033941_1 (肾脏移植术后30天内全因死亡人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_DIS_D.DEATH_30D_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033941_1 (肾脏移植术后30天内全因死亡人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_SURG_RPT.DEATH_30D_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033941_1 (肾脏移植术后30天内全因死亡人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_END_AT,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CASE 
WHEN ie.discharge_outcome_code IN (136571,
     64594) 
AND ie.discharged_from_hospital_at <= s.SURG_END_AT + INTERVAL '30 days' 
THEN '98175' 
ELSE '98176' 
END AS DEATH_30D_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.DEATH_30D_FLAG AS DEATH_30D_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.DEATH_30D_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033937_1 肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ktx_dis_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033942_1 术后发生DGF的肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033942_1 (术后发生DGF的肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dgf_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033942_1 (术后发生DGF的肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_DIS_D.DGF_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033942_1 (术后发生DGF的肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_SURG_RPT.DGF_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033942_1 (术后发生DGF的肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_01_EMR AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(dgf|移植肾功能延迟|延迟恢复)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(透析|血液透析|腹膜透析)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DGF_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN ods_win60.exam_task et
ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
LEFT JOIN ods_win60.exam_report er
ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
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
AND (dx.patient_encounter_diagnosis_id IS NULL 
OR COALESCE(dx.lake_del_flag,
     0) = 0)
AND (et.exam_task_id IS NULL 
OR COALESCE(et.lake_del_flag,
     0) = 0)
AND (er.exam_report_id IS NULL 
OR COALESCE(er.lake_del_flag,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    emr.DGF_FLAG AS DGF_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_SURG_RPT_01_EMR emr
ON m.ENCOUNTER_ID = emr.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID 
AND m.SYS_SOID = emr.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.DGF_FLAG AS DGF_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.DGF_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033937_1 肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ktx_dis_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033943_1 术后1年内发生血管并发症的肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033943_1 (术后1年内发生血管并发症的肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(vasc_comp_1y_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033943_1 (术后1年内发生血管并发症的肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_DIS_D.VASC_COMP_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033943_1 (术后1年内发生血管并发症的肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_SURG_RPT.VASC_COMP_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033943_1 (术后1年内发生血管并发症的肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_END_AT,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_01_EMR AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(血管并发症|动静脉|血栓|动脉狭窄|动脉瘤)' 
OR UPPER(COALESCE(dx.diagnosis_no,
     '') || ' ' || COALESCE(dx.diagnosis_desc,
     '')) ~ '(血管|血栓|动静脉|I74|T82)' 
OR (LOWER(COALESCE(er.exam_findings_plain_text,
     '') || ' ' || COALESCE(er.exam_conclusion_plain_text,
     '') || ' ' || COALESCE(et.exam_category_name,
     '')) ~ '(血管并发症|动静脉|血栓|动脉狭窄|动脉瘤|吻合口)' 
AND COALESCE(er.modified_at,
     er.created_at,
     et.modified_at) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '365 days') 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VASC_COMP_1Y_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN ods_win60.exam_task et
ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
LEFT JOIN ods_win60.exam_report er
ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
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
AND (dx.patient_encounter_diagnosis_id IS NULL 
OR COALESCE(dx.lake_del_flag,
     0) = 0)
AND (et.exam_task_id IS NULL 
OR COALESCE(et.lake_del_flag,
     0) = 0)
AND (er.exam_report_id IS NULL 
OR COALESCE(er.lake_del_flag,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    emr.VASC_COMP_1Y_FLAG AS VASC_COMP_1Y_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_SURG_RPT_01_EMR emr
ON m.ENCOUNTER_ID = emr.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID 
AND m.SYS_SOID = emr.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.VASC_COMP_1Y_FLAG AS VASC_COMP_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.VASC_COMP_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033937_1 肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ktx_dis_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033944_1 术后1年内发生急性排斥反应的肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033944_1 (术后1年内发生急性排斥反应的肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(acute_rejection_1y_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033944_1 (术后1年内发生急性排斥反应的肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_DIS_D.ACUTE_REJECTION_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033944_1 (术后1年内发生急性排斥反应的肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_SURG_RPT.ACUTE_REJ_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033944_1 (术后1年内发生急性排斥反应的肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_01_EMR AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(急性排斥|排斥反应)' 
OR UPPER(COALESCE(dx.diagnosis_no,
     '') || ' ' || COALESCE(dx.diagnosis_desc,
     '')) ~ '(排斥|T86|急性)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ACUTE_REJ_1Y_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN ods_win60.exam_task et
ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
LEFT JOIN ods_win60.exam_report er
ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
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
AND (dx.patient_encounter_diagnosis_id IS NULL 
OR COALESCE(dx.lake_del_flag,
     0) = 0)
AND (et.exam_task_id IS NULL 
OR COALESCE(et.lake_del_flag,
     0) = 0)
AND (er.exam_report_id IS NULL 
OR COALESCE(er.lake_del_flag,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    emr.ACUTE_REJ_1Y_FLAG AS ACUTE_REJ_1Y_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_SURG_RPT_01_EMR emr
ON m.ENCOUNTER_ID = emr.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID 
AND m.SYS_SOID = emr.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.ACUTE_REJ_1Y_FLAG AS ACUTE_REJ_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.ACUTE_REJ_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033937_1 肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ktx_dis_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033945_1 术后100天内发生感染的肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033945_1 (术后100天内发生感染的肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(infection_100d_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033945_1 (术后100天内发生感染的肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_DIS_D.INFECTION_100D_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033945_1 (术后100天内发生感染的肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_SURG_RPT.INF_100D_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033945_1 (术后100天内发生感染的肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_01_EMR AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN (LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '感染' 
OR UPPER(COALESCE(dx.diagnosis_no,
     '') || ' ' || COALESCE(dx.diagnosis_desc,
     '')) ~ '(感染|J1[0-9]|A4[0-9]|B2[0-9])') 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '无症状.*下尿路' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS INF_100D_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN ods_win60.exam_task et
ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
LEFT JOIN ods_win60.exam_report er
ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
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
AND (dx.patient_encounter_diagnosis_id IS NULL 
OR COALESCE(dx.lake_del_flag,
     0) = 0)
AND (et.exam_task_id IS NULL 
OR COALESCE(et.lake_del_flag,
     0) = 0)
AND (er.exam_report_id IS NULL 
OR COALESCE(er.lake_del_flag,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    emr.INF_100D_FLAG AS INF_100D_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_SURG_RPT_01_EMR emr
ON m.ENCOUNTER_ID = emr.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID 
AND m.SYS_SOID = emr.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.INF_100D_FLAG AS INF_100D_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.INF_100D_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033937_1 肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ktx_dis_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033949_1 72小时内及时报送肾脏移植手术数据例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033949_1 (72小时内及时报送肾脏移植手术数据例数)
-- 表名：ads_qc_ktx_rpt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(report_72h_cnt) molecule_value from ads_qc_ktx_rpt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033949_1 (72小时内及时报送肾脏移植手术数据例数)
-- 表名：DWS_QC_KTX_RPT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_QC_KTX_RPT_D.KTX_SURGERY_FLAG = 1 AND DWS_QC_KTX_RPT_D.REPORT_WITHIN_72H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_QC_KTX_RPT_D DWS_QC_KTX_RPT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_QC_KTX_RPT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_QC_KTX_RPT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_QC_KTX_RPT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_QC_KTX_RPT_D.IS_DEL = 0
  AND DWS_QC_KTX_RPT_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033949_1 (72小时内及时报送肾脏移植手术数据例数)
-- 数据来源：从 DWS 表 DWS_QC_KTX_RPT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_SURG_RPT.RPT_WITHIN_72H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.UPLOAD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033949_1 (72小时内及时报送肾脏移植手术数据例数)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    ie.discharged_from_hospital_at AS UPLOAD_AT,
    '98176' AS RPT_WITHIN_72H_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.UPLOAD_AT AS UPLOAD_AT,
    f.RPT_WITHIN_72H_FLAG AS RPT_WITHIN_72H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.RPT_WITHIN_72H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.UPLOAD_AT BETWEEN @kssj AND @jssj;
```

## HSI03033937_1 肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ktx_dis_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033950_1 肾脏移植手术数据真实性得分总和

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033950_1 (肾脏移植手术数据真实性得分总和)
-- 表名：ads_qc_ktx_rpt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(data_truth_score_sum) molecule_value from ads_qc_ktx_rpt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033950_1 (肾脏移植手术数据真实性得分总和)
-- 表名：DWS_QC_KTX_RPT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_QC_KTX_RPT_D.KTX_SURGERY_FLAG = 1 THEN COALESCE(DWS_QC_KTX_RPT_D.DATA_TRUTH_SCORE,0) ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_QC_KTX_RPT_D DWS_QC_KTX_RPT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_QC_KTX_RPT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_QC_KTX_RPT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_QC_KTX_RPT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_QC_KTX_RPT_D.IS_DEL = 0
  AND DWS_QC_KTX_RPT_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033950_1 (肾脏移植手术数据真实性得分总和)
-- 数据来源：从 DWS 表 DWS_QC_KTX_RPT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN COALESCE(RTX_QCTAG_SURG_RPT.CASE_AUTH_SCORE,0) ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.UPLOAD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033950_1 (肾脏移植手术数据真实性得分总和)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    ie.discharged_from_hospital_at AS UPLOAD_AT,
    CAST(0 AS NUMERIC) AS CASE_AUTH_SCORE,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.UPLOAD_AT AS UPLOAD_AT,
    f.CASE_AUTH_SCORE AS CASE_AUTH_SCORE,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN COALESCE(TARGET_ROWS.CASE_AUTH_SCORE,0) ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.UPLOAD_AT BETWEEN @kssj AND @jssj;
```

## HSI03033937_1 肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ktx_dis_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033951_1 肾脏移植受者随访质量得分总和

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033951_1 (肾脏移植受者随访质量得分总和)
-- 表名：ads_qc_ktx_fup_rpt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(fup_quality_score_sum) molecule_value from ads_qc_ktx_fup_rpt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033951_1 (肾脏移植受者随访质量得分总和)
-- 表名：DWS_QC_KTX_FUP_RPT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_QC_KTX_FUP_RPT_D.KTX_SURGERY_FLAG = 1 THEN COALESCE(DWS_QC_KTX_FUP_RPT_D.FOLLOW_UP_QUALITY_SCORE,0) ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_QC_KTX_FUP_RPT_D DWS_QC_KTX_FUP_RPT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_QC_KTX_FUP_RPT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_QC_KTX_FUP_RPT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_QC_KTX_FUP_RPT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_QC_KTX_FUP_RPT_D.IS_DEL = 0
  AND DWS_QC_KTX_FUP_RPT_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033951_1 (肾脏移植受者随访质量得分总和)
-- 数据来源：从 DWS 表 DWS_QC_KTX_FUP_RPT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_FOLLOWUP.RTX_SURGERY_FLAG = '98175' THEN COALESCE(RTX_QCTAG_FOLLOWUP.FU_QUAL_SCORE,0) ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_FOLLOWUP RTX_QCTAG_FOLLOWUP
  WHERE RTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND RTX_QCTAG_FOLLOWUP.UPLOAD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033951_1 (肾脏移植受者随访质量得分总和)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_FOLLOWUP_MAIN AS (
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
FROM ods_wn_sm.th_busi_operation_info op
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_FOLLOWUP_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.clibasic_surg_enc_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_FOLLOWUP_01_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    MAX(COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP)) AS FOLLOWUP_AT
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN TMP_RTX_QCTAG_FOLLOWUP_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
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
),
TMP_RTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    COALESCE(fu.FOLLOWUP_AT,
     ie.discharged_from_hospital_at) AS UPLOAD_AT,
    CAST(0 AS NUMERIC) AS FU_QUAL_SCORE,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_FOLLOWUP_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_FOLLOWUP_01_FU fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = fu.HOSP_SCOPE_SOID 
AND m.SYS_SOID = fu.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.UPLOAD_AT AS UPLOAD_AT,
    f.FU_QUAL_SCORE AS FU_QUAL_SCORE,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN COALESCE(TARGET_ROWS.FU_QUAL_SCORE,0) ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.UPLOAD_AT BETWEEN @kssj AND @jssj;
```

## HSI03033937_1 肾脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：ads_inp_ktx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ktx_dis_cnt) molecule_value from ads_inp_ktx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 表名：DWS_INP_KTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_DIS_D.KTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_DIS_D DWS_INP_KTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_DIS_D.IS_DEL = 0
  AND DWS_INP_KTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_SURG_RPT.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_SURG_RPT RTX_QCTAG_SURG_RPT
  WHERE RTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND RTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033937_1 (肾脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_SURG_RPT_MAIN AS (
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_SURG_RPT_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
MIN(anarecordid) AS anarecordid
FROM ods_wn_sm.th_busi_doc_anaes_rec
GROUP BY regoptid
) ana ON op.regoptid = ana.regoptid
LEFT JOIN (
SELECT
docid,
MAX(operdefid) AS operdefid,
MAX(name) AS name,
MAX(editname) AS editname
FROM ods_wn_sm.th_busi_evt_opt_opername
GROUP BY docid
) opt ON opt.docid = ana.anarecordid
) surg
ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_SURG_RPT_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033952_1 术后1年移植肾功能正常的肾脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033952_1 (术后1年移植肾功能正常的肾脏移植受者人次)
-- 表名：ads_inp_ktx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(graft_survival_1y_cnt) molecule_value from ads_inp_ktx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033952_1 (术后1年移植肾功能正常的肾脏移植受者人次)
-- 表名：DWS_INP_KTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_FUP_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_FUP_D.FUP_WINDOW_1Y_FLAG = 1 AND DWS_INP_KTX_FUP_D.GRAFT_SURVIVAL_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_FUP_D DWS_INP_KTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_FUP_D.IS_DEL = 0
  AND DWS_INP_KTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033952_1 (术后1年移植肾功能正常的肾脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_FOLLOWUP.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_FOLLOWUP.FU_WINDOW_1Y_FLAG = '98175' AND RTX_QCTAG_FOLLOWUP.SURVIVAL_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_FOLLOWUP RTX_QCTAG_FOLLOWUP
  WHERE RTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND RTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033952_1 (术后1年移植肾功能正常的肾脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_FOLLOWUP_MAIN AS (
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
FROM ods_wn_sm.th_busi_operation_info op
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_FOLLOWUP_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_END_AT,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.clibasic_surg_enc_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_FOLLOWUP_01_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    MAX(COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP)) AS FOLLOWUP_AT,
    CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '335 days' 
AND s.SURG_END_AT + INTERVAL '395 days' 
AND LOWER(COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') || ' ' || COALESCE(sp.remark,
     '')) ~ '(功能正常|移植肾存活|graft.*surviv|肌酐.*正常)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_1Y_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '365 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_1Y_FLAG
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN TMP_RTX_QCTAG_FOLLOWUP_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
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
),
TMP_RTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    fu.SURVIVAL_1Y_FLAG AS SURVIVAL_1Y_FLAG,
    fu.FU_WINDOW_1Y_FLAG AS FU_WINDOW_1Y_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_FOLLOWUP_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_FOLLOWUP_01_FU fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = fu.HOSP_SCOPE_SOID 
AND m.SYS_SOID = fu.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.SURVIVAL_1Y_FLAG AS SURVIVAL_1Y_FLAG,
    f.FU_WINDOW_1Y_FLAG AS FU_WINDOW_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_1Y_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03033953_1 术后1年应随访肾脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033953_1 (术后1年应随访肾脏移植手术计划人次)
-- 表名：ads_inp_ktx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(fup_sch_1y_cnt) molecule_value from ads_inp_ktx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033953_1 (术后1年应随访肾脏移植手术计划人次)
-- 表名：DWS_INP_KTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_FUP_SCH_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_FUP_SCH_D.FUP_WINDOW_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_FUP_SCH_D DWS_INP_KTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_KTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033953_1 (术后1年应随访肾脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_FU_PLAN.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_FU_PLAN.FU_WIN_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_FU_PLAN RTX_QCTAG_FU_PLAN
  WHERE RTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND RTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033953_1 (术后1年应随访肾脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_FU_PLAN_MAIN AS (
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
FROM ods_wn_sm.th_busi_operation_info op
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_FU_PLAN_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_END_AT,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.clibasic_surg_enc_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_FU_PLAN_01_PLAN AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    MIN(COALESCE(pp.visit_date::TIMESTAMP,
     pp.create_time)) AS FU_PLAN_AT,
    CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '365 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_1Y_FLAG
FROM TMP_RTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN TMP_RTX_QCTAG_FU_PLAN_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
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
),
TMP_RTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    pl.FU_PLAN_AT AS FU_PLAN_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    pl.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_FU_PLAN_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_FU_PLAN_01_PLAN pl
ON m.ENCOUNTER_ID = pl.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = pl.HOSP_SCOPE_SOID 
AND m.SYS_SOID = pl.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WIN_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03033954_1 术后3年移植肾功能正常的肾脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033954_1 (术后3年移植肾功能正常的肾脏移植受者人次)
-- 表名：ads_inp_ktx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(graft_survival_3y_cnt) molecule_value from ads_inp_ktx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033954_1 (术后3年移植肾功能正常的肾脏移植受者人次)
-- 表名：DWS_INP_KTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_FUP_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_FUP_D.FUP_WINDOW_3Y_FLAG = 1 AND DWS_INP_KTX_FUP_D.GRAFT_SURVIVAL_3Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_FUP_D DWS_INP_KTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_FUP_D.IS_DEL = 0
  AND DWS_INP_KTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033954_1 (术后3年移植肾功能正常的肾脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_FOLLOWUP.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_FOLLOWUP.FU_WINDOW_3Y_FLAG = '98175' AND RTX_QCTAG_FOLLOWUP.SURVIVAL_3Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_FOLLOWUP RTX_QCTAG_FOLLOWUP
  WHERE RTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND RTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033954_1 (术后3年移植肾功能正常的肾脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_FOLLOWUP_MAIN AS (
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
FROM ods_wn_sm.th_busi_operation_info op
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_FOLLOWUP_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_END_AT,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.clibasic_surg_enc_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_FOLLOWUP_01_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    MAX(COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP)) AS FOLLOWUP_AT,
    CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1065 days' 
AND s.SURG_END_AT + INTERVAL '1185 days' 
AND LOWER(COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') || ' ' || COALESCE(sp.remark,
     '')) ~ '(功能正常|移植肾存活|graft.*surviv|肌酐.*正常)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_3Y_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '1095 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_3Y_FLAG
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN TMP_RTX_QCTAG_FOLLOWUP_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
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
),
TMP_RTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    fu.SURVIVAL_3Y_FLAG AS SURVIVAL_3Y_FLAG,
    fu.FU_WINDOW_3Y_FLAG AS FU_WINDOW_3Y_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_FOLLOWUP_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_FOLLOWUP_01_FU fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = fu.HOSP_SCOPE_SOID 
AND m.SYS_SOID = fu.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.SURVIVAL_3Y_FLAG AS SURVIVAL_3Y_FLAG,
    f.FU_WINDOW_3Y_FLAG AS FU_WINDOW_3Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_3Y_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_3Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03033955_1 术后3年应随访肾脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033955_1 (术后3年应随访肾脏移植手术计划人次)
-- 表名：ads_inp_ktx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(fup_sch_3y_cnt) molecule_value from ads_inp_ktx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033955_1 (术后3年应随访肾脏移植手术计划人次)
-- 表名：DWS_INP_KTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_FUP_SCH_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_FUP_SCH_D.FUP_WINDOW_3Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_FUP_SCH_D DWS_INP_KTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_KTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033955_1 (术后3年应随访肾脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_FU_PLAN.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_FU_PLAN.FU_WIN_3Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_FU_PLAN RTX_QCTAG_FU_PLAN
  WHERE RTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND RTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033955_1 (术后3年应随访肾脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_FU_PLAN_MAIN AS (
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
FROM ods_wn_sm.th_busi_operation_info op
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_FU_PLAN_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_END_AT,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.clibasic_surg_enc_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_FU_PLAN_01_PLAN AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    MIN(COALESCE(pp.visit_date::TIMESTAMP,
     pp.create_time)) AS FU_PLAN_AT,
    CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '1095 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_3Y_FLAG
FROM TMP_RTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN TMP_RTX_QCTAG_FU_PLAN_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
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
),
TMP_RTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    pl.FU_PLAN_AT AS FU_PLAN_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    pl.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_FU_PLAN_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_FU_PLAN_01_PLAN pl
ON m.ENCOUNTER_ID = pl.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = pl.HOSP_SCOPE_SOID 
AND m.SYS_SOID = pl.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WIN_3Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03033956_1 术后5年移植肾功能正常的肾脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033956_1 (术后5年移植肾功能正常的肾脏移植受者人次)
-- 表名：ads_inp_ktx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(graft_survival_5y_cnt) molecule_value from ads_inp_ktx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033956_1 (术后5年移植肾功能正常的肾脏移植受者人次)
-- 表名：DWS_INP_KTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_FUP_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_FUP_D.FUP_WINDOW_5Y_FLAG = 1 AND DWS_INP_KTX_FUP_D.GRAFT_SURVIVAL_5Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_FUP_D DWS_INP_KTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_FUP_D.IS_DEL = 0
  AND DWS_INP_KTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033956_1 (术后5年移植肾功能正常的肾脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_FOLLOWUP.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_FOLLOWUP.FU_WINDOW_5Y_FLAG = '98175' AND RTX_QCTAG_FOLLOWUP.SURVIVAL_5Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_FOLLOWUP RTX_QCTAG_FOLLOWUP
  WHERE RTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND RTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033956_1 (术后5年移植肾功能正常的肾脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_FOLLOWUP_MAIN AS (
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
FROM ods_wn_sm.th_busi_operation_info op
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_FOLLOWUP_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_END_AT,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.clibasic_surg_enc_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_FOLLOWUP_01_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    MAX(COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP)) AS FOLLOWUP_AT,
    CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1785 days' 
AND s.SURG_END_AT + INTERVAL '1905 days' 
AND LOWER(COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') || ' ' || COALESCE(sp.remark,
     '')) ~ '(功能正常|移植肾存活|graft.*surviv|肌酐.*正常)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_5Y_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '1825 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_5Y_FLAG
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN TMP_RTX_QCTAG_FOLLOWUP_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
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
),
TMP_RTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    fu.SURVIVAL_5Y_FLAG AS SURVIVAL_5Y_FLAG,
    fu.FU_WINDOW_5Y_FLAG AS FU_WINDOW_5Y_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_FOLLOWUP_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_FOLLOWUP_01_FU fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = fu.HOSP_SCOPE_SOID 
AND m.SYS_SOID = fu.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.SURVIVAL_5Y_FLAG AS SURVIVAL_5Y_FLAG,
    f.FU_WINDOW_5Y_FLAG AS FU_WINDOW_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_5Y_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_5Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03033957_1 术后5年应随访肾脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033957_1 (术后5年应随访肾脏移植手术计划人次)
-- 表名：ads_inp_ktx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(fup_sch_5y_cnt) molecule_value from ads_inp_ktx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033957_1 (术后5年应随访肾脏移植手术计划人次)
-- 表名：DWS_INP_KTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_KTX_FUP_SCH_D.KTX_SURGERY_FLAG = 1 AND DWS_INP_KTX_FUP_SCH_D.FUP_WINDOW_5Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_KTX_FUP_SCH_D DWS_INP_KTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_KTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_KTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_KTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_KTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_KTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033957_1 (术后5年应随访肾脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_KTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN RTX_QCTAG_FU_PLAN.RTX_SURGERY_FLAG = '98175' AND RTX_QCTAG_FU_PLAN.FU_WIN_5Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM RTX_QCTAG_FU_PLAN RTX_QCTAG_FU_PLAN
  WHERE RTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND RTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033957_1 (术后5年应随访肾脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 RTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_RTX_QCTAG_FU_PLAN_MAIN AS (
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
FROM ods_wn_sm.th_busi_operation_info op
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 

),
TMP_RTX_QCTAG_FU_PLAN_01_SURG AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_END_AT,
    CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM TMP_RTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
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
CAST(op.inhospitalno AS varchar) AS mahp_no,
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
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
NULL::varchar AS return_situation,
NULL::numeric AS actual_inpat_days,
NULL::numeric AS total_cost,
NULL::numeric AS diagnosis_id,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
CAST(op.diagnosisname AS varchar) AS diagnosis_name,
NULL::varchar AS diagnosis_type_no,
NULL::varchar AS diagnosis_type_name,
1::numeric AS event_flag,
0::numeric AS complain_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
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
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
0::numeric AS oper_l3_compl_flag,
0::numeric AS oper_l4_compl_flag,
0::numeric AS periop_death_flag,
0::numeric AS trans_flag,
0::numeric AS intraop_trans_flag,
0::numeric AS autotrans_flag,
0::numeric AS unplan_op_flag,
0::numeric AS unplan_reop_flag,
0::numeric AS unplan_reop31d_flag,
0::numeric AS unplan_reop48h_flag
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.clibasic_surg_enc_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
),
TMP_RTX_QCTAG_FU_PLAN_01_PLAN AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    MIN(COALESCE(pp.visit_date::TIMESTAMP,
     pp.create_time)) AS FU_PLAN_AT,
    CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '1825 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_5Y_FLAG
FROM TMP_RTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN TMP_RTX_QCTAG_FU_PLAN_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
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
),
TMP_RTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
    pl.FU_PLAN_AT AS FU_PLAN_AT,
    s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    pl.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_RTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN TMP_RTX_QCTAG_FU_PLAN_01_SURG s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN TMP_RTX_QCTAG_FU_PLAN_01_PLAN pl
ON m.ENCOUNTER_ID = pl.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = pl.HOSP_SCOPE_SOID 
AND m.SYS_SOID = pl.SYS_SOID
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
    f.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_RTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WIN_5Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```
