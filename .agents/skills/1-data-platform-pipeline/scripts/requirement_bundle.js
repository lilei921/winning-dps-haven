#!/usr/bin/env node
'use strict';

const fs = require('fs');
const path = require('path');

const dataPlatformRoot = path.resolve(__dirname, '..', '..', 'data-platform-mcp');
const tfsApi = require(path.join(dataPlatformRoot, 'tfs-api.js'));

function parseArgs(argv) {
  const args = { targetTables: [] };
  for (let i = 0; i < argv.length; i += 1) {
    const token = argv[i];
    if (!token.startsWith('--')) {
      continue;
    }
    const key = token.slice(2);
    if (key === 'target-table') {
      args.targetTables.push(argv[i + 1]);
      i += 1;
      continue;
    }
    const next = argv[i + 1];
    if (!next || next.startsWith('--')) {
      args[key] = true;
      continue;
    }
    args[key] = next;
    i += 1;
  }
  return args;
}

function ensureTfsEnv() {
  const configPath = path.join(dataPlatformRoot, 'mcp-config.template.json');
  if (!fs.existsSync(configPath)) {
    return;
  }
  const config = JSON.parse(fs.readFileSync(configPath, 'utf8'));
  const env = config?.mcpServers?.['winning-tfs-2018']?.env || {};
  if (!process.env.TFS_PAT && env.TFS_PAT) {
    process.env.TFS_PAT = env.TFS_PAT;
  }
  if (!process.env.TFS_DEFAULT_COLLECTION && env.TFS_DEFAULT_COLLECTION) {
    process.env.TFS_DEFAULT_COLLECTION = env.TFS_DEFAULT_COLLECTION;
  }
}

function ensureDir(dirPath) {
  fs.mkdirSync(dirPath, { recursive: true });
}

