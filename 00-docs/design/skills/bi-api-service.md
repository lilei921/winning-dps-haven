# BI API Service 设计

## 1. 定位与边界

将 BI 产品原生 API 转为 Agent 可发现、可执行、可获取原生反馈的能力，沿用 [DF API Service](df-api-service.md) 的 OpenAPI as Contract · CLI as Runtime · Skill as Method 路线。Agent 决定目标、业务语义、授权范围和验收，`bi-api-service` 提供认证、服务路由、调用和会话方法，Restish 执行确定性请求。专业研发由 [bi-development](bi-development.md) 承担。没有必要按微服务划分两个 Skill 或提前抽象通用 API Framework。

## 2. 契约与路由

2026-12-16 基于仓库基线 `a442df7cfa62b2ac3108463c0e55da4f25adf7b7` 的两份原生 Swagger 2.0：

| 服务 | 操作 | Schema | 主要能力 |
| --- | ---: | ---: | --- |
| Metric | 1207 | 437 | 指标、口径、DWD/DWS/ADS/DIM 加工、试算、血缘 |
| Server | 602 | 223 | 认证、数据模型、指标计算、画布、组件、页面 |

11 个 Method + Path 在两份契约中相同。契约及服务身份分别管理，不按 Path 唯一推断服务，不合并同名 Schema。原始 Swagger 是产品知识快照，分别维护在 [Metric](../../../08-knowledge/bi/metric-openapi/README.md) 与 [Server](../../../08-knowledge/bi/server-openapi/README.md)。

原始契约记录内部服务地址和 `/api/v1/` 路径；[实际浏览器指标查询记录](../../../08-knowledge/bi/指标体系页面-查询接口梳理.md) 与 [质量指标查询记录](../../../08-knowledge/bi/质量指标详情API梳理.md) 显示当前已观察的外部路径使用 `/prod-api/`。不能据此批量推断所有路由或认证头。任务需提供匹配实际部署的可信对外契约或已核实的网关路径。未知路由仅阻塞该操作。

### 2.1 契约派生与分发

复用 [现有 Swagger 转换器](../../references/restish-poc/convert_swagger2.py) 生成独立 OpenAPI 3.0.3 发现快照，修正 Springfox Schema 名称、引用、非 OAuth scope 及 multipart 文件类型。保持原始 Path、Method、operationId、业务字段及类型；不把 Java Long 改为字符串。源快照与分发制品不是两个权威源。派生文件使用不可用的本地占位地址，明确仅供发现；真实请求使用任务指定的已核实契约或原生 HTTP 路径。通配路径不是可直接调用的真实 URL。

生成工具及使用方法见 [BI 产品知识](../../../08-knowledge/bi/README.md)，不要求已安装 Skill 依赖 Haven 根目录或在任务执行时重新转换。与 DF 一致，`.agents/skills/` 是维护入口，`.claude/skills/` 同内容分发。

## 3. 任务会话与原生调用

- Restish 2.3.0 为候选统一 Runtime；使用独立任务 Profile，分别注册 `bi-metric` 和 `bi-server`。切换兼容环境不需要重新导入契约，实际路由、身份、机构和会话须重新核实。
- Server 契约包含 password-key、login、loginRsa、loginUnencrypted、getUserOrgList、switchOrg、getUserByToken、logout。现有页面采集使用已登录浏览器，未核实登录算法、Token 格式、认证头、机构切换顺序与跨服务复用。不直接复制 DF 认证，不以较弱认证入口替代实际机制。
- 认证按实际前端、产品源码或已验证契约建立，核实用户、机构及操作权限；真实请求的认证材料仅在私有任务上下文维护。认证、确定性字节传输有明确重复需求且经过 POC 后再实现 helper；原生 Restish 能完成时不增加封装。
- 按实际副作用授权，GET 也可能删除口径、确认导入、执行脚本、删除索引；POST 也可能只查询。写入及执行结果未知先回查，避免自动重试。CLI/HTTP、BI 业务状态与异步终态分别判断。
- 原生 JSON/ZIP 文件传输、裸 int64 精度、响应媒体类型、上传下载等按目标场景验证；已观察字符串 ID 保留字符串，不因 Swagger 声明为 int64 而批量改写。未经验证的裸精确整数或小数传输不执行有风险的写入。

实际使用入口为 [bi-api-service](../../../.agents/skills/bi-api-service/SKILL.md)。不新增 SDK、逐 API 脚本、API Proxy 或统一状态机。

## 4. 实施与验收

| 阶段 | 最小场景 | 通过条件 | 当前状态 |
| --- | --- | --- | --- |
| P0a | Swagger 派生、静态检查 | 全部操作、Schema、参数和引用保持；文件类型适配、可重复生成 | PASS（静态检查） |
| P0b | Restish Help | 两份契约独立命令发现，确认实际命令名和参数 | BLOCKED：当前执行机无 Restish |
| P1 | 认证与路由 | 实际登录、机构核实、分别读取两服务的授权对象；会话隔离 | 待目标环境验收 |
| P2 | 查询指标及口径、模型 | 原生 DTO、身份及分页完整性 | 待验证 |
| P3 | DEV 指标修改、回读 | 实际字段更新、未影响配置保留；按需恢复 | 待验证 |
| P4 | BI 原生计算、独立验数 | 对照预期，真实终态与结果 | 待验证 |
| P5 | 原生导入导出 | 文件无损、必要依赖及跨环境恢复 | 待验证 |
| P6 | 画布配置 | 原生保存、回读、展示/交互、导出 | 待验证 |
| P7 | BI 加工 + DF 调度 | 同一加工链路执行、目标数据核对 | 待验证 |

P0a 是静态结构、参数类型及引用一致性检查，不等同完整 OpenAPI 规范验证；重复生成字节一致。不代表 Restish 已可用，也不证明线上上传、计算、认证或网关路由。当前优先完成 P0b/P1，随后与 [BI Development](bi-development.md) 联合推进 UAT → DEV 指标小闭环，不要求全量 1809 个操作实测后才开展研发。
