# Restish DF 真实接口最小闭环 POC

- 日期：2026-12-13
- 状态：两阶段真实 POC 已执行；Restish 主方案已确定，部分业务验收及目标环境准入待补验。
- 实测来源：[提交报告及脚本](../references/restish-poc-df/README.md)（e61521c）；以下为方案及基于提交材料的验收 Review，不是独立复跑。私有原始报文、运行日志、数据库证据未入库。
- 关联：[OpenAPI CLI Runtime 方案](2026-12-12-openapi-cli-runtime.md)、[A 组 POC](../references/restish-poc/README.md)。

## 1. 目标和范围

采用官方 Restish 2.3.0，分两阶段验证：第一阶段 Frame 认证与 Integration 查询、修改、保存、回读及恢复业务字段；第二阶段复用同一访问机制，验证 ETL 调试执行、调度配置及运行监控闭环。所有真实 HTTP 调用由 Restish 执行，辅助脚本仅负责密码加密、文件读写、选择对象及断言，不用 curl、df-api.mjs 等替代业务请求。

主方案：复用产品现有 Long → String 的 HTTP JSON 传输规范；原 A06 合成裸 int64 的 FAIL 记录保留，改以真实产品 Native DTO 无损作为本次精度准入条件。公共框架序列化源码与覆盖范围仍需核实；禁止无条件假定所有产品和字段均使用 String。若当前真实契约含不可无损处理的数字，停止受影响写入，定位问题后才评估上游最小补丁及重新编译（备用方案）。不在此次 POC 修改 Restish。

第一阶段仅验证 DEV 已授权的独立、离线 DF 测试作业副本和其中一个 DF 类型任务，不运行 ETL。第二阶段验证专用、可执行的隔离测试作业、任务及调度，必须使用获准的测试数据和独立目标表。两阶段均不导入导出 Excel、不访问 PROD、不扩大至 BI。A05 Linux 若为当前实际运行平台，先完成同版本独立运行复测；否则单列未覆盖，不声称整体跨平台验收完成。

## 2. 前置条件

- 任务明确绑定 winning-96/dev（或另行授权的 DEV），核实实际 Nginx origin、产品版本、机构 ID、账号权限以及可写测试副本的唯一 ID。机构名和目标作业名只能用于检索，不自动选择第一条记录；所有 ID 全程以字符串保留。
- 由环境责任人提前提供隔离副本、指定 DF Task 和写入授权；确保离线、无正在运行任务、无并发编辑者，具备恢复或处置副本条件。禁止直接用仓库历史样本的环境、账号、作业 ID。
- 固定 Restish 2.3.0，记录 SHA-256、OS、Shell；使用 Python 3 标准库辅助解析与比较，Node.js 18+ 或已有加密 helper 处理密码。
- 环境配置、真实密码/密文、Token、报文和日志保存在获准的本地私有目录（不入 Git），限制访问权限。关闭 verbose、trace，不把凭据放入命令参数或共享输出。仅使用经授权的可信网关；如环境仍为 HTTP，须确认获准隔离网络，不在不可信网络传输认证信息。

## 3. 准备本地 OpenAPI 与 Restish 配置

### 3.1 Frame

实际调用证据：[getHospitalInfo](../../08-knowledge/df/api/get-hospital-info/README.md)、[userLogin](../../08-knowledge/df/api/user-login/README.md)、[Nginx mapping](../../08-knowledge/df/frame-openapi/nginx-proxy-config.md)。

当前 Frame Swagger 2.0 包含 /api/v1/portal/login/getHospitalInfo（operationId 为“统一权限_2”），不包含真实 userLogin 操作。Nginx 的 /portalService/ 代理会补 /api/v1/，故不能直接在原内部路径前拼接 /portalService。

为本轮生成本地、仅两操作的 Frame OpenAPI 3.0.3 契约（不是产品正式契约）。转换及重命名机构查询；基于已实测报文补充登录操作，两操作不要求业务 Token；保留未知字段，不声称下面的 Schema 已证明所有必填及失败形态。

```yaml
openapi: 3.0.3
info:
  title: DF Frame auth POC
  version: '1.0'
servers:
  - url: /portalService
paths:
  /portal/login/getHospitalInfo:
    post:
      operationId: getHospitalInfo
      security: []
      requestBody:
        required: true
        content:
          application/json:
            schema:
              type: object
              properties:
                userId: {type: string}
      responses:
        '200':
          description: DF business response
          content:
            application/json:
              schema: {type: object}
  /portal/login/userLogin:
    post:
      operationId: userLogin
      security: []
      requestBody:
        required: true
        content:
          application/json:
            schema:
              type: object
              properties:
                userId: {type: string}
                orgId: {type: string}
                password: {type: string, description: Frontend encrypted password}
      responses:
        '200':
          description: DF business response
          content:
            application/json:
              schema: {type: object}
```

