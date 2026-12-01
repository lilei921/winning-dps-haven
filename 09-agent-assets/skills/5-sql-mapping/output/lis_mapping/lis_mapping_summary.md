# D-WedoLIS 到 HDW 检验域映射摘要

## 输入文件

- 来源表结构：`C:\Users\shiyi\Desktop\天津一中心\D-WedoLIS数据结构字典.doc`
- 目标表结构：`C:\Users\shiyi\Desktop\天津一中心\HDW表结构说明-检验.xlsx`
- 输出目录：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\lis_mapping`

## 源结构解析

- `PLab.COrder`（医嘱表）：35 个属性
- `PLab.COrderAcpt`（检验科核收后的医嘱）：21 个属性
- `PLab.CReport`（报告项）：13 个属性
- `PTangible.CLabDevice`（仪器类）：19 个属性
- `PTangible.CLabDeviceTest`（仪器项目类）：22 个属性
- `PClinic.AOrderable`（可开立项目基础类）：10 个属性
- `PClinic.ClabTest`（检验项目类）：9 个属性
- `PClinic.CordLab`（检验医嘱项目类）：15 个属性

## 目标表解析

| 目标表 | 表名称 | 字段数 |
| --- | --- | ---: |
| `MEDTECH_LIS_REPORT` | 检验医技报告 | 96 |
| `MEDTECH_LIS_REPORT_RESULT` | 检验医技报告结果 | 39 |
| `MEDTECH_LIS_REPORT_EXT` | 检验报告扩展信息 | 21 |
| `MEDTECH_MIS_REPORT` | 微生物医技报告 | 96 |
| `MEDTECH_MIS_REPORT_RESULT` | 微生物医技报告结果 | 21 |
| `MEDTECH_MIS_REPORT_AUT_RESULT` | 微生物医技报告鉴定结果 | 34 |
| `MEDTECH_MIS_DRUG_SENS_RESULT` | 微生物药敏结果 | 31 |
| `MEDTECH_LAB_RPT_X_CLIN_ORDER` | 实验室报告与医嘱对应关系 | 11 |
| `MEDTECH_LIS_REQ_ITEM` | 医技检验申请项目 | 36 |

## 映射覆盖情况

- 总字段数：385
- 高置信度：222
- 中置信度：58
- 低置信度：105
- NULL/未匹配字段：100

## 复核重点

- 已按技能要求生成纯 `SELECT source_expr AS target_field FROM source` 映射 SQL，不包含 `INSERT INTO`。
- 源文档是 Cache 类/属性字典，不是实际物理库表 DDL；SQL 中的 `LEFT JOIN ... ON 1 = 1` 是占位条件，需要结合实际对象引用或持久化表补齐。
- 微生物鉴定、药敏、细菌、抗生素等专有字段在当前源结构中没有独立专表，已保守标记为低置信度或 `NULL`。
- `HOSPITAL_SOID`、`SYS_SOID`、证件号、就诊类型、院区等字段需要从任务参数、主索引、就诊登记或字典维表补充。

## 输出文件

- 映射 SQL：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\lis_mapping\lis_mapping_result.sql`
- 映射明细 CSV：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\lis_mapping\lis_mapping_detail.csv`
- 源结构 Markdown：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\lis_mapping\source_wedolis_struct.md`
- 目标结构 Markdown：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\lis_mapping\target_hdw_lis.md`

## 未匹配字段清单（前 80 个）

| 目标表 | 字段编码 | 字段名称 | 备注 |
| --- | --- | --- | --- |
| `MEDTECH_LIS_REPORT` | `ENCOUNTER_TYPE_CODE` | 就诊类型代码 | 源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充 |
| `MEDTECH_LIS_REPORT` | `ENCOUNTER_TYPE_NO` | 就诊类型编码-冗 | 源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充 |
| `MEDTECH_LIS_REPORT` | `ENCOUNTER_TYPE_NAME` | 就诊类型名称-冗 | 源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充 |
| `MEDTECH_LIS_REPORT` | `ENC_REG_SEQ_NO` | 就诊登记流水号 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_LIS_REPORT` | `NEWBORN_NO` | 婴儿序号 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_LIS_REPORT` | `IDCARD_TYPE_CODE` | 身份证件类别代码 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_LIS_REPORT` | `IDCARD_TYPE_NO` | 身份证件类别编码-冗 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_LIS_REPORT` | `IDCARD_TYPE_NAME` | 身份证件类别名称-冗 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_LIS_REPORT` | `IDCARD_NO` | 身份证件号码 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_LIS_REPORT` | `INFECTIOUS_DISEASE_FLAG` | 传染病标志 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT` | `INFECTIOUS_DISEASE_RPT_NO` | 传染病报告单号 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT` | `CRITICAL_FLAG` | 危急标志 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT` | `CV_REPORT_NO` | 危急值报告单号 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT` | `CA_AT` | CA签名时间 | 源结构未见可直接对应字段 |
| `MEDTECH_LIS_REPORT` | `CA_SIGN_NAME` | CA签名信息 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT` | `MEDTECH_RPT_RECEIVE_AT` | 领取报告日期 | 源结构未见可直接对应字段 |
| `MEDTECH_LIS_REPORT` | `RPT_CORRECT_FLAG` | 检验报告正确标志 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT` | `HOSPITAL_AREA_NO` | 院区编码-统计专用 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT` | `MC_LMP_DESC` | 生理周期描述信息 | 源结构未见可直接对应字段 |
| `MEDTECH_LIS_REPORT` | `HOSPITAL_SOID` | 医院SOID | 机构/系统 SOID 需由任务参数或维表补充 |
| `MEDTECH_LIS_REPORT` | `SYS_SOID` | 系统SOID | 机构/系统 SOID 需由任务参数或维表补充 |
| `MEDTECH_LIS_REPORT_RESULT` | `ENCOUNTER_TYPE_NO` | 就诊类型编码 | 源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充 |
| `MEDTECH_LIS_REPORT_RESULT` | `LABTEST_RESULT_TYPE_CODE` | 检验结果类型代码 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_RESULT` | `LABTEST_RESULT_TYPE_NO` | 检验结果类型编码-冗 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_RESULT` | `LABTEST_RESULT_TYPE_NAME` | 检验结果类型名称-冗 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_RESULT` | `CRITICAL_FLAG` | 危急标志 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_RESULT` | `CV_REPORT_NO` | 危急值报告单号 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_RESULT` | `INFECTIOUS_DISEASE_FLAG` | 传染病标志 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_RESULT` | `INFECTIOUS_DISEASE_RPT_NO` | 传染病报告单号 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_RESULT` | `HOSPITAL_SOID` | 医院SOID | 机构/系统 SOID 需由任务参数或维表补充 |
| `MEDTECH_LIS_REPORT_RESULT` | `SYS_SOID` | 系统SOID | 机构/系统 SOID 需由任务参数或维表补充 |
| `MEDTECH_LIS_REPORT_EXT` | `MEDTECH_RPT_EXT_ID` | 医技报告扩展信息标识 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_EXT` | `MEDTECH_RPT_EXT_NO` | 医技报告扩展信息序号 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_EXT` | `ENCOUNTER_TYPE_NO` | 就诊类型编码 | 源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充 |
| `MEDTECH_LIS_REPORT_EXT` | `LABTEST_EXTENSION_TYPE_NO` | 检验描述扩展信息类别编码 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_EXT` | `LABTEST_EXTENSION_TYPE_NAME` | 检验描述扩展信息类别名称 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_EXT` | `LABTEST_EXTENSION_NO` | 检验描述扩展信息编码 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_EXT` | `LABTEST_EXTENSION_NAME` | 检验描述扩展信息名称 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_EXT` | `LABTEST_EXTENSION_DESC` | 检验描述扩展信息详细描述 | 源结构未见可直接对应字段 |
| `MEDTECH_LIS_REPORT_EXT` | `LABTEST_EXTENSION_OBJ_NO` | 检验描述扩展信息文件类型 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_EXT` | `LABTEST_EXTENSION_OBJ` | 检验描述扩展信息文件对象 | 源结构未见可直接对应字段 |
| `MEDTECH_LIS_REPORT_EXT` | `SEQ_NO` | 排序序号 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_LIS_REPORT_EXT` | `HOSPITAL_SOID` | 医院SOID | 机构/系统 SOID 需由任务参数或维表补充 |
| `MEDTECH_LIS_REPORT_EXT` | `SYS_SOID` | 系统SOID | 机构/系统 SOID 需由任务参数或维表补充 |
| `MEDTECH_MIS_REPORT` | `ENCOUNTER_TYPE_CODE` | 就诊类型代码 | 源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充 |
| `MEDTECH_MIS_REPORT` | `ENCOUNTER_TYPE_NO` | 就诊类型编码-冗 | 源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充 |
| `MEDTECH_MIS_REPORT` | `ENCOUNTER_TYPE_NAME` | 就诊类型名称-冗 | 源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充 |
| `MEDTECH_MIS_REPORT` | `ENC_REG_SEQ_NO` | 就诊登记流水号 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_MIS_REPORT` | `NEWBORN_NO` | 婴儿序号 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_MIS_REPORT` | `IDCARD_TYPE_CODE` | 身份证件类别代码 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_MIS_REPORT` | `IDCARD_TYPE_NO` | 身份证件类别编码-冗 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_MIS_REPORT` | `IDCARD_TYPE_NAME` | 身份证件类别名称-冗 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_MIS_REPORT` | `IDCARD_NO` | 身份证件号码 | 源结构未见患者证件/登记流水字段 |
| `MEDTECH_MIS_REPORT` | `INFECTIOUS_DISEASE_FLAG` | 传染病标志 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_MIS_REPORT` | `INFECTIOUS_DISEASE_RPT_NO` | 传染病报告单号 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_MIS_REPORT` | `CRITICAL_FLAG` | 危急标志 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_MIS_REPORT` | `CV_REPORT_NO` | 危急值报告单号 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_MIS_REPORT` | `CA_AT` | CA签名时间 | 源结构未见可直接对应字段 |
| `MEDTECH_MIS_REPORT` | `CA_SIGN_NAME` | CA签名信息 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_MIS_REPORT` | `MEDTECH_RPT_RECEIVE_AT` | 领取报告日期 | 源结构未见可直接对应字段 |
| `MEDTECH_MIS_REPORT` | `RPT_CORRECT_FLAG` | 检验报告正确标志 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_MIS_REPORT` | `HOSPITAL_AREA_NO` | 院区编码-统计专用 | 源结构未见可直接对应字段，建议接字典/业务维表补充 |
| `MEDTECH_MIS_REPORT` | `HOSPITAL_SOID` | 医院SOID | 机构/系统 SOID 需由任务参数或维表补充 |
| `MEDTECH_MIS_REPORT` | `SYS_SOID` | 系统SOID | 机构/系统 SOID 需由任务参数或维表补充 |
| `MEDTECH_MIS_REPORT_RESULT` | `ENCOUNTER_TYPE_NO` | 就诊类型编码 | 源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充 |
| `MEDTECH_MIS_REPORT_RESULT` | `MIS_RPT_TYPE_CODE` | 微生物报告分类代码 | 源结构未见微生物报告分类字段 |
| `MEDTECH_MIS_REPORT_RESULT` | `MIS_RPT_TYPE_NO` | 微生物报告分类编码-冗 | 源结构未见微生物报告分类字段 |
| `MEDTECH_MIS_REPORT_RESULT` | `MIS_RPT_TYPE_NAME` | 微生物报告分类名称-冗 | 源结构未见微生物报告分类字段 |
| `MEDTECH_MIS_REPORT_RESULT` | `HOSPITAL_SOID` | 医院SOID | 机构/系统 SOID 需由任务参数或维表补充 |
| `MEDTECH_MIS_REPORT_RESULT` | `SYS_SOID` | 系统SOID | 机构/系统 SOID 需由任务参数或维表补充 |
| `MEDTECH_MIS_REPORT_AUT_RESULT` | `ENCOUNTER_TYPE_NO` | 就诊类型编码 | 源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充 |
| `MEDTECH_MIS_REPORT_AUT_RESULT` | `BACTERIA_ID` | 细菌ID | 源结构未见独立细菌鉴定字段，需补充微生物明细表 |
| `MEDTECH_MIS_REPORT_AUT_RESULT` | `BACTERIA_CODE` | 细菌代码 | 源结构未见独立细菌鉴定字段，需补充微生物明细表 |
| `MEDTECH_MIS_REPORT_AUT_RESULT` | `BACTERIA_NO` | 细菌编码 | 源结构未见独立细菌鉴定字段，需补充微生物明细表 |
| `MEDTECH_MIS_REPORT_AUT_RESULT` | `RPT_RESULT_AT` | 检出时间 | 源结构未见可直接对应字段 |
| `MEDTECH_MIS_REPORT_AUT_RESULT` | `MULTI_DRUG_RESISTANT_FLAG` | 多重耐药菌标志 | 源结构未见独立细菌鉴定字段，需补充微生物明细表 |
| `MEDTECH_MIS_REPORT_AUT_RESULT` | `MULTIPLE_RESISTANT_CODE` | 多重耐药代码 | 源结构未见独立细菌鉴定字段，需补充微生物明细表 |
| `MEDTECH_MIS_REPORT_AUT_RESULT` | `MULTIPLE_RESISTANT_NO` | 多重耐药编码 | 源结构未见独立细菌鉴定字段，需补充微生物明细表 |
| `MEDTECH_MIS_REPORT_AUT_RESULT` | `BACTERIAL_QUANTITY_LEVEL` | 标本培养出的细菌数量程度 | 源结构未见独立细菌鉴定字段，需补充微生物明细表 |
| `MEDTECH_MIS_REPORT_AUT_RESULT` | `COLONY_COUNT_DESC` | 菌落计数描述 | 源结构未见独立细菌鉴定字段，需补充微生物明细表 |
| ... | ... | ... | 另有 20 个，详见 CSV |
