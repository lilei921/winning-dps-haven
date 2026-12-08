-- ============================================================
-- OPER_ROOM_QCTAG_REC 麻醉专业质控 HDW 抽取脚本
-- 目标表: public.oper_room_qctag_rec
-- 源库: ods_wn_sm
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按原始脚本逻辑输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_oper_room_qctag_rec_main;

CREATE TABLE tmp.tmp_oper_room_qctag_rec_main
(
    oper_room_use_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    regoptid varchar(64)
);

INSERT INTO tmp.tmp_oper_room_qctag_rec_main
(
    oper_room_use_id,
    sys_soid,
    hosp_scope_soid,
    hospital_soid,
    regoptid
)
SELECT DISTINCT
    CAST(A.REGOPTID AS varchar) AS oper_room_use_id,
    CAST('WN_ACIS' AS varchar) AS sys_soid,
    CAST(org.id AS varchar) AS hosp_scope_soid,
    CAST(org.id AS varchar) AS hospital_soid,
    CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
    ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
    ON H.CODE = org.code
    AND org.is_del = '0'
WHERE A.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(A.REGOPTID AS varchar) AS oper_room_use_id,
    CAST('WN_ACIS' AS varchar) AS sys_soid,
    CAST(org.id AS varchar) AS hosp_scope_soid,
    CAST(org.id AS varchar) AS hospital_soid,
    CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BASIC_SYS_ENTY H
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
    ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
    ON H.CODE = org.code
    AND org.is_del = '0'
WHERE H.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(A.REGOPTID AS varchar) AS oper_room_use_id,
    CAST('WN_ACIS' AS varchar) AS sys_soid,
    CAST(org.id AS varchar) AS hosp_scope_soid,
    CAST(org.id AS varchar) AS hospital_soid,
    CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_DOC_ANAES_REC R
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
    ON R.REGOPTID = A.REGOPTID
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
    ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
    ON H.CODE = org.code
    AND org.is_del = '0'
WHERE R.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(A.REGOPTID AS varchar) AS oper_room_use_id,
    CAST('WN_ACIS' AS varchar) AS sys_soid,
    CAST(org.id AS varchar) AS hosp_scope_soid,
    CAST(org.id AS varchar) AS hospital_soid,
    CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_SCHED S
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
    ON S.REGOPTID = A.REGOPTID
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H
    ON A.BEID = H.BEID
LEFT JOIN public.basedata_organization org
    ON H.CODE = org.code
    AND org.is_del = '0'
WHERE S.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_oper_room_qctag_rec_main_key
ON tmp.tmp_oper_room_qctag_rec_main(oper_room_use_id, sys_soid, hosp_scope_soid);

CREATE INDEX idx_tmp_oper_room_qctag_rec_main_regoptid
ON tmp.tmp_oper_room_qctag_rec_main(regoptid);

DROP TABLE IF EXISTS tmp.tmp_oper_room_qctag_rec_enc_type;

CREATE TABLE tmp.tmp_oper_room_qctag_rec_enc_type
(
    regoptid varchar(64),
    encounter_type_code varchar(64)
);

INSERT INTO tmp.tmp_oper_room_qctag_rec_enc_type
(
    regoptid,
    encounter_type_code
)
SELECT
    m.regoptid AS regoptid,
    CASE
        WHEN A.OPERSOURCE = 1 THEN '138138'
        WHEN A.OPERSOURCE = 0 THEN '145235'
        WHEN A.EMERGENCY = 1 THEN '138139'
        ELSE '138141'
    END AS encounter_type_code
FROM tmp.tmp_oper_room_qctag_rec_main m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
    ON m.regoptid = A.REGOPTID
;

CREATE INDEX idx_tmp_oper_room_qctag_rec_enc_type_key
ON tmp.tmp_oper_room_qctag_rec_enc_type(regoptid, encounter_type_code);

DROP TABLE IF EXISTS tmp.tmp_oper_room_qctag_rec_final;

