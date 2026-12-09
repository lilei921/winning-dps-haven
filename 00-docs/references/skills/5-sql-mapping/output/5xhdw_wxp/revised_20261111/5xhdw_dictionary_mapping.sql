--- TARGET_TABLE: czryk ---
-- 映射率：6.5%（已匹配 2/31，未匹配 29；高 0，中 0，低 2）
-- 主源表：IMIS_MDS_EMPLOYEE_DICT
-- WXP项目：WiNEX；来源置信度：low
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX费用管理\34_WiNEX费用管理.xlsx
-- 表关联：无；单一候选主源表。目录表中文名：职工(医护人员)字典表；主源沿用旧版已验证候选；本地字段对应关系仍需复核
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS name, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS py, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zgbm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS passwd, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gwdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jrsj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bdsj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS menu, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wldz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS szry, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isdl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ks_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ks_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bq_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bq_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyyzshqx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jypasswd, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo2, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pwdxgrq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sdbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxtdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxtqx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."IMIS_MDS_EMPLOYEE_DICT" s;

--- TARGET_TABLE: EMR_MXMCMLK ---
-- 映射率：20.0%（已匹配 3/15，未匹配 12；高 0，中 0，低 3）
-- 主源表：PERSONAL_MRT_DIRECTORY_TREE
-- WXP项目：WiNEX；来源置信度：low
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX电子病历\26_WiNEX电子病历_02.xlsx
-- 表关联：无；单一候选主源表。目录表中文名：个人病历模板目录树；本地字段/语义证据：病历模板目录树：目录层次；较旧版候选按本地目录及字段语义调整；需复核业务口径
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    NULL AS yljgdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mxmcmlkkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mldm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mlmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."PINYIN" AS py, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    s."WUBI" AS wb, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sjdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."DIRECTORY_LEVEL" AS mlcc, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS yxjl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gxrq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isdelete -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."PERSONAL_MRT_DIRECTORY_TREE" s;

--- TARGET_TABLE: SF_YPYFK ---
-- 映射率：12.5%（已匹配 2/16，未匹配 14；高 0，中 0，低 2）
-- 主源表：MEDICINE_DOSAGE_ROUTE
-- WXP项目：WiNEX；来源置信度：低
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX药品管理\33_WiNEX药品管理_02.xlsx
-- 表关联：无；单一候选主源表。原候选源表在DF当前WINDBA下不可读；改用语义相近且已由DF字段接口确认的主源，具体业务口径待复核。；新候选不可用，沿用已验证主源并改用本地分册字段
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS ypyfkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS name, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS py, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jlzt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dyyplb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jlkzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."MEDICINE_DOSAGE_ROUTE" s;

--- TARGET_TABLE: SF_YS_YZPCK ---
-- 映射率：27.8%（已匹配 5/18，未匹配 13；高 0，中 0，低 5）
-- 主源表：IMIS_MDS_OP_FREQUENCY_DICT
-- WXP项目：WiNEX；来源置信度：低
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX费用管理\34_WiNEX费用管理.xlsx
-- 表关联：无；单一候选主源表。原候选源表在DF当前WINDBA下不可读；改用语义相近且已由DF字段接口确认的主源，具体业务口径待复核。；新候选不可用，沿用已验证主源并改用本地分册字段
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS pckey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."FREQUENCY_NAME" AS name, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS xsmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."PINYIN" AS py, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    s."WUBI" AS wb, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS zxcs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxzq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxzqdw, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxsj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jlzt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."IMIS_MDS_OP_FREQUENCY_DICT" s;

--- TARGET_TABLE: SYS_ZGDMK ---
-- 映射率：0.0%（已匹配 0/39，未匹配 39；高 0，中 0，低 0）
-- 主源表：IMIS_MDS_EMPLOYEE_DICT
-- WXP项目：WiNEX；来源置信度：low
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX费用管理\34_WiNEX费用管理.xlsx
-- 表关联：无；单一候选主源表。目录表中文名：职工(医护人员)字典表；目标清单无字段结构，不能做字段级核验；主源沿用旧版已验证候选；本地字段对应关系仍需复核
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    NULL AS yljgdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS name, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS py, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS birth, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sfzh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sex, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ksdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ks_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bqdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bq_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xzks_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xzks_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zglb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isdl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lxdz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lxdh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yzbm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lxsj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zcdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zcmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS email, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS role_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS password, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS regist_time, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jlzt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS phone, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS czry, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mmksrq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mmjsrq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS issd, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsyhbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyzz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gxrq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."IMIS_MDS_EMPLOYEE_DICT" s;

