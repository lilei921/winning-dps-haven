# excel-controller

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-f60e09874e1b"></a>
## POST /api/excel/import/user

- operationId：`importExcel_1`
- 摘要：未声明
- 描述：未声明
- 标签：["excel-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

```json
{
  "content": {
    "application/json": {
      "schema": {
        "required": [
          "file"
        ],
        "type": "object",
        "properties": {
          "file": {
            "type": "string",
            "format": "binary"
          }
        }
      }
    }
  }
}
```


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


<a id="op-4d0dec98ef47"></a>
## GET /api/excel/export/user

- operationId：`exportExcel`
- 摘要：未声明
- 描述：未声明
- 标签：["excel-controller"]
- 弃用：未声明
- 安全声明：未声明

### 参数

OpenAPI 未声明参数。

### 请求体

OpenAPI 未声明。

### 响应

```json
{
  "200": {
    "description": "OK"
  }
}
```
