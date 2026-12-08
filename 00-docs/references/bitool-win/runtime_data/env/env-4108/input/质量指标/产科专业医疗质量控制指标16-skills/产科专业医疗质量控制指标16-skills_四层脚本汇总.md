# 产科专业医疗质量控制指标16-skills 四层脚本汇总

- 画布名称：产科专业医疗质量控制指标16-skills
- screen_id：498221364543311873
- 画布 ID：498221364543311874
- 可生成口径数量（原子/派生）：24
- 四层全部生成指标数量：24
- 生成时间：2026-12-08 00:00:18

## HSI03032288_1 剖宫产分娩产妇人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032288_1 (剖宫产分娩产妇人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(csec_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032288_1 (剖宫产分娩产妇人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1
                          AND DWS_INP_OBS_MATERNAL_D.CESAREAN_FLAG = 1 THEN 1
                              ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032288_1 (剖宫产分娩产妇人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175'
                          AND OBS_QCTAG_MATERNAL_REC.CESAREAN_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032288_1 (剖宫产分娩产妇人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.delivery_mode_code IN (956897,
     50752) 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CESAREAN_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    COALESCE(dl.CESAREAN_FLAG,
     '98176') AS CESAREAN_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.CESAREAN_FLAG AS CESAREAN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175'
                          AND TARGET_ROWS.CESAREAN_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032289_1 分娩产妇人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(deliv_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1 THEN 1
                    ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032290_1 初产妇剖宫产人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032290_1 (初产妇剖宫产人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(primipara_csec_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032290_1 (初产妇剖宫产人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1
                          AND DWS_INP_OBS_MATERNAL_D.PRIMIPARA_FLAG = 1
                          AND DWS_INP_OBS_MATERNAL_D.CESAREAN_FLAG = 1 THEN 1
                              ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032290_1 (初产妇剖宫产人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175'
                          AND OBS_QCTAG_MATERNAL_REC.PRIMIPARA_FLAG = '98175'
                          AND OBS_QCTAG_MATERNAL_REC.CESAREAN_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032290_1 (初产妇剖宫产人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.birth_order = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PRIMIPARA_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.delivery_mode_code IN (956897,
     50752) 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CESAREAN_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    COALESCE(dl.PRIMIPARA_FLAG,
     '98176') AS PRIMIPARA_FLAG,
    COALESCE(dl.CESAREAN_FLAG,
     '98176') AS CESAREAN_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.PRIMIPARA_FLAG AS PRIMIPARA_FLAG,
    f.CESAREAN_FLAG AS CESAREAN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175'
                          AND TARGET_ROWS.PRIMIPARA_FLAG = '98175'
                          AND TARGET_ROWS.CESAREAN_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032291_1 初产妇分娩人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032291_1 (初产妇分娩人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(primipara_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032291_1 (初产妇分娩人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1
                          AND DWS_INP_OBS_MATERNAL_D.PRIMIPARA_FLAG = 1 THEN 1
                              ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032291_1 (初产妇分娩人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175'
                          AND OBS_QCTAG_MATERNAL_REC.PRIMIPARA_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032291_1 (初产妇分娩人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.birth_order = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PRIMIPARA_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    COALESCE(dl.PRIMIPARA_FLAG,
     '98176') AS PRIMIPARA_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.PRIMIPARA_FLAG AS PRIMIPARA_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175'
                          AND TARGET_ROWS.PRIMIPARA_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032444_1 阴道分娩产妇实施椎管内麻醉人数(不含术中转剖宫产产妇人数)

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032444_1 (阴道分娩产妇实施椎管内麻醉人数(不含术中转剖宫产产妇人数))
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(vaginal_anes_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032444_1 (阴道分娩产妇实施椎管内麻醉人数(不含术中转剖宫产产妇人数))
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1
                          AND DWS_INP_OBS_MATERNAL_D.VAGINAL_DELIVERY_FLAG = 1
                          AND DWS_INP_OBS_MATERNAL_D.SPINAL_ANESTHESIA_FLAG = 1 THEN 1
                              ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032444_1 (阴道分娩产妇实施椎管内麻醉人数(不含术中转剖宫产产妇人数))
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175'
                          AND OBS_QCTAG_MATERNAL_REC.VAGINAL_DELIV_FLAG = '98175'
                          AND OBS_QCTAG_MATERNAL_REC.SPINAL_ANES_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032444_1 (阴道分娩产妇实施椎管内麻醉人数(不含术中转剖宫产产妇人数))
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.delivery_mode_code IN (50750) 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VAGINAL_DELIV_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_03_ORDER AS (
SELECT DISTINCT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(oi.cs_name AS VARCHAR) AS CS_NAME
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID = oi.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON oi.cli_order_id = ord.cli_order_id
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(ord.is_del,
     0) = 0
AND COALESCE(ord.cli_order_status,
     0) <> 98440
),
TMP_OBS_QCTAG_MATERNAL_REC_04_ORDER_FLAG AS (
SELECT
    o.ENCOUNTER_ID AS ENCOUNTER_ID,
    o.SYS_SOID AS SYS_SOID,
    o.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%分娩镇痛%' 
OR o.CS_NAME LIKE '%硬膜外%' 
OR o.CS_NAME LIKE '%蛛网膜%' 
OR o.CS_NAME LIKE '%腰硬联合%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SPINAL_ANES_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_03_ORDER o
GROUP BY
o.ENCOUNTER_ID,
o.SYS_SOID,
o.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    COALESCE(dl.VAGINAL_DELIV_FLAG,
     '98176') AS VAGINAL_DELIV_FLAG,
    COALESCE(o.SPINAL_ANES_FLAG,
     '98176') AS SPINAL_ANES_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_04_ORDER_FLAG o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
AND b.SYS_SOID = o.SYS_SOID
AND b.HOSP_SCOPE_SOID = o.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.VAGINAL_DELIV_FLAG AS VAGINAL_DELIV_FLAG,
    f.SPINAL_ANES_FLAG AS SPINAL_ANES_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175'
                          AND TARGET_ROWS.VAGINAL_DELIV_FLAG = '98175'
                          AND TARGET_ROWS.SPINAL_ANES_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032445_1 阴道分娩产妇人数(不含术中转剖宫产产妇人数)

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032445_1 (阴道分娩产妇人数(不含术中转剖宫产产妇人数))
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(vaginal_deliv_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032445_1 (阴道分娩产妇人数(不含术中转剖宫产产妇人数))
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1
                          AND DWS_INP_OBS_MATERNAL_D.VAGINAL_DELIVERY_FLAG = 1 THEN 1
                              ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032445_1 (阴道分娩产妇人数(不含术中转剖宫产产妇人数))
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175'
                          AND OBS_QCTAG_MATERNAL_REC.VAGINAL_DELIV_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032445_1 (阴道分娩产妇人数(不含术中转剖宫产产妇人数))
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.delivery_mode_code IN (50750) 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VAGINAL_DELIV_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    COALESCE(dl.VAGINAL_DELIV_FLAG,
     '98176') AS VAGINAL_DELIV_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.VAGINAL_DELIV_FLAG AS VAGINAL_DELIV_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175'
                          AND TARGET_ROWS.VAGINAL_DELIV_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032294_1 早产产妇人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032294_1 (早产产妇人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(preterm_deliv_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032294_1 (早产产妇人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1
                          AND DWS_INP_OBS_MATERNAL_D.PRETERM_FLAG = 1 THEN 1
                              ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032294_1 (早产产妇人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175'
                          AND OBS_QCTAG_MATERNAL_REC.PRETERM_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032294_1 (早产产妇人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(MAX(mnb.mat_dlv_gestation_weeks) AS SMALLINT) AS GEST_WK,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    CASE 
WHEN COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK,
     0) < 37 
THEN '98175' 
ELSE '98176' 
END AS PRETERM_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.PRETERM_FLAG AS PRETERM_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175'
                          AND TARGET_ROWS.PRETERM_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032289_1 分娩产妇人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(deliv_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1 THEN 1
                    ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032295_1 早期早产产妇人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032295_1 (早期早产产妇人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(early_preterm_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032295_1 (早期早产产妇人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1
                          AND DWS_INP_OBS_MATERNAL_D.EARLY_PRETERM_FLAG = 1 THEN 1
                              ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032295_1 (早期早产产妇人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175'
                          AND OBS_QCTAG_MATERNAL_REC.EARLY_PRETERM_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032295_1 (早期早产产妇人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(MAX(mnb.mat_dlv_gestation_weeks) AS SMALLINT) AS GEST_WK,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    CASE 
WHEN COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK,
     0) < 34 
THEN '98175' 
ELSE '98176' 
END AS EARLY_PRETERM_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.EARLY_PRETERM_FLAG AS EARLY_PRETERM_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175'
                          AND TARGET_ROWS.EARLY_PRETERM_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032289_1 分娩产妇人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(deliv_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1 THEN 1
                    ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032296_1 巨大儿数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032296_1 (巨大儿数)
-- 表名：ads_inp_obs_neo_d
-- 生成方式：使用 sql_middle 原始口径

select sum(macrosomia_cnt) molecule_value from ads_inp_obs_neo_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032296_1 (巨大儿数)
-- 表名：DWS_INP_OBS_NEO_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_OBS_NEO_D.MACROSOMIA_FLAG=1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_OBS_NEO_D DWS_INP_OBS_NEO_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
       ON CAST(DWS_INP_OBS_NEO_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
       AND DWS_INP_OBS_NEO_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
       AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_OBS_NEO_D.IS_DEL = 0
  AND DWS_INP_OBS_NEO_D.BIRTH_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032296_1 (巨大儿数)
-- 数据来源：从 DWS 表 DWS_INP_OBS_NEO_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN OBS_QCTAG_NEO_REC.MACROSOMIA_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM OBS_QCTAG_NEO_REC OBS_QCTAG_NEO_REC
  WHERE OBS_QCTAG_NEO_REC.IS_DEL = 0
  AND OBS_QCTAG_NEO_REC.BIRTH_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032296_1 (巨大儿数)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_NEO_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_NEO_REC_MAIN AS (
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_NEO_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(COALESCE(ie.first_admitted_to_ward_at,
     mie.discharged_from_hospital_at) AS DATE) AS STAT_DATE,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(nb.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_MAIN m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.inpatient_encounter mie
ON nb.mother_encounter_id = mie.encounter_id
),
TMP_OBS_QCTAG_NEO_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
OR mnb.birth_weight >= 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.birth_weight >= 4 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS MACROSOMIA_FLAG
FROM TMP_OBS_QCTAG_NEO_REC_MAIN m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
INNER JOIN ods_win60.maternity_delivery md
ON nb.mother_encounter_id = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_NEO_REC_99_FINAL AS (
SELECT
    CAST(b.STAT_DATE AS TIMESTAMP) AS BIRTH_AT,
    CASE 
WHEN COALESCE(dlv.MACROSOMIA_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS MACROSOMIA_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_NEO_REC_02_DLV dlv
ON b.ENCOUNTER_ID = dlv.ENCOUNTER_ID
AND b.SYS_SOID = dlv.SYS_SOID
AND b.HOSP_SCOPE_SOID = dlv.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.BIRTH_AT AS BIRTH_AT,
    f.MACROSOMIA_FLAG AS MACROSOMIA_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.MACROSOMIA_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.BIRTH_AT BETWEEN @kssj AND @jssj;
```

## HSI03032297_1 活产数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032297_1 (活产数)
-- 表名：ads_inp_obs_neo_d
-- 生成方式：使用 sql_middle 原始口径

select sum(livebirth_cnt) molecule_value from ads_inp_obs_neo_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032297_1 (活产数)
-- 表名：DWS_INP_OBS_NEO_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_OBS_NEO_D.LIVE_BIRTH_FLAG =1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_OBS_NEO_D DWS_INP_OBS_NEO_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
       ON CAST(DWS_INP_OBS_NEO_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
       AND DWS_INP_OBS_NEO_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
       AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_OBS_NEO_D.IS_DEL = 0
  AND DWS_INP_OBS_NEO_D.BIRTH_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032297_1 (活产数)
-- 数据来源：从 DWS 表 DWS_INP_OBS_NEO_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN OBS_QCTAG_NEO_REC.LIVE_BIRTH_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM OBS_QCTAG_NEO_REC OBS_QCTAG_NEO_REC
  WHERE OBS_QCTAG_NEO_REC.IS_DEL = 0
  AND OBS_QCTAG_NEO_REC.BIRTH_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032297_1 (活产数)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_NEO_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_NEO_REC_MAIN AS (
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_NEO_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(COALESCE(ie.first_admitted_to_ward_at,
     mie.discharged_from_hospital_at) AS DATE) AS STAT_DATE,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(nb.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_MAIN m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.inpatient_encounter mie
ON nb.mother_encounter_id = mie.encounter_id
),
TMP_OBS_QCTAG_NEO_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
OR mnb.birth_weight >= 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG
FROM TMP_OBS_QCTAG_NEO_REC_MAIN m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
INNER JOIN ods_win60.maternity_delivery md
ON nb.mother_encounter_id = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_NEO_REC_99_FINAL AS (
SELECT
    CAST(b.STAT_DATE AS TIMESTAMP) AS BIRTH_AT,
    CASE 
WHEN COALESCE(dlv.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_NEO_REC_02_DLV dlv
ON b.ENCOUNTER_ID = dlv.ENCOUNTER_ID
AND b.SYS_SOID = dlv.SYS_SOID
AND b.HOSP_SCOPE_SOID = dlv.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.BIRTH_AT AS BIRTH_AT,
    f.LIVE_BIRTH_FLAG AS LIVE_BIRTH_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LIVE_BIRTH_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.BIRTH_AT BETWEEN @kssj AND @jssj;
```

## HSI03032298_1 严重产后出血产妇人次

- 是否补录类：
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032298_1 (严重产后出血产妇人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(postpartum_hem_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032298_1 (严重产后出血产妇人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.SEVERE_PPH_FLAG = 1 THEN 1
                    ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032298_1 (严重产后出血产妇人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.SEVERE_PPH_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032298_1 (严重产后出血产妇人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_07_DOC_JSON AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(j.concept_id AS VARCHAR) AS CONCEPT_ID,
    CAST(j.element_value AS VARCHAR) AS ELEMENT_VALUE
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpat_obs_doc_section t
ON m.ENCOUNTER_ID = t.encounter_id
CROSS 
JOIN jsonb_to_recordset(CAST(t.doc_section_data_cotent AS JSONB)) AS j(concept_id TEXT,
     element_value TEXT)
WHERE
COALESCE(t.is_del,
     0) = 0
AND t.doc_section_data_cotent IS NOT NULL
AND j.element_value IS NOT NULL
),
TMP_OBS_QCTAG_MATERNAL_REC_08_BLOOD_LOSS AS (
SELECT
    d.ENCOUNTER_ID AS ENCOUNTER_ID,
    d.SYS_SOID AS SYS_SOID,
    d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(CAST(TRIM(d.ELEMENT_VALUE) AS NUMERIC)) >= 1000 
THEN '98175' 
ELSE '98176' 
END AS SEVERE_PPH_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_07_DOC_JSON d
WHERE
d.CONCEPT_ID IN ('399339889',
     '399339890')
AND TRIM(d.ELEMENT_VALUE) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
GROUP BY
d.ENCOUNTER_ID,
d.SYS_SOID,
d.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(bl.SEVERE_PPH_FLAG,
     '98176') AS SEVERE_PPH_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_08_BLOOD_LOSS bl
ON b.ENCOUNTER_ID = bl.ENCOUNTER_ID
AND b.SYS_SOID = bl.SYS_SOID
AND b.HOSP_SCOPE_SOID = bl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.SEVERE_PPH_FLAG AS SEVERE_PPH_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.SEVERE_PPH_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032289_1 分娩产妇人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(deliv_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1 THEN 1
                    ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032299_1 严重产后出血输血治疗人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032299_1 (严重产后出血输血治疗人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(pph_trans_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032299_1 (严重产后出血输血治疗人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.SEVERE_PPH_FLAG = 1
                          AND DWS_INP_OBS_MATERNAL_D.BLOOD_TRANSFUSION_FLAG = 1 THEN 1
                              ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032299_1 (严重产后出血输血治疗人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.SEVERE_PPH_FLAG = '98175'
                          AND OBS_QCTAG_MATERNAL_REC.BLOOD_TRANS_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032299_1 (严重产后出血输血治疗人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_07_DOC_JSON AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(j.concept_id AS VARCHAR) AS CONCEPT_ID,
    CAST(j.element_value AS VARCHAR) AS ELEMENT_VALUE
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpat_obs_doc_section t
ON m.ENCOUNTER_ID = t.encounter_id
CROSS 
JOIN jsonb_to_recordset(CAST(t.doc_section_data_cotent AS JSONB)) AS j(concept_id TEXT,
     element_value TEXT)
WHERE
COALESCE(t.is_del,
     0) = 0
AND t.doc_section_data_cotent IS NOT NULL
AND j.element_value IS NOT NULL
),
TMP_OBS_QCTAG_MATERNAL_REC_08_BLOOD_LOSS AS (
SELECT
    d.ENCOUNTER_ID AS ENCOUNTER_ID,
    d.SYS_SOID AS SYS_SOID,
    d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(CAST(TRIM(d.ELEMENT_VALUE) AS NUMERIC)) >= 1000 
THEN '98175' 
ELSE '98176' 
END AS SEVERE_PPH_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_07_DOC_JSON d
WHERE
d.CONCEPT_ID IN ('399339889',
     '399339890')
AND TRIM(d.ELEMENT_VALUE) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
GROUP BY
d.ENCOUNTER_ID,
d.SYS_SOID,
d.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_05_BILL AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN bd.billing_resource_name LIKE '%输血%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS BLOOD_TRANS_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_bill_detail bd
ON m.ENCOUNTER_ID = bd.encounter_id
WHERE
COALESCE(bd.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(bl.SEVERE_PPH_FLAG,
     '98176') AS SEVERE_PPH_FLAG,
    CASE 
WHEN COALESCE(bill.BLOOD_TRANS_FLAG,
     '98176') = '98175' 
AND COALESCE(bl.SEVERE_PPH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS BLOOD_TRANS_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_05_BILL bill
ON b.ENCOUNTER_ID = bill.ENCOUNTER_ID
AND b.SYS_SOID = bill.SYS_SOID
AND b.HOSP_SCOPE_SOID = bill.HOSP_SCOPE_SOID
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_08_BLOOD_LOSS bl
ON b.ENCOUNTER_ID = bl.ENCOUNTER_ID
AND b.SYS_SOID = bl.SYS_SOID
AND b.HOSP_SCOPE_SOID = bl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.SEVERE_PPH_FLAG AS SEVERE_PPH_FLAG,
    f.BLOOD_TRANS_FLAG AS BLOOD_TRANS_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.SEVERE_PPH_FLAG = '98175'
                          AND TARGET_ROWS.BLOOD_TRANS_FLAG = '98175' THEN 1
                              ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032300_1 严重产后出血患者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032300_1 (严重产后出血患者人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(severe_pph_pat_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032300_1 (严重产后出血患者人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.SEVERE_PPH_FLAG = 1 THEN 1
                    ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032300_1 (严重产后出血患者人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.SEVERE_PPH_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032300_1 (严重产后出血患者人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_07_DOC_JSON AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(j.concept_id AS VARCHAR) AS CONCEPT_ID,
    CAST(j.element_value AS VARCHAR) AS ELEMENT_VALUE
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpat_obs_doc_section t
ON m.ENCOUNTER_ID = t.encounter_id
CROSS 
JOIN jsonb_to_recordset(CAST(t.doc_section_data_cotent AS JSONB)) AS j(concept_id TEXT,
     element_value TEXT)
WHERE
COALESCE(t.is_del,
     0) = 0
AND t.doc_section_data_cotent IS NOT NULL
AND j.element_value IS NOT NULL
),
TMP_OBS_QCTAG_MATERNAL_REC_08_BLOOD_LOSS AS (
SELECT
    d.ENCOUNTER_ID AS ENCOUNTER_ID,
    d.SYS_SOID AS SYS_SOID,
    d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(CAST(TRIM(d.ELEMENT_VALUE) AS NUMERIC)) >= 1000 
THEN '98175' 
ELSE '98176' 
END AS SEVERE_PPH_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_07_DOC_JSON d
WHERE
d.CONCEPT_ID IN ('399339889',
     '399339890')
AND TRIM(d.ELEMENT_VALUE) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
GROUP BY
d.ENCOUNTER_ID,
d.SYS_SOID,
d.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(bl.SEVERE_PPH_FLAG,
     '98176') AS SEVERE_PPH_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_08_BLOOD_LOSS bl
ON b.ENCOUNTER_ID = bl.ENCOUNTER_ID
AND b.SYS_SOID = bl.SYS_SOID
AND b.HOSP_SCOPE_SOID = bl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.SEVERE_PPH_FLAG AS SEVERE_PPH_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.SEVERE_PPH_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032301_1 孕产妇死亡人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032301_1 (孕产妇死亡人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(maternal_dth_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032301_1 (孕产妇死亡人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.MATERNAL_DEATH_FLAG = 1 THEN 1
                    ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032301_1 (孕产妇死亡人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.MATERNAL_DEATH_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032301_1 (孕产妇死亡人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_03_ORDER AS (
SELECT DISTINCT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(oi.cs_name AS VARCHAR) AS CS_NAME
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID = oi.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON oi.cli_order_id = ord.cli_order_id
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(ord.is_del,
     0) = 0
AND COALESCE(ord.cli_order_status,
     0) <> 98440
),
TMP_OBS_QCTAG_MATERNAL_REC_04_ORDER_FLAG AS (
SELECT
    o.ENCOUNTER_ID AS ENCOUNTER_ID,
    o.SYS_SOID AS SYS_SOID,
    o.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%死亡%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DEATH_ORDER_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_03_ORDER o
GROUP BY
o.ENCOUNTER_ID,
o.SYS_SOID,
o.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    CASE 
WHEN COALESCE(o.DEATH_ORDER_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS MATERNAL_DEATH_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_04_ORDER_FLAG o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
AND b.SYS_SOID = o.SYS_SOID
AND b.HOSP_SCOPE_SOID = o.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.MATERNAL_DEATH_FLAG AS MATERNAL_DEATH_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.MATERNAL_DEATH_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032297_1 活产数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032297_1 (活产数)
-- 表名：ads_inp_obs_neo_d
-- 生成方式：使用 sql_middle 原始口径

select sum(livebirth_cnt) molecule_value from ads_inp_obs_neo_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032297_1 (活产数)
-- 表名：DWS_INP_OBS_NEO_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_OBS_NEO_D.LIVE_BIRTH_FLAG =1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_OBS_NEO_D DWS_INP_OBS_NEO_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
       ON CAST(DWS_INP_OBS_NEO_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
       AND DWS_INP_OBS_NEO_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
       AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_OBS_NEO_D.IS_DEL = 0
  AND DWS_INP_OBS_NEO_D.BIRTH_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032297_1 (活产数)
-- 数据来源：从 DWS 表 DWS_INP_OBS_NEO_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN OBS_QCTAG_NEO_REC.LIVE_BIRTH_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM OBS_QCTAG_NEO_REC OBS_QCTAG_NEO_REC
  WHERE OBS_QCTAG_NEO_REC.IS_DEL = 0
  AND OBS_QCTAG_NEO_REC.BIRTH_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032297_1 (活产数)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_NEO_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_NEO_REC_MAIN AS (
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_NEO_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(COALESCE(ie.first_admitted_to_ward_at,
     mie.discharged_from_hospital_at) AS DATE) AS STAT_DATE,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(nb.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_MAIN m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.inpatient_encounter mie
ON nb.mother_encounter_id = mie.encounter_id
),
TMP_OBS_QCTAG_NEO_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
OR mnb.birth_weight >= 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG
FROM TMP_OBS_QCTAG_NEO_REC_MAIN m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
INNER JOIN ods_win60.maternity_delivery md
ON nb.mother_encounter_id = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_NEO_REC_99_FINAL AS (
SELECT
    CAST(b.STAT_DATE AS TIMESTAMP) AS BIRTH_AT,
    CASE 
WHEN COALESCE(dlv.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_NEO_REC_02_DLV dlv
ON b.ENCOUNTER_ID = dlv.ENCOUNTER_ID
AND b.SYS_SOID = dlv.SYS_SOID
AND b.HOSP_SCOPE_SOID = dlv.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.BIRTH_AT AS BIRTH_AT,
    f.LIVE_BIRTH_FLAG AS LIVE_BIRTH_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.LIVE_BIRTH_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.BIRTH_AT BETWEEN @kssj AND @jssj;
```

## HSI03032302_1 妊娠相关子宫切除人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032302_1 (妊娠相关子宫切除人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hysterectomy_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032302_1 (妊娠相关子宫切除人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.PREGNANCY_HYSTERECTOMY_FLAG = 1 THEN 1
                    ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032302_1 (妊娠相关子宫切除人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.PREG_HYSTERECTOMY_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032302_1 (妊娠相关子宫切除人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_03_ORDER AS (
SELECT DISTINCT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(oi.cs_name AS VARCHAR) AS CS_NAME
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID = oi.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON oi.cli_order_id = ord.cli_order_id
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(ord.is_del,
     0) = 0
AND COALESCE(ord.cli_order_status,
     0) <> 98440
),
TMP_OBS_QCTAG_MATERNAL_REC_04_ORDER_FLAG AS (
SELECT
    o.ENCOUNTER_ID AS ENCOUNTER_ID,
    o.SYS_SOID AS SYS_SOID,
    o.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%子宫切除术%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS HYSTERECTOMY_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_03_ORDER o
GROUP BY
o.ENCOUNTER_ID,
o.SYS_SOID,
o.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    CASE 
WHEN COALESCE(o.HYSTERECTOMY_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS PREG_HYSTERECTOMY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_04_ORDER_FLAG o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
AND b.SYS_SOID = o.SYS_SOID
AND b.HOSP_SCOPE_SOID = o.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.PREG_HYSTERECTOMY_FLAG AS PREG_HYSTERECTOMY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.PREG_HYSTERECTOMY_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032289_1 分娩产妇人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(deliv_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1 THEN 1
                    ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032303_1 产后或术后非计划再次手术人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032303_1 (产后或术后非计划再次手术人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(unplan_reop_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032303_1 (产后或术后非计划再次手术人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.UNPLANNED_REOP_FLAG = 1 THEN 1
                    ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032303_1 (产后或术后非计划再次手术人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.UNPLAN_REOP_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032303_1 (产后或术后非计划再次手术人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_03_ORDER AS (
SELECT DISTINCT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(oi.cs_name AS VARCHAR) AS CS_NAME,
    CAST(COALESCE(ord.start_at,
     ord.created_at) AS TIMESTAMP) AS ORDER_AT
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID = oi.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON oi.cli_order_id = ord.cli_order_id
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(ord.is_del,
     0) = 0
AND COALESCE(ord.cli_order_status,
     0) <> 98440
),
TMP_OBS_QCTAG_MATERNAL_REC_04_ORDER_FLAG AS (
SELECT
    o.ENCOUNTER_ID AS ENCOUNTER_ID,
    o.SYS_SOID AS SYS_SOID,
    o.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    MAX(
CASE 
WHEN o.CS_NAME LIKE '%剖宫产术%' 
THEN o.ORDER_AT 
END) AS CESAREAN_AT,
    MAX(
CASE 
WHEN o.CS_NAME LIKE '%宫颈内口探查术%' 
THEN o.ORDER_AT 
END) AS CERVIX_EXAM_AT
FROM TMP_OBS_QCTAG_MATERNAL_REC_03_ORDER o
GROUP BY
o.ENCOUNTER_ID,
o.SYS_SOID,
o.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    CASE 
WHEN o.CESAREAN_AT IS NOT NULL 
AND o.CERVIX_EXAM_AT IS NOT NULL
AND o.CESAREAN_AT < o.CERVIX_EXAM_AT
AND COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS UNPLAN_REOP_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_04_ORDER_FLAG o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
AND b.SYS_SOID = o.SYS_SOID
AND b.HOSP_SCOPE_SOID = o.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.UNPLAN_REOP_FLAG AS UNPLAN_REOP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.UNPLAN_REOP_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032289_1 分娩产妇人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：ads_inp_obs_maternal_d
-- 生成方式：使用 sql_middle 原始口径

select sum(deliv_psn_cnt) molecule_value from ads_inp_obs_maternal_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 表名：DWS_INP_OBS_MATERNAL_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
          CASE
                    WHEN DWS_INP_OBS_MATERNAL_D.GESTATIONAL_WEEK_GE28_FLAG = 1 THEN 1
                    ELSE 0
          END
          ) DWS_VALUE
FROM ODR60.DWS_INP_OBS_MATERNAL_D DWS_INP_OBS_MATERNAL_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D ON CAST(DWS_INP_OBS_MATERNAL_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
      AND DWS_INP_OBS_MATERNAL_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
      AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
    WHERE DWS_INP_OBS_MATERNAL_D.IS_DEL = 0
  AND DWS_INP_OBS_MATERNAL_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从 DWS 表 DWS_INP_OBS_MATERNAL_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
          CASE
                    WHEN OBS_QCTAG_MATERNAL_REC.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) HDW_VALUE
FROM OBS_QCTAG_MATERNAL_REC OBS_QCTAG_MATERNAL_REC
  WHERE OBS_QCTAG_MATERNAL_REC.IS_DEL = 0
  AND OBS_QCTAG_MATERNAL_REC.DISCHARGED_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032289_1 (分娩产妇人次)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_MATERNAL_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_MATERNAL_REC_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_MATERNAL_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
),
TMP_OBS_QCTAG_MATERNAL_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG
FROM TMP_OBS_QCTAG_MATERNAL_REC_MAIN m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL AS (
SELECT
    b.DISCHARGED_AT AS DISCHARGED_AT,
    COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_MATERNAL_REC_02_DLV dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGED_AT AS DISCHARGED_AT,
    f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_MATERNAL_REC_99_FINAL f
)
SELECT SUM(
          CASE
                    WHEN TARGET_ROWS.GEST_WK_GE28_FLAG = '98175' THEN 1
                    ELSE 0
          END
          ) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

## HSI03032304_1 足月新生儿5分钟Apgar评分＜7分数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032304_1 (足月新生儿5分钟Apgar评分＜7分数)
-- 表名：ads_inp_obs_neo_d
-- 生成方式：使用 sql_middle 原始口径

select sum(term_apgar_low_cnt) molecule_value from ads_inp_obs_neo_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032304_1 (足月新生儿5分钟Apgar评分＜7分数)
-- 表名：DWS_INP_OBS_NEO_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_OBS_NEO_D.TERM_FLAG = 1 AND DWS_INP_OBS_NEO_D.APGAR_5MIN_LT7_FLAG=1  THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_OBS_NEO_D DWS_INP_OBS_NEO_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
       ON CAST(DWS_INP_OBS_NEO_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
       AND DWS_INP_OBS_NEO_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
       AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_OBS_NEO_D.IS_DEL = 0
  AND DWS_INP_OBS_NEO_D.BIRTH_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032304_1 (足月新生儿5分钟Apgar评分＜7分数)
-- 数据来源：从 DWS 表 DWS_INP_OBS_NEO_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN OBS_QCTAG_NEO_REC.TERM_FLAG = '98175' AND OBS_QCTAG_NEO_REC.APGAR_5MIN_LT7_FLAG = '98175'  THEN 1 ELSE 0 END) HDW_VALUE
FROM OBS_QCTAG_NEO_REC OBS_QCTAG_NEO_REC
  WHERE OBS_QCTAG_NEO_REC.IS_DEL = 0
  AND OBS_QCTAG_NEO_REC.BIRTH_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032304_1 (足月新生儿5分钟Apgar评分＜7分数)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_NEO_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_NEO_REC_MAIN AS (
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_NEO_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(COALESCE(ie.first_admitted_to_ward_at,
     mie.discharged_from_hospital_at) AS DATE) AS STAT_DATE,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(nb.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_MAIN m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.inpatient_encounter mie
ON nb.mother_encounter_id = mie.encounter_id
),
TMP_OBS_QCTAG_NEO_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 37 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE37_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
OR mnb.birth_weight >= 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG
FROM TMP_OBS_QCTAG_NEO_REC_MAIN m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
INNER JOIN ods_win60.maternity_delivery md
ON nb.mother_encounter_id = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_NEO_REC_03_DOC_JSON AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(j.concept_id AS VARCHAR) AS CONCEPT_ID,
    CAST(j.element_value AS VARCHAR) AS ELEMENT_VALUE
FROM TMP_OBS_QCTAG_NEO_REC_MAIN m
INNER JOIN ods_win60.inpat_obs_doc_section t
ON m.ENCOUNTER_ID = t.encounter_id
CROSS 
JOIN jsonb_to_recordset(CAST(t.doc_section_data_cotent AS JSONB)) AS j(concept_id TEXT,
     element_value TEXT)
WHERE
COALESCE(t.is_del,
     0) = 0
AND t.doc_section_data_cotent IS NOT NULL
AND j.element_value IS NOT NULL
),
TMP_OBS_QCTAG_NEO_REC_04_APGAR AS (
SELECT
    d.ENCOUNTER_ID AS ENCOUNTER_ID,
    d.SYS_SOID AS SYS_SOID,
    d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CAST(MAX(CAST(TRIM(d.ELEMENT_VALUE) AS NUMERIC)) AS SMALLINT) AS APGAR_5MIN_SCORE
FROM TMP_OBS_QCTAG_NEO_REC_03_DOC_JSON d
WHERE
d.CONCEPT_ID = '399317282'
AND TRIM(d.ELEMENT_VALUE) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
GROUP BY
d.ENCOUNTER_ID,
d.SYS_SOID,
d.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_NEO_REC_99_FINAL AS (
SELECT
    CAST(b.STAT_DATE AS TIMESTAMP) AS BIRTH_AT,
    CASE 
WHEN COALESCE(dlv.GEST_WK_GE37_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS TERM_FLAG,
    CASE 
WHEN COALESCE(ap.APGAR_5MIN_SCORE,
     0) > 0
AND COALESCE(ap.APGAR_5MIN_SCORE,
     0) < 7
AND COALESCE(dlv.GEST_WK_GE37_FLAG,
     '98176') = '98175'
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS APGAR_5MIN_LT7_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_NEO_REC_02_DLV dlv
ON b.ENCOUNTER_ID = dlv.ENCOUNTER_ID
AND b.SYS_SOID = dlv.SYS_SOID
AND b.HOSP_SCOPE_SOID = dlv.HOSP_SCOPE_SOID
LEFT JOIN TMP_OBS_QCTAG_NEO_REC_04_APGAR ap
ON b.ENCOUNTER_ID = ap.ENCOUNTER_ID
AND b.SYS_SOID = ap.SYS_SOID
AND b.HOSP_SCOPE_SOID = ap.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.BIRTH_AT AS BIRTH_AT,
    f.TERM_FLAG AS TERM_FLAG,
    f.APGAR_5MIN_LT7_FLAG AS APGAR_5MIN_LT7_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.TERM_FLAG = '98175' AND TARGET_ROWS.APGAR_5MIN_LT7_FLAG = '98175'  THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.BIRTH_AT BETWEEN @kssj AND @jssj;
```

## HSI03032305_1 足月活产数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032305_1 (足月活产数)
-- 表名：ads_inp_obs_neo_d
-- 生成方式：使用 sql_middle 原始口径

select sum(term_livebirth_cnt) molecule_value from ads_inp_obs_neo_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032305_1 (足月活产数)
-- 表名：DWS_INP_OBS_NEO_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_OBS_NEO_D.TERM_FLAG = 1 AND DWS_INP_OBS_NEO_D.LIVE_BIRTH_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_OBS_NEO_D DWS_INP_OBS_NEO_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
       ON CAST(DWS_INP_OBS_NEO_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
       AND DWS_INP_OBS_NEO_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
       AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_OBS_NEO_D.IS_DEL = 0
  AND DWS_INP_OBS_NEO_D.BIRTH_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032305_1 (足月活产数)
-- 数据来源：从 DWS 表 DWS_INP_OBS_NEO_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN OBS_QCTAG_NEO_REC.TERM_FLAG = '98175' AND OBS_QCTAG_NEO_REC.LIVE_BIRTH_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM OBS_QCTAG_NEO_REC OBS_QCTAG_NEO_REC
  WHERE OBS_QCTAG_NEO_REC.IS_DEL = 0
  AND OBS_QCTAG_NEO_REC.BIRTH_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032305_1 (足月活产数)
-- 数据来源：从旧 DataFactory 子作业 OBS_QCTAG_NEO_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OBS_QCTAG_NEO_REC_MAIN AS (
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
),
TMP_OBS_QCTAG_NEO_REC_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(COALESCE(ie.first_admitted_to_ward_at,
     mie.discharged_from_hospital_at) AS DATE) AS STAT_DATE,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(nb.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_MAIN m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.inpatient_encounter mie
ON nb.mother_encounter_id = mie.encounter_id
),
TMP_OBS_QCTAG_NEO_REC_02_DLV AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.SYS_SOID AS SYS_SOID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 37 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE37_FLAG,
    CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
OR mnb.birth_weight >= 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG
FROM TMP_OBS_QCTAG_NEO_REC_MAIN m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
INNER JOIN ods_win60.maternity_delivery md
ON nb.mother_encounter_id = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID
),
TMP_OBS_QCTAG_NEO_REC_99_FINAL AS (
SELECT
    CAST(b.STAT_DATE AS TIMESTAMP) AS BIRTH_AT,
    CASE 
WHEN COALESCE(dlv.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG,
    CASE 
WHEN COALESCE(dlv.GEST_WK_GE37_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS TERM_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_01_BASE b
LEFT JOIN TMP_OBS_QCTAG_NEO_REC_02_DLV dlv
ON b.ENCOUNTER_ID = dlv.ENCOUNTER_ID
AND b.SYS_SOID = dlv.SYS_SOID
AND b.HOSP_SCOPE_SOID = dlv.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.BIRTH_AT AS BIRTH_AT,
    f.LIVE_BIRTH_FLAG AS LIVE_BIRTH_FLAG,
    f.TERM_FLAG AS TERM_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OBS_QCTAG_NEO_REC_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.TERM_FLAG = '98175' AND TARGET_ROWS.LIVE_BIRTH_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.BIRTH_AT BETWEEN @kssj AND @jssj;
```
