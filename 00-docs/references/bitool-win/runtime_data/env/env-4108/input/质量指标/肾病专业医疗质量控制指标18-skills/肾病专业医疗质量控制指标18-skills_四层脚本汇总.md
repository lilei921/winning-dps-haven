# 肾病专业医疗质量控制指标18-skills 四层脚本汇总

- 画布名称：肾病专业医疗质量控制指标18-skills
- screen_id：499471736907040768
- 画布 ID：499471736907040779
- 可生成口径数量（原子/派生）：82
- 四层全部生成指标数量：74
- 生成时间：2026-12-08 00:00:20

## HSI03034116_1 2周内完成术前检查的IgA肾病肾活检出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034116_1 (2周内完成术前检查的IgA肾病肾活检出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_preop_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034116_1 (2周内完成术前检查的IgA肾病肾活检出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.RENAL_BIOPSY_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_PREOP_CHECK_DONE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034116_1 (2周内完成术前检查的IgA肾病肾活检出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.REN_BIOPSY_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_PREOP_CHK_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034116_1 (2周内完成术前检查的IgA肾病肾活检出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_03_BIOPSY AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(o.start_at) AS REN_BIOPSY_AT,
    '98175' AS REN_BIOPSY_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
AND o.encounter_id = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_05_LAB_SOURCE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(l.report_at,
     l.PUBLISH_AT,
     lr.created_at) AS REPORT_AT,
    CAST(lr.labtest_index_code AS VARCHAR(64)) AS ITEM_CODE,
    lr.labtest_result AS RESULT_TEXT
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN public.medtech_lis_report l
ON m.source_encounter_text = l.encounter_id
AND m.source_hospital_text = l.hospital_soid
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
COALESCE(l.is_del,
     0) = 0
