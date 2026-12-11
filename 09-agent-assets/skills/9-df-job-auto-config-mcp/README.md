# 9-df-job-auto-config-mcp（DataFactory 作业自动配置 · MCP 版）

本目录是基于 [6-df-job-auto-config](../6-df-job-auto-config/SKILL.md) 新建的独立 Skill（技能名 `df-job-auto-config-mcp`）：**保留原技能的全部业务规则与防坑约束，将底层 HTTP API 调用替换为 `df-96` MCP 工具调用**，不对原有 `6-df-job-auto-config` 做任何修改。

## 定位与分工：人和 AI 定方案，脚本替你点完 DF 页面

使用 `scripts/mcp_job_runner.py` 时，分工很明确：

- **跑脚本之前（人 / AI 做决定）**：脚本**不会自己猜**要抽哪张源表、写哪张目标表，也不会编造业务转换口径。你需要（或先由 AI 结合 `4-file-to-md` / `5-sql-mapping`）明确源表、目标表，以及多表场景下的 `SELECT` 映射 SQL 文件。
- **跑脚本之后（脚本走 `df-96` MCP 干体力活）**：把参数喂给脚本，它会自动完成查主题/数据源/真实库表字段、新建或补齐作业与子任务、填源表/SQL 与目标表、按精确字段名自动连映射线（并列出未匹配目标字段）、回查防乱码与连线方向；按需再自动触发真机 Flink 调试抓读写行数、挂上 `BATCH` 下线态调度。

## 什么情况下用脚本，什么情况下直接让 AI 调 MCP

| 场景 | 推荐方式 |
| --- | --- |
| 一次批量创建/补齐多张表、源库表数量很大（如 `WINDBA` 8,000+ 张表）、或想先 `--dry-run` 预演再一键落库 | **跑批量脚本 `scripts/mcp_job_runner.py`** |
| 微调单个任务的几行 SQL、排查一次运行报错、查单个作业详情 | **由 Agent 在对话里直接调单个 `df-96` MCP 工具** |
| 维护旧版老页面（`/webui-datafactory/processdesign`）作业 | **继续使用原技能 `6-df-job-auto-config`**（`df-96` MCP 仅面向新版页面） |

## 与原 Skill 的核心区别

| 维度 | 原 `6-df-job-auto-config` | 本技能 `df-job-auto-config-mcp` |
| --- | --- | --- |
| 底层调用方式 | 登录拿 Token 后直接调 DF HTTP API + 浏览器 | 统一走 `df-96` MCP 工具（含 `tools/list` 实时 schema 自省） |
| 适用范围 | 旧版 `processdesign` + 新版 `dataIntegrationJob` | **仅面向新版 `/webui-datafactory/dataIntegrationJob`** |
| 使用方式 | 依赖大脚本或手写 HTTP 请求 | **双路径结合**：单任务/排障由 Agent 直调 MCP；多表批量走 MCP 脚本 |
| 鉴权配置 | 本地登录配置文件（用户名/密码） | 复用仓库根目录 `.mcp.json`（支持 `--org-id` 单次覆盖机构，不改共享配置） |
| 依赖环境 | 需要 `requests` 等第三方库 | **纯 Python 3 标准库**，零第三方依赖 |

## 目录结构

```text
9-df-job-auto-config-mcp/
├── README.md                     # 本说明文件
├── SKILL.md                      # Agent 执行主规范（直调 MCP + 批量脚本双路径）
├── references/
│   └── api-to-mcp-map.md         # 原 HTTP API 到 df-96 MCP 工具对照表与真机踩坑记录
├── scripts/
│   ├── df96_mcp_client.py        # df-96 HTTP/SSE MCP 客户端（支持 tools/list 自省与 schema 适配）
│   └── mcp_job_runner.py         # 批量脚本（查 schema、预演、建/修作业、调试、加调度）
└── tests/
    └── test_mcp_job_runner.py    # 离线单元测试（含本地 Mock MCP Server）
```

## 快速开始（`scripts/mcp_job_runner.py`）

运行前提：本机有 Python 3，且仓库根目录已按 `.mcp.example.json` 配好 `.mcp.json`（或通过 `--mcp-config` 指定路径）。

### 1. 首次连机：核验真实 `df-96` 工具参数（纯只读）

```bash
python3 scripts/mcp_job_runner.py --inspect-tools --org-id <orgId>
```

### 2. 多表 SQL 模式（`script`）：先预演检查，再正式落库

SQL 文件要求 UTF-8 编码，只写 `SELECT` / `WITH ... SELECT` 查询，每张表开头写标记 `--- TARGET_TABLE: 表名 ---`（也兼容 `-- 目标表：public.表名`）：

```bash
# 第一步：纯只读预演（--dry-run），打印匹配/未匹配字段并把生成的 JSON 存到 ./df-preview
python3 scripts/mcp_job_runner.py \
  --dry-run \
  --dump-dir ./df-preview \
  --org-id <orgId> \
  --topic-parent-name "5xHIS+WiNEX" \
  --topic-name "输血信息" \
  --job-name "5X-血型鉴定回写检验5.0" \
  --source-datasource "检验50" \
  --source-schema "dbo" \
  --target-datasource "HDW_greenplum" \
  --target-schema "public" \
  --target-table "medtech_lis_report" \
  --target-table "medtech_lis_report_result" \
  --sql-file "/path/to/mapping.sql" \
  --template-job-name "5X-护理(5.0)"

# 第二步：确认无误后去掉 --dry-run，按需加上 --debug 和 --schedule（默认下线态，不自动上线）
python3 scripts/mcp_job_runner.py \
  --org-id <orgId> \
  --topic-parent-name "5xHIS+WiNEX" \
  --topic-name "输血信息" \
  --job-name "5X-血型鉴定回写检验5.0" \
  --source-datasource "检验50" \
  --source-schema "dbo" \
  --target-datasource "HDW_greenplum" \
  --target-schema "public" \
  --target-table "medtech_lis_report" \
  --target-table "medtech_lis_report_result" \
  --sql-file "/path/to/mapping.sql" \
  --template-job-name "5X-护理(5.0)" \
  --debug \
  --schedule \
  --schedule-cron "0 0 2 * * ?"
```

