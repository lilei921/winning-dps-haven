/**
 * TFS MCP Server - API 层
 *
 * 所有 TFS API 调用函数、格式化函数、状态管理
 */

const https = require('https');
const http = require('http');
const fs = require('fs');
const path = require('path');
const { Pool } = require('pg');
const { TFS_SERVER_URL, COLLECTIONS } = require('./tfs-constants');

// ============ 状态管理 ============

// 可变状态对象（引用共享，所有模块拿到同一个对象）
const state = {
  patToken: null,
  currentCollection: 'WINNING-6.0',
  configPath: null,
};

// ============ 配置读取 ============

function loadConfig() {
  const envPat = process.env.TFS_PAT;
  if (envPat && envPat.trim()) {
    state.patToken = envPat.trim();
    console.error('[TFS-MCP] Loaded PAT from environment variable');
  }

  const envCollection = process.env.TFS_DEFAULT_COLLECTION;
  if (envCollection && COLLECTIONS[envCollection]) {
    state.currentCollection = envCollection;
    console.error('[TFS-MCP] Loaded default collection from environment:', state.currentCollection);
  }
}

function saveConfig() {
  console.error('[TFS-MCP] Config is managed by WinCode, collection:', state.currentCollection);
}

function validateDate(dateStr) {
  if (!dateStr) return;
  if (!/^\d{4}-\d{2}-\d{2}/.test(dateStr)) {
    throw new Error(`日期格式无效: ${dateStr}，期望 YYYY-MM-DD`);
  }
}

// ============ HTTP 请求 ============

function makeRequest(url, options = {}) {
  return new Promise((resolve, reject) => {
    const urlObj = new URL(url);
    const isHttps = urlObj.protocol === 'https:';
    const httpModule = isHttps ? https : http;

    console.error('[TFS-MCP] Making request to:', url);
    console.error(
      '[TFS-MCP] PAT status:',
      state.patToken ? `SET (${state.patToken.length} chars)` : 'NOT SET'
    );

    const authHeader = state.patToken
      ? `Basic ${Buffer.from(':' + state.patToken).toString('base64')}`
      : null;

    // Pre-serialize body so we can set Content-Length (required for IIS/TFS PATCH)
    const bodyStr = options.body ? JSON.stringify(options.body) : null;

    const requestOptions = {
      hostname: urlObj.hostname,
      port: urlObj.port || (isHttps ? 443 : 80),
      path: urlObj.pathname + urlObj.search,
      method: options.method || 'GET',
      headers: {
        'Content-Type': 'application/json',
        ...(bodyStr ? { 'Content-Length': Buffer.byteLength(bodyStr) } : {}),
        ...(authHeader ? { Authorization: authHeader } : {}),
        ...options.headers,
      },
    };

    const reqStartTime = Date.now();
    const req = httpModule.request(requestOptions, (res) => {
      let data = '';
      res.on('data', (chunk) => (data += chunk));
      res.on('end', () => {
        const elapsed = Date.now() - reqStartTime;
        console.error(`[TFS-MCP] ${requestOptions.method} ${urlObj.pathname} → ${res.statusCode} (${elapsed}ms, reqBody=${bodyStr ? bodyStr.length : 0}, respBody=${data.length})`);
        if (res.statusCode >= 200 && res.statusCode < 300) {
          try {
            resolve(JSON.parse(data));
          } catch {
            resolve(data);
          }
        } else {
          console.error('[TFS-MCP] PATCH body preview:', bodyStr ? bodyStr.substring(0, 500) : '(empty)');
          reject(new Error(`HTTP ${res.statusCode}: ${data}`));
        }
      });
    });

    req.on('error', reject);
    req.setTimeout(30000, () => {
      req.destroy();
      reject(new Error('Request timeout'));
    });

    if (bodyStr) {
      req.write(bodyStr);
    }
    req.end();
  });
}

// ============ 原始 HTTP 请求（非 JSON 场景） ============

function makeRawRequest(url, options = {}) {
  return new Promise((resolve, reject) => {
    const urlObj = new URL(url);
    const isHttps = urlObj.protocol === 'https:';
    const httpModule = isHttps ? https : http;

    const authHeader = state.patToken
      ? `Basic ${Buffer.from(':' + state.patToken).toString('base64')}`
      : null;

    const requestOptions = {
      hostname: urlObj.hostname,
      port: urlObj.port || (isHttps ? 443 : 80),
      path: urlObj.pathname + urlObj.search,
      method: options.method || 'GET',
      headers: {
        Accept: 'application/json, text/plain, application/octet-stream, */*',
        ...(authHeader ? { Authorization: authHeader } : {}),
        ...options.headers,
      },
    };

    const req = httpModule.request(requestOptions, (res) => {
      const chunks = [];
      res.on('data', (chunk) => chunks.push(chunk));
      res.on('end', () => {
        const body = Buffer.concat(chunks);
        resolve({
          statusCode: res.statusCode,
          headers: res.headers,
          body: body,
          bodyText: body.toString('utf-8'),
        });
      });
    });

    req.on('error', reject);
    req.setTimeout(30000, () => {
      req.destroy();
      reject(new Error('Request timeout'));
    });

    if (options.body) {
      const data = Buffer.isBuffer(options.body) ? options.body : Buffer.from(options.body);
      req.write(data);
    }
    req.end();
  });
}

function downloadFile(url, filePath, maxRedirects = 5) {
  return new Promise((resolve, reject) => {
    const urlObj = new URL(url);
    const isHttps = urlObj.protocol === 'https:';
    const httpModule = isHttps ? https : http;

    const authHeader = state.patToken
      ? `Basic ${Buffer.from(':' + state.patToken).toString('base64')}`
      : null;

    fs.mkdirSync(path.dirname(filePath), { recursive: true });

    const requestOptions = {
      hostname: urlObj.hostname,
      port: urlObj.port || (isHttps ? 443 : 80),
      path: urlObj.pathname + urlObj.search,
      method: 'GET',
      headers: {
        ...(authHeader ? { Authorization: authHeader } : {}),
      },
    };

    const req = httpModule.request(requestOptions, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        if (maxRedirects <= 0) {
          res.resume();
          return reject(new Error(`下载重定向超过限制: ${url}`));
        }
        return downloadFile(res.headers.location, filePath, maxRedirects - 1).then(resolve).catch(reject);
      }
      if (res.statusCode < 200 || res.statusCode >= 300) {
        res.resume();
        return reject(new Error(`HTTP ${res.statusCode} downloading ${url}`));
      }
      const stream = fs.createWriteStream(filePath);
      stream.on('error', reject);
      stream.on('finish', () => resolve(filePath));
      res.pipe(stream);
    });

    req.on('error', reject);
    req.setTimeout(60000, () => {
      req.destroy();
      reject(new Error('Download timeout'));
    });
    req.end();
  });
}

function uploadBinary(url, buffer, contentType) {
  return new Promise((resolve, reject) => {
    const urlObj = new URL(url);
    const isHttps = urlObj.protocol === 'https:';
    const httpModule = isHttps ? https : http;

    const authHeader = state.patToken
      ? `Basic ${Buffer.from(':' + state.patToken).toString('base64')}`
      : null;

    const requestOptions = {
      hostname: urlObj.hostname,
      port: urlObj.port || (isHttps ? 443 : 80),
      path: urlObj.pathname + urlObj.search,
      method: 'POST',
      headers: {
        'Content-Type': contentType || 'application/octet-stream',
        'Content-Length': buffer.length,
        ...(authHeader ? { Authorization: authHeader } : {}),
      },
    };

    const req = httpModule.request(requestOptions, (res) => {
      let data = '';
      res.on('data', (chunk) => (data += chunk));
      res.on('end', () => {
        if (res.statusCode >= 200 && res.statusCode < 300) {
          try {
            resolve(JSON.parse(data));
          } catch {
            resolve(data);
          }
        } else {
          reject(new Error(`HTTP ${res.statusCode}: ${data}`));
        }
      });
    });

    req.on('error', reject);
    req.setTimeout(60000, () => {
      req.destroy();
      reject(new Error('Upload timeout'));
    });
    req.write(buffer);
    req.end();
  });
}

function getCollectionUrl(collection) {
  if (collection && COLLECTIONS[collection]) {
    return COLLECTIONS[collection].url;
  }
  return COLLECTIONS[state.currentCollection]?.url || COLLECTIONS['WINNING-6.0'].url;
}

// ============ 工作项查询 ============

async function getWorkItem(id) {
  const url = `${getCollectionUrl()}/_apis/wit/workitems/${id}?$expand=all&api-version=4.1`;
  const result = await makeRequest(url);
  return formatWorkItem(result);
}

async function fetchRawWorkItem(id) {
  const url = `${getCollectionUrl()}/_apis/wit/workitems/${id}?$expand=all&api-version=4.1`;
  return await makeRequest(url);
}

async function fetchWorkItemFields(id, fields) {
  const fieldsStr = Array.isArray(fields) ? fields.join(',') : fields;
  const url = `${getCollectionUrl()}/_apis/wit/workitems/${id}?fields=${encodeURIComponent(fieldsStr)}&api-version=4.1`;
  return await makeRequest(url);
}

