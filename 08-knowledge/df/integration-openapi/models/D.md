# Schema 模型：D

> 字段与约束来自 OpenAPI；未声明不等于运行时没有约束。

<a id="schema-DagData"></a>
## DagData

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `processDefinition` | `{"$ref":"#/components/schemas/ProcessDefinition"}`<br>模型：[ProcessDefinition](../models/P.md#schema-ProcessDefinition) | 未列为必填 | 未声明 |
| `processTaskRelationList` | `{"type":"array","items":{"$ref":"#/components/schemas/ProcessTaskRelation"}}`<br>模型：[ProcessTaskRelation](../models/P.md#schema-ProcessTaskRelation) | 未列为必填 | 未声明 |
| `taskDefinitionList` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskDefinition"}}`<br>模型：[TaskDefinition](../models/T.md#schema-TaskDefinition) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "processDefinition": {
      "$ref": "#/components/schemas/ProcessDefinition"
    },
    "processTaskRelationList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ProcessTaskRelation"
      }
    },
    "taskDefinitionList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskDefinition"
      }
    }
  }
}
```


<a id="schema-DagDataDto"></a>
## DagDataDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `processDefinitionCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processDefinitionVersion` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `state` | `{"type":"string","enum":["WorkflowExecutionStatus{code=0, desc='submit success'}","WorkflowExecutionStatus{code=1, desc='running'}","WorkflowExecutionStatus{code=2, desc='ready pause'}","WorkflowExecutionStatus{code=3, desc='pause'}","WorkflowExecutionStatus{code=4, desc='ready stop'}","WorkflowExecutionStatus{code=5, desc='stop'}","WorkflowExecutionStatus{code=6, desc='failure'}","WorkflowExecutionStatus{code=7, desc='success'}","WorkflowExecutionStatus{code=12, desc='delay execution'}","WorkflowExecutionStatus{code=14, desc='serial wait'}","WorkflowExecutionStatus{code=15, desc='ready block'}","WorkflowExecutionStatus{code=16, desc='block'}","WorkflowExecutionStatus{code=17, desc='wait to run'}"]}` | 未列为必填 | 未声明 |
| `stateHistory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `stateDescList` | `{"type":"array","items":{"$ref":"#/components/schemas/StateDesc"}}`<br>模型：[StateDesc](../models/S.md#schema-StateDesc) | 未列为必填 | 未声明 |
| `recovery` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `startTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `endTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `runTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `host` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processDefinition` | `{"$ref":"#/components/schemas/ProcessDefinition"}`<br>模型：[ProcessDefinition](../models/P.md#schema-ProcessDefinition) | 未列为必填 | 未声明 |
| `commandType` | `{"type":"string","enum":["START_PROCESS","START_CURRENT_TASK_PROCESS","RECOVER_TOLERANCE_FAULT_PROCESS","RECOVER_SUSPENDED_PROCESS","START_FAILURE_TASK_PROCESS","COMPLEMENT_DATA","SCHEDULER","REPEAT_RUNNING","PAUSE","STOP","RECOVER_WAITING_THREAD","RECOVER_SERIAL_WAIT","EXECUTE_TASK","DYNAMIC_GENERATION"]}` | 未列为必填 | 未声明 |
| `commandParam` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskDependType` | `{"type":"string","enum":["TASK_ONLY","TASK_PRE","TASK_POST"]}` | 未列为必填 | 未声明 |
| `maxTryTimes` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failureStrategy` | `{"type":"string","enum":["END","CONTINUE"]}` | 未列为必填 | 未声明 |
| `warningType` | `{"type":"string","enum":["NONE","SUCCESS","FAILURE","ALL","GLOBAL"]}` | 未列为必填 | 未声明 |
| `warningGroupId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `scheduleTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `commandStartTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `globalParams` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dagData` | `{"$ref":"#/components/schemas/DagData"}`<br>模型：[DagData](../models/D.md#schema-DagData) | 未列为必填 | 未声明 |
| `executorId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `executorName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `tenantCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `queue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isSubProcess` | `{"type":"string","enum":["NO","YES"]}` | 未列为必填 | 未声明 |
| `locations` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `historyCmd` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependenceScheduleTimes` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `duration` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `processInstancePriority` | `{"type":"string","enum":["HIGHEST","HIGH","MEDIUM","LOW","LOWEST"]}` | 未列为必填 | 未声明 |
| `workerGroup` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `environmentCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `timeout` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `varPool` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `nextProcessInstanceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dryRun` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `restartTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `testFlag` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `etlJobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shareOrgNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `processTaskRelationList` | `{"type":"array","items":{"$ref":"#/components/schemas/ProcessTaskRelation"}}`<br>模型：[ProcessTaskRelation](../models/P.md#schema-ProcessTaskRelation) | 未列为必填 | 未声明 |
| `taskDefinitionDtoList` | `{"type":"array","items":{"$ref":"#/components/schemas/TaskDefinitionDto"}}`<br>模型：[TaskDefinitionDto](../models/T.md#schema-TaskDefinitionDto) | 未列为必填 | 未声明 |
| `blocked` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `complementData` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `cmdTypeIfComplement` | `{"type":"string","enum":["START_PROCESS","START_CURRENT_TASK_PROCESS","RECOVER_TOLERANCE_FAULT_PROCESS","RECOVER_SUSPENDED_PROCESS","START_FAILURE_TASK_PROCESS","COMPLEMENT_DATA","SCHEDULER","REPEAT_RUNNING","PAUSE","STOP","RECOVER_WAITING_THREAD","RECOVER_SERIAL_WAIT","EXECUTE_TASK","DYNAMIC_GENERATION"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "processDefinitionCode": {
      "type": "string"
    },
    "processDefinitionVersion": {
      "type": "integer",
      "format": "int32"
    },
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "state": {
      "type": "string",
      "enum": [
        "WorkflowExecutionStatus{code=0, desc='submit success'}",
        "WorkflowExecutionStatus{code=1, desc='running'}",
        "WorkflowExecutionStatus{code=2, desc='ready pause'}",
        "WorkflowExecutionStatus{code=3, desc='pause'}",
        "WorkflowExecutionStatus{code=4, desc='ready stop'}",
        "WorkflowExecutionStatus{code=5, desc='stop'}",
        "WorkflowExecutionStatus{code=6, desc='failure'}",
        "WorkflowExecutionStatus{code=7, desc='success'}",
        "WorkflowExecutionStatus{code=12, desc='delay execution'}",
        "WorkflowExecutionStatus{code=14, desc='serial wait'}",
        "WorkflowExecutionStatus{code=15, desc='ready block'}",
        "WorkflowExecutionStatus{code=16, desc='block'}",
        "WorkflowExecutionStatus{code=17, desc='wait to run'}"
      ]
    },
    "stateHistory": {
      "type": "string"
    },
    "stateDescList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/StateDesc"
      }
    },
    "recovery": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "startTime": {
      "type": "string",
      "format": "date-time"
    },
    "endTime": {
      "type": "string",
      "format": "date-time"
    },
    "runTimes": {
      "type": "integer",
      "format": "int32"
    },
    "name": {
      "type": "string"
    },
    "host": {
      "type": "string"
    },
    "processDefinition": {
      "$ref": "#/components/schemas/ProcessDefinition"
    },
    "commandType": {
      "type": "string",
      "enum": [
        "START_PROCESS",
        "START_CURRENT_TASK_PROCESS",
        "RECOVER_TOLERANCE_FAULT_PROCESS",
        "RECOVER_SUSPENDED_PROCESS",
        "START_FAILURE_TASK_PROCESS",
        "COMPLEMENT_DATA",
        "SCHEDULER",
        "REPEAT_RUNNING",
        "PAUSE",
        "STOP",
        "RECOVER_WAITING_THREAD",
        "RECOVER_SERIAL_WAIT",
        "EXECUTE_TASK",
        "DYNAMIC_GENERATION"
      ]
    },
    "commandParam": {
      "type": "string"
    },
    "taskDependType": {
      "type": "string",
      "enum": [
        "TASK_ONLY",
        "TASK_PRE",
        "TASK_POST"
      ]
    },
    "maxTryTimes": {
      "type": "integer",
      "format": "int32"
    },
    "failureStrategy": {
      "type": "string",
      "enum": [
        "END",
        "CONTINUE"
      ]
    },
    "warningType": {
      "type": "string",
      "enum": [
        "NONE",
        "SUCCESS",
        "FAILURE",
        "ALL",
        "GLOBAL"
      ]
    },
    "warningGroupId": {
      "type": "integer",
      "format": "int64"
    },
    "scheduleTime": {
      "type": "string",
      "format": "date-time"
    },
    "commandStartTime": {
      "type": "string",
      "format": "date-time"
    },
    "globalParams": {
      "type": "string"
    },
    "dagData": {
      "$ref": "#/components/schemas/DagData"
    },
    "executorId": {
      "type": "integer",
      "format": "int64"
    },
    "executorName": {
      "type": "string"
    },
    "tenantCode": {
      "type": "string"
    },
    "queue": {
      "type": "string"
    },
    "isSubProcess": {
      "type": "string",
      "enum": [
        "NO",
        "YES"
      ]
    },
    "locations": {
      "type": "string"
    },
    "historyCmd": {
      "type": "string"
    },
    "dependenceScheduleTimes": {
      "type": "string"
    },
    "duration": {
      "type": "string"
    },
    "processInstancePriority": {
      "type": "string",
      "enum": [
        "HIGHEST",
        "HIGH",
        "MEDIUM",
        "LOW",
        "LOWEST"
      ]
    },
    "workerGroup": {
      "type": "string"
    },
    "environmentCode": {
      "type": "integer",
      "format": "int64"
    },
    "timeout": {
      "type": "integer",
      "format": "int32"
    },
    "varPool": {
      "type": "string"
    },
    "nextProcessInstanceId": {
      "type": "integer",
      "format": "int64"
    },
    "dryRun": {
      "type": "integer",
      "format": "int32"
    },
    "restartTime": {
      "type": "string",
      "format": "date-time"
    },
    "testFlag": {
      "type": "integer",
      "format": "int32"
    },
    "etlJobId": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "orgName": {
      "type": "string"
    },
    "shareOrgNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "processTaskRelationList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ProcessTaskRelation"
      }
    },
    "taskDefinitionDtoList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/TaskDefinitionDto"
      }
    },
    "blocked": {
      "type": "boolean"
    },
    "complementData": {
      "type": "boolean"
    },
    "cmdTypeIfComplement": {
      "type": "string",
      "enum": [
        "START_PROCESS",
        "START_CURRENT_TASK_PROCESS",
        "RECOVER_TOLERANCE_FAULT_PROCESS",
        "RECOVER_SUSPENDED_PROCESS",
        "START_FAILURE_TASK_PROCESS",
        "COMPLEMENT_DATA",
        "SCHEDULER",
        "REPEAT_RUNNING",
        "PAUSE",
        "STOP",
        "RECOVER_WAITING_THREAD",
        "RECOVER_SERIAL_WAIT",
        "EXECUTE_TASK",
        "DYNAMIC_GENERATION"
      ]
    }
  }
}
```


<a id="schema-DataSourceParameters"></a>
## DataSourceParameters

说明：未声明

完整 Schema：

```json
{
  "type": "object",
  "allOf": [
    {
      "$ref": "#/components/schemas/AbstractResourceParameters"
    },
    {
      "type": "object",
      "properties": {
        "type": {
          "type": "string",
          "enum": [
            "MY_SQL",
            "POSTGRESQL",
            "HIVE",
            "SPARK",
            "CLICKHOUSE",
            "ORACLE",
            "SQL_SERVER",
            "DB2",
            "PRESTO",
            "H2",
            "REDSHIFT",
            "ATHENA",
            "TRINO",
            "STARROCKS",
            "AZURESQL",
            "DAMENG",
            "OCEANBASE",
            "SSH",
            "KYUUBI",
            "DATABEND",
            "SNOWFLAKE",
            "VERTICA",
            "HANA",
            "DORIS",
            "ZEPPELIN",
            "SAGEMAKER",
            "GREENPLUM",
            "PAIMON",
            "KAFKA",
            "VASTBASE",
            "KINGBASE"
          ]
        },
        "connectionParams": {
          "type": "string"
        },
        "DATASOURCE": {
          "type": "string"
        }
      }
    }
  ]
}
```


<a id="schema-DatabaseMetrics"></a>
## DatabaseMetrics

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dbType` | `{"type":"string","enum":["MYSQL","MARIADB","ORACLE","ORACLE_12C","DB2","H2","HSQL","SQLITE","POSTGRE_SQL","SQL_SERVER2005","SQL_SERVER","DM","XU_GU","KINGBASE_ES","PHOENIX","GAUSS","CLICK_HOUSE","GBASE","GBASE_8S","GBASEDBT","GBASE_INFORMIX","OSCAR","SYBASE","OCEAN_BASE","FIREBIRD","HIGH_GO","CUBRID","GOLDILOCKS","CSIIDB","SAP_HANA","IMPALA","VERTICA","XCloud","REDSHIFT","OPENGAUSS","TDENGINE","INFORMIX","UXDB","OTHER"]}` | 未列为必填 | 未声明 |
| `state` | `{"type":"string","enum":["YES","NO"]}` | 未列为必填 | 未声明 |
| `maxConnections` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `maxUsedConnections` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `threadsConnections` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `threadsRunningConnections` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `date` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dbType": {
      "type": "string",
      "enum": [
        "MYSQL",
        "MARIADB",
        "ORACLE",
        "ORACLE_12C",
        "DB2",
        "H2",
        "HSQL",
        "SQLITE",
        "POSTGRE_SQL",
        "SQL_SERVER2005",
        "SQL_SERVER",
        "DM",
        "XU_GU",
        "KINGBASE_ES",
        "PHOENIX",
        "GAUSS",
        "CLICK_HOUSE",
        "GBASE",
        "GBASE_8S",
        "GBASEDBT",
        "GBASE_INFORMIX",
        "OSCAR",
        "SYBASE",
        "OCEAN_BASE",
        "FIREBIRD",
        "HIGH_GO",
        "CUBRID",
        "GOLDILOCKS",
        "CSIIDB",
        "SAP_HANA",
        "IMPALA",
        "VERTICA",
        "XCloud",
        "REDSHIFT",
        "OPENGAUSS",
        "TDENGINE",
        "INFORMIX",
        "UXDB",
        "OTHER"
      ]
    },
    "state": {
      "type": "string",
      "enum": [
        "YES",
        "NO"
      ]
    },
    "maxConnections": {
      "type": "integer",
      "format": "int64"
    },
    "maxUsedConnections": {
      "type": "integer",
      "format": "int64"
    },
    "threadsConnections": {
      "type": "integer",
      "format": "int64"
    },
    "threadsRunningConnections": {
      "type": "integer",
      "format": "int64"
    },
    "date": {
      "type": "string",
      "format": "date-time"
    }
  }
}
```


<a id="schema-DatatransferClusterManager"></a>
## DatatransferClusterManager

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `clusterId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restAddress` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restPort` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `label` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `hostAccounts` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostPassword` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sshPort` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `flinkInstallDirectory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `osName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restAccounts` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restPassword` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `installDirectory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `extraInfo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `clusterType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `clusterTypeName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDefault` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `hostResourceType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remoteProtocol` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `osVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `srvType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restRoute` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `gatewayPort` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "clusterId": {
      "type": "integer",
      "format": "int64"
    },
    "name": {
      "type": "string"
    },
    "description": {
      "type": "string"
    },
    "restAddress": {
      "type": "string"
    },
    "restPort": {
      "type": "integer",
      "format": "int32"
    },
    "createBy": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateBy": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "label": {
      "type": "integer",
      "format": "int64"
    },
    "hostAccounts": {
      "type": "string"
    },
    "hostPassword": {
      "type": "string"
    },
    "sshPort": {
      "type": "integer",
      "format": "int32"
    },
    "flinkInstallDirectory": {
      "type": "string"
    },
    "osName": {
      "type": "string"
    },
    "restAccounts": {
      "type": "string"
    },
    "restPassword": {
      "type": "string"
    },
    "installDirectory": {
      "type": "string"
    },
    "extraInfo": {
      "type": "string"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "orgName": {
      "type": "string"
    },
    "clusterType": {
      "type": "integer",
      "format": "int32"
    },
    "clusterTypeName": {
      "type": "string"
    },
    "isDefault": {
      "type": "integer",
      "format": "int32"
    },
    "hostResourceType": {
      "type": "string"
    },
    "remoteProtocol": {
      "type": "string"
    },
    "osVersion": {
      "type": "string"
    },
    "srvType": {
      "type": "string"
    },
    "restRoute": {
      "type": "string"
    },
    "gatewayPort": {
      "type": "integer",
      "format": "int32"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-DatatransferClusterManagerDto"></a>
## DatatransferClusterManagerDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `clusterId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restAddress` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restPort` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `label` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `hostAccounts` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `hostPassword` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sshPort` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `flinkInstallDirectory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `osName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restAccounts` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restPassword` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `installDirectory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `extraInfo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `clusterType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `clusterTypeName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDefault` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `hostResourceType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remoteProtocol` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `osVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `srvType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restRoute` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `gatewayPort` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "clusterId": {
      "type": "integer",
      "format": "int64"
    },
    "name": {
      "type": "string"
    },
    "description": {
      "type": "string"
    },
    "restAddress": {
      "type": "string"
    },
    "restPort": {
      "type": "integer",
      "format": "int32"
    },
    "createBy": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateBy": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "label": {
      "type": "integer",
      "format": "int64"
    },
    "hostAccounts": {
      "type": "string"
    },
    "hostPassword": {
      "type": "string"
    },
    "sshPort": {
      "type": "integer",
      "format": "int32"
    },
    "flinkInstallDirectory": {
      "type": "string"
    },
    "osName": {
      "type": "string"
    },
    "restAccounts": {
      "type": "string"
    },
    "restPassword": {
      "type": "string"
    },
    "installDirectory": {
      "type": "string"
    },
    "extraInfo": {
      "type": "string"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "orgName": {
      "type": "string"
    },
    "clusterType": {
      "type": "integer",
      "format": "int32"
    },
    "clusterTypeName": {
      "type": "string"
    },
    "isDefault": {
      "type": "integer",
      "format": "int32"
    },
    "hostResourceType": {
      "type": "string"
    },
    "remoteProtocol": {
      "type": "string"
    },
    "osVersion": {
      "type": "string"
    },
    "srvType": {
      "type": "string"
    },
    "restRoute": {
      "type": "string"
    },
    "gatewayPort": {
      "type": "integer",
      "format": "int32"
    },
    "existFlag": {
      "type": "boolean"
    },
    "upgradeOperate": {
      "type": "string",
      "enum": [
        "ADD",
        "UPDATE",
        "SKIP"
      ]
    },
    "id": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-DatatransferDatasourceDto"></a>
## DatatransferDatasourceDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `datasourceId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `port` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dbName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `alias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `username` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `password` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `serviceType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `clusterId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `readonly` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dbClass` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pdbName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `firmId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sysId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `propertyKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `schemaJson` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `executorType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `expectedImportDigest` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "datasourceId": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "type": {
      "type": "string"
    },
    "ip": {
      "type": "string"
    },
    "port": {
      "type": "integer",
      "format": "int32"
    },
    "dbName": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "alias": {
      "type": "string"
    },
    "username": {
      "type": "string"
    },
    "password": {
      "type": "string"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    },
    "createBy": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateBy": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "serviceType": {
      "type": "string"
    },
    "clusterId": {
      "type": "integer",
      "format": "int64"
    },
    "readonly": {
      "type": "integer",
      "format": "int32"
    },
    "dbClass": {
      "type": "string"
    },
    "pdbName": {
      "type": "string"
    },
    "firmId": {
      "type": "integer",
      "format": "int64"
    },
    "sysId": {
      "type": "integer",
      "format": "int64"
    },
    "propertyKey": {
      "type": "string"
    },
    "schemaJson": {
      "type": "string"
    },
    "executorType": {
      "type": "string"
    },
    "expectedImportDigest": {
      "type": "string"
    },
    "existFlag": {
      "type": "boolean"
    },
    "upgradeOperate": {
      "type": "string",
      "enum": [
        "ADD",
        "UPDATE",
        "SKIP"
      ]
    },
    "id": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-DatatransferJobRun"></a>
