-- ============================================================
-- PHARM_QCTAG_PAT_REC 抽取脚本
-- 专业: 药事管理
-- 目标表: public.PHARM_QCTAG_PAT_REC (药事管理_住院患者床日监测)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 UNION 增量捕获 ${QCTAG_INCREMENT_TIME}，tmp_99_final，DELETE USING，INSERT INTO public
-- flag 值域：98175=是，98176=否
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_main;

CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_main
(
    BED_TRACE_ID varchar(64),
    source_bed_trace_id numeric,
    ENCOUNTER_ID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric
);

INSERT INTO tmp.tmp_pharm_qctag_pat_rec_main
(
    BED_TRACE_ID,
    source_bed_trace_id,
    ENCOUNTER_ID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    source_encounter_id,
    source_hospital_soid
)
SELECT DISTINCT
    CAST(bt.inpat_bed_trace_id AS VARCHAR) AS BED_TRACE_ID,
    bt.inpat_bed_trace_id AS source_bed_trace_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    bt.encounter_id AS source_encounter_id,
    bt.hospital_soid AS source_hospital_soid
FROM ods_win60.inpat_bed_trace bt
INNER JOIN ods_win60.inpatient_encounter ie
    ON bt.encounter_id = ie.encounter_id AND bt.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE COALESCE(bt.lake_del_flag, 0) = 0
    AND COALESCE(ie.lake_del_flag, 0) = 0
    AND org.id IS NOT NULL
    AND bt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(bt.inpat_bed_trace_id AS VARCHAR) AS BED_TRACE_ID,
    bt.inpat_bed_trace_id AS source_bed_trace_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    bt.encounter_id AS source_encounter_id,
    bt.hospital_soid AS source_hospital_soid
FROM ods_win60.inpat_bed_trace bt
INNER JOIN ods_win60.inpatient_encounter ie
    ON bt.encounter_id = ie.encounter_id AND bt.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE COALESCE(bt.lake_del_flag, 0) = 0
    AND COALESCE(ie.lake_del_flag, 0) = 0
    AND org.id IS NOT NULL
    AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(bt.inpat_bed_trace_id AS VARCHAR) AS BED_TRACE_ID,
    bt.inpat_bed_trace_id AS source_bed_trace_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    bt.encounter_id AS source_encounter_id,
    bt.hospital_soid AS source_hospital_soid
FROM ods_win60.inpat_bed_trace bt
INNER JOIN ods_win60.inpatient_encounter ie
    ON bt.encounter_id = ie.encounter_id AND bt.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(bt.lake_del_flag, 0) = 0
    AND COALESCE(ie.lake_del_flag, 0) = 0
    AND org.id IS NOT NULL
    AND oi.goods_id IS NOT NULL AND COALESCE(oi.lake_del_flag, 0) = 0
    AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_pharm_qctag_pat_rec_main_key
