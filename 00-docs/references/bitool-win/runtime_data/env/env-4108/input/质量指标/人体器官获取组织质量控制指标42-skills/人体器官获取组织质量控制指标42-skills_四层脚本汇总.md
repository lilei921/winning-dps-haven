# 人体器官获取组织质量控制指标42-skills 四层脚本汇总

- 画布名称：人体器官获取组织质量控制指标42-skills
- screen_id：500459502075709441
- 画布 ID：500459502075709450
- 可生成口径数量（原子/派生）：38
- 四层全部生成指标数量：38
- 生成时间：2026-12-08 00:00:18

## HSI03034615_1 OPO报送潜在器官捐献者人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034615_1 (OPO报送潜在器官捐献者人次)
-- 表名：ads_pub_opo_ref_d
-- 生成方式：使用 sql_middle 原始口径

select sum(opo_ref_pat_cnt) molecule_value from ads_pub_opo_ref_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034615_1 (OPO报送潜在器官捐献者人次)
-- 表名：DWS_PUB_OPO_REF_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_REF_D.OPO_REF_PAT_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_REF_D DWS_PUB_OPO_REF_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_PUB_OPO_REF_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_PUB_OPO_REF_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_PUB_OPO_REF_D.IS_DEL = 0
  AND DWS_PUB_OPO_REF_D.OPO_REF_PAT_FLAG = 1
  AND DWS_PUB_OPO_REF_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034615_1 (OPO报送潜在器官捐献者人次)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_REF_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_INTENT_RPT.OPO_REF_PAT_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_INTENT_RPT OPO_QCTAG_INTENT_RPT
  WHERE OPO_QCTAG_INTENT_RPT.IS_DEL = 0
  AND OPO_QCTAG_INTENT_RPT.OPO_REF_PAT_FLAG = '98175'
  AND OPO_QCTAG_INTENT_RPT.OPO_INTENT_RPT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034615_1 (OPO报送潜在器官捐献者人次)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_INTENT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_INTENT_RPT_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS OPO_INTENT_RPT_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS OPO_INTENT_RPT_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_INTENT_RPT_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS OPO_INTENT_RPT_AT,
    '98176' AS OPO_REF_PAT_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_INTENT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_INTENT_RPT_99_FINAL AS (
SELECT
    f.OPO_INTENT_RPT_AT AS OPO_INTENT_RPT_AT,
    f.OPO_REF_PAT_FLAG AS OPO_REF_PAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_INTENT_RPT_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.OPO_INTENT_RPT_AT AS OPO_INTENT_RPT_AT,
    f.OPO_REF_PAT_FLAG AS OPO_REF_PAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_INTENT_RPT_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.OPO_REF_PAT_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.OPO_REF_PAT_FLAG = '98175'
  AND TARGET_ROWS.OPO_INTENT_RPT_AT BETWEEN @kssj AND @jssj;
```

## HSI03034616_1 院内死亡人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034616_1 (院内死亡人次)
-- 表名：ads_inp_death_d
-- 生成方式：使用 sql_middle 原始口径

select sum(death_pat_cnt) molecule_value from ads_inp_death_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034616_1 (院内死亡人次)
-- 表名：DWS_INP_RECORD_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DWS_INP_RECORD_D.ENCOUNTER_ID)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_RECORD_D DWS_INP_RECORD_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_RECORD_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND COALESCE(DWS_INP_ENCOUNTER_D.IS_DEL, 0) = 0
WHERE COALESCE(DWS_INP_RECORD_D.IS_DEL, 0) = 0
  AND DWS_INP_RECORD_D.DEATH_TIME IS NOT NULL
  AND DWS_INP_RECORD_D.DEATH_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034616_1 (院内死亡人次)
-- 数据来源：从 DWS 表 DWS_INP_RECORD_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(INP_QCTAG_ENCOUNTER.ENCOUNTER_ID)::NUMERIC(19,0) HDW_VALUE
FROM INP_QCTAG_ENCOUNTER INP_QCTAG_ENCOUNTER
  WHERE COALESCE(INP_QCTAG_ENCOUNTER.IS_DEL, 0) = 0
  AND INP_QCTAG_ENCOUNTER.DEATH_AT IS NOT NULL
  AND INP_QCTAG_ENCOUNTER.DEATH_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034616_1 (院内死亡人次)
-- 数据来源：从旧 DataFactory 子作业 INP_QCTAG_ENCOUNTER 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_INP_QCTAG_ENCOUNTER_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
hos.id AS HOSPITAL_SOID,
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
TMP_INP_QCTAG_ENCOUNTER_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(COALESCE(ie.lake_del_flag,
     ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
COALESCE(ie.is_del,
     0) = 0
),
TMP_INP_QCTAG_ENCOUNTER_12_MAHP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(mahp.death_at,
     mahp.discharged_time,
     mahp.out_hosp_dtime)) AS DEATH_AT
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.inp_emr_mahp mahp
ON m.ENCOUNTER_ID_NUM = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
AND mahp.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_99_FINAL AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    mh.DEATH_AT AS DEATH_AT,
    b.IS_DEL AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_01_BASE b
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_12_MAHP mh
ON b.ENCOUNTER_ID = mh.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID,
    f.DEATH_AT AS DEATH_AT,
    f.IS_DEL AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_99_FINAL f
)
SELECT COUNT(TARGET_ROWS.ENCOUNTER_ID)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE COALESCE(TARGET_ROWS.IS_DEL, 0) = 0
  AND TARGET_ROWS.DEATH_AT IS NOT NULL
  AND TARGET_ROWS.DEATH_AT BETWEEN @kssj AND @jssj;
```

## HSI03034617_1 器官捐献者人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 表名：ads_pub_opo_don_d
-- 生成方式：使用 sql_middle 原始口径

select sum(opo_donor_cnt) molecule_value from ads_pub_opo_don_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 表名：DWS_PUB_OPO_DON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_DON_D DWS_PUB_OPO_DON_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_PUB_OPO_DON_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_PUB_OPO_DON_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_PUB_OPO_DON_D.IS_DEL = 0
  AND DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
  AND DWS_PUB_OPO_DON_D.DONATION_CONFIRM_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_DON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_DON_RPT OPO_QCTAG_DON_RPT
  WHERE OPO_QCTAG_DON_RPT.IS_DEL = 0
  AND OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
  AND OPO_QCTAG_DON_RPT.DONATION_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_DON_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_DON_RPT_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_DON_RPT_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS DONATION_AT,
    '98176' AS DONOR_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_DON_RPT_99_FINAL AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DONOR_FLAG = '98175'
  AND TARGET_ROWS.DONATION_AT BETWEEN @kssj AND @jssj;
```

## HSI03034616_1 院内死亡人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034616_1 (院内死亡人次)
-- 表名：ads_inp_death_d
-- 生成方式：使用 sql_middle 原始口径

select sum(death_pat_cnt) molecule_value from ads_inp_death_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034616_1 (院内死亡人次)
-- 表名：DWS_INP_RECORD_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DWS_INP_RECORD_D.ENCOUNTER_ID)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_RECORD_D DWS_INP_RECORD_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_RECORD_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND COALESCE(DWS_INP_ENCOUNTER_D.IS_DEL, 0) = 0
WHERE COALESCE(DWS_INP_RECORD_D.IS_DEL, 0) = 0
  AND DWS_INP_RECORD_D.DEATH_TIME IS NOT NULL
  AND DWS_INP_RECORD_D.DEATH_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034616_1 (院内死亡人次)
-- 数据来源：从 DWS 表 DWS_INP_RECORD_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(INP_QCTAG_ENCOUNTER.ENCOUNTER_ID)::NUMERIC(19,0) HDW_VALUE
FROM INP_QCTAG_ENCOUNTER INP_QCTAG_ENCOUNTER
  WHERE COALESCE(INP_QCTAG_ENCOUNTER.IS_DEL, 0) = 0
  AND INP_QCTAG_ENCOUNTER.DEATH_AT IS NOT NULL
  AND INP_QCTAG_ENCOUNTER.DEATH_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034616_1 (院内死亡人次)
-- 数据来源：从旧 DataFactory 子作业 INP_QCTAG_ENCOUNTER 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_INP_QCTAG_ENCOUNTER_MAIN AS (
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
hos.id AS HOSPITAL_SOID,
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
TMP_INP_QCTAG_ENCOUNTER_01_BASE AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(COALESCE(ie.lake_del_flag,
     ie.is_del,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
COALESCE(ie.is_del,
     0) = 0
),
TMP_INP_QCTAG_ENCOUNTER_12_MAHP AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(COALESCE(mahp.death_at,
     mahp.discharged_time,
     mahp.out_hosp_dtime)) AS DEATH_AT
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.inp_emr_mahp mahp
ON m.ENCOUNTER_ID_NUM = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
AND mahp.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_99_FINAL AS (
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    mh.DEATH_AT AS DEATH_AT,
    b.IS_DEL AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_01_BASE b
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_12_MAHP mh
ON b.ENCOUNTER_ID = mh.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID,
    f.DEATH_AT AS DEATH_AT,
    f.IS_DEL AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_99_FINAL f
)
SELECT COUNT(TARGET_ROWS.ENCOUNTER_ID)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE COALESCE(TARGET_ROWS.IS_DEL, 0) = 0
  AND TARGET_ROWS.DEATH_AT IS NOT NULL
  AND TARGET_ROWS.DEATH_AT BETWEEN @kssj AND @jssj;
```

## HSI03034618_1 完成器官获取捐献者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034618_1 (完成器官获取捐献者人次)
-- 表名：ads_pub_opo_don_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_procure_completed_cnt) molecule_value from ads_pub_opo_don_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034618_1 (完成器官获取捐献者人次)
-- 表名：DWS_PUB_OPO_DON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_DON_D.ORGAN_PROCURE_COMPLETED_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_DON_D DWS_PUB_OPO_DON_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_PUB_OPO_DON_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_PUB_OPO_DON_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_PUB_OPO_DON_D.IS_DEL = 0
  AND DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
  AND DWS_PUB_OPO_DON_D.DONATION_CONFIRM_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034618_1 (完成器官获取捐献者人次)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_DON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_DON_RPT.ORG_PROC_FIN_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_DON_RPT OPO_QCTAG_DON_RPT
  WHERE OPO_QCTAG_DON_RPT.IS_DEL = 0
  AND OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
  AND OPO_QCTAG_DON_RPT.DONATION_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034618_1 (完成器官获取捐献者人次)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_DON_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_DON_RPT_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_DON_RPT_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS DONATION_AT,
    '98176' AS DONOR_FLAG,
    '98176' AS ORG_PROC_FIN_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_DON_RPT_99_FINAL AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.ORG_PROC_FIN_FLAG AS ORG_PROC_FIN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.ORG_PROC_FIN_FLAG AS ORG_PROC_FIN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.ORG_PROC_FIN_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DONOR_FLAG = '98175'
  AND TARGET_ROWS.DONATION_AT BETWEEN @kssj AND @jssj;
