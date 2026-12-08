-- ============================================================
-- NIS_QCTAG_NURS_EXEC 护理专项_住院医嘱执行 HDW 抽取脚本
-- 目标表: public.nis_qctag_nurs_exec
-- 主键: nis_nurs_exec_id, sys_soid, hosp_scope_soid
-- 数据源: ods_win60.NIS_MOBILE_EXE / EXEC_PLAN / INP_CLI_ORDER / INP_CLI_ORDER_ITEM
--         / INPATIENT_ENCOUNTER / INPATIENT_BILL_DETAIL / NIS_INSPECTION
--         / NST_ENCOUNTER / NIS_CATHETER / ORGANIZATION / EMPLOYEE_INFO
-- 规则: 主临时表捕获增量(lake_modified_at >= ${TIMESTAMP})；flag 98175=是/98176=否；
--       护理等级取执行时点前最近评估；导管按在管判定；PVA 排除 PICC/CVC/中心静脉。
--       关联键统一使用源表数值类型，输出目标时再转 varchar。
-- ============================================================
-- ========== 01 主键增量捕获 ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_nurs_exec_main;

CREATE TABLE tmp.tmp_nis_qctag_nurs_exec_main
(
    nis_nurs_exec_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64),
    source_exec_plan_id numeric
);

INSERT INTO tmp.tmp_nis_qctag_nurs_exec_main
(
    nis_nurs_exec_id,
    sys_soid,
    hosp_scope_soid,
    source_exec_plan_id
)
SELECT DISTINCT
    P.EXEC_PLAN_ID::varchar AS nis_nurs_exec_id,
    'WIN60' AS sys_soid,
    org.id AS hosp_scope_soid,
    P.EXEC_PLAN_ID AS source_exec_plan_id
FROM ods_win60.NIS_MOBILE_EXE E
INNER JOIN ods_win60.EXEC_PLAN P
    ON E.NIS_MOBILE_EXE_ID = P.EXEC_PLAN_ID
    AND P.IS_DEL = 0