--- TARGET_TABLE: YK_YPCDMLK ---
-- 映射率：9.0%（已匹配 14/156，未匹配 142；高 0，中 0，低 14）
-- 主源表：IMIS_MDS_DRUG_CATALOG
-- WXP项目：WiNEX；来源置信度：low
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX费用管理\34_WiNEX费用管理.xlsx
-- 表关联：无；单一候选主源表。工作簿字段 106 个，字段名或中文注释直接吻合 9 个（如 ypdm、ypgg、jxdm、ggdw、ggxs、ykdw）。药品目录涵盖部分药品信息，但产地与规格可能需关联 MEDICINE_PLACE_OF_PRODUCTION 等实体。 WXP 模型字段已核验；DF 源库物理表及实际 SQL 尚待核验。；新候选不可用，沿用已验证主源并改用本地分册字段
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS idmkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS idm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gg_idm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lc_idm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yplh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ypmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."DRUG_CODE" AS ypdm, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS ypdm1, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ypdm2, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."PINYIN" AS py, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    s."WUBI" AS wb, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    s."SPECIFICATION" AS ypgg, -- 中文含义一致；主源候选低置信度；置信度:低
    s."DOSAGE_FORM_CODE" AS jxdm, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS fldm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxdw, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."SPEC_UNIT" AS ggdw, -- 中文含义一致；主源候选低置信度；置信度:低
    s."SPEC_FACTOR" AS ggxs, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS cjdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cjmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yxq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."PHARMACY_UNIT" AS ykdw, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS ykxs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jhdw, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jhxs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzdw, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzxs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zydw, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyxs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ylsj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ypfj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mrjj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sxjg, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zfbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyzfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."IP_SELF_PAY_RATIO" AS zyzfbl, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS gzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tsbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ljlybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS psbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS qzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybxzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."INSUR_CONTROL_FLAG" AS ybkzbz, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS ypkl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zbbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."CREATED_AT" AS lrrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS zmlb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ghdw_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ghdw_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yply, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pzwh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gmpbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS czyh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS czrq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zbdw, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mrzbj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zbqh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ekdw, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ekxs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS flzfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyflzfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dffbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dydm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isdy, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MEMO" AS memo, -- 英文名一致；主源候选低置信度；置信度:低
    NULL AS babz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS qjyybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS otcbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lgypbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sjzjbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bxbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pwdydm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ypsms, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS govprice, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS abc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jgyj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cfyp, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gfmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybfydj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zbybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS scypjj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS htbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xsbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS syfw, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS syzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yzglbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isjstj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tjksrq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tjjsrq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tjts, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zglsj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isqfkz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pybbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pgfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sybbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sgfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cybbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zbm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dbcybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzlybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS islcjsyp, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lcdw1, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lcxs1, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bqdjbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isdy2, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pzwhxq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS basicdrug_flag, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lcjsdj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tsyfdybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tsyfdymemo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS slxbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tsypglbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tsypcgfs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jhsyyp_flag, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS kjhyp_flag, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cfsm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzysz_mrjl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isbjyp, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lcbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tbid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ATCbm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cgfs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cwyyywdjid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS djqx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gfyl_ysbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gwypjb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jbywml_shi, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS kzlywdjid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo1, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS nhypdy, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sfflbm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sjbywml, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS skcwxmid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS skcwxmmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sqxtypbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xdrjl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xdrjl_gb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xdrjl_gbdw, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xdrjl_gbxs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xpstxfs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yb_ysbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybflsm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zkxtypbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."IMIS_MDS_DRUG_CATALOG" s;

--- TARGET_TABLE: YK_YPJXK ---
-- 映射率：33.3%（已匹配 5/15，未匹配 10；高 0，中 0，低 5）
-- 主源表：IMIS_MDS_DRUG_FORM_DICT
-- WXP项目：WiNEX；来源置信度：low
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX费用管理\34_WiNEX费用管理.xlsx
-- 表关联：无；单一候选主源表。目录表中文名：药品剂型字典表；主源沿用旧版已验证候选；本地字段对应关系仍需复核
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS ypjxkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."FORM_NAME" AS name, -- 中文含义一致；主源候选低置信度；置信度:低
    s."PINYIN" AS py, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    s."WUBI" AS wb, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS color, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS fzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxcbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."IMIS_MDS_DRUG_FORM_DICT" s;

