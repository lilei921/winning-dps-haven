# 获取登录用户所属院区信息：getHospitalInfo

## 接口与实测结果

- 方法：`POST`；地址：`http://172.17.1.96:8888/portalService/portal/login/getHospitalInfo`；请求体为 JSON。
- 实测时间：2026-12-11 约 16:16（UTC+8）；用户 `winningAdmin`。
- 本次 HTTP 200，业务 `success=true`，`data` 为数组，23 项机构。
- 该接口是登录前的机构查询入口，不需要 `authorization`、`accept-system-org` 等请求头。
- [请求](request.json)、[响应](response.json)。

## 请求与调用关系

1. 登录前调用本接口，从 `data` 数组选择目标机构的 `dataId`，作为 [userLogin](../user-login/README.md) 请求体的 `orgId`。
2. 也可以跳过本接口直接登录：本次 `orgId` 为空或缺省时仍登录成功，详见 [userLogin 入参对照](../user-login/README.md#入参对照)。

```powershell
# 查询当前用户可见的机构列表。
curl.exe -X POST 'http://172.17.1.96:8888/portalService/portal/login/getHospitalInfo' `
  -H 'Content-Type: application/json' `
  --data-binary '@request.json'
```

### 入参对照

| 请求体 | 本次结果 | 报文 |
|---|---|---|
| `{"userId":"winningAdmin"}` | `success=true`，23 项 | [请求](request.json)、[响应](response.json) |
| `{}` | `success=true`，23 项，`data` 与上一条完全相同 | [响应](response-empty-user.json) |
| `{"userId":"no_such_user_zzz"}` | `success=true`，`data=[]` | [响应](response-unknown-user.json) |
| 无请求体 | `success=false`，`WS0990003`，缺少请求体 | [响应](response-no-body.json) |
| `GET` 方法 | HTTP 200，`success=false`，`500`，`Request method 'GET' not supported` | [响应](response-get-method.json) |

`userId` 传空对象、真实用户或不存在的用户，前两者都返回全部 23 项，未知用户返回空数组而非报错。`userId` 是否参与服务端过滤尚未确认，不能据此推断不同用户的可见机构范围。

## 返回结果

| 字段 | 本次类型及结果 |
|---|---|
| `success` | boolean，`true` |
| `errorDetail` | null |
| `data` | 数组，23 项 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | 本次均为 `null` |
| `blockInWarn` | boolean，`false`；语义未验证 |

### `data[]` 字段（本次样本）

| 字段 | JSON 类型 | 样本值 |
|---|---|---|
| `dataId` | str | `490030218186752` |
| `dataName` | str | `2604-5x+winex` |
| `dataCode` | str | `3` |
| `parentId` | str | `0` 或 `1` |
| `isManagementAuthority` | str | `1` |
| `IsAffiliationAuthority` | str | `1` |

23 项中 `parentId` 取值为 `0` 和 `1`，响应顺序与 `parentId` 无对应关系；字段含义和机构树层级未验证。完整数据以[原始响应](response.json)为准；HTTP 200 不等于业务成功。

## 样本边界

仅测试一个环境、一个用户及上述输入各一次。未验证权限、跨机构、其他用户、机构树层级和字段语义；不能据本次结果推断其他环境的数据。
