# 病案管理质量控制指标21-skills 四层脚本汇总

- 画布名称：病案管理质量控制指标21-skills
- screen_id：498810447225245696
- 画布 ID：498810447225245699
- 可生成口径数量（原子/派生）：53
- 四层全部生成指标数量：49
- 生成时间：2026-12-08 00:00:20

## HSI03032838_1 门诊就诊人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032838_1 (门诊就诊人次)
-- 表名：ads_outp_visit_d
-- 生成方式：使用 sql_middle 原始口径

select sum(vis_cnt) molecule_value from ads_outp_visit_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032838_1 (门诊就诊人次)
-- 表名：DWS_OUTP_VISIT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(1) DWS_VALUE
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
-- 指标：HSI03032838_1 (门诊就诊人次)
-- 数据来源：从 DWS 表 DWS_OUTP_VISIT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(1) HDW_VALUE
FROM OUTP_QCTAG_ENC OUTP_QCTAG_ENC
WHERE OUTP_QCTAG_ENC.ENCOUNTER_ID IS NOT NULL
  AND OUTP_QCTAG_ENC.IS_DEL = 0
  AND OUTP_QCTAG_ENC.VISIT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032838_1 (门诊就诊人次)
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
    b.is_del AS IS_DEL
FROM
TMP_OUTP_QCTAG_ENC_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.encounter_id AS ENCOUNTER_ID,
    f.visit_at AS VISIT_AT,
    f.is_del AS IS_DEL
FROM
TMP_OUTP_QCTAG_ENC_99_FINAL f
)
SELECT SUM(1) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.ENCOUNTER_ID IS NOT NULL
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.VISIT_AT BETWEEN @kssj AND @jssj;
```

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033231_1 开展细菌培养检查的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033231_1 (开展细菌培养检查的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_bac_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033231_1 (开展细菌培养检查的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.BAC_CULTURE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033231_1 (开展细菌培养检查的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.BAC_CULTURE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033231_1 (开展细菌培养检查的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_ROWS AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
    CASE 
WHEN r.encounter_id ~ '^[0-9]+$' 
THEN r.encounter_id::numeric 
END AS ENCOUNTER_ID,
    CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS MEDTECH_RPT_ID,
    CAST(LEFT(r.clin_order_item_no,
     64) AS VARCHAR(64)) AS CLIN_ORDER_ITEM_NO
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN public.medtech_mis_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
INNER JOIN public.medtech_mis_report_result ms
ON ms.hospital_soid = r.hospital_soid
AND ms.medtech_rpt_id = r.medtech_rpt_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.medtech_rpt_status IN ('432962',
     '436610',
     '867698')
AND r.publish_at IS NOT NULL
AND COALESCE(ms.is_del,
     0) = 0
AND (
ms.mis_rpt_type_code IN ('377039',
     '377041')
OR (
ms.mis_rpt_type_code IS NULL
AND LENGTH(BTRIM(COALESCE(ms.mis_culture_result,
     ''))) > 0
AND COALESCE(ms.mis_rpt_type_name,
     '') NOT LIKE '%涂片%'
AND COALESCE(ms.mis_rpt_type_name,
     '') NOT LIKE '%药敏%'
)
)
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CAND AS (
SELECT
    p.MAHP_ID AS MAHP_ID,
    p.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    p.ENCOUNTER_ID AS ENCOUNTER_ID,
    p.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    p.CLIN_ORDER_ITEM_NO AS CLIN_ORDER_ITEM_NO
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_ROWS p
GROUP BY
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID,
p.MEDTECH_RPT_ID,
p.CLIN_ORDER_ITEM_NO
),
TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_ORD AS (
SELECT DISTINCT
    c.MAHP_ID AS MAHP_ID,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.ENCOUNTER_ID AS ENCOUNTER_ID,
    c.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    i.cs_id AS CS_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CAND c
INNER JOIN ods_win60.inp_cli_order_item i
ON i.hospital_soid = c.HOSPITAL_SOID_SRC

CASE 
WHEN c.CLIN_ORDER_ITEM_NO ~ '^[0-9]+$' 
THEN c.CLIN_ORDER_ITEM_NO::numeric 
END
AND i.encounter_id = c.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status <> 98440
)
),
TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_CS AS (
SELECT
    o.MAHP_ID AS MAHP_ID,
    o.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    o.ENCOUNTER_ID AS ENCOUNTER_ID,
    o.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    CASE
WHEN cs.cs_type_code IN (98071,
     98076)
AND (
COALESCE(cs.cs_name,
     '') LIKE '%培养%'
OR COALESCE(cs.cs_name,
     '') LIKE '%一般细菌%'
OR (
COALESCE(cs.cs_name,
     '') LIKE '%细菌%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%涂片%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%染色%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%抗原%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%抗体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%核酸%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%内毒素%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%计数%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%定量%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%阴道病%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%呼气%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%尿素%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%荧光%'
AND UPPER(COALESCE(cs.cs_name,
     '')) NOT LIKE '%PCR%'
)
)
AND NOT (
(
COALESCE(cs.cs_name,
     '') LIKE '%真菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%霉菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%念珠菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%隐球菌%'
)
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细菌%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%需氧%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%厌氧%'
)
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%支原体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%衣原体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%病毒%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%胚胎%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%囊胚%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细胞%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%染色体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%指示剂%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养液%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%肝炎%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%梅毒%'
AND NOT (
COALESCE(cs.cs_name,
     '') LIKE '%涂片%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养%'
)
AND NOT (
COALESCE(cs.cs_name,
     '') LIKE '%药敏%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细菌%'
)
THEN 1
ELSE 0
END AS BACTERIAL_ITEM_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_ORD o
INNER JOIN ods_win60.clinical_service cs
ON cs.hospital_soid = o.HOSPITAL_SOID_SRC
AND cs.cs_id = o.CS_ID
WHERE
COALESCE(cs.is_del,
     0) = 0
AND COALESCE(cs.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CLS AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(c.BACTERIAL_ITEM_FLAG) AS BACTERIAL_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_CS c
GROUP BY
c.MAHP_ID,
c.HOSPITAL_SOID_SRC,
c.ENCOUNTER_ID,
c.MEDTECH_RPT_ID
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.ENCOUNTER_ID AS ENCOUNTER_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CLS c
WHERE
c.BACTERIAL_FLAG = 1
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR_ENC AS (
SELECT
    h.MAHP_ID AS MAHP_ID,
    COUNT(*) AS RPT_CNT
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR h
GROUP BY
h.MAHP_ID,
h.HOSPITAL_SOID_SRC,
h.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(he.RPT_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS BAC_CULTURE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR_ENC he
ON m.MAHP_ID = he.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ba.BAC_CULTURE_FLAG,
     '98176') AS BAC_CULTURE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_07_BAC ba
ON b.MAHP_ID = ba.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.BAC_CULTURE_FLAG AS BAC_CULTURE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.BAC_CULTURE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033218_1 住院病案管理人员实际工作总月数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033218_1 (住院病案管理人员实际工作总月数)
-- 表名：ads_mahp_mra_hrc_d
-- 生成方式：使用 sql_middle 原始口径

select sum(inp_actual_work_duration) molecule_value from ads_mahp_mra_hrc_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033218_1 (住院病案管理人员实际工作总月数)
-- 表名：DWS_MAHP_MRA_HRC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT sum(CASE WHEN DWS_MAHP_MRA_HRC_D.IP_ADMIN_FLAG = 1 THEN DWS_MAHP_MRA_HRC_D.ACTUAL_WORK_DURATION END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_HRC_D DWS_MAHP_MRA_HRC_D
WHERE DWS_MAHP_MRA_HRC_D.IS_DEL = 0 AND DWS_MAHP_MRA_HRC_D.SNAPSHOT_AT IS NOT NULL AND (DWS_MAHP_MRA_HRC_D.IP_ADMIN_FLAG = 1 OR DWS_MAHP_MRA_HRC_D.OP_ADMIN_FLAG = 1 OR DWS_MAHP_MRA_HRC_D.CODER_FLAG = 1)
  AND DWS_MAHP_MRA_HRC_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03032838_1 门诊就诊人次

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03032838_1 (门诊就诊人次)
-- 表名：ads_outp_visit_d
-- 生成方式：使用 sql_middle 原始口径

select sum(vis_cnt) molecule_value from ads_outp_visit_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03032838_1 (门诊就诊人次)
-- 表名：DWS_OUTP_VISIT_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(1) DWS_VALUE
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
-- 指标：HSI03032838_1 (门诊就诊人次)
-- 数据来源：从 DWS 表 DWS_OUTP_VISIT_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(1) HDW_VALUE
FROM OUTP_QCTAG_ENC OUTP_QCTAG_ENC
WHERE OUTP_QCTAG_ENC.ENCOUNTER_ID IS NOT NULL
  AND OUTP_QCTAG_ENC.IS_DEL = 0
  AND OUTP_QCTAG_ENC.VISIT_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03032838_1 (门诊就诊人次)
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
    b.is_del AS IS_DEL
FROM
TMP_OUTP_QCTAG_ENC_01_BASE b
),
TARGET_ROWS AS (
SELECT
    f.encounter_id AS ENCOUNTER_ID,
    f.visit_at AS VISIT_AT,
    f.is_del AS IS_DEL
FROM
TMP_OUTP_QCTAG_ENC_99_FINAL f
)
SELECT SUM(1) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.ENCOUNTER_ID IS NOT NULL
  AND TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.VISIT_AT BETWEEN @kssj AND @jssj;
```

## HSI03033219_1 门诊病案管理人员实际工作总月数

- 是否补录类：
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033219_1 (门诊病案管理人员实际工作总月数)
-- 表名：ads_mahp_mra_hrc_d
-- 生成方式：使用 sql_middle 原始口径

