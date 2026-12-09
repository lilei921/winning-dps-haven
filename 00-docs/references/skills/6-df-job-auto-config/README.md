# DataFactory 作业自动配置脚本

这套脚本用于通过 DataFactory 后台 API 批量创建或更新 `/webui-datafactory/processdesign` 下的作业流程，避免在页面上手工拖拽配置。

它不是独立产品，也不包含 UI。给其他开发人员拷贝时，重点是把脚本、配置模板、API 说明和交接上下文一起给过去。

## 建议拷贝的文件

- `scripts/df_job_client.py`：登录、认证头、通用 DataFactory 作业读写 API 客户端。
- `scripts/df_batch_transform.py`：批量创建子流程、挂载主流程、更新既有子流程增量条件。
- `config/*.example.json`：登录、批量建作业、既有子流程增量条件的配置模板。
- `references/datafactory-api.md`：已确认的 DataFactory API 契约和 payload 结构。
- `docs/LLM_HANDOFF.md`：给其他大模型接手时可直接粘贴的上下文。
- `tests/`：回归测试，便于修改后确认核心逻辑没有坏。

不要拷贝真实配置和本机产物：

- `config/df_login_config.json`
- `config/df_batch_transform.json`
- `config/df_existing_incremental.json`
- `fetched/`
- `__pycache__/`
- `.DS_Store`

## 运行前提

- Python 3.10+。
- Node.js 可用。登录时脚本会用 Node.js 的 `crypto` 模块复刻前端 AES-CBC 密码加密逻辑。
- 能访问目标 DataFactory 地址。
- 已确认目标机构、主题分类/主题分组、源数据源、目标数据源。

## 登录

复制模板：

```bash
cp config/df_login_config.example.json config/df_login_config.json
```

填写：

```json
{
  "base_url": "http://DataFactory地址:端口",
  "user_id": "用户名",
  "password": "密码",
  "org_id": "登录机构ID",
  "locale": "zh_CN",
  "tokey": "datafactory"
}
```

登录并导出认证变量：

```bash
eval "$(python3 -B scripts/df_job_client.py login)"
```

如果不确定机构 ID：

```bash
python3 -B scripts/df_job_client.py hospitals
```

## 批量创建子流程并挂到主流程

适用场景：给某个主流程批量新增 `TableInput -> TableOutput` 子流程。

复制模板：

```bash
cp config/df_batch_transform.example.json config/df_batch_transform.json
```

必须人工确认后再填写：

- `parent_id` / `parent_name`：目标主流程；新建主流程时填 `parent_name` 和 `sample_parent_id`。
- `job_group_id`：主题分类/主题分组下的作业组 ID。
- `sample_child_id`：同类 `TableInput -> TableOutput` 子流程，用作节点模板。
- `source_db`：源数据源。
- `target_db`：目标数据源。
- `tables`：本次要创建的源表清单。

推荐顺序：

```bash
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json fetch
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json generate
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json dry-run
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json save-children
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json generate-parent
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json dry-run
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json save-parent
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json verify
```

新建主流程时，在 `fetch` 后先执行：

```bash
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json generate-parent-skeleton
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json save-parent-skeleton
```

## 批量更新既有子流程增量条件

适用场景：主流程和子流程已经存在，只需要给子流程的 `TableInput.whereString` 补增量条件。

复制模板：

```bash
cp config/df_existing_incremental.example.json config/df_existing_incremental.json
```

填写：

- `parent_id` 或 `parent_name`。
- `incremental_time_field_candidates`：优先使用的真实字段，例如 `modified_time`、`modified_at`、`timetemp`。
- `force_incremental_time_field`：真实字段都找不到时才硬加的字段。
- `force_incremental_time_field_confirmed`：只有人工确认后才能设为 `true`。
- 增量条件会使用当前 `TableInput.asName` 和源字段原名；关闭增量时会清理模板里继承下来的 `whereString`。

推荐顺序：

```bash
python3 -B scripts/df_batch_transform.py --config config/df_existing_incremental.json fetch-existing-children
python3 -B scripts/df_batch_transform.py --config config/df_existing_incremental.json generate-existing-incremental
python3 -B scripts/df_batch_transform.py --config config/df_existing_incremental.json dry-run-existing-incremental
python3 -B scripts/df_batch_transform.py --config config/df_existing_incremental.json save-existing-incremental
python3 -B scripts/df_batch_transform.py --config config/df_existing_incremental.json verify-existing-incremental
```

## 安全约束

- 先 `fetch`，再 `generate`，再 `dry-run`，最后才保存。
- `save-*` 都是真实写入 DataFactory，执行前必须核对 dry-run 输出。
- 不要读取或复制浏览器 cookie、localStorage、Chrome profile。
- 不要把真实密码、token、`DF_*` 环境变量提交或发给大模型。
- 硬加字段必须人工确认，脚本会要求 `force_incremental_time_field_confirmed=true`。

## 验证

修改脚本后运行：

```bash
python3 -B -m unittest discover -s tests
```
