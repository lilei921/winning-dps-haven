# 用户登录：userLogin

## 接口与实测结果

- 方法：`POST`；地址：`http://172.17.1.96:8888/portalService/portal/login/userLogin`；请求体为 JSON。
- 实测时间：2026-12-11 约 16:16（UTC+8）；用户 `winningAdmin`，机构 `1`（卫宁集团）。
- 本次 HTTP 200，业务 `success=true`，`data.portal_accessToken` 返回 JWT；有效期约 24 小时。
- 密码不能明文提交：服务端按前端约定解密，明文密码和错误密文均返回 `密码错误`。
- [请求](request.json)、[响应](response.json)。

## 请求头与调用

| 请求头 | 本次值 |
|---|---|
| `Content-Type` | `application/json` |
| `X-LOCALE` | `zh_CN` |

本接口不需要 `authorization` 和 `accept-system-org`。密码需先按 DataFactory 前端逻辑加密：AES-256-CBC、PKCS7 填充、输出 Base64；本仓库实现见 `00-docs/references/8、HDW-ETL作业自动校验更新Skill/scripts/df_job_client.py` 的 `frontend_encrypt_password`（密钥和 IV 内置于该文件）。

```powershell
# 请求体中的 password 为前端加密后的 Base64；真实凭据不写入仓库。
curl.exe -X POST 'http://172.17.1.96:8888/portalService/portal/login/userLogin' `
  -H 'Content-Type: application/json' `
  -H 'X-LOCALE: zh_CN' `
  --data-binary '@request.json'
```

### 入参对照

| 请求体 | 本次结果 | 报文 |
|---|---|---|
| `{"orgId":"1","password":"<加密密码>","userId":"winningAdmin"}` | `success=true`，返回 token | [请求](request.json)、[响应](response.json) |
| 明文密码 | `success=false`，`500`，`密码错误` | [响应](response-plain-password.json) |
| 错误密文 | `success=false`，`500`，`密码错误` | [响应](response-wrong-password.json) |
| `orgId=null` | `success=true`，返回 token | [响应](response-org-null.json) |
| 缺 `orgId` | `success=true`，返回 token | [响应](response-org-missing.json) |
| 缺 `userId` | `success=false`，`500`，`系统异常` | [响应](response-user-missing.json) |
| `{}` | `success=false`，`500`，`密码错误` | [响应](response-empty-object.json) |
| 无请求体 | `success=false`，`500`，`系统异常` | [响应](response-no-body.json) |

本次 `orgId` 为空或缺省仍登录成功，说明认证只校验用户和密码；机构上下文需在业务请求头 `accept-system-org` 中另行指定。`orgId` 是否写入 token 载荷未确认。

## 返回结果

| 字段 | 本次类型及结果 |
|---|---|
| `success` | boolean，`true` |
| `errorDetail` | null |
| `data.portal_accessToken` | string，HS512 JWT |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | 本次均为 `null` |
| `blockInWarn` | boolean，`false`；语义未验证 |

Token 载荷（Base64URL 解码）：

| 字段 | 本次值 | 说明 |
|---|---|---|
| `sub` | `winningAdmin` | 用户名 |
| `created` | `1796976994942` | 毫秒时间戳，对应 2026-12-11 16:16:34 |
| `exp` | `1797063394` | 秒时间戳，对应 2026-12-12 16:16:34；有效期约 24 小时 |

`created` 为毫秒、`exp` 为秒，两者单位不同。

## 后续使用

将 token 用于业务接口：

```text
Authorization: datafactory@<portal_accessToken>
Accept-system-org: <orgId>
```

本次用返回的 token 多次调用 `POST /dataintegration/api/v1/task/queryOrg?orgId=1`，均 HTTP 200 且 `success=true`，返回 14 个组织，Token 可重复使用。机构 ID 以 [getHospitalInfo](../get-hospital-info/README.md) 的 `dataId` 为准。

## 样本边界

仅测试一个环境、一个用户及上述输入各一次。未验证 token 过期、并发登录、多机构、其他用户、密码错误锁定、刷新 token 等行为；响应中的 token 已脱敏，不能直接复用。
