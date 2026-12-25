/**
 * sanitize-and-parse.mjs
 * 安全脱敏（凭据 + 医疗行级 PII）、Exception Start ~ End 提取、前文引擎回溯、
 * 多数据库/Flink 错误分类、根因模板归一化、配置快照精准定位及自适应停摆检测。
 */
import { getRecordTimeMs } from './args.mjs';
import { unwrapId } from './lossless-json.mjs';

export const ABNORMAL_STATES = new Set([
  'FAILURE',
  'STOP',
  'KILL',
  'NEED_FAULT_TOLERANCE',
  'WAIT_TO_RUN',
]);

export const RUNNING_STATES = new Set([
  'RUNNING_EXECUTION',
  'SUBMITTED_SUCCESS',
  'DISPATCH',
  'SERIAL_WAIT',
  'READY_PAUSE',
  'READY_STOP',
  'PAUSE',
]);

export function normalizeJobBaseName(processInstanceName) {
  if (!processInstanceName) return '';
  return String(processInstanceName)
    .replace(/-\d{14,}$/, '')
    .trim();
}

/**
 * 统一实例名精确匹配：兼容 `作业名(机构)-BATCH-1-...`、`作业名-BATCH-...` 与完全相等。
 */
export function matchesJobNameExact(instanceName, jobName) {
  if (!instanceName || !jobName) return false;
  const inst = String(instanceName).trim();
  const target = String(jobName).trim();
  if (!target) return false;
  if (inst === target) return true;
  if (normalizeJobBaseName(inst) === target) return true;
  // 允许后接 `(机构)` 或 `-BATCH` / `-STREAMING`
  if (inst.startsWith(`${target}(`)) return true;
  if (new RegExp(`^${escapeRegExp(target)}-(?:BATCH|STREAMING)(?:-|$)`, 'i').test(inst)) return true;
  return false;
}

function escapeRegExp(str) {
  return String(str).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

/**
 * 脱敏行级日志：
 * 1. 凭据 / Password / Token / JDBC 密码；
 * 2. JDBC BatchUpdateException 中完整 UPDATE/INSERT/DELETE SQL 业务字段值；
 * 3. PostgreSQL / GP 报错 DETAIL 中的医疗行级数据与键值（Failing row contains / Key (...)=(...)）；
 * 4. Flink 算子打印的行级记录（+I[...] / -U[...] / +U[...] / -D[...] / GenericRowData(...) / Row(...)）。
 */
export function sanitizeLine(line) {
  let s = String(line);
  s = s.replace(/\b(?:(Bearer|Basic)\s+|datafactory@)[^\s"',;]+/gi, '$1 ***')
    .replace(/((?:password|passwd|pwd|token|secret|authorization|api[_-]?key)\s*["']?\s*[:=]\s*)(["']).*?\2/gi, '$1***')
    .replace(/((?:api[_-]?key|cookie)\s*[:=]\s*).*/gi, '$1***');

  // 1. 凭据与 JDBC 密码
  s = s.replace(
    /((?:password|passwd|pwd|token|secret|authorization)\s*["']?\s*[:=]\s*["']?)([^"'\s,;}\]]+)/gi,
    '$1***',
  );
  s = s.replace(/(jdbc:[^?\s"']+\?[^"'\s]*?password=)([^&\s"']+)/gi, '$1***');

  // 2. JDBC Batch entry 完整业务 SQL 折叠
  if (/Batch entry \d+\s+(?:UPDATE|INSERT|DELETE)/i.test(s)) {
    const tbl = s.match(/(UPDATE|INSERT\s+INTO|DELETE\s+FROM)\s+([^\s(]+)/i);
    const err = s.match(/was aborted:\s*([\s\S]+)$/);
    const action = tbl ? `${tbl[1].toUpperCase()} ${tbl[2]}` : 'SQL已脱敏';
    const tail = err ? err[1] : '(详情已截断)';
    s = s.replace(
      /Batch entry \d+[\s\S]+$/,
      `Batch entry (${action}, 业务数据已脱敏) was aborted: ${tail}`,
    );
  }

  // 3. PG/GP 行级 PII：DETAIL: Failing row contains (...) / DETAIL: Key (...)= (...) ...
  s = s.replace(/(Failing row contains\s*)\([^)]*\)/gi, '$1([行级数据已脱敏])');
  s = s.replace(/(DETAIL:\s*Key\s*\([^)]+\)\s*=\s*)\([^)]*\)/gi, '$1([键值已脱敏])');

  // 4. Flink RowData / Changelog 行数据（可能含患者姓名、身份证号、住院号）
  s = s.replace(/\b(GenericRowData|BinaryRowData|Row)\([^)]*\)/g, '$1([行级数据已脱敏])');
  s = s.replace(/(^|[\s:;,])(\+I|-U|\+U|-D)\[[^\]]*\]/g, '$1$2([行级数据已脱敏])');

  // 5. 裸 INSERT ... VALUES (...) 中的具体数据值折叠
  s = s.replace(/(INSERT\s+INTO\s+[^\s(]+(?:\s*\([^)]*\))?\s+VALUES\s*)\([^)]*\)/gi, '$1([值已脱敏])');

  return s;
}