```

## HSI03034615_1 OPO报送潜在器官捐献者人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034615_1 (OPO报送潜在器官捐献者人次)
-- 表名：ads_pub_opo_ref_d
-- 生成方式：使用 sql_middle 原始口径

select sum(opo_ref_pat_cnt) molecule_value from ads_pub_opo_ref_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034615_1 (OPO报送潜在器官捐献者人次)
-- 表名：DWS_PUB_OPO_REF_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_REF_D.OPO_REF_PAT_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_REF_D DWS_PUB_OPO_REF_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_PUB_OPO_REF_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_PUB_OPO_REF_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_PUB_OPO_REF_D.IS_DEL = 0
  AND DWS_PUB_OPO_REF_D.OPO_REF_PAT_FLAG = 1
  AND DWS_PUB_OPO_REF_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034615_1 (OPO报送潜在器官捐献者人次)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_REF_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_INTENT_RPT.OPO_REF_PAT_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_INTENT_RPT OPO_QCTAG_INTENT_RPT
  WHERE OPO_QCTAG_INTENT_RPT.IS_DEL = 0
  AND OPO_QCTAG_INTENT_RPT.OPO_REF_PAT_FLAG = '98175'
  AND OPO_QCTAG_INTENT_RPT.OPO_INTENT_RPT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034615_1 (OPO报送潜在器官捐献者人次)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_INTENT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_INTENT_RPT_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS OPO_INTENT_RPT_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS OPO_INTENT_RPT_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_INTENT_RPT_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS OPO_INTENT_RPT_AT,
    '98176' AS OPO_REF_PAT_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_INTENT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_INTENT_RPT_99_FINAL AS (
SELECT
    f.OPO_INTENT_RPT_AT AS OPO_INTENT_RPT_AT,
    f.OPO_REF_PAT_FLAG AS OPO_REF_PAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_INTENT_RPT_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.OPO_INTENT_RPT_AT AS OPO_INTENT_RPT_AT,
    f.OPO_REF_PAT_FLAG AS OPO_REF_PAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_INTENT_RPT_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.OPO_REF_PAT_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.OPO_REF_PAT_FLAG = '98175'
  AND TARGET_ROWS.OPO_INTENT_RPT_AT BETWEEN @kssj AND @jssj;
```