--- TARGET_TABLE: YY_DQDMK ---
-- 映射率：25.0%（已匹配 4/16，未匹配 12；高 0，中 0，低 4）
-- 主源表：IMIS_REGION_DICT
-- WXP项目：WiNEX；来源置信度：low
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX费用管理\34_WiNEX费用管理.xlsx
-- 表关联：无；单一候选主源表。目录表中文名：地区字典表；主源沿用旧版已验证候选；本地字段对应关系仍需复核
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS dqkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."AREA_CODE" AS id, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS name, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS py, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ssdqdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ssdqmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MEMO" AS memo, -- 英文名一致；主源候选低置信度；置信度:低
    NULL AS dzdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xzqbm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."IMIS_REGION_DICT" s;

--- TARGET_TABLE: YY_GJDMK ---
-- 映射率：0.0%（已匹配 0/11，未匹配 11；高 0，中 0，低 0）
-- 主源表：未定位；零行占位任务
-- WXP项目：WiNEX；来源置信度：medium
-- 来源文档：沿用已验证的WXP模型字段
-- 表关联：无；单一候选主源表。工作簿字段 9 个，字段名或中文注释直接吻合 1 个（如 id）。国家字典同业务；目标国籍代码口径需核对。 WXP 模型字段已核验；DF 源库物理表及实际 SQL 尚待核验。；DF源库未能确认该候选物理表，改为零行占位
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    NULL AS yljgdm, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS gjdmkey, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS id, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS name, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS py, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS wb, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS memo, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS iscurrent, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS gxrq, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS sys_id, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS lsnid -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
FROM DUAL s
WHERE 1 = 0;

--- TARGET_TABLE: YY_KSBMK ---
-- 映射率：4.5%（已匹配 3/67，未匹配 64；高 0，中 0，低 3）
-- 主源表：IMIS_DEPT
-- WXP项目：WiNEX；来源置信度：低
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX费用管理\34_WiNEX费用管理.xlsx
-- 表关联：无；单一候选主源表。原候选源表在DF当前WINDBA下不可读；改用语义相近且已由DF字段接口确认的主源，具体业务口径待复核。；新候选不可用，沿用已验证主源并改用本地分册字段
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS kskey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."DEPT_NAME" AS name, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS py, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yydm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yjks_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yjks_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybks_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybks_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ejks_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ejks_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS kslb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ksbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ghf_pt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ghf_jz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ghf_ts, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zlf_pt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zlf_jz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xhs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zryss, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyyss, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zzyss, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hss, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cws, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yjbj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yjty, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jlzt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyblbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ip, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hdcws, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hdjcs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ekbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS qrksbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cfxe, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zkbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tjks_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tjks_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS plfs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ghbrlx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isqfkz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yydm2, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zlf_ts, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dyhsksdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mjzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sfxh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS syqkbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS czry, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS fzhxqz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gysbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ksdlwz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS kssyaljk, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mxpbbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS orderno, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sfyy, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sjdpbbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ys_ip, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yxj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zbbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zzghbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."IMIS_DEPT" s;

--- TARGET_TABLE: YY_MZDMK ---
-- 映射率：0.0%（已匹配 0/11，未匹配 11；高 0，中 0，低 0）
-- 主源表：未定位；零行占位任务
-- WXP项目：WiNEX；来源置信度：medium
-- 来源文档：沿用已验证的WXP模型字段
-- 表关联：无；单一候选主源表。工作簿字段 9 个，字段名或中文注释直接吻合 1 个（如 id）。民族字典同业务；目标编码、拼音五笔需核对。 WXP 模型字段已核验；DF 源库物理表及实际 SQL 尚待核验。；DF源库未能确认该候选物理表，改为零行占位
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    NULL AS yljgdm, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS mzdmkey, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS id, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS name, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS py, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS wb, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS memo, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS iscurrent, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS gxrq, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS sys_id, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS lsnid -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
FROM DUAL s
WHERE 1 = 0;

--- TARGET_TABLE: YY_SFDXMK ---
-- 映射率：10.3%（已匹配 4/39，未匹配 35；高 0，中 0，低 4）
-- 主源表：CHARGING_ITEM_CATEGORY
-- WXP项目：WiNEX；来源置信度：low
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX HIS\03_WiNEX HIS_03.xlsx
-- 表关联：无；单一候选主源表。目录表中文名：收费大项目；主源沿用旧版已验证候选；本地字段对应关系仍需复核
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS dxmkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS name, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."PINYIN" AS py, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    s."WUBI" AS wb, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS xtbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzfp_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzfp_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyfp_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyfp_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzkj_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzkj_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zykj_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zykj_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hsxm_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hsxm_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS baxm_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS baxm_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ypbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tsbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzyb_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzyb_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyyb_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyyb_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yptjbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cljmbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ftbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzkdksbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzybbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzzxksbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zykdksbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyybbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyzxksbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."CHARGING_ITEM_CATEGORY" s;

