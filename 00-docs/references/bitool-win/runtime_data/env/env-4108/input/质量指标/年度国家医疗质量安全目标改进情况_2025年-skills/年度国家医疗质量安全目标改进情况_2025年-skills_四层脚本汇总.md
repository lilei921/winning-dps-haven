# 年度国家医疗质量安全目标改进情况_2025年-skills 四层脚本汇总

- 画布名称：年度国家医疗质量安全目标改进情况（2025年）-skills
- screen_id：500494609138386945
- 画布 ID：500494609138386954
- 可生成口径数量（原子/派生）：21
- 四层全部生成指标数量：12
- 生成时间：2026-12-08 00:00:19

## HSI03033848_1 使用静脉输液住院患者人次数

- 是否补录类：
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033848_1 (使用静脉输液住院患者人次数)
-- 表名：ads_inp_phm_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ivf_pat_cnt) molecule_value from ads_inp_phm_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033848_1 (使用静脉输液住院患者人次数)
-- 表名：DWS_INP_PHM_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_PHM_D.IVF_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_INP_PHM_D DWS_INP_PHM_D
INNER JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_PHM_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_PHM_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_PHM_D.IS_DEL = 0
  AND DWS_INP_PHM_D.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033848_1 (使用静脉输液住院患者人次数)
-- 数据来源：从 DWS 表 DWS_INP_PHM_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN PHARM_QCTAG_INP_REVW.IVF_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM PHARM_QCTAG_INP_REVW PHARM_QCTAG_INP_REVW
LEFT JOIN OPER_EXEC_QCTAG_RPT OPER_EXEC_QCTAG_RPT ON PHARM_QCTAG_INP_REVW.ENCOUNTER_ID = OPER_EXEC_QCTAG_RPT.ENCOUNTER_ID
    AND CAST(PHARM_QCTAG_INP_REVW.HOSP_SCOPE_SOID AS varchar) = CAST(OPER_EXEC_QCTAG_RPT.HOSP_SCOPE_SOID AS varchar)
LEFT JOIN PHARM_QCTAG_INP_AUD PHARM_QCTAG_INP_AUD ON PHARM_QCTAG_INP_REVW.ENCOUNTER_ID = PHARM_QCTAG_INP_AUD.ENCOUNTER_ID
    AND CAST(PHARM_QCTAG_INP_REVW.HOSP_SCOPE_SOID AS varchar) = CAST(PHARM_QCTAG_INP_AUD.HOSP_SCOPE_SOID AS varchar)
  WHERE PHARM_QCTAG_INP_REVW.IS_DEL = 0
  AND PHARM_QCTAG_INP_REVW.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033848_1 (使用静脉输液住院患者人次数)
-- 数据来源：从旧 DataFactory 子作业 PHARM_QCTAG_INP_REVW 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_PHARM_QCTAG_INP_REVW_MAIN AS (
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0

UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_ys.hos_dpcontentdetail_ip d
ON CAST(d.admno AS VARCHAR) = CAST(ie.ENCOUNTER_ID AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND COALESCE(d.lake_del_flag,
     0) = 0

UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_ys.hos_dpstat st
ON CAST(st.admno AS VARCHAR)  = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND COALESCE(st.lake_del_flag,
     0) = 0

UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
AND oi.is_del = 0
INNER JOIN ods_win60.inp_cli_order cli
ON cli.cli_order_id = oi.cli_order_id
AND cli.hospital_soid = oi.hospital_soid
AND cli.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set emr
ON emr.encounter_id = ie.encounter_id
AND emr.hospital_soid = ie.hospital_soid
AND emr.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0

),
TMP_PHARM_QCTAG_INP_REVW_02_DRG AS (
SELECT
    m.ENCOUNTER_ID AS KEY_ID,
    CASE 
WHEN SUM(
CASE 
WHEN COALESCE(CAST(route.dosage_route_type_code AS VARCHAR),
     '') IN ('253637',
     '253638')
OR COALESCE(oi.order_item_content,
     '') ~ '(输液|静脉)'
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS IVF_FLAG
FROM TMP_PHARM_QCTAG_INP_REVW_MAIN m
LEFT JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = m.ENCOUNTER_ID
AND oi.is_del = 0
AND oi.goods_id IS NOT NULL
LEFT JOIN ods_win60.medication_dosage_route route
ON route.medication_dosage_route_id = oi.dosage_route_code
AND route.hospital_soid = oi.hospital_soid
AND route.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_PHARM_QCTAG_INP_REVW_01_BASE AS (
SELECT
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    g.IVF_FLAG AS IVF_FLAG
FROM TMP_PHARM_QCTAG_INP_REVW_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID
AND ie.is_del = 0
LEFT JOIN TMP_PHARM_QCTAG_INP_REVW_02_DRG g
ON g.KEY_ID = m.ENCOUNTER_ID
),
TMP_PHARM_QCTAG_INP_REVW_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.IVF_FLAG AS IVF_FLAG,
    0 AS IS_DEL
FROM TMP_PHARM_QCTAG_INP_REVW_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IVF_FLAG AS IVF_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_PHARM_QCTAG_INP_REVW_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IVF_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03031618_1 出院人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03031618_1 (出院人次)
-- 表名：ads_inp_discharge_cnt
-- 生成方式：使用 sql_middle 原始口径

select sum(discharge_qty) molecule_value from ads_inp_discharge_cnt a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03031618_1 (出院人次)
-- 表名：DWS_INP_ENCOUNTER_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT DWS_INP_ENCOUNTER_D.ENCOUNTER_ID) DWS_VALUE
FROM ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
WHERE DWS_INP_ENCOUNTER_D.IS_DEL = 0
  AND DWS_INP_ENCOUNTER_D.DISCHARGED_FROM_WARD_AT IS NOT NULL
  AND DWS_INP_ENCOUNTER_D.DISCHARGED_FROM_WARD_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03031618_1 (出院人次)
-- 数据来源：从 DWS 表 DWS_INP_ENCOUNTER_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT INP_ENCOUNTER.ENCOUNTER_ID) HDW_VALUE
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
  WHERE INP_ENCOUNTER.IS_DEL = 0
  AND INP_ENCOUNTER.DISCHARGED_FROM_WARD_AT IS NOT NULL
  AND INP_ENCOUNTER.DISCHARGED_FROM_WARD_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 INP_ENCOUNTER 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 INP_ENCOUNTER 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034669_1 发病6h内接受再灌注治疗的急性脑梗死患者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034669_1 (发病6h内接受再灌注治疗的急性脑梗死患者人次)
-- 表名：ads_et_ais_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ais_reperfuse_pat_cnt) molecule_value from ads_et_ais_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034669_1 (发病6h内接受再灌注治疗的急性脑梗死患者人次)
-- 表名：DWS_ET_AIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_ET_AIS_D.AIS_REPERFUSE_FLAG, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_ET_AIS_D DWS_ET_AIS_D
LEFT JOIN ODR60.DWS_ET_ENCOUNTER_D DWS_ET_ENCOUNTER_D
  ON CAST(DWS_ET_AIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_ET_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar) AND CAST(DWS_ET_AIS_D.SYS_SOID AS varchar) = CAST(DWS_ET_ENCOUNTER_D.SYS_SOID AS varchar) AND DWS_ET_AIS_D.ENCOUNTER_ID = DWS_ET_ENCOUNTER_D.ENCOUNTER_ID
 AND COALESCE(DWS_ET_ENCOUNTER_D.IS_DEL, 0) = 0
  AND COALESCE(DWS_ET_AIS_D.IS_DEL, 0) = 0
  WHERE DWS_ET_AIS_D.AIS_DIAG_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034669_1 (发病6h内接受再灌注治疗的急性脑梗死患者人次)
-- 数据来源：从 DWS 表 DWS_ET_AIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN NEU_QCTAG_INP_CI.ACI_6H_REPERF_FLAG = '98175' THEN 1 WHEN NEU_QCTAG_INP_CI.ACI_6H_REPERF_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM NEU_QCTAG_INP_CI NEU_QCTAG_INP_CI
  WHERE NEU_QCTAG_INP_CI.RECORD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034669_1 (发病6h内接受再灌注治疗的急性脑梗死患者人次)
-- 数据来源：从旧 DataFactory 子作业 NEU_QCTAG_INP_CI 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NEU_QCTAG_INP_CI_MAIN AS (
SELECT DISTINCT
    u.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    u.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    u.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    u.encounter_id AS ENCOUNTER_ID,
    u.hospital_soid AS HOSPITAL_SOID,
    u.hosp_scope_soid AS HOSP_SCOPE_SOID,
    u.sys_soid AS SYS_SOID
FROM (
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON m.mahp_dmts_id = d.mahp_dmts_id
AND m.hospital_soid = d.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.encounter_id = es.encounter_id
AND m.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_emr_section_data_element de
ON es.inp_emr_set_id = de.inp_emr_set_id
AND es.hospital_soid = de.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.encounter_id = oi.encounter_id
AND m.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.chart_main cm
ON m.encounter_id = cm.encounter_id
AND m.hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
ON cm.chart_template_id = tpl.chart_template_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_ris_report mr
ON CAST(m.encounter_id AS VARCHAR) = mr.encounter_id
AND mr.hospital_soid = CAST(org.id AS VARCHAR)


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_lis_report mr
ON CAST(m.encounter_id AS VARCHAR) = mr.encounter_id
AND mr.hospital_soid = CAST(org.id AS VARCHAR)


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_patient pt
ON m.mahp_dmts_id = pt.mahp_dmts_id
AND m.hospital_soid = pt.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_participant par
ON m.encounter_id = par.encounter_id
AND m.hospital_soid = par.hospital_soid
INNER JOIN ods_win60.employee_info emp
ON par.employee_id = emp.employee_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_record vr
ON ie.biz_role_id = vr.biz_patid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis ipd
ON m.encounter_id = ipd.encounter_id
AND m.hospital_soid = ipd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_surgical_plan ip
ON m.encounter_id = ip.encounter_id
AND m.hospital_soid = ip.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


) u
),
TMP_NEU_QCTAG_INP_CI_01_BASE AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    m.encounter_id AS ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS VARCHAR(64)) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(mm.person_id AS VARCHAR(64)) AS PERSON_ID,
    mm.full_name AS FULL_NAME,
    CAST(pt.birth_date AS DATE) AS BIRTH_DATE,
    CAST(pt.gender_code AS VARCHAR(64)) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    mm.discharged_at AS RECORD_AT,
    CAST(mm.discharged_dept_id AS VARCHAR(64)) AS DEPT_ID,
    mm.discharged_dept_no AS DEPT_NO,
    mm.discharged_dept_name AS DEPT_NAME,
    mm.admitted_at AS ADMIT_AT,
    COALESCE(ie.inpat_registered_at,
     ie.admitted_at,
     mm.admitted_at) AS ARRIVAL_AT,
    mm.discharged_at AS DISCHARGE_AT,
    CAST(mm.discharge_type_code AS VARCHAR(64)) AS DISCHARGE_TYPE_CODE,
    CAST(mm.hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_ID,
    CAST(mm.hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_NO,
    m.hospital_soid AS HOSPITAL_SOID,
    m.hosp_scope_soid AS HOSP_SCOPE_SOID,
    m.sys_soid AS SYS_SOID,
    mm.lake_modified_at AS LAKE_MODIFIED_AT,
    COALESCE(mm.created_at,
     mm.lake_modified_at) AS CREATED_AT,
    COALESCE(mm.modified_at,
     mm.lake_modified_at) AS MODIFIED_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.source_mahp_dmts_id = mm.mahp_dmts_id
AND m.source_hospital_soid = mm.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_patient pt
ON mm.mahp_dmts_id = pt.mahp_dmts_id
AND mm.hospital_soid = pt.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON mm.encounter_id = ie.encounter_id
AND mm.hospital_soid = ie.hospital_soid
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(pt.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
COALESCE(mm.is_del,
     0) = 0
AND mm.mahp_status = 958566
AND mm.discharged_at IS NOT NULL
AND COALESCE(pt.is_del,
     0) = 0
AND COALESCE(ie.is_del,
     0) = 0
),
TMP_NEU_QCTAG_INP_CI_08_DOCTOR AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CAST(MAX(par.employee_id) AS VARCHAR(64)) AS ATTENDING_DOCTOR_ID,
    CAST(MAX(emp.employee_no) AS VARCHAR(64)) AS ATTENDING_DOCTOR_NO,
    CAST(MAX(emp.employee_name) AS VARCHAR(128)) AS ATTENDING_DOCTOR_NAME
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.inpatient_participant par
ON m.source_encounter_id = par.encounter_id
AND m.source_hospital_soid = par.hospital_soid
LEFT JOIN ods_win60.employee_info emp
ON par.employee_id = emp.employee_id
WHERE
COALESCE(par.is_del,
     0) = 0
AND par.inpat_participant_type_code = 1000096
AND COALESCE(emp.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_02_DIAG AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(
CASE 
WHEN d.diagnosis_type_code = 957005 
AND d.diagnosis_no LIKE 'I63%' 
THEN 1 
ELSE 0 
END) AS DIAG_CI,
    MAX(
CASE 
WHEN d.diagnosis_type_code = 957006 
AND d.diagnosis_no LIKE 'I48%' 
THEN 1 
ELSE 0 
END) AS DIAG_AF,
    MAX(
CASE 
WHEN d.diagnosis_type_code = 957006 
AND d.diagnosis_no ~ '^(I10|I11|I12|I13|I15)' 
THEN 1 
ELSE 0 
END) AS DIAG_HTN,
    MAX(
CASE 
WHEN d.diagnosis_type_code = 957006 
AND d.diagnosis_no ~ '^(E10|E11|E12|E13|E14)' 
THEN 1 
ELSE 0 
END) AS DIAG_DM,
    CAST(MAX(
CASE 
WHEN d.diagnosis_type_code = 957005 
THEN d.diagnosis_no 
END) AS VARCHAR(64)) AS PRIMARY_DIAG_NO,
    CAST(MAX(
CASE 
WHEN d.diagnosis_type_code = 957005 
THEN d.diagnosis_name 
END) AS VARCHAR(128)) AS PRIMARY_DIAG_NAME
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON m.source_mahp_dmts_id = d.mahp_dmts_id
AND m.source_hospital_soid = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_09_ONSET AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(d.onset_date) AS ONSET_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN TMP_NEU_QCTAG_INP_CI_01_BASE b
ON m.source_mahp_dmts_id = b.source_mahp_dmts_id
AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON b.source_encounter_id = d.encounter_id
AND b.source_hospital_soid = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND d.onset_date IS NOT NULL
AND d.diagnosis_no LIKE 'I63%'
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_03_ORDER AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(
CASE 
WHEN oi.order_item_content ~* '替奈普酶|阿替普酶|瑞替普酶|rhPro-UK' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN 1 
ELSE 0 
END) AS ORD_IVT,
    MIN(
CASE 
WHEN oi.order_item_content ~* '替奈普酶|阿替普酶|瑞替普酶|rhPro-UK' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN co.first_exec_time 
END) AS IVT_DRUG_AT,
    MIN(
CASE 
WHEN oi.order_item_content ~* '阿司匹林|氯吡格雷|替格瑞洛|西洛他唑|吲哚布芬|双嘧达莫|阿昔单抗|替罗非班|依替非巴肽' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN co.start_at 
END) AS APT_MIN_START_AT,
    MAX(
CASE 
WHEN oi.order_item_content ~* '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN 1 
ELSE 0 
END) AS ORD_STATIN,
    MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND (oi.order_item_content ~* '阿司匹林|氯吡格雷|替格瑞洛|西洛他唑|吲哚布芬|双嘧达莫|阿昔单抗|替罗非班|依替非巴肽'
OR oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班')
THEN 1 
ELSE 0 
END) AS ORD_DISAT,
    MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀'
THEN 1 
ELSE 0 
END) AS ORD_DISSTAT,
    MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '氨氯地平|左旋氨氯地平|硝苯地平|非洛地平|尼群地平|拉西地平|尼卡地平|依那普利|贝那普利|培哚普利|福辛普利|雷米普利|卡托普利|缬沙坦|氯沙坦|厄贝沙坦|替米沙坦|奥美沙坦|氢氯噻嗪|吲达帕胺|呋塞米|螺内酯|美托洛尔|比索洛尔|阿替洛尔|卡维地洛|拉贝洛尔|特拉唑嗪|多沙唑嗪|可乐定|乌拉地尔|硝酸甘油|缬沙坦氨氯地平|厄贝沙坦氢氯噻嗪|氯沙坦钾氢氯噻嗪|培哚普利氨氯地平|氨氯地平贝那普利|缬沙坦氢氯噻嗪|替米沙坦氢氯噻嗪'
THEN 1 
ELSE 0 
END) AS ORD_HTN_AHTN,
    MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '二甲双胍|格华止|美迪康|迪化糖锭|格列美脲|格列齐特|格列吡嗪|格列喹酮|格列本脲|瑞格列奈|那格列奈|米格列奈|阿卡波糖|伏格列波糖|米格列醇|拜唐苹|卡博平|吡格列酮|罗格列酮|西格列汀|沙格列汀|维格列汀|利格列汀|阿格列汀|达格列净|恩格列净|卡格列净|艾托格列净|司美格鲁肽|利拉鲁肽|度拉糖肽|艾塞那肽|贝那鲁肽|洛塞那肽|胰岛素|诺和锐|诺和灵|诺和达|优泌乐|优泌林|来得时|长秀霖|诺和平'
THEN 1 
ELSE 0 
END) AS ORD_DM_ADM,
    MAX(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班'
THEN 1 
ELSE 0 
END) AS ORD_AF_ACG,
    MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班'
THEN 1 
ELSE 0 
END) AS ORD_AF_DISACG,
    MAX(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND (oi.order_item_content ~* '低分子量?肝素|依诺肝素|那屈肝素|达肝素|贝米肝素|肝素钙|肝素钠'
OR oi.order_item_content ~* '气压治疗|抗血栓袜|弹力袜')
THEN 1 
ELSE 0 
END) AS ORD_DVT48,
    MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '阿司匹林'
THEN co.start_at 
END) AS ASA_MIN_START_AT,
    MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '氯吡格雷|替格瑞洛'
THEN co.start_at 
END) AS P2Y12_MIN_START_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_11_EVT AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(ip.surgery_start_at) AS PUNCT_AT,
    MIN(ip.surgery_end_at) AS REPERF_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
INNER JOIN ods_win60.inp_surgical_plan ip
ON oi.cli_order_item_id = ip.cli_order_item_id
AND oi.hospital_soid = ip.hospital_soid
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
AND COALESCE(ip.is_del,
     0) = 0
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~ '(取栓|血管内治疗|机械取栓|支架取栓|导管抽吸|血栓抽吸|导管碎栓|动脉溶栓|动脉内溶栓)'
AND COALESCE(ip.surgery_start_at,
     ip.planned_surgery_at) IS NOT NULL
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_12_EVT_RPT AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(
CASE 
WHEN (COALESCE(mrr.exam_result,
     '') ~* 'mTICI[^0-9]{0,6}(2b|2c|3)|TICI[^0-9]{0,6}(2b|2c|3)'
OR COALESCE(mrr.exam_result,
     '') ~ '(血管再通|血流恢复|再灌注成功|完全再通|部分再通)')
AND COALESCE(mrr.exam_result,
     '') !~ '(未见再通|未再通|再通失败|血管未通|血流未恢复|无再通)'
THEN 1 
ELSE 0 
END) AS HAS_RECAN,
    MAX(
CASE 
WHEN COALESCE(mrr.exam_result,
     '') ~ '(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞|栓子逃逸)'
AND COALESCE(mrr.exam_result,
     '') !~ '(未见|无|未|否认|排除)[^。；]{0,12}(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
THEN 1 
ELSE 0 
END) AS HAS_NEOEM,
    MAX(
CASE 
WHEN COALESCE(mrr.exam_findings,
     '') ~ '(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
AND COALESCE(mrr.exam_findings,
     '') !~ '(未见|无|未|否认|排除)[^。；]{0,12}(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
THEN 1 
ELSE 0 
END) AS HAS_NEOEM_DESC,
    MAX(
CASE 
WHEN concat_ws(' ',
     mr.medtech_rpt_title,
     mr.medtech_rpt_desc,
     mr.medtech_rpt_type_name) ~ '(CT|MRI|磁共振|头颅|颅脑)'
AND COALESCE(mrr.exam_result,
     '') ~ '(颅内出血|脑出血|出血转化|蛛网膜下腔出血|颅内血肿|硬膜下血肿|硬膜外血肿)'
AND COALESCE(mrr.exam_result,
     '') !~ '(未见|无|未|否认|排除)[^。；]{0,12}(颅内出血|脑出血|出血转化|蛛网膜下腔出血|颅内血肿|硬膜下血肿|硬膜外血肿)'
AND (evt.punct_at IS NULL 
OR mr.public_at >= evt.punct_at)
THEN 1 
ELSE 0 
END) AS HAS_SICH
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN public.medtech_ris_report mr
ON m.encounter_id = mr.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
LEFT JOIN public.medtech_ris_report_result mrr
ON mr.medtech_rpt_id = mrr.medtech_rpt_id
AND mr.hospital_soid = mrr.hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_11_EVT evt
ON m.source_mahp_dmts_id = evt.source_mahp_dmts_id
AND m.source_hospital_soid = evt.source_hospital_soid
WHERE
COALESCE(mr.is_del,
     0) = 0
