/**
 * TFS MCP Server - 工作项综合更新
 *
 * AI 标签定义、类型规范化、标签验证、字段映射、更新编排
 */

const fs = require('fs');

const {
  fetchWorkItemFields,
  updateWorkItem,
  makeRequest,
  createWorkItem,
  state,
  getCollectionUrl,
} = require('./tfs-api');

// ============ 工作项类型规范化 ============

const TYPE_ALIASES = {
  requirement: ['Requirement', 'User Story', '需求', '用户情景'],
  task: ['Task', '任务'],
  bug: ['Bug', '缺陷'],
};

const TYPE_DISPLAY_NAMES = {
  requirement: '需求',
  task: '任务',
  bug: 'Bug',
};

function normalizeWorkItemType(rawType) {
  // 直接匹配规范化名称
  if (TYPE_ALIASES[rawType]) return rawType;
  // 匹配 TFS 原始名称（中英文别名）
  for (const [normalized, aliases] of Object.entries(TYPE_ALIASES)) {
    if (aliases.includes(rawType)) return normalized;
  }
  return null;
}

// ============ AI 标签定义 ============

const AI_TAGS = [
  { tag: 'AI-EVAL', meaning: 'AI评审需求合理性', trigger: 'AI完成需求评审后' },
  { tag: 'AI-ANALYSIS', meaning: 'AI需求分析', trigger: 'AI完成需求分析后' },
  { tag: 'AI-Coverage', meaning: 'AI验证代码与原始需求的匹配度', trigger: 'AI完成覆盖率验证后' },
  { tag: 'AI-CHECK', meaning: 'AI文档检查', trigger: 'AI完成文档检查后' },
  { tag: 'AI-CODING', meaning: 'AI编码', trigger: 'AI完成编码任务后' },
  { tag: 'AI-PR-CHECK', meaning: 'AI代码检查', trigger: 'AI完成 PR 代码审查后' },
  { tag: 'AI-MERGE', meaning: 'AI代码合并', trigger: 'AI完成代码合并后' },
  { tag: 'AI-自动测试', meaning: 'AI自动化测试', trigger: 'AI完成自动化测试后' },
  { tag: 'AI-QA-质量抽查', meaning: 'PR代码差异抽查', trigger: 'AI完成 PR 质量抽查后' },
  { tag: 'AI-BUG-FIX', meaning: 'AI修复缺陷', trigger: 'AI完成 Bug 修复后' },
  { tag: 'AI-QA-用例生成', meaning: 'AI生成测试用例', trigger: 'AI生成测试用例后' },
  { tag: 'AI-自动回归', meaning: 'AI完成缺陷验证', trigger: 'AI完成缺陷回归验证后' },
  { tag: 'AI-QA-关闭', meaning: '无效缺陷/软质单自动打回', trigger: 'AI判定缺陷无效（重复/描述不清）或软质单质检关闭后' },
];

const ALL_TAG_NAMES = AI_TAGS.map((t) => t.tag);

function parseTags(tagsStr) {
  if (!tagsStr || typeof tagsStr !== 'string') return [];
  return tagsStr
    .split(';')
    .map((t) => t.trim())
    .filter((t) => t.length > 0);
}

function mergeTags(existingTags, newTags) {
  const existingSet = new Set(existingTags.map((t) => t.toLowerCase()));
  const uniqueNewTags = newTags.filter((t) => !existingSet.has(t.toLowerCase()));
  return [...existingTags, ...uniqueNewTags].join(';');
}


// ============ 标签追加操作构建 ============

function buildTagOperations(currentTagsString, newTags, normalizedType) {
  if (!newTags || newTags.length === 0) return null;

  const filteredTags = newTags.filter((t) => t && t.trim() !== '');
  if (filteredTags.length === 0) return null;

  // 解析现有标签
  const existingTags = currentTagsString
    ? currentTagsString
      .split(';')
      .map((t) => t.trim())
      .filter((t) => t !== '')
    : [];

  // 去重（大小写不敏感比较，保留原始大小写）
  const existingLower = new Set(existingTags.map((t) => t.toLowerCase()));
  const tagsToAdd = filteredTags.filter((t) => !existingLower.has(t.toLowerCase()));

  if (tagsToAdd.length === 0) return null;

  const mergedTags = [...existingTags, ...tagsToAdd].join('; ');
  return { op: 'replace', path: '/fields/System.Tags', value: mergedTags };
}

