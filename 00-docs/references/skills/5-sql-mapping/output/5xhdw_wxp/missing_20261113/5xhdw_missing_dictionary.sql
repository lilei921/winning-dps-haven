--- TARGET_TABLE: ZY_BQDMK ---
-- 映射率：39.1%（已匹配 9/23，未匹配 14，排除 0 列）
-- 主源表：MRAS_DIM_WARD
-- 表关联：无；单表输入脚本保持目标粒度。
-- 增量条件：未确认；任务保持离线，禁止自动运行。
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- MRAS_DIM_WARD.HOSPITAL_SOID，按字段含义对应；置信度:高
    s."MRAS_DIM_WARD_ID" AS bqkey, -- MRAS_DIM_WARD.MRAS_DIM_WARD_ID，按字段含义对应；置信度:高
    s."WARD_NO" AS id, -- MRAS_DIM_WARD.WARD_NO，按字段含义对应；置信度:高
    s."WARD_NAME" AS name, -- MRAS_DIM_WARD.WARD_NAME，按字段含义对应；置信度:高
    s."PINYIN" AS py, -- MRAS_DIM_WARD.PINYIN，按字段含义对应；置信度:高
    s."WUBI" AS wb, -- MRAS_DIM_WARD.WUBI，按字段含义对应；置信度:高
    TO_CHAR(s."HOSPITAL_AREA_ID") AS yydm, -- MRAS_DIM_WARD.HOSPITAL_AREA_ID，按字段含义对应；置信度:中
    NULL AS yymc, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS cws, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS lb, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS jlzt, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS memo, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS yydm2, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS sy_sdbz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS sy_netaddr, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS orderno, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS jcbz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS tsbqbz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS yzzxczyh, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS iscurrent, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- MRAS_DIM_WARD.MODIFIED_AT，按字段含义对应；置信度:高
    'WIN60' AS sys_id, -- 固定系统标识；置信度:高
    NULL AS lsnid -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
FROM WINDBA."MRAS_DIM_WARD" s;

--- TARGET_TABLE: ZY_YPYFK ---
-- 映射率：73.3%（已匹配 11/15，未匹配 4，排除 0 列）
-- 主源表：DOSAGE_ROUTE
-- 表关联：无；单表输入脚本保持目标粒度。
-- 增量条件：未确认；任务保持离线，禁止自动运行。
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- DOSAGE_ROUTE.HOSPITAL_SOID，按字段含义对应；置信度:高
    s."DOSAGE_ROUTE_ID" AS ypyfkey, -- DOSAGE_ROUTE.DOSAGE_ROUTE_ID，按字段含义对应；置信度:高
    TO_CHAR(s."DOSAGE_ROUTE_CODE") AS id, -- DOSAGE_ROUTE.DOSAGE_ROUTE_CODE，按字段含义对应；置信度:高
    s."DOSAGE_ROUTE_NAME" AS name, -- DOSAGE_ROUTE.DOSAGE_ROUTE_NAME，按字段含义对应；置信度:高
    s."PINYIN" AS py, -- DOSAGE_ROUTE.PINYIN，按字段含义对应；置信度:高
    s."WUBI" AS wb, -- DOSAGE_ROUTE.WUBI，按字段含义对应；置信度:高
    NULL AS zbz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    s."DOSAGE_ROUTE_TYPE_CODE" AS lb, -- DOSAGE_ROUTE.DOSAGE_ROUTE_TYPE_CODE，按字段含义对应；置信度:高
    s."ENABLED_FLAG" AS jlzt, -- DOSAGE_ROUTE.ENABLED_FLAG，按字段含义对应；置信度:高
    s."MEMO" AS memo, -- DOSAGE_ROUTE.MEMO，按字段含义对应；置信度:高
    NULL AS tmdybz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS iscurrent, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- DOSAGE_ROUTE.MODIFIED_AT，按字段含义对应；置信度:高
    'WIN60' AS sys_id, -- 固定系统标识；置信度:高
    NULL AS lsnid -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
FROM WINDBA."DOSAGE_ROUTE" s;

--- TARGET_TABLE: ZY_YZPCK ---
-- 映射率：57.9%（已匹配 11/19，未匹配 8，排除 0 列）
-- 主源表：FREQUENCY
-- 表关联：无；单表输入脚本保持目标粒度。
-- 增量条件：未确认；任务保持离线，禁止自动运行。
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- FREQUENCY.HOSPITAL_SOID，按字段含义对应；置信度:高
    s."FREQ_ID" AS yzpckey, -- FREQUENCY.FREQ_ID，按字段含义对应；置信度:高
    TO_CHAR(s."FREQ_CODE") AS id, -- FREQUENCY.FREQ_CODE，按字段含义对应；置信度:高
    s."FREQ_NAME" AS name, -- FREQUENCY.FREQ_NAME，按字段含义对应；置信度:高
    NULL AS py, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS wb, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    s."FREQ_TIMES" AS zxcs, -- FREQUENCY.FREQ_TIMES，按字段含义对应；置信度:高
    s."FREQ_PERIOD" AS zxzq, -- FREQUENCY.FREQ_PERIOD，按字段含义对应；置信度:高
    s."FREQ_PERIOD_UNIT_CODE" AS zxzqdw, -- FREQUENCY.FREQ_PERIOD_UNIT_CODE，按字段含义对应；置信度:高
    NULL AS zbz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS zxsj, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    s."ENABLED_FLAG" AS jlzt, -- FREQUENCY.ENABLED_FLAG，按字段含义对应；置信度:高
    NULL AS memo, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS zbbz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    s."FREQ_NAME_PRINT" AS pcsm, -- FREQUENCY.FREQ_NAME_PRINT，按字段含义对应；置信度:高
    NULL AS zxbz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS iscurrent, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- FREQUENCY.MODIFIED_AT，按字段含义对应；置信度:高
    'WIN60' AS sys_id -- 固定系统标识；置信度:高
FROM WINDBA."FREQUENCY" s;

--- TARGET_TABLE: ZYB_CYFSK ---
-- 映射率：9.1%（已匹配 1/11，未匹配 10，排除 0 列）
-- 主源表：未定位；零行占位
-- 表关联：无；来源码表待确认。
-- 增量条件：未确认；任务保持离线，禁止自动运行。
SELECT
    NULL AS yljgdm, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS cyfsk, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS id, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS name, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS py, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS wb, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS memo, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS px, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS iscurrent, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS gxrq, -- 来源码表未定位；零行占位；置信度:未匹配
    'WIN60' AS sys_id -- 固定系统标识；置信度:高
FROM DUAL s
WHERE 1 = 0;

--- TARGET_TABLE: ZYB_RYFSK ---
-- 映射率：10.0%（已匹配 1/10，未匹配 9，排除 0 列）
-- 主源表：未定位；零行占位
-- 表关联：无；来源码表待确认。
-- 增量条件：未确认；任务保持离线，禁止自动运行。
SELECT
    NULL AS yljgdm, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS ryfskey, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS id, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS name, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS py, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS wb, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS memo, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS iscurrent, -- 来源码表未定位；零行占位；置信度:未匹配
    NULL AS gxrq, -- 来源码表未定位；零行占位；置信度:未匹配
    'WIN60' AS sys_id -- 固定系统标识；置信度:高
FROM DUAL s
WHERE 1 = 0;
