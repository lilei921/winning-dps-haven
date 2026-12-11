# Schema 模型：D

> 内容来自 Swagger definitions；未声明不等于运行时没有约束。

<a id="schema-a7166501e64c"></a>
## DfDiDatasource

说明：未声明

| 字段 | 类型及约束 | 必填 | 说明 |
|---|---|---|---|
| `alias` | `{"type":"string","description":"数据源别名"}` | 未列为必填 | 数据源别名 |
| `clusterId` | `{"type":"integer","format":"int64","description":"集群id"}` | 未列为必填 | 集群id |
| `clusterName` | `{"type":"string","description":"集群名称"}` | 未列为必填 | 集群名称 |
| `confirmDuplicate` | `{"type":"boolean","description":"重复配置确认标志"}` | 未列为必填 | 重复配置确认标志 |
| `createBy` | `{"type":"string","description":"创建者"}` | 未列为必填 | 创建者 |
| `createTime` | `{"type":"string","format":"date-time","description":"创建时间"}` | 未列为必填 | 创建时间 |
| `datasourceId` | `{"type":"integer","format":"int64","description":"主键"}` | 未列为必填 | 主键 |
| `dbClass` | `{"type":"string","description":"数据源分类(业务库-BUSINESS,前置库-FRONT)"}` | 未列为必填 | 数据源分类(业务库-BUSINESS,前置库-FRONT) |
| `dbName` | `{"type":"string","description":"数据库名称"}` | 未列为必填 | 数据库名称 |
| `firmId` | `{"type":"integer","format":"int64","description":"厂商ID"}` | 未列为必填 | 厂商ID |
| `ip` | `{"type":"string","description":"数据库主机名、ip地址(sql server包含实例名)"}` | 未列为必填 | 数据库主机名、ip地址(sql server包含实例名) |
| `isDel` | `{"type":"integer","format":"int32","description":"是否删除：0 正常 1 删除"}` | 未列为必填 | 是否删除：0 正常 1 删除 |
| `isEnable` | `{"type":"integer","format":"int32","description":"是否启用 0 启用 1 停用"}` | 未列为必填 | 是否启用 0 启用 1 停用 |
| `name` | `{"type":"string","description":"数据源名称"}` | 未列为必填 | 数据源名称 |
| `orgId` | `{"type":"integer","format":"int64","description":"机构ID"}` | 未列为必填 | 机构ID |
| `orgName` | `{"type":"string","description":"机构名称"}` | 未列为必填 | 机构名称 |
| `password` | `{"type":"string","description":"数据库密码"}` | 未列为必填 | 数据库密码 |
| `pdbName` | `{"type":"string","description":"oracle 增加pdb_name 的配置"}` | 未列为必填 | oracle 增加pdb_name 的配置 |
| `port` | `{"type":"integer","format":"int32","description":"数据库端口"}` | 未列为必填 | 数据库端口 |
| `propertyKey` | `{"type":"string","description":"扩展属性信息"}` | 未列为必填 | 扩展属性信息 |
| `readonly` | `{"type":"integer","format":"int32","description":"是否只读"}` | 未列为必填 | 是否只读 |
| `remark` | `{"type":"string","description":"备注"}` | 未列为必填 | 备注 |
| `schemaJson` | `{"type":"string","description":"schema的json串"}` | 未列为必填 | schema的json串 |
| `seqNo` | `{"type":"integer","format":"int32","description":"排序号"}` | 未列为必填 | 排序号 |
| `serviceType` | `{"type":"string","description":"oracle服务类型 sidService，serviceName"}` | 未列为必填 | oracle服务类型 sidService，serviceName |
| `sysId` | `{"type":"integer","format":"int64","description":"业务系统ID"}` | 未列为必填 | 业务系统ID |
| `type` | `{"type":"string","description":"数据源类型：SQL_SERVER,MY_SQL,ORACLE,DAMENG"}` | 未列为必填 | 数据源类型：SQL_SERVER,MY_SQL,ORACLE,DAMENG |
| `updateBy` | `{"type":"string","description":"更新者"}` | 未列为必填 | 更新者 |
| `updateTime` | `{"type":"string","format":"date-time","description":"更新时间"}` | 未列为必填 | 更新时间 |
| `username` | `{"type":"string","description":"数据库用户名"}` | 未列为必填 | 数据库用户名 |

完整 Schema：

```json
{
  "type": "object",
  "properties": {
    "alias": {
      "type": "string",
      "description": "数据源别名"
    },
    "clusterId": {
      "type": "integer",
      "format": "int64",
      "description": "集群id"
    },
    "clusterName": {
      "type": "string",
      "description": "集群名称"
    },
    "confirmDuplicate": {
      "type": "boolean",
      "description": "重复配置确认标志"
    },
    "createBy": {
      "type": "string",
      "description": "创建者"
    },
    "createTime": {
      "type": "string",
      "format": "date-time",
      "description": "创建时间"
    },
    "datasourceId": {
      "type": "integer",
      "format": "int64",
      "description": "主键"
    },
    "dbClass": {
      "type": "string",
      "description": "数据源分类(业务库-BUSINESS,前置库-FRONT)"
    },
    "dbName": {
      "type": "string",
      "description": "数据库名称"
    },
    "firmId": {
      "type": "integer",
      "format": "int64",
      "description": "厂商ID"
    },
    "ip": {
      "type": "string",
      "description": "数据库主机名、ip地址(sql server包含实例名)"
    },
    "isDel": {
      "type": "integer",
      "format": "int32",
      "description": "是否删除：0 正常 1 删除"
    },
    "isEnable": {
      "type": "integer",
      "format": "int32",
      "description": "是否启用 0 启用 1 停用"
    },
    "name": {
      "type": "string",
      "description": "数据源名称"
    },
    "orgId": {
      "type": "integer",
      "format": "int64",
      "description": "机构ID"
    },
    "orgName": {
      "type": "string",
      "description": "机构名称"
    },
    "password": {
      "type": "string",
      "description": "数据库密码"
    },
    "pdbName": {
      "type": "string",
      "description": "oracle 增加pdb_name 的配置"
    },
    "port": {
      "type": "integer",
      "format": "int32",
      "description": "数据库端口"
    },
    "propertyKey": {
      "type": "string",
      "description": "扩展属性信息"
    },
    "readonly": {
      "type": "integer",
      "format": "int32",
      "description": "是否只读"
    },
    "remark": {
      "type": "string",
      "description": "备注"
    },
    "schemaJson": {
      "type": "string",
      "description": "schema的json串"
    },
    "seqNo": {
      "type": "integer",
      "format": "int32",
      "description": "排序号"
    },
    "serviceType": {
      "type": "string",
      "description": "oracle服务类型 sidService，serviceName"
    },
    "sysId": {
      "type": "integer",
      "format": "int64",
      "description": "业务系统ID"
    },
    "type": {
      "type": "string",
      "description": "数据源类型：SQL_SERVER,MY_SQL,ORACLE,DAMENG"
    },
    "updateBy": {
      "type": "string",
      "description": "更新者"
    },
    "updateTime": {
      "type": "string",
      "format": "date-time",
      "description": "更新时间"
    },
    "username": {
      "type": "string",
      "description": "数据库用户名"
    }
  },
  "title": "DfDiDatasource"
}
```
