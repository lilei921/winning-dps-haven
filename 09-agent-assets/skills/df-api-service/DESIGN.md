# DF API Service Skill 设计方案

日期：2026-12-13  
状态：Restish 专项只读验证入口已实现；真实集成与目标环境验收待完成  
Skill：`df-api-service`

## 1. 定位

让 Human / Agent 在已确定的环境、机构和授权范围内，依据 DF 原生 OpenAPI 自主发现、调用 API 并取得可信的原生结果。采用 **OpenAPI as Contract · CLI as Runtime · Skill as Method**，固定官方 Restish v2.3.0；不自行实现 HTTP Client、通用 API 网关、SDK 或逐接口 CLI 封装。

依据 [OpenAPI CLI 方案](../../../00-docs/discussions/2026-12-12-openapi-cli-runtime.md) 和 [真实 DF POC](../../../00-docs/references/restish-poc-df/README.md)。本文件定义目标 Skill，不是可执行说明；实际安装使用随 Skill 分发的 SKILL.md。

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

正式接入后的目标分发结构（非当前实际文件清单）：

```text
df-api-service/
  SKILL.md
  .gitignore
  assets/
    config.example.json
    config.json                 # 本机实际配置，不入库
  references/
    README.md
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
```

优先直接执行 Restish 原生命令。不保留通用 request JSON 外层协议，也不为每个接口复制命令定义。必要的原始输出字节捕获、确定性调用保护如无法由实际 Shell / Restish 配置满足，才增加一个薄入口及相应测试；不增加与 Restish 重复的请求解析、HTTP、重试或断言引擎。认证 helper 使用 Node.js 内置模块，无新增第三方依赖。功能域 references 按需读取，只维护 OpenAPI 难以表达的 DF 语义、真实路由差异、关键调用组合和证据边界，不逐接口重抄完整 Schema。

Skill 内部路径相对于自身安装目录；运行时解析为绝对路径，业务文件路径由调用方明确。独立安装至 Multica 或其他 Agent 环境不依赖 Haven 仓库结构。仓库内 .agents 与 .claude 两份分发内容保持一致。

## 4. 任务配置和契约

### 4.1 配置

保留 Skill 自身 assets/config.json 作为独立运行入口，assets/config.example.json 仅为无密钥模板。任务启动前提供当前环境的一份配置，不在 Skill 长期维护全量医院或环境目录。可显式指定任务专用配置文件，以避免并发任务覆盖共享配置。正式契约就绪后的目标最小形态（不是当前验证入口的必填字段）：

```json
{
  "baseUrl": "https://df.example.invalid",
  "userId": "your-user",
  "orgId": "your-org-id",
  "passwordEnv": "DF_PASSWORD",
  "frameSpec": "/absolute/path/frame.openapi.json",
  "integrationSpec": "/absolute/path/integration.openapi.json"
}
```

baseUrl 为已授权网关 origin；orgId 保留字符串。frameSpec / integrationSpec 为已经准备的、与当前部署兼容的 OpenAPI 3.x 文件；相对路径按配置文件位置解析。密码通过获准环境变量注入，不保存到共享配置。任务启动机制可从 Haven 10-config 准备这些输入，但本 Skill 不直接查找 Haven 根目录或重新选择环境。

认证 helper 在当前任务私有目录生成显式 Restish 配置（df-frame / df-integration 各自注册、同一获准 origin、绝对 spec_files 路径），不依赖用户全局配置或手工 api connect。只使用当前任务环境；同兼容契约切换环境可复用契约文件，不必重新导入；切换身份、环境或机构必须重新建立认证上下文。并发任务各用独立配置和会话，不跨任务复用 Token。私有目录、配置及敏感输出在 Windows/Linux 按实际权限保护，任务结束移除 Token 与密文；不将本地 logout 误作服务端撤销。

### 4.2 契约

正式路径优先消费 DF 产品发布的、与部署版本一致的 OpenAPI；各微服务独立契约。产品负责真实对外 paths / servers、operationId、认证头、机构参数、请求响应、文件媒体类型及 Wire Format。Skill 不持久维护第二套产品 API 定义。

当前 Frame Swagger 2.0 与真实网关路径不完全一致；DEV PoC 的两操作 Frame 与 26 操作 Integration 投影只能作为阶段性验证输入。产品正式契约未就绪时，只对已确认的路由和操作使用可追溯临时契约；记录源版本及差异，未知操作不得猜测路由。Frame 其他受保护操作需单独确认认证配置，不继承公开登录的无认证假设。生产切换不以 PoC 投影替代产品契约。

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

