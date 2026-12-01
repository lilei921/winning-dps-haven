# DataFactory Process Design API

Source page observed: `http://172.17.1.96:8888/webui-datafactory/processdesign`

## Authentication Headers

The frontend Axios interceptor sets:

```text
Content-Type: application/json
X-LOCALE: zh_CN
Authorization: {tokey}@{Bearer}
ticket: {PORTAL_JTI}
Accept-system-org: {accept_system_org}
```

Known frontend storage keys are `Bearer`, `tokey`, `PORTAL_JTI`, and `accept_system_org`. Do not inspect browser storage directly; ask the user for token material.

Local login config is `config/df_login_config.json`; the template is `config/df_login_config.example.json`. The live config contains `base_url`, `user_id`, `password`, `org_id`, `locale`, and `tokey`, and is ignored by git.

## Login

Hospital/org lookup:

```text
POST /portalService/portal/login/getHospitalInfo
```

Payload:

```json
{
  "userId": "winningAdmin"
}
```

Endpoint:

```text
POST /portalService/portal/login/userLogin
```

Frontend API helper:

```js
login({ orgId, password, userId })
```

The router auto-login path encrypts the plaintext password before calling the API:

```js
password: window.$encrypt(password)
```

`$encrypt` uses AES-256-CBC with PKCS7 padding. The bundled client mirrors this with `scripts/df_job_client.py login`, prompts for the password locally, and prints `DF_*` export commands. A successful response stores:

```text
Bearer = data.portal_accessToken
PORTAL_JTI = data.portal_jti
tokey = datafactory
accept_system_org = orgId
```

## Job Save

Endpoint:

```text
POST /dataIntegration/api/v1/dfDiJob/save
```

Frontend save path:

```js
e.data.jsonDetail = JSON.stringify(getConfigureData(activeJob))
e.data.jobExtra = JSON.stringify(jobExtraList)
saveJob(e.data)
```

Default request fields:

```json
{
  "createBy": null,
  "createTime": null,
  "id": null,
  "isDel": 0,
  "isEnable": 0,
  "jobType": "job",
  "parentId": null,
  "jobClass": null,
  "jobDesc": null,
  "jobGroupId": "493723258228537345",
  "jobName": "example",
  "jsonDetail": "{\"ver\":\"2.02\",\"steps\":[],\"hops\":[]}",
  "jobExtra": "{}",
  "remark": null,
  "updateBy": null,
  "updateTime": null
}
```

`jobType` values seen in the designer include `job`, `transform`, `subjob`, `subtransform`, and `flow`. Non-flow saves use the `dfDiJob/save` endpoint.

## Flow Save

Endpoint:

```text
POST /dispatchCenterService/api/v1/dfScWorkflow/save
```

Frontend payload:

```json
{
  "flowDesc": null,
  "flowName": "example flow",
  "id": null,
  "isDel": 0,
  "isEnable": 0,
  "workflowGroup": {
    "id": "493723258228537345"
  },
  "flowContent": "{\"ver\":\"2.02\",\"steps\":[],\"hops\":[]}"
}
```

## Designer JSON

`jsonDetail` or `flowContent` is a JSON string:

```json
{
  "ver": "2.02",
  "steps": [],
  "hops": []
}
```

When saving from the canvas, the frontend serializes X6 graph nodes and edges:

- `steps`: `graph.getNodes().map(node => node.toJSON())`, with `component` and `ports.groups` removed.
- `hops`: `graph.getEdges().map(edge => edge.toJSON())`.

Common node shell:

```json
{
  "id": "steps_start_1",
  "label": "开始",
  "shape": "custom-rect",
  "position": { "x": 100, "y": 100 },
  "size": { "width": 160, "height": 36 },
  "view": "vue-shape-view",
  "zIndex": 1,
  "ports": {
    "items": [
      { "group": "right", "id": "right_port_1" }
    ]
  },
  "data": {
    "id": null,
    "name": "开始",
    "code": null,
    "type": "Start",
    "description": null
  }
}
```

Common edge shell:

```json
{
  "id": "link_hops_1",
  "shape": "edge",
  "source": { "cell": "steps_start_1", "port": "right_port_1" },
  "target": { "cell": "steps_end_1", "port": "left_port_1" }
}
```

## Read APIs

Search jobs:

```text
POST /dataIntegration/api/v1/dfDiJob/list
```

Payload example:

```json
{
  "pageNum": 1,
  "pageSize": 15,
  "queryParams": {
    "F_isDel_eq": 0,
    "F_jobType_eq": "job",
    "F_parentId_isEmpty": null,
    "F_jobName_like": "ODS同步",
    "ORDER_createTime_desc": "0"
  }
}
```

Get job detail:

```text
GET /dataIntegration/api/v1/dfDiJob/get/{id}
```

Visible page evidence showed `院感-ODS同步` with job id `501364402332596226`.

## Live Capture: Current Designer Job

Captured from the open `/webui-datafactory/processdesign` page on 2026-05-28.
The active organization is `Accept-system-org: 1`; do not record the session
token in this file.

Current list request:

```text
POST /dataIntegration/api/v1/dfDiJob/list
X-LOCALE: zh_CN
Accept-system-org: 1
Authorization: datafactory@<token>
```

Payload:

```json
{
  "pageNum": 1,
  "pageSize": 15,
  "queryParams": {
    "F_isDel_eq": 0,
    "F_jobType_eq": "job",
    "F_parentId_isEmpty": null,
    "F_jobName_like": "",
    "ORDER_createTime_desc": "0"
  }
}
```

The first visible job `院感-ODS同步` opens as:

```text
GET /dataIntegration/api/v1/dfDiJob/get/501364402332596226
```

