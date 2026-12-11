# INIT_WIZARD

> 自动整理自 OpenAPI 快照；未实测。缺失信息见 [使用约定](../conventions.md)。

<a id="op-3054e61dbab8"></a>
## POST /api/v1/init-wizard/self-check/start

- operationId：`startSelfCheck`
- 摘要：Step4 启动作业自检
- 描述：只对确认快照中的 PENDING_DEPLOY 作业及其冻结 task 范围入队；未传请求体时默认全选
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

```json
{
  "content": {
    "application/json": {
      "schema": {
        "type": "array",
        "items": {
          "type": "integer",
          "format": "int64"
        }
      }
    }
  }
}
```


### 响应

引用模型：[ResultVoid](../models/R.md#schema-ResultVoid)

```json
{
  "409": {
    "description": "SNAPSHOT_NOT_CONFIRMED / REVISION_STATE_CONFLICT",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultVoid"
        }
      }
    }
  }
}
```


<a id="op-fe8c13e4ff63"></a>
## POST /api/v1/init-wizard/self-check/queryLog

- operationId：`querySelfCheckLog`
- 摘要：未声明
- 描述：未声明
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| taskId | query | True | 未声明 | `{"name":"taskId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| taskInstanceId | query | False | 未声明 | `{"name":"taskInstanceId","in":"query","required":false,"schema":{"type":"integer","format":"int64"}}` |
| skipLineNum | query | False | 未声明 | `{"name":"skipLineNum","in":"query","required":false,"schema":{"type":"integer","format":"int32","default":0}}` |
| limit | query | False | 未声明 | `{"name":"limit","in":"query","required":false,"schema":{"type":"integer","format":"int32","default":1000}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultSelfCheckTaskLogDto](../models/R.md#schema-ResultSelfCheckTaskLogDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultSelfCheckTaskLogDto"
        }
      }
    }
  }
}
```


<a id="op-f6ad1c0d4189"></a>
## POST /api/v1/init-wizard/self-check/cancel

- operationId：`cancelSelfCheck`
- 摘要：Step4 取消作业自检
- 描述：排队中任务不再提交；正在运行的自建任务不强制终止
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultVoid](../models/R.md#schema-ResultVoid)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultVoid"
        }
      }
    }
  }
}
```


<a id="op-dabe38ce5132"></a>
## POST /api/v1/init-wizard/initRuleInfosList

- operationId：`queryRuleInfos`
- 摘要：Step6 查询规则初始化信息
- 描述：按当前修订已勾选的数据应用和冻结的待部署任务查询三类规则；任一范围为空时返回空列表
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

引用模型：[InitRuleInfoQueryDto](../models/I.md#schema-InitRuleInfoQueryDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/InitRuleInfoQueryDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultListInitRuleInfoItemDto](../models/R.md#schema-ResultListInitRuleInfoItemDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultListInitRuleInfoItemDto"
        }
      }
    }
  }
}
```


<a id="op-24619e5942b2"></a>
## POST /api/v1/init-wizard/importExcel

- operationId：`importExcel`
- 摘要：未声明
- 描述：未声明
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| files | query | True | 未声明 | `{"name":"files","in":"query","required":true,"schema":{"type":"array","items":{"type":"string","format":"binary"}}}` |
| targetPlatform | query | True | 未声明 | `{"name":"targetPlatform","in":"query","required":true,"schema":{"type":"string"}}` |
| dkVersion | query | False | 未声明 | `{"name":"dkVersion","in":"query","required":false,"schema":{"type":"string","default":"V2612"}}` |
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultDkImportResult](../models/R.md#schema-ResultDkImportResult)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultDkImportResult"
        }
      }
    }
  }
}
```


<a id="op-bb80bd716b9e"></a>
## POST /api/v1/init-wizard/env-system/template/download

- operationId：`downloadEnvSystemTemplate`
- 摘要：未声明
- 描述：未声明
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

