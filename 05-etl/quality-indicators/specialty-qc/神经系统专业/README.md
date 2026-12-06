# 神经系统专业

## 作业及适用范围

两套作业按公司级系统组合标识组织；各业务系统具体厂商产品版本、模型兼容性及现场数据结果仍待核实。原生 Job 配置及表依赖在 jobs/；同一目标加工逻辑的独立 SQL 集中维护，保留完整脚本。设计依据见 [09 ETL 工程资产与目录设计](../../../../00-docs/design/09-etl-assets-and-directory-design.md)。

| 组合 | 原生配置 | Job ID | 表依赖 |
| --- | --- | --- | --- |
| winning-5x | [Excel](jobs/winning-5x/神经系统专业_5X_20261202091826.xlsx) / [JSON](jobs/winning-5x/神经系统专业_5X.json) | 501349979831920640 | [表依赖](jobs/winning-5x/table-dependencies.md) |
| winning-60 | [Excel](jobs/winning-60/神经系统专业_60_20261201112357.xlsx) / [JSON](jobs/winning-60/神经系统专业_60.json) | 501348867435390979 | [表依赖](jobs/winning-60/table-dependencies.md) |

5X JSON 为 Sheet 结构（保留未确认重复列），60 JSON 为模型化结构；原样保留，不转换格式。两套 Job 中登记的源系统版本 V1.0 不能证明各独立业务系统产品实际版本。

## Task / Node 对应

每组对应同名目标表 public.<Task 目录名>；以下 ID 来自对应 JSON 快照。DF 配置中 ExecuteScript 的表名及默认 schema 为配置占位，以 SQL 实际读写表为准。

| 目标表 / Task 目录 | 实现 | DF Task 名称 | Task ID | ExecuteScript Node ID |
| --- | --- | --- | --- | --- |
| [neu_qctag_inp_cag](neu_qctag_inp_cag/) | [winning-5x.sql](neu_qctag_inp_cag/winning-5x.sql) | NEU_QCTAG_INP_CAG_5X | 501349979831920643 | 514006426120192 |
| [neu_qctag_inp_cag](neu_qctag_inp_cag/) | [winning-60.sql](neu_qctag_inp_cag/winning-60.sql) | NEU_QCTAG_INP_CAG_60 | 501349159493167107 | 492830375395328 |
| [neu_qctag_inp_cas](neu_qctag_inp_cas/) | [winning-5x.sql](neu_qctag_inp_cas/winning-5x.sql) | NEU_QCTAG_INP_CAS_5X | 501349979831920644 | 514006427299840 |
| [neu_qctag_inp_cas](neu_qctag_inp_cas/) | [winning-60.sql](neu_qctag_inp_cas/winning-60.sql) | NEU_QCTAG_INP_CAS_60 | 501349314111989762 | 492830376509440 |
| [neu_qctag_inp_ci](neu_qctag_inp_ci/) | [winning-5x.sql](neu_qctag_inp_ci/winning-5x.sql) | NEU_QCTAG_INP_CI_5X | 501349979831920647 | 514006428590080 |
| [neu_qctag_inp_ci](neu_qctag_inp_ci/) | [winning-60.sql](neu_qctag_inp_ci/winning-60.sql) | NEU_QCTAG_INP_CI_60 | 501349548187707394 | 492830377582592 |
| [neu_qctag_inp_ep_cse](neu_qctag_inp_ep_cse/) | [winning-5x.sql](neu_qctag_inp_ep_cse/winning-5x.sql) | NEU_QCTAG_INP_EP_CSE_5X | 501349979831920648 | 514006429818880 |
| [neu_qctag_inp_ep_cse](neu_qctag_inp_ep_cse/) | [winning-60.sql](neu_qctag_inp_ep_cse/winning-60.sql) | NEU_QCTAG_INP_EP_CSE_60 | 501349743608719362 | 492830378680320 |
| [neu_qctag_inp_pd](neu_qctag_inp_pd/) | [winning-5x.sql](neu_qctag_inp_pd/winning-5x.sql) | NEU_QCTAG_INP_PD_5X | 501349979831920651 | 514006431027200 |
| [neu_qctag_inp_pd](neu_qctag_inp_pd/) | [winning-60.sql](neu_qctag_inp_pd/winning-60.sql) | NEU_QCTAG_INP_PD_60 | 501349900375025667 | 492830379786240 |

## 适配与验证

[癫痫政策影响分析](../../../../02-indicators/quality-indicators/specialty-qc/神经系统专业/%E7%99%AB%E7%97%AB%E6%94%BF%E7%AD%96%E5%BD%B1%E5%93%8D%E5%88%86%E6%9E%90.md) 记录20项编码映射及育龄期女性等现有实现的静态差异；不作为已审批的 SQL 修改要求。

实际物理依赖以两份表依赖清单为入口（5X：15 张去重来源表候选、5 张写入表；60：32 张去重来源表、5 张写入表），归属及字段需在实际数据库核实。源系统知识见 [03-sources](../../../../03-sources/)，ODS/HDW 模型见 [04-models](../../../../04-models/)。业务口径以经确认的 [02-indicators](../../../../02-indicators/) 为准，育龄期女性癫痫宣教的待核实差异见 [指标设计案例](../../../../00-docs/design/08-indicator-knowledge-and-analysis.md#6-实际案例育龄期女性癫痫患者妊娠宣教执行率)，不因目录迁移修订口径。

迁移基线：`f6c7acc2af2003a6ae47989f19a23a31c0bd2a34`。历史讨论中的原路径可在该固定 Commit 查阅：[5X](https://github.com/lilei921/winning-dps-reef/tree/f6c7acc2af2003a6ae47989f19a23a31c0bd2a34/05-etl/label-prep/specialty-qc/神经系统专业_5X)、[60](https://github.com/lilei921/winning-dps-reef/tree/f6c7acc2af2003a6ae47989f19a23a31c0bd2a34/05-etl/label-prep/specialty-qc/神经系统专业_60)。本次仅迁移目录、更新引用；两份原始 Excel、两份 JSON、十份 SQL 按原 Git Blob 移动。迁移前逐一核对 Task/Node 和 SQL 与 JSON 脚本文本完全一致。未执行 SQL、未连接 DF 或数据库，不代表实际兼容性、业务口径或部署验收通过。

独立 SQL 为文本研发入口，DF 验证后重新导出并核对 Job 快照。已有业务定义、模型及可复用知识通过引用连接；新增适配时仅增加实际需要并行维护的实现。
