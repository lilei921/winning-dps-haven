# 流程：作业 XLSX 导出与导入升级往返

> 适用场景：将集成作业导出为原生 XLSX 文件备份，或在同机构/跨机构上传 XLSX 预检并正式导入恢复/升级作业。<br>
> 会话前提：已取得 `$DF_SESSION`、独立私有目录 `$WORK`；所有导出 XLSX 与 `preLoadExcels` 响应均可能含环境连接信息，**严禁进入共享 Git 或打印到对话**。

## 前置确认（高风险写操作，任一不明确即暂停）
- 导出仅属只读；正式导入（`save-upgrade-job`）可能**新增或覆盖目标机构作业及关联数据源/参数**，必须明确目标 `<org-id>`、允许的 `upgradeOperate`（`ADD` / `UPDATE` / `SKIP`）及写入授权。
- 非二进制步骤均须检查：CLI 退出码为 `0` 且响应 JSON `success === true`。

---

## 步骤 1：定位源作业并导出为原生 XLSX

```shell
# 1a. 查目标作业（剥外层信封取 1 条或多条对象，组成 JSON 数组写入 01-export-req.json，如 [ <job-obj> ]）
printf '%s\n' '{"index":1,"size":20,"searchKey":"<作业名称>","key":{"shareFlag":-1}}' > "$WORK/01-page-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-page-req.json" "$WORK/01-page-res.json" -- df-integration page-etl-job <org-id>

# 1b. 导出原生 XLSX（默认单文件；多文件导出加 --multi-file）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-export-req.json" "$WORK/02-jobs.xlsx" -- df-integration export-job
```

- **二进制校验**：`export-job` HTTP 200 返回原生 XLSX（**不是 JSON**），检查 `$WORK/02-jobs.xlsx` 非空且文件头为 ZIP 魔数 `504b`（如 `xxd -l 4 "$WORK/02-jobs.xlsx"`）。

---

## 步骤 2：预加载 XLSX 核查待导入清单（只读预检）

> **关键坑点**：OpenAPI 误将 `files` 标成 Query，生成命令 `pre-load-excels` 不能传文件，也不可手工拼 multipart 原始字节走 stdin；**必须用原生 HTTP shorthand 且 `<body-file>` 传 `-`**。

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/03-preload-res.json" \
  -- post "/dataintegration/api/v1/upgrade/preLoadExcels?orgId=<target-org-id>" \
  -c multipart/form-data "files:@$WORK/02-jobs.xlsx"
```

- 确认 `success === true`；剥掉外层信封取 `03-preload-res.json -> data`（17 个顶层字段的完整 `UpgradeJobDto`）保存为 `$WORK/04-upgrade-req.json`。

### [写前检查（必查每一项）]
- 逐条核查 `jobList[]` 中的 `id`、`jobName`、`existFlag` 与 `upgradeOperate`（按需求确认为 `"ADD"`、`"UPDATE"` 或 `"SKIP"`；不打算覆盖的已有作业设为 `"SKIP"`，严禁未核查直接整包覆盖）。
- 跨机构或多作业导入时，重点核查 `datasourceList`、`mergedDatasourceList`、`clusterList`、`topicList`、`productList`、`parameterGroupList` 映射是否符合目标环境（勿把源环境连接信息原样写入共享文档）。

---

## 步骤 3：单次提交正式导入

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/04-upgrade-req.json" "$WORK/05-upgrade-res.json" -- df-integration save-upgrade-job <target-org-id>
```

- 实测成功时返回 `success: true, data: null`。
- **若超时或结果不明：严禁自动重发**，直接执行步骤 4 回查目标机构作业是否已落库。

---

## 步骤 4：目标机构双回读验收

```shell
# 4a. 在目标机构分页查回导入的作业（剥信封取单条对象保存为 06-job-after.json）
printf '%s\n' '{"index":1,"size":20,"searchKey":"<作业名称>","key":{"shareFlag":-1}}' > "$WORK/06-page-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-page-req.json" "$WORK/06-page-res.json" -- df-integration page-etl-job <target-org-id>

# 4b. 回查导入作业下的真实任务列表
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-job-after.json" "$WORK/07-tasks-after.json" -- df-integration get-task-details
```

- **验收标准**：目标作业 `id`、`jobName`、数据源/Schema 绑定及 `07-tasks-after.json -> data[]` 全部完整落库；若涉及跨库大小写适配，按需评估 `adapt-metadata-case <org-id>`（注意：仅含 `ExecuteScript` 步骤的作业实测返回 `UNSUPPORTED_JOB_TYPE`，不适用所有作业类型）。