// ============ HTML 转换 ============

function htmlifyPlainText(text) {
  if (!text) return text;
  // 如果已包含 HTML 标签，直接返回
  if (/<[a-zA-Z][^>]*>/.test(text)) return text;
  // 纯文本：换行转 <br>，包裹 <div>
  return text
    .split('\n')
    .map((line) => `<div>${line || '<br>'}</div>`)
    .join('');
}

// ============ 更新操作构建 ============

function buildUpdateOperations(args, rawWorkItem, normalizedType) {
  const operations = [];
  const fields = rawWorkItem.fields || {};

  // 基础字段（空值保护：跳过空字符串）
  if (args.title !== undefined && args.title !== '') {
    operations.push({ op: 'replace', path: '/fields/System.Title', value: args.title });
  }

  if (args.description !== undefined && args.description !== '') {
    operations.push({ op: 'replace', path: '/fields/System.Description', value: args.description });
  }

  if (args.priority !== undefined && args.priority !== '') {
    operations.push({
      op: 'replace',
      path: '/fields/Microsoft.VSTS.Common.Priority',
      value: args.priority,
    });
  }

  if (args.assignedTo !== undefined && args.assignedTo !== '') {
    operations.push({ op: 'replace', path: '/fields/System.AssignedTo', value: args.assignedTo });
  }

  if (args.state !== undefined && args.state !== '') {
    operations.push({ op: 'replace', path: '/fields/System.State', value: args.state });
  }

  // 标签追加
  if (args.tags) {
    let tagsArray = args.tags;
    // 兼容 LLM 误传 JSON 数组字符串
    if (typeof args.tags === 'string') {
      const trimmed = args.tags.trim();
      if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
        try {
          const parsed = JSON.parse(trimmed);
          if (Array.isArray(parsed)) tagsArray = parsed;
        } catch { /* fallback to parseTags below */ }
      }
      if (!Array.isArray(tagsArray)) {
        tagsArray = parseTags(args.tags);
      }
    }
    if (Array.isArray(tagsArray) && tagsArray.length > 0) {
      const currentTags = fields['System.Tags'] || '';
      const tagOp = buildTagOperations(currentTags, tagsArray, normalizedType);
      if (tagOp) {
        operations.push(tagOp);
      }
    }
  }

  // 需求分析字段（仅需求类型）
  if (args.requirementAnalysis !== undefined && args.requirementAnalysis !== '') {
    if (normalizedType !== 'requirement') {
      const displayName = TYPE_DISPLAY_NAMES[normalizedType] || normalizedType;
      throw new Error(
        `字段 'requirementAnalysis' 仅适用于 '需求' 类型的工作项，但此工作项(ID: ${rawWorkItem.id})类型为 '${displayName}'`
      );
    }
    const htmlContent = htmlifyPlainText(args.requirementAnalysis);
    operations.push({ op: 'replace', path: '/fields/Winning.Demand.Analysis', value: htmlContent });
  }

  // 产品名称仅创建时支持
  if (args.productName !== undefined) {
    throw new Error('productName 仅在创建时支持，更新时不可修改');
  }

  // 评论
  if (args.comment !== undefined && args.comment !== '') {
    operations.push({ op: 'add', path: '/fields/System.History', value: args.comment });
  }


  // CMMI Comments 字段（注释) - 支持追加模式和清空操作
  if (args.cmmiComments !== undefined) {
    // 如果使用追加模式，且内容非空，需要先获取现有内容
    if (args.cmmiCommentsAppend === true && args.cmmiComments && args.cmmiComments.trim() !== '') {

      // 需要先获取现有 Comments 内容
      if (!rawWorkItem || !rawWorkItem.fields) {
        throw new Error('使用 cmmiCommentsAppend 模式需要先获取工作项字段');
      }
      const existingComments = rawWorkItem.fields['Microsoft.VSTS.CMMI.Comments'] || '';
      // 追加新内容（无分隔符，直接追加）
      const newCommentValue = existingComments + args.cmmiComments;
      operations.push({ op: 'replace', path: '/fields/Microsoft.VSTS.CMMI.Comments', value: newCommentValue });
    } else {
      // 直接替换模式
      operations.push({ op: 'replace', path: '/fields/Microsoft.VSTS.CMMI.Comments', value: args.cmmiComments });
    }
  }

  // 已阻止字段（软质质检关闭时使用）
  if (args.blocked !== undefined && args.blocked !== '') {
    operations.push({ op: 'replace', path: '/fields/Microsoft.VSTS.CMMI.Blocked', value: args.blocked });
  }

  // 阻止原因字段（软质质检关闭时使用）
  if (args.blockedReason !== undefined && args.blockedReason !== '') {
    operations.push({ op: 'replace', path: '/fields/Winning.Blocked.Reason', value: args.blockedReason });
  }

  // 完成日期（WN_HIS 等集合关闭工作项时需要填写）
  if (args.finishDate !== undefined && args.finishDate !== '') {
    operations.push({ op: 'replace', path: '/fields/Microsoft.VSTS.Scheduling.FinishDate', value: args.finishDate });
  }

  // 录入知识库（布尔值：是/否）
  if (args.knowledgeBase !== undefined && args.knowledgeBase !== '') {
    operations.push({ op: 'replace', path: '/fields/Microsoft.VSTS.CMMI.KnowledgeBase', value: args.knowledgeBase });
  }

  return operations;
}

