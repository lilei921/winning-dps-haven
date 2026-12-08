# 临床营养专业医疗质量控制指标25-skills 四层脚本汇总

- 画布名称：临床营养专业医疗质量控制指标25-skills
- screen_id：498952945650192385
- 画布 ID：498952945650192394
- 可生成口径数量（原子/派生）：18
- 四层全部生成指标数量：15
- 生成时间：2026-12-08 00:00:18

## HSI03033488_1 营养科执业医师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033488_1 (营养科执业医师数)
-- 表名：ads_ntr_hrc_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(employee_id)) molecule_value from ads_ntr_hrc_d a WHERE time_key between @kssj and @jssj AND ntr_md_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033488_1 (营养科执业医师数)
-- 表名：DWS_NTR_HRC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_NTR_HRC_D.EMPLOYEE_ID)) DWS_VALUE
FROM ODR60.DWS_NTR_HRC_D DWS_NTR_HRC_D
WHERE DWS_NTR_HRC_D.IS_DEL = 0
  AND DWS_NTR_HRC_D.NTR_MD_FLAG in (1)
  AND DWS_NTR_HRC_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033488_1 (营养科执业医师数)
-- 数据来源：从 DWS 表 DWS_NTR_HRC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(NTR_QCTAG_HRC.EMPLOYEE_ID)) HDW_VALUE
FROM NTR_QCTAG_HRC NTR_QCTAG_HRC
  WHERE NTR_QCTAG_HRC.IS_DEL = 0
  AND (CASE WHEN NTR_QCTAG_HRC.IS_NTR_DOCTOR = '98175' THEN 1 WHEN NTR_QCTAG_HRC.IS_NTR_DOCTOR = '98176' THEN 0 ELSE NULL END in (1))
  AND (TO_TIMESTAMP(NTR_QCTAG_HRC.STAT_DATE_AT || ' 00:00:00', 'YYYYMMDD HH24:MI:SS')::TIMESTAMP) BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033488_1 (营养科执业医师数)
-- 数据来源：从旧 DataFactory 子作业 NTR_QCTAG_HRC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NTR_QCTAG_HRC_MAIN AS (
SELECT DISTINCT ON (A.employee_id)
    A.employee_id AS EMPLOYEE_ID_NUM,
    DEPT.org_id AS DEPT_ID_NUM,
    TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS STAT_DATE_AT
FROM ods_win60.employee_info A
INNER JOIN ods_win60.organization_x_employee OXE
ON OXE.employee_id = A.employee_id
AND OXE.hospital_soid = A.hospital_soid
AND COALESCE(OXE.is_del,
     0) = 0
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = OXE.org_id
AND DEPT.hospital_soid = A.hospital_soid
AND CAST(DEPT.org_type_code AS VARCHAR) IN ('230267',
     '152638')
AND CAST(DEPT.org_status AS VARCHAR) = '98360'
AND COALESCE(DEPT.is_del,
     0) = 0
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
AND CAST(A.employment_status AS VARCHAR) = '152437'
AND DEPT.org_name LIKE '%营养%'
ORDER BY
A.employee_id,
DEPT.org_id
),
TMP_NTR_QCTAG_HRC_01_DETAIL AS (
SELECT
    m.STAT_DATE_AT AS STAT_DATE_AT,
    CAST(A.employee_id AS VARCHAR) AS EMPLOYEE_ID,
    CASE
WHEN CAST(A.employment_type_code AS VARCHAR) IN ('399786181',
     '253530',
     '253531',
     '253532',
     '253533',
     '253534',
     '253536',
     '253545') 
THEN '98175'
ELSE '98176'
END AS IS_NTR_DOCTOR,
    0 AS IS_DEL
FROM TMP_NTR_QCTAG_HRC_MAIN m
INNER JOIN ods_win60.employee_info A
ON m.EMPLOYEE_ID_NUM = A.employee_id
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = m.DEPT_ID_NUM
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
),
TARGET_ROWS AS (
SELECT
    f.STAT_DATE_AT AS STAT_DATE_AT,
    f.EMPLOYEE_ID AS EMPLOYEE_ID,
    f.IS_NTR_DOCTOR AS IS_NTR_DOCTOR,
    f.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_HRC_01_DETAIL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.EMPLOYEE_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.IS_NTR_DOCTOR = '98175' THEN 1 WHEN TARGET_ROWS.IS_NTR_DOCTOR = '98176' THEN 0 ELSE NULL END in (1)
  AND (TO_TIMESTAMP(TARGET_ROWS.STAT_DATE_AT || ' 00:00:00', 'YYYYMMDD HH24:MI:SS')::TIMESTAMP) BETWEEN @kssj AND @jssj;
```

## HSI03032595_1 实际开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032595_1 (实际开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND open_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032595_1 (实际开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03033489_1 营养科注册护士数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033489_1 (营养科注册护士数)
-- 表名：ads_ntr_hrc_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(employee_id)) molecule_value from ads_ntr_hrc_d a WHERE time_key between @kssj and @jssj AND ntr_nur_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033489_1 (营养科注册护士数)
-- 表名：DWS_NTR_HRC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_NTR_HRC_D.EMPLOYEE_ID)) DWS_VALUE
FROM ODR60.DWS_NTR_HRC_D DWS_NTR_HRC_D
WHERE DWS_NTR_HRC_D.IS_DEL = 0
  AND DWS_NTR_HRC_D.NTR_NUR_FLAG in (1)
  AND DWS_NTR_HRC_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033489_1 (营养科注册护士数)
-- 数据来源：从 DWS 表 DWS_NTR_HRC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(NTR_QCTAG_HRC.EMPLOYEE_ID)) HDW_VALUE
FROM NTR_QCTAG_HRC NTR_QCTAG_HRC
  WHERE NTR_QCTAG_HRC.IS_DEL = 0
  AND CASE WHEN NTR_QCTAG_HRC.IS_NTR_NURSE = '98175' THEN 1 WHEN NTR_QCTAG_HRC.IS_NTR_NURSE = '98176' THEN 0 ELSE NULL END in (1)
  AND (TO_TIMESTAMP(NTR_QCTAG_HRC.STAT_DATE_AT || ' 00:00:00', 'YYYYMMDD HH24:MI:SS')::TIMESTAMP) BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033489_1 (营养科注册护士数)
-- 数据来源：从旧 DataFactory 子作业 NTR_QCTAG_HRC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NTR_QCTAG_HRC_MAIN AS (
SELECT DISTINCT ON (A.employee_id)
    A.employee_id AS EMPLOYEE_ID_NUM,
    DEPT.org_id AS DEPT_ID_NUM,
    TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS STAT_DATE_AT
FROM ods_win60.employee_info A
INNER JOIN ods_win60.organization_x_employee OXE
ON OXE.employee_id = A.employee_id
AND OXE.hospital_soid = A.hospital_soid
AND COALESCE(OXE.is_del,
     0) = 0
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = OXE.org_id
AND DEPT.hospital_soid = A.hospital_soid
AND CAST(DEPT.org_type_code AS VARCHAR) IN ('230267',
     '152638')
AND CAST(DEPT.org_status AS VARCHAR) = '98360'
AND COALESCE(DEPT.is_del,
     0) = 0
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
AND CAST(A.employment_status AS VARCHAR) = '152437'
AND DEPT.org_name LIKE '%营养%'
ORDER BY
A.employee_id,
DEPT.org_id
),
TMP_NTR_QCTAG_HRC_01_DETAIL AS (
SELECT
    m.STAT_DATE_AT AS STAT_DATE_AT,
    CAST(A.employee_id AS VARCHAR) AS EMPLOYEE_ID,
    CASE
WHEN CAST(A.employment_type_code AS VARCHAR) IN ('253535',
     '399767227') 
THEN '98175'
ELSE '98176'
END AS IS_NTR_NURSE,
    0 AS IS_DEL
FROM TMP_NTR_QCTAG_HRC_MAIN m
INNER JOIN ods_win60.employee_info A
ON m.EMPLOYEE_ID_NUM = A.employee_id
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = m.DEPT_ID_NUM
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
),
TARGET_ROWS AS (
SELECT
    f.STAT_DATE_AT AS STAT_DATE_AT,
    f.EMPLOYEE_ID AS EMPLOYEE_ID,
    f.IS_NTR_NURSE AS IS_NTR_NURSE,
    f.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_HRC_01_DETAIL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.EMPLOYEE_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.IS_NTR_NURSE = '98175' THEN 1 WHEN TARGET_ROWS.IS_NTR_NURSE = '98176' THEN 0 ELSE NULL END in (1)
  AND (TO_TIMESTAMP(TARGET_ROWS.STAT_DATE_AT || ' 00:00:00', 'YYYYMMDD HH24:MI:SS')::TIMESTAMP) BETWEEN @kssj AND @jssj;
```

## HSI03032595_1 实际开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032595_1 (实际开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND open_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032595_1 (实际开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03033490_1 营养科技师数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033490_1 (营养科技师数)
-- 表名：ads_ntr_hrc_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(employee_id)) molecule_value from ads_ntr_hrc_d a WHERE time_key between @kssj and @jssj AND ntr_tech_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033490_1 (营养科技师数)
-- 表名：DWS_NTR_HRC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_NTR_HRC_D.EMPLOYEE_ID)) DWS_VALUE
FROM ODR60.DWS_NTR_HRC_D DWS_NTR_HRC_D
WHERE DWS_NTR_HRC_D.IS_DEL = 0
  AND DWS_NTR_HRC_D.NTR_TECH_FLAG in (1)
  AND DWS_NTR_HRC_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033490_1 (营养科技师数)
