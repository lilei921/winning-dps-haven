# 异基因造血干细胞移植技术临床应用质量控制指标28-skills 四层脚本汇总

- 画布名称：异基因造血干细胞移植技术临床应用质量控制指标28-skills
- screen_id：500113102225868800
- 画布 ID：500113102225868810
- 可生成口径数量（原子/派生）：16
- 四层全部生成指标数量：16
- 生成时间：2026-12-08 00:00:19

## HSI03034413_1 异基因造血干细胞移植适应证正确出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034413_1 (异基因造血干细胞移植适应证正确出院人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(indication_ok_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034413_1 (异基因造血干细胞移植适应证正确出院人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 AND DWS_INP_AHSCT_DIS_D.INDICATION_OK_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034413_1 (异基因造血干细胞移植适应证正确出院人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' AND HSCT_QCTAG_SURG_RPT.INDIC_EVAL_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034413_1 (异基因造血干细胞移植适应证正确出院人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_05_EMR AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.SYS_SOID AS SYS_SOID,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN COALESCE(b.DIAG_TOTAL_CNT,
     0) > 0 
THEN '98175' 
ELSE '98176' 
END AS INDIC_EVAL_FLAG
FROM base_p b
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    emr.INDIC_EVAL_FLAG AS INDIC_EVAL_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HSCT_QCTAG_SURG_RPT_05_EMR emr
ON b.ENCOUNTER_ID = emr.ENCOUNTER_ID
AND b.SYS_SOID = emr.SYS_SOID
AND b.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.INDIC_EVAL_FLAG AS INDIC_EVAL_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' AND TARGET_ROWS.INDIC_EVAL_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034414_1 异基因造血干细胞移植出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ahsct_dis_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034416_1 异基因造血干细胞移植重度急性GVHD出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034416_1 (异基因造血干细胞移植重度急性GVHD出院人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(severe_agvhd_100d_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034416_1 (异基因造血干细胞移植重度急性GVHD出院人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 AND DWS_INP_AHSCT_DIS_D.SEVERE_AGVHD_100D_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034416_1 (异基因造血干细胞移植重度急性GVHD出院人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' AND HSCT_QCTAG_SURG_RPT.SEV_AGVHD_100D_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034416_1 (异基因造血干细胞移植重度急性GVHD出院人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_05_EMR AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.SYS_SOID AS SYS_SOID,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    OR）——
CASE
WHEN COALESCE(gv.ACUTE_ANY_FLAG,
     0) = 1 
OR COALESCE(emr.SEV_100D_FLAG,
     0) = 1 
THEN '98175' 
ELSE '98176'
END AS SEV_AGVHD_100D_FLAG
FROM base_p b
LEFT JOIN gvhd_p gv
ON b.ENCOUNTER_ID = gv.ENCOUNTER_ID
AND b.SYS_SOID = gv.SYS_SOID
AND b.HOSP_SCOPE_SOID = gv.HOSP_SCOPE_SOID
LEFT JOIN gvhd_emr_grade emr
ON b.ENCOUNTER_ID = emr.ENCOUNTER_ID
AND b.SYS_SOID = emr.SYS_SOID
AND b.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    emr.SEV_AGVHD_100D_FLAG AS SEV_AGVHD_100D_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HSCT_QCTAG_SURG_RPT_05_EMR emr
ON b.ENCOUNTER_ID = emr.ENCOUNTER_ID
AND b.SYS_SOID = emr.SYS_SOID
AND b.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.SEV_AGVHD_100D_FLAG AS SEV_AGVHD_100D_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' AND TARGET_ROWS.SEV_AGVHD_100D_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034414_1 异基因造血干细胞移植出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ahsct_dis_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034417_1 异基因造血干细胞移植慢性GVHD出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034417_1 (异基因造血干细胞移植慢性GVHD出院人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(cgvhd_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034417_1 (异基因造血干细胞移植慢性GVHD出院人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 AND DWS_INP_AHSCT_DIS_D.CGVHD_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034417_1 (异基因造血干细胞移植慢性GVHD出院人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' AND HSCT_QCTAG_SURG_RPT.CGVHD_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034417_1 (异基因造血干细胞移植慢性GVHD出院人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_05_EMR AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.SYS_SOID AS SYS_SOID,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE
WHEN COALESCE(gv.CHRONIC_ANY_FLAG,
     0) = 1 
THEN '98175' 
ELSE '98176'
END AS CGVHD_FLAG
FROM base_p b
LEFT JOIN gvhd_p gv
ON b.ENCOUNTER_ID = gv.ENCOUNTER_ID
AND b.SYS_SOID = gv.SYS_SOID
AND b.HOSP_SCOPE_SOID = gv.HOSP_SCOPE_SOID
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    emr.CGVHD_FLAG AS CGVHD_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HSCT_QCTAG_SURG_RPT_05_EMR emr
ON b.ENCOUNTER_ID = emr.ENCOUNTER_ID
AND b.SYS_SOID = emr.SYS_SOID
AND b.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.CGVHD_FLAG AS CGVHD_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' AND TARGET_ROWS.CGVHD_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034414_1 异基因造血干细胞移植出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ahsct_dis_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034418_1 异基因造血干细胞移植术后100天内非复发死亡人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034418_1 (异基因造血干细胞移植术后100天内非复发死亡人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(nrm_100d_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034418_1 (异基因造血干细胞移植术后100天内非复发死亡人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 AND DWS_INP_AHSCT_DIS_D.NRM_100D_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034418_1 (异基因造血干细胞移植术后100天内非复发死亡人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' AND HSCT_QCTAG_SURG_RPT.NRM_100D_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034418_1 (异基因造血干细胞移植术后100天内非复发死亡人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_05_EMR AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.SYS_SOID AS SYS_SOID,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE
WHEN dd.DEATH_AT_100D IS NOT NULL
AND COALESCE(gv.RELAPSE_100D_FLAG,
     0) = 0
AND COALESCE(rle.RELAPSE_100D_EMR_FLAG,
     0) = 0
THEN '98175' 
ELSE '98176'
END AS NRM_100D_FLAG
FROM base_p b
LEFT JOIN gvhd_p gv
ON b.ENCOUNTER_ID = gv.ENCOUNTER_ID
AND b.SYS_SOID = gv.SYS_SOID
AND b.HOSP_SCOPE_SOID = gv.HOSP_SCOPE_SOID
LEFT JOIN relapse_emr rle
ON b.ENCOUNTER_ID = rle.ENCOUNTER_ID
AND b.SYS_SOID = rle.SYS_SOID
AND b.HOSP_SCOPE_SOID = rle.HOSP_SCOPE_SOID
LEFT JOIN death_100d dd
ON b.ENCOUNTER_ID = dd.ENCOUNTER_ID
AND b.SYS_SOID = dd.SYS_SOID
AND b.HOSP_SCOPE_SOID = dd.HOSP_SCOPE_SOID
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    emr.NRM_100D_FLAG AS NRM_100D_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HSCT_QCTAG_SURG_RPT_05_EMR emr
ON b.ENCOUNTER_ID = emr.ENCOUNTER_ID
AND b.SYS_SOID = emr.SYS_SOID
AND b.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.NRM_100D_FLAG AS NRM_100D_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' AND TARGET_ROWS.NRM_100D_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034414_1 异基因造血干细胞移植出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ahsct_dis_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034419_1 异基因造血干细胞移植1年随访存活人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034419_1 (异基因造血干细胞移植1年随访存活人次)
-- 表名：ads_inp_ahsct_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(os_1y_cnt) molecule_value from ads_inp_ahsct_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034419_1 (异基因造血干细胞移植1年随访存活人次)
-- 表名：DWS_INP_AHSCT_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_INP_AHSCT_FUP_D.AHSCT_SURGERY_FLAG, DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG) = 1 AND DWS_INP_AHSCT_FUP_D.OS_1Y_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_FUP_D DWS_INP_AHSCT_FUP_D
LEFT JOIN ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
    ON CAST(DWS_INP_AHSCT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_FUP_D.ENCOUNTER_ID = DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID
   AND DWS_INP_AHSCT_DIS_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_FUP_D.IS_DEL = 0
  AND DWS_INP_AHSCT_FUP_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034419_1 (异基因造血干细胞移植1年随访存活人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(SRC.AHSCT_SURGERY_FLAG, DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG) = 1 AND SRC.OS_1Y_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM (
SELECT
    HSCT_QCTAG_FOLLOWUP.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(HSCT_QCTAG_FOLLOWUP.IS_DEL AS INTEGER) AS IS_DEL,
    HSCT_QCTAG_FOLLOWUP.ENCOUNTER_ID AS ENCOUNTER_ID,
    HSCT_QCTAG_FOLLOWUP.DISCHARGE_AT AS DISCHARGED_AT,
    CASE WHEN HSCT_QCTAG_FOLLOWUP.AHSCT_SURGERY_FLAG = '98175' THEN 1 WHEN HSCT_QCTAG_FOLLOWUP.AHSCT_SURGERY_FLAG = '98176' THEN 0 ELSE NULL END AS AHSCT_SURGERY_FLAG,
    CASE WHEN HSCT_QCTAG_FOLLOWUP.OS_1Y_FLAG = '98175' THEN 1 WHEN HSCT_QCTAG_FOLLOWUP.OS_1Y_FLAG = '98176' THEN 0 ELSE NULL END AS OS_1Y_FLAG
FROM HSCT_QCTAG_FOLLOWUP HSCT_QCTAG_FOLLOWUP
) SRC
LEFT JOIN (
SELECT
        CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98176' THEN 0 ELSE NULL END AS AHSCT_SURGERY_FLAG,
        HSCT_QCTAG_SURG_RPT.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
        HSCT_QCTAG_SURG_RPT.ENCOUNTER_ID AS ENCOUNTER_ID,
        HSCT_QCTAG_SURG_RPT.IS_DEL AS IS_DEL
    FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
) DWS_INP_AHSCT_DIS_D
  ON CAST(SRC.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar)
 AND SRC.ENCOUNTER_ID = DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID
 AND DWS_INP_AHSCT_DIS_D.IS_DEL = 0
LEFT JOIN (
SELECT
        INP_ENCOUNTER.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
        INP_ENCOUNTER.ENCOUNTER_ID AS ENCOUNTER_ID,
        INP_ENCOUNTER.IS_DEL AS IS_DEL
    FROM INP_ENCOUNTER INP_ENCOUNTER
    LEFT JOIN LATERAL LATERAL (
        SELECT INP_RECORD.*
        FROM INP_RECORD INP_RECORD
        WHERE INP_RECORD.ENCOUNTER_ID = INP_ENCOUNTER.ENCOUNTER_ID
          AND INP_RECORD.PERSON_ID = INP_ENCOUNTER.PERSON_ID
          AND INP_ENCOUNTER.HOSP_SCOPE_SOID IN (INP_RECORD.HOSPITAL_SOID, INP_RECORD.HOSP_SCOPE_SOID)
          AND CAST(INP_RECORD.SYS_SOID AS varchar) = CAST(INP_ENCOUNTER.SYS_SOID AS varchar)
        ORDER BY INP_RECORD.LOCAL_TABLE_CREATED_AT DESC NULLS LAST,
                 INP_RECORD.HOSP_SCOPE_SOID DESC,
                 INP_RECORD.MODIFIED_AT DESC NULLS LAST
        LIMIT 1
    ) REC ON TRUE
    LEFT JOIN (
SELECT
            NIS_QCTAG_PAT_REC.ENCOUNTER_ID,
            NIS_QCTAG_PAT_REC.PERSON_ID,
            NIS_QCTAG_PAT_REC.HOSP_SCOPE_SOID,
            NIS_QCTAG_PAT_REC.SYS_SOID,
            MAX(CASE WHEN NIS_QCTAG_PAT_REC.AGE_LE6M_FLAG = '98175' THEN 1 WHEN NIS_QCTAG_PAT_REC.AGE_LE6M_FLAG = '98176' THEN 0 ELSE NULL END) AS AGE_MONTH_LE6_FLAG,
            MAX(CASE WHEN NIS_QCTAG_PAT_REC.ADM_BREAST_FEED_FLAG = '98175' THEN 1 WHEN NIS_QCTAG_PAT_REC.ADM_BREAST_FEED_FLAG = '98176' THEN 0 ELSE NULL END) AS BF_AT_ADMISSION_FLAG,
            MAX(CASE WHEN NIS_QCTAG_PAT_REC.HOSP_BREAST_FEED_FLAG = '98175' THEN 1 WHEN NIS_QCTAG_PAT_REC.HOSP_BREAST_FEED_FLAG = '98176' THEN 0 ELSE NULL END) AS BF_MAINTAINED_FLAG
        FROM NIS_QCTAG_PAT_REC NIS_QCTAG_PAT_REC
        WHERE NIS_QCTAG_PAT_REC.IS_DEL = 0
        GROUP BY NIS_QCTAG_PAT_REC.ENCOUNTER_ID, NIS_QCTAG_PAT_REC.PERSON_ID, NIS_QCTAG_PAT_REC.HOSP_SCOPE_SOID, NIS_QCTAG_PAT_REC.SYS_SOID
) N ON N.ENCOUNTER_ID = INP_ENCOUNTER.ENCOUNTER_ID
        AND N.PERSON_ID = INP_ENCOUNTER.PERSON_ID
        AND CAST(N.HOSP_SCOPE_SOID AS varchar) = CAST(INP_ENCOUNTER.HOSP_SCOPE_SOID AS varchar)
        AND CAST(N.SYS_SOID AS varchar) = CAST(INP_ENCOUNTER.SYS_SOID AS varchar)
    LEFT JOIN (
SELECT
            INP_QCTAG_ENCOUNTER.ENCOUNTER_ID,
            INP_QCTAG_ENCOUNTER.PERSON_ID,
            INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID,
            INP_QCTAG_ENCOUNTER.SYS_SOID,
            MAX(INP_QCTAG_ENCOUNTER.ICU_FLAG) AS ICU_FLAG
        FROM INP_QCTAG_ENCOUNTER INP_QCTAG_ENCOUNTER
        WHERE INP_QCTAG_ENCOUNTER.IS_DEL = 0
        GROUP BY INP_QCTAG_ENCOUNTER.ENCOUNTER_ID, INP_QCTAG_ENCOUNTER.PERSON_ID, INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID, INP_QCTAG_ENCOUNTER.SYS_SOID
) Q ON Q.ENCOUNTER_ID = INP_ENCOUNTER.ENCOUNTER_ID
        AND Q.PERSON_ID = INP_ENCOUNTER.PERSON_ID
        AND CAST(Q.HOSP_SCOPE_SOID AS varchar) = CAST(INP_ENCOUNTER.HOSP_SCOPE_SOID AS varchar)
        AND CAST(Q.SYS_SOID AS varchar) = CAST(INP_ENCOUNTER.SYS_SOID AS varchar)
) DWS_INP_ENCOUNTER_D
  ON CAST(SRC.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
 AND SRC.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
 AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
  WHERE SRC.IS_DEL = 0
  AND SRC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034419_1 (异基因造血干细胞移植1年随访存活人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_FOLLOWUP_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
),
TMP_HSCT_QCTAG_FOLLOWUP_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    COALESCE(ir.person_id,
     ie.person_id) AS PERSON_ID_SRC,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE
WHEN COALESCE(sx.surgery_name,
     '') ILIKE '%异基因造血干细胞移植%'
OR (COALESCE(sx.surgery_name,
     '') ILIKE '%造血干细胞%' 
AND COALESCE(sx.surgery_name,
     '') ILIKE '%移植%')
OR COALESCE(sx.surgery_name,
     '') ILIKE '%骨髓移植%'
THEN '98175' 
ELSE '98176'
END AS AHSCT_SURGERY_FLAG,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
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
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
NULL::numeric AS actual_inpat_days,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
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
     0) AS lake_del_flag,
1::numeric AS surgery_flag
FROM ods_wn_sm.th_busi_operation_info op
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HSCT_QCTAG_FOLLOWUP_02_VISIT_ALL AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.SYS_SOID AS SYS_SOID,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE
WHEN COALESCE(vr.exec_status,
     pp.exec_status,
     0) = 1
AND NOT (x.t ~ '(死亡|去世|病故|身亡|离世)'
AND x.t !~ '(未|无|没有)死?亡|死亡风险|死亡例')
AND x.t !~ '失访'
THEN '98175' 
ELSE '98176'
END AS OS_1Y_FLAG,
    ROW_NUMBER() OVER (
PARTITION BY b.ENCOUNTER_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
ORDER BY COALESCE(CAST(vr.visit_date AS timestamp),
     pp.actual_visit_date,
     CAST(pp.visit_date AS timestamp),
     b.DISCHARGE_AT) DESC,
COALESCE(vr.record_code,
     pp.plan_patient_code,
     b.ENCOUNTER_ID) DESC
) AS RN
FROM TMP_HSCT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN TMP_HSCT_QCTAG_FOLLOWUP_01_BASE b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
AND m.SYS_SOID = b.SYS_SOID
AND m.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = b.PERSON_ID_SRC
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
CROSS 
JOIN LATERAL (
SELECT COALESCE(vr.remark,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' '
|| COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') AS t
) x
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
),
TMP_HSCT_QCTAG_FOLLOWUP_03_VISIT AS (
SELECT
    ENCOUNTER_ID AS ENCOUNTER_ID,
    SYS_SOID AS SYS_SOID,
    HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    OS_1Y_FLAG AS OS_1Y_FLAG
FROM TMP_HSCT_QCTAG_FOLLOWUP_02_VISIT_ALL
WHERE RN = 1
),
TMP_HSCT_QCTAG_FOLLOWUP_FINAL AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(v.OS_1Y_FLAG,
     '98176') AS OS_1Y_FLAG,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_FOLLOWUP_01_BASE b
LEFT JOIN TMP_HSCT_QCTAG_FOLLOWUP_03_VISIT v
ON b.ENCOUNTER_ID = v.ENCOUNTER_ID
AND b.SYS_SOID = v.SYS_SOID
AND b.HOSP_SCOPE_SOID = v.HOSP_SCOPE_SOID
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
SRC_HDW_SRC AS (
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.OS_1Y_FLAG AS OS_1Y_FLAG,
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_FOLLOWUP_FINAL f
),
SRC_ODS_SRC AS (
SELECT
    CASE WHEN SRC_HDW_SRC.AHSCT_SURGERY_FLAG = '98175' THEN 1 WHEN SRC_HDW_SRC.AHSCT_SURGERY_FLAG = '98176' THEN 0 ELSE NULL END AS AHSCT_SURGERY_FLAG,
    CASE WHEN SRC_HDW_SRC.OS_1Y_FLAG = '98175' THEN 1 WHEN SRC_HDW_SRC.OS_1Y_FLAG = '98176' THEN 0 ELSE NULL END AS OS_1Y_FLAG,
    SRC_HDW_SRC.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    SRC_HDW_SRC.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(SRC_HDW_SRC.IS_DEL AS INTEGER) AS IS_DEL,
    SRC_HDW_SRC.DISCHARGE_AT AS DISCHARGED_AT
FROM SRC_HDW_SRC SRC_HDW_SRC
),
DWS_INP_AHSCT_DIS_D_ODS_SRC AS (
SELECT
        CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98176' THEN 0 ELSE NULL END AS AHSCT_SURGERY_FLAG,
        HSCT_QCTAG_SURG_RPT.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
        HSCT_QCTAG_SURG_RPT.ENCOUNTER_ID AS ENCOUNTER_ID,
        HSCT_QCTAG_SURG_RPT.IS_DEL AS IS_DEL
    FROM (
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
) HSCT_QCTAG_SURG_RPT
)
SELECT SUM(CASE WHEN COALESCE(SRC_ODS_SRC.AHSCT_SURGERY_FLAG, DWS_INP_AHSCT_DIS_D_ODS_SRC.AHSCT_SURGERY_FLAG) = 1 AND SRC_ODS_SRC.OS_1Y_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM SRC_ODS_SRC SRC_ODS_SRC
LEFT JOIN DWS_INP_AHSCT_DIS_D_ODS_SRC DWS_INP_AHSCT_DIS_D_ODS_SRC
  ON CAST(SRC_ODS_SRC.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_AHSCT_DIS_D_ODS_SRC.HOSP_SCOPE_SOID AS varchar)
 AND CAST(SRC_ODS_SRC.ENCOUNTER_ID AS varchar) = CAST(DWS_INP_AHSCT_DIS_D_ODS_SRC.ENCOUNTER_ID AS varchar)
 AND DWS_INP_AHSCT_DIS_D_ODS_SRC.IS_DEL = 0
WHERE SRC_ODS_SRC.IS_DEL = 0
  AND SRC_ODS_SRC.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03034414_1 异基因造血干细胞移植出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ahsct_dis_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034420_1 异基因造血干细胞移植1年随访无病存活人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034420_1 (异基因造血干细胞移植1年随访无病存活人次)
-- 表名：ads_inp_ahsct_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dfs_1y_cnt) molecule_value from ads_inp_ahsct_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034420_1 (异基因造血干细胞移植1年随访无病存活人次)
-- 表名：DWS_INP_AHSCT_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_INP_AHSCT_FUP_D.AHSCT_SURGERY_FLAG, DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG) = 1 AND DWS_INP_AHSCT_FUP_D.DFS_1Y_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_FUP_D DWS_INP_AHSCT_FUP_D
LEFT JOIN ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
    ON CAST(DWS_INP_AHSCT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_FUP_D.ENCOUNTER_ID = DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID
   AND DWS_INP_AHSCT_DIS_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_FUP_D.IS_DEL = 0
  AND DWS_INP_AHSCT_FUP_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034420_1 (异基因造血干细胞移植1年随访无病存活人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(SRC.AHSCT_SURGERY_FLAG, DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG) = 1 AND SRC.DFS_1Y_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM (
SELECT
    HSCT_QCTAG_FOLLOWUP.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(HSCT_QCTAG_FOLLOWUP.IS_DEL AS INTEGER) AS IS_DEL,
    HSCT_QCTAG_FOLLOWUP.ENCOUNTER_ID AS ENCOUNTER_ID,
    HSCT_QCTAG_FOLLOWUP.DISCHARGE_AT AS DISCHARGED_AT,
    CASE WHEN HSCT_QCTAG_FOLLOWUP.AHSCT_SURGERY_FLAG = '98175' THEN 1 WHEN HSCT_QCTAG_FOLLOWUP.AHSCT_SURGERY_FLAG = '98176' THEN 0 ELSE NULL END AS AHSCT_SURGERY_FLAG,
    CASE WHEN HSCT_QCTAG_FOLLOWUP.DFS_1Y_FLAG = '98175' THEN 1 WHEN HSCT_QCTAG_FOLLOWUP.DFS_1Y_FLAG = '98176' THEN 0 ELSE NULL END AS DFS_1Y_FLAG
FROM HSCT_QCTAG_FOLLOWUP HSCT_QCTAG_FOLLOWUP
) SRC
LEFT JOIN (
SELECT
        CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98176' THEN 0 ELSE NULL END AS AHSCT_SURGERY_FLAG,
        HSCT_QCTAG_SURG_RPT.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
        HSCT_QCTAG_SURG_RPT.ENCOUNTER_ID AS ENCOUNTER_ID,
        HSCT_QCTAG_SURG_RPT.IS_DEL AS IS_DEL
    FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
) DWS_INP_AHSCT_DIS_D
  ON CAST(SRC.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar)
 AND SRC.ENCOUNTER_ID = DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID
 AND DWS_INP_AHSCT_DIS_D.IS_DEL = 0
LEFT JOIN (
SELECT
        INP_ENCOUNTER.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
        INP_ENCOUNTER.ENCOUNTER_ID AS ENCOUNTER_ID,
        INP_ENCOUNTER.IS_DEL AS IS_DEL
    FROM INP_ENCOUNTER INP_ENCOUNTER
    LEFT JOIN LATERAL LATERAL (
        SELECT INP_RECORD.*
        FROM INP_RECORD INP_RECORD
        WHERE INP_RECORD.ENCOUNTER_ID = INP_ENCOUNTER.ENCOUNTER_ID
          AND INP_RECORD.PERSON_ID = INP_ENCOUNTER.PERSON_ID
          AND INP_ENCOUNTER.HOSP_SCOPE_SOID IN (INP_RECORD.HOSPITAL_SOID, INP_RECORD.HOSP_SCOPE_SOID)
          AND CAST(INP_RECORD.SYS_SOID AS varchar) = CAST(INP_ENCOUNTER.SYS_SOID AS varchar)
        ORDER BY INP_RECORD.LOCAL_TABLE_CREATED_AT DESC NULLS LAST,
                 INP_RECORD.HOSP_SCOPE_SOID DESC,
                 INP_RECORD.MODIFIED_AT DESC NULLS LAST
        LIMIT 1
    ) REC ON TRUE
    LEFT JOIN (
SELECT
            NIS_QCTAG_PAT_REC.ENCOUNTER_ID,
            NIS_QCTAG_PAT_REC.PERSON_ID,
            NIS_QCTAG_PAT_REC.HOSP_SCOPE_SOID,
            NIS_QCTAG_PAT_REC.SYS_SOID,
            MAX(CASE WHEN NIS_QCTAG_PAT_REC.AGE_LE6M_FLAG = '98175' THEN 1 WHEN NIS_QCTAG_PAT_REC.AGE_LE6M_FLAG = '98176' THEN 0 ELSE NULL END) AS AGE_MONTH_LE6_FLAG,
            MAX(CASE WHEN NIS_QCTAG_PAT_REC.ADM_BREAST_FEED_FLAG = '98175' THEN 1 WHEN NIS_QCTAG_PAT_REC.ADM_BREAST_FEED_FLAG = '98176' THEN 0 ELSE NULL END) AS BF_AT_ADMISSION_FLAG,
            MAX(CASE WHEN NIS_QCTAG_PAT_REC.HOSP_BREAST_FEED_FLAG = '98175' THEN 1 WHEN NIS_QCTAG_PAT_REC.HOSP_BREAST_FEED_FLAG = '98176' THEN 0 ELSE NULL END) AS BF_MAINTAINED_FLAG
        FROM NIS_QCTAG_PAT_REC NIS_QCTAG_PAT_REC
        WHERE NIS_QCTAG_PAT_REC.IS_DEL = 0
        GROUP BY NIS_QCTAG_PAT_REC.ENCOUNTER_ID, NIS_QCTAG_PAT_REC.PERSON_ID, NIS_QCTAG_PAT_REC.HOSP_SCOPE_SOID, NIS_QCTAG_PAT_REC.SYS_SOID
) N ON N.ENCOUNTER_ID = INP_ENCOUNTER.ENCOUNTER_ID
        AND N.PERSON_ID = INP_ENCOUNTER.PERSON_ID
        AND CAST(N.HOSP_SCOPE_SOID AS varchar) = CAST(INP_ENCOUNTER.HOSP_SCOPE_SOID AS varchar)
        AND CAST(N.SYS_SOID AS varchar) = CAST(INP_ENCOUNTER.SYS_SOID AS varchar)
    LEFT JOIN (
SELECT
            INP_QCTAG_ENCOUNTER.ENCOUNTER_ID,
            INP_QCTAG_ENCOUNTER.PERSON_ID,
            INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID,
            INP_QCTAG_ENCOUNTER.SYS_SOID,
            MAX(INP_QCTAG_ENCOUNTER.ICU_FLAG) AS ICU_FLAG
        FROM INP_QCTAG_ENCOUNTER INP_QCTAG_ENCOUNTER
        WHERE INP_QCTAG_ENCOUNTER.IS_DEL = 0
        GROUP BY INP_QCTAG_ENCOUNTER.ENCOUNTER_ID, INP_QCTAG_ENCOUNTER.PERSON_ID, INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID, INP_QCTAG_ENCOUNTER.SYS_SOID
) Q ON Q.ENCOUNTER_ID = INP_ENCOUNTER.ENCOUNTER_ID
        AND Q.PERSON_ID = INP_ENCOUNTER.PERSON_ID
        AND CAST(Q.HOSP_SCOPE_SOID AS varchar) = CAST(INP_ENCOUNTER.HOSP_SCOPE_SOID AS varchar)
        AND CAST(Q.SYS_SOID AS varchar) = CAST(INP_ENCOUNTER.SYS_SOID AS varchar)
) DWS_INP_ENCOUNTER_D
  ON CAST(SRC.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
 AND SRC.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
 AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
  WHERE SRC.IS_DEL = 0
  AND SRC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034420_1 (异基因造血干细胞移植1年随访无病存活人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_FOLLOWUP_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
),
TMP_HSCT_QCTAG_FOLLOWUP_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    COALESCE(ir.person_id,
     ie.person_id) AS PERSON_ID_SRC,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE
WHEN COALESCE(sx.surgery_name,
     '') ILIKE '%异基因造血干细胞移植%'
OR (COALESCE(sx.surgery_name,
     '') ILIKE '%造血干细胞%' 
AND COALESCE(sx.surgery_name,
     '') ILIKE '%移植%')
OR COALESCE(sx.surgery_name,
     '') ILIKE '%骨髓移植%'
THEN '98175' 
ELSE '98176'
END AS AHSCT_SURGERY_FLAG,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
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
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
NULL::numeric AS actual_inpat_days,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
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
     0) AS lake_del_flag,
1::numeric AS surgery_flag
FROM ods_wn_sm.th_busi_operation_info op
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
),
TMP_HSCT_QCTAG_FOLLOWUP_02_VISIT_ALL AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.SYS_SOID AS SYS_SOID,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE
WHEN COALESCE(vr.exec_status,
     pp.exec_status,
     0) = 1
AND x.t ~ '(未|无|没有)见?(复发|疾病进展)|未复发'
AND NOT (x.t ~ '(死亡|去世|病故|身亡|离世)'
AND x.t !~ '(未|无|没有)死?亡|死亡风险|死亡例')
AND x.t !~ '失访'
THEN '98175' 
ELSE '98176'
END AS DFS_1Y_FLAG,
    ROW_NUMBER() OVER (
PARTITION BY b.ENCOUNTER_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
ORDER BY COALESCE(CAST(vr.visit_date AS timestamp),
     pp.actual_visit_date,
     CAST(pp.visit_date AS timestamp),
     b.DISCHARGE_AT) DESC,
COALESCE(vr.record_code,
     pp.plan_patient_code,
     b.ENCOUNTER_ID) DESC
) AS RN
FROM TMP_HSCT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN TMP_HSCT_QCTAG_FOLLOWUP_01_BASE b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
AND m.SYS_SOID = b.SYS_SOID
AND m.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = b.PERSON_ID_SRC
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
CROSS 
JOIN LATERAL (
SELECT COALESCE(vr.remark,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' '
|| COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') AS t
) x
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
),
TMP_HSCT_QCTAG_FOLLOWUP_03_VISIT AS (
SELECT
    ENCOUNTER_ID AS ENCOUNTER_ID,
    SYS_SOID AS SYS_SOID,
    HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    DFS_1Y_FLAG AS DFS_1Y_FLAG
FROM TMP_HSCT_QCTAG_FOLLOWUP_02_VISIT_ALL
WHERE RN = 1
),
TMP_HSCT_QCTAG_FOLLOWUP_FINAL AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(v.DFS_1Y_FLAG,
     '98176') AS DFS_1Y_FLAG,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_FOLLOWUP_01_BASE b
LEFT JOIN TMP_HSCT_QCTAG_FOLLOWUP_03_VISIT v
ON b.ENCOUNTER_ID = v.ENCOUNTER_ID
AND b.SYS_SOID = v.SYS_SOID
AND b.HOSP_SCOPE_SOID = v.HOSP_SCOPE_SOID
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
SRC_HDW_SRC AS (
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.DFS_1Y_FLAG AS DFS_1Y_FLAG,
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_FOLLOWUP_FINAL f
),
SRC_ODS_SRC AS (
SELECT
    CASE WHEN SRC_HDW_SRC.AHSCT_SURGERY_FLAG = '98175' THEN 1 WHEN SRC_HDW_SRC.AHSCT_SURGERY_FLAG = '98176' THEN 0 ELSE NULL END AS AHSCT_SURGERY_FLAG,
    CASE WHEN SRC_HDW_SRC.DFS_1Y_FLAG = '98175' THEN 1 WHEN SRC_HDW_SRC.DFS_1Y_FLAG = '98176' THEN 0 ELSE NULL END AS DFS_1Y_FLAG,
    SRC_HDW_SRC.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    SRC_HDW_SRC.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(SRC_HDW_SRC.IS_DEL AS INTEGER) AS IS_DEL,
    SRC_HDW_SRC.DISCHARGE_AT AS DISCHARGED_AT
FROM SRC_HDW_SRC SRC_HDW_SRC
),
DWS_INP_AHSCT_DIS_D_ODS_SRC AS (
SELECT
        CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98176' THEN 0 ELSE NULL END AS AHSCT_SURGERY_FLAG,
        HSCT_QCTAG_SURG_RPT.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
        HSCT_QCTAG_SURG_RPT.ENCOUNTER_ID AS ENCOUNTER_ID,
        HSCT_QCTAG_SURG_RPT.IS_DEL AS IS_DEL
    FROM (
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
) HSCT_QCTAG_SURG_RPT
)
SELECT SUM(CASE WHEN COALESCE(SRC_ODS_SRC.AHSCT_SURGERY_FLAG, DWS_INP_AHSCT_DIS_D_ODS_SRC.AHSCT_SURGERY_FLAG) = 1 AND SRC_ODS_SRC.DFS_1Y_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM SRC_ODS_SRC SRC_ODS_SRC
LEFT JOIN DWS_INP_AHSCT_DIS_D_ODS_SRC DWS_INP_AHSCT_DIS_D_ODS_SRC
  ON CAST(SRC_ODS_SRC.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_AHSCT_DIS_D_ODS_SRC.HOSP_SCOPE_SOID AS varchar)
 AND CAST(SRC_ODS_SRC.ENCOUNTER_ID AS varchar) = CAST(DWS_INP_AHSCT_DIS_D_ODS_SRC.ENCOUNTER_ID AS varchar)
 AND DWS_INP_AHSCT_DIS_D_ODS_SRC.IS_DEL = 0
WHERE SRC_ODS_SRC.IS_DEL = 0
  AND SRC_ODS_SRC.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03034414_1 异基因造血干细胞移植出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ahsct_dis_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034422_1 异基因造血干细胞移植住院总费用

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034422_1 (异基因造血干细胞移植住院总费用)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(inp_total_fee_amt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034422_1 (异基因造血干细胞移植住院总费用)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 THEN COALESCE(DWS_INP_AHSCT_DIS_D.INP_TOTAL_FEE_AMT, 0) ELSE 0 END)::NUMERIC(19,4) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034422_1 (异基因造血干细胞移植住院总费用)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN COALESCE(HSCT_QCTAG_SURG_RPT.INP_TOTAL_FEE_AMT, 0) ELSE 0 END)::NUMERIC(19,4) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034422_1 (异基因造血干细胞移植住院总费用)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_02_FEE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(mh.mahp_total_cost AS numeric(19,
    4)) AS INP_TOTAL_FEE_AMT
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
LEFT JOIN (
SELECT DISTINCT ON (a.ENCOUNTER_ID,
     a.HOSPITAL_SOID)
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
CAST(c.TOTAL_COST AS numeric) AS mahp_total_cost,
CASE 
WHEN c.MAHP_DMTS_ID IS NULL 
THEN NULL
ELSE CAST(COALESCE(c.WESTERN_MEDICINE_COST,
     0)
+ COALESCE(c.TCM_PATENT_MEDICINE_COST,
     0)
+ COALESCE(c.TCM_HERBAL_COST,
     0)
+ COALESCE(c.TCM_TREATMENT_COST,
     0) AS numeric)
END AS mahp_drug_cost
FROM ods_win60.MAHP_DMTS_MAIN a
INNER JOIN TMP_HSCT_QCTAG_SURG_RPT_MAIN m3
ON m3.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m3.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
LEFT JOIN ods_win60.MAHP_DMTS_COST c
ON CAST(c.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(c.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
AND COALESCE(CAST(c.IS_DEL AS varchar),
     '0') = '0'
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND a.DISCHARGED_DATE IS NOT NULL
ORDER BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID,
CAST(a.DISCHARGED_DATE AS date) DESC NULLS LAST,
a.MAHP_DMTS_ID DESC
) mh
ON m.ENCOUNTER_ID_SRC = mh.encounter_id
AND m.HOSPITAL_SOID_SRC = mh.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    fee.INP_TOTAL_FEE_AMT AS INP_TOTAL_FEE_AMT,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HSCT_QCTAG_SURG_RPT_02_FEE fee
ON b.ENCOUNTER_ID = fee.ENCOUNTER_ID
AND b.SYS_SOID = fee.SYS_SOID
AND b.HOSP_SCOPE_SOID = fee.HOSP_SCOPE_SOID
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.INP_TOTAL_FEE_AMT AS INP_TOTAL_FEE_AMT,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' THEN COALESCE(TARGET_ROWS.INP_TOTAL_FEE_AMT, 0) ELSE 0 END)::NUMERIC(19,4) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034414_1 异基因造血干细胞移植出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ahsct_dis_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034423_1 异基因造血干细胞移植住院药品费用

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034423_1 (异基因造血干细胞移植住院药品费用)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(inp_drug_fee_amt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034423_1 (异基因造血干细胞移植住院药品费用)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 THEN COALESCE(DWS_INP_AHSCT_DIS_D.INP_DRUG_FEE_AMT, 0) ELSE 0 END)::NUMERIC(19,4) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034423_1 (异基因造血干细胞移植住院药品费用)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN COALESCE(HSCT_QCTAG_SURG_RPT.INP_DRUG_FEE_AMT, 0) ELSE 0 END)::NUMERIC(19,4) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034423_1 (异基因造血干细胞移植住院药品费用)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_02_FEE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(mh.mahp_drug_cost AS numeric(19,
    4)) AS INP_DRUG_FEE_AMT
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
LEFT JOIN (
SELECT DISTINCT ON (a.ENCOUNTER_ID,
     a.HOSPITAL_SOID)
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
CAST(c.TOTAL_COST AS numeric) AS mahp_total_cost,
CASE 
WHEN c.MAHP_DMTS_ID IS NULL 
THEN NULL
ELSE CAST(COALESCE(c.WESTERN_MEDICINE_COST,
     0)
+ COALESCE(c.TCM_PATENT_MEDICINE_COST,
     0)
+ COALESCE(c.TCM_HERBAL_COST,
     0)
+ COALESCE(c.TCM_TREATMENT_COST,
     0) AS numeric)
END AS mahp_drug_cost
FROM ods_win60.MAHP_DMTS_MAIN a
INNER JOIN TMP_HSCT_QCTAG_SURG_RPT_MAIN m3
ON m3.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m3.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
LEFT JOIN ods_win60.MAHP_DMTS_COST c
ON CAST(c.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(c.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
AND COALESCE(CAST(c.IS_DEL AS varchar),
     '0') = '0'
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND a.DISCHARGED_DATE IS NOT NULL
ORDER BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID,
CAST(a.DISCHARGED_DATE AS date) DESC NULLS LAST,
a.MAHP_DMTS_ID DESC
) mh
ON m.ENCOUNTER_ID_SRC = mh.encounter_id
AND m.HOSPITAL_SOID_SRC = mh.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    fee.INP_DRUG_FEE_AMT AS INP_DRUG_FEE_AMT,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
LEFT JOIN TMP_HSCT_QCTAG_SURG_RPT_02_FEE fee
ON b.ENCOUNTER_ID = fee.ENCOUNTER_ID
AND b.SYS_SOID = fee.SYS_SOID
AND b.HOSP_SCOPE_SOID = fee.HOSP_SCOPE_SOID
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.INP_DRUG_FEE_AMT AS INP_DRUG_FEE_AMT,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' THEN COALESCE(TARGET_ROWS.INP_DRUG_FEE_AMT, 0) ELSE 0 END)::NUMERIC(19,4) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034414_1 异基因造血干细胞移植出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：ads_inp_ahsct_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ahsct_dis_cnt) molecule_value from ads_inp_ahsct_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 表名：DWS_INP_AHSCT_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_AHSCT_DIS_D.AHSCT_SURGERY_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_AHSCT_DIS_D DWS_INP_AHSCT_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_AHSCT_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_AHSCT_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_AHSCT_DIS_D.IS_DEL = 0
  AND DWS_INP_AHSCT_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从 DWS 表 DWS_INP_AHSCT_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HSCT_QCTAG_SURG_RPT.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM HSCT_QCTAG_SURG_RPT HSCT_QCTAG_SURG_RPT
  WHERE HSCT_QCTAG_SURG_RPT.IS_DEL = 0
  AND HSCT_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034414_1 (异基因造血干细胞移植出院人次)
-- 数据来源：从旧 DataFactory 子作业 HSCT_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HSCT_QCTAG_SURG_RPT_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
AND ie.hospital_soid = ec.hospital_soid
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
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'

AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
),
TMP_HSCT_QCTAG_SURG_RPT_01_BASE AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
    0::smallint AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM TMP_HSCT_QCTAG_SURG_RPT_MAIN m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
),
TMP_HSCT_QCTAG_SURG_RPT_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_01_BASE b
WHERE b.AHSCT_SURGERY_FLAG = '98175'
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_HSCT_QCTAG_SURG_RPT_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.AHSCT_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```
