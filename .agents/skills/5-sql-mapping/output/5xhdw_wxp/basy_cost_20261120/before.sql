-- TARGET_TABLE: DC_BA_DAT_BASY
-- 映射率：22.0%（已匹配 63/287，未匹配 224）
-- 主源表：WINDBA.MAHP_DMTS_MAIN s
-- 关联：无；每条病案首页一行
-- 已按要求直接使用源字段；目标长度和数值精度待运行验证
SELECT
    s.MAHP_DMTS_ID AS id, -- MAHP_DMTS_MAIN.MAHP_DMTS_ID 业务字段对应；类型兼容; 置信度:中
    CAST(s.ENCOUNTER_ID AS VARCHAR(64)) AS jzlsh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    CAST(s.HOSPITAL_SOID AS VARCHAR(64)) AS yljgdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    'UNKNOWN' AS yljgmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS jzlb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    s.IMRN AS zyhm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS mzh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CAST(s.PERSON_ID AS VARCHAR(64)) AS patid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS cardno, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    s.FULL_NAME AS hzxm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.MAHP_NO AS bah, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    CAST(s.MAHP_DMTS_ID AS VARCHAR(64)) AS basyid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    COALESCE(s.PAYMENT_METHOD_NO, '0') AS ylfffsdm, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.PAYMENT_METHOD_NAME, N'UNKNOWN') AS ylfffsmc, -- 来源字段优先；空值使用临时默认值，待业务确认
    NULL AS jkkh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS brly, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    s.INPATIENT_COUNT AS zycs, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    COALESCE(CAST(p.GENDER_CODE AS VARCHAR(64)), '0') AS xbdm, -- 来源表字段优先；空值用临时默认值，待业务确认
    COALESCE(p.GENDER, 'UNKNOWN') AS xbmc, -- 来源表字段优先；空值用临时默认值，待业务确认
    COALESCE(p.BIRTH_DATE, TIMESTAMP '1900-01-01 00:00:00') AS csrq, -- 来源表字段优先；空值用临时默认值，待业务确认
    NULL AS brnl, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS nl_baby, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS gjdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS gjmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xsecstz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xserytz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS csdz_ssdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS csdz_ssmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS csdz_sqdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS csdz_sqmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS csdz_xdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS csdz_xmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jgssdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jgssmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jgqxdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jgqxmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mzdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mzmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zjhm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zydm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zymc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    '0' AS hyzk, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    NULL AS jzdz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzdz_ssdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzdz_ssmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzdz_sqdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzdz_sqmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzdz_xdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzdz_xmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzdz_xz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzdz_c, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzdz_mphm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xzzdh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xzzyb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdz_ssdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdz_ssmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdz_sqdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdz_sqmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdz_xdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdz_xmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdz_xz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdz_c, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdz_mphm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkyb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS gzdw, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dwdz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dwdh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dwyb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lxrxm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lxgxdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lxgxmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lxrdz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lxrdh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lxdh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    s.DISCHARGE_TYPE_NO AS cyfsdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.DISCHARGE_TYPE_NAME AS cyfsmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS zllb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zllbmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    s.ADMITTED_AT AS rysj, -- MAHP_DMTS_MAIN.ADMITTED_AT 业务字段对应；类型兼容; 置信度:中
    COALESCE(s.ADMITTED_WARD, 'UNKNOWN') AS rybf, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.ADMITTED_WARD, 'UNKNOWN') AS rybfmc, -- 来源表字段优先；空值用临时默认值，待业务确认
    s.ADMITTED_DEPT_NO AS ryksdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.ADMITTED_DEPT_NAME AS ryksmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    COALESCE(s.ADMITTED_BED, '0') AS rych, -- 来源表字段优先；空值用临时默认值，待业务确认
    COALESCE(s.ADMITTED_PATH_NO, '0') AS rytjdm, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.ADMITTED_PATH_NAME, N'UNKNOWN') AS rytjmc, -- 来源字段优先；空值使用临时默认值，待业务确认
    NULL AS ryhqzrq, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zkcs, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zzksdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zzksmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zkbqdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zkbqmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zkch, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zksrq, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    s.DISCHARGED_AT AS cysj, -- MAHP_DMTS_MAIN.DISCHARGED_AT 业务字段对应；类型兼容; 置信度:中
    COALESCE(s.DISCHARGED_WARD, 'UNKNOWN') AS cybf, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.DISCHARGED_WARD, 'UNKNOWN') AS cybfmc, -- 来源表字段优先；空值用临时默认值，待业务确认
    s.DISCHARGED_DEPT_NO AS cyksdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.DISCHARGED_DEPT_NAME AS cyksmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    COALESCE(s.DISCHARGED_BED, '0') AS cych, -- 来源表字段优先；空值用临时默认值，待业务确认
    s.ACTUAL_INPAT_DAYS AS zyts, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS mjzzddm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mjzzdmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mjzzyzddm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mjzzyzdmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sslclj, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS syzyzj, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS syzyzlsb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS syzyzljs, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS bzsh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    '0' AS cyzyzddm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    NULL AS cyzyzdmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cyqtzdmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cyqtzddm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    COALESCE(s.ADMITTED_AREA_DEPT_NO, '0') AS rybqdm, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.ADMITTED_AREA_DEPT_NAME, N'UNKNOWN') AS rybqmc, -- 来源字段优先；空值使用临时默认值，待业务确认
    NULL AS sszdwbyydm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sszdwbyymc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zymzzyzdfh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyrycyzdfh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mzzyzdfh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS rycyzdfh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sqshzdfh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lcblzdfh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS fsblzdfh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dbzgl, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lcljgl, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sxfy, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yygr, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS fjhzcss, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyqjgbw, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS qjcs, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cgcs, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS wzbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ynbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS blzddm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS blzdmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS blh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    '0' AS ywgmbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS gmyw, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS swhzsjbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    NULL AS aboxxdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS aboxx, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS rhdxxdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS rhdxx, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    COALESCE(s.DIRECTOR_PHYSICIAN_NO, '0') AS zrysdm, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.DIRECTOR_PHYSICIAN_NAME, N'UNKNOWN') AS zrysmc, -- 来源字段优先；空值使用临时默认值，待业务确认
    '0' AS fzrysdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    'UNKNOWN' AS fzrysmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    COALESCE(s.ATTENDING_DOCT_NO, '0') AS zzysdm, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.ATTENDING_DOCT_NAME, N'UNKNOWN') AS zzysmc, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.HOUSE_PHYSICIAN_NO, '0') AS zyysdm, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.HOUSE_PHYSICIAN_NAME, N'UNKNOWN') AS zyysmc, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.RESP_NURSE_NO, '0') AS zrhsdm, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.RESP_NURSE_NAME, N'UNKNOWN') AS zrhsmc, -- 来源字段优先；空值使用临时默认值，待业务确认
    s.STUDYING_DOCT_NO AS jxysdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.STUDYING_DOCT_NAME AS jxysmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.INTERN_DOCT_NO AS sxysdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.INTERN_DOCT_NAME AS sxysmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.CODER_NO AS bmydm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    '0' AS bmyqm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS bazldm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    'UNKNOWN' AS bazlmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    COALESCE(s.QC_NURSE_NO, '0') AS zkhsdm, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.QC_NURSE_NAME, N'UNKNOWN') AS zkhsmc, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.QC_DOCTOR_NO, '0') AS zkysdm, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.QC_DOCTOR_NAME, N'UNKNOWN') AS zkysmc, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.QC_AT, TIMESTAMP '1900-01-01 00:00:00') AS zkrq, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.DISCHARGE_TYPE_NO, '0') AS lyfsdm, -- 来源字段优先；空值使用临时默认值，待业务确认
    COALESCE(s.DISCHARGE_TYPE_NAME, N'UNKNOWN') AS lyfsmc, -- 来源字段优先；空值使用临时默认值，待业务确认
    NULL AS yzzynjsyljgmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yzzsqnjsyljgmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    '0' AS cyzzybz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    NULL AS cyzzymd, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryhhmsjt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryhhmsjh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryhhmsjm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryqhmsjt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryqhmsjh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryqhmsjm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    0 AS zyzfy, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS zyzfyzfje, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS zyzfyzfeije, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS zyzfyqtzhifje, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS zhylfwf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    NULL AS zhylzybzzf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zhylzybzlzhzf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    0 AS zhylzlczf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS zhylhlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS zhylqtf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS blzdf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS lczdf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS syszdf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS yxxzdf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS fsszlxmf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS lcwlzlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS sszlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS mzf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS ssf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS kff, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    NULL AS zyzdf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    0 AS zyzlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    NULL AS zywzf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zygsf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyzclf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zytnzlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zygczlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zytszlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyqtf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zytstpjgf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zybzssf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    0 AS xyf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS kjywf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS zcaoyf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    NULL AS zcaozyzjf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    0 AS zchengyf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS bdblzpf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS nxyzlzpf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS qdblzpf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS xbyzlzpf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS xf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS jcyclf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS ssyclf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS zlyclf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS qtf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS syshzt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS jlzt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS sjzt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    s.MODIFIED_AT AS gxrq, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    s.CREATED_AT AS jlscsj, -- MAHP_DMTS_MAIN.CREATED_AT 业务字段对应；类型兼容; 置信度:中
    s.MAHP_DMTS_ID AS lsnid, -- MAHP_DMTS_MAIN.MAHP_DMTS_ID 业务字段对应；类型兼容; 置信度:中
    '0' AS fyqzss, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS ycfbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS fmbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS hzcs, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS zlfq, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS fmfs, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS byxjcsjbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS yfxkjysybz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS zlxkjysybz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS xzkjywbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS tskjywbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS wssqswbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    0 AS kjywsyqd, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS fsddzcbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS ddzcshcd, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS yyxqxbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS yyxywccsbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    NULL AS isnew, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    TO_CHAR(s.MODIFIED_AT, 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    NULL AS timetempstr, -- 来源时间戳与目标varbinary不兼容；暂置NULL，待二进制来源确认
    s.CREATED_AT AS createtime, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    CAST(s.IS_DEL AS VARCHAR(64)) AS isdelete, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS timetempstr_cdc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    'UNKNOWN' AS blfxmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    '0' AS blfxdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    s.DISCHARGED_AREA_DEPT_NO AS cybqdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.DISCHARGED_AREA_DEPT_NAME AS cybqmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.ADMITTED_AREA_DEPT_NO AS bqdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.ADMITTED_AREA_DEPT_NAME AS bqmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    COALESCE(s.MAHP_STATUS_NO, '0') AS bazt, -- 来源字段优先；空值使用临时默认值，待业务确认
    s.INPUTER_AT AS czsj, -- MAHP_DMTS_MAIN.INPUTER_AT 业务字段对应；类型兼容; 置信度:中
    s.INPUTER_NO AS czrydm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s.INPUTER_NAME AS czrymc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS zljg, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hxb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hxbdw, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xxb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xxbdw, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xjsl, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xjdw, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS qxsl, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS qxdw, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS qtsxl, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS qtsxldw, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hxjsysj, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zdyj, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS fhcd, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zjlb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS rjssbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    0 AS ychxjsysj, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配 | 临时默认值，来源未匹配，待业务确认
    COALESCE(s.PATIENT_CONDITION_CODE, 0) AS ryqk, -- 来源字段优先；空值使用临时默认值，待业务确认
    NULL AS ryzdbm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryzdmc -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
FROM WINDBA.MAHP_DMTS_MAIN s
LEFT JOIN WINDBA.PERSON p ON p.PERSON_ID = s.PERSON_ID
    AND p.HOSPITAL_SOID = s.HOSPITAL_SOID
WHERE s.MODIFIED_AT BETWEEN ${lowerbound} AND ${upperbound}
