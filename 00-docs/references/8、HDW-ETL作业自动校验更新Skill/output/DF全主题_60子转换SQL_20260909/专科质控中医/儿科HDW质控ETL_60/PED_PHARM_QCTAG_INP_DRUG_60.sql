-- 儿科参考：住院用药事实表 HDW ETL（Greenplum 6 兼容）



-- 目标表：public.pharm_qctag_inp_drug



-- 来源：ods_win60.inp_cli_order_item、inp_cli_order、inpatient_encounter、medicine、medicine_detail



-- Flag 值域：98175=是，98176=否；无对应可验证事件时输出 98176。



-- IVF_FLAG/IV_ROUTE_FLAG/IVPUMP_FLAG=从ord.dosage_route_code推导静脉给药/输液泵标志（通过给药途径分类CTE确定）



-- 增量参数：${QCTAG_INCREMENT_TIME}，由调度系统替换为 timestamp 字面量。



-- 儿科年龄阈值：14（硬编码，调度系统不传递参数时使用默认值）







BEGIN;







-- ============================================================



-- Step 1: 增量主键临时表



-- ============================================================



DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_main;







CREATE TABLE tmp.tmp_pharm_qctag_inp_drug_main



(



    cli_order_item_id varchar(64),



    sys_soid varchar(64)



);







INSERT INTO tmp.tmp_pharm_qctag_inp_drug_main



(



    cli_order_item_id,



    sys_soid



)



SELECT DISTINCT



    item.cli_order_item_id::varchar(64),



    'WIN60'::varchar(64)



FROM ods_win60.inp_cli_order_item item



WHERE item.modified_at >= ${QCTAG_INCREMENT_TIME};







CREATE INDEX idx_tmp_pharm_qctag_inp_drug_main_key



ON tmp.tmp_pharm_qctag_inp_drug_main(cli_order_item_id, sys_soid);







-- ============================================================



-- Step 2: DELETE 变更的旧数据



-- ============================================================



DELETE FROM public.pharm_qctag_inp_drug target



USING tmp.tmp_pharm_qctag_inp_drug_main m



WHERE target.cli_order_item_id = m.cli_order_item_id



  AND target.sys_soid = m.sys_soid;







-- ============================================================



-- 给药途径分类 CTE（静脉给药 / 输液泵）：统一维护，避免硬编码



-- ============================================================







-- ============================================================



-- Step 3: INSERT 新数据



-- ============================================================



WITH iv_route_set AS (



    SELECT UPPER(TRIM(v))::varchar(64) AS route_code



    FROM (VALUES ('IV'), ('IVGTT'), ('IVP'), ('01'), ('04'), ('05')) AS t(v)



),



pump_route_set AS (



    SELECT UPPER(TRIM(v))::varchar(64) AS route_code



    FROM (VALUES ('PUMP'), ('IP'), ('IVP'), ('03')) AS t(v)



)



INSERT INTO public.pharm_qctag_inp_drug (



    cli_order_item_id, cli_order_id, encounter_id,



    encounter_type_code, encounter_type_no, encounter_type_name,



    person_id, full_name, birth_date, gender_code, gender_no, gender_name,



    med_dispensed_at, stat_date,



    med_type_code, med_type_no, med_type_name,



    medicine_id, medicine_primary_no, medicine_name, medicine_spec,



    dosage_route_id, dosage_route_no, dosage_route_name,



    dose, dose_unit_id, dose_unit_no, dose_unit_name,



    volume_ml, qty, ddd_value, ddd_unit_code, ddd_unit_no, ddd_unit_desc, ddd_count,



    ivf_flag, iv_route_flag, ivpump_flag, ab_flag, ab_special_flag, key_drug_mon_flag,



    ped_dept_flag,



    current_status, hospital_area_id, hospital_area_no,



    hosp_scope_soid, hospital_soid, sys_soid, is_del, created_at, modified_at,



    sys_data_source, is_sync, local_created_at, local_modified_at,



    source_table_created_at, local_table_created_at



)



