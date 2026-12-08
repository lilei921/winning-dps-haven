# 作业: 医技检查消化内镜质控_60 - SQL脚本

共 6 个子作业

## 子作业 1 (job498760370102986755 - MEDTECH_DICT_ENDO_LEVEL_60)

目标表：PUBLIC.MEDTECH_DICT_ENDO_LEVEL


```sql
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_01_org;
CREATE TABLE tmp.tmp_medtech_dict_endo_level_01_org
(
organization_code numeric,
code character varying(255),
id text
)
DISTRIBUTED BY (organization_code);
INSERT INTO tmp.tmp_medtech_dict_endo_level_01_org
(
organization_code,
code,
id
)
SELECT 
CASE 
WHEN code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
THEN CAST(code AS numeric(19,
    0)) 
END AS organization_code,
     code,
     MIN(id) AS id
FROM public.basedata_organization
WHERE is_del = '0' 
AND code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
GROUP BY code
;
CREATE INDEX idx_tmp_medtech_dict_endo_level_01_key ON tmp.tmp_medtech_dict_endo_level_01_org (organization_code);
ANALYZE tmp.tmp_medtech_dict_endo_level_01_org;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_main;
CREATE TABLE tmp.tmp_medtech_dict_endo_level_main
(
hosp_scope_soid text
)
DISTRIBUTED BY (hosp_scope_soid);
INSERT INTO tmp.tmp_medtech_dict_endo_level_main
(
hosp_scope_soid
)
SELECT DISTINCT COALESCE(o.id,
     CAST(s.hospital_soid AS VARCHAR)) AS hosp_scope_soid
FROM ods_wn_ris.exam_special_item s
LEFT JOIN tmp.tmp_medtech_dict_endo_level_01_org o
ON o.organization_code = s.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_medtech_dict_endo_level_main_key ON tmp.tmp_medtech_dict_endo_level_main (hosp_scope_soid);
ANALYZE tmp.tmp_medtech_dict_endo_level_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_03_level_candidates;
CREATE TABLE tmp.tmp_medtech_dict_endo_level_03_level_candidates
(
hosp_scope_soid text,
endo_level_no text,
exam_special_item_id numeric(19,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
)
DISTRIBUTED BY (hosp_scope_soid);
INSERT INTO tmp.tmp_medtech_dict_endo_level_03_level_candidates
(
hosp_scope_soid,
endo_level_no,
exam_special_item_id,
created_at,
modified_at,
lake_modified_at
)
SELECT COALESCE(o.id,
     CAST(s.hospital_soid AS VARCHAR)) AS hosp_scope_soid,
COALESCE(
CASE
WHEN s.special_item_class_name LIKE '%一级%' 
THEN '1'
WHEN s.special_item_class_name LIKE '%二级%' 
THEN '2'
WHEN s.special_item_class_name LIKE '%三级%' 
THEN '3'
WHEN s.special_item_class_name LIKE '%四级%' 
THEN '4'
END,
     '9') AS endo_level_no,
s.exam_special_item_id,
     s.created_at,
     s.modified_at,
     s.lake_modified_at
FROM tmp.tmp_medtech_dict_endo_level_main a
CROSS 
JOIN ods_wn_ris.exam_special_item s
LEFT JOIN tmp.tmp_medtech_dict_endo_level_01_org o
ON o.organization_code = s.hospital_soid
WHERE s.is_del = 0 
AND s.system_source_no = 'EIS' 
AND s.special_item_class_name LIKE '%诊疗技术%'
AND a.hosp_scope_soid = COALESCE(o.id,
     CAST(s.hospital_soid AS VARCHAR))
;
CREATE INDEX idx_tmp_medtech_dict_endo_level_03_key ON tmp.tmp_medtech_dict_endo_level_03_level_candidates (hosp_scope_soid);
ANALYZE tmp.tmp_medtech_dict_endo_level_03_level_candidates;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_04_level_latest;
CREATE TABLE tmp.tmp_medtech_dict_endo_level_04_level_latest
(
hosp_scope_soid text,
endo_level_no text,
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone,
rn bigint
)
DISTRIBUTED BY (hosp_scope_soid);
INSERT INTO tmp.tmp_medtech_dict_endo_level_04_level_latest
(
hosp_scope_soid,
endo_level_no,
created_at,
modified_at,
lake_modified_at,
rn
)
SELECT p.hosp_scope_soid,
     p.endo_level_no,
     p.created_at,
     p.modified_at,
     p.lake_modified_at,
ROW_NUMBER() OVER (
PARTITION BY p.hosp_scope_soid,
     p.endo_level_no
ORDER BY p.lake_modified_at DESC NULLS LAST,
     p.exam_special_item_id DESC
) AS rn
FROM tmp.tmp_medtech_dict_endo_level_03_level_candidates p
;
CREATE INDEX idx_tmp_medtech_dict_endo_level_04_key ON tmp.tmp_medtech_dict_endo_level_04_level_latest (hosp_scope_soid);
ANALYZE tmp.tmp_medtech_dict_endo_level_04_level_latest;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_90_values;
CREATE TABLE tmp.tmp_medtech_dict_endo_level_90_values
(
endo_level_id text,
endo_level_no text,
endo_level_name text,
endo_grade_no character varying,
current_status character varying,
hosp_scope_soid text,
hospital_soid text,
sys_soid character varying,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamptz,
local_modified_at timestamptz,
source_table_created_at character varying,
local_table_created_at character varying
)
DISTRIBUTED BY (endo_level_id);
INSERT INTO tmp.tmp_medtech_dict_endo_level_90_values
(
endo_level_id,
endo_level_no,
endo_level_name,
endo_grade_no,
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
s.endo_level_no AS endo_level_id,
s.endo_level_no AS endo_level_no,
CASE 
WHEN s.endo_level_no = '9' 
THEN '其它' 
ELSE 'GIE_L' || s.endo_level_no 
END AS endo_level_name,
CAST('2' AS varchar) AS endo_grade_no,
CAST('1' AS varchar) AS current_status,
s.hosp_scope_soid AS hosp_scope_soid,
s.hosp_scope_soid AS hospital_soid,
CAST('WIN60' AS varchar) AS sys_soid,
CAST(0 AS smallint) AS is_del,
s.created_at AS created_at,
s.modified_at AS modified_at,
CAST('EXAM_DIAG_TREAT' AS varchar) AS sys_data_source,
CAST('1' AS varchar) AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
CAST(s.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at
FROM tmp.tmp_medtech_dict_endo_level_04_level_latest s 
WHERE s.rn = 1
;
CREATE INDEX idx_tmp_medtech_dict_endo_level_90_key ON tmp.tmp_medtech_dict_endo_level_90_values (endo_level_id);
ANALYZE tmp.tmp_medtech_dict_endo_level_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_99_final;
CREATE TABLE tmp.tmp_medtech_dict_endo_level_99_final
(
endo_level_id character varying(64) NOT NULL,
endo_level_no character varying(64),
endo_level_name character varying(128),
endo_grade_no character varying(64),
current_status character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
PRIMARY KEY (endo_level_id,
     sys_soid,
     hosp_scope_soid)
)
DISTRIBUTED BY (endo_level_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_medtech_dict_endo_level_99_final
(
endo_level_id,
endo_level_no,
endo_level_name,
endo_grade_no,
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
v.endo_level_id AS endo_level_id,
v.endo_level_no AS endo_level_no,
v.endo_level_name AS endo_level_name,
v.endo_grade_no AS endo_grade_no,
v.current_status AS current_status,
v.hosp_scope_soid AS hosp_scope_soid,
v.hospital_soid AS hospital_soid,
v.sys_soid AS sys_soid,
v.is_del AS is_del,
v.created_at AS created_at,
v.modified_at AS modified_at,
v.sys_data_source AS sys_data_source,
v.is_sync AS is_sync,
CASE 
WHEN p.endo_level_id IS NOT NULL 
THEN p.local_created_at 
ELSE v.local_created_at 
END AS local_created_at,
v.local_modified_at AS local_modified_at,
v.source_table_created_at AS source_table_created_at,
v.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_dict_endo_level_90_values v
LEFT JOIN public.medtech_dict_endo_level p
ON p.endo_level_id = v.endo_level_id
AND p.sys_soid = v.sys_soid
AND p.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.medtech_dict_endo_level t
USING tmp.tmp_medtech_dict_endo_level_99_final f
WHERE
t.endo_level_id = f.endo_level_id
AND t.sys_soid = f.sys_soid
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.medtech_dict_endo_level
(
endo_level_id,
endo_level_no,
endo_level_name,
endo_grade_no,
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
f.endo_level_id,
     -- endo_level_id
f.endo_level_no,
     -- endo_level_no
f.endo_level_name,
     -- endo_level_name
f.endo_grade_no,
     -- endo_grade_no
f.current_status,
     -- current_status
f.hosp_scope_soid,
     -- hosp_scope_soid
f.hospital_soid,
     -- hospital_soid
f.sys_soid,
     -- sys_soid
f.is_del,
     -- is_del
f.created_at,
     -- created_at
f.modified_at,
     -- modified_at
f.sys_data_source,
     -- sys_data_source
f.is_sync,
     -- is_sync
f.local_created_at,
     -- local_created_at
f.local_modified_at,
     -- local_modified_at
f.source_table_created_at,
     -- source_table_created_at
f.local_table_created_at -- local_table_created_at
FROM tmp.tmp_medtech_dict_endo_level_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_99_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_04_level_latest;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_03_level_candidates;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_endo_level_01_org;
```

## 子作业 2 (job498759940606257155 - MEDTECH_DICT_EXAM_TYPE_60)

目标表：PUBLIC.MEDTECH_DICT_EXAM_TYPE


```sql
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_exam_type_01_org;
CREATE TABLE tmp.tmp_medtech_dict_exam_type_01_org
(
organization_code numeric,
code character varying(255),
id text
)
DISTRIBUTED BY (organization_code);
INSERT INTO tmp.tmp_medtech_dict_exam_type_01_org
(
organization_code,
code,
id
)
SELECT 
CASE 
WHEN code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
THEN CAST(code AS numeric(19,
    0)) 
END AS organization_code,
     code,
     MIN(id) AS id
FROM public.basedata_organization
WHERE is_del = '0' 
AND code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
GROUP BY code
;
CREATE INDEX idx_tmp_medtech_dict_exam_type_01_key ON tmp.tmp_medtech_dict_exam_type_01_org (organization_code);
ANALYZE tmp.tmp_medtech_dict_exam_type_01_org;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_exam_type_main;
CREATE TABLE tmp.tmp_medtech_dict_exam_type_main
(
exam_category_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_category_id);
INSERT INTO tmp.tmp_medtech_dict_exam_type_main
(
exam_category_id
)
SELECT s.exam_category_id
FROM ods_wn_ris.exam_category s
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_medtech_dict_exam_type_main_key ON tmp.tmp_medtech_dict_exam_type_main (exam_category_id);
ANALYZE tmp.tmp_medtech_dict_exam_type_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_exam_type_90_values;
CREATE TABLE tmp.tmp_medtech_dict_exam_type_90_values
(
exam_type_id character varying,
exam_type_no character varying(32),
exam_type_name text,
current_status character varying,
hosp_scope_soid text,
hospital_soid text,
sys_soid character varying,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamptz,
local_modified_at timestamptz,
source_table_created_at character varying,
local_table_created_at character varying
)
DISTRIBUTED BY (exam_type_id);
INSERT INTO tmp.tmp_medtech_dict_exam_type_90_values
(
exam_type_id,
exam_type_no,
exam_type_name,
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
CAST(s.exam_category_id AS varchar) AS exam_type_id,
s.exam_category_no AS exam_type_no,
LEFT(s.exam_category_name,
    128) AS exam_type_name,
CAST('1' AS varchar) AS current_status,
COALESCE(o.id,
     CAST(s.hospital_soid AS VARCHAR)) AS hosp_scope_soid,
COALESCE(o.id,
     CAST(s.hospital_soid AS VARCHAR)) AS hospital_soid,
CAST('WIN60' AS varchar) AS sys_soid,
CAST(0 AS smallint) AS is_del,
s.created_at AS created_at,
s.modified_at AS modified_at,
CAST('EXAM_CATEGORY' AS varchar) AS sys_data_source,
CAST('1' AS varchar) AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
CAST(s.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at
FROM tmp.tmp_medtech_dict_exam_type_main a
JOIN ods_wn_ris.exam_category s
ON s.exam_category_id = a.exam_category_id
LEFT JOIN tmp.tmp_medtech_dict_exam_type_01_org o
ON o.organization_code = s.hospital_soid
WHERE s.is_del = 0 
AND s.system_source_no = 'EIS'
;
CREATE INDEX idx_tmp_medtech_dict_exam_type_90_key ON tmp.tmp_medtech_dict_exam_type_90_values (exam_type_id);
ANALYZE tmp.tmp_medtech_dict_exam_type_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_exam_type_99_final;
CREATE TABLE tmp.tmp_medtech_dict_exam_type_99_final
(
exam_type_id character varying(64) NOT NULL,
exam_type_no character varying(64),
exam_type_name character varying(128),
exam_level_no character varying(64),
exam_level_name character varying(128),
current_status character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
PRIMARY KEY (exam_type_id,
     sys_soid,
     hosp_scope_soid)
)
DISTRIBUTED BY (exam_type_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_medtech_dict_exam_type_99_final
(
exam_type_id,
exam_type_no,
exam_type_name,
exam_level_no,
exam_level_name,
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
v.exam_type_id AS exam_type_id,
v.exam_type_no AS exam_type_no,
v.exam_type_name AS exam_type_name,
p.exam_level_no AS exam_level_no,
p.exam_level_name AS exam_level_name,
v.current_status AS current_status,
v.hosp_scope_soid AS hosp_scope_soid,
v.hospital_soid AS hospital_soid,
v.sys_soid AS sys_soid,
v.is_del AS is_del,
v.created_at AS created_at,
v.modified_at AS modified_at,
v.sys_data_source AS sys_data_source,
v.is_sync AS is_sync,
CASE 
WHEN p.exam_type_id IS NOT NULL 
THEN p.local_created_at 
ELSE v.local_created_at 
END AS local_created_at,
v.local_modified_at AS local_modified_at,
v.source_table_created_at AS source_table_created_at,
v.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_dict_exam_type_90_values v
LEFT JOIN public.medtech_dict_exam_type p
ON p.exam_type_id = v.exam_type_id
AND p.sys_soid = v.sys_soid
AND p.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.medtech_dict_exam_type t
USING tmp.tmp_medtech_dict_exam_type_99_final f
WHERE
t.exam_type_id = f.exam_type_id
AND t.sys_soid = f.sys_soid
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.medtech_dict_exam_type
(
exam_type_id,
exam_type_no,
exam_type_name,
exam_level_no,
exam_level_name,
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
f.exam_type_id,
     -- exam_type_id
f.exam_type_no,
     -- exam_type_no
f.exam_type_name,
     -- exam_type_name
f.exam_level_no,
     -- exam_level_no
f.exam_level_name,
     -- exam_level_name
f.current_status,
     -- current_status
f.hosp_scope_soid,
     -- hosp_scope_soid
f.hospital_soid,
     -- hospital_soid
f.sys_soid,
     -- sys_soid
f.is_del,
     -- is_del
f.created_at,
     -- created_at
f.modified_at,
     -- modified_at
f.sys_data_source,
     -- sys_data_source
f.is_sync,
     -- is_sync
f.local_created_at,
     -- local_created_at
f.local_modified_at,
     -- local_modified_at
f.source_table_created_at,
     -- source_table_created_at
f.local_table_created_at -- local_table_created_at
FROM tmp.tmp_medtech_dict_exam_type_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_exam_type_99_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_exam_type_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_exam_type_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_exam_type_01_org;
```

