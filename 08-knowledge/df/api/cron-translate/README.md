# Cron 表达式翻译：cronTranslate

`POST /dataintegration/api/v1/schedule/cronTranslate`，请求类型 `application/json`。2026-12-11 在组织 `490029692674048` 实测；网关地址为 `http://172.17.1.96:8888`。本次查询使用用户授权的组织 `490029692674048`。

请求头：`Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048`、`authorization: <authorization>`；凭据未保存。

## 入参和调用关系

请求包含 `second="0"`、`minute="0"`、`hour="1"`、`day="*"`、`month="*"`、`week="?"`、`year="*"`。

[完整请求](request.json) | [响应报文](response.json)。

## 实测返回

`data` 为字符串 `每年每月每日第1时第0分`；仅为翻译结果，未验证调度触发时间。

除上述业务失败外，本次 HTTP 200 且 `success=true`、`errorDetail=null`；HTTP 200 不等于业务成功。其他信封字段与实际值见响应报文。上述结论仅适用于本次数据与请求，未验证必填最小集合、跨组织、认证错误及其他枚举。
