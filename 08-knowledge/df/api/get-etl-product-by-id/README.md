# 按 ID 查询产品详情：getEtlProductById

## 接口与实测结果

- 用途：根据产品 ID 查询单条 `EtlProduct` 详情。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/getEtlProductById?id=2`
- 实测时间：2026-12-15 16:24（UTC+8），使用官方 Restish v2.3.0（`df-api-service`）实测。HTTP 200，`success=true`，返回 `id="2"`（`HDW`）的单条产品对象。
- 完整报文：[响应](response.json)。

## 请求与返回

- Query 参数：`id`（必需，本次传 `2`）；无请求体。
- 返回 `data` 为单个产品对象，字段同 [getEtlProducts](../get-etl-products/README.md)。

## 样本边界

仅验证存在的产品 ID `2`；未测试不存在 ID 的失败形态。