引用模型：[EnvMenuTableDto](../models/E.md#schema-EnvMenuTableDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EnvMenuTableDto"
      }
    }
  },
  "required": true
}
```


### 响应

```json
{
  "200": {
    "description": "OK"
  }
}
```


<a id="op-9aa76d69ffd5"></a>
## POST /api/v1/init-wizard/env-system/parse

- operationId：`parseEnvSystem`
- 摘要：未声明
- 描述：未声明
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |
| systemIds | query | False | 未声明 | `{"name":"systemIds","in":"query","required":false,"schema":{"type":"array","items":{"type":"string"}}}` |
| lockedSystemIds | query | False | 未声明 | `{"name":"lockedSystemIds","in":"query","required":false,"schema":{"type":"array","items":{"type":"string"}}}` |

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

引用模型：[ResultEnvSystemParseResultDto](../models/R.md#schema-ResultEnvSystemParseResultDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultEnvSystemParseResultDto"
        }
      }
    }
  }
}
```


<a id="op-c63fbe912f58"></a>
## POST /api/v1/init-wizard/env-condition/systems

- operationId：`resolveSystemsByMenusAndSys`
- 摘要：未声明
- 描述：未声明
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |
| detail | query | False | 未声明 | `{"name":"detail","in":"query","required":false,"schema":{"type":"boolean","default":false}}` |

### 请求体

引用模型：[EnvMenuTableDto](../models/E.md#schema-EnvMenuTableDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/EnvMenuTableDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultObject](../models/R.md#schema-ResultObject)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultObject"
        }
      }
    }
  }
}
```


<a id="op-1676fcdc0ea6"></a>
## POST /api/v1/init-wizard/env-condition/save

- operationId：`saveEnvCondition`
- 摘要：Step1 保存环境登记
- 描述：请求体携带 revisionId 与 lockVersion；筛选输入变化时递增 previewVersion
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[InitWizardEnvDto](../models/I.md#schema-InitWizardEnvDto)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/InitWizardEnvDto"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultInitWizardEnvSaveResultDto](../models/R.md#schema-ResultInitWizardEnvSaveResultDto)

```json
{
  "409": {
    "description": "LOCK_VERSION_CONFLICT / FIRM_REQUIRED_FOR_BUILT / REVISION_STATE_CONFLICT / RELEASE_SCOPE_CHANGED",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInitWizardEnvSaveResultDto"
        }
      }
    }
  }
}
```


<a id="op-2c564918d879"></a>
## POST /api/v1/init-wizard/base-data/save

- operationId：`saveBaseData`
- 摘要：Step3 保存基础数据
- 描述：请求体携带 revisionId 与 lockVersion；空数据源、集群和变量列表不触发对应写入
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[BaseDataSaveRequest](../models/B.md#schema-BaseDataSaveRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/BaseDataSaveRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultInteger](../models/R.md#schema-ResultInteger)

```json
{
  "409": {
    "description": "LOCK_VERSION_CONFLICT / REVISION_STATE_CONFLICT",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInteger"
        }
      }
    }
  }
}
```


<a id="op-ac5fa50be78e"></a>
## POST /api/v1/init-wizard/base-data/parameter/save

- operationId：`saveBaseDataParameter`
- 摘要：Step3 逐条保存变量
- 描述：保存当前预览中的变量，已存在时按院端 ID 更新并保留业务键
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[BaseDataParameterSaveRequest](../models/B.md#schema-BaseDataParameterSaveRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/BaseDataParameterSaveRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultInteger](../models/R.md#schema-ResultInteger)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInteger"
        }
      }
    }
  }
}
```


<a id="op-b2ba65175a82"></a>
## POST /api/v1/init-wizard/base-data/datasource/test-connection

- operationId：`testBaseDataDatasource`
- 摘要：Step3 测试数据源连接
- 描述：使用当前表单参数测试本次修订范围内的数据源，不保存配置
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[BaseDataDatasourceSaveRequest](../models/B.md#schema-BaseDataDatasourceSaveRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/BaseDataDatasourceSaveRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultBoolean](../models/R.md#schema-ResultBoolean)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultBoolean"
        }
      }
    }
  }
}
```


<a id="op-371479771804"></a>
## POST /api/v1/init-wizard/base-data/datasource/save

- operationId：`saveBaseDataDatasource`
- 摘要：Step3 逐条保存数据源
- 描述：保存当前修订范围内的数据源，已存在时按院端 ID 更新
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[BaseDataDatasourceSaveRequest](../models/B.md#schema-BaseDataDatasourceSaveRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/BaseDataDatasourceSaveRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultInteger](../models/R.md#schema-ResultInteger)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInteger"
        }
      }
    }
  }
}
```


