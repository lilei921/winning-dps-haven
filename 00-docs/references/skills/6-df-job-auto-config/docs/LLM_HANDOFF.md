# 给其他大模型的交接上下文

下面内容可以直接粘贴给其他大模型，用于接手这套 DataFactory 作业自动配置脚本。

```text
你正在协助维护一套 DataFactory 作业自动配置脚本。目标不是做独立产品，而是让开发人员通过脚本批量创建或更新 DataFactory `/webui-datafactory/processdesign` 作业，避免手工拖拽。

请优先阅读这些文件：
1. README.md
2. references/datafactory-api.md
3. scripts/df_job_client.py
4. scripts/df_batch_transform.py
5. config/*.example.json
6. tests/

核心边界：
- 不读取 Chrome cookies、localStorage、浏览器 profile 或本机密码库。
- 登录只通过 `config/df_login_config.json` 或命令行参数完成。
- 真实密码、token、`DF_*` 环境变量不能写入文档、提交或输出给大模型。
- `/dataIntegration/api/v1/dfDiJob/save` 和 `/dispatchCenterService/api/v1/dfScWorkflow/save` 都是真实写接口。
- 必须先执行只读 `fetch`，再 `generate`，再 `dry-run`，人工核对后才能执行 `save-*`。

主要脚本：
- `scripts/df_job_client.py`
  - `login`：登录并输出 `DF_TOKEN`、`DF_TOKEY`、`DF_TICKET`、`DF_ACCEPT_SYSTEM_ORG`。
  - `hospitals`：查询登录机构。
  - `list-jobs`：只读搜索作业。
  - `get-job`：只读获取作业详情。
  - `save`：通用保存 payload，默认 dry-run。

- `scripts/df_batch_transform.py`
  - 批量创建 `TableInput -> TableOutput` 子流程。
  - 可新建主流程骨架。
  - 可把子流程挂到主流程。
  - 可批量更新既有子流程的 `TableInput.whereString` 增量条件。

常见任务 1：批量新增子流程
1. 复制 `config/df_batch_transform.example.json` 为 `config/df_batch_transform.json`。
2. 人工确认并填写：
   - `parent_id` / `parent_name`
   - `job_group_id`
   - `sample_child_id`
   - `sample_parent_id`，仅新建主流程时需要
   - `source_db`
   - `target_db`
   - `tables`
3. 执行顺序：
   - `fetch`
   - 新建主流程时先 `generate-parent-skeleton` 和 `save-parent-skeleton`
   - `generate`
   - `dry-run`
   - `save-children`
   - `generate-parent`
   - `dry-run`
   - `save-parent`
   - `verify`

常见任务 2：批量更新既有子流程增量条件
1. 复制 `config/df_existing_incremental.example.json` 为 `config/df_existing_incremental.json`。
2. 填写 `parent_id` 或 `parent_name`。
3. 用 `incremental_time_field_candidates` 配置真实字段优先级，例如：
   `db_last_update_date`, `update_date`, `last_update_date`, `modified_at`, `modified_time`, `update_time`
4. 如果真实字段都没有，但现场确认后未来会补字段，才允许设置：
   - `force_incremental_time_field`: 例如 `timetemp`
   - `force_incremental_time_field_confirmed`: `true`
5. 执行顺序：
   - `fetch-existing-children`
   - `generate-existing-incremental`
   - `dry-run-existing-incremental`
   - `save-existing-incremental`
   - `verify-existing-incremental`

增量条件格式：
`binary_time(TABLE.field) BETWEEN ${lowerbound} \nAND ${upperbound}`

字段选择规则：
1. 先从子流程 `TableInput.columns` 中按 `incremental_time_field_candidates` 找真实存在字段。
2. 找不到真实字段时，如果配置了 `force_incremental_time_field` 且 `force_incremental_time_field_confirmed=true`，才硬加该字段。
3. 否则进入 `missing`，不保存。

修改代码后必须跑：
`python3 -B -m unittest discover -s tests`

不要建议直接手改 DataFactory 数据库。优先通过 API dry-run 和 save 流程，保留回读校验结果。
```

