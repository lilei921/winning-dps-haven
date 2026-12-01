-- TARGET_TABLE: DC_BA_DAT_BASY
-- 映射率：非NULL表达式 251/287 (87.5%)；有来源或约定值 228；占位默认值不计可靠映射
-- 主源表：WINDBA.MAHP_DMTS_MAIN s；粒度：每条病案首页一行
-- 表关联：费用、患者、就诊、质控、治疗按MAHP_DMTS_ID+HOSPITAL_SOID左关联，排除从表逻辑删除记录
-- 表关联：PERSON按PERSON_ID+HOSPITAL_SOID，机构ORG_ID=HOSPITAL_SOID；诊断按类型和序号1关联
-- 诊断口径：1主要诊断，5门急诊，6入院，12中医门急诊主病，4首条病理诊断；已核验关联键无重复
-- 费用为已归集首页费用，直接取值，不重复SUM子项；自付CO_PAY_COST与自费SELF_PAY_COST分开
-- 不映射timetemp或名称含key字段；无长度/数值范围静默置空；保留日期格式化TO_CHAR
-- 增量按主表MODIFIED_AT；从表单独变更若不回写主表时间，不会触发本任务增量
SELECT
    s.MAHP_DMTS_ID AS id, -- 沿用已调试的主表业务字段；置信度:高
    CAST(s.ENCOUNTER_ID AS VARCHAR(64)) AS jzlsh, -- 沿用已调试的主表业务字段；置信度:高
    CAST(s.HOSPITAL_SOID AS VARCHAR(64)) AS yljgdm, -- 沿用已调试的主表业务字段；置信度:高
    COALESCE(o.ORG_NAME, N'UNKNOWN') AS yljgmc, -- 医院SOID关联机构名称；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    '0' AS jzlb, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    s.IMRN AS zyhm, -- 沿用已调试的主表业务字段；置信度:高
    p.OMRN AS mzh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    CAST(s.PERSON_ID AS VARCHAR(64)) AS patid, -- 沿用已调试的主表业务字段；置信度:高
    e.CARD_NO AS cardno, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    s.FULL_NAME AS hzxm, -- 沿用已调试的主表业务字段；置信度:高
    s.MAHP_NO AS bah, -- 沿用已调试的主表业务字段；置信度:高
    CAST(s.MAHP_DMTS_ID AS VARCHAR(64)) AS basyid, -- 沿用已调试的主表业务字段；置信度:高
    COALESCE(s.PAYMENT_METHOD_NO, '0') AS ylfffsdm, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.PAYMENT_METHOD_NAME, N'UNKNOWN') AS ylfffsmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    e.HEALTH_CARD_NO AS jkkh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.ADMISSION_SOURCE_NO AS brly, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    s.INPATIENT_COUNT AS zycs, -- 沿用已调试的主表业务字段；置信度:高
    COALESCE(pt.GENDER_NO, '0') AS xbdm, -- 首页患者性别编码；不使用内部术语ID冒充性别码；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(CAST(pt.GENDER_NAME AS VARCHAR(64)), p.GENDER, 'UNKNOWN') AS xbmc, -- 首页患者性别名称，个人主档兜底；CAST统一字符串类型；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(pt.BIRTH_DATE, p.BIRTH_DATE, TIMESTAMP '1900-01-01 00:00:00') AS csrq, -- 首页患者出生日期，个人主档兜底；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    e.AGE AS brnl, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.AGE_MONTHS_DESC AS nl_baby, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.NATIONALITY_NO AS gjdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.NATIONALITY_NAME AS gjmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    CAST(e.NEONATUS_BIRTH_WEIGHT AS VARCHAR(64)) AS xsecstz, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    CAST(e.NEONATUS_ADMISSION_WEIGHT AS VARCHAR(64)) AS xserytz, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.BIRTH_PLACE_PROVINCE_NO AS csdz_ssdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.BIRTH_PLACE_PROVINCE_NAME AS csdz_ssmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.BIRTH_PLACE_CITY_NO AS csdz_sqdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.BIRTH_PLACE_CITY_NAME AS csdz_sqmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.BIRTH_PLACE_COUNTY_NO AS csdz_xdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.BIRTH_PLACE_COUNTY_NAME AS csdz_xmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.NATIVE_PLACE_PROVINCE_NO AS jgssdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.NATIVE_PLACE_PROVINCE_NAME AS jgssmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.NATIVE_PLACE_COUNTY_NO AS jgqxdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.NATIVE_PLACE_COUNTY_NAME AS jgqxmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.ETHNIC_GROUP_NO AS mzdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.ETHNIC_GROUP_NAME AS mzmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.IDCARD_NO AS zjhm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.OCCUPATION_NO AS zydm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.OCCUPATION_NAME AS zymc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    COALESCE(pt.MARITAL_STATUS_NO, '0') AS hyzk, -- 首页患者婚姻状况编码；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    e.HOME_ADDRESS_DETAIL AS jzdz, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.HOME_ADDRESS_PROVINCE_NO AS jzdz_ssdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.HOME_ADDRESS_PROVINCE_NAME AS jzdz_ssmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.HOME_ADDRESS_CITY_NO AS jzdz_sqdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.HOME_ADDRESS_CITY_NAME AS jzdz_sqmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.HOME_ADDRESS_COUNTY_NO AS jzdz_xdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.HOME_ADDRESS_COUNTY_NAME AS jzdz_xmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.HOME_ADDRESS_STREET_NAME AS jzdz_xz, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    NULL AS jzdz_c, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS jzdz_mphm, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    e.HOME_PHONE AS xzzdh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.HOME_POSTAL_CODE AS xzzyb, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.REG_ADDR_DETAIL AS hkdz, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.REG_ADDR_PROVINCE_NO AS hkdz_ssdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.REG_ADDR_PROVINCE_NAME AS hkdz_ssmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.REG_ADDR_CITY_NO AS hkdz_sqdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.REG_ADDR_CITY_NAME AS hkdz_sqmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.REG_ADDR_COUNTY_NO AS hkdz_xdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.REG_ADDR_COUNTY_NAME AS hkdz_xmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.REG_ADDR_STREET_NAME AS hkdz_xz, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    NULL AS hkdz_c, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS hkdz_mphm, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    pt.REG_ADDR_POSTAL_CODE AS hkyb, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.COMPANY_NAME AS gzdw, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.WORK_ADDRESS_DETAIL AS dwdz, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.COMPANY_PHONE AS dwdh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.COMPANY_POSTAL_CODE AS dwyb, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.CONTACT_NAME AS lxrxm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.CONTACT_RELATIONSHIP_NO AS lxgxdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.CONTACT_RELATIONSHIP_NAME AS lxgxmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.CONTACT_ADDRESS_DETAIL AS lxrdz, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    e.CONTACT_PHONE AS lxrdh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    p.PHONE_NO AS lxdh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    s.DISCHARGE_TYPE_NO AS cyfsdm, -- 沿用已调试的主表业务字段；置信度:高
    s.DISCHARGE_TYPE_NAME AS cyfsmc, -- 沿用已调试的主表业务字段；置信度:高
    s.TCM_TREATMENT_TYPE_NO AS zllb, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    s.TCM_TREATMENT_TYPE_NAME AS zllbmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    s.ADMITTED_AT AS rysj, -- 沿用已调试的主表业务字段；置信度:高
    COALESCE(s.ADMITTED_WARD, 'UNKNOWN') AS rybf, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.ADMITTED_WARD, 'UNKNOWN') AS rybfmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    s.ADMITTED_DEPT_NO AS ryksdm, -- 沿用已调试的主表业务字段；置信度:高
    s.ADMITTED_DEPT_NAME AS ryksmc, -- 沿用已调试的主表业务字段；置信度:高
    COALESCE(s.ADMITTED_BED, '0') AS rych, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.ADMITTED_PATH_NO, '0') AS rytjdm, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.ADMITTED_PATH_NAME, N'UNKNOWN') AS rytjmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    e.DIAGNOSED_AT AS ryhqzrq, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    NULL AS zkcs, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS zzksdm, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS zzksmc, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS zkbqdm, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS zkbqmc, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS zkch, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS zksrq, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    s.DISCHARGED_AT AS cysj, -- 沿用已调试的主表业务字段；置信度:高
    COALESCE(s.DISCHARGED_WARD, 'UNKNOWN') AS cybf, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.DISCHARGED_WARD, 'UNKNOWN') AS cybfmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    s.DISCHARGED_DEPT_NO AS cyksdm, -- 沿用已调试的主表业务字段；置信度:高
    s.DISCHARGED_DEPT_NAME AS cyksmc, -- 沿用已调试的主表业务字段；置信度:高
    COALESCE(s.DISCHARGED_BED, '0') AS cych, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    s.ACTUAL_INPAT_DAYS AS zyts, -- 沿用已调试的主表业务字段；置信度:高
    od.DIAGNOSIS_NO AS mjzzddm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    od.DIAGNOSIS_NAME AS mjzzdmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    td.DIAGNOSIS_NO AS mjzzyzddm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    td.DIAGNOSIS_NAME AS mjzzyzdmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.TCM_CLINICAL_PATHWAY_NO AS sslclj, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.TCM_PRODUCT_NO AS syzyzj, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.USE_TCM_TREAT_EQUIP_NO AS syzyzlsb, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.USE_TCM_TREAT_TECH_NO AS syzyzljs, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.TCM_DIFF_TREAT_NO AS bzsh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    COALESCE(md.DIAGNOSIS_NO, '0') AS cyzyzddm, -- 临床诊断：类型1主要诊断，序号1；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    md.DIAGNOSIS_NAME AS cyzyzdmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    NULL AS cyqtzdmc, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS cyqtzddm, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    COALESCE(s.ADMITTED_AREA_DEPT_NO, '0') AS rybqdm, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.ADMITTED_AREA_DEPT_NAME, N'UNKNOWN') AS rybqmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    NULL AS sszdwbyydm, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS sszdwbyymc, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    q.TCM_CLI_DISCHG_DIAG_ACC_NO AS zymzzyzdfh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    q.TCM_ADM_DISCHG_DIAG_ACC_NO AS zyrycyzdfh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    q.INPAT_OUTPAT_DIAG_ACC_NO AS mzzyzdfh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    q.ADM_DISCHG_DIAG_ACC_NO AS rycyzdfh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    q.PREOP_POSTOP_DIAG_ACC_NO AS sqshzdfh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    q.CLI_PATHO_DIAG_ACC_NO AS lcblzdfh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    q.RADIA_PATHO_DIAG_ACC_NO AS fsblzdfh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.SINGLE_DISEASE_NO AS dbzgl, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.CLINICAL_PATHWAY_NO AS lcljgl, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.TRANSFUSION_REACTION_NO AS sxfy, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    NULL AS yygr, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS fjhzcss, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS zyqjgbw, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    tr.EMERGENCY_COUNT AS qjcs, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.EMERGENCY_COUNT_SUCCESS AS cgcs, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.CRITICAL_ILLNESS_NOTICE_NO AS wzbz, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.INTRACTABLE_CASE_NO AS ynbz, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.EMERGENCY_OCCURRENCE_NO AS jzbz, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pd.DIAGNOSIS_NO AS blzddm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pd.DIAGNOSIS_NAME AS blzdmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pd.PATHOLOGY_NO AS blh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    COALESCE(e.DRUG_ALLERGY_NO, '0') AS ywgmbz, -- 首页就诊药物过敏编码；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(e.DRUG_ALLERGEN, N'0') AS gmyw, -- 首页就诊过敏药物；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(q.AUTOPSY_NO, '0') AS swhzsjbz, -- 首页质控死亡患者尸检编码；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    pt.ABO_BLOOD_TYPE_NO AS aboxxdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.ABO_BLOOD_TYPE_NAME AS aboxx, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.RH_BLOOD_TYPE_NO AS rhdxxdm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    pt.RH_BLOOD_TYPE_NAME AS rhdxx, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    COALESCE(s.DIRECTOR_PHYSICIAN_NO, '0') AS zrysdm, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.DIRECTOR_PHYSICIAN_NAME, N'UNKNOWN') AS zrysmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    '0' AS fzrysdm, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    'UNKNOWN' AS fzrysmc, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    COALESCE(s.ATTENDING_DOCT_NO, '0') AS zzysdm, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.ATTENDING_DOCT_NAME, N'UNKNOWN') AS zzysmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.HOUSE_PHYSICIAN_NO, '0') AS zyysdm, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.HOUSE_PHYSICIAN_NAME, N'UNKNOWN') AS zyysmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.RESP_NURSE_NO, '0') AS zrhsdm, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.RESP_NURSE_NAME, N'UNKNOWN') AS zrhsmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    s.STUDYING_DOCT_NO AS jxysdm, -- 沿用已调试的主表业务字段；置信度:高
    s.STUDYING_DOCT_NAME AS jxysmc, -- 沿用已调试的主表业务字段；置信度:高
    s.INTERN_DOCT_NO AS sxysdm, -- 沿用已调试的主表业务字段；置信度:高
    s.INTERN_DOCT_NAME AS sxysmc, -- 沿用已调试的主表业务字段；置信度:高
    s.CODER_NO AS bmydm, -- 沿用已调试的主表业务字段；置信度:高
    COALESCE(s.CODER_NAME, N'0') AS bmyqm, -- 编码员签名按编码员姓名文本取值；非电子签名图像；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:中
    COALESCE(q.MA_QUALITY_NO, '0') AS bazldm, -- 首页质控病案质量编码；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(q.MA_QUALITY_NAME, N'UNKNOWN') AS bazlmc, -- 首页质控病案质量名称；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.QC_NURSE_NO, '0') AS zkhsdm, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.QC_NURSE_NAME, N'UNKNOWN') AS zkhsmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.QC_DOCTOR_NO, '0') AS zkysdm, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.QC_DOCTOR_NAME, N'UNKNOWN') AS zkysmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.QC_AT, TIMESTAMP '1900-01-01 00:00:00') AS zkrq, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.DISCHARGE_TYPE_NO, '0') AS lyfsdm, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.DISCHARGE_TYPE_NAME, N'UNKNOWN') AS lyfsmc, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(s.ACCEPT_HOSPITAL_NAME, s.DISCHARGE_ACCEPT_HOSPITAL) AS yzzynjsyljgmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    COALESCE(s.ACCEPT_COMMUNITY_NAME, s.DISCHARGE_ACCEPT_COMMUNITY) AS yzzsqnjsyljgmc, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    COALESCE(q.READM_PLAN_WITHIN_MONTH_NO, '0') AS cyzzybz, -- 首页质控出院31天内再住院计划编码；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    q.READMISSION_REASON AS cyzzymd, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.COMA_DAYS_AFTER_ADM AS ryhhmsjt, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.COMA_HRS_AFTER_ADM AS ryhhmsjh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.COMA_MINS_AFTER_ADM AS ryhhmsjm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.COMA_DAYS_BEFORE_ADM AS ryqhmsjt, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.COMA_HRS_BEFORE_ADM AS ryqhmsjh, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    tr.COMA_MINS_BEFORE_ADM AS ryqhmsjm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    COALESCE(c.TOTAL_COST, 0) AS zyzfy, -- MAHP_DMTS_COST.TOTAL_COST（总费用）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.CO_PAY_COST, 0) AS zyzfyzfje, -- MAHP_DMTS_COST.CO_PAY_COST（自付金额）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.SELF_PAY_COST, 0) AS zyzfyzfeije, -- MAHP_DMTS_COST.SELF_PAY_COST（自费金额）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.OTHER_PAY_COST, 0) AS zyzfyqtzhifje, -- MAHP_DMTS_COST.OTHER_PAY_COST（其他支付）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.MEDSVC_GENERAL_COST, 0) AS zhylfwf, -- MAHP_DMTS_COST.MEDSVC_GENERAL_COST（一般医疗服务费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    c.MEDSVC_TCM_DIFFTREAT_COST AS zhylzybzzf, -- MAHP_DMTS_COST.MEDSVC_TCM_DIFFTREAT_COST（中医辨证论治费）；WXP字段释义对应；置信度:高
    c.MEDSVC_TCM_DIFFTREAT_CONS_COST AS zhylzybzlzhzf, -- MAHP_DMTS_COST.MEDSVC_TCM_DIFFTREAT_CONS_COST（中医辨证论治会诊费）；WXP字段释义对应；置信度:高
    COALESCE(c.MEDSVC_GENERAL_TREATOPER_COST, 0) AS zhylzlczf, -- MAHP_DMTS_COST.MEDSVC_GENERAL_TREATOPER_COST（一般治疗操作费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.MEDSVC_NURSING_COST, 0) AS zhylhlf, -- MAHP_DMTS_COST.MEDSVC_NURSING_COST（护理费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.MEDSVC_OTHER_COST, 0) AS zhylqtf, -- MAHP_DMTS_COST.MEDSVC_OTHER_COST（综合医疗服务类其他费用）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.PATHOLOGY_DIAGNOSIS_COST, 0) AS blzdf, -- MAHP_DMTS_COST.PATHOLOGY_DIAGNOSIS_COST（病理诊断费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.CLINICAL_DIAGNOSIS_COST, 0) AS lczdf, -- MAHP_DMTS_COST.CLINICAL_DIAGNOSIS_COST（临床诊断项目费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.LABORATORY_DIAGNOSIS_COST, 0) AS syszdf, -- MAHP_DMTS_COST.LABORATORY_DIAGNOSIS_COST（实验室诊断费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.IMAGING_DIAGNOSIS_COST, 0) AS yxxzdf, -- MAHP_DMTS_COST.IMAGING_DIAGNOSIS_COST（影像学诊断费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.NONE_OPER_THERAPY_COST, 0) AS fsszlxmf, -- MAHP_DMTS_COST.NONE_OPER_THERAPY_COST（非手术治疗项目费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.CLINICAL_PHYSICAL_THERAPY_COST, 0) AS lcwlzlf, -- MAHP_DMTS_COST.CLINICAL_PHYSICAL_THERAPY_COST（临床物理治疗费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.OPER_THERAPY_COST, 0) AS sszlf, -- MAHP_DMTS_COST.OPER_THERAPY_COST（手术治疗费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.ANAESTHESIA_COST, 0) AS mzf, -- MAHP_DMTS_COST.ANAESTHESIA_COST（麻醉费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.OPERATION_COST, 0) AS ssf, -- MAHP_DMTS_COST.OPERATION_COST（手术费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.REHABILITATION_COST, 0) AS kff, -- MAHP_DMTS_COST.REHABILITATION_COST（康复费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    c.TCM_DIAGNOSIS_COST AS zyzdf, -- MAHP_DMTS_COST.TCM_DIAGNOSIS_COST（中医诊断费）；WXP字段释义对应；置信度:高
    COALESCE(c.TCM_TREATMENT_COST, 0) AS zyzlf, -- MAHP_DMTS_COST.TCM_TREATMENT_COST（中医治疗费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    c.TCM_EXTERNAL_TREATMENT_COST AS zywzf, -- MAHP_DMTS_COST.TCM_EXTERNAL_TREATMENT_COST（中医外治费）；WXP字段释义对应；置信度:高
    c.TCM_BONE_INJURY_COST AS zygsf, -- MAHP_DMTS_COST.TCM_BONE_INJURY_COST（中医骨伤费）；WXP字段释义对应；置信度:高
    c.TCM_ACUP_MOXI_COST AS zyzclf, -- MAHP_DMTS_COST.TCM_ACUP_MOXI_COST（中医针刺与灸法费）；WXP字段释义对应；置信度:高
    c.TCM_MASSAGE_COST AS zytnzlf, -- MAHP_DMTS_COST.TCM_MASSAGE_COST（中医推拿治疗费）；WXP字段释义对应；置信度:高
    c.TCM_ANORECTAL_TREATMENT_COST AS zygczlf, -- MAHP_DMTS_COST.TCM_ANORECTAL_TREATMENT_COST（中医肛肠治疗费）；WXP字段释义对应；置信度:高
    c.TCM_SPECIAL_TREATMENT_COST AS zytszlf, -- MAHP_DMTS_COST.TCM_SPECIAL_TREATMENT_COST（中医特殊治疗费）；WXP字段释义对应；置信度:高
    c.TCM_OTHER_COST AS zyqtf, -- MAHP_DMTS_COST.TCM_OTHER_COST（中医其他费）；WXP字段释义对应；置信度:高
    c.TCM_SPECIAL_PREPARATION_COST AS zytstpjgf, -- MAHP_DMTS_COST.TCM_SPECIAL_PREPARATION_COST（中医中药特殊调配加工费）；WXP字段释义对应；置信度:高
    c.TCM_DIFF_DIET_COST AS zybzssf, -- MAHP_DMTS_COST.TCM_DIFF_DIET_COST（中医辨证施膳费）；WXP字段释义对应；置信度:高
    COALESCE(c.WESTERN_MEDICINE_COST, 0) AS xyf, -- MAHP_DMTS_COST.WESTERN_MEDICINE_COST（西药费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.ANTIBIOTICS_COST, 0) AS kjywf, -- MAHP_DMTS_COST.ANTIBIOTICS_COST（抗菌药物费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.TCM_HERBAL_COST, 0) AS zcaoyf, -- MAHP_DMTS_COST.TCM_HERBAL_COST（中草药费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    c.TCM_PREPARATION_COST AS zcaozyzjf, -- MAHP_DMTS_COST.TCM_PREPARATION_COST（中药制剂费）；WXP字段释义对应；置信度:高
    COALESCE(c.TCM_PATENT_MEDICINE_COST, 0) AS zchengyf, -- MAHP_DMTS_COST.TCM_PATENT_MEDICINE_COST（中成药费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.ALBUMIN_COST, 0) AS bdblzpf, -- MAHP_DMTS_COST.ALBUMIN_COST（白蛋白类制品费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.COAGULATION_FACTOR_COST, 0) AS nxyzlzpf, -- MAHP_DMTS_COST.COAGULATION_FACTOR_COST（凝血因子类制品费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.GLOBULIN_COST, 0) AS qdblzpf, -- MAHP_DMTS_COST.GLOBULIN_COST（球蛋白制品费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.CELL_FACTOR_COST, 0) AS xbyzlzpf, -- MAHP_DMTS_COST.CELL_FACTOR_COST（细胞因子类制品费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.BLOOD_COST, 0) AS xf, -- MAHP_DMTS_COST.BLOOD_COST（血费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.EXAMINATION_MATERIAL_COST, 0) AS jcyclf, -- MAHP_DMTS_COST.EXAMINATION_MATERIAL_COST（检查用一次性医用材料费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.OPERATION_MATERIAL_COST, 0) AS ssyclf, -- MAHP_DMTS_COST.OPERATION_MATERIAL_COST（手术用一次性医用材料费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.TREATMENT_MATERIAL_COST, 0) AS zlyclf, -- MAHP_DMTS_COST.TREATMENT_MATERIAL_COST（治疗用一次性医用材料费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    COALESCE(c.OTHER_COST, 0) AS qtf, -- MAHP_DMTS_COST.OTHER_COST（其他费）；WXP字段释义对应；[DEFAULT_IF_NULL: 仅源值缺失时默认0，待补录确认]；置信度:高
    '0' AS syshzt, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS jlzt, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS sjzt, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    'WIN60' AS sys_id, -- 约定系统固定标识；置信度:高
    s.MODIFIED_AT AS gxrq, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    s.CREATED_AT AS jlscsj, -- 沿用已调试的主表业务字段；置信度:高
    s.MAHP_DMTS_ID AS lsnid, -- 沿用已调试的主表业务字段；置信度:高
    '0' AS fyqzss, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS ycfbz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS fmbz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    CAST(COALESCE(tr.IN_HOSP_CONSULT_COUNT, 0) + COALESCE(tr.OUT_HOSP_CONSULT_COUNT, 0) AS VARCHAR(64)) AS hzcs, -- 院内会诊次数加外院会诊次数；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:中
    '0' AS zlfq, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS fmfs, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS byxjcsjbz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS yfxkjysybz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS zlxkjysybz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS xzkjywbz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS tskjywbz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS wssqswbz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    0 AS kjywsyqd, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS fsddzcbz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS ddzcshcd, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS yyxqxbz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    '0' AS yyxywccsbz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    NULL AS isnew, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    TO_CHAR(s.MODIFIED_AT, 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    NULL AS timetempstr, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    s.CREATED_AT AS createtime, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    CAST(s.IS_DEL AS VARCHAR(64)) AS isdelete, -- 沿用已调试的主表业务字段；置信度:高
    NULL AS timetempstr_cdc, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    COALESCE(e.CASE_CLASSIFICATION_NAME, N'UNKNOWN') AS blfxmc, -- 首页就诊病例分型名称；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    COALESCE(e.CASE_CLASSIFICATION_NO, '0') AS blfxdm, -- 首页就诊病例分型编码；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    s.DISCHARGED_AREA_DEPT_NO AS cybqdm, -- 沿用已调试的主表业务字段；置信度:高
    s.DISCHARGED_AREA_DEPT_NAME AS cybqmc, -- 沿用已调试的主表业务字段；置信度:高
    s.ADMITTED_AREA_DEPT_NO AS bqdm, -- 沿用已调试的主表业务字段；置信度:高
    s.ADMITTED_AREA_DEPT_NAME AS bqmc, -- 沿用已调试的主表业务字段；置信度:高
    COALESCE(s.MAHP_STATUS_NO, '0') AS bazt, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    s.INPUTER_AT AS czsj, -- 沿用已调试的主表业务字段；置信度:高
    s.INPUTER_NO AS czrydm, -- 沿用已调试的主表业务字段；置信度:高
    s.INPUTER_NAME AS czrymc, -- 沿用已调试的主表业务字段；置信度:高
    NULL AS zljg, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS hxb, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS hxbdw, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS xxb, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS xxbdw, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS xjsl, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS xjdw, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS qxsl, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS qxdw, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS qtsxl, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS qtsxldw, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    CAST(tr.VENTIL_USED_DAYS * 24 + tr.VENTIL_USED_HOURS AS VARCHAR(16)) AS hxjsysj, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    NULL AS zdyj, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS fhcd, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS zjlb, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    NULL AS rjssbz, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；暂置NULL，待确认；置信度:未匹配
    0 AS ychxjsysj, -- [UNMATCHED] 未找到可确认来源或枚举/单位口径；[DEFAULT_VALUE] 临时默认值，待业务确认；置信度:未匹配
    COALESCE(s.PATIENT_CONDITION_CODE, 0) AS ryqk, -- 沿用已调试的主表业务字段；[DEFAULT_IF_NULL: 来源空值使用临时默认值，待确认]；置信度:高
    ad.DIAGNOSIS_NO AS ryzdbm, -- 已核实来源表字段及WXP业务含义对应；置信度:高
    ad.DIAGNOSIS_NAME AS ryzdmc -- 已核实来源表字段及WXP业务含义对应；置信度:高
FROM WINDBA.MAHP_DMTS_MAIN s
LEFT JOIN WINDBA.MAHP_DMTS_COST c
    ON c.MAHP_DMTS_ID = s.MAHP_DMTS_ID AND c.HOSPITAL_SOID = s.HOSPITAL_SOID AND c.IS_DEL = 0
LEFT JOIN WINDBA.MAHP_DMTS_PATIENT pt
    ON pt.MAHP_DMTS_ID = s.MAHP_DMTS_ID AND pt.HOSPITAL_SOID = s.HOSPITAL_SOID AND pt.IS_DEL = 0
LEFT JOIN WINDBA.MAHP_DMTS_ENCOUNTER e
    ON e.MAHP_DMTS_ID = s.MAHP_DMTS_ID AND e.HOSPITAL_SOID = s.HOSPITAL_SOID AND e.IS_DEL = 0
LEFT JOIN WINDBA.MAHP_DMTS_QC q
    ON q.MAHP_DMTS_ID = s.MAHP_DMTS_ID AND q.HOSPITAL_SOID = s.HOSPITAL_SOID AND q.IS_DEL = 0
LEFT JOIN WINDBA.MAHP_DMTS_TREATMENT tr
    ON tr.MAHP_DMTS_ID = s.MAHP_DMTS_ID AND tr.HOSPITAL_SOID = s.HOSPITAL_SOID AND tr.IS_DEL = 0
LEFT JOIN WINDBA.PERSON p
    ON p.PERSON_ID = s.PERSON_ID AND p.HOSPITAL_SOID = s.HOSPITAL_SOID
LEFT JOIN WINDBA.ORGANIZATION o ON o.ORG_ID = s.HOSPITAL_SOID AND o.IS_DEL = 0
LEFT JOIN WINDBA.MAHP_DMTS_CLINICAL_DIAGNOSIS md
    ON md.MAHP_DMTS_ID = s.MAHP_DMTS_ID AND md.HOSPITAL_SOID = s.HOSPITAL_SOID
    AND md.DIAGNOSIS_TYPE_NO = '1' AND md.SEQ_NO = 1 AND md.IS_DEL = 0
LEFT JOIN WINDBA.MAHP_DMTS_CLINICAL_DIAGNOSIS od
    ON od.MAHP_DMTS_ID = s.MAHP_DMTS_ID AND od.HOSPITAL_SOID = s.HOSPITAL_SOID
    AND od.DIAGNOSIS_TYPE_NO = '5' AND od.SEQ_NO = 1 AND od.IS_DEL = 0
LEFT JOIN WINDBA.MAHP_DMTS_CLINICAL_DIAGNOSIS ad
    ON ad.MAHP_DMTS_ID = s.MAHP_DMTS_ID AND ad.HOSPITAL_SOID = s.HOSPITAL_SOID
    AND ad.DIAGNOSIS_TYPE_NO = '6' AND ad.SEQ_NO = 1 AND ad.IS_DEL = 0
LEFT JOIN WINDBA.MAHP_DMTS_CLINICAL_DIAGNOSIS td
    ON td.MAHP_DMTS_ID = s.MAHP_DMTS_ID AND td.HOSPITAL_SOID = s.HOSPITAL_SOID
    AND td.DIAGNOSIS_TYPE_NO = '12' AND td.SEQ_NO = 1 AND td.IS_DEL = 0
LEFT JOIN WINDBA.MAHP_DMTS_CLINICAL_DIAGNOSIS pd
    ON pd.MAHP_DMTS_ID = s.MAHP_DMTS_ID AND pd.HOSPITAL_SOID = s.HOSPITAL_SOID
    AND pd.DIAGNOSIS_TYPE_NO = '4' AND pd.SEQ_NO = 1 AND pd.IS_DEL = 0
WHERE s.MODIFIED_AT BETWEEN ${lowerbound} AND ${upperbound}
