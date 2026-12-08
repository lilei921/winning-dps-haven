# 作业: 肿瘤消融治疗技术_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job501355784480221186 - TUM_ABLAT_QCTAG_TRT_RPT_60)

目标表：PUBLIC.TUM_ABLAT_QCTAG_TRT_RPT


```sql
-- ============================================================
-- TUM_ABLAT_QCTAG_TRT_RPT 肿瘤消融治疗技术 60 HDW 抽取脚本
-- 目标表: public.TUM_ABLAT_QCTAG_TRT_RPT （肿瘤消融治疗技术_治疗报告）
-- 指标基线: 肿瘤消融治疗技术.xlsx（Sheet1 ODS_SQL 列）
-- 源库: ods_win60.inpatient_encounter,
     inpatient_record,
     inpatient_participant,
     employee_info,
     inp_patient_enc_diagnosis,
     inpatient_emr_content、ods_wn_sm.th_busi_operation_info、th_busi_doc_anaes_rec
-- 目标库: public
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- 增量覆盖: 手术（th_busi_operation_info.regoptid）、就诊（inpatient_encounter.encounter_id）、
--   病历正文（inpatient_emr_content.encounter_id）、诊断（inp_patient_enc_diagnosis.encounter_id）、
--   住院记录（inpatient_record.encounter_id）、参与人（inpatient_participant.encounter_id）、
--   麻醉记录（th_busi_doc_anaes_rec.regoptid）七路任一变更即重算。
--   【2026-11-16 修复】原只追手术与就诊两表：气胸/出血/脏器损伤/感染四类并发症本质写在术后病程记录里，
--   手术当天首次抽取时必然不存在，此后两表又不因病历新增而变更 lake_modified_at ⇒ 四个并发症标志永久冻结为否；
--   ASA（麻醉记录术后补录）、甲状腺良恶性（术后病理诊断）同病。现逐个补 EXISTS。
--   未纳入 employee_info：纯人员主数据，本脚本仅取其姓名兜底，若人员姓名勘误需按全量回刷处理。
-- FLAG 口径: ABLAT_TREAT_FLAG / ABLT_IND_OK_FLAG / ABLT_COMPL_FLAG / ABLT_BLEED_FLAG / ABLT_PNEU_FLAG / ABLT_ORG_INJ_FLAG / ABLT_SEV_INF_FLAG / ABLT_LOC_CTRL_FLAG / TUM_LT_2CM_FLAG / THY_BENI_TUM_FLAG / THY_MALI_TUM_FLAG 按临床营养.xlsx 口径判定
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段、公共表表达式和派生子查询。
-- 行粒度: 一条消融手术记录一条记录，主键 procedure_id 取手麻记录 regoptid。
-- 消融识别: 按《国家限制类技术目录（2022年版）》G08 的 ICD-9-CM-3 编码清单匹配 designedoptcode，不再按拟施手术名称模糊匹配。
-- 指征四项: PTA>50%、Child-Pugh A/B 级、ECOG 0-2 级、ASA I-III 级，四项同时达标才置 ABLT_IND_OK_FLAG=98175。注意 PTA=50% 判不合格（严格大于）。
-- 完成率: 计划病灶数取病历『计划/拟 … N 个/枚/处/灶』，完成病灶数取『完成/完全 … N 个/枚/处/灶』，
--   完成数不小于计划数且计划数大于 0 才置 ABLT_COMPL_FLAG=98175。
--   【2026-11-17 修复 S1-1】取数前先剥离日期/时间片段，正则要求「关键词 + 不含数字的短空白 + 数字 + 量词」，
--   并对结果加值域护栏（计划 1~20 / 完成 0~20）。原写法会把「拟于2026-11-16行消融」的 202 当病灶数，
--   导致 ABLT_COMPL_FLAG 恒否。详见 02_emr 段注释。
-- 器官障碍: ORG_DYSF_FLAG 按 Child-Pugh 分级两态输出（C→98175 是 / A、B 及未记录→98176 否）。
--   【2026-11-17 修复 S1-2】原为「CHILD_OK 不达标即判有障碍」，把"没写分级"也算成有障碍，方向反了。
--   【2026-11-18 修复 S2-9】CHILD_GRADE 改按「结论句」取级：排除「Child-Pugh C 级为手术禁忌」
--   「禁忌症：Child-Pugh C 级」这类**判据句**，不再让引用禁忌标准的正常 A 级病例被判成 C 级；
--   同时删除与之并行的 CHILD_OK 列，指征四项的 Child 判据改由 CHILD_GRADE IN ('A',
    'B') 派生
--   ⇒ ORG_DYSF_FLAG 与 ABLT_IND_OK_FLAG 同源，不可能出现「指征达标=是 且 器官障碍=是」。
-- 局部控制: 病历正向命中完全消融/无强化/无活性，且全文无部分消融/有强化/复发等否定表述。增强影像尚未接入，暂以病历文本判定。
-- 并发症四项: 出血/气胸/邻近脏器损伤/严重感染按病历文本判定；【2026-11-16 修复】均加否定排除，
--   「无活动性出血」「术后复查未见气胸」等描述不再判为发生，否定式用 [^。；，,
    ]{0,
    10} 限定同句近邻。
--   【2026-11-18 修复 S2-6】四项并发症与局部控制统一加「术后文书」时间窗（created_at 不早于手术时间），
--   入院记录现病史里的「既往气胸」「外院消融后出血」不再计入本次并发症。指征四项、病灶数、径线不加此窗
--   （来源文书术前术后都会写，加窗会让 PLAN_LESION_QTY 归零、ABLT_COMPL_FLAG 恒否）。
-- 肿瘤径线: 【2026-11-18 修复 S2-8】先取「关键词+数值+单位」整段，按 mm/毫米 ÷10 归一到厘米，
--   再加 0.1~30 厘米护栏；裸「大小」前先抹掉「大小便/二便/大小失禁」噪声词。原写法 15mm 当 15cm 判、
--   「大小便 3 次」当 3cm 判，TUM_LT_2CM_FLAG 与 TUM_MAX_DIA_CM 同时失真。
-- 例次数: 【2026-11-18 修复 S2-5】ABLT_PROC_CNT 由「本次增量命中的手术数」改为「按就诊回扫全量手术表的
--   消融例次数」，否则跨增量批次时例次数恒为 1，且首末/锚点标志会出现多条「首次消融」。
-- 表连接: 就诊与手麻记录为 
INNER JOIN ... ON（原为笛卡尔连接 + 
WHERE 等值过滤，语义等价但把笛卡尔去重完全交给优化器）。
-- 数据前置条件: 手麻记录 inhospitalno 必须能在 ods_win60.inpatient_encounter 命中就诊。两者不相交时本表无输出，需先排查 ODS 同步链路。
--   关联键说明: inhospitalno 与 inpatient_encounter.encounter_id 同域（2026-11-16 业务库现场验证：
--   TH_BUSI_OPERATION_INFO.inhospitalno = 525071462164779009，inpatient_encounter.encounter_id 同值命中 1 行），
--   故此键成立、无需改用 inpat_enc_reg_seq_no（兄弟专业用该键是各自环境的选择，不构成对本键的反证）。
-- ============================================================
-- ------------------------------------------------------------
-- 00 主临时表: 消融例次增量 key
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_main;
CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_main
(
SOURCE_PROCEDURE_ID varchar(64),
SOURCE_ENCOUNTER_ID_NUM numeric(19,
     0),
PROCEDURE_ID varchar(64),
ENCOUNTER_ID varchar(64),
PROCEDURE_AT timestamp,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_main
(
SOURCE_PROCEDURE_ID,
SOURCE_ENCOUNTER_ID_NUM,
PROCEDURE_ID,
ENCOUNTER_ID,
PROCEDURE_AT,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(surg.regoptid AS VARCHAR) AS SOURCE_PROCEDURE_ID,
ie.encounter_id AS SOURCE_ENCOUNTER_ID_NUM,
CAST(surg.regoptid AS VARCHAR) AS PROCEDURE_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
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
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON CAST(ie.encounter_id AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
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
surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
-- 【2026-11-16 修复】下游各段实际参与取数的 ODS 表逐个纳入增量。
-- 原只追「手术 + 就诊」两表，而 02_emr 依赖 inpatient_emr_content
-- （气胸/出血/脏器损伤/感染这四类并发症本质写在术后病程记录里）、
-- 03_dx 依赖 inp_patient_enc_diagnosis（术后病理诊断）、
-- 04_anaes 依赖 th_busi_doc_anaes_rec（麻醉记录可能术后补录）、
-- 01_base 依赖 inpatient_record / inpatient_participant。
-- 不追这些表的结果是：手术当天首次抽取时它们尚不存在 → 相应标志落「否」，
-- 此后手术记录与就诊表都不因病历新增而变更 lake_modified_at → 永久不再重算。
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_emr_content ec_inc
WHERE ec_inc.encounter_id = ie.encounter_id
AND COALESCE(ec_inc.lake_del_flag,
     0) = 0
AND ec_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1 
FROM ods_win60.inp_patient_enc_diagnosis dx_inc
WHERE dx_inc.encounter_id = ie.encounter_id
AND dx_inc.diagnosis_pri_sec_code = 98451
AND COALESCE(dx_inc.lake_del_flag,
     0) = 0
AND dx_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_record ir_inc
WHERE ir_inc.encounter_id = ie.encounter_id
AND ir_inc.hospital_soid = ie.hospital_soid
AND COALESCE(ir_inc.lake_del_flag,
     0) = 0
AND ir_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1 
FROM ods_win60.inpatient_participant ip_inc
WHERE ip_inc.encounter_id = ie.encounter_id
AND ip_inc.inpat_participant_type_code = 1000096
AND COALESCE(ip_inc.is_del,
     0) = 0
AND ip_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
OR EXISTS (
SELECT 1 
FROM ods_wn_sm.th_busi_doc_anaes_rec anae_inc
WHERE anae_inc.regoptid = surg.regoptid
AND COALESCE(anae_inc.lake_del_flag,
     0) = 0
AND anae_inc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
)
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_trt_rpt_main;
CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_main ON tmp.tmp_tum_ablat_qctag_trt_rpt_main
(
PROCEDURE_ID,
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 00b 例次锚点: 同一就诊的消融例次数、首次与末次例次
--   【2026-11-18 修复 S2-5】例次数改为回扫全量手术表，不再从 main 增量池计数。
--   原实现 COUNT 只数「本次增量命中的手术」：同一就诊两次消融分别落在两个增量批次时，
--   每批各看到 1 条 ⇒ ABLT_PROC_CNT 恒为 1（永远统计不到第 2 例次）；
--   更糟的是两次都满足「PROCEDURE_ID = FIRST_PROCEDURE_ID」⇒ 目标表出现多条「首次消融」，
--   首次/末次/就诊锚点三个标志全错。
--   现在：以 main 里的就诊集合为驱动，回扫 ods_wn_sm.th_busi_operation_info 全量
--   （沿用同一份 39 位 ICD-9-CM-3 消融编码清单、同一 lake_del_flag 过滤），取该就诊的全部消融例次。
--   代价是每条就诊一次 inhospitalno 等值回扫，量级可控。
--   FIRST/LAST 改为按 regoptid 的**数值**大小取（原为 varchar 的 MIN/MAX）：
--   字符串序在 regoptid 位数不同时会给出错误的首末例次，本处一并收口。
--   注：39 个编码清单在本文件出现两次（00 主表、00b 本段），改清单必须两处同改。
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_00_enc_cnt;
CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_00_enc_cnt
(
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
ABLT_PROC_CNT numeric(9,
     0),
FIRST_PROCEDURE_ID varchar(64),
LAST_PROCEDURE_ID varchar(64)
);
INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_00_enc_cnt
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
ABLT_PROC_CNT,
FIRST_PROCEDURE_ID,
LAST_PROCEDURE_ID
)
SELECT
e.ENCOUNTER_ID,
e.HOSP_SCOPE_SOID,
e.SYS_SOID,
COUNT(DISTINCT surg.regoptid) AS ABLT_PROC_CNT,
CAST(MIN(surg.regoptid) AS VARCHAR) AS FIRST_PROCEDURE_ID,
CAST(MAX(surg.regoptid) AS VARCHAR) AS LAST_PROCEDURE_ID
FROM (
SELECT DISTINCT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_main m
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
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_trt_rpt_00_enc_cnt;
CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_00_enc_cnt ON tmp.tmp_tum_ablat_qctag_trt_rpt_00_enc_cnt
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 01 基础信息: 就诊、患者、科室、主诊医生、入出院与主诊断
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_01_base;
CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_01_base
(
SOURCE_ENCOUNTER_ID_NUM numeric(19,
     0),
ENCOUNTER_ID varchar(64),
PROCEDURE_ID varchar(64),
PROCEDURE_AT timestamp,
TREAT_MODE_ID varchar(64),
TREAT_MODE_NO varchar(64),
TREAT_MODE_NAME varchar(128),
ABLT_METHOD_CODE varchar(64),
ABLT_METHOD_NO varchar(64),
ABLT_METHOD_NAME varchar(128),
TRT_DEPT_ID varchar(64),
TRT_DEPT_NO varchar(32),
TRT_DEPT_NAME varchar(64),
RECORD_AT timestamp,
ABLT_PROC_CNT numeric(9,
     0),
FIRST_PROCEDURE_ID varchar(64),
LAST_PROCEDURE_ID varchar(64),
SURG_LAKE_MODIFIED_AT timestamp,
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128),
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
HOSPITAL_STAY_DAYS numeric(9,
     2),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_01_base
(
SOURCE_ENCOUNTER_ID_NUM,
ENCOUNTER_ID,
PROCEDURE_ID,
PROCEDURE_AT,
TREAT_MODE_ID,
TREAT_MODE_NO,
TREAT_MODE_NAME,
ABLT_METHOD_CODE,
ABLT_METHOD_NO,
ABLT_METHOD_NAME,
TRT_DEPT_ID,
TRT_DEPT_NO,
TRT_DEPT_NAME,
RECORD_AT,
ABLT_PROC_CNT,
FIRST_PROCEDURE_ID,
LAST_PROCEDURE_ID,
SURG_LAKE_MODIFIED_AT,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
ADMIT_AT,
DISCHARGE_AT,
HOSPITAL_STAY_DAYS,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT ON (m.PROCEDURE_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.SOURCE_ENCOUNTER_ID_NUM AS SOURCE_ENCOUNTER_ID_NUM,
-- SOURCE_ENCOUNTER_ID_NUM
m.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
m.PROCEDURE_ID AS PROCEDURE_ID,
-- 治疗/手术记录ID
m.PROCEDURE_AT AS PROCEDURE_AT,
-- 治疗/手术时间
CAST(surg.designedoptcode AS VARCHAR) AS TREAT_MODE_ID,
-- 治疗方式ID
CAST(surg.designedoptcode AS VARCHAR) AS TREAT_MODE_NO,
-- 治疗方式编号
surg.designedoptname AS TREAT_MODE_NAME,
-- 治疗方式名称
CAST(surg.designedoptcode AS VARCHAR) AS ABLT_METHOD_CODE,
-- 消融方式代码
CAST(surg.designedoptcode AS VARCHAR) AS ABLT_METHOD_NO,
-- 消融方式编号
surg.designedoptname AS ABLT_METHOD_NAME,
-- 消融方式名称
CAST(surg.deptid AS VARCHAR) AS TRT_DEPT_ID,
-- 治疗科室ID
CAST(surg.deptid AS VARCHAR) AS TRT_DEPT_NO,
-- 治疗科室编号
surg.deptname AS TRT_DEPT_NAME,
-- 治疗科室名称
m.PROCEDURE_AT AS RECORD_AT,
-- 记录时间
enc_cnt.ABLT_PROC_CNT AS ABLT_PROC_CNT,
-- 本次就诊消融例次数
enc_cnt.FIRST_PROCEDURE_ID AS FIRST_PROCEDURE_ID,
-- FIRST_PROCEDURE_ID
enc_cnt.LAST_PROCEDURE_ID AS LAST_PROCEDURE_ID,
-- LAST_PROCEDURE_ID
surg.lake_modified_at AS SURG_LAKE_MODIFIED_AT,
-- SURG_LAKE_MODIFIED_AT
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
-- 就诊类型代码
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
-- 就诊类型编号
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
-- 患者ID
COALESCE(ie.full_name,
     ir.full_name) AS FULL_NAME,
-- 患者姓名
COALESCE(ie.birth_date,
     ir.birth_date) AS BIRTH_DATE,
-- 出生日期
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
-- 性别代码
gender_vs.value_no AS GENDER_NO,
-- 性别编号
gender_vs.value_desc AS GENDER_NAME,
-- 性别名称
CAST(ip.employee_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
-- 主诊医生ID
ip.employee_no AS ATTENDING_DOCTOR_NO,
-- 主诊医生编号
COALESCE(ip.employee_name,
     ei.employee_name) AS ATTENDING_DOCTOR_NAME,
-- 主诊医生姓名
dx.diagnosis_no AS PRIMARY_DIAG_NO,
-- 主要诊断编号
dx.diagnosis_desc AS PRIMARY_DIAG_NAME,
-- 主要诊断名称
ie.first_admitted_to_ward_at AS ADMIT_AT,
-- 入院时间
ie.discharged_from_hospital_at AS DISCHARGE_AT,
-- 出院时间
CASE
WHEN ie.discharged_from_hospital_at IS NOT NULL
AND ie.first_admitted_to_ward_at IS NOT NULL
THEN ROUND(CAST(EXTRACT(EPOCH 
FROM ie.discharged_from_hospital_at - ie.first_admitted_to_ward_at) / 86400.0 AS NUMERIC),
     2)
ELSE NULL::NUMERIC
END AS HOSPITAL_STAY_DAYS,
-- 住院天数
CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
-- 当前状态
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
-- 院区ID
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
-- 院区编号
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 院区归属机构ID
m.HOSPITAL_SOID AS HOSPITAL_SOID,
-- 医疗机构ID
m.SYS_SOID AS SYS_SOID
-- 系统标识
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_main m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
ON m.SOURCE_PROCEDURE_ID = surg.regoptid
AND surg.lake_del_flag = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON m.SOURCE_ENCOUNTER_ID_NUM = ie.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
AND ir.lake_del_flag = 0
LEFT JOIN ods_win60.inpatient_participant ip
ON ie.encounter_id = ip.encounter_id
AND ip.inpat_participant_type_code = 1000096
LEFT JOIN ods_win60.employee_info ei
ON ip.employee_id = ei.employee_id
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND dx.diagnosis_pri_sec_code = 98451
AND dx.lake_del_flag = 0
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN tmp.tmp_tum_ablat_qctag_trt_rpt_00_enc_cnt enc_cnt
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
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_trt_rpt_01_base;
CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_01_base ON tmp.tmp_tum_ablat_qctag_trt_rpt_01_base
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 02 病历要素: 指征四项、病灶数、并发症、局部控制、肿瘤径线
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_02_emr;
CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_02_emr
(
PROCEDURE_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
PLAN_LESION_QTY numeric(19,
     4),
COMPL_LES_QTY numeric(19,
     4),
TUM_MAX_DIA_CM numeric(19,
     4),
PTA_VALUE numeric(19,
     4),
PTA_OK varchar(8),
-- 【2026-11-18 修复 S2-9】原 CHILD_OK 列已删除：它与 CHILD_GRADE 是两套独立正则，
-- 一个判「全文有 A/B 即可」、一个判「取最高级」，同一份病历可能给出互相矛盾的结论
--（「指征达标=是、分级=C 级」⇒ 器官障碍=是）。现统一由 CHILD_GRADE 一列决定：
-- ABLT_IND_OK_FLAG 用 CHILD_GRADE IN ('A',
    'B')，ORG_DYSF_FLAG 用 CHILD_GRADE='C'，不可能再冲突。
CHILD_GRADE varchar(16),
ECOG_OK varchar(8),
ECOG_SCORE numeric(19,
     4),
ASA_OK varchar(8),
IND_PRESENT_CNT numeric(9,
     0),
ABLT_BLEED_FLAG varchar(8),
ABLT_PNEU_FLAG varchar(8),
ABLT_ORG_INJ_FLAG varchar(8),
ABLT_SEV_INF_FLAG varchar(8),
ABLT_LOC_CTRL_FLAG varchar(8),
TUM_LT_2CM_FLAG varchar(8),
EMR_AT timestamp
);
INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_02_emr
(
PROCEDURE_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
PLAN_LESION_QTY,
COMPL_LES_QTY,
TUM_MAX_DIA_CM,
PTA_VALUE,
PTA_OK,
CHILD_GRADE,
ECOG_OK,
ECOG_SCORE,
ASA_OK,
IND_PRESENT_CNT,
ABLT_BLEED_FLAG,
ABLT_PNEU_FLAG,
ABLT_ORG_INJ_FLAG,
ABLT_SEV_INF_FLAG,
ABLT_LOC_CTRL_FLAG,
TUM_LT_2CM_FLAG,
EMR_AT
)
SELECT
m.PROCEDURE_ID AS PROCEDURE_ID,
-- 治疗/手术记录ID
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 院区归属机构ID
m.SYS_SOID AS SYS_SOID,
-- 系统标识
MAX(ec.plan_qty) AS PLAN_LESION_QTY,
-- 计划消融病灶数
MAX(ec.compl_qty) AS COMPL_LES_QTY,
-- 实际完成消融病灶数
MAX(ec.tum_size_cm) AS TUM_MAX_DIA_CM,
-- 肿瘤最大径厘米
-- 【2026-11-18 修复 S2-8】原写法从原文剥非数字后强转 numeric，mm 不换算、无值域护栏；
--   现统一取 02_emr 子查询里已换算成厘米并加了 0.1~30 护栏的 tum_size_cm。判据变化：
--   「最大径 15mm」由 15cm 变为 1.5cm，TUM_LT_2CM_FLAG 随之由「否」变「是」（这才是对的）。
MAX(
CASE 
WHEN REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text 
FROM '((凝血酶原活动度|PTA)[^0-9]{0,
    10}[0-9]{1,
    3}(\.[0-9]{1,
    2})?)'),
     '[^0-9.]',
     '',
     'g') ~ '^[0-9]+(\.[0-9]+)?$' 
THEN CAST(REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text 
FROM '((凝血酶原活动度|PTA)[^0-9]{0,
    10}[0-9]{1,
    3}(\.[0-9]{1,
    2})?)'),
     '[^0-9.]',
     '',
     'g') AS NUMERIC) 
END) AS PTA_VALUE,
-- 凝血酶原活动度测定值
CASE
-- 【2026-11-16 修复】改为数值化比较，判据「严格大于 50 个百分点」（与头注释「PTA=50% 判不合格」一致）。
-- 原正则 (0\.[5-9][0-9]?|[5-9][0-9]|100) 把 50 与 0.5（即 50%）都算达标，且漏了 51~59 的整数写法。
-- 提取值与下面 PTA_VALUE 同表达式；提取值 < 1 视为小数比例（0.55 即 55%）乘 100 归一后再比较，
-- 用「< 1」而非「<= 1」，以免 PTA=1 个百分点（重度肝衰）被放大成 100 判达标。
WHEN MAX(
CASE
WHEN REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text 
FROM '((凝血酶原活动度|PTA)[^0-9]{0,
    10}[0-9]{1,
    3}(\.[0-9]{1,
    2})?)'),
     '[^0-9.]',
     '',
     'g') ~ '^[0-9]+(\.[0-9]+)?$'
THEN 
CASE
WHEN CAST(REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text 
FROM '((凝血酶原活动度|PTA)[^0-9]{0,
    10}[0-9]{1,
    3}(\.[0-9]{1,
    2})?)'),
     '[^0-9.]',
     '',
     'g') AS NUMERIC) < 1
THEN CAST(REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text 
FROM '((凝血酶原活动度|PTA)[^0-9]{0,
    10}[0-9]{1,
    3}(\.[0-9]{1,
    2})?)'),
     '[^0-9.]',
     '',
     'g') AS NUMERIC) * 100
ELSE CAST(REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text 
FROM '((凝血酶原活动度|PTA)[^0-9]{0,
    10}[0-9]{1,
    3}(\.[0-9]{1,
    2})?)'),
     '[^0-9.]',
     '',
     'g') AS NUMERIC)
END
END) > 50
-- 【2026-11-17 修复 语法错误】这条 
OR 分支原来写在 
THEN '98175' 之后：
--   
WHEN MAX(...) > 50 
THEN '98175' 
OR MAX(...) = 1 
THEN '98175'
--   解析器会把 `'98175' 
OR MAX(...) = 1` 当成第一个分支的**结果表达式**，再遇到下一个
--   
THEN 就报 syntax error at or near "
THEN"（库上实测，本文件第 523 行）。
--   
OR 分支必须并进 
WHEN 条件、由同一个 
THEN 收口。判据未变：
--   「PTA 数值 > 50」或「病历写明 PTA 正常 / 正常范围」二者之一即达标。
OR MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(凝血酶原活动度|PTA)\s*(?:[（(][^）)]{0,
    12}[）)])?\s*(测定|测定值|检查)?\s*[:：=]?\s*(正常|正常范围)' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175'
ELSE '98176'
END AS PTA_OK,
-- PTA_OK
-- 【2026-11-18 修复 S2-9】此处原有 CHILD_OK 一列（「全文出现 A/B 或 5~9 分即达标」），
-- 与下面按最高级取值的 CHILD_GRADE 是两套独立正则，同一份病历会给出互相矛盾的结论：
--   「Child-Pugh C 级为手术禁忌，本例 A 级」⇒ CHILD_OK=是（指征达标）、CHILD_GRADE=C（器官障碍），
-- 而 S1-2 之后 ORG_DYSF_FLAG 依赖 CHILD_GRADE ⇒ 正常病例被判「器官功能障碍=是」。
-- 该列已删除，改由 CHILD_GRADE 单一来源派生（见 99_final 里 ABLT_IND_OK_FLAG 的 Child 判据）。
CASE
-- 【2026-11-17 修复 S1-2 依赖项】分级字母后面加「不再紧跟拉丁字母」的边界。
-- 原 `child[^。；\n]{0,
    20}(c|cｃ)` 会把「Child-Pugh classification」里 classification 的
-- 首字母 c 判成 C 级（A 分支同理会命中 classific**a**tion 的那个 a），
-- 结果是正常病例被大面积标成 C 级。ORG_DYSF_FLAG 改为依赖本列后必须先修这里，
-- 否则等于把「误判 C 级」原封不动翻译成「器官功能障碍=是」，比修前更糟。
-- 同时：句界补半角分号；跨字上限 20 → 24，容得下「Child-Pugh classification A」这类英文写法
--（classification 距 child 21 字，原 20 字上限会把结论字母挡在外面），
-- 而词内字母仍被 (?![a-zA-Z]) 挡住。
-- 【2026-11-18 修复 S2-9】按「结论句」取分级，不再把**判据句**当成结论：
--   原实现只按 C>B>A 取全文最高级，遇到术前讨论/模板里的
--     「Child-Pugh C 级为手术禁忌」「禁忌症：Child-Pugh C 级」「Child-Pugh C 级患者不宜手术」
--  就会把一条正常的 A 级病例判成 C 级；而 S1-2 之后 ORG_DYSF_FLAG 依赖本列，
--  等于把「引用禁忌标准」直接翻译成「器官功能障碍=是」（上报指标虚高）。
--   现在两条护栏：
--     ① 后置护栏——分级字母后面若紧跟「级?+患者?+为/属+禁忌/不宜/禁止/不推荐/不能/不可/除外」，
--        该次命中不采信（用 ARE 的负向先行断言 (?!…) 实现，本文件其它分支已在用同一语法）；
--     ② 前置护栏——「禁忌症/绝对禁忌/手术禁忌/不宜/禁止/不推荐」距 child ≤6 字时，
--        该文书不参与 C 级判定（用文档级 NOT 实现，因为 PG 只有定长后顾，写不出变长「禁忌」前缀）。
--   护栏只加在 C 级上：A/B 级被误排除会让「没测到」变多，方向同样是错，收益不划算。
--   已知缺口：同一份文书既写判据又写真 C 级时可能漏判 C（宁可漏报障碍，不误报——误报会直接抬高上报值）。
--   同时补入「肝功能 X 级」这一与 CHILD_OK 原有口径对齐的写法，使 CHILD_PUGH_GRADE 不再漏这类病历。
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* 'child[^。；\x3b\n]{0,
    24}(c|cｃ)(?![a-zA-Zａ-ｚＡ-Ｚ])(?!\s*级?\s*(患者|病人|病例|者)?\s*(?:[（(][^）)]{0,
    12}[）)])?\s*[，,
    ]?\s*(为|属|则|即)?\s*(绝对|手术)?\s*(禁忌|不宜|禁止|不推荐|不能|不可|除外))'
AND ec.inp_emr_content_plain_text !~* '(禁忌症?|绝对禁忌|手术禁忌|不推荐|禁止|不宜)[^。；\x3b\n]{0,
    6}child[^。；\x3b\n]{0,
    24}(c|cｃ)'
THEN 1 
ELSE 0 
END) = 1 
THEN 'C'
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '肝功能\s*[:：]?\s*(c|cｃ)\s*级(?![a-zA-Zａ-ｚＡ-Ｚ])' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'C'
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* 'child[^。；\x3b\n]{0,
    24}(b|bｂ)(?![a-zA-Zａ-ｚＡ-Ｚ])(?!\s*级?\s*[，,
    ]?\s*(为|属|则|即)?\s*(绝对|手术)?\s*(禁忌|不宜|禁止|不推荐|不能|不可|除外))' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'B'
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '肝功能\s*[:：]?\s*(b|bｂ)\s*级(?![a-zA-Zａ-ｚＡ-Ｚ])' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'B'
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* 'child[^。；\x3b\n]{0,
    24}(a|aａ)(?![a-zA-Zａ-ｚＡ-Ｚ])(?!\s*级?\s*[，,
    ]?\s*(为|属|则|即)?\s*(绝对|手术)?\s*(禁忌|不宜|禁止|不推荐|不能|不可|除外))' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'A'
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '肝功能\s*[:：]?\s*(a|aａ)\s*级(?![a-zA-Zａ-ｚＡ-Ｚ])' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'A'
-- 只写评分没写字母时按 Child-Pugh 总分归档（5~6 A / 7~9 B / 10~15 C）。
-- 要求「评分|积分|总分|score」紧跟数字，避开「评分标准为 5-15 分」「评分范围 …」这类说明句；
-- 字母分支放在前面，因为字母才是病历里的结论表述，评分多为并列补充。
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* 'child[^。；\x3b\n]{0,
    10}?(评分|积分|总分|score)\s*(为|是)?\s*[:：=]?\s*(1[0-5])\s*分' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'C'
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* 'child[^。；\x3b\n]{0,
    10}?(评分|积分|总分|score)\s*(为|是)?\s*[:：=]?\s*([7-9])\s*分' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'B'
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* 'child[^。；\x3b\n]{0,
    10}?(评分|积分|总分|score)\s*(为|是)?\s*[:：=]?\s*([5-6])\s*分' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'A'
ELSE NULL::VARCHAR(16)
END AS CHILD_GRADE,
-- CHILD_GRADE
CASE
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* 'ecog\s*(评分|分级|ps|score)?\s*[:：]?\s*(≤|<|＜|不超过|=|为|是)?\s*(0|1|2|Ⅰ|Ⅱ|I{1,
    2})(?![0-9IVX])' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ECOG_OK,
-- ECOG_OK
MAX(
CASE 
WHEN REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text 
FROM '(ecog[^0-9]{0,
    10}[0-9]{1,
    2})'),
     '[^0-9.]',
     '',
     'g') ~ '^[0-9]+(\.[0-9]+)?$' 
THEN CAST(REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text 
FROM '(ecog[^0-9]{0,
    10}[0-9]{1,
    2})'),
     '[^0-9.]',
     '',
     'g') AS NUMERIC) 
END) AS ECOG_SCORE,
-- ECOG评分
CASE
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* 'asa\s*(评分|分级|病情分级|physical\s*status|ps)?\s*[:：]?\s*(≤|<|＜|不超过|=|为|是)?\s*(Ⅰ|Ⅱ|Ⅲ|I{1,
    3}|1|2|3)(?![0-9IVX])' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ASA_OK,
-- ASA_OK
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(凝血酶原活动度|pta)' 
THEN 1 
ELSE 0 
END) = 1 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(child|肝功能)' 
THEN 1 
ELSE 0 
END) = 1 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* 'ecog' 
THEN 1 
ELSE 0 
END) = 1 
THEN 1 
ELSE 0 
END
+ 
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(asa|麻醉分级|麻醉评估)' 
THEN 1 
ELSE 0 
END) = 1 
THEN 1 
ELSE 0 
END AS IND_PRESENT_CNT,
-- IND_PRESENT_CNT
CASE
-- 【2026-11-16 修复】加否定排除：「无活动性出血」「术后复查未见气胸」等描述不再判为发生。
-- 否定式用 [^。；，,
    ]{0,
    10} 限定同句近邻（句号/分号/逗号均为截断），避免全文任一「无」字误杀真阳性
--（整形美容 NOT LIKE 无+皮瓣血管危象 踩过的坑）。
-- 【2026-11-18 修复 S2-6】并发症四项与局部控制（含 ABLT_LOC_CTRL_FLAG）统一加「术后文书」时间窗：
--   原来只按 encounter_id 关联，把入院记录现病史里的「既往气胸」「外院消融后出血」「术前已有感染」
--   也算成本次并发症 ⇒ 并发症率虚高（这是上报指标）。
--   现要求文书 created_at 不早于手术时间；created_at 缺失或 PROCEDURE_AT 缺失时放行（
OR IS NULL），
--   与 FOLLOWUP 03_locctrl 的 S1-5 修复同口径——审计列没同步不代表文书不可用，
--   严格过滤会让整批标志退化成「否」，比宽口径更糟。
--   注意：指征四项（PTA/Child/ECOG/ASA）、计划与完成病灶数、肿瘤径线**不加**这个窗——
--   它们的来源文书（术前讨论、术前小结、影像报告、手术记录）在术前术后都会写，
--   加窗会把 PLAN_LESION_QTY 过滤成 0 从而让 ABLT_COMPL_FLAG 恒「否」，属于引入新回归。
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
END AS ABLT_BLEED_FLAG,
-- 消融大量出血标志
CASE
-- 【2026-11-16 修复】加否定排除：「无活动性出血」「术后复查未见气胸」等描述不再判为发生。
-- 否定式用 [^。；，,
    ]{0,
    10} 限定同句近邻（句号/分号/逗号均为截断），避免全文任一「无」字误杀真阳性
--（整形美容 NOT LIKE 无+皮瓣血管危象 踩过的坑）。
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
END AS ABLT_PNEU_FLAG,
-- 消融严重气胸标志
CASE
-- 【2026-11-16 修复】加否定排除：「无活动性出血」「术后复查未见气胸」等描述不再判为发生。
-- 否定式用 [^。；，,
    ]{0,
    10} 限定同句近邻（句号/分号/逗号均为截断），避免全文任一「无」字误杀真阳性
--（整形美容 NOT LIKE 无+皮瓣血管危象 踩过的坑）。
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
END AS ABLT_ORG_INJ_FLAG,
-- 消融邻近重要脏器损伤标志
CASE
-- 【2026-11-16 修复】加否定排除：「无活动性出血」「术后复查未见气胸」等描述不再判为发生。
-- 否定式用 [^。；，,
    ]{0,
    10} 限定同句近邻（句号/分号/逗号均为截断），避免全文任一「无」字误杀真阳性
--（整形美容 NOT LIKE 无+皮瓣血管危象 踩过的坑）。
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
END AS ABLT_SEV_INF_FLAG,
-- 消融严重感染标志
CASE
-- 【2026-11-18 修复 S2-6】局部控制同样只看术后文书：
--   术前讨论里的「拟行完全消融」、入院记录里的「外院消融后仍见强化灶」都会误判本次疗效。
--   时间窗与并发症四项、FOLLOWUP 03_locctrl（S1-5）完全同口径。
WHEN MAX(
CASE 
WHEN (m.PROCEDURE_AT IS NULL 
OR ec.created_at IS NULL 
OR ec.created_at >= m.PROCEDURE_AT)
AND ec.inp_emr_content_plain_text ~* '(完全消融|完全坏死|无强化|未见[^。；\x3b]{0,
    6}强化|无活性|未见[^。；\x3b]{0,
    6}活性|局部控制良好)' 
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE 
WHEN (m.PROCEDURE_AT IS NULL 
OR ec.created_at IS NULL 
OR ec.created_at >= m.PROCEDURE_AT)
AND ec.inp_emr_content_plain_text ~* '(不完全消融|未完全消融|部分消融|消融不全|有强化|强化明显|强化灶|活性灶|肿瘤复发|局部复发|复发灶)' 
THEN 1 
ELSE 0 
END) = 0 
THEN '98175'
ELSE '98176'
END AS ABLT_LOC_CTRL_FLAG,
-- 局部病灶有效控制标志
CASE
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~ '(小于|<)\s*2\s*cm|2cm以下' 
THEN 1 
ELSE 0 
END) = 1
-- 【2026-11-18 修复 S2-8】数值分支改用已换算成厘米的 tum_size_cm（mm 已 ÷10、0.1~30 护栏），
-- 原分支直接拿「剥非数字」的结果当厘米，15mm 会被当成 15cm 判「否」。
OR MAX(
CASE 
WHEN ec.tum_size_cm < 2 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS TUM_LT_2CM_FLAG,
-- 肿瘤小于2厘米标志
MAX(ec.created_at) AS EMR_AT
-- EMR_AT
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_main m
-- 【2026-11-17 修复 S1-1】病历数值取数改为「先剥日期 → 取『数字+量词』→ 值域护栏」三步。
-- 原写法 SUBSTRING(txt 
FROM '((计划|拟)[^0-9]{0,
    20}[0-9]{1,
    3}…)') 有两处硬伤：
--   ① 手术记录普遍写「拟于2026-11-16 行超声引导下消融」。[^0-9]{0,
    20} 会跨过日期前缀，
--      把年份前三位 202 当成计划病灶数 ⇒ COMPL(个位数) >= PLAN(202) 永不成立 ⇒
--      ABLT_COMPL_FLAG 恒「否」，由它派生的完成率整张报表失真。
--   ② 不要求「个/枚/处/灶」量词，「拟3日后复查」这类句子同样会被抽成病灶数。
-- 现在：
--   dt      = 抹掉日期/时间片段后的文本（2026-11-16 / 2026年11月16日 / 11月16日 / 14:30），
--             仅用于数值抽取，其余文本类判定仍用原文 inp_emr_content_plain_text，避免口径漂移；
--   plan_raw= 「计划|拟」+ 不含数字的 ≤12 字空白 + 1~2 位数字 + 量词，遇「。；」即止；
--   compl_raw = 同上，关键词换「完成|完全」；
--   护栏    = 计划 1~20、完成 0~20，越界（如 202、0）置 NULL 不参与判定。
-- 代价（口径已知缺口）：中文数字（「拟消融三枚」）与无「数字+量词」结构的写法取不到值，
--   落 NULL ⇒ PLAN 计 0 ⇒ ABLT_COMPL_FLAG=否。修复前该标志同样恒否，故不构成新回归。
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
-- 【2026-11-18 修复 S2-8】径线统一换算成厘米并加值域护栏，TUM_MAX_DIA_CM 与 TUM_LT_2CM_FLAG 共用本列。
--   原写法把「最大径|直径|大小」后面 20 字内的数字全部剥出来当厘米值，三处硬伤：
--     ① 「最大径 15mm」当 15cm ⇒ 2cm 阈值判不出来（实际 1.5cm 应判「是」）；
--     ② 裸「大小」会命中「大小便 3 次/日」⇒ 抽出 3cm 造成误判；
--     ③ 无值域护栏，「直径不详，2026-11-16 复查」可能把年份残片抽成 2026。
--   现在：size_frag 取「关键词 + 不含数字的 ≤12 字 + 1~3 位数值（可带小数）+ 可选单位」的整段，
--   再按单位换算（mm/毫米 ÷10，cm/厘米/无单位按厘米），最后 0.1~30 厘米护栏。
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
-- 径线片段：外层括号只为取整段匹配（组 1 = 全匹配）。关键词里的裸「大小」放在最后，
-- 且噪声词「大小便/二便/大小失禁」已在 dt 阶段抹掉，故不会再命中「大小便」。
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
-- dt = 原文先抹日期/时间片段（避免「拟于2026-11-16」的年份被当数值），
--      再抹下消化道描述噪声词（避免「大小便」被当径线关键词）。
-- 【2026-11-18 修复 S2-8】噪声词抹除在此层完成，下游 plan/compl/size 共用同一份 dt。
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
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_trt_rpt_02_emr;
CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_02_emr ON tmp.tmp_tum_ablat_qctag_trt_rpt_02_emr
(
PROCEDURE_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 03 诊断要素: 甲状腺良性/恶性肿瘤标志（主诊断 98451 + ICD-10 编码）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_03_dx;
CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_03_dx
(
PROCEDURE_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
THY_BENI_TUM_FLAG varchar(8),
THY_MALI_TUM_FLAG varchar(8)
);
INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_03_dx
(
PROCEDURE_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
THY_BENI_TUM_FLAG,
THY_MALI_TUM_FLAG
)
SELECT
m.PROCEDURE_ID AS PROCEDURE_ID,
-- 治疗/手术记录ID
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 院区归属机构ID
m.SYS_SOID AS SYS_SOID,
-- 系统标识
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
-- 甲状腺良性肿瘤标志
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
-- 甲状腺恶性肿瘤标志
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_main m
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
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_trt_rpt_03_dx;
CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_03_dx ON tmp.tmp_tum_ablat_qctag_trt_rpt_03_dx
(
PROCEDURE_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 04 麻醉要素: ASA 分级（麻醉记录 asalevel，Ⅲ 级及以下为达标）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_04_anaes;
CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_04_anaes
(
PROCEDURE_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
ASA_GRADE varchar(16),
ASA_OK varchar(8)
);
INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_04_anaes
(
PROCEDURE_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
ASA_GRADE,
ASA_OK
)
SELECT
m.PROCEDURE_ID AS PROCEDURE_ID,
-- 治疗/手术记录ID
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 院区归属机构ID
m.SYS_SOID AS SYS_SOID,
-- 系统标识
MAX(NULLIF(TRIM(anae.asalevel),
     '')) AS ASA_GRADE,
-- 麻醉ASA分级
CASE
WHEN MAX(
CASE 
WHEN TRIM(anae.asalevel) IN ('1',
     '2',
     '3',
     'Ⅰ',
     'Ⅱ',
     'Ⅲ',
     'I',
     'II',
     'III')
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS ASA_OK
-- ASA_OK
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_main m
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec anae
ON m.SOURCE_PROCEDURE_ID = anae.regoptid
AND anae.lake_del_flag = 0
GROUP BY
m.PROCEDURE_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_trt_rpt_04_anaes;
CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_04_anaes ON tmp.tmp_tum_ablat_qctag_trt_rpt_04_anaes
(
PROCEDURE_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 99 结果集: 合并基础信息、病历要素、诊断与麻醉要素
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_99_final;
CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_99_final
(
PROCEDURE_ID varchar(64),
PROCEDURE_AT timestamp,
TREAT_MODE_ID varchar(64),
TREAT_MODE_NO varchar(128),
TREAT_MODE_NAME varchar(256),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
RECORD_AT timestamp,
TRT_DEPT_ID varchar(64),
TRT_DEPT_NO varchar(32),
TRT_DEPT_NAME varchar(64),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128),
ABLAT_TREAT_FLAG varchar(8),
FIRST_ABLT_PROC_FLAG varchar(8),
LAST_ABLT_PROC_FLAG varchar(8),
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
HOSPITAL_STAY_DAYS numeric(9,
     2),
ABLT_PROC_CNT numeric(19,
     0),
ABLT_ENC_ANCHOR_FLAG varchar(8),
ABLT_METHOD_CODE varchar(64),
ABLT_METHOD_NO varchar(64),
ABLT_METHOD_NAME varchar(128),
ABLT_SITE_CODE varchar(64),
ABLT_SITE_NO varchar(64),
ABLT_SITE_NAME varchar(128),
PLAN_LESION_QTY numeric(19,
     0),
COMPL_LES_QTY numeric(19,
     0),
TUM_MAX_DIA_CM numeric(9,
     2),
PTA_VALUE numeric(19,
     0),
ORG_DYSF_FLAG varchar(8),
CHILD_PUGH_GRADE varchar(16),
ECOG_SCORE numeric(19,
     0),
ASA_GRADE varchar(16),
THY_BENI_TUM_FLAG varchar(8),
THY_MALI_TUM_FLAG varchar(8),
ABLT_IND_OK_FLAG varchar(8),
ABLT_COMPL_FLAG varchar(8),
ABLT_BLEED_FLAG varchar(8),
ABLT_PNEU_FLAG varchar(8),
ABLT_ORG_INJ_FLAG varchar(8),
ABLT_SEV_INF_FLAG varchar(8),
TUM_LT_2CM_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
SYS_DATA_SOURCE varchar(32),
IS_SYNC varchar(8),
LOCAL_CREATED_AT timestamp,
LOCAL_MODIFIED_AT timestamp,
SOURCE_TABLE_CREATED_AT varchar(64),
LOCAL_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_99_final
(
PROCEDURE_ID,
PROCEDURE_AT,
TREAT_MODE_ID,
TREAT_MODE_NO,
TREAT_MODE_NAME,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
RECORD_AT,
TRT_DEPT_ID,
TRT_DEPT_NO,
TRT_DEPT_NAME,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
ABLAT_TREAT_FLAG,
FIRST_ABLT_PROC_FLAG,
LAST_ABLT_PROC_FLAG,
ADMIT_AT,
DISCHARGE_AT,
HOSPITAL_STAY_DAYS,
ABLT_PROC_CNT,
ABLT_ENC_ANCHOR_FLAG,
ABLT_METHOD_CODE,
ABLT_METHOD_NO,
ABLT_METHOD_NAME,
ABLT_SITE_CODE,
ABLT_SITE_NO,
ABLT_SITE_NAME,
PLAN_LESION_QTY,
COMPL_LES_QTY,
TUM_MAX_DIA_CM,
PTA_VALUE,
ORG_DYSF_FLAG,
CHILD_PUGH_GRADE,
ECOG_SCORE,
ASA_GRADE,
THY_BENI_TUM_FLAG,
THY_MALI_TUM_FLAG,
ABLT_IND_OK_FLAG,
ABLT_COMPL_FLAG,
ABLT_BLEED_FLAG,
ABLT_PNEU_FLAG,
ABLT_ORG_INJ_FLAG,
ABLT_SEV_INF_FLAG,
TUM_LT_2CM_FLAG,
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
SELECT
B.PROCEDURE_ID AS PROCEDURE_ID,
-- 治疗/手术记录ID
B.PROCEDURE_AT AS PROCEDURE_AT,
-- 治疗/手术时间
B.TREAT_MODE_ID AS TREAT_MODE_ID,
-- 治疗方式ID
B.TREAT_MODE_NO AS TREAT_MODE_NO,
-- 治疗方式编号
B.TREAT_MODE_NAME AS TREAT_MODE_NAME,
-- 治疗方式名称
B.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
B.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
-- 就诊类型代码
B.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
-- 就诊类型编号
B.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
B.PERSON_ID AS PERSON_ID,
-- 患者ID
B.FULL_NAME AS FULL_NAME,
-- 患者姓名
B.BIRTH_DATE AS BIRTH_DATE,
-- 出生日期
B.GENDER_CODE AS GENDER_CODE,
-- 性别代码
B.GENDER_NO AS GENDER_NO,
-- 性别编号
B.GENDER_NAME AS GENDER_NAME,
-- 性别名称
B.RECORD_AT AS RECORD_AT,
-- 记录时间
B.TRT_DEPT_ID AS TRT_DEPT_ID,
-- 治疗科室ID
B.TRT_DEPT_NO AS TRT_DEPT_NO,
-- 治疗科室编号
B.TRT_DEPT_NAME AS TRT_DEPT_NAME,
-- 治疗科室名称
B.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
-- 主诊医生ID
B.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
-- 主诊医生编号
B.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
-- 主诊医生姓名
B.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
-- 主要诊断编号
B.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
-- 主要诊断名称
'98175' AS ABLAT_TREAT_FLAG,
-- 肿瘤消融治疗标志
CASE
WHEN B.PROCEDURE_ID = B.FIRST_PROCEDURE_ID 
THEN '98175'
ELSE '98176'
END AS FIRST_ABLT_PROC_FLAG,
-- 首次消融例次标志
CASE
WHEN B.PROCEDURE_ID = B.LAST_PROCEDURE_ID 
THEN '98175'
ELSE '98176'
END AS LAST_ABLT_PROC_FLAG,
-- 末次消融例次标志
B.ADMIT_AT AS ADMIT_AT,
-- 入院时间
B.DISCHARGE_AT AS DISCHARGE_AT,
-- 出院时间
B.HOSPITAL_STAY_DAYS AS HOSPITAL_STAY_DAYS,
-- 住院天数
B.ABLT_PROC_CNT AS ABLT_PROC_CNT,
-- 本次就诊消融例次数
CASE
WHEN B.PROCEDURE_ID = B.FIRST_PROCEDURE_ID 
THEN '98175'
ELSE '98176'
END AS ABLT_ENC_ANCHOR_FLAG,
-- 就诊锚点例次标志
B.ABLT_METHOD_CODE AS ABLT_METHOD_CODE,
-- 消融方式代码
B.ABLT_METHOD_NO AS ABLT_METHOD_NO,
-- 消融方式编号
B.ABLT_METHOD_NAME AS ABLT_METHOD_NAME,
-- 消融方式名称
NULL::VARCHAR(64) AS ABLT_SITE_CODE,
-- 消融部位代码
NULL::VARCHAR(64) AS ABLT_SITE_NO,
-- 消融部位编号
NULL::VARCHAR(128) AS ABLT_SITE_NAME,
-- 消融部位名称
CAST(COALESCE(E.PLAN_LESION_QTY,
     0) AS NUMERIC(9,
     2)) AS PLAN_LESION_QTY,
-- 计划消融病灶数
CAST(COALESCE(E.COMPL_LES_QTY,
     0) AS NUMERIC(9,
     2)) AS COMPL_LES_QTY,
-- 实际完成消融病灶数
CAST(E.TUM_MAX_DIA_CM AS NUMERIC(9,
     2)) AS TUM_MAX_DIA_CM,
-- 肿瘤最大径厘米
CAST(E.PTA_VALUE AS NUMERIC(9,
     2)) AS PTA_VALUE,
-- 凝血酶原活动度测定值
CASE
-- 【2026-11-17 修复 S1-2】原写法是反向派生：
--   
CASE 
WHEN COALESCE(E.CHILD_OK,
    '98176')='98176' 
THEN '98175' 
ELSE '98176' 
END
-- CHILD_OK='98176' 同时装了「明确 C 级」和「病历压根没写 Child 分级」两种情况，
-- 再被 COALESCE 兜到 98176 后取反，等于「没测到」⇒「器官功能障碍=是」，
-- 所有不写 Child 分级的病例被系统性标成有障碍（E 为 
LEFT JOIN，无病历命中时整行 NULL，同样中招）。
-- 改为按 Child-Pugh 分级取值，且用 CHILD_GRADE 而非 CHILD_OK——
-- 只有 CHILD_GRADE 能精确识别「C 级」（CHILD_OK 把 C 级与没写混成一类）：
--   C 级（含评分 10~15）→ 有障碍 98175；
--   A/B 级           → 无障碍 98176；
--   未记录            → 98176（否）。
-- 【2026-11-17 口径确认】本表 FLAG 保持两态值域 98175/98176（R014），不设「未知」第三值；
--   缺数据判否，与并发症四项标志口径一致。注意这跟 S1-2 修的东西不是一回事：
--   S1-2 修的是**派生方向**（不再「不达标即判有障碍」），此处只是值域约束下的兜底取值；
--   C 级仍然只由 CHILD_GRADE='C' 触发，正常病例不会被标成有障碍。
-- 【2026-11-18 修复 S2-9】CHILD_GRADE 已按「结论句」口径重建（排除「C 级为禁忌」这类判据句），
--   CHILD_OK 列同时删除，指征四项的 Child 判据改为 CHILD_GRADE IN ('A',
    'B')。
--   至此 ORG_DYSF_FLAG 与 ABLT_IND_OK_FLAG 的 Child 判据同源，不会互相打架。
WHEN E.CHILD_GRADE = 'C' 
THEN '98175'
ELSE '98176'
END AS ORG_DYSF_FLAG,
-- 器官功能障碍标志
E.CHILD_GRADE AS CHILD_PUGH_GRADE,
-- Child分级
CAST(E.ECOG_SCORE AS NUMERIC(9,
     2)) AS ECOG_SCORE,
-- ECOG评分
A.ASA_GRADE AS ASA_GRADE,
-- 麻醉ASA分级
COALESCE(D.THY_BENI_TUM_FLAG,
     '98176') AS THY_BENI_TUM_FLAG,
-- 甲状腺良性肿瘤标志
COALESCE(D.THY_MALI_TUM_FLAG,
     '98176') AS THY_MALI_TUM_FLAG,
-- 甲状腺恶性肿瘤标志
CASE
WHEN COALESCE(E.PTA_OK,
     '98176') = '98175'
-- 【2026-11-18 修复 S2-9】原判据是 COALESCE(E.CHILD_OK,
    '98176')='98175'（CHILD_OK 列已删除）。
-- 现在与 ORG_DYSF_FLAG 同源：同一个 CHILD_GRADE，A/B 级算达标、C 级与未记录算不达标，
-- 两个输出不可能再出现「指征达标=是 且 器官障碍=是」的矛盾组合。
AND COALESCE(E.CHILD_GRADE,
     '') IN ('A',
     'B')
AND COALESCE(E.ECOG_OK,
     '98176') = '98175'
AND COALESCE(A.ASA_OK,
     '98176') = '98175' 
THEN '98175'
ELSE '98176'
END AS ABLT_IND_OK_FLAG,
-- 消融治疗指征正确标志
CASE
WHEN COALESCE(E.PLAN_LESION_QTY,
     0) > 0
AND COALESCE(E.COMPL_LES_QTY,
     0) >= COALESCE(E.PLAN_LESION_QTY,
     0) 
THEN '98175'
ELSE '98176'
END AS ABLT_COMPL_FLAG,
-- 消融治疗完成标志
COALESCE(E.ABLT_BLEED_FLAG,
     '98176') AS ABLT_BLEED_FLAG,
-- 消融大量出血标志
COALESCE(E.ABLT_PNEU_FLAG,
     '98176') AS ABLT_PNEU_FLAG,
-- 消融严重气胸标志
COALESCE(E.ABLT_ORG_INJ_FLAG,
     '98176') AS ABLT_ORG_INJ_FLAG,
-- 消融邻近重要脏器损伤标志
COALESCE(E.ABLT_SEV_INF_FLAG,
     '98176') AS ABLT_SEV_INF_FLAG,
-- 消融严重感染标志
COALESCE(E.TUM_LT_2CM_FLAG,
     '98176') AS TUM_LT_2CM_FLAG,
-- 肿瘤小于2厘米标志
B.CURRENT_STATUS AS CURRENT_STATUS,
-- 当前状态
B.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
-- 院区ID
B.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
-- 院区编号
B.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 院区归属机构ID
B.HOSPITAL_SOID AS HOSPITAL_SOID,
-- 医疗机构ID
B.SYS_SOID AS SYS_SOID,
-- 系统标识
0 AS IS_DEL,
-- 删除标志
COALESCE(B.PROCEDURE_AT,
     B.SURG_LAKE_MODIFIED_AT) AS CREATED_AT,
-- 创建时间
clock_timestamp() AS MODIFIED_AT,
-- 修改时间
'TH_BUSI_OPERATION_INFO' AS SYS_DATA_SOURCE,
-- 数据来源系统
'0' AS IS_SYNC,
-- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
-- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
-- 本地修改时间
CAST(B.SURG_LAKE_MODIFIED_AT AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
-- 源表创建时间
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
-- 本地表创建时间
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_01_base B
LEFT JOIN tmp.tmp_tum_ablat_qctag_trt_rpt_02_emr E
ON B.PROCEDURE_ID = E.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = E.HOSP_SCOPE_SOID
AND B.SYS_SOID = E.SYS_SOID
LEFT JOIN tmp.tmp_tum_ablat_qctag_trt_rpt_03_dx D
ON B.PROCEDURE_ID = D.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = D.HOSP_SCOPE_SOID
AND B.SYS_SOID = D.SYS_SOID
LEFT JOIN tmp.tmp_tum_ablat_qctag_trt_rpt_04_anaes A
ON B.PROCEDURE_ID = A.PROCEDURE_ID
AND B.HOSP_SCOPE_SOID = A.HOSP_SCOPE_SOID
AND B.SYS_SOID = A.SYS_SOID
;
DROP INDEX IF EXISTS tmp.idx_tmp_tum_ablat_qctag_trt_rpt_99_final;
CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_99_final ON tmp.tmp_tum_ablat_qctag_trt_rpt_99_final
(
PROCEDURE_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- 目标表写入: 按主键删除已存在的同键记录，再整批插入
DELETE 
FROM public.TUM_ABLAT_QCTAG_TRT_RPT t
USING tmp.tmp_tum_ablat_qctag_trt_rpt_99_final f
WHERE
t.PROCEDURE_ID = f.PROCEDURE_ID
AND     t.SYS_SOID = f.SYS_SOID
AND     t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.TUM_ABLAT_QCTAG_TRT_RPT
(
PROCEDURE_ID,
PROCEDURE_AT,
TREAT_MODE_ID,
TREAT_MODE_NO,
TREAT_MODE_NAME,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
RECORD_AT,
TRT_DEPT_ID,
TRT_DEPT_NO,
TRT_DEPT_NAME,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
ABLAT_TREAT_FLAG,
FIRST_ABLT_PROC_FLAG,
LAST_ABLT_PROC_FLAG,
ADMIT_AT,
DISCHARGE_AT,
HOSPITAL_STAY_DAYS,
ABLT_PROC_CNT,
ABLT_ENC_ANCHOR_FLAG,
ABLT_METHOD_CODE,
ABLT_METHOD_NO,
ABLT_METHOD_NAME,
ABLT_SITE_CODE,
ABLT_SITE_NO,
ABLT_SITE_NAME,
PLAN_LESION_QTY,
COMPL_LES_QTY,
TUM_MAX_DIA_CM,
PTA_VALUE,
ORG_DYSF_FLAG,
CHILD_PUGH_GRADE,
ECOG_SCORE,
ASA_GRADE,
THY_BENI_TUM_FLAG,
THY_MALI_TUM_FLAG,
ABLT_IND_OK_FLAG,
ABLT_COMPL_FLAG,
ABLT_BLEED_FLAG,
ABLT_PNEU_FLAG,
ABLT_ORG_INJ_FLAG,
ABLT_SEV_INF_FLAG,
TUM_LT_2CM_FLAG,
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
SELECT
f.PROCEDURE_ID,
f.PROCEDURE_AT,
f.TREAT_MODE_ID,
f.TREAT_MODE_NO,
f.TREAT_MODE_NAME,
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.PERSON_ID,
f.FULL_NAME,
f.BIRTH_DATE,
f.GENDER_CODE,
f.GENDER_NO,
f.GENDER_NAME,
f.RECORD_AT,
f.TRT_DEPT_ID,
f.TRT_DEPT_NO,
f.TRT_DEPT_NAME,
f.ATTENDING_DOCTOR_ID,
f.ATTENDING_DOCTOR_NO,
f.ATTENDING_DOCTOR_NAME,
f.PRIMARY_DIAG_NO,
f.PRIMARY_DIAG_NAME,
f.ABLAT_TREAT_FLAG,
f.FIRST_ABLT_PROC_FLAG,
f.LAST_ABLT_PROC_FLAG,
f.ADMIT_AT,
f.DISCHARGE_AT,
f.HOSPITAL_STAY_DAYS,
f.ABLT_PROC_CNT,
f.ABLT_ENC_ANCHOR_FLAG,
f.ABLT_METHOD_CODE,
f.ABLT_METHOD_NO,
f.ABLT_METHOD_NAME,
f.ABLT_SITE_CODE,
f.ABLT_SITE_NO,
f.ABLT_SITE_NAME,
f.PLAN_LESION_QTY,
f.COMPL_LES_QTY,
f.TUM_MAX_DIA_CM,
f.PTA_VALUE,
f.ORG_DYSF_FLAG,
f.CHILD_PUGH_GRADE,
f.ECOG_SCORE,
f.ASA_GRADE,
f.THY_BENI_TUM_FLAG,
f.THY_MALI_TUM_FLAG,
f.ABLT_IND_OK_FLAG,
f.ABLT_COMPL_FLAG,
f.ABLT_BLEED_FLAG,
f.ABLT_PNEU_FLAG,
f.ABLT_ORG_INJ_FLAG,
f.ABLT_SEV_INF_FLAG,
f.TUM_LT_2CM_FLAG,
f.CURRENT_STATUS,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT,
f.SYS_DATA_SOURCE,
f.IS_SYNC,
f.LOCAL_CREATED_AT,
f.LOCAL_MODIFIED_AT,
f.SOURCE_TABLE_CREATED_AT,
f.LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_99_final f
;
```