// ============ 主入口 ============

async function comprehensiveUpdateWorkItem(args) {
  if (!args || !args.id) {
    throw new Error('缺少必填参数: id');
  }

  const totalStart = Date.now();

  // 仅 tags（需合并现有标签）、requirementAnalysis（需类型校验）、cmmiCommentsAppend（需获取现有 Comments）需要先 GET
  const hasTags = args.tags && Array.isArray(args.tags) && args.tags.some((t) => t && t.trim());
  const hasReqAnalysis =
    args.requirementAnalysis !== undefined && args.requirementAnalysis !== '';
  const hasCmmiCommentsAppend = args.cmmiCommentsAppend === true && args.cmmiComments;

  let rawWorkItem;
  let normalizedType = null;
  let rawType = '';

  if (hasTags || hasReqAnalysis || hasCmmiCommentsAppend) {
    // 按需获取字段，不拉 relations，不用 $expand
    const fieldsToFetch = ['System.WorkItemType'];
    if (hasTags) fieldsToFetch.push('System.Tags');
    if (hasCmmiCommentsAppend) fieldsToFetch.push('Microsoft.VSTS.CMMI.Comments');

    if (hasCmmiCommentsAppend) fieldsToFetch.push('Microsoft.VSTS.CMMI.Comments');

    rawWorkItem = await fetchWorkItemFields(args.id, fieldsToFetch);
    console.error(`[TFS-MCP] GET fields took ${Date.now() - totalStart}ms`);
    if (!rawWorkItem || !rawWorkItem.fields) {
      throw new Error(`工作项 ${args.id} 不存在或无法访问`);
    }

    rawType = rawWorkItem.fields['System.WorkItemType'] || '';
    normalizedType = normalizeWorkItemType(rawType);
    if (!normalizedType) {
      throw new Error(
        `工作项 ${args.id} 的类型为 '${rawType}'，当前仅支持需求/任务/Bug 类型的更新`
      );
    }
  } else {
    // description / title / priority / assignedTo / state / comment / cmmiComments（非追加模式）不依赖原始数据，跳过 GET
    rawWorkItem = { fields: {} };
  }

  const operations = buildUpdateOperations(args, rawWorkItem, normalizedType);

  if (operations.length === 0) {
    throw new Error(
      '没有提供要更新的字段。请至少提供以下字段之一: title, description, priority, assignedTo, state, tags, requirementAnalysis, comment, cmmiComments, blocked, blockedReason, knowledgeBase'
    );
  }

  const patchStart = Date.now();
  const result = await updateWorkItem(args.id, operations);
  console.error(`[TFS-MCP] PATCH took ${Date.now() - patchStart}ms, total ${Date.now() - totalStart}ms`);

  return {
    ...result,
    _updateMeta: {
      updatedFields: operations.map((op) => op.path),
      workItemType: rawType,
      normalizedType,
      tagsAppended: args.tags ?.length || 0,
    },
  };
}

// ============ 独立标签添加 ============