--- TARGET_TABLE: YY_SFXMLBK ---
-- 映射率：36.4%（已匹配 4/11，未匹配 7；高 0，中 0，低 4）
-- 主源表：IMIS_MDS_BILLING_CATEGORY
-- WXP项目：WiNEX；来源置信度：low
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX费用管理\34_WiNEX费用管理.xlsx
-- 表关联：无；单一候选主源表。目录表中文名：收费大项目字典表；主源沿用旧版已验证候选；本地字段对应关系仍需复核
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sfxmlbkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS name, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."PINYIN" AS py, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    s."WUBI" AS wb, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."IMIS_MDS_BILLING_CATEGORY" s;

--- TARGET_TABLE: YY_SFXXMK ---
-- 映射率：6.2%（已匹配 7/112，未匹配 105；高 0，中 3，低 4）
-- 主源表：CHARGING_ITEM
-- WXP项目：WiNEX；来源置信度：medium
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX HIS\03_WiNEX HIS_03.xlsx
-- 表关联：无；单一候选主源表。目录表中文名：收费项目；本地字段/语义证据：收费项目表与目标收费细项粒度一致；主源沿用旧版已验证候选；本地字段对应关系仍需复核
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；置信度:低
    NULL AS xxmkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS name, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."PINYIN" AS py, -- 通用业务字段对应，待核对粒度；置信度:低
    s."WUBI" AS wb, -- 通用业务字段对应，待核对粒度；置信度:低
    NULL AS dxmdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xmdw, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xmgg, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xmdj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sxjg, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yhbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS txbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzzfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzzfbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyzfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyzfbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xmlb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yjqrbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yjbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yzxm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yzgl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cgyzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxks_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MEMO" AS memo, -- 英文名一致；置信度:中
    NULL AS yzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS flzfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyflzfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dydm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isdy, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzyjqrbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ctyz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzxdf, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bxbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ssicdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS icucwdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybkzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id2, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wtcomputedm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wtdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cwxmbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zcxmbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sfxmlb1, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sfxmlb2, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xmnh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xmsm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tsbjzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS govprice, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS syfw, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zdscrq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ldxmzh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isqfkz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ghsdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ghsmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zsqyrq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS czyh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xmggsm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isdy2, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ssjsb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tbid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS secretid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ldxmid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cymemo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iskybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzaddress, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jzaddress, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jgbid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."PE_FLAG" AS tjbz, -- 中文含义一致；置信度:中
    NULL AS mrbb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."EMERGENCY_FLAG" AS yjxmfl, -- 中文含义一致；置信度:中
    NULL AS xmzgxj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xmjj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wzggdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ssdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hbjsdydm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yzeditbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS skcwxmid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS skcwxmmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yb_ysbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gfyl_ysbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS kfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yydm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybflsm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ssczbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS nhxmdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS nhxmdy, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tlxxmdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzfcb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyfcb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mztsfcb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zytsfcb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ssmemo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xgdj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cd, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ylqxzczh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hsxm_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzfp_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyfp_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzkj_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zykj_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzyb_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyyb_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS baxm_id -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."CHARGING_ITEM" s;

--- TARGET_TABLE: YY_WZJBK ---
-- 映射率：0.0%（已匹配 0/13，未匹配 13；高 0，中 0，低 0）
-- 主源表：未定位；零行占位任务
-- WXP项目：WiNEX；来源置信度：unresolved
-- 来源文档：沿用已验证的WXP模型字段
-- 表关联：无；单一候选主源表。工作簿字段 9 个，字段名或中文注释直接吻合 0 个。WXP WiNEX 目录未找到等价危重级别字典；不能把危重患者业务记录当字典。 未发现可信来源，sourceFields 留空。
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    NULL AS yljgdm, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS wzjbkey, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS id, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS name, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS py, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS wb, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS color, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS memo, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS photo, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS iscurrent, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS gxrq, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS sys_id, -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
    NULL AS lsnid -- WXP 未定位可信主源表；零行占位，待来源确认；置信度:未匹配