使用 JSON 或 YAML 文件保存到私有工作目录。

### 3.2 Integration

从 [原始 OpenAPI 3.0.1](../../08-knowledge/df/integration-openapi/openapi/openapi.json) 生成本地 POC 投影：保留原 components、必要操作及引用，将全局 servers 设为 [{"url":"/dataintegration"}]；去除任何会将这六个操作导向其他 origin 的 server 覆盖，仅在确认真实网关路由后处理。保留原 operationId 和参数定义，限制暴露下表六个查询/保存接口，不修改原快照。

| Method | 对外网关路径 | operationId | 原契约必填 Query |
| --- | --- | --- | --- |
| POST | /dataintegration/api/v1/job/pageEtlJob | pageEtlJob | orgId |
| POST | /dataintegration/api/v1/job/getJobDetail | getJobDetail | 无 |
| POST | /dataintegration/api/v1/task/getTaskDetails | getTaskDetails | 无 |
| POST | /dataintegration/api/v1/task/getTaskDetail | getTaskDetail | 无 |
| POST | /dataintegration/api/v1/job/saveJob | saveJob | orgId |
| POST | /dataintegration/api/v1/task/saveTaskDf | saveTaskDf | orgId |

注意：现有报文中的 orgId Header 与原契约声明的必填 orgId Query 是不同位置；生成命令须传入必填 Query，同时保证 Header 与 Body 中的机构一致。Query 参数最终为 URL 文本，不能据此将 DTO String ID 改成 JSON Number。原契约中的部分 DTO integer/int64 与实际 String 不一致，本轮保留原生报文及类型，不机械转换所有 int64；记录契约偏差，产品正式 OpenAPI 应与实际 Wire Format 对齐。本轮不启用依赖不准确 Schema 的 --rsh-validate，避免将 Schema 偏差误判为传输损坏。

### 3.3 显式配置

以下为初始配置示例，origin 和文件路径必须替换为实际授权环境，两个 API 使用相同网关 origin。Frame 在登录阶段无认证 Header；Integration 仅在登录成功并校验机构后注入。

```json
{
  "apis": {
    "df-frame": {
      "base_url": "https://df-dev.example.com",
      "spec_files": ["/absolute/private/frame-auth.openapi.yaml"],
      "profiles": {"dev": {"base_url": "https://df-dev.example.com", "headers": ["X-LOCALE: zh_CN"]}}
    },
    "df-integration": {
      "base_url": "https://df-dev.example.com",
      "spec_files": ["/absolute/private/integration-poc.openapi.json"],
      "profiles": {"dev": {"base_url": "https://df-dev.example.com"}}
    }
  }
}
```

成功登录后，仅在 df-integration 的 dev Profile 中加入 headers 数组：Authorization: datafactory@<token>、Accept-system-org: <orgId>。使用本地私有配置写入，不在 stdout、参数、Git 中记录 Token。不要启用会在 401 后重放请求的认证 callback；所有业务调用使用 --rsh-retry 0、--rsh-no-cache；401 或超时后停止写入并先重新查询实际状态，不自动重放。校验选定网关 origin 和路由，不启用跨 origin 操作或不可信重定向。

## 4. 第一阶段：认证、查询与配置维护

以下为生成命令的预期形态：使用同一配置，先执行各 API 和操作的 --help，确认实际命令名、必填位置参数及 Content-Type，特别是 orgId 的位置。命令示例中 $CFG、$ORG 是 Shell 变量；@./ 文件相对当前私有工作目录，规避 Windows 盘符歧义。示例为 Bash 语法，Windows 可由 Python subprocess 传参并二进制捕获 stdout/stderr，不使用 PowerShell 5.1 的文本重定向保存原始报文。真实调用统一追加 --rsh-retry 0 --rsh-no-cache；原生 DTO 不加 -o、filter 或 collection，stdout 原始字节保存到文件。每一步需同时检查 CLI 退出码、业务 success=true、响应 data 结构和预期身份，不满足即停止。

### B01 获取机构列表

```sh
restish --rsh-config "$CFG" --rsh-profile dev df-frame get-hospital-info @./hospital-request.json --rsh-retry 0 --rsh-no-cache
```

hospital-request.json 为 {"userId":"<actual userId>"}。从 data 数组按预先绑定机构的 dataId 选中唯一记录，核对 dataName；dataId 必须为 string，不能从名称、顺序或历史报文猜测 orgId。原始响应本地保存为 hospitals.json。

### B02 Frame 登录

