# 肝脏移植技术医疗质量控制指标43-skills 四层脚本汇总

- 画布名称：肝脏移植技术医疗质量控制指标43-skills
- screen_id：499360744214693889
- 画布 ID：499360744214693898
- 可生成口径数量（原子/派生）：88
- 四层全部生成指标数量：88
- 生成时间：2026-12-08 00:00:20

## HSI03034017_1 肝癌肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_diag_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.HCC_DIAG_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.HCC_DIAG_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_SURG_RPT_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034019_1 单发肿瘤直径≤5cm的肝癌肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034019_1 (单发肿瘤直径≤5cm的肝癌肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(single_tumor_le_5cm_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034019_1 (单发肿瘤直径≤5cm的肝癌肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.SINGLE_TUMOR_LE_5CM_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034019_1 (单发肿瘤直径≤5cm的肝癌肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.TUM_SINGLE_LE_5CM_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034019_1 (单发肿瘤直径≤5cm的肝癌肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS TUM_SINGLE_LE_5CM_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.TUM_SINGLE_LE_5CM_FLAG AS TUM_SINGLE_LE_5CM_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.TUM_SINGLE_LE_5CM_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034017_1 肝癌肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_diag_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.HCC_DIAG_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.HCC_DIAG_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_SURG_RPT_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034020_1 多发肿瘤数目≤3个且最大直径≤3cm的肝癌肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034020_1 (多发肿瘤数目≤3个且最大直径≤3cm的肝癌肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(multi_tumor_le_3_le_3cm_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034020_1 (多发肿瘤数目≤3个且最大直径≤3cm的肝癌肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.MULTI_TUMOR_LE_3_LE_3CM_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034020_1 (多发肿瘤数目≤3个且最大直径≤3cm的肝癌肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.TUM_MULTI_LE3_LE3CM_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034020_1 (多发肿瘤数目≤3个且最大直径≤3cm的肝癌肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS TUM_MULTI_LE3_LE3CM_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.TUM_MULTI_LE3_LE3CM_FLAG AS TUM_MULTI_LE3_LE3CM_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.TUM_MULTI_LE3_LE3CM_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034017_1 肝癌肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_diag_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.HCC_DIAG_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.HCC_DIAG_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034017_1 (肝癌肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_SURG_RPT_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034021_1 冷缺血时间≤6h的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034021_1 (冷缺血时间≤6h的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(cold_ischemia_le_6h_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034021_1 (冷缺血时间≤6h的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.COLD_ISCHEMIA_LE_6H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034021_1 (冷缺血时间≤6h的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.COLD_ISCH_LE6H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034021_1 (冷缺血时间≤6h的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS COLD_ISCH_LE6H_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.COLD_ISCH_LE6H_FLAG AS COLD_ISCH_LE6H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.COLD_ISCH_LE6H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034022_1 冷缺血时间在6-12h的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034022_1 (冷缺血时间在6-12h的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(cold_ischemia_6_12h_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034022_1 (冷缺血时间在6-12h的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.COLD_ISCHEMIA_6_12H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034022_1 (冷缺血时间在6-12h的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.COLD_ISCH_6TO12H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034022_1 (冷缺血时间在6-12h的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS COLD_ISCH_6TO12H_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.COLD_ISCH_6TO12H_FLAG AS COLD_ISCH_6TO12H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.COLD_ISCH_6TO12H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034023_1 冷缺血时间>12h的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034023_1 (冷缺血时间>12h的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(cold_ischemia_gt_12h_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034023_1 (冷缺血时间>12h的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.COLD_ISCHEMIA_GT_12H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034023_1 (冷缺血时间>12h的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.COLD_ISCH_GT12H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034023_1 (冷缺血时间>12h的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS COLD_ISCH_GT12H_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.COLD_ISCH_GT12H_FLAG AS COLD_ISCH_GT12H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.COLD_ISCH_GT12H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034024_1 无肝期≤60min的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034024_1 (无肝期≤60min的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(anhepatic_le_60min_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034024_1 (无肝期≤60min的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.ANHEPATIC_LE_60MIN_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034024_1 (无肝期≤60min的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.ANHEP_LE60MIN_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034024_1 (无肝期≤60min的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS ANHEP_LE60MIN_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.ANHEP_LE60MIN_FLAG AS ANHEP_LE60MIN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.ANHEP_LE60MIN_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034025_1 无肝期在60-120min的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034025_1 (无肝期在60-120min的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(anhepatic_60_120min_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034025_1 (无肝期在60-120min的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.ANHEPATIC_60_120MIN_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034025_1 (无肝期在60-120min的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.ANHEP_60TO120MIN_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034025_1 (无肝期在60-120min的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS ANHEP_60TO120MIN_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.ANHEP_60TO120MIN_FLAG AS ANHEP_60TO120MIN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.ANHEP_60TO120MIN_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034026_1 无肝期>120min的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034026_1 (无肝期>120min的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(anhepatic_gt_120min_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034026_1 (无肝期>120min的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.ANHEPATIC_GT_120MIN_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034026_1 (无肝期>120min的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.ANHEP_GT120MIN_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034026_1 (无肝期>120min的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS ANHEP_GT120MIN_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.ANHEP_GT120MIN_FLAG AS ANHEP_GT120MIN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.ANHEP_GT120MIN_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034027_1 手术时间≤6h的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034027_1 (手术时间≤6h的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(oper_time_le_6h_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034027_1 (手术时间≤6h的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.OPER_TIME_LE_6H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034027_1 (手术时间≤6h的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.SURG_TIME_LE6H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034027_1 (手术时间≤6h的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MIN(CAST(NULLIF(ar.operstarttime,
     '') AS timestamp)) AS SURG_START_AT,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    CASE 
