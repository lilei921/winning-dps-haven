# 绵阳404检验字段映射摘要

|目标表|中文名|已映射/总字段|映射率|高|中|低|增量字段|
|---|---|---:|---:|---:|---:|---:|---|
|medtech_lis_report|检验医技报告|97/104|93.3%|21|55|28|p.InputDate|
|medtech_lis_report_result|检验医技报告结果|40/47|85.1%|10|24|13|r.查询日期|
|medtech_mis_report|微生物医技报告|98/103|95.1%|21|55|27|p.InputDate|
|medtech_mis_report_result|微生物医技报告结果|25/28|89.3%|3|19|6|p.InputDate|
|medtech_mis_report_aut_result|微生物医技报告鉴定结果|35/41|85.4%|6|22|13|p.InputDate|
|medtech_mis_drug_sens_result|微生物药敏结果|33/38|86.8%|7|21|10|p.InputDate|

## 关键口径

- 常规检验报告头排除 `Cod_Dep.Class = 3` 的微生物记录，结果明细使用自身字段 `Interface_EmrLISResult.查询日期` 增量。
- 微生物四表沿用 `Pat_patient.CheckNoId + CheckId -> XJ` 业务链路；`XJ` 无时间字段，因此使用所属报告 `Pat_patient.InputDate` 增量。
- 六段 SQL 通过 `[ndlmis15].[dbo]` 三段式名称访问 LIS 数据库；DF 当前数据源默认库为 `ndblood`。
- 平台扩展审计字段按 DF 实时目标结构补齐；无可靠源字段的可选业务字段保留 `NULL`。
