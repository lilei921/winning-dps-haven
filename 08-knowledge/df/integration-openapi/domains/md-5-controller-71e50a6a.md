# md-5-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-2e868e528bca"></a>
## GET /md5

- operationId：`queryAllPerRecInputSettings_1`
- 摘要：未声明
- 描述：未声明
- 标签：["md-5-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| lv | query | False | 未声明 | `{"name":"lv","in":"query","required":false,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "type": "string"
        }
      }
    }
  }
}
```
