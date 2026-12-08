# 作业: 肾病专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job536654215028736 - REN_QCTAG_HD_REC_60)

目标表：PUBLIC.REN_QCTAG_HD_REC


```sql
-- ============================================================
-- REN_QCTAG_HD_REC 肾病专业 HDW 抽取脚本
-- 目标表: public.REN_QCTAG_HD_REC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径来源: 肾病专业.xlsx ODS_SQL 列（G 列）
-- ============================================================
-- 口径来源：肾病专业.xlsx ODS_SQL 列 43/44/46/47/49/52/55/61/64/67/70/73/76/79/82/85/88/91 行
-- 血液透析患者识别：结算完成 + 结算明细收费项目为血液透析/血液滤过/血液透析滤过
-- 维持性判定：管理段内透析次数大于 3 次且平均间隔不超过 5 天
-- 完成率判定：管理期内实际检验期数占比不低于 70 个百分点
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_main;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_main
(
source_person_id numeric,
source_person_id_text varchar(64),
source_hospital_soid numeric,
source_hospital_soid_text varchar(64),
source_encounter_id numeric,
source_encounter_id_text varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_main
(
source_person_id,
source_person_id_text,
source_hospital_soid,
source_hospital_soid_text,
source_encounter_id,
source_encounter_id_text
)
SELECT DISTINCT
s.person_id AS source_person_id,
     -- 患者主键
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
     -- 患者主键文本键
s.hospital_soid AS source_hospital_soid,
     -- 机构主键
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
     -- 机构主键文本键
sd.encounter_id AS source_encounter_id,
     -- 就诊主键
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text -- 就诊主键文本键
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR sd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
     -- 患者主键
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
     -- 患者主键文本键
s.hospital_soid AS source_hospital_soid,
     -- 机构主键
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
     -- 机构主键文本键
sd.encounter_id AS source_encounter_id,
     -- 就诊主键
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text -- 就诊主键文本键
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR sd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
     -- 患者主键
lr.person_id AS source_person_id_text,
     -- 患者主键文本键
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
     -- 机构主键
lr.hospital_soid AS source_hospital_soid_text,
     -- 机构主键文本键
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
     -- 就诊主键
lr.encounter_id AS source_encounter_id_text -- 就诊主键文本键
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
-- public 层 local_table_created_at 是 varchar(64)（形如 'YYYY-MM-DD HH24:MI:SS.mmm'），
-- 直接与 ${QCTAG_INCREMENT_TIME} 比较会报 operator does not exist: character varying >= date，
-- 故比较前统一转 timestamp（ods_win60 的 lake_modified_at 本身是 timestamp，无需转换）
CAST(lr.local_table_created_at AS timestamp) >= ${QCTAG_INCREMENT_TIME}
OR CAST(rr.local_table_created_at AS timestamp) >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_main_key ON tmp.tmp_ren_qctag_hd_rec_main(source_person_id_text,
     source_hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_01_visit;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_01_visit
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
record_type varchar(16),
settled_at timestamp,
commodity_name varchar(256),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
encounter_type_code varchar(64),
hospital_area_id varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
source_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_01_visit
(
person_id_text,
hospital_soid_text,
encounter_id_text,
record_type,
settled_at,
commodity_name,
dept_id,
dept_no,
dept_name,
full_name,
birth_date,
gender_code,
encounter_type_code,
hospital_area_id,
hosp_scope_soid,
hospital_soid,
source_table_created_at
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
     -- 就诊主键文本
CAST('门诊' AS VARCHAR(16)) AS record_type,
     -- 就诊类别
s.settled_at AS settled_at,
     -- 本次透析结算时间
sd.commodity_name_chinese AS commodity_name,
     -- 血透收费项目名称
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
     -- 执行科室ID
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
     -- 执行科室编号
sd.exec_dept_name AS dept_name,
     -- 执行科室名称
r.full_name AS full_name,
     -- 患者姓名
CAST(r.birth_date AS DATE) AS birth_date,
     -- 出生日期
CAST(r.gender_code AS VARCHAR) AS gender_code,
     -- 性别代码
CAST('138138' AS VARCHAR) AS encounter_type_code,
     -- 门诊就诊类型代码
m.source_hospital_soid_text AS hospital_area_id,
     -- 院区标识（结算表无独立院区字段，取机构标识）
COALESCE(org.id,
     '1') AS hosp_scope_soid,
     -- 医疗机构SOID
hos.id AS hospital_soid,
     -- 院区SOID
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at -- 源表更新时间
FROM tmp.tmp_ren_qctag_hd_rec_main m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
     -- 就诊主键文本
CAST('住院' AS VARCHAR(16)) AS record_type,
     -- 就诊类别
s.settled_at AS settled_at,
     -- 本次透析结算时间
sd.commodity_name_chinese AS commodity_name,
     -- 血透收费项目名称
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
     -- 执行科室ID
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
     -- 执行科室编号
sd.exec_dept_name AS dept_name,
     -- 执行科室名称
ir.full_name AS full_name,
     -- 患者姓名
CAST(ir.birth_date AS DATE) AS birth_date,
     -- 出生日期
CAST(ir.gender_code AS VARCHAR) AS gender_code,
     -- 性别代码
CAST('145235' AS VARCHAR) AS encounter_type_code,
     -- 住院就诊类型代码
m.source_hospital_soid_text AS hospital_area_id,
     -- 院区标识（结算表无独立院区字段，取机构标识）
COALESCE(org.id,
     '1') AS hosp_scope_soid,
     -- 医疗机构SOID
hos.id AS hospital_soid,
     -- 院区SOID
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at -- 源表更新时间
FROM tmp.tmp_ren_qctag_hd_rec_main m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_01_key ON tmp.tmp_ren_qctag_hd_rec_01_visit(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_02_seg;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_02_seg
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
pd_start_at timestamp,
pd_dialysis_at timestamp,
session_cnt integer,
span_days integer,
dly_freq_week_avg numeric(9,
    2),
mhd_active_flag varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_02_seg
(
person_id_text,
hospital_soid_text,
pd_start_at,
pd_dialysis_at,
session_cnt,
span_days,
dly_freq_week_avg,
mhd_active_flag
)
SELECT
v.person_id_text AS person_id_text,
     -- 患者主键文本
v.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
MIN(v.settled_at) AS pd_start_at,
     -- 本管理段首次透析时间
MAX(v.settled_at) AS pd_dialysis_at,
     -- 本管理段末次透析时间
CAST(COUNT(DISTINCT CAST(v.settled_at AS DATE)) AS INTEGER) AS session_cnt,
     -- 本管理段透析次数
CAST(MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)) AS INTEGER) AS span_days,
     -- 本管理段跨度天数
CAST(ROUND(COUNT(DISTINCT CAST(v.settled_at AS DATE)) * 7.0
/ NULLIF(MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)) + 1,
     0),
     2) AS NUMERIC(9,
    2)) AS dly_freq_week_avg,
     -- 每周透析频次均值
CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS mhd_active_flag -- 维持性血液透析标志
FROM tmp.tmp_ren_qctag_hd_rec_01_visit v
GROUP BY
v.person_id_text,
v.hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_02_key ON tmp.tmp_ren_qctag_hd_rec_02_seg(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_02b_person;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_02b_person
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
record_type varchar(16),
encounter_type_code varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
hd_mode_name varchar(128),
hospital_area_id varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
source_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_02b_person
(
person_id_text,
hospital_soid_text,
encounter_id_text,
record_type,
encounter_type_code,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
dept_id,
dept_no,
dept_name,
hd_mode_name,
hospital_area_id,
hosp_scope_soid,
hospital_soid,
source_table_created_at
)
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
v.person_id_text AS person_id_text,
     -- 患者主键文本
v.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
v.encounter_id_text AS encounter_id_text,
     -- 末次透析就诊主键文本
v.record_type AS record_type,
     -- 末次透析就诊类别
v.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
v.full_name AS full_name,
     -- 患者姓名
v.birth_date AS birth_date,
     -- 出生日期
v.gender_code AS gender_code,
     -- 性别代码
gs.value_no AS gender_no,
     -- 性别编号
gs.value_desc AS gender_name,
     -- 性别名称
v.dept_id AS dept_id,
     -- 末次透析执行科室ID
v.dept_no AS dept_no,
     -- 末次透析执行科室编号
v.dept_name AS dept_name,
     -- 末次透析执行科室名称
CAST(
CASE
WHEN v.commodity_name LIKE '%血液透析滤过%' 
THEN '血液透析滤过'
WHEN v.commodity_name LIKE '%血液滤过%' 
THEN '血液滤过'
WHEN v.commodity_name LIKE '%血液透析%' 
THEN '血液透析'
END AS VARCHAR(128)) AS hd_mode_name,
     -- 末次透析模式名称
v.hospital_area_id AS hospital_area_id,
     -- 院区标识
v.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
v.hospital_soid AS hospital_soid,
     -- 院区SOID
v.source_table_created_at AS source_table_created_at -- 源表更新时间
FROM tmp.tmp_ren_qctag_hd_rec_01_visit v
LEFT JOIN public.value_set gs
ON CAST(v.gender_code AS VARCHAR) = gs.value_id
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_02b_key ON tmp.tmp_ren_qctag_hd_rec_02b_person(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_03_lis_item;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_03_lis_item
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
req_at timestamp,
is_cbc integer,
is_b2mg integer,
is_ipth integer,
is_iron integer,
is_prealb integer,
is_crp integer,
is_biochem integer
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_03_lis_item
(
person_id_text,
hospital_soid_text,
encounter_id_text,
req_at,
is_cbc,
is_b2mg,
is_ipth,
is_iron,
is_prealb,
is_crp,
is_biochem
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
lr.encounter_id AS encounter_id_text,
     -- 检验就诊主键文本
lr.req_at AS req_at,
     -- 检验申请时间
CASE 
WHEN it.item_name LIKE '%血常规%' 
OR it.item_name LIKE '%血细胞分析%' 
THEN 1 
ELSE 0 
END AS is_cbc,
     -- 血常规检验项目
CASE 
WHEN it.item_name LIKE '%β2微球蛋白%' 
OR UPPER(it.item_name) LIKE '%B2MG%' 
THEN 1 
ELSE 0 
END AS is_b2mg,
     -- β2微球蛋白检验项目
CASE 
WHEN UPPER(it.item_name) LIKE '%IPTH%' 
OR it.item_name LIKE '%甲状旁腺%' 
THEN 1 
ELSE 0 
END AS is_ipth,
     -- iPTH检验项目
CASE 
WHEN it.item_name LIKE '%铁蛋白%' 
OR UPPER(it.item_name) LIKE '%FERR%'
OR it.item_name LIKE '%转铁蛋白%' 
OR UPPER(it.item_name) LIKE '%TS%' 
THEN 1 
ELSE 0 
END AS is_iron,
     -- 铁蛋白和转铁蛋白饱和度项目
CASE 
WHEN it.item_name LIKE '%前白蛋白%' 
THEN 1 
ELSE 0 
END AS is_prealb,
     -- 前白蛋白检验项目
CASE 
WHEN UPPER(it.item_name) LIKE '%CRP%' 
OR it.item_name LIKE '%C反应蛋白%' 
THEN 1 
ELSE 0 
END AS is_crp,
     -- C反应蛋白检验项目
CASE 
WHEN it.item_name LIKE '%白蛋白%' 
OR it.item_name LIKE '%肌酐%' 
OR it.item_name LIKE '%钙%'
OR it.item_name LIKE '%磷%' 
THEN 1 
ELSE 0 
END AS is_biochem -- 血液生化检验项目
FROM tmp.tmp_ren_qctag_hd_rec_main m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_03_key ON tmp.tmp_ren_qctag_hd_rec_03_lis_item(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_04_lis_result;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_04_lis_result
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
req_at timestamp,
item_code varchar(16),
labtest_result numeric(9,
    2),
labtest_result_text varchar(500),
labtest_result_unit varchar(64),
is_biom4 integer,
is_hbvhcv integer
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_04_lis_result
(
person_id_text,
hospital_soid_text,
encounter_id_text,
req_at,
item_code,
labtest_result,
labtest_result_text,
labtest_result_unit,
is_biom4,
is_hbvhcv
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
rr.encounter_id AS encounter_id_text,
     -- 检验就诊主键文本
lr.req_at AS req_at,
     -- 检验申请时间
CAST(
CASE
WHEN rr.labtest_index_name LIKE '%血红蛋白%' 
THEN 'HGB'
WHEN rr.labtest_index_name LIKE '%白蛋白%' 
OR UPPER(rr.labtest_index_name) LIKE '%ALB%' 
THEN 'ALB'
WHEN rr.labtest_index_name LIKE '%血钙%' 
OR rr.labtest_index_name LIKE '%血清钙%'
OR rr.labtest_index_name LIKE '%总钙%' 
THEN 'CA'
WHEN rr.labtest_index_name LIKE '%血磷%' 
OR rr.labtest_index_name LIKE '%无机磷%'
OR rr.labtest_index_name LIKE '%血清磷%' 
THEN 'P'
WHEN UPPER(rr.labtest_index_name) LIKE '%IPTH%' 
OR rr.labtest_index_name LIKE '%甲状旁腺%' 
THEN 'IPTH'
WHEN rr.labtest_index_name LIKE '%β2微球蛋白%' 
THEN 'B2MG'
WHEN rr.labtest_index_name LIKE '%铁蛋白%' 
THEN 'FERR'
WHEN rr.labtest_index_name LIKE '%转铁蛋白饱和度%' 
THEN 'TSAT'
WHEN rr.labtest_index_name LIKE '%前白蛋白%' 
THEN 'PREALB'
WHEN UPPER(rr.labtest_index_name) LIKE '%CRP%' 
OR rr.labtest_index_name LIKE '%C反应蛋白%' 
THEN 'CRP'
END AS VARCHAR(16)) AS item_code,
     -- 检验项目归类编码
-- 检验结果数值：只取纯数值；定性结果（阳性/阴性）、带比较符（<0.01）、
-- 科学计数法、以及绝对值超出 numeric(9,
    2) 上限（>=10^7，如日期/条码误入）一律置 NULL，
-- 原文完整保留在 labtest_result_text，避免 numeric field overflow 中断整批抽取
CAST(
CASE
WHEN TRIM(rr.labtest_result) ~ '^[+-]?[0-9]+(\.[0-9]+)?$'
THEN 
CASE
WHEN ROUND(CAST(TRIM(rr.labtest_result) AS NUMERIC),
     2)
BETWEEN -9999999.99 
AND 9999999.99
THEN TRIM(rr.labtest_result)
END
END AS NUMERIC(9,
    2)) AS labtest_result,
CAST(rr.labtest_result AS VARCHAR(500)) AS labtest_result_text,
     -- 检验结果原文
REPLACE(UPPER(TRIM(rr.labtest_result_unit)),
     '／',
     '/') AS labtest_result_unit,
     -- 检验结果单位
CASE 
WHEN rr.labtest_index_name ~ '乙型肝炎|丙型肝炎|梅毒|艾滋'
OR rr.labtest_index_name ~ 'HCV|HBV|A-TP|HIV' 
THEN 1 
ELSE 0 
END AS is_biom4,
     -- 血源性传染病标志物检验
CASE 
WHEN rr.labtest_index_name ~ '乙型肝炎|丙型肝炎'
OR rr.labtest_index_name ~ 'HCV|HBV' 
THEN 1 
ELSE 0 
END AS is_hbvhcv -- 乙肝丙肝检验
FROM tmp.tmp_ren_qctag_hd_rec_main m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_04_key ON tmp.tmp_ren_qctag_hd_rec_04_lis_result(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_05_item_stat;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_05_item_stat
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
cbc_quarter_cnt integer,
biochem_quarter_cnt integer,
b2mg_half_cnt integer,
ipth_half_cnt integer,
iron_half_cnt integer,
prealb_half_cnt integer,
crp_half_cnt integer
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_05_item_stat
(
person_id_text,
hospital_soid_text,
cbc_quarter_cnt,
biochem_quarter_cnt,
b2mg_half_cnt,
ipth_half_cnt,
iron_half_cnt,
prealb_half_cnt,
crp_half_cnt
)
SELECT
i.person_id_text AS person_id_text,
     -- 患者主键文本
i.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_cbc = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || CAST(EXTRACT(QUARTER 
FROM i.req_at) AS VARCHAR) 
END) AS INTEGER) AS cbc_quarter_cnt,
     -- 血常规有检验的季度数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_biochem = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || CAST(EXTRACT(QUARTER 
FROM i.req_at) AS VARCHAR) 
END) AS INTEGER) AS biochem_quarter_cnt,
     -- 血液生化有检验的季度数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_b2mg = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS b2mg_half_cnt,
     -- β2微球蛋白有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_ipth = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS ipth_half_cnt,
     -- iPTH有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_iron = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS iron_half_cnt,
     -- 铁蛋白转铁蛋白饱和度有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_prealb = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS prealb_half_cnt,
     -- 前白蛋白有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_crp = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS crp_half_cnt -- C反应蛋白有检验的半年数
FROM tmp.tmp_ren_qctag_hd_rec_03_lis_item i
GROUP BY
i.person_id_text,
i.hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_05_key ON tmp.tmp_ren_qctag_hd_rec_05_item_stat(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_06_result_stat;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_06_result_stat
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
biom_cnt integer,
biom_half_cnt integer,
hbvhcv_pos_cnt integer,
b2_mg numeric(9,
    2),
hgb numeric(9,
    2),
hgb_unit varchar(64),
serum_ca numeric(9,
    2),
serum_ca_unit varchar(64),
serum_p numeric(9,
    2),
serum_p_unit varchar(64),
intact_pth numeric(9,
    2),
intact_pth_unit varchar(64),
serum_alb numeric(9,
    2),
prealb numeric(9,
    2),
crp numeric(9,
    2),
serum_ferr numeric(9,
    2),
transf_sat numeric(9,
    2)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_06_result_stat
(
person_id_text,
hospital_soid_text,
biom_cnt,
biom_half_cnt,
hbvhcv_pos_cnt,
b2_mg,
hgb,
hgb_unit,
serum_ca,
serum_ca_unit,
serum_p,
serum_p_unit,
intact_pth,
intact_pth_unit,
serum_alb,
prealb,
crp,
serum_ferr,
transf_sat
)
SELECT
r.person_id_text AS person_id_text,
     -- 患者主键文本
r.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_biom4 = 1 
THEN r.req_at 
END) AS INTEGER) AS biom_cnt,
     -- 传染病标志物检验次数
CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_biom4 = 1
THEN TO_CHAR(r.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM r.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS biom_half_cnt,
     -- 传染病标志物有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_hbvhcv = 1
AND r.labtest_result_text ~ '阳' 
THEN r.req_at 
END) AS INTEGER) AS hbvhcv_pos_cnt,
     -- 乙肝丙肝阳性结果次数
MAX(
CASE 
WHEN r.item_code = 'B2MG' 
THEN r.labtest_result 
END) AS b2_mg,
     -- β2微球蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'HGB' 
THEN r.labtest_result 
END) AS hgb,
     -- 血红蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'HGB' 
THEN r.labtest_result_unit 
END) AS hgb_unit,
     -- 血红蛋白单位
MAX(
CASE 
WHEN r.item_code = 'CA' 
THEN r.labtest_result 
END) AS serum_ca,
     -- 血清钙最近值
MAX(
CASE 
WHEN r.item_code = 'CA' 
THEN r.labtest_result_unit 
END) AS serum_ca_unit,
     -- 血清钙单位
MAX(
CASE 
WHEN r.item_code = 'P' 
THEN r.labtest_result 
END) AS serum_p,
     -- 血清磷最近值
MAX(
CASE 
WHEN r.item_code = 'P' 
THEN r.labtest_result_unit 
END) AS serum_p_unit,
     -- 血清磷单位
MAX(
CASE 
WHEN r.item_code = 'IPTH' 
THEN r.labtest_result 
END) AS intact_pth,
     -- 甲状旁腺激素最近值
MAX(
CASE 
WHEN r.item_code = 'IPTH' 
THEN r.labtest_result_unit 
END) AS intact_pth_unit,
     -- 甲状旁腺激素单位
MAX(
CASE 
WHEN r.item_code = 'ALB' 
THEN r.labtest_result 
END) AS serum_alb,
     -- 血清白蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'PREALB' 
THEN r.labtest_result 
END) AS prealb,
     -- 前白蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'CRP' 
THEN r.labtest_result 
END) AS crp,
     -- C反应蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'FERR' 
THEN r.labtest_result 
END) AS serum_ferr,
     -- 血清铁蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'TSAT' 
THEN r.labtest_result 
END) AS transf_sat -- 转铁蛋白饱和度最近值
FROM tmp.tmp_ren_qctag_hd_rec_04_lis_result r
GROUP BY
r.person_id_text,
r.hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_06_key ON tmp.tmp_ren_qctag_hd_rec_06_result_stat(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_07_rate;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_07_rate
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
hd_biom_flag varchar(8),
hd_biom_6m_4item_flag varchar(8),
hd_hbv_hcv_inc_flag varchar(8),
hd_b2m_6m_flag varchar(8),
hd_blood_3m_flag varchar(8),
hd_biochem_3m_13item_flag varchar(8),
hd_ipth_6m_flag varchar(8),
hd_iron_6m_flag varchar(8),
hd_prealb_6m_flag varchar(8),
hd_crp_6m_flag varchar(8),
hd_ra_pass_flag varchar(8),
hd_ckdmbd_pass_flag varchar(8),
hd_alb_pass_flag varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_07_rate
(
person_id_text,
hospital_soid_text,
hd_biom_flag,
hd_biom_6m_4item_flag,
hd_hbv_hcv_inc_flag,
hd_b2m_6m_flag,
hd_blood_3m_flag,
hd_biochem_3m_13item_flag,
hd_ipth_6m_flag,
hd_iron_6m_flag,
hd_prealb_6m_flag,
hd_crp_6m_flag,
hd_ra_pass_flag,
hd_ckdmbd_pass_flag,
hd_alb_pass_flag
)
SELECT
s.person_id_text AS person_id_text,
     -- 患者主键文本
s.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(
CASE 
WHEN COALESCE(rs.biom_cnt,
     0) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_biom_flag,
     -- 新入血透患者传染病标志物检验标志
CAST(
CASE 
WHEN COALESCE(rs.biom_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_biom_6m_4item_flag,
     -- 每6个月传染病标志物检验完成标志
CAST(
CASE 
WHEN COALESCE(rs.hbvhcv_pos_cnt,
     0) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_hbv_hcv_inc_flag,
     -- 乙肝丙肝新增阳性标志
CAST(
CASE 
WHEN COALESCE(it.b2mg_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_b2m_6m_flag,
     -- 每6个月β2微球蛋白检验完成标志
CAST(
CASE 
WHEN COALESCE(it.cbc_quarter_cnt,
     0) * 100.0 / 4 >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_blood_3m_flag,
     -- 每3个月血常规检验完成标志
CAST(
CASE 
WHEN COALESCE(it.biochem_quarter_cnt,
     0) * 100.0 / 4 >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_biochem_3m_13item_flag,
     -- 每3个月血液生化检验完成标志
CAST(
CASE 
WHEN COALESCE(it.ipth_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_ipth_6m_flag,
     -- 每6个月iPTH检验完成标志
CAST(
CASE 
WHEN COALESCE(it.iron_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_iron_6m_flag,
     -- 每6个月铁蛋白转铁蛋白饱和度检验完成标志
CAST(
CASE 
WHEN COALESCE(it.prealb_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_prealb_6m_flag,
     -- 每6个月血清前白蛋白检验完成标志
CAST(
CASE 
WHEN COALESCE(it.crp_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_crp_6m_flag,
     -- 每6个月C反应蛋白检验完成标志
CAST(
CASE 
WHEN rs.hgb >= 110 
AND rs.hgb_unit = 'G/L' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_ra_pass_flag,
     -- 血红蛋白达标标志
CAST(
CASE 
WHEN rs.serum_ca BETWEEN 2.10 
AND 2.50 
AND rs.serum_ca_unit = 'MMOL/L'
AND rs.serum_p BETWEEN 1.13 
AND 1.78 
AND rs.serum_p_unit = 'MMOL/L'
AND rs.intact_pth BETWEEN 2.60 
AND 83.70 
AND rs.intact_pth_unit = 'PMOL/L'
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_ckdmbd_pass_flag,
     -- CKD-MBD指标控制达标标志
CAST(
CASE 
WHEN rs.serum_alb >= 35 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_alb_pass_flag -- 血清白蛋白达标标志
FROM tmp.tmp_ren_qctag_hd_rec_02_seg s
LEFT JOIN tmp.tmp_ren_qctag_hd_rec_05_item_stat it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_hd_rec_06_result_stat rs
ON s.person_id_text = rs.person_id_text
AND s.hospital_soid_text = rs.hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_07_key ON tmp.tmp_ren_qctag_hd_rec_07_rate(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_07_qc;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_07_qc
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
spktv_urr_flag varchar(8),
weight_gain_flag varchar(8),
bp_flag varchar(8),
avf_long_flag varchar(8),
weight_gain_ratio numeric(9,
    2)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_07_qc
(
person_id_text,
hospital_soid_text,
spktv_urr_flag,
weight_gain_flag,
bp_flag,
avf_long_flag,
weight_gain_ratio
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(MAX(q.spktv_urr_control_flag) AS VARCHAR(8)) AS spktv_urr_flag,
     -- 尿素清除指数与尿素下降率达标标志
CAST(MAX(q.weight_gain_control_flag) AS VARCHAR(8)) AS weight_gain_flag,
     -- 透析间期体重增长达标标志
CAST(MAX(q.avf_used_for_ltime_flag) AS VARCHAR(8)) AS avf_long_flag,
     -- 动静脉内瘘长期使用标志
CAST(MAX(q.bp_control_flag) AS VARCHAR(8)) AS bp_flag,
     -- 血压控制达标标志
-- 源列 public.dial_patient_qc.weight_gain_ratio 是 numeric(10,
    2)（整数最多 8 位），
-- 直接收窄到 numeric(9,
    2) 遇到 >=10^7 的脏值会 numeric field overflow，故先判范围再转换
CAST(
CASE 
WHEN MAX(q.weight_gain_ratio) BETWEEN -9999999.99 
AND 9999999.99
THEN MAX(q.weight_gain_ratio) 
END AS NUMERIC(9,
    2)) AS weight_gain_ratio -- 透析间期体重增长比例
FROM tmp.tmp_ren_qctag_hd_rec_main m
INNER JOIN public.dial_patient_qc q
ON m.source_person_id_text = q.person_id
WHERE
COALESCE(q.is_del,
     0) = 0
GROUP BY
m.source_person_id_text,
m.source_hospital_soid_text
;
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_99_final;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_99_final
(
pd_rec_id varchar(64),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
hd_flag varchar(8),
pd_dialysis_at timestamp,
hd_mode_name varchar(128),
hd_exec_status_no varchar(32),
hd_exec_status_name varchar(64),
pd_start_at timestamp,
pd_active_flag varchar(8),
dly_freq_week_avg numeric(9,
    2),
b2_mg numeric(9,
    2),
hgb numeric(9,
    2),
serum_ca numeric(9,
    2),
serum_p numeric(9,
    2),
intact_pth numeric(9,
    2),
serum_alb numeric(9,
    2),
prealb numeric(9,
    2),
crp numeric(9,
    2),
serum_ferr numeric(9,
    2),
transf_sat numeric(9,
    2),
idwg_ratio numeric(9,
    2),
hd_biom_flag varchar(8),
mhd_active_flag varchar(8),
hd_biom_6m_4item_flag varchar(8),
hd_hbv_hcv_inc_flag varchar(8),
hd_adq_pass_flag varchar(8),
hd_b2m_6m_flag varchar(8),
hd_idwg_pass_flag varchar(8),
hd_avf_long_term_flag varchar(8),
hd_blood_3m_flag varchar(8),
hd_biochem_3m_13item_flag varchar(8),
hd_ipth_6m_flag varchar(8),
hd_iron_6m_flag varchar(8),
hd_prealb_6m_flag varchar(8),
hd_crp_6m_flag varchar(8),
hd_bp_pass_flag varchar(8),
hd_ra_pass_flag varchar(8),
hd_ckdmbd_pass_flag varchar(8),
hd_alb_pass_flag varchar(8),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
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
INSERT INTO tmp.tmp_ren_qctag_hd_rec_99_final
(
pd_rec_id,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
dept_id,
dept_no,
dept_name,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
hd_flag,
pd_dialysis_at,
hd_mode_name,
hd_exec_status_no,
hd_exec_status_name,
pd_start_at,
pd_active_flag,
dly_freq_week_avg,
b2_mg,
hgb,
serum_ca,
serum_p,
intact_pth,
serum_alb,
prealb,
crp,
serum_ferr,
transf_sat,
idwg_ratio,
hd_biom_flag,
mhd_active_flag,
hd_biom_6m_4item_flag,
hd_hbv_hcv_inc_flag,
hd_adq_pass_flag,
hd_b2m_6m_flag,
hd_idwg_pass_flag,
hd_avf_long_term_flag,
hd_blood_3m_flag,
hd_biochem_3m_13item_flag,
hd_ipth_6m_flag,
hd_iron_6m_flag,
hd_prealb_6m_flag,
hd_crp_6m_flag,
hd_bp_pass_flag,
hd_ra_pass_flag,
hd_ckdmbd_pass_flag,
hd_alb_pass_flag,
hospital_area_id,
hospital_area_no,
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
CAST(p.person_id_text || '_' || TO_CHAR(s.pd_start_at,
     'YYYYMMDDHH24MISS') AS VARCHAR(64)) AS pd_rec_id,
     -- 透析记录ID
p.person_id_text AS person_id,
     -- 患者ID
p.full_name AS full_name,
     -- 患者姓名
p.birth_date AS birth_date,
     -- 出生日期
p.gender_code AS gender_code,
     -- 性别代码
p.gender_no AS gender_no,
     -- 性别编号
p.gender_name AS gender_name,
     -- 性别名称
p.dept_id AS dept_id,
     -- 科室ID
p.dept_no AS dept_no,
     -- 科室编号
p.dept_name AS dept_name,
     -- 科室名称
p.encounter_id_text AS encounter_id,
     -- 末次透析就诊ID
p.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
et.value_no AS encounter_type_no,
     -- 就诊类型编号
et.value_desc AS encounter_type_name,
     -- 就诊类型名称
CAST('98175' AS VARCHAR(8)) AS hd_flag,
     -- 血液透析标志
s.pd_dialysis_at AS pd_dialysis_at,
     -- 末次透析时间
p.hd_mode_name AS hd_mode_name,
     -- 透析模式名称
CAST('952093' AS VARCHAR(32)) AS hd_exec_status_no,
     -- 执行状态代码
CAST('结算完成' AS VARCHAR(64)) AS hd_exec_status_name,
     -- 执行状态名称
s.pd_start_at AS pd_start_at,
     -- 本次管理开始时间
s.mhd_active_flag AS pd_active_flag,
     -- 在透标志
s.dly_freq_week_avg AS dly_freq_week_avg,
     -- 每周透析频次均值
vv.b2_mg AS b2_mg,
     -- β2微球蛋白
vv.hgb AS hgb,
     -- 血红蛋白
vv.serum_ca AS serum_ca,
     -- 血清钙
vv.serum_p AS serum_p,
     -- 血清磷
vv.intact_pth AS intact_pth,
     -- 全段甲状旁腺激素
vv.serum_alb AS serum_alb,
     -- 血清白蛋白
vv.prealb AS prealb,
     -- 前白蛋白
vv.crp AS crp,
     -- C反应蛋白
vv.serum_ferr AS serum_ferr,
     -- 血清铁蛋白
vv.transf_sat AS transf_sat,
     -- 转铁蛋白饱和度
q.weight_gain_ratio AS idwg_ratio,
     -- 透析间期体重增长比例
rt.hd_biom_flag AS hd_biom_flag,
     -- 新入患者传染病标志物检验标志
s.mhd_active_flag AS mhd_active_flag,
     -- 维持性血液透析标志
rt.hd_biom_6m_4item_flag AS hd_biom_6m_4item_flag,
     -- 传染病标志物定时检验标志
rt.hd_hbv_hcv_inc_flag AS hd_hbv_hcv_inc_flag,
     -- 乙肝丙肝新增阳性标志
COALESCE(q.spktv_urr_flag,
     '98176') AS hd_adq_pass_flag,
     -- 尿素清除指数控制达标标志
rt.hd_b2m_6m_flag AS hd_b2m_6m_flag,
     -- β2微球蛋白定时检验标志
COALESCE(q.weight_gain_flag,
     '98176') AS hd_idwg_pass_flag,
     -- 体重增长控制达标标志
COALESCE(q.avf_long_flag,
     '98176') AS hd_avf_long_term_flag,
     -- 动静脉内瘘长期使用标志
rt.hd_blood_3m_flag AS hd_blood_3m_flag,
     -- 血常规定时检验标志
rt.hd_biochem_3m_13item_flag AS hd_biochem_3m_13item_flag,
     -- 血液生化定时检验标志
rt.hd_ipth_6m_flag AS hd_ipth_6m_flag,
     -- iPTH定时检验标志
rt.hd_iron_6m_flag AS hd_iron_6m_flag,
     -- 铁蛋白转铁蛋白饱和度定时检验标志
rt.hd_prealb_6m_flag AS hd_prealb_6m_flag,
     -- 前白蛋白定时检验标志
rt.hd_crp_6m_flag AS hd_crp_6m_flag,
     -- C反应蛋白定时检验标志
COALESCE(q.bp_flag,
     '98176') AS hd_bp_pass_flag,
     -- 血压控制达标标志
rt.hd_ra_pass_flag AS hd_ra_pass_flag,
     -- 肾性贫血控制达标标志
rt.hd_ckdmbd_pass_flag AS hd_ckdmbd_pass_flag,
     -- CKD-MBD控制达标标志
rt.hd_alb_pass_flag AS hd_alb_pass_flag,
     -- 血清白蛋白控制达标标志
p.hospital_area_id AS hospital_area_id,
     -- 院区ID
p.hospital_area_id AS hospital_area_no,
     -- 院区编号（源无独立院区编号，取院区标识）
p.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
p.hospital_soid AS hospital_soid,
     -- 院区SOID
CAST('WIN60' AS VARCHAR(64)) AS sys_soid,
     -- 系统SOID
CAST(0 AS SMALLINT) AS is_del,
     -- 删除标志
CLOCK_TIMESTAMP() AS created_at,
     -- 创建时间
CLOCK_TIMESTAMP() AS modified_at,
     -- 修改时间
CAST('WIN60' AS VARCHAR(32)) AS sys_data_source,
     -- 系统数据来源
CAST('0' AS VARCHAR(8)) AS is_sync,
     -- 同步标志
CLOCK_TIMESTAMP() AS local_created_at,
     -- 本地创建时间
CLOCK_TIMESTAMP() AS local_modified_at,
     -- 本地修改时间
p.source_table_created_at AS source_table_created_at,
     -- 源表创建时间
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS local_table_created_at -- 本地表创建时间
FROM tmp.tmp_ren_qctag_hd_rec_02_seg s
INNER JOIN tmp.tmp_ren_qctag_hd_rec_02b_person p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_hd_rec_07_rate rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_hd_rec_06_result_stat vv
ON s.person_id_text = vv.person_id_text
AND s.hospital_soid_text = vv.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_hd_rec_07_qc q
ON s.person_id_text = q.person_id_text
AND s.hospital_soid_text = q.hospital_soid_text
LEFT JOIN public.value_set et
ON CAST(p.encounter_type_code AS VARCHAR) = et.value_id
;
DELETE 
FROM public.ren_qctag_hd_rec t
USING tmp.tmp_ren_qctag_hd_rec_main m
WHERE
t.person_id = m.source_person_id_text
AND t.hosp_scope_soid = m.source_hospital_soid_text
;
INSERT INTO public.ren_qctag_hd_rec
(
pd_rec_id,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
dept_id,
dept_no,
dept_name,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
hd_flag,
pd_dialysis_at,
hd_mode_name,
hd_exec_status_no,
hd_exec_status_name,
pd_start_at,
pd_active_flag,
dly_freq_week_avg,
b2_mg,
hgb,
serum_ca,
serum_p,
intact_pth,
serum_alb,
prealb,
crp,
serum_ferr,
transf_sat,
idwg_ratio,
hd_biom_flag,
mhd_active_flag,
hd_biom_6m_4item_flag,
hd_hbv_hcv_inc_flag,
hd_adq_pass_flag,
hd_b2m_6m_flag,
hd_idwg_pass_flag,
hd_avf_long_term_flag,
hd_blood_3m_flag,
hd_biochem_3m_13item_flag,
hd_ipth_6m_flag,
hd_iron_6m_flag,
hd_prealb_6m_flag,
hd_crp_6m_flag,
hd_bp_pass_flag,
hd_ra_pass_flag,
hd_ckdmbd_pass_flag,
hd_alb_pass_flag,
hospital_area_id,
hospital_area_no,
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
f.pd_rec_id,
f.person_id,
f.full_name,
f.birth_date,
f.gender_code,
f.gender_no,
f.gender_name,
f.dept_id,
f.dept_no,
f.dept_name,
f.encounter_id,
f.encounter_type_code,
f.encounter_type_no,
f.encounter_type_name,
f.hd_flag,
f.pd_dialysis_at,
f.hd_mode_name,
f.hd_exec_status_no,
f.hd_exec_status_name,
f.pd_start_at,
f.pd_active_flag,
f.dly_freq_week_avg,
f.b2_mg,
f.hgb,
f.serum_ca,
f.serum_p,
f.intact_pth,
f.serum_alb,
f.prealb,
f.crp,
f.serum_ferr,
f.transf_sat,
f.idwg_ratio,
f.hd_biom_flag,
f.mhd_active_flag,
f.hd_biom_6m_4item_flag,
f.hd_hbv_hcv_inc_flag,
f.hd_adq_pass_flag,
f.hd_b2m_6m_flag,
f.hd_idwg_pass_flag,
f.hd_avf_long_term_flag,
f.hd_blood_3m_flag,
f.hd_biochem_3m_13item_flag,
f.hd_ipth_6m_flag,
f.hd_iron_6m_flag,
f.hd_prealb_6m_flag,
f.hd_crp_6m_flag,
f.hd_bp_pass_flag,
f.hd_ra_pass_flag,
f.hd_ckdmbd_pass_flag,
f.hd_alb_pass_flag,
f.hospital_area_id,
f.hospital_area_no,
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
FROM tmp.tmp_ren_qctag_hd_rec_99_final f
;
```