## 子作业 3 (job498760264876288002 - MEDTECH_DICT_OPER_TYPE_60)

目标表：PUBLIC.MEDTECH_DICT_OPER_TYPE


```sql
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_oper_type_01_org;
CREATE TABLE tmp.tmp_medtech_dict_oper_type_01_org
(
organization_code numeric,
code character varying(255),
id text
)
DISTRIBUTED BY (organization_code);
INSERT INTO tmp.tmp_medtech_dict_oper_type_01_org
(
organization_code,
code,
id
)
SELECT 
CASE 
WHEN code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
THEN CAST(code AS numeric(19,
    0)) 
END AS organization_code,
     code,
     MIN(id) AS id
FROM public.basedata_organization
WHERE is_del = '0' 
AND code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
GROUP BY code
;
CREATE INDEX idx_tmp_medtech_dict_oper_type_01_key ON tmp.tmp_medtech_dict_oper_type_01_org (organization_code);
ANALYZE tmp.tmp_medtech_dict_oper_type_01_org;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_oper_type_main;
CREATE TABLE tmp.tmp_medtech_dict_oper_type_main
(
exam_special_item_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_special_item_id);
INSERT INTO tmp.tmp_medtech_dict_oper_type_main
(
exam_special_item_id
)
SELECT s.exam_special_item_id
FROM ods_wn_ris.exam_special_item s
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_medtech_dict_oper_type_main_key ON tmp.tmp_medtech_dict_oper_type_main (exam_special_item_id);
ANALYZE tmp.tmp_medtech_dict_oper_type_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_oper_type_90_values;
CREATE TABLE tmp.tmp_medtech_dict_oper_type_90_values
(
oper_type_id character varying,
oper_type_no text,
oper_type_name character varying(64),
oper_level_no text,
oper_level_name text,
current_status character varying,
hosp_scope_soid text,
hospital_soid text,
sys_soid character varying,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamptz,
local_modified_at timestamptz,
source_table_created_at character varying,
local_table_created_at character varying
)
DISTRIBUTED BY (oper_type_id);
INSERT INTO tmp.tmp_medtech_dict_oper_type_90_values
(
oper_type_id,
oper_type_no,
oper_type_name,
oper_level_no,
oper_level_name,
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
CAST(s.exam_special_item_id AS varchar) AS oper_type_id,
LEFT(s.special_item_no,
    64) AS oper_type_no,
s.special_item_name AS oper_type_name,
CASE
WHEN s.special_item_class_name LIKE '%一级%' 
THEN '1'
WHEN s.special_item_class_name LIKE '%二级%' 
THEN '2'
WHEN s.special_item_class_name LIKE '%三级%' 
THEN '3'
WHEN s.special_item_class_name LIKE '%四级%' 
THEN '4'
END AS oper_level_no,
CASE
WHEN s.special_item_class_name LIKE '%一级%' 
THEN '一级'
WHEN s.special_item_class_name LIKE '%二级%' 
THEN '二级'
WHEN s.special_item_class_name LIKE '%三级%' 
THEN '三级'
WHEN s.special_item_class_name LIKE '%四级%' 
THEN '四级'
END AS oper_level_name,
CAST('1' AS varchar) AS current_status,
COALESCE(o.id,
     CAST(s.hospital_soid AS VARCHAR)) AS hosp_scope_soid,
COALESCE(o.id,
     CAST(s.hospital_soid AS VARCHAR)) AS hospital_soid,
CAST('WIN60' AS varchar) AS sys_soid,
CAST(0 AS smallint) AS is_del,
s.created_at AS created_at,
s.modified_at AS modified_at,
CAST('EXAM_DIAG_TREAT' AS varchar) AS sys_data_source,
CAST('1' AS varchar) AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
CAST(s.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at
FROM tmp.tmp_medtech_dict_oper_type_main a
JOIN ods_wn_ris.exam_special_item s
ON s.exam_special_item_id = a.exam_special_item_id
LEFT JOIN tmp.tmp_medtech_dict_oper_type_01_org o
ON o.organization_code = s.hospital_soid
WHERE s.is_del = 0 
AND s.system_source_no = 'EIS'
AND s.special_item_class_name LIKE '%诊疗技术%'
;
CREATE INDEX idx_tmp_medtech_dict_oper_type_90_key ON tmp.tmp_medtech_dict_oper_type_90_values (oper_type_id);
ANALYZE tmp.tmp_medtech_dict_oper_type_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_oper_type_99_final;
CREATE TABLE tmp.tmp_medtech_dict_oper_type_99_final
(
oper_type_id character varying(64) NOT NULL,
oper_type_no character varying(64),
oper_type_name character varying(128),
oper_level_no character varying(64),
oper_level_name character varying(128),
current_status character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
PRIMARY KEY (oper_type_id,
     sys_soid,
     hosp_scope_soid)
)
DISTRIBUTED BY (oper_type_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_medtech_dict_oper_type_99_final
(
oper_type_id,
oper_type_no,
oper_type_name,
oper_level_no,
oper_level_name,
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
v.oper_type_id AS oper_type_id,
v.oper_type_no AS oper_type_no,
v.oper_type_name AS oper_type_name,
v.oper_level_no AS oper_level_no,
v.oper_level_name AS oper_level_name,
v.current_status AS current_status,
v.hosp_scope_soid AS hosp_scope_soid,
v.hospital_soid AS hospital_soid,
v.sys_soid AS sys_soid,
v.is_del AS is_del,
v.created_at AS created_at,
v.modified_at AS modified_at,
v.sys_data_source AS sys_data_source,
v.is_sync AS is_sync,
CASE 
WHEN p.oper_type_id IS NOT NULL 
THEN p.local_created_at 
ELSE v.local_created_at 
END AS local_created_at,
v.local_modified_at AS local_modified_at,
v.source_table_created_at AS source_table_created_at,
v.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_dict_oper_type_90_values v
LEFT JOIN public.medtech_dict_oper_type p
ON p.oper_type_id = v.oper_type_id
AND p.sys_soid = v.sys_soid
AND p.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.medtech_dict_oper_type t
USING tmp.tmp_medtech_dict_oper_type_99_final f
WHERE
t.oper_type_id = f.oper_type_id
AND t.sys_soid = f.sys_soid
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.medtech_dict_oper_type
(
oper_type_id,
oper_type_no,
oper_type_name,
oper_level_no,
oper_level_name,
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
f.oper_type_id,
     -- oper_type_id
f.oper_type_no,
     -- oper_type_no
f.oper_type_name,
     -- oper_type_name
f.oper_level_no,
     -- oper_level_no
f.oper_level_name,
     -- oper_level_name
f.current_status,
     -- current_status
f.hosp_scope_soid,
     -- hosp_scope_soid
f.hospital_soid,
     -- hospital_soid
f.sys_soid,
     -- sys_soid
f.is_del,
     -- is_del
f.created_at,
     -- created_at
f.modified_at,
     -- modified_at
f.sys_data_source,
     -- sys_data_source
f.is_sync,
     -- is_sync
f.local_created_at,
     -- local_created_at
f.local_modified_at,
     -- local_modified_at
f.source_table_created_at,
     -- source_table_created_at
f.local_table_created_at -- local_table_created_at
FROM tmp.tmp_medtech_dict_oper_type_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_oper_type_99_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_oper_type_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_oper_type_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_dict_oper_type_01_org;
```

## 子作业 4 (job498758542594402306 - MEDTECH_RIS_QCTAG_HRC_GIE_60)

目标表：PUBLIC.MEDTECH_RIS_QCTAG_HRC_GIE


```sql
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_gie_01_org;
CREATE TABLE tmp.tmp_medtech_ris_qctag_hrc_gie_01_org
(
organization_code numeric,
code character varying(255),
id text
)
DISTRIBUTED BY (organization_code);
INSERT INTO tmp.tmp_medtech_ris_qctag_hrc_gie_01_org
(
organization_code,
code,
id
)
SELECT 
CASE 
WHEN code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
THEN CAST(code AS numeric(19,
    0)) 
END AS organization_code,
     code,
     MIN(id) AS id
FROM public.basedata_organization
WHERE is_del = '0' 
AND code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
GROUP BY code
;
CREATE INDEX idx_tmp_medtech_ris_qctag_hrc_gie_01_key ON tmp.tmp_medtech_ris_qctag_hrc_gie_01_org (organization_code);
ANALYZE tmp.tmp_medtech_ris_qctag_hrc_gie_01_org;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_gie_main;
CREATE TABLE tmp.tmp_medtech_ris_qctag_hrc_gie_main
(
employee_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
org_id numeric(19,
    0)
)
DISTRIBUTED BY (employee_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_hrc_gie_main
(
employee_id,
hospital_soid,
org_id
)
SELECT DISTINCT x.employee_id,
     x.hospital_soid,
     x.org_id
FROM ods_win60.organization_x_employee x
WHERE x.is_del = 0 
AND x.organization_x_employee_type = '399566319'
;
CREATE INDEX idx_tmp_medtech_ris_qctag_hrc_gie_main_key ON tmp.tmp_medtech_ris_qctag_hrc_gie_main (employee_id);
ANALYZE tmp.tmp_medtech_ris_qctag_hrc_gie_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_gie_90_values;
CREATE TABLE tmp.tmp_medtech_ris_qctag_hrc_gie_90_values
(
report_detail_id text,
stat_date_at text,
stat_type_no character varying,
stat_type_name character varying,
stat_source_no character varying,
stat_source_name character varying,
stat_dat_ver timestamptz,
dept_id character varying,
dept_no text,
dept_name text,
pis_tech_id character varying,
pis_tech_no character varying(64),
pis_tech_name character varying(256),
endo_center_dept_flag character varying,
full_tech_flag character varying,
current_status character varying,
hosp_scope_soid text,
hospital_soid text,
sys_soid character varying,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamptz,
local_modified_at timestamptz,
source_table_created_at character varying,
local_table_created_at character varying
)
DISTRIBUTED BY (report_detail_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_hrc_gie_90_values
(
report_detail_id,
stat_date_at,
stat_type_no,
stat_type_name,
stat_source_no,
stat_source_name,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
pis_tech_id,
pis_tech_no,
pis_tech_name,
endo_center_dept_flag,
full_tech_flag,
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
CASE 
WHEN CHAR_LENGTH(COALESCE(NULLIF(a.employee_no,
    ''),
     CAST(a.employee_id AS varchar)) || '_' || CAST(d.org_id AS varchar)) <= 64 
THEN COALESCE(NULLIF(a.employee_no,
    ''),
     CAST(a.employee_id AS varchar)) || '_' || CAST(d.org_id AS varchar) 
ELSE CAST(a.employee_id AS varchar) || '_' || CAST(d.org_id AS varchar) 
END AS report_detail_id,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS stat_date_at,
CAST('01' AS varchar) AS stat_type_no,
CAST('日报' AS varchar) AS stat_type_name,
CAST('01' AS varchar) AS stat_source_no,
CAST('业务定期汇总' AS varchar) AS stat_source_name,
CURRENT_TIMESTAMP AS stat_dat_ver,
CAST(d.org_id AS varchar) AS dept_id,
LEFT(d.org_no,
    32) AS dept_no,
LEFT(d.org_name,
    64) AS dept_name,
CAST(a.employee_id AS varchar) AS pis_tech_id,
a.employee_no AS pis_tech_no,
a.employee_name AS pis_tech_name,
CAST('98175' AS varchar) AS endo_center_dept_flag,
CAST('98175' AS varchar) AS full_tech_flag,
CAST('1' AS varchar) AS current_status,
COALESCE(o.id,
     CAST(a.hospital_soid AS VARCHAR)) AS hosp_scope_soid,
COALESCE(o.id,
     CAST(a.hospital_soid AS VARCHAR)) AS hospital_soid,
CAST('WIN60' AS varchar) AS sys_soid,
CAST(0 AS smallint) AS is_del,
a.created_at AS created_at,
a.modified_at AS modified_at,
CAST('EMPLOYEE_INFO' AS varchar) AS sys_data_source,
CAST('1' AS varchar) AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
CAST(a.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at
FROM tmp.tmp_medtech_ris_qctag_hrc_gie_main x
JOIN ods_win60.employee_info a
ON x.employee_id = a.employee_id 
AND x.hospital_soid = a.hospital_soid
JOIN ods_win60.organization d
ON d.org_id = x.org_id 
AND d.hospital_soid = a.hospital_soid
LEFT JOIN tmp.tmp_medtech_ris_qctag_hrc_gie_01_org o
ON o.organization_code = a.hospital_soid
WHERE a.is_del = 0 
AND d.is_del = 0
AND a.employee_status = '98360' 
AND a.employment_type_code IN ('253530',
    '253531')
AND d.org_type_code IN (230267,
     152638) 
AND d.org_status = 98360 
AND d.org_name LIKE '%内镜%'
;
CREATE INDEX idx_tmp_medtech_ris_qctag_hrc_gie_90_key ON tmp.tmp_medtech_ris_qctag_hrc_gie_90_values (report_detail_id);
ANALYZE tmp.tmp_medtech_ris_qctag_hrc_gie_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_gie_99_final;
CREATE TABLE tmp.tmp_medtech_ris_qctag_hrc_gie_99_final
(
report_detail_id character varying(64) NOT NULL,
stat_date_at character varying(8) NOT NULL,
stat_type_no character varying(64),
stat_type_name character varying(64),
stat_source_no character varying(64),
stat_source_name character varying(64),
stat_dat_ver timestamp without time zone,
dept_id character varying(64),
dept_no character varying(32),
dept_name character varying(64),
pis_tech_id character varying(64),
pis_tech_no character varying(64),
pis_tech_name character varying(128),
endo_center_dept_flag character varying(8),
full_tech_flag character varying(8),
current_status character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
PRIMARY KEY (report_detail_id,
     stat_date_at,
     sys_soid,
     hosp_scope_soid)
)
DISTRIBUTED BY (report_detail_id,
     stat_date_at,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_medtech_ris_qctag_hrc_gie_99_final
(
report_detail_id,
stat_date_at,
stat_type_no,
stat_type_name,
stat_source_no,
stat_source_name,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
pis_tech_id,
pis_tech_no,
pis_tech_name,
endo_center_dept_flag,
full_tech_flag,
current_status,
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
v.report_detail_id AS report_detail_id,
v.stat_date_at AS stat_date_at,
v.stat_type_no AS stat_type_no,
v.stat_type_name AS stat_type_name,
v.stat_source_no AS stat_source_no,
v.stat_source_name AS stat_source_name,
v.stat_dat_ver AS stat_dat_ver,
v.dept_id AS dept_id,
v.dept_no AS dept_no,
v.dept_name AS dept_name,
v.pis_tech_id AS pis_tech_id,
v.pis_tech_no AS pis_tech_no,
v.pis_tech_name AS pis_tech_name,
v.endo_center_dept_flag AS endo_center_dept_flag,
v.full_tech_flag AS full_tech_flag,
v.current_status AS current_status,
p.hospital_area_id AS hospital_area_id,
p.hospital_area_no AS hospital_area_no,
v.hosp_scope_soid AS hosp_scope_soid,
v.hospital_soid AS hospital_soid,
v.sys_soid AS sys_soid,
v.is_del AS is_del,
v.created_at AS created_at,
v.modified_at AS modified_at,
v.sys_data_source AS sys_data_source,
v.is_sync AS is_sync,
CASE 
WHEN p.report_detail_id IS NOT NULL 
THEN p.local_created_at 
ELSE v.local_created_at 
END AS local_created_at,
v.local_modified_at AS local_modified_at,
v.source_table_created_at AS source_table_created_at,
v.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_ris_qctag_hrc_gie_90_values v
LEFT JOIN public.medtech_ris_qctag_hrc_gie p
ON p.report_detail_id = v.report_detail_id
AND p.stat_date_at = v.stat_date_at
AND p.sys_soid = v.sys_soid
AND p.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.medtech_ris_qctag_hrc_gie t
USING tmp.tmp_medtech_ris_qctag_hrc_gie_99_final f
WHERE
t.report_detail_id = f.report_detail_id
AND t.stat_date_at = f.stat_date_at
AND t.sys_soid = f.sys_soid
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.medtech_ris_qctag_hrc_gie
(
report_detail_id,
stat_date_at,
stat_type_no,
stat_type_name,
stat_source_no,
stat_source_name,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
pis_tech_id,
pis_tech_no,
pis_tech_name,
endo_center_dept_flag,
full_tech_flag,
current_status,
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
f.report_detail_id,
     -- report_detail_id
f.stat_date_at,
     -- stat_date_at
f.stat_type_no,
     -- stat_type_no
f.stat_type_name,
     -- stat_type_name
f.stat_source_no,
     -- stat_source_no
f.stat_source_name,
     -- stat_source_name
f.stat_dat_ver,
     -- stat_dat_ver
f.dept_id,
     -- dept_id
f.dept_no,
     -- dept_no
f.dept_name,
     -- dept_name
f.pis_tech_id,
     -- pis_tech_id
f.pis_tech_no,
     -- pis_tech_no
f.pis_tech_name,
     -- pis_tech_name
f.endo_center_dept_flag,
     -- endo_center_dept_flag
f.full_tech_flag,
     -- full_tech_flag
f.current_status,
     -- current_status
f.hospital_area_id,
     -- hospital_area_id
f.hospital_area_no,
     -- hospital_area_no
f.hosp_scope_soid,
     -- hosp_scope_soid
f.hospital_soid,
     -- hospital_soid
f.sys_soid,
     -- sys_soid
f.is_del,
     -- is_del
f.created_at,
     -- created_at
f.modified_at,
     -- modified_at
f.sys_data_source,
     -- sys_data_source
f.is_sync,
     -- is_sync
f.local_created_at,
     -- local_created_at
f.local_modified_at,
     -- local_modified_at
f.source_table_created_at,
     -- source_table_created_at
f.local_table_created_at -- local_table_created_at
FROM tmp.tmp_medtech_ris_qctag_hrc_gie_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_gie_99_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_gie_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_gie_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_hrc_gie_01_org;
```

