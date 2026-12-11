---
name: df-job-export
description: Use when exporting DataFactory (DF) integration jobs via df-96 MCP, including org switching, large Base64 XLSX handling, REST fallback, and verifying the exported workbook.
---

# DF 作业导出（df-96）

## 何时使用

用户要求导出、备份或落盘 DF 数据集成作业（Excel / XLSX），或需要把线上作业配置与 `05-etl/` 中已有的作业快照比对时使用。

## 关键事实

- **前置必读平台手册**：DF MCP 工具边界、机构切换与导出注意事项见 [08-knowledge/df/mcp/df-mcp-user-guide.md](../../../08-knowledge/df/mcp/df-mcp-user-guide.md)；导出配置规范见 [08-knowledge/df/configuration-schema.md](../../../08-knowledge/df/configuration-schema.md)。
- `mcp__df-96__job_export` 是官方导出工具：`jobIds` 必须是字符串数组，`orgId` 可选；返回 XLSX 文件名 + Base64 内容。
- `mcp__df-96__job_page` 用 `searchKey` 按作业名查找，返回作业 ID 与 `orgId`。
- 当前机构由 `.mcp.json` 中 df-96 的 `Accept-system-org` 请求头决定。`job_export.orgId` 仅在 `mcp-local` profile 可切换机构；HTTP profile 要切机构需改请求头，或用本技能脚本的 `--org` 做单次覆盖（不改共享配置）。
- 同一个作业 ID 可能复制到多个机构，必须同时核对 `orgId` 和业务字段（topic / 数据源 / firm）。
- 导出内容 Base64 很大，不要让原文进入对话上下文：用 `scripts/df96_mcp_export.py` 直接落盘，只回传文件摘要。
- 导出是只读操作；不要覆盖 `05-etl/` 里已有的原始 Excel 和模型化 JSON，新文件用带日期的不同文件名。

## 标准流程

1. 工具若处于 deferred 状态，先 `ToolSearch` 加载 `mcp__df-96__job_page`、`mcp__df-96__job_export`。
2. 用 `job_page(searchKey=<作业名>)` 查作业。找到则记录 `id`、`orgId`。
3. 查不到时，从 DF 元数据库查归属机构（`dbx-134dev` → `winning_datafactory_dev`）：

   ```sql
   SELECT id, org_id, job_name, topic_id, target_datasource_id,
          source_datasource_id, firm_id, create_time, update_time
   FROM etl_job
   WHERE job_name = '<作业名>'
   ORDER BY update_time DESC;
   ```

   用 topic / 数据源 / firm 与已有作业 JSON 或页面结果比对，选中正确的 `org_id`。

4. 切机构并导出，二选一：

   ```bash
   # A. 单次覆盖机构（推荐，不改 .mcp.json）
   python scripts/df96_mcp_export.py --org <orgId> --name "<作业名>" --out "<输出.xlsx>"

   # B. 已知作业 ID，跳过名称查找
   python scripts/df96_mcp_export.py --org <orgId> --job-id <id> --out "<输出.xlsx>"
   ```

   若需长期使用某机构，才改 `.mcp.json` 的 `Accept-system-org` 并让 MCP 重新连接，然后用原生 `job_export` 工具。

5. 校验导出结果：文件头为 `PK`（zip/xlsx），25 个 sheet，关键 sheet 行数与原快照一致（例如 WiNEX-患者信息：`任务表信息` 28、`任务列信息` 841、`任务映射信息` 234 条数据行，XML 行数分别为 29 / 842 / 235）。脚本会打印 sheet 数和关键行数。

6. 保存到作业目录，文件名建议 `<作业名>_<YYYYMMDD>-df96.xlsx`；在回复中说明机构、作业 ID、文件大小和校验结果。

## MCP 工具失败时的回退

若 `job_export` 包装层报 `java.lang.reflect.InvocationTargetException`（例如某些机构/作业在 HTTP profile 下切换上下文失败），前端实际调用的是 REST 接口 `/api/v1/job/exportJobs`，Body 为作业对象数组。此时用：

```bash
python scripts/df96_rest_export.py --org <orgId> --name "<作业名>" --out "<输出.xlsx>"
```

它也从 `.mcp.json` 读取地址和鉴权头，不打印 token。此路径是兜底，正常优先用 MCP 工具。

## 脚本说明

| 脚本 | 用途 |
| --- | --- |
| `scripts/df96_mcp_export.py` | 通过 MCP JSON-RPC 调 `job_page` 定位作业 + `job_export` 导出，解码 Base64 落盘，并校验 XLSX |
| `scripts/df96_rest_export.py` | 直接调 DF 前端 REST 接口导出，作为 MCP 包装层异常时的回退 |

两脚本都只依赖 Python 标准库，默认从仓库 `.mcp.json` 读取 df-96 配置。不要把 `.mcp.json` 的 token 写入技能文档或提交到共享知识目录。

## 已验证案例

2026-12-01：默认机构 `490029692674048` 的 `处方点评_CFDP` 用 MCP 脚本导出成功（17 个 sheet）。`WiNEX-患者信息`（`id=268835506336847873`）不在默认机构，实际属于 `490029647110144`；用 `--org` 切换后 MCP `job_export` 在该 HTTP profile 下报 `InvocationTargetException`，REST 回退成功导出 155,213 字节、25 个 sheet，行数与 `05-etl/hdw/winex/WiNEX-患者信息/WiNEX-患者信息_20261201094934.xlsx` 一致。
