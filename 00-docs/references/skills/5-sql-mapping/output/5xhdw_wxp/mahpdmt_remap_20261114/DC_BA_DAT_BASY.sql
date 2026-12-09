-- TARGET_TABLE: DC_BA_DAT_BASY
-- 映射率：22.0%（已匹配 63/287，未匹配 224）
-- 主源表：WINDBA.MAHP_DMTS_MAIN s
-- 关联：无；每条病案首页一行
-- 当前调度未配置增量边界参数；数字键超出目标精度置空，不截断
SELECT
    s."MAHP_DMTS_ID" AS id, -- MAHP_DMTS_MAIN.MAHP_DMTS_ID 业务字段对应；类型兼容; 置信度:中
    CASE WHEN LENGTH(TO_CHAR(s."ENCOUNTER_ID")) <= 64 THEN TO_CHAR(s."ENCOUNTER_ID") END AS jzlsh, -- MAHP_DMTS_MAIN.ENCOUNTER_ID 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(TO_CHAR(s."HOSPITAL_SOID")) <= 32 THEN TO_CHAR(s."HOSPITAL_SOID") END AS yljgdm, -- MAHP_DMTS_MAIN.HOSPITAL_SOID 业务字段对应；超长置空; 置信度:中
    NULL AS yljgmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzlb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."IMRN") <= 64 THEN s."IMRN" END AS zyhm, -- MAHP_DMTS_MAIN.IMRN 业务字段对应；超长置空; 置信度:中
    NULL AS mzh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(TO_CHAR(s."PERSON_ID")) <= 64 THEN TO_CHAR(s."PERSON_ID") END AS patid, -- MAHP_DMTS_MAIN.PERSON_ID 业务字段对应；超长置空; 置信度:中
    NULL AS cardno, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."FULL_NAME") <= 128 THEN s."FULL_NAME" END AS hzxm, -- MAHP_DMTS_MAIN.FULL_NAME 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."MAHP_NO") <= 64 THEN s."MAHP_NO" END AS bah, -- MAHP_DMTS_MAIN.MAHP_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(TO_CHAR(s."MAHP_DMTS_ID")) <= 64 THEN TO_CHAR(s."MAHP_DMTS_ID") END AS basyid, -- MAHP_DMTS_MAIN.MAHP_DMTS_ID 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."PAYMENT_METHOD_NO") <= 32 THEN s."PAYMENT_METHOD_NO" END AS ylfffsdm, -- MAHP_DMTS_MAIN.PAYMENT_METHOD_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."PAYMENT_METHOD_NAME") <= 64 THEN s."PAYMENT_METHOD_NAME" END AS ylfffsmc, -- MAHP_DMTS_MAIN.PAYMENT_METHOD_NAME 业务字段对应；超长置空; 置信度:中
    NULL AS jkkh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS brly, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN s."INPATIENT_COUNT" BETWEEN 0 AND 9999999999 THEN s."INPATIENT_COUNT" END AS zycs, -- MAHP_DMTS_MAIN.INPATIENT_COUNT 业务字段对应；超出目标 INTEGER(10) 置空; 置信度:中
    NULL AS xbdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xbmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS csrq, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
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
    NULL AS hyzk, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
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
    CASE WHEN LENGTH(s."DISCHARGE_TYPE_NO") <= 16 THEN s."DISCHARGE_TYPE_NO" END AS cyfsdm, -- MAHP_DMTS_MAIN.DISCHARGE_TYPE_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."DISCHARGE_TYPE_NAME") <= 128 THEN s."DISCHARGE_TYPE_NAME" END AS cyfsmc, -- MAHP_DMTS_MAIN.DISCHARGE_TYPE_NAME 业务字段对应；超长置空; 置信度:中
    NULL AS zllb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zllbmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    s."ADMITTED_AT" AS rysj, -- MAHP_DMTS_MAIN.ADMITTED_AT 业务字段对应；类型兼容; 置信度:中
    CASE WHEN LENGTH(s."ADMITTED_WARD") <= 32 THEN s."ADMITTED_WARD" END AS rybf, -- MAHP_DMTS_MAIN.ADMITTED_WARD 业务字段对应；超长置空; 置信度:中
    NULL AS rybfmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."ADMITTED_DEPT_NO") <= 8000 THEN s."ADMITTED_DEPT_NO" END AS ryksdm, -- MAHP_DMTS_MAIN.ADMITTED_DEPT_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ADMITTED_DEPT_NAME") <= 64 THEN s."ADMITTED_DEPT_NAME" END AS ryksmc, -- MAHP_DMTS_MAIN.ADMITTED_DEPT_NAME 业务字段对应；超长置空; 置信度:中
    NULL AS rych, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."ADMITTED_PATH_NO") <= 32 THEN s."ADMITTED_PATH_NO" END AS rytjdm, -- MAHP_DMTS_MAIN.ADMITTED_PATH_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ADMITTED_PATH_NAME") <= 64 THEN s."ADMITTED_PATH_NAME" END AS rytjmc, -- MAHP_DMTS_MAIN.ADMITTED_PATH_NAME 业务字段对应；超长置空; 置信度:中
    NULL AS ryhqzrq, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zkcs, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zzksdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zzksmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zkbqdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zkbqmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zkch, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zksrq, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    s."DISCHARGED_AT" AS cysj, -- MAHP_DMTS_MAIN.DISCHARGED_AT 业务字段对应；类型兼容; 置信度:中
    CASE WHEN LENGTH(s."DISCHARGED_WARD") <= 32 THEN s."DISCHARGED_WARD" END AS cybf, -- MAHP_DMTS_MAIN.DISCHARGED_WARD 业务字段对应；超长置空; 置信度:中
    NULL AS cybfmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."DISCHARGED_DEPT_NO") <= 8000 THEN s."DISCHARGED_DEPT_NO" END AS cyksdm, -- MAHP_DMTS_MAIN.DISCHARGED_DEPT_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."DISCHARGED_DEPT_NAME") <= 64 THEN s."DISCHARGED_DEPT_NAME" END AS cyksmc, -- MAHP_DMTS_MAIN.DISCHARGED_DEPT_NAME 业务字段对应；超长置空; 置信度:中
    NULL AS cych, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN s."ACTUAL_INPAT_DAYS" BETWEEN 0 AND 9999999999 THEN s."ACTUAL_INPAT_DAYS" END AS zyts, -- MAHP_DMTS_MAIN.ACTUAL_INPAT_DAYS 业务字段对应；超出目标 INTEGER(10) 置空; 置信度:中
    NULL AS mjzzddm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mjzzdmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mjzzyzddm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mjzzyzdmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sslclj, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS syzyzj, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS syzyzlsb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS syzyzljs, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS bzsh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cyzyzddm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cyzyzdmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cyqtzdmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cyqtzddm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."ADMITTED_AREA_DEPT_NO") <= 32 THEN s."ADMITTED_AREA_DEPT_NO" END AS rybqdm, -- MAHP_DMTS_MAIN.ADMITTED_AREA_DEPT_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ADMITTED_AREA_DEPT_NAME") <= 1000 THEN s."ADMITTED_AREA_DEPT_NAME" END AS rybqmc, -- MAHP_DMTS_MAIN.ADMITTED_AREA_DEPT_NAME 业务字段对应；超长置空; 置信度:中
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
    NULL AS ywgmbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS gmyw, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS swhzsjbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS aboxxdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS aboxx, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS rhdxxdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS rhdxx, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."DIRECTOR_PHYSICIAN_NO") <= 32 THEN s."DIRECTOR_PHYSICIAN_NO" END AS zrysdm, -- MAHP_DMTS_MAIN.DIRECTOR_PHYSICIAN_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."DIRECTOR_PHYSICIAN_NAME") <= 64 THEN s."DIRECTOR_PHYSICIAN_NAME" END AS zrysmc, -- MAHP_DMTS_MAIN.DIRECTOR_PHYSICIAN_NAME 业务字段对应；超长置空; 置信度:中
    NULL AS fzrysdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS fzrysmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."ATTENDING_DOCT_NO") <= 32 THEN s."ATTENDING_DOCT_NO" END AS zzysdm, -- MAHP_DMTS_MAIN.ATTENDING_DOCT_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ATTENDING_DOCT_NAME") <= 64 THEN s."ATTENDING_DOCT_NAME" END AS zzysmc, -- MAHP_DMTS_MAIN.ATTENDING_DOCT_NAME 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."HOUSE_PHYSICIAN_NO") <= 32 THEN s."HOUSE_PHYSICIAN_NO" END AS zyysdm, -- MAHP_DMTS_MAIN.HOUSE_PHYSICIAN_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."HOUSE_PHYSICIAN_NAME") <= 64 THEN s."HOUSE_PHYSICIAN_NAME" END AS zyysmc, -- MAHP_DMTS_MAIN.HOUSE_PHYSICIAN_NAME 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."RESP_NURSE_NO") <= 32 THEN s."RESP_NURSE_NO" END AS zrhsdm, -- MAHP_DMTS_MAIN.RESP_NURSE_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."RESP_NURSE_NAME") <= 64 THEN s."RESP_NURSE_NAME" END AS zrhsmc, -- MAHP_DMTS_MAIN.RESP_NURSE_NAME 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."STUDYING_DOCT_NO") <= 32 THEN s."STUDYING_DOCT_NO" END AS jxysdm, -- MAHP_DMTS_MAIN.STUDYING_DOCT_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."STUDYING_DOCT_NAME") <= 64 THEN s."STUDYING_DOCT_NAME" END AS jxysmc, -- MAHP_DMTS_MAIN.STUDYING_DOCT_NAME 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."INTERN_DOCT_NO") <= 32 THEN s."INTERN_DOCT_NO" END AS sxysdm, -- MAHP_DMTS_MAIN.INTERN_DOCT_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."INTERN_DOCT_NAME") <= 64 THEN s."INTERN_DOCT_NAME" END AS sxysmc, -- MAHP_DMTS_MAIN.INTERN_DOCT_NAME 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."CODER_NO") <= 32 THEN s."CODER_NO" END AS bmydm, -- MAHP_DMTS_MAIN.CODER_NO 业务字段对应；超长置空; 置信度:中
    NULL AS bmyqm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS bazldm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS bazlmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."QC_NURSE_NO") <= 32 THEN s."QC_NURSE_NO" END AS zkhsdm, -- MAHP_DMTS_MAIN.QC_NURSE_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."QC_NURSE_NAME") <= 64 THEN s."QC_NURSE_NAME" END AS zkhsmc, -- MAHP_DMTS_MAIN.QC_NURSE_NAME 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."QC_DOCTOR_NO") <= 32 THEN s."QC_DOCTOR_NO" END AS zkysdm, -- MAHP_DMTS_MAIN.QC_DOCTOR_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."QC_DOCTOR_NAME") <= 64 THEN s."QC_DOCTOR_NAME" END AS zkysmc, -- MAHP_DMTS_MAIN.QC_DOCTOR_NAME 业务字段对应；超长置空; 置信度:中
    s."QC_AT" AS zkrq, -- MAHP_DMTS_MAIN.QC_AT 业务字段对应；类型兼容; 置信度:中
    CASE WHEN LENGTH(s."DISCHARGE_TYPE_NO") <= 32 THEN s."DISCHARGE_TYPE_NO" END AS lyfsdm, -- MAHP_DMTS_MAIN.DISCHARGE_TYPE_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."DISCHARGE_TYPE_NAME") <= 64 THEN s."DISCHARGE_TYPE_NAME" END AS lyfsmc, -- MAHP_DMTS_MAIN.DISCHARGE_TYPE_NAME 业务字段对应；超长置空; 置信度:中
    NULL AS yzzynjsyljgmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yzzsqnjsyljgmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cyzzybz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cyzzymd, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryhhmsjt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryhhmsjh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryhhmsjm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryqhmsjt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryqhmsjh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryqhmsjm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyzfy, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyzfyzfje, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyzfyzfeije, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyzfyqtzhifje, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zhylfwf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zhylzybzzf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zhylzybzlzhzf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zhylzlczf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zhylhlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zhylqtf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS blzdf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lczdf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS syszdf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yxxzdf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS fsszlxmf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lcwlzlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sszlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mzf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ssf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS kff, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyzdf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyzlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zywzf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zygsf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyzclf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zytnzlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zygczlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zytszlf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zyqtf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zytstpjgf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zybzssf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xyf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS kjywf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zcaoyf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zcaozyzjf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zchengyf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS bdblzpf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS nxyzlzpf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS qdblzpf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xbyzlzpf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jcyclf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ssyclf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zlyclf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS qtf, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS syshzt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jlzt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sjzt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    s."MODIFIED_AT" AS gxrq, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    s."CREATED_AT" AS jlscsj, -- MAHP_DMTS_MAIN.CREATED_AT 业务字段对应；类型兼容; 置信度:中
    s."MAHP_DMTS_ID" AS lsnid, -- MAHP_DMTS_MAIN.MAHP_DMTS_ID 业务字段对应；类型兼容; 置信度:中
    NULL AS fyqzss, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ycfbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS fmbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hzcs, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zlfq, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS fmfs, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS byxjcsjbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yfxkjysybz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zlxkjysybz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS xzkjywbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS tskjywbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS wssqswbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS kjywsyqd, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS fsddzcbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ddzcshcd, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yyxqxbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yyxywccsbz, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS isnew, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    TO_CHAR(s."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    s."CREATED_AT" AS timetempstr, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:低
    s."CREATED_AT" AS createtime, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    CASE WHEN LENGTH(TO_CHAR(s."IS_DEL")) <= 8 THEN TO_CHAR(s."IS_DEL") END AS isdelete, -- MAHP_DMTS_MAIN.IS_DEL 业务字段对应；超长置空; 置信度:中
    NULL AS timetempstr_cdc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS blfxmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS blfxdm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."DISCHARGED_AREA_DEPT_NO") <= 32 THEN s."DISCHARGED_AREA_DEPT_NO" END AS cybqdm, -- MAHP_DMTS_MAIN.DISCHARGED_AREA_DEPT_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."DISCHARGED_AREA_DEPT_NAME") <= 64 THEN s."DISCHARGED_AREA_DEPT_NAME" END AS cybqmc, -- MAHP_DMTS_MAIN.DISCHARGED_AREA_DEPT_NAME 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ADMITTED_AREA_DEPT_NO") <= 32 THEN s."ADMITTED_AREA_DEPT_NO" END AS bqdm, -- MAHP_DMTS_MAIN.ADMITTED_AREA_DEPT_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ADMITTED_AREA_DEPT_NAME") <= 64 THEN s."ADMITTED_AREA_DEPT_NAME" END AS bqmc, -- MAHP_DMTS_MAIN.ADMITTED_AREA_DEPT_NAME 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."MAHP_STATUS_NO") <= 10 THEN s."MAHP_STATUS_NO" END AS bazt, -- MAHP_DMTS_MAIN.MAHP_STATUS_NO 业务字段对应；超长置空; 置信度:中
    s."INPUTER_AT" AS czsj, -- MAHP_DMTS_MAIN.INPUTER_AT 业务字段对应；类型兼容; 置信度:中
    CASE WHEN LENGTH(s."INPUTER_NO") <= 32 THEN s."INPUTER_NO" END AS czrydm, -- MAHP_DMTS_MAIN.INPUTER_NO 业务字段对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."INPUTER_NAME") <= 64 THEN s."INPUTER_NAME" END AS czrymc, -- MAHP_DMTS_MAIN.INPUTER_NAME 业务字段对应；超长置空; 置信度:中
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
    NULL AS ychxjsysj, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN s."PATIENT_CONDITION_CODE" BETWEEN 0 AND 9999999999 THEN s."PATIENT_CONDITION_CODE" END AS ryqk, -- MAHP_DMTS_MAIN.PATIENT_CONDITION_CODE 业务字段对应；超出目标 INTEGER(10) 置空; 置信度:中
    NULL AS ryzdbm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ryzdmc -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
FROM WINDBA."MAHP_DMTS_MAIN" s