// 获取工作项修订历史（用于检测转派记录等）
async function getWorkItemRevisions(workItemId, collection) {
  if (!workItemId) {
    throw new Error('缺少必填参数: workItemId');
  }

  const collectionUrl = collection
    ? (COLLECTIONS[collection]?.url || getCollectionUrl(collection))
    : getCollectionUrl();

  const url = `${collectionUrl}/_apis/wit/workitems/${workItemId}/revisions?api-version=4.1`;
  const result = await makeRequest(url);

  if (!result.value || result.value.length === 0) {
    return {
      workItemId,
      revisionCount: 0,
      revisions: [],
      hasAssignmentChange: false,
      message: '该工作项无修订历史'
    };
  }

  const simplifiedRevisions = result.value.map(rev => ({
    rev: rev.rev,
    changedDate: rev.fields?.['System.ChangedDate'],
    changedBy: rev.fields?.['System.ChangedBy']?.displayName || rev.fields?.['System.ChangedBy'],
    state: rev.fields?.['System.State'],
    assignedTo: rev.fields?.['System.AssignedTo']?.displayName || rev.fields?.['System.AssignedTo'],
    reason: rev.fields?.['System.Reason']
  }));

  let hasAssignmentChange = false;
  for (let i = 1; i < result.value.length; i++) {
    const prevAssignedTo = result.value[i - 1].fields?.['System.AssignedTo'];
    const currAssignedTo = result.value[i].fields?.['System.AssignedTo'];

    const prevName = prevAssignedTo?.displayName || prevAssignedTo;
    const currName = currAssignedTo?.displayName || currAssignedTo;

    if (prevName && currName && prevName !== currName) {
      hasAssignmentChange = true;
      break;
    }
  }

  return {
    workItemId,
    revisionCount: result.value.length,
    revisions: simplifiedRevisions,
    hasAssignmentChange,
    message: `获取到 ${result.value.length} 个修订记录${hasAssignmentChange ? '，包含转派记录' : ''}`
  };
}

async function getWorkItemRevision(workItemId, revNumber) {
  if (!workItemId || !revNumber) {
    throw new Error('缺少必填参数: workItemId 和 revNumber');
  }
  const url = `${getCollectionUrl()}/_apis/wit/workitems/${workItemId}/revisions/${revNumber}?api-version=4.1`;
  const result = await makeRequest(url);
  return {
    rev: revNumber,
    history: result.fields?.['System.History'] || '',
    changedDate: result.fields?.['System.ChangedDate'],
    changedBy: result.fields?.['System.ChangedBy']?.displayName || result.fields?.['System.ChangedBy'],
  };
}

function chunkIdsByLength(ids, maxLen = 1800) {
  const chunks = [];
  let chunk = [];
  let len = 0;
  for (const id of ids) {
    const idLen = String(id).length + 1;
    if (chunk.length > 0 && len + idLen > maxLen) {
      chunks.push(chunk);
      chunk = [];
      len = 0;
    }
    chunk.push(id);
    len += idLen;
  }
  if (chunk.length > 0) chunks.push(chunk);
  return chunks;
}

async function getWorkItems(ids) {
  if (!ids || ids.length === 0) return [];
  const allResults = [];
  for (const chunk of chunkIdsByLength(ids)) {
    const idsStr = chunk.join(',');
    const url = `${getCollectionUrl()}/_apis/wit/workitems?ids=${idsStr}&$expand=all&api-version=4.1`;
    const result = await makeRequest(url);
    allResults.push(...(result.value || []).map(formatWorkItem));
  }
  return allResults;
}

async function getWorkItemsSummary(ids) {
  if (!ids || ids.length === 0) return [];
  const fields =
    'System.Id,System.Title,System.State,System.WorkItemType,System.AssignedTo,System.TeamProject,Microsoft.VSTS.Common.Priority,System.Tags,System.ChangedDate';
  const allResults = [];
  for (const chunk of chunkIdsByLength(ids)) {
    const idsStr = chunk.join(',');
    const url = `${getCollectionUrl()}/_apis/wit/workitems?ids=${idsStr}&fields=${fields}&api-version=4.1`;
    const result = await makeRequest(url);
    allResults.push(...(result.value || []).map(formatWorkItemSummary));
  }
  return allResults;
}

async function searchWorkItems(keyword, project, changedAfter, changedBefore, top, type) {
  validateDate(changedAfter);
  validateDate(changedBefore);
  let wiql = `
    SELECT [System.Id], [System.Title], [System.State], [System.WorkItemType]
    FROM WorkItems
    WHERE [System.Title] CONTAINS '${keyword}'
  `;

  if (project) {
    wiql += ` AND [System.TeamProject] = '${project}'`;
  }
  if (type) {
    const TYPE_MAP = { requirement: '需求', task: '任务', bug: 'Bug' };
    const tfsType = TYPE_MAP[type];
    if (!tfsType) {
      throw new Error(`不支持的类型: '${type}'。支持的值: requirement, task, bug`);
    }
    wiql += ` AND [System.WorkItemType] = '${tfsType}'`;
  }
  if (changedAfter) {
    wiql += ` AND [System.ChangedDate] >= '${changedAfter}'`;
  }
  if (changedBefore) {
    wiql += ` AND [System.ChangedDate] <= '${changedBefore}'`;
  }

  wiql += ' ORDER BY [System.ChangedDate] DESC';

  const results = await queryWorkItems(wiql);
  if (top && top > 0) return results.slice(0, top);
  return results;
}

async function queryWorkItems(wiql, useSummary = false) {
  const url = `${getCollectionUrl()}/_apis/wit/wiql?api-version=4.1`;
  const result = await makeRequest(url, {
    method: 'POST',
    body: { query: wiql },
  });

  if (!result.workItems || result.workItems.length === 0) {
    return [];
  }

  const ids = result.workItems.map((wi) => wi.id);

  const BATCH_SIZE = 200;
  const allResults = [];

  for (let i = 0; i < ids.length; i += BATCH_SIZE) {
    const batchIds = ids.slice(i, i + BATCH_SIZE);
    const batchResult = useSummary
      ? await getWorkItemsSummary(batchIds)
      : await getWorkItems(batchIds);
    if (batchResult && batchResult.length > 0) {
      allResults.push(...batchResult);
    }
  }

  return allResults;
}

async function queryWorkItemsAllCollections(wiql) {
  const allResults = [];
  const collectionCounts = [];
  const collectionNames = Object.keys(COLLECTIONS);
  const originalCollection = state.currentCollection;

  for (const collectionName of collectionNames) {
    try {
      setCollection(collectionName);
      const results = await queryWorkItems(wiql, true);
      if (results && results.length > 0) {
        for (const item of results) {
          item.collection = collectionName;
        }
        allResults.push(...results);
        collectionCounts.push({ collection: collectionName, count: results.length });
      }
    } catch (error) {
      console.error(`[TFS-MCP] Collection ${collectionName} query failed:`, error.message);
    }
  }

  setCollection(originalCollection);

  allResults.sort((a, b) => {
    const dateA = a.changedDate ? new Date(a.changedDate) : new Date(0);
    const dateB = b.changedDate ? new Date(b.changedDate) : new Date(0);
    return dateB - dateA;
  });

  return {
    items: allResults,
    totalCount: allResults.length,
    collectionCounts,
  };
}

async function getWorkItemsByCustomer(
  customerName,
  stateIn,
  excludeStates,
  changedAfter,
  changedBefore,
  outputDir,
  top
) {
  validateDate(changedAfter);
  validateDate(changedBefore);
  let wiql = `
    SELECT [System.Id], [System.Title], [System.State], [System.WorkItemType],
           [Winning.Custom.Name], [System.TeamProject], [System.AssignedTo], [System.ChangedDate]
    FROM WorkItems
    WHERE [Winning.Custom.Name] CONTAINS '${customerName}'
    AND [System.WorkItemType] = '需求'
  `;

  if (stateIn && stateIn.length > 0) {
    const states = stateIn.map((s) => `'${s}'`).join(', ');
    wiql += ` AND [System.State] IN (${states})`;
  } else if (excludeStates && excludeStates.length > 0) {
    const states = excludeStates.map((s) => `'${s}'`).join(', ');
    wiql += ` AND [System.State] NOT IN (${states})`;
  } else {
    wiql += ` AND [System.State] <> 'Closed'`;
  }

  if (changedAfter) {
    wiql += ` AND [System.ChangedDate] >= '${changedAfter}'`;
  }
  if (changedBefore) {
    wiql += ` AND [System.ChangedDate] <= '${changedBefore}'`;
  }

  wiql += ' ORDER BY [System.ChangedDate] DESC';
  const result = await queryWorkItemsAllCollections(wiql);

  if (top && top > 0) {
    result.items = result.items.slice(0, top);
    result.totalCount = result.items.length;
  }

  const filePath = writeCsvFile(result.items, customerName, outputDir);

  return {
    customerName,
    totalCount: result.totalCount,
    collectionCounts: result.collectionCounts,
    file: filePath,
  };
}

async function getMyTasks(project, changedAfter, changedBefore, top) {
  validateDate(changedAfter);
  validateDate(changedBefore);
  let wiql = `
    SELECT [System.Id], [System.Title], [System.State], [System.AssignedTo]
    FROM WorkItems
    WHERE [System.WorkItemType] = 'Task'
    AND [System.State] <> 'Closed'
    AND [System.AssignedTo] = @me
  `;

  if (project) {
    wiql += ` AND [System.TeamProject] = '${project}'`;
  }
  if (changedAfter) {
    wiql += ` AND [System.ChangedDate] >= '${changedAfter}'`;
  }
  if (changedBefore) {
    wiql += ` AND [System.ChangedDate] <= '${changedBefore}'`;
  }

  wiql += ' ORDER BY [System.ChangedDate] DESC';

  const results = await queryWorkItems(wiql);
  if (top && top > 0) return results.slice(0, top);
  return results;
}

async function getOpenBugs(project, changedAfter, changedBefore, top) {
  validateDate(changedAfter);
  validateDate(changedBefore);
  let wiql = `
    SELECT [System.Id], [System.Title], [System.State], [Microsoft.VSTS.Common.Severity]
    FROM WorkItems
    WHERE [System.WorkItemType] = 'Bug'
    AND [System.State] <> 'Closed'
  `;

  if (project) {
    wiql += ` AND [System.TeamProject] = '${project}'`;
  }
  if (changedAfter) {
    wiql += ` AND [System.ChangedDate] >= '${changedAfter}'`;
  }
  if (changedBefore) {
    wiql += ` AND [System.ChangedDate] <= '${changedBefore}'`;
  }

  wiql += ' ORDER BY [System.CreatedDate] DESC';

  const results = await queryWorkItems(wiql);
  if (top && top > 0) return results.slice(0, top);
  return results;
}

