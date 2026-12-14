# BI 指标服务 API 契约快照

本目录供开发人员和 Agent 检索 BI 指标服务发布的接口及模型。内容按采集时 Swagger 2.0 契约生成。

## 使用入口

1. 在 [接口索引](api-index.md) 按业务、路径或 operationId 查找接口，进入对应标签的详情。
2. 接口详情保留参数、响应和完整操作定义；请求体在 Swagger 2.0 的 `in: body` 参数中。可通过链接查看模型，或查阅 [模型索引](model-index.md)。
3. 阅读 [使用约定与待核项](conventions.md)；有疑问时核对 [Swagger 原始快照](openapi/swagger.json)。

## 来源与范围

- 采集日期：2026-12-14（Asia/Shanghai）。
- 文档页面：`http://172.17.1.163:36001/doc.html#/home`。
- 分组配置：`http://172.17.1.163:36001/swagger-resources`，包含 `default`、`即系分析`。
- 原始契约：`http://172.17.1.163:36001/v2/api-docs`，HTTP 200；Swagger 2.0，文档版本 1.0。
- `default` 快照包含 1201 个路径、1207 个 HTTP 操作（685 个 POST、520 个 GET、1 个 DELETE、1 个 PUT）、437 个模型、150 个主标签。
- 采集时核对了 `即系分析` 分组的 12 个操作，均已包含在 `default` 中，因此仅保存 `default`，不重复维护分组快照。
- 快照覆盖该分组公布的全部接口，包含指标、口径、血缘、交付、即时分析及框架管理等标签，不应将标签名称直接视为 Agent 可执行权限。
- 仅采集和解析接口定义，没有逐个调用业务接口；字段实际值、权限、业务规则和副作用均未验证。本文档是该环境当时的快照，不能保证覆盖其他版本或环境。

## 更新

从目标环境重新采集 Swagger JSON，核对来源、分组覆盖关系和版本后替换 `openapi/swagger.json`，执行：

```powershell
python -X utf8 08-knowledge/bi/metric-openapi/generate.py
```

生成器不访问服务，也不会清理旧文件。若标签或模型分组发生变化，应检查不再引用的生成文件，并核对索引、模型、数量与本页来源信息。人工补充的语义应单独维护，避免被生成器覆盖。
