-- ============================================================
-- ICU_QCTAG_ADM 重症医学专业质控 HDW 抽取脚本
-- 目标表: public.icu_qctag_adm
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与源表更新时间增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_main;

CREATE TABLE tmp.tmp_icu_qctag_adm_main
(
    icu_patient_id varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_icu_qctag_adm_main
(
    icu_patient_id,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    info.icu_record_id AS icu_patient_id,
    concat(org.id, '') AS hosp_scope_soid,
    'ICU' AS sys_soid
FROM ods_wn_icu.icis_busi_icu_info info
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat ON info.inpatient_id = inpat.inpatient_id
INNER JOIN ods_wn_icu.icis_busi_patient pat ON pat.patient_id = inpat.patient_id
LEFT JOIN ods_wn_icu.icis_config_icu_ward ward ON ward.ward_code = info.icu_area_code
LEFT JOIN ods_wn_icu.icis_his_area hisarea ON hisarea.area_code = ward.area_code
LEFT JOIN ods_wn_icu.icis_sys_enty ise ON ise.beid = ward.beid
LEFT JOIN public.basedata_organization org ON org.code = ise.code
    AND org.is_del='0'
WHERE info.icu_status_dict <> '4'
    AND (
        info.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR inpat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR pat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ward.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR hisarea.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ise.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR exists (
            select 1
            from ods_wn_icu.icis_busi_quality_control qc
            where qc.icu_record_id = info.icu_record_id
                and qc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_icu.icis_assess_form_data_total assess
            where assess.icu_record_id = info.icu_record_id
                and assess.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_icu.icis_assess_form_data_total assess
            inner join ods_wn_icu.icis_assess_form_config conf ON conf.id = assess.form_id
            where assess.icu_record_id = info.icu_record_id
                and conf.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_icu.icis_busi_treatment_picco picco
            where picco.icu_record_id = info.icu_record_id
                and picco.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_icu.icis_busi_moniitem_record monirec
            where monirec.icu_record_id = info.icu_record_id
                and monirec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_icu.icis_busi_skin_record skinrec
            where skinrec.icu_record_id = info.icu_record_id
                and skinrec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_icu.icis_busi_catheter_record catrec
            where catrec.icu_record_id = info.icu_record_id
                and catrec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_icu.icis_busi_catheter_record catrec
            inner join ods_wn_icu.icis_base_catheter basecat ON basecat.catheter_code = catrec.catheter_code
            where catrec.icu_record_id = info.icu_record_id
                and basecat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_icu.icis_busi_catheter_record catrec
            inner join ods_wn_icu.icis_base_catheter basecat ON basecat.catheter_code = catrec.catheter_code
            inner join ods_wn_icu.icis_sys_dict_item dictitem ON dictitem.dict_code = basecat.catheter_group_dict
            where catrec.icu_record_id = info.icu_record_id
                and dictitem.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_icu.icis_busi_catheter_record catrec
            inner join ods_wn_icu.icis_busi_catheter_record_infect infectrec ON infectrec.catheter_record_id = catrec.catheter_record_id
            where catrec.icu_record_id = info.icu_record_id
                and infectrec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_win60.inp_cli_order antibact_order_chg
            where antibact_order_chg.encounter_id::varchar = inpat.his_inpatient_id
                and antibact_order_chg.modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_win60.inp_cli_order_item antibact_item_chg
            where antibact_item_chg.encounter_id::varchar = inpat.his_inpatient_id
                and antibact_item_chg.modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_lis.mis_sample pre_antibact_sample_chg
            where pre_antibact_sample_chg.cureno::varchar = inpat.his_inpatient_id
                and (
                    pre_antibact_sample_chg.pubdatetime >= ${QCTAG_INCREMENT_TIME}
                    or (
                        pre_antibact_sample_chg.pubdatetime is null
                        and pre_antibact_sample_chg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
                    )
                )
        )
        OR exists (
            select 1
            from ods_wn_icu.icis_busi_patient_diag diag_chg
            where diag_chg.inpatient_id = info.inpatient_id
                and diag_chg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_win60.inp_patient_enc_diagnosis dx_chg
            where dx_chg.encounter_id::varchar = inpat.his_inpatient_id
                and dx_chg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_lis.lis_acceptitems lis_acc_chg
            where lis_acc_chg.cureno::varchar = inpat.his_inpatient_id
                and lis_acc_chg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
        OR exists (
            select 1
            from ods_wn_lis.lis_acceptitems lis_acc_result_chg
            inner join ods_wn_lis.lis_result lis_result_chg on lis_result_chg.applyno = lis_acc_result_chg.applyno
                and lis_result_chg.hospitalcode = lis_acc_result_chg.hospitalcode
            where lis_acc_result_chg.cureno::varchar = inpat.his_inpatient_id
                and lis_result_chg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        )
    )
;

DROP TABLE IF EXISTS tmp.tmp_icis_assess_form_data_total_apache;

CREATE TABLE tmp.tmp_icis_assess_form_data_total_apache
(
    icu_record_id varchar(64)
);

INSERT INTO tmp.tmp_icis_assess_form_data_total_apache
(
    icu_record_id
)
SELECT DISTINCT
    assess.icu_record_id AS icu_record_id
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_assess_form_data_total assess ON assess.icu_record_id = m.icu_patient_id
INNER JOIN ods_wn_icu.icis_assess_form_config conf ON conf.id = assess.form_id
    AND conf.form_code = 'WN_ICIS_ASS_APACHEII'
WHERE assess.is_del = '0'
    AND nullif(assess.total_score, '') IS NOT NULL
    AND assess.total_score::numeric > 15;

DROP TABLE IF EXISTS tmp.tmp_icis_busi_treatment_picco;

CREATE TABLE tmp.tmp_icis_busi_treatment_picco
(
    icu_record_id varchar(64)
);

INSERT INTO tmp.tmp_icis_busi_treatment_picco
(
    icu_record_id
)
SELECT DISTINCT
    picco.icu_record_id AS icu_record_id
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_treatment_picco picco ON picco.icu_record_id = m.icu_patient_id
WHERE picco.is_del = '0';

DROP TABLE IF EXISTS tmp.tmp_icis_busi_moniitem_record;

CREATE TABLE tmp.tmp_icis_busi_moniitem_record
(
    icu_record_id varchar(64)
);

INSERT INTO tmp.tmp_icis_busi_moniitem_record
(
    icu_record_id
)
SELECT DISTINCT
    rec.icu_record_id AS icu_record_id
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_moniitem_record rec ON rec.icu_record_id = m.icu_patient_id
WHERE rec.is_del = '0'
    AND rec.moniitem_code = 'WN_ICIS_NURSE_20010124';

DROP TABLE IF EXISTS tmp.tmp_icis_busi_skin_record;

CREATE TABLE tmp.tmp_icis_busi_skin_record
(
    icu_record_id varchar(64)
);

INSERT INTO tmp.tmp_icis_busi_skin_record
(
    icu_record_id
)
SELECT DISTINCT
    skin.icu_record_id AS icu_record_id
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_skin_record skin ON skin.icu_record_id = m.icu_patient_id
WHERE skin.is_del = '0'
    AND skin.skin_type = '0';

DROP TABLE IF EXISTS tmp.tmp_icis_busi_catheter;

CREATE TABLE tmp.tmp_icis_busi_catheter
(
    icu_record_id varchar(64)
);

INSERT INTO tmp.tmp_icis_busi_catheter
(
    icu_record_id
)
SELECT DISTINCT
    cat.icu_record_id AS icu_record_id
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_catheter_record cat ON cat.icu_record_id = m.icu_patient_id
INNER JOIN ods_wn_icu.icis_base_catheter base ON base.catheter_code = cat.catheter_code
    AND cat.is_del = '0'
INNER JOIN ods_wn_icu.icis_sys_dict_item item ON item.dict_code = base.catheter_group_dict
    AND item.dict_group_code = 'ICIS_DICT_CATHETER_GROUP'
    AND item.dict_code = 'VAP';

DROP TABLE IF EXISTS tmp.tmp_icis_busi_catheter_infect;

CREATE TABLE tmp.tmp_icis_busi_catheter_infect
(
    icu_record_id varchar(64)
);

INSERT INTO tmp.tmp_icis_busi_catheter_infect
(
    icu_record_id
)
SELECT DISTINCT
    cat.icu_record_id AS icu_record_id
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_catheter_record cat ON cat.icu_record_id = m.icu_patient_id
INNER JOIN ods_wn_icu.icis_base_catheter base ON base.catheter_code = cat.catheter_code
    AND cat.is_del = '0'
INNER JOIN ods_wn_icu.icis_sys_dict_item item ON item.dict_code = base.catheter_group_dict
    AND item.dict_group_code = 'ICIS_DICT_CATHETER_GROUP'
    AND item.dict_code = 'VAP'
INNER JOIN ods_wn_icu.icis_busi_catheter_record_infect infect ON infect.catheter_record_id = cat.catheter_record_id;

DROP TABLE IF EXISTS tmp.tmp_icu_first_antibact_order;

CREATE TABLE tmp.tmp_icu_first_antibact_order
(
    icu_record_id varchar(64),
    first_abx_at timestamp
);

INSERT INTO tmp.tmp_icu_first_antibact_order
(
    icu_record_id,
    first_abx_at
)
SELECT
    info.icu_record_id AS icu_record_id,
    min(coalesce(antibact_order.start_at, antibact_order.prescribed_at)) AS first_abx_at
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info info ON info.icu_record_id = m.icu_patient_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat ON info.inpatient_id = inpat.inpatient_id
INNER JOIN ods_win60.inp_cli_order antibact_order ON antibact_order.encounter_id::varchar = inpat.his_inpatient_id
    AND coalesce(antibact_order.is_del, 0) = 0
    AND coalesce(antibact_order.lake_del_flag, 0) = 0
INNER JOIN ods_win60.inp_cli_order_item antibact_item ON antibact_item.cli_order_id = antibact_order.cli_order_id
    AND antibact_item.encounter_id = antibact_order.encounter_id
    AND coalesce(antibact_item.is_del, 0) = 0
    AND coalesce(antibact_item.lake_del_flag, 0) = 0
    AND antibact_item.antibactrl_level_code::varchar in ('138399', '138400', '138401')
WHERE coalesce(antibact_order.start_at, antibact_order.prescribed_at) <= coalesce(info.icu_leave_time, now())
    AND coalesce(antibact_order.terminated_at, now()) >= info.icu_area_time
GROUP BY info.icu_record_id;

DROP TABLE IF EXISTS tmp.tmp_icu_his_abi_flags;

CREATE TABLE tmp.tmp_icu_his_abi_flags
(
    icu_record_id varchar(64),
    abi_flag smallint
);

INSERT INTO tmp.tmp_icu_his_abi_flags
(
    icu_record_id,
    abi_flag
)
SELECT
    info.icu_record_id AS icu_record_id,
    1::smallint AS abi_flag
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info info ON info.icu_record_id = m.icu_patient_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat ON info.inpatient_id = inpat.inpatient_id
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id::varchar = inpat.his_inpatient_id
WHERE COALESCE(dx.lake_del_flag, dx.is_del, 0) = 0
    AND (
        COALESCE(CAST(dx.diagnosis_desc AS varchar), '') ~ '(急性脑损伤|颅脑损伤|脑外伤|脑挫裂伤|脑出血|脑梗死|蛛网膜下腔出血|蛛网膜下出血|脑疝|缺氧缺血性脑病|缺血缺氧性脑病)'
        OR COALESCE(CAST(dx.diagnosis_code AS varchar), '') ~* '^(S06|I60|I61|I62|I63)'
        OR COALESCE(CAST(dx.diagnosis_no AS varchar), '') ~* '^(S06|I60|I61|I62|I63)'
    )
    AND COALESCE(CAST(dx.diagnosis_desc AS varchar), '') !~ '(个人史|陈旧|后遗|排除|待排|未排)'
GROUP BY info.icu_record_id;

CREATE INDEX idx_tmp_icu_his_abi_flags_key ON tmp.tmp_icu_his_abi_flags (icu_record_id);

DROP TABLE IF EXISTS tmp.tmp_icu_antibact_treat_order;

CREATE TABLE tmp.tmp_icu_antibact_treat_order
(
    icu_record_id varchar(64)
);

INSERT INTO tmp.tmp_icu_antibact_treat_order
(
    icu_record_id
)
SELECT DISTINCT
    first_abx.icu_record_id AS icu_record_id
FROM tmp.tmp_icu_first_antibact_order first_abx;

DROP TABLE IF EXISTS tmp.tmp_icu_pre_antibact_speci_test;

CREATE TABLE tmp.tmp_icu_pre_antibact_speci_test
(
    icu_record_id varchar(64)
);

INSERT INTO tmp.tmp_icu_pre_antibact_speci_test
(
    icu_record_id
)
SELECT DISTINCT
    info.icu_record_id AS icu_record_id
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info info ON info.icu_record_id = m.icu_patient_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat ON info.inpatient_id = inpat.inpatient_id
INNER JOIN tmp.tmp_icu_first_antibact_order first_abx ON first_abx.icu_record_id = info.icu_record_id
INNER JOIN ods_wn_lis.mis_sample mis_sample ON mis_sample.cureno::varchar = inpat.his_inpatient_id
    AND coalesce(mis_sample.lake_del_flag, 0) = 0
    AND mis_sample.sampletime IS NOT NULL
    AND mis_sample.sampletime <= first_abx.first_abx_at;

DROP TABLE IF EXISTS tmp.tmp_icu_diagnosis_flags;

CREATE TABLE tmp.tmp_icu_diagnosis_flags
(
    icu_record_id varchar(64),
    sepsis_flag smallint,
    abi_flag smallint,
    ards_diag_flag smallint,
    ards_modsev_text_flag smallint
);

INSERT INTO tmp.tmp_icu_diagnosis_flags
(
    icu_record_id,
    sepsis_flag,
    abi_flag,
    ards_diag_flag,
    ards_modsev_text_flag
)
SELECT
    info.icu_record_id AS icu_record_id,
    max(
        case
            when coalesce(diag.diag_name, '') ~ '(脓毒|感染性休克|败血|菌血)'
                or coalesce(diag.diag_code, '') ~* '^(A40|A41|R65)' then 1
            else 0
        end
    ) AS sepsis_flag,
    max(
        case
            when (
                    coalesce(diag.diag_name, '') ~ '(急性脑损伤|颅脑损伤|脑外伤|脑挫裂伤|脑出血|脑梗死|蛛网膜下腔出血|蛛网膜下出血|脑疝|缺氧缺血性脑病|缺血缺氧性脑病)'
                    or coalesce(diag.diag_code, '') ~* '^(S06|I60|I61|I62|I63)'
                )
                and coalesce(diag.diag_name, '') !~ '(个人史|陈旧|后遗|排除|待排|未排)' then 1
            else 0
        end
    ) AS abi_flag,
    max(
        case
            when coalesce(diag.diag_name, '') ~ '(ARDS|急性呼吸窘迫|呼吸窘迫综合征)'
                or coalesce(diag.diag_code, '') ~* '^J80' then 1
            else 0
        end
    ) AS ards_diag_flag,
    max(
        case
            when (
                    coalesce(diag.diag_name, '') ~ '(ARDS|急性呼吸窘迫|呼吸窘迫综合征)'
                    or coalesce(diag.diag_code, '') ~* '^J80'
                )
                and coalesce(diag.diag_name, '') ~ '(中度|重度|中重度|严重|重症)' then 1
            else 0
        end
    ) AS ards_modsev_text_flag
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info info ON info.icu_record_id = m.icu_patient_id
INNER JOIN ods_wn_icu.icis_busi_patient_diag diag ON diag.inpatient_id = info.inpatient_id
WHERE coalesce(diag.del, '0') <> '1'
    AND coalesce(diag.lake_del_flag, 0) = 0
    AND (
        diag.diag_time IS NULL
        OR (
            diag.diag_time >= info.icu_area_time - interval '24 hours'
            AND diag.diag_time <= coalesce(info.icu_leave_time, now()) + interval '24 hours'
        )
    )
GROUP BY info.icu_record_id;

DROP TABLE IF EXISTS tmp.tmp_icu_dvt_prevent_order;

CREATE TABLE tmp.tmp_icu_dvt_prevent_order
(
    icu_record_id varchar(64)
);

INSERT INTO tmp.tmp_icu_dvt_prevent_order
(
    icu_record_id
)
SELECT DISTINCT
    info.icu_record_id AS icu_record_id
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info info ON info.icu_record_id = m.icu_patient_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat ON info.inpatient_id = inpat.inpatient_id
INNER JOIN ods_win60.inp_cli_order_item dvt_item ON dvt_item.encounter_id::varchar = inpat.his_inpatient_id
    AND coalesce(dvt_item.is_del, 0) = 0
    AND coalesce(dvt_item.lake_del_flag, 0) = 0
INNER JOIN ods_win60.inp_cli_order dvt_order ON dvt_order.cli_order_id = dvt_item.cli_order_id
    AND dvt_order.encounter_id = dvt_item.encounter_id
    AND coalesce(dvt_order.is_del, 0) = 0
    AND coalesce(dvt_order.lake_del_flag, 0) = 0
WHERE coalesce(dvt_order.start_at, dvt_order.prescribed_at, dvt_item.modified_at) <= coalesce(info.icu_leave_time, now())
    AND coalesce(dvt_order.terminated_at, now()) >= info.icu_area_time
    AND (
        concat_ws(' ', dvt_item.cs_name, dvt_item.cs_set_name, dvt_item.order_item_content, dvt_item.order_search_content, dvt_item.goods_name, dvt_item.other_order_reason, dvt_item.medication_order_reason) ~* '(VTE|DVT)'
        OR concat_ws(' ', dvt_item.cs_name, dvt_item.cs_set_name, dvt_item.order_item_content, dvt_item.order_search_content, dvt_item.goods_name, dvt_item.other_order_reason, dvt_item.medication_order_reason) ~ '(深静脉血栓|弹力袜|气压治疗|踝泵)'
    );

DROP TABLE IF EXISTS tmp.tmp_icu_ards_pf_ratio;

CREATE TABLE tmp.tmp_icu_ards_pf_ratio
(
    icu_record_id varchar(64)
);

INSERT INTO tmp.tmp_icu_ards_pf_ratio
(
    icu_record_id
)
SELECT DISTINCT
    info.icu_record_id AS icu_record_id
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info info ON info.icu_record_id = m.icu_patient_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat ON info.inpatient_id = inpat.inpatient_id
INNER JOIN ods_wn_lis.lis_acceptitems lis_acc ON lis_acc.cureno::varchar = inpat.his_inpatient_id
    AND coalesce(lis_acc.lake_del_flag, 0) = 0
INNER JOIN ods_wn_lis.lis_result lis_result ON lis_result.applyno = lis_acc.applyno
    AND lis_result.hospitalcode = lis_acc.hospitalcode
    AND coalesce(lis_result.lake_del_flag, 0) = 0
WHERE lis_result.itemname = '氧分压/吸氧浓度'
    AND lis_result.resultvalue IS NOT NULL
    AND (
        lis_result.resultvalue <= 2
        OR lis_result.resultvalue BETWEEN 21 AND 200
    )
    AND coalesce(lis_result.resulttime, lis_acc.applytime) BETWEEN info.icu_area_time AND coalesce(info.icu_leave_time, now());

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_final;

CREATE TABLE tmp.tmp_icu_qctag_adm_final
(
    icu_patient_id varchar(64),
    icu_admitted_at timestamp,
    icu_discharged_at timestamp,
    icu_los_hours numeric(9,2),
    person_id varchar(64),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    adm_src_no varchar(32),
    adm_type_no varchar(32),
    is_surgery_adm_flag varchar(8),
    et_surgery_flag varchar(8),
    apache_diag_score numeric(9,2),
    gcs_score numeric(9,2),
    sofa_score numeric(9,2),
    valid_flag varchar(8),
    apache_ii_score numeric(9,2),
    apache_ii_score_gt15_flag varchar(8),
    icu_unplan_flag varchar(8),
    icu_entry_out48h_flag varchar(8),
    icu_back_24h_or_48h_flag varchar(8),
    shock_patient_flag varchar(8),
    sepsis_flag varchar(8),
    bundle_ss_flag varchar(8),
    bundle_1h_ss_flag varchar(8),
    bundle_3h_ss_flag varchar(8),
    bundle_6h_ss_flag varchar(8),
    dead_flag varchar(8),
    brain_death_flag varchar(8),
    fatal_index numeric(6,4),
    analgesia_assess_flag varchar(8),
    sedative_assess_flag varchar(8),
    consc_assess_flag varchar(8),
    icu_en_in48h_flag varchar(8),
    sp_initiated_hm_flag varchar(8),
    ccuse_1h_ss_flag varchar(8),
    vent_flag varchar(8),
    vap_pt_flag varchar(8),
    antibact_treat_flag varchar(8),
    pre_antibact_speci_test_flag varchar(8),
    ms_ards_pt_flag varchar(8),
    ards_prone_flag varchar(8),
    ards_prone_acc_flag varchar(8),
    abi_flag varchar(8),
    abi_assess_flag varchar(8),
    ppv_initiated_sbi_flag varchar(8),
    ppv_initiated_flag varchar(8),
    restraint_flag varchar(8),
    pi_flag varchar(8),
    icu_dvt_pt_flag varchar(8),
    organ_donor_flag varchar(8),
    vessel_cath_flag varchar(8),
    catheter_flag varchar(8),
    current_status varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    local_table_created_at varchar(64),
    lake_modified_at timestamp
);

INSERT INTO tmp.tmp_icu_qctag_adm_final
(
    icu_patient_id,
    icu_admitted_at,
    icu_discharged_at,
    icu_los_hours,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    dept_id,
    dept_no,
    dept_name,
    adm_src_no,
    adm_type_no,
    is_surgery_adm_flag,
    et_surgery_flag,
    apache_diag_score,
    gcs_score,
    sofa_score,
    valid_flag,
    apache_ii_score,
    apache_ii_score_gt15_flag,
    icu_unplan_flag,
    icu_entry_out48h_flag,
    icu_back_24h_or_48h_flag,
    shock_patient_flag,
    sepsis_flag,
    bundle_ss_flag,
    bundle_1h_ss_flag,
    bundle_3h_ss_flag,
    bundle_6h_ss_flag,
    dead_flag,
    brain_death_flag,
    fatal_index,
    analgesia_assess_flag,
    sedative_assess_flag,
    consc_assess_flag,
    icu_en_in48h_flag,
    sp_initiated_hm_flag,
    ccuse_1h_ss_flag,
    vent_flag,
    vap_pt_flag,
    antibact_treat_flag,
    pre_antibact_speci_test_flag,
    ms_ards_pt_flag,
    ards_prone_flag,
    ards_prone_acc_flag,
    abi_flag,
    abi_assess_flag,
    ppv_initiated_sbi_flag,
    ppv_initiated_flag,
    restraint_flag,
    pi_flag,
    icu_dvt_pt_flag,
    organ_donor_flag,
    vessel_cath_flag,
    catheter_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    local_table_created_at,
    lake_modified_at
)
select 
  info.icu_record_id as icu_patient_id, 
  info.icu_area_time as icu_admitted_at, 
  info.icu_leave_time as icu_discharged_at, 
  round( 
    extract( 
      EPOCH 
      from 
        ( 
          coalesce(info.icu_leave_time, now()) - info.icu_area_time 
        ) / 3600 
    ):: numeric, 
    2 
  ) as icu_los_hours, 
  pat.patient_id as person_id, 
  inpat.his_inpatient_id as encounter_id, 
  null as encounter_type_code, 
  '4' as encounter_type_no, 
  '住院' as encounter_type_name, 
  null as dept_id, 
  info.current_dept_code as dept_no, 
  info.current_dept_name as dept_name, 
  case 
    when info.icu_source_dict = '1' then '1' 
    when info.icu_source_dict = '2' then '2' 
    when info.icu_source_dict = '4' then '4' 
    else '9' 
  end as adm_src_no, 
  case 
    when info.un_plan_trans_in_dict = '1' then '1' 
    else '2' 
  end as adm_type_no, 
  case 
    when info.icu_source_dict = '2' then '98175' 
    else '98176' 
  end as is_surgery_adm_flag, 
    case 
    when info.surgical_patients = '1' then '98175' 
    else '98176' 
  end as et_surgery_flag, 
  null as apache_diag_score, 
  null as gcs_score, 
  null as sofa_score, 
  case 
    when info.icu_status_dict = '4' then '98176' 
    else '98175' 
  end as valid_flag, 
  null as apache_ii_score, 
  case 
    when apache.icu_record_id is not null then '98175' 
    else '98176' 
  end as apache_ii_score_gt15_flag, 
  case 
    when info.un_plan_trans_in_dict = '1' then '98175' 
    else '98176' 
  end as icu_unplan_flag, 
  -- 修复：使用原字段，不引用别名 
  case 
    when round( 
      extract( 
        EPOCH 
        from 
          ( 
            coalesce(info.icu_leave_time, now()) - info.icu_area_time 
          ) / 3600 
      ):: numeric, 
      2 
    ) > 48 then '98175' 
    else '98176' 
  end as icu_entry_out48h_flag, 
  case 
    when info.reentry_dict = '1' 
    or info.reentry24_dict = '1' then '98175' 
    else '98176' 
  end as icu_back_24h_or_48h_flag, 
  case 
    when qc.infectious_shock = '1' then '98175' 
    else '98176' 
  end as shock_patient_flag, 
  case 
    when qc.infectious_shock = '1'
    or diag_flags.sepsis_flag = 1 then '98175'
    else '98176' 
  end as sepsis_flag, 
  case 
    when qc.tramylation_treatment_1h = '1' 
    or qc.tramylation_treatment_3h = '1' 
    or qc.tramylation_treatment_6h = '1' then '98175' 
    else '98176' 
  end as bundle_ss_flag, 
  case 
    when qc.tramylation_treatment_1h = '1' then '98175' 
    else '98176' 
  end as bundle_1h_ss_flag, 
  case 
    when qc.tramylation_treatment_3h = '1' then '98175' 
    else '98176' 
  end as bundle_3h_ss_flag, 
  case 
    when qc.tramylation_treatment_6h = '1' then '98175' 
    else '98176' 
  end as bundle_6h_ss_flag, 
  case 
    when info.icu_death_time is not null
    or info.icu_leave_to_dict = '5'
    or (
      info.icu_leave_to_type = '2'
      and info.icu_leave_to_dict in ('4', '6')
      and coalesce(info.patient_type_dict_code, '') <> '03'
    ) then '98175'
    else '98176' 
  end as dead_flag, 
    case 
    when info.patient_type_dict_code ='03' then '98175' 
    else '98176' 
  end as brain_death_flag, 
  info.fatality_rate as fatal_index, 
  case 
    when qc.analgesia_assessment = '1' then '98175' 
    else '98176' 
  end as analgesia_assess_flag, 
  case 
    when qc.sedation_assessment = '1' then '98175' 
    else '98176' 
  end as sedative_assess_flag, 
  case 
    when qc.awareness_assessment = '1' then '98175' 
    else '98176' 
  end as consc_assess_flag, 
  case 
    when qc.start_en_48 = '1' then '98175' 
    else '98176' 
  end as icu_en_in48h_flag, 
  case 
    when moni.icu_record_id is not null then '98175' 
    else '98176' 
  end as sp_initiated_hm_flag, 
  '98176' as ccuse_1h_ss_flag, 
  case 
    when cat.icu_record_id is not null then '98175' 
    else '98176' 
  end as vent_flag, 
  case 
    when infect.icu_record_id is not null then '98175' 
    else '98176' 
  end as vap_pt_flag, 
  case 
    when antibact.icu_record_id is not null then '98175' 
    else '98176' 
  end as antibact_treat_flag, 
  case
    when pre_antibact.icu_record_id is not null then '98175'
    else '98176'
  end as pre_antibact_speci_test_flag,
  case 
    when qc.severe_ards = '1'
    or (
      diag_flags.ards_diag_flag = 1
      and (
        diag_flags.ards_modsev_text_flag = 1
        or ards_pf.icu_record_id is not null
      )
    ) then '98175'
    else '98176' 
  end as ms_ards_pt_flag, 
  case 
    when qc.prone_position = '1' 
    and qc.severe_ards = '1' then '98175' 
    else '98176' 
  end as ards_prone_flag, 
  case 
    when qc.severe_ards = '1' then '98175' 
    else '98176' 
  end as ards_prone_acc_flag, 
  case 
    when qc.acute_brain_injury = '1'
    or diag_flags.abi_flag = 1
    or his_abi_flags.abi_flag = 1 then '98175'
    else '98176' 
  end as abi_flag, 
  case 
    when qc.acute_brain_injury = '1' 
    and qc.awareness_assessment = '1' then '98175' 
    else '98176' 
  end as abi_assess_flag, 
  case 
    when qc.severe_ards = '1' then '98175' 
    else '98176' 
  end as ppv_initiated_sbi_flag, 
  case 
    when qc.prone_position = '1' then '98175' 
    else '98176' 
  end as ppv_initiated_flag,  
    case 
    when rec.icu_record_id is not null then '98175' 
    else '98176' 
  end as restraint_flag, 
      case 
    when skin.icu_record_id is not null then '98175' 
    else '98176' 
  end as pi_flag, 
  case 
    when qc.pre_dvt = '1'
    or dvt_prevent.icu_record_id is not null then '98175'
    else '98176' 
  end as icu_dvt_pt_flag, 
  '98176' as organ_donor_flag, 
  case
    when exists (
      select 1
      from ods_wn_icu.icis_busi_catheter_record vcat
      inner join ods_wn_icu.icis_base_catheter vbase on vbase.catheter_code = vcat.catheter_code
      where vcat.icu_record_id = info.icu_record_id
        and vcat.is_del = '0'
        and (
          vbase.catheter_group_dict = 'CRBSI'
          or COALESCE(vcat.catheter_name, vbase.catheter_name, vcat.cath_posi_dict_name, vbase.catheter_desc, vbase.catheter_attrnames, '') ~ '(CVC|PICC|PORT|脐静脉|中心静脉|血管|动脉|静脉导管)'
        )
    ) then '98175'
    else '98176'
  end as vessel_cath_flag,
  case
    when exists (
      select 1
      from ods_wn_icu.icis_busi_catheter_record ucat
      inner join ods_wn_icu.icis_base_catheter ubase on ubase.catheter_code = ucat.catheter_code
      where ucat.icu_record_id = info.icu_record_id
        and ucat.is_del = '0'
        and COALESCE(ucat.catheter_name, ubase.catheter_name, ucat.cath_posi_dict_name, ubase.catheter_desc, ubase.catheter_attrnames, '') ~ '(导尿|尿管|Foley|FOLEY)'
    ) then '98175'
    else '98176'
  end as catheter_flag,
  '1' as current_status, 
  concat(org.id, '') as hosp_scope_soid, 
  concat(org.id, '') as hospital_soid, 
 'ICU' as sys_soid, 
  case 
    when info.icu_status_dict = '4' then 1 
    else 0 
  end as is_del, 
  now() as created_at, 
  now() as modified_at,
  now() as local_table_created_at,
  info.lake_modified_at as lake_modified_at
FROM tmp.tmp_icu_qctag_adm_main m
  INNER JOIN ods_wn_icu.icis_busi_icu_info info ON info.icu_record_id = m.icu_patient_id 
  inner join ods_wn_icu.icis_busi_inpatient inpat on info.inpatient_id = inpat.inpatient_id 
  inner join ods_wn_icu.icis_busi_patient pat on pat.patient_id = inpat.patient_id 
  left join tmp.tmp_icis_assess_form_data_total_apache apache on apache.icu_record_id = info.icu_record_id -- 修复：补上关联条件 
  left join ods_wn_icu.icis_busi_quality_control qc on qc.icu_record_id = info.icu_record_id 
  left join tmp.tmp_icis_busi_treatment_picco moni on moni.icu_record_id = info.icu_record_id 
  left join tmp.tmp_icis_busi_moniitem_record rec on rec.icu_record_id = info.icu_record_id 
  left join tmp.tmp_icis_busi_skin_record skin on skin.icu_record_id = info.icu_record_id 
  left join tmp.tmp_icis_busi_catheter cat on cat.icu_record_id = info.icu_record_id 
  left join tmp.tmp_icis_busi_catheter_infect infect on infect.icu_record_id = info.icu_record_id 
  left join tmp.tmp_icu_antibact_treat_order antibact on antibact.icu_record_id = info.icu_record_id
  left join tmp.tmp_icu_pre_antibact_speci_test pre_antibact on pre_antibact.icu_record_id = info.icu_record_id
  left join tmp.tmp_icu_diagnosis_flags diag_flags on diag_flags.icu_record_id = info.icu_record_id
  left join tmp.tmp_icu_his_abi_flags his_abi_flags on his_abi_flags.icu_record_id = info.icu_record_id
  left join tmp.tmp_icu_dvt_prevent_order dvt_prevent on dvt_prevent.icu_record_id = info.icu_record_id
  left join tmp.tmp_icu_ards_pf_ratio ards_pf on ards_pf.icu_record_id = info.icu_record_id
  left join ods_wn_icu.icis_config_icu_ward ward on ward.ward_code = info.icu_area_code 
  left join ods_wn_icu.icis_his_area hisarea on hisarea.area_code = ward.area_code 
  left join ods_wn_icu.icis_sys_enty ise on ise.beid = ward.beid
  left join public.basedata_organization org on org.code = ise.code
    AND org.is_del='0'
  where info.icu_status_dict<>'4';

  drop table tmp.tmp_icis_assess_form_data_total_apache;

  drop table tmp.tmp_icis_busi_treatment_picco;

  drop table tmp.tmp_icis_busi_catheter;

  drop table tmp.tmp_icis_busi_catheter_infect;

  drop table tmp.tmp_icu_first_antibact_order;

  drop table tmp.tmp_icu_antibact_treat_order;

  drop table tmp.tmp_icu_pre_antibact_speci_test;

  drop table tmp.tmp_icu_diagnosis_flags;

  drop table tmp.tmp_icu_his_abi_flags;

  drop table tmp.tmp_icu_dvt_prevent_order;

  drop table tmp.tmp_icu_ards_pf_ratio;

  drop table tmp.tmp_icis_busi_moniitem_record;

  drop table tmp.tmp_icis_busi_skin_record
;

DELETE FROM public.icu_qctag_adm t
USING tmp.tmp_icu_qctag_adm_main m
WHERE
    t.icu_patient_id = m.icu_patient_id
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.icu_qctag_adm
(
    icu_patient_id,
    icu_admitted_at,
    icu_discharged_at,
    icu_los_hours,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    dept_id,
    dept_no,
    dept_name,
    adm_src_no,
    adm_type_no,
    is_surgery_adm_flag,
    et_surgery_flag,
    apache_diag_score,
    gcs_score,
    sofa_score,
    valid_flag,
    apache_ii_score,
    apache_ii_score_gt15_flag,
    icu_unplan_flag,
    icu_entry_out48h_flag,
    icu_back_24h_or_48h_flag,
    shock_patient_flag,
    sepsis_flag,
    bundle_ss_flag,
    bundle_1h_ss_flag,
    bundle_3h_ss_flag,
    bundle_6h_ss_flag,
    dead_flag,
    brain_death_flag,
    fatal_index,
    analgesia_assess_flag,
    sedative_assess_flag,
    consc_assess_flag,
    icu_en_in48h_flag,
    sp_initiated_hm_flag,
    ccuse_1h_ss_flag,
    vent_flag,
    vap_pt_flag,
    antibact_treat_flag,
    pre_antibact_speci_test_flag,
    ms_ards_pt_flag,
    ards_prone_flag,
    ards_prone_acc_flag,
    abi_flag,
    abi_assess_flag,
    ppv_initiated_sbi_flag,
    ppv_initiated_flag,
    restraint_flag,
    pi_flag,
    icu_dvt_pt_flag,
    organ_donor_flag,
    vessel_cath_flag,
    catheter_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    local_table_created_at,
    source_table_created_at
)
SELECT
    f.icu_patient_id AS icu_patient_id,
    f.icu_admitted_at AS icu_admitted_at,
    f.icu_discharged_at AS icu_discharged_at,
    f.icu_los_hours AS icu_los_hours,
    f.person_id AS person_id,
    f.encounter_id AS encounter_id,
    f.encounter_type_code AS encounter_type_code,
    f.encounter_type_no AS encounter_type_no,
    f.encounter_type_name AS encounter_type_name,
    f.dept_id AS dept_id,
    f.dept_no AS dept_no,
    f.dept_name AS dept_name,
    f.adm_src_no AS adm_src_no,
    f.adm_type_no AS adm_type_no,
    f.is_surgery_adm_flag AS is_surgery_adm_flag,
    f.et_surgery_flag AS et_surgery_flag,
    f.apache_diag_score AS apache_diag_score,
    f.gcs_score AS gcs_score,
    f.sofa_score AS sofa_score,
    f.valid_flag AS valid_flag,
    f.apache_ii_score AS apache_ii_score,
    f.apache_ii_score_gt15_flag AS apache_ii_score_gt15_flag,
    f.icu_unplan_flag AS icu_unplan_flag,
    f.icu_entry_out48h_flag AS icu_entry_out48h_flag,
    f.icu_back_24h_or_48h_flag AS icu_back_24h_or_48h_flag,
    f.shock_patient_flag AS shock_patient_flag,
    f.sepsis_flag AS sepsis_flag,
    f.bundle_ss_flag AS bundle_ss_flag,
    f.bundle_1h_ss_flag AS bundle_1h_ss_flag,
    f.bundle_3h_ss_flag AS bundle_3h_ss_flag,
    f.bundle_6h_ss_flag AS bundle_6h_ss_flag,
    f.dead_flag AS dead_flag,
    f.brain_death_flag AS brain_death_flag,
    f.fatal_index AS fatal_index,
    f.analgesia_assess_flag AS analgesia_assess_flag,
    f.sedative_assess_flag AS sedative_assess_flag,
    f.consc_assess_flag AS consc_assess_flag,
    f.icu_en_in48h_flag AS icu_en_in48h_flag,
    f.sp_initiated_hm_flag AS sp_initiated_hm_flag,
    f.ccuse_1h_ss_flag AS ccuse_1h_ss_flag,
    f.vent_flag AS vent_flag,
    f.vap_pt_flag AS vap_pt_flag,
    f.antibact_treat_flag AS antibact_treat_flag,
    f.pre_antibact_speci_test_flag AS pre_antibact_speci_test_flag,
    f.ms_ards_pt_flag AS ms_ards_pt_flag,
    f.ards_prone_flag AS ards_prone_flag,
    f.ards_prone_acc_flag AS ards_prone_acc_flag,
    f.abi_flag AS abi_flag,
    f.abi_assess_flag AS abi_assess_flag,
    f.ppv_initiated_sbi_flag AS ppv_initiated_sbi_flag,
    f.ppv_initiated_flag AS ppv_initiated_flag,
    f.restraint_flag AS restraint_flag,
    f.pi_flag AS pi_flag,
    f.icu_dvt_pt_flag AS icu_dvt_pt_flag,
    f.organ_donor_flag AS organ_donor_flag,
    f.vessel_cath_flag AS vessel_cath_flag,
    f.catheter_flag AS catheter_flag,
    f.current_status AS current_status,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.local_table_created_at AS local_table_created_at,
    f.lake_modified_at AS source_table_created_at
FROM tmp.tmp_icu_qctag_adm_final f
;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_final;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_main;

