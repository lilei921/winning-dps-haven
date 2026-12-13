# Restish DF 真实接口最小闭环 POC

- 日期：2026-12-13
- 状态：待执行；本文件是验证方案及执行清单，不是运行结果。
- 关联：[OpenAPI CLI Runtime 方案](2026-12-12-openapi-cli-runtime.md)、[A 组 POC](../references/restish-poc/README.md)。

## 1. 目标和范围

采用官方 Restish 2.3.0，验证 Frame 获取机构列表、登录后使用同一 Token 和机构上下文调用 Integration 查询、修改、保存、回读和恢复业务字段。所有真实 HTTP 调用由 Restish 执行，辅助脚本仅负责密码加密、文件读写、选择对象及断言，不用 curl、df-api.mjs 等替代业务请求。

主方案：复用产品现有 Long → String 的 HTTP JSON 传输规范；原 A06 合成裸 int64 的 FAIL 记录保留，改以真实产品 Native DTO 无损作为本次精度准入条件。公共框架序列化源码与覆盖范围仍需核实；禁止无条件假定所有产品和字段均使用 String。若当前真实契约含不可无损处理的数字，停止受影响写入，定位问题后才评估上游最小补丁及重新编译（备用方案）。不在此次 POC 修改 Restish。

本轮仅验证 DEV 已授权的独立、离线 DF 测试作业副本和其中一个 DF 类型任务；不运行 ETL、不修改 SQL 或源/目标表、不导入导出 Excel、不访问 PROD、不扩大至 BI。A05 Linux 若为当前实际运行平台，先完成同版本独立运行复测；否则单列未覆盖，不声称整体跨平台验收完成。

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

## 4. 执行步骤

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

## 5. 验收矩阵

| ID | 必须满足 | 预期状态 |
| --- | --- | --- |
| B01 | Restish 生成命令通过 Frame 网关取得真实机构列表，orgId String | 待验证 |
| B02 | Restish 非交互登录，Token 与机构上下文正确，不泄漏凭据 | 待验证 |
| B03 | Integration 同 Token 查询授权作业，精确匹配 Job ID/机构 | 待验证 |
| B04 | 完整 Job 与 Task 列表查询及关联正确 | 待验证 |
| B05 | 真实完整 Job/Task DTO 在 @file 路径语义无损；原始响应无损；异常数字有明确处理 | 待验证 |
| B06 | 修改完整 Job DTO 并保存，重新查询确认真实生效 | 待验证 |
| B07 | 修改完整 DF Task DTO 并保存，回读及配置关系正确 | 待验证 |
| B08 | 恢复原业务字段、无意外配置变化、记录服务端维护字段差异；401/超时不重放写请求 | 待验证 |

每项记录实际 CLI（脱敏）、版本、契约 hash、响应业务结果、对象身份核对、前后差异、PASS/FAIL/BLOCKED。区分 HTTP 成功和业务成功；真实 401 不主动对写接口制造，使用原 A 组 Mock 补验证确定性失败且无重放，真实执行仅遇到时按停止策略处理。不要把只有 curl 或 df-api.mjs 调用成功的结果计入 Restish POC。

本轮全部通过后，可以确认官方 Restish 适用于已验证 DF API 的查询和配置修改场景，推进后续 ETL 验证；不等于 Excel 文件、UpgradeJobDto、任务运行终态、BI 查询精度或全部 481 操作已验收。现有 Skill 不在本轮改动。
