# 查询基础数据系统名称：queryBaseDataSystemNames

## 接口与实测结果

- 方法：`POST`；地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/queryBaseDataSystemNames`。
- 实测日期：2026-12-11（UTC+8）；请求组织 `490029692674048`。
- 本次 HTTP 200，业务 `success=false`，`data` 为null。本次返回业务失败；错误提示下游地址缺少 URL scheme，具体配置根因未核实。
- [原始响应](response.json)。

## 请求头与调用

| 请求头 | 本次值 |
|---|---|
| `Content-Type` | `application/json` |
| `accept-system-org` | `490029692674048` |
| `authorization` | `<authorization>`；凭证未保存 |

在当前终端设置 `DF_AUTHORIZATION`，在本目录运行：

```powershell
# 使用本次组织和参数调用接口。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/queryBaseDataSystemNames?orgId=490029692674048' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION"
```

## 请求参数

| 参数 | 本次值 | 位置 |
|---|---|---|
| `orgId` | `490029692674048` | query |

本次不发送请求体。

## 返回结果

| 字段 | 本次类型及结果 |
|---|---|
| `success` | boolean，`false` |
| `errorDetail` | 对象，code=10001；详见原始响应 |
| `data` | null |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | 本次均为 `null` |
| `blockInWarn` | boolean，`false`；语义未验证 |

完整数据以[原始响应](response.json)为准；HTTP 200 不等于业务成功。

## 样本边界

仅在一个组织、一个环境及上述输入下调用一次。未验证错误认证、跨组织、参数缺失或其他输入；不能据本次结果推断其他数据的表现。