## DatatransferJobRun

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `module` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `lowerBound` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `upperBound` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `startTs` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `endTs` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `mainTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `mainColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `mainColumnType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `offsetTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `scnOffset` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `canceled` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `flinkJobState` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `logMode` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "module": {
      "type": "string"
    },
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "jobName": {
      "type": "string"
    },
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "taskName": {
      "type": "string"
    },
    "lowerBound": {
      "type": "integer",
      "format": "int64"
    },
    "upperBound": {
      "type": "integer",
      "format": "int64"
    },
    "startTs": {
      "type": "integer",
      "format": "int64"
    },
    "endTs": {
      "type": "integer",
      "format": "int64"
    },
    "mainTable": {
      "type": "string"
    },
    "mainColumn": {
      "type": "string"
    },
    "mainColumnType": {
      "type": "string"
    },
    "createBy": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateBy": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    },
    "offsetTime": {
      "type": "string"
    },
    "scnOffset": {
      "type": "string"
    },
    "canceled": {
      "type": "boolean"
    },
    "flinkJobState": {
      "type": "string"
    },
    "logMode": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-DatatransferJobRunDto"></a>
## DatatransferJobRunDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `module` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `taskName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `lowerBound` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `upperBound` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `startTs` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `endTs` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `mainTable` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `mainColumn` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `mainColumnType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `offsetTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `scnOffset` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `canceled` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `flinkJobState` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `logMode` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "module": {
      "type": "string"
    },
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "jobName": {
      "type": "string"
    },
    "taskId": {
      "type": "integer",
      "format": "int64"
    },
    "taskName": {
      "type": "string"
    },
    "lowerBound": {
      "type": "integer",
      "format": "int64"
    },
    "upperBound": {
      "type": "integer",
      "format": "int64"
    },
    "startTs": {
      "type": "integer",
      "format": "int64"
    },
    "endTs": {
      "type": "integer",
      "format": "int64"
    },
    "mainTable": {
      "type": "string"
    },
    "mainColumn": {
      "type": "string"
    },
    "mainColumnType": {
      "type": "string"
    },
    "createBy": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateBy": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    },
    "offsetTime": {
      "type": "string"
    },
    "scnOffset": {
      "type": "string"
    },
    "canceled": {
      "type": "boolean"
    },
    "flinkJobState": {
      "type": "string"
    },
    "logMode": {
      "type": "boolean"
    },
    "existFlag": {
      "type": "boolean"
    },
    "upgradeOperate": {
      "type": "string",
      "enum": [
        "ADD",
        "UPDATE",
        "SKIP"
      ]
    }
  }
}
```


<a id="schema-DependentItem"></a>
## DependentItem

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `projectCode` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `definitionCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `depTaskCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `cycle` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dateValue` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dependResult` | `{"type":"string","enum":["SUCCESS","WAITING","FAILED","NON_EXEC"]}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string","enum":["TaskExecutionStatus{code=0, desc='submit success'}","TaskExecutionStatus{code=1, desc='running'}","TaskExecutionStatus{code=3, desc='pause'}","TaskExecutionStatus{code=5, desc='stop'}","TaskExecutionStatus{code=6, desc='failure'}","TaskExecutionStatus{code=7, desc='success'}","TaskExecutionStatus{code=8, desc='need fault tolerance'}","TaskExecutionStatus{code=9, desc='kill'}","TaskExecutionStatus{code=12, desc='delay execution'}","TaskExecutionStatus{code=13, desc='forced success'}","TaskExecutionStatus{code=17, desc='dispatch'}","TaskExecutionStatus{code=16, desc='dispatch failure'}"]}` | 未列为必填 | 未声明 |
| `parameterPassing` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `key` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "projectCode": {
      "type": "integer",
      "format": "int64"
    },
    "definitionCode": {
      "type": "string"
    },
    "depTaskCode": {
      "type": "string"
    },
    "cycle": {
      "type": "string"
    },
    "dateValue": {
      "type": "string"
    },
    "dependResult": {
      "type": "string",
      "enum": [
        "SUCCESS",
        "WAITING",
        "FAILED",
        "NON_EXEC"
      ]
    },
    "status": {
      "type": "string",
      "enum": [
        "TaskExecutionStatus{code=0, desc='submit success'}",
        "TaskExecutionStatus{code=1, desc='running'}",
        "TaskExecutionStatus{code=3, desc='pause'}",
        "TaskExecutionStatus{code=5, desc='stop'}",
        "TaskExecutionStatus{code=6, desc='failure'}",
        "TaskExecutionStatus{code=7, desc='success'}",
        "TaskExecutionStatus{code=8, desc='need fault tolerance'}",
        "TaskExecutionStatus{code=9, desc='kill'}",
        "TaskExecutionStatus{code=12, desc='delay execution'}",
        "TaskExecutionStatus{code=13, desc='forced success'}",
        "TaskExecutionStatus{code=17, desc='dispatch'}",
        "TaskExecutionStatus{code=16, desc='dispatch failure'}"
      ]
    },
    "parameterPassing": {
      "type": "boolean"
    },
    "key": {
      "type": "string"
    }
  }
}
```


<a id="schema-DependentParameters"></a>
## DependentParameters

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `orgId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `etlTaskId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `localParams` | `{"type":"array","items":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `varPool` | `{"type":"array","items":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `dependTaskList` | `{"type":"array","items":{"$ref":"#/components/schemas/DependentTaskModel"}}`<br>模型：[DependentTaskModel](../models/D.md#schema-DependentTaskModel) | 未列为必填 | 未声明 |
| `relation` | `{"type":"string","enum":["AND","OR"]}` | 未列为必填 | 未声明 |
| `checkInterval` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failurePolicy` | `{"type":"string","enum":["DEPENDENT_FAILURE_FAILURE","DEPENDENT_FAILURE_WAITING"]}` | 未列为必填 | 未声明 |
| `failureWaitingTime` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `resourceFilesList` | `{"type":"array","items":{"$ref":"#/components/schemas/ResourceInfo"}}`<br>模型：[ResourceInfo](../models/R.md#schema-ResourceInfo) | 未列为必填 | 未声明 |
| `localParametersMap` | `{"type":"object","additionalProperties":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `inputLocalParametersMap` | `{"type":"object","additionalProperties":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `varPoolMap` | `{"type":"object","additionalProperties":{"$ref":"#/components/schemas/Property"}}`<br>模型：[Property](../models/P.md#schema-Property) | 未列为必填 | 未声明 |
| `resources` | `{"$ref":"#/components/schemas/ResourceParametersHelper"}`<br>模型：[ResourceParametersHelper](../models/R.md#schema-ResourceParametersHelper) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "orgId": {
      "type": "integer",
      "format": "int64"
    },
    "jobId": {
      "type": "string"
    },
    "etlTaskId": {
      "type": "string"
    },
    "localParams": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "varPool": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "dependTaskList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DependentTaskModel"
      }
    },
    "relation": {
      "type": "string",
      "enum": [
        "AND",
        "OR"
      ]
    },
    "checkInterval": {
      "type": "integer",
      "format": "int32"
    },
    "failurePolicy": {
      "type": "string",
      "enum": [
        "DEPENDENT_FAILURE_FAILURE",
        "DEPENDENT_FAILURE_WAITING"
      ]
    },
    "failureWaitingTime": {
      "type": "integer",
      "format": "int32"
    },
    "resourceFilesList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/ResourceInfo"
      }
    },
    "localParametersMap": {
      "type": "object",
      "additionalProperties": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "inputLocalParametersMap": {
      "type": "object",
      "additionalProperties": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "varPoolMap": {
      "type": "object",
      "additionalProperties": {
        "$ref": "#/components/schemas/Property"
      }
    },
    "resources": {
      "$ref": "#/components/schemas/ResourceParametersHelper"
    }
  }
}
```


<a id="schema-DependentTaskModel"></a>
## DependentTaskModel

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dependItemList` | `{"type":"array","items":{"$ref":"#/components/schemas/DependentItem"}}`<br>模型：[DependentItem](../models/D.md#schema-DependentItem) | 未列为必填 | 未声明 |
| `relation` | `{"type":"string","enum":["AND","OR"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dependItemList": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DependentItem"
      }
    },
    "relation": {
      "type": "string",
      "enum": [
        "AND",
        "OR"
      ]
    }
  }
}
```


<a id="schema-Diagnostic"></a>
## Diagnostic

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `severity` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `message` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `stepId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `mappingId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `action` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string"
    },
    "severity": {
      "type": "string"
    },
    "message": {
      "type": "string"
    },
    "stepId": {
      "type": "string"
    },
    "mappingId": {
      "type": "string"
    },
    "action": {
      "type": "string"
    }
  }
}
```


<a id="schema-DkAdapterOptionDto"></a>
## DkAdapterOptionDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `versionNo` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "code": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "versionNo": {
      "type": "string"
    }
  }
}
```