AND mr.medtech_rpt_status = '436610'
AND mr.public_at IS NOT NULL
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_07_CT AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(
CASE 
WHEN mr.medtech_rpt_status = '436610'
AND concat_ws(' ',
     mr.medtech_rpt_title,
     mr.medtech_rpt_desc,
     mr.medtech_rpt_type_name) ~* '头颅|颅脑'
AND concat_ws(' ',
     mr.medtech_rpt_title,
     mr.medtech_rpt_desc,
     mr.medtech_rpt_type_name) ~* 'CT'
THEN mr.public_at 
END) AS CT_REPORT_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN public.medtech_ris_report mr
ON m.encounter_id = mr.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
WHERE
COALESCE(mr.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_05_EMR AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(
CASE 
WHEN (es.inp_emr_set_title LIKE '%入院记录%' 
OR es.inp_emr_set_title LIKE '%首次病程%')
AND de.inp_emr_data_element_name LIKE '%NIHSS%'
AND de.data_element_value_num IS NOT NULL
THEN 1 
ELSE 0 
END) AS EMR_NIHSS,
    MAX(
CASE 
WHEN (es.inp_emr_set_title LIKE '%入院记录%' 
OR es.inp_emr_set_title LIKE '%首次病程%')
AND de.inp_emr_data_element_name LIKE '%NIHSS%'
THEN de.data_element_value_num 
END) AS NIHSS_SCORE,
    MAX(
CASE 
WHEN (es.inp_emr_set_title LIKE '%入院记录%' 
OR es.inp_emr_set_title LIKE '%首次病程%')
AND de.inp_emr_data_element_name LIKE '%NIHSS%'
AND de.data_element_value_num >= 0
AND de.data_element_value_num <= 3
THEN 1 
ELSE 0 
END) AS EMR_NDIS,
    MAX(
CASE 
WHEN es.inp_emr_set_title ~ '入院记录'
AND de.inp_emr_data_element_name LIKE '%下肢%肌力%'
AND (de.data_element_value_num >= 0 
AND de.data_element_value_num <= 3
OR de.data_element_value_desc ~ '^\s*(0|1|2|3|Ⅰ|Ⅱ|Ⅲ)\s*级?\s*$')
THEN 1 
ELSE 0 
END) AS EMR_NWLK,
    MAX(
CASE 
WHEN es.inp_emr_set_title ~* '洼田|饮水实[验试]|吞咽|Gugging|GUSS|CUSS|VFSS|FEES'
THEN 1 
ELSE 0 
END) AS EMR_SWLW,
    MAX(
CASE 
WHEN UPPER(es.inp_emr_set_title) ~* 'MRS|RANKIN|康复评定|康复评估|康复科专科评估|ADL'
THEN 1 
ELSE 0 
END) AS EMR_REHAB
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.source_encounter_id = es.encounter_id
AND m.source_hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inp_emr_section_data_element de
ON es.inp_emr_set_id = de.inp_emr_set_id
AND es.hospital_soid = de.hospital_soid
WHERE
COALESCE(es.is_del,
     0) = 0
AND COALESCE(de.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_10_LAB AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(mr.publish_at) AS LAB_REPORT_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN public.medtech_lis_report mr
ON m.encounter_id = mr.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
WHERE
COALESCE(mr.is_del,
     0) = 0
AND mr.medtech_rpt_status = '436610'
AND mr.publish_at IS NOT NULL
AND EXISTS
(
SELECT 1
FROM public.medtech_lis_report_result lr
WHERE
lr.medtech_rpt_id = mr.medtech_rpt_id
AND mr.hospital_soid = lr.hospital_soid
AND COALESCE(lr.is_del,
     0) = 0
)
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_04_VASC AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND mr.medtech_rpt_status = '436610'
AND (oi.order_item_content ~* '颈.*(血管|动脉).*(超声|彩超|多普勒)'
OR oi.order_item_content ~* '颈.*(CTA|CT.*血管成像|CT.*显像)'
OR oi.order_item_content ~* '颈.*(CE.*MRA|增强.*(MRA|磁共振.*血管)|磁共振.*血管.*增强)'
OR oi.order_item_content ~* '颈.*(DSA|减影|造影)')
THEN mr.public_at 
END) AS NECK_REPORT_AT,
    MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND mr.medtech_rpt_status = '436610'
AND (oi.order_item_content ~* 'TCD|经颅多普勒|脑血流图'
OR oi.order_item_content ~* '(颅|脑|头).*(CTA|CT.*血管成像|CT.*显像)'
OR oi.order_item_content ~* '(颅|脑|头).*(MRA|磁共振.*血管)'
OR oi.order_item_content ~* '(颅|脑|头).*(DSA|减影|造影)')
THEN mr.public_at 
END) AS INTRA_REPORT_AT,
    MAX(
CASE 
WHEN mr.medtech_rpt_status = '436610'
AND COALESCE(mrr.exam_result,
     '') ~ '(颈内动脉|大脑中动脉|大脑前动脉|前循环|ICA|MCA|M1段|M2段)'
AND COALESCE(mrr.exam_result,
     '') ~ '(闭塞|狭窄|血栓形成|充盈缺损|未显影|显影中断)'
AND COALESCE(mrr.exam_result,
     '') !~ '(未见|无|未|否认|排除|不考虑)[^。；]{0,12}(闭塞|狭窄|血栓形成|充盈缺损)'
THEN 1 
ELSE 0 
END) AS HAS_ALVO
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN public.medtech_ris_report mr
ON mr.cli_order_requisition_no = co.cli_order_requisition_no
AND mr.encounter_id = m.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
LEFT JOIN public.medtech_ris_report_result mrr
ON mr.medtech_rpt_id = mrr.medtech_rpt_id
AND mr.hospital_soid = mrr.hospital_soid
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
AND COALESCE(mr.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_06_CHART AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(
CASE 
WHEN tpl.chart_template_name ~* '洼田|饮水实[验试]|吞咽|Gugging|GUSS|CUSS|VFSS|FEES'
THEN 1 
ELSE 0 
END) AS CHART_SWLW,
    MAX(
CASE 
WHEN UPPER(tpl.chart_template_name) ~* 'MRS|RANKIN|康复评定|康复评估|康复科专科评估|ADL'
THEN 1 
ELSE 0 
END) AS CHART_REHAB
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.chart_main cm
ON m.source_encounter_id = cm.encounter_id
AND m.source_hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
ON cm.chart_template_id = tpl.chart_template_id
WHERE
COALESCE(cm.is_del,
     0) = 0
AND COALESCE(tpl.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_13_FU AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(CAST(NULLIF(SUBSTRING(COALESCE(vr.remark,
     '') 
FROM 'mRS[^0-9]{0,12}([0-6])'),
     '') AS numeric)) AS MRS_90D_SCORE,
    MAX(
CASE 
WHEN COALESCE(vr.remark,
     '') ~ '(死亡|病故|去世|已故)'
AND COALESCE(vr.remark,
     '') !~ '(否认|未|无)(死亡|病故|去世)'
THEN 1 
ELSE 0 
END) AS FU_DEATH
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN TMP_NEU_QCTAG_INP_CI_01_BASE b
ON m.source_mahp_dmts_id = b.source_mahp_dmts_id
AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON b.source_encounter_id = ie.encounter_id
AND b.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_record vr
ON ie.biz_role_id = vr.biz_patid
WHERE
COALESCE(ie.is_del,
     0) = 0
AND COALESCE(vr.is_delete,
     0) = 0
AND vr.visit_date IS NOT NULL
AND b.discharge_at IS NOT NULL
AND vr.visit_date >= b.discharge_at
AND vr.visit_date <= b.discharge_at + INTERVAL '180 day'
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_99_FINAL AS (
SELECT
    b.encounter_id AS ENCOUNTER_ID,
    b.encounter_type_code AS ENCOUNTER_TYPE_CODE,
    b.encounter_type_no AS ENCOUNTER_TYPE_NO,
    b.encounter_type_name AS ENCOUNTER_TYPE_NAME,
    b.person_id AS PERSON_ID,
    b.full_name AS FULL_NAME,
    b.birth_date AS BIRTH_DATE,
    b.gender_code AS GENDER_CODE,
    b.gender_no AS GENDER_NO,
    b.gender_name AS GENDER_NAME,
    b.record_at AS RECORD_AT,
    b.dept_id AS DEPT_ID,
    b.dept_no AS DEPT_NO,
    b.dept_name AS DEPT_NAME,
    dr.attending_doctor_id AS ATTENDING_DOCTOR_ID,
    dr.attending_doctor_no AS ATTENDING_DOCTOR_NO,
    dr.attending_doctor_name AS ATTENDING_DOCTOR_NAME,
    d.primary_diag_no AS PRIMARY_DIAG_NO,
    d.primary_diag_name AS PRIMARY_DIAG_NAME,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
THEN '98175' 
ELSE '98176' 
END AS ACI_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND (COALESCE(od.ord_ivt,
     0) = 1
OR (evt.punct_at IS NOT NULL 
AND COALESCE(rpt.has_recan,
     0) = 1))
THEN '98175' 
ELSE '98176' 
END AS ACI_EFFI_FLAG,
    b.admit_at AS ADMIT_AT,
    b.discharge_at AS DISCHARGE_AT,
    ct.ct_report_at AS CT_REPORT_AT,
    od.ivt_drug_at AS IVT_DRUG_AT,
    e.nihss_score AS NIHSS_SCORE,
    CASE 
WHEN COALESCE(e.emr_nihss,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_NIHSS_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND ct.ct_report_at IS NOT NULL
AND ct.ct_report_at >= b.arrival_at
AND ct.ct_report_at <= b.arrival_at + INTERVAL '30 minutes'
THEN '98175' 
ELSE '98176' 
END AS CI_24HED_CT30M_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND ct.ct_report_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS CI_24HED_HCCT_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND lab.lab_report_at IS NOT NULL
AND lab.lab_report_at >= b.arrival_at
AND lab.lab_report_at <= b.arrival_at + INTERVAL '45 minutes'
THEN '98175' 
ELSE '98176' 
END AS CI_24HED_LAB45M_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND lab.lab_report_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS CI_24HED_HLAB_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '4.5 hours'
AND COALESCE(od.ord_ivt,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS CI_45H_IVT_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '4.5 hours'
THEN '98175' 
ELSE '98176' 
END AS CI_45H_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
THEN '98175' 
ELSE '98176' 
END AS CI_6H_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND (COALESCE(od.ord_ivt,
     0) = 1 
OR evt.punct_at IS NOT NULL)
THEN '98175' 
ELSE '98176' 
END AS CI_6H_REPERF_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
THEN '98175' 
ELSE '98176' 
END AS ACI_6H_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND (COALESCE(od.ord_ivt,
     0) = 1 
OR evt.punct_at IS NOT NULL)
THEN '98175' 
ELSE '98176' 
END AS ACI_6H_REPERF_FLAG,
    CASE 
WHEN COALESCE(od.ord_ivt,
     0) = 1
AND od.ivt_drug_at IS NOT NULL
AND b.arrival_at IS NOT NULL
AND od.ivt_drug_at >= b.arrival_at
AND od.ivt_drug_at <= b.arrival_at + INTERVAL '60 minutes'
THEN '98175' 
ELSE '98176' 
END AS CI_IVT_DNT60_FLAG,
    CASE 
WHEN COALESCE(od.ord_ivt,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_IVT_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND COALESCE(vs.has_alvo,
     0) = 1
AND evt.punct_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS CI_6H_ALVO_EVT_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND COALESCE(vs.has_alvo,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS CI_6H_ALVO_FLAG,
    CASE 
WHEN COALESCE(e.emr_ndis,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_NDIS_FLAG,
    CASE 
WHEN COALESCE(e.emr_ndis,
     0) = 1
AND ons.onset_at IS NOT NULL
AND od.asa_min_start_at IS NOT NULL
AND od.p2y12_min_start_at IS NOT NULL
AND GREATEST(od.asa_min_start_at,
     od.p2y12_min_start_at) >= ons.onset_at
AND GREATEST(od.asa_min_start_at,
     od.p2y12_min_start_at) <= ons.onset_at + INTERVAL '24 hour'
THEN '98175' 
ELSE '98176' 
END AS CI_NDIS_DAPT_FLAG,
    CASE 
WHEN b.admit_at IS NOT NULL 
AND od.apt_min_start_at IS NOT NULL 
AND od.apt_min_start_at <= b.admit_at + INTERVAL '48 hour' 
THEN '98175' 
ELSE '98176' 
END AS CI_APT48_FLAG,
    CASE 
WHEN COALESCE(e.emr_nwlk,
     0) = 1 
AND COALESCE(od.ord_dvt48,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_NWLK_DVT48_FLAG,
    CASE 
WHEN COALESCE(e.emr_nwlk,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_NWLK_FLAG,
    CASE 
WHEN COALESCE(od.ord_statin,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_STATIN_FLAG,
    CASE 
WHEN COALESCE(d.diag_af,
     0) = 1 
AND COALESCE(od.ord_af_acg,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_AF_ACG_FLAG,
    CASE 
WHEN COALESCE(d.diag_af,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_AF_FLAG,
    CASE 
WHEN b.admit_at IS NOT NULL 
AND vs.neck_report_at IS NOT NULL 
AND vs.intra_report_at IS NOT NULL 
AND vs.neck_report_at <= b.admit_at + INTERVAL '7 day' 
AND vs.intra_report_at <= b.admit_at + INTERVAL '7 day' 
THEN '98175' 
ELSE '98176' 
END AS CI_VASC7_FLAG,
    CASE 
WHEN COALESCE(e.emr_swlw,
     0) = 1 
OR COALESCE(c.chart_swlw,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_SWLW_FLAG,
    CASE 
WHEN COALESCE(e.emr_rehab,
     0) = 1 
OR COALESCE(c.chart_rehab,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_REHAB_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
THEN '98175' 
ELSE '98176' 
END AS CI_24HADM_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND evt.punct_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND (ct.ct_report_at IS NOT NULL
OR vs.intra_report_at IS NOT NULL
OR vs.neck_report_at IS NOT NULL)
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_PIMG_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND b.arrival_at IS NOT NULL
AND evt.punct_at >= b.arrival_at
AND evt.punct_at <= b.arrival_at + INTERVAL '90 minutes'
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_DPT90_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND evt.reperf_at IS NOT NULL
AND evt.reperf_at >= evt.punct_at
AND evt.reperf_at <= evt.punct_at + INTERVAL '60 minutes'
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_PRT60_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND COALESCE(rpt.has_recan,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_RECAN_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND (COALESCE(rpt.has_neoem,
     0) = 1 
OR COALESCE(rpt.has_neoem_desc,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_NEOEM_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND COALESCE(rpt.has_sich,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_SICH_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND b.discharge_type_code = '136924'
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_DTH_FLAG,
    CASE 
WHEN b.discharge_type_code = '136924' 
THEN '98175' 
ELSE '98176' 
END AS DEATH_FLAG,
    CASE 
WHEN b.discharge_type_code = '136924' 
THEN b.discharge_at 
END AS DEATH_AT,
    CASE 
WHEN COALESCE(d.diag_htn,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_HTN_FLAG,
    CASE 
WHEN COALESCE(d.diag_dm,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_DM_FLAG,
    CASE 
WHEN COALESCE(od.ord_disat,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_DISAT_FLAG,
    CASE 
WHEN COALESCE(od.ord_disstat,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_DISSTAT_FLAG,
    CASE 
WHEN COALESCE(d.diag_htn,
     0) = 1 
AND COALESCE(od.ord_htn_ahtn,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_HTN_AHTN_FLAG,
    CASE 
WHEN COALESCE(d.diag_dm,
     0) = 1 
AND COALESCE(od.ord_dm_adm,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_DM_ADM_FLAG,
    CASE 
WHEN COALESCE(d.diag_af,
     0) = 1 
AND COALESCE(od.ord_af_disacg,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_AF_DISACG_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND f90.mrs_90d_score IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_MRS90_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND f90.mrs_90d_score IS NOT NULL
AND f90.mrs_90d_score <= 2
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_MRS02_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND (b.discharge_type_code = '136924' 
OR COALESCE(f90.fu_death,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_DTH90_FLAG,
    '1' AS CURRENT_STATUS,
    b.hospital_area_id AS HOSPITAL_AREA_ID,
    b.hospital_area_no AS HOSPITAL_AREA_NO,
    b.hosp_scope_soid AS HOSP_SCOPE_SOID,
    b.hospital_soid AS HOSPITAL_SOID,
    b.sys_soid AS SYS_SOID,
    0 AS IS_DEL,
    b.created_at AS CREATED_AT,
    COALESCE(b.modified_at,
     b.created_at) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    NOW() AS LOCAL_CREATED_AT,
    NOW() AS LOCAL_MODIFIED_AT,
    CAST(b.lake_modified_at AS VARCHAR(64)) AS SOURCE_TABLE_CREATED_AT,
    CAST(NOW() AS VARCHAR(64)) AS LOCAL_TABLE_CREATED_AT
FROM TMP_NEU_QCTAG_INP_CI_01_BASE b
LEFT JOIN TMP_NEU_QCTAG_INP_CI_02_DIAG d
ON b.source_mahp_dmts_id = d.source_mahp_dmts_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_03_ORDER od
ON b.source_mahp_dmts_id = od.source_mahp_dmts_id
AND b.source_hospital_soid = od.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_04_VASC vs
ON b.source_mahp_dmts_id = vs.source_mahp_dmts_id
AND b.source_hospital_soid = vs.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_05_EMR e
ON b.source_mahp_dmts_id = e.source_mahp_dmts_id
AND b.source_hospital_soid = e.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_06_CHART c
ON b.source_mahp_dmts_id = c.source_mahp_dmts_id
AND b.source_hospital_soid = c.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_07_CT ct
ON b.source_mahp_dmts_id = ct.source_mahp_dmts_id
AND b.source_hospital_soid = ct.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_08_DOCTOR dr
ON b.source_mahp_dmts_id = dr.source_mahp_dmts_id
AND b.source_hospital_soid = dr.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_09_ONSET ons
ON b.source_mahp_dmts_id = ons.source_mahp_dmts_id
AND b.source_hospital_soid = ons.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_10_LAB lab
ON b.source_mahp_dmts_id = lab.source_mahp_dmts_id
AND b.source_hospital_soid = lab.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_11_EVT evt
ON b.source_mahp_dmts_id = evt.source_mahp_dmts_id
AND b.source_hospital_soid = evt.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_12_EVT_RPT rpt
ON b.source_mahp_dmts_id = rpt.source_mahp_dmts_id
AND b.source_hospital_soid = rpt.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_13_FU f90
ON b.source_mahp_dmts_id = f90.source_mahp_dmts_id
AND b.source_hospital_soid = f90.source_hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.record_at AS RECORD_AT,
    f.aci_6h_reperf_flag AS ACI_6H_REPERF_FLAG
FROM (
SELECT
t.encounter_id,
t.encounter_type_code,
t.encounter_type_no,
t.encounter_type_name,
t.person_id,
t.full_name,
t.birth_date,
t.gender_code,
t.gender_no,
t.gender_name,
t.record_at,
t.dept_id,
t.dept_no,
t.dept_name,
t.attending_doctor_id,
t.attending_doctor_no,
t.attending_doctor_name,
t.primary_diag_no,
t.primary_diag_name,
t.ci_flag,
t.aci_flag,
t.aci_effi_flag,
t.admit_at,
t.discharge_at,
t.ct_report_at,
t.ivt_drug_at,
t.nihss_score,
t.ci_nihss_flag,
t.ci_24hed_ct30m_flag,
t.ci_24hed_hcct_flag,
t.ci_24hed_lab45m_flag,
t.ci_24hed_hlab_flag,
t.ci_45h_ivt_flag,
t.ci_45h_flag,
t.ci_6h_flag,
t.ci_6h_reperf_flag,
t.aci_6h_flag,
t.aci_6h_reperf_flag,
t.ci_ivt_dnt60_flag,
t.ci_ivt_flag,
t.ci_6h_alvo_evt_flag,
t.ci_6h_alvo_flag,
t.ci_ndis_flag,
t.ci_ndis_dapt_flag,
t.ci_apt48_flag,
t.ci_nwlk_dvt48_flag,
t.ci_nwlk_flag,
t.ci_statin_flag,
t.ci_af_acg_flag,
t.ci_af_flag,
t.ci_vasc7_flag,
t.ci_swlw_flag,
t.ci_rehab_flag,
t.ci_24hadm_flag,
t.ci_24hevt_flag,
t.ci_24hevt_pimg_flag,
t.ci_24hevt_dpt90_flag,
t.ci_24hevt_prt60_flag,
t.ci_24hevt_recan_flag,
t.ci_24hevt_neoem_flag,
t.ci_24hevt_sich_flag,
t.ci_24hevt_dth_flag,
t.death_flag,
t.death_at,
t.ci_htn_flag,
t.ci_dm_flag,
t.ci_disat_flag,
t.ci_disstat_flag,
t.ci_htn_ahtn_flag,
t.ci_dm_adm_flag,
t.ci_af_disacg_flag,
t.ci_24hevt_mrs90_flag,
t.ci_24hevt_mrs02_flag,
t.ci_24hevt_dth90_flag,
t.current_status,
t.hospital_area_id,
t.hospital_area_no,
t.hosp_scope_soid,
t.hospital_soid,
t.sys_soid,
t.is_del,
t.created_at,
t.modified_at,
t.sys_data_source,
t.is_sync,
t.local_created_at,
t.local_modified_at,
t.source_table_created_at,
t.local_table_created_at,
ROW_NUMBER() OVER (
PARTITION BY t.encounter_id,
     t.sys_soid,
     t.hosp_scope_soid
ORDER BY t.created_at DESC NULLS LAST,
     t.modified_at DESC NULLS LAST
) AS rn
FROM TMP_NEU_QCTAG_INP_CI_99_FINAL t
) f
WHERE f.rn = 1
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.ACI_6H_REPERF_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.ACI_6H_REPERF_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.RECORD_AT BETWEEN @kssj AND @jssj;
```

## HSI03034670_1 发病6h内的急性脑梗死患者总数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034670_1 (发病6h内的急性脑梗死患者总数)
-- 表名：ads_et_ais_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ais_6h_pat_cnt) molecule_value from ads_et_ais_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034670_1 (发病6h内的急性脑梗死患者总数)
-- 表名：DWS_ET_AIS_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_ET_AIS_D.AIS_6H_FLAG, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_ET_AIS_D DWS_ET_AIS_D
LEFT JOIN ODR60.DWS_ET_ENCOUNTER_D DWS_ET_ENCOUNTER_D
  ON CAST(DWS_ET_AIS_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_ET_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar) AND CAST(DWS_ET_AIS_D.SYS_SOID AS varchar) = CAST(DWS_ET_ENCOUNTER_D.SYS_SOID AS varchar) AND DWS_ET_AIS_D.ENCOUNTER_ID = DWS_ET_ENCOUNTER_D.ENCOUNTER_ID
 AND COALESCE(DWS_ET_ENCOUNTER_D.IS_DEL, 0) = 0
  AND COALESCE(DWS_ET_AIS_D.IS_DEL, 0) = 0
  WHERE DWS_ET_AIS_D.AIS_DIAG_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034670_1 (发病6h内的急性脑梗死患者总数)
-- 数据来源：从 DWS 表 DWS_ET_AIS_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN NEU_QCTAG_INP_CI.ACI_6H_FLAG = '98175' THEN 1 WHEN NEU_QCTAG_INP_CI.ACI_6H_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM NEU_QCTAG_INP_CI NEU_QCTAG_INP_CI
  WHERE NEU_QCTAG_INP_CI.RECORD_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034670_1 (发病6h内的急性脑梗死患者总数)
-- 数据来源：从旧 DataFactory 子作业 NEU_QCTAG_INP_CI 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_NEU_QCTAG_INP_CI_MAIN AS (
SELECT DISTINCT
    u.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    u.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    u.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    u.encounter_id AS ENCOUNTER_ID,
    u.hospital_soid AS HOSPITAL_SOID,
    u.hosp_scope_soid AS HOSP_SCOPE_SOID,
    u.sys_soid AS SYS_SOID
FROM (
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON m.mahp_dmts_id = d.mahp_dmts_id
AND m.hospital_soid = d.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.encounter_id = es.encounter_id
AND m.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_emr_section_data_element de
ON es.inp_emr_set_id = de.inp_emr_set_id
AND es.hospital_soid = de.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.encounter_id = oi.encounter_id
AND m.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.chart_main cm
ON m.encounter_id = cm.encounter_id
AND m.hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
ON cm.chart_template_id = tpl.chart_template_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_ris_report mr
ON CAST(m.encounter_id AS VARCHAR) = mr.encounter_id
AND mr.hospital_soid = CAST(org.id AS VARCHAR)


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_lis_report mr
ON CAST(m.encounter_id AS VARCHAR) = mr.encounter_id
AND mr.hospital_soid = CAST(org.id AS VARCHAR)


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_patient pt
ON m.mahp_dmts_id = pt.mahp_dmts_id
AND m.hospital_soid = pt.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_participant par
ON m.encounter_id = par.encounter_id
AND m.hospital_soid = par.hospital_soid
INNER JOIN ods_win60.employee_info emp
ON par.employee_id = emp.employee_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_record vr
ON ie.biz_role_id = vr.biz_patid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis ipd
ON m.encounter_id = ipd.encounter_id
AND m.hospital_soid = ipd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_surgical_plan ip
ON m.encounter_id = ip.encounter_id
AND m.hospital_soid = ip.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


) u
),
TMP_NEU_QCTAG_INP_CI_01_BASE AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_encounter_id AS SOURCE_ENCOUNTER_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    m.encounter_id AS ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS VARCHAR(64)) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(mm.person_id AS VARCHAR(64)) AS PERSON_ID,
    mm.full_name AS FULL_NAME,
    CAST(pt.birth_date AS DATE) AS BIRTH_DATE,
    CAST(pt.gender_code AS VARCHAR(64)) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    mm.discharged_at AS RECORD_AT,
    CAST(mm.discharged_dept_id AS VARCHAR(64)) AS DEPT_ID,
    mm.discharged_dept_no AS DEPT_NO,
    mm.discharged_dept_name AS DEPT_NAME,
    mm.admitted_at AS ADMIT_AT,
    COALESCE(ie.inpat_registered_at,
     ie.admitted_at,
     mm.admitted_at) AS ARRIVAL_AT,
    mm.discharged_at AS DISCHARGE_AT,
    CAST(mm.discharge_type_code AS VARCHAR(64)) AS DISCHARGE_TYPE_CODE,
    CAST(mm.hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_ID,
    CAST(mm.hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_NO,
    m.hospital_soid AS HOSPITAL_SOID,
    m.hosp_scope_soid AS HOSP_SCOPE_SOID,
    m.sys_soid AS SYS_SOID,
    mm.lake_modified_at AS LAKE_MODIFIED_AT,
    COALESCE(mm.created_at,
     mm.lake_modified_at) AS CREATED_AT,
    COALESCE(mm.modified_at,
     mm.lake_modified_at) AS MODIFIED_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.source_mahp_dmts_id = mm.mahp_dmts_id
AND m.source_hospital_soid = mm.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_patient pt
ON mm.mahp_dmts_id = pt.mahp_dmts_id
AND mm.hospital_soid = pt.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON mm.encounter_id = ie.encounter_id
AND mm.hospital_soid = ie.hospital_soid
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(pt.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
COALESCE(mm.is_del,
     0) = 0
AND mm.mahp_status = 958566
AND mm.discharged_at IS NOT NULL
AND COALESCE(pt.is_del,
     0) = 0
AND COALESCE(ie.is_del,
     0) = 0
),
TMP_NEU_QCTAG_INP_CI_08_DOCTOR AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    CAST(MAX(par.employee_id) AS VARCHAR(64)) AS ATTENDING_DOCTOR_ID,
    CAST(MAX(emp.employee_no) AS VARCHAR(64)) AS ATTENDING_DOCTOR_NO,
    CAST(MAX(emp.employee_name) AS VARCHAR(128)) AS ATTENDING_DOCTOR_NAME
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.inpatient_participant par
ON m.source_encounter_id = par.encounter_id
AND m.source_hospital_soid = par.hospital_soid
LEFT JOIN ods_win60.employee_info emp
ON par.employee_id = emp.employee_id
WHERE
COALESCE(par.is_del,
     0) = 0
AND par.inpat_participant_type_code = 1000096
AND COALESCE(emp.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_02_DIAG AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(
CASE 
WHEN d.diagnosis_type_code = 957005 
AND d.diagnosis_no LIKE 'I63%' 
THEN 1 
ELSE 0 
END) AS DIAG_CI,
    MAX(
CASE 
WHEN d.diagnosis_type_code = 957006 
AND d.diagnosis_no LIKE 'I48%' 
THEN 1 
ELSE 0 
END) AS DIAG_AF,
    MAX(
CASE 
WHEN d.diagnosis_type_code = 957006 
AND d.diagnosis_no ~ '^(I10|I11|I12|I13|I15)' 
THEN 1 
ELSE 0 
END) AS DIAG_HTN,
    MAX(
CASE 
WHEN d.diagnosis_type_code = 957006 
AND d.diagnosis_no ~ '^(E10|E11|E12|E13|E14)' 
THEN 1 
ELSE 0 
END) AS DIAG_DM,
    CAST(MAX(
CASE 
WHEN d.diagnosis_type_code = 957005 
THEN d.diagnosis_no 
END) AS VARCHAR(64)) AS PRIMARY_DIAG_NO,
    CAST(MAX(
CASE 
WHEN d.diagnosis_type_code = 957005 
THEN d.diagnosis_name 
END) AS VARCHAR(128)) AS PRIMARY_DIAG_NAME
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON m.source_mahp_dmts_id = d.mahp_dmts_id
AND m.source_hospital_soid = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_09_ONSET AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(d.onset_date) AS ONSET_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN TMP_NEU_QCTAG_INP_CI_01_BASE b
ON m.source_mahp_dmts_id = b.source_mahp_dmts_id
AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON b.source_encounter_id = d.encounter_id
AND b.source_hospital_soid = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND d.onset_date IS NOT NULL
AND d.diagnosis_no LIKE 'I63%'
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_03_ORDER AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(
CASE 
WHEN oi.order_item_content ~* '替奈普酶|阿替普酶|瑞替普酶|rhPro-UK' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN 1 
ELSE 0 
END) AS ORD_IVT,
    MIN(
CASE 
WHEN oi.order_item_content ~* '替奈普酶|阿替普酶|瑞替普酶|rhPro-UK' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN co.first_exec_time 
END) AS IVT_DRUG_AT,
    MIN(
CASE 
WHEN oi.order_item_content ~* '阿司匹林|氯吡格雷|替格瑞洛|西洛他唑|吲哚布芬|双嘧达莫|阿昔单抗|替罗非班|依替非巴肽' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN co.start_at 
END) AS APT_MIN_START_AT,
    MAX(
CASE 
WHEN oi.order_item_content ~* '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN 1 
ELSE 0 
END) AS ORD_STATIN,
    MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND (oi.order_item_content ~* '阿司匹林|氯吡格雷|替格瑞洛|西洛他唑|吲哚布芬|双嘧达莫|阿昔单抗|替罗非班|依替非巴肽'
OR oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班')
THEN 1 
ELSE 0 
END) AS ORD_DISAT,
    MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀'
THEN 1 
ELSE 0 
END) AS ORD_DISSTAT,
    MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '氨氯地平|左旋氨氯地平|硝苯地平|非洛地平|尼群地平|拉西地平|尼卡地平|依那普利|贝那普利|培哚普利|福辛普利|雷米普利|卡托普利|缬沙坦|氯沙坦|厄贝沙坦|替米沙坦|奥美沙坦|氢氯噻嗪|吲达帕胺|呋塞米|螺内酯|美托洛尔|比索洛尔|阿替洛尔|卡维地洛|拉贝洛尔|特拉唑嗪|多沙唑嗪|可乐定|乌拉地尔|硝酸甘油|缬沙坦氨氯地平|厄贝沙坦氢氯噻嗪|氯沙坦钾氢氯噻嗪|培哚普利氨氯地平|氨氯地平贝那普利|缬沙坦氢氯噻嗪|替米沙坦氢氯噻嗪'
THEN 1 
ELSE 0 
END) AS ORD_HTN_AHTN,
    MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '二甲双胍|格华止|美迪康|迪化糖锭|格列美脲|格列齐特|格列吡嗪|格列喹酮|格列本脲|瑞格列奈|那格列奈|米格列奈|阿卡波糖|伏格列波糖|米格列醇|拜唐苹|卡博平|吡格列酮|罗格列酮|西格列汀|沙格列汀|维格列汀|利格列汀|阿格列汀|达格列净|恩格列净|卡格列净|艾托格列净|司美格鲁肽|利拉鲁肽|度拉糖肽|艾塞那肽|贝那鲁肽|洛塞那肽|胰岛素|诺和锐|诺和灵|诺和达|优泌乐|优泌林|来得时|长秀霖|诺和平'
THEN 1 
ELSE 0 
END) AS ORD_DM_ADM,
    MAX(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班'
THEN 1 
ELSE 0 
END) AS ORD_AF_ACG,
    MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班'
THEN 1 
ELSE 0 
END) AS ORD_AF_DISACG,
    MAX(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND (oi.order_item_content ~* '低分子量?肝素|依诺肝素|那屈肝素|达肝素|贝米肝素|肝素钙|肝素钠'
OR oi.order_item_content ~* '气压治疗|抗血栓袜|弹力袜')
THEN 1 
ELSE 0 
END) AS ORD_DVT48,
    MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '阿司匹林'
THEN co.start_at 
END) AS ASA_MIN_START_AT,
    MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '氯吡格雷|替格瑞洛'
THEN co.start_at 
END) AS P2Y12_MIN_START_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_11_EVT AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(ip.surgery_start_at) AS PUNCT_AT,
    MIN(ip.surgery_end_at) AS REPERF_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
INNER JOIN ods_win60.inp_surgical_plan ip
ON oi.cli_order_item_id = ip.cli_order_item_id
AND oi.hospital_soid = ip.hospital_soid
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
AND COALESCE(ip.is_del,
     0) = 0
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~ '(取栓|血管内治疗|机械取栓|支架取栓|导管抽吸|血栓抽吸|导管碎栓|动脉溶栓|动脉内溶栓)'
AND COALESCE(ip.surgery_start_at,
     ip.planned_surgery_at) IS NOT NULL
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_12_EVT_RPT AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(
CASE 
WHEN (COALESCE(mrr.exam_result,
     '') ~* 'mTICI[^0-9]{0,6}(2b|2c|3)|TICI[^0-9]{0,6}(2b|2c|3)'
OR COALESCE(mrr.exam_result,
     '') ~ '(血管再通|血流恢复|再灌注成功|完全再通|部分再通)')
AND COALESCE(mrr.exam_result,
     '') !~ '(未见再通|未再通|再通失败|血管未通|血流未恢复|无再通)'
THEN 1 
ELSE 0 
END) AS HAS_RECAN,
    MAX(
CASE 
WHEN COALESCE(mrr.exam_result,
     '') ~ '(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞|栓子逃逸)'
AND COALESCE(mrr.exam_result,
     '') !~ '(未见|无|未|否认|排除)[^。；]{0,12}(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
THEN 1 
ELSE 0 
END) AS HAS_NEOEM,
    MAX(
CASE 
WHEN COALESCE(mrr.exam_findings,
     '') ~ '(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
AND COALESCE(mrr.exam_findings,
     '') !~ '(未见|无|未|否认|排除)[^。；]{0,12}(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
THEN 1 
ELSE 0 
END) AS HAS_NEOEM_DESC,
    MAX(
CASE 
WHEN concat_ws(' ',
     mr.medtech_rpt_title,
     mr.medtech_rpt_desc,
     mr.medtech_rpt_type_name) ~ '(CT|MRI|磁共振|头颅|颅脑)'
AND COALESCE(mrr.exam_result,
     '') ~ '(颅内出血|脑出血|出血转化|蛛网膜下腔出血|颅内血肿|硬膜下血肿|硬膜外血肿)'
AND COALESCE(mrr.exam_result,
     '') !~ '(未见|无|未|否认|排除)[^。；]{0,12}(颅内出血|脑出血|出血转化|蛛网膜下腔出血|颅内血肿|硬膜下血肿|硬膜外血肿)'
AND (evt.punct_at IS NULL 
OR mr.public_at >= evt.punct_at)
THEN 1 
ELSE 0 
END) AS HAS_SICH
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN public.medtech_ris_report mr
ON m.encounter_id = mr.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
LEFT JOIN public.medtech_ris_report_result mrr
ON mr.medtech_rpt_id = mrr.medtech_rpt_id
AND mr.hospital_soid = mrr.hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_11_EVT evt
ON m.source_mahp_dmts_id = evt.source_mahp_dmts_id
AND m.source_hospital_soid = evt.source_hospital_soid
WHERE
COALESCE(mr.is_del,
     0) = 0
AND mr.medtech_rpt_status = '436610'
AND mr.public_at IS NOT NULL
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_07_CT AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(
CASE 
WHEN mr.medtech_rpt_status = '436610'
AND concat_ws(' ',
     mr.medtech_rpt_title,
     mr.medtech_rpt_desc,
     mr.medtech_rpt_type_name) ~* '头颅|颅脑'
AND concat_ws(' ',
     mr.medtech_rpt_title,
     mr.medtech_rpt_desc,
     mr.medtech_rpt_type_name) ~* 'CT'
THEN mr.public_at 
END) AS CT_REPORT_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN public.medtech_ris_report mr
ON m.encounter_id = mr.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
WHERE
COALESCE(mr.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_05_EMR AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(
CASE 
WHEN (es.inp_emr_set_title LIKE '%入院记录%' 
OR es.inp_emr_set_title LIKE '%首次病程%')
AND de.inp_emr_data_element_name LIKE '%NIHSS%'
AND de.data_element_value_num IS NOT NULL
THEN 1 
ELSE 0 
END) AS EMR_NIHSS,
    MAX(
CASE 
WHEN (es.inp_emr_set_title LIKE '%入院记录%' 
OR es.inp_emr_set_title LIKE '%首次病程%')
AND de.inp_emr_data_element_name LIKE '%NIHSS%'
THEN de.data_element_value_num 
END) AS NIHSS_SCORE,
    MAX(
CASE 
WHEN (es.inp_emr_set_title LIKE '%入院记录%' 
OR es.inp_emr_set_title LIKE '%首次病程%')
AND de.inp_emr_data_element_name LIKE '%NIHSS%'
AND de.data_element_value_num >= 0
AND de.data_element_value_num <= 3
THEN 1 
ELSE 0 
END) AS EMR_NDIS,
    MAX(
CASE 
WHEN es.inp_emr_set_title ~ '入院记录'
AND de.inp_emr_data_element_name LIKE '%下肢%肌力%'
AND (de.data_element_value_num >= 0 
AND de.data_element_value_num <= 3
OR de.data_element_value_desc ~ '^\s*(0|1|2|3|Ⅰ|Ⅱ|Ⅲ)\s*级?\s*$')
THEN 1 
ELSE 0 
END) AS EMR_NWLK,
    MAX(
CASE 
WHEN es.inp_emr_set_title ~* '洼田|饮水实[验试]|吞咽|Gugging|GUSS|CUSS|VFSS|FEES'
THEN 1 
ELSE 0 
END) AS EMR_SWLW,
    MAX(
CASE 
WHEN UPPER(es.inp_emr_set_title) ~* 'MRS|RANKIN|康复评定|康复评估|康复科专科评估|ADL'
THEN 1 
ELSE 0 
END) AS EMR_REHAB
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.source_encounter_id = es.encounter_id
AND m.source_hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inp_emr_section_data_element de
ON es.inp_emr_set_id = de.inp_emr_set_id
AND es.hospital_soid = de.hospital_soid
WHERE
COALESCE(es.is_del,
     0) = 0
AND COALESCE(de.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_10_LAB AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(mr.publish_at) AS LAB_REPORT_AT
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN public.medtech_lis_report mr
ON m.encounter_id = mr.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
WHERE
COALESCE(mr.is_del,
     0) = 0
AND mr.medtech_rpt_status = '436610'
AND mr.publish_at IS NOT NULL
AND EXISTS
(
SELECT 1
FROM public.medtech_lis_report_result lr
WHERE
lr.medtech_rpt_id = mr.medtech_rpt_id
AND mr.hospital_soid = lr.hospital_soid
AND COALESCE(lr.is_del,
     0) = 0
)
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_04_VASC AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND mr.medtech_rpt_status = '436610'
AND (oi.order_item_content ~* '颈.*(血管|动脉).*(超声|彩超|多普勒)'
OR oi.order_item_content ~* '颈.*(CTA|CT.*血管成像|CT.*显像)'
OR oi.order_item_content ~* '颈.*(CE.*MRA|增强.*(MRA|磁共振.*血管)|磁共振.*血管.*增强)'
OR oi.order_item_content ~* '颈.*(DSA|减影|造影)')
THEN mr.public_at 
END) AS NECK_REPORT_AT,
    MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND mr.medtech_rpt_status = '436610'
AND (oi.order_item_content ~* 'TCD|经颅多普勒|脑血流图'
OR oi.order_item_content ~* '(颅|脑|头).*(CTA|CT.*血管成像|CT.*显像)'
OR oi.order_item_content ~* '(颅|脑|头).*(MRA|磁共振.*血管)'
OR oi.order_item_content ~* '(颅|脑|头).*(DSA|减影|造影)')
THEN mr.public_at 
END) AS INTRA_REPORT_AT,
    MAX(
CASE 
WHEN mr.medtech_rpt_status = '436610'
AND COALESCE(mrr.exam_result,
     '') ~ '(颈内动脉|大脑中动脉|大脑前动脉|前循环|ICA|MCA|M1段|M2段)'
AND COALESCE(mrr.exam_result,
     '') ~ '(闭塞|狭窄|血栓形成|充盈缺损|未显影|显影中断)'
AND COALESCE(mrr.exam_result,
     '') !~ '(未见|无|未|否认|排除|不考虑)[^。；]{0,12}(闭塞|狭窄|血栓形成|充盈缺损)'
THEN 1 
ELSE 0 
END) AS HAS_ALVO
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN public.medtech_ris_report mr
ON mr.cli_order_requisition_no = co.cli_order_requisition_no
AND mr.encounter_id = m.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
LEFT JOIN public.medtech_ris_report_result mrr
ON mr.medtech_rpt_id = mrr.medtech_rpt_id
AND mr.hospital_soid = mrr.hospital_soid
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
AND COALESCE(mr.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_06_CHART AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(
CASE 
WHEN tpl.chart_template_name ~* '洼田|饮水实[验试]|吞咽|Gugging|GUSS|CUSS|VFSS|FEES'
THEN 1 
ELSE 0 
END) AS CHART_SWLW,
    MAX(
CASE 
WHEN UPPER(tpl.chart_template_name) ~* 'MRS|RANKIN|康复评定|康复评估|康复科专科评估|ADL'
THEN 1 
ELSE 0 
END) AS CHART_REHAB
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN ods_win60.chart_main cm
ON m.source_encounter_id = cm.encounter_id
AND m.source_hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
ON cm.chart_template_id = tpl.chart_template_id
WHERE
COALESCE(cm.is_del,
     0) = 0
AND COALESCE(tpl.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_13_FU AS (
SELECT
    m.source_mahp_dmts_id AS SOURCE_MAHP_DMTS_ID,
    m.source_hospital_soid AS SOURCE_HOSPITAL_SOID,
    MAX(CAST(NULLIF(SUBSTRING(COALESCE(vr.remark,
     '') 
FROM 'mRS[^0-9]{0,12}([0-6])'),
     '') AS numeric)) AS MRS_90D_SCORE,
    MAX(
CASE 
WHEN COALESCE(vr.remark,
     '') ~ '(死亡|病故|去世|已故)'
AND COALESCE(vr.remark,
     '') !~ '(否认|未|无)(死亡|病故|去世)'
THEN 1 
ELSE 0 
END) AS FU_DEATH
FROM TMP_NEU_QCTAG_INP_CI_MAIN m
INNER JOIN TMP_NEU_QCTAG_INP_CI_01_BASE b
ON m.source_mahp_dmts_id = b.source_mahp_dmts_id
AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON b.source_encounter_id = ie.encounter_id
AND b.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_record vr
ON ie.biz_role_id = vr.biz_patid
WHERE
COALESCE(ie.is_del,
     0) = 0
AND COALESCE(vr.is_delete,
     0) = 0
AND vr.visit_date IS NOT NULL
AND b.discharge_at IS NOT NULL
AND vr.visit_date >= b.discharge_at
AND vr.visit_date <= b.discharge_at + INTERVAL '180 day'
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
),
TMP_NEU_QCTAG_INP_CI_99_FINAL AS (
SELECT
    b.encounter_id AS ENCOUNTER_ID,
    b.encounter_type_code AS ENCOUNTER_TYPE_CODE,
    b.encounter_type_no AS ENCOUNTER_TYPE_NO,
    b.encounter_type_name AS ENCOUNTER_TYPE_NAME,
    b.person_id AS PERSON_ID,
    b.full_name AS FULL_NAME,
    b.birth_date AS BIRTH_DATE,
    b.gender_code AS GENDER_CODE,
    b.gender_no AS GENDER_NO,
    b.gender_name AS GENDER_NAME,
    b.record_at AS RECORD_AT,
    b.dept_id AS DEPT_ID,
    b.dept_no AS DEPT_NO,
    b.dept_name AS DEPT_NAME,
    dr.attending_doctor_id AS ATTENDING_DOCTOR_ID,
    dr.attending_doctor_no AS ATTENDING_DOCTOR_NO,
    dr.attending_doctor_name AS ATTENDING_DOCTOR_NAME,
    d.primary_diag_no AS PRIMARY_DIAG_NO,
    d.primary_diag_name AS PRIMARY_DIAG_NAME,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
THEN '98175' 
ELSE '98176' 
END AS ACI_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND (COALESCE(od.ord_ivt,
     0) = 1
OR (evt.punct_at IS NOT NULL 
AND COALESCE(rpt.has_recan,
     0) = 1))
THEN '98175' 
ELSE '98176' 
END AS ACI_EFFI_FLAG,
    b.admit_at AS ADMIT_AT,
    b.discharge_at AS DISCHARGE_AT,
    ct.ct_report_at AS CT_REPORT_AT,
    od.ivt_drug_at AS IVT_DRUG_AT,
    e.nihss_score AS NIHSS_SCORE,
    CASE 
WHEN COALESCE(e.emr_nihss,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_NIHSS_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND ct.ct_report_at IS NOT NULL
AND ct.ct_report_at >= b.arrival_at
AND ct.ct_report_at <= b.arrival_at + INTERVAL '30 minutes'
THEN '98175' 
ELSE '98176' 
END AS CI_24HED_CT30M_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND ct.ct_report_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS CI_24HED_HCCT_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND lab.lab_report_at IS NOT NULL
AND lab.lab_report_at >= b.arrival_at
AND lab.lab_report_at <= b.arrival_at + INTERVAL '45 minutes'
THEN '98175' 
ELSE '98176' 
END AS CI_24HED_LAB45M_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND lab.lab_report_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS CI_24HED_HLAB_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '4.5 hours'
AND COALESCE(od.ord_ivt,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS CI_45H_IVT_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '4.5 hours'
THEN '98175' 
ELSE '98176' 
END AS CI_45H_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
THEN '98175' 
ELSE '98176' 
END AS CI_6H_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND (COALESCE(od.ord_ivt,
     0) = 1 
OR evt.punct_at IS NOT NULL)
THEN '98175' 
ELSE '98176' 
END AS CI_6H_REPERF_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
THEN '98175' 
ELSE '98176' 
END AS ACI_6H_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND (COALESCE(od.ord_ivt,
     0) = 1 
OR evt.punct_at IS NOT NULL)
THEN '98175' 
ELSE '98176' 
END AS ACI_6H_REPERF_FLAG,
    CASE 
WHEN COALESCE(od.ord_ivt,
     0) = 1
AND od.ivt_drug_at IS NOT NULL
AND b.arrival_at IS NOT NULL
AND od.ivt_drug_at >= b.arrival_at
AND od.ivt_drug_at <= b.arrival_at + INTERVAL '60 minutes'
THEN '98175' 
ELSE '98176' 
END AS CI_IVT_DNT60_FLAG,
    CASE 
WHEN COALESCE(od.ord_ivt,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_IVT_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND COALESCE(vs.has_alvo,
     0) = 1
AND evt.punct_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS CI_6H_ALVO_EVT_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND COALESCE(vs.has_alvo,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS CI_6H_ALVO_FLAG,
    CASE 
WHEN COALESCE(e.emr_ndis,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_NDIS_FLAG,
    CASE 
WHEN COALESCE(e.emr_ndis,
     0) = 1
AND ons.onset_at IS NOT NULL
AND od.asa_min_start_at IS NOT NULL
AND od.p2y12_min_start_at IS NOT NULL
AND GREATEST(od.asa_min_start_at,
     od.p2y12_min_start_at) >= ons.onset_at
AND GREATEST(od.asa_min_start_at,
     od.p2y12_min_start_at) <= ons.onset_at + INTERVAL '24 hour'
THEN '98175' 
ELSE '98176' 
END AS CI_NDIS_DAPT_FLAG,
    CASE 
WHEN b.admit_at IS NOT NULL 
AND od.apt_min_start_at IS NOT NULL 
AND od.apt_min_start_at <= b.admit_at + INTERVAL '48 hour' 
THEN '98175' 
ELSE '98176' 
END AS CI_APT48_FLAG,
    CASE 
WHEN COALESCE(e.emr_nwlk,
     0) = 1 
AND COALESCE(od.ord_dvt48,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_NWLK_DVT48_FLAG,
    CASE 
WHEN COALESCE(e.emr_nwlk,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_NWLK_FLAG,
    CASE 
WHEN COALESCE(od.ord_statin,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_STATIN_FLAG,
    CASE 
WHEN COALESCE(d.diag_af,
     0) = 1 
AND COALESCE(od.ord_af_acg,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_AF_ACG_FLAG,
    CASE 
WHEN COALESCE(d.diag_af,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_AF_FLAG,
    CASE 
WHEN b.admit_at IS NOT NULL 
AND vs.neck_report_at IS NOT NULL 
AND vs.intra_report_at IS NOT NULL 
AND vs.neck_report_at <= b.admit_at + INTERVAL '7 day' 
AND vs.intra_report_at <= b.admit_at + INTERVAL '7 day' 
THEN '98175' 
ELSE '98176' 
END AS CI_VASC7_FLAG,
    CASE 
WHEN COALESCE(e.emr_swlw,
     0) = 1 
OR COALESCE(c.chart_swlw,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_SWLW_FLAG,
    CASE 
WHEN COALESCE(e.emr_rehab,
     0) = 1 
OR COALESCE(c.chart_rehab,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_REHAB_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
THEN '98175' 
ELSE '98176' 
END AS CI_24HADM_FLAG,
    CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND evt.punct_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND (ct.ct_report_at IS NOT NULL
OR vs.intra_report_at IS NOT NULL
OR vs.neck_report_at IS NOT NULL)
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_PIMG_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND b.arrival_at IS NOT NULL
AND evt.punct_at >= b.arrival_at
AND evt.punct_at <= b.arrival_at + INTERVAL '90 minutes'
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_DPT90_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND evt.reperf_at IS NOT NULL
AND evt.reperf_at >= evt.punct_at
AND evt.reperf_at <= evt.punct_at + INTERVAL '60 minutes'
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_PRT60_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND COALESCE(rpt.has_recan,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_RECAN_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND (COALESCE(rpt.has_neoem,
     0) = 1 
OR COALESCE(rpt.has_neoem_desc,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_NEOEM_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND COALESCE(rpt.has_sich,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_SICH_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND b.discharge_type_code = '136924'
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_DTH_FLAG,
    CASE 
WHEN b.discharge_type_code = '136924' 
THEN '98175' 
ELSE '98176' 
END AS DEATH_FLAG,
    CASE 
WHEN b.discharge_type_code = '136924' 
THEN b.discharge_at 
END AS DEATH_AT,
    CASE 
WHEN COALESCE(d.diag_htn,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_HTN_FLAG,
    CASE 
WHEN COALESCE(d.diag_dm,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_DM_FLAG,
    CASE 
WHEN COALESCE(od.ord_disat,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_DISAT_FLAG,
    CASE 
WHEN COALESCE(od.ord_disstat,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_DISSTAT_FLAG,
    CASE 
WHEN COALESCE(d.diag_htn,
     0) = 1 
AND COALESCE(od.ord_htn_ahtn,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_HTN_AHTN_FLAG,
    CASE 
WHEN COALESCE(d.diag_dm,
     0) = 1 
AND COALESCE(od.ord_dm_adm,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_DM_ADM_FLAG,
    CASE 
WHEN COALESCE(d.diag_af,
     0) = 1 
AND COALESCE(od.ord_af_disacg,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS CI_AF_DISACG_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND f90.mrs_90d_score IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_MRS90_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND f90.mrs_90d_score IS NOT NULL
AND f90.mrs_90d_score <= 2
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_MRS02_FLAG,
    CASE 
WHEN evt.punct_at IS NOT NULL
AND (b.discharge_type_code = '136924' 
OR COALESCE(f90.fu_death,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS CI_24HEVT_DTH90_FLAG,
    '1' AS CURRENT_STATUS,
    b.hospital_area_id AS HOSPITAL_AREA_ID,
    b.hospital_area_no AS HOSPITAL_AREA_NO,
    b.hosp_scope_soid AS HOSP_SCOPE_SOID,
    b.hospital_soid AS HOSPITAL_SOID,
    b.sys_soid AS SYS_SOID,
    0 AS IS_DEL,
    b.created_at AS CREATED_AT,
    COALESCE(b.modified_at,
     b.created_at) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    NOW() AS LOCAL_CREATED_AT,
    NOW() AS LOCAL_MODIFIED_AT,
    CAST(b.lake_modified_at AS VARCHAR(64)) AS SOURCE_TABLE_CREATED_AT,
    CAST(NOW() AS VARCHAR(64)) AS LOCAL_TABLE_CREATED_AT
FROM TMP_NEU_QCTAG_INP_CI_01_BASE b
LEFT JOIN TMP_NEU_QCTAG_INP_CI_02_DIAG d
ON b.source_mahp_dmts_id = d.source_mahp_dmts_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_03_ORDER od
ON b.source_mahp_dmts_id = od.source_mahp_dmts_id
AND b.source_hospital_soid = od.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_04_VASC vs
ON b.source_mahp_dmts_id = vs.source_mahp_dmts_id
AND b.source_hospital_soid = vs.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_05_EMR e
ON b.source_mahp_dmts_id = e.source_mahp_dmts_id
AND b.source_hospital_soid = e.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_06_CHART c
ON b.source_mahp_dmts_id = c.source_mahp_dmts_id
AND b.source_hospital_soid = c.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_07_CT ct
ON b.source_mahp_dmts_id = ct.source_mahp_dmts_id
AND b.source_hospital_soid = ct.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_08_DOCTOR dr
ON b.source_mahp_dmts_id = dr.source_mahp_dmts_id
AND b.source_hospital_soid = dr.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_09_ONSET ons
ON b.source_mahp_dmts_id = ons.source_mahp_dmts_id
AND b.source_hospital_soid = ons.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_10_LAB lab
ON b.source_mahp_dmts_id = lab.source_mahp_dmts_id
AND b.source_hospital_soid = lab.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_11_EVT evt
ON b.source_mahp_dmts_id = evt.source_mahp_dmts_id
AND b.source_hospital_soid = evt.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_12_EVT_RPT rpt
ON b.source_mahp_dmts_id = rpt.source_mahp_dmts_id
AND b.source_hospital_soid = rpt.source_hospital_soid
LEFT JOIN TMP_NEU_QCTAG_INP_CI_13_FU f90
ON b.source_mahp_dmts_id = f90.source_mahp_dmts_id
AND b.source_hospital_soid = f90.source_hospital_soid
),
TARGET_ROWS AS (
SELECT
    f.record_at AS RECORD_AT,
    f.aci_6h_flag AS ACI_6H_FLAG
FROM (
SELECT
t.encounter_id,
t.encounter_type_code,
t.encounter_type_no,
t.encounter_type_name,
t.person_id,
t.full_name,
t.birth_date,
t.gender_code,
t.gender_no,
t.gender_name,
t.record_at,
t.dept_id,
t.dept_no,
t.dept_name,
t.attending_doctor_id,
t.attending_doctor_no,
t.attending_doctor_name,
t.primary_diag_no,
t.primary_diag_name,
t.ci_flag,
t.aci_flag,
t.aci_effi_flag,
t.admit_at,
t.discharge_at,
t.ct_report_at,
t.ivt_drug_at,
t.nihss_score,
t.ci_nihss_flag,
t.ci_24hed_ct30m_flag,
t.ci_24hed_hcct_flag,
t.ci_24hed_lab45m_flag,
t.ci_24hed_hlab_flag,
t.ci_45h_ivt_flag,
t.ci_45h_flag,
t.ci_6h_flag,
t.ci_6h_reperf_flag,
t.aci_6h_flag,
t.aci_6h_reperf_flag,
t.ci_ivt_dnt60_flag,
t.ci_ivt_flag,
t.ci_6h_alvo_evt_flag,
t.ci_6h_alvo_flag,
t.ci_ndis_flag,
t.ci_ndis_dapt_flag,
t.ci_apt48_flag,
t.ci_nwlk_dvt48_flag,
t.ci_nwlk_flag,
t.ci_statin_flag,
t.ci_af_acg_flag,
t.ci_af_flag,
t.ci_vasc7_flag,
t.ci_swlw_flag,
t.ci_rehab_flag,
t.ci_24hadm_flag,
t.ci_24hevt_flag,
t.ci_24hevt_pimg_flag,
t.ci_24hevt_dpt90_flag,
t.ci_24hevt_prt60_flag,
t.ci_24hevt_recan_flag,
t.ci_24hevt_neoem_flag,
t.ci_24hevt_sich_flag,
t.ci_24hevt_dth_flag,
t.death_flag,
t.death_at,
t.ci_htn_flag,
t.ci_dm_flag,
t.ci_disat_flag,
t.ci_disstat_flag,
t.ci_htn_ahtn_flag,
t.ci_dm_adm_flag,
t.ci_af_disacg_flag,
t.ci_24hevt_mrs90_flag,
t.ci_24hevt_mrs02_flag,
t.ci_24hevt_dth90_flag,
t.current_status,
t.hospital_area_id,
t.hospital_area_no,
t.hosp_scope_soid,
t.hospital_soid,
t.sys_soid,
t.is_del,
t.created_at,
t.modified_at,
t.sys_data_source,
t.is_sync,
t.local_created_at,
t.local_modified_at,
t.source_table_created_at,
t.local_table_created_at,
ROW_NUMBER() OVER (
PARTITION BY t.encounter_id,
     t.sys_soid,
     t.hosp_scope_soid
ORDER BY t.created_at DESC NULLS LAST,
     t.modified_at DESC NULLS LAST
) AS rn
FROM TMP_NEU_QCTAG_INP_CI_99_FINAL t
) f
WHERE f.rn = 1
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.ACI_6H_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.ACI_6H_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.RECORD_AT BETWEEN @kssj AND @jssj;
```

## HSI03034674_1 采取VTE恰当预防措施的出院患者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034674_1 (采取VTE恰当预防措施的出院患者人次)
-- 表名：ads_inp_discharge_qc_d
-- 生成方式：使用 sql_middle 原始口径

select sum(vte_prevent_pat_cnt) molecule_value from ads_inp_discharge_qc_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034674_1 (采取VTE恰当预防措施的出院患者人次)
-- 表名：DWS_INP_RECORD_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(COALESCE(DWS_METRIC_ROW.DWS_METRIC_VALUE, 0)) DWS_VALUE
FROM (
SELECT CASE WHEN COALESCE(MAX(COALESCE(VTE_PREVENT_FLAG, 0)), 0) = 1 THEN 1 ELSE 0 END DWS_METRIC_VALUE
FROM ODR60.DWS_INP_RECORD_D DWS_INP_RECORD_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_RECORD_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND COALESCE(DWS_INP_ENCOUNTER_D.IS_DEL, 0) = 0
LEFT JOIN (
    SELECT
        HOSP_SCOPE_SOID,
        SYS_SOID,
        ENCOUNTER_ID,
        MAX(COALESCE(VTE_ASSESS_FLAG, 0)) AS VTE_ASSESS_FLAG,
        MAX(COALESCE(VTE_PREVENT_FLAG, 0)) AS VTE_PREVENT_FLAG,
        MAX(COALESCE(VTE_HIGHRISK_FLAG, 0)) AS VTE_HIGHRISK_FLAG
    FROM ODR60.DWS_INP_VTE_D DWS_INP_VTE_D
    WHERE COALESCE(IS_DEL, 0) = 0
    GROUP BY HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID
) VTE_DEDUP
  ON CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(VTE_DEDUP.HOSP_SCOPE_SOID AS varchar)
 AND CAST(DWS_INP_RECORD_D.SYS_SOID AS varchar) = CAST(VTE_DEDUP.SYS_SOID AS varchar)
 AND DWS_INP_RECORD_D.ENCOUNTER_ID = VTE_DEDUP.ENCOUNTER_ID
WHERE COALESCE(DWS_INP_RECORD_D.IS_DEL, 0) = 0
  AND DWS_INP_RECORD_D.DISCHARGE_TIME BETWEEN @kssj AND @jssj
GROUP BY
    DWS_INP_RECORD_D.HOSPITAL_KEY,
    WNBI_DATE(DWS_INP_RECORD_D.DISCHARGE_TIME),
    DWS_INP_ENCOUNTER_D.CURRENT_DEPT_KEY,
    DWS_INP_RECORD_D.HOSP_SCOPE_SOID,
    DWS_INP_RECORD_D.SYS_SOID,
    COALESCE(DWS_INP_ENCOUNTER_D.ENCOUNTER_TYPE_KEY, DWS_INP_RECORD_D.ENCOUNTER_TYPE_KEY),
    DWS_INP_ENCOUNTER_D.GENDER_KEY,
    DWS_INP_ENCOUNTER_D.ADDR_PROVINCE_KEY,
    DWS_INP_ENCOUNTER_D.ADDR_CITY_KEY,
    DWS_INP_ENCOUNTER_D.ADDR_COUNTY_KEY,
    DWS_INP_ENCOUNTER_D.CURRENT_MEDICAL_GROUP_KEY,
    DWS_INP_ENCOUNTER_D.CURRENT_ATTEND_DOCTOR_KEY,
    DWS_INP_ENCOUNTER_D.CURRENT_WARD_KEY,
    DWS_INP_ENCOUNTER_D.DISCHARGE_OUTCOME_KEY,
    DWS_INP_ENCOUNTER_D.DISCHARGE_DIAG_KEY,
    DWS_INP_ENCOUNTER_D.MEDINSUR_CATEGORY_KEY,
    DWS_INP_RECORD_D.NURSING_LEVEL_KEY) DWS_METRIC_ROW;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034674_1 (采取VTE恰当预防措施的出院患者人次)
-- 数据来源：从 DWS 表 DWS_INP_RECORD_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(COALESCE(HDW_METRIC_ROW.HDW_METRIC_VALUE, 0)) HDW_VALUE
FROM (
SELECT CASE WHEN COALESCE(MAX(COALESCE(VTE_PREVENT_FLAG, 0)), 0) = 1 THEN 1 ELSE 0 END HDW_METRIC_VALUE
FROM (
SELECT
    INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    INP_QCTAG_ENCOUNTER.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(INP_QCTAG_ENCOUNTER.IS_DEL, 0) AS NUMERIC(4,0)) AS IS_DEL,
    INP_QCTAG_ENCOUNTER.DISCHARGE_AT AS DISCHARGE_TIME
FROM (
SELECT
    INP_QCTAG_ENCOUNTER.ENCOUNTER_ID, INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID, INP_QCTAG_ENCOUNTER.SYS_SOID, INP_QCTAG_ENCOUNTER.HOSPITAL_SOID
FROM INP_QCTAG_ENCOUNTER INP_QCTAG_ENCOUNTER
WHERE INP_QCTAG_ENCOUNTER.ENCOUNTER_ID IS NOT NULL GROUP BY INP_QCTAG_ENCOUNTER.ENCOUNTER_ID, INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID, INP_QCTAG_ENCOUNTER.SYS_SOID, INP_QCTAG_ENCOUNTER.HOSPITAL_SOID
) TMP
INNER JOIN INP_QCTAG_ENCOUNTER INP_QCTAG_ENCOUNTER
    ON TMP.ENCOUNTER_ID = INP_QCTAG_ENCOUNTER.ENCOUNTER_ID
    AND CAST(TMP.HOSP_SCOPE_SOID AS varchar) = CAST(INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID AS varchar)
    AND CAST(TMP.SYS_SOID AS varchar) = CAST(INP_QCTAG_ENCOUNTER.SYS_SOID AS varchar)
) SRC
  WHERE COALESCE(SRC.IS_DEL, 0) = 0
  AND SRC.DISCHARGE_TIME BETWEEN @kssj AND @jssj
GROUP BY CAST(SRC.DISCHARGE_TIME AS date), SRC.HOSP_SCOPE_SOID, SRC.SYS_SOID
) HDW_METRIC_ROW
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034674_1 (采取VTE恰当预防措施的出院患者人次)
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
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
encounter_type_vs.value_no AS ENCOUNTER_TYPE_NO,
encounter_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(ir.person_id,
     ie.person_id) AS VARCHAR) AS PERSON_ID,
COALESCE(ir.full_name,
     ie.full_name) AS FULL_NAME,
CAST(COALESCE(ir.birth_date,
     ie.birth_date) AS DATE) AS BIRTH_DATE,
CAST(COALESCE(ir.gender_code,
     ie.gender_code) AS VARCHAR) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
ie.current_dept_no AS DEPT_NO,
ie.current_dept_name AS DEPT_NAME,
CAST(ie.adm_dept_id AS VARCHAR) AS ADM_DEPT_ID,
adm_dept_org.org_no AS ADM_DEPT_NO,
adm_dept_org.org_name AS ADM_DEPT_NAME,
CAST(ie.adm_ward_id AS VARCHAR) AS ADM_WARD_ID,
adm_ward_org.org_no AS ADM_WARD_NO,
adm_ward_org.org_name AS ADM_WARD_NAME,
CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
ie.current_dept_no AS DISCH_DEPT_NO,
ie.current_dept_name AS DISCH_DEPT_NAME,
CAST(ie.current_ward_id AS VARCHAR) AS DISCH_WARD_ID,
ie.current_ward_no AS DISCH_WARD_NO,
ie.current_ward_name AS DISCH_WARD_NAME,
CASE
WHEN COALESCE(adm_dept_org.org_name,
     '') LIKE '%急诊ICU%'
OR COALESCE(adm_dept_org.org_name,
     '') LIKE '%EICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%急诊ICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%EICU%'
THEN '98175' 
ELSE '98176'
END AS EICU_DISCH_FLAG,
CASE
WHEN COALESCE(adm_dept_org.org_name,
     '') LIKE '%儿科%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%儿科%'
THEN '98175' 
ELSE '98176'
END AS PED_DEPT_FLAG,
ie.first_admitted_to_ward_at AS ADMIT_AT,
COALESCE(ie.admitted_at,
     ie.inpat_registered_at) AS ORD_ADMIT_AT,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
ie.identity_review_at AS MAHP_UPLOAD_AT,
ie.medical_record_archived_at AS HQMS_FEED_AT,
COALESCE(ir.case_no,
     ie.case_no,
     ie.imrn) AS CASE_NO,
CASE
WHEN COALESCE(discharge_vs.value_desc,
     '') LIKE '%死亡%'
OR COALESCE(discharge_vs.value_desc,
     '') LIKE '%非医嘱%'
OR COALESCE(discharge_vs.value_desc,
     '') LIKE '%自动出院%'
THEN '98175' 
ELSE '98176'
END AS IRREV_DISCH_FLAG,
status_vs.value_desc AS CURRENT_STATUS,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(ie.lake_del_flag,
     ie.is_del,
     0) AS SMALLINT) AS IS_DEL,
ie.created_at AS CREATED_AT,
ie.modified_at AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
Clock_Timestamp() AS LOCAL_CREATED_AT,
Clock_Timestamp() AS LOCAL_MODIFIED_AT,
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
CAST(Clock_Timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
AND ir.is_del = 0
LEFT JOIN ods_win60.organization adm_dept_org
ON ie.adm_dept_id = adm_dept_org.org_id
LEFT JOIN ods_win60.organization adm_ward_org
ON ie.adm_ward_id = adm_ward_org.org_id
LEFT JOIN public.value_set encounter_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set discharge_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = discharge_vs.value_id
LEFT JOIN public.value_set status_vs
ON CAST(ie.inpatient_status AS VARCHAR) = status_vs.value_id
WHERE
COALESCE(ie.is_del,
     0) = 0
),
TMP_INP_QCTAG_ENCOUNTER_02_ARRIVE AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
COALESCE(
MIN(
CASE 
WHEN ia.inpat_admitted_oper_type_code = 3 
AND ia.operated_at IS NOT NULL 
THEN ia.operated_at 
END),
MIN(ie.first_admitted_to_ward_at)
) AS ARRIVE_AT
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpat_admitted ia
ON ie.encounter_id = ia.encounter_id
AND ie.hospital_soid = ia.hospital_soid
AND ia.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_03_TRANSFER AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MIN(
CASE 
WHEN tr.inpat_transfer_at IS NOT NULL 
AND COALESCE(tr.destination_rejected_by,
     0) = 0 
THEN tr.inpat_transfer_at 
END) AS FIRST_TRANS_AT,
CASE
WHEN MAX(
CASE
WHEN tr.inpat_transfer_at IS NOT NULL
AND COALESCE(tr.destination_rejected_by,
     0) = 0
AND COALESCE(tr.origin_dept_id,
     -1) <> COALESCE(tr.destination_dept_id,
     -2)
AND COALESCE(tr_org_from.org_name,
     '') NOT LIKE '%ICU%'
AND COALESCE(tr_org_from.org_name,
     '') NOT LIKE '%重症%'
AND COALESCE(tr_org_to.org_name,
     '') NOT LIKE '%ICU%'
AND COALESCE(tr_org_to.org_name,
     '') NOT LIKE '%重症%'
AND ar.ARRIVE_AT IS NOT NULL
AND tr.inpat_transfer_at >= ar.ARRIVE_AT
AND tr.inpat_transfer_at <= ar.ARRIVE_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS INP_48H_TRANS_FLAG,
CASE
WHEN MAX(
CASE
WHEN tr.inpat_transfer_at IS NOT NULL
AND COALESCE(tr.destination_rejected_by,
     0) = 0
AND (COALESCE(tr_org_to.org_name,
     '') LIKE '%ICU%' 
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%重症%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS ICU_TRANS_FLAG,
CASE
WHEN MAX(
CASE
WHEN (tr.inpat_transfer_at IS NOT NULL
AND (COALESCE(tr_org_from.org_name,
     '') LIKE '%ICU%'
OR COALESCE(tr_org_from.org_name,
     '') LIKE '%重症%'
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%ICU%'
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%重症%'))
OR COALESCE(ie.current_dept_name,
     '') LIKE '%ICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%重症%'
OR COALESCE(ie.current_ward_name,
     '') LIKE '%ICU%'
OR COALESCE(ie.current_ward_name,
     '') LIKE '%重症%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS ICU_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpat_transfer tr
ON ie.encounter_id = tr.encounter_id
AND ie.hospital_soid = tr.hospital_soid
AND tr.is_del = 0
LEFT JOIN ods_win60.organization tr_org_from
ON tr.origin_dept_id = tr_org_from.org_id
LEFT JOIN ods_win60.organization tr_org_to
ON tr.destination_dept_id = tr_org_to.org_id
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_02_ARRIVE ar
ON m.ENCOUNTER_ID = ar.ENCOUNTER_ID
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_04_ORDER AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MIN(
CASE 
WHEN oci.cs_type_code IN (98078,
     98098) 
AND oc.prescribed_at IS NOT NULL 
THEN oc.prescribed_at 
END) AS FIRST_EXAM_THER_AT,
CASE
WHEN MIN(
CASE 
WHEN oci.cs_type_code IN (98078,
     98098) 
AND oc.prescribed_at IS NOT NULL 
THEN oc.prescribed_at 
END) IS NOT NULL
AND MIN(COALESCE(ie.admitted_at,
     ie.inpat_registered_at)) IS NOT NULL
AND MIN(
CASE
WHEN oci.cs_type_code IN (98078,
     98098)
AND oc.prescribed_at >= COALESCE(ie.admitted_at,
     ie.inpat_registered_at)
THEN oc.prescribed_at
END) <= MIN(COALESCE(ie.admitted_at,
     ie.inpat_registered_at)) + INTERVAL '8 hours'
THEN '98175' 
ELSE '98176'
END AS INP_8H_ORD_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inp_cli_order oc
ON ie.encounter_id = oc.encounter_id
AND ie.hospital_soid = oc.hospital_soid
AND oc.is_del = 0
LEFT JOIN ods_win60.inp_cli_order_item oci
ON oc.cli_order_id = oci.cli_order_id
AND oc.hospital_soid = oci.hospital_soid
AND oci.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_05_NURSE_RN AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(oci.cs_id AS VARCHAR) AS NURSING_GRADE_CODE,
oci.cs_no AS NURSING_GRADE_NO,
SUBSTRING(COALESCE(oci.cs_name,
     oci.order_item_content),
     1,
     64) AS NURSING_GRADE_NAME,
oci.order_item_content AS NURSING_CONTENT,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY oc.prescribed_at DESC,
     oc.cli_order_id DESC,
     oci.cli_order_item_id DESC) AS NURSE_RN
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order oc
ON ie.encounter_id = oc.encounter_id
AND ie.hospital_soid = oc.hospital_soid
AND oc.is_del = 0
INNER JOIN ods_win60.inp_cli_order_item oci
ON oc.cli_order_id = oci.cli_order_id
AND oc.hospital_soid = oci.hospital_soid
AND oci.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
AND oc.prescribed_at IS NOT NULL
AND oc.prescribed_at <= COALESCE(ie.discharged_from_hospital_at,
     Clock_Timestamp())
AND COALESCE(oci.order_item_content,
     '') LIKE '%级护理%'
),
TMP_INP_QCTAG_ENCOUNTER_06_NURSE AS (
SELECT
nr.ENCOUNTER_ID AS ENCOUNTER_ID,
nr.NURSING_GRADE_CODE AS NURSING_GRADE_CODE,
nr.NURSING_GRADE_NO AS NURSING_GRADE_NO,
nr.NURSING_GRADE_NAME AS NURSING_GRADE_NAME,
CASE
WHEN COALESCE(nr.NURSING_CONTENT,
     '') LIKE '%特级%'
OR COALESCE(nr.NURSING_CONTENT,
     '') LIKE '%一级%'
THEN '98175' 
ELSE '98176'
END AS DISCH_NUR_LV1_SPEC_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_05_NURSE_RN nr
WHERE
nr.NURSE_RN = 1
),
TMP_INP_QCTAG_ENCOUNTER_07_COST AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
COALESCE(SUM(COALESCE(ib.aggregate_amount,
     0)),
     0) AS TOTAL_COST,
CASE
WHEN COALESCE(SUM(COALESCE(ib.aggregate_amount,
     0)),
     0) > 200000
THEN '98175' 
ELSE '98176'
END AS HIGH_ABN_COST_PAT_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.inpatient_bill ib
ON m.ENCOUNTER_ID_NUM = ib.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ib.hospital_soid
AND ib.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_08_SURG_SEQ AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
sur.inp_emr_mahp_surgery_id AS SURGERY_ID,
sur.surgery_date AS SURGERY_AT,
sur.surgery_name AS SURGERY_NAME,
LAG(sur.surgery_date) OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY sur.surgery_date NULLS LAST,
     sur.seq_no NULLS LAST,
     sur.inp_emr_mahp_surgery_id) AS PREV_SURGERY_AT,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY sur.surgery_date NULLS LAST,
     sur.seq_no NULLS LAST,
     sur.inp_emr_mahp_surgery_id) AS SURG_SEQ
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery sur
ON ie.encounter_id = sur.encounter_id
AND ie.hospital_soid = sur.hospital_soid
AND sur.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
),
TMP_INP_QCTAG_ENCOUNTER_09_SURG AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE 
WHEN COUNT(ss.SURGERY_ID) > 0 
THEN '98175' 
ELSE '98176' 
END AS SURGERY_FLAG,
MIN(ss.SURGERY_AT) AS FIRST_SURGERY_AT,
MAX(ss.SURGERY_AT) AS LAST_SURGERY_AT,
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '31 days'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP_FLAG,
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP48H_FLAG,
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '31 days'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP31D_FLAG,
CASE
WHEN MAX(
CASE
WHEN COALESCE(ss.SURGERY_NAME,
     '') LIKE '%气管插管%'
OR COALESCE(ss.SURGERY_NAME,
     '') LIKE '%气管切开%'
OR COALESCE(ss.SURGERY_NAME,
     '') LIKE '%人工气道%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS AIRT_SURG_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_08_SURG_SEQ ss
ON m.ENCOUNTER_ID = ss.ENCOUNTER_ID
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_10_SURG_LVL AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN mdco.operation_grade_code = 136618
OR COALESCE(mdco.operation_grade_name,
     '') LIKE '%三级%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS OPER_L3_FLAG,
CASE
WHEN MAX(
CASE
WHEN mdco.operation_grade_code = 136619
OR COALESCE(mdco.operation_grade_name,
     '') LIKE '%四级%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS OPER_L4_FLAG,
CASE
WHEN MAX(
CASE
WHEN COALESCE(mdco.intra_blood_flag,
     0) = 98175
OR COALESCE(mdco.intra_blood_transfusion_name,
     '') <> ''
OR (
CASE 
WHEN COALESCE(mdco.intra_blood_transfusion_vol,
     '') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(mdco.intra_blood_transfusion_vol AS NUMERIC) 
ELSE 0 
END) > 0
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS INTRAOP_TRANS_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.mahp_dmts_clinical_operation mdco
ON mdm.mahp_dmts_id = mdco.mahp_dmts_id
AND mdco.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_11_DX_COMPL AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN mdic.mahp_dmts_icd_diagnosis_id IS NOT NULL
AND COALESCE(mdic.admission_condition_name,
     '') = '无'
AND (mdic.diagnosis_no LIKE 'T8%'
OR mdic.diagnosis_no LIKE 'I26%'
OR mdic.diagnosis_no LIKE 'J95%'
OR mdic.diagnosis_no LIKE 'K91%'
OR mdic.diagnosis_no LIKE 'N99%'
OR mdic.diagnosis_no LIKE 'G97%'
OR mdic.diagnosis_no LIKE 'M96%'
OR mdic.diagnosis_no LIKE 'I80%'
OR COALESCE(mdic.diagnosis_name,
     '') LIKE '%术后%'
OR COALESCE(mdic.diagnosis_name,
     '') LIKE '%并发症%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS COMPL_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.mahp_dmts_icd_diagnosis mdic
ON mdm.mahp_dmts_id = mdic.mahp_dmts_id
AND mdic.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_12_MAHP AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN mahp.death_at IS NOT NULL
OR COALESCE(mahp.discharge_name,
     '') LIKE '%死亡%'
OR COALESCE(mahpdg.discharge_condition_name,
     '') LIKE '%死亡%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS DEATH_FLAG,
MAX(COALESCE(mahp.death_at,
     mahp.discharged_time,
     mahp.out_hosp_dtime)) AS DEATH_AT,
MAX(mahp.actual_inpat_days) AS ACTUAL_INPAT_DAYS
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.inp_emr_mahp mahp
ON m.ENCOUNTER_ID_NUM = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
AND mahp.is_del = 0
LEFT JOIN ods_win60.inp_emr_mahp_diag mahpdg
ON mahp.inp_emr_mahp_id = mahpdg.inp_emr_mahp_id
AND mahpdg.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_13_MAHP_EX AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN COALESCE(SUM(COALESCE(exi.bld_tran_vol_rbc,
     0)
+ COALESCE(exi.bld_tran_vol_plas,
     0)
+ COALESCE(exi.bld_tran_vol_plat,
     0)
+ COALESCE(exi.whole_blood_trans_vol,
     0)
+ COALESCE(exi.else_blood_trans_vol,
     0)
+ COALESCE(exi.auto_blood_trans_vol,
     0)),
     0) > 0
THEN '98175' 
ELSE '98176'
END AS TRANS_EX_FLAG,
CASE
WHEN COALESCE(SUM(COALESCE(exi.auto_blood_trans_vol,
     0)),
     0) > 0
THEN '98175' 
ELSE '98176'
END AS AUTOTRANS_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.inp_emr_ex_info exi
ON m.ENCOUNTER_ID_NUM = exi.encounter_id
AND m.SOURCE_HOSPITAL_SOID = exi.hospital_soid
AND exi.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_13A_MAHP_EX_RN AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
exi.emergency_count AS EMERGENCY_COUNT,
exi.emergency_success_count AS EMERGENCY_SUCCESS_COUNT,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY exi.filled_in_at DESC NULLS LAST,
     exi.modified_at DESC NULLS LAST,
     exi.inp_emr_ex_info_id DESC) AS EX_RN
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_ex_info exi
ON ie.encounter_id = exi.encounter_id
AND ie.hospital_soid = exi.hospital_soid
AND exi.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
),
TMP_INP_QCTAG_ENCOUNTER_13B_MAHP_EX_LAST AS (
SELECT
rn.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(COALESCE(rn.EMERGENCY_COUNT,
     0) AS SMALLINT) AS EMERG_TOTAL_CNT,
CAST(COALESCE(rn.EMERGENCY_SUCCESS_COUNT,
     0) AS SMALLINT) AS EMERG_SUCC_CNT
FROM TMP_INP_QCTAG_ENCOUNTER_13A_MAHP_EX_RN rn
WHERE
rn.EX_RN = 1
),
TMP_INP_QCTAG_ENCOUNTER_14_EMR_SUP AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN (COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%查房%')
AND (COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%上级%'
OR COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%主任%'
OR COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%主治%')
AND es.emr_set_submit_at IS NOT NULL
AND es.first_emr_set_submit_at IS NOT NULL
AND es.first_emr_set_submit_at <= b.ORD_ADMIT_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS SUP_DOC_ROUND_STD_FLAG,
CASE
WHEN MAX(
CASE
WHEN COALESCE(ie.medical_record_sealed_flag,
     0) = 1
OR COALESCE(es.sealed_status,
     0) <> 0
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS MED_DISPUTE_FLAG,
MIN(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%死亡%'
AND COALESCE(es.inp_emr_set_title,
     '') LIKE '%讨论%'
AND COALESCE(es.first_emr_set_submit_at,
     es.emr_set_submit_at) IS NOT NULL
THEN COALESCE(es.first_emr_set_submit_at,
     es.emr_set_submit_at)
END) AS DISC_AT
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN TMP_INP_QCTAG_ENCOUNTER_01_BASE b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
b.ORD_ADMIT_AT
),
TMP_INP_QCTAG_ENCOUNTER_15_DISC_WD AS (
SELECT
es.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE) AS NUMERIC) AS N_DAYS,
CAST((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE)) / 7 AS NUMERIC) AS Q_WEEKS,
CAST((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE))
- 7 * ((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE)) / 7) AS NUMERIC) AS R_DAYS,
CAST(EXTRACT(ISODOW 
FROM CAST(mh.DEATH_AT AS DATE)) AS NUMERIC) AS S_DOW
FROM TMP_INP_QCTAG_ENCOUNTER_14_EMR_SUP es
INNER JOIN TMP_INP_QCTAG_ENCOUNTER_12_MAHP mh
ON es.ENCOUNTER_ID = mh.ENCOUNTER_ID
WHERE
es.DISC_AT IS NOT NULL
AND mh.DEATH_AT IS NOT NULL
AND CAST(es.DISC_AT AS DATE) >= CAST(mh.DEATH_AT AS DATE)
),
TMP_INP_QCTAG_ENCOUNTER_16_EMR_TXT AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%死亡%'
AND COALESCE(es.inp_emr_set_title,
     '') LIKE '%讨论%'
AND (COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务科%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务处%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务部%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医疗管理部门%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS MED_ORG_DEATH_DISC_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
INNER JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id
AND es.hospital_soid = ec.hospital_soid
AND ec.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_17_UNPLAN_OP AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%术前讨论%'
AND COALESCE(de.inp_emr_data_element_value,
     '') LIKE '%非计划%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_OP_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
INNER JOIN ods_win60.inp_emr_section_data_element de
ON es.inp_emr_set_id = de.inp_emr_set_id
AND es.hospital_soid = de.hospital_soid
AND de.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_18_MRAS AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE 
WHEN mde.mras_business_diffi_emr_id IS NOT NULL 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS DIFF_CASE_DISC_FLAG,
CASE
WHEN MAX(
CASE
WHEN mde.mras_business_diffi_emr_id IS NOT NULL
AND mde.emr_set_submit_at IS NOT NULL
AND mde.actual_finish_at IS NOT NULL
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS DISC_CONC_REC_FLAG,
CASE
WHEN MAX(
CASE 
WHEN COALESCE(mbd.chief_physician_chaired,
     0) = 1 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS DIR_HOST_DEATH_DISC_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.mras_business_diffi_emr mde
ON m.ENCOUNTER_ID_NUM = mde.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mde.hospital_soid
AND mde.is_del = 0
LEFT JOIN ods_win60.mras_business_death mbd
ON m.ENCOUNTER_ID_NUM = mbd.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mbd.hospital_soid
AND mbd.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_19_NEWBORN AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
COUNT(nb.mat_dlv_newborn_id) AS NEWBORN_COUNT
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID_NUM = nb.mother_encounter_id
AND m.SOURCE_HOSPITAL_SOID = nb.hospital_soid
AND nb.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_20_READMIT AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(prev.discharged_from_hospital_at) IS NOT NULL
AND MAX(prev.discharged_from_hospital_at) >= MAX(cur.admitted_at) - INTERVAL '31 days'
THEN '98175' 
ELSE '98176'
END AS UNPLAN_READMIT_FLAG,
CASE
WHEN MAX(prev.discharged_from_hospital_at) IS NOT NULL
AND MAX(prev.discharged_from_hospital_at) >= MAX(cur.admitted_at) - INTERVAL '31 days'
THEN '98175' 
ELSE '98176'
END AS UNPLAN_READMIT31D_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter cur
ON m.ENCOUNTER_ID_NUM = cur.encounter_id
AND m.SOURCE_HOSPITAL_SOID = cur.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter prev
ON prev.person_id = cur.person_id
AND prev.hospital_soid = cur.hospital_soid
AND prev.encounter_id <> cur.encounter_id
AND prev.is_del = 0
AND prev.discharged_from_hospital_at IS NOT NULL
AND prev.discharged_from_hospital_at < cur.admitted_at
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_21_HQMS AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE 
WHEN mur.maupld_prov_id = 309165925800615937 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HQMS_UPLOAD_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.maupld_result mur
ON mdm.mahp_dmts_id = mur.mahp_dmts_id
AND mur.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_99_FINAL AS (
SELECT
b.ENCOUNTER_ID AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
b.GENDER_NO AS GENDER_NO,
b.GENDER_NAME AS GENDER_NAME,
b.DEPT_ID AS DEPT_ID,
b.DEPT_NO AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.ADMIT_AT AS ADMIT_AT,
b.ADM_DEPT_ID AS ADM_DEPT_ID,
b.ADM_DEPT_NO AS ADM_DEPT_NO,
b.ADM_DEPT_NAME AS ADM_DEPT_NAME,
b.ADM_WARD_ID AS ADM_WARD_ID,
b.ADM_WARD_NO AS ADM_WARD_NO,
b.ADM_WARD_NAME AS ADM_WARD_NAME,
b.DISCHARGE_AT AS DISCHARGE_AT,
b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
b.DISCH_WARD_ID AS DISCH_WARD_ID,
b.DISCH_WARD_NO AS DISCH_WARD_NO,
b.DISCH_WARD_NAME AS DISCH_WARD_NAME,
COALESCE(b.EICU_DISCH_FLAG,
     '98176') AS EICU_DISCH_FLAG,
od.FIRST_EXAM_THER_AT AS FIRST_EXAM_THER_AT,
tr.FIRST_TRANS_AT AS FIRST_TRANS_AT,
mh.DEATH_AT AS DEATH_AT,
b.MAHP_UPLOAD_AT AS MAHP_UPLOAD_AT,
b.HQMS_FEED_AT AS HQMS_FEED_AT,
COALESCE(cst.TOTAL_COST,
     0) AS TOTAL_COST,
nu.NURSING_GRADE_CODE AS NURSING_GRADE_CODE,
nu.NURSING_GRADE_NO AS NURSING_GRADE_NO,
nu.NURSING_GRADE_NAME AS NURSING_GRADE_NAME,
b.CASE_NO AS CASE_NO,
COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') AS HQMS_UPLOAD_FLAG,
CASE
WHEN COALESCE(sl.OPER_L3_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_L3_COMPL_FLAG,
COALESCE(sl.OPER_L3_FLAG,
     '98176') AS OPER_L3_FLAG,
CASE
WHEN COALESCE(sl.OPER_L4_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_L4_COMPL_FLAG,
COALESCE(sl.OPER_L4_FLAG,
     '98176') AS OPER_L4_FLAG,
COALESCE(tr.INP_48H_TRANS_FLAG,
     '98176') AS INP_48H_TRANS_FLAG,
COALESCE(tr.ICU_FLAG,
     '98176') AS ICU_FLAG,
COALESCE(tr.ICU_TRANS_FLAG,
     '98176') AS ICU_TRANS_FLAG,
COALESCE(od.INP_8H_ORD_FLAG,
     '98176') AS INP_8H_ORD_FLAG,
COALESCE(es.SUP_DOC_ROUND_STD_FLAG,
     '98176') AS SUP_DOC_ROUND_STD_FLAG,
COALESCE(sg.SURGERY_FLAG,
     '98176') AS SURGERY_FLAG,
COALESCE(uo.UNPLAN_OP_FLAG,
     '98176') AS UNPLAN_OP_FLAG,
COALESCE(sg.UNPLAN_REOP_FLAG,
     '98176') AS UNPLAN_REOP_FLAG,
COALESCE(sg.UNPLAN_REOP48H_FLAG,
     '98176') AS UNPLAN_REOP48H_FLAG,
COALESCE(sg.UNPLAN_REOP31D_FLAG,
     '98176') AS UNPLAN_REOP31D_FLAG,
COALESCE(rd.UNPLAN_READMIT_FLAG,
     '98176') AS UNPLAN_READMIT_FLAG,
COALESCE(rd.UNPLAN_READMIT31D_FLAG,
     '98176') AS UNPLAN_READMIT31D_FLAG,
COALESCE(nu.DISCH_NUR_LV1_SPEC_FLAG,
     '98176') AS DISCH_NUR_LV1_SPEC_FLAG,
COALESCE(mr.DIFF_CASE_DISC_FLAG,
     '98176') AS DIFF_CASE_DISC_FLAG,
COALESCE(mr.DISC_CONC_REC_FLAG,
     '98176') AS DISC_CONC_REC_FLAG,
COALESCE(cst.HIGH_ABN_COST_PAT_FLAG,
     '98176') AS HIGH_ABN_COST_PAT_FLAG,
CASE
WHEN wd.N_DAYS IS NOT NULL
AND (5 * wd.Q_WEEKS
+ 
CASE
WHEN wd.R_DAYS <= 7 - wd.S_DOW
THEN GREATEST(0,
     LEAST(wd.R_DAYS,
     5 - wd.S_DOW))
ELSE GREATEST(0,
     5 - wd.S_DOW) + LEAST(wd.R_DAYS - (7 - wd.S_DOW),
     5)
END) <= 5
THEN '98175' 
ELSE '98176'
END AS DEATH_CASE_5D_DISC_FLAG,
COALESCE(et.MED_ORG_DEATH_DISC_FLAG,
     '98176') AS MED_ORG_DEATH_DISC_FLAG,
COALESCE(es.MED_DISPUTE_FLAG,
     '98176') AS MED_DISPUTE_FLAG,
COALESCE(mr.DIR_HOST_DEATH_DISC_FLAG,
     '98176') AS DIR_HOST_DEATH_DISC_FLAG,
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS HQMS_DEATH_UPLOAD_FLAG,
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS DEATH_UPLOAD_FLAG,
CASE
WHEN COALESCE(sg.SURGERY_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_CMPL_FLAG,
CASE
WHEN COALESCE(sl.INTRAOP_TRANS_FLAG,
     '98176') = '98175'
OR COALESCE(ex.TRANS_EX_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS TRANS_FLAG,
COALESCE(sl.INTRAOP_TRANS_FLAG,
     '98176') AS INTRAOP_TRANS_FLAG,
COALESCE(ex.AUTOTRANS_FLAG,
     '98176') AS AUTOTRANS_FLAG,
COALESCE(sg.AIRT_SURG_FLAG,
     '98176') AS AIRT_SURG_FLAG,
b.IRREV_DISCH_FLAG AS IRREV_DISCH_FLAG,
COALESCE(mh.DEATH_FLAG,
     '98176') AS DEATH_FLAG,
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND sg.FIRST_SURGERY_AT IS NOT NULL
AND sg.LAST_SURGERY_AT IS NOT NULL
AND mh.DEATH_AT IS NOT NULL
AND mh.DEATH_AT >= sg.FIRST_SURGERY_AT - INTERVAL '1 day'
AND mh.DEATH_AT <= sg.LAST_SURGERY_AT + INTERVAL '30 days'
THEN '98175' 
ELSE '98176'
END AS PERIOP_DEATH_FLAG,
COALESCE(nb.NEWBORN_COUNT,
     0) AS NEWBORN_COUNT,
CASE
WHEN b.ADMIT_AT IS NOT NULL 
AND b.DISCHARGE_AT IS NOT NULL
THEN CAST(EXTRACT(EPOCH 
FROM (b.DISCHARGE_AT - b.ADMIT_AT)) / 86400.0 AS NUMERIC(9,
    2))
ELSE 0
END AS INP_DAY_COUNT,
COALESCE(
mh.ACTUAL_INPAT_DAYS,
CASE
WHEN b.ADMIT_AT IS NOT NULL 
AND b.DISCHARGE_AT IS NOT NULL
THEN CAST(EXTRACT(EPOCH 
FROM (b.DISCHARGE_AT - b.ADMIT_AT)) / 86400.0 AS NUMERIC(9,
    2))
ELSE 0
END
) AS ACTUAL_INPAT_DAYS,
COALESCE(exl.EMERG_TOTAL_CNT,
     0) AS EMERG_TOTAL_CNT,
COALESCE(exl.EMERG_SUCC_CNT,
     0) AS EMERG_SUCC_CNT,
COALESCE(b.PED_DEPT_FLAG,
     '98176') AS PED_DEPT_FLAG,
b.CURRENT_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
b.CREATED_AT AS CREATED_AT,
b.MODIFIED_AT AS MODIFIED_AT,
b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
b.IS_SYNC AS IS_SYNC,
b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM TMP_INP_QCTAG_ENCOUNTER_01_BASE b
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_03_TRANSFER tr
ON b.ENCOUNTER_ID = tr.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_04_ORDER od
ON b.ENCOUNTER_ID = od.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_06_NURSE nu
ON b.ENCOUNTER_ID = nu.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_07_COST cst
ON b.ENCOUNTER_ID = cst.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_09_SURG sg
ON b.ENCOUNTER_ID = sg.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_10_SURG_LVL sl
ON b.ENCOUNTER_ID = sl.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_11_DX_COMPL dc
ON b.ENCOUNTER_ID = dc.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_12_MAHP mh
ON b.ENCOUNTER_ID = mh.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_13_MAHP_EX ex
ON b.ENCOUNTER_ID = ex.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_13B_MAHP_EX_LAST exl
ON b.ENCOUNTER_ID = exl.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_14_EMR_SUP es
ON b.ENCOUNTER_ID = es.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_15_DISC_WD wd
ON b.ENCOUNTER_ID = wd.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_16_EMR_TXT et
ON b.ENCOUNTER_ID = et.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_17_UNPLAN_OP uo
ON b.ENCOUNTER_ID = uo.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_18_MRAS mr
ON b.ENCOUNTER_ID = mr.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_19_NEWBORN nb
ON b.ENCOUNTER_ID = nb.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_20_READMIT rd
ON b.ENCOUNTER_ID = rd.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_21_HQMS hq
ON b.ENCOUNTER_ID = hq.ENCOUNTER_ID
)
SELECT CASE WHEN COALESCE(MAX(COALESCE(VTE_PREVENT_FLAG, 0)), 0) = 1 THEN 1 ELSE 0 END ODS_VALUE
FROM TMP_INP_QCTAG_ENCOUNTER_99_FINAL TMP_INP_QCTAG_ENCOUNTER_99_FINAL
  WHERE COALESCE(CAST(COALESCE(TMP_INP_QCTAG_ENCOUNTER_99_FINAL.IS_DEL, 0) AS NUMERIC(4,0)), 0) = 0
  AND TMP_INP_QCTAG_ENCOUNTER_99_FINAL.DISCHARGE_AT BETWEEN @kssj AND @jssj
  AND TMP_INP_QCTAG_ENCOUNTER_99_FINAL.ENCOUNTER_ID IS NOT NULL;
```

## HSI03034675_1 VTE风险评估为高危和/或中危出院患者人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034675_1 (VTE风险评估为高危和/或中危出院患者人次)
-- 表名：ads_inp_discharge_qc_d
-- 生成方式：使用 sql_middle 原始口径

select sum(vte_highrisk_pat_cnt) molecule_value from ads_inp_discharge_qc_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034675_1 (VTE风险评估为高危和/或中危出院患者人次)
-- 表名：DWS_INP_RECORD_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(COALESCE(DWS_METRIC_ROW.DWS_METRIC_VALUE, 0)) DWS_VALUE
FROM (
SELECT CASE WHEN COALESCE(MAX(COALESCE(VTE_HIGHRISK_FLAG, 0)), 0) = 1 THEN 1 ELSE 0 END DWS_METRIC_VALUE
FROM ODR60.DWS_INP_RECORD_D DWS_INP_RECORD_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_RECORD_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND COALESCE(DWS_INP_ENCOUNTER_D.IS_DEL, 0) = 0
LEFT JOIN (
    SELECT
        HOSP_SCOPE_SOID,
        SYS_SOID,
        ENCOUNTER_ID,
        MAX(COALESCE(VTE_ASSESS_FLAG, 0)) AS VTE_ASSESS_FLAG,
        MAX(COALESCE(VTE_PREVENT_FLAG, 0)) AS VTE_PREVENT_FLAG,
        MAX(COALESCE(VTE_HIGHRISK_FLAG, 0)) AS VTE_HIGHRISK_FLAG
    FROM ODR60.DWS_INP_VTE_D DWS_INP_VTE_D
    WHERE COALESCE(IS_DEL, 0) = 0
    GROUP BY HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID
) VTE_DEDUP
  ON CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(VTE_DEDUP.HOSP_SCOPE_SOID AS varchar)
 AND CAST(DWS_INP_RECORD_D.SYS_SOID AS varchar) = CAST(VTE_DEDUP.SYS_SOID AS varchar)
 AND DWS_INP_RECORD_D.ENCOUNTER_ID = VTE_DEDUP.ENCOUNTER_ID
WHERE COALESCE(DWS_INP_RECORD_D.IS_DEL, 0) = 0
  AND DWS_INP_RECORD_D.DISCHARGE_TIME BETWEEN @kssj AND @jssj
GROUP BY
    DWS_INP_RECORD_D.HOSPITAL_KEY,
    WNBI_DATE(DWS_INP_RECORD_D.DISCHARGE_TIME),
    DWS_INP_ENCOUNTER_D.CURRENT_DEPT_KEY,
    DWS_INP_RECORD_D.HOSP_SCOPE_SOID,
    DWS_INP_RECORD_D.SYS_SOID,
    COALESCE(DWS_INP_ENCOUNTER_D.ENCOUNTER_TYPE_KEY, DWS_INP_RECORD_D.ENCOUNTER_TYPE_KEY),
    DWS_INP_ENCOUNTER_D.GENDER_KEY,
    DWS_INP_ENCOUNTER_D.ADDR_PROVINCE_KEY,
    DWS_INP_ENCOUNTER_D.ADDR_CITY_KEY,
    DWS_INP_ENCOUNTER_D.ADDR_COUNTY_KEY,
    DWS_INP_ENCOUNTER_D.CURRENT_MEDICAL_GROUP_KEY,
    DWS_INP_ENCOUNTER_D.CURRENT_ATTEND_DOCTOR_KEY,
    DWS_INP_ENCOUNTER_D.CURRENT_WARD_KEY,
    DWS_INP_ENCOUNTER_D.DISCHARGE_OUTCOME_KEY,
    DWS_INP_ENCOUNTER_D.DISCHARGE_DIAG_KEY,
    DWS_INP_ENCOUNTER_D.MEDINSUR_CATEGORY_KEY,
    DWS_INP_RECORD_D.NURSING_LEVEL_KEY) DWS_METRIC_ROW;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034675_1 (VTE风险评估为高危和/或中危出院患者人次)
-- 数据来源：从 DWS 表 DWS_INP_RECORD_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(COALESCE(HDW_METRIC_ROW.HDW_METRIC_VALUE, 0)) HDW_VALUE
FROM (
SELECT CASE WHEN COALESCE(MAX(COALESCE(VTE_HIGHRISK_FLAG, 0)), 0) = 1 THEN 1 ELSE 0 END HDW_METRIC_VALUE
FROM (
SELECT
    INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    INP_QCTAG_ENCOUNTER.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(INP_QCTAG_ENCOUNTER.IS_DEL, 0) AS NUMERIC(4,0)) AS IS_DEL,
    INP_QCTAG_ENCOUNTER.DISCHARGE_AT AS DISCHARGE_TIME
FROM (
SELECT
    INP_QCTAG_ENCOUNTER.ENCOUNTER_ID, INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID, INP_QCTAG_ENCOUNTER.SYS_SOID, INP_QCTAG_ENCOUNTER.HOSPITAL_SOID
FROM INP_QCTAG_ENCOUNTER INP_QCTAG_ENCOUNTER
WHERE INP_QCTAG_ENCOUNTER.ENCOUNTER_ID IS NOT NULL GROUP BY INP_QCTAG_ENCOUNTER.ENCOUNTER_ID, INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID, INP_QCTAG_ENCOUNTER.SYS_SOID, INP_QCTAG_ENCOUNTER.HOSPITAL_SOID
) TMP
INNER JOIN INP_QCTAG_ENCOUNTER INP_QCTAG_ENCOUNTER
    ON TMP.ENCOUNTER_ID = INP_QCTAG_ENCOUNTER.ENCOUNTER_ID
    AND CAST(TMP.HOSP_SCOPE_SOID AS varchar) = CAST(INP_QCTAG_ENCOUNTER.HOSP_SCOPE_SOID AS varchar)
    AND CAST(TMP.SYS_SOID AS varchar) = CAST(INP_QCTAG_ENCOUNTER.SYS_SOID AS varchar)
) SRC
  WHERE COALESCE(SRC.IS_DEL, 0) = 0
  AND SRC.DISCHARGE_TIME BETWEEN @kssj AND @jssj
GROUP BY CAST(SRC.DISCHARGE_TIME AS date), SRC.HOSP_SCOPE_SOID, SRC.SYS_SOID
) HDW_METRIC_ROW
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034675_1 (VTE风险评估为高危和/或中危出院患者人次)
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
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
encounter_type_vs.value_no AS ENCOUNTER_TYPE_NO,
encounter_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(ir.person_id,
     ie.person_id) AS VARCHAR) AS PERSON_ID,
COALESCE(ir.full_name,
     ie.full_name) AS FULL_NAME,
CAST(COALESCE(ir.birth_date,
     ie.birth_date) AS DATE) AS BIRTH_DATE,
CAST(COALESCE(ir.gender_code,
     ie.gender_code) AS VARCHAR) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
ie.current_dept_no AS DEPT_NO,
ie.current_dept_name AS DEPT_NAME,
CAST(ie.adm_dept_id AS VARCHAR) AS ADM_DEPT_ID,
adm_dept_org.org_no AS ADM_DEPT_NO,
adm_dept_org.org_name AS ADM_DEPT_NAME,
CAST(ie.adm_ward_id AS VARCHAR) AS ADM_WARD_ID,
adm_ward_org.org_no AS ADM_WARD_NO,
adm_ward_org.org_name AS ADM_WARD_NAME,
CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
ie.current_dept_no AS DISCH_DEPT_NO,
ie.current_dept_name AS DISCH_DEPT_NAME,
CAST(ie.current_ward_id AS VARCHAR) AS DISCH_WARD_ID,
ie.current_ward_no AS DISCH_WARD_NO,
ie.current_ward_name AS DISCH_WARD_NAME,
CASE
WHEN COALESCE(adm_dept_org.org_name,
     '') LIKE '%急诊ICU%'
OR COALESCE(adm_dept_org.org_name,
     '') LIKE '%EICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%急诊ICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%EICU%'
THEN '98175' 
ELSE '98176'
END AS EICU_DISCH_FLAG,
CASE
WHEN COALESCE(adm_dept_org.org_name,
     '') LIKE '%儿科%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%儿科%'
THEN '98175' 
ELSE '98176'
END AS PED_DEPT_FLAG,
ie.first_admitted_to_ward_at AS ADMIT_AT,
COALESCE(ie.admitted_at,
     ie.inpat_registered_at) AS ORD_ADMIT_AT,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
ie.identity_review_at AS MAHP_UPLOAD_AT,
ie.medical_record_archived_at AS HQMS_FEED_AT,
COALESCE(ir.case_no,
     ie.case_no,
     ie.imrn) AS CASE_NO,
CASE
WHEN COALESCE(discharge_vs.value_desc,
     '') LIKE '%死亡%'
OR COALESCE(discharge_vs.value_desc,
     '') LIKE '%非医嘱%'
OR COALESCE(discharge_vs.value_desc,
     '') LIKE '%自动出院%'
THEN '98175' 
ELSE '98176'
END AS IRREV_DISCH_FLAG,
status_vs.value_desc AS CURRENT_STATUS,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(ie.lake_del_flag,
     ie.is_del,
     0) AS SMALLINT) AS IS_DEL,
ie.created_at AS CREATED_AT,
ie.modified_at AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
Clock_Timestamp() AS LOCAL_CREATED_AT,
Clock_Timestamp() AS LOCAL_MODIFIED_AT,
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
CAST(Clock_Timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
AND ir.is_del = 0
LEFT JOIN ods_win60.organization adm_dept_org
ON ie.adm_dept_id = adm_dept_org.org_id
LEFT JOIN ods_win60.organization adm_ward_org
ON ie.adm_ward_id = adm_ward_org.org_id
LEFT JOIN public.value_set encounter_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set discharge_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = discharge_vs.value_id
LEFT JOIN public.value_set status_vs
ON CAST(ie.inpatient_status AS VARCHAR) = status_vs.value_id
WHERE
COALESCE(ie.is_del,
     0) = 0
),
TMP_INP_QCTAG_ENCOUNTER_02_ARRIVE AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
COALESCE(
MIN(
CASE 
WHEN ia.inpat_admitted_oper_type_code = 3 
AND ia.operated_at IS NOT NULL 
THEN ia.operated_at 
END),
MIN(ie.first_admitted_to_ward_at)
) AS ARRIVE_AT
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpat_admitted ia
ON ie.encounter_id = ia.encounter_id
AND ie.hospital_soid = ia.hospital_soid
AND ia.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_03_TRANSFER AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MIN(
CASE 
WHEN tr.inpat_transfer_at IS NOT NULL 
AND COALESCE(tr.destination_rejected_by,
     0) = 0 
THEN tr.inpat_transfer_at 
END) AS FIRST_TRANS_AT,
CASE
WHEN MAX(
CASE
WHEN tr.inpat_transfer_at IS NOT NULL
AND COALESCE(tr.destination_rejected_by,
     0) = 0
AND COALESCE(tr.origin_dept_id,
     -1) <> COALESCE(tr.destination_dept_id,
     -2)
AND COALESCE(tr_org_from.org_name,
     '') NOT LIKE '%ICU%'
AND COALESCE(tr_org_from.org_name,
     '') NOT LIKE '%重症%'
AND COALESCE(tr_org_to.org_name,
     '') NOT LIKE '%ICU%'
AND COALESCE(tr_org_to.org_name,
     '') NOT LIKE '%重症%'
AND ar.ARRIVE_AT IS NOT NULL
AND tr.inpat_transfer_at >= ar.ARRIVE_AT
AND tr.inpat_transfer_at <= ar.ARRIVE_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS INP_48H_TRANS_FLAG,
CASE
WHEN MAX(
CASE
WHEN tr.inpat_transfer_at IS NOT NULL
AND COALESCE(tr.destination_rejected_by,
     0) = 0
AND (COALESCE(tr_org_to.org_name,
     '') LIKE '%ICU%' 
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%重症%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS ICU_TRANS_FLAG,
CASE
WHEN MAX(
CASE
WHEN (tr.inpat_transfer_at IS NOT NULL
AND (COALESCE(tr_org_from.org_name,
     '') LIKE '%ICU%'
OR COALESCE(tr_org_from.org_name,
     '') LIKE '%重症%'
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%ICU%'
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%重症%'))
OR COALESCE(ie.current_dept_name,
     '') LIKE '%ICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%重症%'
OR COALESCE(ie.current_ward_name,
     '') LIKE '%ICU%'
OR COALESCE(ie.current_ward_name,
     '') LIKE '%重症%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS ICU_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpat_transfer tr
ON ie.encounter_id = tr.encounter_id
AND ie.hospital_soid = tr.hospital_soid
AND tr.is_del = 0
LEFT JOIN ods_win60.organization tr_org_from
ON tr.origin_dept_id = tr_org_from.org_id
LEFT JOIN ods_win60.organization tr_org_to
ON tr.destination_dept_id = tr_org_to.org_id
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_02_ARRIVE ar
ON m.ENCOUNTER_ID = ar.ENCOUNTER_ID
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_04_ORDER AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MIN(
CASE 
WHEN oci.cs_type_code IN (98078,
     98098) 
AND oc.prescribed_at IS NOT NULL 
THEN oc.prescribed_at 
END) AS FIRST_EXAM_THER_AT,
CASE
WHEN MIN(
CASE 
WHEN oci.cs_type_code IN (98078,
     98098) 
AND oc.prescribed_at IS NOT NULL 
THEN oc.prescribed_at 
END) IS NOT NULL
AND MIN(COALESCE(ie.admitted_at,
     ie.inpat_registered_at)) IS NOT NULL
AND MIN(
CASE
WHEN oci.cs_type_code IN (98078,
     98098)
AND oc.prescribed_at >= COALESCE(ie.admitted_at,
     ie.inpat_registered_at)
THEN oc.prescribed_at
END) <= MIN(COALESCE(ie.admitted_at,
     ie.inpat_registered_at)) + INTERVAL '8 hours'
THEN '98175' 
ELSE '98176'
END AS INP_8H_ORD_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inp_cli_order oc
ON ie.encounter_id = oc.encounter_id
AND ie.hospital_soid = oc.hospital_soid
AND oc.is_del = 0
LEFT JOIN ods_win60.inp_cli_order_item oci
ON oc.cli_order_id = oci.cli_order_id
AND oc.hospital_soid = oci.hospital_soid
AND oci.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_05_NURSE_RN AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(oci.cs_id AS VARCHAR) AS NURSING_GRADE_CODE,
oci.cs_no AS NURSING_GRADE_NO,
SUBSTRING(COALESCE(oci.cs_name,
     oci.order_item_content),
     1,
     64) AS NURSING_GRADE_NAME,
oci.order_item_content AS NURSING_CONTENT,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY oc.prescribed_at DESC,
     oc.cli_order_id DESC,
     oci.cli_order_item_id DESC) AS NURSE_RN
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order oc
ON ie.encounter_id = oc.encounter_id
AND ie.hospital_soid = oc.hospital_soid
AND oc.is_del = 0
INNER JOIN ods_win60.inp_cli_order_item oci
ON oc.cli_order_id = oci.cli_order_id
AND oc.hospital_soid = oci.hospital_soid
AND oci.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
AND oc.prescribed_at IS NOT NULL
AND oc.prescribed_at <= COALESCE(ie.discharged_from_hospital_at,
     Clock_Timestamp())
AND COALESCE(oci.order_item_content,
     '') LIKE '%级护理%'
),
TMP_INP_QCTAG_ENCOUNTER_06_NURSE AS (
SELECT
nr.ENCOUNTER_ID AS ENCOUNTER_ID,
nr.NURSING_GRADE_CODE AS NURSING_GRADE_CODE,
nr.NURSING_GRADE_NO AS NURSING_GRADE_NO,
nr.NURSING_GRADE_NAME AS NURSING_GRADE_NAME,
CASE
WHEN COALESCE(nr.NURSING_CONTENT,
     '') LIKE '%特级%'
OR COALESCE(nr.NURSING_CONTENT,
     '') LIKE '%一级%'
THEN '98175' 
ELSE '98176'
END AS DISCH_NUR_LV1_SPEC_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_05_NURSE_RN nr
WHERE
nr.NURSE_RN = 1
),
TMP_INP_QCTAG_ENCOUNTER_07_COST AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
COALESCE(SUM(COALESCE(ib.aggregate_amount,
     0)),
     0) AS TOTAL_COST,
CASE
WHEN COALESCE(SUM(COALESCE(ib.aggregate_amount,
     0)),
     0) > 200000
THEN '98175' 
ELSE '98176'
END AS HIGH_ABN_COST_PAT_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.inpatient_bill ib
ON m.ENCOUNTER_ID_NUM = ib.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ib.hospital_soid
AND ib.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_08_SURG_SEQ AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
sur.inp_emr_mahp_surgery_id AS SURGERY_ID,
sur.surgery_date AS SURGERY_AT,
sur.surgery_name AS SURGERY_NAME,
LAG(sur.surgery_date) OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY sur.surgery_date NULLS LAST,
     sur.seq_no NULLS LAST,
     sur.inp_emr_mahp_surgery_id) AS PREV_SURGERY_AT,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY sur.surgery_date NULLS LAST,
     sur.seq_no NULLS LAST,
     sur.inp_emr_mahp_surgery_id) AS SURG_SEQ
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery sur
ON ie.encounter_id = sur.encounter_id
AND ie.hospital_soid = sur.hospital_soid
AND sur.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
),
TMP_INP_QCTAG_ENCOUNTER_09_SURG AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE 
WHEN COUNT(ss.SURGERY_ID) > 0 
THEN '98175' 
ELSE '98176' 
END AS SURGERY_FLAG,
MIN(ss.SURGERY_AT) AS FIRST_SURGERY_AT,
MAX(ss.SURGERY_AT) AS LAST_SURGERY_AT,
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '31 days'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP_FLAG,
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP48H_FLAG,
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '31 days'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP31D_FLAG,
CASE
WHEN MAX(
CASE
WHEN COALESCE(ss.SURGERY_NAME,
     '') LIKE '%气管插管%'
OR COALESCE(ss.SURGERY_NAME,
     '') LIKE '%气管切开%'
OR COALESCE(ss.SURGERY_NAME,
     '') LIKE '%人工气道%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS AIRT_SURG_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_08_SURG_SEQ ss
ON m.ENCOUNTER_ID = ss.ENCOUNTER_ID
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_10_SURG_LVL AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN mdco.operation_grade_code = 136618
OR COALESCE(mdco.operation_grade_name,
     '') LIKE '%三级%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS OPER_L3_FLAG,
CASE
WHEN MAX(
CASE
WHEN mdco.operation_grade_code = 136619
OR COALESCE(mdco.operation_grade_name,
     '') LIKE '%四级%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS OPER_L4_FLAG,
CASE
WHEN MAX(
CASE
WHEN COALESCE(mdco.intra_blood_flag,
     0) = 98175
OR COALESCE(mdco.intra_blood_transfusion_name,
     '') <> ''
OR (
CASE 
WHEN COALESCE(mdco.intra_blood_transfusion_vol,
     '') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(mdco.intra_blood_transfusion_vol AS NUMERIC) 
ELSE 0 
END) > 0
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS INTRAOP_TRANS_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.mahp_dmts_clinical_operation mdco
ON mdm.mahp_dmts_id = mdco.mahp_dmts_id
AND mdco.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_11_DX_COMPL AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN mdic.mahp_dmts_icd_diagnosis_id IS NOT NULL
AND COALESCE(mdic.admission_condition_name,
     '') = '无'
AND (mdic.diagnosis_no LIKE 'T8%'
OR mdic.diagnosis_no LIKE 'I26%'
OR mdic.diagnosis_no LIKE 'J95%'
OR mdic.diagnosis_no LIKE 'K91%'
OR mdic.diagnosis_no LIKE 'N99%'
OR mdic.diagnosis_no LIKE 'G97%'
OR mdic.diagnosis_no LIKE 'M96%'
OR mdic.diagnosis_no LIKE 'I80%'
OR COALESCE(mdic.diagnosis_name,
     '') LIKE '%术后%'
OR COALESCE(mdic.diagnosis_name,
     '') LIKE '%并发症%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS COMPL_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.mahp_dmts_icd_diagnosis mdic
ON mdm.mahp_dmts_id = mdic.mahp_dmts_id
AND mdic.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_12_MAHP AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN mahp.death_at IS NOT NULL
OR COALESCE(mahp.discharge_name,
     '') LIKE '%死亡%'
OR COALESCE(mahpdg.discharge_condition_name,
     '') LIKE '%死亡%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS DEATH_FLAG,
MAX(COALESCE(mahp.death_at,
     mahp.discharged_time,
     mahp.out_hosp_dtime)) AS DEATH_AT,
MAX(mahp.actual_inpat_days) AS ACTUAL_INPAT_DAYS
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.inp_emr_mahp mahp
ON m.ENCOUNTER_ID_NUM = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
AND mahp.is_del = 0
LEFT JOIN ods_win60.inp_emr_mahp_diag mahpdg
ON mahp.inp_emr_mahp_id = mahpdg.inp_emr_mahp_id
AND mahpdg.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_13_MAHP_EX AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN COALESCE(SUM(COALESCE(exi.bld_tran_vol_rbc,
     0)
+ COALESCE(exi.bld_tran_vol_plas,
     0)
+ COALESCE(exi.bld_tran_vol_plat,
     0)
+ COALESCE(exi.whole_blood_trans_vol,
     0)
+ COALESCE(exi.else_blood_trans_vol,
     0)
+ COALESCE(exi.auto_blood_trans_vol,
     0)),
     0) > 0
THEN '98175' 
ELSE '98176'
END AS TRANS_EX_FLAG,
CASE
WHEN COALESCE(SUM(COALESCE(exi.auto_blood_trans_vol,
     0)),
     0) > 0
THEN '98175' 
ELSE '98176'
END AS AUTOTRANS_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.inp_emr_ex_info exi
ON m.ENCOUNTER_ID_NUM = exi.encounter_id
AND m.SOURCE_HOSPITAL_SOID = exi.hospital_soid
AND exi.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_13A_MAHP_EX_RN AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
exi.emergency_count AS EMERGENCY_COUNT,
exi.emergency_success_count AS EMERGENCY_SUCCESS_COUNT,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY exi.filled_in_at DESC NULLS LAST,
     exi.modified_at DESC NULLS LAST,
     exi.inp_emr_ex_info_id DESC) AS EX_RN
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_ex_info exi
ON ie.encounter_id = exi.encounter_id
AND ie.hospital_soid = exi.hospital_soid
AND exi.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
),
TMP_INP_QCTAG_ENCOUNTER_13B_MAHP_EX_LAST AS (
SELECT
rn.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(COALESCE(rn.EMERGENCY_COUNT,
     0) AS SMALLINT) AS EMERG_TOTAL_CNT,
CAST(COALESCE(rn.EMERGENCY_SUCCESS_COUNT,
     0) AS SMALLINT) AS EMERG_SUCC_CNT
FROM TMP_INP_QCTAG_ENCOUNTER_13A_MAHP_EX_RN rn
WHERE
rn.EX_RN = 1
),
TMP_INP_QCTAG_ENCOUNTER_14_EMR_SUP AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN (COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%查房%')
AND (COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%上级%'
OR COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%主任%'
OR COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%主治%')
AND es.emr_set_submit_at IS NOT NULL
AND es.first_emr_set_submit_at IS NOT NULL
AND es.first_emr_set_submit_at <= b.ORD_ADMIT_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS SUP_DOC_ROUND_STD_FLAG,
CASE
WHEN MAX(
CASE
WHEN COALESCE(ie.medical_record_sealed_flag,
     0) = 1
OR COALESCE(es.sealed_status,
     0) <> 0
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS MED_DISPUTE_FLAG,
MIN(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%死亡%'
AND COALESCE(es.inp_emr_set_title,
     '') LIKE '%讨论%'
AND COALESCE(es.first_emr_set_submit_at,
     es.emr_set_submit_at) IS NOT NULL
THEN COALESCE(es.first_emr_set_submit_at,
     es.emr_set_submit_at)
END) AS DISC_AT
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN TMP_INP_QCTAG_ENCOUNTER_01_BASE b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
b.ORD_ADMIT_AT
),
TMP_INP_QCTAG_ENCOUNTER_15_DISC_WD AS (
SELECT
es.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE) AS NUMERIC) AS N_DAYS,
CAST((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE)) / 7 AS NUMERIC) AS Q_WEEKS,
CAST((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE))
- 7 * ((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE)) / 7) AS NUMERIC) AS R_DAYS,
CAST(EXTRACT(ISODOW 
FROM CAST(mh.DEATH_AT AS DATE)) AS NUMERIC) AS S_DOW
FROM TMP_INP_QCTAG_ENCOUNTER_14_EMR_SUP es
INNER JOIN TMP_INP_QCTAG_ENCOUNTER_12_MAHP mh
ON es.ENCOUNTER_ID = mh.ENCOUNTER_ID
WHERE
es.DISC_AT IS NOT NULL
AND mh.DEATH_AT IS NOT NULL
AND CAST(es.DISC_AT AS DATE) >= CAST(mh.DEATH_AT AS DATE)
),
TMP_INP_QCTAG_ENCOUNTER_16_EMR_TXT AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%死亡%'
AND COALESCE(es.inp_emr_set_title,
     '') LIKE '%讨论%'
AND (COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务科%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务处%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务部%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医疗管理部门%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS MED_ORG_DEATH_DISC_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
INNER JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id
AND es.hospital_soid = ec.hospital_soid
AND ec.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_17_UNPLAN_OP AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%术前讨论%'
AND COALESCE(de.inp_emr_data_element_value,
     '') LIKE '%非计划%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_OP_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
INNER JOIN ods_win60.inp_emr_section_data_element de
ON es.inp_emr_set_id = de.inp_emr_set_id
AND es.hospital_soid = de.hospital_soid
AND de.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_18_MRAS AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE 
WHEN mde.mras_business_diffi_emr_id IS NOT NULL 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS DIFF_CASE_DISC_FLAG,
CASE
WHEN MAX(
CASE
WHEN mde.mras_business_diffi_emr_id IS NOT NULL
AND mde.emr_set_submit_at IS NOT NULL
AND mde.actual_finish_at IS NOT NULL
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS DISC_CONC_REC_FLAG,
CASE
WHEN MAX(
CASE 
WHEN COALESCE(mbd.chief_physician_chaired,
     0) = 1 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS DIR_HOST_DEATH_DISC_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.mras_business_diffi_emr mde
ON m.ENCOUNTER_ID_NUM = mde.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mde.hospital_soid
AND mde.is_del = 0
LEFT JOIN ods_win60.mras_business_death mbd
ON m.ENCOUNTER_ID_NUM = mbd.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mbd.hospital_soid
AND mbd.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_19_NEWBORN AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
COUNT(nb.mat_dlv_newborn_id) AS NEWBORN_COUNT
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID_NUM = nb.mother_encounter_id
AND m.SOURCE_HOSPITAL_SOID = nb.hospital_soid
AND nb.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_20_READMIT AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(prev.discharged_from_hospital_at) IS NOT NULL
AND MAX(prev.discharged_from_hospital_at) >= MAX(cur.admitted_at) - INTERVAL '31 days'
THEN '98175' 
ELSE '98176'
END AS UNPLAN_READMIT_FLAG,
CASE
WHEN MAX(prev.discharged_from_hospital_at) IS NOT NULL
AND MAX(prev.discharged_from_hospital_at) >= MAX(cur.admitted_at) - INTERVAL '31 days'
THEN '98175' 
ELSE '98176'
END AS UNPLAN_READMIT31D_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter cur
ON m.ENCOUNTER_ID_NUM = cur.encounter_id
AND m.SOURCE_HOSPITAL_SOID = cur.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter prev
ON prev.person_id = cur.person_id
AND prev.hospital_soid = cur.hospital_soid
AND prev.encounter_id <> cur.encounter_id
AND prev.is_del = 0
AND prev.discharged_from_hospital_at IS NOT NULL
AND prev.discharged_from_hospital_at < cur.admitted_at
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_21_HQMS AS (
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE 
WHEN mur.maupld_prov_id = 309165925800615937 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HQMS_UPLOAD_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.maupld_result mur
ON mdm.mahp_dmts_id = mur.mahp_dmts_id
AND mur.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_99_FINAL AS (
SELECT
b.ENCOUNTER_ID AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
b.GENDER_NO AS GENDER_NO,
b.GENDER_NAME AS GENDER_NAME,
b.DEPT_ID AS DEPT_ID,
b.DEPT_NO AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.ADMIT_AT AS ADMIT_AT,
b.ADM_DEPT_ID AS ADM_DEPT_ID,
b.ADM_DEPT_NO AS ADM_DEPT_NO,
b.ADM_DEPT_NAME AS ADM_DEPT_NAME,
b.ADM_WARD_ID AS ADM_WARD_ID,
b.ADM_WARD_NO AS ADM_WARD_NO,
b.ADM_WARD_NAME AS ADM_WARD_NAME,
b.DISCHARGE_AT AS DISCHARGE_AT,
b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
b.DISCH_WARD_ID AS DISCH_WARD_ID,
b.DISCH_WARD_NO AS DISCH_WARD_NO,
b.DISCH_WARD_NAME AS DISCH_WARD_NAME,
COALESCE(b.EICU_DISCH_FLAG,
     '98176') AS EICU_DISCH_FLAG,
od.FIRST_EXAM_THER_AT AS FIRST_EXAM_THER_AT,
tr.FIRST_TRANS_AT AS FIRST_TRANS_AT,
mh.DEATH_AT AS DEATH_AT,
b.MAHP_UPLOAD_AT AS MAHP_UPLOAD_AT,
b.HQMS_FEED_AT AS HQMS_FEED_AT,
COALESCE(cst.TOTAL_COST,
     0) AS TOTAL_COST,
nu.NURSING_GRADE_CODE AS NURSING_GRADE_CODE,
nu.NURSING_GRADE_NO AS NURSING_GRADE_NO,
nu.NURSING_GRADE_NAME AS NURSING_GRADE_NAME,
b.CASE_NO AS CASE_NO,
COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') AS HQMS_UPLOAD_FLAG,
CASE
WHEN COALESCE(sl.OPER_L3_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_L3_COMPL_FLAG,
COALESCE(sl.OPER_L3_FLAG,
     '98176') AS OPER_L3_FLAG,
CASE
WHEN COALESCE(sl.OPER_L4_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_L4_COMPL_FLAG,
COALESCE(sl.OPER_L4_FLAG,
     '98176') AS OPER_L4_FLAG,
COALESCE(tr.INP_48H_TRANS_FLAG,
     '98176') AS INP_48H_TRANS_FLAG,
COALESCE(tr.ICU_FLAG,
     '98176') AS ICU_FLAG,
COALESCE(tr.ICU_TRANS_FLAG,
     '98176') AS ICU_TRANS_FLAG,
COALESCE(od.INP_8H_ORD_FLAG,
     '98176') AS INP_8H_ORD_FLAG,
COALESCE(es.SUP_DOC_ROUND_STD_FLAG,
     '98176') AS SUP_DOC_ROUND_STD_FLAG,
COALESCE(sg.SURGERY_FLAG,
     '98176') AS SURGERY_FLAG,
COALESCE(uo.UNPLAN_OP_FLAG,
     '98176') AS UNPLAN_OP_FLAG,
COALESCE(sg.UNPLAN_REOP_FLAG,
     '98176') AS UNPLAN_REOP_FLAG,
COALESCE(sg.UNPLAN_REOP48H_FLAG,
     '98176') AS UNPLAN_REOP48H_FLAG,
COALESCE(sg.UNPLAN_REOP31D_FLAG,
     '98176') AS UNPLAN_REOP31D_FLAG,
COALESCE(rd.UNPLAN_READMIT_FLAG,
     '98176') AS UNPLAN_READMIT_FLAG,
COALESCE(rd.UNPLAN_READMIT31D_FLAG,
     '98176') AS UNPLAN_READMIT31D_FLAG,
COALESCE(nu.DISCH_NUR_LV1_SPEC_FLAG,
     '98176') AS DISCH_NUR_LV1_SPEC_FLAG,
COALESCE(mr.DIFF_CASE_DISC_FLAG,
     '98176') AS DIFF_CASE_DISC_FLAG,
COALESCE(mr.DISC_CONC_REC_FLAG,
     '98176') AS DISC_CONC_REC_FLAG,
COALESCE(cst.HIGH_ABN_COST_PAT_FLAG,
     '98176') AS HIGH_ABN_COST_PAT_FLAG,
CASE
WHEN wd.N_DAYS IS NOT NULL
AND (5 * wd.Q_WEEKS
+ 
CASE
WHEN wd.R_DAYS <= 7 - wd.S_DOW
THEN GREATEST(0,
     LEAST(wd.R_DAYS,
     5 - wd.S_DOW))
ELSE GREATEST(0,
     5 - wd.S_DOW) + LEAST(wd.R_DAYS - (7 - wd.S_DOW),
     5)
END) <= 5
THEN '98175' 
ELSE '98176'
END AS DEATH_CASE_5D_DISC_FLAG,
COALESCE(et.MED_ORG_DEATH_DISC_FLAG,
     '98176') AS MED_ORG_DEATH_DISC_FLAG,
COALESCE(es.MED_DISPUTE_FLAG,
     '98176') AS MED_DISPUTE_FLAG,
COALESCE(mr.DIR_HOST_DEATH_DISC_FLAG,
     '98176') AS DIR_HOST_DEATH_DISC_FLAG,
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS HQMS_DEATH_UPLOAD_FLAG,
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS DEATH_UPLOAD_FLAG,
CASE
WHEN COALESCE(sg.SURGERY_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_CMPL_FLAG,
CASE
WHEN COALESCE(sl.INTRAOP_TRANS_FLAG,
     '98176') = '98175'
OR COALESCE(ex.TRANS_EX_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS TRANS_FLAG,
COALESCE(sl.INTRAOP_TRANS_FLAG,
     '98176') AS INTRAOP_TRANS_FLAG,
COALESCE(ex.AUTOTRANS_FLAG,
     '98176') AS AUTOTRANS_FLAG,
COALESCE(sg.AIRT_SURG_FLAG,
     '98176') AS AIRT_SURG_FLAG,
b.IRREV_DISCH_FLAG AS IRREV_DISCH_FLAG,
COALESCE(mh.DEATH_FLAG,
     '98176') AS DEATH_FLAG,
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND sg.FIRST_SURGERY_AT IS NOT NULL
AND sg.LAST_SURGERY_AT IS NOT NULL
AND mh.DEATH_AT IS NOT NULL
AND mh.DEATH_AT >= sg.FIRST_SURGERY_AT - INTERVAL '1 day'
AND mh.DEATH_AT <= sg.LAST_SURGERY_AT + INTERVAL '30 days'
THEN '98175' 
ELSE '98176'
END AS PERIOP_DEATH_FLAG,
COALESCE(nb.NEWBORN_COUNT,
     0) AS NEWBORN_COUNT,
CASE
WHEN b.ADMIT_AT IS NOT NULL 
AND b.DISCHARGE_AT IS NOT NULL
THEN CAST(EXTRACT(EPOCH 
FROM (b.DISCHARGE_AT - b.ADMIT_AT)) / 86400.0 AS NUMERIC(9,
    2))
ELSE 0
END AS INP_DAY_COUNT,
COALESCE(
mh.ACTUAL_INPAT_DAYS,
CASE
WHEN b.ADMIT_AT IS NOT NULL 
AND b.DISCHARGE_AT IS NOT NULL
THEN CAST(EXTRACT(EPOCH 
FROM (b.DISCHARGE_AT - b.ADMIT_AT)) / 86400.0 AS NUMERIC(9,
    2))
ELSE 0
END
) AS ACTUAL_INPAT_DAYS,
COALESCE(exl.EMERG_TOTAL_CNT,
     0) AS EMERG_TOTAL_CNT,
COALESCE(exl.EMERG_SUCC_CNT,
     0) AS EMERG_SUCC_CNT,
COALESCE(b.PED_DEPT_FLAG,
     '98176') AS PED_DEPT_FLAG,
b.CURRENT_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
b.CREATED_AT AS CREATED_AT,
b.MODIFIED_AT AS MODIFIED_AT,
b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
b.IS_SYNC AS IS_SYNC,
b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM TMP_INP_QCTAG_ENCOUNTER_01_BASE b
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_03_TRANSFER tr
ON b.ENCOUNTER_ID = tr.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_04_ORDER od
ON b.ENCOUNTER_ID = od.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_06_NURSE nu
ON b.ENCOUNTER_ID = nu.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_07_COST cst
ON b.ENCOUNTER_ID = cst.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_09_SURG sg
ON b.ENCOUNTER_ID = sg.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_10_SURG_LVL sl
ON b.ENCOUNTER_ID = sl.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_11_DX_COMPL dc
ON b.ENCOUNTER_ID = dc.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_12_MAHP mh
ON b.ENCOUNTER_ID = mh.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_13_MAHP_EX ex
ON b.ENCOUNTER_ID = ex.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_13B_MAHP_EX_LAST exl
ON b.ENCOUNTER_ID = exl.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_14_EMR_SUP es
ON b.ENCOUNTER_ID = es.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_15_DISC_WD wd
ON b.ENCOUNTER_ID = wd.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_16_EMR_TXT et
ON b.ENCOUNTER_ID = et.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_17_UNPLAN_OP uo
ON b.ENCOUNTER_ID = uo.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_18_MRAS mr
ON b.ENCOUNTER_ID = mr.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_19_NEWBORN nb
ON b.ENCOUNTER_ID = nb.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_20_READMIT rd
ON b.ENCOUNTER_ID = rd.ENCOUNTER_ID
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_21_HQMS hq
ON b.ENCOUNTER_ID = hq.ENCOUNTER_ID
)
SELECT CASE WHEN COALESCE(MAX(COALESCE(VTE_HIGHRISK_FLAG, 0)), 0) = 1 THEN 1 ELSE 0 END ODS_VALUE
FROM TMP_INP_QCTAG_ENCOUNTER_99_FINAL TMP_INP_QCTAG_ENCOUNTER_99_FINAL
  WHERE COALESCE(CAST(COALESCE(TMP_INP_QCTAG_ENCOUNTER_99_FINAL.IS_DEL, 0) AS NUMERIC(4,0)), 0) = 0
  AND TMP_INP_QCTAG_ENCOUNTER_99_FINAL.DISCHARGE_AT BETWEEN @kssj AND @jssj
  AND TMP_INP_QCTAG_ENCOUNTER_99_FINAL.ENCOUNTER_ID IS NOT NULL;
```

## HSI03034678_1 入院诊断为感染性休克并全部完成6h bundle的患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034678_1 (入院诊断为感染性休克并全部完成6h bundle的患者数)
-- 表名：ads_icu_pat_d
-- 生成方式：使用 sql_middle 原始口径

select sum(sepsis6h_bundle_pat_cnt) molecule_value from ads_icu_pat_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034678_1 (入院诊断为感染性休克并全部完成6h bundle的患者数)
-- 表名：DWS_ICU_PAT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE WHEN COALESCE(DWS_ICU_PAT_D.SEPSIS6H_BUNDLE_FLAG, 0) = 1 THEN DWS_ICU_PAT_D.ENCOUNTER_ID END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_ICU_PAT_D DWS_ICU_PAT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_ICU_PAT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
    AND CAST(DWS_ICU_PAT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
    AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_ICU_ADM_D DWS_ICU_ADM_D
    ON DWS_ICU_PAT_D.ICU_PATIENT_ID = DWS_ICU_ADM_D.ICU_ADM_ID
    AND DWS_ICU_PAT_D.ENCOUNTER_ID = DWS_ICU_ADM_D.ENCOUNTER_ID
    AND CAST(DWS_ICU_PAT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_ICU_ADM_D.HOSP_SCOPE_SOID AS varchar)
WHERE DWS_ICU_PAT_D.IS_DEL = 0
  AND DWS_ICU_PAT_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034679_1 入院诊断为感染性休克患者总数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034679_1 (入院诊断为感染性休克患者总数)
-- 表名：ads_icu_pat_d
-- 生成方式：使用 sql_middle 原始口径

select sum(sepsis6h_pat_cnt) molecule_value from ads_icu_pat_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034679_1 (入院诊断为感染性休克患者总数)
-- 表名：DWS_ICU_PAT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT CASE WHEN COALESCE(DWS_ICU_PAT_D.SEPSIS_SHOCK_DIAG_FLAG, 0) = 1 THEN DWS_ICU_PAT_D.ENCOUNTER_ID END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_ICU_PAT_D DWS_ICU_PAT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_ICU_PAT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
    AND CAST(DWS_ICU_PAT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
    AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_ICU_ADM_D DWS_ICU_ADM_D
    ON DWS_ICU_PAT_D.ICU_PATIENT_ID = DWS_ICU_ADM_D.ICU_ADM_ID
    AND DWS_ICU_PAT_D.ENCOUNTER_ID = DWS_ICU_ADM_D.ENCOUNTER_ID
    AND CAST(DWS_ICU_PAT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_ICU_ADM_D.HOSP_SCOPE_SOID AS varchar)
WHERE DWS_ICU_PAT_D.IS_DEL = 0
  AND DWS_ICU_PAT_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034681_1 不良事件上报例数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034681_1 (不良事件上报例数)
-- 表名：ads_ae_main_d
-- 生成方式：使用 sql_middle 原始口径

select sum(qc_aem_rpt_enc_cnt) molecule_value from ads_ae_main_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034681_1 (不良事件上报例数)
-- 表名：DWS_AE_MAIN_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(1)::NUMERIC(19,0) DWS_VALUE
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
-- 指标：HSI03034681_1 (不良事件上报例数)
-- 数据来源：从 DWS 表 DWS_AE_MAIN_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(1)::NUMERIC(19,0) HDW_VALUE
FROM (
SELECT
    OUTP_QCTAG_AE_RPT.HOSP_SCOPE_SOID,
    OUTP_QCTAG_AE_RPT.SYS_SOID,
    CAST(HOSPITAL_SOID AS VARCHAR(64)) AS HOSPITAL_NO,
    OUTP_QCTAG_AE_RPT.HOSPITAL_SOID,
    COALESCE(OUTP_QCTAG_AE_RPT.LOCAL_MODIFIED_AT, OUTP_QCTAG_AE_RPT.LOCAL_CREATED_AT) AS SOURCE_ETL_TIME,
    CAST(OUTP_QCTAG_AE_RPT.IS_DEL AS NUMERIC(4,0)) AS IS_DEL,
    OUTP_QCTAG_AE_RPT.CREATED_AT,
    OUTP_QCTAG_AE_RPT.MODIFIED_AT,
    OUTP_QCTAG_AE_RPT.OUTP_AE_RPT_ID AS ADVERSE_EVENT_ID,
    OUTP_QCTAG_AE_RPT.ENCOUNTER_ID,
    OUTP_QCTAG_AE_RPT.CURRENT_STATUS AS ADVERSE_EVENT_STATUS,
    CAST(NULL AS NUMERIC(4,0)) AS REJECT_FLAG,
    CAST(NULL AS NUMERIC(4,0)) AS FIRST_REPORT_FLAG,
    OUTP_QCTAG_AE_RPT.PERSON_ID,
    OUTP_QCTAG_AE_RPT.FULL_NAME,
    CAST(NULL AS VARCHAR(64)) AS MRN,
    CAST(NULL AS NUMERIC(4,0)) AS BIZ_ROLE_AGE,
    OUTP_QCTAG_AE_RPT.GENDER_CODE AS BIZ_ROLE_GENDER_CODE,
    OUTP_QCTAG_AE_RPT.GENDER_NO AS BIZ_ROLE_GENDER_NO,
    OUTP_QCTAG_AE_RPT.ENCOUNTER_TYPE_CODE,
    OUTP_QCTAG_AE_RPT.ENCOUNTER_TYPE_NO,
    OUTP_QCTAG_AE_RPT.ENCOUNTER_TYPE_NAME,
    OUTP_QCTAG_AE_RPT.EVENT_DEPT_ID,
    OUTP_QCTAG_AE_RPT.EVENT_DEPT_NO AS EVENT_DEPT_NO,
    OUTP_QCTAG_AE_RPT.EVENT_DEPT_NAME,
    OUTP_QCTAG_AE_RPT.EVENT_WARD_ID,
    OUTP_QCTAG_AE_RPT.EVENT_WARD_NO,
    OUTP_QCTAG_AE_RPT.EVENT_WARD_NAME,
    OUTP_QCTAG_AE_RPT.EVENT_AT,
    CAST(NULL AS TIMESTAMP) AS FIRST_REPORT_AT,
    CAST(NULL AS VARCHAR(64)) AS AE_TYPE_CODE,
    OUTP_QCTAG_AE_RPT.AE_TYPE_NO,
    OUTP_QCTAG_AE_RPT.AE_TYPE_NAME,
    CAST(NULL AS VARCHAR(128)) AS EVENT_LEVEL1_TYPE,
    CAST(NULL AS VARCHAR(128)) AS EVENT_LEVEL2_TYPE,
    CAST(NULL AS VARCHAR(64)) AS AE_LEVEL_CODE,
    OUTP_QCTAG_AE_RPT.EVENT_LEVEL_NO AS AE_LEVEL_NO,
    OUTP_QCTAG_AE_RPT.EVENT_LEVEL_NAME AS AE_LEVEL_NAME,
    OUTP_QCTAG_AE_RPT.EVENT_PLACE,
    OUTP_QCTAG_AE_RPT.EVENT_SUBJECT,
    OUTP_QCTAG_AE_RPT.EVENT_SEVERITY_NO,
    CAST(NULL AS VARCHAR(64)) AS PAT_DISEA_CONDITION_NO,
    OUTP_QCTAG_AE_RPT.RPT_BY_NO,
    OUTP_QCTAG_AE_RPT.RPT_BY_NAME,
    OUTP_QCTAG_AE_RPT.RPT_BY_DEPT_NO,
    OUTP_QCTAG_AE_RPT.RPT_BY_DEPT_NAME,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.ANON_RPT_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.ANON_RPT_FLAG = '98176' THEN 0
        ELSE NULL
    END AS ANONYMOUS_RPT_FLAG,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.PROACT_RPT_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.PROACT_RPT_FLAG = '98176' THEN 0
        ELSE NULL
    END AS PROACTIVE_RPT_FLAG,
    CAST(NULL AS VARCHAR(64)) AS PARTY_BY,
    OUTP_QCTAG_AE_RPT.PARTY_BY_NAME,
    OUTP_QCTAG_AE_RPT.PARTY_BY_DEPT_NO,
    OUTP_QCTAG_AE_RPT.PARTY_BY_DEPT_NAME,
    OUTP_QCTAG_AE_RPT.PARTY_BY_TITLE_NO,
    OUTP_QCTAG_AE_RPT.PARTY_BY_TITLE_NAME,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.PARTY_BY_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.PARTY_BY_FLAG = '98176' THEN 0
        ELSE NULL
    END AS PARTY_BY_FLAG,
    CAST(NULL AS VARCHAR(512)) AS DIAG_DESC,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.OUTP_FLAG = '98175' OR OUTP_QCTAG_AE_RPT.EMER_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.OUTP_FLAG = '98176' AND OUTP_QCTAG_AE_RPT.EMER_FLAG = '98176' THEN 0
        ELSE NULL
    END AS OUTP_EMER_FLAG,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.IV_ADR_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.IV_ADR_FLAG = '98176' THEN 0
        ELSE NULL
    END AS IV_THERAPY_AE_FLAG,
     CASE
                    WHEN OUTP_QCTAG_AE_RPT.AE_NTR_CATEGORY_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.AE_NTR_CATEGORY_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS AE_NTR_CATEGORY_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.PN_AE_SOURCE_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.PN_AE_SOURCE_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS PN_AE_SOURCE_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.EN_AE_SOURCE_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.EN_AE_SOURCE_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS EN_AE_SOURCE_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.DN_AE_SOURCE_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.DN_AE_SOURCE_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS DN_AE_SOURCE_FLAG,
          OUTP_QCTAG_AE_RPT.AE_MAIN_ID,
          OUTP_QCTAG_AE_RPT.AE_TYPE_NO ADR_TYPE_CODE,
          OUTP_QCTAG_AE_RPT.AE_TYPE_NAME AS ADR_TYPE_NAME,
          OUTP_QCTAG_AE_RPT.EVENT_LEVEL_NO AS ERROR_LEVEL_CODE,
          OUTP_QCTAG_AE_RPT.EVENT_LEVEL_NAME AS ERROR_LEVEL_NAME,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.MAE_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.MAE_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS MAE_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.MAE_SER_ADR_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.MAE_SER_ADR_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS SERIOUS_OR_NEW_ADR_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.MED_ERROR_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.MED_ERROR_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS MED_ERROR_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.MED_ERROR_CI_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.MED_ERROR_CI_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS MED_ERROR_CI_FLAG
,
    CASE WHEN OUTP_QCTAG_AE_RPT.REPORTED_AE_FLAG = '98175' THEN 1 WHEN OUTP_QCTAG_AE_RPT.REPORTED_AE_FLAG = '98176' THEN 0 ELSE NULL END AS REPORTED_AE_FLAG,
    CASE WHEN OUTP_QCTAG_AE_RPT.STOM_MD_AE_FLAG = '98175' THEN 1 WHEN OUTP_QCTAG_AE_RPT.STOM_MD_AE_FLAG = '98176' THEN 0 ELSE NULL END AS DEVICE_AE_FLAG,
    CASE WHEN OUTP_QCTAG_AE_RPT.ENDO_FILE_FRACT_FLAG = '98175' THEN 1 WHEN OUTP_QCTAG_AE_RPT.ENDO_FILE_FRACT_FLAG = '98176' THEN 0 ELSE NULL END AS ENDO_BROKEN_INSTRUMENT_FLAG,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.IOL_AE_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.IOL_AE_FLAG = '98176' THEN 0
        ELSE NULL
    END AS IOL_AE_FLAG
FROM OUTP_QCTAG_AE_RPT OUTP_QCTAG_AE_RPT
WHERE OUTP_QCTAG_AE_RPT.OUTP_AE_RPT_ID IS NOT NULL
) T
  WHERE T.IS_DEL = 0
  AND COALESCE(NULL, 0) = 0
  AND T.EVENT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034681_1 (不良事件上报例数)
-- 数据来源：从旧 DataFactory 子作业 OUTP_QCTAG_AE_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OUTP_QCTAG_AE_RPT_MAIN AS (
SELECT
DISTINCT E.ID AS OUTP_AE_RPT_ID
FROM
ods_blsj.AERS_EVENT E
LEFT JOIN ods_blsj.AERS_EVENTITEM EI ON EI.ID = E.SJEJLX
WHERE
E.BRJZXS :: text = '0'
),
TMP_OUTP_QCTAG_AE_RPT_ENC_MAP AS (
SELECT DISTINCT ON (OUTP_AE_RPT_ID)
OUTP_AE_RPT_ID,
ENCOUNTER_ID
FROM
(
SELECT
E.ID AS OUTP_AE_RPT_ID,
CAST(ENC.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
1 AS PRIORITY
FROM
TMP_OUTP_QCTAG_AE_RPT_MAIN main
INNER JOIN ods_blsj.AERS_EVENT E ON E.ID = main.OUTP_AE_RPT_ID
INNER JOIN ods_win60.outpatient_encounter ENC ON NULLIF(BTRIM(E.MZH),
     '') IS NOT NULL
AND (
CAST(ENC.encounter_id AS varchar(64)) = BTRIM(E.MZH)
OR ENC.enc_reg_seq_no = BTRIM(E.MZH)
)
WHERE
COALESCE(ENC.lake_del_flag,
     0) = 0
UNION ALL
SELECT
E.ID AS OUTP_AE_RPT_ID,
CAST(ENC.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
2 AS PRIORITY
FROM
TMP_OUTP_QCTAG_AE_RPT_MAIN main
INNER JOIN ods_blsj.AERS_EVENT E ON E.ID = main.OUTP_AE_RPT_ID
INNER JOIN ods_win60.outpatient_record R ON NULLIF(BTRIM(E.BRJZKH),
     '') IS NOT NULL
AND BTRIM(E.BRJZKH) = COALESCE(
NULLIF(BTRIM(R.health_care_no),
     ''),
NULLIF(BTRIM(R.insurance_care_no),
     '')
)
INNER JOIN ods_win60.outpatient_encounter ENC ON ENC.encounter_id = R.encounter_id
WHERE
COALESCE(R.lake_del_flag,
     0) = 0
AND COALESCE(ENC.lake_del_flag,
     0) = 0
) U
ORDER BY
OUTP_AE_RPT_ID,
PRIORITY
),
TMP_OUTP_QCTAG_AE_RPT AS (
SELECT
E.ID AS OUTP_AE_RPT_ID,
ENCMAP.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
E.BRJZXS
WHEN '0' 
THEN '138138'
WHEN '3' 
THEN '138139'
WHEN '1' 
THEN '145235'
ELSE '138141'
END AS ENCOUNTER_TYPE_CODE,
CASE
E.BRJZXS
WHEN '0' 
THEN '1'
WHEN '3' 
THEN '2'
WHEN '1' 
THEN '4'
ELSE ''
END AS ENCOUNTER_TYPE_NO,
CASE
E.BRJZXS
WHEN '0' 
THEN '门诊'
WHEN '1' 
THEN '住院'
WHEN '3' 
THEN '急诊'
ELSE '其他'
END AS ENCOUNTER_TYPE_NAME,
E.PATID AS PERSON_ID,
E.BRXM AS FULL_NAME,
'' AS GENDER_CODE,
CASE
E.BRXB
WHEN '1' 
THEN '1'
WHEN '2' 
THEN '2'
ELSE '3'
END AS GENDER_NO,
CASE
E.BRXB
WHEN '1' 
THEN '男'
WHEN '2' 
THEN '女'
ELSE '未知'
END AS GENDER_NAME,
E.ID AS AE_MAIN_ID,
NULL :: varchar(64) AS EVENT_DEPT_ID,
COALESCE(E.SJFSKSDM,
     E.SBRKSDM) AS EVENT_DEPT_NO,
COALESCE(E.SJFSKS,
     E.SBRKS) AS EVENT_DEPT_NAME,
NULL :: varchar(64) AS EVENT_WARD_ID,
COALESCE(E.SJFSBQDM,
     E.SBRBQDM) AS EVENT_WARD_NO,
COALESCE(E.SJFSBQ,
     E.SBRBQ) AS EVENT_WARD_NAME,
NULLIF(E.FSRQ,
     '') :: timestamp AS EVENT_AT,
'' AS EVENT_PLACE,
EI.THEME AS EVENT_SUBJECT,
EI.ID AS AE_TYPE_NO,
EI.NAME AS AE_TYPE_NAME,
'0' || E.HSZSJDJ AS EVENT_LEVEL_NO,
CASE
E.HSZSJDJ
WHEN '1' 
THEN 'Ⅰ类事件(警告事件)'
WHEN '2' 
THEN 'Ⅱ类事件(有后果事件)'
WHEN '3' 
THEN 'Ⅲ类事件(无后果事件)'
WHEN '4' 
THEN 'Ⅳ类事件(隐患事件)'
ELSE ''
END AS EVENT_LEVEL_NAME,
CASE
E.SJYZCD
WHEN '9' 
THEN '1'
WHEN '8' 
THEN '2'
WHEN '7' 
THEN '3'
WHEN '6' 
THEN '4'
WHEN '5' 
THEN '5'
WHEN '4' 
THEN '6'
WHEN '3' 
THEN '6'
WHEN '2' 
THEN '6'
WHEN '1' 
THEN '7'
ELSE ''
END AS EVENT_SEVERITY_NO,
CASE
E.SJYZCD
WHEN '1' 
THEN 'A级：客观环境或条件可能引发不良事件（不良事件隐患）'
WHEN '2' 
THEN 'B级：不良事件发生但未累及患者'
WHEN '3' 
THEN 'C级：不良事件累及到患者但没有造成伤害'
WHEN '4' 
THEN 'D级：不良事件累及到患者需要进行监测以确保患者不被伤害，或需通过干预阻止伤害发生'
WHEN '5' 
THEN 'E级：不良事件造成患者暂时性伤害并需要进行治疗或干预'
WHEN '6' 
THEN 'F级：不良事件造成患者暂时性伤害并需要住院或延长住院时间'
WHEN '7' 
THEN 'G级：不良事件造成患者永久性伤害'
WHEN '8' 
THEN 'H级：不良事件发生并导致患者需要治疗挽救生命'
WHEN '9' 
THEN 'I级：不良事件发生导致患者死亡'
ELSE ''
END AS EVENT_SEVERITY_NAME,
E.SBRID AS RPT_BY_NO,
E.SBRXM AS RPT_BY_NAME,
E.SBRKS AS RPT_BY_DEPT_NO,
'' AS RPT_BY_DEPT_NAME,
CASE
WHEN E.SFWDSR = '1' 
THEN '98175'
ELSE '98176'
END AS PARTY_BY_FLAG,
CASE
WHEN E.NMSBBZ = '1' 
THEN '98175'
ELSE '98176'
END AS ANON_RPT_FLAG,
CASE
WHEN E.SFZDSB = '1' 
THEN '98175'
ELSE '98176'
END AS PROACT_RPT_FLAG,
LITIGANT.DSRID AS PARTY_BY_NO,
LITIGANT.DSRXM AS PARTY_BY_NAME,
LITIGANT.DSRZCDM AS PARTY_BY_TITLE_NO,
LITIGANT.DSRZC AS PARTY_BY_TITLE_NAME,
LITIGANT.DSRKSDM AS PARTY_BY_DEPT_NO,
LITIGANT.DSRKS AS PARTY_BY_DEPT_NAME,
CASE 
WHEN E.BRJZXS='0' 
THEN '98175' 
ELSE '98176' 
END AS OUTP_FLAG,
CASE 
WHEN E.BRJZXS='3' 
THEN '98175' 
ELSE '98176' 
END AS EMER_FLAG,
CASE
WHEN EI.NAME LIKE '%静脉%'
OR EI.NAME LIKE '%输液%'
OR EI.NAME LIKE '%给药%' 
THEN '98175'
ELSE '98176'
END AS IV_ADR_FLAG,
CASE
WHEN EI.NAME LIKE '%营养%' 
THEN '98175'
ELSE '98176'
END AS AE_NTR_CATEGORY_FLAG,
CASE
WHEN EI.NAME LIKE '%肠外营养%' 
THEN '98175'
ELSE '98176'
END AS PN_AE_SOURCE_FLAG,
CASE
WHEN EI.NAME LIKE '%肠内营养%' 
THEN '98175'
ELSE '98176'
END AS EN_AE_SOURCE_FLAG,
CASE
WHEN EI.NAME LIKE '%膳食%' 
THEN '98175'
ELSE '98176'
END AS DN_AE_SOURCE_FLAG,
CASE
WHEN EI.NAME LIKE '%药品不良反应%' 
THEN '98175'
ELSE '98176'
END AS MAE_FLAG,
CASE
WHEN EI.NAME LIKE '%用药错误%' 
THEN '98175'
ELSE '98176'
END AS MED_ERROR_FLAG,
'' AS MED_NCC_MERP_CODE,
'' AS MED_NCC_MERP_NO,
'' AS MED_NCC_MERP_NAME,
CASE
WHEN EI.NAME LIKE '%用药错误%'
AND (
EI.NAME LIKE '%C级%'
OR EI.NAME LIKE '%D级%'
) 
THEN '98175'
ELSE '98176'
END AS MED_ERROR_CI_FLAG,
CASE
WHEN EI.NAME LIKE '%严重%ADR%'
OR EI.NAME LIKE '%新的%ADR%' 
THEN '98175'
ELSE '98176'
END AS MAE_SER_ADR_FLAG,
'1' AS CURRENT_STATUS,
COALESCE(BO.id,
     COALESCE(YY.SOID,
     '1')) AS HOSP_SCOPE_SOID,
COALESCE(BO.id,
     COALESCE(YY.SOID,
     '1')) AS HOSPITAL_SOID,
'AERS' AS SYS_SOID,
0 AS IS_DEL,
now() AS CREATED_AT,
now() AS MODIFIED_AT,
E.lake_modified_at :: TIMESTAMP AS LAKE_MODIFIED_AT,
CASE
WHEN COALESCE(EI.THEME,
     '') LIKE '%口腔%'
OR COALESCE(EI.THEME,
     '') LIKE '%牙%'
OR COALESCE(EI.THEME,
     '') LIKE '%根管%'
OR COALESCE(EI.THEME,
     '') LIKE '%器械%'
OR COALESCE(EI.NAME,
     '') LIKE '%口腔%'
OR COALESCE(EI.NAME,
     '') LIKE '%牙%'
OR COALESCE(EI.NAME,
     '') LIKE '%根管%'
OR COALESCE(EI.NAME,
     '') LIKE '%器械%' 
THEN '98175'
ELSE '98176'
END AS STOM_MD_AE_FLAG,
CASE
WHEN (
COALESCE(EI.THEME,
     '') LIKE '%根管%'
OR COALESCE(EI.THEME,
     '') LIKE '%牙%'
OR COALESCE(EI.NAME,
     '') LIKE '%根管%'
OR COALESCE(EI.NAME,
     '') LIKE '%牙%'
)
AND (
COALESCE(EI.THEME,
     '') LIKE '%断针%'
OR COALESCE(EI.THEME,
     '') LIKE '%折断%'
OR COALESCE(EI.NAME,
     '') LIKE '%断针%'
OR COALESCE(EI.NAME,
     '') LIKE '%折断%'
) 
THEN '98175'
ELSE '98176'
END AS ENDO_FILE_FRACT_FLAG,
CASE
WHEN COALESCE(EI.THEME,
     '') LIKE '%互联网%'
OR COALESCE(EI.NAME,
     '') LIKE '%互联网%'
OR COALESCE(E.SJZT,
     '') LIKE '%互联网%'
OR COALESCE(E.SJZYBX,
     '') LIKE '%互联网%'
OR COALESCE(E.SJFSYY,
     '') LIKE '%互联网%'
OR COALESCE(E.JGMS,
     '') LIKE '%互联网%' 
THEN '98175'
ELSE '98176'
END AS IOL_AE_FLAG,
'98175' AS REPORTED_AE_FLAG,
CASE
WHEN BTRIM(COALESCE(E.SBRQ,
     '')) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN BTRIM(E.SBRQ) :: timestamp
WHEN BTRIM(COALESCE(E.SBRQ,
     '')) ~ '^[0-9]{14}$' 
THEN TO_TIMESTAMP(BTRIM(E.SBRQ),
     'YYYYMMDDHH24MISS')
WHEN BTRIM(COALESCE(E.SBRQ,
     '')) ~ '^[0-9]{8}$' 
THEN TO_TIMESTAMP(BTRIM(E.SBRQ),
     'YYYYMMDD')
END AS FIRST_REPORT_AT,
'AERS_EVENT' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CURRENT_TIMESTAMP AS LOCAL_CREATED_AT,
CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT
FROM
TMP_OUTP_QCTAG_AE_RPT_MAIN main
INNER JOIN ods_blsj.AERS_EVENT E ON main.OUTP_AE_RPT_ID = E.ID
LEFT JOIN TMP_OUTP_QCTAG_AE_RPT_ENC_MAP ENCMAP ON ENCMAP.OUTP_AE_RPT_ID = E.ID
LEFT JOIN ods_blsj.AERS_EVENTITEM EI ON EI.ID = E.SJEJLX
LEFT JOIN ods_blsj.AERS_YYDMK YY ON E.YYDM = YY.YYDM
LEFT JOIN (
SELECT
DISTINCT ON (EVENTID) *
FROM
ods_blsj.AERS_EVENT_LITIGANT
ORDER BY
EVENTID,
ID
) LITIGANT ON E.ID = LITIGANT.EVENTID
LEFT JOIN public.basedata_organization BO ON COALESCE(YY.SOID,
     '1') = BO.code
AND BO.is_del = '0'
WHERE
E.BRJZXS :: text = '0'
)
SELECT COUNT(1)::NUMERIC(19,0) ODS_VALUE
FROM TMP_OUTP_QCTAG_AE_RPT TMP_OUTP_QCTAG_AE_RPT
  WHERE CAST(TMP_OUTP_QCTAG_AE_RPT.IS_DEL AS NUMERIC(4,0)) = 0
  AND COALESCE(NULL, 0) = 0
  AND TMP_OUTP_QCTAG_AE_RPT.EVENT_AT BETWEEN @kssj AND @jssj
  AND TMP_OUTP_QCTAG_AE_RPT.OUTP_AE_RPT_ID IS NOT NULL;
```

## HSI03033165_1 开放床位数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033165_1 (开放床位数)
-- 表名：ads_inp_bed_service_d
-- 生成方式：使用 sql_middle 原始口径

select COUNT(DISTINCT bed_service_id) molecule_value from ads_inp_bed_service_d a WHERE time_key between @kssj and @jssj AND open_bed_flag in (1);
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033165_1 (开放床位数)
-- 表名：DWS_INP_BED_SERVICE_NEW_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT DWS_INP_BED_SERVICE_NEW_D.BED_SERVICE_ID) DWS_VALUE
FROM DWS_INP_BED_SERVICE_NEW_D DWS_INP_BED_SERVICE_NEW_D
WHERE DWS_INP_BED_SERVICE_NEW_D.IS_DEL = 0
  AND DWS_INP_BED_SERVICE_NEW_D.OPEN_BED_FLAG in (1)
  AND DWS_INP_BED_SERVICE_NEW_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03034681_1 不良事件上报例数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034681_1 (不良事件上报例数)
-- 表名：ads_ae_main_d
-- 生成方式：使用 sql_middle 原始口径

select sum(qc_aem_rpt_enc_cnt) molecule_value from ads_ae_main_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034681_1 (不良事件上报例数)
-- 表名：DWS_AE_MAIN_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(1)::NUMERIC(19,0) DWS_VALUE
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
-- 指标：HSI03034681_1 (不良事件上报例数)
-- 数据来源：从 DWS 表 DWS_AE_MAIN_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(1)::NUMERIC(19,0) HDW_VALUE
FROM (
SELECT
    OUTP_QCTAG_AE_RPT.HOSP_SCOPE_SOID,
    OUTP_QCTAG_AE_RPT.SYS_SOID,
    CAST(HOSPITAL_SOID AS VARCHAR(64)) AS HOSPITAL_NO,
    OUTP_QCTAG_AE_RPT.HOSPITAL_SOID,
    COALESCE(OUTP_QCTAG_AE_RPT.LOCAL_MODIFIED_AT, OUTP_QCTAG_AE_RPT.LOCAL_CREATED_AT) AS SOURCE_ETL_TIME,
    CAST(OUTP_QCTAG_AE_RPT.IS_DEL AS NUMERIC(4,0)) AS IS_DEL,
    OUTP_QCTAG_AE_RPT.CREATED_AT,
    OUTP_QCTAG_AE_RPT.MODIFIED_AT,
    OUTP_QCTAG_AE_RPT.OUTP_AE_RPT_ID AS ADVERSE_EVENT_ID,
    OUTP_QCTAG_AE_RPT.ENCOUNTER_ID,
    OUTP_QCTAG_AE_RPT.CURRENT_STATUS AS ADVERSE_EVENT_STATUS,
    CAST(NULL AS NUMERIC(4,0)) AS REJECT_FLAG,
    CAST(NULL AS NUMERIC(4,0)) AS FIRST_REPORT_FLAG,
    OUTP_QCTAG_AE_RPT.PERSON_ID,
    OUTP_QCTAG_AE_RPT.FULL_NAME,
    CAST(NULL AS VARCHAR(64)) AS MRN,
    CAST(NULL AS NUMERIC(4,0)) AS BIZ_ROLE_AGE,
    OUTP_QCTAG_AE_RPT.GENDER_CODE AS BIZ_ROLE_GENDER_CODE,
    OUTP_QCTAG_AE_RPT.GENDER_NO AS BIZ_ROLE_GENDER_NO,
    OUTP_QCTAG_AE_RPT.ENCOUNTER_TYPE_CODE,
    OUTP_QCTAG_AE_RPT.ENCOUNTER_TYPE_NO,
    OUTP_QCTAG_AE_RPT.ENCOUNTER_TYPE_NAME,
    OUTP_QCTAG_AE_RPT.EVENT_DEPT_ID,
    OUTP_QCTAG_AE_RPT.EVENT_DEPT_NO AS EVENT_DEPT_NO,
    OUTP_QCTAG_AE_RPT.EVENT_DEPT_NAME,
    OUTP_QCTAG_AE_RPT.EVENT_WARD_ID,
    OUTP_QCTAG_AE_RPT.EVENT_WARD_NO,
    OUTP_QCTAG_AE_RPT.EVENT_WARD_NAME,
    OUTP_QCTAG_AE_RPT.EVENT_AT,
    CAST(NULL AS TIMESTAMP) AS FIRST_REPORT_AT,
    CAST(NULL AS VARCHAR(64)) AS AE_TYPE_CODE,
    OUTP_QCTAG_AE_RPT.AE_TYPE_NO,
    OUTP_QCTAG_AE_RPT.AE_TYPE_NAME,
    CAST(NULL AS VARCHAR(128)) AS EVENT_LEVEL1_TYPE,
    CAST(NULL AS VARCHAR(128)) AS EVENT_LEVEL2_TYPE,
    CAST(NULL AS VARCHAR(64)) AS AE_LEVEL_CODE,
    OUTP_QCTAG_AE_RPT.EVENT_LEVEL_NO AS AE_LEVEL_NO,
    OUTP_QCTAG_AE_RPT.EVENT_LEVEL_NAME AS AE_LEVEL_NAME,
    OUTP_QCTAG_AE_RPT.EVENT_PLACE,
    OUTP_QCTAG_AE_RPT.EVENT_SUBJECT,
    OUTP_QCTAG_AE_RPT.EVENT_SEVERITY_NO,
    CAST(NULL AS VARCHAR(64)) AS PAT_DISEA_CONDITION_NO,
    OUTP_QCTAG_AE_RPT.RPT_BY_NO,
    OUTP_QCTAG_AE_RPT.RPT_BY_NAME,
    OUTP_QCTAG_AE_RPT.RPT_BY_DEPT_NO,
    OUTP_QCTAG_AE_RPT.RPT_BY_DEPT_NAME,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.ANON_RPT_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.ANON_RPT_FLAG = '98176' THEN 0
        ELSE NULL
    END AS ANONYMOUS_RPT_FLAG,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.PROACT_RPT_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.PROACT_RPT_FLAG = '98176' THEN 0
        ELSE NULL
    END AS PROACTIVE_RPT_FLAG,
    CAST(NULL AS VARCHAR(64)) AS PARTY_BY,
    OUTP_QCTAG_AE_RPT.PARTY_BY_NAME,
    OUTP_QCTAG_AE_RPT.PARTY_BY_DEPT_NO,
    OUTP_QCTAG_AE_RPT.PARTY_BY_DEPT_NAME,
    OUTP_QCTAG_AE_RPT.PARTY_BY_TITLE_NO,
    OUTP_QCTAG_AE_RPT.PARTY_BY_TITLE_NAME,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.PARTY_BY_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.PARTY_BY_FLAG = '98176' THEN 0
        ELSE NULL
    END AS PARTY_BY_FLAG,
    CAST(NULL AS VARCHAR(512)) AS DIAG_DESC,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.OUTP_FLAG = '98175' OR OUTP_QCTAG_AE_RPT.EMER_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.OUTP_FLAG = '98176' AND OUTP_QCTAG_AE_RPT.EMER_FLAG = '98176' THEN 0
        ELSE NULL
    END AS OUTP_EMER_FLAG,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.IV_ADR_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.IV_ADR_FLAG = '98176' THEN 0
        ELSE NULL
    END AS IV_THERAPY_AE_FLAG,
     CASE
                    WHEN OUTP_QCTAG_AE_RPT.AE_NTR_CATEGORY_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.AE_NTR_CATEGORY_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS AE_NTR_CATEGORY_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.PN_AE_SOURCE_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.PN_AE_SOURCE_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS PN_AE_SOURCE_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.EN_AE_SOURCE_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.EN_AE_SOURCE_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS EN_AE_SOURCE_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.DN_AE_SOURCE_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.DN_AE_SOURCE_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS DN_AE_SOURCE_FLAG,
          OUTP_QCTAG_AE_RPT.AE_MAIN_ID,
          OUTP_QCTAG_AE_RPT.AE_TYPE_NO ADR_TYPE_CODE,
          OUTP_QCTAG_AE_RPT.AE_TYPE_NAME AS ADR_TYPE_NAME,
          OUTP_QCTAG_AE_RPT.EVENT_LEVEL_NO AS ERROR_LEVEL_CODE,
          OUTP_QCTAG_AE_RPT.EVENT_LEVEL_NAME AS ERROR_LEVEL_NAME,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.MAE_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.MAE_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS MAE_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.MAE_SER_ADR_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.MAE_SER_ADR_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS SERIOUS_OR_NEW_ADR_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.MED_ERROR_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.MED_ERROR_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS MED_ERROR_FLAG,
          CASE
                    WHEN OUTP_QCTAG_AE_RPT.MED_ERROR_CI_FLAG = '98175' THEN 1
                    WHEN OUTP_QCTAG_AE_RPT.MED_ERROR_CI_FLAG = '98176' THEN 0
                    ELSE NULL
          END AS MED_ERROR_CI_FLAG
,
    CASE WHEN OUTP_QCTAG_AE_RPT.REPORTED_AE_FLAG = '98175' THEN 1 WHEN OUTP_QCTAG_AE_RPT.REPORTED_AE_FLAG = '98176' THEN 0 ELSE NULL END AS REPORTED_AE_FLAG,
    CASE WHEN OUTP_QCTAG_AE_RPT.STOM_MD_AE_FLAG = '98175' THEN 1 WHEN OUTP_QCTAG_AE_RPT.STOM_MD_AE_FLAG = '98176' THEN 0 ELSE NULL END AS DEVICE_AE_FLAG,
    CASE WHEN OUTP_QCTAG_AE_RPT.ENDO_FILE_FRACT_FLAG = '98175' THEN 1 WHEN OUTP_QCTAG_AE_RPT.ENDO_FILE_FRACT_FLAG = '98176' THEN 0 ELSE NULL END AS ENDO_BROKEN_INSTRUMENT_FLAG,
    CASE
        WHEN OUTP_QCTAG_AE_RPT.IOL_AE_FLAG = '98175' THEN 1
        WHEN OUTP_QCTAG_AE_RPT.IOL_AE_FLAG = '98176' THEN 0
        ELSE NULL
    END AS IOL_AE_FLAG
FROM OUTP_QCTAG_AE_RPT OUTP_QCTAG_AE_RPT
WHERE OUTP_QCTAG_AE_RPT.OUTP_AE_RPT_ID IS NOT NULL
) T
  WHERE T.IS_DEL = 0
  AND COALESCE(NULL, 0) = 0
  AND T.EVENT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034681_1 (不良事件上报例数)
-- 数据来源：从旧 DataFactory 子作业 OUTP_QCTAG_AE_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_OUTP_QCTAG_AE_RPT_MAIN AS (
SELECT
DISTINCT E.ID AS OUTP_AE_RPT_ID
FROM
ods_blsj.AERS_EVENT E
LEFT JOIN ods_blsj.AERS_EVENTITEM EI ON EI.ID = E.SJEJLX
WHERE
E.BRJZXS :: text = '0'
),
TMP_OUTP_QCTAG_AE_RPT_ENC_MAP AS (
SELECT DISTINCT ON (OUTP_AE_RPT_ID)
OUTP_AE_RPT_ID,
ENCOUNTER_ID
FROM
(
SELECT
E.ID AS OUTP_AE_RPT_ID,
CAST(ENC.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
1 AS PRIORITY
FROM
TMP_OUTP_QCTAG_AE_RPT_MAIN main
INNER JOIN ods_blsj.AERS_EVENT E ON E.ID = main.OUTP_AE_RPT_ID
INNER JOIN ods_win60.outpatient_encounter ENC ON NULLIF(BTRIM(E.MZH),
     '') IS NOT NULL
AND (
CAST(ENC.encounter_id AS varchar(64)) = BTRIM(E.MZH)
OR ENC.enc_reg_seq_no = BTRIM(E.MZH)
)
WHERE
COALESCE(ENC.lake_del_flag,
     0) = 0
UNION ALL
SELECT
E.ID AS OUTP_AE_RPT_ID,
CAST(ENC.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
2 AS PRIORITY
FROM
TMP_OUTP_QCTAG_AE_RPT_MAIN main
INNER JOIN ods_blsj.AERS_EVENT E ON E.ID = main.OUTP_AE_RPT_ID
INNER JOIN ods_win60.outpatient_record R ON NULLIF(BTRIM(E.BRJZKH),
     '') IS NOT NULL
AND BTRIM(E.BRJZKH) = COALESCE(
NULLIF(BTRIM(R.health_care_no),
     ''),
NULLIF(BTRIM(R.insurance_care_no),
     '')
)
INNER JOIN ods_win60.outpatient_encounter ENC ON ENC.encounter_id = R.encounter_id
WHERE
COALESCE(R.lake_del_flag,
     0) = 0
AND COALESCE(ENC.lake_del_flag,
     0) = 0
) U
ORDER BY
OUTP_AE_RPT_ID,
PRIORITY
),
TMP_OUTP_QCTAG_AE_RPT AS (
SELECT
E.ID AS OUTP_AE_RPT_ID,
ENCMAP.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
E.BRJZXS
WHEN '0' 
THEN '138138'
WHEN '3' 
THEN '138139'
WHEN '1' 
THEN '145235'
ELSE '138141'
END AS ENCOUNTER_TYPE_CODE,
CASE
E.BRJZXS
WHEN '0' 
THEN '1'
WHEN '3' 
THEN '2'
WHEN '1' 
THEN '4'
ELSE ''
END AS ENCOUNTER_TYPE_NO,
CASE
E.BRJZXS
WHEN '0' 
THEN '门诊'
WHEN '1' 
THEN '住院'
WHEN '3' 
THEN '急诊'
ELSE '其他'
END AS ENCOUNTER_TYPE_NAME,
E.PATID AS PERSON_ID,
E.BRXM AS FULL_NAME,
'' AS GENDER_CODE,
CASE
E.BRXB
WHEN '1' 
THEN '1'
WHEN '2' 
THEN '2'
ELSE '3'
END AS GENDER_NO,
CASE
E.BRXB
WHEN '1' 
THEN '男'
WHEN '2' 
THEN '女'
ELSE '未知'
END AS GENDER_NAME,
E.ID AS AE_MAIN_ID,
NULL :: varchar(64) AS EVENT_DEPT_ID,
COALESCE(E.SJFSKSDM,
     E.SBRKSDM) AS EVENT_DEPT_NO,
COALESCE(E.SJFSKS,
     E.SBRKS) AS EVENT_DEPT_NAME,
NULL :: varchar(64) AS EVENT_WARD_ID,
COALESCE(E.SJFSBQDM,
     E.SBRBQDM) AS EVENT_WARD_NO,
COALESCE(E.SJFSBQ,
     E.SBRBQ) AS EVENT_WARD_NAME,
NULLIF(E.FSRQ,
     '') :: timestamp AS EVENT_AT,
'' AS EVENT_PLACE,
EI.THEME AS EVENT_SUBJECT,
EI.ID AS AE_TYPE_NO,
EI.NAME AS AE_TYPE_NAME,
'0' || E.HSZSJDJ AS EVENT_LEVEL_NO,
CASE
E.HSZSJDJ
WHEN '1' 
THEN 'Ⅰ类事件(警告事件)'
WHEN '2' 
THEN 'Ⅱ类事件(有后果事件)'
WHEN '3' 
THEN 'Ⅲ类事件(无后果事件)'
WHEN '4' 
THEN 'Ⅳ类事件(隐患事件)'
ELSE ''
END AS EVENT_LEVEL_NAME,
CASE
E.SJYZCD
WHEN '9' 
THEN '1'
WHEN '8' 
THEN '2'
WHEN '7' 
THEN '3'
WHEN '6' 
THEN '4'
WHEN '5' 
THEN '5'
WHEN '4' 
THEN '6'
WHEN '3' 
THEN '6'
WHEN '2' 
THEN '6'
WHEN '1' 
THEN '7'
ELSE ''
END AS EVENT_SEVERITY_NO,
CASE
E.SJYZCD
WHEN '1' 
THEN 'A级：客观环境或条件可能引发不良事件（不良事件隐患）'
WHEN '2' 
THEN 'B级：不良事件发生但未累及患者'
WHEN '3' 
THEN 'C级：不良事件累及到患者但没有造成伤害'
WHEN '4' 
THEN 'D级：不良事件累及到患者需要进行监测以确保患者不被伤害，或需通过干预阻止伤害发生'
WHEN '5' 
THEN 'E级：不良事件造成患者暂时性伤害并需要进行治疗或干预'
WHEN '6' 
THEN 'F级：不良事件造成患者暂时性伤害并需要住院或延长住院时间'
WHEN '7' 
THEN 'G级：不良事件造成患者永久性伤害'
WHEN '8' 
THEN 'H级：不良事件发生并导致患者需要治疗挽救生命'
WHEN '9' 
THEN 'I级：不良事件发生导致患者死亡'
ELSE ''
END AS EVENT_SEVERITY_NAME,
E.SBRID AS RPT_BY_NO,
E.SBRXM AS RPT_BY_NAME,
E.SBRKS AS RPT_BY_DEPT_NO,
'' AS RPT_BY_DEPT_NAME,
CASE
WHEN E.SFWDSR = '1' 
THEN '98175'
ELSE '98176'
END AS PARTY_BY_FLAG,
CASE
WHEN E.NMSBBZ = '1' 
THEN '98175'
ELSE '98176'
END AS ANON_RPT_FLAG,
CASE
WHEN E.SFZDSB = '1' 
THEN '98175'
ELSE '98176'
END AS PROACT_RPT_FLAG,
LITIGANT.DSRID AS PARTY_BY_NO,
LITIGANT.DSRXM AS PARTY_BY_NAME,
LITIGANT.DSRZCDM AS PARTY_BY_TITLE_NO,
LITIGANT.DSRZC AS PARTY_BY_TITLE_NAME,
LITIGANT.DSRKSDM AS PARTY_BY_DEPT_NO,
LITIGANT.DSRKS AS PARTY_BY_DEPT_NAME,
CASE 
WHEN E.BRJZXS='0' 
THEN '98175' 
ELSE '98176' 
END AS OUTP_FLAG,
CASE 
WHEN E.BRJZXS='3' 
THEN '98175' 
ELSE '98176' 
END AS EMER_FLAG,
CASE
WHEN EI.NAME LIKE '%静脉%'
OR EI.NAME LIKE '%输液%'
OR EI.NAME LIKE '%给药%' 
THEN '98175'
ELSE '98176'
END AS IV_ADR_FLAG,
CASE
WHEN EI.NAME LIKE '%营养%' 
THEN '98175'
ELSE '98176'
END AS AE_NTR_CATEGORY_FLAG,
CASE
WHEN EI.NAME LIKE '%肠外营养%' 
THEN '98175'
ELSE '98176'
END AS PN_AE_SOURCE_FLAG,
CASE
WHEN EI.NAME LIKE '%肠内营养%' 
THEN '98175'
ELSE '98176'
END AS EN_AE_SOURCE_FLAG,
CASE
WHEN EI.NAME LIKE '%膳食%' 
THEN '98175'
ELSE '98176'
END AS DN_AE_SOURCE_FLAG,
CASE
WHEN EI.NAME LIKE '%药品不良反应%' 
THEN '98175'
ELSE '98176'
END AS MAE_FLAG,
CASE
WHEN EI.NAME LIKE '%用药错误%' 
THEN '98175'
ELSE '98176'
END AS MED_ERROR_FLAG,
'' AS MED_NCC_MERP_CODE,
'' AS MED_NCC_MERP_NO,
'' AS MED_NCC_MERP_NAME,
CASE
WHEN EI.NAME LIKE '%用药错误%'
AND (
EI.NAME LIKE '%C级%'
OR EI.NAME LIKE '%D级%'
) 
THEN '98175'
ELSE '98176'
END AS MED_ERROR_CI_FLAG,
CASE
WHEN EI.NAME LIKE '%严重%ADR%'
OR EI.NAME LIKE '%新的%ADR%' 
THEN '98175'
ELSE '98176'
END AS MAE_SER_ADR_FLAG,
'1' AS CURRENT_STATUS,
COALESCE(BO.id,
     COALESCE(YY.SOID,
     '1')) AS HOSP_SCOPE_SOID,
COALESCE(BO.id,
     COALESCE(YY.SOID,
     '1')) AS HOSPITAL_SOID,
'AERS' AS SYS_SOID,
0 AS IS_DEL,
now() AS CREATED_AT,
now() AS MODIFIED_AT,
E.lake_modified_at :: TIMESTAMP AS LAKE_MODIFIED_AT,
CASE
WHEN COALESCE(EI.THEME,
     '') LIKE '%口腔%'
OR COALESCE(EI.THEME,
     '') LIKE '%牙%'
OR COALESCE(EI.THEME,
     '') LIKE '%根管%'
OR COALESCE(EI.THEME,
     '') LIKE '%器械%'
OR COALESCE(EI.NAME,
     '') LIKE '%口腔%'
OR COALESCE(EI.NAME,
     '') LIKE '%牙%'
OR COALESCE(EI.NAME,
     '') LIKE '%根管%'
OR COALESCE(EI.NAME,
     '') LIKE '%器械%' 
THEN '98175'
ELSE '98176'
END AS STOM_MD_AE_FLAG,
CASE
WHEN (
COALESCE(EI.THEME,
     '') LIKE '%根管%'
OR COALESCE(EI.THEME,
     '') LIKE '%牙%'
OR COALESCE(EI.NAME,
     '') LIKE '%根管%'
OR COALESCE(EI.NAME,
     '') LIKE '%牙%'
)
AND (
COALESCE(EI.THEME,
     '') LIKE '%断针%'
OR COALESCE(EI.THEME,
     '') LIKE '%折断%'
OR COALESCE(EI.NAME,
     '') LIKE '%断针%'
OR COALESCE(EI.NAME,
     '') LIKE '%折断%'
) 
THEN '98175'
ELSE '98176'
END AS ENDO_FILE_FRACT_FLAG,
CASE
WHEN COALESCE(EI.THEME,
     '') LIKE '%互联网%'
OR COALESCE(EI.NAME,
     '') LIKE '%互联网%'
OR COALESCE(E.SJZT,
     '') LIKE '%互联网%'
OR COALESCE(E.SJZYBX,
     '') LIKE '%互联网%'
OR COALESCE(E.SJFSYY,
     '') LIKE '%互联网%'
OR COALESCE(E.JGMS,
     '') LIKE '%互联网%' 
THEN '98175'
ELSE '98176'
END AS IOL_AE_FLAG,
'98175' AS REPORTED_AE_FLAG,
CASE
WHEN BTRIM(COALESCE(E.SBRQ,
     '')) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' 
THEN BTRIM(E.SBRQ) :: timestamp
WHEN BTRIM(COALESCE(E.SBRQ,
     '')) ~ '^[0-9]{14}$' 
THEN TO_TIMESTAMP(BTRIM(E.SBRQ),
     'YYYYMMDDHH24MISS')
WHEN BTRIM(COALESCE(E.SBRQ,
     '')) ~ '^[0-9]{8}$' 
THEN TO_TIMESTAMP(BTRIM(E.SBRQ),
     'YYYYMMDD')
END AS FIRST_REPORT_AT,
'AERS_EVENT' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CURRENT_TIMESTAMP AS LOCAL_CREATED_AT,
CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT
FROM
TMP_OUTP_QCTAG_AE_RPT_MAIN main
INNER JOIN ods_blsj.AERS_EVENT E ON main.OUTP_AE_RPT_ID = E.ID
LEFT JOIN TMP_OUTP_QCTAG_AE_RPT_ENC_MAP ENCMAP ON ENCMAP.OUTP_AE_RPT_ID = E.ID
LEFT JOIN ods_blsj.AERS_EVENTITEM EI ON EI.ID = E.SJEJLX
LEFT JOIN ods_blsj.AERS_YYDMK YY ON E.YYDM = YY.YYDM
LEFT JOIN (
SELECT
DISTINCT ON (EVENTID) *
FROM
ods_blsj.AERS_EVENT_LITIGANT
ORDER BY
EVENTID,
ID
) LITIGANT ON E.ID = LITIGANT.EVENTID
LEFT JOIN public.basedata_organization BO ON COALESCE(YY.SOID,
     '1') = BO.code
AND BO.is_del = '0'
WHERE
E.BRJZXS :: text = '0'
)
SELECT COUNT(1)::NUMERIC(19,0) ODS_VALUE
FROM TMP_OUTP_QCTAG_AE_RPT TMP_OUTP_QCTAG_AE_RPT
  WHERE CAST(TMP_OUTP_QCTAG_AE_RPT.IS_DEL AS NUMERIC(4,0)) = 0
  AND COALESCE(NULL, 0) = 0
  AND TMP_OUTP_QCTAG_AE_RPT.EVENT_AT BETWEEN @kssj AND @jssj
  AND TMP_OUTP_QCTAG_AE_RPT.OUTP_AE_RPT_ID IS NOT NULL;
```

## HSI03031618_1 出院人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03031618_1 (出院人次)
-- 表名：ads_inp_discharge_cnt
-- 生成方式：使用 sql_middle 原始口径

select sum(discharge_qty) molecule_value from ads_inp_discharge_cnt a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03031618_1 (出院人次)
-- 表名：DWS_INP_ENCOUNTER_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT DWS_INP_ENCOUNTER_D.ENCOUNTER_ID) DWS_VALUE
FROM ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
WHERE DWS_INP_ENCOUNTER_D.IS_DEL = 0
  AND DWS_INP_ENCOUNTER_D.DISCHARGED_FROM_WARD_AT IS NOT NULL
  AND DWS_INP_ENCOUNTER_D.DISCHARGED_FROM_WARD_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03031618_1 (出院人次)
-- 数据来源：从 DWS 表 DWS_INP_ENCOUNTER_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT INP_ENCOUNTER.ENCOUNTER_ID) HDW_VALUE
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
  WHERE INP_ENCOUNTER.IS_DEL = 0
  AND INP_ENCOUNTER.DISCHARGED_FROM_WARD_AT IS NOT NULL
  AND INP_ENCOUNTER.DISCHARGED_FROM_WARD_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 INP_ENCOUNTER 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 INP_ENCOUNTER 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI08080000005_1 常量系数x100

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=常量指标，无需生成，HDW=常量指标，无需生成，ODS=常量指标，无需生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI08080000005_1 (常量系数x100)
-- 表名：无事实表，使用 sql_middle 原始口径
-- 生成方式：使用 sql_middle 原始口径

select 10 fz ;
```

### 未生成说明

DWS: 常量指标，无需生成; HDW: 常量指标，无需生成; ODS: 生成函数未返回 ODS SQL

## HSI03034682_1 术前完成多学科讨论的四级手术例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034682_1 (术前完成多学科讨论的四级手术例数)
-- 表名：ads_mr_record_d
-- 生成方式：使用 sql_middle 原始口径

select sum(surg4_mdt_pat_cnt) molecule_value from ads_mr_record_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034682_1 (术前完成多学科讨论的四级手术例数)
-- 表名：DWS_MR_MANAGE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_MR_MANAGE_D.SURG4_MDT_FLAG, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_MR_MANAGE_D DWS_MR_MANAGE_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_MR_MANAGE_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_MR_MANAGE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND COALESCE(DWS_INP_ENCOUNTER_D.IS_DEL, 0) = 0
  AND COALESCE(DWS_MR_MANAGE_D.IS_DEL, 0) = 0
  WHERE DWS_MR_MANAGE_D.MR_SUBMIT_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034682_1 (术前完成多学科讨论的四级手术例数)
-- 数据来源：从 DWS 表 DWS_MR_MANAGE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN EMR_QCTAG_INP.SURG_L4_MDT_COMP_FLAG = '98175' THEN 1 WHEN EMR_QCTAG_INP.SURG_L4_MDT_COMP_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM EMR_QCTAG_INP EMR_QCTAG_INP
  WHERE EMR_QCTAG_INP.MR_SUBMIT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034682_1 (术前完成多学科讨论的四级手术例数)
-- 数据来源：从旧 DataFactory 子作业 EMR_QCTAG_INP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_EMR_QCTAG_INP_MAIN AS (
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery ms
ON ms.encounter_id = ie.encounter_id
AND ms.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.shift_change_content sc
ON ie.encounter_id = sc.encounter_id
AND ie.hospital_soid = sc.hospital_soid
LEFT JOIN ods_win60.shift_change_record sr
ON sc.shift_change_record_id = sr.shift_change_record_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.mahp_dmts_main dm
ON dm.encounter_id = ie.encounter_id
AND dm.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_clinical_operation dc
ON dc.mahp_dmts_id = dm.mahp_dmts_id
AND dc.hospital_soid = dm.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.mras_business_op_disc od
ON od.encounter_id = ie.encounter_id
AND od.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON co.encounter_id = ie.encounter_id
AND co.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.surgical_operator so
ON so.cli_order_item_id = oi.cli_order_item_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_surgical_plan sp
ON sp.encounter_id = ie.encounter_id
AND sp.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


),
TMP_EMR_QCTAG_INP_01_BASE AS (
SELECT
    m.MR_MANAGE_ID AS MR_MANAGE_ID,
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    COALESCE(es.emr_set_submit_at,
     es.first_emr_set_submit_at) AS MR_SUBMIT_AT,
    COALESCE(es.modified_at,
     es.lake_modified_at) AS MODIFIED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_EMR_QCTAG_INP_MAIN m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.SOURCE_INP_EMR_SET_ID = es.inp_emr_set_id
AND m.SOURCE_HOSPITAL_SOID = es.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
COALESCE(es.lake_del_flag,
     0) = 0
AND COALESCE(es.is_del,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
),
TMP_EMR_QCTAG_INP_07_L4 AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MIN(COALESCE(dc.operation_start_at,
     dc.operation_performed_at)) AS L4_OPER_AT
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM TMP_EMR_QCTAG_INP_MAIN) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_main dm
ON dm.encounter_id = ie.encounter_id
AND dm.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_clinical_operation dc
ON dc.mahp_dmts_id = dm.mahp_dmts_id
AND dc.hospital_soid = dm.hospital_soid
WHERE
COALESCE(dm.lake_del_flag,
     0) = 0
AND COALESCE(dc.lake_del_flag,
     0) = 0
AND (dc.operation_grade_code = 136619 
OR COALESCE(dc.operation_grade_name,
     '') LIKE '%四级%')
GROUP BY
m.ENCOUNTER_ID
),
TMP_EMR_QCTAG_INP_07_MDT_DOC AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MIN(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%多学科%'
OR UPPER(COALESCE(es.inp_emr_set_title,
     '')) LIKE '%MDT%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%多学科%'
OR UPPER(COALESCE(es.inp_emr_set_list_title,
     '')) LIKE '%MDT%'
THEN es.emr_set_submit_at 
END) AS MDT_SUBMIT_AT
FROM TMP_EMR_QCTAG_INP_MAIN m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.SOURCE_INP_EMR_SET_ID = es.inp_emr_set_id
AND m.SOURCE_HOSPITAL_SOID = es.hospital_soid
WHERE
COALESCE(es.lake_del_flag,
     0) = 0
AND COALESCE(es.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_EMR_QCTAG_INP_07_MDT AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE 
WHEN l4.L4_OPER_AT IS NOT NULL
AND d.MDT_SUBMIT_AT IS NOT NULL
AND d.MDT_SUBMIT_AT < l4.L4_OPER_AT
THEN '98175' 
ELSE '98176' 
END AS SURG_L4_MDT_COMP_FLAG
FROM (
SELECT DISTINCT ENCOUNTER_ID
FROM TMP_EMR_QCTAG_INP_MAIN) m
LEFT JOIN TMP_EMR_QCTAG_INP_07_MDT_DOC d
ON d.ENCOUNTER_ID = m.ENCOUNTER_ID
LEFT JOIN TMP_EMR_QCTAG_INP_07_L4 l4
ON l4.ENCOUNTER_ID = m.ENCOUNTER_ID
),
TMP_EMR_QCTAG_INP_99_FINAL AS (
SELECT
    b.MR_SUBMIT_AT AS MR_SUBMIT_AT,
    COALESCE(md.SURG_L4_MDT_COMP_FLAG,
     '98176') AS SURG_L4_MDT_COMP_FLAG,
    ROW_NUMBER() OVER (PARTITION BY b.MR_MANAGE_ID,
     b.SYS_SOID 
ORDER BY b.MODIFIED_AT DESC NULLS LAST,
     b.HOSP_SCOPE_SOID) AS RN
FROM TMP_EMR_QCTAG_INP_01_BASE b
LEFT JOIN TMP_EMR_QCTAG_INP_07_MDT md
ON md.ENCOUNTER_ID = b.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.MR_SUBMIT_AT AS MR_SUBMIT_AT,
    f.SURG_L4_MDT_COMP_FLAG AS SURG_L4_MDT_COMP_FLAG
FROM TMP_EMR_QCTAG_INP_99_FINAL f
WHERE
f.RN = 1
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.SURG_L4_MDT_COMP_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.SURG_L4_MDT_COMP_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.MR_SUBMIT_AT BETWEEN @kssj AND @jssj;
```

## HSI03034683_1 四级手术总例数

- 是否补录类：
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034683_1 (四级手术总例数)
-- 表名：ads_inp_discharge_qc_d
-- 生成方式：使用 sql_middle 原始口径

select sum(surgery_lv4_discharge_pat_cnt) molecule_value from ads_inp_discharge_qc_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034683_1 (四级手术总例数)
-- 表名：DWS_INP_RECORD_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_RECORD_D.SURGERY_LV4_PATIENT_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_RECORD_D DWS_INP_RECORD_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_RECORD_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND COALESCE(DWS_INP_ENCOUNTER_D.IS_DEL, 0) = 0
LEFT JOIN (
    SELECT
        HOSP_SCOPE_SOID,
        SYS_SOID,
        ENCOUNTER_ID,
        MAX(COALESCE(VTE_ASSESS_FLAG, 0)) AS VTE_ASSESS_FLAG,
        MAX(COALESCE(VTE_PREVENT_FLAG, 0)) AS VTE_PREVENT_FLAG,
        MAX(COALESCE(VTE_HIGHRISK_FLAG, 0)) AS VTE_HIGHRISK_FLAG
    FROM ODR60.DWS_INP_VTE_D DWS_INP_VTE_D
    WHERE COALESCE(IS_DEL, 0) = 0
    GROUP BY HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID
) VTE_DEDUP
  ON CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(VTE_DEDUP.HOSP_SCOPE_SOID AS varchar)
 AND CAST(DWS_INP_RECORD_D.SYS_SOID AS varchar) = CAST(VTE_DEDUP.SYS_SOID AS varchar)
 AND DWS_INP_RECORD_D.ENCOUNTER_ID = VTE_DEDUP.ENCOUNTER_ID
WHERE COALESCE(DWS_INP_RECORD_D.IS_DEL, 0) = 0
  AND DWS_INP_RECORD_D.DISCHARGE_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034683_1 (四级手术总例数)
-- 数据来源：从 DWS 表 DWS_INP_RECORD_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN INP_QCTAG_ENCOUNTER.OPER_L4_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM INP_QCTAG_ENCOUNTER INP_QCTAG_ENCOUNTER
  WHERE COALESCE(INP_QCTAG_ENCOUNTER.IS_DEL, 0) = 0
  AND INP_QCTAG_ENCOUNTER.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034683_1 (四级手术总例数)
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
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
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
TMP_INP_QCTAG_ENCOUNTER_10_SURG_LVL AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN mdco.operation_grade_code = 136619
OR COALESCE(mdco.operation_grade_name,
     '') LIKE '%四级%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS OPER_L4_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.mahp_dmts_clinical_operation mdco
ON mdm.mahp_dmts_id = mdco.mahp_dmts_id
AND mdco.is_del = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(sl.OPER_L4_FLAG,
     '98176') AS OPER_L4_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_01_BASE b
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_10_SURG_LVL sl
ON b.ENCOUNTER_ID = sl.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.OPER_L4_FLAG AS OPER_L4_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.OPER_L4_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE COALESCE(TARGET_ROWS.IS_DEL, 0) = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034684_1 关键诊疗行为相关记录完整的住院患者数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034684_1 (关键诊疗行为相关记录完整的住院患者数)
-- 表名：ads_mr_record_d
-- 生成方式：使用 sql_middle 原始口径

select sum(key_record_pat_cnt) molecule_value from ads_mr_record_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034684_1 (关键诊疗行为相关记录完整的住院患者数)
-- 表名：DWS_MR_MANAGE_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_MR_MANAGE_D.KEY_RECORD_FLAG, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_MR_MANAGE_D DWS_MR_MANAGE_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_MR_MANAGE_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_MR_MANAGE_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND COALESCE(DWS_INP_ENCOUNTER_D.IS_DEL, 0) = 0
  AND COALESCE(DWS_MR_MANAGE_D.IS_DEL, 0) = 0
  WHERE DWS_MR_MANAGE_D.MR_SUBMIT_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034684_1 (关键诊疗行为相关记录完整的住院患者数)
-- 数据来源：从 DWS 表 DWS_MR_MANAGE_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN EMR_QCTAG_INP.KEY_ACT_COMP_FLAG = '98175' THEN 1 WHEN EMR_QCTAG_INP.KEY_ACT_COMP_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM EMR_QCTAG_INP EMR_QCTAG_INP
  WHERE EMR_QCTAG_INP.MR_SUBMIT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034684_1 (关键诊疗行为相关记录完整的住院患者数)
-- 数据来源：从旧 DataFactory 子作业 EMR_QCTAG_INP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_EMR_QCTAG_INP_MAIN AS (
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery ms
ON ms.encounter_id = ie.encounter_id
AND ms.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.shift_change_content sc
ON ie.encounter_id = sc.encounter_id
AND ie.hospital_soid = sc.hospital_soid
LEFT JOIN ods_win60.shift_change_record sr
ON sc.shift_change_record_id = sr.shift_change_record_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.mahp_dmts_main dm
ON dm.encounter_id = ie.encounter_id
AND dm.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_clinical_operation dc
ON dc.mahp_dmts_id = dm.mahp_dmts_id
AND dc.hospital_soid = dm.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.mras_business_op_disc od
ON od.encounter_id = ie.encounter_id
AND od.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON co.encounter_id = ie.encounter_id
AND co.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0' UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.surgical_operator so
ON so.cli_order_item_id = oi.cli_order_item_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_surgical_plan sp
ON sp.encounter_id = ie.encounter_id
AND sp.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'


),
TMP_EMR_QCTAG_INP_01_BASE AS (
SELECT
    m.MR_MANAGE_ID AS MR_MANAGE_ID,
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    COALESCE(es.emr_set_submit_at,
     es.first_emr_set_submit_at) AS MR_SUBMIT_AT,
    COALESCE(es.modified_at,
     es.lake_modified_at) AS MODIFIED_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_EMR_QCTAG_INP_MAIN m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.SOURCE_INP_EMR_SET_ID = es.inp_emr_set_id
AND m.SOURCE_HOSPITAL_SOID = es.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
COALESCE(es.lake_del_flag,
     0) = 0
AND COALESCE(es.is_del,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
),
TMP_EMR_QCTAG_INP_11_DOC AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%查房%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%查房%'
THEN 1 
ELSE 0 
END) AS ROUND_DOC_FLAG
FROM TMP_EMR_QCTAG_INP_MAIN m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.SOURCE_INP_EMR_SET_ID = es.inp_emr_set_id
AND m.SOURCE_HOSPITAL_SOID = es.hospital_soid
WHERE
COALESCE(es.lake_del_flag,
     0) = 0
AND COALESCE(es.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_EMR_QCTAG_INP_11_SHIFT AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    COUNT(DISTINCT sc.shift_change_content_id) AS SHIFT_CNT
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM TMP_EMR_QCTAG_INP_MAIN) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.shift_change_content sc
ON ie.encounter_id = sc.encounter_id
AND ie.hospital_soid = sc.hospital_soid
WHERE
COALESCE(sc.lake_del_flag,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_EMR_QCTAG_INP_02_SURG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(op.regoptid AS VARCHAR) AS SURG_EXEC_ID
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM TMP_EMR_QCTAG_INP_MAIN) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
WHERE
COALESCE(op.lake_del_flag,
     0) = 0
),
TMP_EMR_QCTAG_INP_02_SURG_RN AS (
SELECT
    ENCOUNTER_ID AS ENCOUNTER_ID,
    SURG_EXEC_ID AS SURG_EXEC_ID
FROM TMP_EMR_QCTAG_INP_02_SURG
),
TMP_EMR_QCTAG_INP_02_SURG_AGG AS (
SELECT
    ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE 
WHEN COUNT(SURG_EXEC_ID) > 0 
THEN '98175' 
ELSE '98176' 
END AS OP_PAT_FLAG
FROM TMP_EMR_QCTAG_INP_02_SURG_RN
GROUP BY
ENCOUNTER_ID
),
TMP_EMR_QCTAG_INP_05_OPER AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    COUNT(DISTINCT ms.inp_emr_mahp_surgery_id) AS OPER_CNT
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM TMP_EMR_QCTAG_INP_MAIN) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery ms
ON ms.encounter_id = ie.encounter_id
AND ms.hospital_soid = ie.hospital_soid
WHERE
COALESCE(ms.lake_del_flag,
     0) = 0
AND COALESCE(ms.is_del,
     0) = 0
AND COALESCE(ms.surgical_property_name,
     'x') NOT LIKE '%急诊%'
GROUP BY
m.ENCOUNTER_ID
),
TMP_EMR_QCTAG_INP_05_EMR_TIME AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MIN(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%术前讨论%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%术前讨论%'
THEN es.emr_set_submit_at 
END) AS PREOP_DISC_AT,
    MIN(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%手术同意书%'
OR COALESCE(es.inp_emr_set_title,
     '') LIKE '%手术知情同意%'
THEN es.emr_set_submit_at 
END) AS CONSENT_AT
FROM TMP_EMR_QCTAG_INP_MAIN m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.SOURCE_INP_EMR_SET_ID = es.inp_emr_set_id
AND m.SOURCE_HOSPITAL_SOID = es.hospital_soid
WHERE
COALESCE(es.lake_del_flag,
     0) = 0
AND COALESCE(es.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
),
TMP_EMR_QCTAG_INP_05_ORD AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MIN(co.prescribed_at) AS ORDER_AT
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM TMP_EMR_QCTAG_INP_MAIN) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
WHERE
COALESCE(co.lake_del_flag,
     0) = 0
AND COALESCE(oi.lake_del_flag,
     0) = 0
AND oi.cs_type_code = 98103
GROUP BY
m.ENCOUNTER_ID
),
TMP_EMR_QCTAG_INP_05_PREOP AS (
SELECT
    o.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE 
WHEN t.PREOP_DISC_AT IS NOT NULL
AND (r.ORDER_AT IS NULL 
OR t.PREOP_DISC_AT <= r.ORDER_AT)
AND (t.CONSENT_AT IS NULL 
OR t.PREOP_DISC_AT <= t.CONSENT_AT)
AND o.OPER_CNT > 0
THEN '98175' 
ELSE '98176' 
END AS PREOP_DISC_FLAG
FROM TMP_EMR_QCTAG_INP_05_OPER o
LEFT JOIN TMP_EMR_QCTAG_INP_05_EMR_TIME t
ON t.ENCOUNTER_ID = o.ENCOUNTER_ID
LEFT JOIN TMP_EMR_QCTAG_INP_05_ORD r
ON r.ENCOUNTER_ID = o.ENCOUNTER_ID
),
TMP_EMR_QCTAG_INP_11_KEY AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE 
WHEN COALESCE(d.ROUND_DOC_FLAG,
     0) = 1
AND COALESCE(sh.SHIFT_CNT,
     0) > 0
AND (COALESCE(s.OP_PAT_FLAG,
     '98176') = '98176' 
OR COALESCE(p.PREOP_DISC_FLAG,
     '98176') = '98175')
THEN '98175' 
ELSE '98176' 
END AS KEY_ACT_COMP_FLAG
FROM (
SELECT DISTINCT ENCOUNTER_ID
FROM TMP_EMR_QCTAG_INP_MAIN) m
LEFT JOIN TMP_EMR_QCTAG_INP_11_DOC d
ON d.ENCOUNTER_ID = m.ENCOUNTER_ID
LEFT JOIN TMP_EMR_QCTAG_INP_11_SHIFT sh
ON sh.ENCOUNTER_ID = m.ENCOUNTER_ID
LEFT JOIN TMP_EMR_QCTAG_INP_02_SURG_AGG s
ON s.ENCOUNTER_ID = m.ENCOUNTER_ID
LEFT JOIN TMP_EMR_QCTAG_INP_05_PREOP p
ON p.ENCOUNTER_ID = m.ENCOUNTER_ID
),
TMP_EMR_QCTAG_INP_99_FINAL AS (
SELECT
    b.MR_SUBMIT_AT AS MR_SUBMIT_AT,
    COALESCE(k.KEY_ACT_COMP_FLAG,
     '98176') AS KEY_ACT_COMP_FLAG,
    ROW_NUMBER() OVER (PARTITION BY b.MR_MANAGE_ID,
     b.SYS_SOID 
ORDER BY b.MODIFIED_AT DESC NULLS LAST,
     b.HOSP_SCOPE_SOID) AS RN
FROM TMP_EMR_QCTAG_INP_01_BASE b
LEFT JOIN TMP_EMR_QCTAG_INP_11_KEY k
ON k.ENCOUNTER_ID = b.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.MR_SUBMIT_AT AS MR_SUBMIT_AT,
    f.KEY_ACT_COMP_FLAG AS KEY_ACT_COMP_FLAG
FROM TMP_EMR_QCTAG_INP_99_FINAL f
WHERE
f.RN = 1
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.KEY_ACT_COMP_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.KEY_ACT_COMP_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.MR_SUBMIT_AT BETWEEN @kssj AND @jssj;
```

## HSI03031618_1 出院人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03031618_1 (出院人次)
-- 表名：ads_inp_discharge_cnt
-- 生成方式：使用 sql_middle 原始口径

select sum(discharge_qty) molecule_value from ads_inp_discharge_cnt a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03031618_1 (出院人次)
-- 表名：DWS_INP_ENCOUNTER_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT COUNT(DISTINCT DWS_INP_ENCOUNTER_D.ENCOUNTER_ID) DWS_VALUE
FROM ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
WHERE DWS_INP_ENCOUNTER_D.IS_DEL = 0
  AND DWS_INP_ENCOUNTER_D.DISCHARGED_FROM_WARD_AT IS NOT NULL
  AND DWS_INP_ENCOUNTER_D.DISCHARGED_FROM_WARD_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03031618_1 (出院人次)
-- 数据来源：从 DWS 表 DWS_INP_ENCOUNTER_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT COUNT(DISTINCT INP_ENCOUNTER.ENCOUNTER_ID) HDW_VALUE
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
  WHERE INP_ENCOUNTER.IS_DEL = 0
  AND INP_ENCOUNTER.DISCHARGED_FROM_WARD_AT IS NOT NULL
  AND INP_ENCOUNTER.DISCHARGED_FROM_WARD_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 INP_ENCOUNTER 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 INP_ENCOUNTER 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034685_1 手术患者术后48小时内非预期重返手术室再次手术例数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034685_1 (手术患者术后48小时内非预期重返手术室再次手术例数)
-- 表名：ads_inp_discharge_qc_d
-- 生成方式：使用 sql_middle 原始口径

select sum(reop48h_pat_cnt) molecule_value from ads_inp_discharge_qc_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034685_1 (手术患者术后48小时内非预期重返手术室再次手术例数)
-- 表名：DWS_INP_RECORD_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_INP_RECORD_D.UNPLANNED_REOP48H_FLAG, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_RECORD_D DWS_INP_RECORD_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_RECORD_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND COALESCE(DWS_INP_ENCOUNTER_D.IS_DEL, 0) = 0
LEFT JOIN (
    SELECT
        HOSP_SCOPE_SOID,
        SYS_SOID,
        ENCOUNTER_ID,
        MAX(COALESCE(VTE_ASSESS_FLAG, 0)) AS VTE_ASSESS_FLAG,
        MAX(COALESCE(VTE_PREVENT_FLAG, 0)) AS VTE_PREVENT_FLAG,
        MAX(COALESCE(VTE_HIGHRISK_FLAG, 0)) AS VTE_HIGHRISK_FLAG
    FROM ODR60.DWS_INP_VTE_D DWS_INP_VTE_D
    WHERE COALESCE(IS_DEL, 0) = 0
    GROUP BY HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID
) VTE_DEDUP
  ON CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(VTE_DEDUP.HOSP_SCOPE_SOID AS varchar)
 AND CAST(DWS_INP_RECORD_D.SYS_SOID AS varchar) = CAST(VTE_DEDUP.SYS_SOID AS varchar)
 AND DWS_INP_RECORD_D.ENCOUNTER_ID = VTE_DEDUP.ENCOUNTER_ID
WHERE COALESCE(DWS_INP_RECORD_D.IS_DEL, 0) = 0
  AND DWS_INP_RECORD_D.DISCHARGE_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034685_1 (手术患者术后48小时内非预期重返手术室再次手术例数)
-- 数据来源：从 DWS 表 DWS_INP_RECORD_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN INP_QCTAG_ENCOUNTER.UNPLAN_REOP48H_FLAG = '98175' THEN 1 WHEN INP_QCTAG_ENCOUNTER.UNPLAN_REOP48H_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM INP_QCTAG_ENCOUNTER INP_QCTAG_ENCOUNTER
  WHERE COALESCE(INP_QCTAG_ENCOUNTER.IS_DEL, 0) = 0
  AND INP_QCTAG_ENCOUNTER.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034685_1 (手术患者术后48小时内非预期重返手术室再次手术例数)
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
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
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
TMP_INP_QCTAG_ENCOUNTER_08_SURG_SEQ AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    sur.surgery_date AS SURGERY_AT,
    LAG(sur.surgery_date) OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY sur.surgery_date NULLS LAST,
     sur.seq_no NULLS LAST,
     sur.inp_emr_mahp_surgery_id) AS PREV_SURGERY_AT
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery sur
ON ie.encounter_id = sur.encounter_id
AND ie.hospital_soid = sur.hospital_soid
AND sur.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
),
TMP_INP_QCTAG_ENCOUNTER_09_SURG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP48H_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_08_SURG_SEQ ss
ON m.ENCOUNTER_ID = ss.ENCOUNTER_ID
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(sg.UNPLAN_REOP48H_FLAG,
     '98176') AS UNPLAN_REOP48H_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_01_BASE b
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_09_SURG sg
ON b.ENCOUNTER_ID = sg.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.UNPLAN_REOP48H_FLAG AS UNPLAN_REOP48H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_99_FINAL f
)
SELECT SUM(CASE WHEN COALESCE(CASE WHEN TARGET_ROWS.UNPLAN_REOP48H_FLAG = '98175' THEN 1 WHEN TARGET_ROWS.UNPLAN_REOP48H_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE COALESCE(TARGET_ROWS.IS_DEL, 0) = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034686_1 手术出院人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034686_1 (手术出院人次)
-- 表名：ads_inp_discharge_qc_d
-- 生成方式：使用 sql_middle 原始口径

select sum(surgery_discharge_pat_cnt) molecule_value from ads_inp_discharge_qc_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034686_1 (手术出院人次)
-- 表名：DWS_INP_RECORD_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_INP_RECORD_D.SURGERY_PATIENT_FLAG = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_RECORD_D DWS_INP_RECORD_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON DWS_INP_RECORD_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND COALESCE(DWS_INP_ENCOUNTER_D.IS_DEL, 0) = 0
LEFT JOIN (
    SELECT
        HOSP_SCOPE_SOID,
        SYS_SOID,
        ENCOUNTER_ID,
        MAX(COALESCE(VTE_ASSESS_FLAG, 0)) AS VTE_ASSESS_FLAG,
        MAX(COALESCE(VTE_PREVENT_FLAG, 0)) AS VTE_PREVENT_FLAG,
        MAX(COALESCE(VTE_HIGHRISK_FLAG, 0)) AS VTE_HIGHRISK_FLAG
    FROM ODR60.DWS_INP_VTE_D DWS_INP_VTE_D
    WHERE COALESCE(IS_DEL, 0) = 0
    GROUP BY HOSP_SCOPE_SOID, SYS_SOID, ENCOUNTER_ID
) VTE_DEDUP
  ON CAST(DWS_INP_RECORD_D.HOSP_SCOPE_SOID AS varchar) = CAST(VTE_DEDUP.HOSP_SCOPE_SOID AS varchar)
 AND CAST(DWS_INP_RECORD_D.SYS_SOID AS varchar) = CAST(VTE_DEDUP.SYS_SOID AS varchar)
 AND DWS_INP_RECORD_D.ENCOUNTER_ID = VTE_DEDUP.ENCOUNTER_ID
WHERE COALESCE(DWS_INP_RECORD_D.IS_DEL, 0) = 0
  AND DWS_INP_RECORD_D.DISCHARGE_TIME BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034686_1 (手术出院人次)
-- 数据来源：从 DWS 表 DWS_INP_RECORD_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN INP_QCTAG_ENCOUNTER.SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM INP_QCTAG_ENCOUNTER INP_QCTAG_ENCOUNTER
  WHERE COALESCE(INP_QCTAG_ENCOUNTER.IS_DEL, 0) = 0
  AND INP_QCTAG_ENCOUNTER.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034686_1 (手术出院人次)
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
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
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
TMP_INP_QCTAG_ENCOUNTER_08_SURG_SEQ AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    sur.inp_emr_mahp_surgery_id AS SURGERY_ID
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery sur
ON ie.encounter_id = sur.encounter_id
AND ie.hospital_soid = sur.hospital_soid
AND sur.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
),
TMP_INP_QCTAG_ENCOUNTER_09_SURG AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE 
WHEN COUNT(ss.SURGERY_ID) > 0 
THEN '98175' 
ELSE '98176' 
END AS SURGERY_FLAG
FROM TMP_INP_QCTAG_ENCOUNTER_MAIN m
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_08_SURG_SEQ ss
ON m.ENCOUNTER_ID = ss.ENCOUNTER_ID
GROUP BY
m.ENCOUNTER_ID
),
TMP_INP_QCTAG_ENCOUNTER_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(sg.SURGERY_FLAG,
     '98176') AS SURGERY_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_01_BASE b
LEFT JOIN TMP_INP_QCTAG_ENCOUNTER_09_SURG sg
ON b.ENCOUNTER_ID = sg.ENCOUNTER_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.SURGERY_FLAG AS SURGERY_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_INP_QCTAG_ENCOUNTER_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.SURGERY_FLAG = '98175' THEN 1 ELSE 0 END)::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE COALESCE(TARGET_ROWS.IS_DEL, 0) = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034688_1 医疗机构予以互认的检查检验结果（报告或影像资料）数量

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034688_1 (医疗机构予以互认的检查检验结果（报告或影像资料）数量)
-- 表名：ads_medtech_recog_rec_d
-- 生成方式：使用 sql_middle 原始口径

select sum(mutual_recog_cnt) molecule_value from ads_medtech_recog_rec_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034688_1 (医疗机构予以互认的检查检验结果（报告或影像资料）数量)
-- 表名：DWS_MEDTECH_RECOG_REC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_MEDTECH_RECOG_REC_D.MUTUAL_RECOG_FLAG, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_MEDTECH_RECOG_REC_D DWS_MEDTECH_RECOG_REC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
  ON CAST(DWS_MEDTECH_RECOG_REC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
 AND CAST(DWS_MEDTECH_RECOG_REC_D.SYS_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.SYS_SOID AS varchar)
 AND DWS_MEDTECH_RECOG_REC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
  AND COALESCE(DWS_MEDTECH_RECOG_REC_D.IS_DEL, 0) = 0
  WHERE DWS_MEDTECH_RECOG_REC_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034688_1 (医疗机构予以互认的检查检验结果（报告或影像资料）数量)
-- 数据来源：从 DWS 表 DWS_MEDTECH_RECOG_REC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN COOP_QCTAG_MT_RECOG.MUTUAL_RECOG_FLAG = '98175' THEN 1 WHEN COOP_QCTAG_MT_RECOG.MUTUAL_RECOG_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM COOP_QCTAG_MT_RECOG COOP_QCTAG_MT_RECOG
  WHERE COOP_QCTAG_MT_RECOG.REPORT_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 COOP_QCTAG_MT_RECOG 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 COOP_QCTAG_MT_RECOG 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL

## HSI03034689_1 医疗机构就诊患者已有的检查检验结果数量

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034689_1 (医疗机构就诊患者已有的检查检验结果数量)
-- 表名：ads_medtech_recog_rec_d
-- 生成方式：使用 sql_middle 原始口径

select sum(mutual_scope_cnt) molecule_value from ads_medtech_recog_rec_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034689_1 (医疗机构就诊患者已有的检查检验结果数量)
-- 表名：DWS_MEDTECH_RECOG_REC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN COALESCE(DWS_MEDTECH_RECOG_REC_D.MUTUAL_SCOPE_FLAG, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_MEDTECH_RECOG_REC_D DWS_MEDTECH_RECOG_REC_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
  ON CAST(DWS_MEDTECH_RECOG_REC_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
 AND CAST(DWS_MEDTECH_RECOG_REC_D.SYS_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.SYS_SOID AS varchar)
 AND DWS_MEDTECH_RECOG_REC_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
  AND COALESCE(DWS_MEDTECH_RECOG_REC_D.IS_DEL, 0) = 0
  WHERE DWS_MEDTECH_RECOG_REC_D.REPORT_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034689_1 (医疗机构就诊患者已有的检查检验结果数量)
-- 数据来源：从 DWS 表 DWS_MEDTECH_RECOG_REC_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN COALESCE(CASE WHEN COOP_QCTAG_MT_RECOG.MUTUAL_SCOPE_FLAG = '98175' THEN 1 WHEN COOP_QCTAG_MT_RECOG.MUTUAL_SCOPE_FLAG = '98176' THEN 0 ELSE NULL END, 0) = 1 THEN 1 ELSE 0 END)::NUMERIC(19,0) HDW_VALUE
FROM COOP_QCTAG_MT_RECOG COOP_QCTAG_MT_RECOG
  WHERE COOP_QCTAG_MT_RECOG.REPORT_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：HDW 表 COOP_QCTAG_MT_RECOG 缺少 source_sql，且 DataFactory SQL 中未找到对应子作业；实时获取失败：DF 作业清单未按子作业名找到 COOP_QCTAG_MT_RECOG 的父作业，请先刷新 source_sql/datafactory_job_relations.json，无法生成 ODS SQL
