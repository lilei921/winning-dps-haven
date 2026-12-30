# BI API References

面向 BI API 调用的可移植参考知识。按当前任务渐进读取对应功能域文档；不需要外部 Haven Workspace 即可使用本目录。

## 功能域索引

| 功能域 | 主要服务 | 读取入口 |
| --- | --- | --- |
| 登录、机构、Cookie / Bearer 会话、路由、注销 | Server | [authentication.md](authentication.md) |
| 指标列表、详情、保存、维度映射、下钻、字典、导入导出 | Metric / Server | [indicator.md](indicator.md) |
| 指标口径、依赖口径与公共口径 | Metric | [caliber.md](caliber.md) |
| DWD / DWS / ADS / DIM 加工配置与 SQL 预览 | Metric | [processing.md](processing.md) |
| 默认计算、实时取数/SQL、模型计算与专业级异步试算 | Metric / Server | [calculation.md](calculation.md) |
| 数据模型与数据源（含明文凭据警告） | Server | [datamodel.md](datamodel.md) |
| 报表、画布、过滤器、共享组件定义与页面配置 | Server | [screen-page.md](screen-page.md) |

## 执行方法与离线检索

- [Restish 调用方法](restish.md)：`chmod 600` 约束、`bi-auth.mjs` / `bi-call.mjs` 统一用法、直连服务契约剥离 `securitySchemes`、大整数保真与三层结果判定。
- [功能域总览与已知缺陷](operations.md)：双服务跨契约总览、11 个同名路径约束、高危 GET 清单及 2 处源契约路径参数缺陷。
- **离线检索与单接口 Schema 透视**（不发起网络请求）：
  ```shell
  # 按关键字检索精确网关路径与 Swagger 路径（Metric 1229 + Server 607）
  node "<skill-dir>/scripts/bi-catalog.mjs" lookup <keyword> [--service metric|server|all]

  # 直接查看单接口的参数与请求体 Schema 字段
  node "<skill-dir>/scripts/bi-catalog.mjs" inspect <metric|server> <method> <path>

  # 验证 Restish 2.3.0 加载两份契约并校验全部文档接口声明与命令引用
  node "<skill-dir>/scripts/bi-catalog.mjs" --check
  ```

## 契约快照与来源维护

- [Metric OpenAPI](openapi/metric.openapi.json)：OpenAPI 3.0.3，派生自 `08-knowledge/bi/metric-openapi/openapi/swagger.json`（2026-12-28 采集，1229 操作 / 447 Schema，Restish 2.3.0 顶层可见 1227 命令，其中 750 个带数字后缀）。
- [Server OpenAPI](openapi/server.openapi.json)：OpenAPI 3.0.3，派生自 `08-knowledge/bi/server-openapi/openapi/swagger.json`（2026-12-28 采集，607 操作 / 223 Schema，Restish 2.3.0 顶层可见 604 命令，其中 290 个带数字后缀）。
- 两份派生契约仅用于离线发现（内置不可路由占位地址 `http://127.0.0.1:1`），真实调用统一经 `bi-auth.mjs` + `bi-call.mjs` 执行。各功能域表中的 `effect` 标明接口副作用（`read` / `write` / `exec` / `delete`），并明确区分 **已真机实测 PASS**、**历史页面实测** 与 **契约已核对（待实测）**。
