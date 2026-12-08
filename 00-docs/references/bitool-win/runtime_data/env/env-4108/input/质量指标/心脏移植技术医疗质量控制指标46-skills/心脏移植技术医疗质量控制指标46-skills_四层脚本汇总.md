# 心脏移植技术医疗质量控制指标46-skills 四层脚本汇总

- 画布名称：心脏移植技术医疗质量控制指标46-skills
- screen_id：499166459221575680
- 画布 ID：499166459221575691
- 可生成口径数量（原子/派生）：28
- 四层全部生成指标数量：28
- 生成时间：2026-12-08 00:00:19

## HSI03033894_1 通过伦理委员会讨论的心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033894_1 (通过伦理委员会讨论的心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ethics_approval_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033894_1 (通过伦理委员会讨论的心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_DIS_D.ETHICS_APPROVAL_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033894_1 (通过伦理委员会讨论的心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_SURG_RPT.ETHICS_APRV_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033894_1 (通过伦理委员会讨论的心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_02_FLAGS AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    CASE 
WHEN MAX(
CASE 
WHEN src.txt ~* '(伦理|伦理委员会|审批通过|讨论通过)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ETHICS_APRV_FLAG
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN (
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     oi.cs_name,
     oi.goods_name,
     oi.order_item_content,
     oi.order_search_content,
     co.clinical_summary,
     co.notes) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.ENCOUNTER_ID_SRC = oi.encounter_id
AND b.HOSPITAL_SOID_SRC = oi.hospital_soid
AND (oi.lake_del_flag = 0 
OR oi.lake_del_flag IS NULL)
LEFT JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
AND (co.lake_del_flag = 0 
OR co.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     bd.billing_resource_name,
     bd.billing_resource_no,
     bd.local_product_name,
     bd.national_catalog_product_name) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_bill_detail bd
ON b.ENCOUNTER_ID_SRC = bd.encounter_id
AND b.HOSPITAL_SOID_SRC = bd.hospital_soid
AND (bd.lake_del_flag = 0 
OR bd.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     es.inp_emr_section_display_name,
     es.inp_emr_section_name,
     es.inp_emr_section_plain_text,
     es.inp_emr_section_content) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_emr_section es
ON b.ENCOUNTER_ID_SRC = es.encounter_id
AND b.HOSPITAL_SOID_SRC = es.hospital_soid
AND (es.lake_del_flag = 0 
OR es.lake_del_flag IS NULL)
) src
ON b.ENCOUNTER_ID = src.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = src.HOSPITAL_SOID_SRC
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    flg.ETHICS_APRV_FLAG AS ETHICS_APRV_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_SURG_RPT_02_FLAGS flg
ON b.ENCOUNTER_ID = flg.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = flg.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.ETHICS_APRV_FLAG AS ETHICS_APRV_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.ETHICS_APRV_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033895_1 心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(htx_dis_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033896_1 术前进行有创肺动脉压监测的心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033896_1 (术前进行有创肺动脉压监测的心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(preop_inv_pap_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033896_1 (术前进行有创肺动脉压监测的心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_DIS_D.PREOP_INV_PAP_MONITOR_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033896_1 (术前进行有创肺动脉压监测的心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_SURG_RPT.PREOP_INV_PAP_MON_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033896_1 (术前进行有创肺动脉压监测的心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_02_FLAGS AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    CASE 
WHEN MAX(
CASE 
WHEN src.txt ~* '(有创肺动脉压|肺动脉压监测|Swan|漂浮导管|PAP)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PREOP_INV_PAP_MON_FLAG
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN (
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     oi.cs_name,
     oi.goods_name,
     oi.order_item_content,
     oi.order_search_content,
     co.clinical_summary,
     co.notes) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.ENCOUNTER_ID_SRC = oi.encounter_id
AND b.HOSPITAL_SOID_SRC = oi.hospital_soid
AND (oi.lake_del_flag = 0 
OR oi.lake_del_flag IS NULL)
LEFT JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
AND (co.lake_del_flag = 0 
OR co.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     bd.billing_resource_name,
     bd.billing_resource_no,
     bd.local_product_name,
     bd.national_catalog_product_name) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_bill_detail bd
ON b.ENCOUNTER_ID_SRC = bd.encounter_id
AND b.HOSPITAL_SOID_SRC = bd.hospital_soid
AND (bd.lake_del_flag = 0 
OR bd.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     es.inp_emr_section_display_name,
     es.inp_emr_section_name,
     es.inp_emr_section_plain_text,
     es.inp_emr_section_content) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_emr_section es
ON b.ENCOUNTER_ID_SRC = es.encounter_id
AND b.HOSPITAL_SOID_SRC = es.hospital_soid
AND (es.lake_del_flag = 0 
OR es.lake_del_flag IS NULL)
) src
ON b.ENCOUNTER_ID = src.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = src.HOSPITAL_SOID_SRC
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    flg.PREOP_INV_PAP_MON_FLAG AS PREOP_INV_PAP_MON_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_SURG_RPT_02_FLAGS flg
ON b.ENCOUNTER_ID = flg.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = flg.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.PREOP_INV_PAP_MON_FLAG AS PREOP_INV_PAP_MON_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.PREOP_INV_PAP_MON_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033895_1 心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(htx_dis_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033898_1 供体心脏缺血时间≤6小时的心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033898_1 (供体心脏缺血时间≤6小时的心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(donor_ischemia_le_6h_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033898_1 (供体心脏缺血时间≤6小时的心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_DIS_D.DONOR_ISCHEMIA_LE_6H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033898_1 (供体心脏缺血时间≤6小时的心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_SURG_RPT.DON_ISCH_LE_6H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033898_1 (供体心脏缺血时间≤6小时的心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_02_FLAGS AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    NULL::varchar AS DON_ISCH_LE_6H_FLAG
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    flg.DON_ISCH_LE_6H_FLAG AS DON_ISCH_LE_6H_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_SURG_RPT_02_FLAGS flg
ON b.ENCOUNTER_ID = flg.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = flg.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.DON_ISCH_LE_6H_FLAG AS DON_ISCH_LE_6H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.DON_ISCH_LE_6H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033895_1 心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(htx_dis_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033899_1 术中术后使用ECMO的心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033899_1 (术中术后使用ECMO的心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ecmo_use_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033899_1 (术中术后使用ECMO的心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_DIS_D.ECMO_USE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033899_1 (术中术后使用ECMO的心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_SURG_RPT.ECMO_USE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033899_1 (术中术后使用ECMO的心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_02_FLAGS AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    CASE 
WHEN MAX(
CASE 
WHEN src.txt ~* '(ECMO|体外膜肺氧合)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ECMO_USE_FLAG
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN (
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     oi.cs_name,
     oi.goods_name,
     oi.order_item_content,
     oi.order_search_content,
     co.clinical_summary,
     co.notes) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.ENCOUNTER_ID_SRC = oi.encounter_id
AND b.HOSPITAL_SOID_SRC = oi.hospital_soid
AND (oi.lake_del_flag = 0 
OR oi.lake_del_flag IS NULL)
LEFT JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
AND (co.lake_del_flag = 0 
OR co.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     bd.billing_resource_name,
     bd.billing_resource_no,
     bd.local_product_name,
     bd.national_catalog_product_name) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_bill_detail bd
ON b.ENCOUNTER_ID_SRC = bd.encounter_id
AND b.HOSPITAL_SOID_SRC = bd.hospital_soid
AND (bd.lake_del_flag = 0 
OR bd.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     es.inp_emr_section_display_name,
     es.inp_emr_section_name,
     es.inp_emr_section_plain_text,
     es.inp_emr_section_content) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_emr_section es
ON b.ENCOUNTER_ID_SRC = es.encounter_id
AND b.HOSPITAL_SOID_SRC = es.hospital_soid
AND (es.lake_del_flag = 0 
OR es.lake_del_flag IS NULL)
) src
ON b.ENCOUNTER_ID = src.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = src.HOSPITAL_SOID_SRC
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    flg.ECMO_USE_FLAG AS ECMO_USE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_SURG_RPT_02_FLAGS flg
ON b.ENCOUNTER_ID = flg.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = flg.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.ECMO_USE_FLAG AS ECMO_USE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.ECMO_USE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033895_1 心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(htx_dis_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033901_1 术中术后使用CRRT的心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033901_1 (术中术后使用CRRT的心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(crrt_use_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033901_1 (术中术后使用CRRT的心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_DIS_D.CRRT_USE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033901_1 (术中术后使用CRRT的心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_SURG_RPT.CRRT_USE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033901_1 (术中术后使用CRRT的心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_02_FLAGS AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    CASE 
WHEN MAX(
CASE 
WHEN src.txt ~* '(CRRT|连续性肾脏替代|连续肾脏替代)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CRRT_USE_FLAG
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN (
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     oi.cs_name,
     oi.goods_name,
     oi.order_item_content,
     oi.order_search_content,
     co.clinical_summary,
     co.notes) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.ENCOUNTER_ID_SRC = oi.encounter_id
AND b.HOSPITAL_SOID_SRC = oi.hospital_soid
AND (oi.lake_del_flag = 0 
OR oi.lake_del_flag IS NULL)
LEFT JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
AND (co.lake_del_flag = 0 
OR co.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     bd.billing_resource_name,
     bd.billing_resource_no,
     bd.local_product_name,
     bd.national_catalog_product_name) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_bill_detail bd
ON b.ENCOUNTER_ID_SRC = bd.encounter_id
AND b.HOSPITAL_SOID_SRC = bd.hospital_soid
AND (bd.lake_del_flag = 0 
OR bd.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     es.inp_emr_section_display_name,
     es.inp_emr_section_name,
     es.inp_emr_section_plain_text,
     es.inp_emr_section_content) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_emr_section es
ON b.ENCOUNTER_ID_SRC = es.encounter_id
AND b.HOSPITAL_SOID_SRC = es.hospital_soid
AND (es.lake_del_flag = 0 
OR es.lake_del_flag IS NULL)
) src
ON b.ENCOUNTER_ID = src.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = src.HOSPITAL_SOID_SRC
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    flg.CRRT_USE_FLAG AS CRRT_USE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_SURG_RPT_02_FLAGS flg
ON b.ENCOUNTER_ID = flg.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = flg.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.CRRT_USE_FLAG AS CRRT_USE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.CRRT_USE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033895_1 心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(htx_dis_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033902_1 术后机械通气时间≤48小时的心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033902_1 (术后机械通气时间≤48小时的心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(post_mv_le_48h_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033902_1 (术后机械通气时间≤48小时的心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_DIS_D.POST_MV_LE_48H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033902_1 (术后机械通气时间≤48小时的心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_SURG_RPT.POST_MV_LE_48H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033902_1 (术后机械通气时间≤48小时的心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_02_FLAGS AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    CASE 
WHEN MAX(
CASE 
WHEN src.txt ~* '(机械通气.*48|呼吸机.*48)' 
AND src.txt !~* '(大于48|超过48|>48)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE NULL 
END AS POST_MV_LE_48H_FLAG
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN (
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     oi.cs_name,
     oi.goods_name,
     oi.order_item_content,
     oi.order_search_content,
     co.clinical_summary,
     co.notes) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.ENCOUNTER_ID_SRC = oi.encounter_id
AND b.HOSPITAL_SOID_SRC = oi.hospital_soid
AND (oi.lake_del_flag = 0 
OR oi.lake_del_flag IS NULL)
LEFT JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
AND (co.lake_del_flag = 0 
OR co.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     bd.billing_resource_name,
     bd.billing_resource_no,
     bd.local_product_name,
     bd.national_catalog_product_name) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_bill_detail bd
ON b.ENCOUNTER_ID_SRC = bd.encounter_id
AND b.HOSPITAL_SOID_SRC = bd.hospital_soid
AND (bd.lake_del_flag = 0 
OR bd.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     es.inp_emr_section_display_name,
     es.inp_emr_section_name,
     es.inp_emr_section_plain_text,
     es.inp_emr_section_content) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_emr_section es
ON b.ENCOUNTER_ID_SRC = es.encounter_id
AND b.HOSPITAL_SOID_SRC = es.hospital_soid
AND (es.lake_del_flag = 0 
OR es.lake_del_flag IS NULL)
) src
ON b.ENCOUNTER_ID = src.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = src.HOSPITAL_SOID_SRC
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    flg.POST_MV_LE_48H_FLAG AS POST_MV_LE_48H_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_SURG_RPT_02_FLAGS flg
ON b.ENCOUNTER_ID = flg.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = flg.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.POST_MV_LE_48H_FLAG AS POST_MV_LE_48H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.POST_MV_LE_48H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033895_1 心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(htx_dis_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033903_1 术后出现并发症的心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033903_1 (术后出现并发症的心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(post_complication_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033903_1 (术后出现并发症的心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_DIS_D.POST_COMPLICATION_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033903_1 (术后出现并发症的心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_SURG_RPT.POST_COMPL_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033903_1 (术后出现并发症的心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    CASE
WHEN COALESCE(sx.death_flag,
     0) IN (1,
     98175)
OR COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%'
THEN '98175' 
ELSE '98176'
END AS DISCH_DEATH_FLAG,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS varchar) = out_vs.value_id
),
TMP_HTX_QCTAG_SURG_RPT_02_FLAGS AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    CASE
WHEN MAX(
CASE 
WHEN COALESCE(b.DISCH_DEATH_FLAG,
     '98176') = '98175' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
WHEN MAX(
CASE 
WHEN src.txt ~* '(并发症|排斥反应|感染|肾衰|脑卒中)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS POST_COMPL_FLAG
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN (
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     oi.cs_name,
     oi.goods_name,
     oi.order_item_content,
     oi.order_search_content,
     co.clinical_summary,
     co.notes) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.ENCOUNTER_ID_SRC = oi.encounter_id
AND b.HOSPITAL_SOID_SRC = oi.hospital_soid
AND (oi.lake_del_flag = 0 
OR oi.lake_del_flag IS NULL)
LEFT JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
AND (co.lake_del_flag = 0 
OR co.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     bd.billing_resource_name,
     bd.billing_resource_no,
     bd.local_product_name,
     bd.national_catalog_product_name) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_bill_detail bd
ON b.ENCOUNTER_ID_SRC = bd.encounter_id
AND b.HOSPITAL_SOID_SRC = bd.hospital_soid
AND (bd.lake_del_flag = 0 
OR bd.lake_del_flag IS NULL)
UNION ALL
SELECT
b.ENCOUNTER_ID,
b.HOSPITAL_SOID_SRC,
CONCAT_WS(' ',
     es.inp_emr_section_display_name,
     es.inp_emr_section_name,
     es.inp_emr_section_plain_text,
     es.inp_emr_section_content) AS txt
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
INNER JOIN ods_win60.inpatient_emr_section es
ON b.ENCOUNTER_ID_SRC = es.encounter_id
AND b.HOSPITAL_SOID_SRC = es.hospital_soid
AND (es.lake_del_flag = 0 
OR es.lake_del_flag IS NULL)
) src
ON b.ENCOUNTER_ID = src.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = src.HOSPITAL_SOID_SRC
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    flg.POST_COMPL_FLAG AS POST_COMPL_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_SURG_RPT_02_FLAGS flg
ON b.ENCOUNTER_ID = flg.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = flg.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.POST_COMPL_FLAG AS POST_COMPL_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.POST_COMPL_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033895_1 心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(htx_dis_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033904_1 心脏移植手术术后院内全因死亡人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033904_1 (心脏移植手术术后院内全因死亡人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(in_hosp_death_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033904_1 (心脏移植手术术后院内全因死亡人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_DIS_D.DEATH_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033904_1 (心脏移植手术术后院内全因死亡人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_SURG_RPT.DISCH_DEATH_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033904_1 (心脏移植手术术后院内全因死亡人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    CASE
WHEN COALESCE(sx.death_flag,
     0) IN (1,
     98175)
OR COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%'
THEN '98175' 
ELSE '98176'
END AS DISCH_DEATH_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS varchar) = out_vs.value_id
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.DISCH_DEATH_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033895_1 心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(htx_dis_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033905_1 术后30天存活心脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033905_1 (术后30天存活心脏移植受者人次)
-- 表名：ads_inp_htx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(survival_30d_cnt) molecule_value from ads_inp_htx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033905_1 (术后30天存活心脏移植受者人次)
-- 表名：DWS_INP_HTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_FUP_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_FUP_D.FUP_WINDOW_30D_FLAG = 1 AND DWS_INP_HTX_FUP_D.SURVIVAL_30D_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_FUP_D DWS_INP_HTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_FUP_D.IS_DEL = 0
  AND DWS_INP_HTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033905_1 (术后30天存活心脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_FOLLOWUP.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_FOLLOWUP.FU_WINDOW_30D_FLAG = '98175' AND HTX_QCTAG_FOLLOWUP.SURVIVAL_30D_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_FOLLOWUP HTX_QCTAG_FOLLOWUP
  WHERE HTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND HTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033905_1 (术后30天存活心脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_FOLLOWUP_CHANGED_ENCOUNTER AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID,
    ie.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie

UNION
SELECT sx.encounter_id,
     sx.hospital_soid
FROM (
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
) sx

UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM ods_win60.inpatient_record ir

UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM ods_win60.inp_patient_enc_diagnosis dx

UNION
SELECT co.encounter_id,
     co.hospital_soid
FROM ods_win60.inp_cli_order co

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.origin_code = CAST(ie.encounter_id AS varchar)

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_record ir
ON pp.biz_patid = ir.person_id
INNER JOIN ods_win60.inpatient_encounter ie
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_specialized_plan sp
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_record vr
INNER JOIN ods_sf.p_visit_plan_patient pp
ON vr.biz_code = pp.plan_patient_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

),
TMP_HTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID
FROM TMP_HTX_QCTAG_FOLLOWUP_CHANGED_ENCOUNTER ce
INNER JOIN ods_win60.inpatient_encounter ie
ON ce.encounter_id = ie.encounter_id
AND ce.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
),
TMP_HTX_QCTAG_FOLLOWUP_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    CAST(COALESCE(ir.person_id,
     ie.person_id) AS varchar) AS PERSON_ID,
    sx.surgery_end_at AS SURG_END_AT,
    '98175' AS HTX_SURGERY_FLAG,
    CASE
WHEN COALESCE(sx.death_flag,
     0) IN (1,
     98175)
OR COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%'
THEN COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     sx.surgery_end_at)
END AS DEATH_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
AND (ir.lake_del_flag = 0 
OR ir.lake_del_flag IS NULL)
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS varchar) = out_vs.value_id
),
TMP_HTX_QCTAG_FOLLOWUP_02_FOLLOWUP AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= b.SURG_END_AT 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= b.SURG_END_AT + INTERVAL '60 days' 
THEN 1 
ELSE 0 
END) = 1
AND COALESCE(MAX(
CASE 
WHEN b.DEATH_AT <= b.SURG_END_AT + INTERVAL '30 days' 
THEN 1 
ELSE 0 
END),
     0) = 0 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_30D_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(b.SURG_END_AT + INTERVAL '30 days' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_30D_FLAG
FROM TMP_HTX_QCTAG_FOLLOWUP_01_BASE b
LEFT JOIN ods_win60.inpatient_record ir
ON b.ENCOUNTER_ID_SRC = ir.encounter_id
AND b.HOSPITAL_SOID_SRC = ir.hospital_soid
AND (ir.lake_del_flag = 0 
OR ir.lake_del_flag IS NULL)
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON (
pp.business_id = b.ENCOUNTER_ID_SRC
OR pp.origin_code = b.ENCOUNTER_ID
OR pp.biz_patid = ir.person_id
)
AND (pp.is_delete = 0 
OR pp.is_delete IS NULL)
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_type = 1
AND (
vr.biz_code = pp.plan_patient_code
OR vr.biz_patid = pp.biz_patid
)
AND (vr.is_delete = 0 
OR vr.is_delete IS NULL)
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC,
     b.SURG_END_AT,
     b.HOSP_SCOPE_SOID,
     b.PERSON_ID
),
TMP_HTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    fu.SURVIVAL_30D_FLAG AS SURVIVAL_30D_FLAG,
    fu.FU_WINDOW_30D_FLAG AS FU_WINDOW_30D_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_FOLLOWUP_02_FOLLOWUP fu
ON b.ENCOUNTER_ID = fu.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = fu.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.SURVIVAL_30D_FLAG AS SURVIVAL_30D_FLAG,
    f.FU_WINDOW_30D_FLAG AS FU_WINDOW_30D_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_30D_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_30D_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03033906_1 术后30天应随访心脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033906_1 (术后30天应随访心脏移植手术计划人次)
-- 表名：ads_inp_htx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(fup_sch_30d_cnt) molecule_value from ads_inp_htx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033906_1 (术后30天应随访心脏移植手术计划人次)
-- 表名：DWS_INP_HTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_FUP_SCH_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_FUP_SCH_D.FUP_WINDOW_30D_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_FUP_SCH_D DWS_INP_HTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_HTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033906_1 (术后30天应随访心脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_FU_PLAN.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_FU_PLAN.FU_WIN_30D_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_FU_PLAN HTX_QCTAG_FU_PLAN
  WHERE HTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND HTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033906_1 (术后30天应随访心脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_FU_PLAN_CHANGED_ENCOUNTER AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID,
    ie.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie

UNION
SELECT sx.encounter_id,
     sx.hospital_soid
FROM (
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
) sx

UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM ods_win60.inpatient_record ir

UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM ods_win60.inp_patient_enc_diagnosis dx

UNION
SELECT co.encounter_id,
     co.hospital_soid
FROM ods_win60.inp_cli_order co

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.origin_code = CAST(ie.encounter_id AS varchar)

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_record ir
ON pp.biz_patid = ir.person_id
INNER JOIN ods_win60.inpatient_encounter ie
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_specialized_plan sp
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_record vr
INNER JOIN ods_sf.p_visit_plan_patient pp
ON vr.biz_code = pp.plan_patient_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

),
TMP_HTX_QCTAG_FU_PLAN_MAIN AS (
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC
FROM TMP_HTX_QCTAG_FU_PLAN_CHANGED_ENCOUNTER ce
INNER JOIN ods_win60.inpatient_encounter ie
ON ce.encounter_id = ie.encounter_id
AND ce.hospital_soid = ie.hospital_soid
),
TMP_HTX_QCTAG_FU_PLAN_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    sx.surgery_end_at AS SURG_END_AT,
    '98175' AS HTX_SURGERY_FLAG,
    CASE
WHEN COALESCE(sx.death_flag,
     0) IN (1,
     98175)
OR COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%'
THEN '98175' 
ELSE '98176'
END AS DISCH_DEATH_FLAG,
    CASE
WHEN COALESCE(sx.death_flag,
     0) IN (1,
     98175)
OR COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%'
THEN COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     sx.surgery_end_at)
END AS DEATH_AT,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS varchar) = out_vs.value_id
),
TMP_HTX_QCTAG_FU_PLAN_02_PLAN AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    COALESCE(MIN(COALESCE(pp.visit_date::timestamp,
     pp.visit_base_date::timestamp,
     pp.next_date::timestamp)),
     b.SURG_END_AT + INTERVAL '30 days') AS FU_PLAN_AT,
    CASE 
WHEN CURRENT_DATE >= CAST(b.SURG_END_AT + INTERVAL '30 days' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_30D_FLAG
FROM TMP_HTX_QCTAG_FU_PLAN_01_BASE b
LEFT JOIN ods_win60.inpatient_record ir
ON b.ENCOUNTER_ID_SRC = ir.encounter_id
AND b.HOSPITAL_SOID_SRC = ir.hospital_soid
AND (ir.lake_del_flag = 0 
OR ir.lake_del_flag IS NULL)
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON (
pp.business_id = b.ENCOUNTER_ID_SRC
OR pp.origin_code = b.ENCOUNTER_ID
OR pp.biz_patid = ir.person_id
)
AND (pp.is_delete = 0 
OR pp.is_delete IS NULL)
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC,
     b.SURG_END_AT,
     b.DISCH_DEATH_FLAG,
     b.DEATH_AT
),
TMP_HTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    p.FU_PLAN_AT AS FU_PLAN_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    p.FU_WIN_30D_FLAG AS FU_WIN_30D_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FU_PLAN_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_FU_PLAN_02_PLAN p
ON b.ENCOUNTER_ID = p.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = p.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.FU_WIN_30D_FLAG AS FU_WIN_30D_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WIN_30D_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03033911_1 术后5年存活心脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033911_1 (术后5年存活心脏移植受者人次)
-- 表名：ads_inp_htx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(survival_5y_cnt) molecule_value from ads_inp_htx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033911_1 (术后5年存活心脏移植受者人次)
-- 表名：DWS_INP_HTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_FUP_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_FUP_D.FUP_WINDOW_5Y_FLAG = 1 AND DWS_INP_HTX_FUP_D.SURVIVAL_5Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_FUP_D DWS_INP_HTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_FUP_D.IS_DEL = 0
  AND DWS_INP_HTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033911_1 (术后5年存活心脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_FOLLOWUP.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_FOLLOWUP.FU_WINDOW_5Y_FLAG = '98175' AND HTX_QCTAG_FOLLOWUP.SURVIVAL_5Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_FOLLOWUP HTX_QCTAG_FOLLOWUP
  WHERE HTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND HTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033911_1 (术后5年存活心脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_FOLLOWUP_CHANGED_ENCOUNTER AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID,
    ie.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie

UNION
SELECT sx.encounter_id,
     sx.hospital_soid
FROM (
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
) sx

UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM ods_win60.inpatient_record ir

UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM ods_win60.inp_patient_enc_diagnosis dx

UNION
SELECT co.encounter_id,
     co.hospital_soid
FROM ods_win60.inp_cli_order co

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.origin_code = CAST(ie.encounter_id AS varchar)

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_record ir
ON pp.biz_patid = ir.person_id
INNER JOIN ods_win60.inpatient_encounter ie
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_specialized_plan sp
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_record vr
INNER JOIN ods_sf.p_visit_plan_patient pp
ON vr.biz_code = pp.plan_patient_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

),
TMP_HTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID
FROM TMP_HTX_QCTAG_FOLLOWUP_CHANGED_ENCOUNTER ce
INNER JOIN ods_win60.inpatient_encounter ie
ON ce.encounter_id = ie.encounter_id
AND ce.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
),
TMP_HTX_QCTAG_FOLLOWUP_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    CAST(COALESCE(ir.person_id,
     ie.person_id) AS varchar) AS PERSON_ID,
    sx.surgery_end_at AS SURG_END_AT,
    '98175' AS HTX_SURGERY_FLAG,
    CASE
WHEN COALESCE(sx.death_flag,
     0) IN (1,
     98175)
OR COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%'
THEN COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     sx.surgery_end_at)
END AS DEATH_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
AND (ir.lake_del_flag = 0 
OR ir.lake_del_flag IS NULL)
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS varchar) = out_vs.value_id
),
TMP_HTX_QCTAG_FOLLOWUP_02_FOLLOWUP AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= b.SURG_END_AT + INTERVAL '5 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= b.SURG_END_AT + INTERVAL '5 years' + INTERVAL '35 days' 
THEN 1 
ELSE 0 
END) = 1
AND COALESCE(MAX(
CASE 
WHEN b.DEATH_AT <= b.SURG_END_AT + INTERVAL '5 years' 
THEN 1 
ELSE 0 
END),
     0) = 0 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_5Y_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(b.SURG_END_AT + INTERVAL '5 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_5Y_FLAG
FROM TMP_HTX_QCTAG_FOLLOWUP_01_BASE b
LEFT JOIN ods_win60.inpatient_record ir
ON b.ENCOUNTER_ID_SRC = ir.encounter_id
AND b.HOSPITAL_SOID_SRC = ir.hospital_soid
AND (ir.lake_del_flag = 0 
OR ir.lake_del_flag IS NULL)
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON (
pp.business_id = b.ENCOUNTER_ID_SRC
OR pp.origin_code = b.ENCOUNTER_ID
OR pp.biz_patid = ir.person_id
)
AND (pp.is_delete = 0 
OR pp.is_delete IS NULL)
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_type = 1
AND (
vr.biz_code = pp.plan_patient_code
OR vr.biz_patid = pp.biz_patid
)
AND (vr.is_delete = 0 
OR vr.is_delete IS NULL)
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC,
     b.SURG_END_AT,
     b.HOSP_SCOPE_SOID,
     b.PERSON_ID
),
TMP_HTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    fu.SURVIVAL_5Y_FLAG AS SURVIVAL_5Y_FLAG,
    fu.FU_WINDOW_5Y_FLAG AS FU_WINDOW_5Y_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_FOLLOWUP_02_FOLLOWUP fu
ON b.ENCOUNTER_ID = fu.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = fu.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.SURVIVAL_5Y_FLAG AS SURVIVAL_5Y_FLAG,
    f.FU_WINDOW_5Y_FLAG AS FU_WINDOW_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_5Y_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_5Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03033912_1 术后5年应随访心脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033912_1 (术后5年应随访心脏移植手术计划人次)
-- 表名：ads_inp_htx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(fup_sch_5y_cnt) molecule_value from ads_inp_htx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033912_1 (术后5年应随访心脏移植手术计划人次)
-- 表名：DWS_INP_HTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_FUP_SCH_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_FUP_SCH_D.FUP_WINDOW_5Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_FUP_SCH_D DWS_INP_HTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_HTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033912_1 (术后5年应随访心脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_FU_PLAN.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_FU_PLAN.FU_WIN_5Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_FU_PLAN HTX_QCTAG_FU_PLAN
  WHERE HTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND HTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033912_1 (术后5年应随访心脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_FU_PLAN_CHANGED_ENCOUNTER AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID,
    ie.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie

UNION
SELECT sx.encounter_id,
     sx.hospital_soid
FROM (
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
) sx

UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM ods_win60.inpatient_record ir

UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM ods_win60.inp_patient_enc_diagnosis dx

UNION
SELECT co.encounter_id,
     co.hospital_soid
FROM ods_win60.inp_cli_order co

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.origin_code = CAST(ie.encounter_id AS varchar)

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_record ir
ON pp.biz_patid = ir.person_id
INNER JOIN ods_win60.inpatient_encounter ie
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_specialized_plan sp
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_record vr
INNER JOIN ods_sf.p_visit_plan_patient pp
ON vr.biz_code = pp.plan_patient_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

),
TMP_HTX_QCTAG_FU_PLAN_MAIN AS (
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC
FROM TMP_HTX_QCTAG_FU_PLAN_CHANGED_ENCOUNTER ce
INNER JOIN ods_win60.inpatient_encounter ie
ON ce.encounter_id = ie.encounter_id
AND ce.hospital_soid = ie.hospital_soid
),
TMP_HTX_QCTAG_FU_PLAN_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    sx.surgery_end_at AS SURG_END_AT,
    '98175' AS HTX_SURGERY_FLAG,
    CASE
WHEN COALESCE(sx.death_flag,
     0) IN (1,
     98175)
OR COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%'
THEN '98175' 
ELSE '98176'
END AS DISCH_DEATH_FLAG,
    CASE
WHEN COALESCE(sx.death_flag,
     0) IN (1,
     98175)
OR COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%'
THEN COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     sx.surgery_end_at)
END AS DEATH_AT,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS varchar) = out_vs.value_id
),
TMP_HTX_QCTAG_FU_PLAN_02_PLAN AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    COALESCE(MIN(COALESCE(pp.visit_date::timestamp,
     pp.visit_base_date::timestamp,
     pp.next_date::timestamp)),
     b.SURG_END_AT + INTERVAL '30 days') AS FU_PLAN_AT,
    CASE 
WHEN CURRENT_DATE >= CAST(b.SURG_END_AT + INTERVAL '5 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_5Y_FLAG
FROM TMP_HTX_QCTAG_FU_PLAN_01_BASE b
LEFT JOIN ods_win60.inpatient_record ir
ON b.ENCOUNTER_ID_SRC = ir.encounter_id
AND b.HOSPITAL_SOID_SRC = ir.hospital_soid
AND (ir.lake_del_flag = 0 
OR ir.lake_del_flag IS NULL)
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON (
pp.business_id = b.ENCOUNTER_ID_SRC
OR pp.origin_code = b.ENCOUNTER_ID
OR pp.biz_patid = ir.person_id
)
AND (pp.is_delete = 0 
OR pp.is_delete IS NULL)
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC,
     b.SURG_END_AT,
     b.DISCH_DEATH_FLAG,
     b.DEATH_AT
),
TMP_HTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    p.FU_PLAN_AT AS FU_PLAN_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    p.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FU_PLAN_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_FU_PLAN_02_PLAN p
ON b.ENCOUNTER_ID = p.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = p.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WIN_5Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03033913_1 术后10年存活心脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033913_1 (术后10年存活心脏移植受者人次)
-- 表名：ads_inp_htx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(survival_10y_cnt) molecule_value from ads_inp_htx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033913_1 (术后10年存活心脏移植受者人次)
-- 表名：DWS_INP_HTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_FUP_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_FUP_D.FUP_WINDOW_10Y_FLAG = 1 AND DWS_INP_HTX_FUP_D.SURVIVAL_10Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_FUP_D DWS_INP_HTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_FUP_D.IS_DEL = 0
  AND DWS_INP_HTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033913_1 (术后10年存活心脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_FOLLOWUP.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_FOLLOWUP.FU_WINDOW_10Y_FLAG = '98175' AND HTX_QCTAG_FOLLOWUP.SURVIVAL_10Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_FOLLOWUP HTX_QCTAG_FOLLOWUP
  WHERE HTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND HTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033913_1 (术后10年存活心脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_FOLLOWUP_CHANGED_ENCOUNTER AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID,
    ie.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie

UNION
SELECT sx.encounter_id,
     sx.hospital_soid
FROM (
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
) sx

UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM ods_win60.inpatient_record ir

UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM ods_win60.inp_patient_enc_diagnosis dx

UNION
SELECT co.encounter_id,
     co.hospital_soid
FROM ods_win60.inp_cli_order co

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.origin_code = CAST(ie.encounter_id AS varchar)

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_record ir
ON pp.biz_patid = ir.person_id
INNER JOIN ods_win60.inpatient_encounter ie
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_specialized_plan sp
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_record vr
INNER JOIN ods_sf.p_visit_plan_patient pp
ON vr.biz_code = pp.plan_patient_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

),
TMP_HTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID
FROM TMP_HTX_QCTAG_FOLLOWUP_CHANGED_ENCOUNTER ce
INNER JOIN ods_win60.inpatient_encounter ie
ON ce.encounter_id = ie.encounter_id
AND ce.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
),
TMP_HTX_QCTAG_FOLLOWUP_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    CAST(COALESCE(ir.person_id,
     ie.person_id) AS varchar) AS PERSON_ID,
    sx.surgery_end_at AS SURG_END_AT,
    '98175' AS HTX_SURGERY_FLAG,
    CASE
WHEN COALESCE(sx.death_flag,
     0) IN (1,
     98175)
OR COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%'
THEN COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     sx.surgery_end_at)
END AS DEATH_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
AND (ir.lake_del_flag = 0 
OR ir.lake_del_flag IS NULL)
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS varchar) = out_vs.value_id
),
TMP_HTX_QCTAG_FOLLOWUP_02_FOLLOWUP AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= b.SURG_END_AT + INTERVAL '10 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= b.SURG_END_AT + INTERVAL '10 years' + INTERVAL '35 days' 
THEN 1 
ELSE 0 
END) = 1
AND COALESCE(MAX(
CASE 
WHEN b.DEATH_AT <= b.SURG_END_AT + INTERVAL '10 years' 
THEN 1 
ELSE 0 
END),
     0) = 0 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_10Y_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(b.SURG_END_AT + INTERVAL '10 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_10Y_FLAG
FROM TMP_HTX_QCTAG_FOLLOWUP_01_BASE b
LEFT JOIN ods_win60.inpatient_record ir
ON b.ENCOUNTER_ID_SRC = ir.encounter_id
AND b.HOSPITAL_SOID_SRC = ir.hospital_soid
AND (ir.lake_del_flag = 0 
OR ir.lake_del_flag IS NULL)
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON (
pp.business_id = b.ENCOUNTER_ID_SRC
OR pp.origin_code = b.ENCOUNTER_ID
OR pp.biz_patid = ir.person_id
)
AND (pp.is_delete = 0 
OR pp.is_delete IS NULL)
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_type = 1
AND (
vr.biz_code = pp.plan_patient_code
OR vr.biz_patid = pp.biz_patid
)
AND (vr.is_delete = 0 
OR vr.is_delete IS NULL)
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC,
     b.SURG_END_AT,
     b.HOSP_SCOPE_SOID,
     b.PERSON_ID
),
TMP_HTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    fu.SURVIVAL_10Y_FLAG AS SURVIVAL_10Y_FLAG,
    fu.FU_WINDOW_10Y_FLAG AS FU_WINDOW_10Y_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_FOLLOWUP_02_FOLLOWUP fu
ON b.ENCOUNTER_ID = fu.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = fu.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.SURVIVAL_10Y_FLAG AS SURVIVAL_10Y_FLAG,
    f.FU_WINDOW_10Y_FLAG AS FU_WINDOW_10Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_10Y_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_10Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03033914_1 术后10年应随访心脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033914_1 (术后10年应随访心脏移植手术计划人次)
-- 表名：ads_inp_htx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(fup_sch_10y_cnt) molecule_value from ads_inp_htx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033914_1 (术后10年应随访心脏移植手术计划人次)
-- 表名：DWS_INP_HTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_FUP_SCH_D.HTX_SURGERY_FLAG = 1 AND DWS_INP_HTX_FUP_SCH_D.FUP_WINDOW_10Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_FUP_SCH_D DWS_INP_HTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_HTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033914_1 (术后10年应随访心脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_FU_PLAN.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_FU_PLAN.FU_WIN_10Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_FU_PLAN HTX_QCTAG_FU_PLAN
  WHERE HTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND HTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033914_1 (术后10年应随访心脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_FU_PLAN_CHANGED_ENCOUNTER AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID,
    ie.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie

UNION
SELECT sx.encounter_id,
     sx.hospital_soid
FROM (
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
) sx

UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM ods_win60.inpatient_record ir

UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM ods_win60.inp_patient_enc_diagnosis dx

UNION
SELECT co.encounter_id,
     co.hospital_soid
FROM ods_win60.inp_cli_order co

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.origin_code = CAST(ie.encounter_id AS varchar)

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_record ir
ON pp.biz_patid = ir.person_id
INNER JOIN ods_win60.inpatient_encounter ie
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_specialized_plan sp
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_record vr
INNER JOIN ods_sf.p_visit_plan_patient pp
ON vr.biz_code = pp.plan_patient_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

),
TMP_HTX_QCTAG_FU_PLAN_MAIN AS (
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC
FROM TMP_HTX_QCTAG_FU_PLAN_CHANGED_ENCOUNTER ce
INNER JOIN ods_win60.inpatient_encounter ie
ON ce.encounter_id = ie.encounter_id
AND ce.hospital_soid = ie.hospital_soid
),
TMP_HTX_QCTAG_FU_PLAN_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
    sx.surgery_end_at AS SURG_END_AT,
    '98175' AS HTX_SURGERY_FLAG,
    CASE
WHEN COALESCE(sx.death_flag,
     0) IN (1,
     98175)
OR COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%'
THEN '98175' 
ELSE '98176'
END AS DISCH_DEATH_FLAG,
    CASE
WHEN COALESCE(sx.death_flag,
     0) IN (1,
     98175)
OR COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%'
THEN COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     sx.surgery_end_at)
END AS DEATH_AT,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS varchar) = out_vs.value_id
),
TMP_HTX_QCTAG_FU_PLAN_02_PLAN AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    COALESCE(MIN(COALESCE(pp.visit_date::timestamp,
     pp.visit_base_date::timestamp,
     pp.next_date::timestamp)),
     b.SURG_END_AT + INTERVAL '30 days') AS FU_PLAN_AT,
    CASE 
WHEN CURRENT_DATE >= CAST(b.SURG_END_AT + INTERVAL '10 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_10Y_FLAG
FROM TMP_HTX_QCTAG_FU_PLAN_01_BASE b
LEFT JOIN ods_win60.inpatient_record ir
ON b.ENCOUNTER_ID_SRC = ir.encounter_id
AND b.HOSPITAL_SOID_SRC = ir.hospital_soid
AND (ir.lake_del_flag = 0 
OR ir.lake_del_flag IS NULL)
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON (
pp.business_id = b.ENCOUNTER_ID_SRC
OR pp.origin_code = b.ENCOUNTER_ID
OR pp.biz_patid = ir.person_id
)
AND (pp.is_delete = 0 
OR pp.is_delete IS NULL)
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC,
     b.SURG_END_AT,
     b.DISCH_DEATH_FLAG,
     b.DEATH_AT
),
TMP_HTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    p.FU_PLAN_AT AS FU_PLAN_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    p.FU_WIN_10Y_FLAG AS FU_WIN_10Y_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FU_PLAN_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_FU_PLAN_02_PLAN p
ON b.ENCOUNTER_ID = p.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = p.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.FU_WIN_10Y_FLAG AS FU_WIN_10Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.FU_WIN_10Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03033915_1 心脏移植手术上报数据完整度得分总和

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033915_1 (心脏移植手术上报数据完整度得分总和)
-- 表名：ads_qc_htx_rpt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(data_compl_score_sum) molecule_value from ads_qc_htx_rpt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033915_1 (心脏移植手术上报数据完整度得分总和)
-- 表名：DWS_QC_HTX_RPT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_QC_HTX_RPT_D.HTX_SURGERY_FLAG = 1 THEN DWS_QC_HTX_RPT_D.DATA_COMPLETENESS_SCORE ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_QC_HTX_RPT_D DWS_QC_HTX_RPT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_QC_HTX_RPT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_QC_HTX_RPT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_QC_HTX_RPT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_QC_HTX_RPT_D.IS_DEL = 0
  AND DWS_QC_HTX_RPT_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033915_1 (心脏移植手术上报数据完整度得分总和)
-- 数据来源：从 DWS 表 DWS_QC_HTX_RPT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN HTX_QCTAG_SURG_RPT.DATA_COMPL_SCORE ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.UPLOAD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033915_1 (心脏移植手术上报数据完整度得分总和)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    '98175' AS HTX_SURGERY_FLAG,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_02_FLAGS AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    NULL::timestamp AS UPLOAD_AT,
    NULL::numeric(9,
    2) AS DATA_COMPL_SCORE
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    flg.UPLOAD_AT AS UPLOAD_AT,
    flg.DATA_COMPL_SCORE AS DATA_COMPL_SCORE,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_SURG_RPT_02_FLAGS flg
ON b.ENCOUNTER_ID = flg.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = flg.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.UPLOAD_AT AS UPLOAD_AT,
    f.DATA_COMPL_SCORE AS DATA_COMPL_SCORE,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN TARGET_ROWS.DATA_COMPL_SCORE ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.UPLOAD_AT BETWEEN @kssj AND @jssj;
```

## HSI03033895_1 心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(htx_dis_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033916_1 72小时内及时报送心脏移植手术数据例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033916_1 (72小时内及时报送心脏移植手术数据例数)
-- 表名：ads_qc_htx_rpt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(report_72h_cnt) molecule_value from ads_qc_htx_rpt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033916_1 (72小时内及时报送心脏移植手术数据例数)
-- 表名：DWS_QC_HTX_RPT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_QC_HTX_RPT_D.HTX_SURGERY_FLAG = 1 AND DWS_QC_HTX_RPT_D.REPORT_WITHIN_72H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_QC_HTX_RPT_D DWS_QC_HTX_RPT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_QC_HTX_RPT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_QC_HTX_RPT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_QC_HTX_RPT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_QC_HTX_RPT_D.IS_DEL = 0
  AND DWS_QC_HTX_RPT_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033916_1 (72小时内及时报送心脏移植手术数据例数)
-- 数据来源：从 DWS 表 DWS_QC_HTX_RPT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' AND HTX_QCTAG_SURG_RPT.RPT_WITHIN_72H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.UPLOAD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033916_1 (72小时内及时报送心脏移植手术数据例数)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    '98175' AS HTX_SURGERY_FLAG,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_02_FLAGS AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    NULL::timestamp AS UPLOAD_AT,
    NULL::varchar AS RPT_WITHIN_72H_FLAG
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
GROUP BY b.ENCOUNTER_ID,
     b.HOSPITAL_SOID_SRC
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    flg.UPLOAD_AT AS UPLOAD_AT,
    flg.RPT_WITHIN_72H_FLAG AS RPT_WITHIN_72H_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HTX_QCTAG_SURG_RPT_02_FLAGS flg
ON b.ENCOUNTER_ID = flg.ENCOUNTER_ID
AND b.HOSPITAL_SOID_SRC = flg.HOSPITAL_SOID_SRC
),
TARGET_ROWS AS (
SELECT
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.UPLOAD_AT AS UPLOAD_AT,
    f.RPT_WITHIN_72H_FLAG AS RPT_WITHIN_72H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.RPT_WITHIN_72H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.UPLOAD_AT BETWEEN @kssj AND @jssj;
```

## HSI03033895_1 心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(htx_dis_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033917_1 心脏移植受者出院随访数据完整度得分总和

- 是否补录类：
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033917_1 (心脏移植受者出院随访数据完整度得分总和)
-- 表名：ads_qc_htx_fup_rpt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(fup_compl_score_sum) molecule_value from ads_qc_htx_fup_rpt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033917_1 (心脏移植受者出院随访数据完整度得分总和)
-- 表名：DWS_QC_HTX_FUP_RPT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_QC_HTX_FUP_RPT_D.HTX_SURGERY_FLAG = 1 THEN DWS_QC_HTX_FUP_RPT_D.FOLLOW_UP_COMPLETENESS_SCORE ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_QC_HTX_FUP_RPT_D DWS_QC_HTX_FUP_RPT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_QC_HTX_FUP_RPT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_QC_HTX_FUP_RPT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_QC_HTX_FUP_RPT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_QC_HTX_FUP_RPT_D.IS_DEL = 0
  AND DWS_QC_HTX_FUP_RPT_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033917_1 (心脏移植受者出院随访数据完整度得分总和)
-- 数据来源：从 DWS 表 DWS_QC_HTX_FUP_RPT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_FOLLOWUP.HTX_SURGERY_FLAG = '98175' THEN HTX_QCTAG_FOLLOWUP.DATA_COMPL_SCORE ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_FOLLOWUP HTX_QCTAG_FOLLOWUP
  WHERE HTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND HTX_QCTAG_FOLLOWUP.UPLOAD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033917_1 (心脏移植受者出院随访数据完整度得分总和)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_FOLLOWUP_CHANGED_ENCOUNTER AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID,
    ie.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie

UNION
SELECT sx.encounter_id,
     sx.hospital_soid
FROM (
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
) sx

UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM ods_win60.inpatient_record ir

UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM ods_win60.inp_patient_enc_diagnosis dx

UNION
SELECT co.encounter_id,
     co.hospital_soid
FROM ods_win60.inp_cli_order co

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.origin_code = CAST(ie.encounter_id AS varchar)

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_plan_patient pp
INNER JOIN ods_win60.inpatient_record ir
ON pp.biz_patid = ir.person_id
INNER JOIN ods_win60.inpatient_encounter ie
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_specialized_plan sp
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM ods_sf.p_visit_record vr
INNER JOIN ods_sf.p_visit_plan_patient pp
ON vr.biz_code = pp.plan_patient_code
INNER JOIN ods_win60.inpatient_encounter ie
ON pp.business_id = ie.encounter_id

),
TMP_HTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT DISTINCT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC
FROM TMP_HTX_QCTAG_FOLLOWUP_CHANGED_ENCOUNTER ce
INNER JOIN ods_win60.inpatient_encounter ie
ON ce.encounter_id = ie.encounter_id
AND ce.hospital_soid = ie.hospital_soid
),
TMP_HTX_QCTAG_FOLLOWUP_01_BASE AS (
SELECT
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    NULL::timestamp AS UPLOAD_AT,
    NULL::numeric(9,
    2) AS DATA_COMPL_SCORE,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.UPLOAD_AT AS UPLOAD_AT,
    f.DATA_COMPL_SCORE AS DATA_COMPL_SCORE,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN TARGET_ROWS.DATA_COMPL_SCORE ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.UPLOAD_AT BETWEEN @kssj AND @jssj;
```

## HSI03033895_1 心脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：ads_inp_htx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(htx_dis_cnt) molecule_value from ads_inp_htx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 表名：DWS_INP_HTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_HTX_DIS_D.HTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_HTX_DIS_D DWS_INP_HTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_HTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_HTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_HTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_HTX_DIS_D.IS_DEL = 0
  AND DWS_INP_HTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_HTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HTX_QCTAG_SURG_RPT.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HTX_QCTAG_SURG_RPT HTX_QCTAG_SURG_RPT
  WHERE HTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND HTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033895_1 (心脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 HTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HTX_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'



UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

),
TMP_HTX_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    COALESCE(ie.discharged_from_hospital_at,
     ie.discharged_at,
     ie.discharged_from_ward_at) AS DISCHARGE_AT,
    '98175' AS HTX_SURGERY_FLAG,
    0 AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
INNER JOIN (
SELECT
clibasic_surg_enc_info_id,
encounter_id,
hospital_soid,
surgery_start_at,
surgery_end_at,
surgery_no,
surgery_name,
death_flag,
created_at,
lake_modified_at
FROM (
SELECT
sx.clibasic_surg_enc_info_id,
sx.encounter_id,
sx.hospital_soid,
sx.surgery_start_at,
sx.surgery_end_at,
sx.surgery_no,
sx.surgery_name,
sx.death_flag,
sx.created_at,
sx.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY sx.encounter_id,
     sx.hospital_soid
ORDER BY sx.surgery_start_at NULLS LAST,
     sx.clibasic_surg_enc_info_id NULLS LAST
) AS rn
FROM (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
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
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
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
MAX(lake_modified_at) AS lake_modified_at,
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
) sx
WHERE COALESCE(sx.lake_del_flag,
     0) = 0
AND (
sx.surgery_no LIKE '37.51%'
OR sx.surgery_name LIKE '%心脏移植%'
)
) x
WHERE rn = 1
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HTX_SURGERY_FLAG AS HTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```
