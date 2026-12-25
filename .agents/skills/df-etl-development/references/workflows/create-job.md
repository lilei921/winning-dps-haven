# 流程：新建集成 Job（按作业类型分流：普通 / 一键入湖 / 整库同步 / 标签作业 / ODR）

> 适用场景：从零新建全部 5 类 DF 作业并回读确认真实 ID。<br>
> 会话前提：已执行 `DF_SESSION="$(node "$DF_API_DIR/scripts/df-auth.mjs" login)"`，工作目录 `$WORK` 为独立私有目录（每次输出文件路径唯一不覆盖）。每步检查 CLI 退出码为 `0` **且** 响应 JSON `success === true`。任务结束执行 `df-auth.mjs logout "$DF_SESSION"`。

## 一、先选定作业类型（严禁凭名称猜类型）

| 作业类型 | 所在页面 | `etlType` / 创建命令 | 独有关键点 | 验证状态 |
| --- | --- | --- | --- | --- |
| **1. 普通作业** | 集成作业 | `etlType=0` → `save-job` | 需源+目标库；可建空壳 `tasks: []` 或一步带 `DF` 任务 | 已真机实测 |
| **2. 一键入湖** | 集成作业 | `etlType=1` → `check-big-data-job` + `save-job` | 目标限 `paimon`（Schema 去双引号）；表取自源库滤视图；`taskType="EnteringLake"`；建后查 `lakeMetadata` | 创建/回读/元数据核查已实测；写数运行未验证 |
| **3. 整库同步** | 集成作业 | `etlType=2` → `check-big-data-job` + `save-job` | 表取自源库；`taskType="MovingInventory"` | 创建/回读已实测；写数运行未验证 |
| **4. 标签作业** | 集成作业 | **不走 `save-job`** → `df-integration create`（`tagJob/create`） | 只需目标数据源/Schema/目标表（不需源库）；后续脚本走 `tag-sql` | 仅核对契约，待真机实测 |
| **5. ODR 作业** | 指标加工 | `etlType=3` → `save-job` | 产品必选 ODR 产品；表取自目标库；`taskType="DF"` | 已真机实测 |

> 目标环境、机构 `<org-id>`、作业类型、必需数据源/Schema 或写入授权任一不明确时，立即暂停确认。

---

## 二、通用前置：实时查询环境属性（按类型挑需要的查，不猜 ID）

```shell
# A. 查主题树（勿传 keyWords，拉全树后递归遍历 childes 按 topicName 匹配字符串 id）
printf '%s\n' '{"topicType":"transfer"}' > "$WORK/01-topic-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-topic-req.json" "$WORK/01-topic-res.json" -- df-integration get-topic-tree

# B. 查产品列表（按 productCode/productName 且 isEnable 匹配字符串 id；ODR 作业必选 ODR 产品）
printf '%s\n' '{}' > "$WORK/02-prod-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-prod-req.json" "$WORK/02-prod-res.json" -- df-integration get-etl-products

# C. 查数据源列表（后端 model.name 不生效，拉回后客户端精确筛选 datasourceId；一键入湖目标限 paimon）
printf '%s\n' '{"pageNum":1,"pageSize":200,"model":{}}' > "$WORK/03-ds-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-ds-req.json" "$WORK/03-ds-res.json" -- post /portalService/dfDiDatasource/list

# D. 查源/目标 Schema（按需换文件名分别查源库、目标库；Paimon 返回外层带双引号如 '"default"'，绑定前必去双引号）
printf '%s\n' '{"datasourceId":"<ds-id>"}' > "$WORK/04-schema-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/04-schema-req.json" "$WORK/04-schema-res.json" -- df-integration get-schemas <org-id>

# E. 查可用表清单（普通/标签/ODR 查目标库；一键入湖/整库同步查源库，且入湖须过滤视图）
printf '%s\n' '{"datasourceId":"<ds-id>","schemaName":"<schema>"}' > "$WORK/05-tables-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/05-tables-req.json" "$WORK/05-tables-res.json" -- df-integration get-tables <org-id>
```

> 可选来源信息（普通/入湖/整库按需查）：厂商 `get-firm-configs <org-id>`（Body `{}` → `firmId`）；来源系统 `get-sys-configs <org-id>`（Body `{}` → `sourceSysId`）。

---

## 三、按作业类型执行创建（只走命中的那一类）

### 类型 1：新建普通作业（`etlType=0`，已实测）

