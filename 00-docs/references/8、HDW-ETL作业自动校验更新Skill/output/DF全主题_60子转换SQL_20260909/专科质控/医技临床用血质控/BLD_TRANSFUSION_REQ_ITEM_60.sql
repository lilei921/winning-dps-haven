-- 输血申请项目（BLD_TRANSFUSION_REQ_ITEM）INSERT 语句
INSERT INTO public.BLD_TRANSFUSION_REQ_ITEM (
    REQ_ITEM_ID,
    BLD_TRANSFUSION_REQ_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    ENC_REG_SEQ_NO,
    PERSON_ID,
    FULL_NAME,
    OUTP_MED_RECORD_NO,
    INP_MED_RECORD_NO,
    REQ_AT,
    BLD_TRANSFUSION_REQ_ITEM_NO,
    REQ_DEPT_CODE,
    REQ_DEPT_NO,
    REQ_DEPT_NAME,
    REQ_WARD_CODE,
    REQ_WARD_NO,
    REQ_WARD_NAME,
    BED_NO,
    REQ_DOCTOR_BY,
    REQ_DOCTOR_BY_NO,
    REQ_DOCTOR_BY_NAME,
    ITEM_TYPE_CODE,
    ITEM_CODE,
    ITEM_NO,
    ITEM_NAME,
    ITEM_QTY,
    ITEM_UNIT,
    URGENT_FLAG,
    REQ_STATUS_CODE,
    REQ_STATUS_FLAG,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    LOCAL_TABLE_CREATED_AT
)
SELECT
    -- 输血申请单项目标识（唯一标识：申请单号 + 项目流水号）
    CONCAT_WS('_', sheet.SHEETNO::VARCHAR(64), item.SERIALNO::VARCHAR) AS REQ_ITEM_ID,
    -- 输血申请单标识（关联输血申请单）
    sheet.SHEETNO::VARCHAR(64),
    -- 就诊标识
    COALESCE(sheet.CURENO, ''),
    -- 就诊类型代码（根据 BRLX 映射）
    CASE
        WHEN sheet.BRLX = '0' THEN '138138'::VARCHAR(64)  -- 门诊
        WHEN sheet.BRLX = '1' THEN '145235'::VARCHAR(64)  -- 住院
        WHEN sheet.BRLX IN ('3', '4') THEN '138140'::VARCHAR(64)  -- 体检
        ELSE '138141'::VARCHAR(64)  -- 其他
    END,
    -- 就诊类型编码
    CASE
        WHEN sheet.BRLX = '0' THEN '1'::VARCHAR(64)
        WHEN sheet.BRLX = '1' THEN '4'::VARCHAR(64)
        WHEN sheet.BRLX IN ('3', '4') THEN '3'::VARCHAR(64)
        ELSE '10'::VARCHAR(64)
    END,
    -- 就诊类型名称
    CASE
        WHEN sheet.BRLX = '0' THEN '门诊'::VARCHAR(128)
        WHEN sheet.BRLX = '1' THEN '住院'::VARCHAR(128)
        WHEN sheet.BRLX IN ('3', '4') THEN '体检'::VARCHAR(128)
        ELSE '其他'::VARCHAR(128)
    END,
    -- 就诊登记流水号
    COALESCE(sheet.REGISTERNO, ''),
    -- 患者ID
    COALESCE(sheet.PATIENTID, ''),
    -- 患者姓名
    COALESCE(sheet.PATNAME, ''),
    -- 门诊病历号
    CASE WHEN sheet.BRLX = '0' THEN COALESCE(sheet.cureno, '') ELSE '' END,
    -- 住院病历号
    CASE WHEN sheet.BRLX = '1' THEN COALESCE(sheet.HOSPNO, '') ELSE '' END,
    -- 申请日期
    sheet.APPLYTIME,
    -- 源系统申请明细序号
    item.SERIALNO::VARCHAR(64),
    -- 申请科室代码
    COALESCE(sheet.APPLYDEPTCODE, ''),
    -- 申请科室编码
    COALESCE(sheet.APPLYDEPTCODE, ''),
    -- 申请科室名称
    COALESCE(sheet.APPLYDEPTNAME, ''),
    -- 申请病区代码
    COALESCE(sheet.WARD, ''),
    -- 申请病区编码
    COALESCE(sheet.WARD, ''),
    -- 申请病区名称
    COALESCE(sheet.WARDNAME, ''),
    -- 床位号
    COALESCE(sheet.BEDNO, ''),
    -- 申请医生代码
    COALESCE(sheet.APPLYDOCCODE, ''),
    -- 申请医生编码
    COALESCE(sheet.APPLYDOCCODE, ''),
    -- 申请医生名称
    COALESCE(sheet.APPLYDOCNAME, ''),
    -- 申请项目类型（使用LISORDERCODE作为项目类型）
    COALESCE(item.LISORDERCODE, ''),
    -- 申请项目代码
    COALESCE(item.LISORDERCODE, ''),
    -- 申请项目编码
    COALESCE(item.HISORDERCODE, ''),
    -- 申请项目名称
    COALESCE(item.HISORDERNAME, ''),
    -- 申请项目数量
    COALESCE(item.ITEMQTY, 0)::NUMERIC(16,4),
    -- 申请项目单位
    COALESCE(item.ITEMUNIT, ''),
    -- 加急标志
    CASE WHEN sheet.MJZBZ = 1 THEN '98175'::VARCHAR(8) ELSE '98176'::VARCHAR(8) END,
    -- 申请单状态（根据申请单状态映射）
    CASE
        WHEN sheet.SHEETSTATUS = 50 THEN '399203380'::VARCHAR(64)  -- 已发血
        WHEN sheet.SHEETSTATUS = 60 THEN '399203381'::VARCHAR(64)  -- 领血
        WHEN sheet.SHEETSTATUS = 70 THEN '399203382'::VARCHAR(64)  -- 病区接收血液
        WHEN sheet.SHEETSTATUS = 80 THEN '399203381'::VARCHAR(64)  -- 开始输注
        WHEN sheet.SHEETSTATUS = 90 THEN '399203380'::VARCHAR(64)  -- 巡视
        WHEN sheet.SHEETSTATUS = 100 THEN '399203382'::VARCHAR(64)  -- 输注结束
        ELSE '399203380'::VARCHAR(64)  -- 默认输血中
    END,
    -- 申请单有效标志（根据ITEMSTATUS判断）
    CASE
        WHEN item.ITEMSTATUS = -1 THEN '98176'::VARCHAR(8)  -- 已作废
        ELSE '98175'::VARCHAR(8)  -- 有效
    END,
    -- 医院SOID
    bop.id,
	 bop.id AS HOSP_SCOPE_SOID,
    -- 系统SOID
    'WN_LIS'::VARCHAR(64),
    -- 逻辑删除
    0::SMALLINT,
    -- 创建日期时间
    NOW(),
    -- 最后修改日期时间
    NOW(),
    NOW()