The returned record is `jobType=job`, `orgId=1`, `jobGroupId=493723258228537345`.
Its `jsonDetail` is the top-level orchestration graph:

```text
ver=2.02
steps=4
hops=4
Start -> SubTransform(jobId=501364458167171076, jobName=院感-ODS) -> End
Start -> SubTransform(jobId=501691715347773443, jobName=院感基座库-ODS) -> End
```

The referenced sub-transforms are separate `dfDiJob` records and must be read or
saved separately:

```text
GET /dataIntegration/api/v1/dfDiJob/get/501364458167171076
GET /dataIntegration/api/v1/dfDiJob/get/501691715347773443
```

Both sub-transform details use `jobType=transform` and have one `MovingInventory`
step:

```text
jsonDetail.ver=2.02
jsonDetail.steps[0].shape=custom-input
jsonDetail.steps[0].label=整库同步
jsonDetail.steps[0].data.type=MovingInventory
jsonDetail.steps[0].data.source={dbId, dbName, dbSchema, schema, schemaId, dbType, ip, port, clusterId, orgId}
jsonDetail.steps[0].data.target={dbId, dbName, dbSchema, schema, schemaId, dbType, ip, port, clusterId, orgId}
jsonDetail.steps[0].data.tables=[{id, name, tableCode, tableName, hasChild, columns, children, _X_ROW_CHILD}]
```

This means an automated save for this pattern needs to persist at least three
records in a controlled order: the parent `job` graph and each referenced
`transform` record. Updating only the parent graph will not change the
source/target table inventory in the child transforms.

## Live Capture: ODS Timed Sync Job Pattern

Captured from the open `/webui-datafactory/processdesign` page on 2026-05-28.
The selected page row was `院感-ODS定时同步` under the job group `ODS定时同步`.

Read requests:

```text
POST /dataIntegration/api/v1/dfDiJob/list
GET /dataIntegration/api/v1/dfDiJob/get/501702933802350594
GET /dataIntegration/api/v1/dfDiJob/get/501703554425124866
```

Parent job:

```text
id=501702933802350594
jobName=院感-ODS定时同步
jobType=job
jobGroupId=501702474240849920
orgId=1
isEnable=0
scheduleTaskId=null
createTime=2026-05-28 11:27:14
updateTime=2026-05-28 11:33:08
```

Parent graph:

```text
ver=2.02
steps=3
hops=2
Start -> SubTransform(jobId=501703554425124866, jobName=INPAT_RECORD_ANTIBIOSIS_MEDICINE_USE_INFO定时同步) -> End
```

The child transform is the actual source-to-target table configuration:

```text
id=501703554425124866
jobName=INPAT_RECORD_ANTIBIOSIS_MEDICINE_USE_INFO定时同步
jobType=transform
parentId=501702933802350594
jobGroupId=501702474240849920
orgId=1
isEnable=0
scheduleTaskId=null
```

Child graph:

```text
ver=2.02
steps=2
hops=1
TableInput -> TableOutput
```

Input table:

```text
type=TableInput
dbId=355671425791584257
dbName=HIMIS_DT
dbType=sqlserver
ip=172.17.0.121
port=50497
schema=dbo
schemaId=dbo
clusterId=1
tableCode=INPAT_RECORD_ANTIBIOSIS_MEDICINE_USE_INFO
tableName=INPAT_RECORD_ANTIBIOSIS_MEDICINE_USE_INFO
asName=INPAT_RECORD_ANTIBIOSIS_MEDICINE_USE_INFO
columns=39
```

Output table:

```text
type=TableOutput
dbId=331555549422239744
dbName=HOSPITAL_HDW_GA2601
dbType=greenplum
ip=172.16.7.163
port=5436
schema=ods
schemaId=ods
clusterId=1
tableCode=inpat_record_antibiosis_medicine_use_info
tableName=inpat_record_antibiosis_medicine_use_info
asName=inpat_record_antibiosis_medicine_use_info
operateType=merge
columns=41
mapping=41
```

Observed mapping rule for this timed-sync pattern:

- Source fields keep the original upstream table and column case.
- Target fields are lower-case ODS columns.
- `id` is the target primary key and maps from source `ID`.
- Normal source columns map one-to-one by lower-casing the source field name.
- Target technical fields `lake_modified_at` and `lake_del_flag` are present,
  checked, and included in `mapping`, but their `source` object has no
  `columnName` or expression.
- Mapping warnings were `0`.

The current parent and child records do not have an existing dispatch-center
schedule binding:

```text
scheduleTaskId=null on both dfDiJob records
GET /dispatchCenterService/api/v1/jobInfoAll/getBatchExecuteJobList?diJobId=501702933802350594 -> []
GET /dispatchCenterService/api/v1/jobInfoAll/getBatchExecuteJobList?diJobId=501703554425124866 -> []
```

The dispatch-center transfer list uses this read endpoint:

```text
POST /dispatchCenterService/api/v1/jobInfoAll/pageList/transfer
```

Existing timed transfer jobs on the same system commonly use:

```text
jobType=transfer
executorHandler=diJobHandler
scheduleType=CRON
scheduleConf=0 0/5 * * * ?
misfireStrategy=DO_NOTHING
executorRouteStrategy=FIRST
executorBlockStrategy=DISCARD_LATER
executorTimeout=0
executorFailRetryCount=0
glueType=BEAN
executorParam={dfDiJobId},BATCH,{orgId}
```

Do not call these write APIs without explicit confirmation:

```text
POST /dispatchCenterService/api/v1/jobInfoAll/save
POST /dispatchCenterService/api/v1/jobInfoAll/saveScheduleJob
```
