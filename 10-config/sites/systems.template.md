# 现场业务系统清单（模板）

> 仅为非敏感空白模板。以下行是待填写占位，不表示系统实际部署或未建设。真实清单请在获准私有环境维护，不提交公共 Git。

- 现场标识：
- 适用环境 / 院区 / 业务范围：
- 清单版本或核实日期：
- 维护责任人：

| 系统代码 (system) | 系统名称 (system_name) | 厂商 (vendor) | 产品 (product) | 实际版本 (version) | 兼容族 (compatibility_family) | 数据库类型 (db_type) | 模型版本 (model_version) | 知识引用 (knowledge_ref) | 数据提供方式 (data_provision) | 实例标识 (instance_id) / 适用范围 (scope) | 核实状态 (verification_status) | 核实依据 (evidence) | 备注 (notes) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 待填写 | 待填写 | 待核实 | 待核实 | 待核实 | 待核实 | — | — | — | — | — | 待核实 | — | — |

填写规则及必要性见 [13 实施验证工作流程](../../00-docs/design/13-implementation-validation-workflow.md#31-现场业务系统清单site-system-inventory)；系统代码引用 [医院系统字典](../../03-sources/医院系统字典.md)。多实例或不同适用范围分别登记；实际不存在的系统须经现场确认后标记未建设，未调查不等于未建设。已核实应提供授权证据引用，兼容性需另按实际 Job/Task 核实。数据提供方式按需登记原始业务库、中间库或接口等；具体资源绑定在同一现场目录的专属 Environment Profile 维护，避免重复。真实清单不记录密码、Token、实际数据源 ID、连接字符串或其他不必要的敏感信息。