复用已有 [DF API 认证逻辑](../../.agents/skills/df-api-service/scripts/df-api.mjs) 中 AES-256-CBC、PKCS7、Base64 加密步骤；仅提取或调用加密函数，不调用其 login/request HTTP 实现，以免绕过 Restish。密码从私有凭据读取，不能明文提交，也不能把历史密文当作可分发凭据。login-request.json 包含 userId、实际 String orgId、加密后的 password。

```sh
restish --rsh-config "$CFG" --rsh-profile dev df-frame user-login @./login-request.json --rsh-retry 0 --rsh-no-cache
```

读取 data.portal_accessToken，验证非空并核实 Token 有效期/当前身份；更新 Integration Profile 的两个 Header。删除临时登录报文及 Token 响应，保存脱敏结果。后续使用同一 Token 调用 Integration，不再次登录，除非重新开始明确授权的执行。机构查询及登录不附带 Integration Token。

### B03 查询目标作业

```json
{"index":1,"size":15,"searchKey":"<authorized test job name>","key":{"shareFlag":-1}}
```

```sh
restish --rsh-config "$CFG" --rsh-profile dev df-integration page-etl-job "$ORG" @./page-request.json --rsh-retry 0 --rsh-no-cache
```

从 data 数组选中与事先指定 Job ID、orgId 完全一致且处于 OFFLINE 的唯一副本。分页必要时继续，不因首个结果相似而选中其他作业。保存完整作业对象为 job.json，不保存整个响应信封为后续请求。

### B04 查询作业和任务

```sh
restish --rsh-config "$CFG" --rsh-profile dev df-integration get-job-detail @./job.json --rsh-retry 0 --rsh-no-cache
restish --rsh-config "$CFG" --rsh-profile dev df-integration get-task-details @./job.json --rsh-retry 0 --rsh-no-cache
```

getJobDetail 返回 data 对象；getTaskDetails 返回 data 数组。核对作业 ID、机构、任务 ID 集合。按已验证的 saveJob 拼装规则，用任务列表数组替换完整作业对象的 tasks；保存 job-before.json。不要仅传 ID，不把响应信封放入 tasks。选择已授权的唯一 DF Task，保存完整任务列表对象为 task.json。

### B05 查询完整任务详情、验证 DTO

```sh
restish --rsh-config "$CFG" --rsh-profile dev df-integration get-task-detail @./task.json --rsh-retry 0 --rsh-no-cache
```

从 data 取完整任务为 task-before.json，核实 id/jobId/orgId、stepList、hopList、字段映射、数据源及表 ID。对实际 job-before.json、task-before.json 进行递归无损 JSON 检查（Python int/Decimal，严格比较 JSON 类型，禁止 bool 与 int 等价）：所有 String ID 原样保留；裸整数若超过 ±9007199254740991，或存在不能精确 round-trip 的精确小数，停止受影响写入；不擅自修改实际类型。

在现有本地 Mock 上使用同一 Restish、相同 JSON 内容、@file 路径回显捕获请求体（真实报文只能在获准本机使用），比较所有字段、值、类型；普通格式化不要求字节相同。若实际 Native DTO 无损则本轮精度准入通过。响应保存走 raw；如拟使用 -o json 或 filter，需另做同样精度比较，通过前不用其生成工程资产。保留合成裸 int64 原 A06 FAIL，不改写原测试报告。

### B06 修改并保存 Job

再次确认副本、机构、权限和无并发修改。只修改 job-before.json 的顶层 remark（唯一 POC 标记，例如 restish-poc-<run-id>），其他值与字段不变，保存 job-edit.json。禁止改 SQL、调度、数据源或关联 ID。

```sh
restish --rsh-config "$CFG" --rsh-profile dev df-integration save-job "$ORG" @./job-edit.json --rsh-retry 0 --rsh-no-cache
```

成功后重新 pageEtlJob、getJobDetail、getTaskDetails，验证新 remark 持久化、作业及任务 ID 集合正确，其他业务配置无意外变化。saveJob 是完整保存，不允许只传少量字段。保存前后日志时间、服务器维护字段可能变化，必须记录差异。

### B07 修改并保存 DF Task

在 B06 完成后重新查询任务列表及详情，以当前完整 data 构造 task-current.json，仅修改顶层 remark（须实际存在且产品支持保存；否则本项标为 BLOCKED，不猜测改动字段），保存 task-edit.json。

```sh
restish --rsh-config "$CFG" --rsh-profile dev df-integration save-task-df "$ORG" @./task-edit.json --rsh-retry 0 --rsh-no-cache
```

重新 getTaskDetails、getTaskDetail，验证修改真实生效。对照步骤 ID、hop 端点、字段名、映射、SQL、数据源和目标表等业务内容。历史样本证明原值 saveTaskDf 也会重建列元数据 ID 和时间戳；因此不把数据库物理状态逐字节一致作为要求，但所有重新生成的引用必须一致且已解释。不能简单忽略全部 ID 或时间字段。见 [saveTaskDf 实测](../../08-knowledge/df/api/save-task-df/README.md)。