- **查齐**：主题、产品、源/目标数据源、源/目标 Schema（按需查 `firmId`/`sourceSysId`、目标表）。
- **组装 `$WORK/06-save-req.json`**（省略 `id`，所有 ID 为字符串）：
  - **1a. 先建空壳作业**（后续用 [sql-and-script-task.md](sql-and-script-task.md) 建 SQL/Shell/DataX 任务，或后续再追加 DF 任务）：
    ```json
    {
      "jobName": "<作业名称>",
      "orgId": "<org-id>",
      "topicId": "<topic-id>",
      "productId": "<product-id>",
      "etlType": 0,
      "sourceDatasourceId": "<source-ds-id>",
      "sourceSchemaName": "<source-schema>",
      "targetDatasourceId": "<target-ds-id>",
      "targetSchemaName": "<target-schema>",
      "remark": "<备注>",
      "tasks": []
    }
    ```
  - **1b. 一步新建并初始化 DF 任务**（将上方 `tasks` 替换为如下数组，其中 `schemaName` 为目标 Schema）：
    ```json
    "tasks": [
      {
        "id": null,
        "taskName": "<任务名称>",
        "tableName": "<目标表名>",
        "schemaName": "<target-schema>",
        "sourceDatasourceId": "<source-ds-id>",
        "targetDatasourceId": "<target-ds-id>",
        "taskType": "DF",
        "operateType": "ADD"
      }
    ]
    ```
- **单次保存**：
  ```shell
  node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-save-req.json" "$WORK/07-save-res.json" -- df-integration save-job <org-id>
  ```
- **后续**：走第四节「通用回读验收」；编排 DF 步骤转 [df-task.md](df-task.md)，新建 SQL/Shell/DataX 转 [sql-and-script-task.md](sql-and-script-task.md)。

---

### 类型 2：新建一键入湖作业（`etlType=1`，已实测创建与元数据核查）

- **独有规则**：目标数据源**必须为 `paimon`**；`targetSchemaName` **必须去掉 `get-schemas` 返回的外层双引号**（或对照 `dfDiDatasource/get/{id}` 的 `schemas[].schemaName`）；表名取自**来源数据源**（过滤视图）。创建、回读与元数据状态核查已实测；实际写数运行未验证。
- **组装 `$WORK/06-save-req.json`**（`tasks[].schemaName` 为**源 Schema**，可按需加 `"whereString": "1 = 0"` 做安全过滤）：
  ```json
  {
    "jobName": "<入湖作业名>",
    "orgId": "<org-id>",
    "topicId": "<topic-id>",
    "productId": "<product-id>",
    "etlType": 1,
    "sourceDatasourceId": "<source-ds-id>",
    "sourceSchemaName": "<source-schema>",
    "targetDatasourceId": "<paimon-ds-id>",
    "targetSchemaName": "<paimon-schema-无双引号>",
    "remark": "<备注>",
    "tasks": [
      {
        "id": null,
        "taskName": "<源表名>",
        "tableName": "<源表名>",
        "schemaName": "<source-schema>",
        "sourceDatasourceId": "<source-ds-id>",
        "targetDatasourceId": "<paimon-ds-id>",
        "taskType": "EnteringLake",
        "whereString": "<可选过滤条件如 1 = 0>",
        "operateType": "ADD"
      }
    ]
  }
  ```
- **必做冲突预检 → 单次保存**：
  ```shell
  # 预检必须返回 success=true 且 data=[]；存在冲突立即停止
  node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-save-req.json" "$WORK/06-check-res.json" -- df-integration check-big-data-job <org-id>
  node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-save-req.json" "$WORK/07-save-res.json" -- df-integration save-job <org-id>
  ```
- **入湖专属后置核查**（先做第四节通用回读拿到 `<new-job-id>`，再按需查/刷入湖元数据状态）：
  ```shell
  printf '%s\n' '{"jobId":"<new-job-id>"}' > "$WORK/09-lake-req.json"
  node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/09-lake-req.json" "$WORK/09-lake-summary.json" -- df-integration summary <org-id>
  # 需查逐表详情用 tables <org-id>；需异步触发元数据刷新用 refresh <org-id>
  ```

---

### 类型 3：新建整库同步作业（`etlType=2`，已实测创建与回读；写数运行未验证）

- **独有规则**：表名取自**来源数据源**；目标数据源不限 `paimon`；保存前**必须先过 `check-big-data-job`**。
- **组装 `$WORK/06-save-req.json`**（`tasks[].schemaName` 为**源 Schema**）：
  ```json
  {
    "jobName": "<整库同步作业名>",
    "orgId": "<org-id>",
    "topicId": "<topic-id>",
    "productId": "<product-id>",
    "etlType": 2,
    "sourceDatasourceId": "<source-ds-id>",
    "sourceSchemaName": "<source-schema>",
    "targetDatasourceId": "<target-ds-id>",
    "targetSchemaName": "<target-schema>",
    "remark": "<备注>",
    "tasks": [
      {
        "id": null,
        "taskName": "<源表名>",
        "tableName": "<源表名>",
        "schemaName": "<source-schema>",
        "sourceDatasourceId": "<source-ds-id>",
        "targetDatasourceId": "<target-ds-id>",
        "taskType": "MovingInventory",
        "whereString": "<可选过滤条件如 1 = 0>",
        "operateType": "ADD"
      }
    ]
  }
  ```
- **必做冲突预检 → 单次保存**：
  ```shell
  # 预检必须返回 success=true 且 data=[]；存在冲突立即停止
  node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-save-req.json" "$WORK/06-check-res.json" -- df-integration check-big-data-job <org-id>
  node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-save-req.json" "$WORK/07-save-res.json" -- df-integration save-job <org-id>
  ```