async function getRecentResolved(days = 7, project, top) {
  const startDate = new Date();
  startDate.setDate(startDate.getDate() - days);
  const startDateStr = startDate.toISOString().split('T')[0];

  let wiql = `
    SELECT [System.Id], [System.Title], [System.WorkItemType], [System.State], [System.AssignedTo], [System.ChangedDate]
    FROM WorkItems
    WHERE [System.State] IN ('Resolved', 'Closed')
    AND [System.ChangedDate] >= '${startDateStr}'
  `;

  if (project) {
    wiql += ` AND [System.TeamProject] = '${project}'`;
  }

  wiql += ' ORDER BY [System.ChangedDate] DESC';

  const results = await queryWorkItems(wiql);
  if (top && top > 0) return results.slice(0, top);
  return results;
}

async function updateWorkItem(id, operations) {
  const url = `${getCollectionUrl()}/_apis/wit/workitems/${id}?api-version=4.1`;
  const result = await makeRequest(url, {
    method: 'PATCH',
    headers: { 'Content-Type': 'application/json-patch+json' },
    body: operations,
  });
  const fields = result.fields || {};
  return {
    id: result.id,
    rev: result.rev,
    title: fields['System.Title'] || '',
    state: fields['System.State'] || '',
    type: fields['System.WorkItemType'] || '',
    assignedTo:
      fields['System.AssignedTo']?.displayName || fields['System.AssignedTo'] || '',
    project: fields['System.TeamProject'] || '',
    tags: fields['System.Tags'] || '',
    priority: fields['Microsoft.VSTS.Common.Priority'],
    changedDate: fields['System.ChangedDate'],
    url: result._links?.html?.href,
  };
}

async function updateWorkItemState(id, updateState, comment) {
  const operations = [{ op: 'replace', path: '/fields/System.State', value: updateState }];
  if (comment) {
    operations.push({ op: 'add', path: '/fields/System.History', value: comment });
  }
  return await updateWorkItem(id, operations);
}

async function updateAssignedTo(id, assignedTo, comment) {
  const operations = [{ op: 'replace', path: '/fields/System.AssignedTo', value: assignedTo }];
  if (comment) {
    operations.push({ op: 'add', path: '/fields/System.History', value: comment });
  }
  return await updateWorkItem(id, operations);
}

async function addComment(id, comment) {
  const operations = [{ op: 'add', path: '/fields/System.History', value: comment }];
  return await updateWorkItem(id, operations);
}

async function createWorkItem(workItemType, operations, project) {
  const encodedType = encodeURIComponent(workItemType);
  const url = project
    ? `${getCollectionUrl()}/${project}/_apis/wit/workitems/\$${encodedType}?api-version=4.1`
    : `${getCollectionUrl()}/_apis/wit/workitems/\$${encodedType}?api-version=4.1`;
  const result = await makeRequest(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json-patch+json' },
    body: operations,
  });
  return formatWorkItem(result);
}

// ============ 工作项关系 ============

async function getWorkItemRelations(id, direction = 'all') {
  const url = `${getCollectionUrl()}/_apis/wit/workitems/${id}?$expand=relations&api-version=4.1`;
  const result = await makeRequest(url);

  const relations = result.relations || [];
  const filteredRelations = relations
    .filter((r) => {
      if (direction === 'parent') {
        return r.rel === 'System.LinkTypes.Hierarchy-Reverse';
      } else if (direction === 'children') {
        return r.rel === 'System.LinkTypes.Hierarchy-Forward' || r.rel === 'Winning.RelatedRequirements-Forward';
      }
      return r.rel.startsWith('System.LinkTypes.Hierarchy') || r.rel === 'Winning.RelatedRequirements-Forward' || r.rel === 'AttachedFile';
    })
    .map((r) => {
      const urlParts = r.url.split('/');
      const lastSegment = urlParts[urlParts.length - 1];
      let type;
      if (r.rel === 'System.LinkTypes.Hierarchy-Reverse') {
        type = 'parent';
      } else if (r.rel === 'Winning.RelatedRequirements-Forward') {
        type = 'related-requirement';
      } else if (r.rel === 'AttachedFile') {
        type = 'attachment';
      } else {
        type = 'child';
      }
      const item = {
        type,
        linkType: r.rel,
        url: r.url,
      };
      if (type === 'attachment') {
        item.name = r.attributes?.name || null;
        item.size = r.attributes?.resourceSize || null;
      } else {
        item.id = parseInt(lastSegment);
        item.title = r.title || null;
      }
      return item;
    });

  return {
    workItemId: id,
    direction,
    relations: filteredRelations,
  };
}

// ============ 工作项代码提交 ============

async function getWorkItemCommits(workItemId, top = 100, includeChildren = true) {
  const workItemUrl = `${getCollectionUrl()}/_apis/wit/workitems/${workItemId}?$expand=all&api-version=4.1`;
  const workItemResult = await makeRequest(workItemUrl);

  const project = workItemResult.fields?.['System.TeamProject'];
  const workItemTitle = workItemResult.fields?.['System.Title'];
  const workItemType = workItemResult.fields?.['System.WorkItemType'];

  if (!project) {
    return { workItemId, commits: [], message: '无法确定工作项所属项目' };
  }

  let searchIds = [workItemId];
  let childWorkItems = [];

  const isRequirement = ['Requirement', 'User Story', 'Feature', 'Epic'].includes(workItemType);
  if (includeChildren && isRequirement && workItemResult.relations) {
    const childIds = workItemResult.relations
      .filter((r) => r.rel === 'System.LinkTypes.Hierarchy-Forward')
      .map((r) => {
        const urlParts = r.url.split('/');
        return parseInt(urlParts[urlParts.length - 1]);
      })
      .filter((id) => !isNaN(id));

    if (childIds.length > 0) {
      searchIds = [workItemId, ...childIds];

      try {
        const childItems = await getWorkItems(childIds);
        childWorkItems = childItems.map((wi) => ({
          id: wi.id,
          title: wi.title,
          type: wi.type,
          state: wi.state,
        }));
      } catch {
        // 忽略获取子工作项详情的错误
      }
    }
  }

  const allCommits = [];
  const allPullRequests = [];
  const processedCommitIds = new Set();
  const processedPRIds = new Set();

  for (const wiId of searchIds) {
    try {
      const wiUrl = `${getCollectionUrl()}/_apis/wit/workitems/${wiId}?$expand=all&api-version=4.1`;
      const wiResult = await makeRequest(wiUrl);

      if (wiResult.relations) {
        for (const rel of wiResult.relations) {
          if (rel.rel === 'ArtifactLink' && rel.url?.startsWith('vstfs:///Git/Commit/')) {
            const encodedPart = rel.url.replace('vstfs:///Git/Commit/', '');
            const decodedPart = decodeURIComponent(encodedPart);
            const parts = decodedPart.split('/');
            if (parts.length >= 3) {
              const repositoryId = parts[1];
              const commitId = parts[2];

              const commitKey = `${repositoryId}-${commitId}`;
              if (processedCommitIds.has(commitKey)) continue;
              processedCommitIds.add(commitKey);

              try {
                const commitDetailUrl = `${getCollectionUrl()}/_apis/git/repositories/${repositoryId}/commits/${commitId}?api-version=4.1`;
                const commitDetail = await makeRequest(commitDetailUrl);

                allCommits.push({
                  commitId: commitDetail.commitId,
                  shortId: commitDetail.commitId.substring(0, 8),
                  message: commitDetail.comment,
                  author: commitDetail.author?.displayName || commitDetail.author?.name,
                  date: commitDetail.author?.date || commitDetail.commitDate,
                  repository: commitDetail.repository?.name || repositoryId,
                  repositoryId: repositoryId,
                  linkedWorkItems: [wiId],
                  changes: commitDetail.changes?.length || 0,
                });
              } catch {
                allCommits.push({
                  commitId,
                  shortId: commitId.substring(0, 8),
                  repositoryId,
                  linkedWorkItems: [wiId],
                });
              }
            }
          }

          if (rel.rel === 'ArtifactLink' && rel.url?.startsWith('vstfs:///Git/PullRequestId/')) {
            const encodedPart = rel.url.replace('vstfs:///Git/PullRequestId/', '');
            const decodedPart = decodeURIComponent(encodedPart);
            const parts = decodedPart.split('/');
            if (parts.length >= 3) {
              const repositoryId = parts[1];
              const pullRequestId = parts[2];

              const prKey = `${repositoryId}-${pullRequestId}`;
              if (processedPRIds.has(prKey)) continue;
              processedPRIds.add(prKey);

              try {
                const prDetailUrl = `${getCollectionUrl()}/_apis/git/repositories/${repositoryId}/pullRequests/${pullRequestId}?api-version=4.1`;
                const prDetail = await makeRequest(prDetailUrl);

                allPullRequests.push({
                  pullRequestId: prDetail.pullRequestId,
                  title: prDetail.title,
                  status: prDetail.status,
                  sourceBranch: prDetail.sourceRefName?.replace('refs/heads/', ''),
                  targetBranch: prDetail.targetRefName?.replace('refs/heads/', ''),
                  author: prDetail.createdBy?.displayName,
                  authorEmail: prDetail.createdBy?.uniqueName,
                  createdDate: prDetail.creationDate,
                  completedDate: prDetail.closedDate || prDetail.mergeCompletedDate,
                  mergeCommitId: prDetail.lastMergeCommit?.commitId,
                  repository: prDetail.repository?.name || repositoryId,
                  repositoryId: repositoryId,
                  linkedWorkItems: [wiId],
                  url: `${TFS_SERVER_URL}/${state.currentCollection}/_git/${prDetail.repository?.name || repositoryId}/pullrequest/${prDetail.pullRequestId}`,
                });
              } catch {
                allPullRequests.push({
                  pullRequestId: parseInt(pullRequestId),
                  repositoryId,
                  linkedWorkItems: [wiId],
                });
              }
            }
          }
        }
      }
    } catch {
      // 忽略单个工作项的错误
    }
  }

  const commitsByWorkItem = {};
  for (const commit of allCommits) {
    for (const linkedId of commit.linkedWorkItems) {
      if (!commitsByWorkItem[linkedId]) {
        commitsByWorkItem[linkedId] = [];
      }
      commitsByWorkItem[linkedId].push(commit);
    }
  }

  return {
    workItemId,
    project,
    workItemTitle,
    workItemType,
    isRequirement,
    childWorkItems,
    totalSearchedIds: searchIds.length,
    totalCommits: allCommits.length,
    totalPullRequests: allPullRequests.length,
    commits: allCommits,
    pullRequests: allPullRequests,
    commitsByWorkItem,
  };
}

