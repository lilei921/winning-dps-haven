---
name: df-fullsync-clone
description: Use when creating a DataFactory 整库同步 (etlType=2 / MovingInventory) job by cloning an existing normal DF job via df-96 MCP. Covers discovering the real job id, extracting source-table incremental conditions, uppercase metadata names, saving with ADD/EDIT operateType, and verifying etl_task_column/etl_task_table metadata in winning_datafactory_dev.
---

# DF 整库同步作业克隆（df-96）

## 何时使用

用户给出一个已有 DF 作业 ID，要求"根据这个作业的配置新建一个整库同步作业"，或要求把普通抽取作业（etlType=0 / DF 任务）转成整库同步作业（etlType=2 / MovingInventory 任务）。

## 关键事实（踩过的坑）

1. **用户给的 ID 可能是调度任务 ID，不是作业 ID**：`scheduleTasks[].id` 长得像作业 ID。用 `job_getDetail` 查，若所有字段为 null，先从 `task_getDetails` 的 `scheduleTasks[].jobId` 反查真正的作业 ID，不要直接拿用户给的 ID 去建作业。
2. **整库同步 = `etlType: 2` + 任务 `taskType: "MovingInventory"`**。`job_save` 文档说"入湖/整库同步时 tasks 不可为空且新增任务需设 `operateType: ADD`"；实测 `ADD` 生效。
3. **`operateType` 只有 `NONE / ADD / EDIT / DELETE`**，没有 `MODIFY`。
   - 新增任务用 `ADD`；**更新已有任务字段（表名/whereString）必须用 `EDIT`**。
   - 用 `NONE` 提交时服务端不会更新任何任务字段，`success:true` 也是假成功。
4. **表名必须用源端元数据的大小写**：WiNEX `WINDBA` 的表名全大写（如 `APPOINTMENT`）。从源作业抄来的小写表名会导致**DF 页面不展示任务**。建作业/改表名前先用 `meta_getTables` 确认源端真实表名（该接口返回很大，用脚本落盘后过滤）。
5. **增量条件必须逐表从源 DF 任务的 `TableInput.whereString` 提取**，不要按模板猜。实测 15 张表都是 `<大写表名>.MODIFIED_AT BETWEEN ${lowerbound} AND ${upperbound}`，但必须验证。
6. **MCP 的 `task_getTaskDetail` 对整库同步任务只返回空 `stepList`/`hopList`，看不到 columns**；这不代表元数据缺失。真实判断要看库表 `etl_task_column` / `etl_task_table`（`winning_datafactory_dev`，172.17.1.134）。用户在页面上"刷新元数据并保存"会写入这两张表，时间可在 `create_time` 看到。

## 标准流程

### 1. 确认真实作业 ID

```
job_getDetail(jobId=<用户给的ID>)
```

若返回全 null，用 `task_getDetails(etlType=0, jobId=<可能关联的jobId>)` 或从 `schedule_getJob` 找到 `scheduleTasks[].jobId`。

### 2. 读取源作业配置与任务清单

```
job_getDetail(jobId=<真实作业ID>)     # jobName/topicId/productId/数据源/schema
task_getDetails(etlType=0, jobId=...) # 任务列表
```

记录：`orgId`、`topicId`、`productId`、`sourceDatasourceId/sourceSchemaName`、`targetDatasourceId/targetSchemaName`、表名清单。

### 3. 逐表提取增量条件（关键）

对每张表调 `task_getTaskDetail(taskId, taskType="DF", jobId=...)`，从 `stepList` 中 `stepType == "TableInput"` 的节点读 `whereString`。输出通常很大会被存到 tool-results 文件，用脚本批量解析：

```python
# 从 tool-results 里批量提取 TableInput.whereString
import json, glob
for p in glob.glob(base + r'\mcp-df-96-task_getTaskDetail-*.txt'):
    t = json.load(open(p, encoding='utf-8'))   # 文件本身就是单个对象
    for st in t.get('stepList', []):
        if st.get('stepType') == 'TableInput':
            print(t['taskName'], '->', st.get('whereString'))
```

若结果文件是 `[{"type":"text","text":"{...}"}]` 包装，先 `json.loads(arr[0]['text'])`。

### 4. 确认源端表名字母大小写

```
meta_getTables(datasourceId=<源>, schemaName=<源schema>)
```

结果可能有 8000+ 表、超过 1MB 被落盘。用脚本落盘后按表名精确匹配，确认大写名存在：

```python
data = json.load(open(saved_path, encoding='utf-8'))
tables = {t['tableName'] for t in data}
for n in names:
    print(n, n.upper() in tables)
```

### 5. 与用户确认作业名与任务范围

用 AskUserQuestion 确认：
- 新作业名（如 `winex_batch1_整库同步`）
- 任务范围：沿用源作业 N 张表 / 只建 1 个占位任务 / 同步源库全部表

### 6. 构造并保存作业

用 `scripts/build_fullsync_job.py` 生成 JSON（避免手写 15 个任务出错），再把文件内容作为 `jobJson` 传给 `job_save(confirmed=true)`。

新建时脚本生成 `operateType: ADD` 且不带 `id`/`tableId`；更新已有任务时传 `--job-id` 并用 `EDIT`，保留原 `id`/`tableId`。

```bash
python scripts/build_fullsync_job.py \
  --job-id 538893203255296 \
  --name winex_batch1_整库同步 \
  --org 1 --topic 501702474240849920 --product 2 \
  --source-ds 331582246938951681 --source-schema WINDBA \
  --target-ds 331555549422239744 --target-schema ods_win60 \
  --task-ids 538893203365888,538893204082688,... \
  --task-names APPOINTMENT,OUTPATIENT_ENCOUNTER,... \
  --where 'APPOINTMENT.MODIFIED_AT BETWEEN ${lowerbound} AND ${upperbound}|OUTPATIENT_ENCOUNTER.MODIFIED_AT ...' \
  --out C:\Users\lilei\job_fullsync.json
```

**坑**：直接把含 `${lowerbound}` 的字符串写进 PowerShell 双引号会被解释成变量。脚本中统一用单引号或文件 / here-string。

### 7. 回查验证

```
job_getDetail(jobId=<新作业ID>)
```

确认：
- `etlType == 2`
- 每个任务 `taskType == "MovingInventory"`
- `tableName` 大写
- `whereString` 含增量条件
- （首次保存后）`job_save` 的返回里 `operateType` 变回 `NONE` 是正常的

### 8. 元数据验证（DBX）

MCP 看不到 columns，用 DBX 查 `winning_datafactory_dev`：

```sql
SELECT t.id, t.task_name,
       (SELECT count(*) FROM etl_task_column c WHERE c.task_id=t.id) col_cnt,
       (SELECT count(*) FROM etl_task_table tt WHERE tt.task_id=t.id) tbl_cnt
FROM etl_task t
WHERE t.job_id = <新作业ID>
ORDER BY t.id;
```

若 col_cnt/tbl_cnt 为 0：让用户在 DF 页面点"刷新元数据"并保存，再查一次；不要用 MCP 手工塞 columns（整库同步任务没有 stepList，硬塞会破坏结构）。

## 完成标准

- job_getDetail 回查 etlType=2、任务数正确、表名大写、whereString 正确
- 库里 etl_task_column / etl_task_table 每个任务都有记录
- 用户在页面上能看到任务列表和元数据

## 相关技能

- `6-df-job-auto-config`：普通抽取作业（TableInput→TableOutput / SqlInput）的创建与修复
- `7-df-job-export`：导出作业 Excel 备份
