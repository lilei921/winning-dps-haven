# 查询参数类型枚举：getParameterScope

## 接口与实测结果

- 用途：虽然接口路径名为 `getParameterScope`，**实测返回的是 ETL 参数数据类型枚举列表**，而非参数作用域（`TASK`/`JOB`/`GLOBAL`）。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/getParameterScope`
- 实测时间：2026-12-15 16:23（UTC+8），使用官方 Restish v2.3.0（`df-api-service`）实测。HTTP 200，`success=true`。
- 完整报文：[响应](response.json)。

## 请求与返回

- 无需 Query 参数，无请求体。
- 返回 `data` 为 11 项字符串数组：`["VARCHAR","INTEGER","LONG","FLOAT","DOUBLE","DATE","TIME","TIMESTAMP","BOOLEAN","LIST","FILE"]`。