-- 数据来源：从 DWS 表 DWS_NTR_HRC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT concat(NTR_QCTAG_HRC.EMPLOYEE_ID)) HDW_VALUE
FROM NTR_QCTAG_HRC NTR_QCTAG_HRC
  WHERE NTR_QCTAG_HRC.IS_DEL = 0
  AND CASE WHEN NTR_QCTAG_HRC.IS_NTR_TECH = '98175' THEN 1 WHEN NTR_QCTAG_HRC.IS_NTR_TECH = '98176' THEN 0 ELSE NULL END in (1)
  AND (TO_TIMESTAMP(NTR_QCTAG_HRC.STAT_DATE_AT || ' 00:00:00', 'YYYYMMDD HH24:MI:SS')::TIMESTAMP) BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033490_1 (营养科技师数)
-- 数据来源：从旧 DataFactory 子作业 NTR_QCTAG_HRC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NTR_QCTAG_HRC_MAIN AS (
SELECT DISTINCT ON (A.employee_id)
    A.employee_id AS EMPLOYEE_ID_NUM,
    DEPT.org_id AS DEPT_ID_NUM,
    TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS STAT_DATE_AT
FROM ods_win60.employee_info A
INNER JOIN ods_win60.organization_x_employee OXE
ON OXE.employee_id = A.employee_id
AND OXE.hospital_soid = A.hospital_soid
AND COALESCE(OXE.is_del,
     0) = 0
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = OXE.org_id
AND DEPT.hospital_soid = A.hospital_soid
AND CAST(DEPT.org_type_code AS VARCHAR) IN ('230267',
     '152638')
AND CAST(DEPT.org_status AS VARCHAR) = '98360'
AND COALESCE(DEPT.is_del,
     0) = 0
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
AND CAST(A.employment_status AS VARCHAR) = '152437'
AND DEPT.org_name LIKE '%营养%'
ORDER BY
A.employee_id,
DEPT.org_id
),
TMP_NTR_QCTAG_HRC_01_DETAIL AS (
SELECT
    m.STAT_DATE_AT AS STAT_DATE_AT,
    CAST(A.employee_id AS VARCHAR) AS EMPLOYEE_ID,
    CASE
WHEN CAST(A.employment_type_code AS VARCHAR) = '399695525' 
THEN '98175'
ELSE '98176'
END AS IS_NTR_TECH,
    0 AS IS_DEL
FROM TMP_NTR_QCTAG_HRC_MAIN m
INNER JOIN ods_win60.employee_info A
ON m.EMPLOYEE_ID_NUM = A.employee_id
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = m.DEPT_ID_NUM
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
),
TARGET_ROWS AS (
SELECT
    f.STAT_DATE_AT AS STAT_DATE_AT,
    f.EMPLOYEE_ID AS EMPLOYEE_ID,
    f.IS_NTR_TECH AS IS_NTR_TECH,
    f.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_HRC_01_DETAIL f
)
SELECT COUNT(DISTINCT concat(TARGET_ROWS.EMPLOYEE_ID)) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND CASE WHEN TARGET_ROWS.IS_NTR_TECH = '98175' THEN 1 WHEN TARGET_ROWS.IS_NTR_TECH = '98176' THEN 0 ELSE NULL END in (1)
  AND (TO_TIMESTAMP(TARGET_ROWS.STAT_DATE_AT || ' 00:00:00', 'YYYYMMDD HH24:MI:SS')::TIMESTAMP) BETWEEN @kssj AND @jssj;
