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

## DF 子转换调试执行

Use this workflow when the user says to execute or debug a specific child
transform under a DataFactory parent job, for example: `执行健康体检专业质控下面的
PE_QCTAG_ENCOUNTER`.

Preferred path:

1. Login with `scripts/df_job_client.py login --format json` and build the
   normal DF headers.
2. Find the parent job with `POST /dataIntegration/api/v1/dfDiJob/list`.
3. Fetch the parent with `GET /dataIntegration/api/v1/dfDiJob/get/{parentId}`.
4. Parse `parent.jsonDetail.steps` and match the child by
   `SubTransform.data.jobName`; use `SubTransform.data.jobId` as the child job
   id.
5. Fetch the child with `GET /dataIntegration/api/v1/dfDiJob/get/{childJobId}`.
6. Submit the child to the designer debug endpoint:

```text
POST /dataIntegration/api/v1/jobExecution/testJob
Content-Type: application/json;charset=UTF-8
```

Payload:

```json
{
  "id": "<child dfDiJob id>",
  "jobType": "transform",
  "jsonDetail": "<child dfDiJob.jsonDetail string>"
}
```

Important implementation note: send the JSON body as UTF-8 bytes. In
PowerShell, `Invoke-WebRequest -Body $string` can be encoded incorrectly and
cause backend errors like `JSON parse error: Invalid UTF-8 middle byte`.
Instead use:

```powershell
$payload = $payloadObj | ConvertTo-Json -Depth 50 -Compress
$bytes = [System.Text.Encoding]::UTF8.GetBytes($payload)
Invoke-WebRequest -Uri "$base/dataIntegration/api/v1/jobExecution/testJob" `
  -Method Post -Headers $headers -Body $bytes -UseBasicParsing
```

Poll the returned `testId`:

```text
GET /dataIntegration/api/v1/jobExecution/testJobResult/{testId}
```

Completion criteria:

- Continue polling while `data.status == RUNNING`.
- Treat `data.status == FINISHED` and `data.stepMap.<childJobId>.state ==
  SUCCESS` as successful execution.
- Report `testId`, `jobId`, `status`, `finishedIds`, `failedIds`, and the
  child step state.

Live verified example on 2026-06-15:

```text
parent job: 健康体检专业质控
parent id: 498767441766639618
child transform: PE_QCTAG_ENCOUNTER
child id: 498769037346990083
debug endpoint testId: 505065083593340928
final status: FINISHED
step state: SUCCESS
```

Do not create dispatch-center task bindings merely to execute/debug a specific
child transform. If `getBatchExecuteJobList?diJobId=<childId>` returns empty,
use the designer debug endpoint above. Only consider persistent dispatch-center
write APIs such as `jobInfoAll/save`, `jobInfoAll/saveScheduleJob`, or
`jobInfoAll/trigger` when the user explicitly asks for that path or confirms a
required persistent binding.

## Dispatch Execute Scope Rule

When the user asks to execute all jobs under a DF page job through dispatch
center and explicitly does not want the designer debug endpoint, the execution
scope must follow the jobs visible on the DataFactory frontend page.

Important rule:

- Do not treat every row returned by
  `GET /dispatchCenterService/api/v1/jobInfoAll/transforms/{jobInfoId}` as a
  visible frontend job.
- Some returned rows can be hidden, bottom-layer, dependency, or non-displayed
  transforms. If the frontend page does not show them, do not execute them.
- If the trigger payload keeps the full transform list, set only visible
  frontend jobs to `run=true`; set non-displayed transforms to `run=false`.
- If frontend visibility is uncertain, verify the page or ask before triggering
  dispatch execution. Do not infer visibility solely from the transforms API.

Verified correction from 2026-06-15:

```text
parent job: 健康体检专业质控
dispatch jobInfoId: 501509578674495488
transforms API returned but frontend did not show:
  PE_ENCOUNTER
  PE_REPORT_NEW
  PE_REPORT_RIS