export function extractExceptionBlocks(logText) {
  const lines = String(logText || '').split(/\r?\n/);
  const blocks = [];
  let inBlock = false;
  let startLineIdx = -1;
  let current = [];

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    if (!inBlock && /exception\s*start/i.test(line)) {
      inBlock = true;
      startLineIdx = i;
      current = [line];
    } else if (inBlock) {
      current.push(line);
      if (/exception\s*end/i.test(line)) {
        blocks.push({
          startLine: startLineIdx + 1,
          endLine: i + 1,
          lines: current,
        });
        inBlock = false;
        startLineIdx = -1;
        current = [];
      }
    }
  }
  if (inBlock && current.length) {
    blocks.push({
      startLine: startLineIdx + 1,
      endLine: lines.length,
      lines: [...current, '[提示: 日志末尾未匹配到 Exception End]'],
    });
  }
  return { totalLines: lines.length, lines, blocks };
}

export function extractPrecedingEngineContext(allLines, exceptionStartLine1Based, maxLines = 30) {
  const excIdx = Math.max(0, exceptionStartLine1Based - 1);
  let anchorIdx = -1;
  for (let i = excIdx - 1; i >= Math.max(0, excIdx - 200); i--) {
    if (/Convert engine json to sql end/i.test(allLines[i])) {
      anchorIdx = i + 1;
      break;
    }
  }
  if (anchorIdx >= 0 && excIdx - anchorIdx > 0) {
    const slice = allLines
      .slice(anchorIdx, excIdx)
      .filter(
        l =>
          l.trim() !== '' &&
          !/^\s*at\s+/.test(l) &&
          !/^-+\s*Exception\s+(Start|End)\s*-+$/i.test(l.trim()),
      );
    return slice.slice(-maxLines).map(sanitizeLine);
  }
  const windowStart = Math.max(0, excIdx - Math.max(maxLines, 40));
  const windowLines = allLines.slice(windowStart, excIdx);
  const picked = [];
  const tailStart = Math.max(0, windowLines.length - 8);
  for (let i = 0; i < windowLines.length; i++) {
    const l = windowLines[i];
    if (!l.trim() || /^\s*at\s+/.test(l)) continue;
    if (
      i >= tailStart ||
      /\[ERROR\]|\[WARN\]|Exception|Failed|Exit|OOM|Killed|trying submit|engine\/execute|get-token|flink-address/i.test(l)
    ) {
      picked.push(sanitizeLine(l));
    }
  }
  return picked.slice(-maxLines);
}

