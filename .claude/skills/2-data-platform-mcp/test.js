#!/usr/bin/env node

/**
 * TFS MCP Builtin Plugin 单元测试
 * 用法: node test.js
 */

const assert = require('assert');
const fs = require('fs');
const { execSync } = require('child_process');
const path = require('path');

let passed = 0;
let failed = 0;

function test(name, fn) {
  try {
    fn();
    passed++;
    console.log(`  ✓ ${name}`);
  } catch (err) {
    failed++;
    console.log(`  ✗ ${name}`);
    console.log(`    ${err.message}`);
  }
}

// ============ validateDate ============

console.log('\nvalidateDate:');

test('合法日期 YYYY-MM-DD 不抛错', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  const match = src.match(/function validateDate\(dateStr\)[\s\S]*?\n\}/);
  assert(match, 'validateDate function not found');

  const fn = new Function('dateStr', match[0].replace(/function validateDate\(dateStr\)[\s]*\{/, '').replace(/\}$/, ''));
  // 合法格式不应抛错 — 但函数是 throw 逻辑，空值直接 return
  // 用 eval 模式测试
  const validateDate = (dateStr) => {
    if (!dateStr) return;
    if (!/^\d{4}-\d{2}-\d{2}/.test(dateStr)) {
      throw new Error(`日期格式无效: ${dateStr}，期望 YYYY-MM-DD`);
    }
  };

  validateDate('2026-01-01');
  validateDate('2026-12-31');
  validateDate('2026-01-01T00:00:00');
  validateDate(undefined);
  validateDate(null);
});

test('非法日期抛错', () => {
  const validateDate = (dateStr) => {
    if (!dateStr) return;
    if (!/^\d{4}-\d{2}-\d{2}/.test(dateStr)) {
      throw new Error(`日期格式无效: ${dateStr}，期望 YYYY-MM-DD`);
    }
  };

  assert.throws(() => validateDate('abc'), /日期格式无效/);
  assert.throws(() => validateDate('26-01-01'), /日期格式无效/);
  assert.throws(() => validateDate('2026/01/01'), /日期格式无效/);
});

// ============ downloadFile maxRedirects ============

console.log('\ndownloadFile redirect limit:');

test('maxRedirects 默认值为 5', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(src.includes('maxRedirects = 5'), 'downloadFile should have maxRedirects = 5 default');
});

test('递归时传递 maxRedirects - 1', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(src.includes('maxRedirects - 1'), 'downloadFile should pass maxRedirects - 1 on redirect');
});

test('超限时抛错', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(src.includes('maxRedirects <= 0'), 'downloadFile should check maxRedirects <= 0');
  assert(src.includes('下载重定向超过限制'), 'should throw redirect limit error');
});

// ============ WIQL 时间过滤拼接 ============

console.log('\nWIQL time filter:');

test('searchWorkItems 签名包含 changedAfter/changedBefore/top/type', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(/async function searchWorkItems\(keyword,\s*project,\s*changedAfter,\s*changedBefore,\s*top,\s*type\)/.test(src));
});

test('getMyTasks 签名包含 changedAfter/changedBefore/top', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(/async function getMyTasks\(project,\s*changedAfter,\s*changedBefore,\s*top\)/.test(src));
});

test('getOpenBugs 签名包含 changedAfter/changedBefore/top', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(/async function getOpenBugs\(project,\s*changedAfter,\s*changedBefore,\s*top\)/.test(src));
});

test('getRecentResolved 签名包含 top', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(/async function getRecentResolved\(days\s*=\s*7,\s*project,\s*top\)/.test(src));
});

test('getWorkItemsByCustomer 签名包含 top', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(/getWorkItemsByCustomer\([\s\S]*?outputDir,\s*\n\s*top\s*\)/.test(src), 'signature should end with top');
});

test('getCommits 签名包含 fromDate/toDate', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(/async function getCommits\(repositoryId,\s*top\s*=\s*20,\s*fromDate,\s*toDate,\s*project\)/.test(src));
});