## HSI03034619_1 移植器官例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034619_1 (移植器官例数)
-- 表名：ads_pub_opo_org_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_completed_cnt) molecule_value from ads_pub_opo_org_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034619_1 (移植器官例数)
-- 表名：DWS_PUB_OPO_ORG_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_ORG_D.ORGAN_TXPL_COMPLETED_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_ORG_D DWS_PUB_OPO_ORG_D
WHERE DWS_PUB_OPO_ORG_D.IS_DEL = 0
  AND DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
  AND DWS_PUB_OPO_ORG_D.ORGAN_PROCUREMENT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034619_1 (移植器官例数)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_ORG_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_ORG_DETA.ORG_TX_FIN_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_ORG_DETA OPO_QCTAG_ORG_DETA
  WHERE OPO_QCTAG_ORG_DETA.IS_DEL = 0
  AND OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
  AND OPO_QCTAG_ORG_DETA.ORG_PROC_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034619_1 (移植器官例数)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_ORG_DETA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_ORG_DETA_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_ORG_DETA_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS ORG_PROC_AT,
    '98176' AS PROC_ORG_FLAG,
    '98176' AS ORG_TX_FIN_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_ORG_DETA_99_FINAL AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.ORG_TX_FIN_FLAG AS ORG_TX_FIN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.ORG_TX_FIN_FLAG AS ORG_TX_FIN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.ORG_TX_FIN_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROC_ORG_FLAG = '98175'
  AND TARGET_ROWS.ORG_PROC_AT BETWEEN @kssj AND @jssj;
```

## HSI03034617_1 器官捐献者人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 表名：ads_pub_opo_don_d
-- 生成方式：使用 sql_middle 原始口径

select sum(opo_donor_cnt) molecule_value from ads_pub_opo_don_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 表名：DWS_PUB_OPO_DON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_DON_D DWS_PUB_OPO_DON_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_PUB_OPO_DON_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_PUB_OPO_DON_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_PUB_OPO_DON_D.IS_DEL = 0
  AND DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
  AND DWS_PUB_OPO_DON_D.DONATION_CONFIRM_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_DON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_DON_RPT OPO_QCTAG_DON_RPT
  WHERE OPO_QCTAG_DON_RPT.IS_DEL = 0
  AND OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
  AND OPO_QCTAG_DON_RPT.DONATION_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_DON_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_DON_RPT_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_DON_RPT_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS DONATION_AT,
    '98176' AS DONOR_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_DON_RPT_99_FINAL AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DONOR_FLAG = '98175'
  AND TARGET_ROWS.DONATION_AT BETWEEN @kssj AND @jssj;
```

## HSI03034620_1 DBD捐献者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034620_1 (DBD捐献者人次)
-- 表名：ads_pub_opo_don_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dbd_donor_cnt) molecule_value from ads_pub_opo_don_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034620_1 (DBD捐献者人次)
-- 表名：DWS_PUB_OPO_DON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_DON_D.DBD_DONOR_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_DON_D DWS_PUB_OPO_DON_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_PUB_OPO_DON_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_PUB_OPO_DON_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_PUB_OPO_DON_D.IS_DEL = 0
  AND DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
  AND DWS_PUB_OPO_DON_D.DONATION_CONFIRM_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034620_1 (DBD捐献者人次)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_DON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_DON_RPT.DBD_DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_DON_RPT OPO_QCTAG_DON_RPT
  WHERE OPO_QCTAG_DON_RPT.IS_DEL = 0
  AND OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
  AND OPO_QCTAG_DON_RPT.DONATION_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034620_1 (DBD捐献者人次)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_DON_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_DON_RPT_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_DON_RPT_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS DONATION_AT,
    '98176' AS DONOR_FLAG,
    '98176' AS DBD_DONOR_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_DON_RPT_99_FINAL AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.DBD_DONOR_FLAG AS DBD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.DBD_DONOR_FLAG AS DBD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.DBD_DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DONOR_FLAG = '98175'
  AND TARGET_ROWS.DONATION_AT BETWEEN @kssj AND @jssj;
```

## HSI03034617_1 器官捐献者人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 表名：ads_pub_opo_don_d
-- 生成方式：使用 sql_middle 原始口径

select sum(opo_donor_cnt) molecule_value from ads_pub_opo_don_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 表名：DWS_PUB_OPO_DON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_DON_D DWS_PUB_OPO_DON_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_PUB_OPO_DON_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_PUB_OPO_DON_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_PUB_OPO_DON_D.IS_DEL = 0
  AND DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
  AND DWS_PUB_OPO_DON_D.DONATION_CONFIRM_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_DON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_DON_RPT OPO_QCTAG_DON_RPT
  WHERE OPO_QCTAG_DON_RPT.IS_DEL = 0
  AND OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
  AND OPO_QCTAG_DON_RPT.DONATION_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_DON_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_DON_RPT_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_DON_RPT_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS DONATION_AT,
    '98176' AS DONOR_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_DON_RPT_99_FINAL AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DONOR_FLAG = '98175'
  AND TARGET_ROWS.DONATION_AT BETWEEN @kssj AND @jssj;
```

