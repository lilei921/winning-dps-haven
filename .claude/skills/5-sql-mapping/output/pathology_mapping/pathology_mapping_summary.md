# 朗伽病理到 HDW 检查域映射摘要

## 输入文件

- 来源表结构：`C:\Users\shiyi\Desktop\天津一中心\表清单及字段含义、数据库表结构-朗伽病理.docx`
- 目标表结构：`C:\Users\shiyi\Desktop\天津一中心\HDW表结构说明-检查.xlsx`
- 输出目录：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\pathology_mapping`

## 输出文件

- 映射 SQL：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\pathology_mapping\pathology_mapping_result.sql`
- 映射明细 CSV：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\pathology_mapping\pathology_mapping_detail.csv`
- 源结构 JSON：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\pathology_mapping\pathology_source_struct.json`
- 源结构 Markdown：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\pathology_mapping\source_langjia_pathology_struct.md`
- 归一化源 Markdown：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\pathology_mapping\source_langjia_pathology.md`
- 归一化目标 Markdown：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\pathology_mapping\target_hdw_exam.md`

## 源结构解析

- `T_JCXX`（检查信息）：101 个字段
- `T_BCBG`（补充报告）：8 个字段
- `T_BLK_CS`（病例库参数）：11 个字段
- `T_QCMX`（取材明细）：13 个字段
- `T_JHP`（借还片）：22 个字段
- `T_LK`（蜡块表）：13 个字段
- `T_QP`（切片）：20 个字段
- `T_XGYJ`（修改意见）：8 个字段
- `T_KNHZ`（科内会诊）：5 个字段
- `T_BGHJ`（报告痕迹）：9 个字段
- `T_BDBG`（冰冻报告）：9 个字段
- `T_TJYZ`（特检医嘱）：19 个字段
- `T_TX`（图像）：6 个字段

## 分表映射率

| 目标表 | 表名 | 映射率 | 已匹配/总数 | 未匹配 |
| --- | --- | ---: | ---: | ---: |
| `MEDTECH_RIS_REPORT` | 检查医技报告 | 82.6% | 95/115 | 20 |
| `MEDTECH_RIS_REPORT_RESULT` | 检查医技报告结果 | 75.0% | 24/32 | 8 |
| `MEDTECH_RIS_REPORT_EXT` | 检查报告扩展信息 | 90.5% | 19/21 | 2 |
| `MEDTECH_RIS_REPORT_INDEX` | 检查报告指标信息 | 75.0% | 18/24 | 6 |
| `MEDTECH_RIS_REPORT_PICTURE` | 检查报告医学图片 | 93.1% | 27/29 | 2 |
| `MEDTECH_RIS_APPT` | 医技检查预约 | 87.8% | 43/49 | 6 |
| `MEDTECH_RIS_REQ` | 医技检查申请单 | 94.2% | 49/52 | 3 |
| `MEDTECH_RIS_REQ_ITEM` | 医技检查申请项目 | 88.9% | 32/36 | 4 |

## 复核重点

- `T_JCXX.F_BLH` 是病理号和主关联键，已用于串联补充报告、冰冻报告、切片、图像、特检医嘱等明细表。
- 目标为通用检查域，部分 RIS/PACS 特有字段（RADS、增强 CT、设备、危急值、传染病上报等）在病理源表中没有对应字段，已保守置 `NULL`。
- 医生/科室字段在源表多为姓名或文本，若需标准字典编码，需要再接员工/科室维表。
- 总字段数：358；已匹配：307；总映射率：85.8%。
