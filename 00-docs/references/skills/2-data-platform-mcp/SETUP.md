# Winning TFS 2018 MCP Server 安装配置指南

## 概述

Winning TFS 2018 MCP Server 是基于 MCP（Model Context Protocol）协议的服务，用于与公司 TFS 2018 服务器交互，提供工作项管理、代码仓库操作、Pull Request、TFVC、HDW 数据库等功能。

- **服务名称**: `winning-tfs-2018`
- **协议版本**: `2024-11-05`
- **传输方式**: stdio（标准输入输出）
- **运行环境**: Node.js 18+
- **外部依赖**: `pg` (PostgreSQL 客户端，用于 HDW 数据库连接)

## 前置条件

- Node.js 18+
- 公司内网访问权限（TFS 服务器: `http://tfs2018-web.winning.com.cn:8080/tfs`）
- TFS Personal Access Token（PAT）
- HDW PostgreSQL 数据库访问权限（可选，用于执行 SQL 脚本）

## 获取 PAT Token

1. 浏览器访问 `http://tfs2018-web.winning.com.cn:8080/tfs`
2. 点击右上角用户头像 → **Security**
3. 选择 **Personal access tokens** → **Add**
4. 填写 Token 名称，设置过期时间，勾选所需权限（建议 **Full access**）
5. 点击 **Create**，复制生成的 Token（仅显示一次，请妥善保存）

## 安装

克隆项目到本地：

```bash
git clone http://tfs2018-web.winning.com.cn:8080/tfs/WinCode/MCP/_git/winning-tfs-2018-mcp
```

安装依赖：

```bash
npm install
```

## MCP 客户端配置

### 配置模板

项目根目录提供 `mcp-config.template.json`，复制后修改路径和 Token 即可：

```json
{
  "mcpServers": {
    "winning-tfs-2018": {
      "command": "node",
      "args": ["/absolute/path/to/winning-tfs-2018-mcp/mcp-server.js"],
      "env": {
        "TFS_PAT": "<your-tfs-personal-access-token>",
        "TFS_DEFAULT_COLLECTION": "WINNING-6.0"
      }
    }
  }
}
```

### 环境变量说明

| 变量 | 必填 | 默认值 | 说明 |
|------|------|--------|------|
| `TFS_PAT` | 是 | - | TFS 个人访问令牌 |
| `TFS_DEFAULT_COLLECTION` | 否 | `WINNING-6.0` | 默认集合名称 |

### Claude Desktop 配置

编辑配置文件：

- **macOS**: `~/Library/Application Support/Claude/claude_desktop_config.json`
- **Windows**: `%APPDATA%\Claude\claude_desktop_config.json`

将模板内容填入，替换 `args` 路径和 `TFS_PAT` 值。

### VS Code 配置

在 `.vscode/settings.json` 或全局 settings.json 中添加：

```json
{
  "mcp": {
    "servers": {
      "winning-tfs-2018": {
        "command": "node",
        "args": ["/absolute/path/to/winning-tfs-2018-mcp/mcp-server.js"],
        "env": {
          "TFS_PAT": "<your-tfs-personal-access-token>",
          "TFS_DEFAULT_COLLECTION": "WINNING-6.0"
        }
      }
    }
  }
}
```

### Claude Code CLI 配置

```bash
claude mcp add winning-tfs-2018 node /absolute/path/to/winning-tfs-2018-mcp/mcp-server.js \
  -e TFS_PAT=<your-tfs-personal-access-token> \
  -e TFS_DEFAULT_COLLECTION=WINNING-6.0
```

## 工具列表（48 个）

### 工作项管理

| 工具 | 说明 |
|------|------|
| `tfs_get_work_item` | 获取单个工作项 |
| `tfs_get_work_items` | 批量获取工作项 |
| `tfs_search_work_items` | 搜索工作项（关键词） |
| `tfs_get_work_items_by_customer` | 按客户/医院名称查询需求 |
| `tfs_get_my_tasks` | 获取分配给我的任务 |
| `tfs_get_open_bugs` | 获取未关闭的 Bug |
| `tfs_get_recent_resolved` | 获取近期已解决的工作项 |
| `tfs_create_work_item` | 创建工作项（需求/任务/Bug） |
| `tfs_update_work_item` | 综合更新工作项（全字段） |
| `tfs_update_work_item_state` | 更新工作项状态 |
| `tfs_update_assigned_to` | 更新分配人 |
| `tfs_add_comment` | 添加评论 |
| `tfs_add_tags` | 添加标签 |
| `tfs_get_work_item_relations` | 获取工作项父子关系 |
| `tfs_get_work_item_commits` | 获取工作项关联的代码提交 |

### 查询

| 工具 | 说明 |
|------|------|
| `tfs_query_wiql` | 执行 WIQL 查询 |
| `tfs_run_saved_query` | 执行已保存的 TFS 查询 |

### 附件

| 工具 | 说明 |
|------|------|
| `tfs_list_attachments` | 列出工作项附件 |
| `tfs_download_attachments` | 下载工作项附件 |
| `tfs_upload_attachment` | 上传附件到工作项 |

### 项目与集合

| 工具 | 说明 |
|------|------|
| `tfs_get_projects` | 获取项目列表 |
| `tfs_get_collections` | 获取集合列表 |
| `tfs_set_collection` | 设置默认集合 |
| `tfs_get_current_collection` | 获取当前集合信息 |

### Git 仓库

| 工具 | 说明 |
|------|------|
| `tfs_get_repositories` | 获取仓库列表 |
| `tfs_get_commits` | 获取提交记录 |
| `tfs_check_commit_work_items` | 检查提交关联的工作项 |
| `tfs_list_branches` | 列出 Git 分支 |
| `tfs_get_branch` | 获取分支详情 |
| `tfs_get_branch_diffs` | 获取分支间差异提交 |

