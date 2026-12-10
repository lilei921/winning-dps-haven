# winex_batch1

Job ID：`531113470091264`。源 schema：`WINDBA`；目标：Greenplum / `ods_win60`。

| 资产 | 说明 |
| --- | --- |
| [winex_batch1_20261209.xlsx](winex_batch1_20261209.xlsx) | 2026-12-09 采集的原生配置；尚未解析及执行验证 |
| [winex_batch1_20261201.json](winex_batch1_20261201.json) | 2026-12-01 已解析的配置证据，不代表 12 月 9 日配置 |
| [table-dependencies.md](table-dependencies.md) | 2026-12-01 的表依赖与模型引用，待与 12 月 9 日快照比对 |
| [2026-12-01 原始 Excel](https://github.com/lilei921/winning-dps-haven/blob/21b4c5dd66219ac749e851fe8e51afea0bf9db41/05-etl/quality-indicators/ods/winex_batch1_20261201174934.xlsx) | 迁移前固定 Git 快照，原件 Blob SHA `f8ebab62d46e86cb97a946aec0a7e34512f29141` |

两个采集批次 Job ID 相同，但原生 Excel Blob 不同；尚未核实具体配置差异。新快照解析完成前，不将旧 JSON、依赖或模型视为新配置的已验证事实。已有模型与历史来源保留。