## 子作业 5 (job498758952763779074 - MEDTECH_RIS_QCTAG_RPT_GIE_60)

目标表：PUBLIC.MEDTECH_RIS_QCTAG_RPT_GIE


```sql
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_01_org;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_01_org
(
organization_code numeric,
code character varying(255),
id text
)
DISTRIBUTED BY (organization_code);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_01_org
(
organization_code,
code,
id
)
SELECT 
CASE 
WHEN code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
THEN CAST(code AS numeric(19,
    0)) 
END AS organization_code,
     code,
     MIN(id) AS id
FROM public.basedata_organization
WHERE is_del = '0' 
AND code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
GROUP BY code
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_01_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_01_org (organization_code);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_01_org;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_main;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_main
(
exam_task_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_main
(
exam_task_id
)
SELECT t.exam_task_id 
FROM ods_wn_ris.exam_task t 
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT r.exam_task_id 
FROM ods_wn_ris.exam_report r 
WHERE r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT t.exam_task_id 
FROM ods_wn_ris.exam_task t
JOIN ods_wn_ris.exam_encounter n
ON n.exam_encounter_id = t.exam_encounter_id
WHERE n.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT d.exam_task_id 
FROM ods_wn_ris.exam_diag_treat d 
WHERE d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT d.exam_task_id 
FROM ods_wn_ris.exam_diag_treat d
JOIN ods_wn_ris.exam_diag_treat_result v
ON v.exam_diag_treat_id = d.exam_diag_treat_id
WHERE v.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ci.exam_task_id 
FROM ods_wn_ris.exam_charge_item ci 
WHERE ci.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT d.exam_task_id
FROM ods_wn_ris.exam_special_item s
JOIN ods_wn_ris.exam_diag_treat_result v
ON v.diag_treat_item_result = s.special_item_no
AND v.hospital_soid = s.hospital_soid
AND v.diag_treat_item_no = 'SSZLJB'
JOIN ods_wn_ris.exam_diag_treat d
ON d.exam_diag_treat_id = v.exam_diag_treat_id 
AND d.hospital_soid = v.hospital_soid
JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = d.exam_task_id 
AND t.hospital_soid = d.hospital_soid
AND t.exam_main_category_no = s.exam_main_category_no
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT t.exam_task_id 
FROM ods_wn_ris.exam_task t
JOIN ods_wn_ris.exam_category c
ON c.exam_category_id = t.exam_category_id
WHERE c.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT cv.exam_task_id 
FROM ods_wn_ris.exam_critical_values cv 
WHERE cv.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT a.exam_task_id 
FROM ods_wn_ris.exam_attachment a 
WHERE a.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT i.exam_task_id 
FROM ods_wn_ris.exam_register_item i 
WHERE i.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_main_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_main (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_03_affected_report;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_03_affected_report
(
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_report_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_03_affected_report
(
exam_report_id
)
SELECT r.exam_report_id
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_main a
JOIN ods_wn_ris.exam_report r
ON a.exam_task_id = r.exam_task_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_03_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_03_affected_report (exam_report_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_03_affected_report;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_04_charge_grade;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_04_charge_grade
(
exam_task_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
l3 boolean,
l4 boolean,
treat_l3 boolean,
treat_l4 boolean
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_04_charge_grade
(
exam_task_id,
hospital_soid,
l3,
l4,
treat_l3,
treat_l4
)
SELECT
t.exam_task_id,
t.hospital_soid,
BOOL_OR(ci.exam_item_name IN (
'胃镜下食管粘膜切除术',
     '胃镜下胃粘膜切除术',
     '胃镜下食管狭窄扩张术',
'胃镜下食管支架置入术',
     '胃镜下食管静脉曲张硬化剂套扎治疗术',
     '胃镜下胃底静脉曲张组织胶注射治疗术',
'胃镜下食管射频消融术',
     '胃镜下光动力治疗术',
     '胃镜下经皮胃、空肠造瘘术',
'胃镜下异物取出术',
     '胃镜下止血治疗术',
     '结肠镜下结肠粘膜切除术',
'结肠镜下结肠支架治疗术',
     '结肠镜下异物取出术',
     '结肠镜下止血治疗术',
'内镜下十二指肠息肉切除术',
     '内镜下十二指肠支架置入术',
     '十二指肠镜下止血治疗术',
'环扫及扇扫超声内镜检查术',
     '小肠镜检查术'
)) AS l3,
BOOL_OR(ci.exam_item_name IN (
'胃镜下食管粘膜剥离术',
     '胃镜下胃粘膜剥离术',
     '结肠镜下结肠粘膜剥离术',
'内镜逆行胰胆管造影术',
     '内镜下乳头括约肌切开术',
     '内镜下胆管括约肌切开术',
'内镜下胰管括约肌切开术',
     '内镜下壶腹气囊成型术',
     '内镜下胆管结石取石术',
'内镜下胰管结石取石术',
     '内镜下胆管结石机械碎石术',
     '内镜下胆管结石激光碎石术',
'内镜下胆管结石液电碎石术',
     '内镜下胆管扩张术',
     '内镜下胰管扩张术',
'内镜下胆管支架植入术',
     '内镜下胰管支架植入术',
     '内镜下副乳头括约肌切开术',
'内镜下副乳头支架植入术',
     '内镜下鼻胆管引流术',
     '内镜下胆管内超声检查术',
'内镜下胰管内超声检查术',
     '内镜下胆管射频消融术',
     '内镜下胰管射频消融术',
'内镜下十二指肠乳头腺瘤内镜切除术',
     '内镜下鼻胰管引流术',
     '胆管镜下光动力或氩气治疗术',
'胆管镜下电切治疗术',
     '超声内镜细针穿刺术',
     '超声内镜下放射粒子植入术',
'超声内镜下肿瘤标记术',
     '超声内镜下放射免疫治疗术',
     '超声内镜下肿瘤注射治疗术',
'超声内镜下射频消融术',
     '超声内镜下血管栓塞术',
     '超声内镜下假性囊肿引流术',
'超声内镜下胆管穿刺引流术',
     '超声内镜下胰管穿刺引流术',
     '超声内镜下脓肿穿刺引流术',
'超声内镜下光动力治疗术',
     '超声内镜辅助胰胆管造影术',
     '经口经隧道内镜下贲门括约肌切断术',
'经口经隧道内镜下间质瘤摘除术',
     '经皮胆道镜参照四级普通外科内镜手术目录',
     '经口胆道镜下胆管结石激光碎石术',
'经口胆道镜下胆管结石液电碎石术',
     '经口胆道镜下胆管活检术',
     '经口胰管镜检查和治疗术',
'经口胰管镜下活检术',
     '经胃腹腔探查术',
     '经胃腹膜活检术',
'经胃腹腔淋巴结活检术',
     '经胃肝囊肿开窗术',
     '经阴道胆囊切除术',
'小肠镜下治疗术'
)) AS l4,
BOOL_OR(s.special_item_class_name LIKE '%三级%') AS treat_l3,
BOOL_OR(s.special_item_class_name LIKE '%四级%') AS treat_l4
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_main a
JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = a.exam_task_id
LEFT JOIN ods_wn_ris.exam_charge_item ci
ON ci.exam_task_id = t.exam_task_id
AND ci.hospital_soid IS NOT DISTINCT 
FROM t.hospital_soid
AND ci.is_del = 0
LEFT JOIN ods_wn_ris.exam_diag_treat d
ON d.exam_task_id = t.exam_task_id 
AND d.hospital_soid = t.hospital_soid
AND d.is_del = 0
LEFT JOIN ods_wn_ris.exam_diag_treat_result v
ON v.exam_diag_treat_id = d.exam_diag_treat_id 
AND v.hospital_soid = d.hospital_soid
AND v.is_del = 0 
AND v.diag_treat_item_no = 'SSZLJB'
LEFT JOIN ods_wn_ris.exam_special_item s
ON s.special_item_no = v.diag_treat_item_result 
AND s.hospital_soid = v.hospital_soid
AND s.exam_main_category_no = t.exam_main_category_no
AND s.is_del = 0 
AND s.system_source_no = 'EIS'
AND s.special_item_class_name LIKE '%诊疗技术%'
WHERE t.is_del = 0 
AND t.system_source_no = 'EIS'
GROUP BY t.exam_task_id,
     t.hospital_soid
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_04_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_04_charge_grade (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_04_charge_grade;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_05_photos;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_05_photos
(
exam_task_id numeric(19,
    0),
elapsed interval
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_05_photos
(
exam_task_id,
elapsed
)
SELECT p.exam_task_id,
MAX(p.file_created_at) - MIN(t.created_at) AS elapsed
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_main a
JOIN ods_wn_ris.exam_attachment p
ON a.exam_task_id = p.exam_task_id
JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = p.exam_task_id
WHERE p.is_del = 0 
AND p.file_created_at IS NOT NULL
GROUP BY p.exam_task_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_05_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_05_photos (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_05_photos;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_06_registered_items;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_06_registered_items
(
exam_task_id numeric(19,
    0),
capsule boolean,
excluded boolean
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_06_registered_items
(
exam_task_id,
capsule,
excluded
)
SELECT i.exam_task_id,
BOOL_OR(i.exam_item_name = '磁控胶囊') AS capsule,
BOOL_OR(
BTRIM(i.exam_item_name) IN ('退费',
     '未检')
OR (BTRIM(i.exam_item_name) = '待定' 
AND i.exam_item_dic_id IS NULL)
) AS excluded
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_main a
JOIN ods_wn_ris.exam_register_item i
ON a.exam_task_id = i.exam_task_id
WHERE i.is_del = 0
GROUP BY i.exam_task_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_06_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_06_registered_items (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_06_registered_items;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_07_boston_segment;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_07_boston_segment
(
exam_task_id numeric(19,
    0),
exam_diag_treat_id numeric(19,
    0),
segment character varying(32),
score integer,
present boolean
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_07_boston_segment
(
exam_task_id,
exam_diag_treat_id,
segment,
score,
present
)
SELECT d.exam_task_id,
     d.exam_diag_treat_id,
     v.diag_treat_item_result_no AS segment,
MIN(CAST(
CASE 
WHEN COALESCE(v.diag_treat_item_result,
    '') ~ '^-?[0-9]+$' 
THEN v.diag_treat_item_result 
ELSE '0' 
END AS integer)) AS score,
BOOL_OR(v.diag_treat_item_result IS NOT NULL) AS present
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_main a
JOIN ods_wn_ris.exam_diag_treat d
ON a.exam_task_id = d.exam_task_id
JOIN ods_wn_ris.exam_diag_treat_result v
ON v.exam_diag_treat_id = d.exam_diag_treat_id
WHERE d.is_del = 0 
AND v.is_del = 0 
AND v.system_source_no = 'EIS'
AND v.diag_treat_item_no = 'CDZBPF'
AND v.diag_treat_item_result_no IN ('leftValue',
     'rightValue',
     'middleValue')
GROUP BY d.exam_task_id,
     d.exam_diag_treat_id,
     v.diag_treat_item_result_no
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_07_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_07_boston_segment (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_07_boston_segment;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_08_boston_per_treatment;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_08_boston_per_treatment
(
exam_task_id numeric(19,
    0),
exam_diag_treat_id numeric(19,
    0),
good boolean,
complete boolean,
total bigint
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_08_boston_per_treatment
(
exam_task_id,
exam_diag_treat_id,
good,
complete,
total
)
SELECT p.exam_task_id,
     p.exam_diag_treat_id,
     MIN(p.score) >= 2 AS good,
BOOL_AND(p.present) AS complete,
CASE 
WHEN COUNT(*) FILTER (
WHERE p.score BETWEEN 0 
AND 3) = 3 
THEN SUM(p.score) 
END AS total
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_07_boston_segment p
GROUP BY p.exam_task_id,
     p.exam_diag_treat_id
HAVING COUNT(*) = 3
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_08_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_08_boston_per_treatment (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_08_boston_per_treatment;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_09_boston;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_09_boston
(
exam_task_id numeric(19,
    0),
good boolean,
complete boolean,
score bigint
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_09_boston
(
exam_task_id,
good,
complete,
score
)
SELECT x.exam_task_id,
     BOOL_OR(x.good) AS good,
BOOL_OR(x.complete) AS complete,
     MAX(x.total) AS score
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_08_boston_per_treatment x
GROUP BY x.exam_task_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_09_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_09_boston (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_09_boston;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_10_critical;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_10_critical
(
exam_task_id numeric(19,
    0),
critical_values_status numeric(19,
    0),
created_at timestamp(6) without time zone,
publish_at timestamp(6) without time zone,
rn bigint
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_10_critical
(
exam_task_id,
critical_values_status,
created_at,
publish_at,
rn
)
SELECT cv.exam_task_id,
     cv.critical_values_status,
     cv.created_at,
     cv.publish_at,
ROW_NUMBER() OVER (
PARTITION BY cv.exam_task_id
ORDER BY cv.created_at DESC NULLS LAST,
     cv.exam_critical_values_id DESC
) AS rn
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_main a
JOIN ods_wn_ris.exam_critical_values cv
ON a.exam_task_id = cv.exam_task_id
WHERE cv.is_del = 0
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_10_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_10_critical (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_10_critical;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_11_report_categories;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_11_report_categories
(
exam_task_id numeric(19,
    0),
code text,
name text
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_11_report_categories
(
exam_task_id,
code,
name
)
SELECT t.exam_task_id,
UPPER(COALESCE(x.exam_category_no,
     t.exam_category_no)) AS code,
UPPER(COALESCE(x.exam_category_name,
     t.exam_category_name)) AS name
FROM ods_wn_ris.exam_task t
JOIN tmp.tmp_medtech_ris_qctag_rpt_gie_main a
ON a.exam_task_id = t.exam_task_id
LEFT JOIN ods_wn_ris.exam_category x
ON x.exam_category_id = t.exam_category_id 
AND x.is_del = 0
WHERE t.is_del = 0 
AND t.system_source_no = 'EIS'
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_11_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_11_report_categories (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_11_report_categories;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_12_report_type;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_12_report_type
(
exam_task_id numeric(19,
    0),
report_type text
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_12_report_type
(
exam_task_id,
report_type
)
SELECT c.exam_task_id,
CASE
WHEN c.code LIKE '%WTWJ%' 
OR c.name LIKE '%无痛胃镜%' 
THEN '2'
WHEN c.code LIKE '%WJ%' 
OR c.name LIKE '%胃镜%' 
THEN '1'
WHEN c.code LIKE '%WTCJ%' 
OR c.name LIKE '%无痛肠镜%' 
THEN '4'
WHEN c.code LIKE '%CJ%' 
OR c.name LIKE '%肠镜%' 
THEN '3'
WHEN c.code LIKE '%ERCP%' 
OR c.name LIKE '%ERCP%' 
THEN '5'
WHEN c.code LIKE '%EUS%' 
OR c.name LIKE '%超声%' 
OR c.name LIKE '%EUS%' 
THEN '6'
WHEN c.code LIKE '%CAPSULE%' 
OR c.name LIKE '%胶囊%' 
THEN '7'
WHEN c.code LIKE '%ESD%' 
OR c.name LIKE '%ESD%' 
THEN '8'
ELSE '9'
END AS report_type
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_11_report_categories c
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_12_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_12_report_type (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_12_report_type;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_13_findings;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_13_findings
(
exam_report_id numeric(19,
    0),
upper_gi boolean,
upper_gi_complete boolean,
reached_cecum boolean,
eus_complete boolean
)
DISTRIBUTED BY (exam_report_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_13_findings
(
exam_report_id,
upper_gi,
upper_gi_complete,
reached_cecum,
eus_complete
)
SELECT r.exam_report_id,
(r.exam_findings_plain_text IS NOT NULL
AND (
r.exam_findings_plain_text LIKE '%食管%上段%'
OR r.exam_findings_plain_text LIKE '%上段食管%'
OR r.exam_findings_plain_text LIKE '%食管入口%'
OR r.exam_findings_plain_text LIKE '%食管%中段%'
OR r.exam_findings_plain_text LIKE '%中段食管%'
OR r.exam_findings_plain_text LIKE '%食管%下段%'
OR r.exam_findings_plain_text LIKE '%下段食管%'
OR r.exam_findings_plain_text LIKE '%远端食管%'
OR r.exam_findings_plain_text LIKE '%贲门%'
OR r.exam_findings_plain_text LIKE '%黄门%'
OR r.exam_findings_plain_text LIKE '%胃底%'
OR r.exam_findings_plain_text LIKE '%穹窿%'
OR r.exam_findings_plain_text LIKE '%胃体%'
OR r.exam_findings_plain_text LIKE '%胃角%'
OR r.exam_findings_plain_text LIKE '%角切迹%'
OR r.exam_findings_plain_text LIKE '%胃窦%'
OR r.exam_findings_plain_text LIKE '%幽门%'
OR r.exam_findings_plain_text LIKE '%十二指肠球部%'
OR r.exam_findings_plain_text LIKE '%球部%'
OR r.exam_findings_plain_text LIKE '%十二指肠降段%'
OR r.exam_findings_plain_text LIKE '%十二指肠降部%'
OR r.exam_findings_plain_text LIKE '%降段%'
OR r.exam_findings_plain_text LIKE '%降部%'
)) AS upper_gi,
(r.exam_findings_plain_text IS NOT NULL
AND (r.exam_findings_plain_text LIKE '%食管%上段%'
OR r.exam_findings_plain_text LIKE '%上段食管%'
OR r.exam_findings_plain_text LIKE '%食管入口%')
AND (r.exam_findings_plain_text LIKE '%食管%中段%'
OR r.exam_findings_plain_text LIKE '%中段食管%')
AND (r.exam_findings_plain_text LIKE '%食管%下段%'
OR r.exam_findings_plain_text LIKE '%下段食管%'
OR r.exam_findings_plain_text LIKE '%远端食管%')
AND (r.exam_findings_plain_text LIKE '%贲门%'
OR r.exam_findings_plain_text LIKE '%黄门%')
AND (r.exam_findings_plain_text LIKE '%胃底%'
OR r.exam_findings_plain_text LIKE '%穹窿%')
AND r.exam_findings_plain_text LIKE '%胃体%'
AND (r.exam_findings_plain_text LIKE '%胃角%'
OR r.exam_findings_plain_text LIKE '%角切迹%')
AND r.exam_findings_plain_text LIKE '%胃窦%'
AND r.exam_findings_plain_text LIKE '%幽门%'
AND (r.exam_findings_plain_text LIKE '%十二指肠球部%'
OR r.exam_findings_plain_text LIKE '%球部%')
AND (r.exam_findings_plain_text LIKE '%十二指肠降段%'
OR r.exam_findings_plain_text LIKE '%十二指肠降部%'
OR r.exam_findings_plain_text LIKE '%降段%'
OR r.exam_findings_plain_text LIKE '%降部%')) AS upper_gi_complete,
(r.exam_findings_plain_text IS NOT NULL
AND (
r.exam_findings_plain_text LIKE '%到达盲肠%'
OR r.exam_findings_plain_text LIKE '%达盲肠%'
OR r.exam_findings_plain_text LIKE '%抵达盲肠%'
OR r.exam_findings_plain_text LIKE '%进入盲肠%'
OR r.exam_findings_plain_text LIKE '%插镜至盲肠%'
OR r.exam_findings_plain_text LIKE '%进镜至盲肠%'
OR r.exam_findings_plain_text LIKE '%盲肠到达%'
OR r.exam_findings_plain_text LIKE '%到达回盲部%'
OR r.exam_findings_plain_text LIKE '%达回盲部%'
OR r.exam_findings_plain_text LIKE '%抵达回盲部%'
OR r.exam_findings_plain_text LIKE '%插镜至回盲部%'
OR r.exam_findings_plain_text LIKE '%进镜至回盲部%'
OR (
r.exam_findings_plain_text LIKE '%盲肠%'
AND (
r.exam_findings_plain_text LIKE '%阑尾开口%'
OR r.exam_findings_plain_text LIKE '%回盲瓣%'
)
)
)
AND r.exam_findings_plain_text NOT LIKE '%未到达盲肠%'
AND r.exam_findings_plain_text NOT LIKE '%未达盲肠%'
AND r.exam_findings_plain_text NOT LIKE '%未能到达盲肠%'
AND r.exam_findings_plain_text NOT LIKE '%无法到达盲肠%'
AND r.exam_findings_plain_text NOT LIKE '%不能到达盲肠%'
AND r.exam_findings_plain_text NOT LIKE '%未进入盲肠%'
AND r.exam_findings_plain_text NOT LIKE '%盲肠未达%'
AND r.exam_findings_plain_text NOT LIKE '%盲肠未到达%'
AND r.exam_findings_plain_text NOT LIKE '%未到达回盲部%'
AND r.exam_findings_plain_text NOT LIKE '%未达回盲部%'
AND r.exam_findings_plain_text NOT LIKE '%未能到达回盲部%'
AND r.exam_findings_plain_text NOT LIKE '%无法到达回盲部%'
AND r.exam_findings_plain_text NOT LIKE '%不能到达回盲部%'
AND r.exam_findings_plain_text NOT LIKE '%未进入回盲部%'
AND r.exam_findings_plain_text NOT LIKE '%回盲部未达%'
AND r.exam_findings_plain_text NOT LIKE '%回盲部未到达%'
AND r.exam_findings_plain_text NOT LIKE '%未见阑尾开口%'
AND r.exam_findings_plain_text NOT LIKE '%阑尾开口未见%'
AND r.exam_findings_plain_text NOT LIKE '%未见回盲瓣%'
AND r.exam_findings_plain_text NOT LIKE '%回盲瓣未见%') AS reached_cecum,
(r.exam_findings_plain_text IS NOT NULL
AND (t.exam_category_name LIKE '%超声内镜%'
OR t.exam_category_name LIKE '%EUS%')
AND (
(
(r.exam_findings_plain_text LIKE '%胃壁%'
OR r.exam_findings_plain_text LIKE '%食管壁%'
OR r.exam_findings_plain_text LIKE '%十二指肠壁%'
OR r.exam_findings_plain_text LIKE '%黏膜下%'
OR r.exam_findings_plain_text LIKE '%间质瘤%'
OR r.exam_findings_plain_text LIKE '%平滑肌瘤%')
AND (r.exam_findings_plain_text LIKE '%第%层%'
OR r.exam_findings_plain_text LIKE '%黏膜下层%'
OR r.exam_findings_plain_text LIKE '%固有肌层%'
OR r.exam_findings_plain_text LIKE '%黏膜肌层%'
OR r.exam_findings_plain_text LIKE '%五层%'
OR r.exam_findings_plain_text LIKE '%壁层次%')
AND (r.exam_findings_plain_text LIKE '%起源于%'
OR r.exam_findings_plain_text LIKE '%来源于%'
OR r.exam_findings_plain_text LIKE '%起源%层%')
AND (r.exam_findings_plain_text LIKE '%大小%'
OR r.exam_findings_plain_text LIKE '%直径%'
OR r.exam_findings_plain_text LIKE '%mm%'
OR r.exam_findings_plain_text LIKE '%cm%'
OR r.exam_findings_plain_text LIKE '%毫米%'
OR r.exam_findings_plain_text LIKE '%厘米%')
)
OR
(
(r.exam_findings_plain_text LIKE '%胰腺%'
OR r.exam_findings_plain_text LIKE '%胰管%'
OR r.exam_findings_plain_text LIKE '%胆总管%'
OR r.exam_findings_plain_text LIKE '%胆管%'
OR r.exam_findings_plain_text LIKE '%壶腹%')
AND (r.exam_findings_plain_text LIKE '%可见%'
OR r.exam_findings_plain_text LIKE '%显示%'
OR r.exam_findings_plain_text LIKE '%探及%'
OR r.exam_findings_plain_text LIKE '%扫查%'
OR r.exam_findings_plain_text LIKE '%观察%'
OR r.exam_findings_plain_text LIKE '%清晰%')
AND (r.exam_findings_plain_text LIKE '%大小%'
OR r.exam_findings_plain_text LIKE '%直径%'
OR r.exam_findings_plain_text LIKE '%mm%'
OR r.exam_findings_plain_text LIKE '%cm%'
OR r.exam_findings_plain_text LIKE '%毫米%'
OR r.exam_findings_plain_text LIKE '%厘米%')
AND (r.exam_findings_plain_text LIKE '%血管%'
OR r.exam_findings_plain_text LIKE '%门静脉%'
OR r.exam_findings_plain_text LIKE '%肠系膜上静脉%'
OR r.exam_findings_plain_text LIKE '%脾静脉%'
OR r.exam_findings_plain_text LIKE '%腹腔干%'
OR r.exam_findings_plain_text LIKE '%腹主动脉%'
OR r.exam_findings_plain_text LIKE '%肝动脉%')
AND (r.exam_findings_plain_text LIKE '%侵犯%'
OR r.exam_findings_plain_text LIKE '%受累%'
OR r.exam_findings_plain_text LIKE '%接触%'
OR r.exam_findings_plain_text LIKE '%包绕%'
OR r.exam_findings_plain_text LIKE '%毗邻%'
OR r.exam_findings_plain_text LIKE '%分界%')
)
)
AND r.exam_findings_plain_text NOT LIKE '%未测量%'
AND r.exam_findings_plain_text NOT LIKE '%大小未测%'
AND r.exam_findings_plain_text NOT LIKE '%层次显示不清%'
AND r.exam_findings_plain_text NOT LIKE '%层次不清%'
AND r.exam_findings_plain_text NOT LIKE '%未显示%'
AND r.exam_findings_plain_text NOT LIKE '%显示不清%') AS eus_complete
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_03_affected_report a
JOIN ods_wn_ris.exam_report r
ON a.exam_report_id = r.exam_report_id
JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = r.exam_task_id
WHERE r.is_del = 0 
AND t.is_del = 0 
AND t.system_source_no = 'EIS' 
AND t.exam_task_status >= 25
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_13_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_13_findings (exam_report_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_13_findings;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_14_organization_keys;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_14_organization_keys
(
exam_report_id numeric(19,
    0),
organization_code numeric(19,
    0),
area_code numeric(19,
    0)
)
DISTRIBUTED BY (exam_report_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_14_organization_keys
(
exam_report_id,
organization_code,
area_code
)
SELECT DISTINCT r.exam_report_id,
COALESCE(r.hospital_soid,
     t.hospital_soid) AS organization_code,
COALESCE(t.source_hospital_soid,
     r.hospital_soid,
     t.hospital_soid) AS area_code
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_03_affected_report a
JOIN ods_wn_ris.exam_report r
ON r.exam_report_id = a.exam_report_id 
AND r.is_del = 0
JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = r.exam_task_id 
AND t.is_del = 0
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_14_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_14_organization_keys (exam_report_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_14_organization_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_90_values;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_90_values
(
medtech_rpt_id character varying,
medtech_rpt_no character varying,
enc_reg_seq_no character varying(64),
mrn character varying,
exam_start_at timestamp without time zone,
exam_end_at timestamp without time zone,
critical_flag text,
critical_at timestamp(6) without time zone,
critical_circulate_flag text,
critical_circulate_at timestamp(6) without time zone,
critical_circulate_in10m_flag text,
positive_flag text,
report_at timestamp without time zone,
gie_rpt_flag character varying,
exam_count_flag text,
endo_center_dept_flag character varying,
gie_rpt_type_no text,
gie_rpt_type_name text,
tech_grade_no text,
tech_grade_name text,
gie_l3_flag text,
gie_l4_flag text,
withdrawal_time_min double precision,
withdrawal_ge6min_flag text,
boston_score bigint,
ugi_exam_flag text,
ugi_exam_complete_flag text,
eus_exam_flag text,
colo_exam_flag text,
mcce_exam_flag text,
capsule_complete_flag text,
bowel_prep_good_flag text,
cecal_intub_flag text,
eus_exam_complete_flag text,
current_status character varying,
hospital_area_id text,
hospital_area_no text,
hosp_scope_soid text,
hospital_soid text,
sys_soid character varying,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamptz,
local_modified_at timestamptz,
source_table_created_at character varying,
local_table_created_at character varying
)
DISTRIBUTED BY (medtech_rpt_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_90_values
(
medtech_rpt_id,
medtech_rpt_no,
enc_reg_seq_no,
mrn,
exam_start_at,
exam_end_at,
critical_flag,
critical_at,
critical_circulate_flag,
critical_circulate_at,
critical_circulate_in10m_flag,
positive_flag,
report_at,
gie_rpt_flag,
exam_count_flag,
endo_center_dept_flag,
gie_rpt_type_no,
gie_rpt_type_name,
tech_grade_no,
tech_grade_name,
gie_l3_flag,
gie_l4_flag,
withdrawal_time_min,
withdrawal_ge6min_flag,
boston_score,
ugi_exam_flag,
ugi_exam_complete_flag,
eus_exam_flag,
colo_exam_flag,
mcce_exam_flag,
capsule_complete_flag,
bowel_prep_good_flag,
cecal_intub_flag,
eus_exam_complete_flag,
current_status,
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
CAST(r.exam_report_id AS varchar) AS medtech_rpt_id,
CAST(t.exam_task_id AS varchar) AS medtech_rpt_no,
n.enc_reg_seq_no AS enc_reg_seq_no,
CASE 
WHEN CHAR_LENGTH(t.admission_number) <= 64 
THEN t.admission_number 
END AS mrn,
t.register_at AS exam_start_at,
COALESCE(t.exam_completion_at,
     r.report_at) AS exam_end_at,
CASE 
WHEN cv.critical_values_status <> 399282026 
THEN '98175' 
ELSE '98176' 
END AS critical_flag,
cv.created_at AS critical_at,
CASE 
WHEN cv.critical_values_status = 399282029 
OR cv.critical_values_status > 399282030 
THEN '98175' 
ELSE '98176' 
END AS critical_circulate_flag,
cv.publish_at AS critical_circulate_at,
CASE 
WHEN cv.publish_at - cv.created_at < INTERVAL '10 minutes' 
THEN '98175' 
ELSE '98176' 
END AS critical_circulate_in10m_flag,
CASE r.neg_pos_code 
WHEN '383926' 
THEN '98176' 
WHEN '383927' 
THEN '98175' 
END AS positive_flag,
r.report_at AS report_at,
CAST('98175' AS varchar) AS gie_rpt_flag,
CASE 
WHEN NOT COALESCE(i.excluded,
     FALSE) 
THEN '98175' 
ELSE '98176' 
END AS exam_count_flag,
CAST('98175' AS varchar) AS endo_center_dept_flag,
rt.report_type AS gie_rpt_type_no,
CASE rt.report_type
WHEN '1' 
THEN '胃镜' 
WHEN '2' 
THEN '无痛胃镜' 
WHEN '3' 
THEN '肠镜'
WHEN '4' 
THEN '无痛肠镜' 
WHEN '5' 
THEN 'ERCP' 
WHEN '6' 
THEN 'EUS'
WHEN '7' 
THEN '磁控胶囊胃镜' 
WHEN '8' 
THEN 'ESD' 
ELSE '其它'
END AS gie_rpt_type_name,
CASE 
WHEN g.l4 
THEN '4' 
WHEN g.l3 
THEN '3' 
WHEN g.treat_l4 
THEN '4' 
WHEN g.treat_l3 
THEN '3' 
END AS tech_grade_no,
CASE 
WHEN g.l4 
THEN 'GIE_L4' 
WHEN g.l3 
THEN 'GIE_L3' 
WHEN g.treat_l4 
THEN 'GIE_L4' 
WHEN g.treat_l3 
THEN 'GIE_L3' 
END AS tech_grade_name,
CASE 
WHEN g.l3 
OR (g.l4 IS NOT TRUE 
AND g.treat_l3) 
THEN '98175' 
ELSE '98176' 
END AS gie_l3_flag,
CASE 
WHEN g.l4 
OR (g.l3 IS NOT TRUE 
AND g.treat_l4) 
THEN '98175' 
ELSE '98176' 
END AS gie_l4_flag,
CASE 
WHEN t.exam_category_name LIKE '%结肠镜%' 
AND EXTRACT(EPOCH 
FROM photo.elapsed) / 60 < 9999999.995 
THEN EXTRACT(EPOCH 
FROM photo.elapsed) / 60 
END AS withdrawal_time_min,
CASE 
WHEN t.exam_category_name LIKE '%结肠镜%' 
THEN 
CASE 
WHEN photo.elapsed >= INTERVAL '6 minutes' 
THEN '98175' 
ELSE '98176' 
END 
END AS withdrawal_ge6min_flag,
b.score AS boston_score,
CASE 
WHEN q.upper_gi 
THEN '98175' 
ELSE '98176' 
END AS ugi_exam_flag,
CASE 
WHEN q.upper_gi 
THEN 
CASE 
WHEN q.upper_gi_complete 
THEN '98175' 
ELSE '98176' 
END 
END AS ugi_exam_complete_flag,
CASE 
WHEN (t.exam_category_name LIKE '%超声内镜%' 
OR t.exam_category_name LIKE '%EUS%') 
THEN '98175' 
ELSE '98176' 
END AS eus_exam_flag,
CASE 
WHEN t.exam_category_name LIKE '%结肠镜%' 
THEN '98175' 
ELSE '98176' 
END AS colo_exam_flag,
CASE 
WHEN i.capsule 
THEN '98175' 
ELSE '98176' 
END AS mcce_exam_flag,
CASE 
WHEN i.capsule 
THEN '98175' 
ELSE '98176' 
END AS capsule_complete_flag,
CASE 
WHEN t.exam_task_status >= 50 
AND t.encounter_type_no IN ('138138',
     '138139',
     '145235') 
AND r.public_at IS NOT NULL 
THEN 
CASE 
WHEN b.complete 
AND b.good 
THEN '98175' 
ELSE '98176' 
END 
END AS bowel_prep_good_flag,
CASE 
WHEN t.exam_category_name LIKE '%结肠镜%' 
THEN 
CASE 
WHEN q.reached_cecum 
THEN '98175' 
ELSE '98176' 
END 
END AS cecal_intub_flag,
CASE 
WHEN (t.exam_category_name LIKE '%超声内镜%' 
OR t.exam_category_name LIKE '%EUS%') 
THEN 
CASE 
WHEN q.eus_complete 
THEN '98175' 
ELSE '98176' 
END 
END AS eus_exam_complete_flag,
CAST('1' AS varchar) AS current_status,
area.id AS hospital_area_id,
LEFT(area.code,
    64) AS hospital_area_no,
COALESCE(o.id,
     CAST(k.organization_code AS VARCHAR)) AS hosp_scope_soid,
COALESCE(area.id,
     CAST(k.area_code AS VARCHAR)) AS hospital_soid,
CAST('WIN60' AS varchar) AS sys_soid,
CAST(0 AS smallint) AS is_del,
r.created_at AS created_at,
r.modified_at AS modified_at,
CAST('EIS_EXAM_REPORT' AS varchar) AS sys_data_source,
CAST('1' AS varchar) AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
CAST(r.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_03_affected_report a
JOIN ods_wn_ris.exam_report r
ON r.exam_report_id = a.exam_report_id 
AND r.is_del = 0
JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = r.exam_task_id 
AND t.is_del = 0
JOIN tmp.tmp_medtech_ris_qctag_rpt_gie_14_organization_keys k
ON k.exam_report_id = r.exam_report_id
LEFT JOIN ods_wn_ris.exam_encounter n
ON n.exam_encounter_id = t.exam_encounter_id 
AND n.is_del = 0
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_gie_12_report_type rt
ON rt.exam_task_id = t.exam_task_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_gie_01_org o
ON o.organization_code = k.organization_code
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_gie_01_org area
ON area.organization_code = k.area_code
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_gie_10_critical cv
ON cv.exam_task_id = t.exam_task_id 
AND cv.rn = 1
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_gie_04_charge_grade g
ON g.exam_task_id = t.exam_task_id
AND g.hospital_soid IS NOT DISTINCT 
FROM t.hospital_soid
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_gie_05_photos photo
ON photo.exam_task_id = t.exam_task_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_gie_06_registered_items i
ON i.exam_task_id = t.exam_task_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_gie_09_boston b
ON b.exam_task_id = t.exam_task_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_rpt_gie_13_findings q
ON q.exam_report_id = r.exam_report_id
WHERE t.system_source_no = 'EIS' 
AND t.exam_task_status >= 25
;
CREATE INDEX idx_tmp_medtech_ris_qctag_rpt_gie_90_key ON tmp.tmp_medtech_ris_qctag_rpt_gie_90_values (medtech_rpt_id);
ANALYZE tmp.tmp_medtech_ris_qctag_rpt_gie_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_99_final;
CREATE TABLE tmp.tmp_medtech_ris_qctag_rpt_gie_99_final
(
medtech_rpt_id character varying(64) NOT NULL,
medtech_rpt_no character varying(64),
enc_reg_seq_no character varying(64),
mrn character varying(64),
exam_start_at timestamp without time zone,
exam_end_at timestamp without time zone,
abnormal_flag character varying(8),
critical_flag character varying(8),
critical_at timestamp without time zone,
critical_circulate_flag character varying(8),
critical_circulate_at timestamp without time zone,
critical_circulate_in10m_flag character varying(8),
positive_flag character varying(8),
report_at timestamp without time zone,
gie_rpt_flag character varying(8),
exam_count_flag character varying(8),
endo_center_dept_flag character varying(8),
gie_rpt_type_no character varying(64),
gie_rpt_type_name character varying(128),
tech_grade_no character varying(64),
tech_grade_name character varying(128),
gie_l3_flag character varying(8),
gie_l4_flag character varying(8),
withdrawal_time_min numeric(9,
    2),
withdrawal_ge6min_flag character varying(8),
boston_score numeric(9,
    2),
ugi_exam_flag character varying(8),
ugi_exam_complete_flag character varying(8),
eus_exam_flag character varying(8),
colo_exam_flag character varying(8),
mcce_exam_flag character varying(8),
capsule_complete_flag character varying(8),
bowel_prep_good_flag character varying(8),
cecal_intub_flag character varying(8),
eus_exam_complete_flag character varying(8),
sev_complic_flag character varying(8),
esoph_ca_diag_flag character varying(8),
early_esoph_ca_flag character varying(8),
gastric_ca_diag_flag character varying(8),
early_gastric_ca_flag character varying(8),
crc_diag_flag character varying(8),
early_crc_flag character varying(8),
adenoma_detect_flag character varying(8),
current_status character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
gie_exam_flag character varying(8),
painless_anes_flag character varying(8),
PRIMARY KEY (medtech_rpt_id,
     sys_soid,
     hosp_scope_soid)
)
DISTRIBUTED BY (medtech_rpt_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_medtech_ris_qctag_rpt_gie_99_final
(
medtech_rpt_id,
medtech_rpt_no,
enc_reg_seq_no,
mrn,
exam_start_at,
exam_end_at,
abnormal_flag,
critical_flag,
critical_at,
critical_circulate_flag,
critical_circulate_at,
critical_circulate_in10m_flag,
positive_flag,
report_at,
gie_rpt_flag,
exam_count_flag,
endo_center_dept_flag,
gie_rpt_type_no,
gie_rpt_type_name,
tech_grade_no,
tech_grade_name,
gie_l3_flag,
gie_l4_flag,
withdrawal_time_min,
withdrawal_ge6min_flag,
boston_score,
ugi_exam_flag,
ugi_exam_complete_flag,
eus_exam_flag,
colo_exam_flag,
mcce_exam_flag,
capsule_complete_flag,
bowel_prep_good_flag,
cecal_intub_flag,
eus_exam_complete_flag,
sev_complic_flag,
esoph_ca_diag_flag,
early_esoph_ca_flag,
gastric_ca_diag_flag,
early_gastric_ca_flag,
crc_diag_flag,
early_crc_flag,
adenoma_detect_flag,
current_status,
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
local_table_created_at,
gie_exam_flag,
painless_anes_flag
)
SELECT
v.medtech_rpt_id AS medtech_rpt_id,
v.medtech_rpt_no AS medtech_rpt_no,
v.enc_reg_seq_no AS enc_reg_seq_no,
v.mrn AS mrn,
v.exam_start_at AS exam_start_at,
v.exam_end_at AS exam_end_at,
p.abnormal_flag AS abnormal_flag,
v.critical_flag AS critical_flag,
v.critical_at AS critical_at,
v.critical_circulate_flag AS critical_circulate_flag,
v.critical_circulate_at AS critical_circulate_at,
v.critical_circulate_in10m_flag AS critical_circulate_in10m_flag,
v.positive_flag AS positive_flag,
v.report_at AS report_at,
v.gie_rpt_flag AS gie_rpt_flag,
v.exam_count_flag AS exam_count_flag,
v.endo_center_dept_flag AS endo_center_dept_flag,
v.gie_rpt_type_no AS gie_rpt_type_no,
v.gie_rpt_type_name AS gie_rpt_type_name,
v.tech_grade_no AS tech_grade_no,
v.tech_grade_name AS tech_grade_name,
v.gie_l3_flag AS gie_l3_flag,
v.gie_l4_flag AS gie_l4_flag,
v.withdrawal_time_min AS withdrawal_time_min,
v.withdrawal_ge6min_flag AS withdrawal_ge6min_flag,
v.boston_score AS boston_score,
v.ugi_exam_flag AS ugi_exam_flag,
v.ugi_exam_complete_flag AS ugi_exam_complete_flag,
v.eus_exam_flag AS eus_exam_flag,
v.colo_exam_flag AS colo_exam_flag,
v.mcce_exam_flag AS mcce_exam_flag,
v.capsule_complete_flag AS capsule_complete_flag,
v.bowel_prep_good_flag AS bowel_prep_good_flag,
v.cecal_intub_flag AS cecal_intub_flag,
v.eus_exam_complete_flag AS eus_exam_complete_flag,
p.sev_complic_flag AS sev_complic_flag,
p.esoph_ca_diag_flag AS esoph_ca_diag_flag,
p.early_esoph_ca_flag AS early_esoph_ca_flag,
p.gastric_ca_diag_flag AS gastric_ca_diag_flag,
p.early_gastric_ca_flag AS early_gastric_ca_flag,
p.crc_diag_flag AS crc_diag_flag,
p.early_crc_flag AS early_crc_flag,
p.adenoma_detect_flag AS adenoma_detect_flag,
v.current_status AS current_status,
v.hospital_area_id AS hospital_area_id,
v.hospital_area_no AS hospital_area_no,
v.hosp_scope_soid AS hosp_scope_soid,
v.hospital_soid AS hospital_soid,
v.sys_soid AS sys_soid,
v.is_del AS is_del,
v.created_at AS created_at,
v.modified_at AS modified_at,
v.sys_data_source AS sys_data_source,
v.is_sync AS is_sync,
CASE 
WHEN p.medtech_rpt_id IS NOT NULL 
THEN p.local_created_at 
ELSE v.local_created_at 
END AS local_created_at,
v.local_modified_at AS local_modified_at,
v.source_table_created_at AS source_table_created_at,
v.local_table_created_at AS local_table_created_at,
p.gie_exam_flag AS gie_exam_flag,
p.painless_anes_flag AS painless_anes_flag
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_90_values v
LEFT JOIN public.medtech_ris_qctag_rpt_gie p
ON p.medtech_rpt_id = v.medtech_rpt_id
AND p.sys_soid = v.sys_soid
AND p.hosp_scope_soid = v.hosp_scope_soid
WHERE p.medtech_rpt_id IS NULL 
OR (p.sys_data_source = 'EIS_EXAM_REPORT'
OR (p.sys_data_source = 'EXAM_REPORT' 
AND p.medtech_rpt_id = p.medtech_rpt_no
AND p.medtech_rpt_no = v.medtech_rpt_no))
;
DELETE 
FROM public.medtech_ris_qctag_rpt_gie t
USING tmp.tmp_medtech_ris_qctag_rpt_gie_99_final f
WHERE
t.medtech_rpt_id = f.medtech_rpt_id
AND t.sys_soid = f.sys_soid
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.medtech_ris_qctag_rpt_gie
(
medtech_rpt_id,
medtech_rpt_no,
enc_reg_seq_no,
mrn,
exam_start_at,
exam_end_at,
abnormal_flag,
critical_flag,
critical_at,
critical_circulate_flag,
critical_circulate_at,
critical_circulate_in10m_flag,
positive_flag,
report_at,
gie_rpt_flag,
exam_count_flag,
endo_center_dept_flag,
gie_rpt_type_no,
gie_rpt_type_name,
tech_grade_no,
tech_grade_name,
gie_l3_flag,
gie_l4_flag,
withdrawal_time_min,
withdrawal_ge6min_flag,
boston_score,
ugi_exam_flag,
ugi_exam_complete_flag,
eus_exam_flag,
colo_exam_flag,
mcce_exam_flag,
capsule_complete_flag,
bowel_prep_good_flag,
cecal_intub_flag,
eus_exam_complete_flag,
sev_complic_flag,
esoph_ca_diag_flag,
early_esoph_ca_flag,
gastric_ca_diag_flag,
early_gastric_ca_flag,
crc_diag_flag,
early_crc_flag,
adenoma_detect_flag,
current_status,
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
local_table_created_at,
gie_exam_flag,
painless_anes_flag
)
SELECT
f.medtech_rpt_id,
     -- medtech_rpt_id
f.medtech_rpt_no,
     -- medtech_rpt_no
f.enc_reg_seq_no,
     -- enc_reg_seq_no
f.mrn,
     -- mrn
f.exam_start_at,
     -- exam_start_at
f.exam_end_at,
     -- exam_end_at
f.abnormal_flag,
     -- abnormal_flag
f.critical_flag,
     -- critical_flag
f.critical_at,
     -- critical_at
f.critical_circulate_flag,
     -- critical_circulate_flag
f.critical_circulate_at,
     -- critical_circulate_at
f.critical_circulate_in10m_flag,
     -- critical_circulate_in10m_flag
f.positive_flag,
     -- positive_flag
f.report_at,
     -- report_at
f.gie_rpt_flag,
     -- gie_rpt_flag
f.exam_count_flag,
     -- exam_count_flag
f.endo_center_dept_flag,
     -- endo_center_dept_flag
f.gie_rpt_type_no,
     -- gie_rpt_type_no
f.gie_rpt_type_name,
     -- gie_rpt_type_name
f.tech_grade_no,
     -- tech_grade_no
f.tech_grade_name,
     -- tech_grade_name
f.gie_l3_flag,
     -- gie_l3_flag
f.gie_l4_flag,
     -- gie_l4_flag
f.withdrawal_time_min,
     -- withdrawal_time_min
f.withdrawal_ge6min_flag,
     -- withdrawal_ge6min_flag
f.boston_score,
     -- boston_score
f.ugi_exam_flag,
     -- ugi_exam_flag
f.ugi_exam_complete_flag,
     -- ugi_exam_complete_flag
f.eus_exam_flag,
     -- eus_exam_flag
f.colo_exam_flag,
     -- colo_exam_flag
f.mcce_exam_flag,
     -- mcce_exam_flag
f.capsule_complete_flag,
     -- capsule_complete_flag
f.bowel_prep_good_flag,
     -- bowel_prep_good_flag
f.cecal_intub_flag,
     -- cecal_intub_flag
f.eus_exam_complete_flag,
     -- eus_exam_complete_flag
f.sev_complic_flag,
     -- sev_complic_flag
f.esoph_ca_diag_flag,
     -- esoph_ca_diag_flag
f.early_esoph_ca_flag,
     -- early_esoph_ca_flag
f.gastric_ca_diag_flag,
     -- gastric_ca_diag_flag
f.early_gastric_ca_flag,
     -- early_gastric_ca_flag
f.crc_diag_flag,
     -- crc_diag_flag
f.early_crc_flag,
     -- early_crc_flag
f.adenoma_detect_flag,
     -- adenoma_detect_flag
f.current_status,
     -- current_status
f.hospital_area_id,
     -- hospital_area_id
f.hospital_area_no,
     -- hospital_area_no
f.hosp_scope_soid,
     -- hosp_scope_soid
f.hospital_soid,
     -- hospital_soid
f.sys_soid,
     -- sys_soid
f.is_del,
     -- is_del
f.created_at,
     -- created_at
f.modified_at,
     -- modified_at
f.sys_data_source,
     -- sys_data_source
f.is_sync,
     -- is_sync
f.local_created_at,
     -- local_created_at
f.local_modified_at,
     -- local_modified_at
f.source_table_created_at,
     -- source_table_created_at
f.local_table_created_at,
     -- local_table_created_at
f.gie_exam_flag,
     -- gie_exam_flag
f.painless_anes_flag -- painless_anes_flag
FROM tmp.tmp_medtech_ris_qctag_rpt_gie_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_99_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_14_organization_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_13_findings;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_12_report_type;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_11_report_categories;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_10_critical;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_09_boston;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_08_boston_per_treatment;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_07_boston_segment;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_06_registered_items;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_05_photos;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_04_charge_grade;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_03_affected_report;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_rpt_gie_01_org;
```