async function addTagsToWorkItem(workItemId, tagsInput) {
  if (!workItemId) {
    throw new Error('缺少必填参数: id');
  }

  let newTags;
  if (Array.isArray(tagsInput)) {
    newTags = tagsInput.filter((t) => t && t.trim() !== '');
  } else if (typeof tagsInput === 'string') {
    // 兼容 LLM 误传 JSON 数组字符串（如 '["AI-QA-初筛通过"]'）
    const trimmed = tagsInput.trim();
    if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
      try {
        const parsed = JSON.parse(trimmed);
        if (Array.isArray(parsed)) {
          newTags = parsed.filter((t) => t && typeof t === 'string' && t.trim() !== '');
        } else {
          newTags = parseTags(tagsInput);
        }
      } catch {
        newTags = parseTags(tagsInput);
      }
    } else {
      newTags = parseTags(tagsInput);
    }
  } else {
    throw new Error('tags 参数必须是数组或分号分隔的字符串');
  }

  if (newTags.length === 0) {
    throw new Error('没有提供有效的标签');
  }

  const rawWorkItem = await fetchWorkItemFields(workItemId, [
    'System.WorkItemType',
    'System.Tags',
  ]);
  if (!rawWorkItem || !rawWorkItem.fields) {
    throw new Error(`工作项 ${workItemId} 不存在或无法访问`);
  }

  const rawType = rawWorkItem.fields['System.WorkItemType'] || '';
  const normalizedType = normalizeWorkItemType(rawType);

  const currentTagsStr = rawWorkItem.fields['System.Tags'] || '';
  const existingTags = parseTags(currentTagsStr);
  const mergedValue = mergeTags(existingTags, newTags);

  if (newTags.every((t) => existingTags.some((e) => e.toLowerCase() === t.toLowerCase()))) {
    return {
      id: workItemId,
      tags: currentTagsStr,
      message: '所有标签已存在，无需更新',
      tagsAdded: [],
    };
  }

  const operations = [{ op: 'replace', path: '/fields/System.Tags', value: mergedValue }];

  const result = await updateWorkItem(workItemId, operations);

  return {
    ...result,
    _tagMeta: {
      previousTags: currentTagsStr,
      newTags: newTags,
      mergedTags: mergedValue,
      workItemType: rawType,
    },
  };
}

// ============ 状态变更（自动填充日期） ============

function formatDate(date) {
  return date.toISOString().split('T')[0];
}

function getEndOfWeek() {
  const now = new Date();
  const dayOfWeek = now.getDay();
  const daysUntilSunday = dayOfWeek === 0 ? 0 : 7 - dayOfWeek;
  const sunday = new Date(now);
  sunday.setDate(now.getDate() + daysUntilSunday);
  return sunday;
}

function parseRequiredFields(errorMessage) {
  const fields = [];
  const regex =
    /"fieldReferenceName"\s*:\s*"([^"]+)".*?"fieldStatusFlags"\s*:\s*"[^"]*required[^"]*"/g;
  let match;
  while ((match = regex.exec(errorMessage)) !== null) {
    fields.push(match[1]);
  }
  return fields;
}

async function changeWorkItemState(workItemId, newState, comment) {
  const operations = [{ op: 'replace', path: '/fields/System.State', value: newState }];

  if (comment) {
    operations.push({ op: 'add', path: '/fields/System.History', value: comment });
  }

  const stateLower = newState.toLowerCase();
  if (['active', '活动', 'in progress', '进行中'].includes(stateLower)) {
    operations.push({
      op: 'replace',
      path: '/fields/Microsoft.VSTS.Scheduling.StartDate',
      value: formatDate(new Date()),
    });
    operations.push({
      op: 'replace',
      path: '/fields/Microsoft.VSTS.Scheduling.FinishDate',
      value: formatDate(getEndOfWeek()),
    });
  }

  try {
    return await updateWorkItem(workItemId, operations);
  } catch (error) {
    const requiredFields = parseRequiredFields(error.message);
    if (requiredFields.length > 0) {
      const retryOps = [...operations];
      for (const field of requiredFields) {
        if (field.includes('StartDate')) {
          retryOps.push({ op: 'replace', path: `/fields/${field}`, value: formatDate(new Date()) });
        } else {
          retryOps.push({
            op: 'replace',
            path: `/fields/${field}`,
            value: formatDate(getEndOfWeek()),
          });
        }
      }
      return await updateWorkItem(workItemId, retryOps);
    }
    throw error;
  }
}

