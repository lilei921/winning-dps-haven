# 流程：标签作业 SQL 查看、分析、保存与版本回溯（`tag-sql`）

> **验证状态声明（必读）**：本流程对应 `tag-sql` 控制器 6 个接口，**目前仅完成 OpenAPI 3.2.1 契约核对及非标签作业报错边界实测，标签作业正向分析/选目标/保存链路尚未做真机实测**。首次在目标环境执行时，须先在隔离测试标签作业上按步核实实际字段与返回语义，再用于正式作业。
> **适用边界**：**仅适用于经 `tagJob/create` 创建的标签作业下的 `ExecuteScript` 步骤**；对普通作业（`etlType=0`）或 ODR（`etlType=3`）调用均实测返回 `success=false`（`标签作业、任务或ExecuteScript步骤不存在`）。<br>
> 会话前提：已取得 `$DF_SESSION`、独立私有目录 `$WORK`；每步检查 CLI 退出码为 `0` 且 `success === true`。

## 前置确认（任一不明确即暂停）
- 目标 `<org-id>`、目标标签作业的 `<job-id>`、`<task-id>`、`<step-id>`（可先按 [inspect-canvas.md](inspect-canvas.md) 路径 A 查回确认）以及操作人标识 `<operator>` 与写入授权已明确。
- 先核对命令映射防漂移（尤其命令名 `save`、`analyze` 较短）：
  ```shell
  restish --rsh-config "$DF_SESSION" --rsh-profile task df-integration --help | grep -i "tag-sql"
  ```

---

## 步骤 1：读取标签 SQL 当前详情与历史版本（只读）

```shell
# 1a. 获取当前步骤标签 SQL 详情（获取当前 versionId、versionNo、sqlHash、sqlText 等基线字段）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/01-tagsql-detail.json" \
  -- df-integration get-detail <job-id> <task-id> <step-id> <org-id>

# 1b. 查询历史版本列表（按需）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/02-tagsql-versions.json" \
  -- df-integration list-versions <job-id> <task-id> <step-id> <org-id>

# 1c. 按需查看指定历史版本详情
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/03-tagsql-v1.json" \
  -- df-integration get-version <job-id> <task-id> <step-id> <version-id> <org-id>
```

---

## 步骤 2：保存标签 SQL 新版本（`PUT` 写操作，需授权）

若对应仓库中的独立标签 SQL 文件，**以仓库 SQL 文件为唯一文本维护入口**，先改文件再填入 `request.sqlText`。

组装 `$WORK/04-save-req.json`（字段对照契约 `TagSqlSaveRequest`，其中 `versionId`/`versionNo`/`sqlHash` 基于步骤 1 真实响应填写，`saveRequestId` 为本次唯一请求标识）：

```json
{
  "operator": "<operator>",
  "request": {
    "versionId": "<current-version-id>",
    "versionNo": 1,
    "sqlHash": "<sql-hash>",
    "sqlText": "<标签 SQL 文本>",
    "changeDescription": "<变更说明>",
    "saveRequestId": "<唯一请求ID>"
  }
}
```

单次提交保存（超时或结果不明**严禁重发**，先执行步骤 1a/1b 回读确认是否已生成新版本）：

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/04-save-req.json" "$WORK/04-save-res.json" \
  -- df-integration save <job-id> <task-id> <step-id> <org-id>
```

---

## 步骤 3（按需）：触发 SQL 分析与选择目标

1. **触发分析（`POST`）**：基于最新版本的 `versionId`、`sqlHash` 与唯一 `analysisRequestId` 组装 `$WORK/05-analyze-req.json`：
```json
{
  "operator": "<operator>",
  "request": {
    "versionId": "<latest-version-id>",
    "sqlHash": "<latest-sql-hash>",
    "analysisRequestId": "<唯一分析请求ID>"
  }
}
```
```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/05-analyze-req.json" "$WORK/05-analyze-res.json" \
  -- df-integration analyze <job-id> <task-id> <step-id> <org-id>
```

2. **选择分析目标（`PUT`，按分析结果确认 `selectedTarget`）**：组装 `$WORK/06-target-req.json`：
```json
{
  "operator": "<operator>",
  "request": {
    "versionId": "<latest-version-id>",
    "sqlHash": "<latest-sql-hash>",
    "analysisRequestId": "<分析请求ID>",
    "selectedTarget": "<选中的目标表/目标标识>"
  }
}
```
```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-target-req.json" "$WORK/06-target-res.json" \
  -- df-integration select-target <job-id> <task-id> <step-id> <org-id>
```

---

## 步骤 4：回读验收
再次执行步骤 1a（`get-detail`）与步骤 1b（`list-versions`），核对最新 `sqlText`、版本号递增、目标选择及变更说明与预期一致；同时按 [inspect-canvas.md](inspect-canvas.md) 核查对应任务画布 `get-task-detail` 状态。
