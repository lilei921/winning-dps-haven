# DataFactory ETL v2 API（/dataintegration，job/task 模型）

本文件记录 2026-12 起在 `http://192.1.53.31` 实测通过的**新版 DataFactory（数据集成）**
接口契约。老版 `/dataIntegration/api/v1/dfDiJob/*`（见 `references/datafactory-api.md`）
在这类环境上**不可用**：该前缀在 nginx 上没有代理，直接返回 nginx 404。

## 环境识别

| 判据 | 老版（v1） | 新版（v2，本文件） |
|---|---|---|
| 前端入口 | `/webui-datafactory/` | `/webui-integration/`（`uuid: winning-dps-df-dataintegration-web`） |
| API 前缀 | `/dataIntegration` | `/dataintegration` |
| 模型 | job + `SubTransform` 子转换 | job + `tasks[]` + `stepList[]` |
| SQL 位置 | `jsonDetail.steps[i].data.script` | `stepList[i].sqlScript`（`stepType=ExecuteScript`） |
| 保存 | `/dataIntegration/api/v1/dfDiJob/save` | `/dataintegration/api/v1/task/saveTaskDf`（DF 任务） |

判断方法：`GET <base>/dataintegration/actuator/health` 返回 `{"status":"UP"}`，而
`POST <base>/dataIntegration/api/v1/dfDiJob/list` 返回 nginx 404，即为 v2 环境。

## 认证

与 v1 完全一致：`POST /portalService/portal/login/userLogin`，AES-CBC 加密密码，
头为 `Authorization: datafactory@<token>`、`Accept-system-org: <orgId>`。
机构查询仍用 `POST /portalService/portal/login/getHospitalInfo`。

实测：`winningAdmin` 登录后 `getUserInfo` 返回 `orgId=0`，但业务接口必须用**机构 ID**
（如 `温州市中心医院 = 1`）作为 `Accept-system-org` 和 payload 的 `orgId`。

## 读取接口

### 作业列表

```text
POST /dataintegration/api/v1/job/pageEtlJob
{"pageNum":1,"pageSize":1000,"queryParams":{}}
-> {"success":true,"data":[{id, jobName, orgId, topicId, etlType, releaseState, ...}]}
```

实测要点：

- `data` 直接是数组，不是 `{records,total}` 分页对象（代码两种都兼容）。
- `queryParams`（含 `F_jobName_like`）与 `pageNum/pageSize` **均被忽略**，一次返回该机构全部
  作业；按名称定位必须**在本地做精确匹配**。

### 作业详情（含子任务）

```text
POST /dataintegration/api/v1/job/getJobDetail
{"id":"<jobId>","orgId":"1"}
-> {"success":true,"data":{id, jobName, etlType, releaseState, tasks:[{id, taskName, taskType, tableName, ...}]}}
```

实测坑：

- 只传 `{"id":...}` 不报错，但 `tasks=[]`、`existFlag=false`（看起来像空作业）。
- 传 `{"jobId":...}` 直接 `success=false` → `非隶属机构，无操作权限`。
- **必须 `{"id","orgId"}`**。

`getJobDetails`（复数）返回作业数组，同样需要 `id` + `orgId`。

### 任务详情（含 SQL）

```text
POST /dataintegration/api/v1/task/getTaskDetail
{"id":"<taskId>","orgId":"1"}
-> {"success":true,"data":{id, taskName, taskType, tableName, stepList:[...], hopList:[...]}}
```

`stepList[i]` 是**扁平结构**（没有 v1 的 `data` 包装），关键字段：

```text
stepType      ExecuteScript / TableInput / TableOutput / ...
stepName      ONC_QCTAG_INP_LC_60
sqlScript     SQL 正文（ExecuteScript 才有）
sqlInput, nestedSql, flinkScript, mappings, tableInput, tableOutput, ...
```

注意 `/api/v1/task/getTaskDetails`（**复数**）是节点树/子节点展开接口，返回列表；
取单个任务的 SQL 要用**单数** `getTaskDetail`。