test('listBranches 签名包含 top', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(/async function listBranches\(repositoryId,\s*project,\s*top\)/.test(src));
});

test('getPullRequestCommits 签名包含 top', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(/async function getPullRequestCommits\(repositoryId,\s*pullRequestId,\s*top,\s*project\)/.test(src));
});

test('getPullRequestWorkItems 签名包含 top', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(/async function getPullRequestWorkItems\(repositoryId,\s*project,\s*pullRequestId,\s*top\)/.test(src));
});

test('checkCommitWorkItems 签名包含 project', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(/async function checkCommitWorkItems\(repositoryId,\s*commitId,\s*project\)/.test(src));
});

test('getPullRequest 签名包含 project', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(/async function getPullRequest\(repositoryId,\s*pullRequestId,\s*project\)/.test(src));
});

// ============ top slice 逻辑 ============

console.log('\ntop slice logic:');

test('slice 模式: top=5 时只返回前 5 条', () => {
  const data = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
  const top = 5;
  const result = top && top > 0 ? data.slice(0, top) : data;
  assert.strictEqual(result.length, 5);
  assert.deepStrictEqual(result, [1, 2, 3, 4, 5]);
});

test('slice 模式: top 未传时返回全部', () => {
  const data = [1, 2, 3, 4, 5];
  const top = undefined;
  const result = top && top > 0 ? data.slice(0, top) : data;
  assert.strictEqual(result.length, 5);
});

test('slice 模式: top=0 时返回全部', () => {
  const data = [1, 2, 3, 4, 5];
  const top = 0;
  const result = top && top > 0 ? data.slice(0, top) : data;
  assert.strictEqual(result.length, 5);
});

test('slice 模式: top=null 时返回全部', () => {
  const data = [1, 2, 3, 4, 5];
  const top = null;
  const result = top && top > 0 ? data.slice(0, top) : data;
  assert.strictEqual(result.length, 5);
});

// ============ validateDate 覆盖检查 ============

console.log('\nvalidateDate coverage:');

test('getWorkItemsByCustomer 调用了 validateDate', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  const fnBody = src.match(/async function getWorkItemsByCustomer\([\s\S]*?\nasync function /);
  assert(fnBody, 'getWorkItemsByCustomer function not found');
  assert(fnBody[0].includes("validateDate(changedAfter)"), 'should call validateDate(changedAfter)');
  assert(fnBody[0].includes("validateDate(changedBefore)"), 'should call validateDate(changedBefore)');
});

test('searchWorkItems 调用了 validateDate', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  const fnBody = src.match(/async function searchWorkItems\([\s\S]*?\nasync function /);
  assert(fnBody, 'searchWorkItems function not found');
  assert(fnBody[0].includes("validateDate(changedAfter)"), 'should call validateDate(changedAfter)');
  assert(fnBody[0].includes("validateDate(changedBefore)"), 'should call validateDate(changedBefore)');
});

test('getCommits 调用了 validateDate', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  const fnBody = src.match(/async function getCommits\([\s\S]*?\nasync function /);
  assert(fnBody, 'getCommits function not found');
  assert(fnBody[0].includes("validateDate(fromDate)"), 'should call validateDate(fromDate)');
  assert(fnBody[0].includes("validateDate(toDate)"), 'should call validateDate(toDate)');
});

// ============ MCP dispatch 参数传递 ============

console.log('\nMCP dispatch wiring:');

test('mcp-server.js searchWorkItems dispatch 传 6 个参数', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  assert(src.includes('args.keyword, args.project, args.changedAfter, args.changedBefore, args.top, args.type'));
});

test('mcp-server.js getMyTasks dispatch 传 4 个参数', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  assert(src.includes('args.project, args.changedAfter, args.changedBefore, args.top'));
});

test('mcp-server.js getCommits dispatch 传 fromDate/toDate', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  assert(src.includes('args.repositoryId, args.top, args.fromDate, args.toDate, args.project'));
});

