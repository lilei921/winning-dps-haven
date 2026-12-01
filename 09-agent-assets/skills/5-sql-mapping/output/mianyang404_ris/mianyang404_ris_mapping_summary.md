# 绵阳404检查字段映射摘要

|目标表|中文名|已映射/总字段|映射率|高|中|低|增量字段|
|---|---|---:|---:|---:|---:|---:|---|
|medtech_ris_report|检查医技报告|119/126|94.4%|18|72|36|COALESCE(p.approvedate, p.report_time, p.register_time)|
|medtech_ris_report_result|检查医技报告结果|34/39|87.2%|7|22|10|COALESCE(p.approvedate, p.report_time, p.register_time)|
|medtech_ris_report_picture|检查报告医学图片|36/36|100.0%|5|24|7|ri.reportTime|

## 关键口径

- 只生成 `medtech_ris_report`、`medtech_ris_report_result`、`medtech_ris_report_picture` 三段 SQL。
- 报告主键统一由检查登记号与报告号组合，三张表可稳定关联。
- 图片表复用 `ReportImage` 视图的超声/病理来源逻辑，但直接查询底层来源表并以各自报告时间增量，避免视图内固定最近 30 天条件影响历史补数。
- 平台实时目标表新增字段已一并补齐；无可靠来源的可选字段保留 `NULL`。