// ============ 项目/集合 ============

const { PROJECT_TO_COLLECTION: PTC, PROJECTS: PROJ } = require('./tfs-constants');

async function getProjects() {
  return Object.entries(PROJ).map(([name, id]) => ({
    id,
    name,
    collection: PTC[name] || 'WINNING-6.0',
  }));
}

function getCollections() {
  return Object.values(COLLECTIONS);
}

function setCollection(name) {
  if (!COLLECTIONS[name]) {
    throw new Error(`集合不存在: ${name}`);
  }
  state.currentCollection = name;
  saveConfig();
  return { success: true, collection: name };
}

// ============ Git 操作 ============

async function getRepositories(project) {
  const url = `${getCollectionUrl()}/_apis/git/repositories?api-version=4.1`;
  const result = await makeRequest(url);

  const repos = result.value || [];
  if (project) {
    return repos
      .filter((r) => r.project?.name === project)
      .map((r) => ({
        id: r.id,
        name: r.name,
        defaultBranch: r.defaultBranch,
        remoteUrl: r.remoteUrl,
      }));
  }

  return repos.map((r) => ({
    id: r.id,
    name: r.name,
    project: r.project?.name,
    defaultBranch: r.defaultBranch,
    remoteUrl: r.remoteUrl,
  }));
}

async function getCommits(repositoryId, top = 20, fromDate, toDate, project) {
  validateDate(fromDate);
  validateDate(toDate);
  const base = project
    ? `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}`
    : `${getCollectionUrl()}/_apis/git/repositories/${repositoryId}`;
  let url = `${base}/commits?top=${top}&api-version=4.1`;
  if (fromDate) url += `&searchCriteria.fromDate=${encodeURIComponent(fromDate)}`;
  if (toDate) url += `&searchCriteria.toDate=${encodeURIComponent(toDate)}`;
  const result = await makeRequest(url);

  return (result.value || []).map((c) => ({
    commitId: c.commitId,
    comment: c.comment,
    author: {
      name: c.author?.name,
      date: c.author?.date,
    },
    workItems: c.workItems?.map((wi) => ({ id: wi.id })),
  }));
}

async function getPullRequest(repositoryId, pullRequestId, project) {
  const base = project
    ? `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}`
    : `${getCollectionUrl()}/_apis/git/repositories/${repositoryId}`;
  const url = `${base}/pullRequests/${pullRequestId}?api-version=4.1`;
  const result = await makeRequest(url);

  return {
    pullRequestId: result.pullRequestId,
    title: result.title,
    description: result.description,
    status: result.status,
    sourceBranch: result.sourceRefName?.replace('refs/heads/', ''),
    targetBranch: result.targetRefName?.replace('refs/heads/', ''),
    author: {
      id: result.createdBy?.id,
      displayName: result.createdBy?.displayName,
      uniqueName: result.createdBy?.uniqueName,
    },
    reviewers: (result.reviewers || []).map((r) => ({
      id: r.id,
      displayName: r.displayName,
      vote: r.vote,
      voteDescription: r.vote === 5 ? '批准' : r.vote === -5 ? '拒绝' : '未投票',
    })),
    createdDate: result.creationDate,
    completedDate: result.closedDate || result.mergeCompletedDate,
    mergeStatus: result.mergeStatus,
    mergeCommitId: result.lastMergeCommit?.commitId,
    mergeCommitMessage: result.lastMergeCommit?.comment,
    repository: {
      id: result.repository?.id || repositoryId,
      name: result.repository?.name,
    },
    project: {
      id: result.repository?.project?.id,
      name: result.repository?.project?.name,
    },
    workItems: (result.workItems || []).map((wi) => ({
      id: wi.id,
      url: wi.url,
    })),
    url: `${TFS_SERVER_URL}/${state.currentCollection}/_git/${result.repository?.name || repositoryId}/pullrequest/${result.pullRequestId}`,
  };
}

async function getPullRequestCommits(repositoryId, pullRequestId, top, project) {
  const topParam = top ? `&$top=${top}` : '';
  const base = project
    ? `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}`
    : `${getCollectionUrl()}/_apis/git/repositories/${repositoryId}`;
  const url = `${base}/pullRequests/${pullRequestId}/commits?api-version=4.1${topParam}`;
  const result = await makeRequest(url);

  return (result.value || []).map((c) => ({
    commitId: c.commitId,
    shortId: c.commitId?.substring(0, 8),
    comment: c.comment,
    author: {
      name: c.author?.name,
      displayName: c.author?.displayName,
      date: c.author?.date,
    },
    url: c.remoteUrl,
  }));
}

async function checkCommitWorkItems(repositoryId, commitId, project) {
  const base = project
    ? `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}`
    : `${getCollectionUrl()}/_apis/git/repositories/${repositoryId}`;
  const url = `${base}/commits/${commitId}?api-version=4.1`;
  const result = await makeRequest(url);

  const workItems = result.workItems || [];
  return {
    commitId,
    hasWorkItems: workItems.length > 0,
    workItemCount: workItems.length,
    workItems: workItems.map((wi) => wi.id),
  };
}

// ============ 格式化函数 ============

function formatWorkItem(wi) {
  if (!wi) return null;
  const fields = wi.fields || {};

  const demandAnalysisHtml = fields['Winning.Demand.Analysis'] || '';
  const demandAnalysis = demandAnalysisHtml
    .replace(/<br\s*\/?>/gi, '\n')
    .replace(/<\/div>/gi, '\n')
    .replace(/<[^>]+>/g, '')
    .replace(/&nbsp;/g, ' ')
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .trim();

  return {
    id: wi.id,
    title: fields['System.Title'] || '',
    state: fields['System.State'] || '',
    type: fields['System.WorkItemType'] || '',
    assignedTo: fields['System.AssignedTo']?.displayName || fields['System.AssignedTo'] || '',
    project: fields['System.TeamProject'] || '',
    description: fields['System.Description'] || '',
    requirementAnalysis: demandAnalysis,
    acceptanceCriteria: fields['Microsoft.VSTS.Common.AcceptanceCriteria'] || '',
    priority: fields['Microsoft.VSTS.Common.Priority'],
    severity: fields['Microsoft.VSTS.Common.Severity'] || '',
    tags: fields['System.Tags'] || '',
    reason: fields['System.Reason'] || '',
    createdDate: fields['System.CreatedDate'],
    changedDate: fields['System.ChangedDate'],
    createdBy: fields['System.CreatedBy']?.displayName || fields['System.CreatedBy'] || '',
    changedBy: fields['System.ChangedBy']?.displayName || fields['System.ChangedBy'] || '',
    devLeader: fields['Winning.Dev.Leader']?.displayName || fields['Winning.Dev.Leader'] || '',
    testLeader: fields['Winning.Test.Leader']?.displayName || fields['Winning.Test.Leader'] || '',
    prodLeader: fields['Winning.Prod.Leader']?.displayName || fields['Winning.Prod.Leader'] || '',
    productName: fields['Winning.Product.Name'] || '',
    fields,
    url: wi._links?.html?.href,
  };
}

function formatWorkItemSummary(wi) {
  if (!wi) return null;
  const fields = wi.fields || {};
  return {
    id: wi.id,
    title: fields['System.Title'] || '',
    state: fields['System.State'] || '',
    type: fields['System.WorkItemType'] || '',
    assignedTo: fields['System.AssignedTo']?.displayName || fields['System.AssignedTo'] || '',
    project: fields['System.TeamProject'] || '',
    priority: fields['Microsoft.VSTS.Common.Priority'],
    tags: fields['System.Tags'] || '',
    changedDate: fields['System.ChangedDate'],
    collection: '',
  };
}

// ============ CSV 导出 ============