## HSI03034621_1 DCD捐献者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034621_1 (DCD捐献者人次)
-- 表名：ads_pub_opo_don_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dcd_donor_cnt) molecule_value from ads_pub_opo_don_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034621_1 (DCD捐献者人次)
-- 表名：DWS_PUB_OPO_DON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_DON_D.DCD_DONOR_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_DON_D DWS_PUB_OPO_DON_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_PUB_OPO_DON_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_PUB_OPO_DON_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_PUB_OPO_DON_D.IS_DEL = 0
  AND DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
  AND DWS_PUB_OPO_DON_D.DONATION_CONFIRM_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034621_1 (DCD捐献者人次)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_DON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_DON_RPT.DCD_DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_DON_RPT OPO_QCTAG_DON_RPT
  WHERE OPO_QCTAG_DON_RPT.IS_DEL = 0
  AND OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
  AND OPO_QCTAG_DON_RPT.DONATION_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034621_1 (DCD捐献者人次)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_DON_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_DON_RPT_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_DON_RPT_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS DONATION_AT,
    '98176' AS DONOR_FLAG,
    '98176' AS DCD_DONOR_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_DON_RPT_99_FINAL AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.DCD_DONOR_FLAG AS DCD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.DCD_DONOR_FLAG AS DCD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.DCD_DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DONOR_FLAG = '98175'
  AND TARGET_ROWS.DONATION_AT BETWEEN @kssj AND @jssj;
```

## HSI03034617_1 器官捐献者人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 表名：ads_pub_opo_don_d
-- 生成方式：使用 sql_middle 原始口径

select sum(opo_donor_cnt) molecule_value from ads_pub_opo_don_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 表名：DWS_PUB_OPO_DON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_DON_D DWS_PUB_OPO_DON_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_PUB_OPO_DON_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_PUB_OPO_DON_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_PUB_OPO_DON_D.IS_DEL = 0
  AND DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
  AND DWS_PUB_OPO_DON_D.DONATION_CONFIRM_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_DON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_DON_RPT OPO_QCTAG_DON_RPT
  WHERE OPO_QCTAG_DON_RPT.IS_DEL = 0
  AND OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
  AND OPO_QCTAG_DON_RPT.DONATION_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_DON_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_DON_RPT_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_DON_RPT_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS DONATION_AT,
    '98176' AS DONOR_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_DON_RPT_99_FINAL AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DONOR_FLAG = '98175'
  AND TARGET_ROWS.DONATION_AT BETWEEN @kssj AND @jssj;
```

## HSI03034622_1 DBCD捐献者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034622_1 (DBCD捐献者人次)
-- 表名：ads_pub_opo_don_d
-- 生成方式：使用 sql_middle 原始口径

select sum(dbcd_donor_cnt) molecule_value from ads_pub_opo_don_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034622_1 (DBCD捐献者人次)
-- 表名：DWS_PUB_OPO_DON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_DON_D.DBCD_DONOR_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_DON_D DWS_PUB_OPO_DON_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_PUB_OPO_DON_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_PUB_OPO_DON_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_PUB_OPO_DON_D.IS_DEL = 0
  AND DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
  AND DWS_PUB_OPO_DON_D.DONATION_CONFIRM_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034622_1 (DBCD捐献者人次)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_DON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_DON_RPT.DBCD_DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_DON_RPT OPO_QCTAG_DON_RPT
  WHERE OPO_QCTAG_DON_RPT.IS_DEL = 0
  AND OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
  AND OPO_QCTAG_DON_RPT.DONATION_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034622_1 (DBCD捐献者人次)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_DON_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_DON_RPT_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_DON_RPT_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS DONATION_AT,
    '98176' AS DONOR_FLAG,
    '98176' AS DBCD_DONOR_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_DON_RPT_99_FINAL AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.DBCD_DONOR_FLAG AS DBCD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.DBCD_DONOR_FLAG AS DBCD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.DBCD_DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DONOR_FLAG = '98175'
  AND TARGET_ROWS.DONATION_AT BETWEEN @kssj AND @jssj;
```

## HSI03034617_1 器官捐献者人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 表名：ads_pub_opo_don_d
-- 生成方式：使用 sql_middle 原始口径

select sum(opo_donor_cnt) molecule_value from ads_pub_opo_don_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 表名：DWS_PUB_OPO_DON_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_DON_D DWS_PUB_OPO_DON_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_PUB_OPO_DON_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_PUB_OPO_DON_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_PUB_OPO_DON_D.IS_DEL = 0
  AND DWS_PUB_OPO_DON_D.OPO_DONOR_FLAG = 1
  AND DWS_PUB_OPO_DON_D.DONATION_CONFIRM_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_DON_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_DON_RPT OPO_QCTAG_DON_RPT
  WHERE OPO_QCTAG_DON_RPT.IS_DEL = 0
  AND OPO_QCTAG_DON_RPT.DONOR_FLAG = '98175'
  AND OPO_QCTAG_DON_RPT.DONATION_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034617_1 (器官捐献者人次)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_DON_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_DON_RPT_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DONATION_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_DON_RPT_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS DONATION_AT,
    '98176' AS DONOR_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_DON_RPT_99_FINAL AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.DONATION_AT AS DONATION_AT,
    f.DONOR_FLAG AS DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_DON_RPT_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.DONOR_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DONOR_FLAG = '98175'
  AND TARGET_ROWS.DONATION_AT BETWEEN @kssj AND @jssj;
```

## HSI03034619_1 移植器官例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034619_1 (移植器官例数)
-- 表名：ads_pub_opo_org_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_completed_cnt) molecule_value from ads_pub_opo_org_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034619_1 (移植器官例数)
-- 表名：DWS_PUB_OPO_ORG_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_ORG_D.ORGAN_TXPL_COMPLETED_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_ORG_D DWS_PUB_OPO_ORG_D
WHERE DWS_PUB_OPO_ORG_D.IS_DEL = 0
  AND DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
  AND DWS_PUB_OPO_ORG_D.ORGAN_PROCUREMENT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034619_1 (移植器官例数)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_ORG_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_ORG_DETA.ORG_TX_FIN_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_ORG_DETA OPO_QCTAG_ORG_DETA
  WHERE OPO_QCTAG_ORG_DETA.IS_DEL = 0
  AND OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
  AND OPO_QCTAG_ORG_DETA.ORG_PROC_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034619_1 (移植器官例数)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_ORG_DETA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_ORG_DETA_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_ORG_DETA_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS ORG_PROC_AT,
    '98176' AS PROC_ORG_FLAG,
    '98176' AS ORG_TX_FIN_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_ORG_DETA_99_FINAL AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.ORG_TX_FIN_FLAG AS ORG_TX_FIN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.ORG_TX_FIN_FLAG AS ORG_TX_FIN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.ORG_TX_FIN_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROC_ORG_FLAG = '98175'
  AND TARGET_ROWS.ORG_PROC_AT BETWEEN @kssj AND @jssj;
