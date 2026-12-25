# 读取任务运行日志：readLog

## 接口与实测结果

- 用途：按任务实例和行偏移读取运行日志文本。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/log/readLog`
- 请求参数位于 URL query string，本次请求无正文。
- 实测时间：2026-12-11 14:07:38～14:07:39（UTC+8）。对实例 `542372297412608` 调用 4 次，HTTP 均为 200，`success=true`。
- 实例 ID 来自 [getTaskLogs](../get-task-logs/README.md) 响应的 `data[].id`。它是任务**实例** ID，不是任务定义 `etlTaskId`。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Accept` | `application/json` | 期望 JSON 响应 |
| `Content-Type` | `application/json` | 本次携带；无请求正文，是否必须未测试 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

以下示例读取前 10 行；先在当前终端设置 `DF_AUTHORIZATION`，按现场替换地址、组织和实例 ID：

```powershell
# 以任务实例 ID 和行偏移读取日志；请求没有正文。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/log/readLog?taskInstanceId=542372297412608&skipLineNum=0&limit=10' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION"
```

## 请求参数

| 参数 | 位置 | 本次值 | 说明 |
|---|---|---|---|
| `taskInstanceId` | query | `542372297412608` | 运行实例 ID，来自 `getTaskLogs` 的 `data[].id` |
| `skipLineNum` | query | `0`、`10`、`1159`、`1160` | 从日志开头跳过的行数，本次按 0 起始偏移测试 |
| `limit` | query | `10` | 本次最多读取的日志行数 |

以上是本次成功使用的参数，是否必填、默认值、非法值和上限未测试。

## 返回结果

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | `true`，读取接口业务成功 |
| `errorDetail` | null | 本次为 `null`；失败结构未测试 |
| `data` | object | 本次均为对象；参考采集记录曾出现 `null` |
| `data.lineNum` | number | 本次返回的日志行数；不是累计偏移，也不是全量总行数 |
| `data.message` | string | 返回的日志文本；到末尾时本次为空字符串 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`，具体含义未验证 |

简化响应示例（日志正文省略）：

```json
{
  "success": true,
  "errorDetail": null,
  "data": {
    "lineNum": 10,
    "message": "[LOG-PATH]: ...\n[HOST]: ...\n[INFO] ..."
  },
  "appid": null,
  "traceid": null,
  "hostip": null,
  "hostport": null,
  "warnCode": null,
  "warnMsg": null,
  "blockInWarn": false
}
```

## 分页实测

| `skipLineNum` | `limit` | `data.lineNum` | 观察与完整响应 |
|---|---|---|---|
| `0` | `10` | `10` | [首页](response-skip-0.json)，`message` 额外带 `[LOG-PATH]` 和 `[HOST]` 提示行 |
| `10` | `10` | `10` | [第二页](response-skip-10.json) |
| `1159` | `10` | `1` | [末行](response-skip-1159.json)，内容为 `FINALIZE_SESSION` |
| `1160` | `10` | `0` | [末尾之后](response-skip-1160.json)，`message` 为空字符串 |

本次按 `下次 skipLineNum = 本次 skipLineNum + 本次 lineNum` 可继续读取。首页文本中的路径和主机提示不计入本次 `lineNum`，因此不能直接按 `message` 的换行数推进偏移。日志仍在写入时，当前读到空内容不一定是任务终态，应结合 `getTaskLogs` 的实例状态判断。

本次实例日志已结束，在 1160 偏移处读取为空。该数字只描述本次样本，不是接口固定上限。对同一实例此前采集的较大日志分段及失败信息见 [testTask 实测文档](../test-task/README.md#运行状态与日志)。

## 样本边界

本次只测试一个已失败的任务实例及四组分页参数；未测试运行中日志、无效实例、跨组织、异常参数或错误认证。历史采集曾观察到 `data=null`，因此调用方还应处理该情况。HTTP 200 需结合 `success` 和 `errorDetail` 判断。

## 2026-12-17～2026-12-18 补充实测

- **排队态 `data=null` 验证（12-18）**：对空画布 DF 调试实例 `800000000000034`（`ai_demo_df_task_1_DEBUG`）在 `state="SUBMITTED_SUCCESS"`（`startTime`/`logPath` 均为 `null`）阶段调用 `read-log 800000000000034 0 200`，确认返回 `success=true, data=null`。
- **终态分页与根因定位（12-18）**：同一实例进入执行并转为 `FAILURE` 后，按 `skip=0→200→400→600→800→1000` 连续分页读完 875 行（各页 `lineNum` 依次为 `200, 200, 200, 200, 75, 0`），在第 664–665 行精准定位 `java.lang.IllegalArgumentException: connections cannot be empty`。
- **SQL 成功实例读日志（12-17）**：对常量查询 `SQL` 成功实例 `800000000000010`（`state="SUCCESS"`）读回 80 行日志，脱敏摘录见 [e2e-verify-session/09-sql-debug-readlog-redacted.json](../e2e-verify-session/09-sql-debug-readlog-redacted.json)。