<a id="schema-DkAdapterOptionsDto"></a>
## DkAdapterOptionsDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `systems` | `{"type":"array","items":{"$ref":"#/components/schemas/DkAdapterOptionDto"}}`<br>模型：[DkAdapterOptionDto](../models/D.md#schema-DkAdapterOptionDto) | 未列为必填 | 未声明 |
| `firms` | `{"type":"array","items":{"$ref":"#/components/schemas/DkAdapterOptionDto"}}`<br>模型：[DkAdapterOptionDto](../models/D.md#schema-DkAdapterOptionDto) | 未列为必填 | 未声明 |
| `accessMethods` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "systems": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkAdapterOptionDto"
      }
    },
    "firms": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkAdapterOptionDto"
      }
    },
    "accessMethods": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  }
}
```


<a id="schema-DkClusterManager"></a>
## DkClusterManager

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `clusterId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `description` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restAddress` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restPort` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `label` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `hostAccounts` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sshPort` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `flinkInstallDirectory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `osName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restAccounts` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `installDirectory` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `extraInfo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `orgName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `clusterType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `clusterTypeName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDefault` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `hostResourceType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `remoteProtocol` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `osVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `srvType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `restRoute` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `gatewayPort` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `targetPlatform` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dkVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dkUpdateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `dkRemark` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "clusterId": {
      "type": "integer",
      "format": "int64"
    },
    "name": {
      "type": "string"
    },
    "description": {
      "type": "string"
    },
    "restAddress": {
      "type": "string"
    },
    "restPort": {
      "type": "integer",
      "format": "int32"
    },
    "createBy": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateBy": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "label": {
      "type": "integer",
      "format": "int64"
    },
    "hostAccounts": {
      "type": "string"
    },
    "sshPort": {
      "type": "integer",
      "format": "int32"
    },
    "flinkInstallDirectory": {
      "type": "string"
    },
    "osName": {
      "type": "string"
    },
    "restAccounts": {
      "type": "string"
    },
    "installDirectory": {
      "type": "string"
    },
    "extraInfo": {
      "type": "string"
    },
    "orgName": {
      "type": "string"
    },
    "clusterType": {
      "type": "integer",
      "format": "int32"
    },
    "clusterTypeName": {
      "type": "string"
    },
    "isDefault": {
      "type": "integer",
      "format": "int32"
    },
    "hostResourceType": {
      "type": "string"
    },
    "remoteProtocol": {
      "type": "string"
    },
    "osVersion": {
      "type": "string"
    },
    "srvType": {
      "type": "string"
    },
    "restRoute": {
      "type": "string"
    },
    "gatewayPort": {
      "type": "integer",
      "format": "int32"
    },
    "targetPlatform": {
      "type": "string"
    },
    "dkVersion": {
      "type": "string"
    },
    "dkUpdateTime": {
      "type": "string",
      "format": "date-time"
    },
    "dkRemark": {
      "type": "string"
    }
  }
}
```


<a id="schema-DkDatasource"></a>
## DkDatasource

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `targetPlatform` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `dkVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `type` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `ip` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `port` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dbName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `alias` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `username` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `password` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `seqNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateBy` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `serviceType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `clusterId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `readonly` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dbClass` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pdbName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `firmId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sysId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `propertyKey` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `schemaJson` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "targetPlatform": {
      "type": "string"
    },
    "dkVersion": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "type": {
      "type": "string"
    },
    "ip": {
      "type": "string"
    },
    "port": {
      "type": "integer",
      "format": "int32"
    },
    "dbName": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "alias": {
      "type": "string"
    },
    "username": {
      "type": "string"
    },
    "password": {
      "type": "string"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32"
    },
    "remark": {
      "type": "string"
    },
    "createBy": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateBy": {
      "type": "string"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "serviceType": {
      "type": "string"
    },
    "clusterId": {
      "type": "integer",
      "format": "int64"
    },
    "readonly": {
      "type": "integer",
      "format": "int32"
    },
    "dbClass": {
      "type": "string"
    },
    "pdbName": {
      "type": "string"
    },
    "firmId": {
      "type": "integer",
      "format": "int64"
    },
    "sysId": {
      "type": "integer",
      "format": "int64"
    },
    "propertyKey": {
      "type": "string"
    },
    "schemaJson": {
      "type": "string"
    }
  }
}
```


<a id="schema-DkFirmConfig"></a>
## DkFirmConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dkVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shortName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `groupName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dkVersion": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "code": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "shortName": {
      "type": "string"
    },
    "groupName": {
      "type": "string"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    }
  }
}
```


<a id="schema-DkFirmConfigDto"></a>
## DkFirmConfigDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dkVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shortName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `groupName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dkVersion": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "code": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "shortName": {
      "type": "string"
    },
    "groupName": {
      "type": "string"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "existFlag": {
      "type": "boolean"
    },
    "upgradeOperate": {
      "type": "string",
      "enum": [
        "ADD",
        "UPDATE",
        "SKIP"
      ]
    }
  }
}
```


<a id="schema-DkImportResult"></a>
## DkImportResult

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `batchNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `total` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `inserted` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `deleteInserted` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `failedJobIds` | `{"type":"array","items":{"type":"integer","format":"int64"}}` | 未列为必填 | 未声明 |
| `failedJobs` | `{"type":"array","items":{"$ref":"#/components/schemas/FailedJob"}}`<br>模型：[FailedJob](../models/F.md#schema-FailedJob) | 未列为必填 | 未声明 |
| `warnings` | `{"type":"array","items":{"$ref":"#/components/schemas/DkImportWarning"}}`<br>模型：[DkImportWarning](../models/D.md#schema-DkImportWarning) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "batchNo": {
      "type": "string"
    },
    "total": {
      "type": "integer",
      "format": "int32"
    },
    "inserted": {
      "type": "integer",
      "format": "int32"
    },
    "deleteInserted": {
      "type": "integer",
      "format": "int32"
    },
    "failedJobIds": {
      "type": "array",
      "items": {
        "type": "integer",
        "format": "int64"
      }
    },
    "failedJobs": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/FailedJob"
      }
    },
    "warnings": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkImportWarning"
      }
    }
  }
}
```


<a id="schema-DkImportWarning"></a>
## DkImportWarning

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `taskTypes` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |
| `ignoredTaskColumnCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "code": {
      "type": "string"
    },
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "jobName": {
      "type": "string"
    },
    "taskTypes": {
      "type": "array",
      "items": {
        "type": "string"
      }
    },
    "ignoredTaskColumnCount": {
      "type": "integer",
      "format": "int32"
    }
  }
}
```


<a id="schema-DkJobAdapterDetailDto"></a>
## DkJobAdapterDetailDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicHint` | `{"$ref":"#/components/schemas/TopicAdapterHintDto"}`<br>模型：[TopicAdapterHintDto](../models/T.md#schema-TopicAdapterHintDto) | 未列为必填 | 未声明 |
| `relations` | `{"type":"array","items":{"$ref":"#/components/schemas/DkJobAdapterRelationDto"}}`<br>模型：[DkJobAdapterRelationDto](../models/D.md#schema-DkJobAdapterRelationDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "jobName": {
      "type": "string"
    },
    "topicHint": {
      "$ref": "#/components/schemas/TopicAdapterHintDto"
    },
    "relations": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkJobAdapterRelationDto"
      }
    }
  }
}
```


<a id="schema-DkJobAdapterQueryRequest"></a>
## DkJobAdapterQueryRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `targetPlatform` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "targetPlatform": {
      "type": "string"
    },
    "jobId": {
      "type": "integer",
      "format": "int64"
    }
  }
}
```