// ============ 工具描述中的标签参考 ============

const AI_TAGS_DESCRIPTION = `===== AI 标签定义 =====

标签可添加到任何类型的工作项上，且为追加模式（不会删除已有标签）。

  - AI-EVAL: AI评审需求合理性（AI完成需求评审后添加）
  - AI-ANALYSIS: AI需求分析（AI完成需求分析后添加）
  - AI-Coverage: AI验证代码与原始需求的匹配度（AI完成覆盖率验证后添加）
  - AI-CHECK: AI文档检查（AI完成文档检查后添加）
  - AI-CODING: AI编码（AI完成编码任务后添加）
  - AI-PR-CHECK: AI代码检查（AI完成 PR 代码审查后添加）
  - AI-MERGE: AI代码合并（AI完成代码合并后添加）
  - AI-自动测试: AI自动化测试（AI完成自动化测试后添加）
  - AI-QA-质量抽查: PR代码差异抽查（AI完成 PR 质量抽查后添加）
  - AI-BUG-FIX: AI修复缺陷（AI完成 Bug 修复后添加）
  - AI-QA-用例生成: AI生成测试用例（AI生成测试用例后添加）
  - AI-自动回归: AI完成缺陷验证（AI完成缺陷回归验证后添加）
  - AI-QA-关闭: 无效缺陷自动打回（AI判定缺陷无效如重复/描述不清后添加）

注意: 除了上述 AI 标签外，也支持添加任意自由格式标签（如"前端"、"紧急"、"V2.0"等）。`;

// ============ 创建工作项 ============

const TFS_WORK_ITEM_TYPES = {
  requirement: '需求',
  task: '任务',
  bug: 'Bug',
};

function buildCreateOperations(args, normalizedType) {
  const operations = [];

  // 标题必填
  if (!args.title) {
    throw new Error('创建工作项必须提供 title（标题）');
  }
  operations.push({ op: 'add', path: '/fields/System.Title', value: args.title });

  if (args.description) {
    operations.push({ op: 'add', path: '/fields/System.Description', value: args.description });
  }

  if (args.priority !== undefined && args.priority !== '') {
    operations.push({
      op: 'add',
      path: '/fields/Microsoft.VSTS.Common.Priority',
      value: args.priority,
    });
  }

  if (args.assignedTo) {
    operations.push({ op: 'add', path: '/fields/System.AssignedTo', value: args.assignedTo });
  }

  // Bug 严重程度
  if (args.severity && normalizedType === 'bug') {
    operations.push({
      op: 'add',
      path: '/fields/Microsoft.VSTS.Common.Severity',
      value: args.severity,
    });
  }

  // 任务专业字段（仅任务）
  if (args.discipline && normalizedType === 'task') {
    operations.push({
      op: 'add',
      path: '/fields/Microsoft.VSTS.Common.Discipline',
      value: args.discipline,
    });
  }

  // 需求分析（仅需求）
  if (args.requirementAnalysis && normalizedType === 'requirement') {
    const htmlContent = htmlifyPlainText(args.requirementAnalysis);
    operations.push({ op: 'add', path: '/fields/Winning.Demand.Analysis', value: htmlContent });
  }

  // 标签（创建时直接设置，无需追加）
  if (args.tags && Array.isArray(args.tags) && args.tags.length > 0) {
    const filteredTags = args.tags.filter((t) => t && t.trim() !== '');
    if (filteredTags.length > 0) {
      operations.push({ op: 'add', path: '/fields/System.Tags', value: filteredTags.join('; ') });
    }
  }

  // 客户名称（仅需求，自定义字段）
  if (args.customerName && normalizedType === 'requirement') {
    operations.push({ op: 'add', path: '/fields/Winning.Custom.Name', value: args.customerName });
  }

  // 产品名称（仅需求，自定义字段）
  if (args.productName && normalizedType === 'requirement') {
    operations.push({ op: 'add', path: '/fields/Winning.Product.Name', value: args.productName });
  }

  if (args.comment) {
    operations.push({ op: 'add', path: '/fields/System.History', value: args.comment });
  }

  // 父工作项关联（创建时建立父子关系）
  if (args.parentWorkItemId) {
    const parentUrl = `${getCollectionUrl()}/_apis/wit/workitems/${args.parentWorkItemId}`;
    operations.push({
      op: 'add',
      path: '/relations/-',
      value: {
        rel: 'System.LinkTypes.Hierarchy-Reverse',
        url: parentUrl,
      },
    });
  }

  return operations;
}

