# 医院感染管理医疗质量控制指标25-skills 四层脚本汇总

- 画布名称：医院感染管理医疗质量控制指标25-skills
- screen_id：498426919530614785
- 画布 ID：498426919530614786
- 可生成口径数量（原子/派生）：20
- 四层全部生成指标数量：14
- 生成时间：2026-12-08 00:00:19

## HSI03032869_1 实际执行手卫生时机数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032869_1 (实际执行手卫生时机数)
-- 表名：ads_hai_hh_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_hh_survey_pass_cnt) molecule_value from ads_hai_hh_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032869_1 (实际执行手卫生时机数)
-- 表名：DWS_HAI_HH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_HH_D.HH_SURVEY_PASS_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_HH_D DWS_HAI_HH_D
WHERE DWS_HAI_HH_D.IS_DEL = 0
  AND DWS_HAI_HH_D.OBSERVATION_TIME IS NOT NULL
  AND DWS_HAI_HH_D.OBSERVATION_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032869_1 (实际执行手卫生时机数)
-- 数据来源：从 DWS 表 DWS_HAI_HH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_HHM_CHECK.SURVEY_PASS_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_HHM_CHECK HAI_QCTAG_HHM_CHECK
  WHERE HAI_QCTAG_HHM_CHECK.IS_DEL = 0
  AND HAI_QCTAG_HHM_CHECK.CHECK_TIME IS NOT NULL
  AND HAI_QCTAG_HHM_CHECK.CHECK_TIME BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032869_1 (实际执行手卫生时机数)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_HHM_CHECK 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_HHM_CHECK_MAIN AS (
SELECT DISTINCT
    h.id AS HH_CHECK_ID
FROM ods_yg.hhm_check_info h

WHERE COALESCE(h.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_HHM_CHECK_01_CHK AS (
SELECT
    CAST(h.id AS VARCHAR(64)) AS HH_CHECK_ID,
    CAST(h.check_time AS TIMESTAMP) AS CHECK_TIME,
    h.result AS RESULT
FROM TMP_HAI_QCTAG_HHM_CHECK_MAIN m
INNER JOIN ods_yg.hhm_check_info h
ON h.id = m.hh_check_id
WHERE COALESCE(h.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_HHM_CHECK_03_FLAG AS (
SELECT
    c.hh_check_id AS HH_CHECK_ID,
    CAST(
CASE 
WHEN c.result = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS SURVEY_PASS_FLAG
FROM TMP_HAI_QCTAG_HHM_CHECK_01_CHK c
CROSS 
JOIN TMP_HAI_QCTAG_HHM_CHECK_00_CFG cfg
),
TMP_HAI_QCTAG_HHM_CHECK_04_RESULT AS (
SELECT
    c.check_time AS CHECK_TIME,
    f.survey_pass_flag AS SURVEY_PASS_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_HHM_CHECK_01_CHK c
INNER JOIN TMP_HAI_QCTAG_HHM_CHECK_03_FLAG f
ON f.hh_check_id = c.hh_check_id
),
TMP_HAI_QCTAG_HHM_CHECK_99_FINAL AS (
SELECT
    r.check_time AS CHECK_TIME,
    r.survey_pass_flag AS SURVEY_PASS_FLAG,
    r.is_del AS IS_DEL
FROM TMP_HAI_QCTAG_HHM_CHECK_04_RESULT r
),
TARGET_ROWS AS (
SELECT
    f.check_time AS CHECK_TIME,
    f.survey_pass_flag AS SURVEY_PASS_FLAG,
    f.is_del AS IS_DEL
FROM TMP_HAI_QCTAG_HHM_CHECK_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.SURVEY_PASS_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.CHECK_TIME IS NOT NULL
  AND TARGET_ROWS.CHECK_TIME BETWEEN @kssj AND @jssj;
```

## HSI03032870_1 应执行手卫生时机数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032870_1 (应执行手卫生时机数)
-- 表名：ads_hai_hh_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_hh_survey_execute_cnt) molecule_value from ads_hai_hh_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032870_1 (应执行手卫生时机数)
-- 表名：DWS_HAI_HH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_HH_D.HH_SURVEY_EXECUTE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_HH_D DWS_HAI_HH_D
WHERE DWS_HAI_HH_D.IS_DEL = 0
  AND DWS_HAI_HH_D.OBSERVATION_TIME IS NOT NULL
  AND DWS_HAI_HH_D.OBSERVATION_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032870_1 (应执行手卫生时机数)
-- 数据来源：从 DWS 表 DWS_HAI_HH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_HHM_CHECK.SURVEY_EXECUTE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_HHM_CHECK HAI_QCTAG_HHM_CHECK
  WHERE HAI_QCTAG_HHM_CHECK.IS_DEL = 0
  AND HAI_QCTAG_HHM_CHECK.CHECK_TIME IS NOT NULL
  AND HAI_QCTAG_HHM_CHECK.CHECK_TIME BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032870_1 (应执行手卫生时机数)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_HHM_CHECK 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_HHM_CHECK_MAIN AS (
SELECT DISTINCT
    h.id AS HH_CHECK_ID
FROM ods_yg.hhm_check_info h

WHERE COALESCE(h.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_HHM_CHECK_01_CHK AS (
SELECT
    CAST(h.id AS VARCHAR(64)) AS HH_CHECK_ID,
    CAST(h.check_time AS TIMESTAMP) AS CHECK_TIME,
    CAST(h.measure_code AS VARCHAR(256)) AS MEASURE_CODE
FROM TMP_HAI_QCTAG_HHM_CHECK_MAIN m
INNER JOIN ods_yg.hhm_check_info h
ON h.id = m.hh_check_id
WHERE COALESCE(h.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_HHM_CHECK_03_FLAG AS (
SELECT
    c.hh_check_id AS HH_CHECK_ID,
    CAST(
CASE
WHEN c.measure_code IN ('0025-001',
     '0025-002',
     '0025-003',
     '0025-004') 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS SURVEY_EXECUTE_FLAG
FROM TMP_HAI_QCTAG_HHM_CHECK_01_CHK c
CROSS 
JOIN TMP_HAI_QCTAG_HHM_CHECK_00_CFG cfg
),
TMP_HAI_QCTAG_HHM_CHECK_04_RESULT AS (
SELECT
    c.check_time AS CHECK_TIME,
    f.survey_execute_flag AS SURVEY_EXECUTE_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_HHM_CHECK_01_CHK c
INNER JOIN TMP_HAI_QCTAG_HHM_CHECK_03_FLAG f
ON f.hh_check_id = c.hh_check_id
),
TMP_HAI_QCTAG_HHM_CHECK_99_FINAL AS (
SELECT
    r.check_time AS CHECK_TIME,
    r.survey_execute_flag AS SURVEY_EXECUTE_FLAG,
    r.is_del AS IS_DEL
FROM TMP_HAI_QCTAG_HHM_CHECK_04_RESULT r
),
TARGET_ROWS AS (
SELECT
    f.check_time AS CHECK_TIME,
    f.survey_execute_flag AS SURVEY_EXECUTE_FLAG,
    f.is_del AS IS_DEL
FROM TMP_HAI_QCTAG_HHM_CHECK_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.SURVEY_EXECUTE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.CHECK_TIME IS NOT NULL
  AND TARGET_ROWS.CHECK_TIME BETWEEN @kssj AND @jssj;
```

## HSI03032871_1 医院感染新发病例例次数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032871_1 (医院感染新发病例例次数)
-- 表名：ads_hai_ics_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_ics_hai_case_cnt) molecule_value from ads_hai_ics_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032871_1 (医院感染新发病例例次数)
-- 表名：DWS_HAI_ICS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_ICS_D.HAI_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_ICS_D DWS_HAI_ICS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_ICS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_ICS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_ICS_D.IS_DEL = 0
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME IS NOT NULL
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032871_1 (医院感染新发病例例次数)
-- 数据来源：从 DWS 表 DWS_HAI_ICS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_CASE_RPT.HAI_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_CASE_RPT HAI_QCTAG_CASE_RPT
LEFT JOIN (
SELECT
        ENCOUNTER_ID,
        HOSP_SCOPE_SOID,
        SYS_SOID,
        CASE
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98175' THEN 1 ELSE 0 END) = 1 THEN '98175'
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98176' THEN 1 ELSE 0 END) = 1 THEN '98176'
            ELSE NULL
        END AS PRE_ETIOLOGY_FLAG
    FROM HAI_QCTAG_INP_ENC HAI_QCTAG_INP_ENC
    WHERE COALESCE(IS_DEL, 0) = 0
    GROUP BY ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID
) ENC ON ENC.ENCOUNTER_ID = HAI_QCTAG_CASE_RPT.ENCOUNTER_ID
    AND CAST(ENC.HOSP_SCOPE_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.HOSP_SCOPE_SOID AS varchar)
    AND CAST(ENC.SYS_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.SYS_SOID AS varchar)
  WHERE HAI_QCTAG_CASE_RPT.IS_DEL = 0
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032871_1 (医院感染新发病例例次数)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_CASE_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_CASE_RPT_MAIN AS (
SELECT DISTINCT
    f.id AS REPORT_FILL_MAIN_ID
FROM ods_yg.report_fill_main_info f

WHERE f.card_code = 'YG001'
AND f.card_status = 2
AND COALESCE(f.has_delete,
     0) = 0
AND COALESCE(f.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    COALESCE(
CAST(NULLIF(TRIM(MAX(d.value_name)),
     '') AS TIMESTAMP),
f.report_date
) AS PAT_INFECT_CONFIRM_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
LEFT JOIN ods_yg.report_fill_detail_info d
ON d.fill_main_id = f.id
AND d.column_name = 'PAT_INFECT_CONFIRM_DATE'
GROUP BY f.id,
     f.report_date
),
TMP_HAI_QCTAG_CASE_RPT_01_BASE AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    f.report_date AS REPORT_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
INNER JOIN ods_yg.report_infect_base_info b
ON b.fill_main_id = f.id
WHERE COALESCE(b.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_99_FINAL AS (
SELECT
    COALESCE(c.pat_infect_confirm_date,
     b.report_date) AS PAT_INFECT_CONFIRM_DATE,
    CAST('98175' AS VARCHAR(8)) AS HAI_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_01_BASE b
LEFT JOIN TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM c
ON c.report_fill_main_id = b.report_fill_main_id
),
TARGET_ROWS AS (
SELECT
    f.pat_infect_confirm_date AS PAT_INFECT_CONFIRM_DATE,
    f.hai_flag AS HAI_FLAG,
    f.is_del AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.HAI_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj;
```

## HSI03034358_1 在院占用床日数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034358_1 (在院占用床日数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select sum(occupancy_qty) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034358_1 (在院占用床日数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(DWS_INP_BED_SERVICE_NEW_D.OCCUPANCY_QTY) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03032873_1 新生儿医院感染新发病例例次数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032873_1 (新生儿医院感染新发病例例次数)
-- 表名：ads_hai_ics_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_ics_neo_case_cnt) molecule_value from ads_hai_ics_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032873_1 (新生儿医院感染新发病例例次数)
-- 表名：DWS_HAI_ICS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_ICS_D.HAI_FLAG = 1 AND DWS_HAI_ICS_D.NEO_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_ICS_D DWS_HAI_ICS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_ICS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_ICS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_ICS_D.IS_DEL = 0
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME IS NOT NULL
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032873_1 (新生儿医院感染新发病例例次数)
-- 数据来源：从 DWS 表 DWS_HAI_ICS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_CASE_RPT.HAI_FLAG = '98175' AND HAI_QCTAG_CASE_RPT.NEWBORN_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_CASE_RPT HAI_QCTAG_CASE_RPT
LEFT JOIN (
SELECT
        ENCOUNTER_ID,
        HOSP_SCOPE_SOID,
        SYS_SOID,
        CASE
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98175' THEN 1 ELSE 0 END) = 1 THEN '98175'
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98176' THEN 1 ELSE 0 END) = 1 THEN '98176'
            ELSE NULL
        END AS PRE_ETIOLOGY_FLAG
    FROM HAI_QCTAG_INP_ENC HAI_QCTAG_INP_ENC
    WHERE COALESCE(IS_DEL, 0) = 0
    GROUP BY ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID
) ENC ON ENC.ENCOUNTER_ID = HAI_QCTAG_CASE_RPT.ENCOUNTER_ID
    AND CAST(ENC.HOSP_SCOPE_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.HOSP_SCOPE_SOID AS varchar)
    AND CAST(ENC.SYS_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.SYS_SOID AS varchar)
  WHERE HAI_QCTAG_CASE_RPT.IS_DEL = 0
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032873_1 (新生儿医院感染新发病例例次数)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_CASE_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_CASE_RPT_MAIN AS (
SELECT DISTINCT
    f.id AS REPORT_FILL_MAIN_ID,
    CAST(f.visit_no AS VARCHAR(64)) AS VISIT_NO
FROM ods_yg.report_fill_main_info f

WHERE f.card_code = 'YG001'
AND f.card_status = 2
AND COALESCE(f.has_delete,
     0) = 0
AND COALESCE(f.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_04B_NEWBORN AS (
SELECT
    CAST(w.visit_no AS VARCHAR(64)) AS VISIT_NO,
    CAST('98175' AS VARCHAR(8)) AS NEWBORN_FLAG
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.inpat_baby_weight_info w
ON w.visit_no = m.visit_no
WHERE COALESCE(w.lake_del_flag,
     0) = 0
GROUP BY w.visit_no
),
TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    COALESCE(
CAST(NULLIF(TRIM(MAX(d.value_name)),
     '') AS TIMESTAMP),
f.report_date
) AS PAT_INFECT_CONFIRM_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
LEFT JOIN ods_yg.report_fill_detail_info d
ON d.fill_main_id = f.id
AND d.column_name = 'PAT_INFECT_CONFIRM_DATE'
GROUP BY f.id,
     f.report_date
),
TMP_HAI_QCTAG_CASE_RPT_01_BASE AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    CAST(f.visit_no AS VARCHAR(64)) AS ENCOUNTER_ID,
    f.report_date AS REPORT_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
INNER JOIN ods_yg.report_infect_base_info b
ON b.fill_main_id = f.id
WHERE COALESCE(b.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_99_FINAL AS (
SELECT
    COALESCE(nb.newborn_flag,
     '98176') AS NEWBORN_FLAG,
    COALESCE(c.pat_infect_confirm_date,
     b.report_date) AS PAT_INFECT_CONFIRM_DATE,
    CAST('98175' AS VARCHAR(8)) AS HAI_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_01_BASE b
LEFT JOIN TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM c
ON c.report_fill_main_id = b.report_fill_main_id
LEFT JOIN TMP_HAI_QCTAG_CASE_RPT_04B_NEWBORN nb
ON nb.visit_no = b.encounter_id
     hosp_scope_soid) 聚合成唯一一行，再按机构域精确关联；
),
TARGET_ROWS AS (
SELECT
    f.newborn_flag AS NEWBORN_FLAG,
    f.pat_infect_confirm_date AS PAT_INFECT_CONFIRM_DATE,
    f.hai_flag AS HAI_FLAG,
    f.is_del AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_99_FINAL f

SELECT SUM(CASE WHEN TARGET_ROWS.HAI_FLAG = '98175' AND TARGET_ROWS.NEWBORN_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj;
```

## HSI03032874_1 新生儿在院占用床日数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032874_1 (新生儿在院占用床日数)
-- 表名：ads_hai_bed_d
-- 生成方式：使用 sql_middle 原始口径

select sum(inp_days) molecule_value from ads_hai_bed_d a WHERE time_key between @kssj and @jssj AND neo_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032874_1 (新生儿在院占用床日数)
-- 表名：DWS_HAI_BED_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT sum(DWS_HAI_BED_D.INP_DAYS) DWS_VALUE
FROM ODR60.DWS_HAI_BED_D DWS_HAI_BED_D
WHERE DWS_HAI_BED_D.IS_DEL = 0
  AND DWS_HAI_BED_D.NEO_FLAG in (1)
  AND DWS_HAI_BED_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032874_1 (新生儿在院占用床日数)
-- 数据来源：从 DWS 表 DWS_HAI_BED_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT sum(T.INP_DAYS) HDW_VALUE
FROM (
SELECT
    HOSP_SCOPE_SOID,
    SYS_SOID,
    HOSPITAL_NO,
    SOURCE_ETL_TIME,
    SYS_DATA_SOURCE,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    SNAPSHOT_AT,
    ENCOUNTER_ID,
    PERSON_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    CENSUS_DATE,
    INP_DAYS,
    ACTUAL_BED_NO,
    BED_WARD_NAME,
    CVC_FLAG,
    CVC_DEVICE_FLAG,
    PICC_DEVICE_FLAG,
    PORT_DEVICE_FLAG,
    UMBILI_DEVICE_FLAG,
    VENTILATOR_FLAG,
    URINARY_CATHETER_FLAG,
    TRACHEAL_TUBE_FLAG,
    GASTRO_CATHETER_FLAG,
    GI_TUBE_FLAG,
    PHYSICAL_RESTRAINT_FLAG,
    NEO_FLAG,
    OPEN_BED_FLAG,
    BED_DAY_COUNT,
    CVC_DAY_COUNT,
    VENTILATOR_DAY_COUNT,
    URINARY_CATHETER_DAY_COUNT,
    HAI_PREVALENCE_FLAG
FROM (
SELECT
    HAI_QCTAG_PAT_REC.HOSP_SCOPE_SOID,
    HAI_QCTAG_PAT_REC.SYS_SOID,
    HAI_QCTAG_PAT_REC.HOSPITAL_SOID AS HOSPITAL_NO,
    COALESCE(HAI_QCTAG_PAT_REC.LOCAL_MODIFIED_AT, HAI_QCTAG_PAT_REC.LOCAL_CREATED_AT) AS SOURCE_ETL_TIME,
    HAI_QCTAG_PAT_REC.SYS_DATA_SOURCE,
    CAST(HAI_QCTAG_PAT_REC.IS_DEL AS NUMERIC(4,0)) AS IS_DEL,
    HAI_QCTAG_PAT_REC.CREATED_AT,
    HAI_QCTAG_PAT_REC.MODIFIED_AT,
    HAI_QCTAG_PAT_REC.DEPT_ID,
    HAI_QCTAG_PAT_REC.DEPT_NO,
    HAI_QCTAG_PAT_REC.DEPT_NAME,
    HAI_QCTAG_PAT_REC.REC_DATE AS SNAPSHOT_AT,
    HAI_QCTAG_PAT_REC.ENCOUNTER_ID,
    HAI_QCTAG_PAT_REC.PERSON_ID,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_CODE,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_NO,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_NAME,
    HAI_QCTAG_PAT_REC.CENSUS_DATE::DATE AS CENSUS_DATE,
    HAI_QCTAG_PAT_REC.INP_DAYS,
    HAI_QCTAG_PAT_REC.BED_NO AS ACTUAL_BED_NO,
    HAI_QCTAG_PAT_REC.WARD_NAME AS BED_WARD_NAME,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN 0 ELSE NULL END AS CVC_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN 0 ELSE NULL END AS CVC_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PICC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PICC_FLAG = '98176' THEN 0 ELSE NULL END AS PICC_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PORT_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PORT_FLAG = '98176' THEN 0 ELSE NULL END AS PORT_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.UVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.UVC_FLAG = '98176' THEN 0 ELSE NULL END AS UMBILI_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98176' THEN 0 ELSE NULL END AS VENTILATOR_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98176' THEN 0 ELSE NULL END AS URINARY_CATHETER_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.TRACHEAL_TUBE_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.TRACHEAL_TUBE_FLAG = '98176' THEN 0 ELSE NULL END AS TRACHEAL_TUBE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.GASTRIC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.GASTRIC_FLAG = '98176' THEN 0 ELSE NULL END AS GASTRO_CATHETER_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.ENTERAL_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.ENTERAL_FLAG = '98176' THEN 0 ELSE NULL END AS GI_TUBE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PHYSICAL_RESTRAINT_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PHYSICAL_RESTRAINT_FLAG = '98176' THEN 0 ELSE NULL END AS PHYSICAL_RESTRAINT_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.NEWBORN_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.NEWBORN_FLAG = '98176' THEN 0 ELSE NULL END AS NEO_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.OPEN_BED_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.OPEN_BED_FLAG = '98176' THEN 0 ELSE NULL END AS OPEN_BED_FLAG,
    CAST(1 AS NUMERIC(19,4)) AS BED_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS CVC_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS VENTILATOR_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS URINARY_CATHETER_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.HAI_PREV_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.HAI_PREV_FLAG = '98176' THEN 0 ELSE NULL END AS HAI_PREVALENCE_FLAG,
    ROW_NUMBER() OVER (PARTITION BY HAI_QCTAG_PAT_REC.ENCOUNTER_ID, HAI_QCTAG_PAT_REC.REC_DATE ORDER BY HAI_QCTAG_PAT_REC.MODIFIED_AT DESC) AS RN
FROM HAI_QCTAG_PAT_REC HAI_QCTAG_PAT_REC
) T
WHERE T.RN = 1
) T
  WHERE T.IS_DEL = 0
  AND T.NEO_FLAG in (1)
  AND T.SNAPSHOT_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 过滤条件字段映射失败：上一层 WHERE 条件引用的表 T 缺少 source_sql，无法投影到当前层字段，禁止猜测生成。条件：T.RN = 1

## HSI03032875_1 特定多重耐药菌医院感染例次数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032875_1 (特定多重耐药菌医院感染例次数)
-- 表名：ads_hai_ics_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_ics_mdro_case_cnt) molecule_value from ads_hai_ics_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032875_1 (特定多重耐药菌医院感染例次数)
-- 表名：DWS_HAI_ICS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_ICS_D.MDRO_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_ICS_D DWS_HAI_ICS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_ICS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_ICS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_ICS_D.IS_DEL = 0
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME IS NOT NULL
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032875_1 (特定多重耐药菌医院感染例次数)
-- 数据来源：从 DWS 表 DWS_HAI_ICS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_CASE_RPT.MDRO_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_CASE_RPT HAI_QCTAG_CASE_RPT
LEFT JOIN (
SELECT
        ENCOUNTER_ID,
        HOSP_SCOPE_SOID,
        SYS_SOID,
        CASE
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98175' THEN 1 ELSE 0 END) = 1 THEN '98175'
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98176' THEN 1 ELSE 0 END) = 1 THEN '98176'
            ELSE NULL
        END AS PRE_ETIOLOGY_FLAG
    FROM HAI_QCTAG_INP_ENC HAI_QCTAG_INP_ENC
    WHERE COALESCE(IS_DEL, 0) = 0
    GROUP BY ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID
) ENC ON ENC.ENCOUNTER_ID = HAI_QCTAG_CASE_RPT.ENCOUNTER_ID
    AND CAST(ENC.HOSP_SCOPE_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.HOSP_SCOPE_SOID AS varchar)
    AND CAST(ENC.SYS_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.SYS_SOID AS varchar)
  WHERE HAI_QCTAG_CASE_RPT.IS_DEL = 0
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032875_1 (特定多重耐药菌医院感染例次数)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_CASE_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_CASE_RPT_MAIN AS (
SELECT DISTINCT
    f.id AS REPORT_FILL_MAIN_ID
FROM ods_yg.report_fill_main_info f

WHERE f.card_code = 'YG001'
AND f.card_status = 2
AND COALESCE(f.has_delete,
     0) = 0
AND COALESCE(f.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    COALESCE(
CAST(NULLIF(TRIM(MAX(d.value_name)),
     '') AS TIMESTAMP),
f.report_date
) AS PAT_INFECT_CONFIRM_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
LEFT JOIN ods_yg.report_fill_detail_info d
ON d.fill_main_id = f.id
AND d.column_name = 'PAT_INFECT_CONFIRM_DATE'
GROUP BY f.id,
     f.report_date
),
TMP_HAI_QCTAG_CASE_RPT_01_BASE AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    f.report_date AS REPORT_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
INNER JOIN ods_yg.report_infect_base_info b
ON b.fill_main_id = f.id
WHERE COALESCE(b.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_03_MDRO_RAW AS (
SELECT DISTINCT
    CAST(l.fill_main_id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    CAST(
CASE 
WHEN mr.resis_mechan_name LIKE '%耐甲氧西林%'
AND mr.bacteria_name LIKE '%葡萄球%' 
THEN 1 
ELSE 0 
END AS SMALLINT) AS MRSA_HIT,
    CAST(
CASE
WHEN mr.resis_mechan_name LIKE '%耐万古霉素%肠球%'
AND (mr.bacteria_name LIKE '%屎肠球菌%' 
OR mr.bacteria_name LIKE '%粪肠球菌%')
THEN 1
ELSE 0
END AS SMALLINT
) AS VRE_HIT,
    CAST(
CASE 
WHEN mr.resis_mechan_name LIKE '%耐碳青%烯%肺炎克雷伯%'
OR (mr.resis_mechan_name LIKE '%耐碳青%烯%'
AND mr.bacteria_name LIKE '%肺炎克雷伯%')
THEN 1 
ELSE 0 
END AS SMALLINT) AS CRKP_HIT,
    CAST(
CASE 
WHEN mr.resis_mechan_name LIKE '%耐碳青%烯%大肠埃希%'
OR (mr.resis_mechan_name LIKE '%耐碳青%烯%'
AND mr.bacteria_name LIKE '%大肠埃希%')
THEN 1 
ELSE 0 
END AS SMALLINT) AS CREC_HIT,
    CAST(
CASE 
WHEN mr.resis_mechan_name LIKE '%耐碳青%烯%铜绿假单胞%'
OR (mr.resis_mechan_name LIKE '%耐碳青%烯%'
AND mr.bacteria_name LIKE '%铜绿假单胞%')
THEN 1 
ELSE 0 
END AS SMALLINT) AS CRPA_HIT,
    CAST(
CASE 
WHEN mr.resis_mechan_name LIKE '%耐碳青%烯%鲍曼不动杆%'
OR (mr.resis_mechan_name LIKE '%耐碳青%烯%'
AND mr.bacteria_name LIKE '%鲍曼不动杆%')
THEN 1 
ELSE 0 
END AS SMALLINT) AS CRAB_HIT
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_infect_lis_info l
ON l.fill_main_id = m.report_fill_main_id
INNER JOIN ods_yg.inpat_microbial_result_record mr
ON mr.hospital_soid = l.hospital_soid
AND mr.visit_no = l.visit_no
AND mr.bacteria_code = l.bacteria_code
AND mr.apply_num = l.apply_num_unique
WHERE COALESCE(l.lake_del_flag,
     0) = 0
AND COALESCE(mr.lake_del_flag,
     0) = 0
AND COALESCE(mr.resis_mechan_name,
     '') <> ''
),
TMP_HAI_QCTAG_CASE_RPT_04_MDRO AS (
SELECT
    r.report_fill_main_id AS REPORT_FILL_MAIN_ID,
    CAST(
CASE 
WHEN MAX(GREATEST(r.mrsa_hit,
     r.vre_hit,
     r.crkp_hit,
     r.crec_hit,
     r.crpa_hit,
     r.crab_hit)) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS MDRO_FLAG
FROM TMP_HAI_QCTAG_CASE_RPT_03_MDRO_RAW r
GROUP BY r.report_fill_main_id
),
TMP_HAI_QCTAG_CASE_RPT_99_FINAL AS (
SELECT
    COALESCE(c.pat_infect_confirm_date,
     b.report_date) AS PAT_INFECT_CONFIRM_DATE,
    COALESCE(md.mdro_flag,
     '98176') AS MDRO_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_01_BASE b
LEFT JOIN TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM c
ON c.report_fill_main_id = b.report_fill_main_id
LEFT JOIN TMP_HAI_QCTAG_CASE_RPT_04_MDRO md
ON md.report_fill_main_id = b.report_fill_main_id
),
TARGET_ROWS AS (
SELECT
    f.pat_infect_confirm_date AS PAT_INFECT_CONFIRM_DATE,
    f.mdro_flag AS MDRO_FLAG,
    f.is_del AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.MDRO_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj;
```

## HSI03034358_1 在院占用床日数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034358_1 (在院占用床日数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select sum(occupancy_qty) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034358_1 (在院占用床日数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(DWS_INP_BED_SERVICE_NEW_D.OCCUPANCY_QTY) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03032876_1 联合使用重点抗菌药物治疗前送检出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032876_1 (联合使用重点抗菌药物治疗前送检出院人次)
-- 表名：ads_hai_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_dis_pre_etiol_send_pat_cnt) molecule_value from ads_hai_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032876_1 (联合使用重点抗菌药物治疗前送检出院人次)
-- 表名：DWS_HAI_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_DIS_D.PRE_TREATMENT_ETIOLOGY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_DIS_D DWS_HAI_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_DIS_D.IS_DEL = 0
  AND DWS_HAI_DIS_D.DISCHARGED_AT IS NOT NULL
  AND DWS_HAI_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032876_1 (联合使用重点抗菌药物治疗前送检出院人次)
-- 数据来源：从 DWS 表 DWS_HAI_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_INP_ENC.PRE_ETIOLOGY_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_INP_ENC HAI_QCTAG_INP_ENC
  WHERE HAI_QCTAG_INP_ENC.IS_DEL = 0
  AND HAI_QCTAG_INP_ENC.DISCHARGE_AT IS NOT NULL
  AND HAI_QCTAG_INP_ENC.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032876_1 (联合使用重点抗菌药物治疗前送检出院人次)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_INP_ENC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_INP_ENC_MAIN AS (
SELECT DISTINCT
    CAST(v.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
    CAST(v.hosp_id AS VARCHAR(64)) AS HOSPITAL_SOID
FROM ods_ygjck.hmdb_patient_visit v

WHERE COALESCE(v.lake_del_flag,
     0) = 0
AND v.in_hosp_at IS NOT NULL
),
TMP_HAI_QCTAG_INP_ENC_01_VISIT AS (
SELECT
    CAST(v.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
    v.out_hosp_at AS DISCHARGE_AT
FROM TMP_HAI_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_ygjck.hmdb_patient_visit v
ON v.encounter_id = m.encounter_id
),
TMP_HAI_QCTAG_INP_ENC_05A_KEY_ABX_RAW AS (
SELECT
    CAST(a.visit_no AS VARCHAR(64)) AS ENCOUNTER_ID,
    CAST(a.record_date AS DATE) AS USE_DATE,
    CASE
WHEN a.name LIKE '%去甲万古霉素%' 
THEN NULL
WHEN a.name LIKE '%亚胺培南%' 
THEN 'IMP'
WHEN a.name LIKE '%美罗培南%' 
THEN 'MEP'
WHEN a.name LIKE '%帕尼培南%' 
THEN 'PAP'
WHEN a.name LIKE '%比阿培南%' 
THEN 'BIP'
WHEN a.name LIKE '%厄他培南%' 
THEN 'ETP'
WHEN a.name LIKE '%万古霉素%' 
THEN 'VAN'
WHEN a.name LIKE '%替考拉宁%' 
THEN 'TEC'
WHEN a.name LIKE '%替加环素%' 
THEN 'TGC'
WHEN a.name LIKE '%奥玛环素%' 
OR a.name LIKE '%奥马环素%' 
THEN 'OMC'
WHEN a.name LIKE '%依拉环素%' 
THEN 'ERA'
WHEN a.name LIKE '%利奈唑胺%' 
THEN 'LZD'
WHEN a.name LIKE '%特地唑胺%' 
THEN 'TZD'
WHEN a.name LIKE '%康替唑胺%' 
THEN 'CZD'
WHEN a.name LIKE '%多黏菌素B%' 
OR a.name LIKE '%多粘菌素B%' 
THEN 'PMB'
WHEN a.name LIKE '%甲磺酸%' 
AND (a.name LIKE '%多黏菌素%' 
OR a.name LIKE '%多粘菌素%'
OR a.name LIKE '%黏菌素%' 
OR a.name LIKE '%粘菌素%') 
THEN 'CMS'
WHEN a.name LIKE '%黏菌素%' 
OR a.name LIKE '%粘菌素%' 
THEN 'COL'
WHEN a.name LIKE '%头孢哌酮%' 
AND a.name LIKE '%舒巴坦%' 
THEN 'CFP-SBT'
WHEN a.name LIKE '%头孢他啶%' 
AND a.name LIKE '%阿维巴坦%' 
THEN 'CAZ-AVI'
WHEN a.name LIKE '%哌拉西林%' 
AND a.name LIKE '%他唑巴坦%' 
THEN 'TZP'
WHEN a.name LIKE '%伏立康唑%' 
THEN 'VRC'
WHEN a.name LIKE '%泊沙康唑%' 
THEN 'PSC'
WHEN a.name LIKE '%艾莎康唑%' 
OR a.name LIKE '%艾沙康唑%' 
THEN 'ISC'
WHEN a.name LIKE '%卡泊芬净%' 
THEN 'CAS'
WHEN a.name LIKE '%米卡芬净%' 
THEN 'MCF'
WHEN a.name LIKE '%两性霉素%' 
THEN 'AMB'
END AS MBZ_CD,
    CAST(COALESCE(a.before_use_antibiosis_submit_flag,
     0) AS INTEGER) AS SUBMIT_FLAG
FROM TMP_HAI_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_yg.inpat_record_antibiosis_medicine_use_info a
ON a.visit_no = m.encounter_id
AND a.hospital_soid = m.hospital_soid
WHERE COALESCE(a.lake_del_flag,
     0) = 0
AND a.purpose = 1
AND a.usage_name IN ('口服',
     '鼻饲',
'静滴',
     '静点',
     '静推',
     '静注',
     '静脉输注',
     '泵入',
'静脉滴注',
     '静脉注射',
'肌注',
     '肌肉注射',
     '肌内注射',
'皮下',
     '皮下注射')
AND a.record_date IS NOT NULL
),
TMP_HAI_QCTAG_INP_ENC_05B_KEY_ABX_DAY AS (
SELECT
    r.encounter_id AS ENCOUNTER_ID,
    CAST(COUNT(DISTINCT r.mbz_cd) AS INTEGER) AS MBZ_KIND_CNT,
    CAST(MAX(r.submit_flag) AS INTEGER) AS SUBMIT_MAX
FROM TMP_HAI_QCTAG_INP_ENC_05A_KEY_ABX_RAW r
WHERE r.mbz_cd IS NOT NULL
GROUP BY r.encounter_id,
     r.use_date
),
TMP_HAI_QCTAG_INP_ENC_07_PRE_ETIOLOGY AS (
SELECT
    d.encounter_id AS ENCOUNTER_ID,
    CAST(
CASE
WHEN MAX(
CASE 
WHEN d.mbz_kind_cnt >= 2 
AND d.submit_max = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS PRE_ETIOLOGY_FLAG
FROM TMP_HAI_QCTAG_INP_ENC_05B_KEY_ABX_DAY d
GROUP BY d.encounter_id
),
TMP_HAI_QCTAG_INP_ENC_99_FINAL AS (
SELECT
    v.discharge_at AS DISCHARGE_AT,
    COALESCE(pe.pre_etiology_flag,
     '98176') AS PRE_ETIOLOGY_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_INP_ENC_MAIN m
INNER JOIN TMP_HAI_QCTAG_INP_ENC_01_VISIT v
ON v.encounter_id = m.encounter_id
LEFT JOIN TMP_HAI_QCTAG_INP_ENC_07_PRE_ETIOLOGY pe
ON pe.encounter_id = v.encounter_id
),
TARGET_ROWS AS (
SELECT
    discharge_at AS DISCHARGE_AT,
    pre_etiology_flag AS PRE_ETIOLOGY_FLAG,
    is_del AS IS_DEL
FROM TMP_HAI_QCTAG_INP_ENC_99_FINAL
)
SELECT SUM(CASE WHEN TARGET_ROWS.PRE_ETIOLOGY_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03032877_1 联合使用重点抗菌药物治疗出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032877_1 (联合使用重点抗菌药物治疗出院人次)
-- 表名：ads_hai_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_dis_combined_key_abx_pat_cnt) molecule_value from ads_hai_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032877_1 (联合使用重点抗菌药物治疗出院人次)
-- 表名：DWS_HAI_DIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_DIS_D.COMBINED_KEY_ABX_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_DIS_D DWS_HAI_DIS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_DIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_DIS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_DIS_D.IS_DEL = 0
  AND DWS_HAI_DIS_D.DISCHARGED_AT IS NOT NULL
  AND DWS_HAI_DIS_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032877_1 (联合使用重点抗菌药物治疗出院人次)
-- 数据来源：从 DWS 表 DWS_HAI_DIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_INP_ENC.KEY_ABX_COMBI_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_INP_ENC HAI_QCTAG_INP_ENC
  WHERE HAI_QCTAG_INP_ENC.IS_DEL = 0
  AND HAI_QCTAG_INP_ENC.DISCHARGE_AT IS NOT NULL
  AND HAI_QCTAG_INP_ENC.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032877_1 (联合使用重点抗菌药物治疗出院人次)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_INP_ENC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_INP_ENC_MAIN AS (
SELECT DISTINCT
    CAST(v.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
    CAST(v.hosp_id AS VARCHAR(64)) AS HOSPITAL_SOID
FROM ods_ygjck.hmdb_patient_visit v

WHERE COALESCE(v.lake_del_flag,
     0) = 0
AND v.in_hosp_at IS NOT NULL
),
TMP_HAI_QCTAG_INP_ENC_01_VISIT AS (
SELECT
    CAST(v.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
    v.out_hosp_at AS DISCHARGE_AT
FROM TMP_HAI_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_ygjck.hmdb_patient_visit v
ON v.encounter_id = m.encounter_id
),
TMP_HAI_QCTAG_INP_ENC_05A_KEY_ABX_RAW AS (
SELECT
    CAST(a.visit_no AS VARCHAR(64)) AS ENCOUNTER_ID,
    CAST(a.record_date AS DATE) AS USE_DATE,
    CASE
WHEN a.name LIKE '%去甲万古霉素%' 
THEN NULL
WHEN a.name LIKE '%亚胺培南%' 
THEN 'IMP'
WHEN a.name LIKE '%美罗培南%' 
THEN 'MEP'
WHEN a.name LIKE '%帕尼培南%' 
THEN 'PAP'
WHEN a.name LIKE '%比阿培南%' 
THEN 'BIP'
WHEN a.name LIKE '%厄他培南%' 
THEN 'ETP'
WHEN a.name LIKE '%万古霉素%' 
THEN 'VAN'
WHEN a.name LIKE '%替考拉宁%' 
THEN 'TEC'
WHEN a.name LIKE '%替加环素%' 
THEN 'TGC'
WHEN a.name LIKE '%奥玛环素%' 
OR a.name LIKE '%奥马环素%' 
THEN 'OMC'
WHEN a.name LIKE '%依拉环素%' 
THEN 'ERA'
WHEN a.name LIKE '%利奈唑胺%' 
THEN 'LZD'
WHEN a.name LIKE '%特地唑胺%' 
THEN 'TZD'
WHEN a.name LIKE '%康替唑胺%' 
THEN 'CZD'
WHEN a.name LIKE '%多黏菌素B%' 
OR a.name LIKE '%多粘菌素B%' 
THEN 'PMB'
WHEN a.name LIKE '%甲磺酸%' 
AND (a.name LIKE '%多黏菌素%' 
OR a.name LIKE '%多粘菌素%'
OR a.name LIKE '%黏菌素%' 
OR a.name LIKE '%粘菌素%') 
THEN 'CMS'
WHEN a.name LIKE '%黏菌素%' 
OR a.name LIKE '%粘菌素%' 
THEN 'COL'
WHEN a.name LIKE '%头孢哌酮%' 
AND a.name LIKE '%舒巴坦%' 
THEN 'CFP-SBT'
WHEN a.name LIKE '%头孢他啶%' 
AND a.name LIKE '%阿维巴坦%' 
THEN 'CAZ-AVI'
WHEN a.name LIKE '%哌拉西林%' 
AND a.name LIKE '%他唑巴坦%' 
THEN 'TZP'
WHEN a.name LIKE '%伏立康唑%' 
THEN 'VRC'
WHEN a.name LIKE '%泊沙康唑%' 
THEN 'PSC'
WHEN a.name LIKE '%艾莎康唑%' 
OR a.name LIKE '%艾沙康唑%' 
THEN 'ISC'
WHEN a.name LIKE '%卡泊芬净%' 
THEN 'CAS'
WHEN a.name LIKE '%米卡芬净%' 
THEN 'MCF'
WHEN a.name LIKE '%两性霉素%' 
THEN 'AMB'
END AS MBZ_CD
FROM TMP_HAI_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_yg.inpat_record_antibiosis_medicine_use_info a
ON a.visit_no = m.encounter_id
AND a.hospital_soid = m.hospital_soid
WHERE COALESCE(a.lake_del_flag,
     0) = 0
AND a.purpose = 1
AND a.usage_name IN ('口服',
     '鼻饲',
'静滴',
     '静点',
     '静推',
     '静注',
     '静脉输注',
     '泵入',
'静脉滴注',
     '静脉注射',
'肌注',
     '肌肉注射',
     '肌内注射',
'皮下',
     '皮下注射')
AND a.record_date IS NOT NULL
),
TMP_HAI_QCTAG_INP_ENC_05B_KEY_ABX_DAY AS (
SELECT
    r.encounter_id AS ENCOUNTER_ID,
    CAST(COUNT(DISTINCT r.mbz_cd) AS INTEGER) AS MBZ_KIND_CNT
FROM TMP_HAI_QCTAG_INP_ENC_05A_KEY_ABX_RAW r
WHERE r.mbz_cd IS NOT NULL
GROUP BY r.encounter_id,
     r.use_date
),
TMP_HAI_QCTAG_INP_ENC_06_KEY_ABX_COMBI AS (
SELECT
    d.encounter_id AS ENCOUNTER_ID,
    CAST(
CASE
WHEN MAX(
CASE 
WHEN d.mbz_kind_cnt >= 2 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS KEY_ABX_COMBI_FLAG
FROM TMP_HAI_QCTAG_INP_ENC_05B_KEY_ABX_DAY d
GROUP BY d.encounter_id
),
TMP_HAI_QCTAG_INP_ENC_99_FINAL AS (
SELECT
    v.discharge_at AS DISCHARGE_AT,
    COALESCE(kc.key_abx_combi_flag,
     '98176') AS KEY_ABX_COMBI_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_INP_ENC_MAIN m
INNER JOIN TMP_HAI_QCTAG_INP_ENC_01_VISIT v
ON v.encounter_id = m.encounter_id
LEFT JOIN TMP_HAI_QCTAG_INP_ENC_06_KEY_ABX_COMBI kc
ON kc.encounter_id = v.encounter_id
),
TARGET_ROWS AS (
SELECT
    discharge_at AS DISCHARGE_AT,
    key_abx_combi_flag AS KEY_ABX_COMBI_FLAG,
    is_del AS IS_DEL
FROM TMP_HAI_QCTAG_INP_ENC_99_FINAL
)
SELECT SUM(CASE WHEN TARGET_ROWS.KEY_ABX_COMBI_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03032878_1 预防性使用抗菌药物的Ⅰ类切口手术台次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032878_1 (预防性使用抗菌药物的Ⅰ类切口手术台次)
-- 表名：ads_hai_oper_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_oper_abx_prev_pat_cnt) molecule_value from ads_hai_oper_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032878_1 (预防性使用抗菌药物的Ⅰ类切口手术台次)
-- 表名：DWS_HAI_OPER_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_OPER_D.CW1_FLAG = 1 AND DWS_HAI_OPER_D.ABX_PREVENTION_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_OPER_D DWS_HAI_OPER_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_OPER_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_OPER_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_OPER_D.IS_DEL = 0
  AND DWS_HAI_OPER_D.OPER_START_AT IS NOT NULL
  AND DWS_HAI_OPER_D.OPER_START_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032878_1 (预防性使用抗菌药物的Ⅰ类切口手术台次)
-- 数据来源：从 DWS 表 DWS_HAI_OPER_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_INP_OPER.CW1_FLAG = '98175' AND HAI_QCTAG_INP_OPER.ABX_PREVENT_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_INP_OPER HAI_QCTAG_INP_OPER
  WHERE HAI_QCTAG_INP_OPER.IS_DEL = 0
  AND HAI_QCTAG_INP_OPER.SURG_START_AT IS NOT NULL
  AND HAI_QCTAG_INP_OPER.SURG_START_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032878_1 (预防性使用抗菌药物的Ⅰ类切口手术台次)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_INP_OPER 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_INP_OPER_MAIN AS (
SELECT DISTINCT
    CAST(o.operation_num AS VARCHAR(64)) AS OPERATION_NUM,
    CAST(o.visit_no AS VARCHAR(64)) AS VISIT_NO,
    CAST(o.hospital_soid AS VARCHAR(64)) AS HOSPITAL_SOID
FROM ods_yg.inpat_operation_info_final o

WHERE COALESCE(o.lake_del_flag,
     0) = 0
AND o.data_source IN (1,
     2)
AND COALESCE(o.operation_num,
     '') <> ''
AND COALESCE(o.visit_no,
     '') <> ''
),
TMP_HAI_QCTAG_INP_OPER_01_BASE AS (
SELECT
    CAST(o.operation_num AS VARCHAR(64)) AS OPERATION_NUM,
    CAST(o.visit_no AS VARCHAR(64)) AS VISIT_NO,
    o.begin_date AS SURG_START_AT,
    o.end_date AS SURG_END_AT,
    CAST(
CASE
WHEN o.incision = '0076-001' 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS CW1_FLAG
FROM TMP_HAI_QCTAG_INP_OPER_MAIN m
INNER JOIN ods_yg.inpat_operation_info_final o
ON o.operation_num = m.operation_num
AND o.visit_no = m.visit_no
WHERE COALESCE(o.lake_del_flag,
     0) = 0
AND o.data_source IN (1,
     2)
),
TMP_HAI_QCTAG_INP_OPER_03_ABX AS (
SELECT
    m.operation_num AS OPERATION_NUM,
    m.visit_no AS VISIT_NO,
    CAST('98175' AS VARCHAR(8)) AS ABX_PREVENT_FLAG
FROM TMP_HAI_QCTAG_INP_OPER_MAIN m
INNER JOIN TMP_HAI_QCTAG_INP_OPER_01_BASE b
ON b.operation_num = m.operation_num
AND b.visit_no = m.visit_no
INNER JOIN ods_yg.inpat_record_antibiosis_medicine_use_info a
ON a.visit_no = m.visit_no
AND a.hospital_soid = m.hospital_soid
AND a.operation_flag = 1
AND b.surg_start_at IS NOT NULL
AND (
(
a.operation_begin IS NOT NULL
AND a.operation_begin >= b.surg_start_at - INTERVAL '1 hour'
AND a.operation_begin <= b.surg_start_at + INTERVAL '1 hour'
)
OR
(
a.operation_begin IS NULL
AND COALESCE(a.order_begin_date,
     a.execution_date,
     a.record_date)
>= b.surg_start_at - INTERVAL '3 hours'
AND COALESCE(a.order_begin_date,
     a.execution_date,
     a.record_date)
<= COALESCE(b.surg_end_at,
     b.surg_start_at) + INTERVAL '3 hours'
)
)
WHERE COALESCE(a.lake_del_flag,
     0) = 0
AND a.purpose = 2
GROUP BY m.operation_num,
     m.visit_no
),
TMP_HAI_QCTAG_INP_OPER_99_FINAL AS (
SELECT
    b.surg_start_at AS SURG_START_AT,
    COALESCE(b.cw1_flag,
     '98176') AS CW1_FLAG,
    COALESCE(abx.abx_prevent_flag,
     '98176') AS ABX_PREVENT_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_INP_OPER_MAIN m
INNER JOIN TMP_HAI_QCTAG_INP_OPER_01_BASE b
ON b.operation_num = m.operation_num
AND b.visit_no = m.visit_no
LEFT JOIN TMP_HAI_QCTAG_INP_OPER_03_ABX abx
ON abx.operation_num = b.operation_num
AND abx.visit_no = b.visit_no
),
TARGET_ROWS AS (
SELECT
    surg_start_at AS SURG_START_AT,
    cw1_flag AS CW1_FLAG,
    abx_prevent_flag AS ABX_PREVENT_FLAG,
    is_del AS IS_DEL
FROM TMP_HAI_QCTAG_INP_OPER_99_FINAL
)
SELECT SUM(CASE WHEN TARGET_ROWS.CW1_FLAG = '98175' AND TARGET_ROWS.ABX_PREVENT_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.SURG_START_AT IS NOT NULL
  AND TARGET_ROWS.SURG_START_AT BETWEEN @kssj AND @jssj;
```

## HSI03032879_1 Ⅰ类切口手术台次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032879_1 (Ⅰ类切口手术台次)
-- 表名：ads_hai_oper_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_oper_cw1_pat_cnt) molecule_value from ads_hai_oper_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032879_1 (Ⅰ类切口手术台次)
-- 表名：DWS_HAI_OPER_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_OPER_D.CW1_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_OPER_D DWS_HAI_OPER_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_OPER_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_OPER_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_OPER_D.IS_DEL = 0
  AND DWS_HAI_OPER_D.OPER_START_AT IS NOT NULL
  AND DWS_HAI_OPER_D.OPER_START_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032879_1 (Ⅰ类切口手术台次)
-- 数据来源：从 DWS 表 DWS_HAI_OPER_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_INP_OPER.CW1_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_INP_OPER HAI_QCTAG_INP_OPER
  WHERE HAI_QCTAG_INP_OPER.IS_DEL = 0
  AND HAI_QCTAG_INP_OPER.SURG_START_AT IS NOT NULL
  AND HAI_QCTAG_INP_OPER.SURG_START_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032879_1 (Ⅰ类切口手术台次)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_INP_OPER 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_INP_OPER_MAIN AS (
SELECT DISTINCT
    CAST(o.operation_num AS VARCHAR(64)) AS OPERATION_NUM,
    CAST(o.visit_no AS VARCHAR(64)) AS VISIT_NO
FROM ods_yg.inpat_operation_info_final o

WHERE COALESCE(o.lake_del_flag,
     0) = 0
AND o.data_source IN (1,
     2)
AND COALESCE(o.operation_num,
     '') <> ''
AND COALESCE(o.visit_no,
     '') <> ''
),
TMP_HAI_QCTAG_INP_OPER_01_BASE AS (
SELECT
    CAST(o.operation_num AS VARCHAR(64)) AS OPERATION_NUM,
    CAST(o.visit_no AS VARCHAR(64)) AS VISIT_NO,
    o.begin_date AS SURG_START_AT,
    CAST(
CASE
WHEN o.incision = '0076-001' 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS CW1_FLAG
FROM TMP_HAI_QCTAG_INP_OPER_MAIN m
INNER JOIN ods_yg.inpat_operation_info_final o
ON o.operation_num = m.operation_num
AND o.visit_no = m.visit_no
WHERE COALESCE(o.lake_del_flag,
     0) = 0
AND o.data_source IN (1,
     2)
),
TMP_HAI_QCTAG_INP_OPER_99_FINAL AS (
SELECT
    b.surg_start_at AS SURG_START_AT,
    COALESCE(b.cw1_flag,
     '98176') AS CW1_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_INP_OPER_MAIN m
INNER JOIN TMP_HAI_QCTAG_INP_OPER_01_BASE b
ON b.operation_num = m.operation_num
AND b.visit_no = m.visit_no
),
TARGET_ROWS AS (
SELECT
    surg_start_at AS SURG_START_AT,
    cw1_flag AS CW1_FLAG,
    is_del AS IS_DEL
FROM TMP_HAI_QCTAG_INP_OPER_99_FINAL
)
SELECT SUM(CASE WHEN TARGET_ROWS.CW1_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.SURG_START_AT IS NOT NULL
  AND TARGET_ROWS.SURG_START_AT BETWEEN @kssj AND @jssj;
```

## HSI03032880_1 Ⅰ类切口手术部位感染台次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032880_1 (Ⅰ类切口手术部位感染台次)
-- 表名：ads_hai_oper_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_oper_ssi_pat_cnt) molecule_value from ads_hai_oper_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032880_1 (Ⅰ类切口手术部位感染台次)
-- 表名：DWS_HAI_OPER_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_OPER_D.SSI_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_OPER_D DWS_HAI_OPER_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_OPER_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_OPER_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_OPER_D.IS_DEL = 0
  AND DWS_HAI_OPER_D.OPER_START_AT IS NOT NULL
  AND DWS_HAI_OPER_D.OPER_START_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032880_1 (Ⅰ类切口手术部位感染台次)
-- 数据来源：从 DWS 表 DWS_HAI_OPER_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_INP_OPER.INFECTED_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_INP_OPER HAI_QCTAG_INP_OPER
  WHERE HAI_QCTAG_INP_OPER.IS_DEL = 0
  AND HAI_QCTAG_INP_OPER.SURG_START_AT IS NOT NULL
  AND HAI_QCTAG_INP_OPER.SURG_START_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032880_1 (Ⅰ类切口手术部位感染台次)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_INP_OPER 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_INP_OPER_MAIN AS (
SELECT DISTINCT
    CAST(o.operation_num AS VARCHAR(64)) AS OPERATION_NUM,
    CAST(o.visit_no AS VARCHAR(64)) AS VISIT_NO
FROM ods_yg.inpat_operation_info_final o

WHERE COALESCE(o.lake_del_flag,
     0) = 0
AND o.data_source IN (1,
     2)
AND COALESCE(o.operation_num,
     '') <> ''
AND COALESCE(o.visit_no,
     '') <> ''
),
TMP_HAI_QCTAG_INP_OPER_01_BASE AS (
SELECT
    CAST(o.operation_num AS VARCHAR(64)) AS OPERATION_NUM,
    CAST(o.visit_no AS VARCHAR(64)) AS VISIT_NO,
    o.begin_date AS SURG_START_AT
FROM TMP_HAI_QCTAG_INP_OPER_MAIN m
INNER JOIN ods_yg.inpat_operation_info_final o
ON o.operation_num = m.operation_num
AND o.visit_no = m.visit_no
WHERE COALESCE(o.lake_del_flag,
     0) = 0
AND o.data_source IN (1,
     2)
),
TMP_HAI_QCTAG_INP_OPER_02_INFECT AS (
SELECT DISTINCT
    CAST(r.operation_num AS VARCHAR(64)) AS OPERATION_NUM,
    CAST(r.visit_no AS VARCHAR(64)) AS VISIT_NO,
    CAST('98175' AS VARCHAR(8)) AS INFECTED_FLAG
FROM TMP_HAI_QCTAG_INP_OPER_MAIN m
INNER JOIN ods_yg.report_infect_operation_info r
ON r.operation_num = m.operation_num
AND r.visit_no = m.visit_no
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = r.fill_main_id
INNER JOIN ods_yg.report_infect_base_info b
ON b.fill_main_id = f.id
WHERE f.card_code = 'YG001'
AND f.card_status = 2
AND COALESCE(f.has_delete,
     0) = 0
AND COALESCE(f.lake_del_flag,
     0) = 0
AND COALESCE(r.lake_del_flag,
     0) = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND b.pat_infect_part_code IN ('007001',
     '007002',
     '007003')
),
TMP_HAI_QCTAG_INP_OPER_99_FINAL AS (
SELECT
    b.surg_start_at AS SURG_START_AT,
    COALESCE(inf.infected_flag,
     '98176') AS INFECTED_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_INP_OPER_MAIN m
INNER JOIN TMP_HAI_QCTAG_INP_OPER_01_BASE b
ON b.operation_num = m.operation_num
AND b.visit_no = m.visit_no
LEFT JOIN TMP_HAI_QCTAG_INP_OPER_02_INFECT inf
ON inf.operation_num = b.operation_num
AND inf.visit_no = b.visit_no
),
TARGET_ROWS AS (
SELECT
    surg_start_at AS SURG_START_AT,
    infected_flag AS INFECTED_FLAG,
    is_del AS IS_DEL
FROM TMP_HAI_QCTAG_INP_OPER_99_FINAL
)
SELECT SUM(CASE WHEN TARGET_ROWS.INFECTED_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.SURG_START_AT IS NOT NULL
  AND TARGET_ROWS.SURG_START_AT BETWEEN @kssj AND @jssj;
```

## HSI03032879_1 Ⅰ类切口手术台次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032879_1 (Ⅰ类切口手术台次)
-- 表名：ads_hai_oper_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_oper_cw1_pat_cnt) molecule_value from ads_hai_oper_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032879_1 (Ⅰ类切口手术台次)
-- 表名：DWS_HAI_OPER_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_OPER_D.CW1_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_OPER_D DWS_HAI_OPER_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_OPER_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_OPER_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_OPER_D.IS_DEL = 0
  AND DWS_HAI_OPER_D.OPER_START_AT IS NOT NULL
  AND DWS_HAI_OPER_D.OPER_START_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032879_1 (Ⅰ类切口手术台次)
-- 数据来源：从 DWS 表 DWS_HAI_OPER_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_INP_OPER.CW1_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_INP_OPER HAI_QCTAG_INP_OPER
  WHERE HAI_QCTAG_INP_OPER.IS_DEL = 0
  AND HAI_QCTAG_INP_OPER.SURG_START_AT IS NOT NULL
  AND HAI_QCTAG_INP_OPER.SURG_START_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032879_1 (Ⅰ类切口手术台次)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_INP_OPER 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_INP_OPER_MAIN AS (
SELECT DISTINCT
    CAST(o.operation_num AS VARCHAR(64)) AS OPERATION_NUM,
    CAST(o.visit_no AS VARCHAR(64)) AS VISIT_NO
FROM ods_yg.inpat_operation_info_final o

WHERE COALESCE(o.lake_del_flag,
     0) = 0
AND o.data_source IN (1,
     2)
AND COALESCE(o.operation_num,
     '') <> ''
AND COALESCE(o.visit_no,
     '') <> ''
),
TMP_HAI_QCTAG_INP_OPER_01_BASE AS (
SELECT
    CAST(o.operation_num AS VARCHAR(64)) AS OPERATION_NUM,
    CAST(o.visit_no AS VARCHAR(64)) AS VISIT_NO,
    o.begin_date AS SURG_START_AT,
    CAST(
CASE
WHEN o.incision = '0076-001' 
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)
) AS CW1_FLAG
FROM TMP_HAI_QCTAG_INP_OPER_MAIN m
INNER JOIN ods_yg.inpat_operation_info_final o
ON o.operation_num = m.operation_num
AND o.visit_no = m.visit_no
WHERE COALESCE(o.lake_del_flag,
     0) = 0
AND o.data_source IN (1,
     2)
),
TMP_HAI_QCTAG_INP_OPER_99_FINAL AS (
SELECT
    b.surg_start_at AS SURG_START_AT,
    COALESCE(b.cw1_flag,
     '98176') AS CW1_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_INP_OPER_MAIN m
INNER JOIN TMP_HAI_QCTAG_INP_OPER_01_BASE b
ON b.operation_num = m.operation_num
AND b.visit_no = m.visit_no
),
TARGET_ROWS AS (
SELECT
    surg_start_at AS SURG_START_AT,
    cw1_flag AS CW1_FLAG,
    is_del AS IS_DEL
FROM TMP_HAI_QCTAG_INP_OPER_99_FINAL
)
SELECT SUM(CASE WHEN TARGET_ROWS.CW1_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.SURG_START_AT IS NOT NULL
  AND TARGET_ROWS.SURG_START_AT BETWEEN @kssj AND @jssj;
```

## HSI03032881_1 血管导管相关血流感染例次数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032881_1 (血管导管相关血流感染例次数)
-- 表名：ads_hai_ics_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_ics_clabsi_case_cnt) molecule_value from ads_hai_ics_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032881_1 (血管导管相关血流感染例次数)
-- 表名：DWS_HAI_ICS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_ICS_D.CLABSI_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_ICS_D DWS_HAI_ICS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_ICS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_ICS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_ICS_D.IS_DEL = 0
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME IS NOT NULL
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032881_1 (血管导管相关血流感染例次数)
-- 数据来源：从 DWS 表 DWS_HAI_ICS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_CASE_RPT.CLABSI_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_CASE_RPT HAI_QCTAG_CASE_RPT
LEFT JOIN (
SELECT
        ENCOUNTER_ID,
        HOSP_SCOPE_SOID,
        SYS_SOID,
        CASE
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98175' THEN 1 ELSE 0 END) = 1 THEN '98175'
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98176' THEN 1 ELSE 0 END) = 1 THEN '98176'
            ELSE NULL
        END AS PRE_ETIOLOGY_FLAG
    FROM HAI_QCTAG_INP_ENC HAI_QCTAG_INP_ENC
    WHERE COALESCE(IS_DEL, 0) = 0
    GROUP BY ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID
) ENC ON ENC.ENCOUNTER_ID = HAI_QCTAG_CASE_RPT.ENCOUNTER_ID
    AND CAST(ENC.HOSP_SCOPE_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.HOSP_SCOPE_SOID AS varchar)
    AND CAST(ENC.SYS_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.SYS_SOID AS varchar)
  WHERE HAI_QCTAG_CASE_RPT.IS_DEL = 0
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032881_1 (血管导管相关血流感染例次数)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_CASE_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_CASE_RPT_MAIN AS (
SELECT DISTINCT
    f.id AS REPORT_FILL_MAIN_ID
FROM ods_yg.report_fill_main_info f

WHERE f.card_code = 'YG001'
AND f.card_status = 2
AND COALESCE(f.has_delete,
     0) = 0
AND COALESCE(f.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    COALESCE(
CAST(NULLIF(TRIM(MAX(d.value_name)),
     '') AS TIMESTAMP),
f.report_date
) AS PAT_INFECT_CONFIRM_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
LEFT JOIN ods_yg.report_fill_detail_info d
ON d.fill_main_id = f.id
AND d.column_name = 'PAT_INFECT_CONFIRM_DATE'
GROUP BY f.id,
     f.report_date
),
TMP_HAI_QCTAG_CASE_RPT_01_BASE AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    CAST(b.pat_infect_part_code AS VARCHAR(64)) AS INFECT_PART_CODE,
    f.report_date AS REPORT_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
INNER JOIN ods_yg.report_infect_base_info b
ON b.fill_main_id = f.id
WHERE COALESCE(b.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_99_FINAL AS (
SELECT
    COALESCE(c.pat_infect_confirm_date,
     b.report_date) AS PAT_INFECT_CONFIRM_DATE,
    CAST(
CASE 
WHEN COALESCE(b.infect_part_code,
     '') LIKE '%003002%' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS CLABSI_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_01_BASE b
LEFT JOIN TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM c
ON c.report_fill_main_id = b.report_fill_main_id
),
TARGET_ROWS AS (
SELECT
    f.pat_infect_confirm_date AS PAT_INFECT_CONFIRM_DATE,
    f.clabsi_flag AS CLABSI_FLAG,
    f.is_del AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.CLABSI_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj;
```

## HSI03032882_1 血管导管累计使用天数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032882_1 (血管导管累计使用天数)
-- 表名：ads_hai_bed_d
-- 生成方式：使用 sql_middle 原始口径

select sum(inp_days) molecule_value from ads_hai_bed_d a WHERE time_key between @kssj and @jssj AND cvc_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032882_1 (血管导管累计使用天数)
-- 表名：DWS_HAI_BED_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT sum(DWS_HAI_BED_D.INP_DAYS) DWS_VALUE
FROM ODR60.DWS_HAI_BED_D DWS_HAI_BED_D
WHERE DWS_HAI_BED_D.IS_DEL = 0
  AND DWS_HAI_BED_D.CVC_FLAG in (1)
  AND DWS_HAI_BED_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032882_1 (血管导管累计使用天数)
-- 数据来源：从 DWS 表 DWS_HAI_BED_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT sum(T.INP_DAYS) HDW_VALUE
FROM (
SELECT
    HOSP_SCOPE_SOID,
    SYS_SOID,
    HOSPITAL_NO,
    SOURCE_ETL_TIME,
    SYS_DATA_SOURCE,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    SNAPSHOT_AT,
    ENCOUNTER_ID,
    PERSON_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    CENSUS_DATE,
    INP_DAYS,
    ACTUAL_BED_NO,
    BED_WARD_NAME,
    CVC_FLAG,
    CVC_DEVICE_FLAG,
    PICC_DEVICE_FLAG,
    PORT_DEVICE_FLAG,
    UMBILI_DEVICE_FLAG,
    VENTILATOR_FLAG,
    URINARY_CATHETER_FLAG,
    TRACHEAL_TUBE_FLAG,
    GASTRO_CATHETER_FLAG,
    GI_TUBE_FLAG,
    PHYSICAL_RESTRAINT_FLAG,
    NEO_FLAG,
    OPEN_BED_FLAG,
    BED_DAY_COUNT,
    CVC_DAY_COUNT,
    VENTILATOR_DAY_COUNT,
    URINARY_CATHETER_DAY_COUNT,
    HAI_PREVALENCE_FLAG
FROM (
SELECT
    HAI_QCTAG_PAT_REC.HOSP_SCOPE_SOID,
    HAI_QCTAG_PAT_REC.SYS_SOID,
    HAI_QCTAG_PAT_REC.HOSPITAL_SOID AS HOSPITAL_NO,
    COALESCE(HAI_QCTAG_PAT_REC.LOCAL_MODIFIED_AT, HAI_QCTAG_PAT_REC.LOCAL_CREATED_AT) AS SOURCE_ETL_TIME,
    HAI_QCTAG_PAT_REC.SYS_DATA_SOURCE,
    CAST(HAI_QCTAG_PAT_REC.IS_DEL AS NUMERIC(4,0)) AS IS_DEL,
    HAI_QCTAG_PAT_REC.CREATED_AT,
    HAI_QCTAG_PAT_REC.MODIFIED_AT,
    HAI_QCTAG_PAT_REC.DEPT_ID,
    HAI_QCTAG_PAT_REC.DEPT_NO,
    HAI_QCTAG_PAT_REC.DEPT_NAME,
    HAI_QCTAG_PAT_REC.REC_DATE AS SNAPSHOT_AT,
    HAI_QCTAG_PAT_REC.ENCOUNTER_ID,
    HAI_QCTAG_PAT_REC.PERSON_ID,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_CODE,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_NO,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_NAME,
    HAI_QCTAG_PAT_REC.CENSUS_DATE::DATE AS CENSUS_DATE,
    HAI_QCTAG_PAT_REC.INP_DAYS,
    HAI_QCTAG_PAT_REC.BED_NO AS ACTUAL_BED_NO,
    HAI_QCTAG_PAT_REC.WARD_NAME AS BED_WARD_NAME,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN 0 ELSE NULL END AS CVC_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN 0 ELSE NULL END AS CVC_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PICC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PICC_FLAG = '98176' THEN 0 ELSE NULL END AS PICC_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PORT_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PORT_FLAG = '98176' THEN 0 ELSE NULL END AS PORT_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.UVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.UVC_FLAG = '98176' THEN 0 ELSE NULL END AS UMBILI_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98176' THEN 0 ELSE NULL END AS VENTILATOR_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98176' THEN 0 ELSE NULL END AS URINARY_CATHETER_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.TRACHEAL_TUBE_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.TRACHEAL_TUBE_FLAG = '98176' THEN 0 ELSE NULL END AS TRACHEAL_TUBE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.GASTRIC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.GASTRIC_FLAG = '98176' THEN 0 ELSE NULL END AS GASTRO_CATHETER_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.ENTERAL_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.ENTERAL_FLAG = '98176' THEN 0 ELSE NULL END AS GI_TUBE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PHYSICAL_RESTRAINT_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PHYSICAL_RESTRAINT_FLAG = '98176' THEN 0 ELSE NULL END AS PHYSICAL_RESTRAINT_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.NEWBORN_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.NEWBORN_FLAG = '98176' THEN 0 ELSE NULL END AS NEO_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.OPEN_BED_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.OPEN_BED_FLAG = '98176' THEN 0 ELSE NULL END AS OPEN_BED_FLAG,
    CAST(1 AS NUMERIC(19,4)) AS BED_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS CVC_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS VENTILATOR_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS URINARY_CATHETER_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.HAI_PREV_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.HAI_PREV_FLAG = '98176' THEN 0 ELSE NULL END AS HAI_PREVALENCE_FLAG,
    ROW_NUMBER() OVER (PARTITION BY HAI_QCTAG_PAT_REC.ENCOUNTER_ID, HAI_QCTAG_PAT_REC.REC_DATE ORDER BY HAI_QCTAG_PAT_REC.MODIFIED_AT DESC) AS RN
FROM HAI_QCTAG_PAT_REC HAI_QCTAG_PAT_REC
) T
WHERE T.RN = 1
) T
  WHERE T.IS_DEL = 0
  AND T.CVC_FLAG in (1)
  AND T.SNAPSHOT_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 过滤条件字段映射失败：上一层 WHERE 条件引用的表 T 缺少 source_sql，无法投影到当前层字段，禁止猜测生成。条件：T.RN = 1

## HSI03032883_1 呼吸机相关肺炎例次数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032883_1 (呼吸机相关肺炎例次数)
-- 表名：ads_hai_ics_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_ics_vap_case_cnt) molecule_value from ads_hai_ics_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032883_1 (呼吸机相关肺炎例次数)
-- 表名：DWS_HAI_ICS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_ICS_D.VAP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_ICS_D DWS_HAI_ICS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_ICS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_ICS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_ICS_D.IS_DEL = 0
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME IS NOT NULL
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032883_1 (呼吸机相关肺炎例次数)
-- 数据来源：从 DWS 表 DWS_HAI_ICS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_CASE_RPT.VAP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_CASE_RPT HAI_QCTAG_CASE_RPT
LEFT JOIN (
SELECT
        ENCOUNTER_ID,
        HOSP_SCOPE_SOID,
        SYS_SOID,
        CASE
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98175' THEN 1 ELSE 0 END) = 1 THEN '98175'
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98176' THEN 1 ELSE 0 END) = 1 THEN '98176'
            ELSE NULL
        END AS PRE_ETIOLOGY_FLAG
    FROM HAI_QCTAG_INP_ENC HAI_QCTAG_INP_ENC
    WHERE COALESCE(IS_DEL, 0) = 0
    GROUP BY ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID
) ENC ON ENC.ENCOUNTER_ID = HAI_QCTAG_CASE_RPT.ENCOUNTER_ID
    AND CAST(ENC.HOSP_SCOPE_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.HOSP_SCOPE_SOID AS varchar)
    AND CAST(ENC.SYS_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.SYS_SOID AS varchar)
  WHERE HAI_QCTAG_CASE_RPT.IS_DEL = 0
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032883_1 (呼吸机相关肺炎例次数)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_CASE_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_CASE_RPT_MAIN AS (
SELECT DISTINCT
    f.id AS REPORT_FILL_MAIN_ID
FROM ods_yg.report_fill_main_info f

WHERE f.card_code = 'YG001'
AND f.card_status = 2
AND COALESCE(f.has_delete,
     0) = 0
AND COALESCE(f.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    COALESCE(
CAST(NULLIF(TRIM(MAX(d.value_name)),
     '') AS TIMESTAMP),
f.report_date
) AS PAT_INFECT_CONFIRM_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
LEFT JOIN ods_yg.report_fill_detail_info d
ON d.fill_main_id = f.id
AND d.column_name = 'PAT_INFECT_CONFIRM_DATE'
GROUP BY f.id,
     f.report_date
),
TMP_HAI_QCTAG_CASE_RPT_01_BASE AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    CAST(b.pat_infect_part_code AS VARCHAR(64)) AS INFECT_PART_CODE,
    f.report_date AS REPORT_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
INNER JOIN ods_yg.report_infect_base_info b
ON b.fill_main_id = f.id
WHERE COALESCE(b.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_99_FINAL AS (
SELECT
    COALESCE(c.pat_infect_confirm_date,
     b.report_date) AS PAT_INFECT_CONFIRM_DATE,
    CAST(
CASE 
WHEN COALESCE(b.infect_part_code,
     '') LIKE '%001002%' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS VAP_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_01_BASE b
LEFT JOIN TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM c
ON c.report_fill_main_id = b.report_fill_main_id
),
TARGET_ROWS AS (
SELECT
    f.pat_infect_confirm_date AS PAT_INFECT_CONFIRM_DATE,
    f.vap_flag AS VAP_FLAG,
    f.is_del AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.VAP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj;
```

## HSI03032884_1 有创呼吸机累计使用天数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032884_1 (有创呼吸机累计使用天数)
-- 表名：ads_hai_bed_d
-- 生成方式：使用 sql_middle 原始口径

select sum(inp_days) molecule_value from ads_hai_bed_d a WHERE time_key between @kssj and @jssj AND ventilator_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032884_1 (有创呼吸机累计使用天数)
-- 表名：DWS_HAI_BED_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT sum(DWS_HAI_BED_D.INP_DAYS) DWS_VALUE
FROM ODR60.DWS_HAI_BED_D DWS_HAI_BED_D
WHERE DWS_HAI_BED_D.IS_DEL = 0
  AND DWS_HAI_BED_D.VENTILATOR_FLAG in (1)
  AND DWS_HAI_BED_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032884_1 (有创呼吸机累计使用天数)
-- 数据来源：从 DWS 表 DWS_HAI_BED_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT sum(T.INP_DAYS) HDW_VALUE
FROM (
SELECT
    HOSP_SCOPE_SOID,
    SYS_SOID,
    HOSPITAL_NO,
    SOURCE_ETL_TIME,
    SYS_DATA_SOURCE,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    SNAPSHOT_AT,
    ENCOUNTER_ID,
    PERSON_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    CENSUS_DATE,
    INP_DAYS,
    ACTUAL_BED_NO,
    BED_WARD_NAME,
    CVC_FLAG,
    CVC_DEVICE_FLAG,
    PICC_DEVICE_FLAG,
    PORT_DEVICE_FLAG,
    UMBILI_DEVICE_FLAG,
    VENTILATOR_FLAG,
    URINARY_CATHETER_FLAG,
    TRACHEAL_TUBE_FLAG,
    GASTRO_CATHETER_FLAG,
    GI_TUBE_FLAG,
    PHYSICAL_RESTRAINT_FLAG,
    NEO_FLAG,
    OPEN_BED_FLAG,
    BED_DAY_COUNT,
    CVC_DAY_COUNT,
    VENTILATOR_DAY_COUNT,
    URINARY_CATHETER_DAY_COUNT,
    HAI_PREVALENCE_FLAG
FROM (
SELECT
    HAI_QCTAG_PAT_REC.HOSP_SCOPE_SOID,
    HAI_QCTAG_PAT_REC.SYS_SOID,
    HAI_QCTAG_PAT_REC.HOSPITAL_SOID AS HOSPITAL_NO,
    COALESCE(HAI_QCTAG_PAT_REC.LOCAL_MODIFIED_AT, HAI_QCTAG_PAT_REC.LOCAL_CREATED_AT) AS SOURCE_ETL_TIME,
    HAI_QCTAG_PAT_REC.SYS_DATA_SOURCE,
    CAST(HAI_QCTAG_PAT_REC.IS_DEL AS NUMERIC(4,0)) AS IS_DEL,
    HAI_QCTAG_PAT_REC.CREATED_AT,
    HAI_QCTAG_PAT_REC.MODIFIED_AT,
    HAI_QCTAG_PAT_REC.DEPT_ID,
    HAI_QCTAG_PAT_REC.DEPT_NO,
    HAI_QCTAG_PAT_REC.DEPT_NAME,
    HAI_QCTAG_PAT_REC.REC_DATE AS SNAPSHOT_AT,
    HAI_QCTAG_PAT_REC.ENCOUNTER_ID,
    HAI_QCTAG_PAT_REC.PERSON_ID,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_CODE,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_NO,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_NAME,
    HAI_QCTAG_PAT_REC.CENSUS_DATE::DATE AS CENSUS_DATE,
    HAI_QCTAG_PAT_REC.INP_DAYS,
    HAI_QCTAG_PAT_REC.BED_NO AS ACTUAL_BED_NO,
    HAI_QCTAG_PAT_REC.WARD_NAME AS BED_WARD_NAME,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN 0 ELSE NULL END AS CVC_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN 0 ELSE NULL END AS CVC_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PICC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PICC_FLAG = '98176' THEN 0 ELSE NULL END AS PICC_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PORT_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PORT_FLAG = '98176' THEN 0 ELSE NULL END AS PORT_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.UVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.UVC_FLAG = '98176' THEN 0 ELSE NULL END AS UMBILI_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98176' THEN 0 ELSE NULL END AS VENTILATOR_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98176' THEN 0 ELSE NULL END AS URINARY_CATHETER_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.TRACHEAL_TUBE_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.TRACHEAL_TUBE_FLAG = '98176' THEN 0 ELSE NULL END AS TRACHEAL_TUBE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.GASTRIC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.GASTRIC_FLAG = '98176' THEN 0 ELSE NULL END AS GASTRO_CATHETER_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.ENTERAL_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.ENTERAL_FLAG = '98176' THEN 0 ELSE NULL END AS GI_TUBE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PHYSICAL_RESTRAINT_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PHYSICAL_RESTRAINT_FLAG = '98176' THEN 0 ELSE NULL END AS PHYSICAL_RESTRAINT_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.NEWBORN_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.NEWBORN_FLAG = '98176' THEN 0 ELSE NULL END AS NEO_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.OPEN_BED_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.OPEN_BED_FLAG = '98176' THEN 0 ELSE NULL END AS OPEN_BED_FLAG,
    CAST(1 AS NUMERIC(19,4)) AS BED_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS CVC_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS VENTILATOR_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS URINARY_CATHETER_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.HAI_PREV_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.HAI_PREV_FLAG = '98176' THEN 0 ELSE NULL END AS HAI_PREVALENCE_FLAG,
    ROW_NUMBER() OVER (PARTITION BY HAI_QCTAG_PAT_REC.ENCOUNTER_ID, HAI_QCTAG_PAT_REC.REC_DATE ORDER BY HAI_QCTAG_PAT_REC.MODIFIED_AT DESC) AS RN
FROM HAI_QCTAG_PAT_REC HAI_QCTAG_PAT_REC
) T
WHERE T.RN = 1
) T
  WHERE T.IS_DEL = 0
  AND T.VENTILATOR_FLAG in (1)
  AND T.SNAPSHOT_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 过滤条件字段映射失败：上一层 WHERE 条件引用的表 T 缺少 source_sql，无法投影到当前层字段，禁止猜测生成。条件：T.RN = 1

## HSI03032885_1 导尿管相关尿路感染例次数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032885_1 (导尿管相关尿路感染例次数)
-- 表名：ads_hai_ics_d
-- 生成方式：使用 sql_middle 原始口径

select sum(hai_ics_cauti_case_cnt) molecule_value from ads_hai_ics_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032885_1 (导尿管相关尿路感染例次数)
-- 表名：DWS_HAI_ICS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_HAI_ICS_D.CAUTI_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_HAI_ICS_D DWS_HAI_ICS_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_HAI_ICS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_HAI_ICS_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_HAI_ICS_D.IS_DEL = 0
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME IS NOT NULL
  AND DWS_HAI_ICS_D.INFECTION_CONFIRM_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032885_1 (导尿管相关尿路感染例次数)
-- 数据来源：从 DWS 表 DWS_HAI_ICS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN HAI_QCTAG_CASE_RPT.CAUTI_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM HAI_QCTAG_CASE_RPT HAI_QCTAG_CASE_RPT
LEFT JOIN (
SELECT
        ENCOUNTER_ID,
        HOSP_SCOPE_SOID,
        SYS_SOID,
        CASE
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98175' THEN 1 ELSE 0 END) = 1 THEN '98175'
            WHEN MAX(CASE WHEN PRE_ETIOLOGY_FLAG = '98176' THEN 1 ELSE 0 END) = 1 THEN '98176'
            ELSE NULL
        END AS PRE_ETIOLOGY_FLAG
    FROM HAI_QCTAG_INP_ENC HAI_QCTAG_INP_ENC
    WHERE COALESCE(IS_DEL, 0) = 0
    GROUP BY ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID
) ENC ON ENC.ENCOUNTER_ID = HAI_QCTAG_CASE_RPT.ENCOUNTER_ID
    AND CAST(ENC.HOSP_SCOPE_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.HOSP_SCOPE_SOID AS varchar)
    AND CAST(ENC.SYS_SOID AS varchar) = CAST(HAI_QCTAG_CASE_RPT.SYS_SOID AS varchar)
  WHERE HAI_QCTAG_CASE_RPT.IS_DEL = 0
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND HAI_QCTAG_CASE_RPT.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032885_1 (导尿管相关尿路感染例次数)
-- 数据来源：从旧 DataFactory 子作业 HAI_QCTAG_CASE_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_HAI_QCTAG_CASE_RPT_MAIN AS (
SELECT DISTINCT
    f.id AS REPORT_FILL_MAIN_ID
FROM ods_yg.report_fill_main_info f

WHERE f.card_code = 'YG001'
AND f.card_status = 2
AND COALESCE(f.has_delete,
     0) = 0
AND COALESCE(f.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    COALESCE(
CAST(NULLIF(TRIM(MAX(d.value_name)),
     '') AS TIMESTAMP),
f.report_date
) AS PAT_INFECT_CONFIRM_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
LEFT JOIN ods_yg.report_fill_detail_info d
ON d.fill_main_id = f.id
AND d.column_name = 'PAT_INFECT_CONFIRM_DATE'
GROUP BY f.id,
     f.report_date
),
TMP_HAI_QCTAG_CASE_RPT_01_BASE AS (
SELECT
    CAST(f.id AS VARCHAR(64)) AS REPORT_FILL_MAIN_ID,
    CAST(b.pat_infect_part_code AS VARCHAR(64)) AS INFECT_PART_CODE,
    f.report_date AS REPORT_DATE
FROM TMP_HAI_QCTAG_CASE_RPT_MAIN m
INNER JOIN ods_yg.report_fill_main_info f
ON f.id = m.report_fill_main_id
INNER JOIN ods_yg.report_infect_base_info b
ON b.fill_main_id = f.id
WHERE COALESCE(b.lake_del_flag,
     0) = 0
),
TMP_HAI_QCTAG_CASE_RPT_99_FINAL AS (
SELECT
    COALESCE(c.pat_infect_confirm_date,
     b.report_date) AS PAT_INFECT_CONFIRM_DATE,
    CAST(
CASE 
WHEN COALESCE(b.infect_part_code,
     '') LIKE '%006001%' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS CAUTI_FLAG,
    CAST(0 AS SMALLINT) AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_01_BASE b
LEFT JOIN TMP_HAI_QCTAG_CASE_RPT_02_CONFIRM c
ON c.report_fill_main_id = b.report_fill_main_id
),
TARGET_ROWS AS (
SELECT
    f.pat_infect_confirm_date AS PAT_INFECT_CONFIRM_DATE,
    f.cauti_flag AS CAUTI_FLAG,
    f.is_del AS IS_DEL
FROM TMP_HAI_QCTAG_CASE_RPT_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.CAUTI_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE IS NOT NULL
  AND TARGET_ROWS.PAT_INFECT_CONFIRM_DATE BETWEEN @kssj AND @jssj;
```

## HSI03032886_1 导尿管累计使用天数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032886_1 (导尿管累计使用天数)
-- 表名：ads_hai_bed_d
-- 生成方式：使用 sql_middle 原始口径

select sum(inp_days) molecule_value from ads_hai_bed_d a WHERE time_key between @kssj and @jssj AND urinary_catheter_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032886_1 (导尿管累计使用天数)
-- 表名：DWS_HAI_BED_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT sum(DWS_HAI_BED_D.INP_DAYS) DWS_VALUE
FROM ODR60.DWS_HAI_BED_D DWS_HAI_BED_D
WHERE DWS_HAI_BED_D.IS_DEL = 0
  AND DWS_HAI_BED_D.URINARY_CATHETER_FLAG in (1)
  AND DWS_HAI_BED_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03032886_1 (导尿管累计使用天数)
-- 数据来源：从 DWS 表 DWS_HAI_BED_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT sum(T.INP_DAYS) HDW_VALUE
FROM (
SELECT
    HOSP_SCOPE_SOID,
    SYS_SOID,
    HOSPITAL_NO,
    SOURCE_ETL_TIME,
    SYS_DATA_SOURCE,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    SNAPSHOT_AT,
    ENCOUNTER_ID,
    PERSON_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    CENSUS_DATE,
    INP_DAYS,
    ACTUAL_BED_NO,
    BED_WARD_NAME,
    CVC_FLAG,
    CVC_DEVICE_FLAG,
    PICC_DEVICE_FLAG,
    PORT_DEVICE_FLAG,
    UMBILI_DEVICE_FLAG,
    VENTILATOR_FLAG,
    URINARY_CATHETER_FLAG,
    TRACHEAL_TUBE_FLAG,
    GASTRO_CATHETER_FLAG,
    GI_TUBE_FLAG,
    PHYSICAL_RESTRAINT_FLAG,
    NEO_FLAG,
    OPEN_BED_FLAG,
    BED_DAY_COUNT,
    CVC_DAY_COUNT,
    VENTILATOR_DAY_COUNT,
    URINARY_CATHETER_DAY_COUNT,
    HAI_PREVALENCE_FLAG
FROM (
SELECT
    HAI_QCTAG_PAT_REC.HOSP_SCOPE_SOID,
    HAI_QCTAG_PAT_REC.SYS_SOID,
    HAI_QCTAG_PAT_REC.HOSPITAL_SOID AS HOSPITAL_NO,
    COALESCE(HAI_QCTAG_PAT_REC.LOCAL_MODIFIED_AT, HAI_QCTAG_PAT_REC.LOCAL_CREATED_AT) AS SOURCE_ETL_TIME,
    HAI_QCTAG_PAT_REC.SYS_DATA_SOURCE,
    CAST(HAI_QCTAG_PAT_REC.IS_DEL AS NUMERIC(4,0)) AS IS_DEL,
    HAI_QCTAG_PAT_REC.CREATED_AT,
    HAI_QCTAG_PAT_REC.MODIFIED_AT,
    HAI_QCTAG_PAT_REC.DEPT_ID,
    HAI_QCTAG_PAT_REC.DEPT_NO,
    HAI_QCTAG_PAT_REC.DEPT_NAME,
    HAI_QCTAG_PAT_REC.REC_DATE AS SNAPSHOT_AT,
    HAI_QCTAG_PAT_REC.ENCOUNTER_ID,
    HAI_QCTAG_PAT_REC.PERSON_ID,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_CODE,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_NO,
    HAI_QCTAG_PAT_REC.ENCOUNTER_TYPE_NAME,
    HAI_QCTAG_PAT_REC.CENSUS_DATE::DATE AS CENSUS_DATE,
    HAI_QCTAG_PAT_REC.INP_DAYS,
    HAI_QCTAG_PAT_REC.BED_NO AS ACTUAL_BED_NO,
    HAI_QCTAG_PAT_REC.WARD_NAME AS BED_WARD_NAME,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN 0 ELSE NULL END AS CVC_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN 0 ELSE NULL END AS CVC_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PICC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PICC_FLAG = '98176' THEN 0 ELSE NULL END AS PICC_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PORT_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PORT_FLAG = '98176' THEN 0 ELSE NULL END AS PORT_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.UVC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.UVC_FLAG = '98176' THEN 0 ELSE NULL END AS UMBILI_DEVICE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98176' THEN 0 ELSE NULL END AS VENTILATOR_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98176' THEN 0 ELSE NULL END AS URINARY_CATHETER_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.TRACHEAL_TUBE_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.TRACHEAL_TUBE_FLAG = '98176' THEN 0 ELSE NULL END AS TRACHEAL_TUBE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.GASTRIC_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.GASTRIC_FLAG = '98176' THEN 0 ELSE NULL END AS GASTRO_CATHETER_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.ENTERAL_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.ENTERAL_FLAG = '98176' THEN 0 ELSE NULL END AS GI_TUBE_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.PHYSICAL_RESTRAINT_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.PHYSICAL_RESTRAINT_FLAG = '98176' THEN 0 ELSE NULL END AS PHYSICAL_RESTRAINT_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.NEWBORN_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.NEWBORN_FLAG = '98176' THEN 0 ELSE NULL END AS NEO_FLAG,
    CASE WHEN HAI_QCTAG_PAT_REC.OPEN_BED_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.OPEN_BED_FLAG = '98176' THEN 0 ELSE NULL END AS OPEN_BED_FLAG,
    CAST(1 AS NUMERIC(19,4)) AS BED_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.CVC_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS CVC_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.VENTILATOR_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS VENTILATOR_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98175' THEN CAST(1 AS NUMERIC(19,4)) WHEN HAI_QCTAG_PAT_REC.CATHETER_FLAG = '98176' THEN CAST(0 AS NUMERIC(19,4)) ELSE NULL END AS URINARY_CATHETER_DAY_COUNT,
    CASE WHEN HAI_QCTAG_PAT_REC.HAI_PREV_FLAG = '98175' THEN 1 WHEN HAI_QCTAG_PAT_REC.HAI_PREV_FLAG = '98176' THEN 0 ELSE NULL END AS HAI_PREVALENCE_FLAG,
    ROW_NUMBER() OVER (PARTITION BY HAI_QCTAG_PAT_REC.ENCOUNTER_ID, HAI_QCTAG_PAT_REC.REC_DATE ORDER BY HAI_QCTAG_PAT_REC.MODIFIED_AT DESC) AS RN
FROM HAI_QCTAG_PAT_REC HAI_QCTAG_PAT_REC
) T
WHERE T.RN = 1
) T
  WHERE T.IS_DEL = 0
  AND T.URINARY_CATHETER_FLAG in (1)
  AND T.SNAPSHOT_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 过滤条件字段映射失败：上一层 WHERE 条件引用的表 T 缺少 source_sql，无法投影到当前层字段，禁止猜测生成。条件：T.RN = 1