select sum(outp_actual_work_duration) molecule_value from ads_mahp_mra_hrc_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033219_1 (门诊病案管理人员实际工作总月数)
-- 表名：DWS_MAHP_MRA_HRC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT sum(CASE WHEN DWS_MAHP_MRA_HRC_D.OP_ADMIN_FLAG = 1 THEN DWS_MAHP_MRA_HRC_D.ACTUAL_WORK_DURATION END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_HRC_D DWS_MAHP_MRA_HRC_D
WHERE DWS_MAHP_MRA_HRC_D.IS_DEL = 0 AND DWS_MAHP_MRA_HRC_D.SNAPSHOT_AT IS NOT NULL AND (DWS_MAHP_MRA_HRC_D.IP_ADMIN_FLAG = 1 OR DWS_MAHP_MRA_HRC_D.OP_ADMIN_FLAG = 1 OR DWS_MAHP_MRA_HRC_D.CODER_FLAG = 1)
  AND DWS_MAHP_MRA_HRC_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033220_1 病案编码人员实际工作总月数v2

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=未生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033220_1 (病案编码人员实际工作总月数v2)
-- 表名：ads_mahp_mra_hrc_d
-- 生成方式：使用 sql_middle 原始口径

select sum(mahp_actual_work_duration) molecule_value from ads_mahp_mra_hrc_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033220_1 (病案编码人员实际工作总月数v2)
-- 表名：DWS_MAHP_MRA_HRC_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT sum(CASE WHEN DWS_MAHP_MRA_HRC_D.CODER_FLAG = 1 THEN DWS_MAHP_MRA_HRC_D.ACTUAL_WORK_DURATION END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_HRC_D DWS_MAHP_MRA_HRC_D
WHERE DWS_MAHP_MRA_HRC_D.IS_DEL = 0 AND DWS_MAHP_MRA_HRC_D.SNAPSHOT_AT IS NOT NULL AND (DWS_MAHP_MRA_HRC_D.IP_ADMIN_FLAG = 1 OR DWS_MAHP_MRA_HRC_D.OP_ADMIN_FLAG = 1 OR DWS_MAHP_MRA_HRC_D.CODER_FLAG = 1)
  AND DWS_MAHP_MRA_HRC_D.SNAPSHOT_AT BETWEEN @kssj AND @jssj;
```

### 未生成说明

HDW: HDW 生成失败：dws层时间字段SNAPSHOT_AT给的是CURRENT_DATE - 1，HDW层不可追溯。; ODS: 生成函数未返回 ODS SQL

## HSI03033221_1 入院记录24小时内完成的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033221_1 (入院记录24小时内完成的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_adm_24h_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033221_1 (入院记录24小时内完成的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ADM24H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033221_1 (入院记录24小时内完成的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ADM24H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033221_1 (入院记录24小时内完成的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.admitted_at,
     hm.admitted_date) AS ADMITTED_AT,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.ADMITTED_AT AS ADMITTED_AT,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.first_admitted_to_ward_at,
     h.ADMITTED_AT) AS ADMIT_AT,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_16_MON AS (
SELECT
    t.emr_mrt_monitor_id AS MON_ID,
    CASE
WHEN t.emr_mrt_monitor_no IN ('RYJL001',
     'ZCDCRY1',
     'RCJL024',
     'SWJL024',
     'RJRCY01') 
THEN 1
ELSE 0
END AS ADM_FLAG
FROM ods_win60.emr_template_monitoring t
WHERE
COALESCE(t.is_del,
     0) = 0
AND COALESCE(t.lake_del_flag,
     0) = 0
AND t.emr_mrt_monitor_no IN ('RYJL001',
     'ZCDCRY1',
     'RCJL024',
     'SWJL024',
     'RJRCY01',
     'SSJL003',
     'CYXJ006',
     'BASY001')
),
TMP_MAHP_QCTAG_ARCHIVE_16_DOC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS SUBMIT_AT,
    g.MON_ID AS MON_ID,
    COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') AS DOC_TITLE,
    COALESCE(g.ADM_FLAG,
     0) AS MON_ADM
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_emr_set s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_16_MON g
ON g.MON_ID = s.inp_mrt_monitor_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND (
g.MON_ID IS NOT NULL
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%入院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%入出院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%手术记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%出院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%出院小结%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%病案首页%'
)
),
TMP_MAHP_QCTAG_ARCHIVE_16_DOC_KIND AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.SUBMIT_AT AS SUBMIT_AT,
    CASE
WHEN d.MON_ADM = 1 
THEN 1
WHEN d.MON_ID IS NULL
AND (d.DOC_TITLE LIKE '%入院记录%' 
OR d.DOC_TITLE LIKE '%入出院记录%')
AND d.DOC_TITLE NOT LIKE '%片段%' 
THEN 1
ELSE 0
END AS IS_ADM
FROM TMP_MAHP_QCTAG_ARCHIVE_16_DOC d
),
TMP_MAHP_QCTAG_ARCHIVE_16_DOC_EVAL AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    MAX(
CASE
WHEN d.IS_ADM = 1
AND d.SUBMIT_AT IS NOT NULL
AND b.ADMIT_AT IS NOT NULL
AND d.SUBMIT_AT >= b.ADMIT_AT
AND d.SUBMIT_AT <= b.ADMIT_AT + INTERVAL '24 hours' 
THEN 1
ELSE 0
END) AS ADM_OK
FROM TMP_MAHP_QCTAG_ARCHIVE_16_DOC_KIND d
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
ON d.MAHP_ID = b.MAHP_ID
GROUP BY
d.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_16_24H AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN e.ADM_OK = 1 
THEN '98175' 
ELSE '98176' 
END AS ADM24H_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_16_DOC_EVAL e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(h24.ADM24H_FLAG,
     '98176') AS ADM24H_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_16_24H h24
ON b.MAHP_ID = h24.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ADM24H_FLAG AS ADM24H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ADM24H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033222_1 手术记录24小时内完成的手术患者归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033222_1 (手术记录24小时内完成的手术患者归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_surg_opr_24h_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033222_1 (手术记录24小时内完成的手术患者归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.SURG_OPR24H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033222_1 (手术记录24小时内完成的手术患者归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.SURG_OPR24H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033222_1 (手术记录24小时内完成的手术患者归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_16_SURG_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    s.encounter_id AS ENCOUNTER_ID,
    s.hospital_soid AS HOSPITAL_SOID_SRC,
    s.order_item_id AS ORDER_ITEM_ID,
    NULLIF(TRIM(s.icd_no),
     '') AS ICD_NO,
    s.operation_category_code AS CATEGORY_CODE,
    s.primary_surgery_flag AS PRIMARY_FLAG,
    s.surgery_date AS SURGERY_DATE,
    s.surgery_end_at AS SURGERY_END_AT,
    b.DISCHARGE_AT AS DISCHARGE_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_emr_surgery s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
ON m.MAHP_ID = b.MAHP_ID
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND s.order_item_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_16_SURG_CAT AS (
SELECT
    NULLIF(TRIM(c.surgery_class_op_no),
     '') AS ICD_NO,
    CASE
WHEN COUNT(DISTINCT COALESCE(
c.surgery_class_op_type_code,
CASE
WHEN c.surgery_class_op_type_name LIKE '%非手术%' 
THEN NULL
WHEN c.surgery_class_op_type_name LIKE '%诊断%操作%' 
THEN 957349
WHEN c.surgery_class_op_type_name LIKE '%治疗%操作%' 
THEN 957350
WHEN c.surgery_class_op_type_name LIKE '%介入%' 
THEN 957347
WHEN c.surgery_class_op_type_name LIKE '%手术%' 
THEN 957348
END
)) = 1
AND COUNT(*) = COUNT(COALESCE(
c.surgery_class_op_type_code,
CASE
WHEN c.surgery_class_op_type_name LIKE '%非手术%' 
THEN NULL
WHEN c.surgery_class_op_type_name LIKE '%诊断%操作%' 
THEN 957349
WHEN c.surgery_class_op_type_name LIKE '%治疗%操作%' 
THEN 957350
WHEN c.surgery_class_op_type_name LIKE '%介入%' 
THEN 957347
WHEN c.surgery_class_op_type_name LIKE '%手术%' 
THEN 957348
END
))
THEN MIN(COALESCE(
c.surgery_class_op_type_code,
CASE
WHEN c.surgery_class_op_type_name LIKE '%非手术%' 
THEN NULL
WHEN c.surgery_class_op_type_name LIKE '%诊断%操作%' 
THEN 957349
WHEN c.surgery_class_op_type_name LIKE '%治疗%操作%' 
THEN 957350
WHEN c.surgery_class_op_type_name LIKE '%介入%' 
THEN 957347
WHEN c.surgery_class_op_type_name LIKE '%手术%' 
THEN 957348
END
))
END AS CATEGORY_CODE
FROM ods_win60.surgery_classity_operate c
WHERE
COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND c.surgery_class_op_no IS NOT NULL
GROUP BY
NULLIF(TRIM(c.surgery_class_op_no),
     '')
),
TMP_MAHP_QCTAG_ARCHIVE_00_16_SURG AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.ORDER_ITEM_ID AS ORDER_ITEM_ID,
    MAX(r.DISCHARGE_AT) AS DISCHARGE_AT,
    MIN(p.surgery_start_at) AS SURGERY_START_AT,
    COALESCE(
MIN(p.surgery_end_at),
CASE 
WHEN COUNT(DISTINCT r.SURGERY_END_AT) = 1 
THEN MIN(r.SURGERY_END_AT) 
END
) AS OPERATION_END_AT,
    MAX(
CASE
WHEN (p.surgery_start_at IS NOT NULL 
AND r.DISCHARGE_AT IS NOT NULL 
AND p.surgery_start_at <= r.DISCHARGE_AT) 
THEN 1
WHEN (p.surgery_end_at IS NOT NULL 
AND r.DISCHARGE_AT IS NOT NULL 
AND p.surgery_end_at <= r.DISCHARGE_AT) 
THEN 1
WHEN (r.SURGERY_DATE IS NOT NULL 
AND r.DISCHARGE_AT IS NOT NULL 
AND r.SURGERY_DATE <= r.DISCHARGE_AT) 
THEN 1
WHEN (r.SURGERY_END_AT IS NOT NULL 
AND r.DISCHARGE_AT IS NOT NULL 
AND r.SURGERY_END_AT <= r.DISCHARGE_AT) 
THEN 1
ELSE 0
END) AS PERFORMED_FLAG,
    MAX(
CASE
WHEN COALESCE(r.CATEGORY_CODE,
     c.CATEGORY_CODE) IN (957347,
     957348) 
THEN 1
ELSE 0
END) AS ELIGIBLE_FLAG,
    MAX(
CASE
WHEN r.PRIMARY_FLAG = 98175
AND COALESCE(r.CATEGORY_CODE,
     c.CATEGORY_CODE) IN (957347,
     957348) 
THEN 1
ELSE 0
END) AS PRIMARY_ELIGIBLE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_16_SURG_RAW r
LEFT JOIN ods_win60.inp_surgical_plan p
ON p.hospital_soid = r.HOSPITAL_SOID_SRC
AND p.encounter_id = r.ENCOUNTER_ID
AND p.cli_order_item_id = r.ORDER_ITEM_ID
AND p.is_del = 0
AND p.lake_del_flag = 0
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_16_SURG_CAT c
ON c.ICD_NO = r.ICD_NO
GROUP BY
r.MAHP_ID,
r.ORDER_ITEM_ID
),
TMP_MAHP_QCTAG_ARCHIVE_16_SURG_DOC_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    s.order_item_id AS ORDER_ITEM_ID,
    COALESCE(e.first_emr_set_submit_at,
     e.emr_set_submit_at) AS SUBMIT_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_emr_surgery s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
INNER JOIN ods_win60.inpatient_emr_set e
ON e.inp_emr_set_id = s.inp_emr_set_id
AND e.hospital_soid = s.hospital_soid
AND e.encounter_id = s.encounter_id
LEFT JOIN ods_win60.emr_template_monitoring t
ON t.emr_mrt_monitor_id = e.inp_mrt_monitor_id
AND t.is_del = 0
AND t.lake_del_flag = 0
AND t.emr_mrt_monitor_no = 'SSJL003'
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND s.order_item_id IS NOT NULL
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND (e.inp_emr_status IS NULL 
OR e.inp_emr_status <> 960076)
AND COALESCE(e.first_emr_set_submit_at,
     e.emr_set_submit_at) IS NOT NULL
AND (
t.emr_mrt_monitor_id IS NOT NULL
OR COALESCE(e.inp_emr_set_title,
     e.inp_emr_set_list_title,
     '') LIKE '%手术记录%'
)
),
TMP_MAHP_QCTAG_ARCHIVE_16_SURG_DOC AS (
SELECT
    o.MAHP_ID AS MAHP_ID,
    o.ORDER_ITEM_ID AS ORDER_ITEM_ID,
    MAX(
CASE
WHEN o.DISCHARGE_AT IS NOT NULL
AND o.OPERATION_END_AT IS NOT NULL
AND (o.SURGERY_START_AT IS NULL 
OR o.OPERATION_END_AT >= o.SURGERY_START_AT)
AND o.OPERATION_END_AT <= o.DISCHARGE_AT
AND doc.SUBMIT_AT >= o.OPERATION_END_AT
AND doc.SUBMIT_AT <= o.OPERATION_END_AT + INTERVAL '24 hours' 
THEN 1
ELSE 0
END) AS TIMELY_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_00_16_SURG o
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_16_SURG_DOC_RAW doc
ON doc.MAHP_ID = o.MAHP_ID
AND doc.ORDER_ITEM_ID = o.ORDER_ITEM_ID
GROUP BY
o.MAHP_ID,
o.ORDER_ITEM_ID
),
TMP_MAHP_QCTAG_ARCHIVE_16_SURG_EVAL AS (
SELECT
    o.MAHP_ID AS MAHP_ID,
    COUNT(*) AS REQUIRED_CNT,
    COUNT(
CASE 
WHEN d.TIMELY_FLAG = 1 
THEN 1 
END) AS TIMELY_CNT,
    MAX(o.PRIMARY_ELIGIBLE_FLAG) AS PRIMARY_ELIGIBLE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_00_16_SURG o
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_16_SURG_DOC d
ON d.MAHP_ID = o.MAHP_ID
AND d.ORDER_ITEM_ID = o.ORDER_ITEM_ID
WHERE
o.ELIGIBLE_FLAG = 1
AND o.PERFORMED_FLAG = 1
GROUP BY
o.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_16_24H AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN s.REQUIRED_CNT > 0
AND s.PRIMARY_ELIGIBLE_FLAG = 1
AND s.TIMELY_CNT = s.REQUIRED_CNT 
THEN '98175'
ELSE '98176'
END AS SURG_OPR24H_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_16_SURG_EVAL s
ON m.MAHP_ID = s.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(h24.SURG_OPR24H_FLAG,
     '98176') AS SURG_OPR24H_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_16_24H h24
ON b.MAHP_ID = h24.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.SURG_OPR24H_FLAG AS SURG_OPR24H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.SURG_OPR24H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033223_1 手术患者归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_surg_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.SURG_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_SURG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM cs
ON m.MAHP_ID = cs.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM isu
ON m.MAHP_ID = isu.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(s.SURG_FLAG,
     '98176') AS SURG_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_SURG s
ON b.MAHP_ID = s.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.SURG_FLAG AS SURG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.SURG_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033224_1 出院记录24小时内完成的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033224_1 (出院记录24小时内完成的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_dis_24h_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033224_1 (出院记录24小时内完成的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.DIS24H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033224_1 (出院记录24小时内完成的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.DIS24H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033224_1 (出院记录24小时内完成的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.admitted_at,
     hm.admitted_date) AS ADMITTED_AT,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.ADMITTED_AT AS ADMITTED_AT,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.first_admitted_to_ward_at,
     h.ADMITTED_AT) AS ADMIT_AT,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_16_MON AS (
SELECT
    t.emr_mrt_monitor_id AS MON_ID,
    CASE
WHEN t.emr_mrt_monitor_no IN ('CYXJ006',
     'RCJL024',
     'RJRCY01') 
THEN 1
ELSE 0
END AS DIS_FLAG
FROM ods_win60.emr_template_monitoring t
WHERE
COALESCE(t.is_del,
     0) = 0
AND COALESCE(t.lake_del_flag,
     0) = 0
AND t.emr_mrt_monitor_no IN ('RYJL001',
     'ZCDCRY1',
     'RCJL024',
     'SWJL024',
     'RJRCY01',
     'SSJL003',
     'CYXJ006',
     'BASY001')
),
TMP_MAHP_QCTAG_ARCHIVE_16_DOC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS SUBMIT_AT,
    g.MON_ID AS MON_ID,
    COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') AS DOC_TITLE,
    COALESCE(g.DIS_FLAG,
     0) AS MON_DIS
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_emr_set s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_16_MON g
ON g.MON_ID = s.inp_mrt_monitor_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND (
g.MON_ID IS NOT NULL
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%入院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%入出院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%手术记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%出院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%出院小结%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%病案首页%'
)
),
TMP_MAHP_QCTAG_ARCHIVE_16_DOC_KIND AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.SUBMIT_AT AS SUBMIT_AT,
    CASE
WHEN d.MON_DIS = 1 
THEN 1
WHEN d.MON_ID IS NULL
AND (d.DOC_TITLE LIKE '%出院记录%' 
OR d.DOC_TITLE LIKE '%出院小结%') 
THEN 1
ELSE 0
END AS IS_DIS
FROM TMP_MAHP_QCTAG_ARCHIVE_16_DOC d
),
TMP_MAHP_QCTAG_ARCHIVE_16_DOC_EVAL AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    MAX(
CASE
WHEN d.IS_DIS = 1
AND d.SUBMIT_AT IS NOT NULL
AND b.DISCHARGE_AT IS NOT NULL
AND d.SUBMIT_AT <= b.DISCHARGE_AT + INTERVAL '24 hours'
AND (
(b.ADMIT_AT IS NOT NULL 
AND b.ADMIT_AT <= b.DISCHARGE_AT 
AND d.SUBMIT_AT >= b.ADMIT_AT)
OR (b.ADMIT_AT IS NULL 
AND d.SUBMIT_AT >= b.DISCHARGE_AT)
) 
THEN 1
ELSE 0
END) AS DIS_OK
FROM TMP_MAHP_QCTAG_ARCHIVE_16_DOC_KIND d
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
ON d.MAHP_ID = b.MAHP_ID
GROUP BY
d.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_16_24H AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN e.DIS_OK = 1 
THEN '98175' 
ELSE '98176' 
END AS DIS24H_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_16_DOC_EVAL e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(h24.DIS24H_FLAG,
     '98176') AS DIS24H_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_16_24H h24
ON b.MAHP_ID = h24.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.DIS24H_FLAG AS DIS24H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.DIS24H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033225_1 病案首页24小时内完成的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033225_1 (病案首页24小时内完成的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_fp_24h_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033225_1 (病案首页24小时内完成的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.FP24H_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033225_1 (病案首页24小时内完成的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.FP24H_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033225_1 (病案首页24小时内完成的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.admitted_at,
     hm.admitted_date) AS ADMITTED_AT,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.ADMITTED_AT AS ADMITTED_AT,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.first_admitted_to_ward_at,
     h.ADMITTED_AT) AS ADMIT_AT,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_16_MON AS (
SELECT
    t.emr_mrt_monitor_id AS MON_ID,
    CASE
WHEN t.emr_mrt_monitor_no = 'BASY001' 
THEN 1
ELSE 0
END AS FP_FLAG
FROM ods_win60.emr_template_monitoring t
WHERE
COALESCE(t.is_del,
     0) = 0
AND COALESCE(t.lake_del_flag,
     0) = 0
AND t.emr_mrt_monitor_no IN ('RYJL001',
     'ZCDCRY1',
     'RCJL024',
     'SWJL024',
     'RJRCY01',
     'SSJL003',
     'CYXJ006',
     'BASY001')
),
TMP_MAHP_QCTAG_ARCHIVE_16_DOC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS SUBMIT_AT,
    g.MON_ID AS MON_ID,
    COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') AS DOC_TITLE,
    COALESCE(g.FP_FLAG,
     0) AS MON_FP
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_emr_set s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_16_MON g
ON g.MON_ID = s.inp_mrt_monitor_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND (
g.MON_ID IS NOT NULL
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%入院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%入出院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%手术记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%出院记录%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%出院小结%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%病案首页%'
)
),
TMP_MAHP_QCTAG_ARCHIVE_16_DOC_KIND AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.SUBMIT_AT AS SUBMIT_AT,
    CASE
WHEN d.MON_FP = 1 
THEN 1
WHEN d.MON_ID IS NULL
AND d.DOC_TITLE LIKE '%病案首页%'
AND d.DOC_TITLE NOT LIKE '%附页%' 
THEN 1
ELSE 0
END AS IS_FP
FROM TMP_MAHP_QCTAG_ARCHIVE_16_DOC d
),
TMP_MAHP_QCTAG_ARCHIVE_16_DOC_EVAL AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    MAX(
CASE
WHEN d.IS_FP = 1
AND d.SUBMIT_AT IS NOT NULL
AND b.DISCHARGE_AT IS NOT NULL
AND d.SUBMIT_AT <= b.DISCHARGE_AT + INTERVAL '24 hours'
AND (
(b.ADMIT_AT IS NOT NULL 
AND b.ADMIT_AT <= b.DISCHARGE_AT 
AND d.SUBMIT_AT >= b.ADMIT_AT)
OR (b.ADMIT_AT IS NULL 
AND d.SUBMIT_AT >= b.DISCHARGE_AT)
) 
THEN 1
ELSE 0
END) AS FP_OK
FROM TMP_MAHP_QCTAG_ARCHIVE_16_DOC_KIND d
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
ON d.MAHP_ID = b.MAHP_ID
GROUP BY
d.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_16_24H AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN e.FP_OK = 1 
THEN '98175' 
ELSE '98176' 
END AS FP24H_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_16_DOC_EVAL e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(h24.FP24H_FLAG,
     '98176') AS FP24H_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_16_24H h24
ON b.MAHP_ID = h24.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.FP24H_FLAG AS FP24H_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.FP24H_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033226_1 CT/MRI检查记录符合的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033226_1 (CT/MRI检查记录符合的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_ctmri_comp_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033226_1 (CT/MRI检查记录符合的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.CTMRI_COMP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033226_1 (CT/MRI检查记录符合的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.CTMRI_COMP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033226_1 (CT/MRI检查记录符合的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_04_CTMRI_RPT AS (
SELECT DISTINCT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
    CASE 
WHEN r.encounter_id ~ '^[0-9]+$' 
THEN r.encounter_id::numeric 
END AS ENCOUNTER_ID,
    CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS MEDTECH_RPT_ID,
    CAST(LEFT(r.clin_order_item_no,
     64) AS VARCHAR(64)) AS CLIN_ORDER_ITEM_NO
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN public.medtech_ris_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
LEFT JOIN public.medtech_dict_rpt_type t
ON t.medtech_rpt_type_id = r.medtech_rpt_type_id
AND COALESCE(t.is_del,
     0) = 0
INNER JOIN ods_win60.inpatient_encounter e
ON CAST(e.hospital_soid AS VARCHAR) = r.hospital_soid
AND CAST(e.encounter_id AS VARCHAR) = r.encounter_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.medtech_rpt_status IN ('432962',
     '436610',
     '867698')
AND r.public_at IS NOT NULL
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND (
UPPER(
COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '')
|| ' ' || COALESCE(r.medtech_rpt_title,
     '')
|| ' ' || COALESCE(r.exam_ext_name,
     '')
) ~ '(^|[^A-Z])(CT|MRI|MR)([^A-Z]|$)'
OR COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '') LIKE '%磁共振%'
OR COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '') LIKE '%核磁%'
OR COALESCE(r.medtech_rpt_title,
     '') LIKE '%磁共振%'
OR COALESCE(r.medtech_rpt_title,
     '') LIKE '%核磁%'
OR COALESCE(r.exam_ext_name,
     '') LIKE '%磁共振%'
OR COALESCE(r.exam_ext_name,
     '') LIKE '%核磁%'
)
),
TMP_MAHP_QCTAG_ARCHIVE_00_05_CTMRI_ORD AS (
SELECT DISTINCT
    p.MAHP_ID AS MAHP_ID,
    p.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    p.ENCOUNTER_ID AS ENCOUNTER_ID,
    p.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    i.cli_order_id AS CLI_ORDER_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_04_CTMRI_RPT p
INNER JOIN ods_win60.inp_cli_order_item i
ON i.hospital_soid = p.HOSPITAL_SOID_SRC

CASE 
WHEN p.CLIN_ORDER_ITEM_NO ~ '^[0-9]+$' 
THEN p.CLIN_ORDER_ITEM_NO::numeric 
END
AND i.encounter_id = p.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status <> 98440
)
),
TMP_MAHP_QCTAG_ARCHIVE_04_CTMRI_ENC AS (
SELECT
    p.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    p.ENCOUNTER_ID AS ENCOUNTER_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_04_CTMRI_RPT p
GROUP BY
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_05_CTMRI_EMR_SET AS (
SELECT
    e.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    e.ENCOUNTER_ID AS ENCOUNTER_ID,
    s.inp_emr_set_id AS INP_EMR_SET_ID,
    s.inp_emr_record_id AS INP_EMR_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_04_CTMRI_ENC e
INNER JOIN ods_win60.inpatient_emr_set s
ON s.hospital_soid = e.HOSPITAL_SOID_SRC
AND s.encounter_id = e.ENCOUNTER_ID
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND (
s.inp_emr_status IS NULL
OR s.inp_emr_status <> 960076
)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND s.emr_document_concept_id IN (
399001365,
399001367,
399001369,
399001371,
399001373,
399001375,
399001377,
399001379,
399001381,
399001383,
399001385,
399001387
)
),
TMP_MAHP_QCTAG_ARCHIVE_04_RIS_RESULT AS (
SELECT DISTINCT
    CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
    CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS MEDTECH_RPT_ID,
    COALESCE(rr.exam_result,
     rr.exam_findings) AS EXAM_RESULT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN public.medtech_ris_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
INNER JOIN public.medtech_ris_report_result rr
ON rr.hospital_soid = r.hospital_soid
AND rr.medtech_rpt_id = r.medtech_rpt_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND COALESCE(rr.exam_result,
     rr.exam_findings) IS NOT NULL
AND LENGTH(REGEXP_REPLACE(COALESCE(rr.exam_result,
     rr.exam_findings),
     '[[:space:]]',
     '',
     'g')) > 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_05_CTMRI_MATCH AS (
SELECT DISTINCT
    o.MAHP_ID AS MAHP_ID,
    o.MEDTECH_RPT_ID AS MEDTECH_RPT_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_00_05_CTMRI_EMR_SET d
INNER JOIN ods_win60.inp_emr_set_quote_cli_order q
ON q.hospital_soid = d.HOSPITAL_SOID_SRC
AND q.encounter_id = d.ENCOUNTER_ID
AND q.inp_emr_set_id = d.INP_EMR_SET_ID
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_05_CTMRI_ORD o
ON o.HOSPITAL_SOID_SRC = q.hospital_soid
AND o.ENCOUNTER_ID = q.encounter_id
AND 
CASE
WHEN q.order_item_id IS NOT NULL
AND q.order_item_id = o.CLI_ORDER_ITEM_ID
AND 
CASE 
WHEN q.order_id IS NULL 
THEN 1 
WHEN q.order_id = o.CLI_ORDER_ID 
THEN 1 
ELSE 0 
END = 1
THEN 1
WHEN q.order_item_id IS NULL
AND q.order_id = o.CLI_ORDER_ID
THEN 1
ELSE 0
END = 1
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = d.HOSPITAL_SOID_SRC
AND c.encounter_id = d.ENCOUNTER_ID
AND c.inp_emr_set_id = d.INP_EMR_SET_ID
AND c.inp_emr_record_id = d.INP_EMR_RECORD_ID
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_04_RIS_RESULT rr
ON rr.HOSPITAL_SOID_SRC = o.HOSPITAL_SOID_SRC
AND rr.MEDTECH_RPT_ID = o.MEDTECH_RPT_ID
WHERE
COALESCE(q.is_del,
     0) = 0
AND COALESCE(q.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND c.inp_emr_content_plain_text IS NOT NULL
AND STRPOS(
REGEXP_REPLACE(c.inp_emr_content_plain_text,
     '[[:space:]]',
     '',
     'g'),
REGEXP_REPLACE(rr.EXAM_RESULT,
     '[[:space:]]',
     '',
     'g')
) > 0
),
TMP_MAHP_QCTAG_ARCHIVE_05_CTMRI_REV AS (
SELECT
    p.MAHP_ID AS MAHP_ID,
    CASE
WHEN mm.MEDTECH_RPT_ID IS NOT NULL 
THEN 1
ELSE 0
END AS MATCHED_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_04_CTMRI_RPT p
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_05_CTMRI_MATCH mm
ON mm.MAHP_ID = p.MAHP_ID
AND mm.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
),
TMP_MAHP_QCTAG_ARCHIVE_05_CTMRI_ENC AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    MIN(r.MATCHED_FLAG) AS MATCHED_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_05_CTMRI_REV r
GROUP BY
r.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_05_CTMRI AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN e.MATCHED_FLAG = 1 
THEN '98175'
ELSE '98176'
END AS CTMRI_COMP_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_05_CTMRI_ENC e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ct.CTMRI_COMP_FLAG,
     '98176') AS CTMRI_COMP_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_05_CTMRI ct
ON b.MAHP_ID = ct.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.CTMRI_COMP_FLAG AS CTMRI_COMP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.CTMRI_COMP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033227_1 接受CT/MRI检查的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033227_1 (接受CT/MRI检查的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_ctmri_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033227_1 (接受CT/MRI检查的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.CTMRI_EXAM_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033227_1 (接受CT/MRI检查的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.CTMRI_EXAM_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033227_1 (接受CT/MRI检查的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_04_CTMRI_RPT AS (
SELECT DISTINCT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
    CASE 
WHEN r.encounter_id ~ '^[0-9]+$' 
THEN r.encounter_id::numeric 
END AS ENCOUNTER_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN public.medtech_ris_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
LEFT JOIN public.medtech_dict_rpt_type t
ON t.medtech_rpt_type_id = r.medtech_rpt_type_id
AND COALESCE(t.is_del,
     0) = 0
INNER JOIN ods_win60.inpatient_encounter e
ON CAST(e.hospital_soid AS VARCHAR) = r.hospital_soid
AND CAST(e.encounter_id AS VARCHAR) = r.encounter_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.medtech_rpt_status IN ('432962',
     '436610',
     '867698')
AND r.public_at IS NOT NULL
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND (
UPPER(
COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '')
|| ' ' || COALESCE(r.medtech_rpt_title,
     '')
|| ' ' || COALESCE(r.exam_ext_name,
     '')
) ~ '(^|[^A-Z])(CT|MRI|MR)([^A-Z]|$)'
OR COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '') LIKE '%磁共振%'
OR COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '') LIKE '%核磁%'
OR COALESCE(r.medtech_rpt_title,
     '') LIKE '%磁共振%'
OR COALESCE(r.medtech_rpt_title,
     '') LIKE '%核磁%'
OR COALESCE(r.exam_ext_name,
     '') LIKE '%磁共振%'
OR COALESCE(r.exam_ext_name,
     '') LIKE '%核磁%'
)
),
TMP_MAHP_QCTAG_ARCHIVE_04_CTMRI_ENC AS (
SELECT
    p.MAHP_ID AS MAHP_ID,
    COUNT(*) AS RPT_CNT
FROM TMP_MAHP_QCTAG_ARCHIVE_04_CTMRI_RPT p
GROUP BY
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_04_EXAM AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(c.RPT_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS CTMRI_EXAM_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_04_CTMRI_ENC c
ON m.MAHP_ID = c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ex.CTMRI_EXAM_FLAG,
     '98176') AS CTMRI_EXAM_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_04_EXAM ex
ON b.MAHP_ID = ex.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.CTMRI_EXAM_FLAG AS CTMRI_EXAM_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.CTMRI_EXAM_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033228_1 病理检查记录符合的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033228_1 (病理检查记录符合的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_path_comp_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033228_1 (病理检查记录符合的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.PATH_COMP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033228_1 (病理检查记录符合的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.PATH_COMP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033228_1 (病理检查记录符合的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_04_PATH_RPT AS (
SELECT DISTINCT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
    CASE 
WHEN r.encounter_id ~ '^[0-9]+$' 
THEN r.encounter_id::numeric 
END AS ENCOUNTER_ID,
    CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS MEDTECH_RPT_ID,
    CAST(LEFT(r.clin_order_item_no,
     64) AS VARCHAR(64)) AS CLIN_ORDER_ITEM_NO,
    REGEXP_REPLACE(COALESCE(rc.exam_position,
     ''),
     '[[:space:]]',
     '',
     'g') AS RPT_POS_CLEAN,
    CAST(LEFT(rc.exam_findings,
     4000) AS VARCHAR(4000)) AS PATHOLOGY_DIAGNOSIS_DESC
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN public.medtech_ris_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
LEFT JOIN public.medtech_dict_rpt_type t
ON t.medtech_rpt_type_id = r.medtech_rpt_type_id
AND COALESCE(t.is_del,
     0) = 0
LEFT JOIN (
SELECT
medtech_rpt_id,
hospital_soid,
MAX(exam_position) AS exam_position,
MAX(exam_findings) AS exam_findings
FROM public.medtech_ris_report_result
WHERE COALESCE(is_del,
     0) = 0
GROUP BY
medtech_rpt_id,
hospital_soid
) rc
ON rc.medtech_rpt_id = r.medtech_rpt_id
AND rc.hospital_soid = r.hospital_soid
INNER JOIN ods_win60.inpatient_encounter e
ON CAST(e.hospital_soid AS VARCHAR) = r.hospital_soid
AND CAST(e.encounter_id AS VARCHAR) = r.encounter_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.medtech_rpt_status IN ('432962',
     '436610',
     '867698')
AND r.public_at IS NOT NULL
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND (
COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '') LIKE '%病理%'
OR COALESCE(r.medtech_rpt_title,
     '') LIKE '%病理%'
OR COALESCE(r.exam_ext_name,
     '') LIKE '%病理%'
OR UPPER(
COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '')
|| ' ' || COALESCE(r.exam_ext_name,
     '')
) ~ '(^|[^A-Z])(PIS|PATHOLOGY)([^A-Z]|$)'
)
),
TMP_MAHP_QCTAG_ARCHIVE_00_06_PATH_ORD AS (
SELECT DISTINCT
    p.MAHP_ID AS MAHP_ID,
    p.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    p.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_04_PATH_RPT p
INNER JOIN ods_win60.inp_cli_order_item i
ON i.hospital_soid = p.HOSPITAL_SOID_SRC

CASE 
WHEN p.CLIN_ORDER_ITEM_NO ~ '^[0-9]+$' 
THEN p.CLIN_ORDER_ITEM_NO::numeric 
END
AND i.encounter_id = p.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status <> 98440
)
),
TMP_MAHP_QCTAG_ARCHIVE_06_PATH_OF AS (
SELECT
    o.MAHP_ID AS MAHP_ID,
    o.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    1 AS ORDER_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_00_06_PATH_ORD o
GROUP BY
o.MAHP_ID,
o.MEDTECH_RPT_ID
),
TMP_MAHP_QCTAG_ARCHIVE_04_PATH_ENC AS (
SELECT
    p.MAHP_ID AS MAHP_ID,
    p.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    p.ENCOUNTER_ID AS ENCOUNTER_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_04_PATH_RPT p
GROUP BY
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_06_PATH_DOCS AS (
SELECT
    e.MAHP_ID AS MAHP_ID,
    CASE
WHEN s.emr_document_concept_id = 399001282 
THEN 'SURGERY'
ELSE 'PROGRESS'
END AS DOC_KIND,
    REGEXP_REPLACE(COALESCE(c.inp_emr_content_plain_text,
     ''),
     '[[:space:]]',
     '',
     'g') AS BODY_TEXT
FROM TMP_MAHP_QCTAG_ARCHIVE_04_PATH_ENC e
INNER JOIN ods_win60.inpatient_emr_set s
ON s.hospital_soid = e.HOSPITAL_SOID_SRC
AND s.encounter_id = e.ENCOUNTER_ID
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
AND c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (
s.inp_emr_status IS NULL
OR s.inp_emr_status <> 960076
)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND s.emr_document_concept_id IN (
399001282,
399001365,
399001367,
399001369,
399001371,
399001373,
399001375,
399001377,
399001379,
399001381,
399001383,
399001385,
399001387
)
),
TMP_MAHP_QCTAG_ARCHIVE_06_PATH_HASSURG AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    MAX(
CASE
WHEN d.DOC_KIND = 'SURGERY' 
THEN 1
ELSE 0
END
) AS HAS_SURGERY_DOC
FROM TMP_MAHP_QCTAG_ARCHIVE_00_06_PATH_DOCS d
GROUP BY
d.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_06_PATH_SP AS (
SELECT
    o.MAHP_ID AS MAHP_ID,
    o.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    MAX(
CASE
WHEN d.BODY_TEXT IS NULL 
THEN 0
WHEN LENGTH(REGEXP_REPLACE(COALESCE(sp.speci_text,
     ''),
     '[[:space:]]',
     '',
     'g')) > 0
AND STRPOS(d.BODY_TEXT,
     REGEXP_REPLACE(COALESCE(sp.speci_text,
     ''),
     '[[:space:]]',
     '',
     'g')) > 0
THEN 1
WHEN LENGTH(REGEXP_REPLACE(COALESCE(sp.collection_body_site_text,
     ''),
     '[[:space:]]',
     '',
     'g')) > 0
AND STRPOS(d.BODY_TEXT,
     REGEXP_REPLACE(COALESCE(sp.collection_body_site_text,
     ''),
     '[[:space:]]',
     '',
     'g')) > 0
THEN 1
ELSE 0
END
) AS SP_MATCHED
FROM TMP_MAHP_QCTAG_ARCHIVE_00_06_PATH_ORD o
INNER JOIN ods_win60.inp_pathology_order_item_sp sp
ON sp.hospital_soid = o.HOSPITAL_SOID_SRC
AND sp.cli_order_item_id = o.CLI_ORDER_ITEM_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_06_PATH_DOCS d
ON d.MAHP_ID = o.MAHP_ID
AND d.DOC_KIND = 'SURGERY'
WHERE
COALESCE(sp.is_del,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
GROUP BY
o.MAHP_ID,
o.MEDTECH_RPT_ID,
sp.pathol_order_item_speci_id
),
TMP_MAHP_QCTAG_ARCHIVE_06_PATH_SP_AGG AS (
SELECT
    s.MAHP_ID AS MAHP_ID,
    s.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    MIN(s.SP_MATCHED) AS ORDER_SP_ALL_MATCHED
FROM TMP_MAHP_QCTAG_ARCHIVE_00_06_PATH_SP s
GROUP BY
s.MAHP_ID,
s.MEDTECH_RPT_ID
),
TMP_MAHP_QCTAG_ARCHIVE_06_PATH_POS_AGG AS (
SELECT
    p.MAHP_ID AS MAHP_ID,
    p.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    MAX(
CASE
WHEN LENGTH(p.RPT_POS_CLEAN) > 0
AND STRPOS(d.BODY_TEXT,
     p.RPT_POS_CLEAN) > 0
THEN 1
ELSE 0
END
) AS RPT_POS_MATCHED
FROM TMP_MAHP_QCTAG_ARCHIVE_04_PATH_RPT p
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_06_PATH_DOCS d
ON d.MAHP_ID = p.MAHP_ID
AND d.DOC_KIND = 'SURGERY'
WHERE
LENGTH(p.RPT_POS_CLEAN) > 0
GROUP BY
p.MAHP_ID,
p.MEDTECH_RPT_ID
),
TMP_MAHP_QCTAG_ARCHIVE_04_RIS_RESULT AS (
SELECT DISTINCT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS MEDTECH_RPT_ID,
    COALESCE(rr.exam_result,
     rr.exam_findings) AS EXAM_RESULT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN public.medtech_ris_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
INNER JOIN public.medtech_ris_report_result rr
ON rr.hospital_soid = r.hospital_soid
AND rr.medtech_rpt_id = r.medtech_rpt_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND COALESCE(rr.exam_result,
     rr.exam_findings) IS NOT NULL
AND LENGTH(REGEXP_REPLACE(COALESCE(rr.exam_result,
     rr.exam_findings),
     '[[:space:]]',
     '',
     'g')) > 0
),
TMP_MAHP_QCTAG_ARCHIVE_06_PATH_DIAG AS (
SELECT
    p.MAHP_ID AS MAHP_ID,
    p.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    REGEXP_REPLACE(
COALESCE(rr.EXAM_RESULT,
     p.PATHOLOGY_DIAGNOSIS_DESC,
     ''),
'[[:space:]]',
'',
'g'
) AS DIAG_CLEAN
FROM TMP_MAHP_QCTAG_ARCHIVE_04_PATH_RPT p
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_04_RIS_RESULT rr
ON rr.MAHP_ID = p.MAHP_ID
AND rr.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
),
TMP_MAHP_QCTAG_ARCHIVE_06_PATH_DIAG_EV AS (
SELECT
    rd.MAHP_ID AS MAHP_ID,
    rd.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    MAX(
CASE
WHEN LENGTH(rd.DIAG_CLEAN) > 0
AND STRPOS(d.BODY_TEXT,
     rd.DIAG_CLEAN) > 0
THEN 1
ELSE 0
END
) AS DIAG_MATCHED_PROGRESS
FROM TMP_MAHP_QCTAG_ARCHIVE_06_PATH_DIAG rd
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_06_PATH_DOCS d
ON d.MAHP_ID = rd.MAHP_ID
AND d.DOC_KIND = 'PROGRESS'
GROUP BY
rd.MAHP_ID,
rd.MEDTECH_RPT_ID
),
TMP_MAHP_QCTAG_ARCHIVE_06_PATH_ENC_EV AS (
SELECT
    p.MAHP_ID AS MAHP_ID,
    MIN(
CASE
WHEN of.ORDER_FLAG IS NOT NULL
AND COALESCE(df.HAS_SURGERY_DOC,
     0) = 1
AND (
COALESCE(se.ORDER_SP_ALL_MATCHED,
     0) = 1
OR COALESCE(pe.RPT_POS_MATCHED,
     0) = 1
)
AND COALESCE(de.DIAG_MATCHED_PROGRESS,
     0) = 1
THEN 1
ELSE 0
END
) AS STRICT_MATCHED_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_04_PATH_RPT p
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_06_PATH_OF of
ON of.MAHP_ID = p.MAHP_ID
AND of.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_06_PATH_HASSURG df
ON df.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_06_PATH_SP_AGG se
ON se.MAHP_ID = p.MAHP_ID
AND se.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_06_PATH_POS_AGG pe
ON pe.MAHP_ID = p.MAHP_ID
AND pe.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_06_PATH_DIAG_EV de
ON de.MAHP_ID = p.MAHP_ID
AND de.MEDTECH_RPT_ID = p.MEDTECH_RPT_ID
GROUP BY
p.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_06_PATH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN e.STRICT_MATCHED_FLAG = 1 
THEN '98175'
ELSE '98176'
END AS PATH_COMP_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_06_PATH_ENC_EV e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(pa.PATH_COMP_FLAG,
     '98176') AS PATH_COMP_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_06_PATH pa
ON b.MAHP_ID = pa.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.PATH_COMP_FLAG AS PATH_COMP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.PATH_COMP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033229_1 开展病理检查的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033229_1 (开展病理检查的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_path_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033229_1 (开展病理检查的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.PATH_EXAM_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033229_1 (开展病理检查的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.PATH_EXAM_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033229_1 (开展病理检查的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_04_PATH_RPT AS (
SELECT DISTINCT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
    CASE 
WHEN r.encounter_id ~ '^[0-9]+$' 
THEN r.encounter_id::numeric 
END AS ENCOUNTER_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN public.medtech_ris_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
LEFT JOIN public.medtech_dict_rpt_type t
ON t.medtech_rpt_type_id = r.medtech_rpt_type_id
AND COALESCE(t.is_del,
     0) = 0
INNER JOIN ods_win60.inpatient_encounter e
ON CAST(e.hospital_soid AS VARCHAR) = r.hospital_soid
AND CAST(e.encounter_id AS VARCHAR) = r.encounter_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.medtech_rpt_status IN ('432962',
     '436610',
     '867698')
AND r.public_at IS NOT NULL
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND (
COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '') LIKE '%病理%'
OR COALESCE(r.medtech_rpt_title,
     '') LIKE '%病理%'
OR COALESCE(r.exam_ext_name,
     '') LIKE '%病理%'
OR UPPER(
COALESCE(t.medtech_rpt_type_name,
     r.medtech_rpt_type_name,
     '')
|| ' ' || COALESCE(r.exam_ext_name,
     '')
) ~ '(^|[^A-Z])(PIS|PATHOLOGY)([^A-Z]|$)'
)
),
TMP_MAHP_QCTAG_ARCHIVE_04_PATH_ENC AS (
SELECT
    p.MAHP_ID AS MAHP_ID,
    COUNT(*) AS RPT_CNT
FROM TMP_MAHP_QCTAG_ARCHIVE_04_PATH_RPT p
GROUP BY
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_04_EXAM AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(p.RPT_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS PATH_EXAM_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_04_PATH_ENC p
ON m.MAHP_ID = p.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ex.PATH_EXAM_FLAG,
     '98176') AS PATH_EXAM_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_04_EXAM ex
ON b.MAHP_ID = ex.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.PATH_EXAM_FLAG AS PATH_EXAM_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.PATH_EXAM_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033230_1 细菌培养检查记录符合的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033230_1 (细菌培养检查记录符合的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_bac_comp_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033230_1 (细菌培养检查记录符合的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.BAC_COMP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033230_1 (细菌培养检查记录符合的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.BAC_COMP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033230_1 (细菌培养检查记录符合的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_ROWS AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
    CASE 
WHEN r.encounter_id ~ '^[0-9]+$' 
THEN r.encounter_id::numeric 
END AS ENCOUNTER_ID,
    CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS MEDTECH_RPT_ID,
    CASE 
WHEN ms.medtech_rpt_result_id ~ '^[0-9]+$' 
THEN ms.medtech_rpt_result_id::numeric 
END AS MEDTECH_RPT_RESULT_ID,
    CAST(LEFT(r.clin_order_item_no,
     64) AS VARCHAR(64)) AS CLIN_ORDER_ITEM_NO,
    REGEXP_REPLACE(COALESCE(ms.mis_culture_result,
     ''),
     '[[:space:]]',
     '',
     'g') AS RES_CLEAN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN public.medtech_mis_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
INNER JOIN public.medtech_mis_report_result ms
ON ms.hospital_soid = r.hospital_soid
AND ms.medtech_rpt_id = r.medtech_rpt_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.medtech_rpt_status IN ('432962',
     '436610',
     '867698')
AND r.publish_at IS NOT NULL
AND COALESCE(ms.is_del,
     0) = 0
AND (
ms.mis_rpt_type_code IN ('377039',
     '377041')
OR (
ms.mis_rpt_type_code IS NULL
AND LENGTH(BTRIM(COALESCE(ms.mis_culture_result,
     ''))) > 0
AND COALESCE(ms.mis_rpt_type_name,
     '') NOT LIKE '%涂片%'
AND COALESCE(ms.mis_rpt_type_name,
     '') NOT LIKE '%药敏%'
)
)
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CAND AS (
SELECT
    p.MAHP_ID AS MAHP_ID,
    p.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    p.ENCOUNTER_ID AS ENCOUNTER_ID,
    p.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    p.CLIN_ORDER_ITEM_NO AS CLIN_ORDER_ITEM_NO
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_ROWS p
GROUP BY
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID,
p.MEDTECH_RPT_ID,
p.CLIN_ORDER_ITEM_NO
),
TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_ORD AS (
SELECT DISTINCT
    c.MAHP_ID AS MAHP_ID,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.ENCOUNTER_ID AS ENCOUNTER_ID,
    c.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    i.cs_id AS CS_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CAND c
INNER JOIN ods_win60.inp_cli_order_item i
ON i.hospital_soid = c.HOSPITAL_SOID_SRC

CASE 
WHEN c.CLIN_ORDER_ITEM_NO ~ '^[0-9]+$' 
THEN c.CLIN_ORDER_ITEM_NO::numeric 
END
AND i.encounter_id = c.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status <> 98440
)
),
TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_CS AS (
SELECT
    o.MAHP_ID AS MAHP_ID,
    o.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    o.ENCOUNTER_ID AS ENCOUNTER_ID,
    o.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    CASE
WHEN cs.cs_type_code IN (98071,
     98076)
AND (
COALESCE(cs.cs_name,
     '') LIKE '%培养%'
OR COALESCE(cs.cs_name,
     '') LIKE '%一般细菌%'
OR (
COALESCE(cs.cs_name,
     '') LIKE '%细菌%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%涂片%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%染色%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%抗原%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%抗体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%核酸%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%内毒素%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%计数%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%定量%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%阴道病%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%呼气%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%尿素%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%荧光%'
AND UPPER(COALESCE(cs.cs_name,
     '')) NOT LIKE '%PCR%'
)
)
AND NOT (
(
COALESCE(cs.cs_name,
     '') LIKE '%真菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%霉菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%念珠菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%隐球菌%'
)
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细菌%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%需氧%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%厌氧%'
)
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%支原体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%衣原体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%病毒%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%胚胎%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%囊胚%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细胞%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%染色体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%指示剂%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养液%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%肝炎%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%梅毒%'
AND NOT (
COALESCE(cs.cs_name,
     '') LIKE '%涂片%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养%'
)
AND NOT (
COALESCE(cs.cs_name,
     '') LIKE '%药敏%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细菌%'
)
THEN 1
ELSE 0
END AS BACTERIAL_ITEM_FLAG,
    CASE
WHEN cs.cs_type_code NOT IN (98071,
     98076)
OR (
(
COALESCE(cs.cs_name,
     '') LIKE '%真菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%霉菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%念珠菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%隐球菌%'
)
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细菌%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%需氧%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%厌氧%'
)
OR COALESCE(cs.cs_name,
     '') LIKE '%支原体%'
OR COALESCE(cs.cs_name,
     '') LIKE '%衣原体%'
OR COALESCE(cs.cs_name,
     '') LIKE '%病毒%'
OR COALESCE(cs.cs_name,
     '') LIKE '%肝炎%'
OR COALESCE(cs.cs_name,
     '') LIKE '%梅毒%'
OR (
COALESCE(cs.cs_name,
     '') LIKE '%涂片%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养%'
)
THEN 1
ELSE 0
END AS MIXED_ITEM_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_ORD o
INNER JOIN ods_win60.clinical_service cs
ON cs.hospital_soid = o.HOSPITAL_SOID_SRC
AND cs.cs_id = o.CS_ID
WHERE
COALESCE(cs.is_del,
     0) = 0
AND COALESCE(cs.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CLS AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.ENCOUNTER_ID AS ENCOUNTER_ID,
    c.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    MAX(c.BACTERIAL_ITEM_FLAG) AS BACTERIAL_FLAG,
    MAX(c.MIXED_ITEM_FLAG) AS MIXED_PROJECT_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_CS c
GROUP BY
c.MAHP_ID,
c.HOSPITAL_SOID_SRC,
c.ENCOUNTER_ID,
c.MEDTECH_RPT_ID
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.ENCOUNTER_ID AS ENCOUNTER_ID,
    c.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    c.MIXED_PROJECT_FLAG AS MIXED_PROJECT_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CLS c
WHERE
c.BACTERIAL_FLAG = 1
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR_ENC AS (
SELECT
    h.MAHP_ID AS MAHP_ID,
    h.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    h.ENCOUNTER_ID AS ENCOUNTER_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR h
GROUP BY
h.MAHP_ID,
h.HOSPITAL_SOID_SRC,
h.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_DOCS AS (
SELECT
    e.MAHP_ID AS MAHP_ID,
    REGEXP_REPLACE(COALESCE(c.inp_emr_content_plain_text,
     ''),
     '[[:space:]]',
     '',
     'g') AS BODY_TEXT
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR_ENC e
INNER JOIN ods_win60.inpatient_emr_set s
ON s.hospital_soid = e.HOSPITAL_SOID_SRC
AND s.encounter_id = e.ENCOUNTER_ID
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
AND c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (
s.inp_emr_status IS NULL
OR s.inp_emr_status <> 960076
)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND s.emr_document_concept_id IN (
399001365,
399001367,
399001369,
399001371,
399001373,
399001375,
399001377,
399001379,
399001381,
399001383,
399001385,
399001387
)
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_RES_EV AS (
SELECT
    h.MAHP_ID AS MAHP_ID,
    h.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    MAX(
CASE
WHEN h.MIXED_PROJECT_FLAG = 1
OR LENGTH(mr.RES_CLEAN) = 0
OR d.BODY_TEXT IS NULL
THEN 0
WHEN STRPOS(d.BODY_TEXT,
     mr.RES_CLEAN) > 0 
THEN 1
ELSE 0
END
) AS RESULT_MATCHED
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR h
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_07_BAC_ROWS mr
ON mr.MAHP_ID = h.MAHP_ID
AND mr.MEDTECH_RPT_ID = h.MEDTECH_RPT_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_DOCS d
ON d.MAHP_ID = h.MAHP_ID
GROUP BY
h.MAHP_ID,
h.MEDTECH_RPT_ID,
mr.MEDTECH_RPT_RESULT_ID
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_ENC_EV AS (
SELECT
    h.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(rm.RESULT_MATCHED,
     0)) AS MATCHED_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR h
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_07_BAC_RES_EV rm
ON rm.MAHP_ID = h.MAHP_ID
AND rm.MEDTECH_RPT_ID = h.MEDTECH_RPT_ID
GROUP BY
h.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN e.MATCHED_FLAG = 1 
THEN '98175'
ELSE '98176'
END AS BAC_COMP_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_07_BAC_ENC_EV e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ba.BAC_COMP_FLAG,
     '98176') AS BAC_COMP_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_07_BAC ba
ON b.MAHP_ID = ba.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.BAC_COMP_FLAG AS BAC_COMP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.BAC_COMP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033231_1 开展细菌培养检查的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033231_1 (开展细菌培养检查的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_bac_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033231_1 (开展细菌培养检查的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.BAC_CULTURE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033231_1 (开展细菌培养检查的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.BAC_CULTURE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033231_1 (开展细菌培养检查的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_ROWS AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
    CASE 
WHEN r.encounter_id ~ '^[0-9]+$' 
THEN r.encounter_id::numeric 
END AS ENCOUNTER_ID,
    CASE 
WHEN r.medtech_rpt_id ~ '^[0-9]+$' 
THEN r.medtech_rpt_id::numeric 
END AS MEDTECH_RPT_ID,
    CAST(LEFT(r.clin_order_item_no,
     64) AS VARCHAR(64)) AS CLIN_ORDER_ITEM_NO
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN public.medtech_mis_report r
ON CAST(m.MAHP_ID_SRC AS VARCHAR) = r.encounter_id
AND CAST(m.HOSPITAL_SOID_SRC AS VARCHAR) = r.hospital_soid
INNER JOIN public.medtech_mis_report_result ms
ON ms.hospital_soid = r.hospital_soid
AND ms.medtech_rpt_id = r.medtech_rpt_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.medtech_rpt_status IN ('432962',
     '436610',
     '867698')
AND r.publish_at IS NOT NULL
AND COALESCE(ms.is_del,
     0) = 0
AND (
ms.mis_rpt_type_code IN ('377039',
     '377041')
OR (
ms.mis_rpt_type_code IS NULL
AND LENGTH(BTRIM(COALESCE(ms.mis_culture_result,
     ''))) > 0
AND COALESCE(ms.mis_rpt_type_name,
     '') NOT LIKE '%涂片%'
AND COALESCE(ms.mis_rpt_type_name,
     '') NOT LIKE '%药敏%'
)
)
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CAND AS (
SELECT
    p.MAHP_ID AS MAHP_ID,
    p.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    p.ENCOUNTER_ID AS ENCOUNTER_ID,
    p.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    p.CLIN_ORDER_ITEM_NO AS CLIN_ORDER_ITEM_NO
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_ROWS p
GROUP BY
p.MAHP_ID,
p.HOSPITAL_SOID_SRC,
p.ENCOUNTER_ID,
p.MEDTECH_RPT_ID,
p.CLIN_ORDER_ITEM_NO
),
TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_ORD AS (
SELECT DISTINCT
    c.MAHP_ID AS MAHP_ID,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.ENCOUNTER_ID AS ENCOUNTER_ID,
    c.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    i.cs_id AS CS_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CAND c
INNER JOIN ods_win60.inp_cli_order_item i
ON i.hospital_soid = c.HOSPITAL_SOID_SRC

CASE 
WHEN c.CLIN_ORDER_ITEM_NO ~ '^[0-9]+$' 
THEN c.CLIN_ORDER_ITEM_NO::numeric 
END
AND i.encounter_id = c.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status <> 98440
)
),
TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_CS AS (
SELECT
    o.MAHP_ID AS MAHP_ID,
    o.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    o.ENCOUNTER_ID AS ENCOUNTER_ID,
    o.MEDTECH_RPT_ID AS MEDTECH_RPT_ID,
    CASE
WHEN cs.cs_type_code IN (98071,
     98076)
AND (
COALESCE(cs.cs_name,
     '') LIKE '%培养%'
OR COALESCE(cs.cs_name,
     '') LIKE '%一般细菌%'
OR (
COALESCE(cs.cs_name,
     '') LIKE '%细菌%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%涂片%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%染色%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%抗原%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%抗体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%核酸%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%内毒素%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%计数%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%定量%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%阴道病%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%呼气%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%尿素%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%荧光%'
AND UPPER(COALESCE(cs.cs_name,
     '')) NOT LIKE '%PCR%'
)
)
AND NOT (
(
COALESCE(cs.cs_name,
     '') LIKE '%真菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%霉菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%念珠菌%'
OR COALESCE(cs.cs_name,
     '') LIKE '%隐球菌%'
)
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细菌%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%需氧%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%厌氧%'
)
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%支原体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%衣原体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%病毒%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%胚胎%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%囊胚%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细胞%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%染色体%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%指示剂%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养液%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%肝炎%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%梅毒%'
AND NOT (
COALESCE(cs.cs_name,
     '') LIKE '%涂片%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养%'
)
AND NOT (
COALESCE(cs.cs_name,
     '') LIKE '%药敏%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%培养%'
AND COALESCE(cs.cs_name,
     '') NOT LIKE '%细菌%'
)
THEN 1
ELSE 0
END AS BACTERIAL_ITEM_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_ORD o
INNER JOIN ods_win60.clinical_service cs
ON cs.hospital_soid = o.HOSPITAL_SOID_SRC
AND cs.cs_id = o.CS_ID
WHERE
COALESCE(cs.is_del,
     0) = 0
AND COALESCE(cs.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CLS AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(c.BACTERIAL_ITEM_FLAG) AS BACTERIAL_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_00_07_BAC_CS c
GROUP BY
c.MAHP_ID,
c.HOSPITAL_SOID_SRC,
c.ENCOUNTER_ID,
c.MEDTECH_RPT_ID
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.ENCOUNTER_ID AS ENCOUNTER_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_CLS c
WHERE
c.BACTERIAL_FLAG = 1
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR_ENC AS (
SELECT
    h.MAHP_ID AS MAHP_ID,
    COUNT(*) AS RPT_CNT
FROM TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR h
GROUP BY
h.MAHP_ID,
h.HOSPITAL_SOID_SRC,
h.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_07_BAC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(he.RPT_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS BAC_CULTURE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_07_BAC_HCR_ENC he
ON m.MAHP_ID = he.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ba.BAC_CULTURE_FLAG,
     '98176') AS BAC_CULTURE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_07_BAC ba
ON b.MAHP_ID = ba.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.BAC_CULTURE_FLAG AS BAC_CULTURE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.BAC_CULTURE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033234_1 恶性肿瘤化学治疗记录符合的归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033234_1 (恶性肿瘤化学治疗记录符合的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_chemo_comp_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033234_1 (恶性肿瘤化学治疗记录符合的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.CHEMO_COMP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033234_1 (恶性肿瘤化学治疗记录符合的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.CHEMO_COMP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033234_1 (恶性肿瘤化学治疗记录符合的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_DIAG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    m.MAHP_ID_SRC AS MAHP_ID_SRC,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[^A-Z0-9]',
     '',
     'g') AS DX_NORM
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON m.MAHP_ID_SRC = d.encounter_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.diagnosis_status IS NULL 
OR d.diagnosis_status <> 152551)
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ENC AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    MAX(
CASE
WHEN SUBSTR(d.DX_NORM,
     1,
     4) = 'Z511' 
THEN 1
ELSE 0
END) AS ENC_Z511_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_DIAG d
GROUP BY
d.MAHP_ID,
d.MAHP_ID_SRC,
d.HOSPITAL_SOID_SRC
HAVING
SUM(
CASE
WHEN (
(
d.DX_NORM ~ '^C[0-9]{2}'
AND SUBSTR(d.DX_NORM,
     1,
     3) BETWEEN 'C00' 
AND 'C97'
)
OR d.DX_NORM ~ '^D0[0-9]'
OR SUBSTR(d.DX_NORM,
     1,
     4) = 'Z511'
) 
THEN 1
ELSE 0
END) > 0
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ONC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID,
    MAX(
CASE
WHEN oi.treatment_method_code = 138451 
THEN 1
ELSE 0
END) AS ONC_CHEMO_METHOD,
    MAX(
CASE
WHEN oi.treatment_method_code IN (138449,
     138450,
     138452) 
THEN 1
ELSE 0
END) AS ONC_NONCHEMO_METHOD
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.onc_treatment_order oo
ON oo.hospital_soid = i.hospital_soid
AND oo.cli_order_id = i.cli_order_id
INNER JOIN ods_win60.onc_treatment_order_item oi
ON oi.onc_treatment_order_id = oo.onc_treatment_order_id
AND oi.hospital_soid = oo.hospital_soid
AND oi.cs_id = i.cs_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(oo.is_del,
     0) = 0
AND COALESCE(oo.lake_del_flag,
     0) = 0
AND (oo.cli_order_status IS NULL 
OR oo.cli_order_status NOT IN (98440,
     399679731))
AND COALESCE(oi.is_del,
     0) = 0
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ITEM_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    m.MAHP_ID_SRC AS MAHP_ID_SRC,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID,
    MAX(e.ENC_Z511_FLAG) AS ENC_Z511_FLAG,
    MAX(i.cs_name) AS CS_NAME,
    MAX(i.goods_name) AS GOODS_NAME,
    MAX(i.cs_type_code) AS CS_TYPE_CODE,
    MAX(
CASE
WHEN i.treatment_method_code = 138451
OR oni.ONC_CHEMO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_CHEMO,
    MAX(
CASE
WHEN i.treatment_method_code IN (138449,
     138450,
     138452)
OR oni.ONC_NONCHEMO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_NONCHEMO,
    MAX(
CASE
WHEN o.cli_order_status IS NULL
OR o.cli_order_status NOT IN (98440,
     399679731)
THEN 1
ELSE 0
END) AS ORDER_STATUS_OK
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ENC e
ON e.MAHP_ID = m.MAHP_ID
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ONC oni
ON oni.MAHP_ID = m.MAHP_ID
AND oni.CLI_ORDER_ITEM_ID = i.cli_order_item_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ITEM_CAND AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    t.MAHP_ID_SRC AS MAHP_ID_SRC,
    t.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    t.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
    t.ENC_Z511_FLAG AS ENC_Z511_FLAG,
    BTRIM(COALESCE(t.CS_NAME,
     '')) AS CS_RAW,
    BTRIM(COALESCE(t.GOODS_NAME,
     '')) AS GOODS_RAW,
    CASE
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%顺铂%' 
THEN '顺铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%卡铂%' 
THEN '卡铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%奥沙利铂%' 
THEN '奥沙利铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%洛铂%' 
THEN '洛铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%奈达铂%' 
THEN '奈达铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%紫杉醇%' 
THEN '紫杉醇'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%多西他赛%' 
THEN '多西他赛'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%卡巴他赛%' 
THEN '卡巴他赛'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%培美曲塞%' 
THEN '培美曲塞'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%吉西他滨%' 
THEN '吉西他滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%卡培他滨%' 
THEN '卡培他滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%氟尿嘧啶%' 
THEN '氟尿嘧啶'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替吉奥%' 
THEN '替吉奥'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替加氟%' 
THEN '替加氟'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%阿糖胞苷%' 
THEN '阿糖胞苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%雷替曲塞%' 
THEN '雷替曲塞'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%氟达拉滨%' 
THEN '氟达拉滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%克拉屈滨%' 
THEN '克拉屈滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%地西他滨%' 
THEN '地西他滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%阿扎胞苷%' 
THEN '阿扎胞苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%依托泊苷%' 
THEN '依托泊苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%伊立替康%' 
THEN '伊立替康'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%拓扑替康%' 
THEN '拓扑替康'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替尼泊苷%' 
THEN '替尼泊苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%表柔比星%' 
THEN '表柔比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%多柔比星%' 
THEN '多柔比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%吡柔比星%' 
THEN '吡柔比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%柔红霉素%' 
THEN '柔红霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%伊达比星%' 
THEN '伊达比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%米托蒽醌%' 
THEN '米托蒽醌'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%博来霉素%' 
THEN '博来霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%平阳霉素%' 
THEN '平阳霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%丝裂霉素%' 
THEN '丝裂霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%放线菌素D%' 
THEN '放线菌素D'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春新碱%' 
THEN '长春新碱'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春瑞滨%' 
THEN '长春瑞滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春地辛%' 
THEN '长春地辛'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春花碱%' 
THEN '长春花碱'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%高三尖杉酯碱%' 
THEN '高三尖杉酯碱'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%异环磷酰胺%' 
THEN '异环磷酰胺'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替莫唑胺%' 
THEN '替莫唑胺'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%达卡巴嗪%' 
THEN '达卡巴嗪'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%苯达莫司汀%' 
THEN '苯达莫司汀'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%苯丁酸氮芥%' 
THEN '苯丁酸氮芥'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%美法仑%' 
THEN '美法仑'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%白消安%' 
THEN '白消安'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%洛莫司汀%' 
THEN '洛莫司汀'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%司莫司汀%' 
THEN '司莫司汀'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%硼替佐米%' 
THEN '硼替佐米'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%门冬酰胺酶%' 
THEN '门冬酰胺酶'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%三氧化二砷%' 
THEN '三氧化二砷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%艾立布林%' 
THEN '艾立布林'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%甲氨蝶呤%' 
THEN '甲氨蝶呤'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%环磷酰胺%' 
THEN '环磷酰胺'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%羟基脲%' 
THEN '羟基脲'
ELSE NULL
END AS GENERIC_NAME,
    REGEXP_REPLACE(
REGEXP_REPLACE(
REGEXP_REPLACE(
BTRIM(COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '')),
'(\([^)]*\)|（[^）]*）|\[[^]]*\]|【[^】]*】|★)',
'',
'g'
),
'^(注射用|口服|外用|复方)',
''
),
'(氯化钠注射液|葡萄糖注射液|注射用无菌粉末|注射液|注射剂|胶囊|分散片|缓释片|肠溶片|片|颗粒|口服液|粉针|栓)$',
''
) AS GEN_STEM_RAW,
    t.TREAT_METHOD_CHEMO AS EXPLICIT_CHEMO_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ITEM_RAW t
WHERE
t.ORDER_STATUS_OK = 1
AND t.TREAT_METHOD_NONCHEMO = 0
AND t.CS_TYPE_CODE IN (98094,
     98095)
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%示踪%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%滴眼%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%眼膏%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%眼用%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%软膏%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%乳膏%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%洗剂%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%贴剂%'
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EXEC_ITEM AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID,
    MAX(e.medicine_name) AS MEDICINE_NAME
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.exec_order_item e
ON e.hospital_soid = i.hospital_soid
AND e.cli_order_item_id = i.cli_order_item_id
INNER JOIN ods_win60.exec_plan_result pr
ON pr.hospital_soid = e.hospital_soid
AND pr.exec_order_item_id = e.exec_order_item_id
AND pr.exec_order_id = e.exec_order_id
INNER JOIN ods_win60.exec_action_record ar
ON ar.hospital_soid = pr.hospital_soid
AND ar.exec_action_record_id = pr.exec_action_record_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND COALESCE(pr.is_del,
     0) = 0
AND COALESCE(pr.lake_del_flag,
     0) = 0
AND pr.exec_revoke_id IS NULL
AND pr.exec_plan_result_status IN (399289221,
     399554507,
     399554508)
AND COALESCE(ar.is_del,
     0) = 0
AND COALESCE(ar.lake_del_flag,
     0) = 0
AND ar.operated_at IS NOT NULL
GROUP BY
m.MAHP_ID,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EXECUTED AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_ID_SRC AS MAHP_ID_SRC,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.CS_RAW AS CS_RAW,
    c.GOODS_RAW AS GOODS_RAW,
    BTRIM(COALESCE(x.MEDICINE_NAME,
     '')) AS MED_RAW,
    COALESCE(
c.GENERIC_NAME,
CASE
WHEN LENGTH(c.GEN_STEM_RAW) >= 2 
THEN c.GEN_STEM_RAW
ELSE ''
END
) AS GENERIC_STEM,
    c.CS_RAW
|| '|' || c.GOODS_RAW
|| '|' || BTRIM(COALESCE(x.MEDICINE_NAME,
     '')) AS DRUG_KEY
FROM TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ITEM_CAND c
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EXEC_ITEM x
ON x.MAHP_ID = c.MAHP_ID
AND x.CLI_ORDER_ITEM_ID = c.CLI_ORDER_ITEM_ID
WHERE
c.EXPLICIT_CHEMO_FLAG = 1
OR (
c.GENERIC_NAME IS NOT NULL
AND (
c.GENERIC_NAME NOT IN ('甲氨蝶呤',
     '环磷酰胺',
     '羟基脲')
OR c.ENC_Z511_FLAG = 1
)
)
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_DRUG AS (
SELECT
    u.MAHP_ID AS MAHP_ID,
    u.DRUG_KEY AS DRUG_KEY,
    MAX(u.CS_RAW) AS CS_RAW,
    MAX(u.GOODS_RAW) AS GOODS_RAW,
    MAX(u.MED_RAW) AS MED_RAW,
    MAX(u.GENERIC_STEM) AS GENERIC_STEM
FROM TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EXECUTED u
GROUP BY
u.MAHP_ID,
u.DRUG_KEY
),
TMP_MAHP_QCTAG_ARCHIVE_00_09_CHEMO_DOC AS (
SELECT DISTINCT
    u.MAHP_ID AS MAHP_ID,
    COALESCE(c.inp_emr_content_plain_text,
     '') AS BODY_TEXT
FROM TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EXECUTED u
INNER JOIN ods_win60.inpatient_emr_set s
ON u.MAHP_ID_SRC = s.encounter_id
AND u.HOSPITAL_SOID_SRC = s.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
AND c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND s.emr_document_concept_id IN (
399001365,
399001367,
399001369,
399001371,
399001373,
399001375,
399001377,
399001379,
399001381,
399001383,
399001385,
399001387
)
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EVAL AS (
SELECT
    u.MAHP_ID AS MAHP_ID,
    u.DRUG_KEY AS DRUG_KEY,
    MAX(
CASE
WHEN d.BODY_TEXT IS NULL 
THEN 0
WHEN u.CS_RAW <> '' 
AND STRPOS(d.BODY_TEXT,
     u.CS_RAW) > 0 
THEN 1
WHEN u.GOODS_RAW <> '' 
AND STRPOS(d.BODY_TEXT,
     u.GOODS_RAW) > 0 
THEN 1
WHEN u.MED_RAW <> '' 
AND STRPOS(d.BODY_TEXT,
     u.MED_RAW) > 0 
THEN 1
WHEN u.GENERIC_STEM <> '' 
AND STRPOS(d.BODY_TEXT,
     u.GENERIC_STEM) > 0 
THEN 1
ELSE 0
END) AS DRUG_MATCHED
FROM TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_DRUG u
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_09_CHEMO_DOC d
ON d.MAHP_ID = u.MAHP_ID
GROUP BY
u.MAHP_ID,
u.DRUG_KEY
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ENC_EV AS (
SELECT
    a.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(v.DRUG_MATCHED,
     0)) AS MATCHED_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EXECUTED a
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EVAL v
ON v.MAHP_ID = a.MAHP_ID
AND v.DRUG_KEY = a.DRUG_KEY
GROUP BY
a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN e.MATCHED_FLAG = 1 
THEN '98175'
ELSE '98176'
END AS CHEMO_COMP_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ENC_EV e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ch.CHEMO_COMP_FLAG,
     '98176') AS CHEMO_COMP_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO ch
ON b.MAHP_ID = ch.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.CHEMO_COMP_FLAG AS CHEMO_COMP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.CHEMO_COMP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033235_1 接受恶性肿瘤化学治疗的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033235_1 (接受恶性肿瘤化学治疗的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_chemo_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033235_1 (接受恶性肿瘤化学治疗的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.CHEMO_TREAT_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033235_1 (接受恶性肿瘤化学治疗的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.CHEMO_TREAT_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033235_1 (接受恶性肿瘤化学治疗的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_DIAG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    m.MAHP_ID_SRC AS MAHP_ID_SRC,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[^A-Z0-9]',
     '',
     'g') AS DX_NORM
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON m.MAHP_ID_SRC = d.encounter_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.diagnosis_status IS NULL 
OR d.diagnosis_status <> 152551)
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ENC AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    MAX(
CASE
WHEN SUBSTR(d.DX_NORM,
     1,
     4) = 'Z511' 
THEN 1
ELSE 0
END) AS ENC_Z511_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_DIAG d
GROUP BY
d.MAHP_ID,
d.MAHP_ID_SRC,
d.HOSPITAL_SOID_SRC
HAVING
SUM(
CASE
WHEN (
(
d.DX_NORM ~ '^C[0-9]{2}'
AND SUBSTR(d.DX_NORM,
     1,
     3) BETWEEN 'C00' 
AND 'C97'
)
OR d.DX_NORM ~ '^D0[0-9]'
OR SUBSTR(d.DX_NORM,
     1,
     4) = 'Z511'
) 
THEN 1
ELSE 0
END) > 0
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ONC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID,
    MAX(
CASE
WHEN oi.treatment_method_code = 138451 
THEN 1
ELSE 0
END) AS ONC_CHEMO_METHOD,
    MAX(
CASE
WHEN oi.treatment_method_code IN (138449,
     138450,
     138452) 
THEN 1
ELSE 0
END) AS ONC_NONCHEMO_METHOD
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.onc_treatment_order oo
ON oo.hospital_soid = i.hospital_soid
AND oo.cli_order_id = i.cli_order_id
INNER JOIN ods_win60.onc_treatment_order_item oi
ON oi.onc_treatment_order_id = oo.onc_treatment_order_id
AND oi.hospital_soid = oo.hospital_soid
AND oi.cs_id = i.cs_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(oo.is_del,
     0) = 0
AND COALESCE(oo.lake_del_flag,
     0) = 0
AND (oo.cli_order_status IS NULL 
OR oo.cli_order_status NOT IN (98440,
     399679731))
AND COALESCE(oi.is_del,
     0) = 0
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ITEM_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID,
    MAX(e.ENC_Z511_FLAG) AS ENC_Z511_FLAG,
    MAX(i.cs_name) AS CS_NAME,
    MAX(i.goods_name) AS GOODS_NAME,
    MAX(i.cs_type_code) AS CS_TYPE_CODE,
    MAX(
CASE
WHEN i.treatment_method_code = 138451
OR oni.ONC_CHEMO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_CHEMO,
    MAX(
CASE
WHEN i.treatment_method_code IN (138449,
     138450,
     138452)
OR oni.ONC_NONCHEMO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_NONCHEMO,
    MAX(
CASE
WHEN o.cli_order_status IS NULL
OR o.cli_order_status NOT IN (98440,
     399679731)
THEN 1
ELSE 0
END) AS ORDER_STATUS_OK
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ENC e
ON e.MAHP_ID = m.MAHP_ID
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ONC oni
ON oni.MAHP_ID = m.MAHP_ID
AND oni.CLI_ORDER_ITEM_ID = i.cli_order_item_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ITEM_CAND AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    t.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
    t.ENC_Z511_FLAG AS ENC_Z511_FLAG,
    CASE
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%顺铂%' 
THEN '顺铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%卡铂%' 
THEN '卡铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%奥沙利铂%' 
THEN '奥沙利铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%洛铂%' 
THEN '洛铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%奈达铂%' 
THEN '奈达铂'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%紫杉醇%' 
THEN '紫杉醇'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%多西他赛%' 
THEN '多西他赛'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%卡巴他赛%' 
THEN '卡巴他赛'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%培美曲塞%' 
THEN '培美曲塞'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%吉西他滨%' 
THEN '吉西他滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%卡培他滨%' 
THEN '卡培他滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%氟尿嘧啶%' 
THEN '氟尿嘧啶'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替吉奥%' 
THEN '替吉奥'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替加氟%' 
THEN '替加氟'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%阿糖胞苷%' 
THEN '阿糖胞苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%雷替曲塞%' 
THEN '雷替曲塞'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%氟达拉滨%' 
THEN '氟达拉滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%克拉屈滨%' 
THEN '克拉屈滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%地西他滨%' 
THEN '地西他滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%阿扎胞苷%' 
THEN '阿扎胞苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%依托泊苷%' 
THEN '依托泊苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%伊立替康%' 
THEN '伊立替康'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%拓扑替康%' 
THEN '拓扑替康'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替尼泊苷%' 
THEN '替尼泊苷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%表柔比星%' 
THEN '表柔比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%多柔比星%' 
THEN '多柔比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%吡柔比星%' 
THEN '吡柔比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%柔红霉素%' 
THEN '柔红霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%伊达比星%' 
THEN '伊达比星'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%米托蒽醌%' 
THEN '米托蒽醌'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%博来霉素%' 
THEN '博来霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%平阳霉素%' 
THEN '平阳霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%丝裂霉素%' 
THEN '丝裂霉素'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%放线菌素D%' 
THEN '放线菌素D'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春新碱%' 
THEN '长春新碱'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春瑞滨%' 
THEN '长春瑞滨'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春地辛%' 
THEN '长春地辛'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%长春花碱%' 
THEN '长春花碱'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%高三尖杉酯碱%' 
THEN '高三尖杉酯碱'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%异环磷酰胺%' 
THEN '异环磷酰胺'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%替莫唑胺%' 
THEN '替莫唑胺'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%达卡巴嗪%' 
THEN '达卡巴嗪'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%苯达莫司汀%' 
THEN '苯达莫司汀'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%苯丁酸氮芥%' 
THEN '苯丁酸氮芥'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%美法仑%' 
THEN '美法仑'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%白消安%' 
THEN '白消安'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%洛莫司汀%' 
THEN '洛莫司汀'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%司莫司汀%' 
THEN '司莫司汀'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%硼替佐米%' 
THEN '硼替佐米'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%门冬酰胺酶%' 
THEN '门冬酰胺酶'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%三氧化二砷%' 
THEN '三氧化二砷'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%艾立布林%' 
THEN '艾立布林'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%甲氨蝶呤%' 
THEN '甲氨蝶呤'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%环磷酰胺%' 
THEN '环磷酰胺'
WHEN COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') LIKE '%羟基脲%' 
THEN '羟基脲'
ELSE NULL
END AS GENERIC_NAME,
    t.TREAT_METHOD_CHEMO AS EXPLICIT_CHEMO_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ITEM_RAW t
WHERE
t.ORDER_STATUS_OK = 1
AND t.TREAT_METHOD_NONCHEMO = 0
AND t.CS_TYPE_CODE IN (98094,
     98095)
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%示踪%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%滴眼%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%眼膏%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%眼用%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%软膏%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%乳膏%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%洗剂%'
AND COALESCE(t.CS_NAME,
     t.GOODS_NAME,
     '') NOT LIKE '%贴剂%'
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EXEC_ITEM AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.exec_order_item e
ON e.hospital_soid = i.hospital_soid
AND e.cli_order_item_id = i.cli_order_item_id
INNER JOIN ods_win60.exec_plan_result pr
ON pr.hospital_soid = e.hospital_soid
AND pr.exec_order_item_id = e.exec_order_item_id
AND pr.exec_order_id = e.exec_order_id
INNER JOIN ods_win60.exec_action_record ar
ON ar.hospital_soid = pr.hospital_soid
AND ar.exec_action_record_id = pr.exec_action_record_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND COALESCE(pr.is_del,
     0) = 0
AND COALESCE(pr.lake_del_flag,
     0) = 0
AND pr.exec_revoke_id IS NULL
AND pr.exec_plan_result_status IN (399289221,
     399554507,
     399554508)
AND COALESCE(ar.is_del,
     0) = 0
AND COALESCE(ar.lake_del_flag,
     0) = 0
AND ar.operated_at IS NOT NULL
GROUP BY
m.MAHP_ID,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EXECUTED AS (
SELECT
    c.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ITEM_CAND c
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EXEC_ITEM x
ON x.MAHP_ID = c.MAHP_ID
AND x.CLI_ORDER_ITEM_ID = c.CLI_ORDER_ITEM_ID
WHERE
c.EXPLICIT_CHEMO_FLAG = 1
OR (
c.GENERIC_NAME IS NOT NULL
AND (
c.GENERIC_NAME NOT IN ('甲氨蝶呤',
     '环磷酰胺',
     '羟基脲')
OR c.ENC_Z511_FLAG = 1
)
)
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ENC_EV AS (
SELECT
    a.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_EXECUTED a
GROUP BY
a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN e.MAHP_ID IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS CHEMO_TREAT_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO_ENC_EV e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ch.CHEMO_TREAT_FLAG,
     '98176') AS CHEMO_TREAT_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_09_CHEMO ch
ON b.MAHP_ID = ch.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.CHEMO_TREAT_FLAG AS CHEMO_TREAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.CHEMO_TREAT_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033236_1 恶性肿瘤放射治疗记录符合的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033236_1 (恶性肿瘤放射治疗记录符合的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_radio_comp_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033236_1 (恶性肿瘤放射治疗记录符合的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.RADIO_COMP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033236_1 (恶性肿瘤放射治疗记录符合的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.RADIO_COMP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033236_1 (恶性肿瘤放射治疗记录符合的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ONC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID,
    MAX(
CASE
WHEN oi.treatment_method_code = 138450 
THEN 1
ELSE 0
END) AS ONC_RADIO_METHOD,
    MAX(
CASE
WHEN oi.treatment_method_code IN (138449,
     138451,
     138452) 
THEN 1
ELSE 0
END) AS ONC_NONRADIO_METHOD
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.onc_treatment_order oo
ON oo.hospital_soid = i.hospital_soid
AND oo.cli_order_id = i.cli_order_id
INNER JOIN ods_win60.onc_treatment_order_item oi
ON oi.onc_treatment_order_id = oo.onc_treatment_order_id
AND oi.hospital_soid = oo.hospital_soid
AND oi.cs_id = i.cs_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(oo.is_del,
     0) = 0
AND COALESCE(oo.lake_del_flag,
     0) = 0
AND (oo.cli_order_status IS NULL 
OR oo.cli_order_status NOT IN (98440,
     399679731))
AND COALESCE(oi.is_del,
     0) = 0
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_DIAG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    m.MAHP_ID_SRC AS MAHP_ID_SRC,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[^A-Z0-9]',
     '',
     'g') AS DX_NORM
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON m.MAHP_ID_SRC = d.encounter_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.diagnosis_status IS NULL 
OR d.diagnosis_status <> 152551)
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ENC AS (
SELECT
    d.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_DIAG d
GROUP BY
d.MAHP_ID,
d.MAHP_ID_SRC,
d.HOSPITAL_SOID_SRC
HAVING
SUM(
CASE
WHEN (
(
d.DX_NORM ~ '^C[0-9]{2}'
AND SUBSTR(d.DX_NORM,
     1,
     3) BETWEEN 'C00' 
AND 'C97'
)
OR d.DX_NORM ~ '^D0[0-9]'
OR SUBSTR(d.DX_NORM,
     1,
     4) = 'Z510'
) 
THEN 1
ELSE 0
END) > 0
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    m.MAHP_ID_SRC AS MAHP_ID_SRC,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID,
    MAX(i.cs_name) AS CS_NAME,
    MAX(i.cs_type_code) AS CS_TYPE_CODE,
    MAX(
CASE
WHEN i.treatment_method_code = 138450
OR oni.ONC_RADIO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_RADIO,
    MAX(
CASE
WHEN i.treatment_method_code IN (138449,
     138451,
     138452)
OR oni.ONC_NONRADIO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_NONRADIO,
    MAX(
CASE
WHEN o.cli_order_status IS NULL
OR o.cli_order_status NOT IN (98440,
     399679731)
THEN 1
ELSE 0
END) AS ORDER_STATUS_OK
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ENC e
ON e.MAHP_ID = m.MAHP_ID
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ONC oni
ON oni.MAHP_ID = m.MAHP_ID
AND oni.CLI_ORDER_ITEM_ID = i.cli_order_item_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_CAND AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    t.MAHP_ID_SRC AS MAHP_ID_SRC,
    t.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    t.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
    t.CS_NAME AS CS_NAME,
    BTRIM(COALESCE(t.CS_NAME,
     '')) AS CS_RAW,
    t.TREAT_METHOD_NONRADIO AS NON_RADIO_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_RAW t
WHERE
t.ORDER_STATUS_OK = 1
AND COALESCE(t.CS_NAME,
     '') !~ '(定位|模拟|计划|验证|监控|监测|复位|体膜|面罩|模具|铅模|勾画|剂量计算|透视|造影|对比剂|碘海醇|注射液|放疗后|修复|填充术|冠脉内|血管内|会诊|护理|宣教)'
AND (
t.TREAT_METHOD_RADIO = 1
OR (
t.CS_TYPE_CODE NOT IN (98094,
     98095,
     98133)
AND UPPER(COALESCE(t.CS_NAME,
     '')) ~ '(放疗|放射治疗|立体定向放射|直线加速器|后装|近距离治疗|放射性粒子植入|组织间粒子植入|伽马刀|伽玛刀|γ刀|射波刀|托姆刀|X-?刀|钴-?60|放免治疗|质子远距离|重离子|电子线照射|IMRT|VMAT|IGRT|SBRT|3D-?CRT|TOMO)'
)
)
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_EXEC_ITEM AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID,
    MAX(e.cs_name) AS EXEC_CS_NAME
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.exec_order_item e
ON e.hospital_soid = i.hospital_soid
AND e.cli_order_item_id = i.cli_order_item_id
INNER JOIN ods_win60.exec_plan_result pr
ON pr.hospital_soid = e.hospital_soid
AND pr.exec_order_item_id = e.exec_order_item_id
AND pr.exec_order_id = e.exec_order_id
INNER JOIN ods_win60.exec_action_record ar
ON ar.hospital_soid = pr.hospital_soid
AND ar.exec_action_record_id = pr.exec_action_record_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND COALESCE(pr.is_del,
     0) = 0
AND COALESCE(pr.lake_del_flag,
     0) = 0
AND pr.exec_revoke_id IS NULL
AND pr.exec_plan_result_status IN (399289221,
     399554507,
     399554508)
AND COALESCE(ar.is_del,
     0) = 0
AND COALESCE(ar.lake_del_flag,
     0) = 0
AND ar.operated_at IS NOT NULL
GROUP BY
m.MAHP_ID,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_EXEC AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_ID_SRC AS MAHP_ID_SRC,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.CS_RAW AS CS_RAW,
    BTRIM(COALESCE(x.EXEC_CS_NAME,
     '')) AS EXEC_RAW,
    CASE
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%VMAT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%容积%' 
THEN 'VMAT'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%IGRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%影像引导%' 
THEN 'IGRT'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%IMRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%调强%' 
THEN 'IMRT'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%3D-CRT%' 
OR UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%3DCRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%三维适形%' 
THEN '3D-CRT'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%SBRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%立体定向%' 
THEN 'SBRT'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%TOMO%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%螺旋断层%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%托姆刀%' 
THEN 'TOMO'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%伽马刀%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%伽玛刀%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%γ刀%' 
THEN '伽马刀'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%射波刀%' 
THEN '射波刀'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%X刀%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%X-刀%' 
THEN 'X刀'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%直线加速器%' 
THEN '直线加速器'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%后装%' 
THEN '后装'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%粒子%' 
THEN '粒子植入'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%近距离%' 
THEN '近距离'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%质子%' 
THEN '质子'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%重离子%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%碳离子%' 
THEN '重离子'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%钴-60%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%钴60%' 
THEN '钴-60'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%表浅%' 
THEN '表浅放'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%深部%' 
THEN '深部放'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%腔内%' 
THEN '腔内放'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%电子%' 
THEN '电子线'
ELSE ''
END AS TECH_TERM1,
    CASE
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%VMAT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%容积%' 
THEN '容积'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%IGRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%影像引导%' 
THEN '影像引导'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%IMRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%调强%' 
THEN '调强'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%3D-CRT%' 
OR UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%3DCRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%三维适形%' 
THEN '适形'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%SBRT%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%立体定向%' 
THEN '立体定向'
WHEN UPPER(COALESCE(c.CS_NAME,
     '')) LIKE '%TOMO%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%螺旋断层%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%托姆刀%' 
THEN '螺旋断层'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%伽马刀%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%伽玛刀%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%γ刀%' 
THEN '伽玛刀'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%粒子%' 
THEN '粒子'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%重离子%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%碳离子%' 
THEN '碳离子'
WHEN COALESCE(c.CS_NAME,
     '') LIKE '%钴-60%' 
OR COALESCE(c.CS_NAME,
     '') LIKE '%钴60%' 
THEN '钴60'
ELSE ''
END AS TECH_TERM2,
    c.CS_RAW
|| '|' || BTRIM(COALESCE(x.EXEC_CS_NAME,
     '')) AS ITEM_KEY
FROM TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_CAND c
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_EXEC_ITEM x
ON x.MAHP_ID = c.MAHP_ID
AND x.CLI_ORDER_ITEM_ID = c.CLI_ORDER_ITEM_ID
WHERE
c.NON_RADIO_FLAG = 0
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_DRUG AS (
SELECT
    u.MAHP_ID AS MAHP_ID,
    u.ITEM_KEY AS ITEM_KEY,
    MAX(u.CS_RAW) AS CS_RAW,
    MAX(u.EXEC_RAW) AS EXEC_RAW,
    MAX(u.TECH_TERM1) AS TECH_TERM1,
    MAX(u.TECH_TERM2) AS TECH_TERM2
FROM TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_EXEC u
GROUP BY
u.MAHP_ID,
u.ITEM_KEY
),
TMP_MAHP_QCTAG_ARCHIVE_00_10_RADIO_DOC AS (
SELECT DISTINCT
    u.MAHP_ID AS MAHP_ID,
    COALESCE(c.inp_emr_content_plain_text,
     '') AS BODY_TEXT
FROM TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_EXEC u
INNER JOIN ods_win60.inpatient_emr_set s
ON u.MAHP_ID_SRC = s.encounter_id
AND u.HOSPITAL_SOID_SRC = s.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
AND c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND s.emr_document_concept_id IN (
399001365,
399001367,
399001369,
399001371,
399001373,
399001375,
399001377,
399001379,
399001381,
399001383,
399001385,
399001387
)
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_EVAL AS (
SELECT
    u.MAHP_ID AS MAHP_ID,
    u.ITEM_KEY AS ITEM_KEY,
    MAX(
CASE
WHEN d.BODY_TEXT IS NULL 
THEN 0
WHEN u.CS_RAW <> '' 
AND STRPOS(d.BODY_TEXT,
     u.CS_RAW) > 0 
THEN 1
WHEN u.EXEC_RAW <> '' 
AND STRPOS(d.BODY_TEXT,
     u.EXEC_RAW) > 0 
THEN 1
WHEN u.TECH_TERM1 <> '' 
AND STRPOS(d.BODY_TEXT,
     u.TECH_TERM1) > 0 
THEN 1
WHEN u.TECH_TERM2 <> '' 
AND STRPOS(d.BODY_TEXT,
     u.TECH_TERM2) > 0 
THEN 1
ELSE 0
END) AS ITEM_MATCHED
FROM TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_DRUG u
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_10_RADIO_DOC d
ON d.MAHP_ID = u.MAHP_ID
GROUP BY
u.MAHP_ID,
u.ITEM_KEY
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ENC_EV AS (
SELECT
    a.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(v.ITEM_MATCHED,
     0)) AS MATCHED_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_EXEC a
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_EVAL v
ON v.MAHP_ID = a.MAHP_ID
AND v.ITEM_KEY = a.ITEM_KEY
GROUP BY
a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN e.MATCHED_FLAG = 1 
THEN '98175'
ELSE '98176'
END AS RADIO_COMP_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ENC_EV e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ra.RADIO_COMP_FLAG,
     '98176') AS RADIO_COMP_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_10_RADIO ra
ON b.MAHP_ID = ra.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RADIO_COMP_FLAG AS RADIO_COMP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RADIO_COMP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033237_1 接受恶性肿瘤放射治疗的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033237_1 (接受恶性肿瘤放射治疗的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_radio_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033237_1 (接受恶性肿瘤放射治疗的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.RADIO_TREAT_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033237_1 (接受恶性肿瘤放射治疗的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.RADIO_TREAT_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033237_1 (接受恶性肿瘤放射治疗的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ONC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID,
    MAX(
CASE
WHEN oi.treatment_method_code = 138450 
THEN 1
ELSE 0
END) AS ONC_RADIO_METHOD,
    MAX(
CASE
WHEN oi.treatment_method_code IN (138449,
     138451,
     138452) 
THEN 1
ELSE 0
END) AS ONC_NONRADIO_METHOD
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.onc_treatment_order oo
ON oo.hospital_soid = i.hospital_soid
AND oo.cli_order_id = i.cli_order_id
INNER JOIN ods_win60.onc_treatment_order_item oi
ON oi.onc_treatment_order_id = oo.onc_treatment_order_id
AND oi.hospital_soid = oo.hospital_soid
AND oi.cs_id = i.cs_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(oo.is_del,
     0) = 0
AND COALESCE(oo.lake_del_flag,
     0) = 0
AND (oo.cli_order_status IS NULL 
OR oo.cli_order_status NOT IN (98440,
     399679731))
AND COALESCE(oi.is_del,
     0) = 0
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_DIAG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    m.MAHP_ID_SRC AS MAHP_ID_SRC,
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[^A-Z0-9]',
     '',
     'g') AS DX_NORM
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON m.MAHP_ID_SRC = d.encounter_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.diagnosis_status IS NULL 
OR d.diagnosis_status <> 152551)
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ENC AS (
SELECT
    d.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_DIAG d
GROUP BY
d.MAHP_ID,
d.MAHP_ID_SRC,
d.HOSPITAL_SOID_SRC
HAVING
SUM(
CASE
WHEN (
(
d.DX_NORM ~ '^C[0-9]{2}'
AND SUBSTR(d.DX_NORM,
     1,
     3) BETWEEN 'C00' 
AND 'C97'
)
OR d.DX_NORM ~ '^D0[0-9]'
OR SUBSTR(d.DX_NORM,
     1,
     4) = 'Z510'
) 
THEN 1
ELSE 0
END) > 0
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID,
    MAX(i.cs_name) AS CS_NAME,
    MAX(i.cs_type_code) AS CS_TYPE_CODE,
    MAX(
CASE
WHEN i.treatment_method_code = 138450
OR oni.ONC_RADIO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_RADIO,
    MAX(
CASE
WHEN i.treatment_method_code IN (138449,
     138451,
     138452)
OR oni.ONC_NONRADIO_METHOD = 1
THEN 1
ELSE 0
END) AS TREAT_METHOD_NONRADIO,
    MAX(
CASE
WHEN o.cli_order_status IS NULL
OR o.cli_order_status NOT IN (98440,
     399679731)
THEN 1
ELSE 0
END) AS ORDER_STATUS_OK
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ENC e
ON e.MAHP_ID = m.MAHP_ID
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
AND o.cli_order_id = i.cli_order_id
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ONC oni
ON oni.MAHP_ID = m.MAHP_ID
AND oni.CLI_ORDER_ITEM_ID = i.cli_order_item_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
GROUP BY
m.MAHP_ID,
m.MAHP_ID_SRC,
m.HOSPITAL_SOID_SRC,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_CAND AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    t.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
    t.TREAT_METHOD_NONRADIO AS NON_RADIO_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_RAW t
WHERE
t.ORDER_STATUS_OK = 1
AND COALESCE(t.CS_NAME,
     '') !~ '(定位|模拟|计划|验证|监控|监测|复位|体膜|面罩|模具|铅模|勾画|剂量计算|透视|造影|对比剂|碘海醇|注射液|放疗后|修复|填充术|冠脉内|血管内|会诊|护理|宣教)'
AND (
t.TREAT_METHOD_RADIO = 1
OR (
t.CS_TYPE_CODE NOT IN (98094,
     98095,
     98133)
AND UPPER(COALESCE(t.CS_NAME,
     '')) ~ '(放疗|放射治疗|立体定向放射|直线加速器|后装|近距离治疗|放射性粒子植入|组织间粒子植入|伽马刀|伽玛刀|γ刀|射波刀|托姆刀|X-?刀|钴-?60|放免治疗|质子远距离|重离子|电子线照射|IMRT|VMAT|IGRT|SBRT|3D-?CRT|TOMO)'
)
)
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_EXEC_ITEM AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_cli_order_item i
ON m.MAHP_ID_SRC = i.encounter_id
AND m.HOSPITAL_SOID_SRC = i.hospital_soid
INNER JOIN ods_win60.exec_order_item e
ON e.hospital_soid = i.hospital_soid
AND e.cli_order_item_id = i.cli_order_item_id
INNER JOIN ods_win60.exec_plan_result pr
ON pr.hospital_soid = e.hospital_soid
AND pr.exec_order_item_id = e.exec_order_item_id
AND pr.exec_order_id = e.exec_order_id
INNER JOIN ods_win60.exec_action_record ar
ON ar.hospital_soid = pr.hospital_soid
AND ar.exec_action_record_id = pr.exec_action_record_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND COALESCE(pr.is_del,
     0) = 0
AND COALESCE(pr.lake_del_flag,
     0) = 0
AND pr.exec_revoke_id IS NULL
AND pr.exec_plan_result_status IN (399289221,
     399554507,
     399554508)
AND COALESCE(ar.is_del,
     0) = 0
AND COALESCE(ar.lake_del_flag,
     0) = 0
AND ar.operated_at IS NOT NULL
GROUP BY
m.MAHP_ID,
i.cli_order_item_id
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_EXEC AS (
SELECT
    c.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_CAND c
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_EXEC_ITEM x
ON x.MAHP_ID = c.MAHP_ID
AND x.CLI_ORDER_ITEM_ID = c.CLI_ORDER_ITEM_ID
WHERE
c.NON_RADIO_FLAG = 0
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ENC_EV AS (
SELECT
    a.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ITEM_EXEC a
GROUP BY
a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_10_RADIO AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN e.MAHP_ID IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS RADIO_TREAT_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_10_RADIO_ENC_EV e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ra.RADIO_TREAT_FLAG,
     '98176') AS RADIO_TREAT_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_10_RADIO ra
ON b.MAHP_ID = ra.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RADIO_TREAT_FLAG AS RADIO_TREAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RADIO_TREAT_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033238_1 手术相关记录完整的手术患者归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033238_1 (手术相关记录完整的手术患者归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_surg_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033238_1 (手术相关记录完整的手术患者归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033238_1 (手术相关记录完整的手术患者归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.SURG_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033238_1 (手术相关记录完整的手术患者归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_SURG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM cs
ON m.MAHP_ID = cs.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM isu
ON m.MAHP_ID = isu.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(s.SURG_FLAG,
     '98176') AS SURG_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_SURG s
ON b.MAHP_ID = s.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.SURG_FLAG AS SURG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.SURG_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033223_1 手术患者归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_surg_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.SURG_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_SURG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM cs
ON m.MAHP_ID = cs.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM isu
ON m.MAHP_ID = isu.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(s.SURG_FLAG,
     '98176') AS SURG_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_SURG s
ON b.MAHP_ID = s.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.SURG_FLAG AS SURG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.SURG_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033241_1 临床用血相关记录符合的归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033241_1 (临床用血相关记录符合的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_blood_comp_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033241_1 (临床用血相关记录符合的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.BLOOD_COMP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033241_1 (临床用血相关记录符合的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.BLOOD_COMP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033241_1 (临床用血相关记录符合的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_12_NIS AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    n.hospital_soid AS HOSPITAL_SOID,
    n.encounter_id AS ENCOUNTER_ID,
    n.transfused_at AS TRANSFUSED_AT,
    n.ended_at AS ENDED_AT,
    CASE
WHEN n.transfused_at IS NOT NULL
AND n.mobile_blood_exe_status IN (399572811,
     399572812,
     399572813,
     399625615,
     399826636)
THEN 1
ELSE 0
END AS VALID_EXE,
    CASE
WHEN COALESCE(n.component_name,
     '') LIKE '%自体%'
OR COALESCE(n.component_name,
     '') LIKE '%富血小板血浆%'
THEN 1
ELSE 0
END AS AUTO_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.nis_mobile_blood_exe n
ON m.MAHP_ID_SRC = n.encounter_id
AND m.HOSPITAL_SOID_SRC = n.hospital_soid
WHERE
n.is_del = 0
AND COALESCE(n.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_12_NIS_AGG AS (
SELECT
    n.MAHP_ID AS MAHP_ID,
    n.HOSPITAL_SOID AS HOSPITAL_SOID,
    n.ENCOUNTER_ID AS ENCOUNTER_ID,
    MIN(n.TRANSFUSED_AT) AS FIRST_START,
    MAX(COALESCE(n.ENDED_AT,
     n.TRANSFUSED_AT)) AS LAST_END
FROM TMP_MAHP_QCTAG_ARCHIVE_12_NIS n
WHERE
n.VALID_EXE = 1
AND n.AUTO_FLAG = 0
GROUP BY
n.MAHP_ID,
n.HOSPITAL_SOID,
n.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_12_BILL_ATTR AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    b.hospital_soid AS HOSPITAL_SOID,
    b.encounter_id AS ENCOUNTER_ID,
    b.billed_at AS BILLED_AT,
    b.calculate_direction_code AS CALCULATE_DIRECTION_CODE,
    COALESCE(b.refundable_retail_qty,
     b.retail_qty) AS NET_QTY,
    COALESCE(NULLIF(TRIM(b.billing_resource_name),
     ''),
     '空收费名') AS BILL_NAME,
    CASE
WHEN COALESCE(ci.charging_item_name,
     '') ~ '(自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆)' 
THEN 0
WHEN cc.charging_item_category_name LIKE '%血%' 
THEN 1
WHEN COALESCE(ci.charging_item_name,
     '') ~ '(红细胞|冰冻血浆|新鲜.*血浆|灭活.*血浆|普通.*血浆|血小板|冷沉淀|全血)'
AND NOT (COALESCE(ci.charging_item_name,
     '') ~ '(富血小板血浆|PRP|自体|配血|血型|抗体|交叉|备血|输血器|输血前|查血|血常规|凝血|置换|滤过|白蛋白|球蛋白|计数|位相|网织|流变|形态|制备|套装|治疗术|回输|生成素|注射液|测定|检测|检查|检验)')
AND NOT (
COALESCE(cc.charging_item_category_name,
     '') NOT LIKE '%血%'
AND COALESCE(cc.charging_item_category_name,
     '') ~ '(化验|检验|检查|病理|卫材|材料|诊疗|治疗|西药|中药|成药|草药|护理|手术|麻醉)'
)
THEN 1
ELSE 0
END AS IS_ALLO_BLOOD,
    CASE
WHEN COALESCE(ci.charging_item_name,
     '') ~ '(自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆)' 
THEN 1
ELSE 0
END AS IS_AUTO_BLOOD
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_bill_detail b
ON m.MAHP_ID_SRC = b.encounter_id
AND m.HOSPITAL_SOID_SRC = b.hospital_soid
LEFT JOIN ods_win60.charging_item ci
ON ci.charging_item_id = b.billing_resource_id
AND ci.is_del = 0
AND ci.lake_del_flag = 0
LEFT JOIN ods_win60.charging_item_category cc
ON cc.charging_item_category_id = b.charging_item_category_id
AND cc.is_del = 0
AND cc.lake_del_flag = 0
WHERE
b.is_del = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_12_BILL_CLEAN AS (
SELECT
    s.MAHP_ID AS MAHP_ID,
    s.HOSPITAL_SOID AS HOSPITAL_SOID,
    s.ENCOUNTER_ID AS ENCOUNTER_ID,
    s.BILLED_AT AS BILLED_AT,
    CASE
WHEN s.IS_AUTO_BLOOD = 1
OR s.BILL_NAME ~ '(自体|富血小板血浆|PRP)'
THEN 1
ELSE 0
END AS AUTO_FLAG,
    CASE
WHEN s.IS_ALLO_BLOOD = 1
AND NOT (s.BILL_NAME ~ '(自体|富血小板血浆|PRP|配血|血型|抗体|交叉|备血|输血器|输血前|置换|滤过|白蛋白|球蛋白|制备|套装|治疗术|护理|输注|穿刺|计数|位相|网织)')
THEN 1
ELSE 0
END AS ALLO_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_12_BILL_ATTR s
WHERE
s.CALCULATE_DIRECTION_CODE = 399290432
AND s.NET_QTY > 0
AND (s.IS_AUTO_BLOOD = 1 
OR s.IS_ALLO_BLOOD = 1)
),
TMP_MAHP_QCTAG_ARCHIVE_12_BILL_AGG AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.HOSPITAL_SOID AS HOSPITAL_SOID,
    c.ENCOUNTER_ID AS ENCOUNTER_ID,
    MIN(c.BILLED_AT) AS FIRST_BILL,
    MAX(c.BILLED_AT) AS LAST_BILL
FROM TMP_MAHP_QCTAG_ARCHIVE_12_BILL_CLEAN c
WHERE
c.ALLO_FLAG = 1
GROUP BY
c.MAHP_ID,
c.HOSPITAL_SOID,
c.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_12_AUTO_ENC AS (
SELECT DISTINCT
c.MAHP_ID,
c.HOSPITAL_SOID,
c.ENCOUNTER_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_12_BILL_CLEAN c
WHERE
c.AUTO_FLAG = 1
UNION
SELECT DISTINCT
n.MAHP_ID,
n.HOSPITAL_SOID,
n.ENCOUNTER_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_12_NIS n
WHERE
n.AUTO_FLAG = 1
),
TMP_MAHP_QCTAG_ARCHIVE_12_DENOM AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN bb.HOSPITAL_SOID IS NOT NULL 
THEN bb.HOSPITAL_SOID
WHEN nb.HOSPITAL_SOID IS NOT NULL 
THEN nb.HOSPITAL_SOID
ELSE m.HOSPITAL_SOID_SRC
END AS HOSPITAL_SOID,
    COALESCE(bb.ENCOUNTER_ID,
     nb.ENCOUNTER_ID,
     m.MAHP_ID_SRC) AS ENCOUNTER_ID,
    COALESCE(nb.FIRST_START,
     bb.FIRST_BILL) AS FIRST_BLOOD_AT,
    COALESCE(nb.LAST_END,
     bb.LAST_BILL) AS LAST_BLOOD_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_BILL_AGG bb
ON bb.MAHP_ID = m.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_NIS_AGG nb
ON nb.MAHP_ID = m.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_AUTO_ENC a
ON a.MAHP_ID = m.MAHP_ID
WHERE
(bb.MAHP_ID IS NOT NULL 
OR nb.MAHP_ID IS NOT NULL)
AND a.MAHP_ID IS NULL
),
TMP_MAHP_QCTAG_ARCHIVE_12_ORDER AS (
SELECT DISTINCT
    t.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_12_DENOM t
ON m.MAHP_ID = t.MAHP_ID
INNER JOIN ods_win60.inp_cli_order_item i
ON t.ENCOUNTER_ID = i.encounter_id
AND t.HOSPITAL_SOID = i.hospital_soid
INNER JOIN ods_win60.clinical_service d
ON d.cs_id = i.cs_id
INNER JOIN ods_win60.inp_cli_order o
ON o.cli_order_id = i.cli_order_id
AND o.encounter_id = i.encounter_id
AND o.hospital_soid = i.hospital_soid
WHERE
i.is_del = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND d.is_del = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND o.is_del = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (d.cs_type_code IS NULL 
OR d.cs_type_code NOT IN (98071,
     98095,
     98096,
     98133))
AND (
d.cs_type_code = 399394359
OR (
COALESCE(d.cs_name,
     '') ~ '(输血嘱托|静脉输血|临床用血|输注红细胞|输注血浆|输注血小板|输注冷沉淀|输注全血|悬浮红细胞|去白红细胞|冰冻血浆|单采血小板|冷沉淀|输血)'
AND NOT (COALESCE(d.cs_name,
     '') ~ '(配血|血型|抗体|交叉|备血|输血器|输血前|自体|富血小板血浆|血浆置换|血浆滤过|分离器|计数|检测|绝对数|生成素|注射液|透析|血滤)')
)
)
AND (o.cli_order_status IS NULL 
OR o.cli_order_status NOT IN (98440,
     399679731))
),
TMP_MAHP_QCTAG_ARCHIVE_12_DOC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    t.HOSPITAL_SOID AS HOSPITAL_SOID,
    t.ENCOUNTER_ID AS ENCOUNTER_ID,
    COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS SUBMIT_AT,
    CASE
WHEN s.emr_document_concept_id = 399001320
OR md.emr_mrt_monitor_no = 'SXTYS05'
OR (
COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%输血%'
AND COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%同意%'
)
THEN 1
ELSE 0
END AS HAS_CONS,
    CASE
WHEN s.emr_document_concept_id = 399001290
OR md.emr_mrt_monitor_no IN ('SXBC001',
     'SXHBC02')
OR (
COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%输血%'
AND COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%病程%'
)
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%输血疗效%'
THEN 1
ELSE 0
END AS HAS_REC
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_12_DENOM t
ON m.MAHP_ID = t.MAHP_ID
INNER JOIN ods_win60.inpatient_emr_set s
ON t.ENCOUNTER_ID = s.encounter_id
AND t.HOSPITAL_SOID = s.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content c
ON c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
AND c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
LEFT JOIN ods_win60.emr_template_monitoring md
ON md.emr_mrt_monitor_id = s.inp_mrt_monitor_id
AND md.is_del = 0
AND md.lake_del_flag = 0
WHERE
s.is_del = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND c.is_del = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND c.inp_emr_content_plain_text IS NOT NULL
AND LENGTH(c.inp_emr_content_plain_text) > 0
),
TMP_MAHP_QCTAG_ARCHIVE_12_DOC_AGG AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    MAX(d.HAS_CONS) AS HAS_CONS,
    MAX(d.HAS_REC) AS HAS_REC,
    MIN(
CASE
WHEN d.HAS_CONS = 1 
THEN d.SUBMIT_AT
END
) AS FIRST_CONS_AT,
    MAX(
CASE
WHEN d.HAS_REC = 1 
THEN d.SUBMIT_AT
END
) AS LAST_REC_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_12_DOC d
GROUP BY
d.MAHP_ID,
d.HOSPITAL_SOID,
d.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_12_EVAL AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.MAHP_ID IS NOT NULL
AND COALESCE(d.HAS_CONS,
     0) = 1
AND COALESCE(d.HAS_REC,
     0) = 1
AND DATE_TRUNC('day',
     d.FIRST_CONS_AT) <= DATE_TRUNC('day',
     t.FIRST_BLOOD_AT)
AND DATE_TRUNC('day',
     d.LAST_REC_AT) >= DATE_TRUNC('day',
     t.LAST_BLOOD_AT)
THEN 1
ELSE 0
END AS ENC_COMPLETE
FROM TMP_MAHP_QCTAG_ARCHIVE_12_DENOM t
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_ORDER o
ON o.MAHP_ID = t.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_DOC_AGG d
ON d.MAHP_ID = t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_12_BLOOD AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(e.ENC_COMPLETE,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS BLOOD_COMP_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_EVAL e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(bl.BLOOD_COMP_FLAG,
     '98176') AS BLOOD_COMP_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_BLOOD bl
ON b.MAHP_ID = bl.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.BLOOD_COMP_FLAG AS BLOOD_COMP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.BLOOD_COMP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033242_1 存在临床用血的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033242_1 (存在临床用血的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_blood_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033242_1 (存在临床用血的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.BLOOD_EXISTS_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033242_1 (存在临床用血的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.BLOOD_USE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033242_1 (存在临床用血的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_12_BILL_ATTR AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    b.hospital_soid AS HOSPITAL_SOID,
    b.encounter_id AS ENCOUNTER_ID,
    b.calculate_direction_code AS CALCULATE_DIRECTION_CODE,
    COALESCE(b.refundable_retail_qty,
     b.retail_qty) AS NET_QTY,
    COALESCE(NULLIF(TRIM(b.billing_resource_name),
     ''),
     '空收费名') AS BILL_NAME,
    CASE
WHEN COALESCE(ci.charging_item_name,
     '') ~ '(自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆)' 
THEN 0
WHEN cc.charging_item_category_name LIKE '%血%' 
THEN 1
WHEN COALESCE(ci.charging_item_name,
     '') ~ '(红细胞|冰冻血浆|新鲜.*血浆|灭活.*血浆|普通.*血浆|血小板|冷沉淀|全血)'
AND NOT (COALESCE(ci.charging_item_name,
     '') ~ '(富血小板血浆|PRP|自体|配血|血型|抗体|交叉|备血|输血器|输血前|查血|血常规|凝血|置换|滤过|白蛋白|球蛋白|计数|位相|网织|流变|形态|制备|套装|治疗术|回输|生成素|注射液|测定|检测|检查|检验)')
AND NOT (
COALESCE(cc.charging_item_category_name,
     '') NOT LIKE '%血%'
AND COALESCE(cc.charging_item_category_name,
     '') ~ '(化验|检验|检查|病理|卫材|材料|诊疗|治疗|西药|中药|成药|草药|护理|手术|麻醉)'
)
THEN 1
ELSE 0
END AS IS_ALLO_BLOOD,
    CASE
WHEN COALESCE(ci.charging_item_name,
     '') ~ '(自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆)' 
THEN 1
ELSE 0
END AS IS_AUTO_BLOOD
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_bill_detail b
ON m.MAHP_ID_SRC = b.encounter_id
AND m.HOSPITAL_SOID_SRC = b.hospital_soid
LEFT JOIN ods_win60.charging_item ci
ON ci.charging_item_id = b.billing_resource_id
AND ci.is_del = 0
AND ci.lake_del_flag = 0
LEFT JOIN ods_win60.charging_item_category cc
ON cc.charging_item_category_id = b.charging_item_category_id
AND cc.is_del = 0
AND cc.lake_del_flag = 0
WHERE
b.is_del = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_12_BILL_CLEAN AS (
SELECT
    s.MAHP_ID AS MAHP_ID,
    s.HOSPITAL_SOID AS HOSPITAL_SOID,
    s.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE
WHEN s.IS_AUTO_BLOOD = 1
OR s.BILL_NAME ~ '(自体|富血小板血浆|PRP)'
THEN 1
ELSE 0
END AS AUTO_FLAG,
    CASE
WHEN s.IS_ALLO_BLOOD = 1
AND NOT (s.BILL_NAME ~ '(自体|富血小板血浆|PRP|配血|血型|抗体|交叉|备血|输血器|输血前|置换|滤过|白蛋白|球蛋白|制备|套装|治疗术|护理|输注|穿刺|计数|位相|网织)')
THEN 1
ELSE 0
END AS ALLO_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_12_BILL_ATTR s
WHERE
s.CALCULATE_DIRECTION_CODE = 399290432
AND s.NET_QTY > 0
AND (s.IS_AUTO_BLOOD = 1 
OR s.IS_ALLO_BLOOD = 1)
),
TMP_MAHP_QCTAG_ARCHIVE_12_BILL_AGG AS (
SELECT
    c.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_12_BILL_CLEAN c
WHERE
c.ALLO_FLAG = 1
GROUP BY
c.MAHP_ID,
c.HOSPITAL_SOID,
c.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_12_NIS AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    n.hospital_soid AS HOSPITAL_SOID,
    n.encounter_id AS ENCOUNTER_ID,
    CASE
WHEN n.transfused_at IS NOT NULL
AND n.mobile_blood_exe_status IN (399572811,
     399572812,
     399572813,
     399625615,
     399826636)
THEN 1
ELSE 0
END AS VALID_EXE,
    CASE
WHEN COALESCE(n.component_name,
     '') LIKE '%自体%'
OR COALESCE(n.component_name,
     '') LIKE '%富血小板血浆%'
THEN 1
ELSE 0
END AS AUTO_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.nis_mobile_blood_exe n
ON m.MAHP_ID_SRC = n.encounter_id
AND m.HOSPITAL_SOID_SRC = n.hospital_soid
WHERE
n.is_del = 0
AND COALESCE(n.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_12_NIS_AGG AS (
SELECT
    n.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_12_NIS n
WHERE
n.VALID_EXE = 1
AND n.AUTO_FLAG = 0
GROUP BY
n.MAHP_ID,
n.HOSPITAL_SOID,
n.ENCOUNTER_ID
),
TMP_MAHP_QCTAG_ARCHIVE_12_AUTO_ENC AS (
SELECT DISTINCT
c.MAHP_ID,
c.HOSPITAL_SOID,
c.ENCOUNTER_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_12_BILL_CLEAN c
WHERE
c.AUTO_FLAG = 1
UNION
SELECT DISTINCT
n.MAHP_ID,
n.HOSPITAL_SOID,
n.ENCOUNTER_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_12_NIS n
WHERE
n.AUTO_FLAG = 1
),
TMP_MAHP_QCTAG_ARCHIVE_12_DENOM AS (
SELECT
    m.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_BILL_AGG bb
ON bb.MAHP_ID = m.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_NIS_AGG nb
ON nb.MAHP_ID = m.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_AUTO_ENC a
ON a.MAHP_ID = m.MAHP_ID
WHERE
(bb.MAHP_ID IS NOT NULL 
OR nb.MAHP_ID IS NOT NULL)
AND a.MAHP_ID IS NULL
),
TMP_MAHP_QCTAG_ARCHIVE_12_EVAL AS (
SELECT
    t.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_12_DENOM t
),
TMP_MAHP_QCTAG_ARCHIVE_12_BLOOD AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN e.MAHP_ID IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS BLOOD_USE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_EVAL e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(bl.BLOOD_USE_FLAG,
     '98176') AS BLOOD_USE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_12_BLOOD bl
ON b.MAHP_ID = bl.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.BLOOD_USE_FLAG AS BLOOD_USE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.BLOOD_USE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033243_1 医师查房记录完整的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033243_1 (医师查房记录完整的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_wr_comp_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033243_1 (医师查房记录完整的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.WR_COMP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033243_1 (医师查房记录完整的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.WR_COMP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033243_1 (医师查房记录完整的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.admitted_at,
     hm.admitted_date) AS ADMITTED_AT,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.ADMITTED_AT AS ADMITTED_AT,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.first_admitted_to_ward_at,
     h.ADMITTED_AT) AS ADMIT_AT,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL,
    CASE
WHEN COALESCE(ie.first_admitted_to_ward_at,
     h.ADMITTED_AT) IS NOT NULL
AND COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) IS NOT NULL
THEN
ROUND(
CAST(
EXTRACT(
EPOCH 
FROM (
COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT)
- COALESCE(ie.first_admitted_to_ward_at,
     h.ADMITTED_AT)
)
) / 3600.0 AS NUMERIC
),
2
)
ELSE NULL
END AS LOS_HOURS
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_17_MON AS (
SELECT
    t.emr_mrt_monitor_id AS MON_ID,
    CASE
WHEN t.emr_mrt_monitor_no = 'SCBC001' 
THEN 10
WHEN t.emr_mrt_monitor_no IN ('RCBC001',
     'ZYSCF01') 
THEN 1
WHEN t.emr_mrt_monitor_no IN ('ZZCF001',
     'ZZCFSC2') 
THEN 2
WHEN t.emr_mrt_monitor_no IN ('FZRCF01',
     'FZRCFS2') 
THEN 31
WHEN t.emr_mrt_monitor_no IN ('ZRCF001',
     'ZRCFSC2',
     'KZRCF01') 
THEN 32
WHEN t.emr_mrt_monitor_no IN ('SJCF001',
     'SJCFSC2',
     'SHZDCF6',
     'SQZDCF5') 
THEN 4
ELSE 0
END AS MON_CAT
FROM ods_win60.emr_template_monitoring t
WHERE
COALESCE(t.is_del,
     0) = 0
AND COALESCE(t.lake_del_flag,
     0) = 0
AND (
t.emr_mrt_monitor_no IN ('SCBC001',
     'RCBC001',
     'ZYSCF01',
     'ZZCF001',
     'ZZCFSC2',
     'FZRCF01',
     'FZRCFS2',
     'ZRCF001',
     'ZRCFSC2',
     'KZRCF01',
     'SJCF001',
     'SJCFSC2',
     'SHZDCF6',
     'SQZDCF5')
OR t.emr_mrt_monitor_name LIKE '%查房%'
)
),
TMP_MAHP_QCTAG_ARCHIVE_17_DOC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    s.encounter_id AS ENCOUNTER_ID,
    s.hospital_soid AS HOSPITAL_SOID_SRC,
    s.inp_emr_set_id AS DOC_ID,
    s.inp_emr_record_id AS RECORD_ID,
    CASE
WHEN g.MON_CAT = 10
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%首次病程%' 
THEN 10
WHEN g.MON_CAT = 2
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%主治%' 
THEN 20
WHEN g.MON_CAT = 31
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%副主任%' 
THEN 31
WHEN g.MON_CAT = 32
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%主任%' 
THEN 32
WHEN g.MON_CAT = 4
OR s.emr_document_concept_id = 399001369
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%查房%' 
THEN 40
WHEN COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%会诊%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%报告反馈%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%输血%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%抗菌药物%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%危急值%' 
THEN 19
WHEN g.MON_CAT = 1
OR s.emr_document_concept_id = 399001367 
THEN 11
ELSE 0
END AS DOC_CAT,
    COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS SUBMIT_AT,
    COALESCE(s.emr_set_author_at,
     s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS BIZ_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_emr_set s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_17_MON g
ON g.MON_ID = s.inp_mrt_monitor_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND (
g.MON_ID IS NOT NULL
OR s.emr_document_concept_id IN (399001365,
     399001367,
     399001369)
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%查房%'
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%首次病程%'
)
),
TMP_MAHP_QCTAG_ARCHIVE_00_17_BODY_CAND AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.DOC_ID AS DOC_ID,
    CASE
WHEN c.inp_emr_content_plain_text IS NOT NULL
AND CHAR_LENGTH(c.inp_emr_content_plain_text) > 0 
THEN 1
ELSE 0
END AS HAS_BODY,
    ROW_NUMBER() OVER (
PARTITION BY d.MAHP_ID,
     d.DOC_ID,
     d.RECORD_ID
ORDER BY c.modified_at DESC NULLS LAST,
     c.inp_emr_content_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_17_DOC d
INNER JOIN ods_win60.inpatient_emr_content c
ON c.hospital_soid = d.HOSPITAL_SOID_SRC
AND c.encounter_id = d.ENCOUNTER_ID
AND c.inp_emr_set_id = d.DOC_ID
AND c.inp_emr_record_id = d.RECORD_ID
WHERE
COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_17_BODY AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.DOC_ID AS DOC_ID,
    c.HAS_BODY AS HAS_BODY
FROM TMP_MAHP_QCTAG_ARCHIVE_00_17_BODY_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_00_17_EMP AS (
SELECT
    e.employee_id AS EMPLOYEE_ID,
    e.expertise_code AS EXPERTISE_CODE
FROM ods_win60.employee_info e
WHERE
COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_17_ESIGN AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.DOC_ID AS DOC_ID,
    CASE
WHEN COALESCE(x.expertise_code,
     e.EXPERTISE_CODE) IN (101739,
     399470998) 
THEN 32
WHEN COALESCE(x.expertise_code,
     e.EXPERTISE_CODE) IN (101740,
     399470999) 
THEN 31
WHEN COALESCE(x.expertise_code,
     e.EXPERTISE_CODE) IN (101741,
     399471000) 
THEN 20
WHEN COALESCE(x.expertise_code,
     e.EXPERTISE_CODE) IN (101742,
     101743,
     399471001) 
THEN 10
ELSE 0
END AS SIGN_GRADE
FROM TMP_MAHP_QCTAG_ARCHIVE_17_DOC d
INNER JOIN ods_win60.inp_emr_set_esign x
ON x.hospital_soid = d.HOSPITAL_SOID_SRC
AND x.encounter_id = d.ENCOUNTER_ID
AND x.inp_emr_set_id = d.DOC_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_17_EMP e
ON e.EMPLOYEE_ID = x.es_doctor_id
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0
AND x.es_doctor_id IS NOT NULL
AND x.signed_at IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_17_CA_CAND AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.DOC_ID AS DOC_ID,
    CASE
WHEN COALESCE(x.expertise_concept_id,
     e.EXPERTISE_CODE) IN (101739,
     399470998) 
THEN 32
WHEN COALESCE(x.expertise_concept_id,
     e.EXPERTISE_CODE) IN (101740,
     399470999) 
THEN 31
WHEN COALESCE(x.expertise_concept_id,
     e.EXPERTISE_CODE) IN (101741,
     399471000) 
THEN 20
WHEN COALESCE(x.expertise_concept_id,
     e.EXPERTISE_CODE) IN (101742,
     101743,
     399471001) 
THEN 10
ELSE 0
END AS SIGN_GRADE,
    x.signed_at AS SIGNED_AT,
    x.ca_action_code AS CA_ACTION_CODE,
    ROW_NUMBER() OVER (
PARTITION BY d.MAHP_ID,
     d.DOC_ID,
     d.RECORD_ID,
     x.submit_by
ORDER BY COALESCE(x.signed_at,
     x.modified_at,
     x.created_at) DESC NULLS LAST,
     x.inp_emr_ca_signature_record_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_17_DOC d
INNER JOIN ods_win60.inp_emr_ca_signature_record x
ON x.hospital_soid = d.HOSPITAL_SOID_SRC
AND x.encounter_id = d.ENCOUNTER_ID
AND x.inp_emr_set_id = d.DOC_ID
AND x.inp_emr_record_id = d.RECORD_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_17_EMP e
ON e.EMPLOYEE_ID = x.submit_by
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0
AND x.ca_success_flag IN (1,
     98175)
AND x.submit_by IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_17_CA AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.DOC_ID AS DOC_ID,
    c.SIGN_GRADE AS SIGN_GRADE
FROM TMP_MAHP_QCTAG_ARCHIVE_00_17_CA_CAND c
WHERE
c.RN = 1
AND c.SIGNED_AT IS NOT NULL
AND c.CA_ACTION_CODE IN (399542633,
     399631105,
     399631408,
     399542637)
),
TMP_MAHP_QCTAG_ARCHIVE_17_SIGN_RAW AS (
SELECT
    s.MAHP_ID AS MAHP_ID,
    s.DOC_ID AS DOC_ID,
    s.SIGN_GRADE AS SIGN_GRADE
FROM TMP_MAHP_QCTAG_ARCHIVE_00_17_ESIGN s
UNION ALL
SELECT
c.MAHP_ID,
c.DOC_ID,
c.SIGN_GRADE
FROM TMP_MAHP_QCTAG_ARCHIVE_17_CA c
),
TMP_MAHP_QCTAG_ARCHIVE_17_SIGN AS (
SELECT
    s.MAHP_ID AS MAHP_ID,
    s.DOC_ID AS DOC_ID,
    1 AS HAS_SIGN,
    MAX(s.SIGN_GRADE) AS MAX_SIGN_GRADE
FROM TMP_MAHP_QCTAG_ARCHIVE_17_SIGN_RAW s
GROUP BY
s.MAHP_ID,
s.DOC_ID
),
TMP_MAHP_QCTAG_ARCHIVE_17_EVAL AS (
SELECT
    h.MAHP_ID AS MAHP_ID,
    CASE
WHEN h.ADMIT_AT IS NOT NULL
AND h.DISCHARGE_AT IS NOT NULL
AND h.DISCHARGE_AT >= h.ADMIT_AT
AND MAX(
CASE
WHEN d.DOC_CAT IN (10,
     11)
AND COALESCE(b.HAS_BODY,
     0) = 1
AND d.SUBMIT_AT IS NOT NULL
AND COALESCE(g.HAS_SIGN,
     0) = 1 
THEN 1
ELSE 0
END) = 1
AND (
COALESCE(
h.LOS_HOURS,
CAST(EXTRACT(EPOCH 
FROM (h.DISCHARGE_AT - h.ADMIT_AT)) / 3600.0 AS NUMERIC)
) < 48
OR MIN(
CASE
WHEN d.DOC_CAT IN (20,
     31,
     32,
     40)
AND COALESCE(b.HAS_BODY,
     0) = 1
AND d.SUBMIT_AT IS NOT NULL
AND COALESCE(g.MAX_SIGN_GRADE,
     0) >= 20 
THEN d.BIZ_AT
END) <= h.ADMIT_AT + INTERVAL '48 hours'
)
AND (
COALESCE(
h.LOS_HOURS,
CAST(EXTRACT(EPOCH 
FROM (h.DISCHARGE_AT - h.ADMIT_AT)) / 3600.0 AS NUMERIC)
) < 72
OR MAX(
CASE
WHEN d.DOC_CAT IN (31,
     32,
     40)
AND COALESCE(b.HAS_BODY,
     0) = 1
AND d.SUBMIT_AT IS NOT NULL
AND COALESCE(g.MAX_SIGN_GRADE,
     0) >= 31 
THEN 1
ELSE 0
END) = 1
) 
THEN 1
ELSE 0
END AS WR_COMP_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE h
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_17_DOC d
ON d.MAHP_ID = h.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_17_BODY b
ON b.MAHP_ID = d.MAHP_ID
AND b.DOC_ID = d.DOC_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_17_SIGN g
ON g.MAHP_ID = d.MAHP_ID
AND g.DOC_ID = d.DOC_ID
GROUP BY
h.MAHP_ID,
h.ADMIT_AT,
h.DISCHARGE_AT,
h.LOS_HOURS
),
TMP_MAHP_QCTAG_ARCHIVE_17_WR AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN e.WR_COMP_FLAG = 1 
THEN '98175' 
ELSE '98176' 
END AS WR_COMP_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_17_EVAL e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(wr.WR_COMP_FLAG,
     '98176') AS WR_COMP_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_17_WR wr
ON b.MAHP_ID = wr.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.WR_COMP_FLAG AS WR_COMP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.WR_COMP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033244_1 抢救记录及时完成的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033244_1 (抢救记录及时完成的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_rsc_comp_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033244_1 (抢救记录及时完成的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.RSC_COMP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033244_1 (抢救记录及时完成的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.RESCUE_COMP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033244_1 (抢救记录及时完成的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    hm.hospital_soid AS HOSPITAL_SOID_SRC,
    COALESCE(hm.admitted_at,
     hm.admitted_date) AS ADMITTED_AT,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.ADMITTED_AT AS ADMITTED_AT,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_21_CS_DICT AS (
SELECT DISTINCT
    cs_id AS CS_ID
FROM ods_win60.clinical_service
WHERE
COALESCE(is_del,
     0) = 0
AND COALESCE(lake_del_flag,
     0) = 0
AND (
(cs_name LIKE '%抢救%' 
AND cs_name NOT LIKE '%新生儿辐射%' 
AND cs_name NOT LIKE '%加收%')
OR (cs_name LIKE '%心肺复苏%' 
AND cs_name NOT LIKE '%加收%')
)
),
TMP_MAHP_QCTAG_ARCHIVE_21_ORD_RAW AS (
SELECT
    h.MAHP_ID AS MAHP_ID,
    o.cli_order_id AS CLI_ORDER_ID,
    MIN(o.prescribed_at) AS PRESCRIBED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON h.MAHP_ID = m.MAHP_ID
INNER JOIN ods_win60.inp_cli_order_item i
ON i.encounter_id = m.MAHP_ID_SRC
AND i.hospital_soid = m.HOSPITAL_SOID_SRC
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_21_CS_DICT cs
ON cs.CS_ID = i.cs_id
INNER JOIN ods_win60.inp_cli_order o
ON o.cli_order_id = i.cli_order_id
AND o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.cli_order_status IS NULL 
OR o.cli_order_status NOT IN (98440,
     399679731))
AND (
o.prescribed_at IS NULL
OR (
o.prescribed_at <= h.DISCHARGED_AT + INTERVAL '1 hour'
AND (h.ADMITTED_AT IS NULL 
OR o.prescribed_at >= h.ADMITTED_AT - INTERVAL '1 hour')
)
)
GROUP BY
h.MAHP_ID,
m.MAHP_ID_SRC,
h.HOSPITAL_SOID_SRC,
o.cli_order_id
),
TMP_MAHP_QCTAG_ARCHIVE_21_ORD_EP AS (
SELECT
    MAHP_ID AS MAHP_ID,
    CAST(
CASE
WHEN LAG(PRESCRIBED_AT) OVER (PARTITION BY MAHP_ID 
ORDER BY PRESCRIBED_AT NULLS FIRST,
     CLI_ORDER_ID) IS NULL
OR PRESCRIBED_AT IS NULL
OR PRESCRIBED_AT > LAG(PRESCRIBED_AT) OVER (PARTITION BY MAHP_ID 
ORDER BY PRESCRIBED_AT NULLS FIRST,
     CLI_ORDER_ID) + INTERVAL '6 hours'
THEN 1
ELSE 0
END AS INTEGER
) AS IS_NEW_EP
FROM TMP_MAHP_QCTAG_ARCHIVE_21_ORD_RAW
),
TMP_MAHP_QCTAG_ARCHIVE_21_DENOM AS (
SELECT
    h.MAHP_ID AS MAHP_ID,
    m.MAHP_ID_SRC AS MAHP_ID_SRC,
    h.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    h.ADMITTED_AT AS ADMITTED_AT,
    h.DISCHARGED_AT AS DISCHARGE_AT,
    SUM(e.IS_NEW_EP) AS RESCUE_EP_CNT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON h.MAHP_ID = m.MAHP_ID
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_21_ORD_EP e
ON e.MAHP_ID = h.MAHP_ID
GROUP BY
h.MAHP_ID,
m.MAHP_ID_SRC,
h.HOSPITAL_SOID_SRC,
h.ADMITTED_AT,
h.DISCHARGED_AT
),
TMP_MAHP_QCTAG_ARCHIVE_00_21_MON_DICT AS (
SELECT DISTINCT
    emr_mrt_monitor_id AS EMR_MRT_MONITOR_ID
FROM ods_win60.emr_template_monitoring
WHERE
COALESCE(is_del,
     0) = 0
AND COALESCE(lake_del_flag,
     0) = 0
AND (emr_mrt_monitor_no LIKE '%QJ%' 
OR emr_mrt_monitor_name LIKE '%抢救%')
),
TMP_MAHP_QCTAG_ARCHIVE_00_21_EMR AS (
SELECT DISTINCT
    d.MAHP_ID AS MAHP_ID,
    d.MAHP_ID_SRC AS MAHP_ID_SRC,
    d.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    s.inp_emr_set_id AS INP_EMR_SET_ID,
    c.inp_emr_content_id AS INP_EMR_CONTENT_ID,
    COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) AS COMP_AT,
    CAST(
CASE
WHEN c.inp_emr_content_plain_text IS NOT NULL
AND CHAR_LENGTH(c.inp_emr_content_plain_text) > 0
THEN 1
ELSE 0
END AS INTEGER
) AS HAS_BODY
FROM TMP_MAHP_QCTAG_ARCHIVE_21_DENOM d
INNER JOIN ods_win60.inpatient_emr_set s
ON s.encounter_id = d.MAHP_ID_SRC
AND s.hospital_soid = d.HOSPITAL_SOID_SRC
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_21_MON_DICT m
ON m.EMR_MRT_MONITOR_ID = s.inp_mrt_monitor_id
LEFT JOIN ods_win60.inpatient_emr_content c
ON c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
AND c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (s.inp_emr_status IS NULL 
OR s.inp_emr_status <> 960076)
AND (
s.emr_document_concept_id = 399001379
OR m.EMR_MRT_MONITOR_ID IS NOT NULL
OR COALESCE(s.inp_emr_set_title,
     s.inp_emr_set_list_title,
     '') LIKE '%抢救%'
)
),
TMP_MAHP_QCTAG_ARCHIVE_00_21_DOC_END AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.INP_EMR_SET_ID AS INP_EMR_SET_ID,
    COUNT(DISTINCT e.data_element_value_date) AS END_CNT,
    CASE
WHEN COUNT(DISTINCT e.data_element_value_date) = 1 
THEN MAX(e.data_element_value_date)
END AS END_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_21_EMR d
INNER JOIN ods_win60.inpatient_emr_section s
ON s.inp_emr_set_id = d.INP_EMR_SET_ID
AND s.inp_emr_content_id = d.INP_EMR_CONTENT_ID
AND s.hospital_soid = d.HOSPITAL_SOID_SRC
AND s.encounter_id = d.MAHP_ID_SRC
INNER JOIN ods_win60.inp_emr_section_data_element e
ON e.inp_emr_set_id = s.inp_emr_set_id
AND e.inp_emr_section_id = s.inp_emr_section_id
AND e.hospital_soid = s.hospital_soid
AND e.encounter_id = s.encounter_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND (e.inp_emr_data_element_win_id = '399336629' 
OR e.inp_emr_data_elem_concept_id = 399336629)
AND e.data_element_value_date IS NOT NULL
GROUP BY
d.MAHP_ID,
d.INP_EMR_SET_ID
),
TMP_MAHP_QCTAG_ARCHIVE_21_DOC_EVAL AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.INP_EMR_SET_ID AS INP_EMR_SET_ID,
    CAST(
CASE
WHEN d.HAS_BODY = 1
AND d.COMP_AT IS NOT NULL
AND de.END_CNT = 1
AND de.END_AT <= h.DISCHARGE_AT + INTERVAL '2 hours'
AND (h.ADMITTED_AT IS NULL 
OR de.END_AT >= h.ADMITTED_AT - INTERVAL '2 hours')
AND d.COMP_AT >= de.END_AT
AND d.COMP_AT <= de.END_AT + INTERVAL '6 hours'
THEN 1
ELSE 0
END AS INTEGER
) AS TIMELY_OK
FROM TMP_MAHP_QCTAG_ARCHIVE_00_21_EMR d
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_21_DENOM h
ON h.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_21_DOC_END de
ON de.MAHP_ID = d.MAHP_ID
AND de.INP_EMR_SET_ID = d.INP_EMR_SET_ID
),
TMP_MAHP_QCTAG_ARCHIVE_21_ENC AS (
SELECT
    h.MAHP_ID AS MAHP_ID,
    CAST(
CASE
WHEN COUNT(d.INP_EMR_SET_ID) > 0
AND COUNT(
CASE 
WHEN d.TIMELY_OK = 1 
THEN 1 
END) = COUNT(d.INP_EMR_SET_ID)
AND COUNT(d.INP_EMR_SET_ID) >= h.RESCUE_EP_CNT
THEN 1
ELSE 0
END AS INTEGER
) AS ENC_COMPLETE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_21_DENOM h
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_21_DOC_EVAL d
ON d.MAHP_ID = h.MAHP_ID
GROUP BY
h.MAHP_ID,
h.RESCUE_EP_CNT
),
TMP_MAHP_QCTAG_ARCHIVE_21_RESCUE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MAX(
CASE
WHEN e.ENC_COMPLETE_FLAG = 1 
THEN '98175'
ELSE '98176'
END
) AS RESCUE_COMP_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_21_ENC e
ON e.MAHP_ID = m.MAHP_ID
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(rs.RESCUE_COMP_FLAG,
     '98176') AS RESCUE_COMP_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_21_RESCUE rs
ON b.MAHP_ID = rs.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RESCUE_COMP_FLAG AS RESCUE_COMP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RESCUE_COMP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033245_1 接受抢救的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033245_1 (接受抢救的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_rsc_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033245_1 (接受抢救的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.RSC_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033245_1 (接受抢救的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.RESCUE_TREAT_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033245_1 (接受抢救的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    hm.hospital_soid AS HOSPITAL_SOID_SRC,
    COALESCE(hm.admitted_at,
     hm.admitted_date) AS ADMITTED_AT,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    c.ADMITTED_AT AS ADMITTED_AT,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_21_CS_DICT AS (
SELECT DISTINCT
    cs_id AS CS_ID
FROM ods_win60.clinical_service
WHERE
COALESCE(is_del,
     0) = 0
AND COALESCE(lake_del_flag,
     0) = 0
AND (
(cs_name LIKE '%抢救%' 
AND cs_name NOT LIKE '%新生儿辐射%' 
AND cs_name NOT LIKE '%加收%')
OR (cs_name LIKE '%心肺复苏%' 
AND cs_name NOT LIKE '%加收%')
)
),
TMP_MAHP_QCTAG_ARCHIVE_21_ORD_RAW AS (
SELECT
    h.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON h.MAHP_ID = m.MAHP_ID
INNER JOIN ods_win60.inp_cli_order_item i
ON i.encounter_id = m.MAHP_ID_SRC
AND i.hospital_soid = m.HOSPITAL_SOID_SRC
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_21_CS_DICT cs
ON cs.CS_ID = i.cs_id
INNER JOIN ods_win60.inp_cli_order o
ON o.cli_order_id = i.cli_order_id
AND o.hospital_soid = i.hospital_soid
AND o.encounter_id = i.encounter_id
WHERE
COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.cli_order_status IS NULL 
OR o.cli_order_status NOT IN (98440,
     399679731))
AND (
o.prescribed_at IS NULL
OR (
o.prescribed_at <= h.DISCHARGED_AT + INTERVAL '1 hour'
AND (h.ADMITTED_AT IS NULL 
OR o.prescribed_at >= h.ADMITTED_AT - INTERVAL '1 hour')
)
)
GROUP BY
h.MAHP_ID,
m.MAHP_ID_SRC,
h.HOSPITAL_SOID_SRC,
o.cli_order_id
),
TMP_MAHP_QCTAG_ARCHIVE_21_ORD_EP AS (
SELECT
    MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_21_ORD_RAW
),
TMP_MAHP_QCTAG_ARCHIVE_21_DENOM AS (
SELECT
    h.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON h.MAHP_ID = m.MAHP_ID
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_21_ORD_EP e
ON e.MAHP_ID = h.MAHP_ID
GROUP BY
h.MAHP_ID,
m.MAHP_ID_SRC,
h.HOSPITAL_SOID_SRC,
h.ADMITTED_AT,
h.DISCHARGED_AT
),
TMP_MAHP_QCTAG_ARCHIVE_21_RESCUE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MAX(
CASE 
WHEN d.MAHP_ID IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END) AS RESCUE_TREAT_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_21_DENOM d
ON d.MAHP_ID = m.MAHP_ID
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(rs.RESCUE_TREAT_FLAG,
     '98176') AS RESCUE_TREAT_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_21_RESCUE rs
ON b.MAHP_ID = rs.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.RESCUE_TREAT_FLAG AS RESCUE_TREAT_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.RESCUE_TREAT_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033246_1 2个工作日内归档的归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=未生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033246_1 (2个工作日内归档的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_2d_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033246_1 (2个工作日内归档的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCH2D_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033246_1 (2个工作日内归档的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCH2D_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### 未生成说明

ODS: ODS 生成失败：无法从 MAHP_QCTAG_ARCHIVE source_sql 选择 ODS 来源 SELECT/FROM/JOIN

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033247_1 归档内容完整的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033247_1 (归档内容完整的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_rcd_comp_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033247_1 (归档内容完整的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.RCD_COMP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033247_1 (归档内容完整的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_COMP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033247_1 (归档内容完整的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.admitted_at,
     hm.admitted_date) AS ADMITTED_AT,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.ADMITTED_AT AS ADMITTED_AT,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_14_01_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    1 AS HAS_ARCH
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
UNION
SELECT
m.MAHP_ID,
1 AS HAS_ARCH
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
WHERE
e.ARCHIVED_AT IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_14_03_ORDEVT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    o.prescribed_at AS PRESCRIBED_AT,
    1 AS IS_ORDER,
    0 AS IS_RESC,
    0 AS IS_CONSULT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_cli_order o
ON m.MAHP_ID_SRC = o.encounter_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status NOT IN (98440,
     399679731)
)
UNION ALL
SELECT
m.MAHP_ID,
o.prescribed_at AS PRESCRIBED_AT,
1 AS IS_ORDER,
CASE
WHEN COALESCE(cs.is_del,
     0) = 0
AND COALESCE(cs.lake_del_flag,
     0) = 0
AND (
(
cs.cs_name LIKE '%抢救%'
AND cs.cs_name NOT LIKE '%新生儿辐射%'
AND cs.cs_name NOT LIKE '%加收%'
)
OR (
cs.cs_name LIKE '%心肺复苏%'
AND cs.cs_name NOT LIKE '%加收%'
)
) 
THEN 1
ELSE 0
END AS IS_RESC,
CASE
WHEN COALESCE(cs.is_del,
     0) = 0
AND COALESCE(cs.lake_del_flag,
     0) = 0
AND cs.cs_name LIKE '%会诊%' 
THEN 1
ELSE 0
END AS IS_CONSULT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inp_cli_order o
ON m.MAHP_ID_SRC = o.encounter_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item i
ON i.cli_order_id = o.cli_order_id
AND i.encounter_id = o.encounter_id
AND i.hospital_soid = o.hospital_soid
LEFT JOIN ods_win60.clinical_service cs
ON cs.cs_id = i.cs_id
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (
o.cli_order_status IS NULL
OR o.cli_order_status NOT IN (98440,
     399679731)
)
AND COALESCE(i.is_del,
     0) = 0
AND COALESCE(i.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_14_04_ORD AS (
SELECT
    e.MAHP_ID AS MAHP_ID,
    MAX(e.IS_ORDER) AS HAS_ORD,
    MAX(
CASE
WHEN e.IS_RESC = 1
AND (
e.PRESCRIBED_AT IS NULL
OR (
e.PRESCRIBED_AT <= h.DISCHARGED_AT + INTERVAL '1 hour'
AND (
h.ADMITTED_AT IS NULL
OR e.PRESCRIBED_AT >= h.ADMITTED_AT - INTERVAL '1 hour'
)
)
) 
THEN 1
ELSE 0
END
) AS NEED_RESC,
    MAX(e.IS_CONSULT) AS NEED_CONS
FROM TMP_MAHP_QCTAG_ARCHIVE_14_03_ORDEVT e
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON e.MAHP_ID = h.MAHP_ID
GROUP BY
e.MAHP_ID,
h.DISCHARGED_AT,
h.ADMITTED_AT
),
TMP_MAHP_QCTAG_ARCHIVE_14_02_NURSE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    1 AS HAS_NURSE
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.chart_main c
ON m.MAHP_ID_SRC = c.encounter_id
AND m.HOSPITAL_SOID_SRC = c.hospital_soid
WHERE
COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (
c.chart_main_status IS NULL
OR c.chart_main_status <> 399297062
)
GROUP BY
m.MAHP_ID
UNION
SELECT
m.MAHP_ID,
1 AS HAS_NURSE
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_biz_sys_archive b
ON m.MAHP_ID_SRC = b.encounter_id
AND m.HOSPITAL_SOID_SRC = b.hospital_soid
WHERE
COALESCE(b.is_del,
     0) = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND b.pl_biz_sys_no = 'NIS'
AND b.pl_biz_sys_archive_status = 1
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_14_07_MON AS (
SELECT
    tm.emr_mrt_monitor_id AS EMR_MRT_MONITOR_ID,
    tm.emr_mrt_monitor_no AS EMR_MRT_MONITOR_NO
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_emr_set s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
INNER JOIN ods_win60.emr_template_monitoring tm
ON tm.emr_mrt_monitor_id = s.inp_mrt_monitor_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(tm.is_del,
     0) = 0
AND COALESCE(tm.lake_del_flag,
     0) = 0
AND tm.emr_mrt_monitor_no IN (
'RYJL001',
     'ZCDCRY1',
     'RCJL024',
     'RJRCY01',
     'SWJL024',
     'SCBC001',
'CYXJ006',
     'CYBC002',
     'SWJL004',
     'SWTL002',
     'SWTLJL3',
'SSJL003',
     'SSTYS06',
     'SHSCBC4',
'SXTYS05',
     'SXBC001',
     'SXHBC02',
'QJJL001',
     'HZJL001',
     'HZJL002',
     'HZBC001'
)
GROUP BY
tm.emr_mrt_monitor_id,
tm.emr_mrt_monitor_no
),
TMP_MAHP_QCTAG_ARCHIVE_14_08_DOC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('RYJL001',
     'ZCDCRY1',
     'RCJL024',
     'RJRCY01',
     'SWJL024')
OR s.emr_document_concept_id IN (399001359,
     399001361,
     399001363)
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%入院记录%'
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%24小时内入%' 
THEN 1
ELSE 0
END
) AS D_ADMIT,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('SCBC001',
     'RCJL024',
     'RJRCY01',
     'SWJL024')
OR s.emr_document_concept_id IN (399001365,
     399001361,
     399001363)
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%首次病程%'
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%24小时内入%' 
THEN 1
ELSE 0
END
) AS D_FIRST,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('CYXJ006',
     'CYBC002',
     'RCJL024',
     'RJRCY01')
OR s.emr_document_concept_id IN (399001389,
     399001397,
     399001361)
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%出院记录%'
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%出院小结%'
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%24小时内入出院%' 
THEN 1
ELSE 0
END
) AS D_EXIT,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('SWJL004',
     'SWJL024')
OR s.emr_document_concept_id IN (399001391,
     399001363)
OR (
COALESCE(s.inp_emr_set_title,
     '') LIKE '%死亡记录%'
AND COALESCE(s.inp_emr_set_title,
     '') NOT LIKE '%讨论%'
) 
THEN 1
ELSE 0
END
) AS D_DEAD_REC,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('SWTL002',
     'SWTLJL3')
OR s.emr_document_concept_id = 399001393
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%死亡%讨论%' 
THEN 1
ELSE 0
END
) AS D_DEAD_DISC,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO = 'SSJL003'
OR s.emr_document_concept_id = 399001282
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%手术记录%' 
THEN 1
ELSE 0
END
) AS D_SURG_REC,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO = 'SSTYS06'
OR s.emr_document_concept_id = 399001316
OR (
COALESCE(s.inp_emr_set_title,
     '') LIKE '%手术%'
AND COALESCE(s.inp_emr_set_title,
     '') LIKE '%同意%'
) 
THEN 1
ELSE 0
END
) AS D_SURG_CONS,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO = 'SHSCBC4'
OR s.emr_document_concept_id = 399001387
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%术后首次病程%' 
THEN 1
ELSE 0
END
) AS D_POST_FIRST,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO = 'SXTYS05'
OR s.emr_document_concept_id = 399001320
OR (
COALESCE(s.inp_emr_set_title,
     '') LIKE '%输血%'
AND COALESCE(s.inp_emr_set_title,
     '') LIKE '%同意%'
) 
THEN 1
ELSE 0
END
) AS D_BLD_CONS,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('SXBC001',
     'SXHBC02')
OR s.emr_document_concept_id = 399001290
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%输血病程%'
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%输血疗效%' 
THEN 1
ELSE 0
END
) AS D_BLD_REC,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO = 'QJJL001'
OR s.emr_document_concept_id = 399001379
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%抢救%' 
THEN 1
ELSE 0
END
) AS D_RESC_REC,
    MAX(
CASE
WHEN mnd.EMR_MRT_MONITOR_NO IN ('HZJL001',
     'HZJL002',
     'HZBC001')
OR s.emr_document_concept_id = 399001381
OR COALESCE(s.inp_emr_set_title,
     '') LIKE '%会诊%' 
THEN 1
ELSE 0
END
) AS D_CONS_REC
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_emr_set s
ON m.MAHP_ID_SRC = s.encounter_id
AND m.HOSPITAL_SOID_SRC = s.hospital_soid
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_14_07_MON mnd
ON mnd.EMR_MRT_MONITOR_ID = s.inp_mrt_monitor_id
INNER JOIN ods_win60.inpatient_emr_content c
ON c.inp_emr_set_id = s.inp_emr_set_id
AND c.inp_emr_record_id = s.inp_emr_record_id
AND c.hospital_soid = s.hospital_soid
AND c.encounter_id = s.encounter_id
WHERE
COALESCE(s.is_del,
     0) = 0
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(c.is_del,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
AND (
s.inp_emr_status IS NULL
OR s.inp_emr_status <> 960076
)
AND COALESCE(s.first_emr_set_submit_at,
     s.emr_set_submit_at) IS NOT NULL
AND c.inp_emr_content_plain_text IS NOT NULL
AND LENGTH(c.inp_emr_content_plain_text) > 0
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_14_10_DEATH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN TRIM(hm.discharge_type_no) = '5' 
THEN 1
ELSE 0
END AS IS_DEATH
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
),
TMP_MAHP_QCTAG_ARCHIVE_14_09_SURG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    1 AS NEED_SURG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_operation op
ON h.MAHP_DMTS_ID = op.mahp_dmts_id
WHERE
COALESCE(op.is_del,
     0) = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND (
op.operation_no IS NOT NULL
OR op.operation_name IS NOT NULL
)
AND (
op.operation_category_no = '2'
OR (
op.operation_category_name LIKE '%手术%'
AND op.operation_category_name NOT LIKE '%操作%'
)
)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_14_05_BLOODCAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN ci.charging_item_id IS NOT NULL
AND COALESCE(ci.is_del,
     0) = 0
AND COALESCE(ci.lake_del_flag,
     0) = 0
AND COALESCE(ci.charging_item_name,
     '') ~ '自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆' 
THEN 0
WHEN cc.charging_item_category_id IS NOT NULL
AND COALESCE(cc.is_del,
     0) = 0
AND COALESCE(cc.lake_del_flag,
     0) = 0
AND cc.charging_item_category_name LIKE '%血%' 
THEN 1
WHEN ci.charging_item_id IS NOT NULL
AND COALESCE(ci.is_del,
     0) = 0
AND COALESCE(ci.lake_del_flag,
     0) = 0
AND COALESCE(ci.charging_item_name,
     '') ~ '红细胞|冰冻血浆|新鲜.*血浆|灭活.*血浆|普通.*血浆|血小板|冷沉淀|全血'
AND COALESCE(ci.charging_item_name,
     '') !~ '富血小板血浆|PRP|自体|配血|血型|抗体|交叉|备血|输血器|输血前|查血|血常规|凝血|置换|滤过|白蛋白|球蛋白|计数|位相|网织|流变|形态|制备|套装|治疗术|回输|生成素|注射液|测定|检测|检查|检验'
AND NOT (
cc.charging_item_category_id IS NOT NULL
AND COALESCE(cc.is_del,
     0) = 0
AND COALESCE(cc.lake_del_flag,
     0) = 0
AND cc.charging_item_category_name NOT LIKE '%血%'
AND COALESCE(cc.charging_item_category_name,
     '') ~ '化验|检验|检查|病理|卫材|材料|诊疗|治疗|西药|中药|成药|草药|护理|手术|麻醉'
) 
THEN 1
ELSE 0
END AS ALLO_FLAG,
    CASE
WHEN ci.charging_item_id IS NOT NULL
AND COALESCE(ci.is_del,
     0) = 0
AND COALESCE(ci.lake_del_flag,
     0) = 0
AND COALESCE(ci.charging_item_name,
     '') ~ '自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆' 
THEN 1
ELSE 0
END AS AUTO_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_bill_detail b
ON m.MAHP_ID_SRC = b.encounter_id
AND m.HOSPITAL_SOID_SRC = b.hospital_soid
LEFT JOIN ods_win60.charging_item_category cc
ON cc.charging_item_category_id = b.charging_item_category_id
LEFT JOIN ods_win60.charging_item ci
ON ci.charging_item_id = b.billing_resource_id
WHERE
COALESCE(b.is_del,
     0) = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND b.calculate_direction_code = 399290432
AND COALESCE(b.refundable_retail_qty,
     b.retail_qty) > 0
AND (
(
ci.charging_item_id IS NOT NULL
AND COALESCE(ci.is_del,
     0) = 0
AND COALESCE(ci.lake_del_flag,
     0) = 0
AND COALESCE(ci.charging_item_name,
     '') ~ '自体血|自体输血|自体回输|自体单采|储存式自体|贮存式自体|富血小板血浆'
)
OR (
cc.charging_item_category_id IS NOT NULL
AND COALESCE(cc.is_del,
     0) = 0
AND COALESCE(cc.lake_del_flag,
     0) = 0
AND cc.charging_item_category_name LIKE '%血%'
)
OR (
ci.charging_item_id IS NOT NULL
AND COALESCE(ci.is_del,
     0) = 0
AND COALESCE(ci.lake_del_flag,
     0) = 0
AND COALESCE(ci.charging_item_name,
     '') ~ '红细胞|冰冻血浆|新鲜.*血浆|灭活.*血浆|普通.*血浆|血小板|冷沉淀|全血'
AND COALESCE(ci.charging_item_name,
     '') !~ '富血小板血浆|PRP|自体|配血|血型|抗体|交叉|备血|输血器|输血前|查血|血常规|凝血|置换|滤过|白蛋白|球蛋白|计数|位相|网织|流变|形态|制备|套装|治疗术|回输|生成素|注射液|测定|检测|检查|检验'
AND NOT (
cc.charging_item_category_id IS NOT NULL
AND COALESCE(cc.is_del,
     0) = 0
AND COALESCE(cc.lake_del_flag,
     0) = 0
AND cc.charging_item_category_name NOT LIKE '%血%'
AND COALESCE(cc.charging_item_category_name,
     '') ~ '化验|检验|检查|病理|卫材|材料|诊疗|治疗|西药|中药|成药|草药|护理|手术|麻醉'
)
)
)
UNION ALL
SELECT
m.MAHP_ID,
CASE
WHEN n.transfused_at IS NOT NULL
AND n.mobile_blood_exe_status IN (399572811,
     399572812,
     399572813,
     399625615,
     399826636) 
THEN 1
ELSE 0
END AS ALLO_FLAG,
CASE
WHEN COALESCE(n.component_name,
     '') LIKE '%自体%'
OR COALESCE(n.component_name,
     '') LIKE '%富血小板血浆%' 
THEN 1
ELSE 0
END AS AUTO_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.nis_mobile_blood_exe n
ON m.MAHP_ID_SRC = n.encounter_id
AND m.HOSPITAL_SOID_SRC = n.hospital_soid
WHERE
COALESCE(n.is_del,
     0) = 0
AND COALESCE(n.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_14_06_BLOOD AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    1 AS NEED_BLOOD
FROM TMP_MAHP_QCTAG_ARCHIVE_14_05_BLOODCAND c
GROUP BY
c.MAHP_ID
HAVING
MAX(c.ALLO_FLAG) = 1
AND MAX(c.AUTO_FLAG) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_14_ARCHCOMP AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(ar.HAS_ARCH,
     0) = 1
AND COALESCE(od.HAS_ORD,
     0) = 1
AND COALESCE(nu.HAS_NURSE,
     0) = 1
AND COALESCE(dc.D_ADMIT,
     0) = 1
AND COALESCE(dc.D_FIRST,
     0) = 1
AND (
(
COALESCE(dt.IS_DEATH,
     0) = 0
AND COALESCE(dc.D_EXIT,
     0) = 1
)
OR (
COALESCE(dt.IS_DEATH,
     0) = 1
AND COALESCE(dc.D_DEAD_REC,
     0) = 1
AND COALESCE(dc.D_DEAD_DISC,
     0) = 1
)
)
AND (
COALESCE(sg.NEED_SURG,
     0) = 0
OR (
COALESCE(dc.D_SURG_REC,
     0) = 1
AND COALESCE(dc.D_SURG_CONS,
     0) = 1
AND COALESCE(dc.D_POST_FIRST,
     0) = 1
)
)
AND (
COALESCE(bl.NEED_BLOOD,
     0) = 0
OR (
COALESCE(dc.D_BLD_CONS,
     0) = 1
AND COALESCE(dc.D_BLD_REC,
     0) = 1
)
)
AND (
COALESCE(od.NEED_RESC,
     0) = 0
OR COALESCE(dc.D_RESC_REC,
     0) = 1
)
AND (
COALESCE(od.NEED_CONS,
     0) = 0
OR COALESCE(dc.D_CONS_REC,
     0) = 1
) 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_COMP_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_14_01_ARCH ar
ON m.MAHP_ID = ar.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_14_02_NURSE nu
ON m.MAHP_ID = nu.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_14_04_ORD od
ON m.MAHP_ID = od.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_14_06_BLOOD bl
ON m.MAHP_ID = bl.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_14_08_DOC dc
ON m.MAHP_ID = dc.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_14_09_SURG sg
ON m.MAHP_ID = sg.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_14_10_DEATH dt
ON m.MAHP_ID = dt.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ac.ARCHIVE_COMP_FLAG,
     '98176') AS ARCHIVE_COMP_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_14_ARCHCOMP ac
ON b.MAHP_ID = ac.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_COMP_FLAG AS ARCHIVE_COMP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_COMP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033248_1 主要诊断填写正确的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033248_1 (主要诊断填写正确的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_dx_corr_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033248_1 (主要诊断填写正确的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.DX_CORR_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033248_1 (主要诊断填写正确的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.DX_CORR_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033248_1 (主要诊断填写正确的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_02_CLI_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    NULLIF(UPPER(TRIM(CAST(d.diagnosis_no AS VARCHAR))),
     '') AS DIAG_NO,
    NULLIF(TRIM(d.diagnosis_name),
     '') AS DIAG_NAME
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis d
ON h.MAHP_DMTS_ID = d.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND d.diagnosis_type_code = 957005
),
TMP_MAHP_QCTAG_ARCHIVE_02_CLI_SUM AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    COUNT(DISTINCT r.DIAG_NO) AS CODE_CNT,
    MIN(r.DIAG_NO) AS DIAG_NO,
    COUNT(DISTINCT r.DIAG_NAME) AS NAME_CNT,
    MIN(r.DIAG_NAME) AS DIAG_NAME,
    COUNT(
CASE 
WHEN r.DIAG_NO IS NOT NULL 
AND r.DIAG_NAME IS NOT NULL 
THEN 1 
END) AS COMP_ROWS
FROM TMP_MAHP_QCTAG_ARCHIVE_02_CLI_RAW r
GROUP BY
r.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_02_ICD_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    NULLIF(UPPER(TRIM(CAST(d.diagnosis_no AS VARCHAR))),
     '') AS DIAG_NO,
    NULLIF(TRIM(d.diagnosis_name),
     '') AS DIAG_NAME,
    d.diagnosis_type_code AS DIAG_TYPE_CODE
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON h.MAHP_DMTS_ID = d.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_02_ICD_SUM AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    COUNT(DISTINCT r.DIAG_NO) AS CODE_CNT,
    MIN(r.DIAG_NO) AS DIAG_NO,
    COUNT(DISTINCT r.DIAG_NAME) AS NAME_CNT,
    MIN(r.DIAG_NAME) AS DIAG_NAME,
    COUNT(
CASE 
WHEN r.DIAG_NO IS NOT NULL 
AND r.DIAG_NAME IS NOT NULL 
THEN 1 
END) AS COMP_ROWS
FROM TMP_MAHP_QCTAG_ARCHIVE_02_ICD_RAW r
WHERE
r.DIAG_TYPE_CODE = 957005
GROUP BY
r.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_02_DIAG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN c.CODE_CNT = 1
AND c.NAME_CNT = 1
AND c.COMP_ROWS > 0
AND i.CODE_CNT = 1
AND i.NAME_CNT = 1
AND i.COMP_ROWS > 0
AND c.DIAG_NO = i.DIAG_NO
AND c.DIAG_NAME = i.DIAG_NAME
THEN '98175'
ELSE '98176'
END AS DX_CORR_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_02_CLI_SUM c
ON m.MAHP_ID = c.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_02_ICD_SUM i
ON m.MAHP_ID = i.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(d.DX_CORR_FLAG,
     '98176') AS DX_CORR_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_02_DIAG d
ON b.MAHP_ID = d.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.DX_CORR_FLAG AS DX_CORR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.DX_CORR_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033249_1 主要诊断编码正确的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033249_1 (主要诊断编码正确的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_dxcd_corr_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033249_1 (主要诊断编码正确的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.DXCD_CORR_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033249_1 (主要诊断编码正确的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.DX_CD_CORR_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033249_1 (主要诊断编码正确的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_02_CLI_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    NULLIF(UPPER(TRIM(CAST(d.diagnosis_no AS VARCHAR))),
     '') AS DIAG_NO,
    NULLIF(TRIM(d.diagnosis_name),
     '') AS DIAG_NAME
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis d
ON h.MAHP_DMTS_ID = d.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND d.diagnosis_type_code = 957005
),
TMP_MAHP_QCTAG_ARCHIVE_02_CLI_SUM AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    COUNT(DISTINCT r.DIAG_NO) AS CODE_CNT,
    MIN(r.DIAG_NO) AS DIAG_NO,
    COUNT(
CASE 
WHEN r.DIAG_NO IS NOT NULL 
AND r.DIAG_NAME IS NOT NULL 
THEN 1 
END) AS COMP_ROWS
FROM TMP_MAHP_QCTAG_ARCHIVE_02_CLI_RAW r
GROUP BY
r.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_02_ICD_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    NULLIF(UPPER(TRIM(CAST(d.diagnosis_no AS VARCHAR))),
     '') AS DIAG_NO,
    NULLIF(TRIM(d.diagnosis_name),
     '') AS DIAG_NAME,
    d.diagnosis_type_code AS DIAG_TYPE_CODE
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON h.MAHP_DMTS_ID = d.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_02_ICD_SUM AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    COUNT(DISTINCT r.DIAG_NO) AS CODE_CNT,
    MIN(r.DIAG_NO) AS DIAG_NO,
    COUNT(
CASE 
WHEN r.DIAG_NO IS NOT NULL 
AND r.DIAG_NAME IS NOT NULL 
THEN 1 
END) AS COMP_ROWS
FROM TMP_MAHP_QCTAG_ARCHIVE_02_ICD_RAW r
WHERE
r.DIAG_TYPE_CODE = 957005
GROUP BY
r.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_02_DIAG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN c.CODE_CNT = 1
AND c.COMP_ROWS > 0
AND i.CODE_CNT = 1
AND i.COMP_ROWS > 0
AND c.DIAG_NO = i.DIAG_NO
THEN '98175'
ELSE '98176'
END AS DX_CD_CORR_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_02_CLI_SUM c
ON m.MAHP_ID = c.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_02_ICD_SUM i
ON m.MAHP_ID = i.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(d.DX_CD_CORR_FLAG,
     '98176') AS DX_CD_CORR_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_02_DIAG d
ON b.MAHP_ID = d.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.DX_CD_CORR_FLAG AS DX_CD_CORR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.DX_CD_CORR_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033250_1 主要手术填写正确的手术患者归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033250_1 (主要手术填写正确的手术患者归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_surg_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033250_1 (主要手术填写正确的手术患者归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033250_1 (主要手术填写正确的手术患者归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.SURG_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033250_1 (主要手术填写正确的手术患者归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_SURG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM cs
ON m.MAHP_ID = cs.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM isu
ON m.MAHP_ID = isu.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(s.SURG_FLAG,
     '98176') AS SURG_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_SURG s
ON b.MAHP_ID = s.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.SURG_FLAG AS SURG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.SURG_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033223_1 手术患者归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_surg_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.SURG_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_SURG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM cs
ON m.MAHP_ID = cs.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM isu
ON m.MAHP_ID = isu.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(s.SURG_FLAG,
     '98176') AS SURG_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_SURG s
ON b.MAHP_ID = s.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.SURG_FLAG AS SURG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.SURG_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033251_1 主要手术编码正确的手术患者归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033251_1 (主要手术编码正确的手术患者归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_surg_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033251_1 (主要手术编码正确的手术患者归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033251_1 (主要手术编码正确的手术患者归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.SURG_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033251_1 (主要手术编码正确的手术患者归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_SURG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM cs
ON m.MAHP_ID = cs.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM isu
ON m.MAHP_ID = isu.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(s.SURG_FLAG,
     '98176') AS SURG_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_SURG s
ON b.MAHP_ID = s.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.SURG_FLAG AS SURG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.SURG_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033223_1 手术患者归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_surg_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.SURGERY_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.SURG_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033223_1 (手术患者归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_clinical_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_CLI_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN o.operation_category_code IN (957347,
     957348)
OR o.operation_category_no IN ('1',
     '2')
OR (
COALESCE(o.operation_category_name,
     '') LIKE '%手术%'
AND COALESCE(o.operation_category_name,
     '') NOT LIKE '%操作%'
)
OR COALESCE(o.operation_category_name,
     '') LIKE '%介入%'
THEN 1
ELSE 0
END AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation o
ON h.MAHP_DMTS_ID = o.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = o.hospital_soid
WHERE
COALESCE(o.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND (o.operation_no IS NOT NULL 
OR o.operation_name IS NOT NULL)
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.IS_SURG_INT AS IS_SURG_INT
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    MAX(c.IS_SURG_INT) AS HAS_SI
FROM TMP_MAHP_QCTAG_ARCHIVE_03_ICD_CAND c
GROUP BY
c.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_03_SURG AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN COALESCE(cs.HAS_SI,
     0) = 1 
OR COALESCE(isu.HAS_SI,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS SURG_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_CLI_SUM cs
ON m.MAHP_ID = cs.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_ICD_SUM isu
ON m.MAHP_ID = isu.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(s.SURG_FLAG,
     '98176') AS SURG_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_03_SURG s
ON b.MAHP_ID = s.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.SURG_FLAG AS SURG_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.SURG_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033252_1 出现不合理复制病历内容的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033252_1 (出现不合理复制病历内容的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cpy_err_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033252_1 (出现不合理复制病历内容的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.CPY_ERR_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033252_1 (出现不合理复制病历内容的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.CPY_ERR_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033252_1 (出现不合理复制病历内容的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_18_HIT AS (
SELECT
    s.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_18_S1 s
UNION
SELECT
s.MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_18_S2 s
UNION
SELECT
s.MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_18_S3 s
UNION
SELECT
s.MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_18_S4 s
UNION
SELECT
s.MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_18_S5 s
),
TMP_MAHP_QCTAG_ARCHIVE_18_CPY AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN h.MAHP_ID IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS CPY_ERR_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_18_HIT h
ON m.MAHP_ID = h.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(cp.CPY_ERR_FLAG,
     '98176') AS CPY_ERR_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_18_CPY cp
ON b.MAHP_ID = cp.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.CPY_ERR_FLAG AS CPY_ERR_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.CPY_ERR_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033253_1 规范签署知情同意书的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033253_1 (规范签署知情同意书的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_ic_sign_comp_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033253_1 (规范签署知情同意书的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.IC_SIGN_COMP_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033253_1 (规范签署知情同意书的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.IC_SIGN_COMP_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033253_1 (规范签署知情同意书的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_19_DOC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    d.encounter_id AS ENCOUNTER_ID,
    d.hospital_soid AS HOSPITAL_SOID_SRC,
    d.inp_emr_set_id AS DOC_ID,
    d.inp_emr_record_id AS RECORD_ID,
    r.inp_emr_content_id AS CONTENT_ID,
    r.submit_by AS HIST_SUBMIT_BY,
    r.withdrawn_at AS WITHDRAWN_AT,
    CASE
WHEN d.emr_document_concept_id = 399001316 
THEN 1
WHEN d.emr_document_concept_id = 399001318 
THEN 2
WHEN d.emr_document_concept_id = 399001320 
THEN 3
WHEN d.emr_document_concept_id = 399001322 
THEN 4
WHEN d.emr_document_concept_id = 399001324 
THEN 5
ELSE 6
END AS CONSENT_KIND
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_emr_set d
ON m.MAHP_ID_SRC = d.encounter_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_record r
ON r.inp_emr_record_id = d.inp_emr_record_id
AND r.hospital_soid = d.hospital_soid
AND r.is_del = 0
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.inp_emr_status IS NULL 
OR d.inp_emr_status <> 960076)
AND (
d.emr_document_concept_id IN (399001316,
     399001318,
     399001320,
     399001322,
     399001324,
     399001326)
OR d.mrt_type_code = 399303382
)
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_PAT_CA_CAND AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.DOC_ID AS DOC_ID,
    d.RECORD_ID AS RECORD_ID,
    x.sign_status AS SIGN_STATUS,
    x.signed_at AS SIGNED_AT,
    ROW_NUMBER() OVER (
PARTITION BY d.MAHP_ID,
     d.DOC_ID,
     d.RECORD_ID,
     x.sign_position
ORDER BY COALESCE(x.modified_at,
     x.created_at,
     x.signed_at) DESC NULLS LAST,
     x.emr_patient_ca_record_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.inp_emr_patient_ca_record x
ON x.inp_emr_set_id = d.DOC_ID
AND x.inp_emr_record_id = d.RECORD_ID
AND x.encounter_id = d.ENCOUNTER_ID
AND x.hospital_soid = d.HOSPITAL_SOID_SRC
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_19_PAT_CA AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.DOC_ID AS DOC_ID,
    c.RECORD_ID AS RECORD_ID,
    MAX(
CASE 
WHEN c.SIGN_STATUS = 399687439 
THEN 1 
ELSE 0 
END) AS PAT_CA_SIGNED,
    MIN(
CASE 
WHEN c.SIGN_STATUS = 399687439 
AND c.SIGNED_AT IS NOT NULL 
THEN c.SIGNED_AT 
END) AS PAT_CA_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_19_PAT_CA_CAND c
WHERE
c.RN = 1
GROUP BY
c.MAHP_ID,
c.DOC_ID,
c.RECORD_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_BODY AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.DOC_ID AS DOC_ID,
    d.RECORD_ID AS RECORD_ID,
    MAX(
CASE
WHEN e.inp_emr_data_element_win_id IN ('399556072',
     '399660559',
     '399576275')
AND LENGTH(TRIM(LEFT(COALESCE(e.inp_emr_data_element_value,
     ''),
     40))) > 0 
THEN 1
ELSE 0
END) AS HAS_PAT_BODY_SIGN,
    MAX(
CASE
WHEN e.inp_emr_data_element_win_id IN ('399660558',
     '399336355',
     '399336333')
AND e.data_element_value_date IS NOT NULL 
THEN 1
ELSE 0
END) AS HAS_PAT_BODY_DT,
    CASE
WHEN COUNT(DISTINCT 
CASE
WHEN e.inp_emr_data_element_win_id IN ('399660558',
     '399336355',
     '399336333') 
THEN e.data_element_value_date
END) > 0
THEN MIN(
CASE
WHEN e.inp_emr_data_element_win_id IN ('399660558',
     '399336355',
     '399336333') 
THEN e.data_element_value_date
END)
END AS PAT_BODY_AT,
    MAX(
CASE
WHEN e.inp_emr_data_element_win_id IN ('390000225',
     '399556070',
     '399323838',
     '399542293',
     '390000226')
AND LENGTH(TRIM(LEFT(COALESCE(e.inp_emr_data_element_value,
     ''),
     40))) > 0 
THEN 1
ELSE 0
END) AS HAS_DOC_BODY_SIGN,
    MAX(
CASE
WHEN e.inp_emr_data_element_win_id = '399337056'
AND e.data_element_value_date IS NOT NULL 
THEN 1
ELSE 0
END) AS HAS_DOC_BODY_DT,
    CASE
WHEN COUNT(DISTINCT 
CASE
WHEN e.inp_emr_data_element_win_id = '399337056' 
THEN e.data_element_value_date
END) > 0
THEN MIN(
CASE
WHEN e.inp_emr_data_element_win_id = '399337056' 
THEN e.data_element_value_date
END)
END AS DOC_BODY_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.inpatient_emr_section z
ON z.inp_emr_content_id = d.CONTENT_ID
AND z.inp_emr_set_id = d.DOC_ID
AND z.encounter_id = d.ENCOUNTER_ID
AND z.hospital_soid = d.HOSPITAL_SOID_SRC
INNER JOIN ods_win60.inp_emr_section_data_element e
ON e.inp_emr_set_id = z.inp_emr_set_id
AND e.inp_emr_section_id = z.inp_emr_section_id
AND e.encounter_id = z.encounter_id
AND e.hospital_soid = z.hospital_soid
WHERE
COALESCE(z.is_del,
     0) = 0
AND COALESCE(z.lake_del_flag,
     0) = 0
AND COALESCE(e.is_del,
     0) = 0
AND COALESCE(e.lake_del_flag,
     0) = 0
AND e.inp_emr_data_element_win_id IN (
'399556072',
     '399660559',
     '399576275',
'399660558',
     '399336355',
     '399336333',
'390000225',
     '399556070',
     '399323838',
     '399542293',
     '390000226',
'399337056'
)
GROUP BY
d.MAHP_ID,
d.DOC_ID,
d.RECORD_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_DOC_CA_CAND AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.DOC_ID AS DOC_ID,
    d.RECORD_ID AS RECORD_ID,
    x.ca_success_flag AS CA_SUCCESS_FLAG,
    x.ca_action_code AS CA_ACTION_CODE,
    x.submit_by AS SUBMIT_BY,
    x.signed_at AS SIGNED_AT,
    ROW_NUMBER() OVER (
PARTITION BY d.MAHP_ID,
     d.DOC_ID,
     d.RECORD_ID,
     x.submit_by,
     x.data_element_group_no
ORDER BY COALESCE(x.modified_at,
     x.created_at,
     x.signed_at) DESC NULLS LAST,
     x.inp_emr_ca_signature_record_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.inp_emr_ca_signature_record x
ON x.inp_emr_set_id = d.DOC_ID
AND x.inp_emr_record_id = d.RECORD_ID
AND x.encounter_id = d.ENCOUNTER_ID
AND x.hospital_soid = d.HOSPITAL_SOID_SRC
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0
AND x.ca_success_flag IN (1,
     98175)
AND x.submit_by IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_19_DOC_CA AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.DOC_ID AS DOC_ID,
    c.RECORD_ID AS RECORD_ID,
    MAX(
CASE
WHEN c.CA_SUCCESS_FLAG IN (1,
     98175)
AND c.CA_ACTION_CODE IN (399542633,
     399631105,
     399631408)
AND c.SUBMIT_BY IS NOT NULL 
THEN 1
ELSE 0
END) AS DOC_CA_OK,
    MIN(
CASE
WHEN c.CA_SUCCESS_FLAG IN (1,
     98175)
AND c.CA_ACTION_CODE IN (399542633,
     399631105,
     399631408)
AND c.SUBMIT_BY IS NOT NULL 
THEN c.SIGNED_AT
END) AS DOC_CA_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_19_DOC_CA_CAND c
WHERE
c.RN = 1
GROUP BY
c.MAHP_ID,
c.DOC_ID,
c.RECORD_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_ESIGN AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.DOC_ID AS DOC_ID,
    d.RECORD_ID AS RECORD_ID,
    MIN(x.signed_at) AS ESIGN_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.inp_emr_set_esign x
ON x.inp_emr_set_id = d.DOC_ID
AND x.encounter_id = d.ENCOUNTER_ID
AND x.hospital_soid = d.HOSPITAL_SOID_SRC
WHERE
COALESCE(x.is_del,
     0) = 0
AND COALESCE(x.lake_del_flag,
     0) = 0
AND d.WITHDRAWN_AT IS NULL
AND x.es_doctor_id IS NOT NULL
AND x.signed_at IS NOT NULL
AND (d.HIST_SUBMIT_BY IS NULL 
OR d.HIST_SUBMIT_BY = x.es_doctor_id)
GROUP BY
d.MAHP_ID,
d.DOC_ID,
d.RECORD_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_ORD_ITEM AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    d.DOC_ID AS DOC_ID,
    CAST(i.cli_order_item_id AS VARCHAR) AS ORDER_ITEM_NO,
    i.cli_order_item_id AS CLI_ORDER_ITEM_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.inp_order_item_emr_set r
ON r.inp_emr_set_id = d.DOC_ID
AND r.hospital_soid = d.HOSPITAL_SOID_SRC
AND r.is_del = 0
INNER JOIN ods_win60.inp_cli_order_item i
ON i.cli_order_item_id = r.cli_order_item_id
AND i.encounter_id = d.ENCOUNTER_ID
AND i.hospital_soid = d.HOSPITAL_SOID_SRC
AND i.is_del = 0
WHERE
d.CONSENT_KIND = 4
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_EXAM AS (
SELECT
    CASE 
WHEN r.hospital_soid ~ '^[0-9]+$' 
THEN r.hospital_soid::numeric 
END AS HOSPITAL_SOID_SRC,
    TRIM(r.clin_order_item_no) AS ORDER_ITEM_NO,
    MIN(r.sign_at) AS REGISTER_AT
FROM public.medtech_ris_report r
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.clin_order_item_no IS NOT NULL
AND r.sign_at IS NOT NULL
GROUP BY
r.hospital_soid,
TRIM(r.clin_order_item_no)
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_HBOT_RAW AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    s.cycle_inp_exec_plan_status_id AS STATUS_ID,
    s.cli_order_item_id AS CLI_ORDER_ITEM_ID,
    s.node_type_code AS NODE_TYPE_CODE,
    s.valid_flag AS VALID_FLAG,
    s.is_del AS IS_DEL,
    LEFT(COALESCE(s.node_content,
     ''),
     1000) AS NODE_CONTENT,
    s.modified_at AS MODIFIED_AT,
    s.created_at AS CREATED_AT,
    0 AS SRC_PRI
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.cycle_inp_exec_plan_status s
ON s.encounter_id = d.ENCOUNTER_ID
AND s.hospital_soid = d.HOSPITAL_SOID_SRC
AND s.cycle_type_code = 399672824
AND s.is_del = 0
AND s.lake_del_flag = 0
WHERE
d.CONSENT_KIND = 4
UNION ALL
SELECT
d.MAHP_ID,
h.cycle_inp_exec_plan_status_id AS STATUS_ID,
h.cli_order_item_id AS CLI_ORDER_ITEM_ID,
h.node_type_code AS NODE_TYPE_CODE,
h.valid_flag AS VALID_FLAG,
h.is_del AS IS_DEL,
LEFT(COALESCE(h.node_content,
     ''),
     1000) AS NODE_CONTENT,
h.modified_at AS MODIFIED_AT,
h.created_at AS CREATED_AT,
1 AS SRC_PRI
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.cycle_inp_exec_plan_hist h
ON h.encounter_id = d.ENCOUNTER_ID
AND h.hospital_soid = d.HOSPITAL_SOID_SRC
AND h.cycle_type_code = 399672824
AND h.is_del = 0
AND h.lake_del_flag = 0
WHERE
d.CONSENT_KIND = 4
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_HBOT_CAND AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
    r.NODE_TYPE_CODE AS NODE_TYPE_CODE,
    r.VALID_FLAG AS VALID_FLAG,
    r.IS_DEL AS IS_DEL,
    SUBSTRING(
r.NODE_CONTENT 
FROM '"executeStartAt"[[:space:]]*:[[:space:]]*"([0-9]{4}-[0-9]{2}-[0-9]{2}[T ][0-9]{2}:[0-9]{2}:[0-9]{2})'
) AS START_STR,
    ROW_NUMBER() OVER (
PARTITION BY r.MAHP_ID,
     r.STATUS_ID
ORDER BY COALESCE(r.MODIFIED_AT,
     r.CREATED_AT) DESC NULLS LAST,
     r.SRC_PRI ASC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_00_19_HBOT_RAW r
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_HBOT AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
    MIN(
CAST(
TO_TIMESTAMP(REPLACE(c.START_STR,
     'T',
     ' '),
     'YYYY-MM-DD HH24:MI:SS') AS TIMESTAMP
)
) AS HBOT_START_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_19_HBOT_CAND c
WHERE
c.RN = 1
AND c.IS_DEL = 0
AND c.NODE_TYPE_CODE = 399748992
AND c.VALID_FLAG = 98175
AND c.START_STR IS NOT NULL
GROUP BY
c.MAHP_ID,
c.CLI_ORDER_ITEM_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_SPECIAL_LINK AS (
SELECT
    o.MAHP_ID AS MAHP_ID,
    o.DOC_ID AS DOC_ID,
    CASE
WHEN e.ORDER_ITEM_NO IS NOT NULL 
OR h.CLI_ORDER_ITEM_ID IS NOT NULL 
THEN 1
ELSE 0
END AS TARGET_LINKED,
    COALESCE(e.REGISTER_AT,
     h.HBOT_START_AT) AS START_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_19_ORD_ITEM o
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_19_EXAM e
ON e.HOSPITAL_SOID_SRC = o.HOSPITAL_SOID_SRC
AND e.ORDER_ITEM_NO = o.ORDER_ITEM_NO
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_19_HBOT h
ON h.MAHP_ID = o.MAHP_ID
AND h.CLI_ORDER_ITEM_ID = o.CLI_ORDER_ITEM_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_LINK AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    d.DOC_ID AS DOC_ID,
    CASE
WHEN p.cli_order_item_id IS NOT NULL 
OR f.cli_order_item_id IS NOT NULL 
THEN 1
ELSE 0
END AS TARGET_LINKED,
    CASE
WHEN d.CONSENT_KIND = 1 
THEN COALESCE(f.surgery_start_at,
     p.surgery_start_at)
ELSE f.anesthesia_start_at
END AS START_AT,
    CASE
WHEN d.CONSENT_KIND = 1
AND f.surgery_start_at IS NOT NULL
AND p.surgery_start_at IS NOT NULL
AND f.surgery_start_at <> p.surgery_start_at 
THEN 1
ELSE 0
END AS START_CONFLICT
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.inp_emr_surgery_record r
ON r.inp_emr_set_id = d.DOC_ID
AND r.encounter_id = d.ENCOUNTER_ID
AND r.hospital_soid = d.HOSPITAL_SOID_SRC
AND r.is_del = 0
LEFT JOIN ods_win60.inp_surgical_plan p
ON p.cli_order_item_id = r.order_item_id
AND p.encounter_id = d.ENCOUNTER_ID
AND p.hospital_soid = d.HOSPITAL_SOID_SRC
AND p.is_del = 0

CASE 
WHEN r.order_id IS NULL 
THEN p.cli_order_id 
ELSE r.order_id 
END
LEFT JOIN ods_win60.inp_surgical_feedback f
ON f.cli_order_item_id = r.order_item_id
AND f.encounter_id = d.ENCOUNTER_ID
AND f.hospital_soid = d.HOSPITAL_SOID_SRC
AND f.is_del = 0

CASE 
WHEN r.order_id IS NULL 
THEN f.cli_order_id 
ELSE r.order_id 
END
WHERE
d.CONSENT_KIND IN (1,
     2)
UNION ALL
SELECT
b.MAHP_ID,
b.DOC_ID,
b.TARGET_LINKED,
b.START_AT,
0 AS START_CONFLICT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_19_BLOOD b
UNION ALL
SELECT
e.MAHP_ID,
e.DOC_ID,
e.TARGET_LINKED,
e.START_AT,
0 AS START_CONFLICT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_19_SPECIAL_LINK e
UNION ALL
SELECT
b.MAHP_ID,
b.DOC_ID,
b.TARGET_LINKED,
b.START_AT,
0 AS START_CONFLICT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_19_BLOOD2 b
),
TMP_MAHP_QCTAG_ARCHIVE_19_TRT_DOC AS (
SELECT
    l.MAHP_ID AS MAHP_ID,
    l.DOC_ID AS DOC_ID,
    MAX(l.TARGET_LINKED) AS DOC_TARGET_LINKED,
    MAX(
CASE
WHEN l.START_AT IS NULL 
OR l.TARGET_LINKED = 0 
OR l.START_CONFLICT = 1 
THEN 1
ELSE 0
END) AS DOC_TIME_UNRESOLVED,
    MIN(l.START_AT) AS DOC_START_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_19_LINK l
GROUP BY
l.MAHP_ID,
l.DOC_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_19_ENC_RAW AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    1 AS CONSENT_KIND,
    MIN(f.surgery_start_at) AS START_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.inp_surgical_feedback f
ON f.encounter_id = d.ENCOUNTER_ID
AND f.hospital_soid = d.HOSPITAL_SOID_SRC
AND f.is_del = 0
WHERE
d.CONSENT_KIND = 1
AND f.surgery_start_at IS NOT NULL
GROUP BY
d.MAHP_ID
UNION ALL
SELECT
d.MAHP_ID,
1 AS CONSENT_KIND,
MIN(p.surgery_start_at) AS START_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.inp_surgical_plan p
ON p.encounter_id = d.ENCOUNTER_ID
AND p.hospital_soid = d.HOSPITAL_SOID_SRC
AND p.is_del = 0
WHERE
d.CONSENT_KIND = 1
AND p.surgery_start_at IS NOT NULL
GROUP BY
d.MAHP_ID
UNION ALL
SELECT
d.MAHP_ID,
2 AS CONSENT_KIND,
MIN(f.anesthesia_start_at) AS START_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.inp_surgical_feedback f
ON f.encounter_id = d.ENCOUNTER_ID
AND f.hospital_soid = d.HOSPITAL_SOID_SRC
AND f.is_del = 0
WHERE
d.CONSENT_KIND = 2
AND f.anesthesia_start_at IS NOT NULL
GROUP BY
d.MAHP_ID
UNION ALL
SELECT
d.MAHP_ID,
3 AS CONSENT_KIND,
MIN(n.transfused_at) AS START_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
INNER JOIN ods_win60.nis_mobile_blood_exe n
ON n.encounter_id = d.ENCOUNTER_ID
AND n.hospital_soid = d.HOSPITAL_SOID_SRC
AND n.is_del = 0
WHERE
d.CONSENT_KIND = 3
AND n.mobile_blood_exe_status IN (399572811,
     399572812,
     399572813,
     399625615,
     399826636)
AND n.transfused_at IS NOT NULL
GROUP BY
d.MAHP_ID
UNION ALL
SELECT
h.MAHP_ID,
4 AS CONSENT_KIND,
MIN(h.HBOT_START_AT) AS START_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_19_HBOT h
WHERE
h.HBOT_START_AT IS NOT NULL
GROUP BY
h.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_19_TRT_ENC AS (
SELECT
    r.MAHP_ID AS MAHP_ID,
    r.CONSENT_KIND AS CONSENT_KIND,
    MIN(r.START_AT) AS ENC_START_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_19_ENC_RAW r
GROUP BY
r.MAHP_ID,
r.CONSENT_KIND
),
TMP_MAHP_QCTAG_ARCHIVE_19_DOC_EVAL AS (
SELECT
    d.MAHP_ID AS MAHP_ID,
    CASE
WHEN (
COALESCE(pc.PAT_CA_SIGNED,
     0) = 1
OR COALESCE(bs.HAS_PAT_BODY_SIGN,
     0) = 1
OR COALESCE(bs.HAS_PAT_BODY_DT,
     0) = 1
)
AND (
COALESCE(dc.DOC_CA_OK,
     0) = 1
OR de.ESIGN_AT IS NOT NULL
OR COALESCE(bs.HAS_DOC_BODY_SIGN,
     0) = 1
OR COALESCE(bs.HAS_DOC_BODY_DT,
     0) = 1
)
THEN
CASE
WHEN d.CONSENT_KIND IN (5,
     6) 
THEN 1
WHEN COALESCE(pc.PAT_CA_AT,
     bs.PAT_BODY_AT) IS NOT NULL
AND COALESCE(dc.DOC_CA_AT,
     de.ESIGN_AT,
     bs.DOC_BODY_AT) IS NOT NULL
AND (
(
td.DOC_TARGET_LINKED = 1
AND td.DOC_TIME_UNRESOLVED = 0
AND COALESCE(pc.PAT_CA_AT,
     bs.PAT_BODY_AT) < td.DOC_START_AT
AND COALESCE(dc.DOC_CA_AT,
     de.ESIGN_AT,
     bs.DOC_BODY_AT) < td.DOC_START_AT
)
OR (
td.DOC_ID IS NULL
AND te.ENC_START_AT IS NOT NULL
AND COALESCE(pc.PAT_CA_AT,
     bs.PAT_BODY_AT) < te.ENC_START_AT
AND COALESCE(dc.DOC_CA_AT,
     de.ESIGN_AT,
     bs.DOC_BODY_AT) < te.ENC_START_AT
)
) 
THEN 1
ELSE 0
END
ELSE 0
END AS PASS_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_19_PAT_CA pc
ON pc.MAHP_ID = d.MAHP_ID
AND pc.DOC_ID = d.DOC_ID
AND pc.RECORD_ID = d.RECORD_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_19_DOC_CA dc
ON dc.MAHP_ID = d.MAHP_ID
AND dc.DOC_ID = d.DOC_ID
AND dc.RECORD_ID = d.RECORD_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_19_ESIGN de
ON de.MAHP_ID = d.MAHP_ID
AND de.DOC_ID = d.DOC_ID
AND de.RECORD_ID = d.RECORD_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_19_BODY bs
ON bs.MAHP_ID = d.MAHP_ID
AND bs.DOC_ID = d.DOC_ID
AND bs.RECORD_ID = d.RECORD_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_19_TRT_DOC td
ON td.MAHP_ID = d.MAHP_ID
AND td.DOC_ID = d.DOC_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_19_TRT_ENC te
ON te.MAHP_ID = d.MAHP_ID
AND te.CONSENT_KIND = d.CONSENT_KIND
),
TMP_MAHP_QCTAG_ARCHIVE_19_ENC AS (
SELECT
    e.MAHP_ID AS MAHP_ID,
    MIN(e.PASS_FLAG) AS ENC_PASS_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC_EVAL e
GROUP BY
e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_19_IC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN e.ENC_PASS_FLAG = 1 
THEN '98175' 
ELSE '98176' 
END AS IC_SIGN_COMP_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_19_ENC e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ic.IC_SIGN_COMP_FLAG,
     '98176') AS IC_SIGN_COMP_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_19_IC ic
ON b.MAHP_ID = ic.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IC_SIGN_COMP_FLAG AS IC_SIGN_COMP_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IC_SIGN_COMP_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033254_1 存在知情同意书签署的归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033254_1 (存在知情同意书签署的归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_ic_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033254_1 (存在知情同意书签署的归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.IC_EXISTS_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033254_1 (存在知情同意书签署的归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.IC_SIGN_EXISTS_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033254_1 (存在知情同意书签署的归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_19_DOC AS (
SELECT
    m.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_emr_set d
ON m.MAHP_ID_SRC = d.encounter_id
AND m.HOSPITAL_SOID_SRC = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND (d.inp_emr_status IS NULL 
OR d.inp_emr_status <> 960076)
AND (
d.emr_document_concept_id IN (399001316,
     399001318,
     399001320,
     399001322,
     399001324,
     399001326)
OR d.mrt_type_code = 399303382
)
),
TMP_MAHP_QCTAG_ARCHIVE_19_DOC_EVAL AS (
SELECT
    d.MAHP_ID AS MAHP_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC d
),
TMP_MAHP_QCTAG_ARCHIVE_19_ENC AS (
SELECT
    e.MAHP_ID AS MAHP_ID,
    COUNT(*) AS CONSENT_DOC_CNT
FROM TMP_MAHP_QCTAG_ARCHIVE_19_DOC_EVAL e
GROUP BY
e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_19_IC AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE 
WHEN e.CONSENT_DOC_CNT > 0 
THEN '98175' 
ELSE '98176' 
END AS IC_SIGN_EXISTS_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_19_ENC e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ic.IC_SIGN_EXISTS_FLAG,
     '98176') AS IC_SIGN_EXISTS_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_19_IC ic
ON b.MAHP_ID = ic.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.IC_SIGN_EXISTS_FLAG AS IC_SIGN_EXISTS_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.IC_SIGN_EXISTS_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033255_1 甲级归档病案数

- 是否补录类：否
- 指标类型：派生指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033255_1 (甲级归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_a_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033255_1 (甲级归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.GRADE_A_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033255_1 (甲级归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.GRADE_A_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033255_1 (甲级归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_15_01_BILL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    q.emr_qc_bill_id AS EMR_QC_BILL_ID,
    q.emr_qc_bill_type_code AS EMR_QC_BILL_TYPE_CODE,
    q.emr_qc_system_record_id AS EMR_QC_SYSTEM_RECORD_ID,
    q.score AS SCORE,
    COALESCE(q.review_at,
     q.sent_at,
     q.modified_at,
     q.created_at) AS EVIDENCE_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.emr_qc_bill q
ON m.MAHP_ID_SRC = q.encounter_id
AND m.HOSPITAL_SOID_SRC = q.hospital_soid
WHERE
COALESCE(q.is_del,
     0) = 0
AND COALESCE(q.lake_del_flag,
     0) = 0
AND (
q.canceled_flag IS NULL
OR q.canceled_flag <> 98175
)
AND (
q.recall_flag IS NULL
OR q.recall_flag <> 98175
)
AND q.emr_qc_bill_type_code IN (399558097,
     399558098,
     399576443,
     399767193)
AND q.status_code IN (399790323,
     399558090)
),
TMP_MAHP_QCTAG_ARCHIVE_15_02_CAND AS (
SELECT
    b.MAHP_ID AS MAHP_ID,
    b.EMR_QC_SYSTEM_RECORD_ID AS EMR_QC_SYSTEM_RECORD_ID,
    b.SCORE AS SCORE,
    ROW_NUMBER() OVER (
PARTITION BY b.MAHP_ID
ORDER BY
CASE
WHEN b.EMR_QC_BILL_TYPE_CODE IN (399558098,
     399576443) 
THEN 0
ELSE 1
END,
b.EVIDENCE_AT DESC NULLS LAST,
b.EMR_QC_BILL_ID DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_15_01_BILL b
),
TMP_MAHP_QCTAG_ARCHIVE_15_03_BILL AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.EMR_QC_SYSTEM_RECORD_ID AS EMR_QC_SYSTEM_RECORD_ID,
    c.SCORE AS SCORE
FROM TMP_MAHP_QCTAG_ARCHIVE_15_02_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_15_04_TOTAL AS (
SELECT
    m.HOSPITAL_SOID_SRC AS HOSPITAL_SOID_SRC,
    s.emr_qc_system_record_id AS EMR_QC_SYSTEM_RECORD_ID,
    CASE
WHEN COUNT(DISTINCT s.sum_score) = 1
AND COUNT(*) = COUNT(s.sum_score) 
THEN MIN(s.sum_score)
END AS TOTAL_SCORE
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_15_03_BILL b
ON m.MAHP_ID = b.MAHP_ID
INNER JOIN ods_win60.emr_qc_system_score s
ON m.HOSPITAL_SOID_SRC = s.hospital_soid
AND s.emr_qc_system_record_id = b.EMR_QC_SYSTEM_RECORD_ID
WHERE
COALESCE(s.is_del,
     0) = 0
GROUP BY
m.HOSPITAL_SOID_SRC,
s.emr_qc_system_record_id
),
TMP_MAHP_QCTAG_ARCHIVE_15_GRADE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN t.TOTAL_SCORE > 0
AND b.SCORE / NULLIF(t.TOTAL_SCORE,
     0) * 100 > 90 
THEN '98175'
ELSE '98176'
END AS GRADE_A_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_15_03_BILL b
ON m.MAHP_ID = b.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_15_04_TOTAL t
ON m.HOSPITAL_SOID_SRC = t.HOSPITAL_SOID_SRC
AND b.EMR_QC_SYSTEM_RECORD_ID = t.EMR_QC_SYSTEM_RECORD_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(gr.GRADE_A_FLAG,
     '98176') AS GRADE_A_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_15_GRADE gr
ON b.MAHP_ID = gr.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.GRADE_A_FLAG AS GRADE_A_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.GRADE_A_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```

## HSI03033217_1 归档病案数

- 是否补录类：否
- 指标类型：原子指标
- fact_table：
- fact_measure：
- 状态：ADS=已生成，DWS=已生成，HDW=已生成，ODS=已生成

### ADS 层计算脚本

```sql
-- ===== ADS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：ads_mahp_mra_d
-- 生成方式：使用 sql_middle 原始口径

select sum(rptd_cnt) molecule_value from ads_mahp_mra_d a WHERE time_key between @kssj and @jssj;
```

### DWS 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 表名：DWS_MAHP_MRA_D
-- 度量表达式：从 ADS 计算 SQL 和 ADS 表 source_sql 投影

SELECT SUM(CASE WHEN DWS_MAHP_MRA_D.ARCHIVE_FLAG = 1 THEN 1 ELSE 0 END) DWS_VALUE
FROM ODR60.DWS_MAHP_MRA_D DWS_MAHP_MRA_D
LEFT JOIN ODR60.DWS_INP_ENCOUNTER_D DWS_INP_ENCOUNTER_D
    ON CAST(DWS_MAHP_MRA_D.HOSP_SCOPE_SOID AS varchar) = CAST(DWS_INP_ENCOUNTER_D.HOSP_SCOPE_SOID AS varchar)
   AND DWS_MAHP_MRA_D.ENCOUNTER_ID = DWS_INP_ENCOUNTER_D.ENCOUNTER_ID
   AND DWS_INP_ENCOUNTER_D.IS_DEL = 0
WHERE DWS_MAHP_MRA_D.IS_DEL = 0 AND DWS_MAHP_MRA_D.DISCHARGED_AT IS NOT NULL
  AND DWS_MAHP_MRA_D.DISCHARGED_AT BETWEEN @kssj AND @jssj;
```

### HDW 层计算脚本

```sql
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从 DWS 表 DWS_MAHP_MRA_D 的 source_sql 反推
-- 生成方式：复用 DWS source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

SELECT SUM(CASE WHEN MAHP_QCTAG_ARCHIVE.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) HDW_VALUE
FROM MAHP_QCTAG_ARCHIVE MAHP_QCTAG_ARCHIVE
LEFT JOIN INP_RECORD INP_RECORD ON MAHP_QCTAG_ARCHIVE.ENCOUNTER_ID=INP_RECORD.ENCOUNTER_ID
  WHERE MAHP_QCTAG_ARCHIVE.IS_DEL = 0
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT IS NOT NULL
  AND MAHP_QCTAG_ARCHIVE.DISCHARGE_AT BETWEEN @kssj AND @jssj
```

### ODS 层计算脚本

```sql
-- ===== ODS 层计算 SQL =====
-- 指标：HSI03033217_1 (归档病案数)
-- 数据来源：从旧 DataFactory 子作业 MAHP_QCTAG_ARCHIVE 的 SQL 脚本反推
-- 生成方式：复用 HDW source_sql 的真实 FROM/JOIN/WHERE，仅替换 SELECT 指标表达式

WITH TMP_MAHP_QCTAG_ARCHIVE_CHG AS (
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
WHERE hm.encounter_id IS NOT NULL

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.outpatient_encounter t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_rhb_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.pl_biz_sys_archive t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_participant t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_patient_enc_diagnosis t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report t

UNION ALL
SELECT
CASE 
WHEN t.encounter_id ~ '^[0-9]+$' 
THEN t.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN t.hospital_soid ~ '^[0-9]+$' 
THEN t.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_cli_order_item t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_set t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_content t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_section t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_emr_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_section_data_element t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_esign t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_ca_signature_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_patient_ca_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_quote_cli_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_set_clinical_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery_record t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_plan t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_emr_surgery t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inp_surgical_feedback t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.chart_main t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.inpatient_bill_detail t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.nis_mobile_blood_exe t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.emr_qc_bill t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.exec_order t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_hist t

UNION ALL
SELECT t.encounter_id,
     t.hospital_soid 
FROM ods_win60.cycle_inp_exec_plan_status t

UNION ALL
SELECT
    hm.encounter_id AS ENCOUNTER_ID,
    hm.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_patient x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_clinical_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT hm.encounter_id,
     hm.hospital_soid
FROM ods_win60.mahp_dmts_main hm
INNER JOIN ods_win60.mahp_dmts_icd_operation x
ON x.mahp_dmts_id = hm.mahp_dmts_id
AND x.hospital_soid = hm.hospital_soid

UNION ALL
SELECT
    rhb2.encounter_id AS ENCOUNTER_ID,
    rhb2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inpatient_rhb_record rhb2
INNER JOIN ods_win60.inpatient_emr_archive ea1
ON ea1.inp_emr_archive_id = rhb2.current_inp_emr_archive_id
AND ea1.hospital_soid = rhb2.hospital_soid


UNION ALL
SELECT pl2.encounter_id,
     pl2.hospital_soid
FROM ods_win60.pl_main pl2
INNER JOIN ods_win60.pl_archive pa1
ON pa1.pl_main_id = pl2.pl_main_id
AND pa1.hospital_soid = pl2.hospital_soid


UNION ALL
SELECT ipa2.encounter_id,
     ipa2.hospital_soid
FROM ods_win60.inpatient_participant ipa2
INNER JOIN ods_win60.employee_info emp1
ON emp1.employee_id = ipa2.employee_id
AND emp1.hospital_soid = ipa2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr2.encounter_id ~ '^[0-9]+$' 
THEN mr2.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr2.hospital_soid ~ '^[0-9]+$' 
THEN mr2.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr2
INNER JOIN public.medtech_ris_report_result mrr1
ON mrr1.medtech_rpt_id = mr2.medtech_rpt_id
AND mrr1.hospital_soid = mr2.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr3.encounter_id ~ '^[0-9]+$' 
THEN mr3.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr3.hospital_soid ~ '^[0-9]+$' 
THEN mr3.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_mis_report mr3
INNER JOIN public.medtech_mis_report_result mis1
ON mis1.medtech_rpt_id = mr3.medtech_rpt_id
AND mis1.hospital_soid = mr3.hospital_soid


UNION ALL
SELECT
CASE 
WHEN mr4.encounter_id ~ '^[0-9]+$' 
THEN mr4.encounter_id::numeric 
END AS encounter_id,
CASE 
WHEN mr4.hospital_soid ~ '^[0-9]+$' 
THEN mr4.hospital_soid::numeric 
END AS hospital_soid
FROM public.medtech_ris_report mr4
INNER JOIN public.medtech_ris_rpt_x_clin_order mro1
ON mro1.medtech_rpt_id = mr4.medtech_rpt_id
AND mro1.hospital_soid = mr4.hospital_soid


UNION ALL
SELECT ci2.encounter_id,
     ci2.hospital_soid
FROM ods_win60.inp_cli_order_item ci2
INNER JOIN ods_win60.exec_order_item eoi1
ON eoi1.cli_order_item_id = ci2.cli_order_item_id
AND eoi1.hospital_soid = ci2.hospital_soid


UNION ALL
SELECT ci3.encounter_id,
     ci3.hospital_soid
FROM ods_win60.inp_cli_order_item ci3
INNER JOIN ods_win60.exec_order_item eoi2
ON eoi2.cli_order_item_id = ci3.cli_order_item_id
AND eoi2.hospital_soid = ci3.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr1
ON epr1.exec_order_item_id = eoi2.exec_order_item_id
AND epr1.hospital_soid = eoi2.hospital_soid



UNION ALL
SELECT ci4.encounter_id,
     ci4.hospital_soid
FROM ods_win60.inp_cli_order_item ci4
INNER JOIN ods_win60.exec_order_item eoi3
ON eoi3.cli_order_item_id = ci4.cli_order_item_id
AND eoi3.hospital_soid = ci4.hospital_soid
INNER JOIN ods_win60.exec_plan_result epr2
ON epr2.exec_order_item_id = eoi3.exec_order_item_id
AND epr2.hospital_soid = eoi3.hospital_soid
INNER JOIN ods_win60.exec_action_record ear1
ON ear1.exec_action_record_id = epr2.exec_action_record_id
AND ear1.hospital_soid = epr2.hospital_soid




UNION ALL
SELECT ci5.encounter_id,
     ci5.hospital_soid
FROM ods_win60.inp_cli_order_item ci5
INNER JOIN ods_win60.exec_order_item eoi4
ON eoi4.cli_order_item_id = ci5.cli_order_item_id
AND eoi4.hospital_soid = ci5.hospital_soid
INNER JOIN ods_win60.medicine_detail md1
ON md1.medicine_id = eoi4.medicine_id
AND md1.hospital_soid = eoi4.hospital_soid



UNION ALL
SELECT
    co2.encounter_id AS ENCOUNTER_ID,
    co2.hospital_soid AS HOSPITAL_SOID
FROM ods_win60.inp_cli_order co2
INNER JOIN ods_win60.onc_treatment_order oto1
ON oto1.cli_order_id = co2.cli_order_id
AND oto1.hospital_soid = co2.hospital_soid


UNION ALL
SELECT co3.encounter_id,
     co3.hospital_soid
FROM ods_win60.inp_cli_order co3
INNER JOIN ods_win60.onc_treatment_order oto2
ON oto2.cli_order_id = co3.cli_order_id
AND oto2.hospital_soid = co3.hospital_soid
INNER JOIN ods_win60.onc_treatment_order_item oti1
ON oti1.onc_treatment_order_id = oto2.onc_treatment_order_id
AND oti1.hospital_soid = oto2.hospital_soid



UNION ALL
SELECT ci6.encounter_id,
     ci6.hospital_soid
FROM ods_win60.inp_cli_order_item ci6
INNER JOIN ods_win60.inp_pathology_order_item_sp pos1
ON pos1.cli_order_item_id = ci6.cli_order_item_id
AND pos1.hospital_soid = ci6.hospital_soid


UNION ALL
SELECT ci7.encounter_id,
     ci7.hospital_soid
FROM ods_win60.inp_cli_order_item ci7
INNER JOIN ods_win60.inp_order_item_emr_set oie1
ON oie1.cli_order_item_id = ci7.cli_order_item_id
AND oie1.hospital_soid = ci7.hospital_soid


UNION ALL
SELECT ibd2.encounter_id,
     ibd2.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd2
INNER JOIN ods_win60.inp_bill_detail_device ibdd1
ON ibdd1.inpatient_bill_detail_id = ibd2.inpatient_bill_detail_id
AND ibdd1.hospital_soid = ibd2.hospital_soid


UNION ALL
SELECT ibd3.encounter_id,
     ibd3.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd3
INNER JOIN ods_win60.charging_item chg1
ON chg1.charging_item_id = ibd3.billing_resource_id
AND chg1.hospital_soid = ibd3.hospital_soid


UNION ALL
SELECT ibd4.encounter_id,
     ibd4.hospital_soid
FROM ods_win60.inpatient_bill_detail ibd4
INNER JOIN ods_win60.charging_item_category chc1
ON chc1.charging_item_category_id = ibd4.charging_item_category_id
AND chc1.hospital_soid = ibd4.hospital_soid


UNION ALL
SELECT qcb2.encounter_id,
     qcb2.hospital_soid
FROM ods_win60.emr_qc_bill qcb2
INNER JOIN ods_win60.emr_qc_system_score qcs1
ON qcs1.emr_qc_system_record_id = qcb2.emr_qc_system_record_id
AND qcs1.hospital_soid = qcb2.hospital_soid


),
TMP_MAHP_QCTAG_ARCHIVE_MAIN AS (
SELECT DISTINCT
    CAST(hm.encounter_id AS VARCHAR) AS MAHP_ID,
    hm.encounter_id AS MAHP_ID_SRC,
    hm.hospital_soid AS HOSPITAL_SOID_SRC
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     HOSPITAL_SOID
FROM TMP_MAHP_QCTAG_ARCHIVE_CHG
) c
INNER JOIN ods_win60.mahp_dmts_main hm
ON hm.encounter_id = c.ENCOUNTER_ID
AND hm.hospital_soid = c.HOSPITAL_SOID
WHERE hm.encounter_id IS NOT NULL
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    hm.mahp_dmts_id AS MAHP_DMTS_ID,
    COALESCE(hm.discharged_at,
     hm.discharged_date) AS DISCHARGED_AT,
    ROW_NUMBER() OVER (
PARTITION BY m.MAHP_ID
ORDER BY hm.modified_at DESC NULLS LAST,
     hm.mahp_dmts_id DESC
) AS RN
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.mahp_dmts_main hm
ON m.MAHP_ID_SRC = hm.encounter_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
WHERE
COALESCE(hm.is_del,
     0) = 0
AND COALESCE(hm.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_HM AS (
SELECT
    c.MAHP_ID AS MAHP_ID,
    c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
    c.DISCHARGED_AT AS DISCHARGED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_HM_CAND c
WHERE
c.RN = 1
),
TMP_MAHP_QCTAG_ARCHIVE_01_BASE AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    COALESCE(ie.discharged_from_hospital_at,
     h.DISCHARGED_AT) AS DISCHARGE_AT,
    CASE
WHEN COALESCE(hm.lake_del_flag,
     0) = 0 
THEN 0
ELSE 1
END AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN TMP_MAHP_QCTAG_ARCHIVE_00_HM h
ON m.MAHP_ID = h.MAHP_ID
INNER JOIN ods_win60.mahp_dmts_main hm
ON h.MAHP_DMTS_ID = hm.mahp_dmts_id
AND m.HOSPITAL_SOID_SRC = hm.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.MAHP_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
AND ie.is_del = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    MIN(COALESCE(a.pl_archive_end_at,
     a.pl_archive_begin_at)) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.pl_main p
ON m.MAHP_ID_SRC = p.encounter_id
AND m.HOSPITAL_SOID_SRC = p.hospital_soid
INNER JOIN ods_win60.pl_archive a
ON p.pl_main_id = a.pl_main_id
AND p.hospital_soid = a.hospital_soid
WHERE
COALESCE(p.is_del,
     0) = 0
AND COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(a.is_del,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND p.pl_archive_status = 1
AND a.pl_archive_status = 1
AND a.pl_archive_type_code IN (0,
     3)
GROUP BY
m.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    rhb.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(rhb.inp_rhb_record_id AS VARCHAR) AS INP_RHB_RECORD_ID
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
INNER JOIN ods_win60.inpatient_rhb_record rhb
ON m.MAHP_ID_SRC = rhb.encounter_id
AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid
WHERE
COALESCE(rhb.is_del,
     0) = 0
AND COALESCE(rhb.lake_del_flag,
     0) = 0
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR AS (
SELECT
    t.MAHP_ID AS MAHP_ID,
    MIN(ea.inp_emr_archived_at) AS ARCHIVED_AT
FROM TMP_MAHP_QCTAG_ARCHIVE_00_RHB_TEXT t
INNER JOIN ods_win60.inpatient_emr_archive ea
ON t.INP_RHB_RECORD_ID = ea.inp_rhb_record_id
AND t.HOSPITAL_SOID_SRC = ea.hospital_soid
WHERE
COALESCE(ea.is_del,
     0) = 0
AND COALESCE(ea.lake_del_flag,
     0) = 0
AND ea.inp_emr_archive_status = 98175
AND COALESCE(ea.cancel_archive_flag,
     0) = 0
GROUP BY
t.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_00_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN p.ARCHIVED_AT IS NULL 
THEN e.ARCHIVED_AT
WHEN e.ARCHIVED_AT IS NULL 
THEN p.ARCHIVED_AT
WHEN p.ARCHIVED_AT <= e.ARCHIVED_AT 
THEN p.ARCHIVED_AT
ELSE e.ARCHIVED_AT
END AS ARCHIVED_AT,
    CASE
WHEN p.ARCHIVED_AT IS NOT NULL 
OR e.ARCHIVED_AT IS NOT NULL 
THEN 1
ELSE 0
END AS IS_ARCHIVED
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_PL p
ON m.MAHP_ID = p.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH_EMR e
ON m.MAHP_ID = e.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_13_ARCH AS (
SELECT
    m.MAHP_ID AS MAHP_ID,
    CASE
WHEN d.MAHP_ID IS NOT NULL
AND COALESCE(a.IS_ARCHIVED,
     0) = 1
AND a.ARCHIVED_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS ARCHIVE_FLAG
FROM TMP_MAHP_QCTAG_ARCHIVE_MAIN m
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_04_DAY d
ON m.MAHP_ID = d.MAHP_ID
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_00_ARCH a
ON m.MAHP_ID = a.MAHP_ID
),
TMP_MAHP_QCTAG_ARCHIVE_99_FINAL AS (
SELECT
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(ar.ARCHIVE_FLAG,
     '98176') AS ARCHIVE_FLAG,
    b.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_01_BASE b
LEFT JOIN TMP_MAHP_QCTAG_ARCHIVE_13_ARCH ar
ON b.MAHP_ID = ar.MAHP_ID
),
TARGET_ROWS AS (
SELECT
    f.DISCHARGE_AT AS DISCHARGE_AT,
    f.ARCHIVE_FLAG AS ARCHIVE_FLAG,
    f.IS_DEL AS IS_DEL
FROM TMP_MAHP_QCTAG_ARCHIVE_99_FINAL f
)
SELECT SUM(CASE WHEN TARGET_ROWS.ARCHIVE_FLAG = '98175' THEN 1 ELSE 0 END) ODS_VALUE
FROM TARGET_ROWS TARGET_ROWS
  WHERE TARGET_ROWS.IS_DEL = 0
  AND TARGET_ROWS.DISCHARGE_AT IS NOT NULL
  AND TARGET_ROWS.DISCHARGE_AT BETWEEN @kssj AND @jssj;
```