```

## HSI03032595_1 实际开放床位数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032595_1 (实际开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT concat(bed_service_id)) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND open_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032595_1 (实际开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT concat(DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID)) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03033494_1 进行营养评估的糖尿病住院患者出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033494_1 (进行营养评估的糖尿病住院患者出院人次)
-- 表名：ads_inp_ntr_discharge_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dm_nasx_dis_pat_cnt) molecule_value from ads_inp_ntr_discharge_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033494_1 (进行营养评估的糖尿病住院患者出院人次)
-- 表名：DWS_INP_NTR_DISCHARGE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_INP_NTR_DISCHARGE_D.DM_DIAG_FLAG, 0) = 1
                  AND COALESCE(DWS_INP_NTR_DISCHARGE_D.NUTRITION_ASSESS_COMPLETE_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_NTR_DISCHARGE_D DWS_INP_NTR_DISCHARGE_D
INNER JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_NTR_DISCHARGE_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_NTR_DISCHARGE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_NTR_DISCHARGE_D.IS_DEL = 0
  AND DWS_INP_NTR_DISCHARGE_D.DISCHARGE_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033494_1 (进行营养评估的糖尿病住院患者出院人次)
-- 数据来源：从 DWS 表 DWS_INP_NTR_DISCHARGE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.NTR_ASSESS_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.NTR_ASSESS_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM NTR_QCTAG_INP_ENC NTR_QCTAG_INP_ENC
  WHERE NTR_QCTAG_INP_ENC.IS_DEL = 0
  AND NTR_QCTAG_INP_ENC.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033494_1 (进行营养评估的糖尿病住院患者出院人次)
-- 数据来源：从旧 DataFactory 子作业 NTR_QCTAG_INP_ENC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NTR_QCTAG_INP_ENC_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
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
TMP_NTR_QCTAG_INP_ENC_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
COALESCE(ie.lake_del_flag,
     0) = 0
ORDER BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
ip.order_num NULLS LAST,
ip.participant_at DESC NULLS LAST
),
TMP_NTR_QCTAG_INP_ENC_04_OISRC AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(oi.order_item_content AS VARCHAR) AS ORDER_ITEM_CONTENT
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID_NUM = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
),
TMP_NTR_QCTAG_INP_ENC_05_ORDER AS (
SELECT
    oi.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(营养评估|人体成分|间接能量|膳食评估)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS NTR_ASSESS_FLAG
FROM TMP_NTR_QCTAG_INP_ENC_04_OISRC oi
GROUP BY
oi.ENCOUNTER_ID
),
TMP_NTR_QCTAG_INP_ENC_03_DMDIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN LEFT(COALESCE(dx.diagnosis_no,
     ''),
     3) IN ('E10',
     'E11',
     'E12',
     'E13',
     'E14') 
THEN 1
WHEN COALESCE(dx.diagnosis_desc,
     '') LIKE '%糖尿病%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DM_DIAG_FLAG
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
AND dx.diagnosis_type_code = 256917
GROUP BY
m.ENCOUNTER_ID
),
TMP_NTR_QCTAG_INP_ENC_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(o.NTR_ASSESS_FLAG,
     '98176') AS NTR_ASSESS_FLAG,
    COALESCE(x.DM_DIAG_FLAG,
     '98176') AS DM_DIAG_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_01_BASE b
LEFT JOIN TMP_NTR_QCTAG_INP_ENC_03_DMDIAG x
ON b.ENCOUNTER_ID = x.ENCOUNTER_ID
LEFT JOIN TMP_NTR_QCTAG_INP_ENC_05_ORDER o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.NTR_ASSESS_FLAG AS NTR_ASSESS_FLAG,
    f.DM_DIAG_FLAG AS DM_DIAG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_99_FINAL f
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.DM_DIAG_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN TARGET_ROWS.NTR_ASSESS_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.NTR_ASSESS_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033495_1 糖尿病住院患者出院人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033495_1 (糖尿病住院患者出院人次)
-- 表名：ads_inp_ntr_discharge_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dm_dis_pat_cnt) molecule_value from ads_inp_ntr_discharge_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033495_1 (糖尿病住院患者出院人次)
-- 表名：DWS_INP_NTR_DISCHARGE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_INP_NTR_DISCHARGE_D.DM_DIAG_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_NTR_DISCHARGE_D DWS_INP_NTR_DISCHARGE_D
INNER JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_NTR_DISCHARGE_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_NTR_DISCHARGE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_NTR_DISCHARGE_D.IS_DEL = 0
  AND DWS_INP_NTR_DISCHARGE_D.DISCHARGE_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033495_1 (糖尿病住院患者出院人次)
-- 数据来源：从 DWS 表 DWS_INP_NTR_DISCHARGE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM NTR_QCTAG_INP_ENC NTR_QCTAG_INP_ENC
  WHERE NTR_QCTAG_INP_ENC.IS_DEL = 0
  AND NTR_QCTAG_INP_ENC.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033495_1 (糖尿病住院患者出院人次)
-- 数据来源：从旧 DataFactory 子作业 NTR_QCTAG_INP_ENC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NTR_QCTAG_INP_ENC_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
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
TMP_NTR_QCTAG_INP_ENC_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
COALESCE(ie.lake_del_flag,
     0) = 0
ORDER BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
ip.order_num NULLS LAST,
ip.participant_at DESC NULLS LAST
),
TMP_NTR_QCTAG_INP_ENC_03_DMDIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN LEFT(COALESCE(dx.diagnosis_no,
     ''),
     3) IN ('E10',
     'E11',
     'E12',
     'E13',
     'E14') 
THEN 1
WHEN COALESCE(dx.diagnosis_desc,
     '') LIKE '%糖尿病%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DM_DIAG_FLAG
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
AND dx.diagnosis_type_code = 256917
GROUP BY
m.ENCOUNTER_ID
),
TMP_NTR_QCTAG_INP_ENC_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(x.DM_DIAG_FLAG,
     '98176') AS DM_DIAG_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_01_BASE b
LEFT JOIN TMP_NTR_QCTAG_INP_ENC_03_DMDIAG x
ON b.ENCOUNTER_ID = x.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.DM_DIAG_FLAG AS DM_DIAG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_99_FINAL f
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.DM_DIAG_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033496_1 接受营养治疗的糖尿病住院患者出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033496_1 (接受营养治疗的糖尿病住院患者出院人次)
-- 表名：ads_inp_ntr_discharge_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dm_ntx_dis_pat_cnt) molecule_value from ads_inp_ntr_discharge_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033496_1 (接受营养治疗的糖尿病住院患者出院人次)
-- 表名：DWS_INP_NTR_DISCHARGE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_INP_NTR_DISCHARGE_D.DM_DIAG_FLAG, 0) = 1
                  AND COALESCE(DWS_INP_NTR_DISCHARGE_D.NUTRITION_THERAPY_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_NTR_DISCHARGE_D DWS_INP_NTR_DISCHARGE_D
INNER JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_NTR_DISCHARGE_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_NTR_DISCHARGE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_NTR_DISCHARGE_D.IS_DEL = 0
  AND DWS_INP_NTR_DISCHARGE_D.DISCHARGE_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033496_1 (接受营养治疗的糖尿病住院患者出院人次)
-- 数据来源：从 DWS 表 DWS_INP_NTR_DISCHARGE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.NTR_TREAT_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.NTR_TREAT_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM NTR_QCTAG_INP_ENC NTR_QCTAG_INP_ENC
  WHERE NTR_QCTAG_INP_ENC.IS_DEL = 0
  AND NTR_QCTAG_INP_ENC.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033496_1 (接受营养治疗的糖尿病住院患者出院人次)
-- 数据来源：从旧 DataFactory 子作业 NTR_QCTAG_INP_ENC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NTR_QCTAG_INP_ENC_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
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
TMP_NTR_QCTAG_INP_ENC_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
COALESCE(ie.lake_del_flag,
     0) = 0
ORDER BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
ip.order_num NULLS LAST,
ip.participant_at DESC NULLS LAST
),
TMP_NTR_QCTAG_INP_ENC_04_OISRC AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(oi.order_item_content AS VARCHAR) AS ORDER_ITEM_CONTENT,
    oi.nutrition_category_code AS NUTRITION_CATEGORY_CODE
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID_NUM = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
),
TMP_NTR_QCTAG_INP_ENC_05_ORDER AS (
SELECT
    oi.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(营养|肠内|肠外|膳食|\mtpn\M|\men\M)'
OR COALESCE(oi.NUTRITION_CATEGORY_CODE,
     0) <> 0 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS NTR_TREAT_FLAG
FROM TMP_NTR_QCTAG_INP_ENC_04_OISRC oi
GROUP BY
oi.ENCOUNTER_ID
),
TMP_NTR_QCTAG_INP_ENC_03_DMDIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN LEFT(COALESCE(dx.diagnosis_no,
     ''),
     3) IN ('E10',
     'E11',
     'E12',
     'E13',
     'E14') 
THEN 1
WHEN COALESCE(dx.diagnosis_desc,
     '') LIKE '%糖尿病%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DM_DIAG_FLAG
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
AND dx.diagnosis_type_code = 256917
GROUP BY
m.ENCOUNTER_ID
),
TMP_NTR_QCTAG_INP_ENC_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(o.NTR_TREAT_FLAG,
     '98176') AS NTR_TREAT_FLAG,
    COALESCE(x.DM_DIAG_FLAG,
     '98176') AS DM_DIAG_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_01_BASE b
LEFT JOIN TMP_NTR_QCTAG_INP_ENC_03_DMDIAG x
ON b.ENCOUNTER_ID = x.ENCOUNTER_ID
LEFT JOIN TMP_NTR_QCTAG_INP_ENC_05_ORDER o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.NTR_TREAT_FLAG AS NTR_TREAT_FLAG,
    f.DM_DIAG_FLAG AS DM_DIAG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_99_FINAL f
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.DM_DIAG_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN TARGET_ROWS.NTR_TREAT_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.NTR_TREAT_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033495_1 糖尿病住院患者出院人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033495_1 (糖尿病住院患者出院人次)
-- 表名：ads_inp_ntr_discharge_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dm_dis_pat_cnt) molecule_value from ads_inp_ntr_discharge_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033495_1 (糖尿病住院患者出院人次)
-- 表名：DWS_INP_NTR_DISCHARGE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_INP_NTR_DISCHARGE_D.DM_DIAG_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_NTR_DISCHARGE_D DWS_INP_NTR_DISCHARGE_D
INNER JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_NTR_DISCHARGE_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_NTR_DISCHARGE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_NTR_DISCHARGE_D.IS_DEL = 0
  AND DWS_INP_NTR_DISCHARGE_D.DISCHARGE_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033495_1 (糖尿病住院患者出院人次)
-- 数据来源：从 DWS 表 DWS_INP_NTR_DISCHARGE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM NTR_QCTAG_INP_ENC NTR_QCTAG_INP_ENC
  WHERE NTR_QCTAG_INP_ENC.IS_DEL = 0
  AND NTR_QCTAG_INP_ENC.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033495_1 (糖尿病住院患者出院人次)
-- 数据来源：从旧 DataFactory 子作业 NTR_QCTAG_INP_ENC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NTR_QCTAG_INP_ENC_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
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
TMP_NTR_QCTAG_INP_ENC_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
COALESCE(ie.lake_del_flag,
     0) = 0
ORDER BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
ip.order_num NULLS LAST,
ip.participant_at DESC NULLS LAST
),
TMP_NTR_QCTAG_INP_ENC_03_DMDIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN LEFT(COALESCE(dx.diagnosis_no,
     ''),
     3) IN ('E10',
     'E11',
     'E12',
     'E13',
     'E14') 
THEN 1
WHEN COALESCE(dx.diagnosis_desc,
     '') LIKE '%糖尿病%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DM_DIAG_FLAG
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
AND dx.diagnosis_type_code = 256917
GROUP BY
m.ENCOUNTER_ID
),
TMP_NTR_QCTAG_INP_ENC_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(x.DM_DIAG_FLAG,
     '98176') AS DM_DIAG_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_01_BASE b
LEFT JOIN TMP_NTR_QCTAG_INP_ENC_03_DMDIAG x
ON b.ENCOUNTER_ID = x.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.DM_DIAG_FLAG AS DM_DIAG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_99_FINAL f
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.DM_DIAG_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033497_1 营养治疗后胰岛素剂量减少的糖尿病住院患者出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033497_1 (营养治疗后胰岛素剂量减少的糖尿病住院患者出院人次)
-- 表名：ads_inp_ntr_discharge_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dm_inst_ntx_idrd_dis_pat_cnt) molecule_value from ads_inp_ntr_discharge_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033497_1 (营养治疗后胰岛素剂量减少的糖尿病住院患者出院人次)
-- 表名：DWS_INP_NTR_DISCHARGE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_INP_NTR_DISCHARGE_D.DM_DIAG_FLAG, 0) = 1
                  AND COALESCE(DWS_INP_NTR_DISCHARGE_D.INSULIN_THERAPY_FLAG, 0) = 1
                  AND COALESCE(DWS_INP_NTR_DISCHARGE_D.NUTRITION_THERAPY_FLAG, 0) = 1
                  AND COALESCE(DWS_INP_NTR_DISCHARGE_D.POST_NTX_INSULIN_REDUCE_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_NTR_DISCHARGE_D DWS_INP_NTR_DISCHARGE_D
INNER JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_NTR_DISCHARGE_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_NTR_DISCHARGE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_NTR_DISCHARGE_D.IS_DEL = 0
  AND DWS_INP_NTR_DISCHARGE_D.DISCHARGE_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033497_1 (营养治疗后胰岛素剂量减少的糖尿病住院患者出院人次)
-- 数据来源：从 DWS 表 DWS_INP_NTR_DISCHARGE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.DM_INSULIN_TREAT_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.DM_INSULIN_TREAT_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.NTR_TREAT_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.NTR_TREAT_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.NTR_POST_INSULIN_DOWN_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.NTR_POST_INSULIN_DOWN_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM NTR_QCTAG_INP_ENC NTR_QCTAG_INP_ENC
  WHERE NTR_QCTAG_INP_ENC.IS_DEL = 0
  AND NTR_QCTAG_INP_ENC.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033497_1 (营养治疗后胰岛素剂量减少的糖尿病住院患者出院人次)
-- 数据来源：从旧 DataFactory 子作业 NTR_QCTAG_INP_ENC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NTR_QCTAG_INP_ENC_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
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
TMP_NTR_QCTAG_INP_ENC_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
COALESCE(ie.lake_del_flag,
     0) = 0
ORDER BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
ip.order_num NULLS LAST,
ip.participant_at DESC NULLS LAST
),
TMP_NTR_QCTAG_INP_ENC_04_OISRC AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(oi.order_item_content AS VARCHAR) AS ORDER_ITEM_CONTENT,
    oi.nutrition_category_code AS NUTRITION_CATEGORY_CODE,
    oi.prescribed_qty AS PRESCRIBED_QTY
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID_NUM = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
),
TMP_NTR_QCTAG_INP_ENC_05_ORDER AS (
SELECT
    oi.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(营养|肠内|肠外|膳食|\mtpn\M|\men\M)'
OR COALESCE(oi.NUTRITION_CATEGORY_CODE,
     0) <> 0 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS NTR_TREAT_FLAG,
    CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(胰岛素)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DM_INSULIN_TREAT_FLAG,
    CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(胰岛素)' 
THEN COALESCE(oi.PRESCRIBED_QTY,
     0)
ELSE 0
END
) > 0
AND MIN(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(胰岛素)' 
THEN COALESCE(oi.PRESCRIBED_QTY,
     0)
END
) < MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(胰岛素)' 
THEN COALESCE(oi.PRESCRIBED_QTY,
     0)
END
) 
THEN '98175'
ELSE '98176'
END AS NTR_POST_INSULIN_DOWN_FLAG
FROM TMP_NTR_QCTAG_INP_ENC_04_OISRC oi
GROUP BY
oi.ENCOUNTER_ID
),
TMP_NTR_QCTAG_INP_ENC_03_DMDIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN LEFT(COALESCE(dx.diagnosis_no,
     ''),
     3) IN ('E10',
     'E11',
     'E12',
     'E13',
     'E14') 
THEN 1
WHEN COALESCE(dx.diagnosis_desc,
     '') LIKE '%糖尿病%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DM_DIAG_FLAG
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
AND dx.diagnosis_type_code = 256917
GROUP BY
m.ENCOUNTER_ID
),
TMP_NTR_QCTAG_INP_ENC_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(o.NTR_TREAT_FLAG,
     '98176') AS NTR_TREAT_FLAG,
    COALESCE(x.DM_DIAG_FLAG,
     '98176') AS DM_DIAG_FLAG,
    CASE
WHEN COALESCE(x.DM_DIAG_FLAG,
     '98176') = '98175'
AND COALESCE(o.DM_INSULIN_TREAT_FLAG,
     '98176') = '98175' 
THEN '98175'
ELSE '98176'
END AS DM_INSULIN_TREAT_FLAG,
    CASE
WHEN COALESCE(x.DM_DIAG_FLAG,
     '98176') = '98175'
AND COALESCE(o.NTR_TREAT_FLAG,
     '98176') = '98175'
AND COALESCE(o.NTR_POST_INSULIN_DOWN_FLAG,
     '98176') = '98175' 
THEN '98175'
ELSE '98176'
END AS NTR_POST_INSULIN_DOWN_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_01_BASE b
LEFT JOIN TMP_NTR_QCTAG_INP_ENC_03_DMDIAG x
ON b.ENCOUNTER_ID = x.ENCOUNTER_ID
LEFT JOIN TMP_NTR_QCTAG_INP_ENC_05_ORDER o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.NTR_TREAT_FLAG AS NTR_TREAT_FLAG,
    f.DM_DIAG_FLAG AS DM_DIAG_FLAG,
    f.DM_INSULIN_TREAT_FLAG AS DM_INSULIN_TREAT_FLAG,
    f.NTR_POST_INSULIN_DOWN_FLAG AS NTR_POST_INSULIN_DOWN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_99_FINAL f
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.DM_DIAG_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN TARGET_ROWS.DM_INSULIN_TREAT_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.DM_INSULIN_TREAT_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN TARGET_ROWS.NTR_TREAT_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.NTR_TREAT_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN TARGET_ROWS.NTR_POST_INSULIN_DOWN_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.NTR_POST_INSULIN_DOWN_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033498_1 使用胰岛素治疗并接受营养治疗的糖尿病住院患者出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033498_1 (使用胰岛素治疗并接受营养治疗的糖尿病住院患者出院人次)
-- 表名：ads_inp_ntr_discharge_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dm_inst_ntx_dis_pat_cnt) molecule_value from ads_inp_ntr_discharge_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033498_1 (使用胰岛素治疗并接受营养治疗的糖尿病住院患者出院人次)
-- 表名：DWS_INP_NTR_DISCHARGE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_INP_NTR_DISCHARGE_D.DM_DIAG_FLAG, 0) = 1
                  AND COALESCE(DWS_INP_NTR_DISCHARGE_D.INSULIN_THERAPY_FLAG, 0) = 1
                  AND COALESCE(DWS_INP_NTR_DISCHARGE_D.NUTRITION_THERAPY_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_NTR_DISCHARGE_D DWS_INP_NTR_DISCHARGE_D
INNER JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_NTR_DISCHARGE_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_NTR_DISCHARGE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_NTR_DISCHARGE_D.IS_DEL = 0
  AND DWS_INP_NTR_DISCHARGE_D.DISCHARGE_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033498_1 (使用胰岛素治疗并接受营养治疗的糖尿病住院患者出院人次)
-- 数据来源：从 DWS 表 DWS_INP_NTR_DISCHARGE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.DM_INSULIN_TREAT_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.DM_INSULIN_TREAT_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN NTR_QCTAG_INP_ENC.NTR_TREAT_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_INP_ENC.NTR_TREAT_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM NTR_QCTAG_INP_ENC NTR_QCTAG_INP_ENC
  WHERE NTR_QCTAG_INP_ENC.IS_DEL = 0
  AND NTR_QCTAG_INP_ENC.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033498_1 (使用胰岛素治疗并接受营养治疗的糖尿病住院患者出院人次)
-- 数据来源：从旧 DataFactory 子作业 NTR_QCTAG_INP_ENC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NTR_QCTAG_INP_ENC_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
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
TMP_NTR_QCTAG_INP_ENC_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
COALESCE(ie.lake_del_flag,
     0) = 0
ORDER BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
ip.order_num NULLS LAST,
ip.participant_at DESC NULLS LAST
),
TMP_NTR_QCTAG_INP_ENC_04_OISRC AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(oi.order_item_content AS VARCHAR) AS ORDER_ITEM_CONTENT,
    oi.nutrition_category_code AS NUTRITION_CATEGORY_CODE
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID_NUM = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
),
TMP_NTR_QCTAG_INP_ENC_05_ORDER AS (
SELECT
    oi.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(营养|肠内|肠外|膳食|\mtpn\M|\men\M)'
OR COALESCE(oi.NUTRITION_CATEGORY_CODE,
     0) <> 0 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS NTR_TREAT_FLAG,
    CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(胰岛素)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DM_INSULIN_TREAT_FLAG
FROM TMP_NTR_QCTAG_INP_ENC_04_OISRC oi
GROUP BY
oi.ENCOUNTER_ID
),
TMP_NTR_QCTAG_INP_ENC_03_DMDIAG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN LEFT(COALESCE(dx.diagnosis_no,
     ''),
     3) IN ('E10',
     'E11',
     'E12',
     'E13',
     'E14') 
THEN 1
WHEN COALESCE(dx.diagnosis_desc,
     '') LIKE '%糖尿病%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DM_DIAG_FLAG
FROM TMP_NTR_QCTAG_INP_ENC_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
AND dx.diagnosis_type_code = 256917
GROUP BY
m.ENCOUNTER_ID
),
TMP_NTR_QCTAG_INP_ENC_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(o.NTR_TREAT_FLAG,
     '98176') AS NTR_TREAT_FLAG,
    COALESCE(x.DM_DIAG_FLAG,
     '98176') AS DM_DIAG_FLAG,
    CASE
WHEN COALESCE(x.DM_DIAG_FLAG,
     '98176') = '98175'
AND COALESCE(o.DM_INSULIN_TREAT_FLAG,
     '98176') = '98175' 
THEN '98175'
ELSE '98176'
END AS DM_INSULIN_TREAT_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_01_BASE b
LEFT JOIN TMP_NTR_QCTAG_INP_ENC_03_DMDIAG x
ON b.ENCOUNTER_ID = x.ENCOUNTER_ID
LEFT JOIN TMP_NTR_QCTAG_INP_ENC_05_ORDER o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.NTR_TREAT_FLAG AS NTR_TREAT_FLAG,
    f.DM_DIAG_FLAG AS DM_DIAG_FLAG,
    f.DM_INSULIN_TREAT_FLAG AS DM_INSULIN_TREAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_INP_ENC_99_FINAL f
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.DM_DIAG_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.DM_DIAG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN TARGET_ROWS.DM_INSULIN_TREAT_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.DM_INSULIN_TREAT_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1
                  AND COALESCE(CASE WHEN TARGET_ROWS.NTR_TREAT_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.NTR_TREAT_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033501_1 肠内营养治疗不良事件上报例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033501_1 (肠内营养治疗不良事件上报例数)
-- 表名：ads_ae_main_d
-- 生成方式：使用 sql_middle 原始口径

select sum(en_ntr_ae_case_cnt) molecule_value from ads_ae_main_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033501_1 (肠内营养治疗不良事件上报例数)
-- 表名：DWS_AE_MAIN_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_AE_MAIN_D.AE_NTR_CATEGORY_FLAG, 0) = 1
              AND COALESCE(DWS_AE_MAIN_D.EN_AE_SOURCE_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_AE_MAIN_D DWS_AE_MAIN_D
INNER JOIN ODR60.DWS_OUTP_ENCOUNTER_D DWS_OUTP_ENCOUNTER_D
    ON DWS_AE_MAIN_D.ENCOUNTER_ID = DWS_OUTP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_AE_MAIN_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_OUTP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OUTP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_AE_MAIN_D.IS_DEL = 0
  AND COALESCE(DWS_AE_MAIN_D.REJECT_FLAG, 0) = 0
  AND DWS_AE_MAIN_D.EVENT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033501_1 (肠内营养治疗不良事件上报例数)
-- 数据来源：从 DWS 表 DWS_AE_MAIN_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE
                    WHEN OUTP_QCTAG_AE_RPT.AE_NTR_CATEGORY_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.AE_NTR_CATEGORY_FLAG = '98176' THEN 0
                    ELSE NULL
          END, 0) = 1
              AND COALESCE(CASE
                    WHEN OUTP_QCTAG_AE_RPT.EN_AE_SOURCE_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.EN_AE_SOURCE_FLAG = '98176' THEN 0
                    ELSE NULL
          END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM OUTP_QCTAG_AE_RPT OUTP_QCTAG_AE_RPT
WHERE OUTP_QCTAG_AE_RPT.OUTP_AE_RPT_ID IS NOT NULL
  AND OUTP_QCTAG_AE_RPT.IS_DEL = 0
  AND COALESCE(NULL, 0) = 0
  AND OUTP_QCTAG_AE_RPT.EVENT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033501_1 (肠内营养治疗不良事件上报例数)
-- 数据来源：从旧 DataFactory 子作业 OUTP_QCTAG_AE_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE
                    WHEN AERS_EVENTITEM.NAME LIKE '%营养%' THEN 1
                    WHEN CASE
WHEN AERS_EVENTITEM.NAME LIKE '%营养%' 
THEN '98175'
ELSE '98176'
END = '98176' THEN 0
                    ELSE NULL
          END, 0) = 1
              AND COALESCE(CASE
                    WHEN AERS_EVENTITEM.NAME LIKE '%肠内营养%' THEN 1
                    WHEN CASE
WHEN AERS_EVENTITEM.NAME LIKE '%肠内营养%' 
THEN '98175'
ELSE '98176'
END = '98176' THEN 0
                    ELSE NULL
          END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM (
SELECT
DISTINCT AERS_EVENT.ID AS OUTP_AE_RPT_ID
FROM ODS_BLSJ.AERS_EVENT AERS_EVENT
LEFT JOIN ODS_BLSJ.AERS_EVENTITEM AERS_EVENTITEM ON AERS_EVENTITEM.ID = AERS_EVENT.SJEJLX
WHERE
AERS_EVENT.BRJZXS :: text = '0'
) MAIN
INNER JOIN ODS_BLSJ.AERS_EVENT AERS_EVENT ON main.OUTP_AE_RPT_ID = AERS_EVENT.ID
LEFT JOIN ODS_BLSJ.AERS_EVENTITEM AERS_EVENTITEM ON AERS_EVENTITEM.ID = AERS_EVENT.SJEJLX
WHERE
AERS_EVENT.BRJZXS :: text = '0'
  AND AERS_EVENT.ID IS NOT NULL
  AND 0 = 0
  AND COALESCE(NULL, 0) = 0
  AND (NULLIF(AERS_EVENT.FSRQ, '') :: timestamp) BETWEEN @kssj AND @jssj;
```

