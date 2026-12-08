# 肿瘤消融治疗技术临床应用质量控制指标35-skills 四层脚本汇总

- 画布名称：肿瘤消融治疗技术临床应用质量控制指标35-skills
- screen_id：500282165023541249
- 画布 ID：500282165023541259
- 可生成口径数量（原子/派生）：28
- 四层全部生成指标数量：28
- 生成时间：2026-12-08 00:00:21

## HSI03034556_1 实际完成消融的病灶数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034556_1 (实际完成消融的病灶数)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_completed_lesion_qty) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034556_1 (实际完成消融的病灶数)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1 AND DWS_THR_ABLT_TRT_D.ABLT_COMPLETED_FLAG = 1
            THEN COALESCE(DWS_THR_ABLT_TRT_D.COMPLETED_LESION_QTY, 0) ELSE 0
        END
    )::NUMERIC(19,4) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034556_1 (实际完成消融的病灶数)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175' AND TUM_ABLAT_QCTAG_TRT_RPT.ABLT_COMPL_FLAG = '98175'
            THEN COALESCE(TUM_ABLAT_QCTAG_TRT_RPT.COMPL_LES_QTY, 0) ELSE 0
        END
    )::NUMERIC(19,4) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034556_1 (实际完成消融的病灶数)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR AS (
SELECT
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    MAX(ec.plan_qty) AS PLAN_LESION_QTY,
    MAX(ec.compl_qty) AS COMPL_LES_QTY
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
FROM '((计划|拟)[^0-9]{0,
    20}[0-9]{1,
    3}…)') 有两处硬伤：
    20} 会跨过日期前缀，
INNER JOIN (
SELECT
n.encounter_id,
n.created_at,
n.inp_emr_content_plain_text,
CASE 
WHEN n.plan_raw BETWEEN 1 
AND 20 
THEN n.plan_raw 
END AS plan_qty,
CASE 
WHEN n.compl_raw BETWEEN 0 
AND 20 
THEN n.compl_raw 
END AS compl_qty,
CASE
WHEN n.size_frag IS NULL 
THEN NULL
WHEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END BETWEEN 0.1 
AND 30
THEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END
END AS tum_size_cm
FROM (
SELECT
d.encounter_id,
d.created_at,
d.inp_emr_content_plain_text,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((计划|拟)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS plan_raw,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((完成|完全)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS compl_raw,
SUBSTRING(d.dt 
FROM '((最大径|最大直径|直径|病灶大小|肿块大小|结节大小|肿瘤大小|包块大小|大小约|大小)[^0-9。；\x3b\n]{0,
    12}?[0-9]{1,
    3}(\.[0-9]{1,
    2})?\s*(mm|cm|毫米|厘米)?)') AS size_frag
FROM (
SELECT
ec.encounter_id,
ec.created_at,
ec.inp_emr_content_plain_text,
REGEXP_REPLACE(
REGEXP_REPLACE(ec.inp_emr_content_plain_text,
'[0-9]{2,
    4}\s*[-/.年]\s*[0-9]{1,
    2}\s*[-/.月]\s*[0-9]{1,
    2}\s*日?|[0-9]{1,
    2}\s*月\s*[0-9]{1,
    2}\s*日|[0-9]{1,
    2}:[0-9]{2}(:[0-9]{2})?',
' ',
     'g'),
'大小便失禁|大小便|二便|大小失禁',
     ' ',
     'g') AS dt
FROM ods_win60.inpatient_emr_content ec
WHERE
COALESCE(ec.lake_del_flag,
     0) = 0
AND ec.inp_emr_content_plain_text ~* '(pta|child|ecog|asa|凝血酶原活动度|肝功能|麻醉|病灶|消融|气胸|出血|感染|脏器|直径|最大径)'
) d
) n
) ec
ON m.SOURCE_ENCOUNTER_ID_NUM = ec.encounter_id
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    CAST(COALESCE(E.COMPL_LES_QTY,
     0) AS NUMERIC(9,
     2)) AS COMPL_LES_QTY,
    CASE
WHEN COALESCE(E.PLAN_LESION_QTY,
     0) > 0
AND COALESCE(E.COMPL_LES_QTY,
     0) >= COALESCE(E.PLAN_LESION_QTY,
     0) 
THEN '98175'
ELSE '98176'
END AS ABLT_COMPL_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR E
ON B.PROCEDURE_ID = E.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = E.HOSP_SCOPE_SOID
AND B.SYS_SOID = E.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.COMPL_LES_QTY AS COMPL_LES_QTY,
    f.ABLT_COMPL_FLAG AS ABLT_COMPL_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f

SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175' AND TARGET_ROWS.ABLT_COMPL_FLAG = '98175'
            THEN COALESCE(TARGET_ROWS.COMPL_LES_QTY, 0) ELSE 0
        END
    )::NUMERIC(19,4) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034557_1 计划消融的病灶总数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034557_1 (计划消融的病灶总数)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_plan_lesion_qty) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034557_1 (计划消融的病灶总数)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1
            THEN COALESCE(DWS_THR_ABLT_TRT_D.PLAN_LESION_QTY, 0) ELSE 0
        END
    )::NUMERIC(19,4) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034557_1 (计划消融的病灶总数)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175'
            THEN COALESCE(TUM_ABLAT_QCTAG_TRT_RPT.PLAN_LESION_QTY, 0) ELSE 0
        END
    )::NUMERIC(19,4) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034557_1 (计划消融的病灶总数)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR AS (
SELECT
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    MAX(ec.plan_qty) AS PLAN_LESION_QTY
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
FROM '((计划|拟)[^0-9]{0,
    20}[0-9]{1,
    3}…)') 有两处硬伤：
    20} 会跨过日期前缀，
INNER JOIN (
SELECT
n.encounter_id,
n.created_at,
n.inp_emr_content_plain_text,
CASE 
WHEN n.plan_raw BETWEEN 1 
AND 20 
THEN n.plan_raw 
END AS plan_qty,
CASE 
WHEN n.compl_raw BETWEEN 0 
AND 20 
THEN n.compl_raw 
END AS compl_qty,
CASE
WHEN n.size_frag IS NULL 
THEN NULL
WHEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END BETWEEN 0.1 
AND 30
THEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END
END AS tum_size_cm
FROM (
SELECT
d.encounter_id,
d.created_at,
d.inp_emr_content_plain_text,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((计划|拟)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS plan_raw,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((完成|完全)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS compl_raw,
SUBSTRING(d.dt 
FROM '((最大径|最大直径|直径|病灶大小|肿块大小|结节大小|肿瘤大小|包块大小|大小约|大小)[^0-9。；\x3b\n]{0,
    12}?[0-9]{1,
    3}(\.[0-9]{1,
    2})?\s*(mm|cm|毫米|厘米)?)') AS size_frag
FROM (
SELECT
ec.encounter_id,
ec.created_at,
ec.inp_emr_content_plain_text,
REGEXP_REPLACE(
REGEXP_REPLACE(ec.inp_emr_content_plain_text,
'[0-9]{2,
    4}\s*[-/.年]\s*[0-9]{1,
    2}\s*[-/.月]\s*[0-9]{1,
    2}\s*日?|[0-9]{1,
    2}\s*月\s*[0-9]{1,
    2}\s*日|[0-9]{1,
    2}:[0-9]{2}(:[0-9]{2})?',
' ',
     'g'),
'大小便失禁|大小便|二便|大小失禁',
     ' ',
     'g') AS dt
FROM ods_win60.inpatient_emr_content ec
WHERE
COALESCE(ec.lake_del_flag,
     0) = 0
AND ec.inp_emr_content_plain_text ~* '(pta|child|ecog|asa|凝血酶原活动度|肝功能|麻醉|病灶|消融|气胸|出血|感染|脏器|直径|最大径)'
) d
) n
) ec
ON m.SOURCE_ENCOUNTER_ID_NUM = ec.encounter_id
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    CAST(COALESCE(E.PLAN_LESION_QTY,
     0) AS NUMERIC(9,
     2)) AS PLAN_LESION_QTY,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR E
ON B.PROCEDURE_ID = E.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = E.HOSP_SCOPE_SOID
AND B.SYS_SOID = E.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.PLAN_LESION_QTY AS PLAN_LESION_QTY,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f

SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175'
            THEN COALESCE(TARGET_ROWS.PLAN_LESION_QTY, 0) ELSE 0
        END
    )::NUMERIC(19,4) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034558_1 肿瘤消融术后随访有效控制人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034558_1 (肿瘤消融术后随访有效控制人次)
