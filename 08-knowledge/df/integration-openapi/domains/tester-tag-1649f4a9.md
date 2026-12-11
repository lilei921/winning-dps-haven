# TESTER_TAG

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-43da3bb88246"></a>
## GET /tasks/testers/test-task

- operationId：`testTask_1`
- 摘要：test-task
- 描述：TEST_TASK
- 标签：["TESTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| taskCode | query | True | TASK_CODE | `{"name":"taskCode","in":"query","description":"TASK_CODE","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultString](../models/R.md#schema-ResultString)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultString"
        }
      }
    }
  }
}
```


<a id="op-8c1b9ebdbf46"></a>
## GET /tasks/testers/clean-test-data

- operationId：`cleanTestData`
- 摘要：clean-test-data
- 描述：Clean Test Data
- 标签：["TESTER_TAG"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| processDefinitionId | query | True | process definition id | `{"name":"processDefinitionId","in":"query","description":"process definition id","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultLong](../models/R.md#schema-ResultLong)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultLong"
        }
      }
    }
  }
}
```