## HSI03033502_1 肠内营养治疗总例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033502_1 (肠内营养治疗总例数)
-- 表名：ads_inp_ntr_treatment_d
-- 生成方式：使用 sql_middle 原始口径

select sum(en_trt_case_cnt) molecule_value from ads_inp_ntr_treatment_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033502_1 (肠内营养治疗总例数)
-- 表名：DWS_INP_NTR_TREATMENT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_INP_NTR_TREATMENT_D.EN_THERAPY_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_NTR_TREATMENT_D DWS_INP_NTR_TREATMENT_D
INNER JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_NTR_TREATMENT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_NTR_TREATMENT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_NTR_TREATMENT_D.IS_DEL = 0
  AND DWS_INP_NTR_TREATMENT_D.TREATMENT_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033502_1 (肠内营养治疗总例数)
-- 数据来源：从 DWS 表 DWS_INP_NTR_TREATMENT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN NTR_QCTAG_TREAT_REC.EN_THERAPY_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_TREAT_REC.EN_THERAPY_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM NTR_QCTAG_TREAT_REC NTR_QCTAG_TREAT_REC
  WHERE NTR_QCTAG_TREAT_REC.IS_DEL = 0
  AND NTR_QCTAG_TREAT_REC.NTR_TREAT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033502_1 (肠内营养治疗总例数)