ON tmp.tmp_pharm_qctag_pat_rec_main
(
    BED_TRACE_ID,
    source_bed_trace_id,
    ENCOUNTER_ID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_99_final;

CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_99_final
(
    PHARM_PAT_REC_ID varchar(64),
    REC_DATE TIMESTAMP,
    PERSON_ID varchar(64),
    NEWBORN_FLAG varchar(8),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    CENSUS_DATE TIMESTAMP,
    ADMITTED_FLAG varchar(8),
    ADMITTED_TO_WARD_FLAG varchar(8),
    DISCHARGE_FLAG varchar(8),
    WARD_ID varchar(64),
    WARD_NO varchar(32),
    WARD_NAME varchar(64),
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ATTENDING_DOC_BY_ID varchar(64),
    ATTENDING_DOC_BY_NO varchar(64),
    ATTENDING_DOC_BY_NAME varchar(128),
    BED_ID varchar(64),
    BED_NO varchar(32),
    IVF_FLAG varchar(8),
    IVF_VOLUME_ML numeric(9,2),
    DDD_VALUE numeric(16,4),
    DDD_UNIT_CODE varchar(64),
    DDD_UNIT_NO varchar(64),
    DDD_UNIT_DESC varchar(128),
    DDD_COUNT numeric(16,4),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP,
    SYS_DATA_SOURCE varchar(32),
    IS_SYNC varchar(8),
    LOCAL_CREATED_AT TIMESTAMP,
    LOCAL_MODIFIED_AT TIMESTAMP,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_pharm_qctag_pat_rec_99_final
(
    PHARM_PAT_REC_ID,
    REC_DATE,
    PERSON_ID,
    NEWBORN_FLAG,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    CENSUS_DATE,
    ADMITTED_FLAG,
    ADMITTED_TO_WARD_FLAG,
    DISCHARGE_FLAG,
    WARD_ID,
    WARD_NO,
    WARD_NAME,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ATTENDING_DOC_BY_ID,
    ATTENDING_DOC_BY_NO,
    ATTENDING_DOC_BY_NAME,
    BED_ID,
    BED_NO,
    IVF_FLAG,
    IVF_VOLUME_ML,
    DDD_VALUE,
    DDD_UNIT_CODE,
    DDD_UNIT_NO,
    DDD_UNIT_DESC,
    DDD_COUNT,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    SYS_DATA_SOURCE,
    IS_SYNC,
    LOCAL_CREATED_AT,
    LOCAL_MODIFIED_AT,
    SOURCE_TABLE_CREATED_AT,
    LOCAL_TABLE_CREATED_AT
)
SELECT DISTINCT ON (PHARM_PAT_REC_ID, SYS_SOID, HOSP_SCOPE_SOID)
    m.ENCOUNTER_ID || '_' || TO_CHAR(gs.census_date, 'YYYYMMDD') AS PHARM_PAT_REC_ID, -- 住院患者床日监测ID
    gs.census_date AS REC_DATE, -- 记录日期
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID, -- 患者ID
    '98176' AS NEWBORN_FLAG, -- 新生儿标志
    m.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    gs.census_date AS CENSUS_DATE, -- 统计床日日期
    CASE WHEN gs.census_date >= CAST(ie.first_admitted_to_ward_at AS DATE) AND (gs.census_date < CAST(ie.discharged_from_hospital_at AS DATE) OR ie.discharged_from_hospital_at IS NULL) THEN '98175' ELSE '98176' END AS ADMITTED_FLAG, -- 在院标志
    CASE WHEN gs.census_date >= CAST(bt.start_at AS DATE) AND (gs.census_date < CAST(COALESCE(bt.end_at, ie.discharged_from_hospital_at) AS DATE) OR COALESCE(bt.end_at, ie.discharged_from_hospital_at) IS NULL) THEN '98175' ELSE '98176' END AS ADMITTED_TO_WARD_FLAG, -- 在病区标志
    CASE WHEN ie.discharged_from_hospital_at IS NOT NULL AND gs.census_date = CAST(ie.discharged_from_hospital_at AS DATE) THEN '98175' ELSE '98176' END AS DISCHARGE_FLAG, -- 出院标志
    CAST(ward.org_id AS VARCHAR) AS WARD_ID, -- 病区ID
    ward.org_no AS WARD_NO, -- 病区编号
    ward.org_name AS WARD_NAME, -- 病区名称
    CAST(dept.org_id AS VARCHAR) AS DEPT_ID, -- 科室ID
    dept.org_no AS DEPT_NO, -- 科室编号
    dept.org_name AS DEPT_NAME, -- 科室名称
    CAST(att.employee_id AS VARCHAR) AS ATTENDING_DOC_BY_ID, -- 主治医生ID
    att.employee_no AS ATTENDING_DOC_BY_NO, -- 主治医生编号
    att.employee_name AS ATTENDING_DOC_BY_NAME, -- 主治医生姓名
    CAST(bed.inpat_bed_service_id AS VARCHAR) AS BED_ID, -- 床位ID
    bed.bed_no AS BED_NO, -- 床位编号
    CASE WHEN mdr.dosage_route_type_code IN ('253637', '253638') OR LOWER(COALESCE(oi.order_item_content, '')) ~ '(输液|静脉)' THEN '98175' ELSE '98176' END AS IVF_FLAG, -- 静脉输液标志
    CAST(0 AS NUMERIC(9,2)) AS IVF_VOLUME_ML, -- 静脉输液容积毫升
    md.ddd_value AS DDD_VALUE, -- DDD值
    CAST(md.ddd_unit_code AS VARCHAR) AS DDD_UNIT_CODE, -- DDD单位代码
    ddd_unit_vs.value_no AS DDD_UNIT_NO, -- DDD单位编号
    ddd_unit_vs.value_desc AS DDD_UNIT_DESC, -- DDD单位描述
    CAST(0 AS NUMERIC(16,4)) AS DDD_COUNT, -- DDD计数
    CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS, -- 当前状态
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID, -- 院区ID
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO, -- 院区编号
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    m.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    'WIN60' AS SYS_SOID, -- 系统SOID
    CAST(COALESCE(bt.lake_del_flag, 0) AS SMALLINT) AS IS_DEL, -- 删除标志
    COALESCE(bt.start_at, ie.created_at) AS CREATED_AT, -- 创建时间
    COALESCE(bt.end_at, ie.modified_at, bt.lake_modified_at, clock_timestamp()) AS MODIFIED_AT, -- 修改时间
    'WIN60' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 同步标志
    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间
    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    CAST(GREATEST(bt.lake_modified_at, ie.lake_modified_at) AS VARCHAR) AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_pharm_qctag_pat_rec_main m
INNER JOIN ods_win60.inpat_bed_trace bt
    ON m.source_bed_trace_id = bt.inpat_bed_trace_id
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN generate_series(
    CAST(bt.start_at AS DATE),
    CAST(COALESCE(bt.end_at, ie.discharged_from_hospital_at, clock_timestamp()) AS DATE),
    INTERVAL '1 day'
) gs(census_date)
    ON TRUE
LEFT JOIN ods_win60.organization ward
    ON bt.ward_id = ward.org_id AND bt.hospital_soid = ward.hospital_soid
LEFT JOIN ods_win60.organization dept
    ON bt.dept_id = dept.org_id AND bt.hospital_soid = dept.hospital_soid
LEFT JOIN ods_win60.inpatient_bed_service bed
    ON bt.bed_service_id = bed.inpat_bed_service_id AND bt.hospital_soid = bed.hospital_soid
LEFT JOIN ods_win60.employee_info att
    ON ie.discharged_from_hosp_by = att.employee_id AND ie.hospital_soid = att.hospital_soid
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.medicine_detail md
    ON oi.goods_id = md.medicine_id AND oi.hospital_soid = md.hospital_soid
LEFT JOIN public.value_set ddd_unit_vs
    ON CAST(md.ddd_unit_code AS VARCHAR) = ddd_unit_vs.value_id
LEFT JOIN ods_win60.medication_dosage_route mdr
    ON oi.dosage_route_code = mdr.medication_dosage_route_id AND oi.hospital_soid = mdr.hospital_soid
WHERE COALESCE(bt.lake_del_flag, 0) = 0
    AND COALESCE(ie.lake_del_flag, 0) = 0
    AND (oi.cli_order_item_id IS NULL OR (oi.goods_id IS NOT NULL AND COALESCE(oi.lake_del_flag, 0) = 0))
    AND (oi.cli_order_item_id IS NULL OR CAST(oi.created_at AS DATE) = gs.census_date)
ORDER BY
    PHARM_PAT_REC_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST
;

DELETE FROM public.PHARM_QCTAG_PAT_REC t
USING tmp.tmp_pharm_qctag_pat_rec_99_final f
WHERE
    t.PHARM_PAT_REC_ID = f.PHARM_PAT_REC_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.PHARM_QCTAG_PAT_REC
(
    PHARM_PAT_REC_ID, -- 住院患者床日监测ID
    REC_DATE, -- 记录日期
    PERSON_ID, -- 患者ID
    NEWBORN_FLAG, -- 新生儿标志
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    CENSUS_DATE, -- 统计床日日期
    ADMITTED_FLAG, -- 在院标志
    ADMITTED_TO_WARD_FLAG, -- 在病区标志
    DISCHARGE_FLAG, -- 出院标志
    WARD_ID, -- 病区ID
    WARD_NO, -- 病区编号
    WARD_NAME, -- 病区名称
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    ATTENDING_DOC_BY_ID, -- 主治医生ID
    ATTENDING_DOC_BY_NO, -- 主治医生编号
    ATTENDING_DOC_BY_NAME, -- 主治医生姓名
    BED_ID, -- 床位ID
    BED_NO, -- 床位编号
    IVF_FLAG, -- 静脉输液标志
    IVF_VOLUME_ML, -- 静脉输液容积毫升
    DDD_VALUE, -- DDD值
    DDD_UNIT_CODE, -- DDD单位代码
    DDD_UNIT_NO, -- DDD单位编号
    DDD_UNIT_DESC, -- DDD单位描述
    DDD_COUNT, -- DDD计数
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 院区ID
    HOSPITAL_AREA_NO, -- 院区编号
    HOSP_SCOPE_SOID, -- 医院范围SOID
    HOSPITAL_SOID, -- 医院SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 删除标志
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    f.PHARM_PAT_REC_ID AS PHARM_PAT_REC_ID, -- 住院患者床日监测ID
    f.REC_DATE AS REC_DATE, -- 记录日期
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.NEWBORN_FLAG AS NEWBORN_FLAG, -- 新生儿标志
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.CENSUS_DATE AS CENSUS_DATE, -- 统计床日日期
    f.ADMITTED_FLAG AS ADMITTED_FLAG, -- 在院标志
    f.ADMITTED_TO_WARD_FLAG AS ADMITTED_TO_WARD_FLAG, -- 在病区标志
    f.DISCHARGE_FLAG AS DISCHARGE_FLAG, -- 出院标志
    f.WARD_ID AS WARD_ID, -- 病区ID
    f.WARD_NO AS WARD_NO, -- 病区编号
    f.WARD_NAME AS WARD_NAME, -- 病区名称
    f.DEPT_ID AS DEPT_ID, -- 科室ID
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.ATTENDING_DOC_BY_ID AS ATTENDING_DOC_BY_ID, -- 主治医生ID
    f.ATTENDING_DOC_BY_NO AS ATTENDING_DOC_BY_NO, -- 主治医生编号
    f.ATTENDING_DOC_BY_NAME AS ATTENDING_DOC_BY_NAME, -- 主治医生姓名
    f.BED_ID AS BED_ID, -- 床位ID
    f.BED_NO AS BED_NO, -- 床位编号
    f.IVF_FLAG AS IVF_FLAG, -- 静脉输液标志
    f.IVF_VOLUME_ML AS IVF_VOLUME_ML, -- 静脉输液容积毫升
    f.DDD_VALUE AS DDD_VALUE, -- DDD值
    f.DDD_UNIT_CODE AS DDD_UNIT_CODE, -- DDD单位代码
    f.DDD_UNIT_NO AS DDD_UNIT_NO, -- DDD单位编号
    f.DDD_UNIT_DESC AS DDD_UNIT_DESC, -- DDD单位描述
    f.DDD_COUNT AS DDD_COUNT, -- DDD计数
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区ID
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 删除标志
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_pharm_qctag_pat_rec_99_final f
;

