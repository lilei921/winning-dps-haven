# 19 · DF 作业模型化 JSON 存储

2026-12-01：基于 WiNEX 患者信息 JSON 与 DF 表模型的对照，确认 JSON 应直接映射 DF 原生关系表而不是机械复制 Excel 表头。用户核实 DF 导入功能从 Job ID 出发汇集相关表，每张表单独一个 Sheet，以行列保存。

采用 [存储规范](../../08-knowledge/df/configuration-schema.md)：表名/字段名对齐模型，去除重复 columns 和空表，integer 用整数、bigint 用精确字符串。不引入自定义 ETL DSL，不拆分 Job，不删除真实配置数据。原始 Excel 不变，保留原生 GUI/API/MCP 开发验证路径。

本次试点转换 1339 行、22210 个已存在字段值，19 个非空表；旧版 sheet JSON 恢复后逐行逐字段核对，通过规范化往返。原 JSON 525827 字符，规范化 588959 字符。95 个值进行了类型归一（字符串整数转 number 等，值保持等价）。未直接访问 DF 产品源码或运行环境；映射为基于模型与样例的试点，不等于产品接口契约，未确认且无值的列禁止自动猜测。真实 Excel 原生导入、ID 重映射和其他作业样例尚待验证。

原始聊天：[19](transcripts/19-2026-12-01-df-model-oriented-json.md)。