### B08 恢复及验收

以重新读取的当前完整 DTO 为基础，在没有并发修改且当前 remark 等于本次 POC 标记时恢复原始 remark（包括原值 null 的情形，若产品无法恢复则记录并处置副本）。恢复 Task 与 Job 时均使用最新对象并回读，避免旧 DTO 覆盖新生成的字段 ID。只恢复本次业务字段，不承诺恢复服务端时间戳、物理 ID 或内部审计事实。若任何保存结果不明确、意外差异或恢复失败，停止自动写入，标记 FAIL/BLOCKED，保留证据，按批准方式处置隔离副本。未获授权不自动删除作业。测试完成后清理本地密文与 Token，按要求留存脱敏报告。

## 5. 第一阶段验收矩阵

| ID | 必须满足 | 预期状态 |
| --- | --- | --- |
| B01 | Restish 生成命令通过 Frame 网关取得真实机构列表，orgId String | PASS（提交报告） |
| B02 | Restish 非交互登录，Token 与机构上下文正确，不泄漏凭据 | PASS（提交报告） |
| B03 | Integration 同 Token 查询授权作业，精确匹配 Job ID/机构 | PASS（提交报告） |
| B04 | 完整 Job 与 Task 列表查询及关联正确 | PASS（提交报告） |
| B05 | 真实完整 Job/Task DTO 在 @file 路径语义无损；原始响应无损；异常数字有明确处理 | PASS（提交报告） |
| B06 | 修改完整 Job DTO 并保存，重新查询确认真实生效 | PASS（提交报告） |
| B07 | 修改完整 DF Task DTO 并保存，回读及配置关系正确 | PASS（提交报告） |
| B08 | 恢复原业务字段、无意外配置变化、记录服务端维护字段差异；401/超时不重放写请求 | 配置恢复 PASS；实际认证失效及不重放仍需目标环境补验 |

每项记录实际 CLI（脱敏）、版本、契约 hash、响应业务结果、对象身份核对、前后差异、PASS/FAIL/BLOCKED。区分 HTTP 成功和业务成功；真实 401 不主动对写接口制造，使用原 A 组 Mock 补验证确定性失败且无重放，真实执行仅遇到时按停止策略处理。不要把只有 curl 或 df-api.mjs 调用成功的结果计入 Restish POC。

第一阶段报告 B01–B08 通过，已足以支持已验证范围的查询及配置维护能力。B05 对真实 Job/Task DTO 通过本地 Mock 严格语义比较，不要求序列化字节完全一致；不覆盖所有数值及全部 DTO。B08 实际 401/超时不重放写入的验证不得由配置恢复成功替代，正式 Runtime 接入前按 [总体方案](2026-12-12-openapi-cli-runtime.md) 补验。


## 6. 第二阶段：ETL 执行与调度

### 6.1 目标与执行前置条件

验证 DF 原生研发和运行闭环：生成 SQL → 调试提交 → 关联任务实例 → 日志与终态 → 数据结果 → 创建 BATCH 调度 → 调度配置及执行 → 监控 → 下线与清理。不是重新验证 DF 的全部 API，也不引入额外执行框架。

第一阶段 B01–B08 通过后，使用官方 Restish 2.3.0、相同网关和获准机构上下文。Token 过期时重新执行 B01/B02 并核实身份；不自动重放任何执行或写入请求。

提前准备一个独立的可执行 POC 作业，优先一个完整 DF 任务（输入、处理、输出步骤和连接齐备），使用合成测试数据、专用目标表、明确的输入范围及预期数据结果；如需验证 SQL 任务则另用隔离的 SELECT 1 样本。调度必须核实整个作业下所有任务的输入、输出和副作用，不允许仅因作业是“副本”便执行真实业务目标。允许在隔离对象内调整测试 SQL 或配置；不得修改稳定作业、真实业务表、全局集群默认值或其他调度。记录初始状态、数据基线、运行时间上限、停止和清理方法、责任人及授权。预先明确是否允许上线和 Cron 触发，未授权上线不得调用上线接口。

### 6.2 OpenAPI 投影增量与命令

在第一阶段 Integration POC 投影上增加实际需要的操作，保留原始 components、operationId、Query 定义和 /dataintegration server。不修改原始契约。下表所有路径均为 POST，网关完整路径为 /dataintegration/api/v1/ + 表中相对路径。命令以 Restish --help 为准，所有调用仍使用显式配置、dev Profile、--rsh-retry 0、--rsh-no-cache；响应原始字节保存。下列命令只展示操作部分，以第一阶段命令公共前缀执行。