```

## HSI03034623_1 获取器官例数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034623_1 (获取器官例数)
-- 表名：ads_pub_opo_org_d
-- 生成方式：使用 sql_middle 原始口径

select sum(procured_organ_cnt) molecule_value from ads_pub_opo_org_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034623_1 (获取器官例数)
-- 表名：DWS_PUB_OPO_ORG_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_ORG_D DWS_PUB_OPO_ORG_D
WHERE DWS_PUB_OPO_ORG_D.IS_DEL = 0
  AND DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
  AND DWS_PUB_OPO_ORG_D.ORGAN_PROCUREMENT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034623_1 (获取器官例数)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_ORG_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_ORG_DETA OPO_QCTAG_ORG_DETA
  WHERE OPO_QCTAG_ORG_DETA.IS_DEL = 0
  AND OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
  AND OPO_QCTAG_ORG_DETA.ORG_PROC_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034623_1 (获取器官例数)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_ORG_DETA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_ORG_DETA_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_ORG_DETA_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS ORG_PROC_AT,
    '98176' AS PROC_ORG_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_ORG_DETA_99_FINAL AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.PROC_ORG_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROC_ORG_FLAG = '98175'
  AND TARGET_ROWS.ORG_PROC_AT BETWEEN @kssj AND @jssj;
```

## HSI03034624_1 获取前活检器官例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034624_1 (获取前活检器官例数)
-- 表名：ads_pub_opo_org_d
-- 生成方式：使用 sql_middle 原始口径

select sum(pre_procurement_biopsy_cnt) molecule_value from ads_pub_opo_org_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034624_1 (获取前活检器官例数)
-- 表名：DWS_PUB_OPO_ORG_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_ORG_D.PRE_PROCUREMENT_BIOPSY_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_ORG_D DWS_PUB_OPO_ORG_D
WHERE DWS_PUB_OPO_ORG_D.IS_DEL = 0
  AND DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
  AND DWS_PUB_OPO_ORG_D.ORGAN_PROCUREMENT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034624_1 (获取前活检器官例数)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_ORG_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_ORG_DETA.PRE_PROC_BIOP_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_ORG_DETA OPO_QCTAG_ORG_DETA
  WHERE OPO_QCTAG_ORG_DETA.IS_DEL = 0
  AND OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
  AND OPO_QCTAG_ORG_DETA.ORG_PROC_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034624_1 (获取前活检器官例数)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_ORG_DETA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_ORG_DETA_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_ORG_DETA_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS ORG_PROC_AT,
    '98176' AS PROC_ORG_FLAG,
    '98176' AS PRE_PROC_BIOP_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_ORG_DETA_99_FINAL AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.PRE_PROC_BIOP_FLAG AS PRE_PROC_BIOP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.PRE_PROC_BIOP_FLAG AS PRE_PROC_BIOP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.PRE_PROC_BIOP_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROC_ORG_FLAG = '98175'
  AND TARGET_ROWS.ORG_PROC_AT BETWEEN @kssj AND @jssj;
```

## HSI03034623_1 获取器官例数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034623_1 (获取器官例数)
-- 表名：ads_pub_opo_org_d
-- 生成方式：使用 sql_middle 原始口径

select sum(procured_organ_cnt) molecule_value from ads_pub_opo_org_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034623_1 (获取器官例数)
-- 表名：DWS_PUB_OPO_ORG_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_ORG_D DWS_PUB_OPO_ORG_D
WHERE DWS_PUB_OPO_ORG_D.IS_DEL = 0
  AND DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
  AND DWS_PUB_OPO_ORG_D.ORGAN_PROCUREMENT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034623_1 (获取器官例数)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_ORG_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_ORG_DETA OPO_QCTAG_ORG_DETA
  WHERE OPO_QCTAG_ORG_DETA.IS_DEL = 0
  AND OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
  AND OPO_QCTAG_ORG_DETA.ORG_PROC_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034623_1 (获取器官例数)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_ORG_DETA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_ORG_DETA_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_ORG_DETA_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS ORG_PROC_AT,
    '98176' AS PROC_ORG_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_ORG_DETA_99_FINAL AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.PROC_ORG_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROC_ORG_FLAG = '98175'
  AND TARGET_ROWS.ORG_PROC_AT BETWEEN @kssj AND @jssj;
```

## HSI03034625_1 获取后活检器官例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034625_1 (获取后活检器官例数)
-- 表名：ads_pub_opo_org_d
-- 生成方式：使用 sql_middle 原始口径

select sum(post_procurement_biopsy_cnt) molecule_value from ads_pub_opo_org_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034625_1 (获取后活检器官例数)
-- 表名：DWS_PUB_OPO_ORG_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_ORG_D.POST_PROCUREMENT_BIOPSY_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_ORG_D DWS_PUB_OPO_ORG_D
WHERE DWS_PUB_OPO_ORG_D.IS_DEL = 0
  AND DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
  AND DWS_PUB_OPO_ORG_D.ORGAN_PROCUREMENT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034625_1 (获取后活检器官例数)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_ORG_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_ORG_DETA.POST_PROC_BIOP_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_ORG_DETA OPO_QCTAG_ORG_DETA
  WHERE OPO_QCTAG_ORG_DETA.IS_DEL = 0
  AND OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
  AND OPO_QCTAG_ORG_DETA.ORG_PROC_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034625_1 (获取后活检器官例数)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_ORG_DETA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_ORG_DETA_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_ORG_DETA_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS ORG_PROC_AT,
    '98176' AS PROC_ORG_FLAG,
    '98176' AS POST_PROC_BIOP_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_ORG_DETA_99_FINAL AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.POST_PROC_BIOP_FLAG AS POST_PROC_BIOP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.POST_PROC_BIOP_FLAG AS POST_PROC_BIOP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.POST_PROC_BIOP_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROC_ORG_FLAG = '98175'
  AND TARGET_ROWS.ORG_PROC_AT BETWEEN @kssj AND @jssj;