function escapeCsvField(value) {
  if (value == null) return '';
  const str = String(value);
  if (str.includes(',') || str.includes('"') || str.includes('\n') || str.includes('\r')) {
    return '"' + str.replace(/"/g, '""') + '"';
  }
  return str;
}

function writeCsvFile(items, customerName, outputDir) {
  const dir = outputDir || process.cwd();
  const now = new Date();
  const ts = now.toISOString().replace(/[-:T]/g, '').substring(0, 14);
  const filename = `tfs-export-${customerName}-${ts}.csv`;
  const filePath = path.join(dir, filename);

  const header = 'ID,标题,状态,负责人,项目,集合,优先级,标签,最后修改时间';
  const rows = items.map((item) =>
    [
      escapeCsvField(item.id),
      escapeCsvField(item.title),
      escapeCsvField(item.state),
      escapeCsvField(item.assignedTo),
      escapeCsvField(item.project),
      escapeCsvField(item.collection),
      escapeCsvField(item.priority),
      escapeCsvField(item.tags),
      escapeCsvField(item.changedDate ? new Date(item.changedDate).toLocaleString('zh-CN') : ''),
    ].join(',')
  );

  const csv = '\uFEFF' + header + '\n' + rows.join('\n') + '\n';
  fs.writeFileSync(filePath, csv, 'utf-8');
  return filePath;
}

// ============ WIQL 查询 ============

async function queryWiql(wiql, project) {
  const baseUrl = project
    ? `${getCollectionUrl()}/${project}/_apis/wit/wiql?api-version=4.1`
    : `${getCollectionUrl()}/_apis/wit/wiql?api-version=4.1`;
  const result = await makeRequest(baseUrl, { method: 'POST', body: { query: wiql } });

  // FROM WorkItems → result.workItems
  if (result.workItems && result.workItems.length > 0) {
    const ids = result.workItems.map((wi) => wi.id);
    return getWorkItemsSummary(ids);
  }

  // FROM workitemLinks → result.workItemRelations (TFS 2018 返回空数组而非报错)
  if (result.workItemRelations && result.workItemRelations.length > 0) {
    const idSet = new Set();
    for (const rel of result.workItemRelations) {
      if (rel.source) idSet.add(rel.source.id);
      if (rel.target) idSet.add(rel.target.id);
    }
    const ids = [...idSet];
    if (ids.length === 0) return [];
    const items = await getWorkItemsSummary(ids);
    return items.map((item) => {
      const related = result.workItemRelations.filter(
        (r) => r.source?.id === item.id || r.target?.id === item.id
      );
      if (related.length > 0) {
        item.relations = related.map((r) => ({
          source: r.source?.id ?? null,
          target: r.target?.id ?? null,
          linkType: r.rel,
        }));
      }
      return item;
    });
  }

  return [];
}

async function runSavedQuery(queryId, project) {
  if (!project) {
    throw new Error('必须指定 project 参数。TFS 2018 要求查询 URL 中包含项目名称。');
  }
  const baseUrl = `${getCollectionUrl()}/${encodeURIComponent(project)}/_apis/wit/queries/${queryId}?$expand=clauses&api-version=4.1`;
  const queryDef = await makeRequest(baseUrl);

  if (!queryDef.wiql) {
    throw new Error(`查询 ${queryId} 未找到或无法获取 WIQL`);
  }

  // Execute WIQL to get IDs
  const wiqlUrl = `${getCollectionUrl()}/${encodeURIComponent(project)}/_apis/wit/wiql?api-version=4.1`;
  const wiqlResult = await makeRequest(wiqlUrl, { method: 'POST', body: { query: queryDef.wiql } });

  if (!wiqlResult.workItems || wiqlResult.workItems.length === 0) {
    return { totalCount: 0, items: [], message: '查询无结果' };
  }

  const ids = wiqlResult.workItems.map((wi) => wi.id);

  // Fetch full details in chunks
  const items = await getWorkItemsSummary(ids);

  // Write to file
  const outputDir = process.cwd();
  const now = new Date();
  const ts = now.toISOString().replace(/[-:T]/g, '').substring(0, 14);
  const filename = `tfs-query-${queryId.substring(0, 8)}-${ts}.json`;
  const filePath = path.join(outputDir, filename);

  fs.writeFileSync(filePath, JSON.stringify(items, null, 2), 'utf-8');

  return {
    totalCount: items.length,
    file: filePath,
    queryId,
    project,
    queryName: queryDef.name || '',
    preview: items.slice(0, 5).map((item) => ({
      id: item.id,
      title: item.title,
      state: item.state,
      type: item.type,
      tags: item.tags,
    })),
  };
}

// ============ 附件 ============

async function listAttachments(workItemId) {
  const rawWorkItem = await fetchRawWorkItem(workItemId);
  if (!rawWorkItem) return [];

  return (rawWorkItem.relations || [])
    .filter((r) => r.rel === 'AttachedFile')
    .map((r, idx) => {
      const urlObj = new URL(r.url);
      const name = urlObj.searchParams.get('fileName') || `attachment-${idx}`;
      return {
        id: idx,
        name,
        url: r.url,
        comment: r.attributes?.comment || '',
      };
    });
}

async function downloadAttachments(workItemId, targetDir) {
  const dir = targetDir || path.join(process.cwd(), 'PRD', String(workItemId));
  const attachments = await listAttachments(workItemId);

  const results = { success: [], failed: [] };
  for (const att of attachments) {
    const filePath = path.join(dir, att.name);
    try {
      await downloadFile(att.url, filePath);
      results.success.push({ name: att.name, path: filePath });
    } catch (err) {
      results.failed.push({ name: att.name, error: err.message });
    }
  }
  return results;
}

async function uploadAttachment(workItemId, filePath, fileName, comment) {
  const resolvedName = fileName || path.basename(filePath);
  const fileBuffer = fs.readFileSync(filePath);

  // Step 1: Upload attachment
  const uploadUrl = `${getCollectionUrl()}/_apis/wit/attachments?fileName=${encodeURIComponent(resolvedName)}&api-version=4.1`;
  const uploadResult = await uploadBinary(uploadUrl, fileBuffer);

  // Step 2: Remove existing attachment with same name
  const rawWorkItem = await fetchRawWorkItem(workItemId);
  const existingRelation = (rawWorkItem.relations || []).find(
    (r) => r.rel === 'AttachedFile' && new URL(r.url).searchParams.get('fileName') === resolvedName
  );

  if (existingRelation) {
    await makeRequest(`${getCollectionUrl()}/_apis/wit/workitems/${workItemId}?api-version=4.1`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json-patch+json' },
      body: [{ op: 'remove', path: '/relations/-', value: existingRelation }],
    });
  }

  // Step 3: Link attachment to work item
  const attachmentUrl = uploadResult.url;
  const linkOps = [
    {
      op: 'add',
      path: '/relations/-',
      value: {
        rel: 'AttachedFile',
        url: attachmentUrl,
        attributes: { comment: comment || `Uploaded: ${resolvedName}` },
      },
    },
  ];

  await makeRequest(`${getCollectionUrl()}/_apis/wit/workitems/${workItemId}?api-version=4.1`, {
    method: 'PATCH',
    headers: { 'Content-Type': 'application/json-patch+json' },
    body: linkOps,
  });

  return {
    success: true,
    workItemId,
    fileName: resolvedName,
    size: fileBuffer.length,
    message: `成功上传附件 ${resolvedName} 到工作项 ${workItemId}`,
  };
}

// ============ Git 分支 ============

async function listBranches(repositoryId, project, top) {
  const url = `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}/refs?api-version=4.1&filter=heads/`;
  const result = await makeRequest(url);

  const branches = (result.value || []).map((ref) => ({
    name: ref.name?.replace('refs/heads/', ''),
    objectId: ref.objectId,
    creator: ref.creator?.displayName,
    isLocked: ref.isLocked,
  }));
  if (top && top > 0) return branches.slice(0, top);
  return branches;
}

async function getBranch(repositoryId, project, branchName) {
  const name = branchName.startsWith('refs/heads/') ? branchName : `heads/${branchName}`;
  const url = `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}/refs?api-version=4.1&filter=${encodeURIComponent(name)}`;
  const result = await makeRequest(url);

  const refs = result.value || [];
  if (refs.length === 0) {
    throw new Error(`分支 '${branchName}' 不存在`);
  }

  const ref = refs[0];
  return {
    name: ref.name?.replace('refs/heads/', ''),
    objectId: ref.objectId,
    creator: ref.creator?.displayName,
    isLocked: ref.isLocked,
    url: ref.url,
  };
}

async function getBranchDiffs(repositoryId, project, baseBranch, targetBranch, top) {
  const url = `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}/commitsBatch?api-version=4.1`;
  const body = {
    query: { includeLink: true },
    $top: top || 100,
    searchCriteria: {
      fromCommit: baseBranch.startsWith('refs/heads/') ? baseBranch : `refs/heads/${baseBranch}`,
      toCommit: targetBranch.startsWith('refs/heads/')
        ? targetBranch
        : `refs/heads/${targetBranch}`,
    },
  };

  const result = await makeRequest(url, { method: 'POST', body });

  return (result.value || []).map((c) => ({
    commitId: c.commitId,
    shortId: c.commitId?.substring(0, 8),
    comment: c.comment,
    author: c.author?.displayName || c.author?.name,
    date: c.author?.date,
    url: c.remoteUrl,
  }));
}

// ============ Pull Request 完整操作 ============

async function createPullRequest(
  repositoryId,
  project,
  sourceRefName,
  targetRefName,
  title,
  description
) {
  const url = `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}/pullrequests?api-version=4.1`;
  const body = {
    sourceRefName: sourceRefName.startsWith('refs/')
      ? sourceRefName
      : `refs/heads/${sourceRefName}`,
    targetRefName: targetRefName.startsWith('refs/')
      ? targetRefName
      : `refs/heads/${targetRefName}`,
    title,
    description: description || '',
  };

  const result = await makeRequest(url, { method: 'POST', body });

  return {
    pullRequestId: result.pullRequestId,
    title: result.title,
    status: result.status,
    sourceBranch: result.sourceRefName?.replace('refs/heads/', ''),
    targetBranch: result.targetRefName?.replace('refs/heads/', ''),
    createdBy: result.createdBy?.displayName,
    createdDate: result.creationDate,
    url: result.url,
    webUrl: `${TFS_SERVER_URL}/${state.currentCollection}/_git/${result.repository?.name || repositoryId}/pullrequest/${result.pullRequestId}`,
  };
}

