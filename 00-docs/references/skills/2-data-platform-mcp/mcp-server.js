#!/usr/bin/env node

/**
 * TFS MCP Server (Built-in)
 *
 * 内置 TFS 2018 MCP 服务,提供工作项查询、更新等功能
 * PAT Token 从 WinCode 加密存储中读取,无需额外配置
 *
 * 工具列表:
 * - tfs_get_work_item: 获取单个工作项
 * - tfs_get_work_items: 批量获取工作项
 * - tfs_search_work_items: 搜索工作项
 * - tfs_get_my_tasks: 获取我的任务
 * - tfs_get_open_bugs: 获取未关闭的 Bug
 * - tfs_get_recent_resolved: 获取近期已解决的工作项
 * - tfs_update_work_item: 综合更新工作项（支持全字段、标签、需求分析）
 * - tfs_update_work_item_state: 更新工作项状态（自动填充日期字段）
 * - tfs_update_assigned_to: 更新分配人
 * - tfs_add_comment: 添加评论
 * - tfs_create_work_item: 创建工作项（需求/任务/Bug）
 * - tfs_add_tags: 给工作项添加标签（支持 AI 标签和自由格式标签）
 * - tfs_query_wiql: 执行 WIQL 查询
 * - tfs_run_saved_query: 执行已保存的 TFS 查询
 * - tfs_list_attachments: 列出工作项附件
 * - tfs_download_attachments: 下载工作项附件
 * - tfs_upload_attachment: 上传附件到工作项
 * - tfs_get_projects: 获取项目列表
 * - tfs_get_collections: 获取集合列表
 * - tfs_set_collection: 设置默认集合
 * - tfs_get_current_collection: 获取当前集合信息
 * - tfs_get_repositories: 获取仓库列表
 * - tfs_get_commits: 获取提交记录
 * - tfs_list_branches: 列出 Git 分支
 * - tfs_get_branch: 获取分支详情
 * - tfs_get_branch_diffs: 获取分支间差异提交
 * - tfs_check_commit_work_items: 检查提交关联的工作项
 * - tfs_get_work_items_by_customer: 按客户名称查询需求
 * - tfs_get_work_item_relations: 获取工作项父子关系
 * - tfs_get_work_item_commits: 获取工作项关联的代码提交
 * - tfs_get_pull_request: 获取 Pull Request 详情
 * - tfs_get_pull_request_commits: 获取 PR 的提交记录
 * - tfs_create_pr: 创建 Pull Request
 * - tfs_list_prs: 列出 Pull Requests
 * - tfs_get_pr_diffs: 获取 PR 代码变更列表
 * - tfs_get_pr_workitems: 获取 PR 关联的工作项
 * - tfs_add_pr_comment: 添加 PR 评论
 * - tfs_list_tfvc_items: 列出 TFVC 路径内容
 * - tfs_get_tfvc_item: 获取 TFVC 项元数据
 * - tfs_get_tfvc_file: 获取 TFVC 文件内容
 * - tfs_list_tfvc_changesets: 列出 TFVC 变更集
 * - tfs_get_tfvc_changeset: 获取变更集详情
 * - tfs_get_tfvc_changeset_changes: 获取变更集的文件变更
 * - tfs_list_tfvc_branches: 列出 TFVC 分支
 * - tfs_update_token: 更新 PAT 令牌
 */

const readline = require('readline');

const { COLLECTIONS } = require('./tfs-constants');
const tfsApi = require('./tfs-api');
const {
  comprehensiveUpdateWorkItem,
  createWorkItemWithValidation,
  AI_TAGS_DESCRIPTION,
  addTagsToWorkItem,
  updateDescriptionFromFile,
  changeWorkItemState,
} = require('./tfs-update');

// ============ MCP 工具定义 ============