| 用途 | 相对路径 | 必填 Query（原契约） |
| --- | --- | --- |
| 获取 Worker Group | env/getWorkerGroups | 无 |
| 获取可用集群 | env/getDfClusterManagers | orgId |
| 生成 SQL | task/generateSql | 无 |
| DF 调试 | task/testDfTask | 无 |
| SQL 调试（按需） | task/testSqlTask | 无 |
| 查询调试实例 | task/getTaskLogs | 无 |
| 日志分页 | log/readLog | taskInstanceId, skipLineNum, limit |
| 停止调试实例（必要时） | task/stopTask | 无 |
| 创建批量调度 | job/batchCreateSchedule | orgId |
| 查询调度列表 | schedule/pageEtlScheduleJob | orgId |
| 查询调度详情 | schedule/getScheduleJob | 无 |
| 保存调度配置 | schedule/saveScheduleJob | orgId |
| 查询执行设置 | schedule/getExecuteSettings | currentOrgId |
| 立即执行一次 | schedule/executeOnce | 无 |
| 查询调度调试记录 | schedule/getJobDebugLogs | 无 |
| 上线条件检查 | schedule/scheduleCheckOnline | 无 |
| 获取上线设置 | schedule/scheduleJobOnlineSet | 无 |
| 上线 | schedule/scheduleOnline | 无 |
| 下线 | schedule/scheduleJobOffline | 无 |

若 getJobDebugLogs 不覆盖 executeOnce 或 Cron 实例，则先结合目标部署实际页面调用和原始 OpenAPI 核实 log/getJobLogs、log/getTaskInstances 或 dag/getProcessInstanceDag 的请求及关联规则，再纳入最小投影，不凭 operationId 推测参数。调度流程停止接口同样必须在执行前核实真实 API、权限及实例定位，不能把 task/stopTask 假定为整个调度流程的停止接口。

### C01：任务配置与 SQL 生成

通过第一阶段 getTaskDetail 重新读取完整可执行 DF Task DTO，核实机构、任务 ID、源及目标连接、输入数据、输出策略和 Worker Group；getWorkerGroups 用已验证空对象请求查询，按实际授权选择工作组，不直接假定 default 可用。

```sh
df-integration get-worker-groups @./empty.json
df-integration generate-sql @./task-current.json
```

检查 success=true、data 为非空 SQL 字符串；核对预期 SQL 逻辑、表及参数，生成成功不等于执行成功。保留生成的 SQL 及其 hash。若需要调整隔离任务，沿用 B07 的完整 DTO 保存和回读机制。新增 DTO 也应符合 B05 的原生数值及 String ID 无损门槛。

证据：[generateSql](../../08-knowledge/df/api/generate-sql/README.md)、[getWorkerGroups](../../08-knowledge/df/api/get-worker-groups/README.md)。

### C02：ETL 调试提交与实例关联

在提交前执行 getTaskLogs 保存实例 ID 集合，确认没有并行执行；然后提交一次完整任务。

```sh
df-integration get-task-logs @./task-current.json
df-integration test-df-task @./task-current.json
df-integration get-task-logs @./task-current.json
```

使用实际 workerGroup 和完整任务配置；不能为规避写入而删除输出节点和所有连接后将其当作完整 DF 执行测试。testDfTask 的 success=true 仅表示提交接受。对照提交前后实例 ID、所属任务 ID、流程实例 ID、时间和执行上下文，确定唯一新增实例。若无法唯一关联，停止后续提交并标记 BLOCKED，不依靠“最新一条”猜测。

按预设间隔（建议 5–10 秒）轮询 getTaskLogs，设明确上限（建议 10 分钟，按实际任务复杂度调整）。必须确认目标实例实际达到 SUCCESS；SUBMITTED_SUCCESS、RUNNING_EXECUTION 均非成功终态。FAILURE、STOP、KILL 或超时未确认均不得记为执行成功。发生失败时保留原始业务错误和日志；如需停止，仅使用已核实且授权的本次实例停止入口，随后确认终态。禁止自动重复提交。

SQL Task 的 testSqlTask 可作为按需补充，不用 SQL 成功替代 DF 任务成功。

证据：[testDfTask](../../08-knowledge/df/api/test-df-task/README.md)、[testSqlTask](../../08-knowledge/df/api/test-sql-task/README.md)、[getTaskLogs](../../08-knowledge/df/api/get-task-logs/README.md)、[stopTask](../../08-knowledge/df/api/stop-task/README.md)。

### C03：日志和实际数据结果验证

使用 C02 唯一关联的任务实例 ID（不是任务定义 ID），调用：

```sh
df-integration read-log "$TASK_INSTANCE_ID" 0 100
```