### Pull Request

| 工具 | 说明 |
|------|------|
| `tfs_get_pull_request` | 获取 PR 详情 |
| `tfs_get_pull_request_commits` | 获取 PR 的提交记录 |
| `tfs_create_pr` | 创建 Pull Request |
| `tfs_list_prs` | 列出 Pull Requests |
| `tfs_get_pr_diffs` | 获取 PR 代码变更列表 |
| `tfs_get_pr_workitems` | 获取 PR 关联的工作项 |
| `tfs_add_pr_comment` | 添加 PR 评论 |

### TFVC

| 工具 | 说明 |
|------|------|
| `tfs_list_tfvc_items` | 列出 TFVC 路径内容 |
| `tfs_get_tfvc_item` | 获取 TFVC 项元数据 |
| `tfs_get_tfvc_file` | 获取 TFVC 文件内容 |
| `tfs_list_tfvc_changesets` | 列出 TFVC 变更集 |
| `tfs_get_tfvc_changeset` | 获取变更集详情 |
| `tfs_get_tfvc_changeset_changes` | 获取变更集的文件变更 |
| `tfs_list_tfvc_branches` | 列出 TFVC 分支 |

### HDW 数据库与脚本执行

| 工具 | 说明 |
|------|------|
| `tfs_get_work_item_tfvc_changesets` | 获取工作项关联的 TFVC 变更集列表 |
| `tfs_get_changeset_scripts` | 获取变更集中的 SQL 脚本文件 |
| `tfs_get_work_item_scripts` | 获取工作项的所有 SQL 脚本（从变更集） |
| `tfs_execute_work_item_scripts` | 执行工作项的 SQL 脚本在 HDW 数据库 |
| `tfs_execute_hdw_query` | 在 HDW 执行单条 SQL 查询 |
| `tfs_execute_hdw_batch` | 在 HDW 批量执行 SQL 语句 |
| `tfs_init_hdw_pool` | 初始化 HDW 数据库连接池 |

### 系统配置

| 工具 | 说明 |
|------|------|
| `tfs_update_token` | 更新 PAT 令牌（会话有效） |

## 可用集合（23 个）

| 集合名称 | 说明 |
|----------|------|
| `DefaultCollection` | 默认集合 |
| `WINNING-6.0` | 主集合（默认） |
| `WinCode` | WinCode 项目集合 |
| `PubTech` | 公共技术集合 |
| `QuickShare` | 快速共享集合 |
| `WN_AILab` | AI 实验室集合 |
| `WN_CQ` | 重庆集合 |
| `WN_DataHis` | 数据历史集合 |
| `WN_Data_Platform` | 数据平台集合 |
| `WN_Design` | 设计集合 |
| `WN_DrugsKB` | 药品知识库集合 |
| `WN_HIS` | HIS 产品集合 |
| `WN_HLW` | 互联网医疗集合 |
| `WN_HS` | HS 集合 |
| `WN_IT` | IT 集合 |
| `WN_Internet` | 互联网集合 |
| `WN_PH-Platform` | 公共卫生平台集合 |
| `WN_PlanningCenter` | 规划中心集合 |
| `WN_Project` | 项目管理集合 |
| `WN_SX` | SX 业务集合 |
| `WN_TECH` | 技术平台集合 |
| `WN_TJ` | 天津集合 |
| `WN_ToolDept` | 工具部门集合 |
| `WN_ZT` | 中台集合 |

## 验证安装

配置完成后，重启 MCP 客户端，在对话中尝试：

```
请获取当前 TFS 集合信息
```

或：

```
列出 TFS 中我的任务
```

## 常见问题

### 连接失败

- 确认能访问 `http://tfs2018-web.winning.com.cn:8080/tfs`
- 检查是否在公司内网或已连接 VPN

### PAT 无效

- 确认 Token 未过期
- 确认 Token 权限足够
- 重新生成 Token 并更新配置

### 集合不存在

- 使用 `tfs_get_collections` 工具查看所有可用集合
- 确认集合名称拼写正确（区分大小写）

## HDW 数据库配置

### 默认配置

HDW 数据库连接默认使用 `HDW-connect/db_config.json` 配置文件。如果该文件存在，将自动读取以下配置：

```json
{
  "host": "172.16.7.163",
  "port": 5436,
  "database": "HOSPITAL_HDW_GA2601",
  "user": "hdw60",
  "password": "Winning@123_Wn",
  "schema": "public"
}
```

### 自定义配置

使用 `tfs_init_hdw_pool` 工具可以自定义数据库连接：

```json
{
  "host": "your-hdw-host",
  "port": 5436,
  "database": "your-database",
  "user": "your-username",
  "password": "your-password"
}
```

### 使用示例

**1. 获取工作项的 SQL 脚本**

```
获取需求 12345 的所有 SQL 脚本文件
```

**2. 预览脚本内容（不执行）**

```
预览任务 12345 的 SQL 脚本内容，dryRun 模式
```

**3. 执行脚本在 HDW 数据库**

```
执行需求 12345 的 SQL 脚本在 HDW 数据库，使用事务
```

**4. 直接执行 SQL 查询**

```
在 HDW 数据库执行查询：SELECT * FROM blood_type LIMIT 10
```

### 注意事项

- HDW 数据库为 Greenplum (PostgreSQL 9.4 兼容)
- 执行脚本时建议使用事务（useTransaction=true）
- 使用 dryRun 模式可先预览脚本内容，确认后再执行
- 脚本执行出错时会自动回滚事务（如果使用事务）