FROM DUAL s
WHERE 1 = 0;

--- TARGET_TABLE: YY_YBFLK ---
-- 映射率：3.0%（已匹配 2/66，未匹配 64；高 0，中 0，低 2）
-- 主源表：MED_INSUR_DICT_CLASS
-- WXP项目：WiNEX；来源置信度：low
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX HIS\03_WiNEX HIS_03.xlsx
-- 表关联：无；单一候选主源表。目录表中文名：医保目录分类；主源沿用旧版已验证候选；本地字段对应关系仍需复核
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS ybflkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybsm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS py, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS rqfldm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS rqflmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ztqkdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ztqkmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bjqkdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bjqkmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tsrydm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tsrymc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hzlb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hzlbmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gwydm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gwymc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pzlx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pzlxmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS brlxdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS brlxmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pzyxq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybbl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xtbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jlzt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zhbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS fpsm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS qfje, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jsfs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yztyx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yxj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dyfl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dyflsm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zhdcsx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jctj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dyfyckdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dypyckdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dyyfdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS spzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybtype, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS gzztmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzxe, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybxh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mlfl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hysybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hykdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybjkid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zzghbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lcyhbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zhbzjh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pzhcdjh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jsts, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dbjesx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pzlrbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS qianfje, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS skxxtxbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS skxxtxnr, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybjsfdje, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yzbjx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."MED_INSUR_DICT_CLASS" s;

--- TARGET_TABLE: YY_ZDDMK ---
-- 映射率：11.1%（已匹配 4/36，未匹配 32；高 0，中 0，低 4）
-- 主源表：IMIS_MDS_DIAGNOSIS_DICT
-- WXP项目：WiNEX；来源置信度：medium
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX费用管理\34_WiNEX费用管理.xlsx
-- 表关联：无；单一候选主源表。目录表中文名：疾病诊断字典表；本地字段/语义证据：疾病诊断字典与目标诊断代码字典一致；主源沿用旧版已验证候选；本地字段对应关系仍需复核
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；置信度:低
    NULL AS zddmkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS name, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."PINYIN" AS py, -- 通用业务字段对应，待核对粒度；置信度:低
    s."WUBI" AS wb, -- 通用业务字段对应，待核对粒度；置信度:低
    NULL AS xwmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS icd9, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS icd10, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yjjbdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yjjbmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybzddm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybzdmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jlzt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sybz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxlb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS tsbzdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS nbzddm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS nbzdmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS crbdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS crbmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sqsbbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS shzdbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ybdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sxbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zddl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS baid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bazdmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dbzzdbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sqzdbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sypl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."IMIS_MDS_DIAGNOSIS_DICT" s;

--- TARGET_TABLE: YY_ZGBMK ---
-- 映射率：3.9%（已匹配 3/77，未匹配 74；高 0，中 0，低 3）
-- 主源表：IMIS_MDS_EMPLOYEE_DICT
-- WXP项目：WiNEX；来源置信度：low
-- 来源文档：C:\Users\shiyi\Desktop\新建文件夹\新建文件夹\WiNEX费用管理\34_WiNEX费用管理.xlsx
-- 表关联：无；单一候选主源表。目录表中文名：职工(医护人员)字典表；主源沿用旧版已验证候选；本地字段对应关系仍需复核
-- 增量条件：未确认；当前为全量查询，禁止启用自动运行直到来源与业务条件复核。
SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS yskey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS name, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS py, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sex, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS birth, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hyzk, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sfzh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ks_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ks_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bq_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bq_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zglb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."TITLE_CODE" AS zc_id, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS zc_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzcfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ghf, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ghf1, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zlf, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xhs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jlzt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cfzh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wzzxbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS amxhs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pmxhs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cfxgbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dzcflrbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zmxhs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ysjb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ghf_jz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zlf_jz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jzghf, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jzzlf, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ydhm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ismsg, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sszc_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sszc_mc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS xzks_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ipaddress, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dzyzimage, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sfxh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS cwyyywcfq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS czry, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS fzhxqz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isdbrqx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iszkhs, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ksscfq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS kzlywcfq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsgbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mxpbbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mz_tfbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS photo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sfyy, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sjdpbbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sqxtypbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ssfl, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS ssyzqx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS txbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS yxj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zgkh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zjlx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zkxtypbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxksdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxysdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyzz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zzghbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS sys_id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzkjsqx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jzkjsqx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zykjsqx -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."IMIS_MDS_EMPLOYEE_DICT" s;