LEFT JOIN public.basedata_organization org
    ON CAST(E.HOSPITAL_SOID AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE E.lake_modified_at >= ${TIMESTAMP}
   OR P.lake_modified_at >= ${TIMESTAMP}
;

CREATE INDEX idx_tmp_nis_qctag_nurs_exec_main_key ON tmp.tmp_nis_qctag_nurs_exec_main(nis_nurs_exec_id, sys_soid, hosp_scope_soid);

-- ========== 辅助: 增量就诊集合 ==========
DROP TABLE IF EXISTS tmp.tmp_nurs_exec_incremental_encounters;

CREATE TABLE tmp.tmp_nurs_exec_incremental_encounters
(
    encounter_id numeric,
    effective_time timestamp
);

INSERT INTO tmp.tmp_nurs_exec_incremental_encounters
(
    encounter_id,
    effective_time
)
SELECT DISTINCT
    O.ENCOUNTER_ID,
    COALESCE(E.NIS_MOBILE_EXE_AT, O.PRESCRIBED_AT)
FROM ods_win60.NIS_MOBILE_EXE E
INNER JOIN ods_win60.EXEC_PLAN P
    ON E.NIS_MOBILE_EXE_ID = P.EXEC_PLAN_ID
    AND P.IS_DEL = 0
INNER JOIN ods_win60.INP_CLI_ORDER O
    ON P.EXEC_ORDER_ID = O.CLI_ORDER_ID
    AND O.IS_DEL = 0
WHERE E.lake_modified_at >= ${TIMESTAMP}
   OR P.lake_modified_at >= ${TIMESTAMP}
   OR O.lake_modified_at >= ${TIMESTAMP}
;

CREATE INDEX idx_tmp_nurs_exec_inc_enc ON tmp.tmp_nurs_exec_incremental_encounters(encounter_id);

-- ========== 辅助: 护理等级预匹配（执行时点前最近评估） ==========
DROP TABLE IF EXISTS tmp.tmp_nurs_exec_level_matched;

CREATE TABLE tmp.tmp_nurs_exec_level_matched
(
    encounter_id numeric,
    nurs_lv_code varchar(64)
);

INSERT INTO tmp.tmp_nurs_exec_level_matched
(
    encounter_id,
    nurs_lv_code
)
SELECT DISTINCT ON (exec.encounter_id)
    exec.encounter_id,
    insp.NURS_LV_CODE::varchar
FROM tmp.tmp_nurs_exec_incremental_encounters exec
INNER JOIN ods_win60.NIS_INSPECTION insp
    ON insp.ENCOUNTER_ID = exec.encounter_id
    AND insp.IS_DEL = 0
    AND insp.INSPECTED_AT <= exec.effective_time
ORDER BY exec.encounter_id, insp.INSPECTED_AT DESC
;

CREATE INDEX idx_tmp_nurs_exec_level_matched ON tmp.tmp_nurs_exec_level_matched(encounter_id);

-- ========== 辅助: 患者标签（约束/呼吸机） ==========
DROP TABLE IF EXISTS tmp.tmp_nurs_exec_patient_tags;

CREATE TABLE tmp.tmp_nurs_exec_patient_tags
(
    encounter_id numeric,
    physical_restraint_flag varchar(8),
    ventilator_flag varchar(8)
);

INSERT INTO tmp.tmp_nurs_exec_patient_tags
(
    encounter_id,
    physical_restraint_flag,
    ventilator_flag
)
SELECT
    ne.ENCOUNTER_ID,
    CASE
        WHEN MAX(CASE
            WHEN POSITION('身体约束' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('身体约束' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0
              OR POSITION('约束' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('约束' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0
              OR POSITION('保护性约束' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('保护性约束' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0
              OR POSITION('肢体约束' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('肢体约束' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0
              OR POSITION('手部约束' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('手部约束' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0
              OR POSITION('镇静' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('镇静' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 THEN 1
            ELSE 0
        END) = 1 THEN '98175'
        ELSE '98176'
    END AS physical_restraint_flag,
    CASE
        WHEN MAX(CASE
            WHEN POSITION('呼吸机' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('呼吸机' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0
              OR POSITION('ventilator' IN LOWER(COALESCE(ne.NST_ENCOUNTER_TAGS, ''))) > 0
              OR POSITION('ventilator' IN LOWER(COALESCE(ne.NST_ENCOUNTER_CONTENT, ''))) > 0
              OR POSITION('机械通气' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('机械通气' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0
              OR POSITION('通气支持' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('通气支持' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0
              OR POSITION('气管插管' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('气管插管' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0
              OR POSITION('插管' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('插管' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0
              OR POSITION('气管' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('气管' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0
              OR POSITION('氧疗' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0
              OR POSITION('氧疗' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 THEN 1
            ELSE 0
        END) = 1 THEN '98175'
        ELSE '98176'
    END AS ventilator_flag
FROM ods_win60.NST_ENCOUNTER ne
INNER JOIN tmp.tmp_nurs_exec_incremental_encounters exec
    ON ne.ENCOUNTER_ID = exec.encounter_id
WHERE ne.IS_DEL = 0
GROUP BY ne.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_nurs_exec_patient_tags ON tmp.tmp_nurs_exec_patient_tags(encounter_id);

-- ========== 辅助: 导管数据及类型判定 ==========
DROP TABLE IF EXISTS tmp.tmp_nurs_exec_active_catheter;

CREATE TABLE tmp.tmp_nurs_exec_active_catheter
(
    encounter_id numeric,
    intubated_at timestamp,
    extubated_at timestamp,
    is_cvc integer,
    is_picc integer,
    is_catheter integer,
    is_tracheal_tube integer,
    is_gastro_catheter integer,
    is_gi_tube integer,
    is_pva integer
);

INSERT INTO tmp.tmp_nurs_exec_active_catheter
(
    encounter_id,
    intubated_at,
    extubated_at,
    is_cvc,
    is_picc,
    is_catheter,
    is_tracheal_tube,
    is_gastro_catheter,
    is_gi_tube,
    is_pva
)
SELECT
    c.ENCOUNTER_ID,
    c.INTUBATED_AT,
    c.EXTUBATED_AT,
    CASE
        WHEN UPPER(c.NIS_CATHETER_NAME) LIKE '%CVC%'
          OR POSITION('中心静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('中心静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
          OR POSITION('深静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('深静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
          OR POSITION('锁骨下' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('颈内' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('静脉导管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1
        ELSE 0
    END AS is_cvc,
    CASE
        WHEN UPPER(c.NIS_CATHETER_NAME) LIKE '%PICC%'
          OR UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) LIKE '%PICC%'
          OR POSITION('外周静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('外周植入' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1
        ELSE 0
    END AS is_picc,
    CASE
        WHEN POSITION('导尿' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('导尿' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
          OR POSITION('尿管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('尿管' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
          OR POSITION('Foley' IN UPPER(COALESCE(c.NIS_CATHETER_NAME, ''))) > 0
          OR POSITION('留置尿' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1
        ELSE 0
    END AS is_catheter,
    CASE
        WHEN POSITION('气管插管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('气管插管' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
          OR POSITION('气管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('气管' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
          OR POSITION('插管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('人工气道' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1
        ELSE 0
    END AS is_tracheal_tube,
    CASE
        WHEN POSITION('胃肠' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('胃肠' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
          OR POSITION('胃管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('胃管' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
          OR POSITION('鼻胃管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('鼻饲' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('肠管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1
        ELSE 0
    END AS is_gastro_catheter,
    CASE
        WHEN POSITION('胃肠减压' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('胃肠减压' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
          OR POSITION('减压' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
          OR POSITION('减压管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1
        ELSE 0
    END AS is_gi_tube,
    CASE
        WHEN (
              POSITION('外周静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
              OR POSITION('外周静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
              OR POSITION('留置针' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
              OR POSITION('留置针' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
              OR POSITION('头皮针' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
              OR POSITION('外周' IN COALESCE(c.PRUNCTURE_VEIN_DESC, '')) > 0
              OR UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) LIKE '%PIV%'
              OR UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) LIKE '%PIV%'
            )
            AND UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) NOT LIKE '%PICC%'
            AND UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) NOT LIKE '%PICC%'
            AND UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) NOT LIKE '%CVC%'
            AND UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) NOT LIKE '%CVC%'
            AND POSITION('外周植入' IN COALESCE(c.NIS_CATHETER_NAME, '')) = 0
            AND POSITION('中心静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) = 0
            AND POSITION('中心静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) = 0
            AND POSITION('深静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) = 0
            AND POSITION('深静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) = 0 THEN 1
        ELSE 0
    END AS is_pva
FROM ods_win60.NIS_CATHETER c
INNER JOIN tmp.tmp_nurs_exec_incremental_encounters exec
    ON c.ENCOUNTER_ID = exec.encounter_id
WHERE c.IS_DEL = 0
;

CREATE INDEX idx_tmp_nurs_exec_active_catheter ON tmp.tmp_nurs_exec_active_catheter(encounter_id);

-- ========== 辅助: 导管汇总 ==========
DROP TABLE IF EXISTS tmp.tmp_nurs_exec_catheter_summary;

CREATE TABLE tmp.tmp_nurs_exec_catheter_summary
(
    encounter_id numeric,
    has_cvc integer,
    has_picc integer,
    has_catheter integer,
    has_tracheal_tube integer,
    has_gastro_catheter integer,
    has_gi_tube integer,
    has_pva integer
);

INSERT INTO tmp.tmp_nurs_exec_catheter_summary
(
    encounter_id,
    has_cvc,
    has_picc,
    has_catheter,
    has_tracheal_tube,
    has_gastro_catheter,
    has_gi_tube,
    has_pva
)
SELECT
    encounter_id,
    MAX(is_cvc),
    MAX(is_picc),
    MAX(is_catheter),
    MAX(is_tracheal_tube),
    MAX(is_gastro_catheter),
    MAX(is_gi_tube),
    MAX(is_pva)
FROM tmp.tmp_nurs_exec_active_catheter
GROUP BY encounter_id
;

CREATE INDEX idx_tmp_nurs_exec_catheter_summary ON tmp.tmp_nurs_exec_catheter_summary(encounter_id);

-- ========== 辅助: 收费明细预聚合 ==========
DROP TABLE IF EXISTS tmp.tmp_nurs_exec_bill_amount;

CREATE TABLE tmp.tmp_nurs_exec_bill_amount
(
    exec_plan_id numeric,
    cli_order_item_id numeric,
    retail_qty numeric(9,2),
    retail_amount numeric(16,6)
);

INSERT INTO tmp.tmp_nurs_exec_bill_amount
(
    exec_plan_id,
    cli_order_item_id,
    retail_qty,
    retail_amount
)
SELECT
    bd.EXEC_PLAN_ID,
    bd.CLI_ORDER_ITEM_ID,
    SUM(bd.RETAIL_QTY) AS retail_qty,
    SUM(bd.RETAIL_AMOUNT) AS retail_amount
FROM ods_win60.INPATIENT_BILL_DETAIL bd
INNER JOIN tmp.tmp_nis_qctag_nurs_exec_main m
    ON bd.EXEC_PLAN_ID = m.source_exec_plan_id
WHERE bd.IS_DEL = 0
  AND bd.EXEC_PLAN_ID IS NOT NULL
  AND bd.CLI_ORDER_ITEM_ID IS NOT NULL
GROUP BY bd.EXEC_PLAN_ID, bd.CLI_ORDER_ITEM_ID
;

CREATE INDEX idx_tmp_nurs_exec_bill_amount ON tmp.tmp_nurs_exec_bill_amount(exec_plan_id, cli_order_item_id);

DROP TABLE IF EXISTS tmp.tmp_nurs_exec_bill_resource;

CREATE TABLE tmp.tmp_nurs_exec_bill_resource
(
    exec_plan_id numeric,
    cli_order_item_id numeric,
    billing_resource_id varchar(64),
    billing_resource_no varchar(64),
    billing_resource_name varchar(128),
    billing_resource_unit varchar(64),
    retail_price numeric(16,6)
);

INSERT INTO tmp.tmp_nurs_exec_bill_resource
(
    exec_plan_id,
    cli_order_item_id,
    billing_resource_id,
    billing_resource_no,
    billing_resource_name,
    billing_resource_unit,
    retail_price
)
SELECT DISTINCT ON (bd.EXEC_PLAN_ID, bd.CLI_ORDER_ITEM_ID)
    bd.EXEC_PLAN_ID,
    bd.CLI_ORDER_ITEM_ID,
    bd.BILLING_RESOURCE_ID::varchar,
    bd.BILLING_RESOURCE_NO,
    bd.BILLING_RESOURCE_NAME,
    bd.BILLING_RESOURCE_UNIT,
    bd.RETAIL_PRICE
FROM ods_win60.INPATIENT_BILL_DETAIL bd
INNER JOIN tmp.tmp_nis_qctag_nurs_exec_main m
    ON bd.EXEC_PLAN_ID = m.source_exec_plan_id
WHERE bd.IS_DEL = 0
  AND bd.EXEC_PLAN_ID IS NOT NULL
  AND bd.CLI_ORDER_ITEM_ID IS NOT NULL
ORDER BY bd.EXEC_PLAN_ID, bd.CLI_ORDER_ITEM_ID, bd.MODIFIED_AT DESC NULLS LAST, bd.CREATED_AT DESC NULLS LAST
;

CREATE INDEX idx_tmp_nurs_exec_bill_resource ON tmp.tmp_nurs_exec_bill_resource(exec_plan_id, cli_order_item_id);

-- ========== 01 业务宽表（医嘱项目维度，从 main 驱动） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_nurs_exec_01_base;

CREATE TABLE tmp.tmp_nis_qctag_nurs_exec_01_base
(
    nis_nurs_exec_id varchar(64),
    person_id varchar(64),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    ward_id varchar(64),
    ward_no varchar(32),
    ward_name varchar(64),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    cli_order_id varchar(64),
    cli_order_item_id varchar(64),
    prescribed_at timestamp,
    prescribing_dept_id varchar(64),
    prescribing_dept_no varchar(32),
    prescribing_dept_name varchar(64),
    prescribing_doctor_id varchar(64),
    prescribing_doctor_no varchar(64),
    prescribing_doctor_name varchar(128),
    service_type_code varchar(64),
    service_type_no varchar(64),
    service_type_name varchar(128),
    order_item_content varchar(1024),
    billing_resource_id varchar(64),
    billing_resource_no varchar(64),
    billing_resource_name varchar(128),
    billing_resource_unit varchar(64),
    retail_price numeric(16,6),
    retail_qty numeric(9,2),
    retail_amount numeric(16,6),
    executed_at timestamp,
    exec_nurse_id varchar(64),
    exec_nurse_no varchar(64),
    exec_nurse_name varchar(128),
    quantity numeric(9,2),
    special_care_flag varchar(8),
    level1_care_flag varchar(8),
    level2_care_flag varchar(8),
    level3_care_flag varchar(8),
    physical_restraint_flag varchar(8),
    cvc_flag varchar(8),
    picc_flag varchar(8),
    catheter_flag varchar(8),
    ventilator_flag varchar(8),
    tracheal_tube_flag varchar(8),
    gastro_catheter_flag varchar(8),
    gi_tube_flag varchar(8),
    pva_flag varchar(8),
    current_status varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    sys_data_source varchar(32),
    is_sync varchar(8),
    local_created_at timestamp,
    local_modified_at timestamp,
    source_table_created_at varchar(64),
    local_table_created_at varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_nurs_exec_01_base
(
    nis_nurs_exec_id,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    cli_order_id,
    cli_order_item_id,
    prescribed_at,
    prescribing_dept_id,
    prescribing_dept_no,
    prescribing_dept_name,
    prescribing_doctor_id,
    prescribing_doctor_no,
    prescribing_doctor_name,
    service_type_code,
    service_type_no,
    service_type_name,
    order_item_content,
    billing_resource_id,
    billing_resource_no,
    billing_resource_name,
    billing_resource_unit,
    retail_price,
    retail_qty,
    retail_amount,
    executed_at,
    exec_nurse_id,
    exec_nurse_no,
    exec_nurse_name,
    quantity,
    special_care_flag,
    level1_care_flag,
    level2_care_flag,
    level3_care_flag,
    physical_restraint_flag,
    cvc_flag,
    picc_flag,
    catheter_flag,
    ventilator_flag,
    tracheal_tube_flag,
    gastro_catheter_flag,
    gi_tube_flag,
    pva_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
)
SELECT DISTINCT ON (P.EXEC_PLAN_ID, org.id)
    P.EXEC_PLAN_ID::varchar AS nis_nurs_exec_id,
    IE.PERSON_ID::varchar AS person_id,
    O.ENCOUNTER_ID::varchar AS encounter_id,
    '145235' AS encounter_type_code,
    NULLIF('', '') AS encounter_type_no,
    NULLIF('', '') AS encounter_type_name,
    E.WARD_ID::varchar AS ward_id,
    ward_org.org_no AS ward_no,
    ward_org.org_name AS ward_name,
    E.DEPT_ID::varchar AS dept_id,
    dept_org.org_no AS dept_no,
    dept_org.org_name AS dept_name,
    O.CLI_ORDER_ID::varchar AS cli_order_id,
    I.CLI_ORDER_ITEM_ID::varchar AS cli_order_item_id,
    O.PRESCRIBED_AT AS prescribed_at,
    O.PRESCRIBING_DEPT_ID::varchar AS prescribing_dept_id,
    prescribing_dept.org_no AS prescribing_dept_no,
    prescribing_dept.org_name AS prescribing_dept_name,
    O.PRESCRIBING_DOCTOR_ID::varchar AS prescribing_doctor_id,
    doc.employee_no AS prescribing_doctor_no,
    doc.employee_name AS prescribing_doctor_name,
    I.CS_TYPE_CODE::varchar AS service_type_code,
    I.CS_TYPE_CODE::varchar AS service_type_no,
    NULLIF('', '') AS service_type_name,
    SUBSTR(COALESCE(I.ORDER_ITEM_CONTENT, ''), 1, 1024) AS order_item_content,
    COALESCE(br.billing_resource_id, I.CS_ID::varchar) AS billing_resource_id,
    COALESCE(br.billing_resource_no, I.CS_NO) AS billing_resource_no,
    COALESCE(br.billing_resource_name, I.CS_NAME) AS billing_resource_name,
    COALESCE(br.billing_resource_unit, unit_vs.value_desc) AS billing_resource_unit,
    COALESCE(br.retail_price, I.REF_PRICE) AS retail_price,
    COALESCE(ba.retail_qty, I.PRESCRIBED_QTY) AS retail_qty,
    COALESCE(ba.retail_amount, I.REF_PRICE * I.PRESCRIBED_QTY) AS retail_amount,
    E.NIS_MOBILE_EXE_AT AS executed_at,
    E.NIS_MOBILE_EXE_BY::varchar AS exec_nurse_id,
    nurse.employee_no AS exec_nurse_no,
    nurse.employee_name AS exec_nurse_name,
    CASE WHEN I.PRESCRIBED_QTY IS NOT NULL THEN I.PRESCRIBED_QTY ELSE 1 END AS quantity,
    CASE WHEN nl.nurs_lv_code IN ('64952', '4303920469', '136885', '399543854') THEN '98175' ELSE '98176' END AS special_care_flag,
    CASE WHEN nl.nurs_lv_code IN ('136886', '399543856', '4303920470', '64953') THEN '98175' ELSE '98176' END AS level1_care_flag,
    CASE WHEN nl.nurs_lv_code IN ('136887', '4303920471', '399543857', '64954') THEN '98175' ELSE '98176' END AS level2_care_flag,
    CASE WHEN nl.nurs_lv_code IN ('136888', '4303920468', '399543858', '64955') THEN '98175' ELSE '98176' END AS level3_care_flag,
    COALESCE(pt.physical_restraint_flag, '98176') AS physical_restraint_flag,
    CASE WHEN cs.has_cvc = 1 THEN '98175' ELSE '98176' END AS cvc_flag,
    CASE WHEN cs.has_picc = 1 THEN '98175' ELSE '98176' END AS picc_flag,
    CASE WHEN cs.has_catheter = 1 THEN '98175' ELSE '98176' END AS catheter_flag,
    COALESCE(pt.ventilator_flag, '98176') AS ventilator_flag,
    CASE WHEN cs.has_tracheal_tube = 1 THEN '98175' ELSE '98176' END AS tracheal_tube_flag,
    CASE WHEN cs.has_gastro_catheter = 1 THEN '98175' ELSE '98176' END AS gastro_catheter_flag,
    CASE WHEN cs.has_gi_tube = 1 THEN '98175' ELSE '98176' END AS gi_tube_flag,
    CASE WHEN cs.has_pva = 1 THEN '98175' ELSE '98176' END AS pva_flag,
    CASE WHEN E.IS_DEL = 0 THEN '1' ELSE '2' END AS current_status,
    org.id AS hosp_scope_soid,
    org.id AS hospital_soid,
    'WIN60' AS sys_soid,
    E.IS_DEL::smallint AS is_del,
    E.CREATED_AT AS created_at,
    E.MODIFIED_AT AS modified_at,
    'NIS_MOBILE_EXE' AS sys_data_source,
    '0' AS is_sync,
    CURRENT_TIMESTAMP AS local_created_at,
    CURRENT_TIMESTAMP AS local_modified_at,
    E.lake_modified_at::varchar AS source_table_created_at,
    CURRENT_TIMESTAMP::varchar AS local_table_created_at
FROM tmp.tmp_nis_qctag_nurs_exec_main m
INNER JOIN ods_win60.NIS_MOBILE_EXE E
    ON E.NIS_MOBILE_EXE_ID = m.source_exec_plan_id
INNER JOIN ods_win60.EXEC_PLAN P
    ON E.NIS_MOBILE_EXE_ID = P.EXEC_PLAN_ID
    AND P.IS_DEL = 0
INNER JOIN ods_win60.INP_CLI_ORDER O
    ON P.EXEC_ORDER_ID = O.CLI_ORDER_ID
    AND O.IS_DEL = 0
INNER JOIN ods_win60.INPATIENT_ENCOUNTER IE
    ON O.ENCOUNTER_ID = IE.ENCOUNTER_ID
    AND IE.IS_DEL = 0
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM I
    ON O.CLI_ORDER_ID = I.CLI_ORDER_ID
LEFT JOIN public.basedata_organization org
    ON CAST(E.HOSPITAL_SOID AS VARCHAR) = org.code
    AND org.is_del = '0'
LEFT JOIN ods_win60.organization ward_org
    ON E.WARD_ID = ward_org.org_id
    AND ward_org.is_del = 0
LEFT JOIN ods_win60.organization dept_org
    ON E.DEPT_ID = dept_org.org_id
    AND dept_org.is_del = 0
LEFT JOIN ods_win60.organization prescribing_dept
    ON O.PRESCRIBING_DEPT_ID = prescribing_dept.org_id
    AND prescribing_dept.is_del = 0
LEFT JOIN ods_win60.employee_info doc
    ON O.PRESCRIBING_DOCTOR_ID = doc.employee_id
    AND doc.is_del = 0
LEFT JOIN ods_win60.employee_info nurse
    ON E.NIS_MOBILE_EXE_BY = nurse.employee_id
    AND nurse.is_del = 0
LEFT JOIN tmp.tmp_nurs_exec_level_matched nl
    ON O.ENCOUNTER_ID = nl.encounter_id
LEFT JOIN tmp.tmp_nurs_exec_patient_tags pt
    ON O.ENCOUNTER_ID = pt.encounter_id
LEFT JOIN tmp.tmp_nurs_exec_catheter_summary cs
    ON O.ENCOUNTER_ID = cs.encounter_id
LEFT JOIN tmp.tmp_nurs_exec_bill_amount ba
    ON P.EXEC_PLAN_ID = ba.exec_plan_id
    AND I.CLI_ORDER_ITEM_ID = ba.cli_order_item_id
LEFT JOIN tmp.tmp_nurs_exec_bill_resource br
    ON P.EXEC_PLAN_ID = br.exec_plan_id
    AND I.CLI_ORDER_ITEM_ID = br.cli_order_item_id
LEFT JOIN public.value_set unit_vs
    ON CAST(I.PRESCRIBED_UNIT_CODE AS VARCHAR) = unit_vs.value_id
ORDER BY P.EXEC_PLAN_ID, org.id
;

CREATE INDEX idx_tmp_nis_qctag_nurs_exec_01_base_key ON tmp.tmp_nis_qctag_nurs_exec_01_base(nis_nurs_exec_id, sys_soid, hosp_scope_soid);

-- ========== 99 最终宽表（就诊类型经 value_set 转换） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_nurs_exec_99_final;

CREATE TABLE tmp.tmp_nis_qctag_nurs_exec_99_final
(
    nis_nurs_exec_id varchar(64),
    person_id varchar(64),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    ward_id varchar(64),
    ward_no varchar(32),
    ward_name varchar(64),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    cli_order_id varchar(64),
    cli_order_item_id varchar(64),
    prescribed_at timestamp,
    prescribing_dept_id varchar(64),
    prescribing_dept_no varchar(32),
    prescribing_dept_name varchar(64),
    prescribing_doctor_id varchar(64),
    prescribing_doctor_no varchar(64),
    prescribing_doctor_name varchar(128),
    service_type_code varchar(64),
    service_type_no varchar(64),
    service_type_name varchar(128),
    order_item_content varchar(1024),
    billing_resource_id varchar(64),
    billing_resource_no varchar(64),
    billing_resource_name varchar(128),
    billing_resource_unit varchar(64),
    retail_price numeric(16,6),
    retail_qty numeric(9,2),
    retail_amount numeric(16,6),
    executed_at timestamp,
    exec_nurse_id varchar(64),
    exec_nurse_no varchar(64),
    exec_nurse_name varchar(128),
    quantity numeric(9,2),
    special_care_flag varchar(8),
    level1_care_flag varchar(8),
    level2_care_flag varchar(8),
    level3_care_flag varchar(8),
    physical_restraint_flag varchar(8),
    cvc_flag varchar(8),
    picc_flag varchar(8),
    catheter_flag varchar(8),
    ventilator_flag varchar(8),
    tracheal_tube_flag varchar(8),
    gastro_catheter_flag varchar(8),
    gi_tube_flag varchar(8),
    pva_flag varchar(8),
    current_status varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    sys_data_source varchar(32),
    is_sync varchar(8),
    local_created_at timestamp,
    local_modified_at timestamp,
    source_table_created_at varchar(64),
    local_table_created_at varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_nurs_exec_99_final
(
    nis_nurs_exec_id,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    cli_order_id,
    cli_order_item_id,
    prescribed_at,
    prescribing_dept_id,
    prescribing_dept_no,
    prescribing_dept_name,
    prescribing_doctor_id,
    prescribing_doctor_no,
    prescribing_doctor_name,
    service_type_code,
    service_type_no,
    service_type_name,
    order_item_content,
    billing_resource_id,
    billing_resource_no,
    billing_resource_name,
    billing_resource_unit,
    retail_price,
    retail_qty,
    retail_amount,
    executed_at,
    exec_nurse_id,
    exec_nurse_no,
    exec_nurse_name,
    quantity,
    special_care_flag,
    level1_care_flag,
    level2_care_flag,
    level3_care_flag,
    physical_restraint_flag,
    cvc_flag,
    picc_flag,
    catheter_flag,
    ventilator_flag,
    tracheal_tube_flag,
    gastro_catheter_flag,
    gi_tube_flag,
    pva_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
)
SELECT
    f.nis_nurs_exec_id,
    f.person_id,
    f.encounter_id,
    f.encounter_type_code,
    etvs.value_no AS encounter_type_no,
    etvs.value_desc AS encounter_type_name,
    f.ward_id,
    f.ward_no,
    f.ward_name,
    f.dept_id,
    f.dept_no,
    f.dept_name,
    f.cli_order_id,
    f.cli_order_item_id,
    f.prescribed_at,
    f.prescribing_dept_id,
    f.prescribing_dept_no,
    f.prescribing_dept_name,
    f.prescribing_doctor_id,
    f.prescribing_doctor_no,
    f.prescribing_doctor_name,
    f.service_type_code,
    f.service_type_no,
    f.service_type_name,
    f.order_item_content,
    f.billing_resource_id,
    f.billing_resource_no,
    f.billing_resource_name,
    f.billing_resource_unit,
    f.retail_price,
    f.retail_qty,
    f.retail_amount,
    f.executed_at,
    f.exec_nurse_id,
    f.exec_nurse_no,
    f.exec_nurse_name,
    f.quantity,
    f.special_care_flag,
    f.level1_care_flag,
    f.level2_care_flag,
    f.level3_care_flag,
    f.physical_restraint_flag,
    f.cvc_flag,
    f.picc_flag,
    f.catheter_flag,
    f.ventilator_flag,
    f.tracheal_tube_flag,
    f.gastro_catheter_flag,
    f.gi_tube_flag,
    f.pva_flag,
    f.current_status,
    f.hosp_scope_soid,
    f.hospital_soid,
    f.sys_soid,
    f.is_del,
    f.created_at,
    f.modified_at,
    f.sys_data_source,
    f.is_sync,
    f.local_created_at,
    f.local_modified_at,
    f.source_table_created_at,
    f.local_table_created_at
FROM tmp.tmp_nis_qctag_nurs_exec_01_base f
INNER JOIN tmp.tmp_nis_qctag_nurs_exec_main m
    ON f.nis_nurs_exec_id = m.nis_nurs_exec_id
    AND f.sys_soid = m.sys_soid
    AND f.hosp_scope_soid = m.hosp_scope_soid
LEFT JOIN public.value_set etvs
    ON CAST(f.encounter_type_code AS VARCHAR) = etvs.value_id
;

-- ========== DELETE + INSERT ==========
DELETE FROM public.nis_qctag_nurs_exec t
USING tmp.tmp_nis_qctag_nurs_exec_main m
WHERE
    t.nis_nurs_exec_id = m.nis_nurs_exec_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.nis_qctag_nurs_exec
(
    nis_nurs_exec_id,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    cli_order_id,
    cli_order_item_id,
    prescribed_at,
    prescribing_dept_id,
    prescribing_dept_no,
    prescribing_dept_name,
    prescribing_doctor_id,
    prescribing_doctor_no,
    prescribing_doctor_name,
    service_type_code,
    service_type_no,
    service_type_name,
    order_item_content,
    billing_resource_id,
    billing_resource_no,
    billing_resource_name,
    billing_resource_unit,
    retail_price,
    retail_qty,
    retail_amount,
    executed_at,
    exec_nurse_id,
    exec_nurse_no,
    exec_nurse_name,
    quantity,
    special_care_flag,
    level1_care_flag,
    level2_care_flag,
    level3_care_flag,
    physical_restraint_flag,
    cvc_flag,
    picc_flag,
    catheter_flag,
    ventilator_flag,
    tracheal_tube_flag,
    gastro_catheter_flag,
    gi_tube_flag,
    pva_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
)
SELECT
    f.nis_nurs_exec_id,
    f.person_id,
    f.encounter_id,
    f.encounter_type_code,
    f.encounter_type_no,
    f.encounter_type_name,
    f.ward_id,
    f.ward_no,
    f.ward_name,
    f.dept_id,
    f.dept_no,
    f.dept_name,
    f.cli_order_id,
    f.cli_order_item_id,
    f.prescribed_at,
    f.prescribing_dept_id,
    f.prescribing_dept_no,
    f.prescribing_dept_name,
    f.prescribing_doctor_id,
    f.prescribing_doctor_no,
    f.prescribing_doctor_name,
    f.service_type_code,
    f.service_type_no,
    f.service_type_name,
    f.order_item_content,
    f.billing_resource_id,
    f.billing_resource_no,
    f.billing_resource_name,
    f.billing_resource_unit,
    f.retail_price,
    f.retail_qty,
    f.retail_amount,
    f.executed_at,
    f.exec_nurse_id,
    f.exec_nurse_no,
    f.exec_nurse_name,
    f.quantity,
    f.special_care_flag,
    f.level1_care_flag,
    f.level2_care_flag,
    f.level3_care_flag,
    f.physical_restraint_flag,
    f.cvc_flag,
    f.picc_flag,
    f.catheter_flag,
    f.ventilator_flag,
    f.tracheal_tube_flag,
    f.gastro_catheter_flag,
    f.gi_tube_flag,
    f.pva_flag,
    f.current_status,
    f.hosp_scope_soid,
    f.hospital_soid,
    f.sys_soid,
    f.is_del,
    f.created_at,
    f.modified_at,
    f.sys_data_source,
    f.is_sync,
    f.local_created_at,
    f.local_modified_at,
    f.source_table_created_at,
    f.local_table_created_at
FROM tmp.tmp_nis_qctag_nurs_exec_99_final f
;

-- ========== 清理临时表 ==========
DROP TABLE IF EXISTS tmp.tmp_nurs_exec_incremental_encounters;

DROP TABLE IF EXISTS tmp.tmp_nurs_exec_level_matched;

DROP TABLE IF EXISTS tmp.tmp_nurs_exec_patient_tags;

DROP TABLE IF EXISTS tmp.tmp_nurs_exec_active_catheter;

DROP TABLE IF EXISTS tmp.tmp_nurs_exec_catheter_summary;

DROP TABLE IF EXISTS tmp.tmp_nurs_exec_bill_amount;

DROP TABLE IF EXISTS tmp.tmp_nurs_exec_bill_resource;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_nurs_exec_01_base;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_nurs_exec_99_final;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_nurs_exec_main;

