# 技能资产目录（09-agent-assets/skills）

本目录存放数据平台交付流程中使用的 Claude Code Skill 源码与发布包。数字前缀表示推荐编排顺序，不等于技能名；技能名以各目录 `SKILL.md` / `skill.md` frontmatter 中的 `name` 为准。

## 技能清单

| 目录 | 技能名 | 触发场景 | 关键内容 |
|---|---|---|---|
| `1-data-platform-pipeline/` | `data-platform-pipeline` | 端到端数据平台交付：源表探查 → 需求文件下载 → HDW DDL/Excel 解析 → 映射 SQL → DF 作业创建/修复 | 轻量编排入口，负责阶段调度；`scripts/` 提供 `run_pipeline.py`、`requirement_bundle.js`；`config.example.json` 为配置样例 |
| `2-data-platform-mcp/` | `data-platform-mcp` | WN_Data_Platform 的 TFS 工作项、TFVC changeset、脚本下载、HDW 目标表 DDL 执行 | Node.js MCP Server；`SETUP.md` 为安装与 PAT 配置说明，`mcp-config.template.json` 为客户端配置模板 |
| `3-etl-mapping-flow/` | `etl-mapping-flow` | 用户提供源/目标表结构文档，要求字段映射、映射 SQL、ETL 映射 | 编排 `file-to-md` 与 `sql-mapping`，自身不重复细规则 |
| `4-file-to-md/` | `file-to-md` | Word / Excel / PDF / TXT / SQL 转 Markdown 表格，表结构字典、跨页续表等 | `file_to_md.py`、`pdf_config_default.json`，支持 PDF 自定义解析配置 |
| `5-sql-mapping/` | `sql-mapping` | 根据源表/目标表、DDL、字段清单生成 SELECT 映射 SQL | `sql_mapping_universal.py`、`domain_medical.py`；`legacy/` 为历史版本，非默认使用 |
| `6-df-job-auto-config/` | `df-job-auto-config` | DataFactory 作业创建/更新/检查/修复，旧 `processdesign` 与新 `dataIntegrationJob` 页面 | 详见该目录 `README.md`；含 `scripts/`、`references/`、`config/` 与抓取的前端分析文件；**注意区分新旧页面模型** |

每个 `N-xxx.zip` 是对应目录的发布包（便于分发/备份），修改目录内容后需重新打包。

## 候选专业 Skill（未发布）

| 目录 | 技能名 | 职责 |
| --- | --- | --- |
| [policy-pdf-parser/](policy-pdf-parser/SKILL.md) | policy-pdf-parser | 大型政策专题拆分、忠实转换、原文定位、7 列提取、指标级解读及差异；引用权威政策设计与既有解析规范。尚待真实任务验证，未打包或安装。 |

候选 Skill 不纳入现有 1–6 发布包的默认编排；验证后按实际需要发布。

## 编排关系

```
1-data-platform-pipeline（入口）
 ├─ 2-data-platform-mcp      TFS 需求绑定文件、HDW DDL
 ├─ 3-etl-mapping-flow       映射流程编排
 │   ├─ 4-file-to-md         文档 → Markdown
 │   └─ 5-sql-mapping        字段 → 映射 SQL
 └─ 6-df-job-auto-config     DF 作业落地与调试
```

通常只需触发 `1-data-platform-pipeline`；子技能由它按需加载。单独使用某个子技能也可以。

## 配套 MCP

- DataFactory HTTP MCP：支持数据源、元数据、作业、调度和监控等功能，具体工具以现场服务为准；使用指南见 `../../08-knowledge/df/mcp/df-mcp-user-guide.md`。
- `wxp-mcp` / `tfs-mcp` / `winning-tfs-2018-mcp`：分别用于 WXP 模型元数据与 TFS 操作；`2-data-platform-mcp` 自带独立 MCP Server 实现，按实际安装方式选择其一。

## 使用与维护

1. 本目录是项目内的技能资产源，不自动等于“已安装”。要在 Claude Code 中使用，需将对应技能目录安装到运行时加载的技能位置（例如用户级 `~/.claude/skills/<skill-name>/`），安装后重启会话。
2. 修改 `SKILL.md` 后同步更新对应 zip：只打包该技能目录本身，不要把 zip 打进 zip。
3. 配置模板中的 PAT、账号、token 均为占位符；真实凭据只放本地配置，不要提交到版本库。
4. 技能依赖：Python 3（`4`、`5`、`6` 的脚本）、Node.js 18+（`1`、`2` 的 JS）、以及内网 MCP 服务的访问权限。