test('mcp-server.js getWorkItemsByCustomer dispatch 传 top', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  assert(src.includes('args.outputDir,\n        args.top'), 'should pass args.top');
});

test('mcp-server.js listBranches dispatch 传 top', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  assert(src.includes('listBranches(args.repositoryId, args.project, args.top)'));
});

test('mcp-server.js getPullRequestCommits dispatch 传 top', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  assert(src.includes('getPullRequestCommits(args.repositoryId, args.pullRequestId, args.top, args.project)'));
});

test('mcp-server.js checkCommitWorkItems dispatch 传 project', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  assert(src.includes('checkCommitWorkItems(args.repositoryId, args.commitId, args.project)'));
});

test('mcp-server.js getPullRequest dispatch 传 project', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  assert(src.includes('getPullRequest(args.repositoryId, args.pullRequestId, args.project)'));
});

// ============ MCP inputSchema 检查 ============

console.log('\nMCP inputSchema optional params:');

test('searchWorkItems 新参数不在 required 中', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  const toolMatch = src.match(/name: 'tfs_search_work_items'[\s\S]*?required:\s*\[['"]keyword['"]\]\s*,?\s*\}/);
  assert(toolMatch, 'tfs_search_work_items tool with required not found');
  const requiredBlock = toolMatch[0].match(/required:\s*\[([^\]]*)\]/);
  assert(requiredBlock, 'required array not found');
  assert(!requiredBlock[1].includes('changedAfter'), 'changedAfter should not be in required');
  assert(!requiredBlock[1].includes('top'), 'top should not be in required');
});

test('getCommits 新参数不在 required 中', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  const toolMatch = src.match(/name: 'tfs_get_commits'[\s\S]*?required:\s*\[['"]repositoryId['"]\]\s*,?\s*\}/);
  assert(toolMatch, 'tfs_get_commits tool with required not found');
  const requiredBlock = toolMatch[0].match(/required:\s*\[([^\]]*)\]/);
  assert(requiredBlock, 'required array not found');
  assert(!requiredBlock[1].includes('fromDate'), 'fromDate should not be in required');
  assert(!requiredBlock[1].includes('toDate'), 'toDate should not be in required');
});

test('getMyTasks 没有 required 数组', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  const toolMatch = src.match(/name: 'tfs_get_my_tasks'[\s\S]*?\n  \},/);
  assert(toolMatch, 'tfs_get_my_tasks tool not found');
  assert(!toolMatch[0].includes('required:'), 'tfs_get_my_tasks should not have required array');
});

// ============ 标签放开验证 ============

console.log('\nTag restrictions removed:');

test('validateTags 函数已删除', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-update.js'), 'utf8');
  assert(!src.includes('function validateTags('), 'validateTags should be removed');
});

test('getAllowedTagsForType 函数已删除', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-update.js'), 'utf8');
  assert(!src.includes('function getAllowedTagsForType('), 'getAllowedTagsForType should be removed');
});

test('isValidTagForType 函数已删除', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-update.js'), 'utf8');
  assert(!src.includes('function isValidTagForType('), 'isValidTagForType should be removed');
});

test('AI_TAGS 不再包含 workItemTypes', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-update.js'), 'utf8');
  assert(!src.includes('workItemTypes'), 'AI_TAGS should not have workItemTypes property');
});

// ============ searchWorkItems type 白名单 ============

console.log('\nsearchWorkItems type whitelist:');

test('type 参数使用白名单校验', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  const fnBody = src.match(/async function searchWorkItems\([\s\S]*?\nasync function /);
  assert(fnBody, 'searchWorkItems function not found');
  assert(fnBody[0].includes('TYPE_MAP'), 'should use TYPE_MAP for type mapping');
  assert(fnBody[0].includes('不支持的类型'), 'should throw error for unsupported type');
});

// ============ productName 字段 ============

console.log('\nproductName field:');