const tools = [
  {
    name: 'tfs_get_work_item',
    description: `获取单个 TFS 工作项详情。

触发条件: 用户提到 "工作项/需求/bug/任务/issue" + 数字ID
示例: "查询工作项 135557"、"查看 bug 11111"

返回字段: ID、标题、状态、类型、分配人、项目、描述、优先级、标签、自定义字段等

===== 业务流程（重要）=====

场景1: 用户查询"需求 XXXXX"
1. 先调用本工具获取需求详情
2. 调用 tfs_get_work_item_relations(id, 'children') 获取子任务/Bug 及关联需求（Winning.RelatedRequirements-Forward）
3. 对每个子项调用 tfs_get_work_item_commits 获取代码提交
4. 汇总输出: 需求信息 + 子项层级 + 关联需求 + 代码变更

场景2: 用户查询"任务/Bug XXXXX"
1. 先调用本工具获取工作项详情
2. 调用 tfs_get_work_item_relations(id, 'parent') 追溯父需求
3. 调用 tfs_get_work_item_relations(parentId, 'children') 获取所有同级项
4. 展示完整层级关系

===== 自定义字段 =====
- Winning.Demand.Analysis: 需求分析内容
- System.Description: 描述
- Microsoft.VSTS.Common.Priority: 优先级`,
    inputSchema: {
      type: 'object',
      properties: {
        id: { type: 'number', description: '工作项 ID' },
      },
      required: ['id'],
    },
  },
  {
    name: 'tfs_get_work_item_revisions',
    description: `获取工作项的修订历史记录。

用途：检测工作项是否有转派记录、查看状态变更历史等场景。

返回信息：
- revisionCount: 修订次数
- revisions: 每次修订的简要信息（修订号、时间、操作人、状态、指派人）
- hasAssignmentChange: 是否有转派记录（AssignedTo 变更）

典型用途：
- 软质质检时判断是否已有转派记录，跳过质检
- 分析工作项处理流程
- 查找特定状态变更的时间点`,
    inputSchema: {
      type: 'object',
      properties: {
        workItemId: { type: 'number', description: '工作项 ID' },
        collection: { type: 'string', description: '集合名称（可选，不指定时使用当前集合）' },
      },
      required: ['workItemId'],
    },
  },
  {
    name: 'tfs_get_work_item_revision',
    description: `获取工作项特定修订版本的详情，包含评论内容。
用途：查看某次修订的具体评论（System.History）`,
    inputSchema: {
      type: 'object',
      properties: {
        workItemId: { type: 'number', description: '工作项 ID' },
        revNumber: { type: 'number', description: '修订版本号' },
      },
      required: ['workItemId', 'revNumber'],
    },
  },
  {
    name: 'tfs_get_work_items',
    description: `批量获取 TFS 工作项详情。
用途: 一次获取多个工作项的信息`,
    inputSchema: {
      type: 'object',
      properties: {
        ids: { type: 'array', items: { type: 'number' }, description: '工作项 ID 列表' },
      },
      required: ['ids'],
    },
  },
  {
    name: 'tfs_search_work_items',
    description: `搜索 TFS 工作项。
触发: 用户想搜索包含特定关键词的工作项
示例: "搜索登录相关的工作项"、"查找包含'接口'的需求"、"最近一周修改的登录相关需求"

支持按工作项类型（type）、时间范围筛选（changedAfter/changedBefore）和限制返回数量（top）`,
    inputSchema: {
      type: 'object',
      properties: {
        keyword: { type: 'string', description: '搜索关键词' },
        project: { type: 'string', description: '项目名称 (可选)' },
        changedAfter: { type: 'string', description: '最后修改时间之后 (YYYY-MM-DD，如 "2026-01-01")' },
        changedBefore: { type: 'string', description: '最后修改时间之前 (YYYY-MM-DD，如 "2026-03-31")' },
        top: { type: 'number', description: '返回数量限制 (不传则不限)' },
        type: { type: 'string', description: '工作项类型过滤 (requirement=需求, task=任务, bug=Bug)' },
      },
      required: ['keyword'],
    },
  },
  {
    name: 'tfs_get_work_items_by_customer',
    description: `按客户名称查询需求并自动导出为 CSV 文件。

触发: 用户说 "查一下XXX医院的需求"、"XXX医院有什么需求"、"按客户查询需求"

工作项类型: 仅查询"需求"(System.WorkItemType = '需求')。如需查询任务或Bug，请使用 tfs_search_work_items 或 tfs_get_open_bugs。

工作方式:
1. 自动遍历所有 TFS 集合查询匹配的需求
2. 将全部结果写入 CSV 文件（UTF-8 BOM 编码，Excel 直接打开不乱码）
3. 返回文件路径和统计摘要（不是数据列表）

客户名称字段: Winning.Custom.Name（支持模糊匹配）

状态筛选:
- stateIn: 要包含的状态列表
- excludeStates: 要排除的状态列表
- 默认: 排除 Closed 状态

时间范围筛选:
- changedAfter: 最后修改时间之后 (如 "2026-01-01")
- changedBefore: 最后修改时间之前 (如 "2026-03-31")

使用场景:
- "查复旦大学附属妇产科医院的需求" → 默认排除 Closed，生成 CSV
- "查所有需求包括已关闭" → 设置 excludeStates 为空数组
- "查最近一个月的需求" → 设置 changedAfter

返回: { file: 文件路径, totalCount: 总条数, collectionCounts: 各集合分布, customerName: 客户名称 }`,
    inputSchema: {
      type: 'object',
      properties: {
        customerName: { type: 'string', description: '客户/医院名称（支持模糊匹配）' },
        stateIn: {
          type: 'array',
          items: { type: 'string' },
          description: '要包含的状态列表 (不设置则默认排除 Closed)',
        },
        excludeStates: {
          type: 'array',
          items: { type: 'string' },
          description: '要排除的状态列表 (默认排除 Closed)',
        },
        changedAfter: {
          type: 'string',
          description: '最后修改时间之后 (ISO 日期格式，如 "2026-01-01")',
        },
        changedBefore: {
          type: 'string',
          description: '最后修改时间之前 (ISO 日期格式，如 "2026-03-31")',
        },
        outputDir: {
          type: 'string',
          description: 'CSV 文件输出目录 (默认为当前项目目录)',
        },
        top: { type: 'number', description: '返回数量限制 (不传则不限)' },
      },
      required: ['customerName'],
    },
  },
  {
    name: 'tfs_get_my_tasks',
    description: `获取分配给我的未完成任务。
触发: 用户问 "我的任务"、"我有什么待办"、"最近一周分配给我的任务"

支持按时间范围筛选（changedAfter/changedBefore）和限制返回数量（top）`,
    inputSchema: {
      type: 'object',
      properties: {
        project: { type: 'string', description: '项目名称 (可选)' },
        changedAfter: { type: 'string', description: '最后修改时间之后 (YYYY-MM-DD，如 "2026-01-01")' },
        changedBefore: { type: 'string', description: '最后修改时间之前 (YYYY-MM-DD，如 "2026-03-31")' },
        top: { type: 'number', description: '返回数量限制 (不传则不限)' },
      },
    },
  },
  {
    name: 'tfs_get_open_bugs',
    description: `获取未关闭的 Bug 列表。
触发: 用户问 "有哪些未关闭的 bug"、"查看 bug 列表"、"最近一个月新增的 bug"

支持按时间范围筛选（changedAfter/changedBefore）和限制返回数量（top）`,
    inputSchema: {
      type: 'object',
      properties: {
        project: { type: 'string', description: '项目名称 (可选)' },
        changedAfter: { type: 'string', description: '最后修改时间之后 (YYYY-MM-DD，如 "2026-01-01")' },
        changedBefore: { type: 'string', description: '最后修改时间之前 (YYYY-MM-DD，如 "2026-03-31")' },
        top: { type: 'number', description: '返回数量限制 (不传则不限)' },
      },
    },
  },
  {
    name: 'tfs_get_recent_resolved',
    description: `获取近期已解决的工作项。
触发: 用户问 "最近解决了什么"、"上周完成了什么"

支持限制返回数量（top）`,
    inputSchema: {
      type: 'object',
      properties: {
        days: { type: 'number', description: '最近几天 (默认 7)' },
        project: { type: 'string', description: '项目名称 (可选)' },
        top: { type: 'number', description: '返回数量限制 (不传则不限)' },
      },
    },
  },
  {
    name: 'tfs_update_work_item',
    description: `综合更新 TFS 工作项。支持一次性更新多个字段，根据工作项类型自动验证。

触发场景:
- "更新工作项 XXXXX 的标题为 YYY"
- "给需求 XXXXX 添加 AI-ANALYSIS 标签"
- "把任务 XXXXX 优先级改为 1 并分配给 XXX"
- "更新 Bug XXXXX 的描述并添加 AI-BUG-FIX 标签"

⚠️ 重要：如果用户要求将某个本地文件的内容更新到说明字段，必须使用 tfs_update_description_from_file 工具（传 id + filePath），不要使用本工具的 description 参数传递大段文本。

支持的更新字段（均为可选，只传需要修改的字段）：
- title: 标题（空字符串会被忽略）
- description: 描述/详细说明（⚠️ 如果内容来自本地文件，禁止使用此参数，必须改用 tfs_update_description_from_file 工具。仅当描述内容是几句短文本时才用此参数）
- priority: 优先级 (1=最高 2=高 3=中 4=低)
- assignedTo: 分配人
- state: 状态 (New/Active/Resolved/Closed)
- tags: 标签数组（追加模式，不会删除已有标签）。支持 AI 标签和自由格式标签
- requirementAnalysis: 需求分析内容（仅 需求 类型支持，纯文本会自动转为 HTML）
- comment: 伴随更新的评论
- cmmiComments: CMMI 注释字段内容
- cmmiCommentsAppend: 设置为 true 时追加到现有 Comments，false 时替换
- knowledgeBase: 录入知识库（布尔值："是" 或 "否"）


${AI_TAGS_DESCRIPTION}

===== 注意事项 =====
- 标签为追加模式：只添加新标签，不删除已有标签
- AI 标签和自由格式标签均可添加到任何类型的工作项
- requirementAnalysis 仅需求类型可用
- cmmiComments 用于更新 CMMI 注释字段
- cmmiCommentsAppend=true 时追加内容到现有 Comments 字段，否则替换整个字段
- 空字符串字段会被忽略（不会清空数据）`,
    inputSchema: {
      type: 'object',
      properties: {
        id: { type: 'number', description: '工作项 ID' },
        title: { type: 'string', description: '标题' },
        description: { type: 'string', description: '描述（支持 HTML）' },
        priority: { type: 'number', description: '优先级 (1-4)' },
        assignedTo: { type: 'string', description: '分配人' },
        state: { type: 'string', description: '状态 (New/Active/Resolved/Closed)' },
        tags: {
          type: 'array',
          items: { type: 'string' },
          description: '要追加的标签列表（支持 AI 标签和自由格式标签，保留已有标签）',
        },
        requirementAnalysis: {
          type: 'string',
          description: '需求分析内容（仅 需求 类型，纯文本自动转 HTML）',
        },
comment: { type: 'string', description: '伴随此次更新的评论' },
        finishDate: { type: 'string', description: '完成日期（ISO 8601 格式，如 2026-05-25T23:59:59Z）。WN_HIS 等集合关闭工作项时需要填写' },
        cmmiComments: { type: 'string', description: 'CMMI 注释字段（Microsoft.VSTS.CMMI.Comments），追加审核信息等' },
        cmmiCommentsAppend: { type: 'boolean', description: '设置为 true 时追加到现有 Comments 内容， false 时替换整个字段' },
        knowledgeBase: { type: 'string', description: '录入知识库，布尔值："是" 或 "否"（对应 Microsoft.VSTS.CMMI.KnowledgeBase）' },
      },
      required: ['id'],
    },
  },
  {
    name: 'tfs_update_description_from_file',
    description: `从本地文件读取内容，更新到 TFS 工作项的说明（description）字段。

触发场景（当用户提到"把文件内容更新到说明"时优先使用此工具，避免大文件走 LLM 推理）：
- "将桌面上的 xxx.html 更新到任务 1602813 的说明中"
- "用 xxx.md 的内容替换工作项 12345 的描述"
- "把文件内容写入需求说明"

优势：直接在服务端读取文件并 PATCH，大文件不经过 LLM 推理，速度快数倍。`,
    inputSchema: {
      type: 'object',
      properties: {
        id: { type: 'number', description: '工作项 ID' },
        filePath: {
          type: 'string',
          description: '本地文件路径（支持 ~ 和相对路径），文件内容将作为说明字段的值（支持 HTML）',
        },
      },
      required: ['id', 'filePath'],
    },
  },
  {
    name: 'tfs_create_work_item',
    description: `在 TFS 中创建新的工作项（需求/任务/Bug）。

触发场景:
- "创建一个需求：XXX功能"
- "给我建一个 Bug：XXX问题"
- "新建任务：实现XXX"

必填参数:
- workItemType: 工作项类型 (requirement=需求, task=任务, bug=Bug)
- title: 标题
- project: 所属 TFS 项目名称

可选参数:
- description: 描述（支持 HTML）
- priority: 优先级 (1=最高 2=高 3=中 4=低)
- assignedTo: 分配人
- parentWorkItemId: 父工作项 ID（创建时建立父子关系，如任务挂在需求下）
- tags: 标签列表（AI 标签和自由格式标签均可）
- requirementAnalysis: 需求分析（仅 requirement 类型，纯文本自动转 HTML）
- customerName: 客户名称（仅 requirement 类型，对应 Winning.Custom.Name 字段）
- productName: 产品名称（仅 requirement 类型，对应 Winning.Product.Name 字段）
- severity: 严重程度（仅 Bug 类型）
- discipline: 专业字段（仅 task 类型，如 "测试"、"开发"，对应 Microsoft.VSTS.Common.Discipline）
- comment: 创建时的评论/备注

${AI_TAGS_DESCRIPTION}`,
    inputSchema: {
      type: 'object',
      properties: {
        workItemType: {
          type: 'string',
          description: '工作项类型: requirement(需求), task(任务), bug(Bug)',
        },
        title: { type: 'string', description: '标题' },
        project: { type: 'string', description: '所属 TFS 项目名称（如 WiNEX-Outpatient）' },
        description: { type: 'string', description: '描述（支持 HTML）' },
        priority: { type: 'number', description: '优先级 (1-4)' },
        assignedTo: { type: 'string', description: '分配人' },
        tags: {
          type: 'array',
          items: { type: 'string' },
          description: 'AI 标签列表',
        },
        requirementAnalysis: {
          type: 'string',
          description: '需求分析内容（仅 requirement 类型）',
        },
        customerName: {
          type: 'string',
          description: '客户名称（仅 requirement 类型）',
        },
        productName: {
          type: 'string',
          description: '产品名称（仅 requirement 类型，对应 Winning.Product.Name）',
        },
        severity: {
          type: 'string',
          description: '严重程度（仅 Bug 类型，如 1-严重、2-高、3-中、4-低）',
        },
        discipline: {
          type: 'string',
          description: '专业字段（仅 task 类型，如 测试、开发）',
        },
        comment: { type: 'string', description: '创建时的评论' },
        parentWorkItemId: { type: 'number', description: '父工作项 ID（创建时建立父子关系）' },
      },
      required: ['workItemType', 'title', 'project'],
    },
  },
  {
    name: 'tfs_update_work_item_state',
    description: `更新工作项状态。
触发: 用户说 "关闭工作项xxx"、"把xxx标记为已完成"
常用状态: New, Active, Resolved, Closed`,
    inputSchema: {
      type: 'object',
      properties: {
        id: { type: 'number', description: '工作项 ID' },
        state: { type: 'string', description: '新状态 (New/Active/Resolved/Closed)' },
        comment: { type: 'string', description: '评论 (可选)' },
      },
      required: ['id', 'state'],
    },
  },
  {
    name: 'tfs_update_assigned_to',
    description: `更新工作项分配人。
触发: 用户说 "把xxx分配给xxx"、"转派工作项"`,
    inputSchema: {
      type: 'object',
      properties: {
        id: { type: 'number', description: '工作项 ID' },
        assignedTo: { type: 'string', description: '分配给 (用户名)' },
        comment: { type: 'string', description: '评论 (可选)' },
      },
      required: ['id', 'assignedTo'],
    },
  },
  {
    name: 'tfs_add_comment',
    description: `添加工作项评论。
触发: 用户说 "给xxx加个评论"、"备注一下"`,
    inputSchema: {
      type: 'object',
      properties: {
        id: { type: 'number', description: '工作项 ID' },
        comment: { type: 'string', description: '评论内容' },
      },
      required: ['id', 'comment'],
    },
  },
  {
    name: 'tfs_add_tags',
    description: `给工作项添加标签。标签以追加方式添加，不会删除已有标签。

触发场景:
- "给需求 XXXXX 加个标签"
- "给任务 12345 打上 前端 标签"
- "给 Bug 标记为 紧急"

标签规则:
- 支持任意自由格式标签（如：前端、紧急、V2.0、客户定制）
- AI 标签（AI- 前缀）和自由格式标签均可添加到任何类型的工作项`,
    inputSchema: {
      type: 'object',
      properties: {
        id: { type: 'number', description: '工作项 ID' },
        tags: {
          description: '要添加的标签。多个标签用分号分隔（如 "前端;紧急"），也接受数组',
          oneOf: [
            { type: 'string', description: '分号分隔的标签字符串' },
            { type: 'array', items: { type: 'string' }, description: '标签数组' },
          ],
        },
      },
      required: ['id', 'tags'],
    },
  },
  {
    name: 'tfs_get_field_allowed_values',
    description: `获取 TFS 工作项类型字段的允许值（下拉选项）。
触发: 用户想查看某个字段有哪些可选值，如"产品名称有哪些选项"

建议提供 project 参数以获取更准确的结果。`,
    inputSchema: {
      type: 'object',
      properties: {
        workItemType: { type: 'string', description: 'TFS 工作项类型名称（如 "需求"、"Bug"、"任务"）' },
        fieldName: { type: 'string', description: 'TFS 字段引用名（如 "Winning.Product.Name"）' },
        project: { type: 'string', description: '项目名称（建议提供，如 "WiNEX-Outpatient"）' },
      },
      required: ['workItemType', 'fieldName'],
    },
  },
  {
    name: 'tfs_query_wiql',
    description: `执行 WIQL (Work Item Query Language) 查询。
用途: 自定义复杂查询条件，支持 WIQL 语法
支持两种 FROM:
- FROM WorkItems: 标准查询，返回匹配的工作项列表
- FROM workitemLinks: 链接查询，返回结果中每个 item 会附带 relations 字段(source/target/linkType)`,
    inputSchema: {
      type: 'object',
      properties: {
        query: { type: 'string', description: 'WIQL 查询语句' },
        project: { type: 'string', description: '项目名称 (可选)' },
      },
      required: ['query'],
    },
  },
  {
    name: 'tfs_run_saved_query',
    description: `执行已保存的 TFS 查询，结果直接写入本地 JSON 文件，不经过 LLM。

工作方式:
1. 执行查询获取所有工作项
2. 将完整结果写入 JSON 文件
3. 返回文件路径、总数和前 5 条预览

适用场景: 查询结果较大（>50 条），避免超过 LLM token 限制。
对于少量结果，可使用 tfs_query_wiql 直接返回。`,
    inputSchema: {
      type: 'object',
      properties: {
        queryId: { type: 'string', description: '已保存查询的 GUID' },
        project: { type: 'string', description: '项目名称（必填，TFS 2018 要求）' },
      },
      required: ['queryId', 'project'],
    },
  },
  {
    name: 'tfs_list_attachments',
    description: `列出工作项的附件列表。`,
    inputSchema: {
      type: 'object',
      properties: {
        id: { type: 'number', description: '工作项 ID' },
      },
      required: ['id'],
    },
  },
  {
    name: 'tfs_download_attachments',
    description: `下载工作项的所有附件到本地目录。
触发: 用户说 "下载工作项的附件"、"导出 PRD"`,
    inputSchema: {
      type: 'object',
      properties: {
        id: { type: 'number', description: '工作项 ID' },
        targetDir: { type: 'string', description: '下载目标目录 (默认: ./PRD/{id})' },
      },
      required: ['id'],
    },
  },
  {
    name: 'tfs_upload_attachment',
    description: `上传文件作为工作项附件。同名附件会被替换。`,
    inputSchema: {
      type: 'object',
      properties: {
        id: { type: 'number', description: '工作项 ID' },
        filePath: { type: 'string', description: '要上传的文件路径' },
        fileName: { type: 'string', description: '附件文件名 (可选，默认取文件名)' },
        comment: { type: 'string', description: '附件备注 (可选)' },
      },
      required: ['id', 'filePath'],
    },
  },
  {
    name: 'tfs_get_projects',
    description: `获取 TFS 项目列表。
用途: 查看有哪些可用的项目`,
    inputSchema: { type: 'object', properties: {} },
  },
  {
    name: 'tfs_get_collections',
    description: `获取 TFS 集合列表。
可用集合: WINNING-6.0(主集合), WN_PH-Platform(公共卫生), WN_TECH(技术平台), wn_his(HIS产品)
用途: 查看或切换集合`,
    inputSchema: { type: 'object', properties: {} },
  },
  {
    name: 'tfs_set_collection',
    description: `设置默认集合。
触发: 用户说 "切换到xxx集合"、"用公共卫生平台集合"
可用集合: WINNING-6.0, WN_PH-Platform, WN_TECH, wn_his`,
    inputSchema: {
      type: 'object',
      properties: {
        name: { type: 'string', description: '集合名称' },
      },
      required: ['name'],
    },
  },
  {
    name: 'tfs_get_repositories',
    description: `获取 Git 仓库列表。
用途: 查看项目下的 Git 仓库`,
    inputSchema: {
      type: 'object',
      properties: {
        project: { type: 'string', description: '项目名称 (可选)' },
      },
    },
  },
  {
    name: 'tfs_get_commits',
    description: `获取提交记录。
触发: 用户问 "最近的提交"、"查看提交历史"、"最近一个月的提交"

支持按时间范围筛选（fromDate/toDate）和限制返回数量（top，默认 20）`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID' },
        top: { type: 'number', description: '返回数量 (默认 20)' },
        fromDate: { type: 'string', description: '起始日期 (YYYY-MM-DD，如 "2026-01-01")' },
        toDate: { type: 'string', description: '结束日期 (YYYY-MM-DD，如 "2026-03-31")' },
        project: { type: 'string', description: '项目名称 (可选，缩小查询范围)' },
      },
      required: ['repositoryId'],
    },
  },
  {
    name: 'tfs_check_commit_work_items',
    description: `检查提交关联的工作项。
用途: 查看某个提交关联了哪些工作项`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID' },
        commitId: { type: 'string', description: '提交 ID' },
        project: { type: 'string', description: '项目名称 (可选，缩小查询范围)' },
      },
      required: ['repositoryId', 'commitId'],
    },
  },
  {
    name: 'tfs_list_branches',
    description: `列出 Git 仓库的分支列表。支持限制返回数量（top）`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID' },
        project: { type: 'string', description: '项目名称' },
        top: { type: 'number', description: '返回数量限制 (不传则不限)' },
      },
      required: ['repositoryId', 'project'],
    },
  },
  {
    name: 'tfs_get_branch',
    description: `获取 Git 分支详情。`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID' },
        project: { type: 'string', description: '项目名称' },
        branchName: { type: 'string', description: '分支名称' },
      },
      required: ['repositoryId', 'project', 'branchName'],
    },
  },
  {
    name: 'tfs_get_branch_diffs',
    description: `获取两个 Git 分支之间的差异提交列表。`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID' },
        project: { type: 'string', description: '项目名称' },
        baseBranch: { type: 'string', description: '基准分支名称' },
        targetBranch: { type: 'string', description: '目标分支名称' },
        top: { type: 'number', description: '返回数量 (默认 100)' },
      },
      required: ['repositoryId', 'project', 'baseBranch', 'targetBranch'],
    },
  },
  {
    name: 'tfs_get_work_item_relations',
    description: `获取工作项的关联关系（父子层级 + 关联需求）。
用途:
- 查询需求的子任务/Bug
- 查询任务/Bug 的父需求
- 查询需求的关联需求（Winning.RelatedRequirements-Forward）
- 构建工作项层级关系树

参数:
- id: 工作项 ID
- direction: 'parent'(向上查父项) | 'children'(向下查子项及关联需求) | 'all'(全部，默认)

返回结果中 type 字段:
- 'parent': 父项（Hierarchy-Reverse）
- 'child': 子项（Hierarchy-Forward）
- 'related-requirement': 关联需求（Winning.RelatedRequirements-Forward）
- 'attachment': 附件（AttachedFile），含 name 和 size 字段

业务场景:
1. 用户说 "需求 XXXXX" 时，应先用 direction='children' 获取所有子任务、Bug 和关联需求
2. 用户说 "任务/Bug XXXXX" 时，应先用 direction='parent' 追溯父需求`,
    inputSchema: {
      type: 'object',
      properties: {
        id: { type: 'number', description: '工作项 ID' },
        direction: {
          type: 'string',
          enum: ['parent', 'children', 'all'],
          description: '关系方向: parent(父项), children(子项), all(全部)',
        },
      },
      required: ['id'],
    },
  },
  {
    name: 'tfs_get_work_item_commits',
    description: `获取工作项关联的代码提交（包括子工作项的提交）。

用途: 分析工作项的代码变更

参数:
- workItemId: 工作项 ID
- top: 每个仓库最多搜索的提交数 (默认 100)
- includeChildren: 是否包含子工作项的提交 (默认 true)
  - 对于需求/用户故事，会自动获取所有子任务和 Bug 的提交
  - 对于任务/Bug，此参数无效果

返回:
- 关联的提交列表，按工作项分组
- 子工作项信息（如果 includeChildren=true）

业务场景:
1. 分析需求实现情况：设置 includeChildren=true 获取需求+所有子项的代码提交
2. 代码审查：查看某个 Bug 修复涉及哪些代码变更`,
    inputSchema: {
      type: 'object',
      properties: {
        workItemId: { type: 'number', description: '工作项 ID' },
        top: { type: 'number', description: '每个仓库最多搜索的提交数 (默认 100)' },
        includeChildren: { type: 'boolean', description: '是否包含子工作项的提交 (默认 true)' },
      },
      required: ['workItemId'],
    },
  },
  {
    name: 'tfs_get_pull_request',
    description: `获取 Pull Request 详情。

用途: 查看代码合并请求的详细信息

参数:
- repositoryId: 仓库 ID（可选，如果从工作项关联查询则不需要）
- pullRequestId: PR ID

返回信息:
- PR 标题、描述、状态
- 源分支、目标分支
- 作者、评审人
- 创建时间、完成时间
- 合并提交信息
- 关联的工作项`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID（可选）' },
        pullRequestId: { type: 'number', description: 'Pull Request ID' },
        project: { type: 'string', description: '项目名称 (可选，缩小查询范围)' },
      },
      required: ['pullRequestId'],
    },
  },
  {
    name: 'tfs_get_pull_request_commits',
    description: `获取 Pull Request 包含的所有提交记录。

用途: 查看 PR 中包含的代码变更

参数:
- repositoryId: 仓库 ID（可选）
- pullRequestId: PR ID

返回信息:
- 提交列表（commitId、消息、作者、时间）

支持限制返回数量（top）`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID（可选）' },
        pullRequestId: { type: 'number', description: 'Pull Request ID' },
        top: { type: 'number', description: '返回数量限制 (不传则不限)' },
        project: { type: 'string', description: '项目名称 (可选，缩小查询范围)' },
      },
      required: ['pullRequestId'],
    },
  },
  {
    name: 'tfs_create_pr',
    description: `创建 Pull Request。`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID' },
        project: { type: 'string', description: '项目名称' },
        sourceRefName: { type: 'string', description: '源分支名称' },
        targetRefName: { type: 'string', description: '目标分支名称' },
        title: { type: 'string', description: 'PR 标题' },
        description: { type: 'string', description: 'PR 描述 (可选)' },
      },
      required: ['repositoryId', 'project', 'sourceRefName', 'targetRefName', 'title'],
    },
  },
  {
    name: 'tfs_list_prs',
    description: `列出 Pull Requests。可指定仓库或跨所有仓库查询。`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID (可选，不填则查询所有仓库)' },
        project: { type: 'string', description: '项目名称' },
        status: {
          type: 'string',
          description: 'PR 状态: active/abandoned/completed (默认 active)',
          enum: ['active', 'abandoned', 'completed'],
        },
        top: { type: 'number', description: '返回数量 (默认 20)' },
      },
    },
  },
  {
    name: 'tfs_get_pr_diffs',
    description: `获取 Pull Request 的代码变更列表。`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID' },
        project: { type: 'string', description: '项目名称' },
        pullRequestId: { type: 'number', description: 'PR ID' },
        top: { type: 'number', description: '返回数量 (默认 100)' },
      },
      required: ['repositoryId', 'project', 'pullRequestId'],
    },
  },
  {
    name: 'tfs_get_pr_workitems',
    description: `获取 Pull Request 关联的工作项列表。支持限制返回数量（top）`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID' },
        project: { type: 'string', description: '项目名称' },
        pullRequestId: { type: 'number', description: 'PR ID' },
        top: { type: 'number', description: '返回数量限制 (不传则不限)' },
      },
      required: ['repositoryId', 'project', 'pullRequestId'],
    },
  },
  {
    name: 'tfs_add_pr_comment',
    description: `添加 Pull Request 评论。可创建新线程或回复已有线程。`,
    inputSchema: {
      type: 'object',
      properties: {
        repositoryId: { type: 'string', description: '仓库 ID' },
        project: { type: 'string', description: '项目名称' },
        pullRequestId: { type: 'number', description: 'PR ID' },
        content: { type: 'string', description: '评论内容' },
        threadId: { type: 'number', description: '线程 ID (可选，不填则创建新线程)' },
      },
      required: ['repositoryId', 'project', 'pullRequestId', 'content'],
    },
  },
  {
    name: 'tfs_list_tfvc_items',
    description: `列出 TFVC（Team Foundation Version Control）路径下的文件和文件夹。
支持 None/OneLevel/Full 三种递归层级。`,
    inputSchema: {
      type: 'object',
      properties: {
        scopePath: { type: 'string', description: 'TFVC 路径，必须以 "$/" 开头' },
        recursionLevel: {
          type: 'string',
          description: '递归层级: None/OneLevel/Full (默认 OneLevel)',
          enum: ['None', 'OneLevel', 'Full'],
        },
        collection: { type: 'string', description: '集合名称 (可选，默认使用当前集合)' },
      },
      required: ['scopePath'],
    },
  },
  {
    name: 'tfs_get_tfvc_item',
    description: `获取 TFVC 单个文件或文件夹的元信息（版本、修改时间、大小等）。`,
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'TFVC 路径，必须以 "$/" 开头' },
        collection: { type: 'string', description: '集合名称 (可选)' },
      },
      required: ['path'],
    },
  },
  {
    name: 'tfs_get_tfvc_file',
    description: `按路径获取 TFVC 文件内容。文本文件返回原文，二进制文件自动以 base64 返回。可指定历史版本。`,
    inputSchema: {
      type: 'object',
      properties: {
        path: { type: 'string', description: 'TFVC 文件路径，必须以 "$/" 开头' },
        version: { type: 'string', description: '变更集 ID (可选，查看历史版本)' },
        asBase64: { type: 'boolean', description: '强制以 base64 返回 (默认 false)' },
        collection: { type: 'string', description: '集合名称 (可选)' },
      },
      required: ['path'],
    },
  },
  {
    name: 'tfs_list_tfvc_changesets',
    description: `列出 TFVC 变更集，支持按作者、路径、时间范围、ID 范围过滤。`,
    inputSchema: {
      type: 'object',
      properties: {
        top: { type: 'number', description: '返回数量 (默认 25)' },
        skip: { type: 'number', description: '跳过数量 (可选)' },
        author: { type: 'string', description: '按作者过滤 (可选)' },
        itemPath: { type: 'string', description: '按 TFVC 路径过滤 (可选)' },
        fromDate: { type: 'string', description: '开始日期 (可选)' },
        toDate: { type: 'string', description: '结束日期 (可选)' },
        fromId: { type: 'number', description: '起始变更集 ID (可选)' },
        toId: { type: 'number', description: '结束变更集 ID (可选)' },
        collection: { type: 'string', description: '集合名称 (可选)' },
      },
    },
  },
  {
    name: 'tfs_get_tfvc_changeset',
    description: `获取 TFVC 变更集详情。`,
    inputSchema: {
      type: 'object',
      properties: {
        changesetId: { type: 'number', description: '变更集 ID' },
        collection: { type: 'string', description: '集合名称 (可选)' },
      },
      required: ['changesetId'],
    },
  },
  {
    name: 'tfs_get_tfvc_changeset_changes',
    description: `获取 TFVC 变更集中包含的文件变更列表。`,
    inputSchema: {
      type: 'object',
      properties: {
        changesetId: { type: 'number', description: '变更集 ID' },
        top: { type: 'number', description: '返回数量 (默认 100)' },
        collection: { type: 'string', description: '集合名称 (可选)' },
      },
      required: ['changesetId'],
    },
  },
  {
    name: 'tfs_list_tfvc_branches',
    description: `列出 TFVC 分支（branches）。可通过 scopePath 限定范围。`,
    inputSchema: {
      type: 'object',
      properties: {
        scopePath: { type: 'string', description: 'TFVC 根路径 (可选)' },
        collection: { type: 'string', description: '集合名称 (可选)' },
      },
    },
  },
  {
    name: 'tfs_get_current_collection',
    description: `获取当前默认集合信息。`,
    inputSchema: { type: 'object', properties: {} },
  },
  {
    name: 'tfs_update_token',
    description: `更新 PAT 令牌（仅当前会话有效，不持久化）。
触发: 认证失败后需要更新 token`,
    inputSchema: {
      type: 'object',
      properties: {
        token: { type: 'string', description: '新的 PAT 令牌' },
      },
      required: ['token'],
    },
  },
  // ============ HDW 数据库与脚本执行工具 ============
  {
    name: 'tfs_get_work_item_tfvc_changesets',
    description: `获取工作项关联的 TFVC 变更集列表。

用途: 查看需求或任务绑定的 TFVC 变更集。

参数:
- workItemId: 工作项 ID

返回:
- 工作项基本信息
- 关联的变更集列表（包含变更集ID、作者、注释、时间）`,
    inputSchema: {
      type: 'object',
      properties: {
        workItemId: { type: 'number', description: '工作项 ID' },
      },
      required: ['workItemId'],
    },
  },
  {
    name: 'tfs_get_changeset_scripts',
    description: `获取 TFVC 变更集中的 SQL 脚本文件。

用途: 提取变更集中提交的 SQL 脚本内容。

参数:
- changesetId: 变更集 ID
- fileExtensions: 文件扩展名过滤（默认 ['.sql', '.SQL']）

返回:
- 变更集中所有 SQL 文件的路径和内容`,
    inputSchema: {
      type: 'object',
      properties: {
        changesetId: { type: 'number', description: '变更集 ID' },
        fileExtensions: {
          type: 'array',
          items: { type: 'string' },
          description: '文件扩展名过滤（默认 [".sql", ".SQL"]）',
        },
      },
      required: ['changesetId'],
    },
  },
  {
    name: 'tfs_get_work_item_scripts',
    description: `获取工作项的所有 SQL 脚本（从关联的变更集）。

用途: 一键获取需求或任务相关的所有 SQL 脚本文件。

参数:
- workItemId: 工作项 ID
- fileExtensions: 文件扩展名过滤（默认 ['.sql', '.SQL']）

返回:
- 工作项信息
- 所有变更集详情
- 所有 SQL 脚本文件路径、内容和解析后的语句`,
    inputSchema: {
      type: 'object',
      properties: {
        workItemId: { type: 'number', description: '工作项 ID' },
        fileExtensions: {
          type: 'array',
          items: { type: 'string' },
          description: '文件扩展名过滤（默认 [".sql", ".SQL"]）',
        },
      },
      required: ['workItemId'],
    },
  },
  {
    name: 'tfs_execute_work_item_scripts',
    description: `执行工作项的 SQL 脚本在 HDW 数据库。

用途: 将需求或任务的 SQL 脚本在 HDW PostgreSQL 数据库中执行。

参数:
- workItemId: 工作项 ID
- useTransaction: 是否使用事务（默认 true）
- stopOnError: 遇错是否停止（默认 true）
- scriptIndex: 只执行指定索引的脚本（可选，默认执行全部）
- dryRun: 仅预览脚本内容，不实际执行（默认 false）

返回:
- 执行结果（成功/失败的脚本列表）
- 每个脚本的执行详情`,
    inputSchema: {
      type: 'object',
      properties: {
        workItemId: { type: 'number', description: '工作项 ID' },
        useTransaction: { type: 'boolean', description: '是否使用事务（默认 true）' },
        stopOnError: { type: 'boolean', description: '遇错是否停止（默认 true）' },
        scriptIndex: { type: 'number', description: '只执行指定索引的脚本（可选）' },
        dryRun: { type: 'boolean', description: '仅预览脚本，不执行（默认 false）' },
      },
      required: ['workItemId'],
    },
  },
  {
    name: 'tfs_execute_hdw_query',
    description: `在 HDW PostgreSQL 数据库执行单条 SQL 查询。

用途: 直接在 HDW 数据库执行 SQL 语句，用于验证或查询数据。

参数:
- sql: SQL 语句
- params: 参数数组（可选，用于参数化查询）

返回:
- 执行结果（rows、rowCount、fields 等）`,
    inputSchema: {
      type: 'object',
      properties: {
        sql: { type: 'string', description: 'SQL 语句' },
        params: {
          type: 'array',
          items: { type: 'string' },
          description: '参数数组（可选）',
        },
      },
      required: ['sql'],
    },
  },
  {
    name: 'tfs_execute_hdw_batch',
    description: `在 HDW PostgreSQL 数据库批量执行多条 SQL 语句。

用途: 执行多个 SQL 语句，支持事务控制。

参数:
- sqlStatements: SQL 语句数组
- useTransaction: 是否使用事务（默认 true）

返回:
- 执行结果统计`,
    inputSchema: {
      type: 'object',
      properties: {
        sqlStatements: {
          type: 'array',
          items: { type: 'string' },
          description: 'SQL 语句数组',
        },
        useTransaction: { type: 'boolean', description: '是否使用事务（默认 true）' },
      },
      required: ['sqlStatements'],
    },
  },
  {
    name: 'tfs_init_hdw_pool',
    description: `初始化 HDW 数据库连接池。

用途: 配置 HDW PostgreSQL 数据库连接。

参数:
- configPath: 配置文件路径（可选，默认使用 HDW-connect/db_config.json）
- host: 数据库主机（可选）
- port: 数据库端口（可选）
- database: 数据库名称（可选）
- user: 用户名（可选）
- password: 密码（可选）

返回:
- 连接池状态`,
    inputSchema: {
      type: 'object',
      properties: {
        configPath: { type: 'string', description: '配置文件路径（可选）' },
        host: { type: 'string', description: '数据库主机（可选）' },
        port: { type: 'number', description: '数据库端口（可选）' },
        database: { type: 'string', description: '数据库名称（可选）' },
        user: { type: 'string', description: '用户名（可选）' },
        password: { type: 'string', description: '密码（可选）' },
      },
    },
  },
];