<a id="schema-DkJobAdapterRelationDto"></a>
## DkJobAdapterRelationDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `systemId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `systemCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `systemName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `systemVersionNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `firmId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `firmCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `firmName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `legacyFirmId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `legacyFirmCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `legacyFirmName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `accessMethod` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `exactVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `versionFamily` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `valid` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `invalidReason` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicMismatch` | `{"type":"boolean"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "systemId": {
      "type": "integer",
      "format": "int64"
    },
    "systemCode": {
      "type": "string"
    },
    "systemName": {
      "type": "string"
    },
    "systemVersionNo": {
      "type": "string"
    },
    "firmId": {
      "type": "integer",
      "format": "int64"
    },
    "firmCode": {
      "type": "string"
    },
    "firmName": {
      "type": "string"
    },
    "legacyFirmId": {
      "type": "integer",
      "format": "int64"
    },
    "legacyFirmCode": {
      "type": "string"
    },
    "legacyFirmName": {
      "type": "string"
    },
    "accessMethod": {
      "type": "string"
    },
    "exactVersion": {
      "type": "string"
    },
    "versionFamily": {
      "type": "string"
    },
    "valid": {
      "type": "boolean"
    },
    "invalidReason": {
      "type": "string"
    },
    "topicMismatch": {
      "type": "boolean"
    }
  }
}
```


<a id="schema-DkJobAdapterSaveRequest"></a>
## DkJobAdapterSaveRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `targetPlatform` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `relations` | `{"type":"array","items":{"$ref":"#/components/schemas/DkJobAdapterRelationDto"}}`<br>模型：[DkJobAdapterRelationDto](../models/D.md#schema-DkJobAdapterRelationDto) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "targetPlatform": {
      "type": "string"
    },
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "relations": {
      "type": "array",
      "items": {
        "$ref": "#/components/schemas/DkJobAdapterRelationDto"
      }
    }
  }
}
```


