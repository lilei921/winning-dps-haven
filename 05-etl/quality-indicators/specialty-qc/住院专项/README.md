# 住院专项

## 作业及适用范围

当前只有 Winning 60 实际作业，按现有 Task 组织，未创建 5X 或第三方占位。 Winning 5X、60 表示公司级系统组合，不代表各子系统实际版本及兼容性已验证。完整原生 Job 配置在 jobs/，SQL 按实际目标加工 Task 集中维护。设计见 [09 ETL 工程资产与目录设计](../../../../00-docs/design/09-etl-assets-and-directory-design.md)。

| 组合 | 实际 Job 名称 | Job ID | 原生配置 | 表依赖 |
| --- | --- | --- | --- | --- |
| winning-60 | 住院专项_60 | `532046322229248` | [Excel](jobs/winning-60/住院专项_60_20261201112348.xlsx) / [JSON](jobs/winning-60/住院专项_60.json) | [表依赖](jobs/winning-60/table-dependencies.md) |

winning-60：模型化 JSON。保留原有格式、真实标识及原始 Excel，不重新转换。

## Task / Node 对应

3 组 Task 目录、3 份 SQL 实现。表名来自 SQL 的实际写入，Task 与 Node ID 来自对应 JSON；不以 DF 配置占位表名替代实际目标。

| 目标表 / Task 目录 | 实现 | 实际 DF Task 名称 | Task ID | ExecuteScript Node ID |
| --- | --- | --- | --- | --- |
| [inp_qctag_bill_dtl](inp_qctag_bill_dtl/) | [winning-60.sql](inp_qctag_bill_dtl/winning-60.sql) | inp_qctag_bill_dtl | `532046335598592` | `532046341005312` |
| [inp_qctag_bill_sum](inp_qctag_bill_sum/) | [winning-60.sql](inp_qctag_bill_sum/winning-60.sql) | inp_qctag_bill_sum | `532046330277888` | `532046335180800` |
| [inp_qctag_cp](inp_qctag_cp/) | [winning-60.sql](inp_qctag_cp/winning-60.sql) | inp_qctag_cp | `532046322368512` | `532046329827328` |

## 适配与验证

物理读写表、模型补充范围及未核实项以各 Job 表依赖清单为准。业务定义见 [02-indicators](../../../../02-indicators/)，源系统知识见 [03-sources](../../../../03-sources/)，仓库模型见 [04-models](../../../../04-models/)。

迁移基线：`4bc09f9236fea62e78533c10927d7fe99f430364`。原始目录：[住院专项_60](https://github.com/lilei921/winning-dps-reef/tree/4bc09f9236fea62e78533c10927d7fe99f430364/05-etl/label-prep/specialty-qc/%E4%BD%8F%E9%99%A2%E4%B8%93%E9%A1%B9_60)。原 Excel、JSON、SQL 按原 Blob 移动；迁移前逐一核对 SQL 与 JSON 内嵌脚本文本完全一致。未执行 SQL、未连接 DF 或数据库，不代表兼容性、业务口径和实际部署已验收。日常 SQL 研发以独立脚本为入口，应用到 DF 验证后重新导出并核对配置快照。

[返回专科质控总入口](../README.md)。