SELECT



    item.cli_order_item_id::varchar(64),



    item.cli_order_id::varchar(64),



    ord.encounter_id::varchar(64),



    ord.encounter_type_code::varchar(64),



    encounter_type_vs.value_no::varchar(64),



    encounter_type_vs.value_desc::varchar(128),



    ord.person_id::varchar(64),



    enc.full_name,



    enc.birth_date,



    enc.gender_code::varchar(64),



    gender_vs.value_no::varchar(64),



    gender_vs.value_desc::varchar(128),



    COALESCE(ord.last_exec_time, ord.first_exec_time, ord.start_at, ord.prescribed_at),



    COALESCE(ord.last_exec_time, ord.first_exec_time, ord.start_at, ord.prescribed_at),



    item.cs_type_code::varchar(64),



    med_type_vs.value_no::varchar(64),



    med_type_vs.value_desc::varchar(128),



    med.medicine_id::varchar(64),



    med.medicine_primary_no,



    COALESCE(med.commodity_name_chinese, item.goods_name, item.cs_name),



    COALESCE(med.pack_spec, item.goods_spec),



    ord.dosage_route_code::varchar(64),



    dosage_route_vs.value_no::varchar(64),



    dosage_route_vs.value_desc::varchar(128),



    NULLIF(regexp_replace(item.dose::text, '[^0-9.+-]', '', 'g'), '')::numeric,



    item.dose_unit_code::varchar(64),



    dose_unit_vs.value_no::varchar(64),



    dose_unit_vs.value_desc::varchar(128),



    NULL::numeric,



    NULLIF(regexp_replace(item.prescribed_qty::text, '[^0-9.+-]', '', 'g'), '')::numeric,



    NULLIF(regexp_replace(med_detail.ddd_value::text, '[^0-9.+-]', '', 'g'), '')::numeric,



    med_detail.ddd_unit_code::varchar(64),



    med_detail.ddd_unit_code::varchar(64),



    NULL::varchar(128),



    CASE WHEN NULLIF(regexp_replace(med_detail.ddd_value::text, '[^0-9.+-]', '', 'g'), '')::numeric IS NOT NULL



         AND NULLIF(regexp_replace(med_detail.ddd_value::text, '[^0-9.+-]', '', 'g'), '')::numeric != 0



         AND NULLIF(regexp_replace(item.prescribed_qty::text, '[^0-9.+-]', '', 'g'), '')::numeric IS NOT NULL



    THEN NULLIF(regexp_replace(item.prescribed_qty::text, '[^0-9.+-]', '', 'g'), '')::numeric



         / NULLIF(regexp_replace(med_detail.ddd_value::text, '[^0-9.+-]', '', 'g'), '')::numeric END,



    CASE WHEN iv_route_set.route_code IS NOT NULL THEN '98175' ELSE '98176' END::varchar(8),  -- IVF_FLAG（静脉输液），源自ord.dosage_route_code



    CASE WHEN iv_route_set.route_code IS NOT NULL THEN '98175' ELSE '98176' END::varchar(8),  -- IV_ROUTE_FLAG（静脉给药途径），源自ord.dosage_route_code



    CASE WHEN pump_route_set.route_code IS NOT NULL THEN '98175' ELSE '98176' END::varchar(8),  -- IVPUMP_FLAG（输液泵），源自ord.dosage_route_code



    CASE WHEN COALESCE(NULLIF(item.antibactrl_level_code::text, ''), '0') != '0' THEN '98175' ELSE '98176' END::varchar(8),  -- AB_FLAG（抗生素级别），源自item.antibactrl_level_code



    CASE WHEN COALESCE(NULLIF(item.antibact_therapy_class_code::text, ''), '0') != '0' THEN '98175' ELSE '98176' END::varchar(8),  -- AB_SPECIAL_FLAG（特殊抗生素），源自item.antibact_therapy_class_code



    CASE WHEN COALESCE(NULLIF(med_detail.nation_monitored_medicine_flag::text, ''), '0') != '0' THEN '98175' ELSE '98176' END::varchar(8),  -- KEY_DRUG_MON_FLAG（国家重点监控药品），源自med_detail



    CASE WHEN (COALESCE(enc.current_dept_name, '') LIKE '%儿科%'



            OR COALESCE(enc.current_dept_name, '') LIKE '%儿内科%'



            OR COALESCE(enc.current_dept_name, '') LIKE '%儿外科%'



            OR COALESCE(enc.current_dept_name, '') LIKE '%新生儿%'



            OR (enc.birth_date IS NOT NULL



                AND EXTRACT(YEAR FROM AGE(CURRENT_DATE, enc.birth_date)) <= 14))



         THEN '98175' ELSE '98176' END::varchar(8),  -- PED_DEPT_FLAG（儿科科室标志，年龄阈值 14）



    ord.cli_order_status::varchar(64),



    NULL::varchar(64),          -- HOSPITAL_AREA_ID



    NULL::varchar(64),          -- HOSPITAL_AREA_NO



    COALESCE(org.id::varchar(64), '1'),



    org.id::varchar(64),



    'WIN60'::varchar(64),



    COALESCE(NULLIF(item.is_del::text, ''), '0')::smallint,



    item.created_at,



    item.modified_at,



    'WIN60'::varchar(64),



    '0'::varchar(8),



    clock_timestamp(),



    clock_timestamp(),



    item.modified_at::varchar(64),



    clock_timestamp()::varchar(64)