通过 data.lineNum 推进 skipLineNum；运行中暂时返回空日志不代表结束。终态后读取至无新增日志，记录日志与实例的对应关系；运行参数、密码、患者信息等敏感字段不得入共享 Git。

使用当前环境已授权的只读数据库查询或已验证的数据预览能力检查专用目标表：行数、关键字段值、业务键、重复情况及预期转换结果。若只验证 CLI 层运行结果而没有独立数据证据，单列数据验证 BLOCKED，不将 SUCCESS 当作正确出数。数据库验证工具只作为独立结果断言，DF API 调用仍全部通过 Restish。

证据：[readLog](../../08-knowledge/df/api/read-log/README.md)。

### C04：创建并读取 BATCH 调度

先通过 pageEtlScheduleJob 查询当前来源 Job ID 对应的调度（必要时完整分页），确认不存在重复调度、无活动实例。使用 getDfClusterManagers 查找当前机构获准集群，按真实集群 ID 选择。以 pageEtlJob 返回的完整最新作业对象构造请求：

```json
{
  "executionModes": ["BATCH"],
  "workCluster": "<authorized cluster id>",
  "jobList": ["<replace with full current Job object>"]
}
```

上例 jobList 元素是完整 JSON 对象，字符串仅为占位说明，不是实际入参。执行：

```sh
df-integration batch-create-schedule "$ORG" @./batch-request.json
df-integration page-etl-schedule-job "$ORG" @./schedule-page.json
df-integration get-schedule-job @./schedule-id.json
```

schedule-page.json 参考已实测分页 JSON（index、size、searchKey、key）；原 OpenAPI 描述的 pageSet 包装与实测扁平 JSON 有偏差时记录，不随意改变真实请求。schedule-id.json 使用实际调度 id 和 orgId。batchCreateSchedule 返回成功消息而非新 ID，须按来源 jobId、orgId、BATCH 模式及创建前后差异找到唯一新调度。调度 id 与集成 jobId 不混用。回读完整 scheduleTasks、relations、taskId 对应关系及初始 OFFLINE 状态。

使用 batchCreateSchedule 而不是此前发生重复键错误的直接 createSchedule；不自动重试创建。

证据：[batchCreateSchedule](../../08-knowledge/df/api/batch-create-schedule/README.md)、[pageEtlScheduleJob](../../08-knowledge/df/api/page-schedule-job/README.md)、[getScheduleJob](../../08-knowledge/df/api/get-schedule-job/README.md)。

### C05：调度配置修改、保存及回读

以 getScheduleJob.data 完整 DTO 为基础，验证一次可逆的调度备注修改；保留所有任务和关系，不以列表空数组替代详情、不修改实际周期或任务拓扑。

```sh
df-integration save-schedule-job "$ORG" @./schedule-edit.json
df-integration get-schedule-job @./schedule-id.json
```

验收备注、调度 ID、关联集成任务、任务及关系集合、工作组及 OFFLINE 状态均正确。确认修改前后差异；使用最新 DTO 恢复备注。若备注不支持通过完整保存修改，则 BLOCKED，不猜测其他字段。历史实测原值保存会变化时间字段，不要求物理状态回滚。

证据：[saveScheduleJob](../../08-knowledge/df/api/save-schedule-job/README.md)。

### C06：调度立即执行一次

先使用 getExecuteSettings（必填 currentOrgId）获取执行设置并重新核实完整调度任务清单、关系、选中范围和全部潜在目标。该查询在某些本地源码条件下可能修复重复 JobRun，按副作用不明处理。保留 getJobDebugLogs 及实际运行监控接口的提交前实例集合。用真实执行设置构造 executeOnce 请求；commandParam、extendParams 等按实际报文处理。

```sh
df-integration get-execute-settings "$ORG" @./schedule-id.json
df-integration get-job-debug-logs @./schedule-id.json
df-integration execute-once @./execute-settings.json
```

先核实目标版本是否允许离线立即执行；若必须上线，先满足 C07 上线安全前置条件，不猜测。只提交一次，不并行使用 testExecuteJob 或 jobDebug。历史记录表明 testExecuteJob 可能重载父作业并把所有子任务设为选中，因此不作为本轮单次执行默认入口。

轮询已核实的流程及任务实例查询，按 scheduleJobId、processInstanceId、taskInstanceId、来源集成 Task ID、提交时间及前后 ID 差异唯一关联本次执行。确认流程 SUCCESS、预期任务终态正确，无额外运行；读取日志并核验专用目标表数据结果。此前 executeOnce 的成功响应未证明终态，本项必须补齐这一证据。若只能取得混合历史实例且不能唯一关联，标记 BLOCKED。

证据：[getExecuteSettings](../../08-knowledge/df/api/get-execute-settings/README.md)、[executeOnce](../../08-knowledge/df/api/execute-once/README.md)、[getJobDebugLogs](../../08-knowledge/df/api/get-job-debug-logs/README.md)。

