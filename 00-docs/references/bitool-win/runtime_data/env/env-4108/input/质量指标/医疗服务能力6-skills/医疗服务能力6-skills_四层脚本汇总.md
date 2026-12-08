# 医疗服务能力6-skills 四层脚本汇总

- 画布名称：医疗服务能力6-skills
- screen_id：500492266233726977
- 画布 ID：500492266233726987
- 可生成口径数量（原子/派生）：9
- 四层全部生成指标数量：1
- 生成时间：2026-12-08 00:00:19

## HSI03034660_1 收治病种数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034660_1 (收治病种数)
-- 表名：ads_inp_dx_type_detail_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(icd10_4digit_code)) molecule_value from ads_inp_dx_type_detail_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034660_1 (收治病种数)
-- 表名：DWS_INP_DX_TYPE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_DX_TYPE_D.ICD10_4DIGIT_CODE)) DWS_VALUE
FROM ODR60.DWS_INP_DX_TYPE_D DWS_INP_DX_TYPE_D
  WHERE DWS_INP_DX_TYPE_D.SNAPSHOT_DATE BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034660_1 (收治病种数)
-- 数据来源：从 DWS 表 DWS_INP_DX_TYPE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(INP_QCTAG_DX_TYPE_REC.DX_4DIGIT_NO)) HDW_VALUE
FROM INP_QCTAG_DX_TYPE_REC INP_QCTAG_DX_TYPE_REC
  WHERE INP_QCTAG_DX_TYPE_REC.REC_DATE BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034660_1 (收治病种数)
-- 数据来源：从旧 DataFactory 子作业 INP_QCTAG_DX_TYPE_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_INP_QCTAG_DX_TYPE_REC_00_CHANGED AS (
SELECT DISTINCT
    ie.encounter_id AS ENCOUNTER_ID,
    ie.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main m
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = m.mahp_dmts_id
AND d.hospital_soid = m.hospital_soid




),
TMP_INP_QCTAG_DX_TYPE_REC_00_KEY AS (
SELECT DISTINCT
    d.mahp_dmts_icd_diagnosis_id AS SOURCE_DIAGNOSIS_ID,
    m.mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM TMP_INP_QCTAG_DX_TYPE_REC_00_CHANGED c
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = c.encounter_id
AND ie.hospital_soid = c.hospital_soid
INNER JOIN ods_win60.mahp_dmts_main m
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = m.mahp_dmts_id
AND d.hospital_soid = m.hospital_soid
),
TMP_INP_QCTAG_DX_TYPE_REC_MAIN AS (
SELECT DISTINCT
    k.source_diagnosis_id AS SOURCE_DIAGNOSIS_ID,
    k.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    k.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    k.source_hospital_soid AS SOURCE_HOSPITAL_SOID
FROM TMP_INP_QCTAG_DX_TYPE_REC_00_KEY k
),
TMP_INP_QCTAG_DX_TYPE_REC_01_HOME_CANDIDATE AS (
SELECT DISTINCT
    m.mahp_dmts_id AS MAHP_DMTS_ID,
    m.encounter_id AS ENCOUNTER_ID,
    m.hospital_soid AS HOSPITAL_SOID,
    COALESCE(m.discharged_at,
     m.discharged_date) AS REC_DATE,
    m.modified_at AS HOME_MODIFIED_AT
FROM TMP_INP_QCTAG_DX_TYPE_REC_MAIN k
INNER JOIN ods_win60.mahp_dmts_main m
ON m.encounter_id = k.source_encounter_id
AND m.hospital_soid = k.source_hospital_soid
WHERE
m.is_del = 0
AND m.hospital_soid IS NOT NULL
AND m.encounter_id IS NOT NULL
),
TMP_INP_QCTAG_DX_TYPE_REC_02_HOME_RANK AS (
SELECT
    h.mahp_dmts_id AS MAHP_DMTS_ID,
    h.encounter_id AS ENCOUNTER_ID,
    h.hospital_soid AS HOSPITAL_SOID,
    h.rec_date AS REC_DATE,
    ROW_NUMBER() OVER (
PARTITION BY h.hospital_soid,
     h.encounter_id
ORDER BY h.home_modified_at DESC NULLS LAST,
     h.mahp_dmts_id DESC
) AS HOME_RN
FROM TMP_INP_QCTAG_DX_TYPE_REC_01_HOME_CANDIDATE h
),
TMP_INP_QCTAG_DX_TYPE_REC_03_HOME AS (
SELECT
    r.mahp_dmts_id AS MAHP_DMTS_ID,
    r.encounter_id AS ENCOUNTER_ID,
    r.hospital_soid AS HOSPITAL_SOID,
    r.rec_date AS REC_DATE
FROM TMP_INP_QCTAG_DX_TYPE_REC_02_HOME_RANK r
WHERE
r.home_rn = 1
),
TMP_INP_QCTAG_DX_TYPE_REC_04_DX AS (
SELECT
    h.rec_date AS REC_DATE,
    CASE
WHEN REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[.]',
     '',
     'g') ~ '^[A-Z][0-9]{3}'