FROM tmp.tmp_pharm_qctag_inp_drug_main m



JOIN ods_win60.inp_cli_order_item item



  ON m.cli_order_item_id = item.cli_order_item_id::varchar(64)



JOIN ods_win60.inp_cli_order ord



  ON ord.cli_order_id = item.cli_order_id



 AND ord.hospital_soid = item.hospital_soid



 AND COALESCE(NULLIF(ord.is_del::text, ''), '0') = '0'



LEFT JOIN ods_win60.inpatient_encounter enc



  ON enc.encounter_id = ord.encounter_id



 AND enc.hospital_soid = ord.hospital_soid



 AND COALESCE(NULLIF(enc.is_del::text, ''), '0') = '0'



LEFT JOIN ods_win60.medicine med



  ON med.cs_id = item.cs_id



 AND med.hospital_soid = item.hospital_soid



 AND COALESCE(NULLIF(med.is_del::text, ''), '0') = '0'



LEFT JOIN ods_win60.medicine_detail med_detail



  ON med_detail.medicine_id = med.medicine_id



 AND med_detail.hospital_soid = med.hospital_soid



 AND COALESCE(NULLIF(med_detail.is_del::text, ''), '0') = '0'



LEFT JOIN public.value_set encounter_type_vs
  ON ord.encounter_type_code::varchar(64) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
  ON enc.gender_code::varchar(64) = gender_vs.value_id
LEFT JOIN public.value_set med_type_vs
  ON item.cs_type_code::varchar(64) = med_type_vs.value_id
LEFT JOIN public.value_set dosage_route_vs
  ON ord.dosage_route_code::varchar(64) = dosage_route_vs.value_id
LEFT JOIN public.value_set dose_unit_vs
  ON item.dose_unit_code::varchar(64) = dose_unit_vs.value_id

LEFT JOIN public.basedata_organization org



  ON CAST(ord.hospital_soid AS VARCHAR) = TRIM(org.code)



 AND COALESCE(NULLIF(org.is_del::text, ''), '0') = '0'



LEFT JOIN iv_route_set



  ON UPPER(COALESCE(ord.dosage_route_code::text, '')) = iv_route_set.route_code



LEFT JOIN pump_route_set



  ON UPPER(COALESCE(ord.dosage_route_code::text, '')) = pump_route_set.route_code



WHERE COALESCE(NULLIF(item.is_del::text, ''), '0') = '0';







-- ============================================================



-- Step 4: 清理临时表



-- ============================================================



DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_main;







COMMIT;