// ============ MCP 服务器实现 ============

const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout,
  terminal: false,
});

let buffer = '';

// 处理 MCP 请求
async function handleRequest(request) {
  const { id, method, params } = request;

  try {
    let result;

    switch (method) {
      case 'initialize':
        result = {
          protocolVersion: '2024-11-05',
          capabilities: { tools: {} },
          serverInfo: {
            name: 'tfs-mcp-builtin',
            version: '1.0.0',
          },
        };
        break;

      case 'tools/list':
        result = { tools };
        break;

      case 'tools/call':
        result = await handleToolCall(params.name, params.arguments || {});
        break;

      case 'notifications/initialized':
        return;

      default:
        throw new Error(`Unknown method: ${method}`);
    }

    sendResponse(id, result);
  } catch (error) {
    sendError(id, error.message);
  }
}

// 处理工具调用
async function handleToolCall(name, args) {
  if (!tfsApi.state.patToken && name !== 'tfs_get_collections' && name !== 'tfs_set_collection') {
    throw new Error('TFS 未配置。请在 WinCode 设置页面配置 TFS PAT Token。');
  }

  let result;

  switch (name) {
    case 'tfs_get_work_item':
      result = await tfsApi.getWorkItem(args.id);
      break;
    case 'tfs_get_work_item_revisions':
      result = await tfsApi.getWorkItemRevisions(args.workItemId, args.collection);
      break;
    case 'tfs_get_work_item_revision':
      result = await tfsApi.getWorkItemRevision(args.workItemId, args.revNumber);
      break;
    case 'tfs_get_work_items':
      result = await tfsApi.getWorkItems(args.ids);
      break;
    case 'tfs_search_work_items':
      result = await tfsApi.searchWorkItems(args.keyword, args.project, args.changedAfter, args.changedBefore, args.top, args.type);
      break;
    case 'tfs_get_work_items_by_customer':
      result = await tfsApi.getWorkItemsByCustomer(
        args.customerName,
        args.stateIn,
        args.excludeStates,
        args.changedAfter,
        args.changedBefore,
        args.outputDir,
        args.top
      );
      break;
    case 'tfs_get_my_tasks':
      result = await tfsApi.getMyTasks(args.project, args.changedAfter, args.changedBefore, args.top);
      break;
    case 'tfs_get_open_bugs':
      result = await tfsApi.getOpenBugs(args.project, args.changedAfter, args.changedBefore, args.top);
      break;
    case 'tfs_get_recent_resolved':
      result = await tfsApi.getRecentResolved(args.days, args.project, args.top);
      break;
    case 'tfs_update_work_item':
      result = await comprehensiveUpdateWorkItem(args);
      break;
    case 'tfs_update_description_from_file':
      result = await updateDescriptionFromFile(args.id, args.filePath);
      break;
    case 'tfs_create_work_item':
      result = await createWorkItemWithValidation(args);
      break;
    case 'tfs_update_work_item_state':
      result = await changeWorkItemState(args.id, args.state, args.comment);
      break;
    case 'tfs_update_assigned_to':
      result = await tfsApi.updateAssignedTo(args.id, args.assignedTo, args.comment);
      break;
    case 'tfs_add_comment':
      result = await tfsApi.addComment(args.id, args.comment);
      break;
    case 'tfs_get_projects':
      result = await tfsApi.getProjects();
      break;
    case 'tfs_get_collections':
      result = tfsApi.getCollections();
      break;
    case 'tfs_set_collection':
      result = tfsApi.setCollection(args.name);
      break;
    case 'tfs_get_repositories':
      result = await tfsApi.getRepositories(args.project);
      break;
    case 'tfs_get_commits':
      result = await tfsApi.getCommits(args.repositoryId, args.top, args.fromDate, args.toDate, args.project);
      break;
    case 'tfs_check_commit_work_items':
      result = await tfsApi.checkCommitWorkItems(args.repositoryId, args.commitId, args.project);
      break;
    case 'tfs_get_work_item_relations':
      result = await tfsApi.getWorkItemRelations(args.id, args.direction || 'all');
      break;
    case 'tfs_get_work_item_commits':
      result = await tfsApi.getWorkItemCommits(
        args.workItemId,
        args.top,
        args.includeChildren !== false
      );
      break;
    case 'tfs_get_pull_request':
      result = await tfsApi.getPullRequest(args.repositoryId, args.pullRequestId, args.project);
      break;
    case 'tfs_get_pull_request_commits':
      result = await tfsApi.getPullRequestCommits(args.repositoryId, args.pullRequestId, args.top, args.project);
      break;
    case 'tfs_add_tags':
      result = await addTagsToWorkItem(args.id, args.tags);
      break;
    case 'tfs_get_field_allowed_values':
      result = await tfsApi.getFieldAllowedValues(args.workItemType, args.fieldName, args.project);
      break;
    case 'tfs_query_wiql':
      result = await tfsApi.queryWiql(args.query, args.project);
      break;
    case 'tfs_run_saved_query':
      result = await tfsApi.runSavedQuery(args.queryId, args.project);
      break;
    case 'tfs_list_attachments':
      result = await tfsApi.listAttachments(args.id);
      break;
    case 'tfs_download_attachments':
      result = await tfsApi.downloadAttachments(args.id, args.targetDir);
      break;
    case 'tfs_upload_attachment':
      result = await tfsApi.uploadAttachment(args.id, args.filePath, args.fileName, args.comment);
      break;
    case 'tfs_list_branches':
      result = await tfsApi.listBranches(args.repositoryId, args.project, args.top);
      break;
    case 'tfs_get_branch':
      result = await tfsApi.getBranch(args.repositoryId, args.project, args.branchName);
      break;
    case 'tfs_get_branch_diffs':
      result = await tfsApi.getBranchDiffs(
        args.repositoryId,
        args.project,
        args.baseBranch,
        args.targetBranch,
        args.top
      );
      break;
    case 'tfs_create_pr':
      result = await tfsApi.createPullRequest(
        args.repositoryId,
        args.project,
        args.sourceRefName,
        args.targetRefName,
        args.title,
        args.description
      );
      break;
    case 'tfs_list_prs':
      result = await tfsApi.listPullRequests(
        args.repositoryId,
        args.project,
        args.status,
        args.top
      );
      break;
    case 'tfs_get_pr_diffs':
      result = await tfsApi.getPullRequestDiffs(
        args.repositoryId,
        args.project,
        args.pullRequestId,
        args.top
      );
      break;
    case 'tfs_get_pr_workitems':
      result = await tfsApi.getPullRequestWorkItems(
        args.repositoryId,
        args.project,
        args.pullRequestId,
        args.top
      );
      break;
    case 'tfs_add_pr_comment':
      result = await tfsApi.addPullRequestComment(
        args.repositoryId,
        args.project,
        args.pullRequestId,
        args.content,
        args.threadId
      );
      break;
    case 'tfs_list_tfvc_items':
      result = await tfsApi.listTfvcItems(args.scopePath, args.recursionLevel, args.collection);
      break;
    case 'tfs_get_tfvc_item':
      result = await tfsApi.getTfvcItem(args.path, args.collection);
      break;
    case 'tfs_get_tfvc_file':
      result = await tfsApi.getTfvcFileContent(
        args.path,
        args.version,
        args.asBase64,
        args.collection
      );
      break;
    case 'tfs_list_tfvc_changesets':
      result = await tfsApi.listTfvcChangesets(args, args.collection);
      break;
    case 'tfs_get_tfvc_changeset':
      result = await tfsApi.getTfvcChangeset(args.changesetId, args.collection);
      break;
    case 'tfs_get_tfvc_changeset_changes':
      result = await tfsApi.getTfvcChangesetChanges(args.changesetId, args.top, args.collection);
      break;
    case 'tfs_list_tfvc_branches':
      result = await tfsApi.listTfvcBranches(args.scopePath, args.collection);
      break;
    case 'tfs_get_current_collection':
      result = tfsApi.getCurrentCollection();
      break;
    case 'tfs_update_token':
      result = tfsApi.updateToken(args.token);
      break;
    // ============ HDW 数据库与脚本执行工具 ============
    case 'tfs_get_work_item_tfvc_changesets':
      result = await tfsApi.getWorkItemTfvcChangesets(args.workItemId);
      break;
    case 'tfs_get_changeset_scripts':
      result = await tfsApi.getChangesetScripts(args.changesetId, args.fileExtensions);
      break;
    case 'tfs_get_work_item_scripts':
      result = await tfsApi.getWorkItemScripts(args.workItemId, args.fileExtensions);
      break;
    case 'tfs_execute_work_item_scripts':
      result = await tfsApi.executeWorkItemScripts(args.workItemId, {
        useTransaction: args.useTransaction !== false,
        stopOnError: args.stopOnError !== false,
        scriptIndex: args.scriptIndex,
        dryRun: args.dryRun || false,
      });
      break;
    case 'tfs_execute_hdw_query':
      result = await tfsApi.executeHdwQuery(args.sql, args.params || []);
      break;
    case 'tfs_execute_hdw_batch':
      result = await tfsApi.executeHdwBatch(args.sqlStatements, args.useTransaction !== false);
      break;
    case 'tfs_init_hdw_pool':
      if (args.host || args.port || args.database || args.user || args.password) {
        const customConfig = {
          host: args.host,
          port: args.port,
          database: args.database,
          user: args.user,
          password: args.password,
          schema: 'public',
        };
        result = {
          success: true,
          message: 'HDW 连接池已初始化',
          config: { ...customConfig, password: '(hidden)' },
        };
        tfsApi.initHdwPool(customConfig);
      } else {
        const config = tfsApi.loadHdwConfig(args.configPath);
        tfsApi.initHdwPool(config);
        result = {
          success: true,
          message: 'HDW 连接池已初始化',
          config: { ...config, password: '(hidden)' },
        };
      }
      break;
    default:
      throw new Error(`Unknown tool: ${name}`);
  }

  return {
    content: [{ type: 'text', text: JSON.stringify(result, null, 2) }],
  };
}

// 发送响应
function sendResponse(id, result) {
  const response = { jsonrpc: '2.0', id, result };
  console.log(JSON.stringify(response));
}

// 发送错误
function sendError(id, message, code = -32000) {
  const response = {
    jsonrpc: '2.0',
    id,
    error: { code, message },
  };
  console.log(JSON.stringify(response));
}

// 读取输入
rl.on('line', (line) => {
  buffer += line;

  try {
    const request = JSON.parse(buffer);
    buffer = '';
    handleRequest(request);
  } catch {
    // 不完整的 JSON,继续读取
  }
});

// 初始化时加载配置（必须在入口同步执行）
tfsApi.loadConfig();
console.error('[TFS-MCP] Server started, collection:', tfsApi.state.currentCollection);
console.error(
  '[TFS-MCP] PAT loaded:',
  tfsApi.state.patToken
    ? `${tfsApi.state.patToken.substring(0, 6)}...${tfsApi.state.patToken.length} chars`
    : 'NOT SET'
);
console.error('[TFS-MCP] Environment TFS_PAT:', process.env.TFS_PAT ? 'EXISTS' : 'NOT SET');