### 3. 单表直接抽取模式（`table`，不用写 SQL 文件）

```bash
python3 scripts/mcp_job_runner.py \
  --org-id <orgId> \
  --topic-parent-name "ODS" \
  --topic-name "ODS定时同步" \
  --job-name "winex_单表同步" \
  --source-datasource "WINEX" \
  --source-schema "WINDBA" \
  --target-datasource "HDW_greenplum_GA" \
  --target-schema "ods_win60" \
  --target-table "appointment" \
  --input-mode table \
  --template-job-name "winex_batch1"
```

- 源表带前缀（如 `WN_APPOINTMENT`）时加 `--source-table-prefix WN_`（或显式 `--source-table <源表名>`）；
- 自定义增量条件时加 `--where-string "<条件>"`（仅想 0 行测试联通而不写数据时可传 `--where-string "1 = 0"`）。

### 常用参数速查

| 参数 | 作用 |
| --- | --- |
| `--inspect-tools` | 纯只读核查目标环境 `df-96` 工具清单与真实入参 |
| `--dry-run` / `--dump-dir` | 纯只读预演，不执行任何写入；可选将完整预览 JSON 落盘检查 |
| `--org-id <ID>` | 单次覆盖机构请求头，不修改共享 `.mcp.json` |
| `--template-job-name <名>` | 指定克隆已有正常作业当模板（强烈建议传，比全量扫描快） |
| `--debug` | 保存后自动调 MCP 触发真实 Flink 调试，并从日志提取读写行数 |
| `--schedule` | 挂上 `BATCH` 周期调度（默认 `OFFLINE` 下线态）；可配合 `--schedule-cron`、`--schedule-remark` |
| `--retry-gateway-401 <N>` | 显式重试开关（默认 `0` 关闭）；仅在测试环境半边网关节点异常返 401 时临时开启 |
| `--verbose` | 在 stderr 打印每一步执行进度 |

## 当前验证状态（请如实区分）

- **已真机端到端验证（2026-12-09，`http://172.17.1.96:8888/dataintegration/mcp`，机构 `1`）**：
  - `--inspect-tools` 实测返回全部 **144 个注册工具**，本技能依赖的 **27 个目标工具全部存在（0 缺失）**，已按真机 `inputSchema` 校准。
  - **单表 `table` 模式全闭环**（`test_mcp_verify_delete_me`，`jobId=541685274935296`、`taskId=541685275766784`，`WINEX.WINDBA.APPOINTMENT -> HDW_greenplum_GA.ods_win60.appointment`，条件 `1 = 0`）：
    - `job_save` + `task_saveDf` + `task_getTaskDetail` 回查校验通过（41 源列、52 目标列、41 精确映射）；
    - `task_testDf` 提交到 Flink 集群（`172.17.1.98:18081`）执行完毕，`read_job_log` 完整日志显示 `metrics select-count: 0   insert-count: 0`、`Send task execute status: SUCCESS`；
    - `job_delete` 删除后 `job_page` 回查为 0。
  - **SQL `script` 模式 + 离线调度全链路**（`test_mcp_sql_schedule_delete_me`，`jobId=541688176160768`，CTE + 中文字符串 `'未分配资源'` + `WHERE 1 = 0`）：
    - 复用已有空壳、克隆 `5X-护理(5.0)` 的 `SqlInput -> TableOutput` 模板、`task_saveDf` 保存并回查确认中文 SQL 原样保真；
    - 首次缺非空列时自动触发 `FAILURE` 并由 `read_job_log` 精确定位 `Column 'hospital_soid' ... does not allow NULLs`；补齐 5 个非空列后成功通过 Flink SQL 校验并拿到执行 token（随后因集群等待槽位通过 `task_stopDebug` 安全取消）；
    - `job_createSchedule`（`BATCH` / `OFFLINE`）挂载成功，`job_page` 回查 `scheduleState=1`，子任务 `scheduleTasks` 非空，`schedule_page` + `schedule_getJob` + `schedule_saveJob`（修改离线备注）全部实测通过；
    - 按先 `schedule_deleteJob`（`541691222413312`）→ 再 `job_delete`（`541688176160768`）彻底清理，`schedule_page` 与 `job_page` 回查均为 0。
- **已离线单元测试验证**：`python3 -m unittest discover -s tests` 13 项全通（含网关 401 拦截与显式重试、Flink 日志读写行数解析、本地 Mock MCP 脚本/表模式建作业、调试、调度保存、SQL CTE/子查询拆块、脏状态止损）。
- **待进一步验证**：跨非默认机构切换写入（例如非机构 `1`）；另外 `172.17.1.96:8888` 当前存在双节点轮询半边返 401 现象，临时可加 `--retry-gateway-401 3`（默认关闭）。
