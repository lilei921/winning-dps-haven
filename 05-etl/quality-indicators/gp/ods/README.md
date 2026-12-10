# Greenplum · 质量指标共用 ODS 同步

本目录管理质量指标标签前置等实际共用源数据准备作业。ODS 与 HDW 共库时仍是独立 schema 和模型归属；不把 ODS 模型归入 HDW，也不把同步作业复制到各业务专题。

[作业清单](catalog.md) 记录实际 Job 名称、ID、源目标 schema 和原生导出入口。按目标 schema → 实际 DF Job 组织；真实 Job 是原生配置交付单元，Task 是抽取、映射、增量及研发测试单元。保留原始 Excel，按需要解析 JSON、表依赖和 SQL，非 SQL 同步不强制拆出 SQL。

源系统表模型归 03-sources；ODS 目标模型归 04-models，当前已有 [ods_win60](../../../../04-models/ods_win60/README.md)。现场选型核对实际表依赖、系统兼容性和数据源，不凭目录名认定兼容或默认全量部署。版本通过 Git Commit / Tag 和实际发布范围表达；采集不等同于发布、部署或测试通过。

2026-12-09 原始资料保留在 [references/quality-indicators/ods](../../../../00-docs/references/quality-indicators/ods/)；本目录原生 Excel 与原件字节一致。已有 [winex_batch1](ods_win60/winex_batch1/README.md) 解析证据来自 2026-12-01，新快照待解析比对。

[返回质量指标加工](../../README.md)。