#### C06 实测基线（2026-12-13）

- 提交：`executeOnce` 返回 `success=true`；服务端要求 `children` 与 `scheduleTasks` 至少一个 `checkOnline=1`，否则业务失败“请至少勾选一个子任务信息”（前两次失败未产生实例）。
- 实例关联：流程实例 `543036182089728`、任务实例 `543036188299264`，按提交前后差集唯一关联。
- 运行观测：10:59:52 提交、11:00:04 任务开始；日志 `select-count` 从 2 增长到 764、`insert-count=0`，11:16 后无新增日志。
- 停止：授权调用 `task/stopTask` 返回成功，任务终态 `KILL`、流程 `STOP`（11:17:42）。
- 数据影响：目标表 `public.surg_exec_record` 本次部分写入 94 行（`local_created_at=11:00:15.53`），业务键唯一。
- 性能对比：同一任务 `testDfTask` 调试 2 分 23 秒完成 100 行；调度执行慢约 7 倍，原因是调度使用全范围 `lowerbound/upperbound`，扫描范围更大。

**Review 验收口径**：Restish Runtime 能力 PASS（正确提交、唯一关联、状态/日志查询、授权停止及结果获取）；原业务验收未通过（任务 KILL、流程 STOP、部分写入 94 行，无完整预期结果）。不以授权停止代替 SUCCESS，也不因 ETL 慢查询否定 CLI 选型。`check_c06.py` 的 SUCCESS 断言保留其原业务含义；补测时使用隔离任务、可控数据范围及资源，验证立即执行达到 SUCCESS 且数据断言通过。

### C07：上线、定时触发及下线

在明确获准上线、所有可能被执行的任务均安全、已核实停止接口及清理能力的情况下，调用 scheduleCheckOnline、scheduleJobOnlineSet；检查返回的真实 Cron、useCron、startTime、endTime、timezoneId 和 checkOnline。只选择预先授权的任务；调度产品语义可能自动补充 Cron，不能假定没有显式配置就不会定时执行。

若验证 Cron，配置明确的短测试窗口、一次预期触发及防重复措施（采用目标版本实际支持的配置，不编造 Cron 字段或语义）；若无法可靠限制触发次数或禁用意外周期，停止上线并标 BLOCKED。验证前后对照实际持久化配置、时区、上线状态。上线后立即回读，若出现非预期 Cron，立即按已授权方法下线及检查实例。验证预期自动触发的实例唯一关联、终态 SUCCESS、日志及数据结果，不能以 executeOnce 代替定时触发证据。

```sh
df-integration schedule-check-online @./schedule-current.json
df-integration schedule-job-online-set @./schedule-current.json
df-integration schedule-online @./online-settings.json
df-integration get-schedule-job @./schedule-id.json
df-integration schedule-job-offline @./schedule-current.json
```

最后一步必须使用最新回读 DTO。确认父作业与全部调度任务 OFFLINE、无活动流程或排队实例，并在下一预期触发窗口通过监控证据确认无新增运行。下线不代表已停止现有实例或清空 Cron。对本次仍活动的实例按已核实授权的停止接口处理，并确认终态。不进行删除测试。

历史风险证据：[scheduleOnline](../../08-knowledge/df/api/schedule-online/README.md)、[scheduleJobOffline](../../08-knowledge/df/api/schedule-job-offline/README.md)、[调度补测会话](../../08-knowledge/df/api/schedule-session/README.md)：用户未设置 Cron，但上线后曾出现 0 0/10 * * * ?；先前多个调试实例未能明确关联各次提交。第二阶段必须避免复现无控制的周期和并发提交。

#### C07 实测基线（2026-12-13）

- 受控触发：仅勾选 `surg_exec_record`，11:40:04 产生唯一新流程实例 `543046058987520`、任务实例 `543046064017408`，与提交前快照差集唯一关联。
- 下线：**在 11:40:04 触发瞬间调用 `scheduleJobOffline` 返回业务失败**（`10001 Scheduler[QUARTZ-003] Delete quartz job error`），调度保持 `ONLINE`；待本次触发完成、回读确认无排队实例后重试成功，父作业及 9 个任务均为 `OFFLINE`。目前仅证实触发期间下线失败、后续重试成功的时序现象；产品设计约束或并发缺陷尚待源码/日志确认。不将固定等待时长视为可靠保证，应依据实际触发、运行状态和接口结果核实是否下线成功。
- 触发实例终态：同任务调度执行约需 18 分钟，终态另行确认；按 C06 口径，执行时长由外部计算负责。
- 重测（`surg_bld_transfusion`）：12:00:04 Cron 触发唯一流程实例 `543050974085120`、任务实例 `543050980315136`，终态 **SUCCESS**（12:02:08–12:02:50）；触发完成后等待 20 秒下线，首次成功，父作业及 9 个任务 `OFFLINE`。目标表 `public.surg_bld_transfusion` 重写 1364 行，业务键唯一、`hospital_soid` 与 `sys_soid` 正确；`encounter_type_no=4→住院` 416 行、`1→门诊` 11 行、`1→NULL` 937 行，NULL 与历史基线一致。无活动实例。