WHEN m.SURG_START_AT IS NOT NULL 
AND m.SURG_END_AT IS NOT NULL 
AND m.SURG_END_AT <= m.SURG_START_AT + INTERVAL '6 hours' 
THEN '98175' 
ELSE '98176' 
END AS SURG_TIME_LE6H_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.SURG_TIME_LE6H_FLAG AS SURG_TIME_LE6H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.SURG_TIME_LE6H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034028_1 手术时间在6-10h的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034028_1 (手术时间在6-10h的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(oper_time_6_10h_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034028_1 (手术时间在6-10h的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.OPER_TIME_6_10H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034028_1 (手术时间在6-10h的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.SURG_TIME_6TO10H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034028_1 (手术时间在6-10h的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MIN(CAST(NULLIF(ar.operstarttime,
     '') AS timestamp)) AS SURG_START_AT,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    CASE 
WHEN m.SURG_START_AT IS NOT NULL 
AND m.SURG_END_AT IS NOT NULL 
AND m.SURG_END_AT > m.SURG_START_AT + INTERVAL '6 hours' 
AND m.SURG_END_AT <= m.SURG_START_AT + INTERVAL '10 hours' 
THEN '98175' 
ELSE '98176' 
END AS SURG_TIME_6TO10H_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.SURG_TIME_6TO10H_FLAG AS SURG_TIME_6TO10H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.SURG_TIME_6TO10H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034030_1 成人肝脏移植手术术中出血量≥2000ml出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034030_1 (成人肝脏移植手术术中出血量≥2000ml出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(intraop_blood_loss_ge_2000ml_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034030_1 (成人肝脏移植手术术中出血量≥2000ml出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.ADULT_PATIENT_FLAG = 1 AND DWS_INP_LTX_DIS_D.INTRAOP_BLOOD_LOSS_GE_2000ML_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034030_1 (成人肝脏移植手术术中出血量≥2000ml出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.ADULT_PAT_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.INTRAOP_BLD_LOSS_GE2K_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034030_1 (成人肝脏移植手术术中出血量≥2000ml出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    CASE 
WHEN COALESCE(ir.birth_date,
     ie.birth_date) IS NOT NULL 
AND m.SURG_END_AT IS NOT NULL 
AND AGE(m.SURG_END_AT,
     COALESCE(ir.birth_date,
     ie.birth_date)) >= INTERVAL '18 years' 
THEN '98175' 
ELSE '98176' 
END AS ADULT_PAT_FLAG,
    '98176' AS INTRAOP_BLD_LOSS_GE2K_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.ADULT_PAT_FLAG AS ADULT_PAT_FLAG,
    f.INTRAOP_BLD_LOSS_GE2K_FLAG AS INTRAOP_BLD_LOSS_GE2K_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.ADULT_PAT_FLAG = '98175' AND TARGET_ROWS.INTRAOP_BLD_LOSS_GE2K_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034031_1 成人肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034031_1 (成人肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(adult_patient_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034031_1 (成人肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.ADULT_PATIENT_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034031_1 (成人肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.ADULT_PAT_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034031_1 (成人肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    CASE 
WHEN COALESCE(ir.birth_date,
     ie.birth_date) IS NOT NULL 
AND m.SURG_END_AT IS NOT NULL 
AND AGE(m.SURG_END_AT,
     COALESCE(ir.birth_date,
     ie.birth_date)) >= INTERVAL '18 years' 
THEN '98175' 
ELSE '98176' 
END AS ADULT_PAT_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.ADULT_PAT_FLAG AS ADULT_PAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.ADULT_PAT_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034032_1 术后发生EAD的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034032_1 (术后发生EAD的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(post_ead_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034032_1 (术后发生EAD的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.POST_EAD_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034032_1 (术后发生EAD的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.POST_EAD_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034032_1 (术后发生EAD的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS POST_EAD_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.POST_EAD_FLAG AS POST_EAD_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.POST_EAD_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034033_1 术后非计划二次手术的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034033_1 (术后非计划二次手术的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(unplanned_reoperation_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034033_1 (术后非计划二次手术的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.UNPLANNED_REOPERATION_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034033_1 (术后非计划二次手术的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.UNPLAN_REOP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034033_1 (术后非计划二次手术的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS UNPLAN_REOP_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.UNPLAN_REOP_FLAG AS UNPLAN_REOP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.UNPLAN_REOP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034034_1 术后1周内发生血管并发症的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034034_1 (术后1周内发生血管并发症的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(vasc_comp_1w_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034034_1 (术后1周内发生血管并发症的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.VASC_COMP_1W_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034034_1 (术后1周内发生血管并发症的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.VASC_COMP_1W_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034034_1 (术后1周内发生血管并发症的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS VASC_COMP_1W_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.VASC_COMP_1W_FLAG AS VASC_COMP_1W_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.VASC_COMP_1W_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034035_1 术后1月内发生血管并发症的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034035_1 (术后1月内发生血管并发症的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(vasc_comp_1m_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034035_1 (术后1月内发生血管并发症的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.VASC_COMP_1M_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034035_1 (术后1月内发生血管并发症的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.VASC_COMP_1M_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034035_1 (术后1月内发生血管并发症的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS VASC_COMP_1M_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.VASC_COMP_1M_FLAG AS VASC_COMP_1M_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.VASC_COMP_1M_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034036_1 术后3月内发生血管并发症的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034036_1 (术后3月内发生血管并发症的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(vasc_comp_3m_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034036_1 (术后3月内发生血管并发症的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.VASC_COMP_3M_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034036_1 (术后3月内发生血管并发症的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.VASC_COMP_3M_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034036_1 (术后3月内发生血管并发症的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS VASC_COMP_3M_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.VASC_COMP_3M_FLAG AS VASC_COMP_3M_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.VASC_COMP_3M_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034037_1 术后1周内发生超急性/急性排斥反应的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034037_1 (术后1周内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rejection_1w_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034037_1 (术后1周内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.REJECTION_1W_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034037_1 (术后1周内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.REJECT_1W_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034037_1 (术后1周内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS REJECT_1W_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.REJECT_1W_FLAG AS REJECT_1W_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.REJECT_1W_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034038_1 术后1月内发生超急性/急性排斥反应的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034038_1 (术后1月内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rejection_1m_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034038_1 (术后1月内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.REJECTION_1M_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034038_1 (术后1月内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.REJECT_1M_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034038_1 (术后1月内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS REJECT_1M_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.REJECT_1M_FLAG AS REJECT_1M_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.REJECT_1M_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034039_1 术后6月内发生超急性/急性排斥反应的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034039_1 (术后6月内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rejection_6m_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034039_1 (术后6月内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.REJECTION_6M_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034039_1 (术后6月内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.REJECT_6M_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034039_1 (术后6月内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS REJECT_6M_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.REJECT_6M_FLAG AS REJECT_6M_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.REJECT_6M_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034040_1 术后1年内发生超急性/急性排斥反应的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034040_1 (术后1年内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rejection_1y_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034040_1 (术后1年内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.REJECTION_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034040_1 (术后1年内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.REJECT_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034040_1 (术后1年内发生超急性/急性排斥反应的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS REJECT_1Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.REJECT_1Y_FLAG AS REJECT_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.REJECT_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034041_1 术后1月内发生胆道并发症的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034041_1 (术后1月内发生胆道并发症的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(biliary_comp_1m_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034041_1 (术后1月内发生胆道并发症的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.BILIARY_COMP_1M_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034041_1 (术后1月内发生胆道并发症的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.BIL_COMP_1M_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034041_1 (术后1月内发生胆道并发症的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS BIL_COMP_1M_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.BIL_COMP_1M_FLAG AS BIL_COMP_1M_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.BIL_COMP_1M_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034042_1 术后6月内发生胆道并发症的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034042_1 (术后6月内发生胆道并发症的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(biliary_comp_6m_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034042_1 (术后6月内发生胆道并发症的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.BILIARY_COMP_6M_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034042_1 (术后6月内发生胆道并发症的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.BIL_COMP_6M_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034042_1 (术后6月内发生胆道并发症的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS BIL_COMP_6M_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.BIL_COMP_6M_FLAG AS BIL_COMP_6M_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.BIL_COMP_6M_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034043_1 术后1年内发生胆道并发症的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034043_1 (术后1年内发生胆道并发症的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(biliary_comp_1y_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034043_1 (术后1年内发生胆道并发症的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.BILIARY_COMP_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034043_1 (术后1年内发生胆道并发症的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.BIL_COMP_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034043_1 (术后1年内发生胆道并发症的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS BIL_COMP_1Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.BIL_COMP_1Y_FLAG AS BIL_COMP_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.BIL_COMP_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034044_1 术后1周内发生耐药菌感染的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034044_1 (术后1周内发生耐药菌感染的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(mdr_infection_1w_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034044_1 (术后1周内发生耐药菌感染的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.MDR_INFECTION_1W_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034044_1 (术后1周内发生耐药菌感染的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.MDR_INFECT_1W_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034044_1 (术后1周内发生耐药菌感染的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS MDR_INFECT_1W_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.MDR_INFECT_1W_FLAG AS MDR_INFECT_1W_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.MDR_INFECT_1W_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034045_1 术后1月内发生耐药菌感染的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034045_1 (术后1月内发生耐药菌感染的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(mdr_infection_1m_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034045_1 (术后1月内发生耐药菌感染的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.MDR_INFECTION_1M_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034045_1 (术后1月内发生耐药菌感染的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.MDR_INFECT_1M_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034045_1 (术后1月内发生耐药菌感染的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS MDR_INFECT_1M_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.MDR_INFECT_1M_FLAG AS MDR_INFECT_1M_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.MDR_INFECT_1M_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034046_1 术后6月内发生耐药菌感染的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034046_1 (术后6月内发生耐药菌感染的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(mdr_infection_6m_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034046_1 (术后6月内发生耐药菌感染的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.MDR_INFECTION_6M_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034046_1 (术后6月内发生耐药菌感染的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.MDR_INFECT_6M_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034046_1 (术后6月内发生耐药菌感染的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS MDR_INFECT_6M_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.MDR_INFECT_6M_FLAG AS MDR_INFECT_6M_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.MDR_INFECT_6M_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034047_1 术后1年内发生耐药菌感染的肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034047_1 (术后1年内发生耐药菌感染的肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(mdr_infection_1y_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034047_1 (术后1年内发生耐药菌感染的肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.MDR_INFECTION_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034047_1 (术后1年内发生耐药菌感染的肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.MDR_INFECT_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034047_1 (术后1年内发生耐药菌感染的肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    '98176' AS MDR_INFECT_1Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.MDR_INFECT_1Y_FLAG AS MDR_INFECT_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.MDR_INFECT_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034048_1 肝脏移植术后30天内全因死亡人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034048_1 (肝脏移植术后30天内全因死亡人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(death_30d_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034048_1 (肝脏移植术后30天内全因死亡人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_DIS_D.DEATH_30D_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034048_1 (肝脏移植术后30天内全因死亡人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.DEATH_30D_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034048_1 (肝脏移植术后30天内全因死亡人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
AND ie.discharged_from_hospital_at <= m.SURG_END_AT + INTERVAL '30 days' 
THEN '98175' 
ELSE '98176' 
END AS DEATH_30D_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = out_vs.value_id
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.DEATH_30D_FLAG AS DEATH_30D_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.DEATH_30D_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034049_1 术后1年存活良性肝病肝脏移植受者人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034049_1 (术后1年存活良性肝病肝脏移植受者人次)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(benign_survival_1y_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034049_1 (术后1年存活良性肝病肝脏移植受者人次)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_D.BENIGN_LIVER_DISEASE_FLAG = 1 AND DWS_INP_LTX_FUP_D.FUP_WINDOW_1Y_FLAG = 1 AND DWS_INP_LTX_FUP_D.SURVIVAL_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034049_1 (术后1年存活良性肝病肝脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.LIV_BENIGN_DIAG_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.FU_WINDOW_1Y_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.SURVIVAL_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034049_1 (术后1年存活良性肝病肝脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '330 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '395 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_1Y_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc ~ '(良性|肝硬化|肝衰竭|肝豆状核变性|肝血管瘤|肝腺瘤)' 
AND COALESCE(dx.diagnosis_no,
     '') NOT LIKE 'C22%' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS LIV_BENIGN_DIAG_FLAG
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.LIV_BENIGN_DIAG_FLAG,
     '98176') AS LIV_BENIGN_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '1 year' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_1Y_FLAG,
    CASE 
WHEN fu.FOLLOWUP_1Y_AT IS NOT NULL 
AND (
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END IS NULL 
OR 
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END > m.SURG_END_AT + INTERVAL '1 year') 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_1Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = out_vs.value_id
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.LIV_BENIGN_DIAG_FLAG AS LIV_BENIGN_DIAG_FLAG,
    f.FU_WINDOW_1Y_FLAG AS FU_WINDOW_1Y_FLAG,
    f.SURVIVAL_1Y_FLAG AS SURVIVAL_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.LIV_BENIGN_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_1Y_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034050_1 术后1年应随访良性肝病肝脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034050_1 (术后1年应随访良性肝病肝脏移植手术计划人次)
-- 表名：ads_inp_ltx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(benign_fup_sch_1y_cnt) molecule_value from ads_inp_ltx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034050_1 (术后1年应随访良性肝病肝脏移植手术计划人次)
-- 表名：DWS_INP_LTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_SCH_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.BENIGN_LIVER_DISEASE_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.FUP_WINDOW_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_SCH_D DWS_INP_LTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034050_1 (术后1年应随访良性肝病肝脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FU_PLAN.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.LIV_BENIGN_DIAG_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.FU_WIN_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FU_PLAN LTX_QCTAG_FU_PLAN
  WHERE LTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND LTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034050_1 (术后1年应随访良性肝病肝脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FU_PLAN_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc ~ '(良性|肝硬化|肝衰竭|肝豆状核变性|肝血管瘤|肝腺瘤)' 
AND COALESCE(dx.diagnosis_no,
     '') NOT LIKE 'C22%' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS LIV_BENIGN_DIAG_FLAG
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FU_PLAN_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.LIV_BENIGN_DIAG_FLAG,
     '98176') AS LIV_BENIGN_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '1 year' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_1Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.LIV_BENIGN_DIAG_FLAG AS LIV_BENIGN_DIAG_FLAG,
    f.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.LIV_BENIGN_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WIN_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034051_1 术后3年存活良性肝病肝脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034051_1 (术后3年存活良性肝病肝脏移植受者人次)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(benign_survival_3y_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034051_1 (术后3年存活良性肝病肝脏移植受者人次)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_D.BENIGN_LIVER_DISEASE_FLAG = 1 AND DWS_INP_LTX_FUP_D.FUP_WINDOW_3Y_FLAG = 1 AND DWS_INP_LTX_FUP_D.SURVIVAL_3Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034051_1 (术后3年存活良性肝病肝脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.LIV_BENIGN_DIAG_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.FU_WINDOW_3Y_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.SURVIVAL_3Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034051_1 (术后3年存活良性肝病肝脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '3 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '3 years' + INTERVAL '35 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_3Y_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc ~ '(良性|肝硬化|肝衰竭|肝豆状核变性|肝血管瘤|肝腺瘤)' 
AND COALESCE(dx.diagnosis_no,
     '') NOT LIKE 'C22%' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS LIV_BENIGN_DIAG_FLAG
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.LIV_BENIGN_DIAG_FLAG,
     '98176') AS LIV_BENIGN_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '3 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_3Y_FLAG,
    CASE 
WHEN fu.FOLLOWUP_3Y_AT IS NOT NULL 
AND (
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END IS NULL 
OR 
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END > m.SURG_END_AT + INTERVAL '3 years') 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_3Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = out_vs.value_id
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.LIV_BENIGN_DIAG_FLAG AS LIV_BENIGN_DIAG_FLAG,
    f.FU_WINDOW_3Y_FLAG AS FU_WINDOW_3Y_FLAG,
    f.SURVIVAL_3Y_FLAG AS SURVIVAL_3Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.LIV_BENIGN_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_3Y_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_3Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034052_1 术后3年应随访良性肝病肝脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034052_1 (术后3年应随访良性肝病肝脏移植手术计划人次)
-- 表名：ads_inp_ltx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(benign_fup_sch_3y_cnt) molecule_value from ads_inp_ltx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034052_1 (术后3年应随访良性肝病肝脏移植手术计划人次)
-- 表名：DWS_INP_LTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_SCH_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.BENIGN_LIVER_DISEASE_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.FUP_WINDOW_3Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_SCH_D DWS_INP_LTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034052_1 (术后3年应随访良性肝病肝脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FU_PLAN.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.LIV_BENIGN_DIAG_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.FU_WIN_3Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FU_PLAN LTX_QCTAG_FU_PLAN
  WHERE LTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND LTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034052_1 (术后3年应随访良性肝病肝脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FU_PLAN_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc ~ '(良性|肝硬化|肝衰竭|肝豆状核变性|肝血管瘤|肝腺瘤)' 
AND COALESCE(dx.diagnosis_no,
     '') NOT LIKE 'C22%' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS LIV_BENIGN_DIAG_FLAG
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FU_PLAN_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.LIV_BENIGN_DIAG_FLAG,
     '98176') AS LIV_BENIGN_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '3 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_3Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.LIV_BENIGN_DIAG_FLAG AS LIV_BENIGN_DIAG_FLAG,
    f.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.LIV_BENIGN_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WIN_3Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034053_1 术后5年存活良性肝病肝脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034053_1 (术后5年存活良性肝病肝脏移植受者人次)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(benign_survival_5y_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034053_1 (术后5年存活良性肝病肝脏移植受者人次)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_D.BENIGN_LIVER_DISEASE_FLAG = 1 AND DWS_INP_LTX_FUP_D.FUP_WINDOW_5Y_FLAG = 1 AND DWS_INP_LTX_FUP_D.SURVIVAL_5Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034053_1 (术后5年存活良性肝病肝脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.LIV_BENIGN_DIAG_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.FU_WINDOW_5Y_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.SURVIVAL_5Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034053_1 (术后5年存活良性肝病肝脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '5 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '5 years' + INTERVAL '35 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_5Y_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc ~ '(良性|肝硬化|肝衰竭|肝豆状核变性|肝血管瘤|肝腺瘤)' 
AND COALESCE(dx.diagnosis_no,
     '') NOT LIKE 'C22%' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS LIV_BENIGN_DIAG_FLAG
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.LIV_BENIGN_DIAG_FLAG,
     '98176') AS LIV_BENIGN_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '5 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_5Y_FLAG,
    CASE 
WHEN fu.FOLLOWUP_5Y_AT IS NOT NULL 
AND (
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END IS NULL 
OR 
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END > m.SURG_END_AT + INTERVAL '5 years') 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_5Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = out_vs.value_id
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.LIV_BENIGN_DIAG_FLAG AS LIV_BENIGN_DIAG_FLAG,
    f.FU_WINDOW_5Y_FLAG AS FU_WINDOW_5Y_FLAG,
    f.SURVIVAL_5Y_FLAG AS SURVIVAL_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.LIV_BENIGN_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_5Y_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_5Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034054_1 术后5年应随访良性肝病肝脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034054_1 (术后5年应随访良性肝病肝脏移植手术计划人次)
-- 表名：ads_inp_ltx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(benign_fup_sch_5y_cnt) molecule_value from ads_inp_ltx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034054_1 (术后5年应随访良性肝病肝脏移植手术计划人次)
-- 表名：DWS_INP_LTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_SCH_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.BENIGN_LIVER_DISEASE_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.FUP_WINDOW_5Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_SCH_D DWS_INP_LTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034054_1 (术后5年应随访良性肝病肝脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FU_PLAN.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.LIV_BENIGN_DIAG_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.FU_WIN_5Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FU_PLAN LTX_QCTAG_FU_PLAN
  WHERE LTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND LTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034054_1 (术后5年应随访良性肝病肝脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FU_PLAN_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc ~ '(良性|肝硬化|肝衰竭|肝豆状核变性|肝血管瘤|肝腺瘤)' 
AND COALESCE(dx.diagnosis_no,
     '') NOT LIKE 'C22%' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS LIV_BENIGN_DIAG_FLAG
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FU_PLAN_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.LIV_BENIGN_DIAG_FLAG,
     '98176') AS LIV_BENIGN_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '5 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_5Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.LIV_BENIGN_DIAG_FLAG AS LIV_BENIGN_DIAG_FLAG,
    f.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.LIV_BENIGN_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WIN_5Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034055_1 术后1年存活肝癌肝脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034055_1 (术后1年存活肝癌肝脏移植受者人次)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_survival_1y_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034055_1 (术后1年存活肝癌肝脏移植受者人次)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_D.FUP_WINDOW_1Y_FLAG = 1 AND DWS_INP_LTX_FUP_D.SURVIVAL_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034055_1 (术后1年存活肝癌肝脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.FU_WINDOW_1Y_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.SURVIVAL_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034055_1 (术后1年存活肝癌肝脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '330 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '395 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_1Y_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '1 year' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_1Y_FLAG,
    CASE 
WHEN fu.FOLLOWUP_1Y_AT IS NOT NULL 
AND (
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END IS NULL 
OR 
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END > m.SURG_END_AT + INTERVAL '1 year') 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_1Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = out_vs.value_id
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WINDOW_1Y_FLAG AS FU_WINDOW_1Y_FLAG,
    f.SURVIVAL_1Y_FLAG AS SURVIVAL_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_1Y_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034056_1 术后1年应随访肝癌肝脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034056_1 (术后1年应随访肝癌肝脏移植手术计划人次)
-- 表名：ads_inp_ltx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_fup_sch_1y_cnt) molecule_value from ads_inp_ltx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034056_1 (术后1年应随访肝癌肝脏移植手术计划人次)
-- 表名：DWS_INP_LTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_SCH_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.FUP_WINDOW_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_SCH_D DWS_INP_LTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034056_1 (术后1年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FU_PLAN.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.FU_WIN_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FU_PLAN LTX_QCTAG_FU_PLAN
  WHERE LTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND LTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034056_1 (术后1年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FU_PLAN_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FU_PLAN_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '1 year' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_1Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WIN_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034057_1 术后3年存活肝癌肝脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034057_1 (术后3年存活肝癌肝脏移植受者人次)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_survival_3y_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034057_1 (术后3年存活肝癌肝脏移植受者人次)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_D.FUP_WINDOW_3Y_FLAG = 1 AND DWS_INP_LTX_FUP_D.SURVIVAL_3Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034057_1 (术后3年存活肝癌肝脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.FU_WINDOW_3Y_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.SURVIVAL_3Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034057_1 (术后3年存活肝癌肝脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '3 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '3 years' + INTERVAL '35 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_3Y_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '3 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_3Y_FLAG,
    CASE 
WHEN fu.FOLLOWUP_3Y_AT IS NOT NULL 
AND (
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END IS NULL 
OR 
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END > m.SURG_END_AT + INTERVAL '3 years') 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_3Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = out_vs.value_id
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WINDOW_3Y_FLAG AS FU_WINDOW_3Y_FLAG,
    f.SURVIVAL_3Y_FLAG AS SURVIVAL_3Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_3Y_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_3Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034058_1 术后3年应随访肝癌肝脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034058_1 (术后3年应随访肝癌肝脏移植手术计划人次)
-- 表名：ads_inp_ltx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_fup_sch_3y_cnt) molecule_value from ads_inp_ltx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034058_1 (术后3年应随访肝癌肝脏移植手术计划人次)
-- 表名：DWS_INP_LTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_SCH_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.FUP_WINDOW_3Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_SCH_D DWS_INP_LTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034058_1 (术后3年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FU_PLAN.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.FU_WIN_3Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FU_PLAN LTX_QCTAG_FU_PLAN
  WHERE LTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND LTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034058_1 (术后3年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FU_PLAN_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FU_PLAN_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '3 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_3Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WIN_3Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034059_1 术后5年存活肝癌肝脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034059_1 (术后5年存活肝癌肝脏移植受者人次)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_survival_5y_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034059_1 (术后5年存活肝癌肝脏移植受者人次)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_D.FUP_WINDOW_5Y_FLAG = 1 AND DWS_INP_LTX_FUP_D.SURVIVAL_5Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034059_1 (术后5年存活肝癌肝脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.FU_WINDOW_5Y_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.SURVIVAL_5Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034059_1 (术后5年存活肝癌肝脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '5 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '5 years' + INTERVAL '35 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_5Y_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '5 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_5Y_FLAG,
    CASE 
WHEN fu.FOLLOWUP_5Y_AT IS NOT NULL 
AND (
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END IS NULL 
OR 
CASE 
WHEN COALESCE(out_vs.value_desc,
     '') LIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
ELSE CAST(NULLIF('',
     '') AS timestamp) 
END > m.SURG_END_AT + INTERVAL '5 years') 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_5Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN public.value_set out_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = out_vs.value_id
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WINDOW_5Y_FLAG AS FU_WINDOW_5Y_FLAG,
    f.SURVIVAL_5Y_FLAG AS SURVIVAL_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_5Y_FLAG = '98175' AND TARGET_ROWS.SURVIVAL_5Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034060_1 术后5年应随访肝癌肝脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034060_1 (术后5年应随访肝癌肝脏移植手术计划人次)
-- 表名：ads_inp_ltx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_fup_sch_5y_cnt) molecule_value from ads_inp_ltx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034060_1 (术后5年应随访肝癌肝脏移植手术计划人次)
-- 表名：DWS_INP_LTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_SCH_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.FUP_WINDOW_5Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_SCH_D DWS_INP_LTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034060_1 (术后5年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FU_PLAN.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.FU_WIN_5Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FU_PLAN LTX_QCTAG_FU_PLAN
  WHERE LTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND LTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034060_1 (术后5年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FU_PLAN_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FU_PLAN_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '5 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_5Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WIN_5Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034061_1 术后1年无瘤存活肝癌肝脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034061_1 (术后1年无瘤存活肝癌肝脏移植受者人次)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_dfs_1y_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034061_1 (术后1年无瘤存活肝癌肝脏移植受者人次)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_D.FUP_WINDOW_1Y_FLAG = 1 AND DWS_INP_LTX_FUP_D.DFS_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034061_1 (术后1年无瘤存活肝癌肝脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.FU_WINDOW_1Y_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.DFS_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034061_1 (术后1年无瘤存活肝癌肝脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '1 year' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_1Y_FLAG,
    '98176' AS DFS_1Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WINDOW_1Y_FLAG AS FU_WINDOW_1Y_FLAG,
    f.DFS_1Y_FLAG AS DFS_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_1Y_FLAG = '98175' AND TARGET_ROWS.DFS_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034056_1 术后1年应随访肝癌肝脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034056_1 (术后1年应随访肝癌肝脏移植手术计划人次)
-- 表名：ads_inp_ltx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_fup_sch_1y_cnt) molecule_value from ads_inp_ltx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034056_1 (术后1年应随访肝癌肝脏移植手术计划人次)
-- 表名：DWS_INP_LTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_SCH_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.FUP_WINDOW_1Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_SCH_D DWS_INP_LTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034056_1 (术后1年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FU_PLAN.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.FU_WIN_1Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FU_PLAN LTX_QCTAG_FU_PLAN
  WHERE LTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND LTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034056_1 (术后1年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FU_PLAN_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FU_PLAN_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '1 year' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_1Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WIN_1Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034062_1 术后3年无瘤存活肝癌肝脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034062_1 (术后3年无瘤存活肝癌肝脏移植受者人次)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_dfs_3y_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034062_1 (术后3年无瘤存活肝癌肝脏移植受者人次)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_D.FUP_WINDOW_3Y_FLAG = 1 AND DWS_INP_LTX_FUP_D.DFS_3Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034062_1 (术后3年无瘤存活肝癌肝脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.FU_WINDOW_3Y_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.DFS_3Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034062_1 (术后3年无瘤存活肝癌肝脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '3 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_3Y_FLAG,
    '98176' AS DFS_3Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WINDOW_3Y_FLAG AS FU_WINDOW_3Y_FLAG,
    f.DFS_3Y_FLAG AS DFS_3Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_3Y_FLAG = '98175' AND TARGET_ROWS.DFS_3Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034058_1 术后3年应随访肝癌肝脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034058_1 (术后3年应随访肝癌肝脏移植手术计划人次)
-- 表名：ads_inp_ltx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_fup_sch_3y_cnt) molecule_value from ads_inp_ltx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034058_1 (术后3年应随访肝癌肝脏移植手术计划人次)
-- 表名：DWS_INP_LTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_SCH_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.FUP_WINDOW_3Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_SCH_D DWS_INP_LTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034058_1 (术后3年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FU_PLAN.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.FU_WIN_3Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FU_PLAN LTX_QCTAG_FU_PLAN
  WHERE LTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND LTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034058_1 (术后3年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FU_PLAN_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FU_PLAN_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '3 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_3Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WIN_3Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034063_1 术后5年无瘤存活肝癌肝脏移植受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034063_1 (术后5年无瘤存活肝癌肝脏移植受者人次)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_dfs_5y_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034063_1 (术后5年无瘤存活肝癌肝脏移植受者人次)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_D.FUP_WINDOW_5Y_FLAG = 1 AND DWS_INP_LTX_FUP_D.DFS_5Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034063_1 (术后5年无瘤存活肝癌肝脏移植受者人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.FU_WINDOW_5Y_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.DFS_5Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034063_1 (术后5年无瘤存活肝癌肝脏移植受者人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '5 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_5Y_FLAG,
    '98176' AS DFS_5Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WINDOW_5Y_FLAG AS FU_WINDOW_5Y_FLAG,
    f.DFS_5Y_FLAG AS DFS_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WINDOW_5Y_FLAG = '98175' AND TARGET_ROWS.DFS_5Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034060_1 术后5年应随访肝癌肝脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034060_1 (术后5年应随访肝癌肝脏移植手术计划人次)
-- 表名：ads_inp_ltx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hcc_fup_sch_5y_cnt) molecule_value from ads_inp_ltx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034060_1 (术后5年应随访肝癌肝脏移植手术计划人次)
-- 表名：DWS_INP_LTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_SCH_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.HCC_DIAG_FLAG = 1 AND DWS_INP_LTX_FUP_SCH_D.FUP_WINDOW_5Y_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_SCH_D DWS_INP_LTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034060_1 (术后5年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FU_PLAN.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.HCC_DIAG_FLAG = '98175' AND LTX_QCTAG_FU_PLAN.FU_WIN_5Y_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FU_PLAN LTX_QCTAG_FU_PLAN
  WHERE LTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND LTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034060_1 (术后5年应随访肝癌肝脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FU_PLAN_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_02_DIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('C22.0',
     'C22.9') 
OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HCC_DIAG_FLAG
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_SRC = dx.encounter_id
AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
OR dx.encounter_id IS NULL
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FU_PLAN_AT,
    '98175' AS LTX_SURGERY_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG,
     '98176') AS HCC_DIAG_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '5 years' AS date) 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_5Y_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_02_DIAG diag
ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.HCC_DIAG_FLAG AS HCC_DIAG_FLAG,
    f.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.HCC_DIAG_FLAG = '98175' AND TARGET_ROWS.FU_WIN_5Y_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034064_1 肝脏移植手术上报数据完整度得分总和

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034064_1 (肝脏移植手术上报数据完整度得分总和)
-- 表名：ads_qc_ltx_rpt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(data_compl_score_sum) molecule_value from ads_qc_ltx_rpt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034064_1 (肝脏移植手术上报数据完整度得分总和)
-- 表名：DWS_QC_LTX_RPT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_QC_LTX_RPT_D.LTX_SURGERY_FLAG = 1 THEN COALESCE(DWS_QC_LTX_RPT_D.DATA_COMPLETENESS_SCORE, 0) ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_QC_LTX_RPT_D DWS_QC_LTX_RPT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_QC_LTX_RPT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_QC_LTX_RPT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_QC_LTX_RPT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_QC_LTX_RPT_D.IS_DEL = 0
  AND DWS_QC_LTX_RPT_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034064_1 (肝脏移植手术上报数据完整度得分总和)
-- 数据来源：从 DWS 表 DWS_QC_LTX_RPT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN COALESCE(LTX_QCTAG_SURG_RPT.DATA_COMPL_SCORE, 0) ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.UPLOAD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034064_1 (肝脏移植手术上报数据完整度得分总和)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    '98175' AS LTX_SURGERY_FLAG,
    CAST(NULLIF('',
     '') AS TIMESTAMP) AS UPLOAD_AT,
    CAST(NULLIF('',
     '') AS NUMERIC(12,
    2)) AS DATA_COMPL_SCORE,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.UPLOAD_AT AS UPLOAD_AT,
    f.DATA_COMPL_SCORE AS DATA_COMPL_SCORE,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN COALESCE(TARGET_ROWS.DATA_COMPL_SCORE, 0) ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.UPLOAD_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034065_1 72小时内及时报送肝脏移植手术数据例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034065_1 (72小时内及时报送肝脏移植手术数据例数)
-- 表名：ads_qc_ltx_rpt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(report_72h_cnt) molecule_value from ads_qc_ltx_rpt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034065_1 (72小时内及时报送肝脏移植手术数据例数)
-- 表名：DWS_QC_LTX_RPT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_QC_LTX_RPT_D.LTX_SURGERY_FLAG = 1 AND DWS_QC_LTX_RPT_D.REPORT_WITHIN_72H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_QC_LTX_RPT_D DWS_QC_LTX_RPT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_QC_LTX_RPT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_QC_LTX_RPT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_QC_LTX_RPT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_QC_LTX_RPT_D.IS_DEL = 0
  AND DWS_QC_LTX_RPT_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034065_1 (72小时内及时报送肝脏移植手术数据例数)
-- 数据来源：从 DWS 表 DWS_QC_LTX_RPT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_SURG_RPT.RPT_WITHIN_72H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.UPLOAD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034065_1 (72小时内及时报送肝脏移植手术数据例数)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL,
    GREATEST(MAX(op.lake_modified_at),
     MAX(ar.lake_modified_at),
     MAX(ie.lake_modified_at)) AS MODIFIED_AT
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    '98175' AS LTX_SURGERY_FLAG,
    CAST(NULLIF('',
     '') AS TIMESTAMP) AS UPLOAD_AT,
    CASE 
WHEN m.MODIFIED_AT IS NOT NULL 
AND m.SURG_END_AT IS NOT NULL 
AND m.MODIFIED_AT <= m.SURG_END_AT + INTERVAL '72 hours' 
THEN '98175' 
ELSE '98176' 
END AS RPT_WITHIN_72H_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.UPLOAD_AT AS UPLOAD_AT,
    f.RPT_WITHIN_72H_FLAG AS RPT_WITHIN_72H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.RPT_WITHIN_72H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.UPLOAD_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034066_1 肝脏移植病例数据真实性得分总和

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034066_1 (肝脏移植病例数据真实性得分总和)
-- 表名：ads_qc_ltx_rpt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(data_truth_score_sum) molecule_value from ads_qc_ltx_rpt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034066_1 (肝脏移植病例数据真实性得分总和)
-- 表名：DWS_QC_LTX_RPT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_QC_LTX_RPT_D.LTX_SURGERY_FLAG = 1 THEN COALESCE(DWS_QC_LTX_RPT_D.DATA_TRUTH_SCORE, 0) ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_QC_LTX_RPT_D DWS_QC_LTX_RPT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_QC_LTX_RPT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_QC_LTX_RPT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_QC_LTX_RPT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_QC_LTX_RPT_D.IS_DEL = 0
  AND DWS_QC_LTX_RPT_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034066_1 (肝脏移植病例数据真实性得分总和)
-- 数据来源：从 DWS 表 DWS_QC_LTX_RPT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN COALESCE(LTX_QCTAG_SURG_RPT.CASE_AUTH_SCORE, 0) ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.UPLOAD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034066_1 (肝脏移植病例数据真实性得分总和)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    '98175' AS LTX_SURGERY_FLAG,
    CAST(NULLIF('',
     '') AS TIMESTAMP) AS UPLOAD_AT,
    CAST(NULLIF('',
     '') AS NUMERIC(12,
    2)) AS CASE_AUTH_SCORE,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.UPLOAD_AT AS UPLOAD_AT,
    f.CASE_AUTH_SCORE AS CASE_AUTH_SCORE,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN COALESCE(TARGET_ROWS.CASE_AUTH_SCORE, 0) ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.UPLOAD_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034067_1 肝脏移植受者有效随访达成比之和

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034067_1 (肝脏移植受者有效随访达成比之和)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(effective_followup_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034067_1 (肝脏移植受者有效随访达成比之和)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 THEN COALESCE(DWS_INP_LTX_FUP_D.EFFECTIVE_FOLLOWUP_FLAG, 0) ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034067_1 (肝脏移植受者有效随访达成比之和)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' THEN COALESCE(CASE WHEN LTX_QCTAG_FOLLOWUP.EFFECT_FOLLOW_FLAG = '98175' THEN 1 WHEN LTX_QCTAG_FOLLOWUP.EFFECT_FOLLOW_FLAG = '98176' THEN 0 ELSE NULL END, 0) ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034067_1 (肝脏移植受者有效随访达成比之和)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '330 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '395 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_1Y_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '3 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '3 years' + INTERVAL '35 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_3Y_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '5 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '5 years' + INTERVAL '35 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_5Y_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    CASE 
WHEN fu.FOLLOWUP_1Y_AT IS NOT NULL 
OR fu.FOLLOWUP_3Y_AT IS NOT NULL 
OR fu.FOLLOWUP_5Y_AT IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS EFFECT_FOLLOW_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.EFFECT_FOLLOW_FLAG AS EFFECT_FOLLOW_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN COALESCE(CASE WHEN TARGET_ROWS.EFFECT_FOLLOW_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.EFFECT_FOLLOW_FLAG = '98176' THEN 0 ELSE NULL END, 0) ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034068_1 完成有效随访的肝脏移植受者随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034068_1 (完成有效随访的肝脏移植受者随访人次)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(effective_followup_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034068_1 (完成有效随访的肝脏移植受者随访人次)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 THEN COALESCE(DWS_INP_LTX_FUP_D.EFFECTIVE_FOLLOWUP_FLAG, 0) ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034068_1 (完成有效随访的肝脏移植受者随访人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' THEN COALESCE(CASE WHEN LTX_QCTAG_FOLLOWUP.EFFECT_FOLLOW_FLAG = '98175' THEN 1 WHEN LTX_QCTAG_FOLLOWUP.EFFECT_FOLLOW_FLAG = '98176' THEN 0 ELSE NULL END, 0) ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034068_1 (完成有效随访的肝脏移植受者随访人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '330 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '395 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_1Y_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '3 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '3 years' + INTERVAL '35 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_3Y_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '5 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '5 years' + INTERVAL '35 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_5Y_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    CASE 
WHEN fu.FOLLOWUP_1Y_AT IS NOT NULL 
OR fu.FOLLOWUP_3Y_AT IS NOT NULL 
OR fu.FOLLOWUP_5Y_AT IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS EFFECT_FOLLOW_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.EFFECT_FOLLOW_FLAG AS EFFECT_FOLLOW_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN COALESCE(CASE WHEN TARGET_ROWS.EFFECT_FOLLOW_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.EFFECT_FOLLOW_FLAG = '98176' THEN 0 ELSE NULL END, 0) ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034069_1 应完成有效随访的肝脏移植手术计划人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034069_1 (应完成有效随访的肝脏移植手术计划人次)
-- 表名：ads_inp_ltx_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(due_followup_times_sum) molecule_value from ads_inp_ltx_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034069_1 (应完成有效随访的肝脏移植手术计划人次)
-- 表名：DWS_INP_LTX_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_SCH_D.LTX_SURGERY_FLAG = 1 THEN COALESCE(DWS_INP_LTX_FUP_SCH_D.DUE_FOLLOWUP_TIMES, 0) ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_SCH_D DWS_INP_LTX_FUP_SCH_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034069_1 (应完成有效随访的肝脏移植手术计划人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FU_PLAN.LTX_SURGERY_FLAG = '98175' THEN COALESCE(CASE WHEN LTX_QCTAG_FU_PLAN.FOLLOWUP_1Y_AT IS NOT NULL THEN 1 ELSE 0 END
  + CASE WHEN LTX_QCTAG_FU_PLAN.FOLLOWUP_3Y_AT IS NOT NULL THEN 1 ELSE 0 END
  + CASE WHEN LTX_QCTAG_FU_PLAN.FOLLOWUP_5Y_AT IS NOT NULL THEN 1 ELSE 0 END, 0) ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FU_PLAN LTX_QCTAG_FU_PLAN
  WHERE LTX_QCTAG_FU_PLAN.IS_DEL = 0
  AND LTX_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034069_1 (应完成有效随访的肝脏移植手术计划人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FU_PLAN_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '330 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '395 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_1Y_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '3 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '3 years' + INTERVAL '35 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_3Y_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '5 years' - INTERVAL '35 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '5 years' + INTERVAL '35 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_5Y_AT
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FU_PLAN_AT,
    '98175' AS LTX_SURGERY_FLAG,
    fu.FOLLOWUP_1Y_AT AS FOLLOWUP_1Y_AT,
    fu.FOLLOWUP_3Y_AT AS FOLLOWUP_3Y_AT,
    fu.FOLLOWUP_5Y_AT AS FOLLOWUP_5Y_AT,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FU_PLAN_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.FOLLOWUP_1Y_AT AS FOLLOWUP_1Y_AT,
    f.FOLLOWUP_3Y_AT AS FOLLOWUP_3Y_AT,
    f.FOLLOWUP_5Y_AT AS FOLLOWUP_5Y_AT,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN COALESCE(CASE WHEN TARGET_ROWS.FOLLOWUP_1Y_AT IS NOT NULL THEN 1 ELSE 0 END
  + CASE WHEN TARGET_ROWS.FOLLOWUP_3Y_AT IS NOT NULL THEN 1 ELSE 0 END
  + CASE WHEN TARGET_ROWS.FOLLOWUP_5Y_AT IS NOT NULL THEN 1 ELSE 0 END, 0) ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034070_1 肝脏移植手术后失访受者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034070_1 (肝脏移植手术后失访受者人次)
-- 表名：ads_inp_ltx_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(lost_to_followup_cnt) molecule_value from ads_inp_ltx_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034070_1 (肝脏移植手术后失访受者人次)
-- 表名：DWS_INP_LTX_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_FUP_D.LTX_SURGERY_FLAG = 1 AND DWS_INP_LTX_FUP_D.LOST_TO_FOLLOWUP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_FUP_D DWS_INP_LTX_FUP_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_FUP_D.IS_DEL = 0
  AND DWS_INP_LTX_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034070_1 (肝脏移植手术后失访受者人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_FOLLOWUP.LTX_SURGERY_FLAG = '98175' AND LTX_QCTAG_FOLLOWUP.LOST_FOLLOW_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_FOLLOWUP LTX_QCTAG_FOLLOWUP
  WHERE LTX_QCTAG_FOLLOWUP.IS_DEL = 0
  AND LTX_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034070_1 (肝脏移植手术后失访受者人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    MAX(CAST(NULLIF(ar.operendtime,
     '') AS timestamp)) AS SURG_END_AT,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time)) AS FOLLOWUP_AT,
    MIN(
CASE 
WHEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) >= m.SURG_END_AT + INTERVAL '330 days' 
AND COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) <= m.SURG_END_AT + INTERVAL '395 days' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.handle_time) 
END) AS FOLLOWUP_1Y_AT
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
LEFT JOIN ods_win60.inpatient_record ir
ON m.ENCOUNTER_ID_SRC = ir.encounter_id
AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
GROUP BY
m.ENCOUNTER_ID
),
TMP_LTX_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    fu.FOLLOWUP_AT AS FOLLOWUP_AT,
    '98175' AS LTX_SURGERY_FLAG,
    CASE 
WHEN CURRENT_DATE >= CAST(m.SURG_END_AT + INTERVAL '1 year' AS date) 
AND fu.FOLLOWUP_1Y_AT IS NULL 
THEN '98175' 
ELSE '98176' 
END AS LOST_FOLLOW_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN TMP_LTX_QCTAG_FOLLOWUP_04_FOLLOWUP fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.LOST_FOLLOW_FLAG AS LOST_FOLLOW_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' AND TARGET_ROWS.LOST_FOLLOW_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034018_1 肝脏移植手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：ads_inp_ltx_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ltx_dis_cnt) molecule_value from ads_inp_ltx_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 表名：DWS_INP_LTX_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_LTX_DIS_D.LTX_SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_LTX_DIS_D DWS_INP_LTX_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_LTX_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_LTX_DIS_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_LTX_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_LTX_DIS_D.IS_DEL = 0
  AND DWS_INP_LTX_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_LTX_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN LTX_QCTAG_SURG_RPT.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM LTX_QCTAG_SURG_RPT LTX_QCTAG_SURG_RPT
  WHERE LTX_QCTAG_SURG_RPT.IS_DEL = 0
  AND LTX_QCTAG_SURG_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034018_1 (肝脏移植手术出院人次)
-- 数据来源：从旧 DataFactory 子作业 LTX_QCTAG_SURG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_LTX_QCTAG_SURG_RPT_MAIN AS (
SELECT
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(MAX(op.lake_del_flag),
     MAX(ar.lake_del_flag),
     0) AS smallint) AS IS_DEL
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
ON ie.encounter_id = ir_main.encounter_id
AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
ON vr_main.biz_code = pp_main.plan_patient_code
WHERE COALESCE(op.lake_del_flag,
     0) = 0
AND (
COALESCE(op.designedoptcode,
     '') LIKE '50.59%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝脏移植%'
OR COALESCE(ar.realopername,
     op.designedoptname,
     op.optbody,
     ar.summarycontent,
     '') LIKE '%肝%移植%'
)
GROUP BY
ie.encounter_id,
ie.hospital_soid,
hos.id,
org.id
),
TMP_LTX_QCTAG_SURG_RPT_99_FINAL AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    '98175' AS LTX_SURGERY_FLAG,
    m.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.LTX_SURGERY_FLAG AS LTX_SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_LTX_QCTAG_SURG_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LTX_SURGERY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```