THEN LEFT(REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[.]',
     '',
     'g'),
     4)
ELSE NULL
END AS DX_4DIGIT_NO
FROM TMP_INP_QCTAG_DX_TYPE_REC_MAIN k
INNER JOIN TMP_INP_QCTAG_DX_TYPE_REC_03_HOME h
ON h.mahp_dmts_id = k.source_mahp_dmts_id
AND h.encounter_id = k.source_encounter_id
AND h.hospital_soid = k.source_hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_icd_diagnosis_id = k.source_diagnosis_id
AND d.mahp_dmts_id = k.source_mahp_dmts_id
AND d.hospital_soid = k.source_hospital_soid
WHERE
d.is_del = 0
AND CAST(d.diagnosis_type_code AS VARCHAR) = '957005'
),
TMP_INP_QCTAG_DX_TYPE_REC_99_FINAL AS (
SELECT
    x.REC_DATE AS REC_DATE,
    x.DX_4DIGIT_NO AS DX_4DIGIT_NO
FROM TMP_INP_QCTAG_DX_TYPE_REC_04_DX x
),
TARGET_ROWS AS (
SELECT
    f.REC_DATE AS REC_DATE,
    f.DX_4DIGIT_NO AS DX_4DIGIT_NO
FROM TMP_INP_QCTAG_DX_TYPE_REC_99_FINAL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.DX_4DIGIT_NO)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.REC_DATE BETWEEN @kssj AND @jssj;
```

## HSI03034661_1 住院术种数量

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034661_1 (住院术种数量)
-- 表名：ads_surg_type_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(surgery_type_code)) molecule_value from ads_surg_type_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034661_1 (住院术种数量)
-- 表名：DWS_OPER_SURG_TYPE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_OPER_SURG_TYPE_D.SURGERY_TYPE_CODE)) DWS_VALUE
FROM ODR60.DWS_OPER_SURG_TYPE_D DWS_OPER_SURG_TYPE_D
  WHERE DWS_OPER_SURG_TYPE_D.SNAPSHOT_DATE BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段SNAPSHOT_DATE给的是CURRENT_DATE-1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034662_1 DRG组数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034662_1 (DRG组数)
-- 表名：ads_drgs_dict_type_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(drgs_type_no)) molecule_value from ads_drgs_dict_type_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034662_1 (DRG组数)
-- 表名：DWS_DRGS_MAIN_TYPE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_DRGS_MAIN_TYPE_D.DRGS_TYPE_NO)) DWS_VALUE
FROM DWS_DRGS_MAIN_TYPE_D DWS_DRGS_MAIN_TYPE_D LEFT JOIN DIM_DRGS_DICT_TYPE DIM_DRGS_DICT_TYPE  ON DWS_DRGS_MAIN_TYPE_D.DRGS_TYPE_NO=DIM_DRGS_DICT_TYPE.DRGS_TYPE_NO AND DWS_DRGS_MAIN_TYPE_D.HOSPITAL_SOID=DIM_DRGS_DICT_TYPE.HOSPITAL_NO
WHERE DWS_DRGS_MAIN_TYPE_D.IS_DEL = 0
  AND DWS_DRGS_MAIN_TYPE_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034662_1 (DRG组数)
-- 数据来源：从 DWS 表 DWS_DRGS_MAIN_TYPE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(DRGS_MAIN_TYPE.DRGS_TYPE_NO)) HDW_VALUE
FROM DRGS_MAIN_TYPE DRGS_MAIN_TYPE
LEFT JOIN MAHP_PATIENT MAHP_PATIENT ON MAHP_PATIENT.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_PATIENT.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
LEFT JOIN MAHP_MAIN MAHP_MAIN ON MAHP_MAIN.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_MAIN.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
LEFT JOIN MAHP_COST MAHP_COST ON MAHP_COST.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_COST.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
  WHERE DRGS_MAIN_TYPE.IS_DEL = 0
  AND MAHP_MAIN.DISCHARGED_DATE BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 DRGS_MAIN_TYPE 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 DRGS_MAIN_TYPE 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034663_1 DRG病例权重之和

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034663_1 (DRG病例权重之和)
-- 表名：ads_drgs_busi_ana_d
-- 生成方式：使用 sql_middle 原始口径

select sum(weight) molecule_value from ads_drgs_busi_ana_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034663_1 (DRG病例权重之和)
-- 表名：DWS_DRGS_MAIN_TYPE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT sum(CASE WHEN NULLIF(TRIM(DWS_DRGS_MAIN_TYPE_D.WEIGHT), '') ~ '^-?[0-9]+(\.[0-9]+)?$'
      THEN TRIM(DWS_DRGS_MAIN_TYPE_D.WEIGHT)::NUMERIC
      ELSE NULL END) DWS_VALUE
FROM DWS_DRGS_MAIN_TYPE_D DWS_DRGS_MAIN_TYPE_D LEFT JOIN DWS_MAHP_MAIN_D DWS_MAHP_MAIN_D  ON DWS_DRGS_MAIN_TYPE_D.MAHP_ID = DWS_MAHP_MAIN_D.MAHP_ID
AND CAST(DWS_DRGS_MAIN_TYPE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_MAHP_MAIN_D.HOSP_SCOPE_SOID AS varchar)
AND DWS_MAHP_MAIN_D.IS_DEL = 0
AND DWS_MAHP_MAIN_D.MAHP_STATUS_NO = '6' 
LEFT JOIN DIM_DRGS_DICT_TYPE DIM_DRGS_DICT_TYPE  ON DWS_DRGS_MAIN_TYPE_D.DRGS_TYPE_KEY = DIM_DRGS_DICT_TYPE.DRGS_TYPE_KEY
WHERE DWS_DRGS_MAIN_TYPE_D.STATISTIC_FLAG IN (1)
  AND DWS_DRGS_MAIN_TYPE_D.ADMITTED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034663_1 (DRG病例权重之和)
-- 数据来源：从 DWS 表 DWS_DRGS_MAIN_TYPE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT sum(CASE WHEN NULLIF(TRIM(DRGS_MAIN_TYPE.WEIGHT), '') ~ '^-?[0-9]+(\.[0-9]+)?$'
      THEN TRIM(DRGS_MAIN_TYPE.WEIGHT)::NUMERIC
      ELSE NULL END) HDW_VALUE
FROM DRGS_MAIN_TYPE DRGS_MAIN_TYPE
LEFT JOIN MAHP_PATIENT MAHP_PATIENT ON MAHP_PATIENT.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_PATIENT.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
LEFT JOIN MAHP_MAIN MAHP_MAIN ON MAHP_MAIN.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_MAIN.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
LEFT JOIN MAHP_COST MAHP_COST ON MAHP_COST.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_COST.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
  WHERE 1 IN (1)
  AND MAHP_MAIN.ADMITTED_DATE BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 DRGS_MAIN_TYPE 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 DRGS_MAIN_TYPE 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034664_1 DRG入组出院病例数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034664_1 (DRG入组出院病例数)
-- 表名：ads_drgs_busi_ana_d
-- 生成方式：使用 sql_middle 原始口径

select sum(drg_enrolled_qty) molecule_value from ads_drgs_busi_ana_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034664_1 (DRG入组出院病例数)
-- 表名：DWS_DRGS_MAIN_TYPE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(COALESCE(DWS_METRIC_ROW.DWS_METRIC_VALUE, 0)) DWS_VALUE
FROM (
SELECT COUNT(1) DWS_METRIC_VALUE
FROM DWS_DRGS_MAIN_TYPE_D DWS_DRGS_MAIN_TYPE_D LEFT JOIN DWS_MAHP_MAIN_D DWS_MAHP_MAIN_D  ON DWS_DRGS_MAIN_TYPE_D.MAHP_ID = DWS_MAHP_MAIN_D.MAHP_ID
AND CAST(DWS_DRGS_MAIN_TYPE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_MAHP_MAIN_D.HOSP_SCOPE_SOID AS varchar)
AND DWS_MAHP_MAIN_D.IS_DEL = 0
AND DWS_MAHP_MAIN_D.MAHP_STATUS_NO = '6' 
LEFT JOIN DIM_DRGS_DICT_TYPE DIM_DRGS_DICT_TYPE  ON DWS_DRGS_MAIN_TYPE_D.DRGS_TYPE_KEY = DIM_DRGS_DICT_TYPE.DRGS_TYPE_KEY
WHERE DWS_DRGS_MAIN_TYPE_D.STATISTIC_FLAG IN (1)
  AND DWS_DRGS_MAIN_TYPE_D.ADMITTED_AT BETWEEN @kssj AND @jssj
GROUP BY DWS_DRGS_MAIN_TYPE_D.TRAINING_INJURY_FLAG
,DWS_DRGS_MAIN_TYPE_D.TRAINING_INJURY_DRG_RW
,DWS_DRGS_MAIN_TYPE_D.GENDER_KEY
,DWS_DRGS_MAIN_TYPE_D.DISCHARGED_WAY_KEY
,DWS_DRGS_MAIN_TYPE_D.DRGS_TYPE_KEY
,WNBI_DATE(DWS_DRGS_MAIN_TYPE_D.ADMITTED_AT)
,DWS_DRGS_MAIN_TYPE_D.HOSPITAL_SOID
,DWS_DRGS_MAIN_TYPE_D.ADMITTED_DEPT_KEY
,DWS_DRGS_MAIN_TYPE_D.ADMITTED_WARD_KEY
,DWS_DRGS_MAIN_TYPE_D.HOSPITAL_KEY
,DWS_DRGS_MAIN_TYPE_D.HOSPITAL_NO
,COALESCE(DIM_DRGS_DICT_TYPE.INP_STD_COST,0)
,DWS_DRGS_MAIN_TYPE_D.MED_INSTI_NO
,DWS_DRGS_MAIN_TYPE_D.RISK_ASSESS_LEVEL_KEY
,CASE WHEN NULLIF(TRIM(DWS_DRGS_MAIN_TYPE_D.WEIGHT), '') ~ '^-?[0-9]+(\.[0-9]+)?$'
      THEN TRIM(DWS_DRGS_MAIN_TYPE_D.WEIGHT)::NUMERIC
      ELSE NULL END
,COALESCE(DIM_DRGS_DICT_TYPE.INP_STD_DAY_COUNT,0)) DWS_METRIC_ROW;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034664_1 (DRG入组出院病例数)
-- 数据来源：从 DWS 表 DWS_DRGS_MAIN_TYPE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(1) HDW_VALUE
FROM DRGS_MAIN_TYPE DRGS_MAIN_TYPE
LEFT JOIN MAHP_MAIN MAHP_MAIN ON MAHP_MAIN.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_MAIN.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
  WHERE 1 IN (1)
  AND MAHP_MAIN.ADMITTED_DATE BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 DRGS_MAIN_TYPE 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 DRGS_MAIN_TYPE 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034665_1 DRG入组病例出院占床日

- 是否补录类：
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034665_1 (DRG入组病例出院占床日)
-- 表名：ads_drgs_busi_ana_d
-- 生成方式：使用 sql_middle 原始口径

select sum(actual_inp_total_days) molecule_value from ads_drgs_busi_ana_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034665_1 (DRG入组病例出院占床日)
-- 表名：DWS_DRGS_MAIN_TYPE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(DWS_DRGS_MAIN_TYPE_D.INP_DAY_COUNT) DWS_VALUE
FROM DWS_DRGS_MAIN_TYPE_D DWS_DRGS_MAIN_TYPE_D LEFT JOIN DWS_MAHP_MAIN_D DWS_MAHP_MAIN_D  ON DWS_DRGS_MAIN_TYPE_D.MAHP_ID = DWS_MAHP_MAIN_D.MAHP_ID
AND CAST(DWS_DRGS_MAIN_TYPE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_MAHP_MAIN_D.HOSP_SCOPE_SOID AS varchar)
AND DWS_MAHP_MAIN_D.IS_DEL = 0
AND DWS_MAHP_MAIN_D.MAHP_STATUS_NO = '6' 
LEFT JOIN DIM_DRGS_DICT_TYPE DIM_DRGS_DICT_TYPE  ON DWS_DRGS_MAIN_TYPE_D.DRGS_TYPE_KEY = DIM_DRGS_DICT_TYPE.DRGS_TYPE_KEY
WHERE DWS_DRGS_MAIN_TYPE_D.STATISTIC_FLAG IN (1)
  AND DWS_DRGS_MAIN_TYPE_D.ADMITTED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034665_1 (DRG入组病例出院占床日)
-- 数据来源：从 DWS 表 DWS_DRGS_MAIN_TYPE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(DRGS_MAIN_TYPE.INP_DAY_COUNT) HDW_VALUE
FROM DRGS_MAIN_TYPE DRGS_MAIN_TYPE
LEFT JOIN MAHP_PATIENT MAHP_PATIENT ON MAHP_PATIENT.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_PATIENT.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
LEFT JOIN MAHP_MAIN MAHP_MAIN ON MAHP_MAIN.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_MAIN.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
LEFT JOIN MAHP_COST MAHP_COST ON MAHP_COST.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_COST.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
  WHERE 1 IN (1)
  AND MAHP_MAIN.ADMITTED_DATE BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 DRGS_MAIN_TYPE 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 DRGS_MAIN_TYPE 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034666_1 DRG入组病例标杆住院总日数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034666_1 (DRG入组病例标杆住院总日数)
-- 表名：ads_drgs_busi_ana_d
-- 生成方式：使用 sql_middle 原始口径

select sum(std_inp_total_days) molecule_value from ads_drgs_busi_ana_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034666_1 (DRG入组病例标杆住院总日数)
-- 表名：DWS_DRGS_MAIN_TYPE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT sum(DIM_DRGS_DICT_TYPE.INP_STD_DAY_COUNT) DWS_VALUE
FROM DWS_DRGS_MAIN_TYPE_D DWS_DRGS_MAIN_TYPE_D LEFT JOIN DWS_MAHP_MAIN_D DWS_MAHP_MAIN_D  ON DWS_DRGS_MAIN_TYPE_D.MAHP_ID = DWS_MAHP_MAIN_D.MAHP_ID
AND CAST(DWS_DRGS_MAIN_TYPE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_MAHP_MAIN_D.HOSP_SCOPE_SOID AS varchar)
AND DWS_MAHP_MAIN_D.IS_DEL = 0
AND DWS_MAHP_MAIN_D.MAHP_STATUS_NO = '6' 
LEFT JOIN DIM_DRGS_DICT_TYPE DIM_DRGS_DICT_TYPE  ON DWS_DRGS_MAIN_TYPE_D.DRGS_TYPE_KEY = DIM_DRGS_DICT_TYPE.DRGS_TYPE_KEY
WHERE DWS_DRGS_MAIN_TYPE_D.STATISTIC_FLAG IN (1)
  AND DWS_DRGS_MAIN_TYPE_D.ADMITTED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034666_1 (DRG入组病例标杆住院总日数)
-- 数据来源：从 DWS 表 DWS_DRGS_MAIN_TYPE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT sum(DIM_DRGS_DICT_TYPE.INP_STD_DAY_COUNT) HDW_VALUE
FROM (
SELECT
    DRGS_MAIN_TYPE.DRGS_TYPE_NO AS DRGS_TYPE_NO,
    DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    MAHP_MAIN.ADMITTED_DATE AS ADMITTED_AT
FROM DRGS_MAIN_TYPE DRGS_MAIN_TYPE
LEFT JOIN MAHP_MAIN MAHP_MAIN ON MAHP_MAIN.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_MAIN.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
) TEMP_DWS_DRGS_MAIN_TYPE_D_01
LEFT JOIN (
SELECT
    DRGS_DICT_TYPE.DRGS_TYPE_NO AS DRGS_TYPE_NO,
    DRGS_DICT_TYPE.INP_STD_DAY_COUNT AS INP_STD_DAY_COUNT,
    DRGS_DICT_TYPE.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID
FROM DRGS_DICT_TYPE DRGS_DICT_TYPE
LEFT JOIN V_BADM V_BADM ON V_BADM.DICT_TABLE_NAME = 'DRGS_DICT_TYPE' AND V_BADM.IS_DEL = '0' AND V_BADM.SRC_ID = DRGS_DICT_TYPE.DRGS_DICT_TYPE_ID AND V_BADM.SRC_SYS_NAME = DRGS_DICT_TYPE.SYS_SOID AND V_BADM.SRC_ORG_CODE = DRGS_DICT_TYPE.HOSP_SCOPE_SOID
WHERE DRGS_DICT_TYPE.SYS_SOID<>'ALL'
) DIM_DRGS_DICT_TYPE ON DIM_DRGS_DICT_TYPE.DRGS_TYPE_NO = TEMP_DWS_DRGS_MAIN_TYPE_D_01.DRGS_TYPE_NO
      AND CAST(DIM_DRGS_DICT_TYPE.HOSP_SCOPE_SOID AS varchar) = CAST(TEMP_DWS_DRGS_MAIN_TYPE_D_01.HOSP_SCOPE_SOID AS varchar)
  WHERE 1 IN (1)
  AND TEMP_DWS_DRGS_MAIN_TYPE_D_01.ADMITTED_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 DRGS_MAIN_TYPE 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 DRGS_MAIN_TYPE 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034667_1 DRG入组病例出院结算金额

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034667_1 (DRG入组病例出院结算金额)
-- 表名：ads_drgs_busi_ana_d
-- 生成方式：使用 sql_middle 原始口径

select sum(actual_total_fee) molecule_value from ads_drgs_busi_ana_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034667_1 (DRG入组病例出院结算金额)
-- 表名：DWS_DRGS_MAIN_TYPE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(DWS_DRGS_MAIN_TYPE_D.INP_TOTAL_COST) DWS_VALUE
FROM DWS_DRGS_MAIN_TYPE_D DWS_DRGS_MAIN_TYPE_D LEFT JOIN DWS_MAHP_MAIN_D DWS_MAHP_MAIN_D  ON DWS_DRGS_MAIN_TYPE_D.MAHP_ID = DWS_MAHP_MAIN_D.MAHP_ID
AND CAST(DWS_DRGS_MAIN_TYPE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_MAHP_MAIN_D.HOSP_SCOPE_SOID AS varchar)
AND DWS_MAHP_MAIN_D.IS_DEL = 0
AND DWS_MAHP_MAIN_D.MAHP_STATUS_NO = '6' 
LEFT JOIN DIM_DRGS_DICT_TYPE DIM_DRGS_DICT_TYPE  ON DWS_DRGS_MAIN_TYPE_D.DRGS_TYPE_KEY = DIM_DRGS_DICT_TYPE.DRGS_TYPE_KEY
WHERE DWS_DRGS_MAIN_TYPE_D.STATISTIC_FLAG IN (1)
  AND DWS_DRGS_MAIN_TYPE_D.ADMITTED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034667_1 (DRG入组病例出院结算金额)
-- 数据来源：从 DWS 表 DWS_DRGS_MAIN_TYPE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(DRGS_MAIN_TYPE.INP_TOTAL_COST) HDW_VALUE
FROM DRGS_MAIN_TYPE DRGS_MAIN_TYPE
LEFT JOIN MAHP_PATIENT MAHP_PATIENT ON MAHP_PATIENT.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_PATIENT.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
LEFT JOIN MAHP_MAIN MAHP_MAIN ON MAHP_MAIN.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_MAIN.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
LEFT JOIN MAHP_COST MAHP_COST ON MAHP_COST.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_COST.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
  WHERE 1 IN (1)
  AND MAHP_MAIN.ADMITTED_DATE BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 DRGS_MAIN_TYPE 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 DRGS_MAIN_TYPE 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034668_1 DRG入组病例标杆总费用

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034668_1 (DRG入组病例标杆总费用)
-- 表名：ads_drgs_busi_ana_d
-- 生成方式：使用 sql_middle 原始口径

select sum(std_total_fee) molecule_value from ads_drgs_busi_ana_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034668_1 (DRG入组病例标杆总费用)
-- 表名：DWS_DRGS_MAIN_TYPE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT sum(DIM_DRGS_DICT_TYPE.INP_STD_COST) DWS_VALUE
FROM DWS_DRGS_MAIN_TYPE_D DWS_DRGS_MAIN_TYPE_D LEFT JOIN DWS_MAHP_MAIN_D DWS_MAHP_MAIN_D  ON DWS_DRGS_MAIN_TYPE_D.MAHP_ID = DWS_MAHP_MAIN_D.MAHP_ID
AND CAST(DWS_DRGS_MAIN_TYPE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_MAHP_MAIN_D.HOSP_SCOPE_SOID AS varchar)
AND DWS_MAHP_MAIN_D.IS_DEL = 0
AND DWS_MAHP_MAIN_D.MAHP_STATUS_NO = '6' 
LEFT JOIN DIM_DRGS_DICT_TYPE DIM_DRGS_DICT_TYPE  ON DWS_DRGS_MAIN_TYPE_D.DRGS_TYPE_KEY = DIM_DRGS_DICT_TYPE.DRGS_TYPE_KEY
WHERE DWS_DRGS_MAIN_TYPE_D.STATISTIC_FLAG IN (1)
  AND DWS_DRGS_MAIN_TYPE_D.ADMITTED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034668_1 (DRG入组病例标杆总费用)
-- 数据来源：从 DWS 表 DWS_DRGS_MAIN_TYPE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT sum(DIM_DRGS_DICT_TYPE.INP_STD_COST) HDW_VALUE
FROM (
SELECT
    DRGS_MAIN_TYPE.DRGS_TYPE_NO AS DRGS_TYPE_NO,
    DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    MAHP_MAIN.ADMITTED_DATE AS ADMITTED_AT
FROM DRGS_MAIN_TYPE DRGS_MAIN_TYPE
LEFT JOIN MAHP_MAIN MAHP_MAIN ON MAHP_MAIN.MAHP_ID = DRGS_MAIN_TYPE.MAHP_ID
      AND CAST(MAHP_MAIN.HOSP_SCOPE_SOID AS varchar) = CAST(DRGS_MAIN_TYPE.HOSP_SCOPE_SOID AS varchar)
) TEMP_DWS_DRGS_MAIN_TYPE_D_01
LEFT JOIN (
SELECT
    DRGS_DICT_TYPE.DRGS_TYPE_NO AS DRGS_TYPE_NO,
    DRGS_DICT_TYPE.INP_STD_COST AS INP_STD_COST,
    DRGS_DICT_TYPE.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID
FROM DRGS_DICT_TYPE DRGS_DICT_TYPE
LEFT JOIN V_BADM V_BADM ON V_BADM.DICT_TABLE_NAME = 'DRGS_DICT_TYPE' AND V_BADM.IS_DEL = '0' AND V_BADM.SRC_ID = DRGS_DICT_TYPE.DRGS_DICT_TYPE_ID AND V_BADM.SRC_SYS_NAME = DRGS_DICT_TYPE.SYS_SOID AND V_BADM.SRC_ORG_CODE = DRGS_DICT_TYPE.HOSP_SCOPE_SOID
WHERE DRGS_DICT_TYPE.SYS_SOID<>'ALL'
) DIM_DRGS_DICT_TYPE ON DIM_DRGS_DICT_TYPE.DRGS_TYPE_NO = TEMP_DWS_DRGS_MAIN_TYPE_D_01.DRGS_TYPE_NO
      AND CAST(DIM_DRGS_DICT_TYPE.HOSP_SCOPE_SOID AS varchar) = CAST(TEMP_DWS_DRGS_MAIN_TYPE_D_01.HOSP_SCOPE_SOID AS varchar)
  WHERE 1 IN (1)
  AND TEMP_DWS_DRGS_MAIN_TYPE_D_01.ADMITTED_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 DRGS_MAIN_TYPE 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 DRGS_MAIN_TYPE 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL
