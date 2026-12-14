# OpenAPI 驱动的 Agent CLI 方案与验证计划

> 本文保留 2026-12-12 至 12-13 的技术选型、方案论证、验证矩阵及实施计划基线，不作为现行规则的独立维护入口。正式技术设计统一见 [03 平台能力 · OpenAPI 与 CLI Runtime](../design/03-platform-capabilities.md#openapi-与-cli-runtime)，DF 调用与 ETL 研发的专项设计分别见 [df-api-service](../design/skills/df-api-service.md)、[df-etl-development](../design/skills/df-etl-development.md)。后续正式设计变更在对应设计文档维护；实际验收以真实证据为准。

- 日期：2026-12-12
- 更新：2026-12-13
- 状态：已确定 DF 主方案，进入工程化实施；尚未达到全部生产及跨环境准入条件
- 范围：DF Frame / Integration；验证通过后可复用于 BI 等具备 OpenAPI 的产品。
- 原则：Native First、KISS、YAGNI、One Rule One Owner。产品侧允许补齐和改造 OpenAPI。

## 1. 建设目标与决策

让 Agent 通过机器可读的产品契约自主发现和调用产品能力，而不是为每个微服务重新开发 CLI 或逐个包装 MCP Tool。

采用 **OpenAPI as Contract · CLI as Runtime · Skill as Method**。正式采用官方 Restish v2.3.0 作为 DF API CLI Runtime 主方案（已验证 DEV 场景）。不继续其他 CLI 框架选型；产品侧复用现有 Long → String 传输规范，Shorthand/Restish 精度修复与重新编译仅为必要时启用的备用方案。不引入 SDK 代码生成、独立 Agent 网关、通用适配平台或额外服务注册中心。

| 层次 | 职责 |
| --- | --- |
| Agent | 专业职责、任务语义决策 |
| df-api-service Skill | 通用 DF 调用方法、认证及机构上下文、原始请求与响应、错误识别和必要安全边界；HTTP 执行交给 Restish |
| df-etl-development Skill | ETL 专业研发方法、Native DTO 使用、实例关联、测试与数据验收；按需使用 DF API 调用能力 |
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

现有 Skill 已实现 DF 登录（AES-256-CBC、Token）、机构 Header、原生请求/响应、文件传输和写操作保护，是迁移期间的对照基线。Integration 真实 Job / Task DTO 不另建 CLI 数据模型。

2026-12-13 真实 POC 已验证 Frame 机构查询与登录、跨微服务 Token 复用、Integration 完整 Job/Task 查询、真实 Native DTO 文件传输及配置修改回读；DF 调试执行达到 SUCCESS，Cron 受控触发与下线亦有成功样本。证据：[A 组 Mock](../references/restish-poc/README.md)、[真实 POC 报告](../references/restish-poc-df/README.md)、[分阶段验收 Review](2026-12-13-restish-df-live-poc.md)。报告及脚本已入库，私有 HTTP/DB 原始证据未入库，不视为独立复跑。

剩余边界：Linux/真实跨环境切换尚待验收；A06 合成裸 int64 失败保留，当前真实 Job/Task String ID 路径 B05 已通过；调度创建复用了已有对象，立即执行最终 KILL/STOP，调度备注未能恢复原 null；文件导入导出未在真实 Restish POC 中验证。不得据此宣称全部 481 操作、全部 DTO 或生产运行已通过。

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
| P0 | OpenAPI 描述真实 HTTP Wire Format：已确认按 String 序列化的 Java Long 字段声明为 string，保留实际 Number 语义；保持原生 DTO、嵌套结构、未知字段；正确描述上传下载媒体类型与业务响应 |
| P1 | 补充可发现的 tag、description、必要 example；明确业务失败、异步提交与运行终态；提供非交互式认证 |
| 按需 | 进一步标准化认证（如产品已有 OAuth/OIDC 机制），不为 POC 新建认证平台 |

优先核查公共 Java/Jackson 序列化及 OpenAPI 生成机制，使契约自动反映实际类型；不按 Java 内部 Long 或字段名机械将全部 int64 改为 string，区分 Body、Query、Header、业务数值及动态查询结果。Frame 补齐 userLogin、修正 getHospitalInfo 的 operationId 和网关路径；Integration 核实 orgId Query 与机构 Header、pageEtlScheduleJob 实测 Body 与声明差异、运行状态和日志接口。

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

采用真实 POC 已验证的预先登录 + 受控 Header 注入方案：Restish 执行 Frame getHospitalInfo/userLogin，最小本地 helper 仅处理原有 AES 密码加密和认证上下文准备。Authorization: datafactory@<token>、Accept-system-org 及必要 Query 保持一致；Token 按环境、用户、机构隔离，过期后重新认证，写入或执行结果未知时先回查，不自动重放。公开接口不得误发 Token。产品端继续承担实际认证授权，不把 CLI 保护当作服务端权限。

当前不引入 external-tool 自动认证回调，避免 401 后重放写操作。现有密码加密逻辑可复用，不重新实现 HTTP Client。若将来确需 external-tool，须验证可信本地初始化、omitbody、权限及重放边界，不接受远程契约指定本地程序。

Restish 不能自动从 HTTP Method 判断副作用，也不能从 HTTP 200 推导业务成功。保留已有 Skill 的环境和写入保护原则，确认运行、测试、删除及副作用不明的操作均在授权范围。若 Restish 不能原生满足关键保护，验证最薄的执行入口；不逐个包装 API，不将 --allow-write 当作 Restish 内置参数。

## 6. 验证基线及剩余准入

### 6.1 前置条件

- 固定官方 Restish 2.3.0 及安装来源，记录 OS、Shell、SHA-256。通用数值缺陷有实际产品影响时先定位，再决定最小源码补丁及编译回归。
- 使用两个本地 Mock HTTP 实例、合成 DTO（无患者及真实凭据）；DF 集成验证优先使用 winning-96/dev，winning-150/uat 仅做经授权的只读切换对照。
- 产品负责人确认实际 Nginx location/rewrite、DF 版本、认证方式和 POC 测试对象；申请仅具备必要权限的测试账号。不得在现场生产环境进行写入、运行或删除测试。
- 真实验证选取隔离的 Job/Task 或经授权的测试副本、独立测试目标表；记录初始状态，准备清理及恢复方式。

### 6.2 A：本地契约与 Runtime 验证（保留原始矩阵）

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

A 组结果以原始 [Mock POC 报告](../references/restish-poc/README.md) 为准，不改写 FAIL。A06 裸长整数缺陷不是已验证 DF String ID DTO 的阻断项；B05 真实 DTO 无损比较是当前场景的精度准入依据。Linux A05、真实认证异常及其他生产范围仍按实际使用环境补验，不以 Windows 或 Mock 结果替代。

### 6.3 B/C：真实 DF 两阶段验收

唯一详细执行计划与验收矩阵见 [真实 DF POC](2026-12-13-restish-df-live-poc.md)，不在本文件重复维护测试 ID。第一阶段 B01–B08（认证、查询、DTO、保存和恢复）报告通过；第二阶段 C01–C08（SQL、调试、日志、调度）证明主要 Runtime 能力，原始业务验收中的创建、立即执行 SUCCESS、完整恢复仍有缺项。

区分两层验收：Runtime Acceptance 判断 CLI 是否正确提交、传输、关联和查询原生结果；Business Execution Result 判断本次 ETL 是否达到 SUCCESS 并满足独立数据断言。授权停止可证明停止能力，不等于业务成功。对未测试的 API 或未取得证据的环节标记未验证/阻塞，不要求为选型重新执行整套 POC。

### 6.4 选型决定及实施准入

已确定官方 Restish 为 DF 主 Runtime；不等待所有业务任务性能优化、全量 API 或 BI 验证才启动工程化。Skill 统一切换为 Restish，不保留重复 HTTP Runtime。实际产品契约出现无法无损处理的关键问题时先核实原生契约，再按需启用最小补丁；未经目标环境、安全、业务场景或文件能力验收的操作标 BLOCKED，不以代码切换代替生产准入。

### 6.5 证据和交付

每项记录测试 ID、版本、OS/Shell、契约 hash、目标环境/机构（脱敏）、实际命令（凭据脱敏）、预期与实际结果、退出码、请求次数、证据位置及 PASS/FAIL/BLOCKED。对文件及合成 DTO 记录 hash 或无损差异；真实任务记录 Job/Task/实例关联及清理结果。原始报文和日志在获准环境保存，Git 仅保留脱敏报告、合成样本及可复现的必要配置模板。

本方案不执行真实 API、不修改现有 Skill 或产品代码；P0-2 的目标设计见 [df-api-service 专项设计](../design/skills/df-api-service.md)。运行结果以实际 POC 证据为准。

## 7. 后续实施计划

| 优先级 | 工作包 | 最小交付 / 验收 |
| --- | --- | --- |
| P0-1 | 产品 OpenAPI 标准化 | Frame 3.x、登录与机构查询、稳定 operationId、真实网关路由；Integration 真实 Body/Query/Header/响应与 Long → String 契约；用现有两阶段 POC 覆盖操作回归。先由产品研发确认并维护正式契约，不长期维护 POC 投影。 |
| P0-2 | [df-api-service Skill 设计与实现](../design/skills/df-api-service.md) | 使用固定官方 Restish、显式任务配置、原生契约和文件传输；最小认证 helper，保留环境与写入安全、业务错误判断；不复制 HTTP Runtime，不逐接口封装。统一使用 Restish，未验收场景按实际证据推进。 |
| P0-3 | 运行环境与执行边界 | 使用 10-config 提前绑定机构与环境，Skill 独立可移植；在实际 Windows/Linux Agent 执行机补 A05、真实兼容 DEV/UAT 只读切换、认证失效及 401/超时不自动重放；不引入环境管理器。 |
| P1-1 | df-etl-development Skill 与真实研发闭环 | 按现有设计实现 Inspect/Prepare/Edit/Validate/Test/Diagnose/Build；选择隔离任务做实际有意义 SQL/映射变更、保存、原生测试 SUCCESS、独立数据断言、回读被测 Native DTO 并同步 SQL。备注修改 POC 不替代真实业务研发验收。 |
| P1-2 | 长任务等待与调度补验 | 复用 [长任务策略](2026-12-13-restish-long-running-task-strategy.md)；以参数化最薄方法实现一次提交、实例关联、限时查询、日志、终态，不迁移逐场景 POC 脚本。补 C04 创建、C06 立即执行 SUCCESS 及数据断言、C08 恢复及处置证据，核实下线时序。 |
| P1-3 | 工程资产部署与回流 | 验证真实 preLoadExcels、UpgradeJobDto、saveUpgradeJob（经授权隔离目标）、exportJobs 二进制；建立 UAT 资产采集 → DEV 部署应用 → 研发验证最小闭环；不以每次研发强制生成 Excel 为目标。 |
| P2 | BI 及其他产品 | DF 路线稳定后复用产品契约标准和执行方式；单独核查高精度业务数值、实际 BI 认证、查询和展示场景。 |

P0-1 和 P0-2 可并行设计；正式接入优先使用产品发布契约。P0-3 是目标运行环境的切换验收，而不是重做选型。P1 按实际需求推进，文件/部署未验收时不阻断已具备对象的研发验证。各工作包的职责归对应产品/Skill，不增加统一 Gateway、SDK、通用 API 适配平台或新状态管理系统。

## 8. 参考资料

- [OpenAPI 3.0.3](https://spec.openapis.org/oas/v3.0.3)
- [Restish v2 Config](https://rest.sh/docs/reference/config/)
- [Profiles](https://rest.sh/docs/reference/profiles/)
- [OpenAPI Extensions and Generated Commands](https://rest.sh/docs/reference/openapi-cli-integration/)
- [API Setup and Discovery](https://rest.sh/docs/guides/api-setup-and-discovery/)
- [External-Tool Auth](https://rest.sh/docs/recipes/use-external-tool-auth/)
- [Requests](https://rest.sh/docs/guides/requests/)
- [Output](https://rest.sh/docs/guides/output/)
- [mcp2cli](https://github.com/knowsuchagency/mcp2cli)