```

## HSI03034623_1 获取器官例数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034623_1 (获取器官例数)
-- 表名：ads_pub_opo_org_d
-- 生成方式：使用 sql_middle 原始口径

select sum(procured_organ_cnt) molecule_value from ads_pub_opo_org_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034623_1 (获取器官例数)
-- 表名：DWS_PUB_OPO_ORG_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_ORG_D DWS_PUB_OPO_ORG_D
WHERE DWS_PUB_OPO_ORG_D.IS_DEL = 0
  AND DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
  AND DWS_PUB_OPO_ORG_D.ORGAN_PROCUREMENT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034623_1 (获取器官例数)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_ORG_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_ORG_DETA OPO_QCTAG_ORG_DETA
  WHERE OPO_QCTAG_ORG_DETA.IS_DEL = 0
  AND OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
  AND OPO_QCTAG_ORG_DETA.ORG_PROC_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034623_1 (获取器官例数)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_ORG_DETA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_ORG_DETA_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_ORG_DETA_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS ORG_PROC_AT,
    '98176' AS PROC_ORG_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_ORG_DETA_99_FINAL AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.PROC_ORG_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROC_ORG_FLAG = '98175'
  AND TARGET_ROWS.ORG_PROC_AT BETWEEN @kssj AND @jssj;
```

## HSI03034627_1 保存液培养阳性器官例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034627_1 (保存液培养阳性器官例数)
-- 表名：ads_pub_opo_org_d
-- 生成方式：使用 sql_middle 原始口径

select sum(preservation_culture_pos_cnt) molecule_value from ads_pub_opo_org_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034627_1 (保存液培养阳性器官例数)
-- 表名：DWS_PUB_OPO_ORG_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_ORG_D.PRESERVATION_CULTURE_POS_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_ORG_D DWS_PUB_OPO_ORG_D
WHERE DWS_PUB_OPO_ORG_D.IS_DEL = 0
  AND DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
  AND DWS_PUB_OPO_ORG_D.ORGAN_PROCUREMENT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034627_1 (保存液培养阳性器官例数)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_ORG_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_ORG_DETA.PRES_CUL_POS_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_ORG_DETA OPO_QCTAG_ORG_DETA
  WHERE OPO_QCTAG_ORG_DETA.IS_DEL = 0
  AND OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
  AND OPO_QCTAG_ORG_DETA.ORG_PROC_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034627_1 (保存液培养阳性器官例数)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_ORG_DETA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_ORG_DETA_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_ORG_DETA_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS ORG_PROC_AT,
    '98176' AS PROC_ORG_FLAG,
    '98176' AS PRES_CUL_POS_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_ORG_DETA_99_FINAL AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.PRES_CUL_POS_FLAG AS PRES_CUL_POS_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.PRES_CUL_POS_FLAG AS PRES_CUL_POS_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.PRES_CUL_POS_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROC_ORG_FLAG = '98175'
  AND TARGET_ROWS.ORG_PROC_AT BETWEEN @kssj AND @jssj;
```

## HSI03034623_1 获取器官例数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034623_1 (获取器官例数)
-- 表名：ads_pub_opo_org_d
-- 生成方式：使用 sql_middle 原始口径

select sum(procured_organ_cnt) molecule_value from ads_pub_opo_org_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034623_1 (获取器官例数)
-- 表名：DWS_PUB_OPO_ORG_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE
        WHEN DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_PUB_OPO_ORG_D DWS_PUB_OPO_ORG_D
WHERE DWS_PUB_OPO_ORG_D.IS_DEL = 0
  AND DWS_PUB_OPO_ORG_D.PROCURED_ORGAN_FLAG = 1
  AND DWS_PUB_OPO_ORG_D.ORGAN_PROCUREMENT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034623_1 (获取器官例数)
-- 数据来源：从 DWS 表 DWS_PUB_OPO_ORG_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE
        WHEN OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPO_QCTAG_ORG_DETA OPO_QCTAG_ORG_DETA
  WHERE OPO_QCTAG_ORG_DETA.IS_DEL = 0
  AND OPO_QCTAG_ORG_DETA.PROC_ORG_FLAG = '98175'
  AND OPO_QCTAG_ORG_DETA.ORG_PROC_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034623_1 (获取器官例数)
-- 数据来源：从旧 DataFactory 子作业 OPO_QCTAG_ORG_DETA 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPO_QCTAG_ORG_DETA_MAIN AS (
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


UNION
SELECT DISTINCT
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS SOURCE_SURGERY_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     ''))) AS DON_ORGAN_ID,
COALESCE(CAST(org.id AS VARCHAR),
     '1') AS HOSP_SCOPE_SOID,
COALESCE(CAST(hos.id AS VARCHAR),
     '1') AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'


),
TMP_OPO_QCTAG_ORG_DETA_01_BASE AS (
SELECT
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN surg.starttime::timestamp
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$' 
THEN to_timestamp(surg.starttime,
     'YYYYMMDD')
ELSE NULL::timestamp
END AS ORG_PROC_AT,
    '98176' AS PROC_ORG_FLAG,
    CAST(COALESCE(surg.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR),
     md5(surg.visitid || '|' || COALESCE(surg.designedoptcode,
     '') || '|' || COALESCE(surg.starttime,
     '')))
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
(
COALESCE(surg.designedoptname,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptname,
     '') LIKE '%摘取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%移植%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%器官%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%获取%'
OR COALESCE(surg.designedoptcode,
     '') LIKE '%摘取%'
)
),
TMP_OPO_QCTAG_ORG_DETA_99_FINAL AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_01_BASE f
),
TARGET_ROWS AS (
SELECT
    f.ORG_PROC_AT AS ORG_PROC_AT,
    f.PROC_ORG_FLAG AS PROC_ORG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPO_QCTAG_ORG_DETA_99_FINAL f
)
SELECT SUM(CASE
        WHEN TARGET_ROWS.PROC_ORG_FLAG = '98175'
        THEN 1 ELSE 0 END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROC_ORG_FLAG = '98175'
  AND TARGET_ROWS.ORG_PROC_AT BETWEEN @kssj AND @jssj;
```