export function summarizeExceptionBlock(blockLines) {
  let errorSource = null;
  const causeChain = [];
  const rawMeaningful = [];

  for (const rawLine of blockLines) {
    const clean = sanitizeLine(rawLine).trim();
    if (!clean) continue;
    if (/^-+\s*Exception\s+(Start|End)\s*-+$/i.test(clean)) continue;
    const srcMatch = clean.match(/^<<<<<\s*Error Source:\s*(.+?)\s*>>>>>$/i);
    if (srcMatch) {
      errorSource = srcMatch[1].trim();
      continue;
    }
    if (/^\s*at\s+/.test(rawLine) || /^\.\.\.\s*\d+\s+more/.test(clean)) continue;

    rawMeaningful.push(clean);
    if (
      /^Caused by:/i.test(clean) ||
      /^[a-zA-Z0-9_.$]+(?:Exception|Error)(?::|$)/.test(clean) ||
      /^ERROR:/i.test(clean) ||
      /^ORA-\d{5}:/i.test(clean)
    ) {
      if (!causeChain.includes(clean)) {
        causeChain.push(clean);
      }
    }
  }

  const rootCause =
    causeChain.length > 0
      ? causeChain[causeChain.length - 1]
      : rawMeaningful.length > 0
        ? rawMeaningful.join(' | ')
        : '(空)';

  return {
    errorSource,
    causeChain,
    rootCause,
    rawBodyLines: rawMeaningful.slice(0, 12),
  };
}

export function classifyTaskError(summary) {
  const combined = `${summary.errorSource || ''} ${summary.rootCause || ''} ${(summary.causeChain || []).join(' ')}`;

  if (
    /EngineJobResult/i.test(summary.errorSource || '') &&
    /^(null|\(空\))$/i.test((summary.rootCause || '').trim())
  ) {
    return {
      code: 'ENGINE_RESULT_NULL',
      label: '引擎结果回传为空（已自动提取异常前提交/引擎日志）',
    };
  }
  if (
    /OutOfMemoryError|Java heap space|Metaspace|Direct buffer memory|GC overhead limit|Checkpoint expired|Checkpoint was declined|NoResourceAvailableException|Insufficient number of network buffers|TaskManager.*(?:lost|not reachable|heartbeat timeout)/i.test(
      combined,
    )
  ) {
    return {
      code: 'FLINK_MEMORY_OR_CHECKPOINT',
      label: 'Flink 集群内存/资源不足、Checkpoint 超时或 TaskManager 失联',
    };
  }
  if (
    /column\s+"?.+?"?\s+of relation|relation\s+"?.+?"?\s+does not exist|invalid input syntax for type|Unknown column|Table\s+'[^']+'\s+doesn't exist|ORA-00904|ORA-00942|ORA-01722|ORA-12899|value too long for type/i.test(
      combined,
    )
  ) {
    return {
      code: 'DDL_SCHEMA_MISMATCH',
      label: '目标库表结构/字段或类型长度与映射不匹配',
    };
  }
  if (
    /is NOT NULL,?\s*however,?\s*a null value|violates not-null constraint|violates unique constraint|duplicate key|Duplicate entry|cannot be null|ORA-00001|ORA-01400/i.test(
      combined,
    )
  ) {
    return {
      code: 'DATA_CONSTRAINT_VIOLATION',
      label: '数据非空或主键/唯一约束冲突',
    };
  }
  if (
    /SQLServerException|语法错误|Syntax error|Invalid object name|Invalid column name|You have an error in your SQL syntax|ORA-00933|ORA-00936|ORA-00923|ORA-00907/i.test(
      combined,
    )
  ) {
    return {
      code: 'SOURCE_SQL_ERROR',
      label: '源端 SQL 语法或对象错误',
    };
  }
  if (
    /Connection refused|timed out|SocketTimeout|authentication failed|permission denied|Lock wait timeout|Communications link failure|ORA-12170|ORA-12541|ORA-01017|ORA-01031|Access denied for user/i.test(
      combined,
    )
  ) {
    return {
      code: 'CONNECTION_OR_TIMEOUT',
      label: '数据源连接、权限或锁超时异常',
    };
  }
  if (/connections cannot be empty/i.test(combined)) {
    return {
      code: 'CONFIG_EMPTY_OR_INVALID',
      label: '任务画布/连接配置不完整',
    };
  }
  return {
    code: 'UNKNOWN_TASK_ERROR',
    label: '其他任务级异常',
  };
}

/**
 * 归一化根因模板：把“同一种错但表名/具体约束值不同”的报错合并，并提取具体实体供配置定位。
 */
