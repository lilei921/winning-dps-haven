# Frame API 契约快照

本目录供开发人员和 Agent 检索 Frame 文档页面发布的接口及模型。内容按采集时 Swagger 2.0 契约生成。

## 使用入口

1. 在 [接口索引](api-index.md) 按业务、路径或 operationId 查找接口，进入对应标签的详情。
2. 接口详情保留参数、响应和完整操作定义；请求体在 Swagger 2.0 的 `in: body` 参数中。可通过链接查看模型，或查阅 [模型索引](model-index.md)。
3. 阅读 [使用约定与待核项](conventions.md)；有疑问时核对 [Swagger 原始快照](openapi/swagger.json)。

## 来源与范围

- 采集日期：2026-12-11（Asia/Shanghai）。
- 文档页面：`http://172.17.1.96:8888/userService/doc.html`，分组为 `default`。
- 原始契约：`http://172.17.1.96:8888/userService/v2/api-docs`，HTTP 200；Swagger 2.0，文档版本 1.0。
- 快照包含 158 个路径、158 个 HTTP 操作（122 个 POST、36 个 GET）、75 个模型、10 个标签。范围以页面提供的整个 `default` 分组为准，包含 DataFactory、DataIntegration 等标签，不限于名称含“框架”的标签。
- 仅采集接口定义，没有逐个调用接口；字段实际值、权限、业务规则和副作用均未验证。文档是该环境当时的快照，不能保证覆盖其他版本或环境。

## 更新

从目标环境重新采集 Swagger JSON，核对来源和版本后替换 `openapi/swagger.json`，执行：

```powershell
python -X utf8 08-knowledge/df/frame-openapi/generate.py
```

生成器不访问服务，也不会清理旧文件。若标签或模型分组发生变化，应检查不再引用的生成文件，并核对索引、模型、数量与本页来源信息。人工补充的语义应单独维护，避免被生成器覆盖。
