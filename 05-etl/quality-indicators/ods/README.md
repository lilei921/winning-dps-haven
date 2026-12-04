# 质量指标共用 ODS 同步

管理质量指标标签前置等实际共用源数据准备作业。ODS 与 HDW 共库时仍是独立 schema 和模型归属；不把 ODS 模型归入 HDW，也不把同步作业复制到各业务专题。

| 作业 | 资产 |
| --- | --- |
| winex_batch1 | [原始 Excel](winex_batch1_20261201174934.xlsx) · [配置 JSON](winex_batch1.json) · [表依赖与模型补充清单](table-dependencies.md) |

现有批次从 WINEX 源端同步至 ods_win60，共 15 个 Task。具体读写表、实际配置及证据见依赖清单；模型见 [04-models/ods_win60](../../../04-models/ods_win60/README.md)。实际系统兼容性、数据正确性与运行状态需在获准环境核实。