## 子作业 6 (job498758415892867075 - MEDTECH_RIS_QCTAG_TREAT_GIE_60)

目标表：PUBLIC.MEDTECH_RIS_QCTAG_TREAT_GIE


```sql
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_01_org;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_01_org
(
organization_code numeric,
code character varying(255),
id text
)
DISTRIBUTED BY (organization_code);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_01_org
(
organization_code,
code,
id
)
SELECT 
CASE 
WHEN code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
THEN CAST(code AS numeric(19,
    0)) 
END AS organization_code,
     code,
     MIN(id) AS id
FROM public.basedata_organization
WHERE is_del = '0' 
AND code ~ '^(0|-?[1-9][0-9]{0,
    18})$'
GROUP BY code
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_01_key ON tmp.tmp_medtech_ris_qctag_treat_gie_01_org (organization_code);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_01_org;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_main;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_main
(
exam_task_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_main
(
exam_task_id
)
SELECT t.exam_task_id 
FROM ods_wn_ris.exam_task t 
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT r.exam_task_id 
FROM ods_wn_ris.exam_report r 
WHERE r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT t.exam_task_id 
FROM ods_wn_ris.exam_task t
JOIN ods_wn_ris.exam_encounter n
ON n.exam_encounter_id = t.exam_encounter_id
WHERE n.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT d.exam_task_id 
FROM ods_wn_ris.exam_diag_treat d 
WHERE d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT d.exam_task_id 
FROM ods_wn_ris.exam_diag_treat d
JOIN ods_wn_ris.exam_diag_treat_result v
ON v.exam_diag_treat_id = d.exam_diag_treat_id
WHERE v.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ci.exam_task_id 
FROM ods_wn_ris.exam_charge_item ci 
WHERE ci.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT d.exam_task_id 
FROM ods_wn_ris.exam_diag_treat d
JOIN ods_wn_ris.exam_diag_treat_result v
ON v.exam_diag_treat_id = d.exam_diag_treat_id
JOIN ods_wn_ris.exam_special_item s
ON s.special_item_no = v.diag_treat_item_result
AND s.hospital_soid = v.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT t.exam_task_id 
FROM ods_wn_ris.exam_task t
JOIN ods_wn_ris.exam_dictionary d
ON d.hospital_soid = t.hospital_soid 
AND d.dict_item_no = t.encounter_type_no
WHERE d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_main_key ON tmp.tmp_medtech_ris_qctag_treat_gie_main (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_03_charge_grade;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_03_charge_grade
(
exam_task_id numeric(19,
    0),
l3 boolean,
l4 boolean
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_03_charge_grade
(
exam_task_id,
l3,
l4
)
SELECT
ci.exam_task_id,
BOOL_OR(ci.exam_item_name IN (
'胃镜下食管粘膜切除术',
     '胃镜下胃粘膜切除术',
     '胃镜下食管狭窄扩张术',
'胃镜下食管支架置入术',
     '胃镜下食管静脉曲张硬化剂套扎治疗术',
     '胃镜下胃底静脉曲张组织胶注射治疗术',
'胃镜下食管射频消融术',
     '胃镜下光动力治疗术',
     '胃镜下经皮胃、空肠造瘘术',
'胃镜下异物取出术',
     '胃镜下止血治疗术',
     '结肠镜下结肠粘膜切除术',
'结肠镜下结肠支架治疗术',
     '结肠镜下异物取出术',
     '结肠镜下止血治疗术',
'内镜下十二指肠息肉切除术',
     '内镜下十二指肠支架置入术',
     '十二指肠镜下止血治疗术',
'环扫及扇扫超声内镜检查术',
     '小肠镜检查术'
)) AS l3,
BOOL_OR(ci.exam_item_name IN (
'胃镜下食管粘膜剥离术',
     '胃镜下胃粘膜剥离术',
     '结肠镜下结肠粘膜剥离术',
'内镜逆行胰胆管造影术',
     '内镜下乳头括约肌切开术',
     '内镜下胆管括约肌切开术',
'内镜下胰管括约肌切开术',
     '内镜下壶腹气囊成型术',
     '内镜下胆管结石取石术',
'内镜下胰管结石取石术',
     '内镜下胆管结石机械碎石术',
     '内镜下胆管结石激光碎石术',
'内镜下胆管结石液电碎石术',
     '内镜下胆管扩张术',
     '内镜下胰管扩张术',
'内镜下胆管支架植入术',
     '内镜下胰管支架植入术',
     '内镜下副乳头括约肌切开术',
'内镜下副乳头支架植入术',
     '内镜下鼻胆管引流术',
     '内镜下胆管内超声检查术',
'内镜下胰管内超声检查术',
     '内镜下胆管射频消融术',
     '内镜下胰管射频消融术',
'内镜下十二指肠乳头腺瘤内镜切除术',
     '内镜下鼻胰管引流术',
     '胆管镜下光动力或氩气治疗术',
'胆管镜下电切治疗术',
     '超声内镜细针穿刺术',
     '超声内镜下放射粒子植入术',
'超声内镜下肿瘤标记术',
     '超声内镜下放射免疫治疗术',
     '超声内镜下肿瘤注射治疗术',
'超声内镜下射频消融术',
     '超声内镜下血管栓塞术',
     '超声内镜下假性囊肿引流术',
'超声内镜下胆管穿刺引流术',
     '超声内镜下胰管穿刺引流术',
     '超声内镜下脓肿穿刺引流术',
'超声内镜下光动力治疗术',
     '超声内镜辅助胰胆管造影术',
     '经口经隧道内镜下贲门括约肌切断术',
'经口经隧道内镜下间质瘤摘除术',
     '经皮胆道镜参照四级普通外科内镜手术目录',
     '经口胆道镜下胆管结石激光碎石术',
'经口胆道镜下胆管结石液电碎石术',
     '经口胆道镜下胆管活检术',
     '经口胰管镜检查和治疗术',
'经口胰管镜下活检术',
     '经胃腹腔探查术',
     '经胃腹膜活检术',
'经胃腹腔淋巴结活检术',
     '经胃肝囊肿开窗术',
     '经阴道胆囊切除术',
'小肠镜下治疗术'
)) AS l4
FROM tmp.tmp_medtech_ris_qctag_treat_gie_main a
JOIN ods_wn_ris.exam_charge_item ci
ON ci.exam_task_id = a.exam_task_id
WHERE ci.is_del = 0
GROUP BY ci.exam_task_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_03_key ON tmp.tmp_medtech_ris_qctag_treat_gie_03_charge_grade (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_03_charge_grade;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_04_treat_scope;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_04_treat_scope
(
exam_diag_treat_id numeric(19,
    0),
exam_task_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_diag_treat_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_04_treat_scope
(
exam_diag_treat_id,
exam_task_id
)
SELECT d.exam_diag_treat_id,
     d.exam_task_id
FROM tmp.tmp_medtech_ris_qctag_treat_gie_main a
JOIN ods_wn_ris.exam_diag_treat d
ON a.exam_task_id = d.exam_task_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_04_key ON tmp.tmp_medtech_ris_qctag_treat_gie_04_treat_scope (exam_diag_treat_id);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_04_treat_scope;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_05_treat_form;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_05_treat_form
(
exam_task_id numeric(19,
    0),
has_result boolean,
deep boolean
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_05_treat_form
(
exam_task_id,
has_result,
deep
)
SELECT a.exam_task_id,
BOOL_OR(v.diag_treat_item_result IS NOT NULL) AS has_result,
BOOL_OR(v.diag_treat_item_result = '是') AS deep
FROM tmp.tmp_medtech_ris_qctag_treat_gie_04_treat_scope a
JOIN ods_wn_ris.exam_diag_treat_result v
ON a.exam_diag_treat_id = v.exam_diag_treat_id
JOIN ods_wn_ris.exam_diag_treat d
ON d.exam_diag_treat_id = v.exam_diag_treat_id
WHERE d.is_del = 0 
AND v.is_del = 0 
AND v.system_source_no = 'EIS' 
AND v.diag_treat_item_no = 'XZXSCGCG'
GROUP BY a.exam_task_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_05_key ON tmp.tmp_medtech_ris_qctag_treat_gie_05_treat_form (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_05_treat_form;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_06_oper;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_06_oper
(
exam_diag_treat_id numeric(19,
    0),
exam_special_item_id numeric(19,
    0),
special_item_no character varying(80),
special_item_name character varying(64),
item_grade text,
rn bigint
)
DISTRIBUTED BY (exam_diag_treat_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_06_oper
(
exam_diag_treat_id,
exam_special_item_id,
special_item_no,
special_item_name,
item_grade,
rn
)
SELECT v.exam_diag_treat_id,
     s.exam_special_item_id,
     s.special_item_no,
     s.special_item_name,
CASE
WHEN s.special_item_class_name LIKE '%一级%' 
THEN '1'
WHEN s.special_item_class_name LIKE '%二级%' 
THEN '2'
WHEN s.special_item_class_name LIKE '%三级%' 
THEN '3'
WHEN s.special_item_class_name LIKE '%四级%' 
THEN '4'
END AS item_grade,
ROW_NUMBER() OVER (
PARTITION BY v.exam_diag_treat_id
ORDER BY v.lake_modified_at DESC NULLS LAST,
     v.exam_diag_treat_result_id DESC,
     s.exam_special_item_id DESC
) AS rn
FROM tmp.tmp_medtech_ris_qctag_treat_gie_04_treat_scope a
JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = a.exam_task_id
JOIN ods_wn_ris.exam_diag_treat_result v
ON v.exam_diag_treat_id = a.exam_diag_treat_id
JOIN ods_wn_ris.exam_special_item s
ON s.special_item_no = v.diag_treat_item_result
AND s.hospital_soid = v.hospital_soid 
AND s.exam_main_category_no = t.exam_main_category_no
WHERE v.is_del = 0 
AND v.diag_treat_item_no = 'SSZLJB' 
AND s.is_del = 0
AND s.system_source_no = 'EIS' 
AND s.special_item_class_name LIKE '%诊疗技术%'
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_06_key ON tmp.tmp_medtech_ris_qctag_treat_gie_06_oper (exam_diag_treat_id);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_06_oper;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_07_encounter_keys;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_07_encounter_keys
(
hospital_soid numeric(19,
    0),
encounter_type_no character varying(32)
)
DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_07_encounter_keys
(
hospital_soid,
encounter_type_no
)
SELECT DISTINCT t.hospital_soid,
     t.encounter_type_no
FROM tmp.tmp_medtech_ris_qctag_treat_gie_04_treat_scope a
JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = a.exam_task_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_07_key ON tmp.tmp_medtech_ris_qctag_treat_gie_07_encounter_keys (hospital_soid);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_07_encounter_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_08_encounter_type;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_08_encounter_type
(
hospital_soid numeric(19,
    0),
dict_item_no character varying(128),
dict_item_name text
)
DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_08_encounter_type
(
hospital_soid,
dict_item_no,
dict_item_name
)
SELECT d.hospital_soid,
     d.dict_item_no,
     MIN(d.dict_item_name) AS dict_item_name
FROM tmp.tmp_medtech_ris_qctag_treat_gie_07_encounter_keys k
JOIN ods_wn_ris.exam_dictionary d
ON d.hospital_soid = k.hospital_soid 
AND d.dict_item_no = k.encounter_type_no
WHERE d.is_del = 0 
AND d.system_source_no = 'EIS' 
AND d.dict_class_name = '就诊类型代码'
GROUP BY d.hospital_soid,
     d.dict_item_no
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_08_key ON tmp.tmp_medtech_ris_qctag_treat_gie_08_encounter_type (hospital_soid);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_08_encounter_type;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_09_active_report;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_09_active_report
(
exam_task_id numeric(19,
    0),
published boolean
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_09_active_report
(
exam_task_id,
published
)
SELECT r.exam_task_id,
     BOOL_OR(r.public_at IS NOT NULL) AS published
FROM tmp.tmp_medtech_ris_qctag_treat_gie_main a
JOIN ods_wn_ris.exam_report r
ON a.exam_task_id = r.exam_task_id
WHERE r.is_del = 0
GROUP BY r.exam_task_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_09_key ON tmp.tmp_medtech_ris_qctag_treat_gie_09_active_report (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_09_active_report;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_10_stone;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_10_stone
(
exam_task_id numeric(19,
    0),
counted boolean,
cleared boolean
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_10_stone
(
exam_task_id,
counted,
cleared
)
SELECT t.exam_task_id,
BOOL_OR((
COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%取石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%取石%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%网篮%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%网篮%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%取石球囊%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%取石球囊%'
)
AND NOT (
COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%未取石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%未取石%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%未行取石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%未行取石%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%未进行取石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%未进行取石%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%直接放置支架%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%直接放置支架%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%仅放置支架%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%仅放置支架%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%单纯支架%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%单纯支架%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%碎石后取石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%碎石后取石%'
)) AS counted,
BOOL_OR((
COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%取石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%取石%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%网篮%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%网篮%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%取石球囊%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%取石球囊%'
)
AND NOT (
COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%未取石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%未取石%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%未行取石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%未行取石%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%未进行取石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%未进行取石%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%直接放置支架%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%直接放置支架%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%仅放置支架%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%仅放置支架%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%单纯支架%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%单纯支架%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%碎石后取石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%碎石后取石%'
)
AND (
COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%取净%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%取净%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%完全清除%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%完全清除%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%无残留%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%无残留%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%未见结石残留%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%未见结石残留%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%未见充盈缺损%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%未见充盈缺损%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%无充盈缺损%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%无充盈缺损%'
)
AND NOT (
COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%部分取出%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%部分取出%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%部分清除%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%部分清除%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%仍有残留%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%仍有残留%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%可见残留%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%可见残留%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%残余结石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%残余结石%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%建议二次%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%建议二次%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%分期取石%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%分期取石%'
OR COALESCE(r.exam_findings_plain_text,
    '')      LIKE '%未取净%'
OR COALESCE(r.exam_conclusion_plain_text,
    '') LIKE '%未取净%'
)) AS cleared
FROM tmp.tmp_medtech_ris_qctag_treat_gie_main a
JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = a.exam_task_id
JOIN ods_wn_ris.exam_report r
ON r.exam_task_id = t.exam_task_id
WHERE t.is_del = 0 
AND r.is_del = 0 
AND t.system_source_no = 'EIS' 
AND t.exam_task_status >= 25
AND (
r.EXAM_FINDINGS_PLAIN_TEXT IS NOT NULL
OR r.EXAM_CONCLUSION_PLAIN_TEXT IS NOT NULL
)
AND (
t.EXAM_CATEGORY_NAME LIKE '%ERCP%'
)
AND (
COALESCE(r.EXAM_FINDINGS_PLAIN_TEXT,
    '')      LIKE '%胆总管结石%'
OR COALESCE(r.EXAM_CONCLUSION_PLAIN_TEXT,
    '') LIKE '%胆总管结石%'
OR COALESCE(r.EXAM_FINDINGS_PLAIN_TEXT,
    '')      LIKE '%胆管结石%'
OR COALESCE(r.EXAM_CONCLUSION_PLAIN_TEXT,
    '') LIKE '%胆管结石%'
)
GROUP BY t.exam_task_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_10_key ON tmp.tmp_medtech_ris_qctag_treat_gie_10_stone (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_10_stone;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_11_organization_keys;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_11_organization_keys
(
exam_task_id numeric(19,
    0),
area_code numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_11_organization_keys
(
exam_task_id,
area_code
)
SELECT DISTINCT t.exam_task_id,
COALESCE(t.source_hospital_soid,
     t.hospital_soid) AS area_code
FROM tmp.tmp_medtech_ris_qctag_treat_gie_04_treat_scope a
JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = a.exam_task_id
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_11_key ON tmp.tmp_medtech_ris_qctag_treat_gie_11_organization_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_11_organization_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_90_values;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_90_values
(
procedure_id character varying,
encounter_id character varying(64),
encounter_type_code character varying(32),
encounter_type_no text,
encounter_type_name text,
person_id character varying(64),
full_name character varying(128),
procedure_time timestamp without time zone,
exec_dept_id character varying,
exec_dept_no text,
exec_dept_name character varying(64),
procedure_type_id character varying,
procedure_type_no text,
procedure_type_name character varying(64),
gie_rpt_flag text,
exam_count_flag character varying,
endo_center_dept_flag character varying,
tech_grade_no text,
tech_grade_name text,
gie_l3_flag text,
gie_l4_flag text,
ercp_proc_flag text,
ercp_deep_cannul_flag text,
bile_duct_stone_flag text,
bile_duct_stone_clear_flag text,
current_status character varying,
hospital_area_id text,
hospital_area_no text,
hosp_scope_soid text,
hospital_soid text,
sys_soid character varying,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamptz,
local_modified_at timestamptz,
source_table_created_at character varying,
local_table_created_at character varying
)
DISTRIBUTED BY (procedure_id);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_90_values
(
procedure_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
procedure_time,
exec_dept_id,
exec_dept_no,
exec_dept_name,
procedure_type_id,
procedure_type_no,
procedure_type_name,
gie_rpt_flag,
exam_count_flag,
endo_center_dept_flag,
tech_grade_no,
tech_grade_name,
gie_l3_flag,
gie_l4_flag,
ercp_proc_flag,
ercp_deep_cannul_flag,
bile_duct_stone_flag,
bile_duct_stone_clear_flag,
current_status,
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
CAST(d.exam_diag_treat_id AS varchar) AS procedure_id,
n.encounter_no AS encounter_id,
t.encounter_type_no AS encounter_type_code,
CASE et.dict_item_name
WHEN '门诊' 
THEN '1' 
WHEN '急诊' 
THEN '2' 
WHEN '体检' 
THEN '3' 
WHEN '住院' 
THEN '4'
END AS encounter_type_no,
LEFT(et.dict_item_name,
    128) AS encounter_type_name,
t.patient_no AS person_id,
t.full_name AS full_name,
d.created_at AS procedure_time,
CAST(t.exec_dept_id AS varchar) AS exec_dept_id,
LEFT(t.exec_dept_no,
    32) AS exec_dept_no,
t.exec_dept_name AS exec_dept_name,
CAST(s.exam_special_item_id AS varchar) AS procedure_type_id,
LEFT(s.special_item_no,
    32) AS procedure_type_no,
s.special_item_name AS procedure_type_name,
CASE 
WHEN p.exam_task_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS gie_rpt_flag,
CAST('98175' AS varchar) AS exam_count_flag,
CAST('98175' AS varchar) AS endo_center_dept_flag,
COALESCE(s.item_grade,
CASE 
WHEN g.l4 
THEN '4' 
WHEN g.l3 
THEN '3' 
END) AS tech_grade_no,
'GIE_L' || COALESCE(s.item_grade,
CASE 
WHEN g.l4 
THEN '4' 
WHEN g.l3 
THEN '3' 
END) AS tech_grade_name,
CASE 
WHEN s.item_grade = '3' 
OR (s.item_grade IS NULL 
AND g.l3) 
THEN '98175' 
ELSE '98176' 
END AS gie_l3_flag,
CASE 
WHEN s.item_grade = '4' 
OR (s.item_grade IS NULL 
AND g.l4) 
THEN '98175' 
ELSE '98176' 
END AS gie_l4_flag,
CASE 
WHEN t.exam_category_name LIKE '%ERCP%' 
THEN '98175' 
ELSE '98176' 
END AS ercp_proc_flag,
CASE 
WHEN f.has_result 
AND p.published 
AND t.exam_task_status >= 50 
AND t.encounter_type_no IN ('138138',
     '138139',
     '145235') 
THEN 
CASE 
WHEN f.deep 
THEN '98175' 
ELSE '98176' 
END 
END AS ercp_deep_cannul_flag,
CASE 
WHEN sc.counted 
THEN '98175' 
ELSE '98176' 
END AS bile_duct_stone_flag,
CASE 
WHEN sc.counted 
THEN 
CASE 
WHEN sc.cleared 
THEN '98175' 
ELSE '98176' 
END 
END AS bile_duct_stone_clear_flag,
CAST('1' AS varchar) AS current_status,
area.id AS hospital_area_id,
LEFT(area.code,
    64) AS hospital_area_no,
COALESCE(o.id,
     CAST(t.hospital_soid AS VARCHAR)) AS hosp_scope_soid,
COALESCE(area.id,
     CAST(k.area_code AS VARCHAR)) AS hospital_soid,
CAST('WIN60' AS varchar) AS sys_soid,
CAST(0 AS smallint) AS is_del,
d.created_at AS created_at,
d.modified_at AS modified_at,
CAST('EXAM_DIAG_TREAT' AS varchar) AS sys_data_source,
CAST('1' AS varchar) AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
CAST(d.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at
FROM tmp.tmp_medtech_ris_qctag_treat_gie_04_treat_scope a
JOIN ods_wn_ris.exam_diag_treat d
ON d.exam_diag_treat_id = a.exam_diag_treat_id 
AND d.is_del = 0
JOIN ods_wn_ris.exam_task t
ON t.exam_task_id = d.exam_task_id 
AND t.is_del = 0
LEFT JOIN ods_wn_ris.exam_encounter n
ON n.exam_encounter_id = t.exam_encounter_id 
AND n.is_del = 0
LEFT JOIN tmp.tmp_medtech_ris_qctag_treat_gie_01_org o
ON o.organization_code = t.hospital_soid
LEFT JOIN tmp.tmp_medtech_ris_qctag_treat_gie_11_organization_keys k
ON k.exam_task_id = t.exam_task_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_treat_gie_01_org area
ON area.organization_code = k.area_code
LEFT JOIN tmp.tmp_medtech_ris_qctag_treat_gie_06_oper s
ON s.exam_diag_treat_id = d.exam_diag_treat_id 
AND s.rn = 1
LEFT JOIN tmp.tmp_medtech_ris_qctag_treat_gie_05_treat_form f
ON f.exam_task_id = t.exam_task_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_treat_gie_08_encounter_type et
ON et.hospital_soid = t.hospital_soid 
AND et.dict_item_no = t.encounter_type_no
LEFT JOIN tmp.tmp_medtech_ris_qctag_treat_gie_03_charge_grade g
ON g.exam_task_id = t.exam_task_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_treat_gie_09_active_report p
ON p.exam_task_id = t.exam_task_id
LEFT JOIN tmp.tmp_medtech_ris_qctag_treat_gie_10_stone sc
ON sc.exam_task_id = t.exam_task_id
WHERE t.system_source_no = 'EIS' 
AND t.exam_task_status >= 25
AND (s.exam_special_item_id IS NOT NULL 
OR f.has_result 
OR sc.counted 
OR t.exam_category_name LIKE '%ERCP%')
;
CREATE INDEX idx_tmp_medtech_ris_qctag_treat_gie_90_key ON tmp.tmp_medtech_ris_qctag_treat_gie_90_values (procedure_id);
ANALYZE tmp.tmp_medtech_ris_qctag_treat_gie_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_99_final;
CREATE TABLE tmp.tmp_medtech_ris_qctag_treat_gie_99_final
(
procedure_id character varying(64) NOT NULL,
encounter_id character varying(64),
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
full_name character varying(128),
procedure_time timestamp without time zone,
exec_dept_id character varying(64),
exec_dept_no character varying(32),
exec_dept_name character varying(64),
procedure_type_id character varying(64),
procedure_type_no character varying(32),
procedure_type_name character varying(64),
gie_rpt_flag character varying(8),
exam_count_flag character varying(8),
endo_center_dept_flag character varying(8),
tech_grade_no character varying(64),
tech_grade_name character varying(128),
gie_l3_flag character varying(8),
gie_l4_flag character varying(8),
ercp_proc_flag character varying(8),
ercp_deep_cannul_flag character varying(8),
esd_proc_flag character varying(8),
esd_r0_flag character varying(8),
eusfna_proc_flag character varying(8),
fna_path_pos_flag character varying(8),
bile_duct_stone_flag character varying(8),
bile_duct_stone_clear_flag character varying(8),
pancreatic_ca_flag character varying(8),
early_digest_ca_flag character varying(8),
sev_complic_flag character varying(8),
current_status character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
PRIMARY KEY (procedure_id,
     sys_soid,
     hosp_scope_soid)
)
DISTRIBUTED BY (procedure_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_medtech_ris_qctag_treat_gie_99_final
(
procedure_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
procedure_time,
exec_dept_id,
exec_dept_no,
exec_dept_name,
procedure_type_id,
procedure_type_no,
procedure_type_name,
gie_rpt_flag,
exam_count_flag,
endo_center_dept_flag,
tech_grade_no,
tech_grade_name,
gie_l3_flag,
gie_l4_flag,
ercp_proc_flag,
ercp_deep_cannul_flag,
esd_proc_flag,
esd_r0_flag,
eusfna_proc_flag,
fna_path_pos_flag,
bile_duct_stone_flag,
bile_duct_stone_clear_flag,
pancreatic_ca_flag,
early_digest_ca_flag,
sev_complic_flag,
current_status,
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
v.procedure_id AS procedure_id,
v.encounter_id AS encounter_id,
v.encounter_type_code AS encounter_type_code,
v.encounter_type_no AS encounter_type_no,
v.encounter_type_name AS encounter_type_name,
v.person_id AS person_id,
v.full_name AS full_name,
v.procedure_time AS procedure_time,
v.exec_dept_id AS exec_dept_id,
v.exec_dept_no AS exec_dept_no,
v.exec_dept_name AS exec_dept_name,
v.procedure_type_id AS procedure_type_id,
v.procedure_type_no AS procedure_type_no,
v.procedure_type_name AS procedure_type_name,
v.gie_rpt_flag AS gie_rpt_flag,
v.exam_count_flag AS exam_count_flag,
v.endo_center_dept_flag AS endo_center_dept_flag,
v.tech_grade_no AS tech_grade_no,
v.tech_grade_name AS tech_grade_name,
v.gie_l3_flag AS gie_l3_flag,
v.gie_l4_flag AS gie_l4_flag,
v.ercp_proc_flag AS ercp_proc_flag,
v.ercp_deep_cannul_flag AS ercp_deep_cannul_flag,
p.esd_proc_flag AS esd_proc_flag,
p.esd_r0_flag AS esd_r0_flag,
p.eusfna_proc_flag AS eusfna_proc_flag,
p.fna_path_pos_flag AS fna_path_pos_flag,
v.bile_duct_stone_flag AS bile_duct_stone_flag,
v.bile_duct_stone_clear_flag AS bile_duct_stone_clear_flag,
p.pancreatic_ca_flag AS pancreatic_ca_flag,
p.early_digest_ca_flag AS early_digest_ca_flag,
p.sev_complic_flag AS sev_complic_flag,
v.current_status AS current_status,
v.hospital_area_id AS hospital_area_id,
v.hospital_area_no AS hospital_area_no,
v.hosp_scope_soid AS hosp_scope_soid,
v.hospital_soid AS hospital_soid,
v.sys_soid AS sys_soid,
v.is_del AS is_del,
v.created_at AS created_at,
v.modified_at AS modified_at,
v.sys_data_source AS sys_data_source,
v.is_sync AS is_sync,
CASE 
WHEN p.procedure_id IS NOT NULL 
THEN p.local_created_at 
ELSE v.local_created_at 
END AS local_created_at,
v.local_modified_at AS local_modified_at,
v.source_table_created_at AS source_table_created_at,
v.local_table_created_at AS local_table_created_at
FROM tmp.tmp_medtech_ris_qctag_treat_gie_90_values v
LEFT JOIN public.medtech_ris_qctag_treat_gie p
ON p.procedure_id = v.procedure_id
AND p.sys_soid = v.sys_soid
AND p.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.medtech_ris_qctag_treat_gie t
USING tmp.tmp_medtech_ris_qctag_treat_gie_99_final f
WHERE
t.procedure_id = f.procedure_id
AND t.sys_soid = f.sys_soid
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.medtech_ris_qctag_treat_gie
(
procedure_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
procedure_time,
exec_dept_id,
exec_dept_no,
exec_dept_name,
procedure_type_id,
procedure_type_no,
procedure_type_name,
gie_rpt_flag,
exam_count_flag,
endo_center_dept_flag,
tech_grade_no,
tech_grade_name,
gie_l3_flag,
gie_l4_flag,
ercp_proc_flag,
ercp_deep_cannul_flag,
esd_proc_flag,
esd_r0_flag,
eusfna_proc_flag,
fna_path_pos_flag,
bile_duct_stone_flag,
bile_duct_stone_clear_flag,
pancreatic_ca_flag,
early_digest_ca_flag,
sev_complic_flag,
current_status,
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
f.procedure_id,
     -- procedure_id
f.encounter_id,
     -- encounter_id
f.encounter_type_code,
     -- encounter_type_code
f.encounter_type_no,
     -- encounter_type_no
f.encounter_type_name,
     -- encounter_type_name
f.person_id,
     -- person_id
f.full_name,
     -- full_name
f.procedure_time,
     -- procedure_time
f.exec_dept_id,
     -- exec_dept_id
f.exec_dept_no,
     -- exec_dept_no
f.exec_dept_name,
     -- exec_dept_name
f.procedure_type_id,
     -- procedure_type_id
f.procedure_type_no,
     -- procedure_type_no
f.procedure_type_name,
     -- procedure_type_name
f.gie_rpt_flag,
     -- gie_rpt_flag
f.exam_count_flag,
     -- exam_count_flag
f.endo_center_dept_flag,
     -- endo_center_dept_flag
f.tech_grade_no,
     -- tech_grade_no
f.tech_grade_name,
     -- tech_grade_name
f.gie_l3_flag,
     -- gie_l3_flag
f.gie_l4_flag,
     -- gie_l4_flag
f.ercp_proc_flag,
     -- ercp_proc_flag
f.ercp_deep_cannul_flag,
     -- ercp_deep_cannul_flag
f.esd_proc_flag,
     -- esd_proc_flag
f.esd_r0_flag,
     -- esd_r0_flag
f.eusfna_proc_flag,
     -- eusfna_proc_flag
f.fna_path_pos_flag,
     -- fna_path_pos_flag
f.bile_duct_stone_flag,
     -- bile_duct_stone_flag
f.bile_duct_stone_clear_flag,
     -- bile_duct_stone_clear_flag
f.pancreatic_ca_flag,
     -- pancreatic_ca_flag
f.early_digest_ca_flag,
     -- early_digest_ca_flag
f.sev_complic_flag,
     -- sev_complic_flag
f.current_status,
     -- current_status
f.hospital_area_id,
     -- hospital_area_id
f.hospital_area_no,
     -- hospital_area_no
f.hosp_scope_soid,
     -- hosp_scope_soid
f.hospital_soid,
     -- hospital_soid
f.sys_soid,
     -- sys_soid
f.is_del,
     -- is_del
f.created_at,
     -- created_at
f.modified_at,
     -- modified_at
f.sys_data_source,
     -- sys_data_source
f.is_sync,
     -- is_sync
f.local_created_at,
     -- local_created_at
f.local_modified_at,
     -- local_modified_at
f.source_table_created_at,
     -- source_table_created_at
f.local_table_created_at -- local_table_created_at
FROM tmp.tmp_medtech_ris_qctag_treat_gie_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_99_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_11_organization_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_10_stone;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_09_active_report;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_08_encounter_type;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_07_encounter_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_06_oper;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_05_treat_form;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_04_treat_scope;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_03_charge_grade;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_ris_qctag_treat_gie_01_org;
```

