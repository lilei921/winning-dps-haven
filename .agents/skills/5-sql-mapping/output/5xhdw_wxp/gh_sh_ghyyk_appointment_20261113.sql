--- TARGET_TABLE: GH_SH_GHYYK ---
-- 映射率：29.2%（已匹配 14/48，未匹配 33，按要求排除 1 列）
-- 主源表：WINDBA.APPOINTMENT a
-- 表关联：无；每条预约记录保留主表粒度。
SELECT
    TO_CHAR(a."HOSPITAL_SOID") AS yljgdm, -- 机构主键，转字符；置信度:高
    TO_CHAR(a."APPOINTMENT_ID") AS xh, -- 预约主键对应记录序号，转字符；置信度:中
    NULL AS patid, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS blh, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    a."APPOINTMENT_PERSON_NAME" AS hzxm, -- 预约人姓名；置信度:高
    NULL AS ysdm, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS ksdm, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    a."CREATED_AT" AS lrrq, -- 主表创建时间；置信度:高
    NULL AS czyh, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS jlzt, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS memo, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS zjxh, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    a."APPOINTED_AT" AS yyrq, -- 预约时间；置信度:高
    NULL AS xhlb, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    a."APPOINTMENT_SEQ_NO" AS yyxh, -- 预约序号；置信度:高
    NULL AS gfbz, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS sjd, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS zje, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS djje, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS djbz, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS dybz, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS yybz, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS qrczyh, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS qrrq, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS fzbz, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    a."CANCEL_REASON" AS reason, -- 取消原因，需复核目标原因口径；置信度:中
    NULL AS bz, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS Child_sjd, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS hmdzt, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS yylx, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS yyghlb, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS sjdian, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS kmdm, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS sex, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS sfzh, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    a."APPOINTMENT_PERSON_MOBILE" AS lxdh, -- 预约人联系电话；置信度:高
    NULL AS lxdz, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS cfzbz, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    NULL AS isNew, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    a."MODIFIED_AT" AS gxrqtimestr, -- 主表修改时间；置信度:高
    a."CREATED_AT" AS timetempstr, -- 主表创建时间；置信度:高
    a."CREATED_AT" AS createtime, -- 主表创建时间；置信度:高
    a."MODIFIED_AT" AS gxrq, -- 主表修改时间；置信度:高
    'WIN60' AS sys_id, -- 固定源系统标识；置信度:高
    NULL AS lsnid, -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
    TO_CHAR(a."IS_DEL") AS isdelete, -- 主表删除标志，转字符；置信度:高
    NULL AS timetempstr_cdc -- APPOINTMENT无可靠对应字段，待业务口径确认；置信度:未匹配
FROM WINDBA."APPOINTMENT" a;
