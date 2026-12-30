# BI API Service 设计

## 1. 定位与边界

将 BI 产品原生 API 转为 Agent 可发现、可执行、可获取原生反馈的能力，沿用 [DF API Service](df-api-service.md) 的 OpenAPI as Contract · CLI as Runtime · Skill as Method 路线。Agent 决定目标、业务语义、授权范围和验收，`bi-api-service` 提供认证、服务路由、调用和会话方法，Restish 执行确定性请求。专业研发由 [bi-development](bi-development.md) 承担。没有必要按微服务划分两个 Skill 或提前抽象通用 API Framework。

## 2. 契约与路由

2026-12-28 基于 `172.17.1.163:16002`（Metric）与 `172.17.1.163:15004`（Server）的两份原生 Swagger 2.0：

| 服务 | 操作 | Schema | 主要能力 |
| --- | ---: | ---: | --- |
| Metric | 1229 | 447 | 指标、口径、DWD/DWS/ADS/DIM 加工、试算、血缘 |
| Server | 607 | 223 | 认证、数据模型、指标计算、画布、组件、页面 |

11 个 Method + Path 在两份契约中相同。契约及服务身份分别管理，不按 Path 唯一推断服务，不合并同名 Schema。原始 Swagger 是产品知识快照，分别维护在 [Metric](../../../08-knowledge/bi/metric-openapi/README.md) 与 [Server](../../../08-knowledge/bi/server-openapi/README.md)。