CREATE TABLE tmp.tmp_oper_room_qctag_rec_final
(
    oper_room_use_id varchar(64),
    oper_room_id varchar(64),
    oper_room_no varchar(64),
    oper_room_name varchar(64),
    anes_exec_id varchar(64),
    surg_exec_id varchar(64),
    surg_schedule_no varchar(64),
    person_id varchar(64),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    room_entered_at timestamp,
    oper_started_at timestamp,
    oper_completed_at timestamp,
    room_exited_at timestamp,
    room_clean_flag varchar(8),
    sterilization_flag varchar(8),
    equipment_normal_flag varchar(8),
    oper_cancel_flag varchar(8),
    pre_anes_cancel_flag varchar(8),
    post_anes_cancel_flag varchar(8),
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

INSERT INTO tmp.tmp_oper_room_qctag_rec_final
(
    oper_room_use_id,
    oper_room_id,
    oper_room_no,
    oper_room_name,
    anes_exec_id,
    surg_exec_id,
    surg_schedule_no,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    room_entered_at,
    oper_started_at,
    oper_completed_at,
    room_exited_at,
    room_clean_flag,
    sterilization_flag,
    equipment_normal_flag,
    oper_cancel_flag,
    pre_anes_cancel_flag,
    post_anes_cancel_flag,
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
SELECT DISTINCT ON (m.oper_room_use_id, m.sys_soid, m.hosp_scope_soid)
    m.oper_room_use_id AS OPER_ROOM_USE_ID, -- 手术间使用记录标识
    S.OPERATINGROOMID AS OPER_ROOM_ID, -- 手术间标识
    S.OPERATINGROOMID AS OPER_ROOM_NO, -- 手术间编号
    S.OPERATINGROOMNAME AS OPER_ROOM_NAME, -- 手术间名称
    R.ANARECORDID AS ANES_EXEC_ID, -- 麻醉执行记录标识
    A.REGOPTID AS SURG_EXEC_ID, -- 手术执行记录标识
    A.APPOINTMENTXH AS SURG_SCHEDULE_NO, -- 手术排班编号
    A.PATIENTID AS PERSON_ID, -- 患者ID
    A.HID AS ENCOUNTER_ID, -- 就诊标识
    enc_type.encounter_type_code AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    NULLIF(R.INOPERROOMTIME, '')::TIMESTAMP AS ROOM_ENTERED_AT, -- 入手术间时间
    NULLIF(R.OPERSTARTTIME, '')::TIMESTAMP AS OPER_STARTED_AT, -- 手术开始时间
    NULLIF(R.OPERENDTIME, '')::TIMESTAMP AS OPER_COMPLETED_AT, -- 手术完成时间
    NULLIF(R.OUTOPERROOMTIME, '')::TIMESTAMP AS ROOM_EXITED_AT, -- 出手术间时间
    '98175' AS ROOM_CLEAN_FLAG, -- 手术间清洁标志
    '98175' AS STERILIZATION_FLAG, -- 灭菌标志
    '98175' AS EQUIPMENT_NORMAL_FLAG, -- 设备正常标志
    CASE WHEN A.STATE = '08' THEN '98175' ELSE '98176' END AS OPER_CANCEL_FLAG, -- 手术取消标志
    CASE WHEN A.STATE = '08' AND R.ANAESSTARTTIME IS NULL AND R.INOPERROOMTIME IS NOT NULL THEN '98175' ELSE '98176' END AS PRE_ANES_CANCEL_FLAG, -- 麻醉前取消标志
    CASE WHEN A.STATE = '08' AND R.ANAESSTARTTIME IS NOT NULL THEN '98175' ELSE '98176' END AS POST_ANES_CANCEL_FLAG, -- 麻醉后取消标志
    CASE WHEN A.STATE = '08' THEN '2' ELSE '1' END AS CURRENT_STATUS, -- 当前状态
    m.hosp_scope_soid AS HOSP_SCOPE_SOID, -- 院区范围SOID
    m.hospital_soid AS HOSPITAL_SOID, -- 医疗机构SOID
    m.sys_soid AS SYS_SOID, -- 系统SOID
    0 AS IS_DEL, -- 删除标志
    CURRENT_TIMESTAMP AS CREATED_AT, -- 创建时间
    CURRENT_TIMESTAMP AS MODIFIED_AT, -- 修改时间
    'WN_ACIS' AS SYS_DATA_SOURCE, -- 系统数据来源
    '1' AS IS_SYNC, -- 同步标志
    CURRENT_TIMESTAMP AS LOCAL_CREATED_AT, -- 本地创建时间
    CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT, -- 本地修改时间
    A.lake_modified_at AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    CURRENT_TIMESTAMP AS LOCAL_TABLE_CREATED_AT -- 本地入湖时间
FROM tmp.tmp_oper_room_qctag_rec_main m
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A
    ON m.regoptid = A.REGOPTID
INNER JOIN ods_wn_sm.TH_BUSI_DOC_ANAES_REC R
    ON A.REGOPTID = R.REGOPTID
LEFT JOIN ods_wn_sm.TH_BUSI_OPERATION_SCHED S
    ON A.REGOPTID = S.REGOPTID
LEFT JOIN tmp.tmp_oper_room_qctag_rec_enc_type enc_type
    ON A.REGOPTID = enc_type.regoptid
LEFT JOIN public.value_set enc_type_vs
    ON CAST(enc_type.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE enc_type_vs.code_system_id = '97746'
    AND enc_type_vs.is_del = '0'
ORDER BY
    m.oper_room_use_id,
    m.sys_soid,
    m.hosp_scope_soid
;

CREATE INDEX idx_tmp_oper_room_qctag_rec_final_key
ON tmp.tmp_oper_room_qctag_rec_final(oper_room_use_id, sys_soid, hosp_scope_soid);

DELETE FROM public.oper_room_qctag_rec t
USING tmp.tmp_oper_room_qctag_rec_main m
WHERE t.oper_room_use_id = m.oper_room_use_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.oper_room_qctag_rec
(
    oper_room_use_id,
    oper_room_id,
    oper_room_no,
    oper_room_name,
    anes_exec_id,
    surg_exec_id,
    surg_schedule_no,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    room_entered_at,
    oper_started_at,
    oper_completed_at,
    room_exited_at,
    room_clean_flag,
    sterilization_flag,
    equipment_normal_flag,
    oper_cancel_flag,
    pre_anes_cancel_flag,
    post_anes_cancel_flag,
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
    f.oper_room_use_id AS oper_room_use_id,
    f.oper_room_id AS oper_room_id,
    f.oper_room_no AS oper_room_no,
    f.oper_room_name AS oper_room_name,
    f.anes_exec_id AS anes_exec_id,
    f.surg_exec_id AS surg_exec_id,
    f.surg_schedule_no AS surg_schedule_no,
    f.person_id AS person_id,
    f.encounter_id AS encounter_id,
    f.encounter_type_code AS encounter_type_code,
    f.encounter_type_no AS encounter_type_no,
    f.encounter_type_name AS encounter_type_name,
    f.room_entered_at AS room_entered_at,
    f.oper_started_at AS oper_started_at,
    f.oper_completed_at AS oper_completed_at,
    f.room_exited_at AS room_exited_at,
    f.room_clean_flag AS room_clean_flag,
    f.sterilization_flag AS sterilization_flag,
    f.equipment_normal_flag AS equipment_normal_flag,
    f.oper_cancel_flag AS oper_cancel_flag,
    f.pre_anes_cancel_flag AS pre_anes_cancel_flag,
    f.post_anes_cancel_flag AS post_anes_cancel_flag,
    f.current_status AS current_status,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.sys_data_source AS sys_data_source,
    f.is_sync AS is_sync,
    f.local_created_at AS local_created_at,
    f.local_modified_at AS local_modified_at,
    f.source_table_created_at AS source_table_created_at,
    f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_oper_room_qctag_rec_final f
INNER JOIN tmp.tmp_oper_room_qctag_rec_main m
    ON f.oper_room_use_id = m.oper_room_use_id
    AND f.sys_soid = m.sys_soid
    AND f.hosp_scope_soid = m.hosp_scope_soid
;

DROP TABLE IF EXISTS tmp.tmp_oper_room_qctag_rec_final;

DROP TABLE IF EXISTS tmp.tmp_oper_room_qctag_rec_enc_type;

DROP TABLE IF EXISTS tmp.tmp_oper_room_qctag_rec_main;