FROM ods_wn_lis.lis_applysheetitem item
INNER JOIN ods_wn_lis.lis_applysheetlist sheet ON item.SHEETNO = sheet.SHEETNO
INNER JOIN public.basedata_organization bop ON sheet.hospitalcode = bop.CODE 
--AND bop.PARENT_ID IS NOT NULL 
WHERE NOT EXISTS (
    -- 避免重复插入
    SELECT 1
    FROM public.BLD_TRANSFUSION_REQ_ITEM bri
    WHERE bri.REQ_ITEM_ID = CONCAT_WS('_', sheet.SHEETNO::VARCHAR, item.SERIALNO::VARCHAR)
      AND bri.SYS_SOID = 'WN_LIS'
     -- AND bri.HOSPITAL_SOID = sheet.HOSPITALCODE
       AND bri.HOSP_SCOPE_SOID = bop.id
  );

-- 输血申请项目（BLD_TRANSFUSION_REQ_ITEM）UPDATE 语句
UPDATE public.BLD_TRANSFUSION_REQ_ITEM bri
SET
    -- 就诊标识
    ENCOUNTER_ID = COALESCE(sheet.CURENO, ''),
    -- 就诊类型代码（根据 BRLX 映射）
    ENCOUNTER_TYPE_CODE = CASE
        WHEN sheet.BRLX = '0' THEN '138138'::VARCHAR(64)
        WHEN sheet.BRLX = '1' THEN '145235'::VARCHAR(64)
        WHEN sheet.BRLX IN ('3', '4') THEN '138140'::VARCHAR(64)
        ELSE '138141'::VARCHAR(64)
    END,
    -- 就诊类型编码
    ENCOUNTER_TYPE_NO = CASE
        WHEN sheet.BRLX = '0' THEN '1'::VARCHAR(64)
        WHEN sheet.BRLX = '1' THEN '4'::VARCHAR(64)
        WHEN sheet.BRLX IN ('3', '4') THEN '3'::VARCHAR(64)
        ELSE '10'::VARCHAR(64)
    END,
    -- 就诊类型名称
    ENCOUNTER_TYPE_NAME = CASE
        WHEN sheet.BRLX = '0' THEN '门诊'::VARCHAR(128)
        WHEN sheet.BRLX = '1' THEN '住院'::VARCHAR(128)
        WHEN sheet.BRLX IN ('3', '4') THEN '体检'::VARCHAR(128)
        ELSE '其他'::VARCHAR(128)
    END,
    -- 就诊登记流水号
    ENC_REG_SEQ_NO = COALESCE(sheet.REGISTERNO, ''),
    -- 患者ID
    PERSON_ID = COALESCE(sheet.PATIENTID, ''),
    -- 患者姓名
    FULL_NAME = COALESCE(sheet.PATNAME, ''),
    -- 门诊病历号
    OUTP_MED_RECORD_NO = CASE WHEN sheet.BRLX = '0' THEN COALESCE(sheet.cureno, '') ELSE '' END,
    -- 住院病历号
    INP_MED_RECORD_NO = CASE WHEN sheet.BRLX = '1' THEN COALESCE(sheet.HOSPNO, '') ELSE '' END,
    -- 申请日期
    REQ_AT = sheet.APPLYTIME,
    -- 源系统申请明细序号
    BLD_TRANSFUSION_REQ_ITEM_NO = item.SERIALNO::VARCHAR(64),
    -- 申请科室代码
    REQ_DEPT_CODE = COALESCE(sheet.APPLYDEPTCODE, ''),
    -- 申请科室编码
    REQ_DEPT_NO = COALESCE(sheet.APPLYDEPTCODE, ''),
    -- 申请科室名称
    REQ_DEPT_NAME = COALESCE(sheet.APPLYDEPTNAME, ''),
    -- 申请病区代码
    REQ_WARD_CODE = COALESCE(sheet.WARD, ''),
    -- 申请病区编码
    REQ_WARD_NO = COALESCE(sheet.WARD, ''),
    -- 申请病区名称
    REQ_WARD_NAME = COALESCE(sheet.WARDNAME, ''),
    -- 床位号
    BED_NO = COALESCE(sheet.BEDNO, ''),
    -- 申请医生代码
    REQ_DOCTOR_BY = COALESCE(sheet.APPLYDOCCODE, ''),
    -- 申请医生编码
    REQ_DOCTOR_BY_NO = COALESCE(sheet.APPLYDOCCODE, ''),
    -- 申请医生名称
    REQ_DOCTOR_BY_NAME = COALESCE(sheet.APPLYDOCNAME, ''),
    -- 申请项目类型
    ITEM_TYPE_CODE = COALESCE(item.LISORDERCODE, ''),
    -- 申请项目代码
    ITEM_CODE = COALESCE(item.LISORDERCODE, ''),
    -- 申请项目编码
    ITEM_NO = COALESCE(item.HISORDERCODE, ''),
    -- 申请项目名称
    ITEM_NAME = COALESCE(item.HISORDERNAME, ''),
    -- 申请项目数量
    ITEM_QTY = COALESCE(item.ITEMQTY, 0)::NUMERIC(16,4),
    -- 申请项目单位
    ITEM_UNIT = COALESCE(item.ITEMUNIT, ''),
    -- 加急标志
    URGENT_FLAG = CASE WHEN sheet.MJZBZ = 1 THEN '98175'::VARCHAR(8) ELSE '98176'::VARCHAR(8) END,
    -- 申请单状态（根据申请单状态映射）
    REQ_STATUS_CODE = CASE
        WHEN sheet.SHEETSTATUS = 50 THEN '399203380'::VARCHAR(64)
        WHEN sheet.SHEETSTATUS = 60 THEN '399203381'::VARCHAR(64)
        WHEN sheet.SHEETSTATUS = 70 THEN '399203382'::VARCHAR(64)
        WHEN sheet.SHEETSTATUS = 80 THEN '399203381'::VARCHAR(64)
        WHEN sheet.SHEETSTATUS = 90 THEN '399203380'::VARCHAR(64)
        WHEN sheet.SHEETSTATUS = 100 THEN '399203382'::VARCHAR(64)
        ELSE '399203380'::VARCHAR(64)
    END,
    -- 申请单有效标志（根据ITEMSTATUS判断）
    REQ_STATUS_FLAG = CASE
        WHEN item.ITEMSTATUS = -1 THEN '98176'::VARCHAR(8)
        ELSE '98175'::VARCHAR(8)
    END,
    -- 医院SOID
    --HOSPITAL_SOID = sheet.HOSPITALCODE,
    -- 系统SOID
    SYS_SOID = 'WN_LIS'::VARCHAR(64),
    -- 最后修改日期时间
    MODIFIED_AT = NOW(),
    LOCAL_TABLE_CREATED_AT = NOW()
FROM ods_wn_lis.lis_applysheetitem item
INNER JOIN ods_wn_lis.lis_applysheetlist sheet ON item.SHEETNO = sheet.SHEETNO
INNER JOIN public.basedata_organization bop ON sheet.hospitalcode = bop.CODE
WHERE bri.REQ_ITEM_ID = CONCAT_WS('_', sheet.SHEETNO::VARCHAR, item.SERIALNO::VARCHAR)
  AND bri.SYS_SOID = 'WN_LIS'
  --AND bri.HOSPITAL_SOID = sheet.HOSPITALCODE
  AND bri.HOSP_SCOPE_SOID = bop.id
;