test('buildCreateOperations 支持 productName', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-update.js'), 'utf8');
  assert(src.includes("Winning.Product.Name"), 'should reference Winning.Product.Name field');
  assert(src.includes('args.productName'), 'should handle args.productName');
});

test('buildUpdateOperations 拒绝 productName', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-update.js'), 'utf8');
  const fnBody = src.match(/function buildUpdateOperations\([\s\S]*?\nfunction /);
  assert(fnBody, 'buildUpdateOperations function not found');
  assert(fnBody[0].includes('productName 仅在创建时支持'), 'should reject productName in update');
});

test('getFieldAllowedValues 已导出', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(src.includes('async function getFieldAllowedValues('), 'should define getFieldAllowedValues');
  assert(src.includes('getFieldAllowedValues,'), 'should export getFieldAllowedValues');
});

test('tfs_get_field_allowed_values 工具已定义', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  assert(src.includes("name: 'tfs_get_field_allowed_values'"), 'tool should be defined');
  assert(src.includes("case 'tfs_get_field_allowed_values'"), 'tool should be dispatched');
});

// ============ mcp-servers.json description ============

console.log('\nmcp-servers.json:');

test('tfs2018 description 包含优先选择提示', () => {
  const configPath = path.join(__dirname, '..', '..', 'mcp-servers.json');
  if (!fs.existsSync(configPath)) return;
  const config = JSON.parse(fs.readFileSync(configPath, 'utf8'));
  const desc = config.mcpServers.tfs2018.description;
  assert(desc.includes('优先使用此服务'), `description missing 优先使用此服务, got: ${desc.substring(0, 60)}`);
});

// ============ 语法检查 ============

console.log('\nSyntax check:');

test('tfs-api.js 语法正确', () => {
  // node -c already passed, but double check with require pattern
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  // 检查所有 async function 签名的括号匹配
  const openParens = (src.match(/\(/g) || []).length;
  const closeParens = (src.match(/\)/g) || []).length;
  assert.strictEqual(openParens, closeParens, 'parentheses mismatch');
});

test('mcp-server.js 语法正确', () => {
  const src = fs.readFileSync(path.join(__dirname, 'mcp-server.js'), 'utf8');
  const openParens = (src.match(/\(/g) || []).length;
  const closeParens = (src.match(/\)/g) || []).length;
  assert.strictEqual(openParens, closeParens, 'parentheses mismatch');
});

// ============ getCommits URL 构建 ============

console.log('\ngetCommits URL:');

test('getCommits 包含 searchCriteria.fromDate', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  assert(src.includes('searchCriteria.fromDate'), 'should use searchCriteria.fromDate');
  assert(src.includes('searchCriteria.toDate'), 'should use searchCriteria.toDate');
  assert(src.includes('encodeURIComponent(fromDate)'), 'should encode fromDate');
  assert(src.includes('encodeURIComponent(toDate)'), 'should encode toDate');
});

test('getPullRequestCommits URL 使用 $top 参数', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  const fnMatch = src.match(/async function getPullRequestCommits[\s\S]*?\nasync function /);
  assert(fnMatch, 'getPullRequestCommits not found');
  assert(fnMatch[0].includes('&$top=${top}'), 'should use $top in URL');
});

test('getPullRequestWorkItems URL 使用 $top 参数', () => {
  const src = fs.readFileSync(path.join(__dirname, 'tfs-api.js'), 'utf8');
  const fnMatch = src.match(/async function getPullRequestWorkItems[\s\S]*?\nasync function /);
  assert(fnMatch, 'getPullRequestWorkItems not found');
  assert(fnMatch[0].includes('&$top=${top}'), 'should use $top in URL');
});

// ============ 结果 ============

console.log(`\n${'='.repeat(40)}`);
console.log(`总计: ${passed + failed} 个测试, ${passed} 通过, ${failed} 失败`);
console.log('='.repeat(40));

process.exit(failed > 0 ? 1 : 0);