- **后续**：走第四节「通用回读验收」。

---

### 类型 4：新建标签作业（`tagJob/create`，仅核对 OpenAPI 契约，待真机实测）

- **独有规则**：**严禁调用 `save-job`**！走专属接口 `POST /dataintegration/api/v1/tagJob/create`（`TagJobCreateRequest`），**只需要目标数据源、目标 Schema 与目标表清单**（不需要 `sourceDatasourceId` / `sourceSchemaName`）。
- **组装 `$WORK/06-tag-create-req.json`**（新建省略 `jobId` 与 `tasks[].taskId`；所有 ID 保持字符串）：
  ```json
  {
    "jobName": "<标签作业名>",
    "topicId": "<topic-id>",
    "productId": "<product-id>",
    "targetDatasourceId": "<target-ds-id>",
    "targetSchemaName": "<target-schema>",
    "targetTables": ["<目标表名>"],
    "tasks": [
      {
        "taskName": "<标签任务名>",
        "tableName": "<目标表名>"
      }
    ],
    "executionModes": ["BATCH"],
    "remark": "<备注>"
  }
  ```
- **先核对路由防漂移，再单次创建**（因 `create` 命令名短，使用外部契约前必核对 Path）：
  ```shell
  restish --rsh-config "$DF_SESSION" --rsh-profile task df-integration --help | grep -i "tagJob"
  node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-tag-create-req.json" "$WORK/07-tag-create-res.json" -- df-integration create <org-id>
  ```
- **后续**：响应模型同为 `JobDetail`，走第四节「通用回读验收」；标签作业内 `ExecuteScript` 步骤的版本/分析/保存走专属 `tag-sql` 控制器（`get-detail`、`list-versions`、`get-version`、`analyze`、`save`、`select-target`，见 `df-api-service/references/task.md`）。首次在目标环境执行时，须先在隔离测试作业核实返回字段与 `tasks`/`targetTables` 交互行为。

---

### 类型 5：新建 ODR 作业（`etlType=3`，仅指标加工页面，已实测创建与回读）

- **独有规则**：`productId` **必须选 ODR 产品**；元数据表取自**目标数据源**；`etlType` 设为 `3`，默认任务类型为 `"DF"`。
- **组装 `$WORK/06-save-req.json`**（`tasks` 可为 `[]` 建空壳，或如下一步初始化 DF 任务）：
  ```json
  {
    "jobName": "<ODR作业名>",
    "orgId": "<org-id>",
    "topicId": "<topic-id>",
    "productId": "<odr-product-id>",
    "etlType": 3,
    "sourceDatasourceId": "<source-ds-id>",
    "sourceSchemaName": "<source-schema>",
    "targetDatasourceId": "<target-ds-id>",
    "targetSchemaName": "<target-schema>",
    "remark": "<备注>",
    "tasks": [
      {
        "id": null,
        "taskName": "<任务名称>",
        "tableName": "<目标表名>",
        "schemaName": "<target-schema>",
        "sourceDatasourceId": "<source-ds-id>",
        "targetDatasourceId": "<target-ds-id>",
        "taskType": "DF",
        "operateType": "ADD"
      }
    ]
  }
  ```
- **单次保存**：
  ```shell
  node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-save-req.json" "$WORK/07-save-res.json" -- df-integration save-job <org-id>
  ```
- **后续**：走第四节「通用回读验收」，继续编排步骤转 [df-task.md](df-task.md)。

---

## 四、通用写前检查、回读验收与报错速查

### [写前检查]
- 绝不含外层响应信封（`success`/`appid`）；新建省略顶层 `id` / `jobId`；所有雪花 ID 为**字符串**。
- `topicId`、`productId`、必需数据源与 Schema 均非空且来自当前环境实时查询；`orgId`（如 DTO 含）与 `<org-id>` 一致。
- **若保存超时或结果不明：严禁自动重发**，直接执行下方回读核实是否已创建。

### 通用回读验收（5 类作业通用）

```shell
# 1. 回查作业列表，按名称/ID 匹配后剥信封保存单条对象到 08-job-actual.json
printf '%s\n' '{"index":1,"size":20,"searchKey":"<作业名称>","key":{"shareFlag":-1}}' > "$WORK/08-page-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/08-page-req.json" "$WORK/08-page-res.json" -- df-integration page-etl-job <org-id>

# 2. 用 08-job-actual.json 回查真实任务列表（含服务端生成的新 Task ID）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/08-job-actual.json" "$WORK/08-tasks-res.json" -- df-integration get-task-details
```

- **验收标准**：回读 Job ID、`jobName`、`etlType`、主题/产品/数据源/Schema 与 `08-tasks-res.json -> data[]` 与预期一致。

### 常见报错速查
- `10001` 非空约束：通常缺少 `topicId` 或 `productId`，或传了 `null`。
- 一键入湖 Schema 报错：多为直接照抄 `get-schemas` 返回的带双引号字符串（如 `'"default"'`）。
- 标签作业误走 `save-job` 后调 `tag-sql` 报不存在：必须按类型 4 经 `tagJob/create` 创建。