原始契约记录内部服务地址和 `/api/v1/` 路径；[实际浏览器指标查询记录](../../../08-knowledge/bi/指标体系页面-查询接口梳理.md) 与 [质量指标查询记录](../../../08-knowledge/bi/质量指标详情API梳理.md#L66-L71) 显示已观察的外部路径使用 `/prod-api/`，且 screenFilter/listAllByScreen 的页面 GET 与 Swagger POST 不一致。不能批量替换前缀或推断 Method、请求形式、认证头。按任务使用可信对外契约生成命令，或直接用已核实的 Method + 网关路径执行 Restish 原生 HTTP 请求；未知路由仅阻塞该操作。

### 2.1 契约派生与分发

复用 [现有 Swagger 转换器](../../references/restish-poc/convert_swagger2.py) 生成独立 OpenAPI 3.0.3 发现快照，修正 Springfox Schema 名称、引用、非 OAuth scope 及 multipart 文件类型。保持原始 Path、Method、operationId、业务字段及类型；不把 Java Long 改为字符串。源快照与分发制品不是两个权威源。派生文件使用不可用的本地占位地址，明确仅供发现；真实请求使用任务指定的已核实契约或原生 HTTP 路径。通配路径不是可直接调用的真实 URL。

派生工具校验操作、Schema 数量、参数类型、引用与路径参数一致性，报告源契约的路径缺陷；派生过程不得引入新缺陷或猜测修复原始路由。完整源快照及发现快照保留，存在路径异常的操作需核实对外接口后才可实际调用。若其影响 Restish 整份契约加载，再以真实证据决定最小隔离方式。生成工具及使用方法见 [BI 产品知识](../../../08-knowledge/bi/README.md)，不要求已安装 Skill 依赖 Haven 根目录或在任务执行时重新转换。与 DF 一致，`.agents/skills/` 是维护入口，`.claude/skills/` 同内容分发。

## 3. 任务会话与原生调用

- 采用官方 Restish 2.3.0 作为 BI API CLI Runtime 路线；使用独立任务 Profile，按实际需要注册 `bi-metric`、`bi-server` 或已核实的原生 HTTP 网关。兼容环境可复用可信契约，实际路由、身份、机构或会话变化时重新核实对应上下文。
- Server 契约包含 password-key、login、loginRsa、loginUnencrypted、getUserOrgList、switchOrg、getUserByToken、logout。现有页面采集使用已登录浏览器，未核实登录算法、Token 格式、认证头、机构切换顺序与跨服务复用。不直接复制 DF 认证，不以较弱认证入口替代实际机制。
- 认证按实际前端、产品源码或已验证契约建立或复用有效任务会话，核实用户、机构及本次任务所需服务的权限；跨服务任务才核实相应服务认证兼容性。离线发现及公开接口不要求业务会话。真实认证材料仅在私有任务上下文维护。原生 Restish 能完成时不增加封装，认证或字节传输确有稳定重复需求并经过 POC 后才实现 helper。
- 按实际副作用授权，GET 也可能删除口径、确认导入、执行脚本、删除索引；POST 也可能只查询。写入及执行结果未知先回查，避免自动重试。CLI/HTTP、BI 业务状态与异步终态分别判断。
- 原生 JSON/ZIP 文件传输、响应媒体类型及上传下载按目标场景验证。已有 [Restish 2.3.0 Mock 证据](../../references/restish-poc/2026-12-12-openapi-cli-a06-a11-results.md#L25-L55) 表明 Windows 的 @file 结构化输入存在裸长整数精度损失，stdin 保留所测字段、值及类型；JSON 文本会重新序列化。优先使用已验证的 stdin 方法，不批量改写 ID 类型，未覆盖的精确数字、平台及请求形态按风险补充验证。

实际使用入口为 [bi-api-service](../../../.agents/skills/bi-api-service/SKILL.md)。不新增 SDK、逐 API 脚本、API Proxy 或统一状态机。

## 4. 实施与验收

| 阶段 | 最小场景 | 通过条件 | 当前状态 |
| --- | --- | --- | --- |
| P0a | Swagger 派生、静态检查 | 操作、Schema 数量、参数类型、引用和生成字节一致；路径参数异常明确报告 | PASS（派生一致性 PASS；源路径参数有效性 FAIL：Metric 1、Server 1，无新增） |
| P0b | Restish Help | 两份契约独立命令发现，确认实际命令名和参数 | PASS（Restish 2.3.0 实测：Metric 1227 命令含 750 重名后缀，Server 604 命令含 290 重名后缀；须 `chmod 600`；`bi-catalog.mjs --check` 通过） |
| P1 | 认证与路由 | 实际认证、机构与各服务授权读取、会话隔离；分服务独立验证 | **PASS**（2026-12-28 实测：`8090/prod-api` → `/api/v1` 网关重写、Cookie `WiNEX_BI_SESSION_15004` `v1.<base64(jwt)>` 与 `Authorization: Bearer` 双模式均通过；`bi-auth.mjs` + `bi-call.mjs` 实测 `8090` 网关及直连 `16002` Metric、`15004` Server 跨服务 Token 通用且隔离会话正常；注：`loginRsa` 在开启验证码环境须经外部会话令牌注入，`tools/accessToken` 返回 `10052`） |
| P2 | 查询指标及口径、模型 | 原生 DTO、身份及分页完整性 | **PASS**（2026-12-28 实测：`queryIndicatorList`、`queryIndicatorDetailByBusinessCode`、`getCaliberDefineDetail`、`report/get/{id}`、`screen/get/{id}`、`dvDataModel/list` 均返回 `success: true`，核实 `count` 与长整数 ID 均为字符串、`screen.config` 为 JSON 字符串） |
| P3 | DEV 指标修改、回读 | 实际字段更新、未影响配置保留；按需恢复 | **PASS**（2026-12-28 实测：按两段串行协议 `saveIndicatorInfo` → `saveCaliberDetail` 完成**原子 / 派生 / 复合**三类临时草稿指标新建、回读、主表定向更新、**既有口径明细修改（保留原 `detailId`）**及 `deleteIndicatorByBusinessCode` 删除清理，回读确认总指标数精准恢复 `32` 且零残留） |
| P4 | BI 原生计算、独立验数 | 对照预期，真实终态与结果 | 部分实测：只读计算（`dvDataModel/cal`、`paraCal`、`indicator/getDataSql`、`appIndicator/defaultCalc`）真机 PASS；`deliverGuide/trial-runs`（`runJob: false`）实测到达后端但当前 `16002` 库表未就绪报 `10000: SQLGrammarException`（BLOCKED） |
| P5 | 原生导入导出 | 文件无损、必要依赖及跨环境恢复 | 部分实测：只读导出（`exportIndicatorBatch` 11 KB ZIP 含 7 类 JSON 与依赖指标、`screen/export` 7.54 MB ZIP 含模型/SQL/过滤器）真机 PASS；导入恢复待授权 DEV/UAT 验证 |
| P6 | 画布配置 | 原生保存、回读、展示/交互、导出 | 部分实测：只读查询（`report/get`、`screen/get`、`filter/get`、`filter/item/list`）与 `screen/export` 真机 PASS；保存回读待授权 DEV 验证 |
| P7 | BI 加工 + DF 调度 | 同一加工链路执行、目标数据核对 | 部分实测：四层 `queryTablelist` 与 DWS/ADS/DIM `previewEtlSql` 真机 PASS；加工写入与 DF 调度联动待授权验证 |

2026-12-28 已基于新端口快照重新运行生成和 `--check`，并完成 **P0a / P0b / P1 / P2 / P3** 真机验收（含 P4 只读计算、P5 只读 ZIP 导出、P7 四层加工列表与 SQL 预览；`deliverGuide/trial-runs` 因当前测试库表缺口报 `SQLGrammarException` 阻塞）及 `bi-auth.mjs`、`bi-call.mjs`、`bi-catalog.mjs`、7 份分功能域接口参考与 15 项单测/Restish 集成测试落地。两处源路径参数缺陷见 [功能域与契约](../../../.agents/skills/bi-api-service/references/operations.md)，诊断状态与派生一致性分开；不等同完整 OpenAPI 规范验证。后续按真实研发任务推进 P5 导入、P6 画布保存与 P7 加工/DF 调度闭环，不要求全量 1836 个操作实测。
