# 查询产品列表：getEtlProducts

## 接口与实测结果

- 用途：查询平台可用产品分类列表，用于新建作业时选择 `JobDetail.productId`。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/getEtlProducts`
- 实测时间：2026-12-15 16:23（UTC+8），使用官方 Restish v2.3.0（`df-api-service`）在机构 `490029647110144` 实测。HTTP 200，`success=true`，返回 8 条产品记录。
- 完整报文：[请求](request.json) | [响应](response.json)。

## 请求参数

无需 Query 参数，请求体传空 JSON 对象 `{}`（对应 OpenAPI `EtlProduct` 模型）；本次未测试按字段条件筛选。

## 返回字段 `data[]`

| 字段 | 类型（本次） | 说明 |
|---|---|---|
| `id` | string | 产品 ID，绑定至 `JobDetail.productId`（如 `"2"` 为 HDW、`"3"` 为 ODR、`"1"` 为患者 360） |
| `productCode` | string | 产品编码（如 `HDW`、`ODR`、`360`、`toLake`、`lakeToDW`） |
| `productName` | string | 产品名称 |
| `isPublished` | number | 是否公版（`0` / `1`） |
| `isEnable` | number | 是否启用（`1`） |
| `createTime`、`updateTime` | string | 创建与更新时间 |
| `remark` | string / null | 备注 |

## 样本边界

本次仅验证空对象 `{}` 全量查询；各环境产品 ID 须以实际接口返回为准。
