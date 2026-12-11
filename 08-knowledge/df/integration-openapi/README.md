# 集成调度 API 契约快照

本目录面向 Agent 和开发人员，覆盖采集时 Swagger 所公布的全部接口及 Schema。

## 使用入口

1. 先按业务名、路径或 operationId 搜索 [接口索引](api-index.md)，进入对应标签的接口详情。
2. 接口详情列出参数，以及 OpenAPI 原样声明的请求体和各 HTTP 状态响应；通过模型链接继续查看嵌套结构，也可直接检索 [模型索引](model-index.md)。
3. 使用前阅读 [使用约定与待核项](conventions.md)。结构有疑问时，以 [OpenAPI 原始快照](openapi/openapi.json) 为本目录的数据依据，实际开发还需核实目标版本和服务行为。
4. 涉及作业和任务的真实调用，可参考现有 [API 调用说明](../README.md) 和 [页面调用采集](../job-dev-1211/README.md)。这些实测样本与本次 Swagger 快照的采集时间、版本可能不同，应分别核对，不能直接视作所有接口的契约。
   其中 [pageEtlJob 实测](../page-etl-job/README.md)包含通过网关请求头、请求体及两次成功响应的记录。

## 数据来源与范围

- 采集日期：2026-12-11（Asia/Shanghai）。
- Swagger UI：`http://172.17.1.96:6810/swagger-ui/index.html`。
- OpenAPI：`http://172.17.1.96:6810/v3/api-docs/v1`，HTTP 200；OpenAPI 3.0.1，文档版本 3.2.1。
- 快照包含 284 个路径、323 个 HTTP 操作和 333 个 Schema；包含业务、框架、监控和管理接口。323 包含 HEAD、OPTIONS 等方法；若只统计 GET、POST、PUT、DELETE、PATCH，则为 311。
- 仅采集接口定义，没有逐个调用业务接口，没有确认每个字段的实际值或业务规则。

## Agent 使用规则

- 以方法和完整路径确定接口；operationId 和标签供检索，不假设名称全局唯一或代表业务含义。
- 阅读完整的参数、请求体、响应及递归引用的模型；保留类型、格式、枚举和嵌套结构。
- OpenAPI 未写明的字段含义、必填条件、认证、错误码、调用顺序和副作用均标为待确认，不自行补造。
- 编写代码前核对目标环境和现有客户端；写入、执行、删除等接口需理解其副作用。记录实测证据时脱敏，并区分真实报文与构造示例。

## 更新

重新从对应环境的 OpenAPI 地址采集快照，确认版本和来源后替换 `openapi/openapi.json`，运行：

```powershell
python -X utf8 08-knowledge/df/api/integration-openapi/generate.py
```

生成器不会访问服务，也不会清理旧文件；更新标签或模型分组后，应检查并删除本目录中不再引用的旧生成文件，核对索引、数量和差异，并同步更新本页采集日期、版本和统计。人工补充的语义应单独维护，避免被生成器覆盖。
