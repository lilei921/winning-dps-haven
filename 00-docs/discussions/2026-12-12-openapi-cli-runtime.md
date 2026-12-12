# OpenAPI 驱动的 Agent CLI 方案与验证计划

- 日期：2026-12-12
- 状态：技术方案，待 POC 验证
- 范围：DF Frame / Integration；验证通过后可复用于 BI 等具备 OpenAPI 的产品。
- 原则：Native First、KISS、YAGNI、One Rule One Owner。产品侧允许补齐和改造 OpenAPI。

## 1. 建设目标与决策

让 Agent 通过机器可读的产品契约自主发现和调用产品能力，而不是为每个微服务重新开发 CLI 或逐个包装 MCP Tool。

采用 **OpenAPI as Contract · CLI as Runtime · Skill as Method**。优先验证 Restish v2，mcp2cli 作为对照候选；未通过关键验收前不确定最终选型。不引入 SDK 代码生成、独立 Agent 网关、通用适配平台或额外服务注册中心。

| 层次 | 职责 |
| --- | --- |
| Agent | 专业职责、任务语义决策 |
| Skill | 场景化方法、调用顺序、原生 DTO 使用、业务验证 |
| Restish | 命令发现、参数、HTTP、文件传输、Profile、认证接入 |
| 产品 OpenAPI | 对外 Method、Path、Server、参数、模型、认证、响应与必要语义 |
| Nginx | 产品统一入口、反向代理、实际路径重写 |
| 微服务 | 原生业务逻辑、认证授权、机构隔离、运行事实 |

```mermaid
flowchart TD
  H[Human] --> UI[Web UI]
  A[Agent] --> S[DF / BI Skills]
  S --> R[Restish v2]
  UI --> N[Nginx]
  R --> N
  N --> F[Frame Service]
  N --> I[Integration Service]
  F -. 发布 .-> FO[Frame OpenAPI]
  I -. 发布 .-> IO[Integration OpenAPI]
  FO -. 契约 .-> R
  IO -. 契约 .-> R
```

Agent 和 Human 共用既有产品网关与业务权限，不直接依赖各微服务内部 IP / Port。BI 按实际微服务及网关拓扑采用相同原则，不预设服务清单。

## 2. 当前证据与差距

基于 2026-12-11 契约快照及现有 Skill：

| 项 | Frame | Integration |
| --- | --- | --- |
| 协议 | Swagger 2.0 | OpenAPI 3.0.1 |
| 文档版本 | 1.0 | 3.2.1 |
| 路径 / HTTP 操作 / Schema | 158 / 158 / 75 | 284 / 323 / 333 |
| operationId | 均存在且唯一，部分语义弱 | 均存在且唯一 |
| 认证 | 7 个 Header securityDefinitions，需核实真实组合 | 无统一 securitySchemes |
| 对外路由 | Swagger 内部路径与 portalService 等网关访问存在重写差异 | /api/v1/... 经已实测 /dataintegration/api/v1/... |
| 传输缺口 | 公共 Header 较多，部分命名及模型需验证转换 | preLoadExcels 的 binary Query 声明；exportJobs 未声明实际 XLSX 响应 |

来源：[Frame](../../08-knowledge/df/frame-openapi/README.md)、[Integration](../../08-knowledge/df/integration-openapi/README.md)、[现有 Skill](../../.agents/skills/df-api-service/SKILL.md) 及其 references。原始 JSON 快照分别位于对应 openapi 目录，不修改原始采集事实。

现有 Skill 已实现 DF 登录（AES-256-CBC、Token）、机构 Header、原生请求/响应、文件传输和写操作保护，应作为 POC 对照基线。Integration 真实 Job / Task DTO 不另建 CLI 数据模型。

## 3. 产品侧契约

### 3.1 微服务独立发布

每个微服务负责自身对外 OpenAPI，优先采用 OpenAPI 3.0.x；后续版本升级以工具兼容性验证为准。Restish 独立注册 df-frame、df-integration 等 API，不将不同微服务的契约强制合并。

产品应通过 Nginx 提供与当前部署版本一致的 OpenAPI 地址。地址由产品确认；例如 /frame/openapi.json、/dataintegration/openapi.json 只是建议，不表示当前已存在。

### 3.2 Server 和 Nginx 路由

OpenAPI 的 servers 是数组：同一层级多个 server 表示可替代访问入口，不表示自动将操作分配到不同服务。Operation 级覆盖 Path 级，Path 级覆盖全局；不叠加。

优先使用微服务全局相对 server，例外才使用 Path / Operation 级 server。示意：