async function createWorkItemWithValidation(args) {
  if (!args.workItemType) {
    throw new Error('缺少必填参数: workItemType（工作项类型：requirement/task/bug）');
  }
  if (!args.project) {
    throw new Error('缺少必填参数: project（项目名称）');
  }

  const normalizedType = normalizeWorkItemType(args.workItemType);
  if (!normalizedType) {
    throw new Error(
      `不支持的工作项类型: '${args.workItemType}'。支持: requirement(需求), task(任务), bug(Bug)`
    );
  }

  const tfsTypeName = TFS_WORK_ITEM_TYPES[normalizedType];
  const operations = buildCreateOperations(args, normalizedType);

  // 任务/Bug 创建时，从父需求获取完成日期
  if ((normalizedType === 'task' || normalizedType === 'bug') && args.parentWorkItemId) {
    try {
      const parentFields = await fetchWorkItemFields(args.parentWorkItemId, [
        'Microsoft.VSTS.Scheduling.FinishDate',
      ]);
      const parentFinishDate = parentFields?.fields?.['Microsoft.VSTS.Scheduling.FinishDate'];
      if (parentFinishDate) {
        const dateValue = parentFinishDate.includes('T')
          ? parentFinishDate.split('T')[0]
          : parentFinishDate;
        operations.push({
          op: 'add',
          path: '/fields/Microsoft.VSTS.Scheduling.FinishDate',
          value: dateValue,
        });
      }
    } catch (_e) {
      // 获取父需求日期失败时不阻止创建
    }
  }

  const result = await createWorkItem(tfsTypeName, operations, args.project);

  return {
    ...result,
    _createMeta: {
      workItemType: tfsTypeName,
      normalizedType,
      project: args.project,
      collection: state.currentCollection,
    },
  };
}

// ============ 从文件更新说明字段 ============

async function updateDescriptionFromFile(workItemId, filePath) {
  if (!workItemId) {
    throw new Error('缺少必填参数: id');
  }
  if (!filePath) {
    throw new Error('缺少必填参数: filePath');
  }

  const resolved = filePath.replace(/^~/, process.env.HOME || '~');
  if (!fs.existsSync(resolved)) {
    throw new Error(`文件不存在: ${resolved}`);
  }

  const totalStart = Date.now();
  const content = fs.readFileSync(resolved, 'utf-8');
  console.error(`[TFS-MCP] Read file ${resolved}: ${content.length} chars (${Date.now() - totalStart}ms)`);

  // 直接 PATCH，不 GET，不回传完整工作项
  const operations = [
    { op: 'replace', path: '/fields/System.Description', value: content },
  ];

  const url = `${getCollectionUrl()}/_apis/wit/workitems/${workItemId}?api-version=4.1`;
  const result = await makeRequest(url, {
    method: 'PATCH',
    headers: { 'Content-Type': 'application/json-patch+json' },
    body: operations,
  });

  console.error(`[TFS-MCP] updateDescriptionFromFile total ${Date.now() - totalStart}ms`);

  const fields = result.fields || {};
  return {
    id: result.id,
    rev: result.rev,
    title: fields['System.Title'] || '',
    state: fields['System.State'] || '',
    type: fields['System.WorkItemType'] || '',
    filePath: resolved,
    fileSize: content.length,
    url: result._links ?.html ?.href,
  };
}

// ============ 导出 ============

module.exports = {
  normalizeWorkItemType,
  AI_TAGS,
  ALL_TAG_NAMES,
  parseTags,
  mergeTags,
  buildTagOperations,
  htmlifyPlainText,
  buildUpdateOperations,
  comprehensiveUpdateWorkItem,
  addTagsToWorkItem,
  updateDescriptionFromFile,
  changeWorkItemState,
  createWorkItemWithValidation,
  AI_TAGS_DESCRIPTION,
  TYPE_ALIASES,
  TYPE_DISPLAY_NAMES,
  TFS_WORK_ITEM_TYPES,
};