export function normalizeRootCause(rootCause) {
  const raw = String(rootCause || '').trim();
  const entities = { table: null, column: null, syntaxToken: null };

  // PG/GP 缺列
  const mColRel = raw.match(/column\s+"([^"]+)"\s+of relation\s+"([^"]+)"\s+does not exist/i);
  if (mColRel) {
    entities.column = mColRel[1];
    entities.table = mColRel[2];
    return { template: raw.replace(/of relation\s+"[^"]+"/i, 'of relation "<table>"'), entities };
  }

  // PG/GP 缺表
  const mRel = raw.match(/relation\s+"([^"]+)"\s+does not exist/i);
  if (mRel) {
    entities.table = mRel[1];
    return { template: raw.replace(/relation\s+"[^"]+"/i, 'relation "<table>"'), entities };
  }

  // MySQL 缺列
  const mMysqlCol = raw.match(/Unknown column\s+'([^']+)'\s+in\s+'([^']+)'/i);
  if (mMysqlCol) {
    entities.column = mMysqlCol[1];
    return { template: raw, entities };
  }

  // Oracle 缺列 ORA-00904: "COL": invalid identifier
  const mOraCol = raw.match(/ORA-00904:\s*"?([^":\s]+)"?:/i);
  if (mOraCol) {
    entities.column = mOraCol[1];
    return { template: raw, entities };
  }

  // Flink NOT NULL 约束
  const mNotNull = raw.match(/Column\s+['"]([^'"]+)['"]\s+is NOT NULL/i);
  if (mNotNull) {
    entities.column = mNotNull[1];
    return { template: raw, entities };
  }

  // PG/GP violates not-null constraint on column "xxx" of relation "yyy"
  const mPgNotNull = raw.match(/null value in column\s+"([^"]+)"(?:\s+of relation\s+"([^"]+)")?/i);
  if (mPgNotNull) {
    entities.column = mPgNotNull[1];
    entities.table = mPgNotNull[2] || null;
    const tpl = entities.table ? raw.replace(/of relation\s+"[^"]+"/i, 'of relation "<table>"') : raw;
    return { template: tpl, entities };
  }

  // SQL Server / PG 语法错误
  const mSyntax = raw.match(/[“"']([^”"']+)[”"']附近有语法错误|syntax error at or near\s+["']([^"']+)["']/i);
  if (mSyntax) {
    entities.syntaxToken = mSyntax[1] || mSyntax[2];
    return { template: raw, entities };
  }

  return { template: raw, entities };
}

/**
 * 剥离单行 SQL 中的块注释状态与行注释，返回有效代码段（支持行内 `/* ... *\/`）。
 */
function stripSqlCommentsLine(line, state) {
  let code = '';
  let i = 0;
  const len = line.length;
  while (i < len) {
    if (state.inBlockComment) {
      const end = line.indexOf('*/', i);
      if (end < 0) return code;
      state.inBlockComment = false;
      i = end + 2;
      continue;
    }
    if (line[i] === '/' && line[i + 1] === '*') {
      state.inBlockComment = true;
      i += 2;
      continue;
    }
    if (line[i] === '-' && line[i + 1] === '-') {
      break;
    }
    code += line[i];
    i++;
  }
  return code;
}

