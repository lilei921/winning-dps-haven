# 门诊专项

## 作业及适用范围

当前只有 Winning 60 实际作业，按现有 Task 组织，未创建 5X 或第三方占位。 Winning 5X、60 表示公司级系统组合，不代表各子系统实际版本及兼容性已验证。完整原生 Job 配置在 jobs/，SQL 按实际目标加工 Task 集中维护。设计见 [09 ETL 工程资产与目录设计](../../../../00-docs/design/09-etl-assets-and-directory-design.md)。

| 组合 | 实际 Job 名称 | Job ID | 原生配置 | 表依赖 |
| --- | --- | --- | --- | --- |
| winning-60 | 门诊专项_60 | `532040876789760` | [Excel](jobs/winning-60/门诊专项_60_20261201095552.xlsx) / [JSON](jobs/winning-60/门诊专项_60.json) | [表依赖](jobs/winning-60/table-dependencies.md) |

winning-60：模型化 JSON。保留原有格式、真实标识及原始 Excel，不重新转换。

## Task / Node 对应

6 组 Task 目录、6 份 SQL 实现。表名来自 SQL 的实际写入，Task 与 Node ID 来自对应 JSON；不以 DF 配置占位表名替代实际目标。

| 目标表 / Task 目录 | 实现 | 实际 DF Task 名称 | Task ID | ExecuteScript Node ID |
| --- | --- | --- | --- | --- |
| [outp_qctag_enc](outp_qctag_enc/) | [winning-60.sql](outp_qctag_enc/winning-60.sql) | outp_qctag_enc | `532040901718016` | `532040906686464` |
| [outp_qctag_enc_app](outp_qctag_enc_app/) | [winning-60.sql](outp_qctag_enc_app/winning-60.sql) | outp_qctag_enc_app | `532040891437056` | `532040896118784` |
| [outp_qctag_enc_reg](outp_qctag_enc_reg/) | [winning-60.sql](outp_qctag_enc_reg/winning-60.sql) | outp_qctag_enc_reg | `532040896524288` | `532040901251072` |
| [outp_qctag_rx_dtl](outp_qctag_rx_dtl/) | [winning-60.sql](outp_qctag_rx_dtl/winning-60.sql) | outp_qctag_rx_dtl | `532040876867584` | `532040881315840` |
| [outp_qctag_settlement](outp_qctag_settlement/) | [winning-60.sql](outp_qctag_settlement/winning-60.sql) | outp_qctag_settlement | `532040886697984` | `532040891002880` |
| [outp_qctag_settlement_dtl](outp_qctag_settlement_dtl/) | [winning-60.sql](outp_qctag_settlement_dtl/winning-60.sql) | outp_qctag_settlement_dtl | `532040881762304` | `532040886304768` |

## 跨专题同目标表待核实

门诊专项和门诊管理专业的 Winning 60 实现均写入 `public.outp_qctag_enc`，且门诊专项脚本头部保留了门诊管理专业的原导出标识。两份脚本的 Git Blob 不同，分别属于不同 DF Job / Task / Node。当前只按真实配置归属保存，不认定二者等价、不合并或覆盖 SQL。实施前须核实实际目标模型、粒度、字段覆盖、增量与调度关系，以及是否存在重复写入或覆盖风险；确认后再决定能否共用实现。参见 [另一专题的 SQL](../门诊管理专业/outp_qctag_enc/winning-60.sql)。

## 适配与验证

物理读写表、模型补充范围及未核实项以各 Job 表依赖清单为准。业务定义见 [02-indicators](../../../../02-indicators/)，源系统知识见 [03-sources](../../../../03-sources/)，仓库模型见 [04-models](../../../../04-models/)。

迁移基线：`4bc09f9236fea62e78533c10927d7fe99f430364`。原始目录：[门诊专项_60](https://github.com/lilei921/winning-dps-reef/tree/4bc09f9236fea62e78533c10927d7fe99f430364/05-etl/label-prep/specialty-qc/%E9%97%A8%E8%AF%8A%E4%B8%93%E9%A1%B9_60)。原 Excel、JSON、SQL 按原 Blob 移动；迁移前逐一核对 SQL 与 JSON 内嵌脚本文本完全一致。未执行 SQL、未连接 DF 或数据库，不代表兼容性、业务口径和实际部署已验收。日常 SQL 研发以独立脚本为入口，应用到 DF 验证后重新导出并核对配置快照。

[返回专科质控总入口](../README.md)。