## 写入接口

```text
POST /dataintegration/api/v1/task/saveTaskDf     # DF 类型任务（本 skill 主要用）
POST /dataintegration/api/v1/task/saveTaskSql    # SQL 类型任务
POST /dataintegration/api/v1/job/saveJob
```

`saveTaskDf` 的 body 是**完整 task 对象**（即 `getTaskDetail` 的 `data`），前端就是把
画布上的 task 整包回传。因此最小改动保存 = 取 `getTaskDetail` → 只替换
`stepList[i].sqlScript` → 原样回传。

**写入门禁**：本 skill 的适配脚本默认 dry-run，只有显式 `--execute` 才调用
`saveTaskDf`，并且调用前必须已有 `runs/<job>_sql_backup_<stamp>/` 备份、调用后必须
回读逐字比对。生产环境第一次写回前，先在页面上改一个字符保存并比对 payload 差异，
确认后端未额外要求字段（如 `expectedConfigDigest`）。

## 适配层脚本

```bash
# 只读导出：job/task → <taskName>.sql + manifest.json（apiStyle=etl-v2）
python -B scripts/df_export_etl_v2_sql.py \
  --base-url http://192.1.53.31 --org-id 1 --job-name 肿瘤专业_60

# 只覆盖指定任务
python -B scripts/df_export_etl_v2_sql.py \
  --base-url http://192.1.53.31 --org-id 1 --job-id 501173052949129217 \
  --task-name ONC_QCTAG_INP_LC_60

# 回写：默认 dry-run（备份 + update_plan.json + payloads/）
python -B scripts/df_update_etl_v2_sql.py \
  --base-url http://192.1.53.31 --org-id 1 \
  --source-dir runs/肿瘤专业_60_sql_export

# 真实回写（需用户确认后）
python -B scripts/df_update_etl_v2_sql.py \
  --base-url http://192.1.53.31 --org-id 1 \
  --source-dir runs/肿瘤专业_60_sql_export --execute
```

`config/df_login_config.json` 的 `user_id/password` 可直接复用，`base_url/org_id` 用命令行
覆盖即可（不同环境机构 ID 不同，不要写死）。

## 导出目录契约（与 v1 兼容）

```text
runs/<jobName>_sql_export/
  <taskName>.sql
  manifest.json
```

`manifest.json` 保留 v1 消费方需要的字段，并追加 v2 证据字段：

```json
{
  "apiStyle": "etl-v2",
  "baseUrl": "http://192.1.53.31",
  "orgId": "1",
  "parent": {"id": "...", "jobName": "肿瘤专业_60", "jobType": "job", "topicId": "...", "etlType": 4},
  "transforms": [
    {"order": 1, "transformName": "ONC_QCTAG_INP_BC_60", "transformId": "<taskId>",
     "taskId": "<taskId>", "stepId": "...", "scriptPaths": ["stepList[0].sqlScript"],
     "file": "...", "chars": 84669, "empty": false}
  ],
  "skipped": [],
  "encodingWarnings": []
}
```

因此 `validate_hdw_sql_against_kb.py`、`check_sql_runtime_rollback.py` 等只读 SQL 的脚本
无需改动即可复用。

## 实测记录（2026-12-08）

- 登录 `winningAdmin` / 温州市中心医院（orgId=1）成功。
- `job/pageEtlJob` 返回 10 个作业：肿瘤专业_60、整形美容专业_60、脑损伤_60、病案管理专业_60、
  医疗服务质量安全_60、心血管专业_60、护理管理_batch、5X-输血信息6.0、5x-手术麻醉字典、测试。
- `肿瘤专业_60`（id=501173052949129217）含 10 个 task（`ONC_QCTAG_INP_*_60`），全部
  `taskType=DF`、`tableName=ExecuteScript`。
- 导出 10 个 `.sql`（69,927–84,875 字节），`validate_hdw_sql_against_kb.py` 静态校验
  0 issue；dry-run 回写计划 `changed=0 / unchanged=10`，证明导出-回写链路无损。