These must not be set to run=true for "execute all jobs shown on the page".
```

## ExecuteScript Transform SQL Export

Some parent jobs are pure orchestration graphs whose `SubTransform` nodes point
to child `dfDiJob` transform records. When those child transforms use SQL script
execution, the child transform is usually:

```text
jobType=transform
jsonDetail.steps[*].data.type=ExecuteScript
jsonDetail.steps[*].data.script=<SQL text>
```

Observed export flow:

1. Search or fetch the parent `jobType=job`.
2. Parse parent `jsonDetail`.
3. Collect each `SubTransform` node:

```json
{
  "data": {
    "type": "SubTransform",
    "jobId": "504552230138460163",
    "jobName": "SURG_EXEC_RECORD_NEW_副本"
  }
}
```

4. Fetch every referenced child with:

```text
GET /dataIntegration/api/v1/dfDiJob/get/{SubTransform.data.jobId}
```

5. For each child, export `ExecuteScript` node SQL from:

```text
jsonDetail.steps[*].data.script
```

The helper `scripts/df_export_transform_sql.py` implements this as a read-only
workflow. It writes one local `<转换名称>.sql` file per `SubTransform` and a
`manifest.json`. Empty `ExecuteScript.script` values are exported as empty
files and recorded as `empty=true` in the manifest. This workflow must not call
`/dataIntegration/api/v1/dfDiJob/save`.

## ExecuteScript Transform SQL Update

The inverse workflow updates local exported SQL files back into DataFactory.
Use `scripts/df_update_transform_sql.py`; do not write ad hoc update scripts.

Input contract:

```text
source-dir/
  manifest.json
  <SubTransform.data.jobName>.sql
```

The update tool reads `manifest.json` to get the parent job and the child
transform mapping:

```text
manifest.parent.id
manifest.parent.jobName
manifest.transforms[*].transformName
manifest.transforms[*].transformId
```

It matches local SQL files by exact stem:

```text
<manifest.transforms[*].transformName>.sql
```

Local SQL files are read as UTF-8/UTF-8 BOM first, then GB18030 as a fallback
for Windows ANSI/GBK edits.

Use `--transform-name <name>` to restrict an update to selected transforms. The
argument may be repeated. In that mode, planning, saving, and verification only
cover the selected transform records; the timestamped backup still runs first
for the parent job.

Before any save, the tool must create a timestamped local backup:

```text
runs/<parent-job-name>_sql_backup_<YYYYMMDD_HHMMSS>/
```

The backup contains one `.sql` file per child transform, a `manifest.json`, and
raw child `dfDiJob` JSON files under `df_job_json/` when preparing an update.

The generated update payload preserves the child `dfDiJob` record and only
changes:

```text
jsonDetail.steps[*].data.script
```

for the single `ExecuteScript` node. If a child transform has zero or multiple
`ExecuteScript` nodes, it must be skipped and recorded in `update_plan.json`;
the tool must not guess which node to update.

Real save endpoint:

```text
POST /dataIntegration/api/v1/dfDiJob/save
```

This endpoint is a real write. The update tool defaults to dry-run planning.
Only `--execute` may call the save endpoint. After saving, it must re-fetch each
child transform and compare `ExecuteScript.script` byte-for-byte as text with
the local SQL file, recording the result in `verify_result.json`.

## ExecuteScript Transform SQL Add

Use `scripts/df_add_transform_sql.py` when a local `.sql` file should become a
new child transform under an existing parent job. This is different from SQL
update because the SQL file is not yet represented in `manifest.transforms`.

Input contract:

```text
source-dir/
  manifest.json
  <new-transform-name>.sql
