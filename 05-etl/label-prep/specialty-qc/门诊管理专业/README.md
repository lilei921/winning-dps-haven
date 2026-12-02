# 门诊管理专业

## 作业及适用范围

5X 与 60 SQL 头部均明确归属门诊管理专业；其中三个 Task 实际写入同名目标表，因此集中组织。各版本其他 Task 保留原有范围，不补齐不存在的版本，也不认定同名实现语义完全一致。 Winning 5X、60 表示公司级系统组合，不代表各子系统实际版本及兼容性已验证。完整原生 Job 配置在 jobs/，SQL 按实际目标加工 Task 集中维护。设计见 [09 ETL 工程资产与目录设计](../../../../00-docs/design/09-etl-assets-and-directory-design.md)。

| 组合 | 实际 Job 名称 | Job ID | 原生配置 | 表依赖 |
| --- | --- | --- | --- | --- |
| winning-5x | 门诊管理专业_5X | `523266686842300424` | [Excel](jobs/winning-5x/门诊管理专业_5X_20261202092014.xlsx) / [JSON](jobs/winning-5x/门诊管理专业_5X.json) | [表依赖](jobs/winning-5x/table-dependencies.md) |
| winning-60 | 门诊管理_60 | `501329563704879105` | [Excel](jobs/winning-60/门诊管理_60_20261202092657.xlsx) / [JSON](jobs/winning-60/门诊管理_60.json) | [表依赖](jobs/winning-60/table-dependencies.md) |

winning-5x：Sheet JSON；winning-60：Sheet JSON。保留原有格式、真实标识及原始 Excel，不重新转换。

## Task / Node 对应

7 组 Task 目录、10 份 SQL 实现。表名来自 SQL 的实际写入，Task 与 Node ID 来自对应 JSON；不以 DF 配置占位表名替代实际目标。

| 目标表 / Task 目录 | 实现 | 实际 DF Task 名称 | Task ID | ExecuteScript Node ID |
| --- | --- | --- | --- | --- |
| [crv_qctag_rpt](crv_qctag_rpt/) | [winning-5x.sql](crv_qctag_rpt/winning-5x.sql) | CRV_QCTAG_RPT_5X | `501330274521966592` | `514002410225664` |
| [crv_qctag_rpt](crv_qctag_rpt/) | [winning-60.sql](crv_qctag_rpt/winning-60.sql) | CRV_QCTAG_RPT_60 | `501329769863309315` | `492835587129344` |
| [outp_qctag_ae_rpt](outp_qctag_ae_rpt/) | [winning-5x.sql](outp_qctag_ae_rpt/winning-5x.sql) | OUTP_QCTAG_AE_RPT_5X | `523266650335078402` | `514002409033728` |
| [outp_qctag_chemo_rec](outp_qctag_chemo_rec/) | [winning-60.sql](outp_qctag_chemo_rec/winning-60.sql) | OUTP_QCTAG_CHEMO_REC_60 | `501350327724271619` | `492835588214784` |
| [outp_qctag_enc](outp_qctag_enc/) | [winning-5x.sql](outp_qctag_enc/winning-5x.sql) | OUTP_QCTAG_ENC_5X | `501374901379655683` | `514002411474944` |
| [outp_qctag_enc](outp_qctag_enc/) | [winning-60.sql](outp_qctag_enc/winning-60.sql) | OUTP_QCTAG_ENC_60 | `501375154782726147` | `492835589337088` |
| [outp_qctag_lis_spec](outp_qctag_lis_spec/) | [winning-5x.sql](outp_qctag_lis_spec/winning-5x.sql) | OUTP_QCTAG_LIS_SPEC_5X | `523266738381907970` | `514002412716032` |
| [outp_qctag_oper_rec](outp_qctag_oper_rec/) | [winning-5x.sql](outp_qctag_oper_rec/winning-5x.sql) | OUTP_QCTAG_OPER_REC_5X | `523267167878637570` | `514002413973504` |
| [outp_qctag_shift_rec](outp_qctag_shift_rec/) | [winning-5x.sql](outp_qctag_shift_rec/winning-5x.sql) | OUTP_QCTAG_SHIFT_REC_5X | `501409387819558914` | `514002415210496` |
| [outp_qctag_shift_rec](outp_qctag_shift_rec/) | [winning-60.sql](outp_qctag_shift_rec/winning-60.sql) | OUTP_QCTAG_SHIFT_REC_60 | `501409593977989122` | `492835590475776` |

## 跨专题同目标表待核实

门诊专项和门诊管理专业的 Winning 60 实现均写入 `public.outp_qctag_enc`，且门诊专项脚本头部保留了门诊管理专业的原导出标识。两份脚本的 Git Blob 不同，分别属于不同 DF Job / Task / Node。当前只按真实配置归属保存，不认定二者等价、不合并或覆盖 SQL。实施前须核实实际目标模型、粒度、字段覆盖、增量与调度关系，以及是否存在重复写入或覆盖风险；确认后再决定能否共用实现。参见 [另一专题的 SQL](../门诊专项/outp_qctag_enc/winning-60.sql)。

## 适配与验证

物理读写表、模型补充范围及未核实项以各 Job 表依赖清单为准。业务定义见 [02-indicators](../../../../02-indicators/)，源系统知识见 [03-sources](../../../../03-sources/)，仓库模型见 [04-models](../../../../04-models/)。

迁移基线：`4bc09f9236fea62e78533c10927d7fe99f430364`。原始目录：[门诊管理专业_5X](https://github.com/lilei921/winning-dps-reef/tree/4bc09f9236fea62e78533c10927d7fe99f430364/05-etl/label-prep/specialty-qc/%E9%97%A8%E8%AF%8A%E7%AE%A1%E7%90%86%E4%B8%93%E4%B8%9A_5X)、[门诊管理_60](https://github.com/lilei921/winning-dps-reef/tree/4bc09f9236fea62e78533c10927d7fe99f430364/05-etl/label-prep/specialty-qc/%E9%97%A8%E8%AF%8A%E7%AE%A1%E7%90%86_60)。原 Excel、JSON、SQL 按原 Blob 移动；迁移前逐一核对 SQL 与 JSON 内嵌脚本文本完全一致。未执行 SQL、未连接 DF 或数据库，不代表兼容性、业务口径和实际部署已验收。日常 SQL 研发以独立脚本为入口，应用到 DF 验证后重新导出并核对配置快照。

[返回专科质控总入口](../README.md)。