```yaml
openapi: 3.0.3
info:
  title: Routing example
  version: 1.0.0
servers:
  - url: /dataintegration
paths:
  /api/v1/example:
    get:
      operationId: example
      responses:
        '200':
          description: OK
  /example:
    servers:
      - url: /portalService
    get:
      operationId: portalExample
      responses:
        '200':
          description: OK
    post:
      operationId: anotherExample
      servers:
        - url: /userService
      responses:
        '200':
          description: OK
```

此例仅验证标准语义，并非现有 DF 接口列表。使用网关 origin 作为 Restish base_url，预期路径分别为 /dataintegration/api/v1/example、/portalService/example、/userService/example。对于 Nginx 非前缀式 rewrite，直接使用实际对外 paths，不机械拼接内部路径。尤其 Frame 的 /api/v1/dfDiDatasource/... 与已观察的 /portalService/dfDiDatasource/... 不可假设仅增加前缀。

Restish 文档说明支持各级 servers、相对地址、server variables、Profile 及同源操作路由。POC 不设置 operation_base 或 url_overrides，除非确有必要并经测试；避免覆盖或重复网关前缀。禁止因契约中的内部地址向非目标环境发送认证凭据；不放开跨域 operation origin 白名单作为常规方案。

### 3.3 产品改造优先级

| 优先级 | 内容 |
| --- | --- |
| P0 | Frame 升级 OpenAPI 3.x；对外 paths/servers 与 Nginx 实际路由一致；稳定且易读的 operationId；业务 API 范围明确，内部管理/监控接口不默认作为 Agent 可执行能力 |
| P0 | 完整请求/响应 Schema；真实认证 securitySchemes 与 security 组合；公开登录操作与受保护操作区分；明确机构 Header 和 Query 来源 |
| P0 | 保留原生 DTO、int64、嵌套结构、未知字段；正确描述上传下载媒体类型与业务响应 |
| P1 | 补充可发现的 tag、description、必要 example；明确业务失败、异步提交与运行终态；提供非交互式认证 |
| 按需 | 进一步标准化认证（如产品已有 OAuth/OIDC 机制），不为 POC 新建认证平台 |

preLoadExcels 的实际 multipart 字段、文件数组编码先核实，再修正 requestBody；exportJobs 依据实际响应声明二进制媒体类型。不得根据不完整 Schema 猜测行为。POC 期间可以对原始快照做临时确定性转换及少量已证实修正；产品修正后删除对应临时处理，不长期维护完整第二套契约。

## 4. 环境与可移植性

环境地址及机构/用户身份独立于接口契约。相同兼容 API 版本切换 DEV/UAT/现场，不需要重新导入契约；接口不兼容时，按目标部署版本选择契约。spec_files/spec_url 是 API 级配置，不是 Profile 级配置；不能用 Profile 掩盖契约版本差异。

Restish 以显式配置运行，不依赖机器的用户全局 API 注册状态。POC 使用本地固定版本契约，发布阶段优先消费目标产品发布的同版本契约；在线契约可缓存并记录 SHA-256，复现任务需记录确切版本。spec_files 设置后跳过自动网络发现；不要求每台机器手工执行 api connect。

最小配置示意（本地绝对路径由任务启动过程解析，实际地址与凭据不入共享 Git）：

```json
{
  "apis": {
    "df-frame": {
      "base_url": "https://df-dev.example.com",
      "spec_files": ["/absolute/path/frame.json"],
      "profiles": {
        "dev": {"base_url": "https://df-dev.example.com"},
        "uat": {"base_url": "https://df-uat.example.com"}
      }
    },
    "df-integration": {
      "base_url": "https://df-dev.example.com",
      "spec_files": ["/absolute/path/integration.json"],
      "profiles": {
        "dev": {"base_url": "https://df-dev.example.com"},
        "uat": {"base_url": "https://df-uat.example.com"}
      }
    }
  }
}
```

```sh
restish --rsh-config /absolute/path/restish.json --rsh-profile dev df-integration --help
restish --rsh-config /absolute/path/restish.json --rsh-profile uat df-integration --help
```

以上仅展示配置和 Help，不假定业务命令的 flags 或必填参数形态；生成命令以当前 Restish 版本的 --help 为准。Restish 会把部分必填 Query/Header 参数生成为位置参数，须验证 orgId 默认值是否能消除重复输入，不能假定 Profile 自动填充位置参数。

Haven 任务通过现有 [10-config](../../10-config/README.md) 绑定机构与环境；执行前从获准配置准备当前任务的最小 Restish 配置及凭据，避免另行长期维护全部现场 Profile。当前 df-api-service Skill 仍可独立运行，不强制依赖 Haven 根目录。运行机只需已固定的 Restish v2 版本、可读契约、显式配置与网络/认证权限。涉及 external-tool 时，本地可信脚本及授权初始化也必须准备好，禁止运行时等待人工输入或关闭安全机制。

## 5. 认证与执行边界

