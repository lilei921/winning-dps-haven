# 查询工作组：getWorkerGroups

## 接口与实测结果

- 用途：查询 Worker Group 列表，可供任务测试或调度配置选择工作组。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/env/getWorkerGroups`
- 实测时间：2026-12-11 14:37:18（UTC+8）。无请求体和空 JSON 对象两次调用均返回 HTTP 200、`success=true`，各返回 5 条工作组，响应内容一致。
- 原始页面采集目录当前不在工作区，无法复核页面实际请求体。本次通过本地 [EnvController.java](D:/UserProgram/winning-platform-monorepo/winning-dps-df-dataintegration/winning-dps-df-dataintegration-hybrid/src/main/java/com/winning/dps/df/dataintegration/controller/EnvController.java:108) 确认接口路径，再独立实测。
- [无请求体响应](response-no-body.json) | [空对象请求](request-empty-object.json) | [空对象响应](response-empty-object.json)。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | 本次两种请求均携带；无请求体时是否必须未测试 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

先在当前终端设置 `DF_AUTHORIZATION`，并按现场替换地址和组织：

```powershell
# 不发送请求体，查询工作组。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/env/getWorkerGroups' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION"
```

## 请求参数

本次验证了两种请求体：不发送正文，以及发送空 JSON 对象 `{}`。两种方式均成功，返回内容一致。本次未传 query 参数，也未测试传入名称或 ID 等字段后的筛选行为；不能据此认定接口不支持筛选或所有参数均可省略。

## 返回结果

### 顶层字段

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | `true`，查询接口业务成功 |
| `errorDetail` | null | `null`，失败响应未测试 |
| `data` | array | 工作组对象数组，本次 5 项 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`，具体含义未验证 |

### 工作组字段 `data[]`

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id` | number / null | 工作组 ID；4 项为 number，`default` 项为 `null` |
| `name` | string | 工作组名称，本次为 `lbs`、`lilei`、`HDW`、`tangtao`、`default` |
| `addrList` | string | 工作组地址列表的字符串；本次每项为一个 `host:port`，多地址格式未验证 |
| `createTime`、`updateTime` | string | 返回的创建及更新时间；`default` 项本次两者均为 `2026-12-11 14:37:19`，其时间的持久化含义未验证 |
| `description` | string / null | 描述；本次有 `null`、空字符串和 `测试` |
| `systemDefault` | boolean | `default` 为 `true`，其余为 `false` |
| `otherParamsJson` | null | 本次均为 `null`，非空结构未验证 |

本次 `default` 的 `addrList` 为 `172.17.1.96:6813`；完整记录见[无请求体响应](response-no-body.json)。工作组列表和地址不单独证明节点当前可用，未进行节点健康检查或任务调度验证。

## 样本边界

本次只在一个组织和环境中测试了无正文、空对象两种成功请求；未测试非空条件、不同组织、空列表、错误认证或其他默认工作组场景。HTTP 200 仍需结合 `success` 和 `errorDetail` 判断。