```

The new child transform is a `dfDiJob` record:

```text
jobType=transform
parentId=<parent job id>
jobGroupId=<parent job group id>
jsonDetail.steps[0].data.type=ExecuteScript
jsonDetail.steps[0].data.script=<SQL text>
```

The tool must use an existing one-node `ExecuteScript` transform as a template,
selected by `--template-transform-name` or `--template-transform-id`, so it can
reuse known-good database, schema, and node settings. It then replaces node ids,
ports, `data.name`, `data.code`, and `data.script`.

Before any save, the tool must create a timestamped backup:

```text
runs/<parent-job-name>_sql_add_backup_<YYYYMMDD_HHMMSS>/
```

The add run writes artifacts under:

```text
runs/<parent-job-name>_sql_add_<YYYYMMDD_HHMMSS>/
```

Real write sequence:

1. Save the new child transform with `/dataIntegration/api/v1/dfDiJob/save`.
2. Re-fetch the parent job.
3. Append a `SubTransform` node to `parent.jsonDetail.steps`.
4. Add two edges: `Start -> SubTransform` and `SubTransform -> End`.
5. Save the updated parent job with `/dataIntegration/api/v1/dfDiJob/save`.
6. Re-fetch both records and verify:
   - child `ExecuteScript.script` exactly matches the local SQL text.
   - parent has exactly one `SubTransform` referencing the new child id/name.

If a transform with the target job name already exists, stop before saving to
avoid duplicate child jobs.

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

## Live Capture: ExecuteScript SQL Export Pattern

Captured from read-only API calls for parent job `麻醉专业质控_副本` on
2026-06-12. The session token is not recorded.

Parent job:

```text
id=504552230138460160
jobName=麻醉专业质控_副本
jobType=job
jobGroupId=500767678903347200
jsonDetail.steps=12
jsonDetail.hops=20
```

The parent graph contains `Start`, `End`, and ten `SubTransform` nodes. The
referenced child transforms were:

```text
504552230138460163 SURG_EXEC_RECORD_NEW_副本
504552230138460165 SURG_ANES_EXEC_RECORD_NEW_副本
504552230138460167 ANES_EXEC_QCTAG_RPT_副本
504552230138460169 ANES_QCTAG_HRC_副本
504552230138460171 OPER_EXEC_QCTAG_RPT_副本
504552230138460172 OPER_ROOM_QCTAG_REC_副本
504552230138460174 DICT_SURG_OPERATION_副本
504552230138460176 DICT_SURG_ROOM_副本
504552230138460178 DICT_SURG_OPERATION_MAHP_副本
504552230138460180 OUTP_QCTAG_OPER_REC_副本
```

Each child record had `jobType=transform` and one `ExecuteScript` node. The SQL
source was `jsonDetail.steps[0].data.script`. One observed child,
`DICT_SURG_OPERATION_MAHP_副本`, had an empty `script` string, so export tooling
must preserve the empty file and report it rather than inventing SQL.

## Live Capture: ExecuteScript SQL Update Pattern

Captured from the update of local SQL files under
`runs/麻醉专业质控_副本_sql_export` back into DataFactory on 2026-06-12.

Required backup was created first:

```text
runs/麻醉专业质控_副本_sql_backup_20260612_203359/
```

Update artifacts were written to:

```text
runs/麻醉专业质控_副本_sql_update_20260612_203359/
```

The update plan covered ten child transforms for parent
`麻醉专业质控_副本` (`id=504552230138460160`). All ten save calls succeeded and
all ten children passed read-back verification. Only one child changed content:

```text
ANES_EXEC_QCTAG_RPT_副本 oldChars=19606 newChars=19610
```

The empty local script for `DICT_SURG_OPERATION_MAHP_副本` remained empty and
was explicitly verified as empty after save.

## Live Capture: ExecuteScript SQL Add Pattern

Captured from adding local script
`runs/麻醉专业质控_副本_sql_export/dws_aers_main_d.sql` to parent job
`麻醉专业质控_副本` on 2026-06-12.

Required backup was created first:

```text
runs/麻醉专业质控_副本_sql_add_backup_20260612_211022/
```

Add artifacts were written to:

```text
runs/麻醉专业质控_副本_sql_add_20260612_211022/
```

The template transform was:

```text
504552230138460178 DICT_SURG_OPERATION_MAHP_副本
```

The new child transform was saved as:

```text
504561206620108802 dws_aers_main_d
```

The parent `麻醉专业质控_副本` (`id=504552230138460160`) was then saved with one
new `SubTransform` node referencing that child. Verification showed:

```text
child expectedChars=143861 actualChars=143861 scriptMatched=true
parent referenceCount=1 referenced=true
```

After verification, the original export directory was refreshed with
`df_export_transform_sql.py --out-dir runs/麻醉专业质控_副本_sql_export`; the refreshed
manifest reported `transformCount=11`.