export function extractConfigEvidence(task, rootCause, entities) {
  if (!task?.taskParams) return null;
  let tp;
  try {
    tp = JSON.parse(task.taskParams);
  } catch {
    return null;
  }

  const transform = (tp.steps || []).find(s => s?.data?.type === 'transform');
  const innerSteps = transform?.data?.steps || [];
  if (!innerSteps.length) {
    return {
      etlJobId: unwrapId(tp.jobId || tp.jobRun?.jobId || task.etlJobId),
      etlTaskId: unwrapId(tp.etlTaskId || tp.jobRun?.taskId || task.etlTaskId),
      mode: tp.mode || null,
      stepCount: (tp.steps || []).length,
    };
  }

  const sources = [];
  let target = null;
  const matchedMappings = [];
  const matchedColumns = [];
  const matchedSqlSnippets = [];

  const targetColLower = entities?.column ? entities.column.toLowerCase() : null;
  const syntaxToken = entities?.syntaxToken || null;

  for (const step of innerSteps) {
    const d = step?.data || {};
    if (d.type === 'TableInput') {
      const fullTable = d.schema ? `${d.schema}.${d.tableName}` : d.tableName;
      sources.push({
        stepType: 'TableInput',
        table: fullTable,
        whereString: d.whereString ? sanitizeLine(d.whereString) : null,
      });
      if (targetColLower && Array.isArray(d.columns)) {
        const hit = d.columns.find(
          c =>
            String(c.columnName || '').toLowerCase() === targetColLower ||
            String(c.asName || '').toLowerCase() === targetColLower,
        );
        if (hit) {
          matchedColumns.push({
            location: `TableInput(${fullTable})`,
            columnName: hit.columnName,
            columnType: hit.columnType,
            notNull: Boolean(hit.notNull),
          });
        }
      }
      if (syntaxToken && d.whereString && String(d.whereString).includes(syntaxToken)) {
        matchedSqlSnippets.push({
          location: `TableInput(${fullTable}).whereString`,
          snippet: sanitizeLine(d.whereString),
        });
      }
    } else if (d.type === 'SqlInput') {
      const script = String(d.script || '');
      const scriptLines = script.split(/\r?\n/);
      sources.push({
        stepType: 'SqlInput',
        schema: d.schema || null,
        name: d.name || d.tableName || 'SqlInput',
        scriptLines: scriptLines.length,
      });

      if (
        syntaxToken ||
        /SQLServerException|语法错误|Syntax error|Invalid object|Invalid column|ORA-009/i.test(rootCause || '')
      ) {
        const commentState = { inBlockComment: false };
        const hits = [];
        const activeLines = [];
        for (let i = 0; i < scriptLines.length; i++) {
          const line = scriptLines[i];
          const codePart = stripSqlCommentsLine(line, commentState);
          if (codePart.trim() && activeLines.length < 12) {
            activeLines.push(`L${i + 1}: ${sanitizeLine(line)}`);
          }
          if (syntaxToken && codePart.includes(syntaxToken)) {
            const from = Math.max(0, i - 1);
            const to = Math.min(scriptLines.length, i + 2);
            hits.push({
              hitLine: i + 1,
              context: scriptLines.slice(from, to).map((l, idx) => `L${from + idx + 1}: ${sanitizeLine(l)}`),
            });
          }
        }
        if (hits.length > 0) {
          matchedSqlSnippets.push({
            location: `SqlInput(${d.name || 'script'})`,
            matchedToken: syntaxToken,
            hits: hits.slice(0, 3),
          });
        } else if (activeLines.length > 0) {
          matchedSqlSnippets.push({
            location: `SqlInput(${d.name || 'script'})`,
            activeSqlPreview: activeLines,
          });
        }
      }
    } else if (d.type === 'TableOutput') {
      const fullTable = d.schema ? `${d.schema}.${d.tableName}` : d.tableName;
      target = {
        stepType: 'TableOutput',
        table: fullTable,
        operateType: d.operateType || null,
        columnCount: Array.isArray(d.columns) ? d.columns.length : null,
        mappingCount: Array.isArray(d.mapping) ? d.mapping.length : null,
      };
      if (targetColLower) {
        if (Array.isArray(d.mapping)) {
          for (const m of d.mapping) {
            const tCol = String(m?.target?.columnName || '').toLowerCase();
            const sCol = String(m?.source?.columnName || '').toLowerCase();
            if (tCol === targetColLower || sCol.includes(targetColLower)) {
              matchedMappings.push({
                targetTable: fullTable,
                targetColumn: m?.target?.columnName,
                targetType: m?.target?.columnType,
                targetPk: Boolean(m?.target?.pk),
                targetNotNull: Boolean(m?.target?.notNull),
                sourceType: m?.source?.type || null,
                sourceExpr: m?.source?.columnName ? sanitizeLine(m.source.columnName) : null,
              });
            }
          }
        }
        if (Array.isArray(d.columns)) {
          const hit = d.columns.find(c => String(c.columnName || '').toLowerCase() === targetColLower);
          if (hit) {
            matchedColumns.push({
              location: `TableOutput(${fullTable}).columns`,
              columnName: hit.columnName,
              columnType: hit.columnType,
              pk: Boolean(hit.pk),
              notNull: Boolean(hit.notNull),
            });
          }
        }
      }
    }
  }

  const evidence = {
    etlJobId: unwrapId(tp.jobId || tp.jobRun?.jobId || task.etlJobId),
    etlTaskId: unwrapId(tp.etlTaskId || tp.jobRun?.taskId || task.etlTaskId),
    mode: tp.mode || null,
    sources,
    target,
  };
  if (matchedMappings.length) evidence.matchedMappings = matchedMappings;
  if (matchedColumns.length) evidence.matchedColumns = matchedColumns;
  if (matchedSqlSnippets.length) evidence.matchedSqlSnippets = matchedSqlSnippets;
  return evidence;
}