<a id="schema-DkJobListItemDto"></a>
## DkJobListItemDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `topicId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `topicName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `productId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `productName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `etlType` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `releaseState` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `dkVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `adapterRelationCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `adapterStatus` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `adapterSystemNames` | `{"type":"array","items":{"type":"string"}}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "jobName": {
      "type": "string"
    },
    "topicId": {
      "type": "integer",
      "format": "int64"
    },
    "topicName": {
      "type": "string"
    },
    "productId": {
      "type": "integer",
      "format": "int64"
    },
    "productName": {
      "type": "string"
    },
    "etlType": {
      "type": "integer",
      "format": "int32"
    },
    "releaseState": {
      "type": "integer",
      "format": "int32"
    },
    "dkVersion": {
      "type": "string"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "adapterRelationCount": {
      "type": "integer",
      "format": "int32"
    },
    "adapterStatus": {
      "type": "string"
    },
    "adapterSystemNames": {
      "type": "array",
      "items": {
        "type": "string"
      }
    }
  }
}
```


<a id="schema-DkJobListRequest"></a>
## DkJobListRequest

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `pageNo` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `pageSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `targetPlatform` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `jobId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `jobName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `adapterSystemName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `adapterStatus` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "pageNo": {
      "type": "integer",
      "format": "int32"
    },
    "pageSize": {
      "type": "integer",
      "format": "int32"
    },
    "targetPlatform": {
      "type": "string"
    },
    "jobId": {
      "type": "integer",
      "format": "int64"
    },
    "jobName": {
      "type": "string"
    },
    "adapterSystemName": {
      "type": "string"
    },
    "adapterStatus": {
      "type": "string"
    }
  }
}
```