-- 表名：ads_inp_ablt_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_local_ctrl_cnt) molecule_value from ads_inp_ablt_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034558_1 (肿瘤消融术后随访有效控制人次)
-- 表名：DWS_INP_ABLT_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_D.ABLT_FOLLOWUP_RECORD_FLAG = 1 AND DWS_INP_ABLT_FUP_D.FUP_WINDOW_1M_FLAG = 1 AND DWS_INP_ABLT_FUP_D.ABLT_LOCAL_CTRL_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_D DWS_INP_ABLT_FUP_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034558_1 (肿瘤消融术后随访有效控制人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FOLLOWUP.ABLT_FUP_REC_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.FUP_30D_WIN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.ABLT_LOC_CTRL_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FOLLOWUP TUM_ABLAT_QCTAG_FOLLOWUP
WHERE TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FOLLOWUP.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034558_1 (肿瘤消融术后随访有效控制人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec
WHERE ec.encounter_id = ie.encounter_id
AND COALESCE(ec.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END AS FOLLOWUP_AT
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU AS (
SELECT
    F.ENCOUNTER_ID AS ENCOUNTER_ID,
    F.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    F.SYS_SOID AS SYS_SOID,
    MAX(F.FOLLOWUP_AT) AS FOLLOWUP_AT,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ABLT_FUP_REC_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '30 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_30D_WIN_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU F
GROUP BY
F.ENCOUNTER_ID,
F.HOSP_SCOPE_SOID,
F.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_03_LOCCTRL AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(完全消融|完全坏死|无强化|未见[^。；\x3b]{0,6}强化|无活性|未见[^。；\x3b]{0,6}活性|局部控制良好)' 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(不完全消融|未完全消融|部分消融|消融不全|有强化|强化明显|强化灶|活性灶|肿瘤复发|局部复发|复发灶)' 
THEN 1 
ELSE 0 
END) = 0 
THEN '98175'
ELSE '98176'
END AS ABLT_LOC_CTRL_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_emr_content ec
ON m.SOURCE_ENCOUNTER_ID_NUM = ec.encounter_id
WHERE
COALESCE(ec.lake_del_flag,
     0) = 0
AND ec.inp_emr_content_plain_text ~* '(消融|强化|活性|坏死|复发)'
AND (ec.created_at IS NULL 
OR ec.created_at >= m.PROCEDURE_AT)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    F.FOLLOWUP_AT AS FOLLOWUP_AT,
    COALESCE(F.ABLT_FUP_REC_FLAG,
     '98176') AS ABLT_FUP_REC_FLAG,
    COALESCE(E.ABLT_LOC_CTRL_FLAG,
     '98176') AS ABLT_LOC_CTRL_FLAG,
    COALESCE(F.FUP_30D_WIN_FLAG,
     '98176') AS FUP_30D_WIN_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU F
ON B.ENCOUNTER_ID = F.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = F.HOSP_SCOPE_SOID
AND B.SYS_SOID = F.SYS_SOID
LEFT JOIN TMP_TUM_ABLAT_QCTAG_FOLLOWUP_03_LOCCTRL E
ON B.ENCOUNTER_ID = E.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = E.HOSP_SCOPE_SOID
AND B.SYS_SOID = E.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.ABLT_FUP_REC_FLAG AS ABLT_FUP_REC_FLAG,
    f.ABLT_LOC_CTRL_FLAG AS ABLT_LOC_CTRL_FLAG,
    f.FUP_30D_WIN_FLAG AS FUP_30D_WIN_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_REC_FLAG = '98175' AND TARGET_ROWS.FUP_30D_WIN_FLAG = '98175' AND TARGET_ROWS.ABLT_LOC_CTRL_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FOLLOWUP_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FOLLOWUP_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034559_1 肿瘤消融术后满1个月应随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034559_1 (肿瘤消融术后满1个月应随访人次)
-- 表名：ads_inp_ablt_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_fup_sch_1m_cnt) molecule_value from ads_inp_ablt_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034559_1 (肿瘤消融术后满1个月应随访人次)
-- 表名：DWS_INP_ABLT_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_SCH_D.ABLT_FOLLOWUP_PLAN_FLAG = 1 AND DWS_INP_ABLT_FUP_SCH_D.FUP_WINDOW_1M_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_SCH_D DWS_INP_ABLT_FUP_SCH_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_SCH_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034559_1 (肿瘤消融术后满1个月应随访人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FU_PLAN.ABLT_FUP_PLAN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FU_PLAN.FU_WIN_30D_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FU_PLAN TUM_ABLAT_QCTAG_FU_PLAN
WHERE TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FU_PLAN.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034559_1 (肿瘤消融术后满1个月应随访人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    pp.visit_date::TIMESTAMP AS PLAN_AT
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN AS (
SELECT
    P.ENCOUNTER_ID AS ENCOUNTER_ID,
    P.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    P.SYS_SOID AS SYS_SOID,
    MAX(P.PLAN_AT) AS FU_PLAN_AT,
    '98175' AS ABLT_FUP_PLAN_FLAG,
    CASE
WHEN P.PROCEDURE_AT + INTERVAL '30 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_30D_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU P
GROUP BY
P.ENCOUNTER_ID,
P.HOSP_SCOPE_SOID,
P.SYS_SOID,
P.PROCEDURE_AT
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    P.FU_PLAN_AT AS FU_PLAN_AT,
    P.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    P.FU_WIN_30D_FLAG AS FU_WIN_30D_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE B
INNER JOIN TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN P
ON B.ENCOUNTER_ID = P.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = P.HOSP_SCOPE_SOID
AND B.SYS_SOID = P.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    f.FU_WIN_30D_FLAG AS FU_WIN_30D_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_PLAN_FLAG = '98175' AND TARGET_ROWS.FU_WIN_30D_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FU_PLAN_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FU_PLAN_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034560_1 肿瘤消融大量出血人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034560_1 (肿瘤消融大量出血人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_bleeding_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034560_1 (肿瘤消融大量出血人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1 AND DWS_THR_ABLT_TRT_D.ABLT_BLEEDING_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034560_1 (肿瘤消融大量出血人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175' AND TUM_ABLAT_QCTAG_TRT_RPT.ABLT_BLEED_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034560_1 (肿瘤消融大量出血人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR AS (
SELECT
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    10} 限定同句近邻（句号/分号/逗号均为截断），避免全文任一「无」字误杀真阳性
OR IS NULL），
WHEN MAX(
CASE 
WHEN (m.PROCEDURE_AT IS NULL 
OR ec.created_at IS NULL 
OR ec.created_at >= m.PROCEDURE_AT)
AND ec.inp_emr_content_plain_text ~ '(大量出血|严重出血|活动性出血)'
AND ec.inp_emr_content_plain_text !~ '(无|未见|未出现|未发生|排除|不考虑|否认)[^。；，,
    ]{0,
    10}(大量出血|严重出血|活动性出血)'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ABLT_BLEED_FLAG
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
FROM '((计划|拟)[^0-9]{0,
    20}[0-9]{1,
    3}…)') 有两处硬伤：
    20} 会跨过日期前缀，
INNER JOIN (
SELECT
n.encounter_id,
n.created_at,
n.inp_emr_content_plain_text,
CASE 
WHEN n.plan_raw BETWEEN 1 
AND 20 
THEN n.plan_raw 
END AS plan_qty,
CASE 
WHEN n.compl_raw BETWEEN 0 
AND 20 
THEN n.compl_raw 
END AS compl_qty,
CASE
WHEN n.size_frag IS NULL 
THEN NULL
WHEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END BETWEEN 0.1 
AND 30
THEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END
END AS tum_size_cm
FROM (
SELECT
d.encounter_id,
d.created_at,
d.inp_emr_content_plain_text,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((计划|拟)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS plan_raw,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((完成|完全)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS compl_raw,
SUBSTRING(d.dt 
FROM '((最大径|最大直径|直径|病灶大小|肿块大小|结节大小|肿瘤大小|包块大小|大小约|大小)[^0-9。；\x3b\n]{0,
    12}?[0-9]{1,
    3}(\.[0-9]{1,
    2})?\s*(mm|cm|毫米|厘米)?)') AS size_frag
FROM (
SELECT
ec.encounter_id,
ec.created_at,
ec.inp_emr_content_plain_text,
REGEXP_REPLACE(
REGEXP_REPLACE(ec.inp_emr_content_plain_text,
'[0-9]{2,
    4}\s*[-/.年]\s*[0-9]{1,
    2}\s*[-/.月]\s*[0-9]{1,
    2}\s*日?|[0-9]{1,
    2}\s*月\s*[0-9]{1,
    2}\s*日|[0-9]{1,
    2}:[0-9]{2}(:[0-9]{2})?',
' ',
     'g'),
'大小便失禁|大小便|二便|大小失禁',
     ' ',
     'g') AS dt
FROM ods_win60.inpatient_emr_content ec
WHERE
COALESCE(ec.lake_del_flag,
     0) = 0
AND ec.inp_emr_content_plain_text ~* '(pta|child|ecog|asa|凝血酶原活动度|肝功能|麻醉|病灶|消融|气胸|出血|感染|脏器|直径|最大径)'
) d
) n
) ec
ON m.SOURCE_ENCOUNTER_ID_NUM = ec.encounter_id
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    COALESCE(E.ABLT_BLEED_FLAG,
     '98176') AS ABLT_BLEED_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR E
ON B.PROCEDURE_ID = E.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = E.HOSP_SCOPE_SOID
AND B.SYS_SOID = E.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.ABLT_BLEED_FLAG AS ABLT_BLEED_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f

SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175' AND TARGET_ROWS.ABLT_BLEED_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034555_1 肿瘤消融治疗人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_trt_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_AT AS PROCEDURE_AT
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034561_1 肿瘤消融严重气胸人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034561_1 (肿瘤消融严重气胸人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_pneumothorax_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034561_1 (肿瘤消融严重气胸人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1 AND DWS_THR_ABLT_TRT_D.ABLT_PNEUMOTHORAX_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034561_1 (肿瘤消融严重气胸人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175' AND TUM_ABLAT_QCTAG_TRT_RPT.ABLT_PNEU_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034561_1 (肿瘤消融严重气胸人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR AS (
SELECT
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    10} 限定同句近邻（句号/分号/逗号均为截断），避免全文任一「无」字误杀真阳性
WHEN MAX(
CASE 
WHEN (m.PROCEDURE_AT IS NULL 
OR ec.created_at IS NULL 
OR ec.created_at >= m.PROCEDURE_AT)
AND ec.inp_emr_content_plain_text ~ '(严重气胸|气胸)'
AND ec.inp_emr_content_plain_text !~ '(无|未见|未出现|未发生|排除|不考虑|否认)[^。；，,
    ]{0,
    10}(严重气胸|气胸)'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ABLT_PNEU_FLAG
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
FROM '((计划|拟)[^0-9]{0,
    20}[0-9]{1,
    3}…)') 有两处硬伤：
    20} 会跨过日期前缀，
INNER JOIN (
SELECT
n.encounter_id,
n.created_at,
n.inp_emr_content_plain_text,
CASE 
WHEN n.plan_raw BETWEEN 1 
AND 20 
THEN n.plan_raw 
END AS plan_qty,
CASE 
WHEN n.compl_raw BETWEEN 0 
AND 20 
THEN n.compl_raw 
END AS compl_qty,
CASE
WHEN n.size_frag IS NULL 
THEN NULL
WHEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END BETWEEN 0.1 
AND 30
THEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END
END AS tum_size_cm
FROM (
SELECT
d.encounter_id,
d.created_at,
d.inp_emr_content_plain_text,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((计划|拟)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS plan_raw,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((完成|完全)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS compl_raw,
SUBSTRING(d.dt 
FROM '((最大径|最大直径|直径|病灶大小|肿块大小|结节大小|肿瘤大小|包块大小|大小约|大小)[^0-9。；\x3b\n]{0,
    12}?[0-9]{1,
    3}(\.[0-9]{1,
    2})?\s*(mm|cm|毫米|厘米)?)') AS size_frag
FROM (
SELECT
ec.encounter_id,
ec.created_at,
ec.inp_emr_content_plain_text,
REGEXP_REPLACE(
REGEXP_REPLACE(ec.inp_emr_content_plain_text,
'[0-9]{2,
    4}\s*[-/.年]\s*[0-9]{1,
    2}\s*[-/.月]\s*[0-9]{1,
    2}\s*日?|[0-9]{1,
    2}\s*月\s*[0-9]{1,
    2}\s*日|[0-9]{1,
    2}:[0-9]{2}(:[0-9]{2})?',
' ',
     'g'),
'大小便失禁|大小便|二便|大小失禁',
     ' ',
     'g') AS dt
FROM ods_win60.inpatient_emr_content ec
WHERE
COALESCE(ec.lake_del_flag,
     0) = 0
AND ec.inp_emr_content_plain_text ~* '(pta|child|ecog|asa|凝血酶原活动度|肝功能|麻醉|病灶|消融|气胸|出血|感染|脏器|直径|最大径)'
) d
) n
) ec
ON m.SOURCE_ENCOUNTER_ID_NUM = ec.encounter_id
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    COALESCE(E.ABLT_PNEU_FLAG,
     '98176') AS ABLT_PNEU_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR E
ON B.PROCEDURE_ID = E.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = E.HOSP_SCOPE_SOID
AND B.SYS_SOID = E.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.ABLT_PNEU_FLAG AS ABLT_PNEU_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f

SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175' AND TARGET_ROWS.ABLT_PNEU_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034555_1 肿瘤消融治疗人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_trt_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_AT AS PROCEDURE_AT
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034562_1 肿瘤消融邻近重要脏器损伤人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034562_1 (肿瘤消融邻近重要脏器损伤人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_organ_injury_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034562_1 (肿瘤消融邻近重要脏器损伤人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1 AND DWS_THR_ABLT_TRT_D.ABLT_ORGAN_INJURY_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034562_1 (肿瘤消融邻近重要脏器损伤人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175' AND TUM_ABLAT_QCTAG_TRT_RPT.ABLT_ORG_INJ_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034562_1 (肿瘤消融邻近重要脏器损伤人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR AS (
SELECT
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    10} 限定同句近邻（句号/分号/逗号均为截断），避免全文任一「无」字误杀真阳性
WHEN MAX(
CASE 
WHEN (m.PROCEDURE_AT IS NULL 
OR ec.created_at IS NULL 
OR ec.created_at >= m.PROCEDURE_AT)
AND ec.inp_emr_content_plain_text ~ '(邻近脏器损伤|重要脏器损伤|器官损伤)'
AND ec.inp_emr_content_plain_text !~ '(无|未见|未出现|未发生|排除|不考虑|否认)[^。；，,
    ]{0,
    10}(邻近脏器损伤|重要脏器损伤|器官损伤)'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ABLT_ORG_INJ_FLAG
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
FROM '((计划|拟)[^0-9]{0,
    20}[0-9]{1,
    3}…)') 有两处硬伤：
    20} 会跨过日期前缀，
INNER JOIN (
SELECT
n.encounter_id,
n.created_at,
n.inp_emr_content_plain_text,
CASE 
WHEN n.plan_raw BETWEEN 1 
AND 20 
THEN n.plan_raw 
END AS plan_qty,
CASE 
WHEN n.compl_raw BETWEEN 0 
AND 20 
THEN n.compl_raw 
END AS compl_qty,
CASE
WHEN n.size_frag IS NULL 
THEN NULL
WHEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END BETWEEN 0.1 
AND 30
THEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END
END AS tum_size_cm
FROM (
SELECT
d.encounter_id,
d.created_at,
d.inp_emr_content_plain_text,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((计划|拟)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS plan_raw,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((完成|完全)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS compl_raw,
SUBSTRING(d.dt 
FROM '((最大径|最大直径|直径|病灶大小|肿块大小|结节大小|肿瘤大小|包块大小|大小约|大小)[^0-9。；\x3b\n]{0,
    12}?[0-9]{1,
    3}(\.[0-9]{1,
    2})?\s*(mm|cm|毫米|厘米)?)') AS size_frag
FROM (
SELECT
ec.encounter_id,
ec.created_at,
ec.inp_emr_content_plain_text,
REGEXP_REPLACE(
REGEXP_REPLACE(ec.inp_emr_content_plain_text,
'[0-9]{2,
    4}\s*[-/.年]\s*[0-9]{1,
    2}\s*[-/.月]\s*[0-9]{1,
    2}\s*日?|[0-9]{1,
    2}\s*月\s*[0-9]{1,
    2}\s*日|[0-9]{1,
    2}:[0-9]{2}(:[0-9]{2})?',
' ',
     'g'),
'大小便失禁|大小便|二便|大小失禁',
     ' ',
     'g') AS dt
FROM ods_win60.inpatient_emr_content ec
WHERE
COALESCE(ec.lake_del_flag,
     0) = 0
AND ec.inp_emr_content_plain_text ~* '(pta|child|ecog|asa|凝血酶原活动度|肝功能|麻醉|病灶|消融|气胸|出血|感染|脏器|直径|最大径)'
) d
) n
) ec
ON m.SOURCE_ENCOUNTER_ID_NUM = ec.encounter_id
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    COALESCE(E.ABLT_ORG_INJ_FLAG,
     '98176') AS ABLT_ORG_INJ_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR E
ON B.PROCEDURE_ID = E.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = E.HOSP_SCOPE_SOID
AND B.SYS_SOID = E.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.ABLT_ORG_INJ_FLAG AS ABLT_ORG_INJ_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f

SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175' AND TARGET_ROWS.ABLT_ORG_INJ_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034555_1 肿瘤消融治疗人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_trt_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_AT AS PROCEDURE_AT
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034563_1 肿瘤消融严重感染人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034563_1 (肿瘤消融严重感染人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_severe_inf_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034563_1 (肿瘤消融严重感染人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1 AND DWS_THR_ABLT_TRT_D.ABLT_SEVERE_INF_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034563_1 (肿瘤消融严重感染人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175' AND TUM_ABLAT_QCTAG_TRT_RPT.ABLT_SEV_INF_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034563_1 (肿瘤消融严重感染人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR AS (
SELECT
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    10} 限定同句近邻（句号/分号/逗号均为截断），避免全文任一「无」字误杀真阳性
WHEN MAX(
CASE 
WHEN (m.PROCEDURE_AT IS NULL 
OR ec.created_at IS NULL 
OR ec.created_at >= m.PROCEDURE_AT)
AND ec.inp_emr_content_plain_text ~ '(严重感染|脓毒症|感染性休克)'
AND ec.inp_emr_content_plain_text !~ '(无|未见|未出现|未发生|排除|不考虑|否认)[^。；，,
    ]{0,
    10}(严重感染|脓毒症|感染性休克)'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ABLT_SEV_INF_FLAG
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
FROM '((计划|拟)[^0-9]{0,
    20}[0-9]{1,
    3}…)') 有两处硬伤：
    20} 会跨过日期前缀，
INNER JOIN (
SELECT
n.encounter_id,
n.created_at,
n.inp_emr_content_plain_text,
CASE 
WHEN n.plan_raw BETWEEN 1 
AND 20 
THEN n.plan_raw 
END AS plan_qty,
CASE 
WHEN n.compl_raw BETWEEN 0 
AND 20 
THEN n.compl_raw 
END AS compl_qty,
CASE
WHEN n.size_frag IS NULL 
THEN NULL
WHEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END BETWEEN 0.1 
AND 30
THEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END
END AS tum_size_cm
FROM (
SELECT
d.encounter_id,
d.created_at,
d.inp_emr_content_plain_text,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((计划|拟)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS plan_raw,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((完成|完全)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS compl_raw,
SUBSTRING(d.dt 
FROM '((最大径|最大直径|直径|病灶大小|肿块大小|结节大小|肿瘤大小|包块大小|大小约|大小)[^0-9。；\x3b\n]{0,
    12}?[0-9]{1,
    3}(\.[0-9]{1,
    2})?\s*(mm|cm|毫米|厘米)?)') AS size_frag
FROM (
SELECT
ec.encounter_id,
ec.created_at,
ec.inp_emr_content_plain_text,
REGEXP_REPLACE(
REGEXP_REPLACE(ec.inp_emr_content_plain_text,
'[0-9]{2,
    4}\s*[-/.年]\s*[0-9]{1,
    2}\s*[-/.月]\s*[0-9]{1,
    2}\s*日?|[0-9]{1,
    2}\s*月\s*[0-9]{1,
    2}\s*日|[0-9]{1,
    2}:[0-9]{2}(:[0-9]{2})?',
' ',
     'g'),
'大小便失禁|大小便|二便|大小失禁',
     ' ',
     'g') AS dt
FROM ods_win60.inpatient_emr_content ec
WHERE
COALESCE(ec.lake_del_flag,
     0) = 0
AND ec.inp_emr_content_plain_text ~* '(pta|child|ecog|asa|凝血酶原活动度|肝功能|麻醉|病灶|消融|气胸|出血|感染|脏器|直径|最大径)'
) d
) n
) ec
ON m.SOURCE_ENCOUNTER_ID_NUM = ec.encounter_id
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    COALESCE(E.ABLT_SEV_INF_FLAG,
     '98176') AS ABLT_SEV_INF_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR E
ON B.PROCEDURE_ID = E.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = E.HOSP_SCOPE_SOID
AND B.SYS_SOID = E.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.ABLT_SEV_INF_FLAG AS ABLT_SEV_INF_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f

SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175' AND TARGET_ROWS.ABLT_SEV_INF_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034555_1 肿瘤消融治疗人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_trt_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_AT AS PROCEDURE_AT
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034564_1 肿瘤消融术后30天死亡人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034564_1 (肿瘤消融术后30天死亡人次)
-- 表名：ads_inp_ablt_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_death_30d_cnt) molecule_value from ads_inp_ablt_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034564_1 (肿瘤消融术后30天死亡人次)
-- 表名：DWS_INP_ABLT_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_D.ABLT_FOLLOWUP_RECORD_FLAG = 1 AND DWS_INP_ABLT_FUP_D.FUP_WINDOW_30D_FLAG = 1 AND DWS_INP_ABLT_FUP_D.DEATH_30D_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_D DWS_INP_ABLT_FUP_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034564_1 (肿瘤消融术后30天死亡人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FOLLOWUP.ABLT_FUP_REC_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.FUP_30D_WIN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.DEATH_30D_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FOLLOWUP TUM_ABLAT_QCTAG_FOLLOWUP
WHERE TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FOLLOWUP.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034564_1 (肿瘤消融术后30天死亡人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec
WHERE ec.encounter_id = ie.encounter_id
AND COALESCE(ec.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END AS FOLLOWUP_AT,
    COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') AS FOLLOWUP_TEXT
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU AS (
SELECT
    F.ENCOUNTER_ID AS ENCOUNTER_ID,
    F.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    F.SYS_SOID AS SYS_SOID,
    MAX(F.FOLLOWUP_AT) AS FOLLOWUP_AT,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ABLT_FUP_REC_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '30 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_30D_WIN_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '30 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS DEATH_30D_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU F
GROUP BY
F.ENCOUNTER_ID,
F.HOSP_SCOPE_SOID,
F.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    F.FOLLOWUP_AT AS FOLLOWUP_AT,
    COALESCE(F.ABLT_FUP_REC_FLAG,
     '98176') AS ABLT_FUP_REC_FLAG,
    COALESCE(F.FUP_30D_WIN_FLAG,
     '98176') AS FUP_30D_WIN_FLAG,
    COALESCE(F.DEATH_30D_FLAG,
     '98176') AS DEATH_30D_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU F
ON B.ENCOUNTER_ID = F.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = F.HOSP_SCOPE_SOID
AND B.SYS_SOID = F.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.ABLT_FUP_REC_FLAG AS ABLT_FUP_REC_FLAG,
    f.FUP_30D_WIN_FLAG AS FUP_30D_WIN_FLAG,
    f.DEATH_30D_FLAG AS DEATH_30D_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_REC_FLAG = '98175' AND TARGET_ROWS.FUP_30D_WIN_FLAG = '98175' AND TARGET_ROWS.DEATH_30D_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FOLLOWUP_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FOLLOWUP_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034565_1 肿瘤消融术后满30天应随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034565_1 (肿瘤消融术后满30天应随访人次)
-- 表名：ads_inp_ablt_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_fup_sch_30d_cnt) molecule_value from ads_inp_ablt_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034565_1 (肿瘤消融术后满30天应随访人次)
-- 表名：DWS_INP_ABLT_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_SCH_D.ABLT_FOLLOWUP_PLAN_FLAG = 1 AND DWS_INP_ABLT_FUP_SCH_D.FUP_WINDOW_30D_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_SCH_D DWS_INP_ABLT_FUP_SCH_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_SCH_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034565_1 (肿瘤消融术后满30天应随访人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FU_PLAN.ABLT_FUP_PLAN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FU_PLAN.FU_WIN_30D_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FU_PLAN TUM_ABLAT_QCTAG_FU_PLAN
WHERE TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FU_PLAN.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034565_1 (肿瘤消融术后满30天应随访人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    pp.visit_date::TIMESTAMP AS PLAN_AT
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN AS (
SELECT
    P.ENCOUNTER_ID AS ENCOUNTER_ID,
    P.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    P.SYS_SOID AS SYS_SOID,
    MAX(P.PLAN_AT) AS FU_PLAN_AT,
    '98175' AS ABLT_FUP_PLAN_FLAG,
    CASE
WHEN P.PROCEDURE_AT + INTERVAL '30 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_30D_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU P
GROUP BY
P.ENCOUNTER_ID,
P.HOSP_SCOPE_SOID,
P.SYS_SOID,
P.PROCEDURE_AT
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    P.FU_PLAN_AT AS FU_PLAN_AT,
    P.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    P.FU_WIN_30D_FLAG AS FU_WIN_30D_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE B
INNER JOIN TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN P
ON B.ENCOUNTER_ID = P.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = P.HOSP_SCOPE_SOID
AND B.SYS_SOID = P.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    f.FU_WIN_30D_FLAG AS FU_WIN_30D_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_PLAN_FLAG = '98175' AND TARGET_ROWS.FU_WIN_30D_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FU_PLAN_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FU_PLAN_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034566_1 肿瘤消融术后6个月随访完成人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034566_1 (肿瘤消融术后6个月随访完成人次)
-- 表名：ads_inp_ablt_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_fup_done_6m_cnt) molecule_value from ads_inp_ablt_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034566_1 (肿瘤消融术后6个月随访完成人次)
-- 表名：DWS_INP_ABLT_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_D.ABLT_FOLLOWUP_RECORD_FLAG = 1 AND DWS_INP_ABLT_FUP_D.FUP_WINDOW_6M_FLAG = 1 AND DWS_INP_ABLT_FUP_D.FUP_DONE_6M_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_D DWS_INP_ABLT_FUP_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034566_1 (肿瘤消融术后6个月随访完成人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FOLLOWUP.ABLT_FUP_REC_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.FUP_6M_WIN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.SURV_6M_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FOLLOWUP TUM_ABLAT_QCTAG_FOLLOWUP
WHERE TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FOLLOWUP.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034566_1 (肿瘤消融术后6个月随访完成人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec
WHERE ec.encounter_id = ie.encounter_id
AND COALESCE(ec.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END AS FOLLOWUP_AT,
    COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') AS FOLLOWUP_TEXT
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU AS (
SELECT
    F.ENCOUNTER_ID AS ENCOUNTER_ID,
    F.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    F.SYS_SOID AS SYS_SOID,
    MAX(F.FOLLOWUP_AT) AS FOLLOWUP_AT,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ABLT_FUP_REC_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '30 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '183 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_6M_WIN_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '183 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176'
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '30 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '183 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS SURV_6M_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU F
GROUP BY
F.ENCOUNTER_ID,
F.HOSP_SCOPE_SOID,
F.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    F.FOLLOWUP_AT AS FOLLOWUP_AT,
    COALESCE(F.ABLT_FUP_REC_FLAG,
     '98176') AS ABLT_FUP_REC_FLAG,
    COALESCE(F.FUP_6M_WIN_FLAG,
     '98176') AS FUP_6M_WIN_FLAG,
    COALESCE(F.SURV_6M_FLAG,
     '98176') AS SURV_6M_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU F
ON B.ENCOUNTER_ID = F.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = F.HOSP_SCOPE_SOID
AND B.SYS_SOID = F.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.ABLT_FUP_REC_FLAG AS ABLT_FUP_REC_FLAG,
    f.FUP_6M_WIN_FLAG AS FUP_6M_WIN_FLAG,
    f.SURV_6M_FLAG AS SURV_6M_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_REC_FLAG = '98175' AND TARGET_ROWS.FUP_6M_WIN_FLAG = '98175' AND TARGET_ROWS.SURV_6M_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FOLLOWUP_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FOLLOWUP_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034567_1 肿瘤消融术后满6个月应随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034567_1 (肿瘤消融术后满6个月应随访人次)
-- 表名：ads_inp_ablt_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_fup_sch_6m_cnt) molecule_value from ads_inp_ablt_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034567_1 (肿瘤消融术后满6个月应随访人次)
-- 表名：DWS_INP_ABLT_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_SCH_D.ABLT_FOLLOWUP_PLAN_FLAG = 1 AND DWS_INP_ABLT_FUP_SCH_D.FUP_WINDOW_6M_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_SCH_D DWS_INP_ABLT_FUP_SCH_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_SCH_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034567_1 (肿瘤消融术后满6个月应随访人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FU_PLAN.ABLT_FUP_PLAN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FU_PLAN.FU_WIN_6M_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FU_PLAN TUM_ABLAT_QCTAG_FU_PLAN
WHERE TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FU_PLAN.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034567_1 (肿瘤消融术后满6个月应随访人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    pp.visit_date::TIMESTAMP AS PLAN_AT
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN AS (
SELECT
    P.ENCOUNTER_ID AS ENCOUNTER_ID,
    P.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    P.SYS_SOID AS SYS_SOID,
    MAX(P.PLAN_AT) AS FU_PLAN_AT,
    '98175' AS ABLT_FUP_PLAN_FLAG,
    CASE
WHEN P.PROCEDURE_AT + INTERVAL '183 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_6M_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU P
GROUP BY
P.ENCOUNTER_ID,
P.HOSP_SCOPE_SOID,
P.SYS_SOID,
P.PROCEDURE_AT
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    P.FU_PLAN_AT AS FU_PLAN_AT,
    P.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    P.FU_WIN_6M_FLAG AS FU_WIN_6M_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE B
INNER JOIN TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN P
ON B.ENCOUNTER_ID = P.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = P.HOSP_SCOPE_SOID
AND B.SYS_SOID = P.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    f.FU_WIN_6M_FLAG AS FU_WIN_6M_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_PLAN_FLAG = '98175' AND TARGET_ROWS.FU_WIN_6M_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FU_PLAN_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FU_PLAN_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034570_1 肿瘤消融术后2年随访完成人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034570_1 (肿瘤消融术后2年随访完成人次)
-- 表名：ads_inp_ablt_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_fup_done_2y_cnt) molecule_value from ads_inp_ablt_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034570_1 (肿瘤消融术后2年随访完成人次)
-- 表名：DWS_INP_ABLT_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_D.ABLT_FOLLOWUP_RECORD_FLAG = 1 AND DWS_INP_ABLT_FUP_D.FUP_WINDOW_2Y_FLAG = 1 AND DWS_INP_ABLT_FUP_D.FUP_DONE_2Y_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_D DWS_INP_ABLT_FUP_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034570_1 (肿瘤消融术后2年随访完成人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FOLLOWUP.ABLT_FUP_REC_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.FUP_2Y_WIN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.SURV_2Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FOLLOWUP TUM_ABLAT_QCTAG_FOLLOWUP
WHERE TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FOLLOWUP.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034570_1 (肿瘤消融术后2年随访完成人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec
WHERE ec.encounter_id = ie.encounter_id
AND COALESCE(ec.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END AS FOLLOWUP_AT,
    COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') AS FOLLOWUP_TEXT
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU AS (
SELECT
    F.ENCOUNTER_ID AS ENCOUNTER_ID,
    F.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    F.SYS_SOID AS SYS_SOID,
    MAX(F.FOLLOWUP_AT) AS FOLLOWUP_AT,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ABLT_FUP_REC_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '365 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '730 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_2Y_WIN_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '730 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176'
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '365 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '730 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS SURV_2Y_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU F
GROUP BY
F.ENCOUNTER_ID,
F.HOSP_SCOPE_SOID,
F.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    F.FOLLOWUP_AT AS FOLLOWUP_AT,
    COALESCE(F.ABLT_FUP_REC_FLAG,
     '98176') AS ABLT_FUP_REC_FLAG,
    COALESCE(F.FUP_2Y_WIN_FLAG,
     '98176') AS FUP_2Y_WIN_FLAG,
    COALESCE(F.SURV_2Y_FLAG,
     '98176') AS SURV_2Y_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU F
ON B.ENCOUNTER_ID = F.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = F.HOSP_SCOPE_SOID
AND B.SYS_SOID = F.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.ABLT_FUP_REC_FLAG AS ABLT_FUP_REC_FLAG,
    f.FUP_2Y_WIN_FLAG AS FUP_2Y_WIN_FLAG,
    f.SURV_2Y_FLAG AS SURV_2Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_REC_FLAG = '98175' AND TARGET_ROWS.FUP_2Y_WIN_FLAG = '98175' AND TARGET_ROWS.SURV_2Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FOLLOWUP_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FOLLOWUP_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034571_1 肿瘤消融术后满2年应随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034571_1 (肿瘤消融术后满2年应随访人次)
-- 表名：ads_inp_ablt_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_fup_sch_2y_cnt) molecule_value from ads_inp_ablt_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034571_1 (肿瘤消融术后满2年应随访人次)
-- 表名：DWS_INP_ABLT_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_SCH_D.ABLT_FOLLOWUP_PLAN_FLAG = 1 AND DWS_INP_ABLT_FUP_SCH_D.FUP_WINDOW_2Y_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_SCH_D DWS_INP_ABLT_FUP_SCH_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_SCH_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034571_1 (肿瘤消融术后满2年应随访人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FU_PLAN.ABLT_FUP_PLAN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FU_PLAN.FU_WIN_2Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FU_PLAN TUM_ABLAT_QCTAG_FU_PLAN
WHERE TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FU_PLAN.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034571_1 (肿瘤消融术后满2年应随访人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    pp.visit_date::TIMESTAMP AS PLAN_AT
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN AS (
SELECT
    P.ENCOUNTER_ID AS ENCOUNTER_ID,
    P.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    P.SYS_SOID AS SYS_SOID,
    MAX(P.PLAN_AT) AS FU_PLAN_AT,
    '98175' AS ABLT_FUP_PLAN_FLAG,
    CASE
WHEN P.PROCEDURE_AT + INTERVAL '730 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_2Y_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU P
GROUP BY
P.ENCOUNTER_ID,
P.HOSP_SCOPE_SOID,
P.SYS_SOID,
P.PROCEDURE_AT
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    P.FU_PLAN_AT AS FU_PLAN_AT,
    P.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    P.FU_WIN_2Y_FLAG AS FU_WIN_2Y_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE B
INNER JOIN TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN P
ON B.ENCOUNTER_ID = P.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = P.HOSP_SCOPE_SOID
AND B.SYS_SOID = P.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    f.FU_WIN_2Y_FLAG AS FU_WIN_2Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_PLAN_FLAG = '98175' AND TARGET_ROWS.FU_WIN_2Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FU_PLAN_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FU_PLAN_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034572_1 肿瘤消融术后3年随访完成人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034572_1 (肿瘤消融术后3年随访完成人次)
-- 表名：ads_inp_ablt_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_fup_done_3y_cnt) molecule_value from ads_inp_ablt_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034572_1 (肿瘤消融术后3年随访完成人次)
-- 表名：DWS_INP_ABLT_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_D.ABLT_FOLLOWUP_RECORD_FLAG = 1 AND DWS_INP_ABLT_FUP_D.FUP_WINDOW_3Y_FLAG = 1 AND DWS_INP_ABLT_FUP_D.FUP_DONE_3Y_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_D DWS_INP_ABLT_FUP_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034572_1 (肿瘤消融术后3年随访完成人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FOLLOWUP.ABLT_FUP_REC_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.FUP_3Y_WIN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.SURV_3Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FOLLOWUP TUM_ABLAT_QCTAG_FOLLOWUP
WHERE TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FOLLOWUP.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034572_1 (肿瘤消融术后3年随访完成人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec
WHERE ec.encounter_id = ie.encounter_id
AND COALESCE(ec.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END AS FOLLOWUP_AT,
    COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') AS FOLLOWUP_TEXT
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU AS (
SELECT
    F.ENCOUNTER_ID AS ENCOUNTER_ID,
    F.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    F.SYS_SOID AS SYS_SOID,
    MAX(F.FOLLOWUP_AT) AS FOLLOWUP_AT,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ABLT_FUP_REC_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '730 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1095 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_3Y_WIN_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1095 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176'
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '730 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1095 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS SURV_3Y_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU F
GROUP BY
F.ENCOUNTER_ID,
F.HOSP_SCOPE_SOID,
F.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    F.FOLLOWUP_AT AS FOLLOWUP_AT,
    COALESCE(F.ABLT_FUP_REC_FLAG,
     '98176') AS ABLT_FUP_REC_FLAG,
    COALESCE(F.FUP_3Y_WIN_FLAG,
     '98176') AS FUP_3Y_WIN_FLAG,
    COALESCE(F.SURV_3Y_FLAG,
     '98176') AS SURV_3Y_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU F
ON B.ENCOUNTER_ID = F.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = F.HOSP_SCOPE_SOID
AND B.SYS_SOID = F.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.ABLT_FUP_REC_FLAG AS ABLT_FUP_REC_FLAG,
    f.FUP_3Y_WIN_FLAG AS FUP_3Y_WIN_FLAG,
    f.SURV_3Y_FLAG AS SURV_3Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_REC_FLAG = '98175' AND TARGET_ROWS.FUP_3Y_WIN_FLAG = '98175' AND TARGET_ROWS.SURV_3Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FOLLOWUP_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FOLLOWUP_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034573_1 肿瘤消融术后满3年应随访人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034573_1 (肿瘤消融术后满3年应随访人次)
-- 表名：ads_inp_ablt_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_fup_sch_3y_cnt) molecule_value from ads_inp_ablt_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034573_1 (肿瘤消融术后满3年应随访人次)
-- 表名：DWS_INP_ABLT_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_SCH_D.ABLT_FOLLOWUP_PLAN_FLAG = 1 AND DWS_INP_ABLT_FUP_SCH_D.FUP_WINDOW_3Y_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_SCH_D DWS_INP_ABLT_FUP_SCH_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_SCH_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034573_1 (肿瘤消融术后满3年应随访人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FU_PLAN.ABLT_FUP_PLAN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FU_PLAN.FU_WIN_3Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FU_PLAN TUM_ABLAT_QCTAG_FU_PLAN
WHERE TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FU_PLAN.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034573_1 (肿瘤消融术后满3年应随访人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    pp.visit_date::TIMESTAMP AS PLAN_AT
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN AS (
SELECT
    P.ENCOUNTER_ID AS ENCOUNTER_ID,
    P.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    P.SYS_SOID AS SYS_SOID,
    MAX(P.PLAN_AT) AS FU_PLAN_AT,
    '98175' AS ABLT_FUP_PLAN_FLAG,
    CASE
WHEN P.PROCEDURE_AT + INTERVAL '1095 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_3Y_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU P
GROUP BY
P.ENCOUNTER_ID,
P.HOSP_SCOPE_SOID,
P.SYS_SOID,
P.PROCEDURE_AT
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    P.FU_PLAN_AT AS FU_PLAN_AT,
    P.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    P.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE B
INNER JOIN TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN P
ON B.ENCOUNTER_ID = P.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = P.HOSP_SCOPE_SOID
AND B.SYS_SOID = P.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    f.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_PLAN_FLAG = '98175' AND TARGET_ROWS.FU_WIN_3Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FU_PLAN_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FU_PLAN_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034574_1 肿瘤消融术后5年随访完成人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034574_1 (肿瘤消融术后5年随访完成人次)
-- 表名：ads_inp_ablt_fup_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_fup_done_5y_cnt) molecule_value from ads_inp_ablt_fup_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034574_1 (肿瘤消融术后5年随访完成人次)
-- 表名：DWS_INP_ABLT_FUP_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_D.ABLT_FOLLOWUP_RECORD_FLAG = 1 AND DWS_INP_ABLT_FUP_D.FUP_WINDOW_5Y_FLAG = 1 AND DWS_INP_ABLT_FUP_D.FUP_DONE_5Y_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_D DWS_INP_ABLT_FUP_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_D.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034574_1 (肿瘤消融术后5年随访完成人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FOLLOWUP.ABLT_FUP_REC_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.FUP_5Y_WIN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FOLLOWUP.SURV_5Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FOLLOWUP TUM_ABLAT_QCTAG_FOLLOWUP
WHERE TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FOLLOWUP.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FOLLOWUP.FOLLOWUP_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034574_1 (肿瘤消融术后5年随访完成人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FOLLOWUP 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec
WHERE ec.encounter_id = ie.encounter_id
AND COALESCE(ec.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END AS FOLLOWUP_AT,
    COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') AS FOLLOWUP_TEXT
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU AS (
SELECT
    F.ENCOUNTER_ID AS ENCOUNTER_ID,
    F.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    F.SYS_SOID AS SYS_SOID,
    MAX(F.FOLLOWUP_AT) AS FOLLOWUP_AT,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ABLT_FUP_REC_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '1095 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1826 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS FUP_5Y_WIN_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1826 days'
AND F.FOLLOWUP_TEXT ~ '(死亡|病故|去世)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176'
WHEN MAX(
CASE 
WHEN F.FOLLOWUP_AT > F.PROCEDURE_AT + INTERVAL '1095 days'
AND F.FOLLOWUP_AT <= F.PROCEDURE_AT + INTERVAL '1826 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS SURV_5Y_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_02_FU F
GROUP BY
F.ENCOUNTER_ID,
F.HOSP_SCOPE_SOID,
F.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL AS (
SELECT
    F.FOLLOWUP_AT AS FOLLOWUP_AT,
    COALESCE(F.ABLT_FUP_REC_FLAG,
     '98176') AS ABLT_FUP_REC_FLAG,
    COALESCE(F.FUP_5Y_WIN_FLAG,
     '98176') AS FUP_5Y_WIN_FLAG,
    COALESCE(F.SURV_5Y_FLAG,
     '98176') AS SURV_5Y_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_FOLLOWUP_04_FU F
ON B.ENCOUNTER_ID = F.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = F.HOSP_SCOPE_SOID
AND B.SYS_SOID = F.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FOLLOWUP_AT AS FOLLOWUP_AT,
    f.ABLT_FUP_REC_FLAG AS ABLT_FUP_REC_FLAG,
    f.FUP_5Y_WIN_FLAG AS FUP_5Y_WIN_FLAG,
    f.SURV_5Y_FLAG AS SURV_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FOLLOWUP_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_REC_FLAG = '98175' AND TARGET_ROWS.FUP_5Y_WIN_FLAG = '98175' AND TARGET_ROWS.SURV_5Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FOLLOWUP_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FOLLOWUP_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FOLLOWUP_AT BETWEEN @kssj AND @jssj;
```

## HSI03034575_1 肿瘤消融术后满5年应随访人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034575_1 (肿瘤消融术后满5年应随访人次)
-- 表名：ads_inp_ablt_fup_sch_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_fup_sch_5y_cnt) molecule_value from ads_inp_ablt_fup_sch_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034575_1 (肿瘤消融术后满5年应随访人次)
-- 表名：DWS_INP_ABLT_FUP_SCH_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_INP_ABLT_FUP_SCH_D.ABLT_FOLLOWUP_PLAN_FLAG = 1 AND DWS_INP_ABLT_FUP_SCH_D.FUP_WINDOW_5Y_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_INP_ABLT_FUP_SCH_D DWS_INP_ABLT_FUP_SCH_D
LEFT JOIN ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_THR_ABLT_TRT_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_THR_ABLT_TRT_D.ENCOUNTER_ID
   AND DWS_INP_ABLT_FUP_SCH_D.PROCEDURE_ID = DWS_THR_ABLT_TRT_D.PROCEDURE_ID
   AND DWS_THR_ABLT_TRT_D.IS_DEL = 0
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_INP_ABLT_FUP_SCH_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_INP_ABLT_FUP_SCH_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_INP_ABLT_FUP_SCH_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_INP_ABLT_FUP_SCH_D.IS_DEL = 0
  AND DWS_INP_ABLT_FUP_SCH_D.SCHEDULED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034575_1 (肿瘤消融术后满5年应随访人次)
-- 数据来源：从 DWS 表 DWS_INP_ABLT_FUP_SCH_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_FU_PLAN.ABLT_FUP_PLAN_FLAG = '98175' AND TUM_ABLAT_QCTAG_FU_PLAN.FU_WIN_5Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_FU_PLAN TUM_ABLAT_QCTAG_FU_PLAN
WHERE TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT IS NOT NULL AND TRIM(CAST(TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT AS TEXT)) <> ''
  AND TUM_ABLAT_QCTAG_FU_PLAN.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_FU_PLAN.FU_PLAN_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034575_1 (肿瘤消融术后满5年应随访人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_FU_PLAN 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN AS (
SELECT
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    MIN(
CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END) AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    ie.biz_role_id AS BIZ_ROLE_ID_NUM
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_plan_patient pp
WHERE pp.biz_patid = ie.biz_role_id
AND pp.is_delete = 0

)
OR EXISTS (
SELECT 1 
FROM ods_sf.p_visit_record vr
WHERE vr.biz_patid = ie.biz_role_id
AND vr.is_delete = 0

)
OR EXISTS (
SELECT 1
FROM ods_sf.p_visit_plan_patient pp_sp
INNER JOIN ods_sf.p_specialized_plan sp
ON pp_sp.plan_code = sp.plan_code
WHERE pp_sp.biz_patid = ie.biz_role_id
AND pp_sp.is_delete = 0

)
)
GROUP BY
ie.encounter_id,
ie.source_hospital_area_id,
ie.hospital_soid,
hos.id,
org.id,
ie.biz_role_id
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU AS (
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    pp.visit_date::TIMESTAMP AS PLAN_AT
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
AND ie.lake_del_flag = 0
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = m.BIZ_ROLE_ID_NUM
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE 会把整条计划行连坐删掉（RAD:537 的 `vr.id IS NULL 
OR ...`
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND NOT (
COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') ~* '(高血压|糖尿病|冠心病|慢阻肺|脑卒中|高血脂|痛风|甲亢|甲减|慢乙肝|肺结核|孕产|产前|产后|儿童保健|儿保|重性精神|精神分裂|艾滋|体检)'
AND COALESCE(NULLIF(pp.plan_name,
     ''),
     sp.plan_name,
     '') !~* '(消融|射频|微波|冷冻|氩氦|肿瘤|癌|占位|结节|介入|RFA|MWA)'
)
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
m.PROCEDURE_AT,
CASE
WHEN CAST(COALESCE(vr.exec_status,
     pp.exec_status) AS VARCHAR) ~ '^1(\.0+)?$'
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)
END,
COALESCE(vr.exec_status,
     pp.exec_status),
COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     ''),
pp.visit_date,
pp.plan_patient_code,
pp.exec_status
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN AS (
SELECT
    P.ENCOUNTER_ID AS ENCOUNTER_ID,
    P.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    P.SYS_SOID AS SYS_SOID,
    MAX(P.PLAN_AT) AS FU_PLAN_AT,
    '98175' AS ABLT_FUP_PLAN_FLAG,
    CASE
WHEN P.PROCEDURE_AT + INTERVAL '1826 days' <= CURRENT_DATE 
THEN '98175'
ELSE '98176'
END AS FU_WIN_5Y_FLAG
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_02_FU P
GROUP BY
P.ENCOUNTER_ID,
P.HOSP_SCOPE_SOID,
P.SYS_SOID,
P.PROCEDURE_AT
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_MAIN m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL AS (
SELECT
    P.FU_PLAN_AT AS FU_PLAN_AT,
    P.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    P.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_01_BASE B
INNER JOIN TMP_TUM_ABLAT_QCTAG_FU_PLAN_04_PLAN P
ON B.ENCOUNTER_ID = P.ENCOUNTER_ID
AND B.HOSP_SCOPE_SOID = P.HOSP_SCOPE_SOID
AND B.SYS_SOID = P.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.FU_PLAN_AT AS FU_PLAN_AT,
    f.ABLT_FUP_PLAN_FLAG AS ABLT_FUP_PLAN_FLAG,
    f.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_FU_PLAN_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLT_FUP_PLAN_FLAG = '98175' AND TARGET_ROWS.FU_WIN_5Y_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.FU_PLAN_AT IS NOT NULL
  AND TRIM(CAST(TARGET_ROWS.FU_PLAN_AT AS TEXT)) <> ''
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.FU_PLAN_AT BETWEEN @kssj AND @jssj;
```

## HSI03034576_1 肿瘤消融治疗出院占用总床日数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034576_1 (肿瘤消融治疗出院占用总床日数)
-- 表名：ads_inp_ablt_dis_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_hospital_stay_days) molecule_value from ads_inp_ablt_dis_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034576_1 (肿瘤消融治疗出院占用总床日数)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1 AND DWS_THR_ABLT_TRT_D.ABLT_ENCOUNTER_ANCHOR_FLAG = 1
            THEN COALESCE(DWS_THR_ABLT_TRT_D.HOSPITAL_STAY_DAYS, 0) ELSE 0
        END
    )::NUMERIC(19,4) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.HOSPITAL_KEY = DWS_INP_ENCOUNTER_D.HOSPITAL_KEY
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034576_1 (肿瘤消融治疗出院占用总床日数)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175' AND TUM_ABLAT_QCTAG_TRT_RPT.ABLT_ENC_ANCHOR_FLAG = '98175'
            THEN COALESCE(TUM_ABLAT_QCTAG_TRT_RPT.HOSPITAL_STAY_DAYS, 0) ELSE 0
        END
    )::NUMERIC(19,4) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034576_1 (肿瘤消融治疗出院占用总床日数)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_00_ENC_CNT AS (
SELECT
    e.ENCOUNTER_ID AS ENCOUNTER_ID,
    e.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    e.SYS_SOID AS SYS_SOID,
    CAST(MIN(surg.regoptid) AS VARCHAR) AS FIRST_PROCEDURE_ID
FROM (
SELECT DISTINCT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
) e
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(e.ENCOUNTER_ID AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
GROUP BY
e.ENCOUNTER_ID,
e.HOSP_SCOPE_SOID,
e.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_ID AS PROCEDURE_ID,
    enc_cnt.FIRST_PROCEDURE_ID AS FIRST_PROCEDURE_ID,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE
WHEN ie.discharged_from_hospital_at IS NOT NULL
AND ie.first_admitted_to_ward_at IS NOT NULL
THEN ROUND(CAST(EXTRACT(EPOCH 
FROM ie.discharged_from_hospital_at - ie.first_admitted_to_ward_at) / 86400.0 AS NUMERIC),
     2)
ELSE NULL::NUMERIC
END AS HOSPITAL_STAY_DAYS
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_00_ENC_CNT enc_cnt
ON enc_cnt.ENCOUNTER_ID = m.ENCOUNTER_ID
AND enc_cnt.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND enc_cnt.SYS_SOID = m.SYS_SOID
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    '98175' AS ABLAT_TREAT_FLAG,
    B.DISCHARGE_AT AS DISCHARGE_AT,
    B.HOSPITAL_STAY_DAYS AS HOSPITAL_STAY_DAYS,
    CASE
WHEN B.PROCEDURE_ID = B.FIRST_PROCEDURE_ID 
THEN '98175'
ELSE '98176'
END AS ABLT_ENC_ANCHOR_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
),
TARGET_ROWS AS (
SELECT
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.HOSPITAL_STAY_DAYS AS HOSPITAL_STAY_DAYS,
    f.ABLT_ENC_ANCHOR_FLAG AS ABLT_ENC_ANCHOR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175' AND TARGET_ROWS.ABLT_ENC_ANCHOR_FLAG = '98175'
            THEN COALESCE(TARGET_ROWS.HOSPITAL_STAY_DAYS, 0) ELSE 0
        END
    )::NUMERIC(19,4) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034555_1 肿瘤消融治疗人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_trt_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034555_1 (肿瘤消融治疗人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_AT AS PROCEDURE_AT
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034578_1 甲状腺良性肿瘤消融治疗人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034578_1 (甲状腺良性肿瘤消融治疗人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_thy_benign_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034578_1 (甲状腺良性肿瘤消融治疗人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1 AND DWS_THR_ABLT_TRT_D.THY_BENIGN_TUMOR_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034578_1 (甲状腺良性肿瘤消融治疗人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175' AND TUM_ABLAT_QCTAG_TRT_RPT.THY_BENI_TUM_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034578_1 (甲状腺良性肿瘤消融治疗人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_03_DX AS (
SELECT
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE
WHEN MAX(
CASE 
WHEN CAST(dx.diagnosis_code AS VARCHAR) LIKE 'D34%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'D34%'
OR dx.diagnosis_desc LIKE '%甲状腺%良性%'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS THY_BENI_TUM_FLAG
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.SOURCE_ENCOUNTER_ID_NUM = dx.encounter_id
AND dx.diagnosis_pri_sec_code = 98451
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    COALESCE(D.THY_BENI_TUM_FLAG,
     '98176') AS THY_BENI_TUM_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_03_DX D
ON B.PROCEDURE_ID = D.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = D.HOSP_SCOPE_SOID
AND B.SYS_SOID = D.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.THY_BENI_TUM_FLAG AS THY_BENI_TUM_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175' AND TARGET_ROWS.THY_BENI_TUM_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034579_1 甲状腺良恶性肿瘤消融治疗人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034579_1 (甲状腺良恶性肿瘤消融治疗人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_thy_all_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034579_1 (甲状腺良恶性肿瘤消融治疗人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1 AND (DWS_THR_ABLT_TRT_D.THY_BENIGN_TUMOR_FLAG = 1 OR DWS_THR_ABLT_TRT_D.THY_MALIGNANT_TUMOR_FLAG = 1)
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034579_1 (甲状腺良恶性肿瘤消融治疗人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175' AND (TUM_ABLAT_QCTAG_TRT_RPT.THY_BENI_TUM_FLAG = '98175' OR TUM_ABLAT_QCTAG_TRT_RPT.THY_MALI_TUM_FLAG = '98175')
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034579_1 (甲状腺良恶性肿瘤消融治疗人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_03_DX AS (
SELECT
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE
WHEN MAX(
CASE 
WHEN CAST(dx.diagnosis_code AS VARCHAR) LIKE 'D34%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'D34%'
OR dx.diagnosis_desc LIKE '%甲状腺%良性%'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS THY_BENI_TUM_FLAG,
    CASE
WHEN MAX(
CASE 
WHEN CAST(dx.diagnosis_code AS VARCHAR) LIKE 'C73%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'C73%'
OR dx.diagnosis_desc LIKE '%甲状腺%恶性%'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS THY_MALI_TUM_FLAG
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.SOURCE_ENCOUNTER_ID_NUM = dx.encounter_id
AND dx.diagnosis_pri_sec_code = 98451
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    COALESCE(D.THY_BENI_TUM_FLAG,
     '98176') AS THY_BENI_TUM_FLAG,
    COALESCE(D.THY_MALI_TUM_FLAG,
     '98176') AS THY_MALI_TUM_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_03_DX D
ON B.PROCEDURE_ID = D.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = D.HOSP_SCOPE_SOID
AND B.SYS_SOID = D.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.THY_BENI_TUM_FLAG AS THY_BENI_TUM_FLAG,
    f.THY_MALI_TUM_FLAG AS THY_MALI_TUM_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175' AND (TARGET_ROWS.THY_BENI_TUM_FLAG = '98175' OR TARGET_ROWS.THY_MALI_TUM_FLAG = '98175')
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034580_1 小于2cm甲状腺良性肿瘤消融治疗人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034580_1 (小于2cm甲状腺良性肿瘤消融治疗人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_thy_benign_2cm_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034580_1 (小于2cm甲状腺良性肿瘤消融治疗人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1 AND DWS_THR_ABLT_TRT_D.THY_BENIGN_TUMOR_FLAG = 1 AND DWS_THR_ABLT_TRT_D.TUMOR_LT_2CM_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034580_1 (小于2cm甲状腺良性肿瘤消融治疗人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175' AND TUM_ABLAT_QCTAG_TRT_RPT.THY_BENI_TUM_FLAG = '98175' AND TUM_ABLAT_QCTAG_TRT_RPT.TUM_LT_2CM_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034580_1 (小于2cm甲状腺良性肿瘤消融治疗人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_03_DX AS (
SELECT
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE
WHEN MAX(
CASE 
WHEN CAST(dx.diagnosis_code AS VARCHAR) LIKE 'D34%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'D34%'
OR dx.diagnosis_desc LIKE '%甲状腺%良性%'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS THY_BENI_TUM_FLAG
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.SOURCE_ENCOUNTER_ID_NUM = dx.encounter_id
AND dx.diagnosis_pri_sec_code = 98451
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR AS (
SELECT
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~ '(小于|<)\s*2\s*cm|2cm以下' 
THEN 1 
ELSE 0 
END) = 1
OR MAX(
CASE 
WHEN ec.tum_size_cm < 2 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS TUM_LT_2CM_FLAG
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
FROM '((计划|拟)[^0-9]{0,
    20}[0-9]{1,
    3}…)') 有两处硬伤：
    20} 会跨过日期前缀，
INNER JOIN (
SELECT
n.encounter_id,
n.created_at,
n.inp_emr_content_plain_text,
CASE 
WHEN n.plan_raw BETWEEN 1 
AND 20 
THEN n.plan_raw 
END AS plan_qty,
CASE 
WHEN n.compl_raw BETWEEN 0 
AND 20 
THEN n.compl_raw 
END AS compl_qty,
CASE
WHEN n.size_frag IS NULL 
THEN NULL
WHEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END BETWEEN 0.1 
AND 30
THEN CAST(NULLIF(SUBSTRING(n.size_frag 
FROM '[0-9]{1,
    3}(?:\.[0-9]{1,
    2})?'),
     '') AS NUMERIC)
/ 
CASE 
WHEN n.size_frag ~* '(mm|毫米)' 
THEN 10 
ELSE 1 
END
END AS tum_size_cm
FROM (
SELECT
d.encounter_id,
d.created_at,
d.inp_emr_content_plain_text,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((计划|拟)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS plan_raw,
CAST(NULLIF(REGEXP_REPLACE(SUBSTRING(d.dt 
FROM '((完成|完全)[^0-9。；\x3b\n]{0,
    12}?([0-9]{1,
    2})\s*(个|枚|处|灶))'),
     '[^0-9]',
     '',
     'g'),
     '') AS NUMERIC) AS compl_raw,
SUBSTRING(d.dt 
FROM '((最大径|最大直径|直径|病灶大小|肿块大小|结节大小|肿瘤大小|包块大小|大小约|大小)[^0-9。；\x3b\n]{0,
    12}?[0-9]{1,
    3}(\.[0-9]{1,
    2})?\s*(mm|cm|毫米|厘米)?)') AS size_frag
FROM (
SELECT
ec.encounter_id,
ec.created_at,
ec.inp_emr_content_plain_text,
REGEXP_REPLACE(
REGEXP_REPLACE(ec.inp_emr_content_plain_text,
'[0-9]{2,
    4}\s*[-/.年]\s*[0-9]{1,
    2}\s*[-/.月]\s*[0-9]{1,
    2}\s*日?|[0-9]{1,
    2}\s*月\s*[0-9]{1,
    2}\s*日|[0-9]{1,
    2}:[0-9]{2}(:[0-9]{2})?',
' ',
     'g'),
'大小便失禁|大小便|二便|大小失禁',
     ' ',
     'g') AS dt
FROM ods_win60.inpatient_emr_content ec
WHERE
COALESCE(ec.lake_del_flag,
     0) = 0
AND ec.inp_emr_content_plain_text ~* '(pta|child|ecog|asa|凝血酶原活动度|肝功能|麻醉|病灶|消融|气胸|出血|感染|脏器|直径|最大径)'
) d
) n
) ec
ON m.SOURCE_ENCOUNTER_ID_NUM = ec.encounter_id
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    COALESCE(D.THY_BENI_TUM_FLAG,
     '98176') AS THY_BENI_TUM_FLAG,
    COALESCE(E.TUM_LT_2CM_FLAG,
     '98176') AS TUM_LT_2CM_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_02_EMR E
ON B.PROCEDURE_ID = E.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = E.HOSP_SCOPE_SOID
AND B.SYS_SOID = E.SYS_SOID
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_03_DX D
ON B.PROCEDURE_ID = D.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = D.HOSP_SCOPE_SOID
AND B.SYS_SOID = D.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.THY_BENI_TUM_FLAG AS THY_BENI_TUM_FLAG,
    f.TUM_LT_2CM_FLAG AS TUM_LT_2CM_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f

SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175' AND TARGET_ROWS.THY_BENI_TUM_FLAG = '98175' AND TARGET_ROWS.TUM_LT_2CM_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

## HSI03034578_1 甲状腺良性肿瘤消融治疗人次

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03034578_1 (甲状腺良性肿瘤消融治疗人次)
-- 表名：ads_thr_ablt_trt_d
-- 生成方式：使用 sql_middle 原始口径

select sum(ablt_thy_benign_cnt) molecule_value from ads_thr_ablt_trt_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03034578_1 (甲状腺良性肿瘤消融治疗人次)
-- 表名：DWS_THR_ABLT_TRT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(
        CASE
            WHEN DWS_THR_ABLT_TRT_D.ABLT_TREATMENT_FLAG = 1 AND DWS_THR_ABLT_TRT_D.THY_BENIGN_TUMOR_FLAG = 1
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) DWS_VALUE
FROM ODR60.DWS_THR_ABLT_TRT_D DWS_THR_ABLT_TRT_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_THR_ABLT_TRT_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_THR_ABLT_TRT_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_THR_ABLT_TRT_D.IS_DEL = 0
  AND DWS_THR_ABLT_TRT_D.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03034578_1 (甲状腺良性肿瘤消融治疗人次)
-- 数据来源：从 DWS 表 DWS_THR_ABLT_TRT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(
        CASE
            WHEN TUM_ABLAT_QCTAG_TRT_RPT.ABLAT_TREAT_FLAG = '98175' AND TUM_ABLAT_QCTAG_TRT_RPT.THY_BENI_TUM_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) HDW_VALUE
FROM TUM_ABLAT_QCTAG_TRT_RPT TUM_ABLAT_QCTAG_TRT_RPT
  WHERE TUM_ABLAT_QCTAG_TRT_RPT.IS_DEL = 0
  AND TUM_ABLAT_QCTAG_TRT_RPT.PROCEDURE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03034578_1 (甲状腺良性肿瘤消融治疗人次)
-- 数据来源：从旧 DataFactory 子作业 TUM_ABLAT_QCTAG_TRT_RPT 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN AS (
SELECT DISTINCT
    CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
    CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
    CASE
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}( [0-9]{2}:[0-9]{2}(:[0-9]{2})?)?$'
THEN CAST(NULLIF(surg.starttime,
     '') AS TIMESTAMP)
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{14}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(surg.starttime,
     '') ~ '^[0-9]{8}$'
THEN TO_TIMESTAMP(surg.starttime,
     'YYYYMMDD')
WHEN surg.opertime IS NOT NULL
THEN surg.opertime
WHEN NULLIF(surg.operadate,
     '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}'
THEN CAST(NULLIF(surg.operadate,
     '') AS TIMESTAMP)
ELSE NULL::TIMESTAMP
END AS PROCEDURE_AT,
    CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(surg.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND surg.designedoptcode IN (
'06.3100x001',
     '06.3100x002',
     '06.9900x002',
     '06.9900x003',
     '41.4200x003',
'41.4200x005',
     '50.2400x001',
     '42.3300x007',
     '43.4100x023',
     '52.2200x005',
'52.2200x006',
     '52.2200x007',
     '52.2200x008',
     '52.2100x001',
     '52.2100x002',
'52.2100x003',
     '52.2202',
     '52.2200x009',
     '77.6900x059',
     '77.6900x060',
'77.6900x061',
     '01.5900x053',
     '01.5900x054',
     '85.2100x024',
     '50.2400x002',
'52.2100x004',
     '60.9900x001',
     '55.3300x001',
     '55.3400x002',
     '55.3200x002',
'07.2100x002',
     '54.4x00x055',
     '77.6900x062',
     '77.6100x013',
     '77.6900x068',
'77.6900x069',
     '83.3900x064',
     '83.3900x065',
     '83.3900x066'
)
AND (


OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0

)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0

)
)
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE AS (
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.PROCEDURE_AT AS PROCEDURE_AT,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
WHERE
ie.lake_del_flag = 0
ORDER BY
m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
dx.diagnosis_no
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_03_DX AS (
SELECT
    m.PROCEDURE_ID AS PROCEDURE_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CASE
WHEN MAX(
CASE 
WHEN CAST(dx.diagnosis_code AS VARCHAR) LIKE 'D34%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'D34%'
OR dx.diagnosis_desc LIKE '%甲状腺%良性%'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS THY_BENI_TUM_FLAG
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.SOURCE_ENCOUNTER_ID_NUM = dx.encounter_id
AND dx.diagnosis_pri_sec_code = 98451
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
),
TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL AS (
SELECT
    B.PROCEDURE_AT AS PROCEDURE_AT,
    '98175' AS ABLAT_TREAT_FLAG,
    COALESCE(D.THY_BENI_TUM_FLAG,
     '98176') AS THY_BENI_TUM_FLAG,
    0 AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_01_BASE B
LEFT JOIN TMP_TUM_ABLAT_QCTAG_TRT_RPT_03_DX D
ON B.PROCEDURE_ID = D.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = D.HOSP_SCOPE_SOID
AND B.SYS_SOID = D.SYS_SOID
),
TARGET_ROWS AS (
SELECT
    f.PROCEDURE_AT AS PROCEDURE_AT,
    f.ABLAT_TREAT_FLAG AS ABLAT_TREAT_FLAG,
    f.THY_BENI_TUM_FLAG AS THY_BENI_TUM_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_TUM_ABLAT_QCTAG_TRT_RPT_99_FINAL f
)
SELECT SUM(
        CASE
            WHEN TARGET_ROWS.ABLAT_TREAT_FLAG = '98175' AND TARGET_ROWS.THY_BENI_TUM_FLAG = '98175'
            THEN 1 ELSE 0
        END
    )::NUMERIC(19,0) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.PROCEDURE_AT BETWEEN @kssj AND @jssj;
```