export function parseStateHistory(raw) {
  if (!raw) return [];
  if (Array.isArray(raw)) return raw;
  try {
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

/**
 * 自适应调度停摆检测：
 * 依据窗口内最近记录的相邻触发间隔中位数自动设定阈值（默认 max(15, medianGap * 3)），
 * 仅对高频调度（中位间隔 <= 30 分钟且样本 >= 5）自动告警，避免小时级/日批机构误报；
 * 也可通过 --stall-minutes 显式覆写阈值。
 */
export function computeSchedulerFreshness(rows, nowMs, { untilMs = null, stallMinutesOverride = null } = {}) {
  if (!rows || rows.length === 0 || untilMs) return null;

  const timestamps = rows
    .map(r => getRecordTimeMs(r))
    .filter(ts => ts !== null)
    .sort((a, b) => b - a);
  if (!timestamps.length) return null;

  const latestRec = rows[0];
  const latestMs = timestamps[0];
  const minutesSinceLastRun = Math.max(0, Math.round((nowMs - latestMs) / 60000));

  // 计算正间隔（过滤掉同一秒并发触发的 0 分钟间隔）
  const gaps = [];
  for (let i = 0; i < Math.min(timestamps.length - 1, 40); i++) {
    const diffMin = (timestamps[i] - timestamps[i + 1]) / 60000;
    if (diffMin >= 0.5) gaps.push(diffMin);
  }
  gaps.sort((a, b) => a - b);
  const medianGapMinutes =
    gaps.length > 0 ? Number(gaps[Math.floor(gaps.length / 2)].toFixed(1)) : null;

  let thresholdMinutes;
  let possibleSchedulerStall = false;
  if (stallMinutesOverride) {
    thresholdMinutes = stallMinutesOverride;
    possibleSchedulerStall = minutesSinceLastRun >= thresholdMinutes;
  } else if (gaps.length >= 4 && medianGapMinutes !== null && medianGapMinutes <= 30) {
    thresholdMinutes = Math.max(15, Math.ceil(medianGapMinutes * 3));
    possibleSchedulerStall = minutesSinceLastRun >= thresholdMinutes;
  } else {
    thresholdMinutes = null;
    possibleSchedulerStall = false;
  }

  return {
    latestRecordStartTime: latestRec.startTime || latestRec.commandStartTime || null,
    latestRecordName: latestRec.name || null,
    latestRecordState: latestRec.state || null,
    minutesSinceLastRun,
    medianGapMinutes,
    thresholdMinutes,
    possibleSchedulerStall,
  };
}

/**
 * 判定单个周期作业的运行历史趋势（区分 RUNNING_EXECUTION 进行中与真正已恢复）。
 */
export function evaluateJobTrend(records) {
  if (!records || records.length === 0) return 'NO_RECENT_RUNS';
  const abnormal = records.filter(pi => ABNORMAL_STATES.has(pi.state));
  const latestState = records[0].state;

  if (abnormal.length === 0) {
    return RUNNING_STATES.has(latestState) ? 'IN_PROGRESS_HEALTHY' : 'ALL_HEALTHY';
  }
  if (abnormal.length === records.length) return 'PERSISTENT_FAILURE';
  if (ABNORMAL_STATES.has(latestState)) return 'INTERMITTENT_OR_RECENT_REGRESSION';
  if (RUNNING_STATES.has(latestState)) {
    const latestFinished = records.find(pi => !RUNNING_STATES.has(pi.state));
    return latestFinished && ABNORMAL_STATES.has(latestFinished.state)
      ? 'RUNNING_AFTER_FAILURE'
      : 'IN_PROGRESS';
  }
  if (latestState === 'SUCCESS') return 'RECOVERED_RECENTLY';
  return 'INTERMITTENT_OR_RECENT_REGRESSION';
}
