# DF API Service Skill 设计方案

日期：2026-12-14  
状态：Restish 唯一 Runtime 切换实现；正式环境及完整场景验收待完成  
Skill：`df-api-service`

## 1. 定位

让 Human / Agent 在已确定的环境、机构和授权范围内，依据 DF 原生 OpenAPI 自主发现、调用 API 并取得可信的原生结果。采用 **OpenAPI as Contract · CLI as Runtime · Skill as Method**，固定官方 Restish v2.3.0；不自行实现 HTTP Client、通用 API 网关、SDK 或逐接口 CLI 封装。

正式技术方案与产品契约要求见 [03 平台能力 · OpenAPI 与 CLI Runtime](../03-platform-capabilities.md#openapi-与-cli-runtime)；选型过程及验证依据见 [OpenAPI CLI 讨论](../../discussions/2026-12-12-openapi-cli-runtime.md) 和 [真实 DF POC](../../references/restish-poc-df/README.md)。本文件定义 DF API Skill 的实现与验收设计，实际执行使用随 Skill 分发的 [SKILL.md](../../../.agents/skills/df-api-service/SKILL.md)。

## 2. 职责

| 对象 | 职责 |
| --- | --- |
| Agent | 决定任务目标、操作对象、调用顺序、业务语义及后续处置 |
| df-api-service | 提供 DF API 发现、认证与机构上下文、原生请求与响应、调用结果识别及必要执行边界的方法 |
| Restish | 从 OpenAPI 生成命令，处理参数、HTTP 请求、响应和文件传输 |
| DF / Frame | 维护原生 API 契约、网关路由、认证授权、业务逻辑与事实 |
| df-etl-development | ETL 专业研发方法、Native DTO 编辑与回读、运行实例关联、终态及数据验收 |
| 任务启动机制 | 提前准备本次环境、机构、契约、凭据和授权范围 |
| Rondo CLI | 研发交付的确定性校验、执行与事实管理；不重复封装 DF API 或替代 Restish |

```mermaid
flowchart LR
  A["Agent / 专业 Skill"] --> S["df-api-service<br/>调用方法"]
  S --> R["Restish v2.3.0"]
  R --> N["DF Nginx 网关"]
  N --> F["Frame"]
  N --> I["Integration"]
  F -. OpenAPI .-> R
  I -. OpenAPI .-> R
```

调用能力覆盖 DF 对外授权 API（不限于 ETL）；不把所有操作均视为已验证或默认可执行。Restish 能力之外的 ETL 研发、部署、回流、长任务轮询、业务数据断言不在本 Skill 内实现。API 返回业务失败可以识别，但由调用者决定业务处置。

## 3. 最小文件结构

当前分发结构：

```text
df-api-service/
  SKILL.md
  .gitignore
  assets/
    config.example.json
    config.json                 # 本机实际配置，不入库
  references/
    README.md
    restish.md
    authentication.md
    job.md
    task.md
    schedule.md
    datasource.md
    metadata.md
    environment.md
    log.md
    upgrade.md
    openapi/                    # 仅在离线分发或临时兼容确有必要时携带匹配契约
  scripts/
    df-auth.mjs                 # 最小认证辅助
    df-auth.test.mjs
    df-call.mjs                 # 跨平台原生命令及字节传输
    df-restish.integration.test.mjs
```

使用 Restish 原生命令发现能力；业务执行通过薄字节传输入口保留原生命令、任务会话和文件描述符。不保留通用 request JSON 外层协议，也不为每个接口复制命令定义；不增加与 Restish 重复的请求解析、HTTP、重试或断言引擎。认证 helper 使用 Node.js 内置模块，无新增第三方依赖。功能域 references 按需读取，只维护 OpenAPI 难以表达的 DF 语义、真实路由差异、关键调用组合和证据边界，不逐接口重抄完整 Schema。

Skill 内部路径相对于自身安装目录；运行时解析为绝对路径，业务过程文件路径由调用方在获准的私有目录内明确，不强制项目目录、层级或命名。独立安装至 Multica 或其他 Agent 环境不依赖 Haven 仓库结构。仓库内 .agents 与 .claude 两份分发内容保持一致。

## 4. 任务配置和契约

### 4.1 配置

保留 Skill 自身 assets/config.json 作为独立运行入口，assets/config.example.json 仅为无密钥模板。任务启动前提供当前环境的一份配置，不在 Skill 长期维护全量医院或环境目录。可显式指定任务专用配置文件，以避免并发任务覆盖共享配置。当前任务最小配置：

```json
{
  "baseUrl": "https://df.example.invalid",
  "userId": "your-user",
  "orgId": "your-org-id",
  "passwordEnv": "DF_PASSWORD",
  "integrationSpec": "/absolute/path/integration.openapi.json"
}
```

baseUrl 为已授权网关 origin；orgId 保留字符串。integrationSpec 可选，指定与当前部署兼容的可信 OpenAPI 3.0.x 文件；相对路径按配置文件位置解析，默认使用内置快照。密码优先通过获准环境变量注入；本机私有密码配置不得提交共享 Git。任务启动机制可从 Haven 10-config 准备这些输入，但本 Skill 不直接查找 Haven 根目录或重新选择环境。

认证 helper 在当前任务私有目录生成显式 Restish 配置（df-frame / df-integration 各自注册、同一获准 origin、绝对 spec_files 路径），不依赖用户全局配置或手工 api connect。只使用当前任务环境；同兼容契约切换环境可复用契约文件，不必重新导入；切换身份、环境或机构必须重新建立认证上下文。并发任务各用独立配置和会话，不跨任务复用 Token。私有目录、配置及敏感输出在 Windows/Linux 按实际权限保护；会话复用与清理由 [Restish 会话生命周期](../../../.agents/skills/df-api-service/references/restish.md#会话生命周期) 统一定义。任务结束默认清理不再需要的认证材料，明确获准保留当前会话时仅在受保护私有位置保留；不将本地 logout 误作服务端撤销。

### 4.2 契约

正式路径优先消费 DF 产品发布的、与部署版本一致的 OpenAPI；各微服务独立契约。产品负责真实对外 paths / servers、operationId、认证头、机构参数、请求响应、文件媒体类型及 Wire Format。Skill 不持久维护第二套产品 API 定义。

Integration 使用可信产品契约生成命令。与已确认同源网关匹配且只包含产品路径的外部契约直接使用；内置快照或含框架内部路径的契约只做必要的网关适配和产品范围投影。Frame Swagger 2.0 与真实网关路径不完全一致；仅认证使用已实测的两操作最小契约，其他已确认 Frame 数据源路由使用 Restish 原生 HTTP 命令和独立的受保护 gateway.json Profile。未知路由不得猜测；产品正式 OpenAPI 就绪后直接消费，不长期维护人工接口投影。

## 5. 调用方法

### 5.1 准备与认证

1. 确认 Restish 版本、任务配置、契约和实际授权范围；生成当前任务的显式配置。拒绝非目标 origin、未确认路由和远程契约指定的可执行 helper。
2. 通过 Restish 调用 Frame getHospitalInfo，按指定 orgId 唯一匹配当前机构，不从样本中选择机构。
3. helper 复用 DF 前端 AES-256-CBC 加密算法，生成登录请求；通过 Restish 调用 userLogin，检查业务成功和非空 portal_accessToken。
4. 将 Authorization: datafactory@<token> 与 Accept-system-org 注入当前任务受保护 API 配置，保留契约所需 orgId Query。公开机构查询及登录不携带 Token。认证 helper 可调度 Restish 完成上述流程，但不得直接发起 HTTP、自动认证回调或透明重放请求。
5. 缺配置、机构不匹配、认证失败或过期时停止受影响调用；重新认证后由调用者按实际结果及授权决定是否重新执行。清理敏感登录中间文件。

认证固定流程是确定性能力；Agent 不需要自行加密或手工复制 Token。

### 5.2 发现和执行

在当前配置下通过原生 Help 发现命令及参数，结合 OpenAPI 和相关 references 确认调用语义。以下为已验证版本的命令形式示意；config 路径和业务参数以实际生成配置与 Help 为准。

```sh
restish --rsh-config /absolute/path/restish.json df-integration --help
restish --rsh-config /absolute/path/restish.json df-integration <operation> --help
```

`df-call.mjs` 绑定当前任务会话并传递原生命令与文件描述符；参数语义由 Restish 处理，不在 helper 中声明或维护业务读写分类。实际调用协议见 [Restish 调用方法](../../../.agents/skills/df-api-service/references/restish.md)。Agent 判断副作用及对象授权，服务端权限为最终边界；helper 不宣称校验所有机构位置参数和业务 DTO。任务启动机制负责实际网络出站及私有目录条件，避免凭据或正文经重定向传递给非目标 origin。

### 5.3 结果

| 层次 | 处理 |
| --- | --- |
| HTTP / CLI | 依据退出码、HTTP 状态及错误输出确认传输；失败时保留已取得证据 |
| DF 业务 | 依据真实响应信封或直接 DTO 判定；HTTP 200 不代表 success |
| 异步任务 | 提交成功仅证明接受；实例关联、终态及数据结果由专业调用者负责 |

原生响应保存为字节文件，stdout 与 stderr 分离；不带 filter、格式转换或 collection，避免 Shell 文本重定向破坏原始 JSON 或二进制，必要时使用已验证的字节捕获。需要解析时读取副本，不改写原始响应。上传下载以真实媒体类型和目标场景测试为准。

Java Long 已按 String 传输的 ID 保持字符串，不按字段名机械转换。真实 B05 仅证明所测 DTO 无损；裸 int64 的 A06 失败仍存在。若当前请求含超安全整数或精确小数，须先验证该文件传输路径无损，否则阻塞该操作；不以输出无损推断输入无损。不自动尝试其他 HTTP Runtime。

调用结果未知时先回查；不自动重发写入、执行或删除。不新增通用运行状态机、持久审计系统或固定 evidence DTO；仅按当前任务保存必要响应、错误和事实证据，禁止向共享 Git 写入敏感信息。

## 6. 实施及验收

正式执行统一采用 Restish；不自动回退至其他 HTTP Runtime。当前执行脚本仅维护认证、必要契约适配、会话及原生字节传输。`df-auth.mjs` 负责 DF 特有认证与本次任务会话；`df-call.mjs` 仅传递原生命令及文件描述符，具体调用方法以 [SKILL.md](../../../.agents/skills/df-api-service/SKILL.md) 与 [Restish 说明](../../../.agents/skills/df-api-service/references/restish.md) 为准。两个分发目录保持一致。

验收不以切换代码或命令可发现代替真实业务成功。现有两阶段 POC 已报告 DEV 认证、真实 DTO 查询与保存回读、调试及部分调度场景；原始限制仍保留。新 Skill 的真实 Restish 集成、真实 DEV/UAT、Windows/Linux 以及安全验收尚待执行。

| 范围 | 验收 |
| --- | --- |
| 本地 Runtime | Restish 2.3.0、完整产品契约发现、两环境隔离、认证失败与清理、生成读写命令、Frame 原生 HTTP、原始字节和禁止覆盖会话 |
| DEV 研发 | 机构查询及登录、Job/Task 查询和保存修改、回读恢复、真实 DTO 与实际精度 |
| 执行及调度 | 运行实例关联、终态、数据与日志；401、超时、重定向、无自动重放 |
| 文件及其他能力 | 实际媒体类型、preLoadExcels、saveUpgradeJob、exportJobs，Windows/Linux 安全和字节回归 |

~~~shell
node --test "<skill-dir>/scripts/df-auth.test.mjs"
node --test "<skill-dir>/scripts/df-restish.integration.test.mjs"
~~~

真实 Restish Mock 测试须实际安装指定版本；SKIP 不是通过。307/308 测试记录 Restish 实际转发行为，属于风险刻画，不代表出站安全准入。真实调用在已授权且只允许目标 origin 的网络环境执行，未通过的场景标 BLOCKED，不启用其他 HTTP Runtime。详细证据矩阵见 [OpenAPI CLI 选型与验证记录](../../discussions/2026-12-12-openapi-cli-runtime.md)。C06 的 KILL/STOP 和 C08 的残留 remark 不视为业务成功或完整恢复；长任务及业务数据验收归 df-etl-development。