### C08：清理和结果交付

确认两阶段修改的业务字段已恢复，测试调度已下线，所有本次实例处于终态，专用目标表按预先授权方式保留或清理，其他环境/作业未受影响。不调用 deleteScheduleJob/deleteScheduleTask，不强制成功、不执行队列强制启动或优先级修改。记录运行 ID、输出证据、配置差异、清理状态及剩余风险；仅提交脱敏报告和合成 fixture，不提交原始真实凭据和敏感日志。若下线或停止失败，停止进一步提交并通知环境责任人按预先约定的处置方式接管。

## 7. 第二阶段验收矩阵

| ID | 验收条件 | 状态 |
| --- | --- | --- |
| C01 | 完整 DF DTO 正确生成 SQL、执行资源和目标已核实 | PASS |
| C02 | 调试一次提交，唯一实例关联，最终 SUCCESS | PASS |
| C03 | 日志正确分页关联，专用目标表实际数据满足断言 | PASS |
| C04 | 创建唯一 BATCH 调度，任务及关系完整、初始 OFFLINE | 已有调度查询 PASS；实际创建未验证（复用既有调度） |
| C05 | 调度完整 DTO 配置修改、保存、回读及恢复正确 | 修改保存回读 PASS；原备注恢复未通过（见 C08） |
| C06 | 调度立即执行一次，唯一流程/任务实例关联，终态 SUCCESS 及完整预期数据 | Runtime PASS；业务执行未通过（KILL/STOP、部分写入） |
| C07 | 安全上线、受控定时触发、终态及下线验证通过；无非预期运行 | PASS（`surg_bld_transfusion` 受控触发 SUCCESS，数据核对通过，触发后下线成功） |
| C08 | 配置恢复、调度下线、无活动实例、测试数据处置完成 | 下线及无活动实例 PASS；备注恢复 FAIL（null/空串不生效）；数据最终处置证据待确认 |

两阶段实测已足以确定官方 Restish 2.3.0 为 DF 主 Runtime，原业务验收缺项不作为框架选型阻断条件；但不得据此宣称完整调度及生产准入全部通过。原提交报告的 PASS 口径作为历史记录保留，本矩阵区分 Runtime 与业务验收。若某项缺少权限、隔离环境或证据，明确 BLOCKED，不以跳过代替 PASS。原 A 组测试及 FAIL 记录不修改，备用源码补丁不启用。

C06 的慢查询基线（`select-count` 764、运行 18 分钟、部分写入 94 行）用于说明：Restish 负责提交与结果获取，ETL 执行性能是任务 SQL 和外部计算资源的问题，应在任务配置层优化时间范围与并发资源，而不是调整 CLI 等待策略。

## 8. 最小补验计划

| ID | 补验内容 | 时机及验收 |
| --- | --- | --- |
| A05 / 环境 | Linux 与真实兼容 DEV/UAT 切换 | 在目标 Agent 运行环境接入前；固定版本、显式配置、无手工注册，环境/机构及凭据不串用 |
| B08 / 安全 | 认证失效、HTTP/业务失败、超时及结果未知 | 正式 Skill 切换前；无自动重复提交，受影响操作停止并回查，区分失败层次 |
| C04 | 新建独立隔离 BATCH 调度 | 调度创建场景接入前；唯一新 ID、完整节点与关系、OFFLINE，禁止重复创建 |
| C06 | 立即执行成功及数据结果 | 调度执行场景接入前；一次提交、唯一实例、SUCCESS、预期数据断言 |
| C05/C08 | 调度备注恢复与测试数据处置 | 核实产品字段更新语义；确认原值恢复或经授权隔离处置，记录数据影响及终态 |
| C07 | 下线时序及 Cron 控制 | 只在实际调度场景按需核实；失败回查真实状态，无非预期运行，不以固定等待代替状态判断 |
| 文件与部署 | preLoadExcels、UpgradeJobDto、saveUpgradeJob、exportJobs | 后续独立部署应用/资产采集小闭环；真实 multipart、二进制文件及 DTO 回读验证 |

不重复已通过的 POC 项；产品正式契约或 Skill 变更时复用既有用例做受影响范围回归。后续实施优先级及职责见 [OpenAPI CLI 总体方案与计划](2026-12-12-openapi-cli-runtime.md)。