短期复用现有认证实现，验证 Restish external-tool 或更简单的预先登录 + 受控 Header 注入方案。验证实际 Authorization: datafactory@<token>、Accept-system-org、必要 Query 参数；Token 按环境、用户、机构隔离，过期后只读请求按既有约定安全重试，写入不自动重试。公开接口不得误发 Token。产品端继续承担实际认证授权，不把 CLI 保护当作服务端权限。

external-tool 使用本地受信任配置；不接受远程 OpenAPI 指定本地可执行程序。优先不传请求体给认证 helper（omitbody，须按实测确认），避免破坏二进制和泄漏业务数据。现有脚本中的密码加密、Token 获取与缓存逻辑可复用，不重新实现全套 HTTP Client。

Restish 不能自动从 HTTP Method 判断副作用，也不能从 HTTP 200 推导业务成功。保留已有 Skill 的环境和写入保护原则，确认运行、测试、删除及副作用不明的操作均在授权范围。若 Restish 不能原生满足关键保护，验证最薄的执行入口；不逐个包装 API，不将 --allow-write 当作 Restish 内置参数。

## 6. POC 验证方案

### 6.1 前置条件

- 固定 Restish v2 具体版本及安装来源，记录 OS、Shell；mcp2cli 仅在关键能力失败或需要对照时进入同一验收矩阵。
- 使用两个本地 Mock HTTP 实例、合成 DTO（无患者及真实凭据）；DF 集成验证优先使用 winning-96/dev，winning-150/uat 仅做经授权的只读切换对照。
- 产品负责人确认实际 Nginx location/rewrite、DF 版本、认证方式和 POC 测试对象；申请仅具备必要权限的测试账号。不得在现场生产环境进行写入、运行或删除测试。
- 真实验证选取隔离的 Job/Task 或经授权的测试副本、独立测试目标表；记录初始状态，准备清理及恢复方式。

### 6.2 A：本地契约与 Runtime 验证（阻断性）

先建立最小可回显 Method、URL、Query、Header、原始 Body 字节的本地 Mock 服务，另提供固定 JSON / XLSX 二进制响应及 HTTP 失败响应。不调用真实 DF，不发送真实凭据。可用现成轻量 HTTP mock 或标准库，无需引入持久基础设施。

| ID | 验证项与操作 | 通过标准 |
| --- | --- | --- |
| A01 | 使用固定 v2，分别载入 Integration 原始快照及 Frame 转换契约，运行 Help | 所需命令可发现；无命名冲突；转换差异有记录，关键 Schema 引用可解析 |
| A02 | 用 3.2 的示例分别调用全局、Path、Operation 级 server | Mock 记录精确命中三条路径，覆盖优先级正确，无重复前缀 |
| A03 | 全局 servers 含两个可替代地址；显式选定 Profile / server variables，核实实际选择 | 不假定默认选择语义；目标 host/path 与约定一致，不向未选环境发请求 |
| A04 | dev/uat 指向两个 Mock 实例，共享同一份契约及 hash；交替执行相同命令 | 不重新导入/注册，不错误命中另一实例；认证上下文不串用 |
| A05 | 新用户目录或干净机器、空缓存、不同工作目录，用显式配置执行 Help/调用；覆盖实际 Windows/Linux 运行环境 | 无手工 API 注册，无全局配置依赖，无交互阻塞；所需可信 helper 授权在初始化完成 |
| A06 | 合成 DTO 含 9007199254740993、9223372036854775807、负长整型、null、数组、未知字段、中文、多行 SQL；分别验证文件/stdin 输入 | Mock 原始请求经无损解析后值、类型及完整字段一致；原样发送路径若承诺字节不变则 SHA-256 一致 |
| A07 | 固定 JSON 与 XLSX 响应重定向保存；验证退出码、stderr 与 stdout 分离及 Shell 二进制重定向 | 原始响应（HTTP 解压后）SHA-256 与 Mock fixture 一致；文件可打开；无额外日志污染 |
| A08 | 合成 multipart 多文件及 orgId，Mock 解析实际 form part 和文件内容 | 字段名、重复字段、文件名、媒体类型、每个文件 hash 正确 |
| A09 | Mock 返回 401/403/429/500、超时、HTTP 200 业务失败；记录请求次数 | HTTP 与业务错误可区分，错误证据可保留；写入及副作用不明请求不被自动重试；缺凭据不进入业务操作 |
| A10 | 恶意或错误的 cross-origin server / redirect，模拟公开操作与认证操作 | 不向未授权 origin 发送凭据；公开操作不携带不必要认证；helper 不执行远程指定命令 |
| A11 | 两个独立 API 使用同一网关，不同契约和认证配置；检查无操作授权的内部管理接口 | 注册及命令边界清晰，超出任务范围的操作不能通过正式 Agent 执行入口；服务端权限仍必须生效 |

