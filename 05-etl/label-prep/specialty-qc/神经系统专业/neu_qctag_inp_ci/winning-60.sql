-- ============================================================
-- NEU_QCTAG_INP_CI 神经系统疾病 HDW 抽取脚本
-- 目标表: public.NEU_QCTAG_INP_CI
-- 源库: HDW source schema（ods_win60，按 references/ods-schema-routing.json 路由）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_神经系统疾病ODS_SQL补全.xlsx 神经系统疾病页 ODS_SQL 列（HDW标签表=NEU_QCTAG_INP_CI，第66-158行）
-- 目标契约: HOSPITAL_HDW_GA2604 public.neu_qctag_inp_ci，现场 106 字段，主键 encounter_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 生成约束（通用 ETL 抽取模板规则）:
-- 1. 源表严格沿用 ODS_SQL 列指定的表，病案首页族表一律使用 ods_win60.mahp_dmts_*，不替换为 inpatient_encounter 主链。
-- 2. 主临时表按参与表分段 UNION，每段 ODS 源表不超过 3 张，每段只捕获本段关联表的 lake_modified_at 增量。
-- 3. 所有下游业务临时表先从主临时表驱动回源取数，再在业务结果临时表按目标粒度组装，未使用派生表子查询。
-- 4. 所有 tmp 临时表先 CREATE TABLE 明确字段类型再 INSERT INTO，未使用 CTAS。
-- 5. 最终 DELETE 用主临时表按目标主键删除，最终 INSERT 从 _99_final 业务结果临时表读取。
-- ============================================================
-- 行粒度: 一行一次病案首页已提交（mahp_status = 958566）的有效住院出院就诊。
-- 主键: encounter_id + sys_soid + hosp_scope_soid。
-- 源表（逐条对应 ODS_SQL 列）:
--   病案首页主表        ods_win60.mahp_dmts_main m             （主实体、入院/出院时间、离院方式、院区、主治医师）
--   病案首页诊断表      ods_win60.mahp_dmts_icd_diagnosis d    （主要诊断 I63、其他诊断 I48/I10-I15/E10-E14、主要诊断字段）
--   病案患者表          ods_win60.mahp_dmts_patient pt         （性别、出生日期）
--   住院就诊表          ods_win60.inpatient_encounter ie       （仅补齐目标 ENCOUNTER_TYPE_*，不参与任何标签口径）
--   病历表单            ods_win60.inpatient_emr_set es         （入院记录/首次病程标题、吞咽与康复评估标题）
--   病历数据元          ods_win60.inp_emr_section_data_element de （NIHSS 评分、下肢肌力分级）
--   住院医嘱项目        ods_win60.inp_cli_order_item oi        （溶栓、抗血小板、他汀、抗凝、降压、降糖、DVT 预防、血管评价医嘱）
--   住院医嘱            ods_win60.inp_cli_order co             （医嘱状态、医嘱场景、开始时间、首次执行时间、申请单号）
--   护理记录            ods_win60.chart_main cm + ods_win60.nis_chart_base_template tpl （吞咽/康复护理评估模板）
--   检查报告            ods_win60.medtech_report mr            （颈部/颅内血管评价报告、头颅 CT 报告）
--   住院参加人员        ods_win60.inpatient_participant par    （住院主治医师，participant_type_code = 1000096）
--   员工字典            ods_win60.employee_info emp            （主治医师工号与姓名）
--   机构/院区字典       public.basedata_organization hos/org   （HOSPITAL_SOID / HOSP_SCOPE_SOID）
--   性别/就诊类型字典   public.value_set                        （GENDER_NO/GENDER_NAME、ENCOUNTER_TYPE_NO/ENCOUNTER_TYPE_NAME）
-- ============================================================
-- 标签口径（逐条对应 ODS_SQL 列）:
--   CI_FLAG              脑梗死：病案首页主要诊断（diagnosis_type_code = 957005）diagnosis_no LIKE 'I63%'
--   CI_NIHSS_FLAG        入院时 NIHSS 评估完成：入院记录/首次病程表单内 NIHSS 数据元存在有效数值
--   CI_NDIS_FLAG         非致残性脑梗死：NIHSS 数据元数值 0-3
--   CI_IVT_FLAG          静脉溶栓：有效住院医嘱项目内容命中替奈普酶/阿替普酶/瑞替普酶/rhPro-UK
--   CI_APT48_FLAG        入院 48 小时内抗血小板：抗血小板医嘱最早开始时间 <= 病案入院时间 + 48 小时
--   CI_NWLK_FLAG         不能自行行走：入院记录内下肢肌力数据元为 0-3 级
--   CI_NWLK_DVT48_FLAG   不能自行行走且住院期间 DVT 预防：命中低分子肝素类或气压治疗/抗血栓袜/弹力袜医嘱
--   CI_STATIN_FLAG       住院期间他汀类药物治疗：医嘱项目内容命中他汀类药品包
--   CI_AF_FLAG           合并房颤：其他诊断（957006）diagnosis_no LIKE 'I48%'
--   CI_AF_ACG_FLAG       住院期间抗凝：合并房颤且医嘱命中华法林/达比加群酯/利伐沙班/阿哌沙班/依度沙班
--   CI_VASC7_FLAG        住院 7 天内血管评价：颈部评价组与颅内评价组各有已发布/已阅报告，且报告发布时间 <= 入院时间 + 7 天
--   CI_SWLW_FLAG         吞咽功能筛查完成：病历表单标题或护理文书模板名称命中洼田/饮水试验/吞咽等关键词
--   CI_REHAB_FLAG        康复评估完成：病历表单标题或护理文书模板名称命中 mRS/Rankin/康复评定/ADL 等关键词
--   CI_DISAT_FLAG        出院时抗栓治疗：出院带药（cli_order_scenario_code = 399201295）含抗血小板或抗凝药物
--   CI_DISSTAT_FLAG      出院时他汀类治疗：出院带药含他汀类
--   CI_HTN_FLAG          合并高血压：其他诊断（957006）diagnosis_no 命中 I10/I11/I12/I13/I15
--   CI_HTN_AHTN_FLAG     出院时降压治疗：合并高血压且出院带药含降压药物
--   CI_DM_FLAG           合并糖尿病：其他诊断（957006）diagnosis_no 命中 E10-E14
--   CI_DM_ADM_FLAG       出院时降糖治疗：合并糖尿病且出院带药含降糖药物
--   CI_AF_DISACG_FLAG    出院时抗凝治疗：合并房颤且出院带药含抗凝药物
--   DEATH_FLAG           在院死亡：病案首页离院方式 discharge_type_code = 136924
-- ============================================================
-- 统计期说明: ODS_SQL 原文使用出院时间固定区间（2026-01-01 至 2027-01-01，部分行为 2026-10-01 起）。
-- 本抽取为增量取数，不在抽取阶段裁剪统计期，出院时间已落入 discharge_at，由 BI 按分析期汇总。
-- ============================================================
-- ============================================================
-- 时间锚点口径（本轮补齐，全部为现场已部署的 ODS 结构化字段）：
--   onset_at        发病时间    ods_win60.inp_patient_enc_diagnosis.onset_date（I63 诊断记录的最早发病时间）
--   arrival_at      到院时间    ods_win60.inpatient_encounter.inpat_registered_at，缺失依次回退 admitted_at、病案首页 admitted_at
--   ct_report_at    头颅 CT     ods_win60.medtech_report.release_at（已发布或已阅头颅 CT 报告最早发布时间）
--   lab_report_at   检验报告    ods_win60.medtech_report.release_at（带 LIS 结果明细的检验报告最早发布时间）
--   punct_at        动脉穿刺    ods_win60.inp_surgical_plan.surgery_start_at（血管内治疗手术记录，作为穿刺时点）
--   reperf_at       再灌注      ods_win60.inp_surgical_plan.surgery_end_at（血管内治疗手术记录，作为再灌注完成时点）
--   mRS 90 天随访、90 天死亡   ods_sf.p_visit_record.remark（经 inpatient_encounter.biz_role_id 关联随访记录，出院后 180 天内）
-- 判定总则：发病时间缺失时，凡依赖发病时间窗口的 flag 一律输出否值 98176，不默认进入分子。
-- ============================================================
-- 本轮补齐口径的 flag（原为字符 0 占位，现按下述口径判定）：
--   ACI_FLAG             急性脑梗死：脑梗死主诊断且到院时间落在发病 24 小时内
--   ACI_EFFI_FLAG        急性脑梗死有效救治：急性脑梗死且完成静脉溶栓，或完成血管内治疗并造影提示再通
--   CI_24HED_CT30M_FLAG  发病 24 小时内到院且头颅 CT 报告发布时间不晚于到院后 30 分钟
--   CI_24HED_HCCT_FLAG   发病 24 小时内到院且住院期间存在已发布头颅 CT 报告
--   CI_24HED_LAB45M_FLAG 发病 24 小时内到院且检验报告发布时间不晚于到院后 45 分钟
--   CI_24HED_HLAB_FLAG   发病 24 小时内到院且住院期间存在已发布检验报告
--   CI_45H_FLAG          到院时间落在发病 4.5 小时内
--   CI_45H_IVT_FLAG      发病 4.5 小时内到院且住院期间完成静脉溶栓
--   CI_6H_FLAG           到院时间落在发病 6 小时内
--   CI_6H_REPERF_FLAG    发病 6 小时内到院且完成再灌注治疗（静脉溶栓或血管内治疗）
--   ACI_6H_FLAG          急性脑梗死且到院时间落在发病 6 小时内
--   ACI_6H_REPERF_FLAG   急性脑梗死发病 6 小时内到院且完成再灌注治疗
--   CI_IVT_DNT60_FLAG    静脉溶栓且首次给药执行时间不晚于到院后 60 分钟
--   CI_6H_ALVO_FLAG      发病 6 小时内到院且影像报告结论提示前循环大血管闭塞
--   CI_6H_ALVO_EVT_FLAG  上述人群且完成血管内治疗
--   CI_NDIS_DAPT_FLAG    非致残性脑梗死且阿司匹林与氯吡格雷或替格瑞洛两类抗血小板起始时间均在发病 24 小时内
--   CI_24HADM_FLAG       到院时间落在发病 24 小时内
--   CI_24HEVT_FLAG       发病 24 小时内到院且完成血管内治疗
--   CI_24HEVT_PIMG_FLAG  上述人群且术前完成头颅 CT 或颅内血管影像评估
--   CI_24HEVT_DPT90_FLAG 完成血管内治疗且手术记录开始时间不晚于到院后 90 分钟
--   CI_24HEVT_PRT60_FLAG 完成血管内治疗且手术结束时间不晚于开始时间后 60 分钟
--   CI_24HEVT_RECAN_FLAG 完成血管内治疗且脑血管造影报告结论提示 mTICI 2b 至 3 级或再通
--   CI_24HEVT_NEOEM_FLAG 完成血管内治疗且造影或病程文本提示新发部位栓塞
--   CI_24HEVT_SICH_FLAG  完成血管内治疗且术后影像结论提示颅内出血或出血转化
--   CI_24HEVT_DTH_FLAG   完成血管内治疗且离院方式为死亡
--   CI_24HEVT_MRS90_FLAG 完成血管内治疗且出院后随访存在 mRS 评分
--   CI_24HEVT_MRS02_FLAG 完成血管内治疗且随访 mRS 评分不高于 2 分
--   CI_24HEVT_DTH90_FLAG 完成血管内治疗且在院死亡或随访提示死亡
-- 口径限制：到院时间取住院登记时间或入院时间，未区分急诊分诊节点；
-- 血管内治疗的动脉穿刺与再灌注时间取介入手术记录的开始与结束时间，现场无独立穿刺与再灌注节点字段。
-- ============================================================
-- UNMAPPED_FIELDS：下列目标列本轮不写入（目标列允许为空），缺口与原因见同目录覆盖说明：
--   ONSET_AT、ARRIVAL_AT、LAB_REPORT_AT、ARTERY_PUNCT_AT、REPERFUSION_AT
--     已在脚本内作为 flag 判定锚点取数（见时间锚点口径），但目标列本轮不落，需业务确认是否补写
--   EM_VISIT_AT
--     需急诊分诊或急诊就诊节点，现场未纳入取数
--   REPERF_TYPE_NAME
--     需再灌注方式结构化字段，现场无对应来源
--   MTICI_GRADE
--     需手麻系统介入手术记录脑血管造影 mTICI 分级，ODS_SQL 未指定该来源
--   SURG_START_AT、SURG_END_AT、SURG_OPRT_CODE、SURG_OPRT_NO、SURG_OPRT_NAME、SURG_TYPE_CODE、SURG_TYPE_NO、SURG_TYPE_NAME
--     ODS_SQL 明确血管内治疗取住院有效执行医嘱而非病案手术表，手术字段本轮不落
--   MRS_90D_SCORE
--     已从随访记录文本解析 mRS 分值用于 flag 判定，目标列本轮不落，需业务确认是否补写
-- ============================================================
-- SOURCE_GAP / PENDING_CONFIRMATION：
-- 1. 抗凝药物 ODS_SQL 原文写“阿账沙班”，按药品通用名“阿哌沙班”落地；抗血小板 ODS_SQL 原文写“双嘧哒莫”，按“双嘧达莫”落地，
--    两处均为上游笔误，按正确药名生成以免漏检，需业务确认。
-- 2. CI_NWLK_FLAG 现场肌力数据元取值域为罗马数字分级（如“Ⅴ级”），ODS_SQL 原正则仅匹配 ASCII 0-3，
--    本脚本改为数值 0-3 或罗马数字 Ⅰ/Ⅱ/Ⅲ 的等价分级匹配，避免全部漏检。
-- 3. CI_NWLK_DVT48_FLAG 的 DVT 预防医嘱，ODS_SQL 未限定 48 小时窗口，本脚本沿用不限定窗口，按指标名称口径收紧需业务确认。
-- 4. 病案首页族表无就诊类型字段，ENCOUNTER_TYPE_* 按专业规则以 encounter_id 回连 ods_win60.inpatient_encounter 补齐，仅作描述字段。
-- 5. 住院主治医师按模板附录规则取 inpatient_participant（1000096）+ employee_info，未直接取病案首页 attending_doct 字段。
-- 6. 发病时间、检验报告时间、介入手术节点与 90 天随访为 ODS_SQL 未指定来源的补充取数，按现场已部署结构落地：
--    发病时间取 ods_win60.inp_patient_enc_diagnosis.onset_date，检验报告取 ods_win60.medtech_report 并限定存在 LIS 结果明细，
--    介入手术节点取 ods_win60.inp_surgical_plan 的 surgery_start_at 与 surgery_end_at，90 天随访取 ods_sf.p_visit_record.remark 文本，
--    上述来源需业务确认后固化。
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_main;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_main
(
    source_mahp_dmts_id numeric,
    source_encounter_id numeric,
    source_hospital_soid numeric,
    encounter_id varchar(64),
    hospital_soid varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_main
(
    source_mahp_dmts_id,
    source_encounter_id,
    source_hospital_soid,
    encounter_id,
    hospital_soid,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
    ON m.mahp_dmts_id = d.mahp_dmts_id
    AND m.hospital_soid = d.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.encounter_id = es.encounter_id
    AND m.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_emr_section_data_element de
    ON es.inp_emr_set_id = de.inp_emr_set_id
    AND es.hospital_soid = de.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    (
        es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )

UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.encounter_id = oi.encounter_id
    AND m.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    (
        oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )

UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.chart_main cm
    ON m.encounter_id = cm.encounter_id
    AND m.hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
    ON cm.chart_template_id = tpl.chart_template_id
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    (
        cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR tpl.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )

UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.medtech_report mr
    ON m.encounter_id = mr.encounter_id
    AND m.hospital_soid = mr.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    mr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_patient pt
    ON m.mahp_dmts_id = pt.mahp_dmts_id
    AND m.hospital_soid = pt.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    pt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.encounter_id = ie.encounter_id
    AND m.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_participant par
    ON m.encounter_id = par.encounter_id
    AND m.hospital_soid = par.hospital_soid
INNER JOIN ods_win60.employee_info emp
    ON par.employee_id = emp.employee_id
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    (
        par.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )

UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.encounter_id = ie.encounter_id
    AND m.hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_record vr
    ON ie.biz_role_id = vr.biz_patid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis ipd
    ON m.encounter_id = ipd.encounter_id
    AND m.hospital_soid = ipd.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ipd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_surgical_plan ip
    ON m.encounter_id = ip.encounter_id
    AND m.hospital_soid = ip.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_main_key
ON tmp.tmp_neu_qctag_inp_ci_main
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_01_base;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_01_base
(
    source_mahp_dmts_id numeric,
    source_encounter_id numeric,
    source_hospital_soid numeric,
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    person_id varchar(64),
    full_name varchar(128),
    birth_date date,
    gender_code varchar(64),
    gender_no varchar(64),
    gender_name varchar(128),
    record_at timestamp,
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    admit_at timestamp,
    arrival_at timestamp,
    discharge_at timestamp,
    discharge_type_code varchar(64),
    hospital_area_id varchar(64),
    hospital_area_no varchar(64),
    hospital_soid varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    lake_modified_at timestamp,
    created_at timestamp,
    modified_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_01_base
(
    source_mahp_dmts_id,
    source_encounter_id,
    source_hospital_soid,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    person_id,
    full_name,
    birth_date,
    gender_code,
    gender_no,
    gender_name,
    record_at,
    dept_id,
    dept_no,
    dept_name,
    admit_at,
    arrival_at,
    discharge_at,
    discharge_type_code,
    hospital_area_id,
    hospital_area_no,
    hospital_soid,
    hosp_scope_soid,
    sys_soid,
    lake_modified_at,
    created_at,
    modified_at
)
SELECT
    m.source_mahp_dmts_id,
    m.source_encounter_id,
    m.source_hospital_soid,
    m.encounter_id,
    CAST(ie.encounter_type_code AS VARCHAR(64)) AS encounter_type_code,
    enc_type_vs.value_no AS encounter_type_no,
    enc_type_vs.value_desc AS encounter_type_name,
    CAST(mm.person_id AS VARCHAR(64)) AS person_id,
    mm.full_name AS full_name,
    CAST(pt.birth_date AS DATE) AS birth_date,
    CAST(pt.gender_code AS VARCHAR(64)) AS gender_code,
    gender_vs.value_no AS gender_no,
    gender_vs.value_desc AS gender_name,
    mm.discharged_at AS record_at,
    CAST(mm.discharged_dept_id AS VARCHAR(64)) AS dept_id,
    mm.discharged_dept_no AS dept_no,
    mm.discharged_dept_name AS dept_name,
    mm.admitted_at AS admit_at,
    COALESCE(ie.inpat_registered_at, ie.admitted_at, mm.admitted_at) AS arrival_at,
    mm.discharged_at AS discharge_at,
    CAST(mm.discharge_type_code AS VARCHAR(64)) AS discharge_type_code,
    CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_id,
    CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_no,
    m.hospital_soid AS hospital_soid,
    m.hosp_scope_soid AS hosp_scope_soid,
    m.sys_soid AS sys_soid,
    mm.lake_modified_at AS lake_modified_at,
    COALESCE(mm.created_at, mm.lake_modified_at) AS created_at,
    COALESCE(mm.modified_at, mm.lake_modified_at) AS modified_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.mahp_dmts_main mm
    ON m.source_mahp_dmts_id = mm.mahp_dmts_id
    AND m.source_hospital_soid = mm.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_patient pt
    ON mm.mahp_dmts_id = pt.mahp_dmts_id
    AND mm.hospital_soid = pt.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
    ON mm.encounter_id = ie.encounter_id
    AND mm.hospital_soid = ie.hospital_soid
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(pt.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
    COALESCE(mm.is_del, 0) = 0
    AND mm.mahp_status = 958566
    AND mm.discharged_at IS NOT NULL
    AND COALESCE(pt.is_del, 0) = 0
    AND COALESCE(ie.is_del, 0) = 0
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_01_base_key
ON tmp.tmp_neu_qctag_inp_ci_01_base
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_02_diag;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_02_diag
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    diag_ci integer,
    diag_af integer,
    diag_htn integer,
    diag_dm integer,
    primary_diag_no varchar(64),
    primary_diag_name varchar(128)
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_02_diag
(
    source_mahp_dmts_id,
    source_hospital_soid,
    diag_ci,
    diag_af,
    diag_htn,
    diag_dm,
    primary_diag_no,
    primary_diag_name
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    MAX(CASE WHEN d.diagnosis_type_code = 957005 AND d.diagnosis_no LIKE 'I63%' THEN 1 ELSE 0 END) AS diag_ci,
    MAX(CASE WHEN d.diagnosis_type_code = 957006 AND d.diagnosis_no LIKE 'I48%' THEN 1 ELSE 0 END) AS diag_af,
    MAX(CASE WHEN d.diagnosis_type_code = 957006 AND d.diagnosis_no ~ '^(I10|I11|I12|I13|I15)' THEN 1 ELSE 0 END) AS diag_htn,
    MAX(CASE WHEN d.diagnosis_type_code = 957006 AND d.diagnosis_no ~ '^(E10|E11|E12|E13|E14)' THEN 1 ELSE 0 END) AS diag_dm,
    CAST(MAX(CASE WHEN d.diagnosis_type_code = 957005 THEN d.diagnosis_no END) AS VARCHAR(64)) AS primary_diag_no,
    CAST(MAX(CASE WHEN d.diagnosis_type_code = 957005 THEN d.diagnosis_name END) AS VARCHAR(128)) AS primary_diag_name
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
    ON m.source_mahp_dmts_id = d.mahp_dmts_id
    AND m.source_hospital_soid = d.hospital_soid
WHERE
    COALESCE(d.is_del, 0) = 0
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_02_diag_key
ON tmp.tmp_neu_qctag_inp_ci_02_diag
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_03_order;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_03_order
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    ord_ivt integer,
    ivt_drug_at timestamp,
    ord_apt integer,
    apt_min_start_at timestamp,
    ord_statin integer,
    ord_disat integer,
    ord_disstat integer,
    ord_htn_ahtn integer,
    ord_dm_adm integer,
    ord_af_acg integer,
    ord_af_disacg integer,
    ord_dvt48 integer,
    asa_min_start_at timestamp,
    p2y12_min_start_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_03_order
(
    source_mahp_dmts_id,
    source_hospital_soid,
    ord_ivt,
    ivt_drug_at,
    ord_apt,
    apt_min_start_at,
    ord_statin,
    ord_disat,
    ord_disstat,
    ord_htn_ahtn,
    ord_dm_adm,
    ord_af_acg,
    ord_af_disacg,
    ord_dvt48,
    asa_min_start_at,
    p2y12_min_start_at
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    MAX(CASE WHEN oi.order_item_content ~* '替奈普酶|阿替普酶|瑞替普酶|rhPro-UK' AND COALESCE(co.cli_order_status, 0) <> 98440 THEN 1 ELSE 0 END) AS ord_ivt,
    MIN(CASE WHEN oi.order_item_content ~* '替奈普酶|阿替普酶|瑞替普酶|rhPro-UK' AND COALESCE(co.cli_order_status, 0) <> 98440 THEN co.first_exec_time END) AS ivt_drug_at,
    MAX(CASE WHEN oi.order_item_content ~* '阿司匹林|氯吡格雷|替格瑞洛|西洛他唑|吲哚布芬|双嘧达莫|阿昔单抗|替罗非班|依替非巴肽' AND COALESCE(co.cli_order_status, 0) <> 98440 THEN 1 ELSE 0 END) AS ord_apt,
    MIN(CASE WHEN oi.order_item_content ~* '阿司匹林|氯吡格雷|替格瑞洛|西洛他唑|吲哚布芬|双嘧达莫|阿昔单抗|替罗非班|依替非巴肽' AND COALESCE(co.cli_order_status, 0) <> 98440 THEN co.start_at END) AS apt_min_start_at,
    MAX(CASE WHEN oi.order_item_content ~* '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀' AND COALESCE(co.cli_order_status, 0) <> 98440 THEN 1 ELSE 0 END) AS ord_statin,
    MAX(CASE WHEN co.cli_order_scenario_code = 399201295 AND COALESCE(co.cli_order_status, 0) <> 98440
              AND (oi.order_item_content ~* '阿司匹林|氯吡格雷|替格瑞洛|西洛他唑|吲哚布芬|双嘧达莫|阿昔单抗|替罗非班|依替非巴肽'
                OR oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班')
             THEN 1 ELSE 0 END) AS ord_disat,
    MAX(CASE WHEN co.cli_order_scenario_code = 399201295 AND COALESCE(co.cli_order_status, 0) <> 98440
              AND oi.order_item_content ~* '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀'
             THEN 1 ELSE 0 END) AS ord_disstat,
    MAX(CASE WHEN co.cli_order_scenario_code = 399201295 AND COALESCE(co.cli_order_status, 0) <> 98440
              AND oi.order_item_content ~* '氨氯地平|左旋氨氯地平|硝苯地平|非洛地平|尼群地平|拉西地平|尼卡地平|依那普利|贝那普利|培哚普利|福辛普利|雷米普利|卡托普利|缬沙坦|氯沙坦|厄贝沙坦|替米沙坦|奥美沙坦|氢氯噻嗪|吲达帕胺|呋塞米|螺内酯|美托洛尔|比索洛尔|阿替洛尔|卡维地洛|拉贝洛尔|特拉唑嗪|多沙唑嗪|可乐定|乌拉地尔|硝酸甘油|缬沙坦氨氯地平|厄贝沙坦氢氯噻嗪|氯沙坦钾氢氯噻嗪|培哚普利氨氯地平|氨氯地平贝那普利|缬沙坦氢氯噻嗪|替米沙坦氢氯噻嗪'
             THEN 1 ELSE 0 END) AS ord_htn_ahtn,
    MAX(CASE WHEN co.cli_order_scenario_code = 399201295 AND COALESCE(co.cli_order_status, 0) <> 98440
              AND oi.order_item_content ~* '二甲双胍|格华止|美迪康|迪化糖锭|格列美脲|格列齐特|格列吡嗪|格列喹酮|格列本脲|瑞格列奈|那格列奈|米格列奈|阿卡波糖|伏格列波糖|米格列醇|拜唐苹|卡博平|吡格列酮|罗格列酮|西格列汀|沙格列汀|维格列汀|利格列汀|阿格列汀|达格列净|恩格列净|卡格列净|艾托格列净|司美格鲁肽|利拉鲁肽|度拉糖肽|艾塞那肽|贝那鲁肽|洛塞那肽|胰岛素|诺和锐|诺和灵|诺和达|优泌乐|优泌林|来得时|长秀霖|诺和平'
             THEN 1 ELSE 0 END) AS ord_dm_adm,
    MAX(CASE WHEN COALESCE(co.cli_order_status, 0) <> 98440
              AND oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班'
             THEN 1 ELSE 0 END) AS ord_af_acg,
    MAX(CASE WHEN co.cli_order_scenario_code = 399201295 AND COALESCE(co.cli_order_status, 0) <> 98440
              AND oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班'
             THEN 1 ELSE 0 END) AS ord_af_disacg,
    MAX(CASE WHEN COALESCE(co.cli_order_status, 0) <> 98440
              AND (oi.order_item_content ~* '低分子量?肝素|依诺肝素|那屈肝素|达肝素|贝米肝素|肝素钙|肝素钠'
                OR oi.order_item_content ~* '气压治疗|抗血栓袜|弹力袜')
             THEN 1 ELSE 0 END) AS ord_dvt48,
    MIN(CASE WHEN COALESCE(co.cli_order_status, 0) <> 98440
              AND oi.order_item_content ~* '阿司匹林'
             THEN co.start_at END) AS asa_min_start_at,
    MIN(CASE WHEN COALESCE(co.cli_order_status, 0) <> 98440
              AND oi.order_item_content ~* '氯吡格雷|替格瑞洛'
             THEN co.start_at END) AS p2y12_min_start_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
WHERE
    COALESCE(oi.is_del, 0) = 0
    AND COALESCE(co.is_del, 0) = 0
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_03_order_key
ON tmp.tmp_neu_qctag_inp_ci_03_order
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_04_vasc;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_04_vasc
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    neck_report_at timestamp,
    intra_report_at timestamp,
    has_alvo integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_04_vasc
(
    source_mahp_dmts_id,
    source_hospital_soid,
    neck_report_at,
    intra_report_at,
    has_alvo
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    MIN(CASE WHEN COALESCE(co.cli_order_status, 0) <> 98440
              AND mr.medtech_rpt_status IN ('436610', '867698')
              AND (oi.order_item_content ~* '颈.*(血管|动脉).*(超声|彩超|多普勒)'
                OR oi.order_item_content ~* '颈.*(CTA|CT.*血管成像|CT.*显像)'
                OR oi.order_item_content ~* '颈.*(CE.*MRA|增强.*(MRA|磁共振.*血管)|磁共振.*血管.*增强)'
                OR oi.order_item_content ~* '颈.*(DSA|减影|造影)')
             THEN mr.release_at END) AS neck_report_at,
    MIN(CASE WHEN COALESCE(co.cli_order_status, 0) <> 98440
              AND mr.medtech_rpt_status IN ('436610', '867698')
              AND (oi.order_item_content ~* 'TCD|经颅多普勒|脑血流图'
                OR oi.order_item_content ~* '(颅|脑|头).*(CTA|CT.*血管成像|CT.*显像)'
                OR oi.order_item_content ~* '(颅|脑|头).*(MRA|磁共振.*血管)'
                OR oi.order_item_content ~* '(颅|脑|头).*(DSA|减影|造影)')
             THEN mr.release_at END) AS intra_report_at,
    MAX(CASE WHEN mr.medtech_rpt_status IN ('436610', '867698')
              AND COALESCE(mr.conclusion, '') ~ '(颈内动脉|大脑中动脉|大脑前动脉|前循环|ICA|MCA|M1段|M2段)'
              AND COALESCE(mr.conclusion, '') ~ '(闭塞|狭窄|血栓形成|充盈缺损|未显影|显影中断)'
              AND COALESCE(mr.conclusion, '') !~ '(未见|无|未|否认|排除|不考虑)[^。；]{0,12}(闭塞|狭窄|血栓形成|充盈缺损)'
             THEN 1 ELSE 0 END) AS has_alvo
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
LEFT JOIN ods_win60.medtech_report mr
    ON mr.ext_medtech_rpt_assoc_no = co.cli_order_requisition_no
    AND mr.hospital_soid = co.hospital_soid
WHERE
    COALESCE(oi.is_del, 0) = 0
    AND COALESCE(co.is_del, 0) = 0
    AND COALESCE(mr.is_del, 0) = 0
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_04_vasc_key
ON tmp.tmp_neu_qctag_inp_ci_04_vasc
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_05_emr;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_05_emr
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    emr_nihss integer,
    nihss_score numeric(19, 2),
    emr_ndis integer,
    emr_nwlk integer,
    emr_swlw integer,
    emr_rehab integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_05_emr
(
    source_mahp_dmts_id,
    source_hospital_soid,
    emr_nihss,
    nihss_score,
    emr_ndis,
    emr_nwlk,
    emr_swlw,
    emr_rehab
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    MAX(CASE WHEN (es.inp_emr_set_title LIKE '%入院记录%' OR es.inp_emr_set_title LIKE '%首次病程%')
              AND de.inp_emr_data_element_name LIKE '%NIHSS%'
              AND de.data_element_value_num IS NOT NULL
             THEN 1 ELSE 0 END) AS emr_nihss,
    MAX(CASE WHEN (es.inp_emr_set_title LIKE '%入院记录%' OR es.inp_emr_set_title LIKE '%首次病程%')
              AND de.inp_emr_data_element_name LIKE '%NIHSS%'
             THEN de.data_element_value_num END) AS nihss_score,
    MAX(CASE WHEN (es.inp_emr_set_title LIKE '%入院记录%' OR es.inp_emr_set_title LIKE '%首次病程%')
              AND de.inp_emr_data_element_name LIKE '%NIHSS%'
              AND de.data_element_value_num >= 0
              AND de.data_element_value_num <= 3
             THEN 1 ELSE 0 END) AS emr_ndis,
    MAX(CASE WHEN es.inp_emr_set_title ~ '入院记录'
              AND de.inp_emr_data_element_name LIKE '%下肢%肌力%'
              AND (de.data_element_value_num >= 0 AND de.data_element_value_num <= 3
                OR de.data_element_value_desc ~ '^\s*(0|1|2|3|Ⅰ|Ⅱ|Ⅲ)\s*级?\s*$')
             THEN 1 ELSE 0 END) AS emr_nwlk,
    MAX(CASE WHEN es.inp_emr_set_title ~* '洼田|饮水实[验试]|吞咽|Gugging|GUSS|CUSS|VFSS|FEES'
             THEN 1 ELSE 0 END) AS emr_swlw,
    MAX(CASE WHEN UPPER(es.inp_emr_set_title) ~* 'MRS|RANKIN|康复评定|康复评估|康复科专科评估|ADL'
             THEN 1 ELSE 0 END) AS emr_rehab
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.source_encounter_id = es.encounter_id
    AND m.source_hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inp_emr_section_data_element de
    ON es.inp_emr_set_id = de.inp_emr_set_id
    AND es.hospital_soid = de.hospital_soid
WHERE
    COALESCE(es.is_del, 0) = 0
    AND COALESCE(de.is_del, 0) = 0
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_05_emr_key
ON tmp.tmp_neu_qctag_inp_ci_05_emr
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_06_chart;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_06_chart
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    chart_swlw integer,
    chart_rehab integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_06_chart
(
    source_mahp_dmts_id,
    source_hospital_soid,
    chart_swlw,
    chart_rehab
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    MAX(CASE WHEN tpl.chart_template_name ~* '洼田|饮水实[验试]|吞咽|Gugging|GUSS|CUSS|VFSS|FEES'
             THEN 1 ELSE 0 END) AS chart_swlw,
    MAX(CASE WHEN UPPER(tpl.chart_template_name) ~* 'MRS|RANKIN|康复评定|康复评估|康复科专科评估|ADL'
             THEN 1 ELSE 0 END) AS chart_rehab
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.chart_main cm
    ON m.source_encounter_id = cm.encounter_id
    AND m.source_hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
    ON cm.chart_template_id = tpl.chart_template_id
WHERE
    COALESCE(cm.is_del, 0) = 0
    AND COALESCE(tpl.is_del, 0) = 0
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_06_chart_key
ON tmp.tmp_neu_qctag_inp_ci_06_chart
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_07_ct;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_07_ct
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    ct_report_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_07_ct
(
    source_mahp_dmts_id,
    source_hospital_soid,
    ct_report_at
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    MIN(CASE WHEN mr.medtech_rpt_status IN ('436610', '867698')
              AND mr.medtech_rpt_name ~* '头颅|颅脑'
              AND mr.medtech_rpt_name ~* 'CT'
             THEN mr.release_at END) AS ct_report_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.medtech_report mr
    ON m.source_encounter_id = mr.encounter_id
    AND m.source_hospital_soid = mr.hospital_soid
WHERE
    COALESCE(mr.is_del, 0) = 0
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_07_ct_key
ON tmp.tmp_neu_qctag_inp_ci_07_ct
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_08_doctor;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_08_doctor
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    attending_doctor_id varchar(64),
    attending_doctor_no varchar(64),
    attending_doctor_name varchar(128)
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_08_doctor
(
    source_mahp_dmts_id,
    source_hospital_soid,
    attending_doctor_id,
    attending_doctor_no,
    attending_doctor_name
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    CAST(MAX(par.employee_id) AS VARCHAR(64)) AS attending_doctor_id,
    CAST(MAX(emp.employee_no) AS VARCHAR(64)) AS attending_doctor_no,
    CAST(MAX(emp.employee_name) AS VARCHAR(128)) AS attending_doctor_name
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inpatient_participant par
    ON m.source_encounter_id = par.encounter_id
    AND m.source_hospital_soid = par.hospital_soid
LEFT JOIN ods_win60.employee_info emp
    ON par.employee_id = emp.employee_id
WHERE
    COALESCE(par.is_del, 0) = 0
    AND par.inpat_participant_type_code = 1000096
    AND COALESCE(emp.is_del, 0) = 0
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_08_doctor_key
ON tmp.tmp_neu_qctag_inp_ci_08_doctor
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_09_onset;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_09_onset
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    onset_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_09_onset
(
    source_mahp_dmts_id,
    source_hospital_soid,
    onset_at
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    MIN(d.onset_date) AS onset_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN tmp.tmp_neu_qctag_inp_ci_01_base b
    ON m.source_mahp_dmts_id = b.source_mahp_dmts_id
    AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
    ON b.source_encounter_id = d.encounter_id
    AND b.source_hospital_soid = d.hospital_soid
WHERE
    COALESCE(d.is_del, 0) = 0
    AND d.onset_date IS NOT NULL
    AND d.diagnosis_no LIKE 'I63%'
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_09_onset_key
ON tmp.tmp_neu_qctag_inp_ci_09_onset
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_10_lab;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_10_lab
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    lab_report_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_10_lab
(
    source_mahp_dmts_id,
    source_hospital_soid,
    lab_report_at
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    MIN(mr.release_at) AS lab_report_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.medtech_report mr
    ON m.source_encounter_id = mr.encounter_id
    AND m.source_hospital_soid = mr.hospital_soid
WHERE
    COALESCE(mr.is_del, 0) = 0
    AND mr.medtech_rpt_status IN ('436610', '867698')
    AND mr.release_at IS NOT NULL
    AND EXISTS
    (
        SELECT 1
        FROM ods_win60.medtech_lis_report_result lr
        WHERE
            lr.medtech_rpt_id = mr.medtech_rpt_id
            AND lr.hospital_soid = mr.hospital_soid
            AND COALESCE(lr.is_del, 0) = 0
    )
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_10_lab_key
ON tmp.tmp_neu_qctag_inp_ci_10_lab
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_11_evt;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_11_evt
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    punct_at timestamp,
    reperf_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_11_evt
(
    source_mahp_dmts_id,
    source_hospital_soid,
    punct_at,
    reperf_at
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    MIN(ip.surgery_start_at) AS punct_at,
    MIN(ip.surgery_end_at) AS reperf_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
INNER JOIN ods_win60.inp_surgical_plan ip
    ON oi.cli_order_item_id = ip.cli_order_item_id
    AND oi.hospital_soid = ip.hospital_soid
WHERE
    COALESCE(oi.is_del, 0) = 0
    AND COALESCE(co.is_del, 0) = 0
    AND COALESCE(ip.is_del, 0) = 0
    AND COALESCE(co.cli_order_status, 0) <> 98440
    AND oi.order_item_content ~ '(取栓|血管内治疗|机械取栓|支架取栓|导管抽吸|血栓抽吸|导管碎栓|动脉溶栓|动脉内溶栓)'
    AND COALESCE(ip.surgery_start_at, ip.planned_surgery_at) IS NOT NULL
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_11_evt_key
ON tmp.tmp_neu_qctag_inp_ci_11_evt
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_12_evt_rpt;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_12_evt_rpt
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    has_recan integer,
    has_neoem integer,
    has_neoem_desc integer,
    has_sich integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_12_evt_rpt
(
    source_mahp_dmts_id,
    source_hospital_soid,
    has_recan,
    has_neoem,
    has_neoem_desc,
    has_sich
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    MAX(CASE WHEN (COALESCE(mr.conclusion, '') ~* 'mTICI[^0-9]{0,6}(2b|2c|3)|TICI[^0-9]{0,6}(2b|2c|3)'
                OR COALESCE(mr.conclusion, '') ~ '(血管再通|血流恢复|再灌注成功|完全再通|部分再通)')
              AND COALESCE(mr.conclusion, '') !~ '(未见再通|未再通|再通失败|血管未通|血流未恢复|无再通)'
             THEN 1 ELSE 0 END) AS has_recan,
    MAX(CASE WHEN COALESCE(mr.conclusion, '') ~ '(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞|栓子逃逸)'
              AND COALESCE(mr.conclusion, '') !~ '(未见|无|未|否认|排除)[^。；]{0,12}(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
             THEN 1 ELSE 0 END) AS has_neoem,
    MAX(CASE WHEN COALESCE(mr.interpretation, '') ~ '(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
              AND COALESCE(mr.interpretation, '') !~ '(未见|无|未|否认|排除)[^。；]{0,12}(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
             THEN 1 ELSE 0 END) AS has_neoem_desc,
    MAX(CASE WHEN mr.medtech_rpt_name ~ '(CT|MRI|磁共振|头颅|颅脑)'
              AND COALESCE(mr.conclusion, '') ~ '(颅内出血|脑出血|出血转化|蛛网膜下腔出血|颅内血肿|硬膜下血肿|硬膜外血肿)'
              AND COALESCE(mr.conclusion, '') !~ '(未见|无|未|否认|排除)[^。；]{0,12}(颅内出血|脑出血|出血转化|蛛网膜下腔出血|颅内血肿|硬膜下血肿|硬膜外血肿)'
              AND (evt.punct_at IS NULL OR mr.release_at >= evt.punct_at)
             THEN 1 ELSE 0 END) AS has_sich
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.medtech_report mr
    ON m.source_encounter_id = mr.encounter_id
    AND m.source_hospital_soid = mr.hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_11_evt evt
    ON m.source_mahp_dmts_id = evt.source_mahp_dmts_id
    AND m.source_hospital_soid = evt.source_hospital_soid
WHERE
    COALESCE(mr.is_del, 0) = 0
    AND mr.medtech_rpt_status IN ('436610', '867698')
    AND mr.release_at IS NOT NULL
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_12_evt_rpt_key
ON tmp.tmp_neu_qctag_inp_ci_12_evt_rpt
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_13_fu;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_13_fu
(
    source_mahp_dmts_id numeric,
    source_hospital_soid numeric,
    mrs_90d_score numeric,
    fu_death integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_13_fu
(
    source_mahp_dmts_id,
    source_hospital_soid,
    mrs_90d_score,
    fu_death
)
SELECT
    m.source_mahp_dmts_id,
    m.source_hospital_soid,
    MAX(CAST(NULLIF(SUBSTRING(COALESCE(vr.remark, '') FROM 'mRS[^0-9]{0,12}([0-6])'), '') AS numeric)) AS mrs_90d_score,
    MAX(CASE WHEN COALESCE(vr.remark, '') ~ '(死亡|病故|去世|已故)'
              AND COALESCE(vr.remark, '') !~ '(否认|未|无)(死亡|病故|去世)'
             THEN 1 ELSE 0 END) AS fu_death
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN tmp.tmp_neu_qctag_inp_ci_01_base b
    ON m.source_mahp_dmts_id = b.source_mahp_dmts_id
    AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
    ON b.source_encounter_id = ie.encounter_id
    AND b.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_record vr
    ON ie.biz_role_id = vr.biz_patid
WHERE
    COALESCE(ie.is_del, 0) = 0
    AND COALESCE(vr.is_delete, 0) = 0
    AND vr.visit_date IS NOT NULL
    AND b.discharge_at IS NOT NULL
    AND vr.visit_date >= b.discharge_at
    AND vr.visit_date <= b.discharge_at + INTERVAL '180 day'
GROUP BY
    m.source_mahp_dmts_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_13_fu_key
ON tmp.tmp_neu_qctag_inp_ci_13_fu
(
    source_mahp_dmts_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_99_final;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_99_final
(
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    person_id varchar(64),
    full_name varchar(128),
    birth_date date,
    gender_code varchar(64),
    gender_no varchar(64),
    gender_name varchar(128),
    record_at timestamp,
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    attending_doctor_id varchar(64),
    attending_doctor_no varchar(64),
    attending_doctor_name varchar(128),
    primary_diag_no varchar(64),
    primary_diag_name varchar(128),
    ci_flag varchar(8),
    aci_flag varchar(8),
    aci_effi_flag varchar(8),
    admit_at timestamp,
    discharge_at timestamp,
    ct_report_at timestamp,
    ivt_drug_at timestamp,
    nihss_score numeric,
    ci_nihss_flag varchar(8),
    ci_24hed_ct30m_flag varchar(8),
    ci_24hed_hcct_flag varchar(8),
    ci_24hed_lab45m_flag varchar(8),
    ci_24hed_hlab_flag varchar(8),
    ci_45h_ivt_flag varchar(8),
    ci_45h_flag varchar(8),
    ci_6h_flag varchar(8),
    ci_6h_reperf_flag varchar(8),
    aci_6h_flag varchar(8),
    aci_6h_reperf_flag varchar(8),
    ci_ivt_dnt60_flag varchar(8),
    ci_ivt_flag varchar(8),
    ci_6h_alvo_evt_flag varchar(8),
    ci_6h_alvo_flag varchar(8),
    ci_ndis_flag varchar(8),
    ci_ndis_dapt_flag varchar(8),
    ci_apt48_flag varchar(8),
    ci_nwlk_dvt48_flag varchar(8),
    ci_nwlk_flag varchar(8),
    ci_statin_flag varchar(8),
    ci_af_acg_flag varchar(8),
    ci_af_flag varchar(8),
    ci_vasc7_flag varchar(8),
    ci_swlw_flag varchar(8),
    ci_rehab_flag varchar(8),
    ci_24hadm_flag varchar(8),
    ci_24hevt_flag varchar(8),
    ci_24hevt_pimg_flag varchar(8),
    ci_24hevt_dpt90_flag varchar(8),
    ci_24hevt_prt60_flag varchar(8),
    ci_24hevt_recan_flag varchar(8),
    ci_24hevt_neoem_flag varchar(8),
    ci_24hevt_sich_flag varchar(8),
    ci_24hevt_dth_flag varchar(8),
    death_flag varchar(8),
    death_at timestamp,
    ci_htn_flag varchar(8),
    ci_dm_flag varchar(8),
    ci_disat_flag varchar(8),
    ci_disstat_flag varchar(8),
    ci_htn_ahtn_flag varchar(8),
    ci_dm_adm_flag varchar(8),
    ci_af_disacg_flag varchar(8),
    ci_24hevt_mrs90_flag varchar(8),
    ci_24hevt_mrs02_flag varchar(8),
    ci_24hevt_dth90_flag varchar(8),
    current_status varchar(64),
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

INSERT INTO tmp.tmp_neu_qctag_inp_ci_99_final
(
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    person_id,
    full_name,
    birth_date,
    gender_code,
    gender_no,
    gender_name,
    record_at,
    dept_id,
    dept_no,
    dept_name,
    attending_doctor_id,
    attending_doctor_no,
    attending_doctor_name,
    primary_diag_no,
    primary_diag_name,
    ci_flag,
    aci_flag,
    aci_effi_flag,
    admit_at,
    discharge_at,
    ct_report_at,
    ivt_drug_at,
    nihss_score,
    ci_nihss_flag,
    ci_24hed_ct30m_flag,
    ci_24hed_hcct_flag,
    ci_24hed_lab45m_flag,
    ci_24hed_hlab_flag,
    ci_45h_ivt_flag,
    ci_45h_flag,
    ci_6h_flag,
    ci_6h_reperf_flag,
    aci_6h_flag,
    aci_6h_reperf_flag,
    ci_ivt_dnt60_flag,
    ci_ivt_flag,
    ci_6h_alvo_evt_flag,
    ci_6h_alvo_flag,
    ci_ndis_flag,
    ci_ndis_dapt_flag,
    ci_apt48_flag,
    ci_nwlk_dvt48_flag,
    ci_nwlk_flag,
    ci_statin_flag,
    ci_af_acg_flag,
    ci_af_flag,
    ci_vasc7_flag,
    ci_swlw_flag,
    ci_rehab_flag,
    ci_24hadm_flag,
    ci_24hevt_flag,
    ci_24hevt_pimg_flag,
    ci_24hevt_dpt90_flag,
    ci_24hevt_prt60_flag,
    ci_24hevt_recan_flag,
    ci_24hevt_neoem_flag,
    ci_24hevt_sich_flag,
    ci_24hevt_dth_flag,
    death_flag,
    death_at,
    ci_htn_flag,
    ci_dm_flag,
    ci_disat_flag,
    ci_disstat_flag,
    ci_htn_ahtn_flag,
    ci_dm_adm_flag,
    ci_af_disacg_flag,
    ci_24hevt_mrs90_flag,
    ci_24hevt_mrs02_flag,
    ci_24hevt_dth90_flag,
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
    b.encounter_id AS encounter_id,
    b.encounter_type_code AS encounter_type_code,
    b.encounter_type_no AS encounter_type_no,
    b.encounter_type_name AS encounter_type_name,
    b.person_id AS person_id,
    b.full_name AS full_name,
    b.birth_date AS birth_date,
    b.gender_code AS gender_code,
    b.gender_no AS gender_no,
    b.gender_name AS gender_name,
    b.record_at AS record_at,
    b.dept_id AS dept_id,
    b.dept_no AS dept_no,
    b.dept_name AS dept_name,
    dr.attending_doctor_id AS attending_doctor_id,
    dr.attending_doctor_no AS attending_doctor_no,
    dr.attending_doctor_name AS attending_doctor_name,
    d.primary_diag_no AS primary_diag_no,
    d.primary_diag_name AS primary_diag_name,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1 THEN '98175' ELSE '98176' END AS ci_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
             THEN '98175' ELSE '98176' END AS aci_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
              AND (COALESCE(od.ord_ivt, 0) = 1
                OR (evt.punct_at IS NOT NULL AND COALESCE(rpt.has_recan, 0) = 1))
             THEN '98175' ELSE '98176' END AS aci_effi_flag,
    b.admit_at AS admit_at,
    b.discharge_at AS discharge_at,
    ct.ct_report_at AS ct_report_at,
    od.ivt_drug_at AS ivt_drug_at,
    e.nihss_score AS nihss_score,
    CASE WHEN COALESCE(e.emr_nihss, 0) = 1 THEN '98175' ELSE '98176' END AS ci_nihss_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
              AND ct.ct_report_at IS NOT NULL
              AND ct.ct_report_at >= b.arrival_at
              AND ct.ct_report_at <= b.arrival_at + INTERVAL '30 minutes'
             THEN '98175' ELSE '98176' END AS ci_24hed_ct30m_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
              AND ct.ct_report_at IS NOT NULL
             THEN '98175' ELSE '98176' END AS ci_24hed_hcct_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
              AND lab.lab_report_at IS NOT NULL
              AND lab.lab_report_at >= b.arrival_at
              AND lab.lab_report_at <= b.arrival_at + INTERVAL '45 minutes'
             THEN '98175' ELSE '98176' END AS ci_24hed_lab45m_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
              AND lab.lab_report_at IS NOT NULL
             THEN '98175' ELSE '98176' END AS ci_24hed_hlab_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '4.5 hours'
              AND COALESCE(od.ord_ivt, 0) = 1
             THEN '98175' ELSE '98176' END AS ci_45h_ivt_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '4.5 hours'
             THEN '98175' ELSE '98176' END AS ci_45h_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
             THEN '98175' ELSE '98176' END AS ci_6h_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
              AND (COALESCE(od.ord_ivt, 0) = 1 OR evt.punct_at IS NOT NULL)
             THEN '98175' ELSE '98176' END AS ci_6h_reperf_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
             THEN '98175' ELSE '98176' END AS aci_6h_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
              AND (COALESCE(od.ord_ivt, 0) = 1 OR evt.punct_at IS NOT NULL)
             THEN '98175' ELSE '98176' END AS aci_6h_reperf_flag,
    CASE WHEN COALESCE(od.ord_ivt, 0) = 1
              AND od.ivt_drug_at IS NOT NULL
              AND b.arrival_at IS NOT NULL
              AND od.ivt_drug_at >= b.arrival_at
              AND od.ivt_drug_at <= b.arrival_at + INTERVAL '60 minutes'
             THEN '98175' ELSE '98176' END AS ci_ivt_dnt60_flag,
    CASE WHEN COALESCE(od.ord_ivt, 0) = 1 THEN '98175' ELSE '98176' END AS ci_ivt_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
              AND COALESCE(vs.has_alvo, 0) = 1
              AND evt.punct_at IS NOT NULL
             THEN '98175' ELSE '98176' END AS ci_6h_alvo_evt_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
              AND COALESCE(vs.has_alvo, 0) = 1
             THEN '98175' ELSE '98176' END AS ci_6h_alvo_flag,
    CASE WHEN COALESCE(e.emr_ndis, 0) = 1 THEN '98175' ELSE '98176' END AS ci_ndis_flag,
    CASE WHEN COALESCE(e.emr_ndis, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND od.asa_min_start_at IS NOT NULL
              AND od.p2y12_min_start_at IS NOT NULL
              AND GREATEST(od.asa_min_start_at, od.p2y12_min_start_at) >= ons.onset_at
              AND GREATEST(od.asa_min_start_at, od.p2y12_min_start_at) <= ons.onset_at + INTERVAL '24 hour'
             THEN '98175' ELSE '98176' END AS ci_ndis_dapt_flag,
    CASE WHEN b.admit_at IS NOT NULL AND od.apt_min_start_at IS NOT NULL AND od.apt_min_start_at <= b.admit_at + INTERVAL '48 hour' THEN '98175' ELSE '98176' END AS ci_apt48_flag,
    CASE WHEN COALESCE(e.emr_nwlk, 0) = 1 AND COALESCE(od.ord_dvt48, 0) = 1 THEN '98175' ELSE '98176' END AS ci_nwlk_dvt48_flag,
    CASE WHEN COALESCE(e.emr_nwlk, 0) = 1 THEN '98175' ELSE '98176' END AS ci_nwlk_flag,
    CASE WHEN COALESCE(od.ord_statin, 0) = 1 THEN '98175' ELSE '98176' END AS ci_statin_flag,
    CASE WHEN COALESCE(d.diag_af, 0) = 1 AND COALESCE(od.ord_af_acg, 0) = 1 THEN '98175' ELSE '98176' END AS ci_af_acg_flag,
    CASE WHEN COALESCE(d.diag_af, 0) = 1 THEN '98175' ELSE '98176' END AS ci_af_flag,
    CASE WHEN b.admit_at IS NOT NULL AND vs.neck_report_at IS NOT NULL AND vs.intra_report_at IS NOT NULL AND vs.neck_report_at <= b.admit_at + INTERVAL '7 day' AND vs.intra_report_at <= b.admit_at + INTERVAL '7 day' THEN '98175' ELSE '98176' END AS ci_vasc7_flag,
    CASE WHEN COALESCE(e.emr_swlw, 0) = 1 OR COALESCE(c.chart_swlw, 0) = 1 THEN '98175' ELSE '98176' END AS ci_swlw_flag,
    CASE WHEN COALESCE(e.emr_rehab, 0) = 1 OR COALESCE(c.chart_rehab, 0) = 1 THEN '98175' ELSE '98176' END AS ci_rehab_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
             THEN '98175' ELSE '98176' END AS ci_24hadm_flag,
    CASE WHEN COALESCE(d.diag_ci, 0) = 1
              AND ons.onset_at IS NOT NULL
              AND b.arrival_at >= ons.onset_at
              AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
              AND evt.punct_at IS NOT NULL
             THEN '98175' ELSE '98176' END AS ci_24hevt_flag,
    CASE WHEN evt.punct_at IS NOT NULL
              AND (ct.ct_report_at IS NOT NULL
                OR vs.intra_report_at IS NOT NULL
                OR vs.neck_report_at IS NOT NULL)
             THEN '98175' ELSE '98176' END AS ci_24hevt_pimg_flag,
    CASE WHEN evt.punct_at IS NOT NULL
              AND b.arrival_at IS NOT NULL
              AND evt.punct_at >= b.arrival_at
              AND evt.punct_at <= b.arrival_at + INTERVAL '90 minutes'
             THEN '98175' ELSE '98176' END AS ci_24hevt_dpt90_flag,
    CASE WHEN evt.punct_at IS NOT NULL
              AND evt.reperf_at IS NOT NULL
              AND evt.reperf_at >= evt.punct_at
              AND evt.reperf_at <= evt.punct_at + INTERVAL '60 minutes'
             THEN '98175' ELSE '98176' END AS ci_24hevt_prt60_flag,
    CASE WHEN evt.punct_at IS NOT NULL
              AND COALESCE(rpt.has_recan, 0) = 1
             THEN '98175' ELSE '98176' END AS ci_24hevt_recan_flag,
    CASE WHEN evt.punct_at IS NOT NULL
              AND (COALESCE(rpt.has_neoem, 0) = 1 OR COALESCE(rpt.has_neoem_desc, 0) = 1)
             THEN '98175' ELSE '98176' END AS ci_24hevt_neoem_flag,
    CASE WHEN evt.punct_at IS NOT NULL
              AND COALESCE(rpt.has_sich, 0) = 1
             THEN '98175' ELSE '98176' END AS ci_24hevt_sich_flag,
    CASE WHEN evt.punct_at IS NOT NULL
              AND b.discharge_type_code = '136924'
             THEN '98175' ELSE '98176' END AS ci_24hevt_dth_flag,
    CASE WHEN b.discharge_type_code = '136924' THEN '98175' ELSE '98176' END AS death_flag,
    CASE WHEN b.discharge_type_code = '136924' THEN b.discharge_at END AS death_at,
    CASE WHEN COALESCE(d.diag_htn, 0) = 1 THEN '98175' ELSE '98176' END AS ci_htn_flag,
    CASE WHEN COALESCE(d.diag_dm, 0) = 1 THEN '98175' ELSE '98176' END AS ci_dm_flag,
    CASE WHEN COALESCE(od.ord_disat, 0) = 1 THEN '98175' ELSE '98176' END AS ci_disat_flag,
    CASE WHEN COALESCE(od.ord_disstat, 0) = 1 THEN '98175' ELSE '98176' END AS ci_disstat_flag,
    CASE WHEN COALESCE(d.diag_htn, 0) = 1 AND COALESCE(od.ord_htn_ahtn, 0) = 1 THEN '98175' ELSE '98176' END AS ci_htn_ahtn_flag,
    CASE WHEN COALESCE(d.diag_dm, 0) = 1 AND COALESCE(od.ord_dm_adm, 0) = 1 THEN '98175' ELSE '98176' END AS ci_dm_adm_flag,
    CASE WHEN COALESCE(d.diag_af, 0) = 1 AND COALESCE(od.ord_af_disacg, 0) = 1 THEN '98175' ELSE '98176' END AS ci_af_disacg_flag,
    CASE WHEN evt.punct_at IS NOT NULL
              AND f90.mrs_90d_score IS NOT NULL
             THEN '98175' ELSE '98176' END AS ci_24hevt_mrs90_flag,
    CASE WHEN evt.punct_at IS NOT NULL
              AND f90.mrs_90d_score IS NOT NULL
              AND f90.mrs_90d_score <= 2
             THEN '98175' ELSE '98176' END AS ci_24hevt_mrs02_flag,
    CASE WHEN evt.punct_at IS NOT NULL
              AND (b.discharge_type_code = '136924' OR COALESCE(f90.fu_death, 0) = 1)
             THEN '98175' ELSE '98176' END AS ci_24hevt_dth90_flag,
    '1' AS current_status,
    b.hospital_area_id AS hospital_area_id,
    b.hospital_area_no AS hospital_area_no,
    b.hosp_scope_soid AS hosp_scope_soid,
    b.hospital_soid AS hospital_soid,
    b.sys_soid AS sys_soid,
    0 AS is_del,
    b.created_at AS created_at,
    COALESCE(b.modified_at, b.created_at) AS modified_at,
    'WIN60' AS sys_data_source,
    '0' AS is_sync,
    NOW() AS local_created_at,
    NOW() AS local_modified_at,
    CAST(b.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
    CAST(NOW() AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_neu_qctag_inp_ci_01_base b
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_02_diag d
    ON b.source_mahp_dmts_id = d.source_mahp_dmts_id
    AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_03_order od
    ON b.source_mahp_dmts_id = od.source_mahp_dmts_id
    AND b.source_hospital_soid = od.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_04_vasc vs
    ON b.source_mahp_dmts_id = vs.source_mahp_dmts_id
    AND b.source_hospital_soid = vs.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_05_emr e
    ON b.source_mahp_dmts_id = e.source_mahp_dmts_id
    AND b.source_hospital_soid = e.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_06_chart c
    ON b.source_mahp_dmts_id = c.source_mahp_dmts_id
    AND b.source_hospital_soid = c.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_07_ct ct
    ON b.source_mahp_dmts_id = ct.source_mahp_dmts_id
    AND b.source_hospital_soid = ct.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_08_doctor dr
    ON b.source_mahp_dmts_id = dr.source_mahp_dmts_id
    AND b.source_hospital_soid = dr.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_09_onset ons
    ON b.source_mahp_dmts_id = ons.source_mahp_dmts_id
    AND b.source_hospital_soid = ons.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_10_lab lab
    ON b.source_mahp_dmts_id = lab.source_mahp_dmts_id
    AND b.source_hospital_soid = lab.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_11_evt evt
    ON b.source_mahp_dmts_id = evt.source_mahp_dmts_id
    AND b.source_hospital_soid = evt.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_12_evt_rpt rpt
    ON b.source_mahp_dmts_id = rpt.source_mahp_dmts_id
    AND b.source_hospital_soid = rpt.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_13_fu f90
    ON b.source_mahp_dmts_id = f90.source_mahp_dmts_id
    AND b.source_hospital_soid = f90.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_99_final_key
ON tmp.tmp_neu_qctag_inp_ci_99_final
(
    encounter_id,
    sys_soid,
    hosp_scope_soid
);

DELETE FROM public.NEU_QCTAG_INP_CI t
USING tmp.tmp_neu_qctag_inp_ci_main m
WHERE
    t.encounter_id = m.encounter_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.NEU_QCTAG_INP_CI
(
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    person_id,
    full_name,
    birth_date,
    gender_code,
    gender_no,
    gender_name,
    record_at,
    dept_id,
    dept_no,
    dept_name,
    attending_doctor_id,
    attending_doctor_no,
    attending_doctor_name,
    primary_diag_no,
    primary_diag_name,
    ci_flag,
    aci_flag,
    aci_effi_flag,
    admit_at,
    discharge_at,
    ct_report_at,
    ivt_drug_at,
    nihss_score,
    ci_nihss_flag,
    ci_24hed_ct30m_flag,
    ci_24hed_hcct_flag,
    ci_24hed_lab45m_flag,
    ci_24hed_hlab_flag,
    ci_45h_ivt_flag,
    ci_45h_flag,
    ci_6h_flag,
    ci_6h_reperf_flag,
    aci_6h_flag,
    aci_6h_reperf_flag,
    ci_ivt_dnt60_flag,
    ci_ivt_flag,
    ci_6h_alvo_evt_flag,
    ci_6h_alvo_flag,
    ci_ndis_flag,
    ci_ndis_dapt_flag,
    ci_apt48_flag,
    ci_nwlk_dvt48_flag,
    ci_nwlk_flag,
    ci_statin_flag,
    ci_af_acg_flag,
    ci_af_flag,
    ci_vasc7_flag,
    ci_swlw_flag,
    ci_rehab_flag,
    ci_24hadm_flag,
    ci_24hevt_flag,
    ci_24hevt_pimg_flag,
    ci_24hevt_dpt90_flag,
    ci_24hevt_prt60_flag,
    ci_24hevt_recan_flag,
    ci_24hevt_neoem_flag,
    ci_24hevt_sich_flag,
    ci_24hevt_dth_flag,
    death_flag,
    death_at,
    ci_htn_flag,
    ci_dm_flag,
    ci_disat_flag,
    ci_disstat_flag,
    ci_htn_ahtn_flag,
    ci_dm_adm_flag,
    ci_af_disacg_flag,
    ci_24hevt_mrs90_flag,
    ci_24hevt_mrs02_flag,
    ci_24hevt_dth90_flag,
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
    f.encounter_id AS encounter_id, -- 就诊标识，取病案首页住院就诊标识
    f.encounter_type_code AS encounter_type_code, -- 就诊类型代码，值域 97746，取住院就诊表
    f.encounter_type_no AS encounter_type_no, -- 就诊类型编码，取公共值域 value_no
    f.encounter_type_name AS encounter_type_name, -- 就诊类型名称，取公共值域 value_desc
    f.person_id AS person_id, -- 个人信息标识，取病案首页
    f.full_name AS full_name, -- 姓名，取病案首页
    f.birth_date AS birth_date, -- 出生日期，取病案患者表
    f.gender_code AS gender_code, -- 性别代码，值域 12535，取病案患者表
    f.gender_no AS gender_no, -- 性别编码，取公共值域 value_no
    f.gender_name AS gender_name, -- 性别名称，取公共值域 value_desc
    f.record_at AS record_at, -- 记录时间，取病案出院时间
    f.dept_id AS dept_id, -- 科室标识，取病案出院科室
    f.dept_no AS dept_no, -- 科室编码，取病案出院科室
    f.dept_name AS dept_name, -- 科室名称，取病案出院科室
    f.attending_doctor_id AS attending_doctor_id, -- 住院主治医师标识，取住院参加人员 employee_id（类型 1000096）
    f.attending_doctor_no AS attending_doctor_no, -- 住院主治医师工号，取员工字典 employee_no
    f.attending_doctor_name AS attending_doctor_name, -- 住院主治医师姓名，取员工字典 employee_name
    f.primary_diag_no AS primary_diag_no, -- 主要诊断编码，取病案首页主要诊断（诊断类型 957005）
    f.primary_diag_name AS primary_diag_name, -- 主要诊断名称，取病案首页主要诊断（诊断类型 957005）
    f.ci_flag AS ci_flag, -- 脑梗死标志，主要诊断 I63，98175=是，98176=否
    f.aci_flag AS aci_flag, -- 急性脑梗死标志，发病 24 小时内到院，98175=是，98176=否
    f.aci_effi_flag AS aci_effi_flag, -- 急性脑梗死有效救治标志，完成溶栓或血管内治疗并造影提示再通，98175=是，98176=否
    f.admit_at AS admit_at, -- 入院时间，取病案首页入院时间
    f.discharge_at AS discharge_at, -- 出院时间，取病案首页出院时间
    f.ct_report_at AS ct_report_at, -- 头颅 CT 报告发布时间，取已发布或已阅头颅 CT 检查报告最早发布时间
    f.ivt_drug_at AS ivt_drug_at, -- 静脉溶栓给药时间，取溶栓医嘱首次执行时间
    f.nihss_score AS nihss_score, -- NIHSS 评分，取入院记录或首次病程 NIHSS 数据元数值
    f.ci_nihss_flag AS ci_nihss_flag, -- 入院时 NIHSS 评估完成标志，98175=是，98176=否
    f.ci_24hed_ct30m_flag AS ci_24hed_ct30m_flag, -- 发病 24 小时内到院且到院后 30 分钟内头颅 CT 报告发布标志，98175=是，98176=否
    f.ci_24hed_hcct_flag AS ci_24hed_hcct_flag, -- 发病 24 小时内到院且行头颅 CT 检查标志，98175=是，98176=否
    f.ci_24hed_lab45m_flag AS ci_24hed_lab45m_flag, -- 发病 24 小时内到院且到院后 45 分钟内检验报告发布标志，98175=是，98176=否
    f.ci_24hed_hlab_flag AS ci_24hed_hlab_flag, -- 发病 24 小时内到院且行实验室检查标志，98175=是，98176=否
    f.ci_45h_ivt_flag AS ci_45h_ivt_flag, -- 发病 4.5 小时内到院且完成静脉溶栓标志，98175=是，98176=否
    f.ci_45h_flag AS ci_45h_flag, -- 发病 4.5 小时内到院标志，98175=是，98176=否
    f.ci_6h_flag AS ci_6h_flag, -- 发病 6 小时内到院标志，98175=是，98176=否
    f.ci_6h_reperf_flag AS ci_6h_reperf_flag, -- 发病 6 小时内到院且完成再灌注治疗标志，98175=是，98176=否
    f.aci_6h_flag AS aci_6h_flag, -- 急性脑梗死发病 6 小时内到院标志，98175=是，98176=否
    f.aci_6h_reperf_flag AS aci_6h_reperf_flag, -- 急性脑梗死发病 6 小时内到院且完成再灌注标志，98175=是，98176=否
    f.ci_ivt_dnt60_flag AS ci_ivt_dnt60_flag, -- 静脉溶栓到院到给药时间小于 60 分钟标志，98175=是，98176=否
    f.ci_ivt_flag AS ci_ivt_flag, -- 静脉溶栓治疗标志，医嘱命中溶栓药品包，98175=是，98176=否
    f.ci_6h_alvo_evt_flag AS ci_6h_alvo_evt_flag, -- 发病 6 小时内前循环大血管闭塞行血管内治疗标志，98175=是，98176=否
    f.ci_6h_alvo_flag AS ci_6h_alvo_flag, -- 发病 6 小时内到院且影像提示前循环大血管闭塞标志，98175=是，98176=否
    f.ci_ndis_flag AS ci_ndis_flag, -- 非致残性脑梗死标志，NIHSS 0至3分，98175=是，98176=否
    f.ci_ndis_dapt_flag AS ci_ndis_dapt_flag, -- 非致残性脑梗死发病 24 小时内双重强化抗血小板治疗标志，98175=是，98176=否
    f.ci_apt48_flag AS ci_apt48_flag, -- 入院48小时内抗血小板药物治疗标志，98175=是，98176=否
    f.ci_nwlk_dvt48_flag AS ci_nwlk_dvt48_flag, -- 不能自行行走且入院48小时内 DVT 预防标志，98175=是，98176=否
    f.ci_nwlk_flag AS ci_nwlk_flag, -- 不能自行行走标志，下肢肌力0至3级，98175=是，98176=否
    f.ci_statin_flag AS ci_statin_flag, -- 住院期间他汀类药物治疗标志，98175=是，98176=否
    f.ci_af_acg_flag AS ci_af_acg_flag, -- 住院期间合并房颤抗凝治疗标志，98175=是，98176=否
    f.ci_af_flag AS ci_af_flag, -- 合并房颤标志，其他诊断 I48，98175=是，98176=否
    f.ci_vasc7_flag AS ci_vasc7_flag, -- 住院7天内血管评价完成标志，颈部和颅内评价报告均在入院7天内发布，98175=是，98176=否
    f.ci_swlw_flag AS ci_swlw_flag, -- 进食水前吞咽功能筛查完成标志，98175=是，98176=否
    f.ci_rehab_flag AS ci_rehab_flag, -- 康复评估完成标志，98175=是，98176=否
    f.ci_24hadm_flag AS ci_24hadm_flag, -- 发病 24 小时内到院标志，98175=是，98176=否
    f.ci_24hevt_flag AS ci_24hevt_flag, -- 发病 24 小时内到院且完成血管内治疗标志，98175=是，98176=否
    f.ci_24hevt_pimg_flag AS ci_24hevt_pimg_flag, -- 血管内治疗术前影像学评估完成标志，98175=是，98176=否
    f.ci_24hevt_dpt90_flag AS ci_24hevt_dpt90_flag, -- 到院到动脉穿刺 90 分钟内完成标志，98175=是，98176=否
    f.ci_24hevt_prt60_flag AS ci_24hevt_prt60_flag, -- 动脉穿刺到再灌注 60 分钟内完成标志，98175=是，98176=否
    f.ci_24hevt_recan_flag AS ci_24hevt_recan_flag, -- 术后即刻靶血管再通标志，98175=是，98176=否
    f.ci_24hevt_neoem_flag AS ci_24hevt_neoem_flag, -- 术中新发部位栓塞标志，98175=是，98176=否
    f.ci_24hevt_sich_flag AS ci_24hevt_sich_flag, -- 术后症状性颅内出血标志，98175=是，98176=否
    f.ci_24hevt_dth_flag AS ci_24hevt_dth_flag, -- 术后住院期间死亡标志，98175=是，98176=否
    f.death_flag AS death_flag, -- 在院死亡标志，离院方式为死亡，98175=是，98176=否
    f.death_at AS death_at, -- 死亡时间，离院方式为死亡时取出院时间
    f.ci_htn_flag AS ci_htn_flag, -- 合并高血压标志，其他诊断 I10至I15，98175=是，98176=否
    f.ci_dm_flag AS ci_dm_flag, -- 合并糖尿病标志，其他诊断 E10至E14，98175=是，98176=否
    f.ci_disat_flag AS ci_disat_flag, -- 出院时抗栓药物治疗标志，出院带药含抗血小板或抗凝药物，98175=是，98176=否
    f.ci_disstat_flag AS ci_disstat_flag, -- 出院时他汀类药物治疗标志，出院带药含他汀类，98175=是，98176=否
    f.ci_htn_ahtn_flag AS ci_htn_ahtn_flag, -- 出院时降压药物治疗合并高血压标志，98175=是，98176=否
    f.ci_dm_adm_flag AS ci_dm_adm_flag, -- 出院时降糖药物治疗合并糖尿病标志，98175=是，98176=否
    f.ci_af_disacg_flag AS ci_af_disacg_flag, -- 出院时抗凝药物治疗合并房颤标志，98175=是，98176=否
    f.ci_24hevt_mrs90_flag AS ci_24hevt_mrs90_flag, -- 术后 90 天 mRS 评估完成标志，98175=是，98176=否
    f.ci_24hevt_mrs02_flag AS ci_24hevt_mrs02_flag, -- 术后 90 天良好神经功能预后标志，98175=是，98176=否
    f.ci_24hevt_dth90_flag AS ci_24hevt_dth90_flag, -- 术后 90 天死亡标志，98175=是，98176=否
    f.current_status AS current_status, -- 当前记录状态，1=启用
    f.hospital_area_id AS hospital_area_id, -- 院区标识，取病案首页院区
    f.hospital_area_no AS hospital_area_no, -- 院区编码，取病案首页院区
    f.hosp_scope_soid AS hosp_scope_soid, -- 医疗机构 SOID，取公共机构字典 org.id
    f.hospital_soid AS hospital_soid, -- 医院 SOID，取院区字典 hos.id
    f.sys_soid AS sys_soid, -- 系统 SOID
    f.is_del AS is_del, -- 逻辑删除，0=有效
    f.created_at AS created_at, -- 创建日期时间，取病案首页创建时间
    f.modified_at AS modified_at, -- 最后修改日期时间，取病案首页修改时间
    f.sys_data_source AS sys_data_source, -- 系统数据来源
    f.is_sync AS is_sync, -- 是否同步
    f.local_created_at AS local_created_at, -- 本地创建时间
    f.local_modified_at AS local_modified_at, -- 本地修改时间
    f.source_table_created_at AS source_table_created_at, -- 源表更新时间，取病案首页源表湖更新时间
    f.local_table_created_at AS local_table_created_at -- 本地表创建时间
FROM tmp.tmp_neu_qctag_inp_ci_99_final f
;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_99_final;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_13_fu;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_12_evt_rpt;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_11_evt;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_10_lab;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_09_onset;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_08_doctor;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_07_ct;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_06_chart;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_05_emr;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_04_vasc;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_03_order;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_02_diag;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_01_base;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_main;