async function listPullRequests(repositoryId, project, status, top) {
  const statusParam = status || 'active';
  const topParam = top || 20;

  if (repositoryId) {
    const url = `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}/pullrequests?status=${statusParam}&$top=${topParam}&api-version=4.1`;
    const result = await makeRequest(url);
    return (result.value || []).map(formatPullRequestSummary);
  }

  // No repositoryId: query all repos in project
  const repos = await getRepositories(project);
  const allPRs = [];
  for (const repo of repos) {
    try {
      const prUrl = `${getCollectionUrl()}/${project}/_apis/git/repositories/${repo.id}/pullrequests?status=${statusParam}&$top=50&api-version=4.1`;
      const prResult = await makeRequest(prUrl);
      for (const pr of prResult.value || []) {
        allPRs.push(formatPullRequestSummary(pr));
      }
    } catch {
      // Skip repos with no PRs
    }
  }
  allPRs.sort((a, b) => new Date(b.createdDate) - new Date(a.createdDate));
  return allPRs.slice(0, topParam);
}

function formatPullRequestSummary(pr) {
  return {
    pullRequestId: pr.pullRequestId,
    title: pr.title,
    status: pr.status,
    sourceBranch: pr.sourceRefName?.replace('refs/heads/', ''),
    targetBranch: pr.targetRefName?.replace('refs/heads/', ''),
    createdBy: pr.createdBy?.displayName,
    createdDate: pr.creationDate,
    repository: pr.repository?.name,
    isDraft: pr.isDraft,
  };
}

async function getPullRequestDiffs(repositoryId, project, pullRequestId, top) {
  try {
    const iterUrl = `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}/pullRequests/${pullRequestId}/iterations?api-version=4.1`;
    const iterations = await makeRequest(iterUrl);
    const iters = iterations.value || [];

    if (iters.length === 0) {
      return { pullRequestId, changes: [], message: 'PR 没有可用的迭代信息' };
    }

    const latestIter = iters[iters.length - 1];
    const changesUrl = `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}/pullRequests/${pullRequestId}/iterations/${latestIter.id}/changes?$top=${top || 100}&api-version=4.1`;
    const changesResult = await makeRequest(changesUrl);

    return {
      pullRequestId,
      iterationId: latestIter.id,
      changes: (changesResult.changeEntries || []).map((c) => ({
        changeId: c.changeId,
        changeType: c.changeType,
        path: c.item?.path,
        objectType: c.item?.gitObjectType,
      })),
    };
  } catch (err) {
    return {
      pullRequestId,
      changes: [],
      message: `无法获取 PR 变更详情: ${err.message}`,
    };
  }
}

async function getPullRequestWorkItems(repositoryId, project, pullRequestId, top) {
  const topParam = top ? `&$top=${top}` : '';
  const url = `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}/pullRequests/${pullRequestId}/workitems?api-version=4.1${topParam}`;
  const result = await makeRequest(url);

  const refs = result.value || [];
  if (refs.length === 0) return [];

  const ids = refs.map((r) => parseInt(r.id));
  try {
    return await getWorkItemsSummary(ids);
  } catch {
    return refs.map((r) => ({ id: r.id, url: r.url }));
  }
}

async function addPullRequestComment(repositoryId, project, pullRequestId, content, threadId) {
  if (threadId) {
    const url = `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}/pullRequests/${pullRequestId}/threads/${threadId}/comments?api-version=4.1`;
    const result = await makeRequest(url, {
      method: 'POST',
      body: { content, commentType: 1 },
    });
    return { success: true, threadId, commentId: result.id, content };
  }

  const url = `${getCollectionUrl()}/${project}/_apis/git/repositories/${repositoryId}/pullRequests/${pullRequestId}/threads?api-version=4.1`;
  const result = await makeRequest(url, {
    method: 'POST',
    body: { comments: [{ content, commentType: 1 }], status: 1 },
  });
  return { success: true, threadId: result.id, content };
}

// ============ TFVC（api-version=2.0） ============

function getTfvcUrl(collection) {
  return `${getCollectionUrl(collection)}/_apis/tfvc`;
}

async function listTfvcItems(scopePath, recursionLevel, collection) {
  if (!scopePath || !scopePath.startsWith('$/')) {
    throw new Error("scopePath 必须以 '$/' 开头");
  }
  const url = `${getTfvcUrl(collection)}/items?scopePath=${encodeURIComponent(scopePath)}&recursionLevel=${recursionLevel || 'OneLevel'}&api-version=2.0`;
  const result = await makeRequest(url);

  const items = result.value || [];
  const folders = items.filter((i) => i.isFolder);
  const files = items.filter((i) => !i.isFolder);

  return {
    scopePath,
    recursionLevel: recursionLevel || 'OneLevel',
    count: items.length,
    folders: folders.map((i) => ({ path: i.path, version: i.version, changeDate: i.changeDate })),
    files: files.map((i) => ({
      path: i.path,
      version: i.version,
      size: i.size,
      changeDate: i.changeDate,
      isFolder: false,
    })),
  };
}

async function getTfvcItem(path, collection) {
  if (!path || !path.startsWith('$/')) {
    throw new Error("path 必须以 '$/' 开头");
  }
  const url = `${getTfvcUrl(collection)}/items?path=${encodeURIComponent(path)}&api-version=2.0`;
  return await makeRequest(url);
}

async function getTfvcFileContent(filePath, version, asBase64, collection) {
  if (!filePath || !filePath.startsWith('$/')) {
    throw new Error("path 必须以 '$/' 开头");
  }

  // Get metadata first - this gives us the URL to download
  let metaUrl = `${getTfvcUrl(collection)}/items?path=${encodeURIComponent(filePath)}&api-version=2.0`;
  if (version) {
    metaUrl += `&versionDescriptor.version=${version}&versionDescriptor.versionType=changeset`;
  }
  const meta = await makeRequest(metaUrl);

  if (meta.isFolder) {
    throw new Error(`'${filePath}' 是文件夹，不是文件`);
  }

  // Use the URL from metadata to download actual content
  const downloadUrl = meta.url || `${getTfvcUrl(collection)}/items?path=${encodeURIComponent(filePath)}&download=true&api-version=2.0`;

  // Create temp file path for download
  const tempDir = path.join(__dirname, 'temp_downloads');
  if (!fs.existsSync(tempDir)) {
    fs.mkdirSync(tempDir, { recursive: true });
  }
  const fileName = path.basename(filePath);
  const tempFilePath = path.join(tempDir, `${version || meta.version || 'latest'}_${fileName}`);

  // Download file to temp directory
  try {
    await downloadFile(downloadUrl, tempFilePath);

    // Read file content
    const fileBuffer = fs.readFileSync(tempFilePath);
    let body = fileBuffer;
    let bodyText = fileBuffer.toString('utf-8');

    // Check if still JSON metadata (encoding 936 = GBK, TFS returns metadata for GBK files)
    if (bodyText && bodyText.trim().startsWith('{')) {
      // Clean up temp file
      fs.unlinkSync(tempFilePath);

      // For GBK encoded files, try alternate download URL with download=true parameter
      const altDownloadUrl = downloadUrl + '&download=true';
      const altTempFilePath = path.join(tempDir, `alt_${version || meta.version || 'latest'}_${fileName}`);

      try {
        await downloadFile(altDownloadUrl, altTempFilePath);
        const altBuffer = fs.readFileSync(altTempFilePath);
        const altText = altBuffer.toString('utf-8');

        // Clean up
        fs.unlinkSync(altTempFilePath);

        if (!altText.trim().startsWith('{')) {
          // Successfully got actual content
          return {
            path: filePath,
            encoding: 'text',
            content: altText,
            size: altBuffer.length,
            version: meta.version,
            changeDate: meta.changeDate,
          };
        }
      } catch (altErr) {
        // Clean up if exists
        if (fs.existsSync(altTempFilePath)) {
          fs.unlinkSync(altTempFilePath);
        }
      }

      // Return metadata with note if we still can't get content
      return {
        path: filePath,
        encoding: 'metadata',
        content: bodyText,
        size: body.length,
        version: meta.version,
        changeDate: meta.changeDate,
        note: 'TFS API 返回 JSON 元数据。GBK 编码文件（encoding=936）可能需要通过 Visual Studio 或 Web UI 访问',
        metadata: meta,
        webUrl: `http://tfs2018-web.winning.com.cn:8080/tfs/${collection}/_apis/tfvc/items?path=${encodeURIComponent(filePath)}&download=true`,
      };
    }

    // Binary detection
    const sampleSize = Math.min(body.length, 4096);
    let nonTextCount = 0;
    let isBinary = false;

    for (let i = 0; i < sampleSize; i++) {
      const byte = body[i];
      if (byte === 0) {
        isBinary = true;
        break;
      }
      if (byte < 32 && byte !== 9 && byte !== 10 && byte !== 13) {
        nonTextCount++;
      }
    }
    if (!isBinary && sampleSize > 0 && nonTextCount / sampleSize > 0.1) {
      isBinary = true;
    }

    // Clean up temp file
    fs.unlinkSync(tempFilePath);

    if (isBinary || asBase64) {
      return {
        path: filePath,
        encoding: 'base64',
        content: body.toString('base64'),
        size: body.length,
        version: meta.version,
        changeDate: meta.changeDate,
      };
    }

    return {
      path: filePath,
      encoding: 'text',
      content: bodyText,
      size: body.length,
      version: meta.version,
      changeDate: meta.changeDate,
    };
  } catch (downloadError) {
    // Clean up temp file if exists
    if (fs.existsSync(tempFilePath)) {
      fs.unlinkSync(tempFilePath);
    }

    // Fallback to raw request
    const rawResp = await makeRawRequest(downloadUrl, {
      headers: { Accept: 'application/octet-stream, text/plain, */*' },
    });
    let body = rawResp.body;
    let bodyText = rawResp.bodyText;

    if (bodyText && bodyText.trim().startsWith('{')) {
      return {
        path: filePath,
        encoding: 'metadata',
        content: bodyText,
        size: body.length,
        version: meta.version,
        changeDate: meta.changeDate,
        note: '无法获取文件实际内容，返回的是元数据',
        metadata: meta,
      };
    }

    return {
      path: filePath,
      encoding: 'text',
      content: body.toString('utf-8'),
      size: body.length,
      version: meta.version,
      changeDate: meta.changeDate,
    };
  }
}