原生响应保存应使用无 filter、无显式 -o、无 collection 的 stdout 字节重定向方式；实际 Shell 若会转码则改用可靠字节捕获。请求和响应无损分别验证，不能从输出无损推导输入无损。对复杂 DTO 不用逐字段 CLI Flags。

### 6.3 B：DF 真实接口验证（A 通过后）

现有 df-api-service 的已实测调用及原始 DTO 是基线，比较 HTTP 请求、原生响应和实际业务行为，不要求时间戳等易变字段逐字节相同。所有真实测试均使用获准目标和数据。

| ID | 场景 | API / 操作 | 通过标准 |
| --- | --- | --- | --- |
| B01 | 登录与机构 | getHospitalInfo、userLogin、后续受保护请求 | 非交互登录成功；环境/用户/机构绑定正确；Token、Header、过期行为符合契约 |
| B02 | Frame | 数据源 list、get/{id} | 命中实际 portalService 等路由，与现有基线一致；不泄漏数据源密码 |
| B03 | Integration 查询 | pageEtlJob、getJobDetail、getTaskDetails、getTaskDetail | 取回完整 Job/Task；不将 id-only 请求假定为有效；Native DTO 字段和值完整 |
| B04 | 环境切换 | 同一兼容契约在 DEV/UAT 做相同只读命令 | 真实 host、机构和数据集匹配；不修改契约或注册命令；版本不兼容时显式选择契约 |
| B05 | 文件下载 | exportJobs（JobDetail[]） | 实际 XLSX 可打开、内容完整；对动态生成文件验证结构与内容，不要求跨请求 hash 一致 |
| B06 | 文件预加载 | preLoadExcels | 先确认实际文件传输及副作用，在授权后执行；正确获得完整 UpgradeJobDto，不推断导入已完成 |
| B07 | 工程闭环 | 隔离作业 saveJob / saveTaskDf 或 saveTaskSql → generateSql（适用时）→ testDfTask/testSqlTask → 实例与日志回查 → 导出 | Native DTO 保存后回读正确，SQL 修改真实生效；关联本次运行实例，达到预期 SUCCESS 且输出符合测试断言；导出可复用；清理并核实恢复 |
| B08 | 异常与安全 | 无效输入、失效 Token、权限不足、业务失败；写入保护和重试检查 | 区分 HTTP / API / 异步终态，失败不会误报成功；不产生未授权或重复写入 |

B06 的预加载不等于部署；如需验证 saveUpgradeJob，应另行明确隔离目标和恢复方案。本轮不要求覆盖全部 481 个操作，不对生产数据执行写入或调试。

### 6.4 C：选型决策

P0 门槛：A01–A11、B01–B08 均通过（不适用项需书面说明及证据），特别是精确路由、非交互认证、机器可移植性、DTO/文件无损、失败反馈、安全边界和最小 ETL 闭环。不以“命令能够生成”作为验收通过的依据。

- Restish 原生能力满足：保留最少的认证/上下文适配，推进产品契约改造和 Skill 收敛。
- Restish 存在关键缺陷：用相同 mock、样本与真实接口比较 mcp2cli，优先选择满足门槛且定制最少的方案；必要时保留现有 df-api.mjs 执行路径。
- POC 期间不删除现有 Skill/脚本；通过后才确定替换范围，不同时长期维护两个 Runtime。

### 6.5 证据和交付

每项记录测试 ID、版本、OS/Shell、契约 hash、目标环境/机构（脱敏）、实际命令（凭据脱敏）、预期与实际结果、退出码、请求次数、证据位置及 PASS/FAIL/BLOCKED。对文件及合成 DTO 记录 hash 或无损差异；真实任务记录 Job/Task/实例关联及清理结果。原始报文和日志在获准环境保存，Git 仅保留脱敏报告、合成样本及可复现的必要配置模板。

本设计不执行任何真实 API、不部署工具、不修改现有 Skill 或产品代码。POC 验证结果应另行记录，不把本文当作已通过的证据。

## 7. 参考资料

- [OpenAPI 3.0.3](https://spec.openapis.org/oas/v3.0.3)
- [Restish v2 Config](https://rest.sh/docs/reference/config/)
- [Profiles](https://rest.sh/docs/reference/profiles/)
- [OpenAPI Extensions and Generated Commands](https://rest.sh/docs/reference/openapi-cli-integration/)
- [API Setup and Discovery](https://rest.sh/docs/guides/api-setup-and-discovery/)
- [External-Tool Auth](https://rest.sh/docs/recipes/use-external-tool-auth/)
- [Requests](https://rest.sh/docs/guides/requests/)
- [Output](https://rest.sh/docs/guides/output/)
- [mcp2cli](https://github.com/knowsuchagency/mcp2cli)