function inferTargetTablesFromSql(sqlText) {
  const regex =
    /create\s+table\s+(?:if\s+not\s+exists\s+)?(?:["']?[\w]+["']?\.)?["']?([\w]+)["']?\s*\(/gi;
  const tables = [];
  let match = regex.exec(sqlText);
  while (match) {
    tables.push(match[1]);
    match = regex.exec(sqlText);
  }
  return [...new Set(tables)];
}

function originalFileName(sourcePath) {
  const normalized = String(sourcePath || '').replace(/\\/g, '/');
  const baseName = path.posix.basename(normalized) || 'downloaded-file';
  return baseName.replace(/[:*?"<>|]/g, '_');
}

function uniqueLocalPath(outputDir, fileName, usedNames) {
  const parsed = path.parse(fileName);
  let candidate = fileName;
  let index = 2;

  while (usedNames.has(candidate.toLowerCase())) {
    candidate = `${parsed.name}__${index}${parsed.ext}`;
    index += 1;
  }

  usedNames.add(candidate.toLowerCase());
  return path.join(outputDir, candidate);
}

function selectLatestChangeset(candidates) {
  const valid = candidates.filter((item) => item && !item.error && item.changesetId);
  if (valid.length === 0) {
    return null;
  }
  valid.sort((a, b) => {
    const dateA = a.createdDate ? Date.parse(a.createdDate) : NaN;
    const dateB = b.createdDate ? Date.parse(b.createdDate) : NaN;
    if (!Number.isNaN(dateA) && !Number.isNaN(dateB) && dateA !== dateB) {
      return dateB - dateA;
    }
    return b.changesetId - a.changesetId;
  });
  return valid[0];
}

async function collectCandidateWorkItemIds(rootWorkItemId) {
  const ids = new Set([rootWorkItemId]);
  const rel = await tfsApi.getWorkItemRelations(rootWorkItemId, 'children');
  for (const item of rel.relations || []) {
    if (item.id) {
      ids.add(item.id);
    }
  }
  return [...ids];
}

async function collectChangesets(workItemIds) {
  const all = [];
  for (const workItemId of workItemIds) {
    const result = await tfsApi.getWorkItemTfvcChangesets(workItemId);
    for (const item of result.changesets || []) {
      all.push({
        workItemId,
        workItemTitle: result.workItemTitle,
        workItemType: result.workItemType,
        changesetId: item.changesetId,
        createdDate: item.createdDate,
        author: item.author,
        comment: item.comment,
        error: item.error,
      });
    }
  }
  return all;
}

async function downloadChangesetFiles(changesetId, outputDir) {
  const changes = await tfsApi.getTfvcChangesetChanges(changesetId, 1000);
  const downloaded = [];
  const skipped = [];
  const usedNames = new Set();

  for (const change of changes) {
    if (!change.path || change.isFolder) {
      continue;
    }
    try {
      const file = await tfsApi.getTfvcFileContent(change.path, String(changesetId), true);
      if (file.encoding === 'metadata') {
        skipped.push({
          changesetId,
          sourcePath: change.path,
          reason: 'metadata-only-response',
        });
        continue;
      }

      const localName = originalFileName(change.path);
      const localPath = uniqueLocalPath(outputDir, localName, usedNames);
      const bytes =
        file.encoding === 'base64'
          ? Buffer.from(file.content, 'base64')
          : Buffer.from(file.content || '', 'utf8');
      fs.writeFileSync(localPath, bytes);
      downloaded.push({
        changesetId,
        sourcePath: change.path,
        localPath,
        bytes: bytes.length,
        signature: bytes.subarray(0, 4).toString('hex'),
      });
    } catch (error) {
      skipped.push({
        changesetId,
        sourcePath: change.path,
        reason: error.message,
      });
    }
  }

  return { downloaded, skipped };
}

function escapeRegex(text) {
  return text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function extractCreateStatements(sqlText, targetTables) {
  const statements = [];
  for (const tableName of targetTables) {
    const tablePattern = escapeRegex(tableName);
    const regex = new RegExp(
      `create\\s+table\\s+(?:if\\s+not\\s+exists\\s+)?(?:["']?[\\w]+["']?\\.)?["']?${tablePattern}["']?\\s*\\([\\s\\S]*?\\);`,
      'i'
    );
    const match = sqlText.match(regex);
    if (match) {
      statements.push(match[0]);
    }
  }
  return statements;
}

function pickSqlFile(downloadedFiles, targetTables, preferredHint) {
  const sqlFiles = downloadedFiles.filter((item) => item.localPath.toLowerCase().endsWith('.sql'));
  let best = null;

  for (const file of sqlFiles) {
    const text = fs.readFileSync(file.localPath, 'utf8');
    const statements = extractCreateStatements(text, targetTables);
    const hintScore =
      preferredHint && file.localPath.toLowerCase().includes(preferredHint.toLowerCase()) ? 1 : 0;
    const candidate = {
      ...file,
      statements,
      statementCount: statements.length,
      hintScore,
    };
    if (
      !best ||
      candidate.statementCount > best.statementCount ||
      (candidate.statementCount === best.statementCount && candidate.hintScore > best.hintScore)
    ) {
      best = candidate;
    }
  }

  return best;
}

async function queryTables(schemaName, targetTables) {
  return tfsApi.executeHdwQuery(
    'select table_name from information_schema.tables where table_schema = $1 and table_name = ANY($2::text[]) order by table_name',
    [schemaName, targetTables]
  );
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const rootWorkItemId = Number(args['work-item-id']);
  if (!rootWorkItemId) {
    throw new Error('missing --work-item-id');
  }
  if (!args['output-dir']) {
    throw new Error('missing --output-dir');
  }
  if (!args['target-schema']) {
    throw new Error('missing --target-schema');
  }
  ensureTfsEnv();
  tfsApi.loadConfig();
  if (process.env.TFS_DEFAULT_COLLECTION) {
    tfsApi.setCollection(process.env.TFS_DEFAULT_COLLECTION);
  }

  const outputDir = args['output-dir'];
  const logsDir = path.join(outputDir, '.logs');
  ensureDir(outputDir);
  ensureDir(logsDir);

  const candidateWorkItemIds = await collectCandidateWorkItemIds(rootWorkItemId);
  const changesetCandidates = await collectChangesets(candidateWorkItemIds);
  const latest = selectLatestChangeset(changesetCandidates);
  if (!latest) {
    throw new Error(`no TFVC changeset found under work item ${rootWorkItemId}`);
  }

  const downloadResult = await downloadChangesetFiles(latest.changesetId, outputDir);
  const downloadSummary = {
    rootWorkItemId,
    candidateWorkItemIds,
    selectedWorkItemId: latest.workItemId,
    selectedWorkItemTitle: latest.workItemTitle,
    outputDir,
    selectedChangesetId: latest.changesetId,
    strategy: 'latest-changeset-only',
    downloadedCount: downloadResult.downloaded.length,
    skippedCount: downloadResult.skipped.length,
    downloaded: downloadResult.downloaded,
    skipped: downloadResult.skipped,
    generatedAt: new Date().toISOString(),
  };
  fs.writeFileSync(
    path.join(logsDir, 'download-summary.json'),
    JSON.stringify(downloadSummary, null, 2),
    'utf8'
  );

  let targetFile = pickSqlFile(downloadResult.downloaded, args.targetTables, args['ddl-file-hint']);
  if (!targetFile || targetFile.statementCount === 0) {
    const sqlDownloads = downloadResult.downloaded.filter((item) =>
      item.localPath.toLowerCase().endsWith('.sql')
    );
    for (const file of sqlDownloads) {
      const text = fs.readFileSync(file.localPath, 'utf8');
      const inferredTables = inferTargetTablesFromSql(text);
      if (inferredTables.length > 0) {
        args.targetTables = inferredTables;
        targetFile = {
          ...file,
          statements: extractCreateStatements(text, inferredTables),
          statementCount: inferredTables.length,
        };
        break;
      }
    }
  }
  if (!targetFile || targetFile.statementCount === 0) {
    throw new Error(
      `no target-table DDL found${args.targetTables.length ? ` for: ${args.targetTables.join(', ')}` : ''}`
    );
  }

  const before = await queryTables(args['target-schema'], args.targetTables);
  const execResult = await tfsApi.executeHdwBatch(targetFile.statements, true);
  const after = await queryTables(args['target-schema'], args.targetTables);

  const executionSummary = {
    rootWorkItemId,
    selectedChangesetId: latest.changesetId,
    targetFile: targetFile.localPath,
    database: 'HOSPITAL_HDW_GA2601',
    targetSchema: args['target-schema'],
    targetTables: args.targetTables,
    statementCount: targetFile.statementCount,
    before,
    execResult,
    after,
    generatedAt: new Date().toISOString(),
  };
  fs.writeFileSync(
    path.join(logsDir, 'execution-summary.json'),
    JSON.stringify(executionSummary, null, 2),
    'utf8'
  );

  console.log(
    JSON.stringify(
      {
        downloadSummaryPath: path.join(logsDir, 'download-summary.json'),
        executionSummaryPath: path.join(logsDir, 'execution-summary.json'),
        selectedChangesetId: latest.changesetId,
        downloadedCount: downloadResult.downloaded.length,
        executedTables: args.targetTables,
        inferredTargetTables: args.targetTables,
      },
      null,
      2
    )
  );
}

main()
  .catch(async (error) => {
    console.error(error.stack || error.message);
    process.exitCode = 1;
  })
  .finally(async () => {
    await tfsApi.closeHdwPool().catch(() => {});
  });