async function listTfvcChangesets(options, collection) {
  let url = `${getTfvcUrl(collection)}/changesets?api-version=2.0`;
  const params = [];
  if (options?.top) params.push(`$top=${options.top}`);
  if (options?.skip) params.push(`$skip=${options.skip}`);
  if (options?.author) params.push(`searchCriteria.author=${encodeURIComponent(options.author)}`);
  if (options?.itemPath)
    params.push(`searchCriteria.itemPath=${encodeURIComponent(options.itemPath)}`);
  if (options?.fromDate)
    params.push(`searchCriteria.fromDate=${encodeURIComponent(options.fromDate)}`);
  if (options?.toDate) params.push(`searchCriteria.toDate=${encodeURIComponent(options.toDate)}`);
  if (options?.fromId) params.push(`searchCriteria.fromId=${options.fromId}`);
  if (options?.toId) params.push(`searchCriteria.toId=${options.toId}`);
  if (params.length > 0) url += '&' + params.join('&');

  const result = await makeRequest(url);
  return (result.value || []).map((cs) => ({
    changesetId: cs.changesetId,
    author: cs.author?.displayName,
    authorEmail: cs.author?.uniqueName,
    checkedInBy: cs.checkedInBy?.displayName,
    comment: cs.comment,
    createdDate: cs.createdDate,
    url: cs.url,
  }));
}

async function getTfvcChangeset(changesetId, collection) {
  const url = `${getTfvcUrl(collection)}/changesets/${changesetId}?api-version=2.0`;
  return await makeRequest(url);
}

async function getTfvcChangesetChanges(changesetId, top, collection) {
  const url = `${getTfvcUrl(collection)}/changesets/${changesetId}/changes?$top=${top || 100}&api-version=2.0`;
  const result = await makeRequest(url);
  return (result.value || []).map((c) => ({
    changeType: c.changeType,
    path: c.item?.path,
    isFolder: c.item?.isFolder,
    version: c.item?.version,
  }));
}

async function listTfvcBranches(scopePath, collection) {
  let url = `${getTfvcUrl(collection)}/branches?api-version=2.0`;
  if (scopePath) url += `&scopePath=${encodeURIComponent(scopePath)}`;

  const result = await makeRequest(url);
  return (result.value || []).map((b) => ({
    path: b.path,
    description: b.description,
    owner: b.owner?.displayName,
    createdDate: b.createdDate,
    url: b.url,
  }));
}

// ============ HDW PostgreSQL 连接 ============

// HDW 数据库配置
const hdwConfig = {
  defaultConfigPath: path.join(__dirname, '..', 'HDW-connect', 'db_config.json'),
};

let hdwPool = null;

/**
 * 加载 HDW 数据库配置
 * @param {string} configPath - 配置文件路径（可选）
 * @returns {object} - 数据库配置
 */
function loadHdwConfig(configPath) {
  const filePath = configPath || hdwConfig.defaultConfigPath;

  try {
    if (fs.existsSync(filePath)) {
      const configData = fs.readFileSync(filePath, 'utf-8');
      return JSON.parse(configData);
    }
  } catch (err) {
    console.error('[TFS-MCP] 加载 HDW 配置失败:', err.message);
  }

  // 返回默认配置
  return {
    host: '172.16.7.163',
    port: 5436,
    database: 'HOSPITAL_HDW_GA2601',
    user: 'hdw60',
    password: 'Winning@123_Wn',
    schema: 'public'
  };
}

/**
 * 初始化 HDW 数据库连接池
 * @param {object} config - 数据库配置（可选）
 * @returns {Pool} - PostgreSQL 连接池
 */
function initHdwPool(config) {
  const dbConfig = config || loadHdwConfig();

  if (hdwPool) {
    hdwPool.end();
  }

  hdwPool = new Pool({
    host: dbConfig.host,
    port: dbConfig.port,
    database: dbConfig.database,
    user: dbConfig.user,
    password: dbConfig.password,
    max: 5,
    idleTimeoutMillis: 30000,
    connectionTimeoutMillis: 5000,
  });

  console.error('[TFS-MCP] HDW 数据库连接池已初始化:', dbConfig.host, dbConfig.port, dbConfig.database);
  return hdwPool;
}

/**
 * 获取 HDW 连接池
 * @returns {Pool} - PostgreSQL 连接池
 */
function getHdwPool() {
  if (!hdwPool) {
    initHdwPool();
  }
  return hdwPool;
}

/**
 * 执行 SQL 查询在 HDW 数据库
 * @param {string} sql - SQL 语句
 * @param {array} params - 参数数组（可选）
 * @returns {object} - 查询结果
 */
async function executeHdwQuery(sql, params = []) {
  const pool = getHdwPool();

  try {
    const result = await pool.query(sql, params);
    return {
      success: true,
      rowCount: result.rowCount,
      rows: result.rows,
      fields: result.fields?.map(f => ({ name: f.name, dataType: f.dataTypeID })),
      command: result.command,
    };
  } catch (err) {
    console.error('[TFS-MCP] HDW SQL 执行失败:', err.message);
    return {
      success: false,
      error: err.message,
      sql: sql.substring(0, 200),
    };
  }
}

/**
 * 执行多条 SQL 语句（支持事务）
 * @param {string[]} sqlStatements - SQL 语句数组
 * @param {boolean} useTransaction - 是否使用事务（默认 true）
 * @returns {object} - 执行结果
 */
async function executeHdwBatch(sqlStatements, useTransaction = true) {
  const pool = getHdwPool();
  const client = await pool.connect();

  const results = [];

  try {
    if (useTransaction) {
      await client.query('BEGIN');
    }

    for (const sql of sqlStatements) {
      // 跳过空语句和注释
      const trimmedSql = sql.trim();
      if (!trimmedSql || trimmedSql.startsWith('--') || trimmedSql.startsWith('//')) {
        continue;
      }

      try {
        const result = await client.query(trimmedSql);
        results.push({
          success: true,
          sql: trimmedSql.substring(0, 100),
          rowCount: result.rowCount,
          command: result.command,
        });
      } catch (err) {
        results.push({
          success: false,
          sql: trimmedSql.substring(0, 100),
          error: err.message,
        });

        if (useTransaction) {
          await client.query('ROLLBACK');
          return {
            success: false,
            transactionRolledBack: true,
            results,
            error: '事务已回滚',
          };
        }
      }
    }

    if (useTransaction) {
      await client.query('COMMIT');
    }

    return {
      success: true,
      transactionCompleted: useTransaction,
      totalStatements: sqlStatements.length,
      executedStatements: results.length,
      results,
    };
  } catch (err) {
    if (useTransaction) {
      try {
        await client.query('ROLLBACK');
      } catch {}
    }
    return {
      success: false,
      error: err.message,
      results,
    };
  } finally {
    client.release();
  }
}

/**
 * 解析 SQL 文件内容，提取可执行的语句
 * @param {string} sqlContent - SQL 文件内容
 * @returns {string[]} - SQL 语句数组
 */
function parseSqlFile(sqlContent) {
  // 移除注释行
  const lines = sqlContent.split('\n');
  const cleanedLines = lines.filter(line => {
    const trimmed = line.trim();
    return trimmed &&
           !trimmed.startsWith('--') &&
           !trimmed.startsWith('//') &&
           !trimmed.startsWith('/*');
  });

  // 合并为单个文本
  const cleanedContent = cleanedLines.join('\n');

  // 按分号分割语句
  const statements = cleanedContent
    .split(';')
    .map(s => s.trim())
    .filter(s => s && s.length > 0);

  return statements;
}

// ============ 工作项 TFVC 变更集脚本查询 ============

/**
 * 获取工作项关联的 TFVC 变更集列表
 * @param {number} workItemId - 工作项 ID
 * @returns {object} - 变更集列表
 */
async function getWorkItemTfvcChangesets(workItemId) {
  const workItemUrl = `${getCollectionUrl()}/_apis/wit/workitems/${workItemId}?$expand=all&api-version=4.1`;
  const workItemResult = await makeRequest(workItemUrl);

  const workItemTitle = workItemResult.fields?.['System.Title'];
  const workItemType = workItemResult.fields?.['System.WorkItemType'];
  const project = workItemResult.fields?.['System.TeamProject'];

  // 从工作项的 relations 中查找 TFVC 变更集链接
  const changesetLinks = (workItemResult.relations || [])
    .filter(rel => rel.rel === 'ArtifactLink' && rel.url?.startsWith('vstfs:///VersionControl/Changeset/'))
    .map(rel => {
      const changesetId = parseInt(rel.url.replace('vstfs:///VersionControl/Changeset/', ''));
      return {
        changesetId,
        url: rel.url,
      };
    });

  // 获取每个变更集的详情
  const changesets = [];
  for (const link of changesetLinks) {
    try {
      const changesetDetail = await getTfvcChangeset(link.changesetId);
      changesets.push({
        changesetId: link.changesetId,
        author: changesetDetail.author?.displayName,
        comment: changesetDetail.comment,
        createdDate: changesetDetail.createdDate,
      });
    } catch (err) {
      changesets.push({
        changesetId: link.changesetId,
        error: err.message,
      });
    }
  }

  return {
    workItemId,
    workItemTitle,
    workItemType,
    project,
    changesetCount: changesets.length,
    changesets,
  };
}