-- 数据来源：从旧 DataFactory 子作业 NTR_QCTAG_TREAT_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NTR_QCTAG_TREAT_REC_MAIN AS (
SELECT DISTINCT
    oi.cli_order_item_id AS NTR_TREAT_REC_ID_NUM
FROM ods_win60.inp_cli_order_item oi
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
INNER JOIN ods_win60.inpatient_encounter ie
ON o.encounter_id = ie.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND (
LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(营养|肠内|肠外|膳食|饮食|静脉高营养|\mtpn\M)'
OR COALESCE(oi.nutrition_category_code,
     0) <> 0
)
),
TMP_NTR_QCTAG_TREAT_REC_01_DETAIL AS (
SELECT
    COALESCE(o.start_at,
     o.prescribed_at,
     oi.created_at) AS NTR_TREAT_AT,
    CASE
WHEN LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肠内|\men\M)' 
THEN '98175'
ELSE '98176'
END AS EN_THERAPY_FLAG,
    CAST(COALESCE(oi.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_NTR_QCTAG_TREAT_REC_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.NTR_TREAT_REC_ID_NUM = oi.cli_order_item_id
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
INNER JOIN ods_win60.inpatient_encounter ie
ON o.encounter_id = ie.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
),
TARGET_ROWS AS (
SELECT
    f.NTR_TREAT_AT AS NTR_TREAT_AT,
    f.EN_THERAPY_FLAG AS EN_THERAPY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_TREAT_REC_01_DETAIL f
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.EN_THERAPY_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.EN_THERAPY_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.NTR_TREAT_AT BETWEEN @kssj AND @jssj;
```

## HSI03033503_1 膳食营养治疗不良事件上报例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033503_1 (膳食营养治疗不良事件上报例数)
-- 表名：ads_ae_main_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dn_ntr_ae_case_cnt) molecule_value from ads_ae_main_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033503_1 (膳食营养治疗不良事件上报例数)
-- 表名：DWS_AE_MAIN_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_AE_MAIN_D.AE_NTR_CATEGORY_FLAG, 0) = 1
              AND COALESCE(DWS_AE_MAIN_D.DN_AE_SOURCE_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_AE_MAIN_D DWS_AE_MAIN_D
INNER JOIN ODR60.DWS_OUTP_ENCOUNTER_D DWS_OUTP_ENCOUNTER_D
    ON DWS_AE_MAIN_D.ENCOUNTER_ID = DWS_OUTP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_AE_MAIN_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_OUTP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OUTP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_AE_MAIN_D.IS_DEL = 0
  AND COALESCE(DWS_AE_MAIN_D.REJECT_FLAG, 0) = 0
  AND DWS_AE_MAIN_D.EVENT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033503_1 (膳食营养治疗不良事件上报例数)
-- 数据来源：从 DWS 表 DWS_AE_MAIN_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE
                    WHEN OUTP_QCTAG_AE_RPT.AE_NTR_CATEGORY_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.AE_NTR_CATEGORY_FLAG = '98176' THEN 0
                    ELSE NULL
          END, 0) = 1
              AND COALESCE(CASE
                    WHEN OUTP_QCTAG_AE_RPT.DN_AE_SOURCE_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.DN_AE_SOURCE_FLAG = '98176' THEN 0
                    ELSE NULL
          END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM OUTP_QCTAG_AE_RPT OUTP_QCTAG_AE_RPT
WHERE OUTP_QCTAG_AE_RPT.OUTP_AE_RPT_ID IS NOT NULL
  AND OUTP_QCTAG_AE_RPT.IS_DEL = 0
  AND COALESCE(NULL, 0) = 0
  AND OUTP_QCTAG_AE_RPT.EVENT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033503_1 (膳食营养治疗不良事件上报例数)
-- 数据来源：从旧 DataFactory 子作业 OUTP_QCTAG_AE_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE
                    WHEN AERS_EVENTITEM.NAME LIKE '%营养%' THEN 1
                    WHEN CASE
WHEN AERS_EVENTITEM.NAME LIKE '%营养%' 
THEN '98175'
ELSE '98176'
END = '98176' THEN 0
                    ELSE NULL
          END, 0) = 1
              AND COALESCE(CASE
                    WHEN AERS_EVENTITEM.NAME LIKE '%膳食%' THEN 1
                    WHEN CASE
WHEN AERS_EVENTITEM.NAME LIKE '%膳食%' 
THEN '98175'
ELSE '98176'
END = '98176' THEN 0
                    ELSE NULL
          END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM (
SELECT
DISTINCT AERS_EVENT.ID AS OUTP_AE_RPT_ID
FROM ODS_BLSJ.AERS_EVENT AERS_EVENT
LEFT JOIN ODS_BLSJ.AERS_EVENTITEM AERS_EVENTITEM ON AERS_EVENTITEM.ID = AERS_EVENT.SJEJLX
WHERE
AERS_EVENT.BRJZXS :: text = '0'
) MAIN
INNER JOIN ODS_BLSJ.AERS_EVENT AERS_EVENT ON main.OUTP_AE_RPT_ID = AERS_EVENT.ID
LEFT JOIN ODS_BLSJ.AERS_EVENTITEM AERS_EVENTITEM ON AERS_EVENTITEM.ID = AERS_EVENT.SJEJLX
WHERE
AERS_EVENT.BRJZXS :: text = '0'
  AND AERS_EVENT.ID IS NOT NULL
  AND 0 = 0
  AND COALESCE(NULL, 0) = 0
  AND (NULLIF(AERS_EVENT.FSRQ, '') :: timestamp) BETWEEN @kssj AND @jssj;
```

## HSI03033504_1 膳食营养治疗总例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033504_1 (膳食营养治疗总例数)
-- 表名：ads_inp_ntr_treatment_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dn_trt_case_cnt) molecule_value from ads_inp_ntr_treatment_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033504_1 (膳食营养治疗总例数)
-- 表名：DWS_INP_NTR_TREATMENT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_INP_NTR_TREATMENT_D.DN_THERAPY_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_NTR_TREATMENT_D DWS_INP_NTR_TREATMENT_D
INNER JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_NTR_TREATMENT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_NTR_TREATMENT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_NTR_TREATMENT_D.IS_DEL = 0
  AND DWS_INP_NTR_TREATMENT_D.TREATMENT_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033504_1 (膳食营养治疗总例数)
-- 数据来源：从 DWS 表 DWS_INP_NTR_TREATMENT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN NTR_QCTAG_TREAT_REC.DN_THERAPY_FLAG = '98175' THEN 1 WHEN NTR_QCTAG_TREAT_REC.DN_THERAPY_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM NTR_QCTAG_TREAT_REC NTR_QCTAG_TREAT_REC
  WHERE NTR_QCTAG_TREAT_REC.IS_DEL = 0
  AND NTR_QCTAG_TREAT_REC.NTR_TREAT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033504_1 (膳食营养治疗总例数)
-- 数据来源：从旧 DataFactory 子作业 NTR_QCTAG_TREAT_REC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NTR_QCTAG_TREAT_REC_MAIN AS (
SELECT DISTINCT
    oi.cli_order_item_id AS NTR_TREAT_REC_ID_NUM
FROM ods_win60.inp_cli_order_item oi
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
INNER JOIN ods_win60.inpatient_encounter ie
ON o.encounter_id = ie.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND (
LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(营养|肠内|肠外|膳食|饮食|静脉高营养|\mtpn\M)'
OR COALESCE(oi.nutrition_category_code,
     0) <> 0
)
),
TMP_NTR_QCTAG_TREAT_REC_01_DETAIL AS (
SELECT
    COALESCE(o.start_at,
     o.prescribed_at,
     oi.created_at) AS NTR_TREAT_AT,
    CASE
WHEN LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(膳食|饮食)' 
THEN '98175'
ELSE '98176'
END AS DN_THERAPY_FLAG,
    CAST(COALESCE(oi.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_NTR_QCTAG_TREAT_REC_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.NTR_TREAT_REC_ID_NUM = oi.cli_order_item_id
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
INNER JOIN ods_win60.inpatient_encounter ie
ON o.encounter_id = ie.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
),
TARGET_ROWS AS (
SELECT
    f.NTR_TREAT_AT AS NTR_TREAT_AT,
    f.DN_THERAPY_FLAG AS DN_THERAPY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_NTR_QCTAG_TREAT_REC_01_DETAIL f
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.DN_THERAPY_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.DN_THERAPY_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.NTR_TREAT_AT BETWEEN @kssj AND @jssj;
```

## HSI03033505_1 营养门诊投诉发生人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033505_1 (营养门诊投诉发生人次)
-- 表名：ads_outp_visit_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ntr_cpl_vis_cnt) molecule_value from ads_outp_visit_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033505_1 (营养门诊投诉发生人次)
-- 表名：DWS_OUTP_VISIT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_OUTP_VISIT_D.NTR_DEPT_FLAG, 0) = 1
                  AND COALESCE(DWS_OUTP_VISIT_D.NTR_OP_COMPLAINT_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_OUTP_VISIT_D DWS_OUTP_VISIT_D
LEFT JOIN ODR60.DWS_OUTP_ENCOUNTER_D DWS_OUTP_ENCOUNTER_D
    ON DWS_OUTP_VISIT_D.ENCOUNTER_ID = DWS_OUTP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_OUTP_VISIT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_OUTP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OUTP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OUTP_VISIT_D.IS_DEL = 0
  AND DWS_OUTP_VISIT_D.VISIT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033505_1 (营养门诊投诉发生人次)
-- 数据来源：从 DWS 表 DWS_OUTP_VISIT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE
        WHEN OUTP_QCTAG_ENC.NTR_DEPT_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_ENC.NTR_DEPT_FLAG = '98176' THEN 0
        ELSE NULL
    END, 0) = 1
                  AND COALESCE(CASE
        WHEN OUTP_QCTAG_ENC.NTR_OP_COMPLAINT_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_ENC.NTR_OP_COMPLAINT_FLAG = '98176' THEN 0
        ELSE NULL
    END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM OUTP_QCTAG_ENC OUTP_QCTAG_ENC
WHERE OUTP_QCTAG_ENC.ENCOUNTER_ID IS NOT NULL
  AND OUTP_QCTAG_ENC.IS_DEL = 0
  AND OUTP_QCTAG_ENC.VISIT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033505_1 (营养门诊投诉发生人次)
-- 数据来源：从旧 DataFactory 子作业 OUTP_QCTAG_ENC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OUTP_QCTAG_ENC_MAIN AS (
SELECT
    oe.encounter_id AS ENCOUNTER_ID_SRC,
    oe.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.outpatient_encounter oe
WHERE
oe.encounter_id IS NOT NULL

UNION
SELECT
r.encounter_id AS ENCOUNTER_ID_SRC,
r.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.register r
WHERE
r.encounter_id IS NOT NULL

UNION
SELECT
a.encounter_id AS ENCOUNTER_ID_SRC,
a.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.appointment a
WHERE
a.encounter_id IS NOT NULL

UNION
SELECT
de.encounter_id AS ENCOUNTER_ID_SRC,
de.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.diagnosis_principal dp
INNER JOIN
ods_win60.diagnosis_encounter de
ON
dp.diagnosis_encounter_id = de.diagnosis_encounter_id
WHERE
de.encounter_id IS NOT NULL

UNION
SELECT
co.encounter_id AS ENCOUNTER_ID_SRC,
co.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.clinical_order co
WHERE
co.encounter_id IS NOT NULL

UNION
SELECT
eq.encounter_id AS ENCOUNTER_ID_SRC,
eq.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.emr_qc_bill eq
WHERE
eq.encounter_id IS NOT NULL

),
TMP_OUTP_QCTAG_ENC_01_BASE AS (
SELECT
    CAST(oe.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
    COALESCE(oe.visited_at,
     oe.first_visited_at,
     oe.scheduled_at) AS VISIT_AT,
    CAST('98176' AS VARCHAR(8)) AS NTR_DEPT_FLAG,
    CAST('98176' AS VARCHAR(8)) AS NTR_OP_COMPLAINT_FLAG,
    CAST(COALESCE(oe.lake_del_flag,
     oe.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM
TMP_OUTP_QCTAG_ENC_MAIN m
INNER JOIN
ods_win60.outpatient_encounter oe
ON
m.ENCOUNTER_ID_SRC = oe.encounter_id
AND m.HOSPITAL_SOID_SRC = oe.hospital_soid
),
TMP_OUTP_QCTAG_ENC_99_FINAL AS (
SELECT
    b.encounter_id AS ENCOUNTER_ID,
    b.visit_at AS VISIT_AT,
    b.ntr_dept_flag AS NTR_DEPT_FLAG,
    b.ntr_op_complaint_flag AS NTR_OP_COMPLAINT_FLAG,
    b.is_del AS IS_DEL
FROM
TMP_OUTP_QCTAG_ENC_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.encounter_id AS ENCOUNTER_ID,
    f.visit_at AS VISIT_AT,
    f.ntr_op_complaint_flag AS NTR_OP_COMPLAINT_FLAG,
    f.ntr_dept_flag AS NTR_DEPT_FLAG,
    f.is_del AS IS_DEL
FROM
TMP_OUTP_QCTAG_ENC_99_FINAL f
)
SELECT SUM(CASE WHEN COALESCE(CASE
        WHEN TARGET_ROWS.NTR_DEPT_FLAG = '98175' THEN 1
        WHEN TARGET_ROWS.NTR_DEPT_FLAG = '98176' THEN 0
        ELSE NULL
    END, 0) = 1
                  AND COALESCE(CASE
        WHEN TARGET_ROWS.NTR_OP_COMPLAINT_FLAG = '98175' THEN 1
        WHEN TARGET_ROWS.NTR_OP_COMPLAINT_FLAG = '98176' THEN 0
        ELSE NULL
    END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.ENCOUNTER_ID IS NOT NULL
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.VISIT_AT BETWEEN @kssj AND @jssj;
```

## HSI03033506_1 营养门诊诊疗总人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033506_1 (营养门诊诊疗总人次)
-- 表名：ads_outp_visit_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ntr_vis_cnt) molecule_value from ads_outp_visit_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033506_1 (营养门诊诊疗总人次)
-- 表名：DWS_OUTP_VISIT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_OUTP_VISIT_D.NTR_DEPT_FLAG, 0) = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_OUTP_VISIT_D DWS_OUTP_VISIT_D
LEFT JOIN ODR60.DWS_OUTP_ENCOUNTER_D DWS_OUTP_ENCOUNTER_D
    ON DWS_OUTP_VISIT_D.ENCOUNTER_ID = DWS_OUTP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_OUTP_VISIT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_OUTP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OUTP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OUTP_VISIT_D.IS_DEL = 0
  AND DWS_OUTP_VISIT_D.VISIT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033506_1 (营养门诊诊疗总人次)
-- 数据来源：从 DWS 表 DWS_OUTP_VISIT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE
        WHEN OUTP_QCTAG_ENC.NTR_DEPT_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_ENC.NTR_DEPT_FLAG = '98176' THEN 0
        ELSE NULL
    END, 0) = 1 THEN 1 ELSE 0 END) HDW_VALUE