<a id="schema-DkSysConfig"></a>
## DkSysConfig

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dkVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shortName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `versionNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `systemType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `commonNames` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dkVersion": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "code": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "shortName": {
      "type": "string"
    },
    "versionNo": {
      "type": "string"
    },
    "systemType": {
      "type": "string"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "commonNames": {
      "type": "string"
    }
  }
}
```


<a id="schema-DkSysConfigDto"></a>
## DkSysConfigDto

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `dkVersion` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `id` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `code` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `shortName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `versionNo` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `systemType` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `isDel` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `isEnable` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `updateTime` | `{"type":"string","format":"date-time"}` | 未列为必填 | 未声明 |
| `remark` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `commonNames` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `existFlag` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `upgradeOperate` | `{"type":"string","enum":["ADD","UPDATE","SKIP"]}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "dkVersion": {
      "type": "string"
    },
    "id": {
      "type": "integer",
      "format": "int64"
    },
    "code": {
      "type": "string"
    },
    "name": {
      "type": "string"
    },
    "shortName": {
      "type": "string"
    },
    "versionNo": {
      "type": "string"
    },
    "systemType": {
      "type": "string"
    },
    "isDel": {
      "type": "integer",
      "format": "int32"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32"
    },
    "createTime": {
      "type": "string",
      "format": "date-time"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time"
    },
    "remark": {
      "type": "string"
    },
    "commonNames": {
      "type": "string"
    },
    "existFlag": {
      "type": "boolean"
    },
    "upgradeOperate": {
      "type": "string",
      "enum": [
        "ADD",
        "UPDATE",
        "SKIP"
      ]
    }
  }
}
```