## HSI03034628_1 年度器官移植PNF病例人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034628_1 (年度器官移植PNF病例人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_pnf_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034628_1 (年度器官移植PNF病例人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.PNF_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034628_1 (年度器官移植PNF病例人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.PNF_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034628_1 (年度器官移植PNF病例人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS PNF_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.PNF_FLAG AS PNF_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.PNF_FLAG AS PNF_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.PNF_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034629_1 器官移植手术患者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034629_1 (器官移植手术患者人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_oper_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034629_1 (器官移植手术患者人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034629_1 (器官移植手术患者人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034629_1 (器官移植手术患者人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034630_1 年度DBD来源器官移植PNF病例人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034630_1 (年度DBD来源器官移植PNF病例人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dbd_pnf_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034630_1 (年度DBD来源器官移植PNF病例人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DBD_DONOR_ORG_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.PNF_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034630_1 (年度DBD来源器官移植PNF病例人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DBD_DONOR_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.PNF_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034630_1 (年度DBD来源器官移植PNF病例人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DBD_DONOR_FLAG,
    '0' AS PNF_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DBD_DONOR_FLAG AS DBD_DONOR_FLAG,
    b.PNF_FLAG AS PNF_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DBD_DONOR_FLAG AS DBD_DONOR_FLAG,
    f.PNF_FLAG AS PNF_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DBD_DONOR_FLAG = '98175' AND TARGET_ROWS.PNF_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034631_1 DBD来源器官移植患者人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034631_1 (DBD来源器官移植患者人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dbd_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034631_1 (DBD来源器官移植患者人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DBD_DONOR_ORG_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034631_1 (DBD来源器官移植患者人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DBD_DONOR_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034631_1 (DBD来源器官移植患者人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DBD_DONOR_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DBD_DONOR_FLAG AS DBD_DONOR_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DBD_DONOR_FLAG AS DBD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DBD_DONOR_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034632_1 年度DCD来源器官移植PNF病例人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034632_1 (年度DCD来源器官移植PNF病例人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dcd_pnf_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034632_1 (年度DCD来源器官移植PNF病例人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DCD_DONOR_ORG_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.PNF_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034632_1 (年度DCD来源器官移植PNF病例人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DCD_DONOR_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.PNF_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034632_1 (年度DCD来源器官移植PNF病例人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DCD_DONOR_FLAG,
    '0' AS PNF_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DCD_DONOR_FLAG AS DCD_DONOR_FLAG,
    b.PNF_FLAG AS PNF_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DCD_DONOR_FLAG AS DCD_DONOR_FLAG,
    f.PNF_FLAG AS PNF_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DCD_DONOR_FLAG = '98175' AND TARGET_ROWS.PNF_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034633_1 DCD来源器官移植患者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034633_1 (DCD来源器官移植患者人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dcd_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034633_1 (DCD来源器官移植患者人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DCD_DONOR_ORG_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034633_1 (DCD来源器官移植患者人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DCD_DONOR_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034633_1 (DCD来源器官移植患者人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DCD_DONOR_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DCD_DONOR_FLAG AS DCD_DONOR_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DCD_DONOR_FLAG AS DCD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DCD_DONOR_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034634_1 年度DBCD来源器官移植PNF病例人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034634_1 (年度DBCD来源器官移植PNF病例人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dbcd_pnf_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034634_1 (年度DBCD来源器官移植PNF病例人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DBCD_DONOR_ORG_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.PNF_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034634_1 (年度DBCD来源器官移植PNF病例人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DBCD_DONOR_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.PNF_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034634_1 (年度DBCD来源器官移植PNF病例人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DBCD_DONOR_FLAG,
    '0' AS PNF_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DBCD_DONOR_FLAG AS DBCD_DONOR_FLAG,
    b.PNF_FLAG AS PNF_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DBCD_DONOR_FLAG AS DBCD_DONOR_FLAG,
    f.PNF_FLAG AS PNF_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DBCD_DONOR_FLAG = '98175' AND TARGET_ROWS.PNF_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034635_1 DBCD来源器官移植患者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034635_1 (DBCD来源器官移植患者人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dbcd_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034635_1 (DBCD来源器官移植患者人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DBCD_DONOR_ORG_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034635_1 (DBCD来源器官移植患者人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DBCD_DONOR_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034635_1 (DBCD来源器官移植患者人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DBCD_DONOR_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DBCD_DONOR_FLAG AS DBCD_DONOR_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DBCD_DONOR_FLAG AS DBCD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DBCD_DONOR_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034636_1 年度器官移植DGF病例人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034636_1 (年度器官移植DGF病例人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dgf_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034636_1 (年度器官移植DGF病例人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DGF_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034636_1 (年度器官移植DGF病例人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DGF_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034636_1 (年度器官移植DGF病例人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DGF_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DGF_FLAG AS DGF_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DGF_FLAG AS DGF_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DGF_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034629_1 器官移植手术患者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034629_1 (器官移植手术患者人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_oper_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034629_1 (器官移植手术患者人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034629_1 (器官移植手术患者人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034629_1 (器官移植手术患者人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034637_1 年度DBD来源器官移植DGF病例人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034637_1 (年度DBD来源器官移植DGF病例人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dbd_dgf_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034637_1 (年度DBD来源器官移植DGF病例人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DBD_DONOR_ORG_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DGF_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034637_1 (年度DBD来源器官移植DGF病例人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DBD_DONOR_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DGF_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034637_1 (年度DBD来源器官移植DGF病例人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DBD_DONOR_FLAG,
    '0' AS DGF_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DBD_DONOR_FLAG AS DBD_DONOR_FLAG,
    b.DGF_FLAG AS DGF_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DBD_DONOR_FLAG AS DBD_DONOR_FLAG,
    f.DGF_FLAG AS DGF_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DBD_DONOR_FLAG = '98175' AND TARGET_ROWS.DGF_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034631_1 DBD来源器官移植患者人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034631_1 (DBD来源器官移植患者人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dbd_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034631_1 (DBD来源器官移植患者人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DBD_DONOR_ORG_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034631_1 (DBD来源器官移植患者人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DBD_DONOR_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034631_1 (DBD来源器官移植患者人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DBD_DONOR_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DBD_DONOR_FLAG AS DBD_DONOR_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DBD_DONOR_FLAG AS DBD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DBD_DONOR_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034638_1 年度DCD来源器官移植DGF病例人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034638_1 (年度DCD来源器官移植DGF病例人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dcd_dgf_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034638_1 (年度DCD来源器官移植DGF病例人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DCD_DONOR_ORG_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DGF_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034638_1 (年度DCD来源器官移植DGF病例人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DCD_DONOR_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DGF_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034638_1 (年度DCD来源器官移植DGF病例人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DCD_DONOR_FLAG,
    '0' AS DGF_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DCD_DONOR_FLAG AS DCD_DONOR_FLAG,
    b.DGF_FLAG AS DGF_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DCD_DONOR_FLAG AS DCD_DONOR_FLAG,
    f.DGF_FLAG AS DGF_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DCD_DONOR_FLAG = '98175' AND TARGET_ROWS.DGF_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034633_1 DCD来源器官移植患者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034633_1 (DCD来源器官移植患者人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dcd_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034633_1 (DCD来源器官移植患者人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DCD_DONOR_ORG_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034633_1 (DCD来源器官移植患者人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DCD_DONOR_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034633_1 (DCD来源器官移植患者人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DCD_DONOR_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DCD_DONOR_FLAG AS DCD_DONOR_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DCD_DONOR_FLAG AS DCD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DCD_DONOR_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034639_1 年度DBCD来源器官移植DGF病例人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034639_1 (年度DBCD来源器官移植DGF病例人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dbcd_dgf_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034639_1 (年度DBCD来源器官移植DGF病例人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DBCD_DONOR_ORG_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DGF_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034639_1 (年度DBCD来源器官移植DGF病例人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DBCD_DONOR_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DGF_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034639_1 (年度DBCD来源器官移植DGF病例人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DBCD_DONOR_FLAG,
    '0' AS DGF_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DBCD_DONOR_FLAG AS DBCD_DONOR_FLAG,
    b.DGF_FLAG AS DGF_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DBCD_DONOR_FLAG AS DBCD_DONOR_FLAG,
    f.DGF_FLAG AS DGF_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DBCD_DONOR_FLAG = '98175' AND TARGET_ROWS.DGF_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```

## HSI03034635_1 DBCD来源器官移植患者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034635_1 (DBCD来源器官移植患者人次)
-- 表名：ads_oper_opo_txpl_d
-- 生成方式：使用 sql_middle 原始口径

select sum(organ_txpl_dbcd_cnt) molecule_value from ads_oper_opo_txpl_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034635_1 (DBCD来源器官移植患者人次)
-- 表名：DWS_OPER_EXEC_PROC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE
        WHEN DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1 AND DWS_OPER_EXEC_PROC_D.DBCD_DONOR_ORG_FLAG = 1
        THEN DWS_OPER_EXEC_PROC_D.OPER_EXEC_ID END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_OPER_EXEC_PROC_D DWS_OPER_EXEC_PROC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_OPER_EXEC_PROC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_OPER_EXEC_PROC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_OPER_EXEC_PROC_D.IS_DEL = 0
  AND DWS_OPER_EXEC_PROC_D.ORGAN_TXPL_OPER_FLAG = 1
  AND DWS_OPER_EXEC_PROC_D.OPER_END_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034635_1 (DBCD来源器官移植患者人次)
-- 数据来源：从 DWS 表 DWS_OPER_EXEC_PROC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT CASE
        WHEN OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175' AND OPER_EXEC_QCTAG_RPT.DBCD_DONOR_FLAG = '98175'
        THEN OPER_EXEC_QCTAG_RPT.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) HDW_VALUE
FROM OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT
LEFT JOIN SURG_EXEC_RECORD SURG_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.SURG_EXEC_ID = SURG_EXEC_RECORD.SURG_EXEC_ID
LEFT JOIN SURG_ANES_EXEC_RECORD SURG_ANES_EXEC_RECORD ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(SURG_ANES_EXEC_RECORD.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = SURG_ANES_EXEC_RECORD.ANES_EXEC_ID
LEFT JOIN ANES_EXEC_QCTAG_RPT ANES_EXEC_QCTAG_RPT ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
      AND CAST(OPER_EXEC_QCTAG_RPT.SYS_SOID AS varchar) = CAST(ANES_EXEC_QCTAG_RPT.SYS_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.ANES_EXEC_ID = ANES_EXEC_QCTAG_RPT.ANES_EXEC_ID
LEFT JOIN PERSON PERSON ON CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar) = CAST(PERSON.HOSP_SCOPE_SOID AS varchar)
      AND OPER_EXEC_QCTAG_RPT.PERSON_ID = PERSON.PERSON_ID
  WHERE OPER_EXEC_QCTAG_RPT.IS_DEL = 0
  AND OPER_EXEC_QCTAG_RPT.ORGAN_TXPL_OPER_FLAG = '98175'
  AND OPER_EXEC_QCTAG_RPT.SURG_END_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034635_1 (DBCD来源器官移植患者人次)
-- 数据来源：从旧 DataFactory 子作业 OPER_EXEC_QCTAG_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OPER_EXEC_QCTAG_RPT_MAIN AS (
SELECT DISTINCT
CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id,
CAST('WN_ACIS' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS hosp_scope_soid,
CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.BEID = org.CODE
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_01_BASE AS (
SELECT
    A.REGOPTID AS OPER_EXEC_QCTAG_RPT_ID,
    CASE 
WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' 
THEN R.OPERENDTIME:: timestamp 
ELSE NULL 
END AS SURG_END_AT,
    '0' AS ORGAN_TXPL_OPER_FLAG,
    '0' AS DBCD_DONOR_FLAG,
    CAST(COALESCE(org.id,
     CAST(A.BEID AS varchar)) AS varchar) AS HOSP_SCOPE_SOID,
    'WN_ACIS' AS SYS_SOID,
    0 AS IS_DEL
FROM
TMP_OPER_EXEC_QCTAG_RPT_MAIN m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
ON A.REGOPTID = m.regoptid
left join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID
left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
ON H.CODE = org.code
AND org.is_del = '0'
),
TMP_OPER_EXEC_QCTAG_RPT_99_FINAL AS (
SELECT DISTINCT ON (b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID)
    b.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    b.SURG_END_AT AS SURG_END_AT,
    b.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    b.DBCD_DONOR_FLAG AS DBCD_DONOR_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_01_BASE b
ORDER BY
b.OPER_EXEC_QCTAG_RPT_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
),
TARGET_ROWS AS (
SELECT
    f.OPER_EXEC_QCTAG_RPT_ID AS OPER_EXEC_QCTAG_RPT_ID,
    f.SURG_END_AT AS SURG_END_AT,
    f.ORGAN_TXPL_OPER_FLAG AS ORGAN_TXPL_OPER_FLAG,
    f.DBCD_DONOR_FLAG AS DBCD_DONOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_OPER_EXEC_QCTAG_RPT_99_FINAL f
)
SELECT COUNT(DISTINCT CASE
        WHEN TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175' AND TARGET_ROWS.DBCD_DONOR_FLAG = '98175'
        THEN TARGET_ROWS.OPER_EXEC_QCTAG_RPT_ID END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.ORGAN_TXPL_OPER_FLAG = '98175'
  AND TARGET_ROWS.SURG_END_AT BETWEEN @kssj AND @jssj;
```