AND COALESCE(lr.is_del,
     0) = 0
),
TMP_REN_QCTAG_ENC_IGA_05_LAB AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN
MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code IN ('01011001',
     '01011030',
     '01011039',
     '01011051') 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code IN ('02011001',
     '02011005',
     '02011007',
     '02011009',
     '02011010',
     '02011033',
     '02011034') 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code IN ('03011002',
     '03061002',
     '03061005',
     '03061006',
     '03061009',
     '03061012') 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code IN ('03081003',
     '03081004') 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code IN ('01021001',
     '01021006',
     '01021008') 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '04031012' 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '04031032' 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND (l.item_code LIKE '%RPR%' 
OR l.item_code LIKE '%TPPA%' 
OR l.item_code LIKE '%TRUST%') 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '04031101' 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '04011005' 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '04011061' 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '01061001' 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '03011062' 
THEN 1 
ELSE 0 
END) = 1
THEN 1 
ELSE 0 
END AS PREOP_LAB_COMPLETE_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_03_BIOPSY b
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_05_LAB_SOURCE l
ON b.source_encounter_id = l.source_encounter_id
AND b.source_hospital_soid = l.source_hospital_soid
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_05_EXAM AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(
CASE
WHEN er.COMPLETED_AT BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT
AND et.exec_dept_id IS NOT NULL
AND er.exam_type_name LIKE '%超声%'
AND er.exam_findings ~ '肾.*输尿管.*膀胱'
THEN 1 
ELSE 0 
END) AS PREOP_ULTRASOUND_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_03_BIOPSY b
INNER JOIN TMP_REN_QCTAG_ENC_IGA_01_BASE base
ON b.source_encounter_id = base.source_encounter_id
AND b.source_hospital_soid = base.source_hospital_soid
INNER JOIN public.medtech_ris_report_result er
ON CAST(b.source_encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(b.source_hospital_soid AS VARCHAR(64)) = er.hospital_soid
AND COALESCE(er.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(biopsy.REN_BIOPSY_FLAG,
     '98176') AS REN_BIOPSY_FLAG,
    CASE 
WHEN COALESCE(lab.preop_lab_complete_flag,
     0) = 1 
AND COALESCE(exam.preop_ultrasound_flag,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PREOP_CHK_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_03_BIOPSY biopsy
ON base.source_encounter_id = biopsy.source_encounter_id
AND base.source_hospital_soid = biopsy.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_05_LAB lab
ON base.source_encounter_id = lab.source_encounter_id
AND base.source_hospital_soid = lab.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_05_EXAM exam
ON base.source_encounter_id = exam.source_encounter_id
AND base.source_hospital_soid = exam.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.REN_BIOPSY_FLAG AS REN_BIOPSY_FLAG,
    f.IGA_PREOP_CHK_FLAG AS IGA_PREOP_CHK_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.REN_BIOPSY_FLAG = '98175' AND TARGET_ROWS.IGA_PREOP_CHK_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034117_1 IgA肾病肾活检出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034117_1 (IgA肾病肾活检出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_biopsy_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034117_1 (IgA肾病肾活检出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.RENAL_BIOPSY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034117_1 (IgA肾病肾活检出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.REN_BIOPSY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034117_1 (IgA肾病肾活检出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_03_BIOPSY AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    '98175' AS REN_BIOPSY_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
AND o.encounter_id = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(biopsy.REN_BIOPSY_FLAG,
     '98176') AS REN_BIOPSY_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_03_BIOPSY biopsy
ON base.source_encounter_id = biopsy.source_encounter_id
AND base.source_hospital_soid = biopsy.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.REN_BIOPSY_FLAG AS REN_BIOPSY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.REN_BIOPSY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034120_1 术后2周内完成肾脏病理分型诊断的IgA肾病肾活检出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034120_1 (术后2周内完成肾脏病理分型诊断的IgA肾病肾活检出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_pathtype_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034120_1 (术后2周内完成肾脏病理分型诊断的IgA肾病肾活检出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.RENAL_BIOPSY_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_RENAL_PATH_DIAG_DONE_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_RENAL_PATH_TYPE_DONE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034120_1 (术后2周内完成肾脏病理分型诊断的IgA肾病肾活检出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.REN_BIOPSY_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_PATH_DIAG_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_PATH_TYPE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034120_1 (术后2周内完成肾脏病理分型诊断的IgA肾病肾活检出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CAST(ie.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_03_BIOPSY AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(o.start_at) AS REN_BIOPSY_AT,
    '98175' AS REN_BIOPSY_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
AND o.encounter_id = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_04_PIS AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN COALESCE(er.diag_content,
     '') <> '' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PATH_DIAG_FLAG,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(er.publish_at,
     er.first_diag_at) BETWEEN bio.REN_BIOPSY_AT 
AND bio.REN_BIOPSY_AT + INTERVAL '14 day'
AND COALESCE(er.diag_content,
     '') <> ''
AND (
er.diag_content ~* 'Lee|李氏分级'
OR er.diag_content ~* 'Haas'
OR er.diag_content ~* 'Oxford|牛津'
OR er.diag_content ~ 'M[01].{0,2}E[01].{0,2}S[01].{0,2}T[0-2]'
)
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PATH_TYPE_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE b
LEFT JOIN ods_wn_ris.pis_registration pr
ON b.ENCOUNTER_ID = pr.encounter_no
AND b.source_hospital_soid = pr.hospital_soid
AND COALESCE(pr.lake_del_flag,
     pr.is_del,
     0) = 0
LEFT JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
AND COALESCE(pt.lake_del_flag,
     pt.is_del,
     0) = 0
LEFT JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid
AND COALESCE(er.lake_del_flag,
     er.is_del,
     0) = 0
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_03_BIOPSY bio
ON b.source_encounter_id = bio.source_encounter_id
AND b.source_hospital_soid = bio.source_hospital_soid
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(biopsy.REN_BIOPSY_FLAG,
     '98176') AS REN_BIOPSY_FLAG,
    COALESCE(pis.IGA_PATH_DIAG_FLAG,
     '98176') AS IGA_PATH_DIAG_FLAG,
    COALESCE(pis.IGA_PATH_TYPE_FLAG,
     '98176') AS IGA_PATH_TYPE_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_03_BIOPSY biopsy
ON base.source_encounter_id = biopsy.source_encounter_id
AND base.source_hospital_soid = biopsy.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_04_PIS pis
ON base.source_encounter_id = pis.source_encounter_id
AND base.source_hospital_soid = pis.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.REN_BIOPSY_FLAG AS REN_BIOPSY_FLAG,
    f.IGA_PATH_DIAG_FLAG AS IGA_PATH_DIAG_FLAG,
    f.IGA_PATH_TYPE_FLAG AS IGA_PATH_TYPE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.REN_BIOPSY_FLAG = '98175' AND TARGET_ROWS.IGA_PATH_DIAG_FLAG = '98175' AND TARGET_ROWS.IGA_PATH_TYPE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034119_1 完成肾脏病理切片染色的IgA肾病肾活检出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034119_1 (完成肾脏病理切片染色的IgA肾病肾活检出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_stained_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034119_1 (完成肾脏病理切片染色的IgA肾病肾活检出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.RENAL_BIOPSY_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_RENAL_PATH_STAINED_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034119_1 (完成肾脏病理切片染色的IgA肾病肾活检出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.REN_BIOPSY_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_PATH_STAIN_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034119_1 (完成肾脏病理切片染色的IgA肾病肾活检出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CAST(ie.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_03_BIOPSY AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    '98175' AS REN_BIOPSY_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
AND o.encounter_id = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_04_PIS AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN sc.stained_at IS NOT NULL 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PATH_STAIN_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE b
LEFT JOIN ods_wn_ris.pis_registration pr
ON b.ENCOUNTER_ID = pr.encounter_no
AND b.source_hospital_soid = pr.hospital_soid
AND COALESCE(pr.lake_del_flag,
     pr.is_del,
     0) = 0
LEFT JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
AND COALESCE(pt.lake_del_flag,
     pt.is_del,
     0) = 0
LEFT JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid
AND COALESCE(sc.lake_del_flag,
     sc.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(biopsy.REN_BIOPSY_FLAG,
     '98176') AS REN_BIOPSY_FLAG,
    COALESCE(pis.IGA_PATH_STAIN_FLAG,
     '98176') AS IGA_PATH_STAIN_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_03_BIOPSY biopsy
ON base.source_encounter_id = biopsy.source_encounter_id
AND base.source_hospital_soid = biopsy.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_04_PIS pis
ON base.source_encounter_id = pis.source_encounter_id
AND base.source_hospital_soid = pis.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.REN_BIOPSY_FLAG AS REN_BIOPSY_FLAG,
    f.IGA_PATH_STAIN_FLAG AS IGA_PATH_STAIN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.REN_BIOPSY_FLAG = '98175' AND TARGET_ROWS.IGA_PATH_STAIN_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034120_1 术后2周内完成肾脏病理分型诊断的IgA肾病肾活检出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034120_1 (术后2周内完成肾脏病理分型诊断的IgA肾病肾活检出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_pathtype_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034120_1 (术后2周内完成肾脏病理分型诊断的IgA肾病肾活检出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.RENAL_BIOPSY_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_RENAL_PATH_DIAG_DONE_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_RENAL_PATH_TYPE_DONE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034120_1 (术后2周内完成肾脏病理分型诊断的IgA肾病肾活检出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.REN_BIOPSY_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_PATH_DIAG_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_PATH_TYPE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034120_1 (术后2周内完成肾脏病理分型诊断的IgA肾病肾活检出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CAST(ie.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_03_BIOPSY AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(o.start_at) AS REN_BIOPSY_AT,
    '98175' AS REN_BIOPSY_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
AND o.encounter_id = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_04_PIS AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN COALESCE(er.diag_content,
     '') <> '' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PATH_DIAG_FLAG,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(er.publish_at,
     er.first_diag_at) BETWEEN bio.REN_BIOPSY_AT 
AND bio.REN_BIOPSY_AT + INTERVAL '14 day'
AND COALESCE(er.diag_content,
     '') <> ''
AND (
er.diag_content ~* 'Lee|李氏分级'
OR er.diag_content ~* 'Haas'
OR er.diag_content ~* 'Oxford|牛津'
OR er.diag_content ~ 'M[01].{0,2}E[01].{0,2}S[01].{0,2}T[0-2]'
)
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PATH_TYPE_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE b
LEFT JOIN ods_wn_ris.pis_registration pr
ON b.ENCOUNTER_ID = pr.encounter_no
AND b.source_hospital_soid = pr.hospital_soid
AND COALESCE(pr.lake_del_flag,
     pr.is_del,
     0) = 0
LEFT JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
AND COALESCE(pt.lake_del_flag,
     pt.is_del,
     0) = 0
LEFT JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid
AND COALESCE(er.lake_del_flag,
     er.is_del,
     0) = 0
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_03_BIOPSY bio
ON b.source_encounter_id = bio.source_encounter_id
AND b.source_hospital_soid = bio.source_hospital_soid
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(biopsy.REN_BIOPSY_FLAG,
     '98176') AS REN_BIOPSY_FLAG,
    COALESCE(pis.IGA_PATH_DIAG_FLAG,
     '98176') AS IGA_PATH_DIAG_FLAG,
    COALESCE(pis.IGA_PATH_TYPE_FLAG,
     '98176') AS IGA_PATH_TYPE_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_03_BIOPSY biopsy
ON base.source_encounter_id = biopsy.source_encounter_id
AND base.source_hospital_soid = biopsy.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_04_PIS pis
ON base.source_encounter_id = pis.source_encounter_id
AND base.source_hospital_soid = pis.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.REN_BIOPSY_FLAG AS REN_BIOPSY_FLAG,
    f.IGA_PATH_DIAG_FLAG AS IGA_PATH_DIAG_FLAG,
    f.IGA_PATH_TYPE_FLAG AS IGA_PATH_TYPE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.REN_BIOPSY_FLAG = '98175' AND TARGET_ROWS.IGA_PATH_DIAG_FLAG = '98175' AND TARGET_ROWS.IGA_PATH_TYPE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034121_1 完成肾脏病理诊断的IgA肾病肾活检出院人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034121_1 (完成肾脏病理诊断的IgA肾病肾活检出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_pathdiag_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034121_1 (完成肾脏病理诊断的IgA肾病肾活检出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.RENAL_BIOPSY_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_RENAL_PATH_DIAG_DONE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034121_1 (完成肾脏病理诊断的IgA肾病肾活检出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.REN_BIOPSY_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_PATH_DIAG_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034121_1 (完成肾脏病理诊断的IgA肾病肾活检出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CAST(ie.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_03_BIOPSY AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    '98175' AS REN_BIOPSY_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
AND o.encounter_id = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_04_PIS AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN COALESCE(er.diag_content,
     '') <> '' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PATH_DIAG_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE b
LEFT JOIN ods_wn_ris.pis_registration pr
ON b.ENCOUNTER_ID = pr.encounter_no
AND b.source_hospital_soid = pr.hospital_soid
AND COALESCE(pr.lake_del_flag,
     pr.is_del,
     0) = 0
LEFT JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
AND COALESCE(pt.lake_del_flag,
     pt.is_del,
     0) = 0
LEFT JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid
AND COALESCE(er.lake_del_flag,
     er.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(biopsy.REN_BIOPSY_FLAG,
     '98176') AS REN_BIOPSY_FLAG,
    COALESCE(pis.IGA_PATH_DIAG_FLAG,
     '98176') AS IGA_PATH_DIAG_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_03_BIOPSY biopsy
ON base.source_encounter_id = biopsy.source_encounter_id
AND base.source_hospital_soid = biopsy.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_04_PIS pis
ON base.source_encounter_id = pis.source_encounter_id
AND base.source_hospital_soid = pis.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.REN_BIOPSY_FLAG AS REN_BIOPSY_FLAG,
    f.IGA_PATH_DIAG_FLAG AS IGA_PATH_DIAG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.REN_BIOPSY_FLAG = '98175' AND TARGET_ROWS.IGA_PATH_DIAG_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034122_1 使用RAS阻断剂的IgA肾病出院人次

- 是否补录类：
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034122_1 (使用RAS阻断剂的IgA肾病出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_ras_use_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034122_1 (使用RAS阻断剂的IgA肾病出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_RAS_INDICATION_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_RAS_USE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034122_1 (使用RAS阻断剂的IgA肾病出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_RAS_IND_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_RAS_USED_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034122_1 (使用RAS阻断剂的IgA肾病出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_03_BIOPSY AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
AND o.encounter_id = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_05_LAB_SOURCE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CAST(lr.labtest_index_code AS VARCHAR(64)) AS ITEM_CODE,
    cast(
CASE
WHEN REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') AS numeric)
ELSE NULL
END AS numeric(9,
    2)) AS RESULT_VALUE
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN public.medtech_lis_report l
ON m.source_encounter_text = l.encounter_id
AND m.source_hospital_text = l.hospital_soid
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
COALESCE(l.is_del,
     0) = 0
AND COALESCE(lr.is_del,
     0) = 0
),
TMP_REN_QCTAG_ENC_IGA_05_LAB AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN l.item_code = '03011062' 
AND l.result_value > 1 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_RAS_IND_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_03_BIOPSY b
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_05_LAB_SOURCE l
ON b.source_encounter_id = l.source_encounter_id
AND b.source_hospital_soid = l.source_hospital_soid
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_06_DRUG AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(oi.goods_name,
     '') ~ '(贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|咪达普利|西拉普利|地拉普利|群多普利|喹那普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
OR COALESCE(oi.order_item_content,
     '') ~ '(贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|咪达普利|西拉普利|地拉普利|群多普利|喹那普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_RAS_USED_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN TMP_REN_QCTAG_ENC_IGA_01_BASE b
ON m.source_encounter_id = b.source_encounter_id
AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(lab.IGA_RAS_IND_FLAG,
     '98176') AS IGA_RAS_IND_FLAG,
    COALESCE(drug.IGA_RAS_USED_FLAG,
     '98176') AS IGA_RAS_USED_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_05_LAB lab
ON base.source_encounter_id = lab.source_encounter_id
AND base.source_hospital_soid = lab.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_06_DRUG drug
ON base.source_encounter_id = drug.source_encounter_id
AND base.source_hospital_soid = drug.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.IGA_RAS_IND_FLAG AS IGA_RAS_IND_FLAG,
    f.IGA_RAS_USED_FLAG AS IGA_RAS_USED_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.IGA_RAS_IND_FLAG = '98175' AND TARGET_ROWS.IGA_RAS_USED_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034123_1 适合使用RAS阻断剂的IgA肾病出院人次

- 是否补录类：
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034123_1 (适合使用RAS阻断剂的IgA肾病出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_ras_ind_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034123_1 (适合使用RAS阻断剂的IgA肾病出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_RAS_INDICATION_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034123_1 (适合使用RAS阻断剂的IgA肾病出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_RAS_IND_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034123_1 (适合使用RAS阻断剂的IgA肾病出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_03_BIOPSY AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
AND o.encounter_id = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_05_LAB_SOURCE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CAST(lr.labtest_index_code AS VARCHAR(64)) AS ITEM_CODE,
    cast(
CASE
WHEN REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') AS numeric)
ELSE NULL
END AS numeric(9,
    2)) AS RESULT_VALUE
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN public.medtech_lis_report l
ON m.source_encounter_text = l.encounter_id
AND m.source_hospital_text = l.hospital_soid
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
COALESCE(l.is_del,
     0) = 0
AND COALESCE(lr.is_del,
     0) = 0
),
TMP_REN_QCTAG_ENC_IGA_05_LAB AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN l.item_code = '03011062' 
AND l.result_value > 1 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_RAS_IND_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_03_BIOPSY b
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_05_LAB_SOURCE l
ON b.source_encounter_id = l.source_encounter_id
AND b.source_hospital_soid = l.source_hospital_soid
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(lab.IGA_RAS_IND_FLAG,
     '98176') AS IGA_RAS_IND_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_05_LAB lab
ON base.source_encounter_id = lab.source_encounter_id
AND base.source_hospital_soid = lab.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.IGA_RAS_IND_FLAG AS IGA_RAS_IND_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.IGA_RAS_IND_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034124_1 完成随访的IgA肾病出院随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 表名：ads_inp_ren_iga_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_fup_cnt) molecule_value from ads_inp_ren_iga_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 表名：DWS_INP_REN_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_FUP_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_FUP_D.IGA_FOLLOWUP_DONE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_FUP_D DWS_INP_REN_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_FUP_D.IS_DEL = 0
  AND DWS_INP_REN_FUP_D.FOLLOWUP_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_FU_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_FU_IGA.IGA_FU_DONE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_FU_IGA REN_QCTAG_FU_IGA
  WHERE REN_QCTAG_FU_IGA.IS_DEL = 0
  AND REN_QCTAG_FU_IGA.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_FU_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_FU_IGA_MAIN AS (
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code) AS source_followup_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
pp.plan_code AS source_plan_code,
pp.plan_patient_code AS source_plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


),
TMP_REN_QCTAG_FU_IGA_01_BASE AS (
SELECT
    src.source_followup_id AS SOURCE_FOLLOWUP_ID,
    src.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    src.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    src.source_plan_patient_code AS SOURCE_PLAN_PATIENT_CODE,
    src.source_followup_id AS FOLLOWUP_ID,
    COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date) AS FOLLOWUP_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL,
    ROW_NUMBER() OVER (
PARTITION BY src.source_followup_id,
     'WIN60',
     CAST(org.id AS VARCHAR(64))
ORDER BY
CASE 
WHEN pp.business_id = ie.encounter_id 
THEN 0 
ELSE 1 
END,
ie.encounter_id DESC
) AS ROW_RANK
FROM TMP_REN_QCTAG_FU_IGA_MAIN src
INNER JOIN ods_win60.inpatient_encounter ie
ON src.source_encounter_id = ie.encounter_id
AND src.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = src.source_plan_patient_code
AND pp.plan_code = src.source_plan_code
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = src.source_followup_id
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_FU_IGA_02_DX AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON b.source_encounter_id = dx.encounter_id
AND b.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_FU_IGA_03_VISIT AS (
SELECT
    b.source_followup_id AS SOURCE_FOLLOWUP_ID,
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1
OR COALESCE(vr.exec_status,
     0) = 1
OR COALESCE(vr.is_patient_finished,
     0) = 1
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_FU_DONE_FLAG,
    MIN(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1 
OR COALESCE(vr.exec_status,
     0) = 1
THEN COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date)
END) AS FOLLOWUP_AT
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = b.source_plan_patient_code
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = b.FOLLOWUP_ID
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
GROUP BY
b.source_followup_id,
b.source_encounter_id
),
TMP_REN_QCTAG_FU_IGA_99_FINAL AS (
SELECT
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(v.FOLLOWUP_AT,
     b.FOLLOWUP_AT) AS FOLLOWUP_AT,
    COALESCE(v.IGA_FU_DONE_FLAG,
     '98176') AS IGA_FU_DONE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
LEFT JOIN TMP_REN_QCTAG_FU_IGA_02_DX dx
ON b.source_encounter_id = dx.source_encounter_id
AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_FU_IGA_03_VISIT v
ON b.source_followup_id = v.source_followup_id
AND b.source_encounter_id = v.source_encounter_id
WHERE
b.row_rank = 1
AND COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND b.HOSP_SCOPE_SOID IS NOT NULL
AND b.SYS_SOID IS NOT NULL
AND b.FOLLOWUP_ID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.IGA_FU_DONE_FLAG AS IGA_FU_DONE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.IGA_FU_DONE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034125_1 IgA肾病出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034125_1 (IgA肾病出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_dis_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034125_1 (IgA肾病出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034125_1 (IgA肾病出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034125_1 (IgA肾病出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034126_1 血压达标的IgA肾病出院随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034126_1 (血压达标的IgA肾病出院随访人次)
-- 表名：ads_inp_ren_iga_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_bp_control_cnt) molecule_value from ads_inp_ren_iga_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034126_1 (血压达标的IgA肾病出院随访人次)
-- 表名：DWS_INP_REN_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_FUP_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_FUP_D.IGA_FOLLOWUP_DONE_FLAG = 1 AND DWS_INP_REN_FUP_D.IGA_BP_CONTROL_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_FUP_D DWS_INP_REN_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_FUP_D.IS_DEL = 0
  AND DWS_INP_REN_FUP_D.FOLLOWUP_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034126_1 (血压达标的IgA肾病出院随访人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_FU_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_FU_IGA.IGA_FU_DONE_FLAG = '98175' AND REN_QCTAG_FU_IGA.IGA_BP_CTRL_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_FU_IGA REN_QCTAG_FU_IGA
  WHERE REN_QCTAG_FU_IGA.IS_DEL = 0
  AND REN_QCTAG_FU_IGA.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034126_1 (血压达标的IgA肾病出院随访人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_FU_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_FU_IGA_MAIN AS (
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code) AS source_followup_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
pp.plan_code AS source_plan_code,
pp.plan_patient_code AS source_plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


),
TMP_REN_QCTAG_FU_IGA_01_BASE AS (
SELECT
    src.source_followup_id AS SOURCE_FOLLOWUP_ID,
    src.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    src.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    src.source_plan_patient_code AS SOURCE_PLAN_PATIENT_CODE,
    src.source_followup_id AS FOLLOWUP_ID,
    COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date) AS FOLLOWUP_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL,
    ROW_NUMBER() OVER (
PARTITION BY src.source_followup_id,
     'WIN60',
     CAST(org.id AS VARCHAR(64))
ORDER BY
CASE 
WHEN pp.business_id = ie.encounter_id 
THEN 0 
ELSE 1 
END,
ie.encounter_id DESC
) AS ROW_RANK
FROM TMP_REN_QCTAG_FU_IGA_MAIN src
INNER JOIN ods_win60.inpatient_encounter ie
ON src.source_encounter_id = ie.encounter_id
AND src.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = src.source_plan_patient_code
AND pp.plan_code = src.source_plan_code
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = src.source_followup_id
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_FU_IGA_02_DX AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON b.source_encounter_id = dx.encounter_id
AND b.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_FU_IGA_03_VISIT AS (
SELECT
    b.source_followup_id AS SOURCE_FOLLOWUP_ID,
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1
OR COALESCE(vr.exec_status,
     0) = 1
OR COALESCE(vr.is_patient_finished,
     0) = 1
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_FU_DONE_FLAG,
    MIN(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1 
OR COALESCE(vr.exec_status,
     0) = 1
THEN COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date)
END) AS FOLLOWUP_AT
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = b.source_plan_patient_code
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = b.FOLLOWUP_ID
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
GROUP BY
b.source_followup_id,
b.source_encounter_id
),
TMP_REN_QCTAG_FU_IGA_99_FINAL AS (
SELECT
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(v.FOLLOWUP_AT,
     b.FOLLOWUP_AT) AS FOLLOWUP_AT,
    COALESCE(v.IGA_FU_DONE_FLAG,
     '98176') AS IGA_FU_DONE_FLAG,
    '98176' AS IGA_BP_CTRL_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
LEFT JOIN TMP_REN_QCTAG_FU_IGA_02_DX dx
ON b.source_encounter_id = dx.source_encounter_id
AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_FU_IGA_03_VISIT v
ON b.source_followup_id = v.source_followup_id
AND b.source_encounter_id = v.source_encounter_id
WHERE
b.row_rank = 1
AND COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND b.HOSP_SCOPE_SOID IS NOT NULL
AND b.SYS_SOID IS NOT NULL
AND b.FOLLOWUP_ID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.IGA_FU_DONE_FLAG AS IGA_FU_DONE_FLAG,
    f.IGA_BP_CTRL_FLAG AS IGA_BP_CTRL_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.IGA_FU_DONE_FLAG = '98175' AND TARGET_ROWS.IGA_BP_CTRL_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034124_1 完成随访的IgA肾病出院随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 表名：ads_inp_ren_iga_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_fup_cnt) molecule_value from ads_inp_ren_iga_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 表名：DWS_INP_REN_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_FUP_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_FUP_D.IGA_FOLLOWUP_DONE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_FUP_D DWS_INP_REN_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_FUP_D.IS_DEL = 0
  AND DWS_INP_REN_FUP_D.FOLLOWUP_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_FU_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_FU_IGA.IGA_FU_DONE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_FU_IGA REN_QCTAG_FU_IGA
  WHERE REN_QCTAG_FU_IGA.IS_DEL = 0
  AND REN_QCTAG_FU_IGA.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_FU_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_FU_IGA_MAIN AS (
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code) AS source_followup_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
pp.plan_code AS source_plan_code,
pp.plan_patient_code AS source_plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


),
TMP_REN_QCTAG_FU_IGA_01_BASE AS (
SELECT
    src.source_followup_id AS SOURCE_FOLLOWUP_ID,
    src.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    src.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    src.source_plan_patient_code AS SOURCE_PLAN_PATIENT_CODE,
    src.source_followup_id AS FOLLOWUP_ID,
    COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date) AS FOLLOWUP_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL,
    ROW_NUMBER() OVER (
PARTITION BY src.source_followup_id,
     'WIN60',
     CAST(org.id AS VARCHAR(64))
ORDER BY
CASE 
WHEN pp.business_id = ie.encounter_id 
THEN 0 
ELSE 1 
END,
ie.encounter_id DESC
) AS ROW_RANK
FROM TMP_REN_QCTAG_FU_IGA_MAIN src
INNER JOIN ods_win60.inpatient_encounter ie
ON src.source_encounter_id = ie.encounter_id
AND src.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = src.source_plan_patient_code
AND pp.plan_code = src.source_plan_code
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = src.source_followup_id
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_FU_IGA_02_DX AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON b.source_encounter_id = dx.encounter_id
AND b.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_FU_IGA_03_VISIT AS (
SELECT
    b.source_followup_id AS SOURCE_FOLLOWUP_ID,
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1
OR COALESCE(vr.exec_status,
     0) = 1
OR COALESCE(vr.is_patient_finished,
     0) = 1
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_FU_DONE_FLAG,
    MIN(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1 
OR COALESCE(vr.exec_status,
     0) = 1
THEN COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date)
END) AS FOLLOWUP_AT
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = b.source_plan_patient_code
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = b.FOLLOWUP_ID
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
GROUP BY
b.source_followup_id,
b.source_encounter_id
),
TMP_REN_QCTAG_FU_IGA_99_FINAL AS (
SELECT
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(v.FOLLOWUP_AT,
     b.FOLLOWUP_AT) AS FOLLOWUP_AT,
    COALESCE(v.IGA_FU_DONE_FLAG,
     '98176') AS IGA_FU_DONE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
LEFT JOIN TMP_REN_QCTAG_FU_IGA_02_DX dx
ON b.source_encounter_id = dx.source_encounter_id
AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_FU_IGA_03_VISIT v
ON b.source_followup_id = v.source_followup_id
AND b.source_encounter_id = v.source_encounter_id
WHERE
b.row_rank = 1
AND COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND b.HOSP_SCOPE_SOID IS NOT NULL
AND b.SYS_SOID IS NOT NULL
AND b.FOLLOWUP_ID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.IGA_FU_DONE_FLAG AS IGA_FU_DONE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.IGA_FU_DONE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034127_1 治疗6个月后血肌酐倍增的IgA肾病出院随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034127_1 (治疗6个月后血肌酐倍增的IgA肾病出院随访人次)
-- 表名：ads_inp_ren_iga_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_creatinine_double_cnt) molecule_value from ads_inp_ren_iga_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034127_1 (治疗6个月后血肌酐倍增的IgA肾病出院随访人次)
-- 表名：DWS_INP_REN_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_FUP_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_FUP_D.IGA_FOLLOWUP_DONE_FLAG = 1 AND DWS_INP_REN_FUP_D.IGA_CREATININE_DOUBLE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_FUP_D DWS_INP_REN_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_FUP_D.IS_DEL = 0
  AND DWS_INP_REN_FUP_D.FOLLOWUP_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034127_1 (治疗6个月后血肌酐倍增的IgA肾病出院随访人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_FU_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_FU_IGA.IGA_FU_DONE_FLAG = '98175' AND REN_QCTAG_FU_IGA.IGA_REN_WORSEN_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_FU_IGA REN_QCTAG_FU_IGA
  WHERE REN_QCTAG_FU_IGA.IS_DEL = 0
  AND REN_QCTAG_FU_IGA.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034127_1 (治疗6个月后血肌酐倍增的IgA肾病出院随访人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_FU_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_FU_IGA_MAIN AS (
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code) AS source_followup_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
pp.plan_code AS source_plan_code,
pp.plan_patient_code AS source_plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


),
TMP_REN_QCTAG_FU_IGA_01_BASE AS (
SELECT
    src.source_followup_id AS SOURCE_FOLLOWUP_ID,
    src.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    src.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    src.source_plan_patient_code AS SOURCE_PLAN_PATIENT_CODE,
    src.source_followup_id AS FOLLOWUP_ID,
    COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date) AS FOLLOWUP_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL,
    ROW_NUMBER() OVER (
PARTITION BY src.source_followup_id,
     'WIN60',
     CAST(org.id AS VARCHAR(64))
ORDER BY
CASE 
WHEN pp.business_id = ie.encounter_id 
THEN 0 
ELSE 1 
END,
ie.encounter_id DESC
) AS ROW_RANK
FROM TMP_REN_QCTAG_FU_IGA_MAIN src
INNER JOIN ods_win60.inpatient_encounter ie
ON src.source_encounter_id = ie.encounter_id
AND src.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = src.source_plan_patient_code
AND pp.plan_code = src.source_plan_code
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = src.source_followup_id
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_FU_IGA_02_DX AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON b.source_encounter_id = dx.encounter_id
AND b.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_FU_IGA_03_VISIT AS (
SELECT
    b.source_followup_id AS SOURCE_FOLLOWUP_ID,
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1
OR COALESCE(vr.exec_status,
     0) = 1
OR COALESCE(vr.is_patient_finished,
     0) = 1
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_FU_DONE_FLAG,
    MIN(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1 
OR COALESCE(vr.exec_status,
     0) = 1
THEN COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date)
END) AS FOLLOWUP_AT
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = b.source_plan_patient_code
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = b.FOLLOWUP_ID
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
GROUP BY
b.source_followup_id,
b.source_encounter_id
),
TMP_REN_QCTAG_FU_IGA_05_LAB_SOURCE AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(l.report_at,
     l.PUBLISH_AT,
     lr.created_at) AS REPORT_AT,
    CAST(lr.labtest_index_code AS VARCHAR(64)) AS ITEM_CODE,
    CAST(lr.labtest_index_name AS VARCHAR(256)) AS ITEM_NAME,
    cast(
CASE
WHEN REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') AS numeric)
ELSE NULL
END AS numeric(9,
    2)) AS RESULT_VALUE
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
COALESCE(l.is_del,
     0) = 0
AND COALESCE(lr.is_del,
     0) = 0
),
TMP_REN_QCTAG_FU_IGA_04_DRUG AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(o.start_at) AS THPY_STRT_AT
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND (
COALESCE(oi.goods_name,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗|贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
OR COALESCE(oi.order_item_content,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗|贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
)
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_FU_IGA_03_BIOPSY AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(o.start_at) AS REN_BIOPSY_AT
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_FU_IGA_05_LAB AS (
SELECT
    b.source_followup_id AS SOURCE_FOLLOWUP_ID,
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    MAX(
CASE
WHEN (l.item_code = '03081004' 
OR l.item_name ~ '肌酐')
AND l.report_at <= COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT)
THEN l.result_value 
END) AS BSL_CREA_UMOL,
    MAX(
CASE
WHEN (l.item_code = '03081004' 
OR l.item_name ~ '肌酐')
AND l.report_at BETWEEN COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '5 month'
AND COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '7 month'
THEN l.result_value 
END) AS FU_CREA_UMOL
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
LEFT JOIN TMP_REN_QCTAG_FU_IGA_03_BIOPSY bio
ON b.source_encounter_id = bio.source_encounter_id
AND b.source_hospital_soid = bio.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_FU_IGA_04_DRUG d
ON b.source_encounter_id = d.source_encounter_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_FU_IGA_05_LAB_SOURCE l
ON b.source_encounter_id = l.source_encounter_id
AND b.source_hospital_soid = l.source_hospital_soid
WHERE
b.row_rank = 1
GROUP BY
b.source_followup_id,
b.source_encounter_id
),
TMP_REN_QCTAG_FU_IGA_99_FINAL AS (
SELECT
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(v.FOLLOWUP_AT,
     b.FOLLOWUP_AT) AS FOLLOWUP_AT,
    COALESCE(v.IGA_FU_DONE_FLAG,
     '98176') AS IGA_FU_DONE_FLAG,
    CASE 
WHEN lab.FU_CREA_UMOL IS NOT NULL
AND lab.BSL_CREA_UMOL IS NOT NULL
AND lab.FU_CREA_UMOL >= 2 * lab.BSL_CREA_UMOL
THEN '98175' 
ELSE '98176' 
END AS IGA_REN_WORSEN_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
LEFT JOIN TMP_REN_QCTAG_FU_IGA_02_DX dx
ON b.source_encounter_id = dx.source_encounter_id
AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_FU_IGA_03_VISIT v
ON b.source_followup_id = v.source_followup_id
AND b.source_encounter_id = v.source_encounter_id
LEFT JOIN TMP_REN_QCTAG_FU_IGA_05_LAB lab
ON b.source_followup_id = lab.source_followup_id
AND b.source_encounter_id = lab.source_encounter_id
WHERE
b.row_rank = 1
AND COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND b.HOSP_SCOPE_SOID IS NOT NULL
AND b.SYS_SOID IS NOT NULL
AND b.FOLLOWUP_ID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.IGA_FU_DONE_FLAG AS IGA_FU_DONE_FLAG,
    f.IGA_REN_WORSEN_FLAG AS IGA_REN_WORSEN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.IGA_FU_DONE_FLAG = '98175' AND TARGET_ROWS.IGA_REN_WORSEN_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034124_1 完成随访的IgA肾病出院随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 表名：ads_inp_ren_iga_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_fup_cnt) molecule_value from ads_inp_ren_iga_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 表名：DWS_INP_REN_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_FUP_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_FUP_D.IGA_FOLLOWUP_DONE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_FUP_D DWS_INP_REN_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_FUP_D.IS_DEL = 0
  AND DWS_INP_REN_FUP_D.FOLLOWUP_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_FU_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_FU_IGA.IGA_FU_DONE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_FU_IGA REN_QCTAG_FU_IGA
  WHERE REN_QCTAG_FU_IGA.IS_DEL = 0
  AND REN_QCTAG_FU_IGA.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_FU_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_FU_IGA_MAIN AS (
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code) AS source_followup_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
pp.plan_code AS source_plan_code,
pp.plan_patient_code AS source_plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


),
TMP_REN_QCTAG_FU_IGA_01_BASE AS (
SELECT
    src.source_followup_id AS SOURCE_FOLLOWUP_ID,
    src.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    src.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    src.source_plan_patient_code AS SOURCE_PLAN_PATIENT_CODE,
    src.source_followup_id AS FOLLOWUP_ID,
    COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date) AS FOLLOWUP_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL,
    ROW_NUMBER() OVER (
PARTITION BY src.source_followup_id,
     'WIN60',
     CAST(org.id AS VARCHAR(64))
ORDER BY
CASE 
WHEN pp.business_id = ie.encounter_id 
THEN 0 
ELSE 1 
END,
ie.encounter_id DESC
) AS ROW_RANK
FROM TMP_REN_QCTAG_FU_IGA_MAIN src
INNER JOIN ods_win60.inpatient_encounter ie
ON src.source_encounter_id = ie.encounter_id
AND src.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = src.source_plan_patient_code
AND pp.plan_code = src.source_plan_code
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = src.source_followup_id
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_FU_IGA_02_DX AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON b.source_encounter_id = dx.encounter_id
AND b.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_FU_IGA_03_VISIT AS (
SELECT
    b.source_followup_id AS SOURCE_FOLLOWUP_ID,
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1
OR COALESCE(vr.exec_status,
     0) = 1
OR COALESCE(vr.is_patient_finished,
     0) = 1
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_FU_DONE_FLAG,
    MIN(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1 
OR COALESCE(vr.exec_status,
     0) = 1
THEN COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date)
END) AS FOLLOWUP_AT
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = b.source_plan_patient_code
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = b.FOLLOWUP_ID
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
GROUP BY
b.source_followup_id,
b.source_encounter_id
),
TMP_REN_QCTAG_FU_IGA_99_FINAL AS (
SELECT
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(v.FOLLOWUP_AT,
     b.FOLLOWUP_AT) AS FOLLOWUP_AT,
    COALESCE(v.IGA_FU_DONE_FLAG,
     '98176') AS IGA_FU_DONE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
LEFT JOIN TMP_REN_QCTAG_FU_IGA_02_DX dx
ON b.source_encounter_id = dx.source_encounter_id
AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_FU_IGA_03_VISIT v
ON b.source_followup_id = v.source_followup_id
AND b.source_encounter_id = v.source_encounter_id
WHERE
b.row_rank = 1
AND COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND b.HOSP_SCOPE_SOID IS NOT NULL
AND b.SYS_SOID IS NOT NULL
AND b.FOLLOWUP_ID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.IGA_FU_DONE_FLAG AS IGA_FU_DONE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.IGA_FU_DONE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034128_1 治疗6个月后24h尿蛋白<1g的IgA肾病出院随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034128_1 (治疗6个月后24h尿蛋白<1g的IgA肾病出院随访人次)
-- 表名：ads_inp_ren_iga_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_protein_lt1g_cnt) molecule_value from ads_inp_ren_iga_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034128_1 (治疗6个月后24h尿蛋白<1g的IgA肾病出院随访人次)
-- 表名：DWS_INP_REN_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_FUP_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_FUP_D.IGA_FOLLOWUP_DONE_FLAG = 1 AND DWS_INP_REN_FUP_D.IGA_PROTEIN_LT1G_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_FUP_D DWS_INP_REN_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_FUP_D.IS_DEL = 0
  AND DWS_INP_REN_FUP_D.FOLLOWUP_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034128_1 (治疗6个月后24h尿蛋白<1g的IgA肾病出院随访人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_FU_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_FU_IGA.IGA_FU_DONE_FLAG = '98175' AND REN_QCTAG_FU_IGA.IGA_PROT_LT1G_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_FU_IGA REN_QCTAG_FU_IGA
  WHERE REN_QCTAG_FU_IGA.IS_DEL = 0
  AND REN_QCTAG_FU_IGA.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034128_1 (治疗6个月后24h尿蛋白<1g的IgA肾病出院随访人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_FU_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_FU_IGA_MAIN AS (
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code) AS source_followup_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
pp.plan_code AS source_plan_code,
pp.plan_patient_code AS source_plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


),
TMP_REN_QCTAG_FU_IGA_01_BASE AS (
SELECT
    src.source_followup_id AS SOURCE_FOLLOWUP_ID,
    src.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    src.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    src.source_plan_patient_code AS SOURCE_PLAN_PATIENT_CODE,
    src.source_followup_id AS FOLLOWUP_ID,
    COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date) AS FOLLOWUP_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL,
    ROW_NUMBER() OVER (
PARTITION BY src.source_followup_id,
     'WIN60',
     CAST(org.id AS VARCHAR(64))
ORDER BY
CASE 
WHEN pp.business_id = ie.encounter_id 
THEN 0 
ELSE 1 
END,
ie.encounter_id DESC
) AS ROW_RANK
FROM TMP_REN_QCTAG_FU_IGA_MAIN src
INNER JOIN ods_win60.inpatient_encounter ie
ON src.source_encounter_id = ie.encounter_id
AND src.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = src.source_plan_patient_code
AND pp.plan_code = src.source_plan_code
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = src.source_followup_id
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_FU_IGA_02_DX AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON b.source_encounter_id = dx.encounter_id
AND b.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_FU_IGA_03_VISIT AS (
SELECT
    b.source_followup_id AS SOURCE_FOLLOWUP_ID,
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1
OR COALESCE(vr.exec_status,
     0) = 1
OR COALESCE(vr.is_patient_finished,
     0) = 1
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_FU_DONE_FLAG,
    MIN(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1 
OR COALESCE(vr.exec_status,
     0) = 1
THEN COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date)
END) AS FOLLOWUP_AT
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = b.source_plan_patient_code
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = b.FOLLOWUP_ID
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
GROUP BY
b.source_followup_id,
b.source_encounter_id
),
TMP_REN_QCTAG_FU_IGA_05_LAB_SOURCE AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(l.report_at,
     l.PUBLISH_AT,
     lr.created_at) AS REPORT_AT,
    CAST(lr.labtest_index_code AS VARCHAR(64)) AS ITEM_CODE,
    cast(
CASE
WHEN REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') AS numeric)
ELSE NULL
END AS numeric(9,
    2)) AS RESULT_VALUE
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
COALESCE(l.is_del,
     0) = 0
AND COALESCE(lr.is_del,
     0) = 0
),
TMP_REN_QCTAG_FU_IGA_04_DRUG AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(o.start_at) AS THPY_STRT_AT
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND (
COALESCE(oi.goods_name,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗|贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
OR COALESCE(oi.order_item_content,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗|贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
)
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_FU_IGA_03_BIOPSY AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(o.start_at) AS REN_BIOPSY_AT
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_FU_IGA_05_LAB AS (
SELECT
    b.source_followup_id AS SOURCE_FOLLOWUP_ID,
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    MAX(
CASE
WHEN l.item_code = '03011062'
AND l.report_at BETWEEN COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '5 month'
AND COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '7 month'
THEN l.result_value 
END) AS FU_24H_URP_G
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
LEFT JOIN TMP_REN_QCTAG_FU_IGA_03_BIOPSY bio
ON b.source_encounter_id = bio.source_encounter_id
AND b.source_hospital_soid = bio.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_FU_IGA_04_DRUG d
ON b.source_encounter_id = d.source_encounter_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_FU_IGA_05_LAB_SOURCE l
ON b.source_encounter_id = l.source_encounter_id
AND b.source_hospital_soid = l.source_hospital_soid
WHERE
b.row_rank = 1
GROUP BY
b.source_followup_id,
b.source_encounter_id
),
TMP_REN_QCTAG_FU_IGA_99_FINAL AS (
SELECT
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(v.FOLLOWUP_AT,
     b.FOLLOWUP_AT) AS FOLLOWUP_AT,
    COALESCE(v.IGA_FU_DONE_FLAG,
     '98176') AS IGA_FU_DONE_FLAG,
    CASE 
WHEN lab.FU_24H_URP_G IS NOT NULL
AND lab.FU_24H_URP_G < 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PROT_LT1G_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
LEFT JOIN TMP_REN_QCTAG_FU_IGA_02_DX dx
ON b.source_encounter_id = dx.source_encounter_id
AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_FU_IGA_03_VISIT v
ON b.source_followup_id = v.source_followup_id
AND b.source_encounter_id = v.source_encounter_id
LEFT JOIN TMP_REN_QCTAG_FU_IGA_05_LAB lab
ON b.source_followup_id = lab.source_followup_id
AND b.source_encounter_id = lab.source_encounter_id
WHERE
b.row_rank = 1
AND COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND b.HOSP_SCOPE_SOID IS NOT NULL
AND b.SYS_SOID IS NOT NULL
AND b.FOLLOWUP_ID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.IGA_FU_DONE_FLAG AS IGA_FU_DONE_FLAG,
    f.IGA_PROT_LT1G_FLAG AS IGA_PROT_LT1G_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.IGA_FU_DONE_FLAG = '98175' AND TARGET_ROWS.IGA_PROT_LT1G_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034124_1 完成随访的IgA肾病出院随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 表名：ads_inp_ren_iga_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_fup_cnt) molecule_value from ads_inp_ren_iga_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 表名：DWS_INP_REN_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_FUP_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_FUP_D.IGA_FOLLOWUP_DONE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_FUP_D DWS_INP_REN_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_FUP_D.IS_DEL = 0
  AND DWS_INP_REN_FUP_D.FOLLOWUP_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_FU_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_FU_IGA.IGA_FU_DONE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_FU_IGA REN_QCTAG_FU_IGA
  WHERE REN_QCTAG_FU_IGA.IS_DEL = 0
  AND REN_QCTAG_FU_IGA.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034124_1 (完成随访的IgA肾病出院随访人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_FU_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_FU_IGA_MAIN AS (
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code) AS source_followup_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
pp.plan_code AS source_plan_code,
pp.plan_patient_code AS source_plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0


),
TMP_REN_QCTAG_FU_IGA_01_BASE AS (
SELECT
    src.source_followup_id AS SOURCE_FOLLOWUP_ID,
    src.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    src.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    src.source_plan_patient_code AS SOURCE_PLAN_PATIENT_CODE,
    src.source_followup_id AS FOLLOWUP_ID,
    COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date) AS FOLLOWUP_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL,
    ROW_NUMBER() OVER (
PARTITION BY src.source_followup_id,
     'WIN60',
     CAST(org.id AS VARCHAR(64))
ORDER BY
CASE 
WHEN pp.business_id = ie.encounter_id 
THEN 0 
ELSE 1 
END,
ie.encounter_id DESC
) AS ROW_RANK
FROM TMP_REN_QCTAG_FU_IGA_MAIN src
INNER JOIN ods_win60.inpatient_encounter ie
ON src.source_encounter_id = ie.encounter_id
AND src.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = src.source_plan_patient_code
AND pp.plan_code = src.source_plan_code
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = src.source_followup_id
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_FU_IGA_02_DX AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON b.source_encounter_id = dx.encounter_id
AND b.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_FU_IGA_03_VISIT AS (
SELECT
    b.source_followup_id AS SOURCE_FOLLOWUP_ID,
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1
OR COALESCE(vr.exec_status,
     0) = 1
OR COALESCE(vr.is_patient_finished,
     0) = 1
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_FU_DONE_FLAG,
    MIN(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1 
OR COALESCE(vr.exec_status,
     0) = 1
THEN COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date)
END) AS FOLLOWUP_AT
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = b.source_plan_patient_code
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = b.FOLLOWUP_ID
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
GROUP BY
b.source_followup_id,
b.source_encounter_id
),
TMP_REN_QCTAG_FU_IGA_99_FINAL AS (
SELECT
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(v.FOLLOWUP_AT,
     b.FOLLOWUP_AT) AS FOLLOWUP_AT,
    COALESCE(v.IGA_FU_DONE_FLAG,
     '98176') AS IGA_FU_DONE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_01_BASE b
LEFT JOIN TMP_REN_QCTAG_FU_IGA_02_DX dx
ON b.source_encounter_id = dx.source_encounter_id
AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_FU_IGA_03_VISIT v
ON b.source_followup_id = v.source_followup_id
AND b.source_encounter_id = v.source_encounter_id
WHERE
b.row_rank = 1
AND COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND b.HOSP_SCOPE_SOID IS NOT NULL
AND b.SYS_SOID IS NOT NULL
AND b.FOLLOWUP_ID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.IGA_FU_DONE_FLAG AS IGA_FU_DONE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_FU_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.IGA_FU_DONE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034129_1 肾活检发生严重并发症的IgA肾病出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034129_1 (肾活检发生严重并发症的IgA肾病出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_bx_compl_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034129_1 (肾活检发生严重并发症的IgA肾病出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.RENAL_BIOPSY_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_BIOPSY_SEVERE_COMPL_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034129_1 (肾活检发生严重并发症的IgA肾病出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.REN_BIOPSY_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_BIOPSY_SEV_COMPL_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034129_1 (肾活检发生严重并发症的IgA肾病出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_03_BIOPSY AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(o.start_at) AS REN_BIOPSY_AT,
    '98175' AS REN_BIOPSY_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
AND o.encounter_id = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_03_COMPLICATION AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN o.start_at > b.REN_BIOPSY_AT
AND (
COALESCE(oi.order_item_content,
     '') ~ '(肾动脉)?栓塞|介入止血|动脉栓塞|肾切除|肾脏切除'
OR COALESCE(oi.surgery_icd9_cm3_no,
     '') ~ '^(38\.86|39\.79|99\.74|55\.[45])'
)
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_BIOPSY_SEV_COMPL_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_03_BIOPSY b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(biopsy.REN_BIOPSY_FLAG,
     '98176') AS REN_BIOPSY_FLAG,
    COALESCE(comp.IGA_BIOPSY_SEV_COMPL_FLAG,
     '98176') AS IGA_BIOPSY_SEV_COMPL_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_03_BIOPSY biopsy
ON base.source_encounter_id = biopsy.source_encounter_id
AND base.source_hospital_soid = biopsy.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_03_COMPLICATION comp
ON base.source_encounter_id = comp.source_encounter_id
AND base.source_hospital_soid = comp.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.REN_BIOPSY_FLAG AS REN_BIOPSY_FLAG,
    f.IGA_BIOPSY_SEV_COMPL_FLAG AS IGA_BIOPSY_SEV_COMPL_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.REN_BIOPSY_FLAG = '98175' AND TARGET_ROWS.IGA_BIOPSY_SEV_COMPL_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034117_1 IgA肾病肾活检出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034117_1 (IgA肾病肾活检出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_biopsy_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034117_1 (IgA肾病肾活检出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.RENAL_BIOPSY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034117_1 (IgA肾病肾活检出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.REN_BIOPSY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034117_1 (IgA肾病肾活检出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_03_BIOPSY AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    '98175' AS REN_BIOPSY_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
AND o.encounter_id = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(biopsy.REN_BIOPSY_FLAG,
     '98176') AS REN_BIOPSY_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_03_BIOPSY biopsy
ON base.source_encounter_id = biopsy.source_encounter_id
AND base.source_hospital_soid = biopsy.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.REN_BIOPSY_FLAG AS REN_BIOPSY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.REN_BIOPSY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034130_1 应用激素免疫抑制剂治疗6个月内出现严重并发症的IgA肾病出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034130_1 (应用激素免疫抑制剂治疗6个月内出现严重并发症的IgA肾病出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_is_compl_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034130_1 (应用激素免疫抑制剂治疗6个月内出现严重并发症的IgA肾病出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_IMMUNOSUPP_USE_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_IMMUNOSUPP_SEVERE_COMPL_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034130_1 (应用激素免疫抑制剂治疗6个月内出现严重并发症的IgA肾病出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_IMMSUP_USED_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_IMMSUP_SEV_COMPL_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034130_1 (应用激素免疫抑制剂治疗6个月内出现严重并发症的IgA肾病出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_06_DRUG AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(oi.goods_name,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗)'
OR COALESCE(oi.order_item_content,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗)'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_IMMSUP_USED_FLAG,
    MIN(
CASE
WHEN COALESCE(oi.goods_name,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗)'
OR COALESCE(oi.order_item_content,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗)'
THEN o.start_at 
END) AS MED_START_AT
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN TMP_REN_QCTAG_ENC_IGA_01_BASE b
ON m.source_encounter_id = b.source_encounter_id
AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_06_IMMSUP_COMPL AS (
SELECT
    d.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    d.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN
MAX(
CASE
WHEN dx.diagnosis_date BETWEEN d.MED_START_AT 
AND d.MED_START_AT + INTERVAL '6 month'
AND (
COALESCE(btrim(dx.diagnosis_no),
     '') ~ '^M87'
OR COALESCE(btrim(dx.diagnosis_no),
     '') ~ '^K92\.[012]'
OR COALESCE(dx.diagnosis_desc,
     '') ~ '消化道出血|股骨头坏死'
)
THEN 1 
ELSE 0 
END) = 1
OR (
MAX(
CASE
WHEN dx.diagnosis_date BETWEEN d.MED_START_AT 
AND d.MED_START_AT + INTERVAL '6 month'
AND (
COALESCE(btrim(dx.diagnosis_no),
     '') ~ '^J1[2-8]'
OR COALESCE(dx.diagnosis_desc,
     '') ~ '肺部感染|肺炎'
)
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE
WHEN dx.diagnosis_date BETWEEN d.MED_START_AT 
AND d.MED_START_AT + INTERVAL '6 month'
AND (
COALESCE(btrim(dx.diagnosis_no),
     '') ~ '^J96'
OR COALESCE(dx.diagnosis_desc,
     '') ~ '呼吸衰竭'
)
THEN 1 
ELSE 0 
END) = 1
)
THEN '98175' 
ELSE '98176' 
END AS IGA_IMMSUP_SEV_COMPL_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_06_DRUG d
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON d.source_encounter_id = dx.encounter_id
AND d.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
AND d.MED_START_AT IS NOT NULL
GROUP BY
d.source_encounter_id,
d.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(drug.IGA_IMMSUP_USED_FLAG,
     '98176') AS IGA_IMMSUP_USED_FLAG,
    COALESCE(immsup.IGA_IMMSUP_SEV_COMPL_FLAG,
     '98176') AS IGA_IMMSUP_SEV_COMPL_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_06_DRUG drug
ON base.source_encounter_id = drug.source_encounter_id
AND base.source_hospital_soid = drug.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_06_IMMSUP_COMPL immsup
ON base.source_encounter_id = immsup.source_encounter_id
AND base.source_hospital_soid = immsup.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.IGA_IMMSUP_USED_FLAG AS IGA_IMMSUP_USED_FLAG,
    f.IGA_IMMSUP_SEV_COMPL_FLAG AS IGA_IMMSUP_SEV_COMPL_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.IGA_IMMSUP_USED_FLAG = '98175' AND TARGET_ROWS.IGA_IMMSUP_SEV_COMPL_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034131_1 应用激素免疫抑制剂治疗的IgA肾病出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034131_1 (应用激素免疫抑制剂治疗的IgA肾病出院人次)
-- 表名：ads_inp_ren_iga_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(iga_immunosupp_cnt) molecule_value from ads_inp_ren_iga_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034131_1 (应用激素免疫抑制剂治疗的IgA肾病出院人次)
-- 表名：DWS_INP_REN_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_REN_DIS_D.IGA_DIAG_FLAG = 1 AND DWS_INP_REN_DIS_D.IGA_IMMUNOSUPP_USE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_REN_DIS_D DWS_INP_REN_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_REN_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_REN_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_REN_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_REN_DIS_D.IS_DEL = 0
  AND DWS_INP_REN_DIS_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034131_1 (应用激素免疫抑制剂治疗的IgA肾病出院人次)
-- 数据来源：从 DWS 表 DWS_INP_REN_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_ENC_IGA.IGA_MAIN_DX_FLAG = '98175' AND REN_QCTAG_ENC_IGA.IGA_IMMSUP_USED_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_ENC_IGA REN_QCTAG_ENC_IGA
  WHERE REN_QCTAG_ENC_IGA.IS_DEL = 0
  AND REN_QCTAG_ENC_IGA.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034131_1 (应用激素免疫抑制剂治疗的IgA肾病出院人次)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_ENC_IGA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_ENC_IGA_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
WHERE
l.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4'
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast( as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid


UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid


),
TMP_REN_QCTAG_ENC_IGA_01_BASE AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    COALESCE(ie.is_del,
     0) AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
),
TMP_REN_QCTAG_ENC_IGA_02_DX AS (
SELECT
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_06_DRUG AS (
SELECT
    b.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    b.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CASE 
WHEN MAX(
CASE
WHEN COALESCE(oi.goods_name,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗)'
OR COALESCE(oi.order_item_content,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗)'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_IMMSUP_USED_FLAG
FROM TMP_REN_QCTAG_ENC_IGA_MAIN m
INNER JOIN TMP_REN_QCTAG_ENC_IGA_01_BASE b
ON m.source_encounter_id = b.source_encounter_id
AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
),
TMP_REN_QCTAG_ENC_IGA_99_FINAL AS (
SELECT
    base.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
    COALESCE(drug.IGA_IMMSUP_USED_FLAG,
     '98176') AS IGA_IMMSUP_USED_FLAG,
    base.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_01_BASE base
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_02_DX dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN TMP_REN_QCTAG_ENC_IGA_06_DRUG drug
ON base.source_encounter_id = drug.source_encounter_id
AND base.source_hospital_soid = drug.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IGA_MAIN_DX_FLAG AS IGA_MAIN_DX_FLAG,
    f.IGA_IMMSUP_USED_FLAG AS IGA_IMMSUP_USED_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_REN_QCTAG_ENC_IGA_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IGA_MAIN_DX_FLAG = '98175' AND TARGET_ROWS.IGA_IMMSUP_USED_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034132_1 血液透析治疗室消毒合格月份数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034132_1 (血液透析治疗室消毒合格月份数)
-- 表名：ads_thr_hdt_mon_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hd_sterile_pass_mon_cnt) molecule_value from ads_thr_hdt_mon_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034132_1 (血液透析治疗室消毒合格月份数)
-- 表名：DWS_THR_HDT_MON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_THR_HDT_MON_D.EXPECTED_CHECK_MONTH_FLAG = 1 AND DWS_THR_HDT_MON_D.HD_ROOM_STERILE_PASS_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_THR_HDT_MON_D DWS_THR_HDT_MON_D
WHERE DWS_THR_HDT_MON_D.IS_DEL = 0
  AND DWS_THR_HDT_MON_D.CHECK_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034132_1 (血液透析治疗室消毒合格月份数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_MON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_HD_ENV.CHECK_MONTH_PLAN_FLAG = '98175' AND REN_QCTAG_HD_ENV.HD_TREAT_STER_PASS_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_HD_ENV REN_QCTAG_HD_ENV
  WHERE REN_QCTAG_HD_ENV.IS_DEL = 0
  AND REN_QCTAG_HD_ENV.CHECK_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 REN_QCTAG_HD_ENV 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 REN_QCTAG_HD_ENV 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034133_1 血液透析治疗室消毒全年应检月份数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034133_1 (血液透析治疗室消毒全年应检月份数)
-- 表名：ads_thr_hdt_mon_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hd_sterile_total_mon_cnt) molecule_value from ads_thr_hdt_mon_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034133_1 (血液透析治疗室消毒全年应检月份数)
-- 表名：DWS_THR_HDT_MON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_THR_HDT_MON_D.EXPECTED_CHECK_MONTH_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_THR_HDT_MON_D DWS_THR_HDT_MON_D
WHERE DWS_THR_HDT_MON_D.IS_DEL = 0
  AND DWS_THR_HDT_MON_D.CHECK_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034133_1 (血液透析治疗室消毒全年应检月份数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_MON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_HD_ENV.CHECK_MONTH_PLAN_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_HD_ENV REN_QCTAG_HD_ENV
  WHERE REN_QCTAG_HD_ENV.IS_DEL = 0
  AND REN_QCTAG_HD_ENV.CHECK_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 REN_QCTAG_HD_ENV 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 REN_QCTAG_HD_ENV 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034134_1 透析用水生物污染检验合格月份数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034134_1 (透析用水生物污染检验合格月份数)
-- 表名：ads_thr_hdt_mon_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hd_water_pass_mon_cnt) molecule_value from ads_thr_hdt_mon_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034134_1 (透析用水生物污染检验合格月份数)
-- 表名：DWS_THR_HDT_MON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_THR_HDT_MON_D.EXPECTED_CHECK_MONTH_FLAG = 1 AND DWS_THR_HDT_MON_D.HD_WATER_BIO_PASS_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_THR_HDT_MON_D DWS_THR_HDT_MON_D
WHERE DWS_THR_HDT_MON_D.IS_DEL = 0
  AND DWS_THR_HDT_MON_D.CHECK_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034134_1 (透析用水生物污染检验合格月份数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_MON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_HD_ENV.CHECK_MONTH_PLAN_FLAG = '98175' AND REN_QCTAG_HD_ENV.HD_WATER_MIC_PASS_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_HD_ENV REN_QCTAG_HD_ENV
  WHERE REN_QCTAG_HD_ENV.IS_DEL = 0
  AND REN_QCTAG_HD_ENV.CHECK_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 REN_QCTAG_HD_ENV 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 REN_QCTAG_HD_ENV 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034135_1 透析用水检验全年应检月份数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034135_1 (透析用水检验全年应检月份数)
-- 表名：ads_thr_hdt_mon_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hd_water_total_mon_cnt) molecule_value from ads_thr_hdt_mon_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034135_1 (透析用水检验全年应检月份数)
-- 表名：DWS_THR_HDT_MON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_THR_HDT_MON_D.EXPECTED_CHECK_MONTH_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_THR_HDT_MON_D DWS_THR_HDT_MON_D
WHERE DWS_THR_HDT_MON_D.IS_DEL = 0
  AND DWS_THR_HDT_MON_D.CHECK_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034135_1 (透析用水检验全年应检月份数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_MON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_HD_ENV.CHECK_MONTH_PLAN_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_HD_ENV REN_QCTAG_HD_ENV
  WHERE REN_QCTAG_HD_ENV.IS_DEL = 0
  AND REN_QCTAG_HD_ENV.CHECK_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 REN_QCTAG_HD_ENV 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 REN_QCTAG_HD_ENV 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034136_1 新入血液透析患者血源性传染病标志物检验完成患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034136_1 (新入血液透析患者血源性传染病标志物检验完成患者数)
-- 表名：ads_thr_hdt_new_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_new_d a WHERE time_key between @kssj and @jssj AND hd_bbp_test_done_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034136_1 (新入血液透析患者血源性传染病标志物检验完成患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.HD_BBP_TEST_DONE_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.FIRST_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034136_1 (新入血液透析患者血源性传染病标志物检验完成患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.HD_BIOM_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_BIOM_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_START_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034136_1 (新入血液透析患者血源性传染病标志物检验完成患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MIN(v.settled_at) AS PD_START_AT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_04_LIS_RESULT AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN rr.labtest_index_name ~ '乙型肝炎|丙型肝炎|梅毒|艾滋'
OR rr.labtest_index_name ~ 'HCV|HBV|A-TP|HIV' 
THEN 1 
ELSE 0 
END AS IS_BIOM4
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_HD_REC_06_RESULT_STAT AS (
SELECT
    r.person_id_text AS PERSON_ID_TEXT,
    r.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_biom4 = 1 
THEN r.req_at 
END) AS INTEGER) AS BIOM_CNT
FROM TMP_REN_QCTAG_HD_REC_04_LIS_RESULT r
GROUP BY
r.person_id_text,
r.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_RATE AS (
SELECT
    s.person_id_text AS PERSON_ID_TEXT,
    s.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE 
WHEN COALESCE(rs.biom_cnt,
     0) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS HD_BIOM_FLAG
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
LEFT JOIN TMP_REN_QCTAG_HD_REC_06_RESULT_STAT rs
ON s.person_id_text = rs.person_id_text
AND s.hospital_soid_text = rs.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_start_at AS PD_START_AT,
    rt.hd_biom_flag AS HD_BIOM_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_RATE rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_start_at AS PD_START_AT,
    f.hd_biom_flag AS HD_BIOM_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.HD_BIOM_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_BIOM_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_START_AT BETWEEN @kssj AND @jssj;
```

## HSI03034137_1 新入血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034137_1 (新入血液透析患者数)
-- 表名：ads_thr_hdt_new_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_new_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034137_1 (新入血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.FIRST_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034137_1 (新入血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND REN_QCTAG_HD_REC.PD_START_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034137_1 (新入血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MIN(v.settled_at) AS PD_START_AT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_start_at AS PD_START_AT,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_start_at AS PD_START_AT,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PD_START_AT BETWEEN @kssj AND @jssj;
```

## HSI03034138_1 每6个月完成血源性传染病标志物检验的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034138_1 (每6个月完成血源性传染病标志物检验的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND hd_6_4_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034138_1 (每6个月完成血源性传染病标志物检验的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.HD_6_4_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034138_1 (每6个月完成血源性传染病标志物检验的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_BIOM_6M_4ITEM_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_BIOM_6M_4ITEM_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034138_1 (每6个月完成血源性传染病标志物检验的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_04_LIS_RESULT AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN rr.labtest_index_name ~ '乙型肝炎|丙型肝炎|梅毒|艾滋'
OR rr.labtest_index_name ~ 'HCV|HBV|A-TP|HIV' 
THEN 1 
ELSE 0 
END AS IS_BIOM4
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_HD_REC_06_RESULT_STAT AS (
SELECT
    r.person_id_text AS PERSON_ID_TEXT,
    r.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_biom4 = 1
THEN TO_CHAR(r.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM r.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS BIOM_HALF_CNT
FROM TMP_REN_QCTAG_HD_REC_04_LIS_RESULT r
GROUP BY
r.person_id_text,
r.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_RATE AS (
SELECT
    s.person_id_text AS PERSON_ID_TEXT,
    s.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE 
WHEN COALESCE(rs.biom_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS HD_BIOM_6M_4ITEM_FLAG
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
LEFT JOIN TMP_REN_QCTAG_HD_REC_06_RESULT_STAT rs
ON s.person_id_text = rs.person_id_text
AND s.hospital_soid_text = rs.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    rt.hd_biom_6m_4item_flag AS HD_BIOM_6M_4ITEM_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_RATE rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_biom_6m_4item_flag AS HD_BIOM_6M_4ITEM_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_BIOM_6M_4ITEM_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_BIOM_6M_4ITEM_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034140_1 新增乙型肝炎和丙型肝炎的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034140_1 (新增乙型肝炎和丙型肝炎的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND mhd_hbv_hcv_new_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034140_1 (新增乙型肝炎和丙型肝炎的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.MHD_HBV_HCV_NEW_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034140_1 (新增乙型肝炎和丙型肝炎的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_HBV_HCV_INC_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_HBV_HCV_INC_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034140_1 (新增乙型肝炎和丙型肝炎的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_04_LIS_RESULT AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CAST(rr.labtest_result AS VARCHAR(500)) AS LABTEST_RESULT_TEXT,
    CASE 
WHEN rr.labtest_index_name ~ '乙型肝炎|丙型肝炎'
OR rr.labtest_index_name ~ 'HCV|HBV' 
THEN 1 
ELSE 0 
END AS IS_HBVHCV
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_HD_REC_06_RESULT_STAT AS (
SELECT
    r.person_id_text AS PERSON_ID_TEXT,
    r.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_hbvhcv = 1
AND r.labtest_result_text ~ '阳' 
THEN r.req_at 
END) AS INTEGER) AS HBVHCV_POS_CNT
FROM TMP_REN_QCTAG_HD_REC_04_LIS_RESULT r
GROUP BY
r.person_id_text,
r.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_RATE AS (
SELECT
    s.person_id_text AS PERSON_ID_TEXT,
    s.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE 
WHEN COALESCE(rs.hbvhcv_pos_cnt,
     0) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS HD_HBV_HCV_INC_FLAG
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
LEFT JOIN TMP_REN_QCTAG_HD_REC_06_RESULT_STAT rs
ON s.person_id_text = rs.person_id_text
AND s.hospital_soid_text = rs.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    rt.hd_hbv_hcv_inc_flag AS HD_HBV_HCV_INC_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_RATE rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_hbv_hcv_inc_flag AS HD_HBV_HCV_INC_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_HBV_HCV_INC_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_HBV_HCV_INC_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034141_1 spKt/V>1.2且URR>65%的维持性血液透析患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034141_1 (spKt/V>1.2且URR>65%的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND mhd_adequacy_pass_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034141_1 (spKt/V>1.2且URR>65%的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT count(distinct DWS_THR_HDT_TRT_D.PERSON_ID) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.MHD_ADEQUACY_PASS_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034141_1 (spKt/V>1.2且URR>65%的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT count(distinct REN_QCTAG_HD_REC.PERSON_ID) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_ADQ_PASS_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_ADQ_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034141_1 (spKt/V>1.2且URR>65%的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_QC AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(MAX(q.spktv_urr_control_flag) AS VARCHAR(8)) AS SPKTV_URR_FLAG
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.dial_patient_qc q
ON m.source_person_id_text = q.person_id
WHERE
COALESCE(q.is_del,
     0) = 0
GROUP BY
m.source_person_id_text,
m.source_hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    COALESCE(q.spktv_urr_flag,
     '98176') AS HD_ADQ_PASS_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_QC q
ON s.person_id_text = q.person_id_text
AND s.hospital_soid_text = q.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_adq_pass_flag AS HD_ADQ_PASS_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT count(distinct TARGET_ROWS.PERSON_ID) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_ADQ_PASS_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_ADQ_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034142_1 每6个月完成β2微球蛋白检验的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034142_1 (每6个月完成β2微球蛋白检验的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND hd_b2m_6m_done_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034142_1 (每6个月完成β2微球蛋白检验的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.HD_B2M_6M_DONE_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034142_1 (每6个月完成β2微球蛋白检验的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_B2M_6M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_B2M_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034142_1 (每6个月完成β2微球蛋白检验的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN it.item_name LIKE '%β2微球蛋白%' 
OR UPPER(it.item_name) LIKE '%B2MG%' 
THEN 1 
ELSE 0 
END AS IS_B2MG
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_HD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_b2mg = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS B2MG_HALF_CNT
FROM TMP_REN_QCTAG_HD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_RATE AS (
SELECT
    s.person_id_text AS PERSON_ID_TEXT,
    s.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE 
WHEN COALESCE(it.b2mg_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS HD_B2M_6M_FLAG
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
LEFT JOIN TMP_REN_QCTAG_HD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    rt.hd_b2m_6m_flag AS HD_B2M_6M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_RATE rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_b2m_6m_flag AS HD_B2M_6M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_B2M_6M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_B2M_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034143_1 透析间期体重增长＜5%的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034143_1 (透析间期体重增长＜5%的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND mhd_idwg_control_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034143_1 (透析间期体重增长＜5%的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.MHD_IDWG_CONTROL_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034143_1 (透析间期体重增长＜5%的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_IDWG_PASS_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_IDWG_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034143_1 (透析间期体重增长＜5%的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_QC AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(MAX(q.weight_gain_control_flag) AS VARCHAR(8)) AS WEIGHT_GAIN_FLAG
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.dial_patient_qc q
ON m.source_person_id_text = q.person_id
WHERE
COALESCE(q.is_del,
     0) = 0
GROUP BY
m.source_person_id_text,
m.source_hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    COALESCE(q.weight_gain_flag,
     '98176') AS HD_IDWG_PASS_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_QC q
ON s.person_id_text = q.person_id_text
AND s.hospital_soid_text = q.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_idwg_pass_flag AS HD_IDWG_PASS_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_IDWG_PASS_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_IDWG_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034144_1 同一动静脉瘘持续使用时间>2年的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034144_1 (同一动静脉瘘持续使用时间>2年的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND mhd_avf_long_use_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034144_1 (同一动静脉瘘持续使用时间>2年的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.MHD_AVF_LONG_USE_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034144_1 (同一动静脉瘘持续使用时间>2年的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_AVF_LONG_TERM_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_AVF_LONG_TERM_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034144_1 (同一动静脉瘘持续使用时间>2年的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_QC AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(MAX(q.avf_used_for_ltime_flag) AS VARCHAR(8)) AS AVF_LONG_FLAG
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.dial_patient_qc q
ON m.source_person_id_text = q.person_id
WHERE
COALESCE(q.is_del,
     0) = 0
GROUP BY
m.source_person_id_text,
m.source_hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    COALESCE(q.avf_long_flag,
     '98176') AS HD_AVF_LONG_TERM_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_QC q
ON s.person_id_text = q.person_id_text
AND s.hospital_soid_text = q.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_avf_long_term_flag AS HD_AVF_LONG_TERM_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_AVF_LONG_TERM_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_AVF_LONG_TERM_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034145_1 每3个月完成血常规检验的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034145_1 (每3个月完成血常规检验的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND hd_3_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034145_1 (每3个月完成血常规检验的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.HD_3_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034145_1 (每3个月完成血常规检验的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_BLOOD_3M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_BLOOD_3M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034145_1 (每3个月完成血常规检验的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN it.item_name LIKE '%血常规%' 
OR it.item_name LIKE '%血细胞分析%' 
THEN 1 
ELSE 0 
END AS IS_CBC
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_HD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_cbc = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || CAST(EXTRACT(QUARTER 
FROM i.req_at) AS VARCHAR) 
END) AS INTEGER) AS CBC_QUARTER_CNT
FROM TMP_REN_QCTAG_HD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_RATE AS (
SELECT
    s.person_id_text AS PERSON_ID_TEXT,
    s.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE 
WHEN COALESCE(it.cbc_quarter_cnt,
     0) * 100.0 / 4 >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS HD_BLOOD_3M_FLAG
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
LEFT JOIN TMP_REN_QCTAG_HD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    rt.hd_blood_3m_flag AS HD_BLOOD_3M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_RATE rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_blood_3m_flag AS HD_BLOOD_3M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_BLOOD_3M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_BLOOD_3M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034146_1 每3个月完成血液生化检验的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034146_1 (每3个月完成血液生化检验的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND hd_3_13_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034146_1 (每3个月完成血液生化检验的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.HD_3_13_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034146_1 (每3个月完成血液生化检验的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_BIOCHEM_3M_13ITEM_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_BIOCHEM_3M_13ITEM_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034146_1 (每3个月完成血液生化检验的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN it.item_name LIKE '%白蛋白%' 
OR it.item_name LIKE '%肌酐%' 
OR it.item_name LIKE '%钙%'
OR it.item_name LIKE '%磷%' 
THEN 1 
ELSE 0 
END AS IS_BIOCHEM
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_HD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_biochem = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || CAST(EXTRACT(QUARTER 
FROM i.req_at) AS VARCHAR) 
END) AS INTEGER) AS BIOCHEM_QUARTER_CNT
FROM TMP_REN_QCTAG_HD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_RATE AS (
SELECT
    s.person_id_text AS PERSON_ID_TEXT,
    s.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE 
WHEN COALESCE(it.biochem_quarter_cnt,
     0) * 100.0 / 4 >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS HD_BIOCHEM_3M_13ITEM_FLAG
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
LEFT JOIN TMP_REN_QCTAG_HD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    rt.hd_biochem_3m_13item_flag AS HD_BIOCHEM_3M_13ITEM_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_RATE rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_biochem_3m_13item_flag AS HD_BIOCHEM_3M_13ITEM_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_BIOCHEM_3M_13ITEM_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_BIOCHEM_3M_13ITEM_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034148_1 每6个月完成血清铁蛋白和转铁蛋白饱和度检验的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034148_1 (每6个月完成血清铁蛋白和转铁蛋白饱和度检验的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND hd_ferritin_tsat_6m_done_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034148_1 (每6个月完成血清铁蛋白和转铁蛋白饱和度检验的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.HD_FERRITIN_TSAT_6M_DONE_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034148_1 (每6个月完成血清铁蛋白和转铁蛋白饱和度检验的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_IRON_6M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_IRON_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034148_1 (每6个月完成血清铁蛋白和转铁蛋白饱和度检验的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN it.item_name LIKE '%铁蛋白%' 
OR UPPER(it.item_name) LIKE '%FERR%'
OR it.item_name LIKE '%转铁蛋白%' 
OR UPPER(it.item_name) LIKE '%TS%' 
THEN 1 
ELSE 0 
END AS IS_IRON
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_HD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_iron = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS IRON_HALF_CNT
FROM TMP_REN_QCTAG_HD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_RATE AS (
SELECT
    s.person_id_text AS PERSON_ID_TEXT,
    s.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE 
WHEN COALESCE(it.iron_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS HD_IRON_6M_FLAG
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
LEFT JOIN TMP_REN_QCTAG_HD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    rt.hd_iron_6m_flag AS HD_IRON_6M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_RATE rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_iron_6m_flag AS HD_IRON_6M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_IRON_6M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_IRON_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034149_1 每6个月完成血清前白蛋白检验的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034149_1 (每6个月完成血清前白蛋白检验的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND hd_prealb_6m_done_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034149_1 (每6个月完成血清前白蛋白检验的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.HD_PREALB_6M_DONE_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034149_1 (每6个月完成血清前白蛋白检验的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_PREALB_6M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_PREALB_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034149_1 (每6个月完成血清前白蛋白检验的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN it.item_name LIKE '%前白蛋白%' 
THEN 1 
ELSE 0 
END AS IS_PREALB
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_HD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_prealb = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS PREALB_HALF_CNT
FROM TMP_REN_QCTAG_HD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_RATE AS (
SELECT
    s.person_id_text AS PERSON_ID_TEXT,
    s.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE 
WHEN COALESCE(it.prealb_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS HD_PREALB_6M_FLAG
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
LEFT JOIN TMP_REN_QCTAG_HD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    rt.hd_prealb_6m_flag AS HD_PREALB_6M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_RATE rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_prealb_6m_flag AS HD_PREALB_6M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_PREALB_6M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_PREALB_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034150_1 每6个月完成CRP检验的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034150_1 (每6个月完成CRP检验的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND hd_6_crp_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034150_1 (每6个月完成CRP检验的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.HD_6_CRP_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034150_1 (每6个月完成CRP检验的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_CRP_6M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_CRP_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034150_1 (每6个月完成CRP检验的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN UPPER(it.item_name) LIKE '%CRP%' 
OR it.item_name LIKE '%C反应蛋白%' 
THEN 1 
ELSE 0 
END AS IS_CRP
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_HD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_crp = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS CRP_HALF_CNT
FROM TMP_REN_QCTAG_HD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_RATE AS (
SELECT
    s.person_id_text AS PERSON_ID_TEXT,
    s.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE 
WHEN COALESCE(it.crp_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS HD_CRP_6M_FLAG
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
LEFT JOIN TMP_REN_QCTAG_HD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    rt.hd_crp_6m_flag AS HD_CRP_6M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_RATE rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_crp_6m_flag AS HD_CRP_6M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_CRP_6M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_CRP_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034151_1 血压控制达标的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034151_1 (血压控制达标的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND hd_bp_control_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034151_1 (血压控制达标的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.HD_BP_CONTROL_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034151_1 (血压控制达标的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_BP_PASS_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_BP_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034151_1 (血压控制达标的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_QC AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(MAX(q.bp_control_flag) AS VARCHAR(8)) AS BP_FLAG
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.dial_patient_qc q
ON m.source_person_id_text = q.person_id
WHERE
COALESCE(q.is_del,
     0) = 0
GROUP BY
m.source_person_id_text,
m.source_hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    COALESCE(q.bp_flag,
     '98176') AS HD_BP_PASS_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_QC q
ON s.person_id_text = q.person_id_text
AND s.hospital_soid_text = q.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_bp_pass_flag AS HD_BP_PASS_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_BP_PASS_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_BP_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034152_1 血红蛋白≥110g/L的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034152_1 (血红蛋白≥110g/L的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND hd_hgb_control_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034152_1 (血红蛋白≥110g/L的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.HD_HGB_CONTROL_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034152_1 (血红蛋白≥110g/L的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_RA_PASS_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_RA_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034152_1 (血红蛋白≥110g/L的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_04_LIS_RESULT AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE
WHEN rr.labtest_index_name LIKE '%血红蛋白%' 
THEN 'HGB'
WHEN rr.labtest_index_name LIKE '%白蛋白%' 
OR UPPER(rr.labtest_index_name) LIKE '%ALB%' 
THEN 'ALB'
WHEN rr.labtest_index_name LIKE '%血钙%' 
OR rr.labtest_index_name LIKE '%血清钙%'
OR rr.labtest_index_name LIKE '%总钙%' 
THEN 'CA'
WHEN rr.labtest_index_name LIKE '%血磷%' 
OR rr.labtest_index_name LIKE '%无机磷%'
OR rr.labtest_index_name LIKE '%血清磷%' 
THEN 'P'
WHEN UPPER(rr.labtest_index_name) LIKE '%IPTH%' 
OR rr.labtest_index_name LIKE '%甲状旁腺%' 
THEN 'IPTH'
WHEN rr.labtest_index_name LIKE '%β2微球蛋白%' 
THEN 'B2MG'
WHEN rr.labtest_index_name LIKE '%铁蛋白%' 
THEN 'FERR'
WHEN rr.labtest_index_name LIKE '%转铁蛋白饱和度%' 
THEN 'TSAT'
WHEN rr.labtest_index_name LIKE '%前白蛋白%' 
THEN 'PREALB'
WHEN UPPER(rr.labtest_index_name) LIKE '%CRP%' 
OR rr.labtest_index_name LIKE '%C反应蛋白%' 
THEN 'CRP'
END AS VARCHAR(16)) AS ITEM_CODE,
    CAST(
CASE
WHEN TRIM(rr.labtest_result) ~ '^[+-]?[0-9]+(\.[0-9]+)?$'
THEN 
CASE
WHEN ROUND(CAST(TRIM(rr.labtest_result) AS NUMERIC),
     2)
BETWEEN -9999999.99 
AND 9999999.99
THEN TRIM(rr.labtest_result)
END
END AS NUMERIC(9,
    2)) AS LABTEST_RESULT,
    REPLACE(UPPER(TRIM(rr.labtest_result_unit)),
     '／',
     '/') AS LABTEST_RESULT_UNIT
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_HD_REC_06_RESULT_STAT AS (
SELECT
    r.person_id_text AS PERSON_ID_TEXT,
    r.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(
CASE 
WHEN r.item_code = 'HGB' 
THEN r.labtest_result 
END) AS HGB,
    MAX(
CASE 
WHEN r.item_code = 'HGB' 
THEN r.labtest_result_unit 
END) AS HGB_UNIT
FROM TMP_REN_QCTAG_HD_REC_04_LIS_RESULT r
GROUP BY
r.person_id_text,
r.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_RATE AS (
SELECT
    s.person_id_text AS PERSON_ID_TEXT,
    s.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE 
WHEN rs.hgb >= 110 
AND rs.hgb_unit = 'G/L' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS HD_RA_PASS_FLAG
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
LEFT JOIN TMP_REN_QCTAG_HD_REC_06_RESULT_STAT rs
ON s.person_id_text = rs.person_id_text
AND s.hospital_soid_text = rs.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    rt.hd_ra_pass_flag AS HD_RA_PASS_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_RATE rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_ra_pass_flag AS HD_RA_PASS_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_RA_PASS_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_RA_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034154_1 血清白蛋白≥35g/L的维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034154_1 (血清白蛋白≥35g/L的维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1) AND hd_alb_control_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034154_1 (血清白蛋白≥35g/L的维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.HD_ALB_CONTROL_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034154_1 (血清白蛋白≥35g/L的维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_HD_REC.HD_ALB_PASS_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.HD_ALB_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034154_1 (血清白蛋白≥35g/L的维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_04_LIS_RESULT AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE
WHEN rr.labtest_index_name LIKE '%血红蛋白%' 
THEN 'HGB'
WHEN rr.labtest_index_name LIKE '%白蛋白%' 
OR UPPER(rr.labtest_index_name) LIKE '%ALB%' 
THEN 'ALB'
WHEN rr.labtest_index_name LIKE '%血钙%' 
OR rr.labtest_index_name LIKE '%血清钙%'
OR rr.labtest_index_name LIKE '%总钙%' 
THEN 'CA'
WHEN rr.labtest_index_name LIKE '%血磷%' 
OR rr.labtest_index_name LIKE '%无机磷%'
OR rr.labtest_index_name LIKE '%血清磷%' 
THEN 'P'
WHEN UPPER(rr.labtest_index_name) LIKE '%IPTH%' 
OR rr.labtest_index_name LIKE '%甲状旁腺%' 
THEN 'IPTH'
WHEN rr.labtest_index_name LIKE '%β2微球蛋白%' 
THEN 'B2MG'
WHEN rr.labtest_index_name LIKE '%铁蛋白%' 
THEN 'FERR'
WHEN rr.labtest_index_name LIKE '%转铁蛋白饱和度%' 
THEN 'TSAT'
WHEN rr.labtest_index_name LIKE '%前白蛋白%' 
THEN 'PREALB'
WHEN UPPER(rr.labtest_index_name) LIKE '%CRP%' 
OR rr.labtest_index_name LIKE '%C反应蛋白%' 
THEN 'CRP'
END AS VARCHAR(16)) AS ITEM_CODE,
    CAST(
CASE
WHEN TRIM(rr.labtest_result) ~ '^[+-]?[0-9]+(\.[0-9]+)?$'
THEN 
CASE
WHEN ROUND(CAST(TRIM(rr.labtest_result) AS NUMERIC),
     2)
BETWEEN -9999999.99 
AND 9999999.99
THEN TRIM(rr.labtest_result)
END
END AS NUMERIC(9,
    2)) AS LABTEST_RESULT
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_HD_REC_06_RESULT_STAT AS (
SELECT
    r.person_id_text AS PERSON_ID_TEXT,
    r.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(
CASE 
WHEN r.item_code = 'ALB' 
THEN r.labtest_result 
END) AS SERUM_ALB
FROM TMP_REN_QCTAG_HD_REC_04_LIS_RESULT r
GROUP BY
r.person_id_text,
r.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_07_RATE AS (
SELECT
    s.person_id_text AS PERSON_ID_TEXT,
    s.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE 
WHEN rs.serum_alb >= 35 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS HD_ALB_PASS_FLAG
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
LEFT JOIN TMP_REN_QCTAG_HD_REC_06_RESULT_STAT rs
ON s.person_id_text = rs.person_id_text
AND s.hospital_soid_text = rs.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    rt.hd_alb_pass_flag AS HD_ALB_PASS_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_HD_REC_07_RATE rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.hd_alb_pass_flag AS HD_ALB_PASS_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.HD_ALB_PASS_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.HD_ALB_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034139_1 维持性血液透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：ads_thr_hdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_hdt_trt_d a WHERE time_key between @kssj and @jssj AND mhd_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 表名：DWS_THR_HDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_HDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_HDT_TRT_D DWS_THR_HDT_TRT_D
WHERE DWS_THR_HDT_TRT_D.IS_DEL = 0
  AND DWS_THR_HDT_TRT_D.MHD_PATIENT_FLAG in (1)
  AND DWS_THR_HDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_HDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_HD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_HD_REC REN_QCTAG_HD_REC
  WHERE REN_QCTAG_HD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_HD_REC.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_HD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034139_1 (维持性血液透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_HD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_HD_REC_MAIN AS (
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
s.hospital_soid AS source_hospital_soid,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
CAST(lr.local_table_created_at AS timestamp) >= 

)
),
TMP_REN_QCTAG_HD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('门诊' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
r.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
CAST('138138' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
CAST('住院' AS VARCHAR(16)) AS record_type,
s.settled_at AS settled_at,
sd.commodity_name_chinese AS commodity_name,
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
sd.exec_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
CAST('145235' AS VARCHAR) AS encounter_type_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at
FROM TMP_REN_QCTAG_HD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
),
TMP_REN_QCTAG_HD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
),
TMP_REN_QCTAG_HD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.settled_at) AS PD_DIALYSIS_AT,
    CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS MHD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_HD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_HD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.mhd_active_flag AS MHD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_HD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.mhd_active_flag AS MHD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_HD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.MHD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034155_1 腹膜透析治疗室消毒合格月份数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034155_1 (腹膜透析治疗室消毒合格月份数)
-- 表名：ads_thr_pdt_mon_d
-- 生成方式：使用 sql_middle 原始口径

select sum(pd_sterile_pass_mon_cnt) molecule_value from ads_thr_pdt_mon_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034155_1 (腹膜透析治疗室消毒合格月份数)
-- 表名：DWS_THR_PDT_MON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_THR_PDT_MON_D.EXPECTED_CHECK_MONTH_FLAG = 1 AND DWS_THR_PDT_MON_D.PD_ROOM_STERILE_PASS_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_THR_PDT_MON_D DWS_THR_PDT_MON_D
WHERE DWS_THR_PDT_MON_D.IS_DEL = 0
  AND DWS_THR_PDT_MON_D.CHECK_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034155_1 (腹膜透析治疗室消毒合格月份数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_MON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_PD_ENV.CHECK_MONTH_PLAN_FLAG = '98175' AND REN_QCTAG_PD_ENV.PD_TREAT_STER_PASS_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_PD_ENV REN_QCTAG_PD_ENV
  WHERE REN_QCTAG_PD_ENV.IS_DEL = 0
  AND REN_QCTAG_PD_ENV.CHECK_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 REN_QCTAG_PD_ENV 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 REN_QCTAG_PD_ENV 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034156_1 腹膜透析治疗室消毒全年应检月份数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034156_1 (腹膜透析治疗室消毒全年应检月份数)
-- 表名：ads_thr_pdt_mon_d
-- 生成方式：使用 sql_middle 原始口径

select sum(pd_sterile_total_mon_cnt) molecule_value from ads_thr_pdt_mon_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034156_1 (腹膜透析治疗室消毒全年应检月份数)
-- 表名：DWS_THR_PDT_MON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_THR_PDT_MON_D.EXPECTED_CHECK_MONTH_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_THR_PDT_MON_D DWS_THR_PDT_MON_D
WHERE DWS_THR_PDT_MON_D.IS_DEL = 0
  AND DWS_THR_PDT_MON_D.CHECK_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034156_1 (腹膜透析治疗室消毒全年应检月份数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_MON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN REN_QCTAG_PD_ENV.CHECK_MONTH_PLAN_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM REN_QCTAG_PD_ENV REN_QCTAG_PD_ENV
  WHERE REN_QCTAG_PD_ENV.IS_DEL = 0
  AND REN_QCTAG_PD_ENV.CHECK_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 REN_QCTAG_PD_ENV 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 REN_QCTAG_PD_ENV 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034157_1 Kt/V≥1.7/周且总Ccr≥50L/1.73㎡/周的腹膜透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034157_1 (Kt/V≥1.7/周且总Ccr≥50L/1.73㎡/周的腹膜透析患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_adequacy_pass_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034157_1 (Kt/V≥1.7/周且总Ccr≥50L/1.73㎡/周的腹膜透析患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_ADEQUACY_PASS_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034157_1 (Kt/V≥1.7/周且总Ccr≥50L/1.73㎡/周的腹膜透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ADQ_PASS_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ADQ_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034157_1 (Kt/V≥1.7/周且总Ccr≥50L/1.73㎡/周的腹膜透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_08_QC AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(MAX(q.ktv_ccr_control_flag) AS VARCHAR(8)) AS KTV_CCR_FLAG
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.dial_patient_qc q
ON m.source_person_id_text = q.person_id
WHERE
COALESCE(q.is_del,
     0) = 0
GROUP BY
m.source_person_id_text,
m.source_hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    COALESCE(qc.ktv_ccr_flag,
     '98176') AS PD_ADQ_PASS_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_08_QC qc
ON s.person_id_text = qc.person_id_text
AND s.hospital_soid_text = qc.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_adq_pass_flag AS PD_ADQ_PASS_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_ADQ_PASS_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ADQ_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034159_1 每6个月完成β2微球蛋白检验腹透患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034159_1 (每6个月完成β2微球蛋白检验腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_b2m_6m_done_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034159_1 (每6个月完成β2微球蛋白检验腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_B2M_6M_DONE_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034159_1 (每6个月完成β2微球蛋白检验腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_B2M_6M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_B2M_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034159_1 (每6个月完成β2微球蛋白检验腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN it.item_name LIKE '%β2微球蛋白%' 
OR UPPER(it.item_name) LIKE '%B2MG%' 
THEN 1 
ELSE 0 
END AS IS_B2MG
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_PD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_b2mg = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS B2MG_HALF_CNT
FROM TMP_REN_QCTAG_PD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(
CASE 
WHEN COALESCE(it.b2mg_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_B2M_6M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_b2m_6m_flag AS PD_B2M_6M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_B2M_6M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_B2M_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034160_1 每6个月完成腹膜平衡试验腹透患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034160_1 (每6个月完成腹膜平衡试验腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_pet_6m_done_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034160_1 (每6个月完成腹膜平衡试验腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_PET_6M_DONE_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034160_1 (每6个月完成腹膜平衡试验腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_PET_6M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_PET_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034160_1 (每6个月完成腹膜平衡试验腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_07_PET AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT TO_CHAR(s.settled_at,
     'YYYY')
|| 
CASE 
WHEN EXTRACT(MONTH 
FROM s.settled_at) <= 6 
THEN '1' 
ELSE '2' 
END) AS INTEGER) AS PET_HALF_CNT
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.national_catalog_product_no IN ('003110000050000-311000005')
OR sd.commodity_name_chinese LIKE '%腹膜平衡试验%'
)
GROUP BY
m.source_person_id_text,
m.source_hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(
CASE 
WHEN COALESCE(pe.pet_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_PET_6M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_07_PET pe
ON s.person_id_text = pe.person_id_text
AND s.hospital_soid_text = pe.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_pet_6m_flag AS PD_PET_6M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_PET_6M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_PET_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034161_1 退出患者腹透治疗月数总和

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034161_1 (退出患者腹透治疗月数总和)
-- 表名：ads_thr_pdt_cycle_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(pd_treatment_months)) molecule_value from ads_thr_pdt_cycle_d a WHERE time_key between @kssj and @jssj AND pd_exit_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034161_1 (退出患者腹透治疗月数总和)
-- 表名：DWS_THR_PDT_CYCLE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_CYCLE_D.PD_TREATMENT_MONTHS)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_CYCLE_D DWS_THR_PDT_CYCLE_D
WHERE DWS_THR_PDT_CYCLE_D.IS_DEL = 0
  AND DWS_THR_PDT_CYCLE_D.PD_EXIT_FLAG in (1)
  AND WNBI_DATE(COALESCE(DWS_THR_PDT_CYCLE_D.PD_EXIT_AT, DWS_THR_PDT_CYCLE_D.LAST_PD_AT, DWS_THR_PDT_CYCLE_D.PD_START_AT)) BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034161_1 (退出患者腹透治疗月数总和)
-- 数据来源：从 DWS 表 DWS_THR_PDT_CYCLE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_CYCLE.PD_TREAT_MONS)) HDW_VALUE
FROM REN_QCTAG_PD_CYCLE REN_QCTAG_PD_CYCLE
  WHERE REN_QCTAG_PD_CYCLE.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_CYCLE.PD_EXIT_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_CYCLE.PD_EXIT_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND WNBI_DATE(COALESCE(REN_QCTAG_PD_CYCLE.PD_EXIT_AT, REN_QCTAG_PD_CYCLE.LAST_PD_AT, REN_QCTAG_PD_CYCLE.PD_START_AT)) BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 REN_QCTAG_PD_CYCLE 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 REN_QCTAG_PD_CYCLE 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034162_1 退出腹透患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034162_1 (退出腹透患者数)
-- 表名：ads_thr_pdt_cycle_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_cycle_d a WHERE time_key between @kssj and @jssj AND pd_exit_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034162_1 (退出腹透患者数)
-- 表名：DWS_THR_PDT_CYCLE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_CYCLE_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_CYCLE_D DWS_THR_PDT_CYCLE_D
WHERE DWS_THR_PDT_CYCLE_D.IS_DEL = 0
  AND DWS_THR_PDT_CYCLE_D.PD_EXIT_FLAG in (1)
  AND WNBI_DATE(COALESCE(DWS_THR_PDT_CYCLE_D.PD_EXIT_AT, DWS_THR_PDT_CYCLE_D.LAST_PD_AT, DWS_THR_PDT_CYCLE_D.PD_START_AT)) BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034162_1 (退出腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_CYCLE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_CYCLE.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_CYCLE REN_QCTAG_PD_CYCLE
  WHERE REN_QCTAG_PD_CYCLE.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_CYCLE.PD_EXIT_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_CYCLE.PD_EXIT_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND WNBI_DATE(COALESCE(REN_QCTAG_PD_CYCLE.PD_EXIT_AT, REN_QCTAG_PD_CYCLE.LAST_PD_AT, REN_QCTAG_PD_CYCLE.PD_START_AT)) BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 REN_QCTAG_PD_CYCLE 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 REN_QCTAG_PD_CYCLE 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034163_1 每3个月完成血常规检验腹透患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034163_1 (每3个月完成血常规检验腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_3_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034163_1 (每3个月完成血常规检验腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_3_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034163_1 (每3个月完成血常规检验腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_BLOOD_3M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_BLOOD_3M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034163_1 (每3个月完成血常规检验腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN it.item_name LIKE '%血常规%' 
OR it.item_name LIKE '%血细胞分析%' 
THEN 1 
ELSE 0 
END AS IS_CBC
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_PD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_cbc = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || CAST(EXTRACT(QUARTER 
FROM i.req_at) AS VARCHAR) 
END) AS INTEGER) AS CBC_QUARTER_CNT
FROM TMP_REN_QCTAG_PD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(
CASE 
WHEN COALESCE(it.cbc_quarter_cnt,
     0) * 100.0 / 4 >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_BLOOD_3M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_blood_3m_flag AS PD_BLOOD_3M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_BLOOD_3M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_BLOOD_3M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034165_1 每6个月完成iPTH检验腹透患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034165_1 (每6个月完成iPTH检验腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_6_ipth_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034165_1 (每6个月完成iPTH检验腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_6_IPTH_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034165_1 (每6个月完成iPTH检验腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_IPTH_6M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_IPTH_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034165_1 (每6个月完成iPTH检验腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN UPPER(it.item_name) LIKE '%IPTH%' 
OR it.item_name LIKE '%甲状旁腺%' 
THEN 1 
ELSE 0 
END AS IS_IPTH
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_PD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_ipth = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS IPTH_HALF_CNT
FROM TMP_REN_QCTAG_PD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(
CASE 
WHEN COALESCE(it.ipth_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_IPTH_6M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_ipth_6m_flag AS PD_IPTH_6M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_IPTH_6M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_IPTH_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034166_1 每6个月完成血清铁蛋白和转铁蛋白饱和度检验腹透患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034166_1 (每6个月完成血清铁蛋白和转铁蛋白饱和度检验腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_6_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034166_1 (每6个月完成血清铁蛋白和转铁蛋白饱和度检验腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_6_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034166_1 (每6个月完成血清铁蛋白和转铁蛋白饱和度检验腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_IRON_6M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_IRON_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034166_1 (每6个月完成血清铁蛋白和转铁蛋白饱和度检验腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN it.item_name LIKE '%铁蛋白%' 
OR UPPER(it.item_name) LIKE '%FERR%'
OR it.item_name LIKE '%转铁蛋白%' 
OR UPPER(it.item_name) LIKE '%TS%' 
THEN 1 
ELSE 0 
END AS IS_IRON
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_PD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_iron = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS IRON_HALF_CNT
FROM TMP_REN_QCTAG_PD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(
CASE 
WHEN COALESCE(it.iron_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_IRON_6M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_iron_6m_flag AS PD_IRON_6M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_IRON_6M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_IRON_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034167_1 每6个月完成血清前白蛋白检验腹透患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034167_1 (每6个月完成血清前白蛋白检验腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_prealb_6m_done_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034167_1 (每6个月完成血清前白蛋白检验腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_PREALB_6M_DONE_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034167_1 (每6个月完成血清前白蛋白检验腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_PREALB_6M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_PREALB_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034167_1 (每6个月完成血清前白蛋白检验腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN it.item_name LIKE '%前白蛋白%' 
THEN 1 
ELSE 0 
END AS IS_PREALB
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_PD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_prealb = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS PREALB_HALF_CNT
FROM TMP_REN_QCTAG_PD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(
CASE 
WHEN COALESCE(it.prealb_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_PREALB_6M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_prealb_6m_flag AS PD_PREALB_6M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_PREALB_6M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_PREALB_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034168_1 每6个月完成CRP检验腹透患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034168_1 (每6个月完成CRP检验腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_6_crp_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034168_1 (每6个月完成CRP检验腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_6_CRP_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034168_1 (每6个月完成CRP检验腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_CRP_6M_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_CRP_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034168_1 (每6个月完成CRP检验腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_03_LIS_ITEM AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    lr.req_at AS REQ_AT,
    CASE 
WHEN UPPER(it.item_name) LIKE '%CRP%' 
OR it.item_name LIKE '%C反应蛋白%' 
THEN 1 
ELSE 0 
END AS IS_CRP
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_PD_REC_05_ITEM_STAT AS (
SELECT
    i.person_id_text AS PERSON_ID_TEXT,
    i.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_crp = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS CRP_HALF_CNT
FROM TMP_REN_QCTAG_PD_REC_03_LIS_ITEM i
GROUP BY
i.person_id_text,
i.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(
CASE 
WHEN COALESCE(it.crp_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_CRP_6M_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_05_ITEM_STAT it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_crp_6m_flag AS PD_CRP_6M_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_CRP_6M_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_CRP_6M_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034169_1 血压控制达标的腹膜透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034169_1 (血压控制达标的腹膜透析患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_bp_control_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034169_1 (血压控制达标的腹膜透析患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_BP_CONTROL_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034169_1 (血压控制达标的腹膜透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_BP_PASS_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_BP_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034169_1 (血压控制达标的腹膜透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_08_QC AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(MAX(q.bp_control_flag) AS VARCHAR(8)) AS BP_FLAG
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.dial_patient_qc q
ON m.source_person_id_text = q.person_id
WHERE
COALESCE(q.is_del,
     0) = 0
GROUP BY
m.source_person_id_text,
m.source_hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    COALESCE(qc.bp_flag,
     '98176') AS PD_BP_PASS_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_08_QC qc
ON s.person_id_text = qc.person_id_text
AND s.hospital_soid_text = qc.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_bp_pass_flag AS PD_BP_PASS_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_BP_PASS_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_BP_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034170_1 血红蛋白≥110g/L的腹膜透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034170_1 (血红蛋白≥110g/L的腹膜透析患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_hgb_control_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034170_1 (血红蛋白≥110g/L的腹膜透析患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_HGB_CONTROL_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034170_1 (血红蛋白≥110g/L的腹膜透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_RA_PASS_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_RA_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034170_1 (血红蛋白≥110g/L的腹膜透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_04_LIS_RESULT AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE
WHEN rr.labtest_index_name LIKE '%血红蛋白%' 
THEN 'HGB'
WHEN rr.labtest_index_name LIKE '%白蛋白%' 
OR UPPER(rr.labtest_index_name) LIKE '%ALB%' 
THEN 'ALB'
WHEN rr.labtest_index_name LIKE '%血钙%' 
OR rr.labtest_index_name LIKE '%血清钙%'
OR rr.labtest_index_name LIKE '%总钙%' 
THEN 'CA'
WHEN rr.labtest_index_name LIKE '%血磷%' 
OR rr.labtest_index_name LIKE '%无机磷%'
OR rr.labtest_index_name LIKE '%血清磷%' 
THEN 'P'
WHEN UPPER(rr.labtest_index_name) LIKE '%PTH%' 
OR rr.labtest_index_name LIKE '%甲状旁腺%' 
THEN 'IPTH'
WHEN rr.labtest_index_name LIKE '%β2微球蛋白%' 
THEN 'B2MG'
WHEN rr.labtest_index_name LIKE '%铁蛋白%' 
THEN 'FERR'
WHEN rr.labtest_index_name LIKE '%转铁蛋白饱和度%' 
THEN 'TSAT'
WHEN rr.labtest_index_name LIKE '%前白蛋白%' 
THEN 'PREALB'
WHEN UPPER(rr.labtest_index_name) LIKE '%CRP%' 
OR rr.labtest_index_name LIKE '%C反应蛋白%' 
THEN 'CRP'
END AS VARCHAR(16)) AS ITEM_CODE,
    CAST(
CASE
WHEN TRIM(rr.labtest_result) ~ '^[+-]?[0-9]+(\.[0-9]+)?$'
THEN 
CASE
WHEN ROUND(CAST(TRIM(rr.labtest_result) AS NUMERIC),
     2)
BETWEEN -9999999.99 
AND 9999999.99
THEN TRIM(rr.labtest_result)
END
END AS NUMERIC(9,
    2)) AS LABTEST_RESULT,
    REPLACE(UPPER(TRIM(rr.labtest_result_unit)),
     '／',
     '/') AS LABTEST_RESULT_UNIT
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_PD_REC_06_RESULT_STAT AS (
SELECT
    r.person_id_text AS PERSON_ID_TEXT,
    r.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(
CASE 
WHEN r.item_code = 'HGB' 
THEN r.labtest_result 
END) AS HGB,
    MAX(
CASE 
WHEN r.item_code = 'HGB' 
THEN r.labtest_result_unit 
END) AS HGB_UNIT
FROM TMP_REN_QCTAG_PD_REC_04_LIS_RESULT r
GROUP BY
r.person_id_text,
r.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(
CASE 
WHEN rs.hgb >= 110 
AND rs.hgb_unit = 'G/L' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_RA_PASS_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_06_RESULT_STAT rs
ON s.person_id_text = rs.person_id_text
AND s.hospital_soid_text = rs.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_ra_pass_flag AS PD_RA_PASS_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_RA_PASS_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_RA_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034171_1 CKD-MBD指标控制达标的腹膜透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034171_1 (CKD-MBD指标控制达标的腹膜透析患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_ckd_mbd_control_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034171_1 (CKD-MBD指标控制达标的腹膜透析患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_CKD_MBD_CONTROL_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034171_1 (CKD-MBD指标控制达标的腹膜透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_CKDMBD_PASS_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_CKDMBD_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034171_1 (CKD-MBD指标控制达标的腹膜透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_04_LIS_RESULT AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE
WHEN rr.labtest_index_name LIKE '%血红蛋白%' 
THEN 'HGB'
WHEN rr.labtest_index_name LIKE '%白蛋白%' 
OR UPPER(rr.labtest_index_name) LIKE '%ALB%' 
THEN 'ALB'
WHEN rr.labtest_index_name LIKE '%血钙%' 
OR rr.labtest_index_name LIKE '%血清钙%'
OR rr.labtest_index_name LIKE '%总钙%' 
THEN 'CA'
WHEN rr.labtest_index_name LIKE '%血磷%' 
OR rr.labtest_index_name LIKE '%无机磷%'
OR rr.labtest_index_name LIKE '%血清磷%' 
THEN 'P'
WHEN UPPER(rr.labtest_index_name) LIKE '%PTH%' 
OR rr.labtest_index_name LIKE '%甲状旁腺%' 
THEN 'IPTH'
WHEN rr.labtest_index_name LIKE '%β2微球蛋白%' 
THEN 'B2MG'
WHEN rr.labtest_index_name LIKE '%铁蛋白%' 
THEN 'FERR'
WHEN rr.labtest_index_name LIKE '%转铁蛋白饱和度%' 
THEN 'TSAT'
WHEN rr.labtest_index_name LIKE '%前白蛋白%' 
THEN 'PREALB'
WHEN UPPER(rr.labtest_index_name) LIKE '%CRP%' 
OR rr.labtest_index_name LIKE '%C反应蛋白%' 
THEN 'CRP'
END AS VARCHAR(16)) AS ITEM_CODE,
    CAST(
CASE
WHEN TRIM(rr.labtest_result) ~ '^[+-]?[0-9]+(\.[0-9]+)?$'
THEN 
CASE
WHEN ROUND(CAST(TRIM(rr.labtest_result) AS NUMERIC),
     2)
BETWEEN -9999999.99 
AND 9999999.99
THEN TRIM(rr.labtest_result)
END
END AS NUMERIC(9,
    2)) AS LABTEST_RESULT,
    REPLACE(UPPER(TRIM(rr.labtest_result_unit)),
     '／',
     '/') AS LABTEST_RESULT_UNIT
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_PD_REC_06_RESULT_STAT AS (
SELECT
    r.person_id_text AS PERSON_ID_TEXT,
    r.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(
CASE 
WHEN r.item_code = 'CA' 
THEN r.labtest_result 
END) AS SERUM_CA,
    MAX(
CASE 
WHEN r.item_code = 'CA' 
THEN r.labtest_result_unit 
END) AS SERUM_CA_UNIT,
    MAX(
CASE 
WHEN r.item_code = 'P' 
THEN r.labtest_result 
END) AS SERUM_P,
    MAX(
CASE 
WHEN r.item_code = 'P' 
THEN r.labtest_result_unit 
END) AS SERUM_P_UNIT,
    MAX(
CASE 
WHEN r.item_code = 'IPTH' 
THEN r.labtest_result 
END) AS INTACT_PTH,
    MAX(
CASE 
WHEN r.item_code = 'IPTH' 
THEN r.labtest_result_unit 
END) AS INTACT_PTH_UNIT
FROM TMP_REN_QCTAG_PD_REC_04_LIS_RESULT r
GROUP BY
r.person_id_text,
r.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(
CASE 
WHEN rs.serum_ca BETWEEN 2.10 
AND 2.50 
AND rs.serum_ca_unit = 'MMOL/L'
AND rs.serum_p BETWEEN 1.13 
AND 1.78 
AND rs.serum_p_unit = 'MMOL/L'
AND rs.intact_pth BETWEEN 2.60 
AND 83.70 
AND rs.intact_pth_unit = 'PMOL/L'
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_CKDMBD_PASS_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_06_RESULT_STAT rs
ON s.person_id_text = rs.person_id_text
AND s.hospital_soid_text = rs.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_ckdmbd_pass_flag AS PD_CKDMBD_PASS_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_CKDMBD_PASS_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_CKDMBD_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034172_1 血清白蛋白≥35g/L的腹膜透析患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034172_1 (血清白蛋白≥35g/L的腹膜透析患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1) AND pd_alb_control_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034172_1 (血清白蛋白≥35g/L的腹膜透析患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.PD_ALB_CONTROL_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034172_1 (血清白蛋白≥35g/L的腹膜透析患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ALB_PASS_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ALB_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034172_1 (血清白蛋白≥35g/L的腹膜透析患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_04_LIS_RESULT AS (
SELECT
    m.source_person_id_text AS PERSON_ID_TEXT,
    m.source_hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(
CASE
WHEN rr.labtest_index_name LIKE '%血红蛋白%' 
THEN 'HGB'
WHEN rr.labtest_index_name LIKE '%白蛋白%' 
OR UPPER(rr.labtest_index_name) LIKE '%ALB%' 
THEN 'ALB'
WHEN rr.labtest_index_name LIKE '%血钙%' 
OR rr.labtest_index_name LIKE '%血清钙%'
OR rr.labtest_index_name LIKE '%总钙%' 
THEN 'CA'
WHEN rr.labtest_index_name LIKE '%血磷%' 
OR rr.labtest_index_name LIKE '%无机磷%'
OR rr.labtest_index_name LIKE '%血清磷%' 
THEN 'P'
WHEN UPPER(rr.labtest_index_name) LIKE '%PTH%' 
OR rr.labtest_index_name LIKE '%甲状旁腺%' 
THEN 'IPTH'
WHEN rr.labtest_index_name LIKE '%β2微球蛋白%' 
THEN 'B2MG'
WHEN rr.labtest_index_name LIKE '%铁蛋白%' 
THEN 'FERR'
WHEN rr.labtest_index_name LIKE '%转铁蛋白饱和度%' 
THEN 'TSAT'
WHEN rr.labtest_index_name LIKE '%前白蛋白%' 
THEN 'PREALB'
WHEN UPPER(rr.labtest_index_name) LIKE '%CRP%' 
OR rr.labtest_index_name LIKE '%C反应蛋白%' 
THEN 'CRP'
END AS VARCHAR(16)) AS ITEM_CODE,
    CAST(
CASE
WHEN TRIM(rr.labtest_result) ~ '^[+-]?[0-9]+(\.[0-9]+)?$'
THEN 
CASE
WHEN ROUND(CAST(TRIM(rr.labtest_result) AS NUMERIC),
     2)
BETWEEN -9999999.99 
AND 9999999.99
THEN TRIM(rr.labtest_result)
END
END AS NUMERIC(9,
    2)) AS LABTEST_RESULT
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
),
TMP_REN_QCTAG_PD_REC_06_RESULT_STAT AS (
SELECT
    r.person_id_text AS PERSON_ID_TEXT,
    r.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(
CASE 
WHEN r.item_code = 'ALB' 
THEN r.labtest_result 
END) AS SERUM_ALB
FROM TMP_REN_QCTAG_PD_REC_04_LIS_RESULT r
GROUP BY
r.person_id_text,
r.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(
CASE 
WHEN rs.serum_alb >= 35 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ALB_PASS_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN TMP_REN_QCTAG_PD_REC_06_RESULT_STAT rs
ON s.person_id_text = rs.person_id_text
AND s.hospital_soid_text = rs.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.pd_alb_pass_flag AS PD_ALB_PASS_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND CASE WHEN TARGET_ROWS.PD_ALB_PASS_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ALB_PASS_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```

## HSI03034158_1 腹透患者数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：ads_thr_pdt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(person_id)) molecule_value from ads_thr_pdt_trt_d a WHERE time_key between @kssj and @jssj AND pd_active_patient_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 表名：DWS_THR_PDT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_THR_PDT_TRT_D.PERSON_ID)) DWS_VALUE
FROM ODR60.DWS_THR_PDT_TRT_D DWS_THR_PDT_TRT_D
WHERE DWS_THR_PDT_TRT_D.IS_DEL = 0
  AND DWS_THR_PDT_TRT_D.PD_ACTIVE_PATIENT_FLAG in (1)
  AND DWS_THR_PDT_TRT_D.DIALYSIS_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从 DWS 表 DWS_THR_PDT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(REN_QCTAG_PD_REC.PERSON_ID)) HDW_VALUE
FROM REN_QCTAG_PD_REC REN_QCTAG_PD_REC
  WHERE REN_QCTAG_PD_REC.IS_DEL = 0
  AND CASE WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN REN_QCTAG_PD_REC.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND REN_QCTAG_PD_REC.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034158_1 (腹透患者数)
-- 数据来源：从旧 DataFactory 子作业 REN_QCTAG_PD_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_REN_QCTAG_PD_REC_MAIN AS (
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
lr.person_id AS source_person_id_text,
lr.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
lr.encounter_id AS source_encounter_id_text,
lr.local_table_created_at
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= 
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
sd.encounter_id AS source_encounter_id,
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS')
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
q.person_id AS source_person_id_text,
q.hospital_soid AS source_hospital_soid_text,
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
q.encounter_id AS source_encounter_id_text,
q.local_table_created_at
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= 
),
TMP_REN_QCTAG_PD_REC_01_VISIT AS (
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
lr.full_name AS full_name,
CAST(r.birth_date AS DATE) AS birth_date,
CAST(r.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
m.source_hospital_soid_text AS hospital_soid_text,
lr.encounter_id AS encounter_id_text,
lr.req_at AS visit_at,
CAST('住院' AS VARCHAR(16)) AS record_type,
lr.encounter_type_code AS encounter_type_code,
lr.req_dept_code AS dept_id,
lr.req_dept_no AS dept_no,
lr.req_dept_name AS dept_name,
ir.full_name AS full_name,
CAST(ir.birth_date AS DATE) AS birth_date,
CAST(ir.gender_code AS VARCHAR) AS gender_code,
m.source_hospital_soid_text AS hospital_area_id,
COALESCE(org.id,
     '1') AS hosp_scope_soid,
hos.id AS hospital_soid,
m.source_table_created_at AS source_table_created_at
FROM TMP_REN_QCTAG_PD_REC_MAIN m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
),
TMP_REN_QCTAG_PD_REC_02B_PERSON AS (
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
),
TMP_REN_QCTAG_PD_REC_02_SEG AS (
SELECT
    v.person_id_text AS PERSON_ID_TEXT,
    v.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    MAX(v.visit_at) AS PD_DIALYSIS_AT,
    CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS PD_ACTIVE_FLAG
FROM TMP_REN_QCTAG_PD_REC_01_VISIT v
GROUP BY
v.person_id_text,
v.hospital_soid_text
),
TMP_REN_QCTAG_PD_REC_99_FINAL AS (
SELECT
    p.person_id_text AS PERSON_ID,
    s.pd_dialysis_at AS PD_DIALYSIS_AT,
    s.pd_active_flag AS PD_ACTIVE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_02_SEG s
INNER JOIN TMP_REN_QCTAG_PD_REC_02B_PERSON p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
),
TARGET_ROWS AS (
SELECT
    f.person_id AS PERSON_ID,
    f.pd_dialysis_at AS PD_DIALYSIS_AT,
    f.pd_active_flag AS PD_ACTIVE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_REN_QCTAG_PD_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.PERSON_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.PD_ACTIVE_FLAG = '98176' THEN 0 ELSE NULL END in (1)
  AND TARGET_ROWS.PD_DIALYSIS_AT BETWEEN @kssj AND @jssj;
```