<a id="schema-DomainResultVo"></a>
## DomainResultVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `srcId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `srcCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `srcName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetCode` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `targetName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "srcId": {
      "type": "string"
    },
    "srcCode": {
      "type": "string"
    },
    "srcName": {
      "type": "string"
    },
    "targetId": {
      "type": "string"
    },
    "targetCode": {
      "type": "string"
    },
    "targetName": {
      "type": "string"
    }
  }
}
```


<a id="schema-DomainVo"></a>
## DomainVo

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `sysId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `domainId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `domainName` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `codeSystemId` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `codeSystemName` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "sysId": {
      "type": "string"
    },
    "domainId": {
      "type": "string"
    },
    "domainName": {
      "type": "string"
    },
    "codeSystemId": {
      "type": "string"
    },
    "codeSystemName": {
      "type": "string"
    }
  }
}
```


<a id="schema-DruidActiveConnectionStatus"></a>
## DruidActiveConnectionStatus

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `connectionId` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `dataSource` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `useThread` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `connectTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `useTimesMillis` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `sql` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlStartTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `sqlExecuteMillis` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `transactionActive` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `keepAliveMillis` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `useCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `lastActiveTime` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `suspectedLeak` | `{"type":"boolean"}` | 未列为必填 | 未声明 |
| `leakHint` | `{"type":"string"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "connectionId": {
      "type": "integer",
      "format": "int64"
    },
    "dataSource": {
      "type": "string"
    },
    "useThread": {
      "type": "string"
    },
    "connectTime": {
      "type": "string"
    },
    "useTimesMillis": {
      "type": "integer",
      "format": "int64"
    },
    "sql": {
      "type": "string"
    },
    "sqlStartTime": {
      "type": "string"
    },
    "sqlExecuteMillis": {
      "type": "integer",
      "format": "int64"
    },
    "transactionActive": {
      "type": "boolean"
    },
    "keepAliveMillis": {
      "type": "integer",
      "format": "int64"
    },
    "useCount": {
      "type": "integer",
      "format": "int64"
    },
    "lastActiveTime": {
      "type": "string"
    },
    "suspectedLeak": {
      "type": "boolean"
    },
    "leakHint": {
      "type": "string"
    }
  }
}
```