FROM OUTP_QCTAG_ENC OUTP_QCTAG_ENC
WHERE OUTP_QCTAG_ENC.ENCOUNTER_ID IS NOT NULL
  AND OUTP_QCTAG_ENC.IS_DEL = 0
  AND OUTP_QCTAG_ENC.VISIT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033506_1 (营养门诊诊疗总人次)
-- 数据来源：从旧 DataFactory 子作业 OUTP_QCTAG_ENC 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OUTP_QCTAG_ENC_MAIN AS (
SELECT
    oe.encounter_id AS ENCOUNTER_ID_SRC,
    oe.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.outpatient_encounter oe
WHERE
oe.encounter_id IS NOT NULL

UNION
SELECT
r.encounter_id AS ENCOUNTER_ID_SRC,
r.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.register r
WHERE
r.encounter_id IS NOT NULL

UNION
SELECT
a.encounter_id AS ENCOUNTER_ID_SRC,
a.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.appointment a
WHERE
a.encounter_id IS NOT NULL

UNION
SELECT
de.encounter_id AS ENCOUNTER_ID_SRC,
de.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.diagnosis_principal dp
INNER JOIN
ods_win60.diagnosis_encounter de
ON
dp.diagnosis_encounter_id = de.diagnosis_encounter_id
WHERE
de.encounter_id IS NOT NULL

UNION
SELECT
co.encounter_id AS ENCOUNTER_ID_SRC,
co.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.clinical_order co
WHERE
co.encounter_id IS NOT NULL

UNION
SELECT
eq.encounter_id AS ENCOUNTER_ID_SRC,
eq.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.emr_qc_bill eq
WHERE
eq.encounter_id IS NOT NULL

),
TMP_OUTP_QCTAG_ENC_01_BASE AS (
SELECT
    CAST(oe.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
    COALESCE(oe.visited_at,
     oe.first_visited_at,
     oe.scheduled_at) AS VISIT_AT,
    CAST('98176' AS VARCHAR(8)) AS NTR_DEPT_FLAG,
    CAST(COALESCE(oe.lake_del_flag,
     oe.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM
TMP_OUTP_QCTAG_ENC_MAIN m
INNER JOIN
ods_win60.outpatient_encounter oe
ON
m.ENCOUNTER_ID_SRC = oe.encounter_id
AND m.HOSPITAL_SOID_SRC = oe.hospital_soid
),
TMP_OUTP_QCTAG_ENC_99_FINAL AS (
SELECT
    b.encounter_id AS ENCOUNTER_ID,
    b.visit_at AS VISIT_AT,
    b.ntr_dept_flag AS NTR_DEPT_FLAG,
    b.is_del AS IS_DEL
FROM
TMP_OUTP_QCTAG_ENC_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.encounter_id AS ENCOUNTER_ID,
    f.visit_at AS VISIT_AT,
    f.ntr_dept_flag AS NTR_DEPT_FLAG,
    f.is_del AS IS_DEL
FROM
TMP_OUTP_QCTAG_ENC_99_FINAL f
)
SELECT SUM(CASE WHEN COALESCE(CASE
        WHEN TARGET_ROWS.NTR_DEPT_FLAG = '98175' THEN 1
        WHEN TARGET_ROWS.NTR_DEPT_FLAG = '98176' THEN 0
        ELSE NULL
    END, 0) = 1 THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.ENCOUNTER_ID IS NOT NULL
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.VISIT_AT BETWEEN @kssj AND @jssj;
```