/**
 * 获取变更集中的 SQL 脚本文件
 * @param {number} changesetId - 变更集 ID
 * @param {string[]} fileExtensions - 文件扩展名过滤（默认 ['.sql', '.SQL']）
 * @returns {object} - SQL 脚本文件列表及内容
 */
async function getChangesetScripts(changesetId, fileExtensions = ['.sql', '.SQL']) {
  // 获取变更集中的所有文件变更
  const changes = await getTfvcChangesetChanges(changesetId, 100);

  // 过滤 SQL 文件
  const sqlFiles = changes.filter(c => {
    if (!c.path) return false;
    const ext = path.extname(c.path);
    return fileExtensions.includes(ext);
  });

  // 获取每个 SQL 文件的内容
  const scripts = [];
  for (const file of sqlFiles) {
    try {
      const fileContent = await getTfvcFileContent(file.path, String(changesetId));
      scripts.push({
        path: file.path,
        changeType: file.changeType,
        version: file.version,
        encoding: fileContent.encoding,
        content: fileContent.content,
        size: fileContent.size,
        statements: fileContent.encoding === 'text' ? parseSqlFile(fileContent.content) : null,
      });
    } catch (err) {
      scripts.push({
        path: file.path,
        error: err.message,
      });
    }
  }

  return {
    changesetId,
    totalFiles: changes.length,
    sqlFileCount: sqlFiles.length,
    scripts,
  };
}

/**
 * 获取工作项的所有 SQL 脚本（从关联的变更集）
 * @param {number} workItemId - 工作项 ID
 * @param {string[]} fileExtensions - 文件扩展名过滤
 * @returns {object} - 所有 SQL 脚本
 */
async function getWorkItemScripts(workItemId, fileExtensions = ['.sql', '.SQL']) {
  // 先获取工作项关联的变更集
  const changesetsResult = await getWorkItemTfvcChangesets(workItemId);

  if (changesetsResult.changesetCount === 0) {
    return {
      workItemId,
      workItemTitle: changesetsResult.workItemTitle,
      message: '工作项未关联任何 TFVC 变更集',
      changesets: [],
      scripts: [],
    };
  }

  // 从每个变更集获取 SQL 脚本
  const allScripts = [];
  const changesetDetails = [];

  for (const cs of changesetsResult.changesets) {
    if (cs.error) continue;

    try {
      const scriptsResult = await getChangesetScripts(cs.changesetId, fileExtensions);

      changesetDetails.push({
        changesetId: cs.changesetId,
        author: cs.author,
        comment: cs.comment,
        createdDate: cs.createdDate,
        scriptCount: scriptsResult.scripts.length,
      });

      // 为每个脚本添加变更集信息
      for (const script of scriptsResult.scripts) {
        script.changesetId = cs.changesetId;
        script.changesetComment = cs.comment;
        allScripts.push(script);
      }
    } catch (err) {
      changesetDetails.push({
        changesetId: cs.changesetId,
        error: err.message,
      });
    }
  }

  return {
    workItemId,
    workItemTitle: changesetsResult.workItemTitle,
    workItemType: changesetsResult.workItemType,
    totalChangesets: changesetsResult.changesetCount,
    changesets: changesetDetails,
    totalScripts: allScripts.length,
    scripts: allScripts,
  };
}

/**
 * 执行工作项的 SQL 脚本在 HDW 数据库
 * @param {number} workItemId - 工作项 ID
 * @param {object} options - 执行选项
 * @returns {object} - 执行结果
 */
async function executeWorkItemScripts(workItemId, options = {}) {
  const {
    useTransaction = true,
    stopOnError = true,
    scriptIndex = null,  // 只执行指定索引的脚本
    dryRun = false,      // 仅返回脚本内容，不执行
  } = options;

  // 获取工作项的脚本
  const scriptsResult = await getWorkItemScripts(workItemId);

  if (scriptsResult.totalScripts === 0) {
    return {
      workItemId,
      workItemTitle: scriptsResult.workItemTitle,
      message: '工作项未包含任何 SQL 脚本文件',
      dryRun,
      executionResults: [],
    };
  }

  // 如果是 dryRun，只返回脚本内容
  if (dryRun) {
    return {
      workItemId,
      workItemTitle: scriptsResult.workItemTitle,
      dryRun: true,
      totalScripts: scriptsResult.totalScripts,
      scriptsPreview: scriptsResult.scripts.map(s => ({
        path: s.path,
        changesetId: s.changesetId,
        statementCount: s.statements?.length || 0,
        contentPreview: s.content?.substring(0, 500),
      })),
      message: '这是预览模式，SQL 未实际执行',
    };
  }

  // 确定要执行的脚本
  let scriptsToExecute = scriptsResult.scripts;
  if (scriptIndex !== null) {
    scriptsToExecute = [scriptsResult.scripts[scriptIndex]];
  }

  // 执行脚本
  const executionResults = [];

  for (const script of scriptsToExecute) {
    if (!script.statements || script.statements.length === 0) {
      executionResults.push({
        scriptPath: script.path,
        changesetId: script.changesetId,
        success: false,
        message: '脚本无可执行的 SQL 语句',
      });
      continue;
    }

    try {
      const result = await executeHdwBatch(script.statements, useTransaction);

      executionResults.push({
        scriptPath: script.path,
        changesetId: script.changesetId,
        success: result.success,
        executedCount: result.executedStatements,
        results: result.results,
        error: result.error,
      });

      // 如果遇到错误且 stopOnError，停止执行
      if (!result.success && stopOnError) {
        break;
      }
    } catch (err) {
      executionResults.push({
        scriptPath: script.path,
        changesetId: script.changesetId,
        success: false,
        error: err.message,
      });

      if (stopOnError) {
        break;
      }
    }
  }

  return {
    workItemId,
    workItemTitle: scriptsResult.workItemTitle,
    totalScripts: scriptsResult.totalScripts,
    executedScripts: executionResults.length,
    useTransaction,
    executionResults,
    summary: {
      successCount: executionResults.filter(r => r.success).length,
      failCount: executionResults.filter(r => !r.success).length,
    },
  };
}

/**
 * 关闭 HDW 连接池
 */
async function closeHdwPool() {
  if (hdwPool) {
    await hdwPool.end();
    hdwPool = null;
    console.error('[TFS-MCP] HDW 数据库连接池已关闭');
  }
}

// ============ 配置管理 ============

function getCurrentCollection() {
  return {
    name: state.currentCollection,
    url: getCollectionUrl(),
  };
}

function updateToken(token) {
  if (!token || !token.trim()) {
    throw new Error('token 不能为空');
  }
  state.patToken = token.trim();
  return { success: true, message: 'PAT 已更新（仅当前会话有效）' };
}

async function getFieldAllowedValues(workItemType, fieldName, project) {
  const collectionUrl = getCollectionUrl();
  let url;
  if (project) {
    url = `${collectionUrl}/${project}/_apis/wit/workitemtypes/${encodeURIComponent(workItemType)}/fields/${encodeURIComponent(fieldName)}?api-version=4.1`;
  } else {
    url = `${collectionUrl}/_apis/wit/workitemtypes/${encodeURIComponent(workItemType)}/fields/${encodeURIComponent(fieldName)}?api-version=4.1`;
  }

  try {
    const result = await makeRequest(url);
    return {
      fieldName: result.referenceName || fieldName,
      allowedValues: (result.allowedValues || []).map((v) => (typeof v === 'object' ? v.displayName || v.value : v)),
      required: result.required || false,
    };
  } catch (error) {
    if (error.message && (error.message.includes('404') || error.message.includes('405'))) {
      throw new Error(`无法查询字段 "${fieldName}" 的允许值。TFS 可能不支持此 API 或字段不存在。请确认字段名和 TFS 版本。`);
    }
    throw error;
  }
}

// ============ 导出 ============

module.exports = {
  state,
  loadConfig,
  saveConfig,
  makeRequest,
  makeRawRequest,
  downloadFile,
  uploadBinary,
  getCollectionUrl,
  getWorkItem,
  fetchRawWorkItem,
  fetchWorkItemFields,
  getWorkItemRevisions,
  getWorkItemRevision,
  getWorkItems,
  getWorkItemsSummary,
  searchWorkItems,
  getFieldAllowedValues,
  queryWorkItems,
  queryWorkItemsAllCollections,
  getWorkItemsByCustomer,
  getMyTasks,
  getOpenBugs,
  getRecentResolved,
  updateWorkItem,
  updateWorkItemState,
  updateAssignedTo,
  addComment,
  createWorkItem,
  getWorkItemRelations,
  getWorkItemCommits,
  getProjects,
  getCollections,
  setCollection,
  getRepositories,
  getCommits,
  getPullRequest,
  getPullRequestCommits,
  checkCommitWorkItems,
  formatWorkItem,
  formatWorkItemSummary,
  escapeCsvField,
  writeCsvFile,
  // WIQL
  queryWiql,
  runSavedQuery,
  // Attachments
  listAttachments,
  downloadAttachments,
  uploadAttachment,
  // Git branches
  listBranches,
  getBranch,
  getBranchDiffs,
  // Pull Requests
  createPullRequest,
  listPullRequests,
  getPullRequestDiffs,
  getPullRequestWorkItems,
  addPullRequestComment,
  // TFVC
  listTfvcItems,
  getTfvcItem,
  getTfvcFileContent,
  listTfvcChangesets,
  getTfvcChangeset,
  getTfvcChangesetChanges,
  listTfvcBranches,
  // HDW PostgreSQL
  loadHdwConfig,
  initHdwPool,
  getHdwPool,
  executeHdwQuery,
  executeHdwBatch,
  parseSqlFile,
  closeHdwPool,
  // 工作项脚本查询与执行
  getWorkItemTfvcChangesets,
  getChangesetScripts,
  getWorkItemScripts,
  executeWorkItemScripts,
  // Config
  getCurrentCollection,
  updateToken,
};
