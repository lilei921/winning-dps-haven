# RIS5.3 到 HDW 检查域映射摘要

## 输入文件

- 来源表结构：`C:\Users\shiyi\Desktop\天津一中心\3、RIS5.3常用表结构.docx`
- 目标表结构：`C:\Users\shiyi\Desktop\天津一中心\HDW表结构说明-检查.xlsx`
- 输出目录：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\ris_mapping`

## 输出文件

- 映射 SQL：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\ris_mapping\ris_mapping_result.sql`
- 映射明细 CSV：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\ris_mapping\ris_mapping_detail.csv`
- 源结构 JSON：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\ris_mapping\ris_source_struct.json`
- 归一化源 Markdown：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\ris_mapping\source_ris53.md`
- 归一化目标 Markdown：`C:\Users\shiyi\.codex\skills\5-sql-mapping\output\ris_mapping\target_hdw_exam.md`

## 源结构解析

- `T_R_DICT_COLUMN`（系统列定义字典表）：8 个字段
- `T_R_DICT_OEM`（其他应用定义表）：8 个字段
- `T_R_DICT_PATSOURCE`（病人来源字典表）：4 个字段
- `T_R_DICT_STATION`（站点注册表）：4 个字段
- `T_R_DICT_WORD`（字典表）：4 个字段
- `T_R_LOG_INFO`（日志表）：8 个字段
- `T_R_PATIENT`（PATIENT表）：34 个字段
- `T_R_QUERY_UI`（查询UI表）：4 个字段
- `T_R_QUERY_UI_DEFINE`（查询项配置表）：9 个字段
- `T_R_STUDY`（STUDY表）：45 个字段
- `T_R_USER`（用户表）：14 个字段

## 分表映射率

| 目标表 | 表名 | 映射率 | 已匹配/总数 | 未匹配 |
| --- | --- | ---: | ---: | ---: |
| `MEDTECH_RIS_REPORT` | 检查医技报告 | 54.8% | 63/115 | 52 |
| `MEDTECH_RIS_REPORT_RESULT` | 检查医技报告结果 | 34.4% | 11/32 | 21 |
| `MEDTECH_RIS_REPORT_EXT` | 检查报告扩展信息 | 52.4% | 11/21 | 10 |
| `MEDTECH_RIS_REPORT_INDEX` | 检查报告指标信息 | 45.8% | 11/24 | 13 |
| `MEDTECH_RIS_REPORT_PICTURE` | 检查报告医学图片 | 37.9% | 11/29 | 18 |
| `MEDTECH_RIS_APPT` | 医技检查预约 | 40.8% | 20/49 | 29 |
| `MEDTECH_RIS_REQ` | 医技检查申请单 | 50.0% | 26/52 | 26 |
| `MEDTECH_RIS_REQ_ITEM` | 医技检查申请项目 | 77.8% | 28/36 | 8 |

## 复核重点

- 源文档为 RIS5.3 常用表结构，仅 11 张表；未提供报告正文、检查申请明细、预约明细、图片路径等完整业务表。
- `T_R_STUDY` 未见明确患者外键，仅有 `F_VST_ID` 就诊ID；脚本中 `T_R_STUDY` 与 `T_R_PATIENT` 的关联已标注为待确认。
- 多数报告结果正文、扩展、指标、图片地址字段需要补充 RIS 报告明细/PACS 接口表后提高映射率。
- 总字段数：358；已匹配：181；总映射率：50.6%。