实际 API 调用使用显式配置、禁用重试与缓存（`--rsh-retry 0 --rsh-no-cache`），复杂 JSON DTO 优先采用已通过合成长整数验证的 stdin，按目标平台及实际 DTO 验收；@file 仅用于已确认无损的输入，具体参数以实际 Help 为准。保留必要 Header、Query、Body，不通过 CLI 逐字段重建完整 Job / Task。请求前确定实际副作用及对象授权，不凭 GET/POST 判断读写。写入、执行、删除及副作用不明的调用只有在明确授权后才能执行；服务端权限始终是最终边界。原生调用入口是否足以确定性防止超范围或误写须经验收，必要时加最薄的执行约束（不虚构 Restish 原生 --allow-write）。不得使用任意 URL、覆盖 origin 或跟随未经确认的跨域重定向传递凭据。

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

按最小可用路径实现，不搬运逐场景 POC 脚本。普通业务任务使用 [当前 SKILL.md](../../../.agents/skills/df-api-service/SKILL.md) 定义的执行方法；Restish 专项研发验证使用 [独立验证说明](../../../.agents/skills/df-api-service/references/restish.md)，不作为普通任务的默认执行入口。

### 6.1 当前实现与验收状态

PR #17 已合并（Commit `550bf22`）。当前实现包括 `df-auth.mjs`、`df-read.mjs`、单元测试及真实 Restish Mock 测试入口。认证 helper 根据内置快照或显式 integrationSpec 生成四个只读操作投影，并准备两项 Frame 认证契约。当前验证入口不需要 frameSpec；只允许已确认的 DEV 只读验证，实际网络执行须满足专项验证说明中的安全前提。

PR #17 记录：9 项单元测试通过，真实 Restish Mock 测试因缺少指定版本而跳过。尚未完成真实 Restish 集成、Windows/Linux 安全回归及本 Skill 的真实 DEV 调用；不能将历史 PoC 或合并状态视为新入口验收通过。

专项测试入口（`<skill-dir>` 为实际安装目录）：

~~~sh
node --test "<skill-dir>/scripts/df-auth.test.mjs"
node --test "<skill-dir>/scripts/df-restish.integration.test.mjs"
~~~

单元测试使用合成数据及替换的子进程；真实集成测试使用 Restish 2.3.0 与本地 Mock，检查实际路由、Header、只读保护及字节传输。SKIP 不等于通过。继续补充 307/308、401、超时、两环境和实际 Windows ACL 等安全验收。

### 6.2 正式接入与收敛

| 顺序 | 交付 | 验收 |
| --- | --- | --- |
| 1 | 配置模板、认证 helper、Restish 最小执行方法 | 固定 v2.3.0；独立安装任意工作目录；Mock 双环境隔离、认证失败及敏感文件清理；无额外 HTTP 客户端 |
| 2 | DEV 认证、查询与 Native DTO 文件保存 / 修改方法 | 复用 B01–B08 相关真实验证：机构匹配、Token 复用、Job/Task 无损、授权修改及回读恢复 |
| 3 | 运行与安全边界 | 复用 C 组相关 API 调用证据；实际 Windows/Linux 运行机及兼容 DEV/UAT 只读切换；未授权、401、超时、跨域及无自动重放验收 |
| 4 | 文件及其他 DF 能力 | 按需求验证 preLoadExcels、saveUpgradeJob、exportJobs 与其他接口的真实契约及原生文件；未通过的能力不宣称支持 |

详细选型、测试矩阵和证据准入以 [OpenAPI CLI 方案](../../../00-docs/discussions/2026-12-12-openapi-cli-runtime.md) 为准。C06 的 KILL/STOP 和 C08 的残留 remark 不视为业务成功或完整恢复；长任务方法归 df-etl-development。通过实际覆盖范围回归后，统一分发内容，收敛重复 HTTP 实现。正式契约就绪后，认证 helper 只消费可信契约并准备认证会话，不维护兼容投影或操作清单；评估移除 df-read 或仅保留必要字节传输能力，不扩展为通用 CLI。同步调整 df-etl-development 中 DF 调用路径约束，保留其专业研发与验收职责及 DB/WxP 独立能力。未验收的功能不提前切换，不在正式版本长期并存两套 Runtime。

正式接入以实际运行证据为准；产品契约标准化、真实调用及生产准入尚未完成。