<a id="schema-DruidPoolHealthResponse"></a>
## DruidPoolHealthResponse

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `summary` | `{"$ref":"#/components/schemas/Summary"}`<br>模型：[Summary](../models/S.md#schema-Summary) | 未列为必填 | 未声明 |
| `pools` | `{"type":"object","additionalProperties":{"$ref":"#/components/schemas/DruidPoolStatus"}}`<br>模型：[DruidPoolStatus](../models/D.md#schema-DruidPoolStatus) | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "summary": {
      "$ref": "#/components/schemas/Summary"
    },
    "pools": {
      "type": "object",
      "additionalProperties": {
        "$ref": "#/components/schemas/DruidPoolStatus"
      }
    }
  }
}
```


<a id="schema-DruidPoolStatus"></a>
## DruidPoolStatus

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `name` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `url` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `username` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `maxActive` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `initialSize` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `minIdle` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `activeCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `poolingCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `waitThreadCount` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `activePeak` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `poolingPeak` | `{"type":"integer","format":"int32"}` | 未列为必填 | 未声明 |
| `createCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `destroyCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `createErrorCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `destroyErrorCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `waitCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `waitMillis` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `waitMillisMax` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `executeCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `errorCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `commitCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `rollbackCount` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `poolTimeMillis` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `activeTimeMillis` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `waitNanosAccumulated` | `{"type":"integer","format":"int64"}` | 未列为必填 | 未声明 |
| `status` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `pressure` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `idleRatio` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `hint` | `{"type":"string"}` | 未列为必填 | 未声明 |
| `avgWaitMillis` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `errorRate` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `rollbackRate` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `churnRate` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |
| `avgUseMillis` | `{"type":"number","format":"double"}` | 未列为必填 | 未声明 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "name": {
      "type": "string"
    },
    "url": {
      "type": "string"
    },
    "username": {
      "type": "string"
    },
    "maxActive": {
      "type": "integer",
      "format": "int32"
    },
    "initialSize": {
      "type": "integer",
      "format": "int32"
    },
    "minIdle": {
      "type": "integer",
      "format": "int32"
    },
    "activeCount": {
      "type": "integer",
      "format": "int32"
    },
    "poolingCount": {
      "type": "integer",
      "format": "int32"
    },
    "waitThreadCount": {
      "type": "integer",
      "format": "int32"
    },
    "activePeak": {
      "type": "integer",
      "format": "int32"
    },
    "poolingPeak": {
      "type": "integer",
      "format": "int32"
    },
    "createCount": {
      "type": "integer",
      "format": "int64"
    },
    "destroyCount": {
      "type": "integer",
      "format": "int64"
    },
    "createErrorCount": {
      "type": "integer",
      "format": "int64"
    },
    "destroyErrorCount": {
      "type": "integer",
      "format": "int64"
    },
    "waitCount": {
      "type": "integer",
      "format": "int64"
    },
    "waitMillis": {
      "type": "integer",
      "format": "int64"
    },
    "waitMillisMax": {
      "type": "integer",
      "format": "int64"
    },
    "executeCount": {
      "type": "integer",
      "format": "int64"
    },
    "errorCount": {
      "type": "integer",
      "format": "int64"
    },
    "commitCount": {
      "type": "integer",
      "format": "int64"
    },
    "rollbackCount": {
      "type": "integer",
      "format": "int64"
    },
    "poolTimeMillis": {
      "type": "integer",
      "format": "int64"
    },
    "activeTimeMillis": {
      "type": "integer",
      "format": "int64"
    },
    "waitNanosAccumulated": {
      "type": "integer",
      "format": "int64"
    },
    "status": {
      "type": "string"
    },
    "pressure": {
      "type": "number",
      "format": "double"
    },
    "idleRatio": {
      "type": "number",
      "format": "double"
    },
    "hint": {
      "type": "string"
    },
    "avgWaitMillis": {
      "type": "number",
      "format": "double"
    },
    "errorRate": {
      "type": "number",
      "format": "double"
    },
    "rollbackRate": {
      "type": "number",
      "format": "double"
    },
    "churnRate": {
      "type": "number",
      "format": "double"
    },
    "avgUseMillis": {
      "type": "number",
      "format": "double"
    }
  }
}
```
