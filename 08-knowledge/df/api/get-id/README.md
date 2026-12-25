# 申请唯一 ID：getId

## 接口与实测结果

- 用途：向 DF 服务端申请全局雪花唯一 ID，供新建对象需要预先分配 ID 时使用。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/getId`
- 实测时间：2026-12-15 16:23（UTC+8），使用官方 Restish v2.3.0（`df-api-service`）实测。HTTP 200，`success=true`。
- 完整报文：[响应](response.json)。

## 请求与返回

- 无需 Query 参数，无请求体。
- 返回 `data` 为 15 位数字字符串（本次 `"543823538110464"`），保持字符串类型不转数字。
- 注：通过 [saveJob](../save-job/README.md) 从零新建作业或带 `operateType="ADD"` 新建任务时，省略 `id` 或传 `id: null` 服务端亦可自动生成 ID。