<a id="op-83d19a95d5cc"></a>
## POST /api/v1/init-wizard/base-data/cluster/save

- operationId：`saveBaseDataCluster`
- 摘要：Step3 逐条保存集群
- 描述：保存当前修订范围内的集群，已存在时按院端 ID 更新
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

引用模型：[BaseDataClusterSaveRequest](../models/B.md#schema-BaseDataClusterSaveRequest)

```json
{
  "content": {
    "application/json": {
      "schema": {
        "$ref": "#/components/schemas/BaseDataClusterSaveRequest"
      }
    }
  },
  "required": true
}
```


### 响应

引用模型：[ResultInteger](../models/R.md#schema-ResultInteger)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInteger"
        }
      }
    }
  }
}
```


<a id="op-d150e887a264"></a>
## GET /api/v1/init-wizard/self-check/progress

- operationId：`selfCheckProgress`
- 摘要：Step4 查询自检进度
- 描述：按 revisionId 返回持久化进度、失效标记与风险确认状态
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultSelfCheckProgressDto](../models/R.md#schema-ResultSelfCheckProgressDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultSelfCheckProgressDto"
        }
      }
    }
  }
}
```


<a id="op-41f74074e979"></a>
## GET /api/v1/init-wizard/schedule/preview

- operationId：`previewSchedule`
- 摘要：Step5 调度配置预览
- 描述：按 revisionId 只展示确认快照中的待部署作业，并合并已保存的 Cron 覆盖值
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultSchedulePreviewDto](../models/R.md#schema-ResultSchedulePreviewDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultSchedulePreviewDto"
        }
      }
    }
  }
}
```


<a id="op-6227332697f1"></a>
## GET /api/v1/init-wizard/quality-rules

- operationId：`qualityRules`
- 摘要：Step6 质控规则查询
- 描述：只查询当前修订确认快照中的 PENDING_DEPLOY 作业；无待部署作业时不调用外部接口
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultQualityRulesDto](../models/R.md#schema-ResultQualityRulesDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultQualityRulesDto"
        }
      }
    }
  }
}
```


<a id="op-c4db41c206dd"></a>
## GET /api/v1/init-wizard/env-condition/query

- operationId：`getEnvCondition`
- 摘要：Step1 查询环境登记
- 描述：按 revisionId 返回草稿输入与父基线锁定项的累计合并视图
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| Authorization | header | True | 未声明 | `{"name":"Authorization","in":"header","required":true,"schema":{"type":"string"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultInitWizardEnvDto](../models/R.md#schema-ResultInitWizardEnvDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultInitWizardEnvDto"
        }
      }
    }
  }
}
```


<a id="op-c54f2ebb2af1"></a>
## GET /api/v1/init-wizard/base-data/preview

- operationId：`previewBaseData`
- 摘要：Step3 基础数据预览
- 描述：只计算当前修订待部署作业所需的基础数据差异
- 标签：["INIT_WIZARD"]
- 弃用：未声明
- 安全声明：未声明

### 参数

| 名称 | 位置 | 必填 | 说明 | 完整定义 |
|---|---|---|---|---|
| orgId | query | True | 未声明 | `{"name":"orgId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |
| revisionId | query | True | 未声明 | `{"name":"revisionId","in":"query","required":true,"schema":{"type":"integer","format":"int64"}}` |

### 请求体

OpenAPI 未声明。

### 响应

引用模型：[ResultBaseDataPreviewDto](../models/R.md#schema-ResultBaseDataPreviewDto)

```json
{
  "200": {
    "description": "OK",
    "content": {
      "*/*": {
        "schema": {
          "$ref": "#/components/schemas/ResultBaseDataPreviewDto"
        }
      }
    }
  }
}
```
