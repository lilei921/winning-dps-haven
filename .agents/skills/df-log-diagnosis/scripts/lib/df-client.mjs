/**
 * df-client.mjs
 * 基于 df-api-service 导出模块（df-auth.mjs / df-call.mjs）的进程内零冷启动只读客户端，
 * 以及流程/任务实例的真递归下钻、超长日志末尾回捞、单任务容错隔离与聚簇逻辑。
 */
import { diagnosticLines } from './evidence/lines.mjs';
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { pathToFileURL } from 'node:url';
import { getRecordTimeMs, formatLocalDateTime } from './args.mjs';
import { parseLosslessJson, stringifyLosslessJson, unwrapId } from './lossless-json.mjs';
import {
  ABNORMAL_STATES,
  classifyTaskError,
  extractConfigEvidence,
  extractExceptionBlocks,
  extractPrecedingEngineContext,
  normalizeJobBaseName,
  normalizeRootCause,
  parseStateHistory,
  sanitizeLine,
  summarizeExceptionBlock,
} from './sanitize-and-parse.mjs';

export function resolveDfApiDir(explicitDir, fromDir) {
  const candidates = [];
  if (explicitDir) candidates.push(path.resolve(explicitDir));
  if (process.env.DF_API_DIR) candidates.push(path.resolve(process.env.DF_API_DIR));

  for (const startDir of [process.cwd(), fromDir]) {
    if (!startDir) continue;
    let cur = path.resolve(startDir);
    for (let depth = 0; depth < 8; depth++) {
      candidates.push(path.join(cur, '.agents', 'skills', 'df-api-service'));
      candidates.push(path.join(cur, '.claude', 'skills', 'df-api-service'));
      const parent = path.dirname(cur);
      if (parent === cur) break;
      cur = parent;
    }
  }

  for (const dir of candidates) {
    if (
      existsSync(path.join(dir, 'scripts', 'df-auth.mjs')) &&
      existsSync(path.join(dir, 'scripts', 'df-call.mjs'))
    ) {
      return dir;
    }
  }
  throw new Error('未找到 df-api-service 目录，请通过 --df-api-dir 或环境变量 DF_API_DIR 指定');
}

export function resolveBaseConfigPath(dfApiDir, explicitConfigPath) {
  const targetConfig = explicitConfigPath
    ? path.resolve(explicitConfigPath)
    : path.join(dfApiDir, 'assets', 'config.json');
  if (!existsSync(targetConfig)) {
    throw new Error('未找到基础任务配置文件，请传 --config 或检查 df-api-service/assets/config.json');
  }
  return targetConfig;
}

export function readConfiguredDefaultOrgId(baseConfigPath) {
  try {
    const cfg = JSON.parse(readFileSync(baseConfigPath, 'utf8'));
    return cfg?.orgId ? String(cfg.orgId) : null;
  } catch {
    return null;
  }
}

export function matchTargetOrg(hospitals, query) {
  const q = String(query || '').trim();
  if (!q) return { status: 'NOT_FOUND', matches: [] };
  const byId = hospitals.filter(h => h.orgId === q);
  if (byId.length === 1) return { status: 'EXACT', org: byId[0] };
  const byExactName = hospitals.filter(h => h.orgName === q);
  if (byExactName.length === 1) return { status: 'EXACT', org: byExactName[0] };
  if (byExactName.length > 1) return { status: 'AMBIGUOUS', matches: byExactName };
  const qLower = q.toLowerCase();
  const byPartial = hospitals.filter(
    h => h.orgName.toLowerCase().includes(qLower) || String(h.orgCode || '').toLowerCase() === qLower,
  );
  if (byPartial.length === 1) return { status: 'EXACT', org: byPartial[0] };
  if (byPartial.length > 1) return { status: 'AMBIGUOUS', matches: byPartial };
  return { status: 'NOT_FOUND', matches: [] };
}

/**
 * 构建 streamJobPage 原生 HTTP 路由参数（绕开 Restish 重名后缀 -1 漂移风险）。
 */
export function streamJobPageArgs(orgId) {
  return ['post', `/dataintegration/api/v1/log/streamJobPage?orgId=${encodeURIComponent(String(orgId))}`, '-c', 'application/json'];
}

export class DfClient {
  constructor(dfApiDir, baseConfigPath, { authMod = null, callMod = null } = {}) {
    this.dfApiDir = dfApiDir;
    this.baseConfigPath = path.resolve(baseConfigPath);
    this._authMod = authMod;
    this._callMod = callMod;
    this.workDir = mkdtempSync(path.join(tmpdir(), 'df-log-diag-'));
    this.session = null;
    this.seq = 0;
    this._closed = false;
  }

  async init() {
    if (!this._authMod) {
      this._authMod = await import(pathToFileURL(path.join(this.dfApiDir, 'scripts', 'df-auth.mjs')).href);
    }
    if (!this._callMod) {
      this._callMod = await import(pathToFileURL(path.join(this.dfApiDir, 'scripts', 'df-call.mjs')).href);
    }
  }

  async listHospitals() {
    await this.init();
    const bytes = await this._authMod.hospitals(this.baseConfigPath);
    const parsed = parseLosslessJson(Buffer.isBuffer(bytes) ? bytes.toString('utf8') : String(bytes));
    if (parsed?.success !== true || !Array.isArray(parsed?.data)) {
      throw new Error('查询可选机构列表失败');
    }
    return parsed.data.map(item => ({
      orgId: unwrapId(item.dataId),
      orgName: String(item.dataName || '').trim(),
      orgCode: item.dataCode !== undefined && item.dataCode !== null ? unwrapId(item.dataCode) : null,
      parentId: item.parentId !== undefined && item.parentId !== null ? unwrapId(item.parentId) : null,
    }));
  }

  async login(targetOrgId) {
    await this.init();
    let effectiveConfig = this.baseConfigPath;
    let tempConfigPath = null;

    if (targetOrgId) {
      const cfg = JSON.parse(readFileSync(this.baseConfigPath, 'utf8'));
      if (String(cfg.orgId || '') !== String(targetOrgId)) {
        const overrideCfg = { ...cfg, orgId: String(targetOrgId) };
        if (cfg.integrationSpec) {
          overrideCfg.integrationSpec = path.resolve(path.dirname(this.baseConfigPath), cfg.integrationSpec);
        }
        tempConfigPath = path.join(this.workDir, 'runtime-config.json');
        writeFileSync(tempConfigPath, JSON.stringify(overrideCfg, null, 2) + '\n', { mode: 0o600 });
        effectiveConfig = tempConfigPath;
      }
    }

    try {
      this.session = await this._authMod.login(effectiveConfig);
      return this.session;
    } finally {
      // 含潜在凭据的临时配置文件在登录完成后立即删除，绝不滞留磁盘
      if (tempConfigPath) {
        rmSync(tempConfigPath, { force: true });
      }
    }
  }

  call(bodyObjOrNull, cmdArgs) {
    if (!this._callMod || !this.session) {
      throw new Error('DF 会话尚未初始化');
    }
    this.seq += 1;
    let bodyArg = '-';
    if (bodyObjOrNull !== null && bodyObjOrNull !== undefined) {
      bodyArg = path.join(this.workDir, `req-${this.seq}.json`);
      writeFileSync(bodyArg, stringifyLosslessJson(bodyObjOrNull) + '\n', { mode: 0o600 });
    }
    const respFile = path.join(this.workDir, `res-${this.seq}.json`);
    const status = this._callMod.executeCall(this.session, bodyArg, respFile, cmdArgs);
    const rawResp = existsSync(respFile) ? readFileSync(respFile, 'utf8') : '';
    // 请求与原始响应读取完成后即时清理临时文件，减少敏感内容驻留窗口
    if (bodyArg !== '-') rmSync(bodyArg, { force: true });
    rmSync(respFile, { force: true });
    rmSync(respFile + '.stderr', { force: true });

    if (status !== 0) {
      throw new Error(`DF 接口执行失败 (${cmdArgs.slice(0, 2).join(' ')}, exit=${status})`);
    }
    const parsed = parseLosslessJson(rawResp);
    if (parsed?.success !== true) {
      const detail = parsed?.errorDetail || parsed?.msg || '业务调用失败';
      throw new Error(
        `DF 接口业务失败 (${cmdArgs.slice(0, 2).join(' ')}): ${typeof detail === 'string' ? detail : JSON.stringify(detail)}`,
      );
    }
    return parsed;
  }

  /**
   * 通用时间窗跨页拉取：适用于 batchJobPage、streamJobPage、getJobLogs、getStreamLogs。
   */
  fetchWindowedPages(cmdArgs, { timeWindow, limit = 30, maxPages = 10, key = {}, searchKey,
    untilMatch, scanAll = false } = {}) {
    // 固定请求大小，下一页使用相同大小，避免服务端限流或末页改 size 造成偏移。
    const perPage = timeWindow?.active || scanAll ? 50 : Math.min(limit, 50);
    const budget = timeWindow?.active || scanAll ? Infinity : limit;
    const rows = [];
    const seen = new Set();
    const coverage = { source: cmdArgs[1].split('?')[0], pagesFetched: 0, scannedRecords: 0,
      totalRecords: null, missingTime: 0, duplicates: 0, stopReason: 'PAGE_LIMIT' };
    (this.coverage ??= []).push(coverage);
    let previous = Infinity;
    if (timeWindow?.active) Object.assign(coverage, {
      since: timeWindow.sinceText, until: timeWindow.untilText, descending: true, olderRecords: 0,
    });
    for (let index = 1; index <= maxPages; index++) {
      const body = { index, size: perPage, key };
      if (searchKey) body.searchKey = searchKey;
      coverage.stopReason = 'QUERY_ERROR';
      const resp = this.call(body, cmdArgs);
      if (!Array.isArray(resp.data)) throw new Error('分页响应缺少 data 数组');
      coverage.pagesFetched++;
      coverage.stopReason = 'PAGE_LIMIT';
      const count = Number(resp.count);
      if (resp.count != null && Number.isSafeInteger(count) && count >= 0) coverage.totalRecords = count;
      const page = resp.data;
      if (!page.length) {
        coverage.stopReason = coverage.totalRecords > coverage.scannedRecords ? 'EARLY_EMPTY' : 'END';
        break;
      }
      const before = coverage.scannedRecords;
      for (const row of page) {
        const id = unwrapId(row.id);
        if (id && seen.has(id)) { coverage.duplicates++; continue; }
        if (id) seen.add(id);
        coverage.scannedRecords++;
        const ts = timeWindow?.active ? getRecordTimeMs(row) : null;
        if (ts != null) {
          if (ts > previous) coverage.descending = false;
          previous = ts;
          coverage.firstTime ??= formatLocalDateTime(new Date(ts));
          coverage.lastTime = formatLocalDateTime(new Date(ts));
          if (timeWindow.sinceMs != null && ts < timeWindow.sinceMs) coverage.olderRecords++;
        }
        if (timeWindow?.active && ts === null) coverage.missingTime++;
        else if (!timeWindow?.active || ((timeWindow.sinceMs == null || ts >= timeWindow.sinceMs)
          && (timeWindow.untilMs == null || ts <= timeWindow.untilMs))) rows.push(row);
        if (untilMatch?.(row)) { coverage.stopReason = 'FOUND'; break; }
        if (coverage.scannedRecords >= budget) break;
      }
      if (coverage.stopReason === 'FOUND') break;
      if (before === coverage.scannedRecords) { coverage.stopReason = 'REPEATED_PAGE'; break; }
      if (coverage.totalRecords != null && coverage.scannedRecords >= coverage.totalRecords) {
        coverage.stopReason = 'END';
        break;
      }
      if (coverage.scannedRecords >= budget) { coverage.stopReason = 'ROW_LIMIT'; break; }
    }
    coverage.windowTruncated = !['END', 'FOUND'].includes(coverage.stopReason);
    if (timeWindow?.active) {
      coverage.windowEvidence = coverage.missingTime || coverage.duplicates ? 'DATA_GAPS'
        : coverage.stopReason === 'END' ? 'EXHAUSTED'
        : coverage.descending && coverage.olderRecords && coverage.stopReason === 'PAGE_LIMIT'
          ? 'OBSERVED_BOUNDARY' : 'PARTIAL';
    }
    return { ...coverage, rows };
  }

  /**
   * 读取任务日志：
   * 1. 遇 lineNum < limit 立即停止，不误标 truncated；
   * 2. 若读满 maxPages 页再探 1 行确认是否真有剩余；
   * 3. 若真截断且前 maxPages 页未发现 Exception Start，自动启用大步长滑动窗口向后回捞末尾异常栈！
   */
  readFullTaskLog(taskInstanceId, maxPages = 20, { tailMaxPages = 15, tailKeepLines = 3000 } = {}) {
    const cleanId = unwrapId(taskInstanceId);
    let skip = 0;
    const limit = 1000;
    const chunks = [];
    let truncated = false;
    let returnedNull = false;
    let tailScanned = false;

    for (let page = 0; page < maxPages; page++) {
      const resp = this.call(null, ['df-integration', 'read-log', cleanId, String(skip), String(limit)]);
      if (!resp.data) {
        if (page === 0) returnedNull = true;
        break;
      }
      const msg = resp.data.message || '';
      const lineNum = Number(resp.data.lineNum || 0);
      if (msg) chunks.push(msg);
      skip += lineNum;
      if (lineNum < limit) {
        // 未满页即已读到日志末尾，绝不误标 truncated
        break;
      }
      if (page === maxPages - 1) {
        // 再探测是否真的还有后续行
        const probe = this.call(null, ['df-integration', 'read-log', cleanId, String(skip), '1']);
        const probeLines = Number(probe?.data?.lineNum || 0);
        if (probeLines > 0) {
          truncated = true;
          if (probe.data.message) chunks.push(probe.data.message);
          skip += probeLines;
        }
      }
    }

    let text = chunks.join('\n');

    // 超长日志末尾回捞：若截断且前段尚未出现 Exception Start，向后滚动只保留末尾滑动窗口
    if (truncated && !/exception\s*start/i.test(text) && tailMaxPages > 0) {
      tailScanned = true;
      const tailLimit = 2000;
      let tailLines = [];
      let reachedEnd = false;
      for (let tp = 0; tp < tailMaxPages; tp++) {
        const resp = this.call(null, ['df-integration', 'read-log', cleanId, String(skip), String(tailLimit)]);
        if (!resp.data) {
          reachedEnd = true;
          break;
        }
        const msg = resp.data.message || '';
        const lineNum = Number(resp.data.lineNum || 0);
        if (msg) {
          tailLines.push(...msg.split(/\r?\n/));
          if (tailLines.length > tailKeepLines) {
            tailLines = tailLines.slice(-tailKeepLines);
          }
        }
        skip += lineNum;
        if (lineNum < tailLimit) {
          reachedEnd = true;
          break;
        }
      }
      if (tailLines.length > 0) {
        text = `${text}\n[提示: 中间日志已跳过，以下为末尾回捞窗口]\n${tailLines.join('\n')}`;
      }
      truncated = !reachedEnd;
    }

    return {
      text,
      returnedNull,
      truncated,
      tailScanned,
      readLines: skip,
    };
  }

  async close() {
    if (this._closed) return;
    this._closed = true;
    if (this.session && existsSync(this.session) && this._authMod) {
      try {
        await this._authMod.logout(this.session);
      } catch {
        // 清理失败不阻断退出
      }
    }
    rmSync(this.workDir, { recursive: true, force: true });
  }

  closeSyncBestEffort() {
    if (this._closed) return;
    this._closed = true;
    // 信号中断时的同步兜底清理（直接删去本次 workDir 和会话临时目录）
    if (this.session && existsSync(this.session)) {
      try {
        const sessionDir = path.dirname(this.session);
        if (path.basename(sessionDir).startsWith('df-restish-')) {
          rmSync(sessionDir, { recursive: true, force: true });
        }
      } catch {
        // 忽略
      }
    }
    try {
      rmSync(this.workDir, { recursive: true, force: true });
    } catch {
      // 忽略
    }
  }
}

/**
 * 真正的递归子流程展开（最多 3 层嵌套 SUB_PROCESS）。
 */
export function expandAbnormalTasksRecursive(client, tasks, depth = 0, parentChain = []) {
  const abnormal = [];
  for (const t of tasks || []) {
    if (!ABNORMAL_STATES.has(t.state)) continue;
    if (t.taskType === 'SUB_PROCESS') {
      if (depth < 3) {
        try {
          const subResp = client.call(t, ['df-integration', 'get-sub-process-task-instances']);
          const subTasks = Array.isArray(subResp.data) ? subResp.data : [];
          const expanded = expandAbnormalTasksRecursive(client, subTasks, depth + 1, [...parentChain, t.name]);
          if (expanded.length > 0) {
            abnormal.push(...expanded);
            continue;
          }
        } catch {
          // 展开失败，落到下面保留 SUB_PROCESS 节点并标为 SUB_PROCESS_FAILURE
        }
      }
      abnormal.push({
        ...t,
        _subProcessChain: parentChain.length ? parentChain : undefined,
        _subProcessUnexpanded: true,
      });
      continue;
    }
    abnormal.push(parentChain.length ? { ...t, _subProcessChain: parentChain } : t);
  }
  return abnormal;
}

export function collectFailedTasksRecursive(client, processInstance) {
  const resp = client.call(processInstance, ['df-integration', 'get-task-instances']);
  const tasks = Array.isArray(resp.data) ? resp.data : [];
  const abnormalTasks = expandAbnormalTasksRecursive(client, tasks, 0, []);
  return { totalTasks: tasks.length, tasks, abnormalTasks };
}

export function inspectTaskInstance(client, task, { maxLogPages, contextLines, withConfig, directRead = false }) {
  const taskId = unwrapId(task.id);
  const base = {
    taskInstanceId: taskId,
    taskName: task.name,
    taskType: task.taskType,
    taskExecuteType: task.taskExecuteType ?? null,
    subProcessPath: task._subProcessChain ? task._subProcessChain.join(' > ') : undefined,
    state: task.state,
    host: task.host ?? null,
    masterHost: task.masterHost ?? null,
    submitTime: task.submitTime ?? task.firstSubmitTime ?? null,
    startTime: task.startTime ?? null,
    endTime: task.endTime ?? null,
    duration: task.duration ?? null,
    retryTimes: task.retryTimes ?? 0,
    hasLogPath: directRead ? null : Boolean(task.logPath),
    logPath: task.logPath ?? null,
  };

  // 未能进一步展开的子流程节点，明确产出 SUB_PROCESS_FAILURE 分类
  if (task._subProcessUnexpanded) {
    return {
      ...base,
      classification: {
        code: 'SUB_PROCESS_FAILURE',
        label: '嵌套子流程节点失败（达到最大递归深度或子流程无明细任务）',
      },
      exceptionBlocks: [],
    };
  }

  // 未启动且无 logPath 的实时流任务，不发无意义 readLog
  if (!directRead && !task.logPath && !task.startTime && task.taskExecuteType === 'STREAM') {
    const out = {
      ...base,
      classification: {
        code: 'STREAM_NEVER_STARTED',
        label: '实时流任务未启动/无执行日志落盘（提交态即失败）',
      },
      exceptionBlocks: [],
    };
    if (withConfig) out.configEvidence = extractConfigEvidence(task, null, {});
    return out;
  }

  let logRes;
  try {
    logRes = client.readFullTaskLog(taskId, maxLogPages);
  } catch (err) {
    return {
      ...base,
      classification: {
        code: 'INSPECT_ERROR',
        label: '单任务日志拉取超时或异常（已隔离，不影响其余任务诊断）',
      },
      inspectError: sanitizeLine(err instanceof Error ? err.message : String(err)),
      exceptionBlocks: [],
    };
  }

  if (logRes.returnedNull || !logRes.text) {
    return {
      ...base,
      classification: {
        code: 'LOG_NOT_READY',
        label: task.state === 'SUBMITTED_SUCCESS' ? '任务排队中尚无日志' : '日志为空或未落盘',
      },
      exceptionBlocks: [],
    };
  }

  if (directRead && !/view task instance log error/i.test(logRes.text)) {
    base.diagnosticLines = diagnosticLines(logRes.text, contextLines, logRes.tailScanned);
  }
  const extracted = extractExceptionBlocks(logRes.text);
  const autoContextLines = contextLines > 0 ? contextLines : 30;
  const blocks = extracted.blocks.map(blk => {
    const summary = summarizeExceptionBlock(blk.lines);
    const classification = classifyTaskError(summary);
    const normalized = normalizeRootCause(summary.rootCause);
    const item = {
      lineRange: [blk.startLine, blk.endLine],
      ...summary,
      rootCauseTemplate: normalized.template,
      extractedEntities: normalized.entities,
      classification,
    };
    if (classification.code === 'ENGINE_RESULT_NULL') {
      item.precedingEngineContext = extractPrecedingEngineContext(extracted.lines, blk.startLine, autoContextLines);
    }
    return item;
  });

  if (blocks.length === 0) {
    const isLogSvcErr = /view task instance log error/i.test(logRes.text);
    const hints = directRead ? (base.diagnosticLines || []).map(item => item.text) : extracted.lines
      .filter(l => /\[ERROR\]|exception|error|caused by|failed|killed|oom/i.test(l))
      .slice(-Math.max(15, autoContextLines))
      .map(sanitizeLine);
    const out = {
      ...base,
      totalLogLines: logRes.readLines || extracted.totalLines,
      logTruncated: logRes.truncated,
      tailScanned: logRes.tailScanned || undefined,
      classification: isLogSvcErr
        ? {
            code: 'LOG_SERVICE_UNAVAILABLE',
            label: 'Worker 日志服务不可达或日志文件读取失败',
          }
        : {
            code: 'NO_EXCEPTION_MARKER',
            label: '日志中未匹配到 Exception Start/End 标记（已自动提取关键报错行）',
          },
      exceptionBlocks: [],
      autoErrorContext: hints,
    };
    if (withConfig && !isLogSvcErr) out.configEvidence = extractConfigEvidence(task, hints.join(' '), {});
    return out;
  }

  const primaryBlock = blocks[0];
  const out = {
    ...base,
    totalLogLines: logRes.readLines || extracted.totalLines,
    logTruncated: logRes.truncated,
    tailScanned: logRes.tailScanned || undefined,
    classification: primaryBlock.classification,
    exceptionBlocks: blocks,
  };
  if (withConfig) {
    out.configEvidence = extractConfigEvidence(task, primaryBlock.rootCause, primaryBlock.extractedEntities);
  }
  return out;
}

export function buildErrorClusters(inspectedTasks) {
  const clusterMap = new Map();
  for (const it of inspectedTasks) {
    const primaryBlock = it.exceptionBlocks?.[0] || null;
    const code = it.classification?.code || 'UNKNOWN_TASK_ERROR';
    const template = primaryBlock?.rootCauseTemplate || it.inspectError || it.classification?.label || '';
    const key = `${code}::${template}`;
    if (!clusterMap.has(key)) {
      clusterMap.set(key, {
        classification: it.classification,
        errorSource: primaryBlock?.errorSource || null,
        rootCauseTemplate: template,
        sampleRootCause: primaryBlock?.rootCause || it.inspectError || null,
        causeChainSample: primaryBlock?.causeChain || [],
        precedingEngineContextSample: primaryBlock?.precedingEngineContext || it.autoErrorContext || undefined,
        configEvidenceSample: it.configEvidence || undefined,
        affectedCount: 0,
        affectedHosts: [],
        logPathSample: it.logPath || undefined,
        affectedTables: [],
        affectedTasks: [],
      });
    }
    const cluster = clusterMap.get(key);
    cluster.affectedCount += 1;
    if (it.host && !cluster.affectedHosts.includes(it.host)) {
      cluster.affectedHosts.push(it.host);
    }
    const tbl = primaryBlock?.extractedEntities?.table || it.configEvidence?.target?.table || null;
    if (tbl && !cluster.affectedTables.includes(tbl)) {
      cluster.affectedTables.push(tbl);
    }
    cluster.affectedTasks.push({
      taskInstanceId: it.taskInstanceId,
      taskName: it.taskName,
      subProcessPath: it.subProcessPath,
      state: it.state,
      host: it.host || undefined,
      startTime: it.startTime,
      endTime: it.endTime,
      duration: it.duration || undefined,
      targetTable: it.configEvidence?.target?.table || tbl || undefined,
    });
  }

  return [...clusterMap.values()].map(c => {
    if (!c.affectedTables.length) delete c.affectedTables;
    if (!c.affectedHosts.length) delete c.affectedHosts;
    if (c.classification?.code !== 'LOG_SERVICE_UNAVAILABLE' && c.classification?.code !== 'LOG_NOT_READY') {
      delete c.logPathSample;
    }
    return c;
  });
}

// 运行记录与调度配置分开验证。定义编码仅用作检索线索。
export function belongsToJob(row, orgId, job) {
  if (row.orgId != null && unwrapId(row.orgId) !== String(orgId)) return false;
  if (job.etlJobId && row.etlJobId != null && unwrapId(row.etlJobId) !== unwrapId(job.etlJobId)) return false;
  if (job.processDefinitionCode && row.processDefinitionCode != null &&
      unwrapId(row.processDefinitionCode) !== unwrapId(job.processDefinitionCode)) return false;
  if (job.scheduleJobId && row.scheduleJobId != null && unwrapId(row.scheduleJobId) !== unwrapId(job.scheduleJobId)) return false;
  return true;
}

export function findBlockingRunningInstances(client, pi, orgId, maxPages = 10) {
  const code = unwrapId(pi.processDefinitionCode) || '';
  const hint = unwrapId(pi.scheduleJobId) || code.match(/^(\d+)(?:_\d+)*$/)?.[1];
  const name = normalizeJobBaseName(pi.name);
  const attempts = [];
  const checked = new Set();
  const candidates = [];
  const targetTime = getRecordTimeMs(pi);
  function related(row) {
    return belongsToJob(row, orgId, pi) &&
      (name ? normalizeJobBaseName(row.name) === name : code && unwrapId(row.processDefinitionCode) === code);
  }
  function isCandidate(row) {
    const started = getRecordTimeMs(row);
    return related(row) && unwrapId(row.id) && unwrapId(row.id) !== unwrapId(pi.id) &&
      row.state === 'RUNNING_EXECUTION' && !row.endTime && started != null &&
      targetTime != null && started <= targetTime;
  }
  function search(source, route, options) {
    try {
      const page = client.fetchWindowedPages(route, { ...options, maxPages, scanAll: true, untilMatch: isCandidate });
      const matches = page.rows.filter(related);
      attempts.push({ source, matched: matches.length, scanned: page.scannedRecords, stopReason: page.stopReason });
      for (const row of matches) {
        const id = unwrapId(row.id);
        if (!id || id === unwrapId(pi.id)) continue;
        checked.add(id);
        if (!isCandidate(row)) continue;
        candidates.push({ processInstanceId: id, name: row.name, state: row.state,
          startTime: row.startTime, duration: row.duration, host: row.host, source });
      }
    } catch {
      attempts.push({ source, stopReason: 'QUERY_ERROR' });
    }
  }
  if (hint) search('schedule', ['df-integration', 'get-job-logs'], { key: { id: hint, orgId: String(orgId) } });
  if (!candidates.length && (name || code)) {
    search('instances', ['df-integration', 'batch-job-page', orgId], { searchKey: name });
  }
  return { scheduleIdHint: hint, attempts, checkedHistoryCount: checked.size,
    status: candidates.length ? 'CANDIDATE' : 'UNRESOLVED',
    blockingCount: candidates.length, blockingInstances: candidates };
}

export function inspectProcessInstance(client, pi, options) {
  const stateHistory = parseStateHistory(pi.stateHistory);
  let totalTasks = 0;
  let tasks = [];
  let abnormalTasks = [];

  try {
    const collected = collectFailedTasksRecursive(client, pi);
    totalTasks = collected.totalTasks;
    tasks = collected.tasks;
    abnormalTasks = collected.abnormalTasks;
  } catch (err) {
    return {
      processInstanceId: unwrapId(pi.id),
      processInstanceName: pi.name,
      jobBaseName: normalizeJobBaseName(pi.name),
      state: pi.state,
      startTime: pi.startTime ?? null,
      endTime: pi.endTime ?? null,
      duration: pi.duration ?? null,
      errorLayer: 'INSPECT_ERROR',
      layerReason: `获取子任务列表失败（已隔离）: ${sanitizeLine(err instanceof Error ? err.message : String(err))}`,
      errorClusters: [],
    };
  }

  const startedTasks = tasks.filter(t => Boolean(t.startTime || t.logPath));
  const succeededTaskCount = tasks.filter(t => t.state === 'SUCCESS').length;

  let errorLayer = ABNORMAL_STATES.has(pi.state) ? 'TASK_LEVEL' : 'NO_FAILURE_CONFIRMED';
  let layerReason = '';
  let blockingInstanceLookup;

  if (ABNORMAL_STATES.has(pi.state) && (totalTasks === 0 || startedTasks.length === 0)) {
    errorLayer = 'JOB_LEVEL_INTERCEPT';
    const lastHist = stateHistory.length ? stateHistory[stateHistory.length - 1] : null;
    layerReason =
      totalTasks === 0
        ? `无子任务实例生成${lastHist?.desc ? `（调度轨迹: ${lastHist.desc}）` : ''}`
        : `子任务均未实际启动（startTime/logPath 为空）`;
    const histText = stateHistory.map(h => `${h.state}:${h.desc}`).join(' ');
    if (/serial_discard|serial_wait/i.test(histText) && options.orgId) {
      blockingInstanceLookup = findBlockingRunningInstances(client, pi, options.orgId, options.maxPages) || undefined;
    }
  }

  const inspectedTasks = [];
  if (errorLayer !== 'JOB_LEVEL_INTERCEPT') {
    const slice = abnormalTasks.slice(0, options.maxTasks);
    for (const t of slice) {
      inspectedTasks.push(inspectTaskInstance(client, t, options));
    }
  }

  const errorClusters = buildErrorClusters(inspectedTasks);

  const hasLogSvcUnavailableOnly =
    inspectedTasks.length > 0 && inspectedTasks.every(t => t.classification?.code === 'LOG_SERVICE_UNAVAILABLE');
  const hasEngineNullOnly =
    inspectedTasks.length > 0 && inspectedTasks.every(t => t.classification?.code === 'ENGINE_RESULT_NULL');

  if (hasLogSvcUnavailableOnly) {
    errorLayer = 'LOG_SERVICE_UNAVAILABLE';
    const hosts = [...new Set(inspectedTasks.map(t => t.host).filter(Boolean))];
    layerReason = `已检查的失败子任务日志均无法读取（Worker 节点: ${hosts.join(', ') || '未知'}），暂无法确认具体业务报错`;
  } else if (hasEngineNullOnly) {
    errorLayer = 'ENGINE_BOUNDARY';
    layerReason = '已检查的失败子任务均仅返回 EngineJobResult: null，已自动提取异常前提交/引擎日志';
  }

  const out = {
    processInstanceId: unwrapId(pi.id),
    processInstanceName: pi.name,
    jobBaseName: normalizeJobBaseName(pi.name),
    etlJobId: unwrapId(pi.etlJobId),
    orgId: unwrapId(pi.orgId),
    orgName: pi.orgName ?? null,
    host: pi.host ?? null,
    state: pi.state,
    commandType: pi.commandType ?? null,
    failureStrategy: pi.failureStrategy ?? null,
    startTime: pi.startTime ?? null,
    endTime: pi.endTime ?? null,
    duration: pi.duration ?? null,
    stateHistory,
    errorLayer,
    layerReason: layerReason || undefined,
    blockingInstanceLookup,
    truncatedLogs: inspectedTasks.filter(t => t.logTruncated).length,
    taskSummary: {
      totalTasks,
      succeededTaskCount,
      abnormalTaskCount: abnormalTasks.length,
      inspectedTaskCount: inspectedTasks.length,
      omittedAbnormalTasks: Math.max(0, abnormalTasks.length - inspectedTasks.length),
    },
    errorClusters,
  };

  if (options.includeChildren) {
    out.childTasks = tasks.filter(row => belongsToJob(row, options.orgId, {})).map(row => ({
      taskInstanceId: unwrapId(row.id), etlTaskId: unwrapId(row.etlTaskId), name: row.name,
      type: row.taskType, state: row.state, submitTime: row.submitTime ?? row.firstSubmitTime,
      startTime: row.startTime, endTime: row.endTime, duration: row.duration,
      retryTimes: row.retryTimes, hasLogPath: Boolean(row.logPath),
    }));
  }
  if (options.includeTaskDetails) {
    out.failedTaskDetails = inspectedTasks;
  }
  return out;
}

export function inspectStreamTasks(client, streamRows, { top = 5, inspectOpts }) {
  const byJob = new Map();
  let withLogCount = 0;
  let neverStartedCount = 0;

  for (const r of streamRows) {
    if (!ABNORMAL_STATES.has(r.state)) continue;
    const hasLog = Boolean(r.logPath || r.startTime);
    if (hasLog) withLogCount += 1;
    else neverStartedCount += 1;

    const jobKey = r.processInstanceName || `(未关联流作业:${r.name})`;
    if (!byJob.has(jobKey)) {
      byJob.set(jobKey, {
        streamJobName: jobKey,
        abnormalTaskCount: 0,
        withLogCount: 0,
        neverStartedCount: 0,
        latestSubmitTime: r.submitTime || r.firstSubmitTime || null,
        latestStartTime: r.startTime || null,
        tasks: [],
      });
    }
    const entry = byJob.get(jobKey);
    entry.abnormalTaskCount += 1;
    if (hasLog) entry.withLogCount += 1;
    else entry.neverStartedCount += 1;
    entry.tasks.push(r);
  }

  const groupedJobs = [...byJob.values()].sort((a, b) => {
    if (b.withLogCount !== a.withLogCount) return b.withLogCount - a.withLogCount;
    return b.abnormalTaskCount - a.abnormalTaskCount;
  });

  const diagnosedStreamJobs = [];
  for (const job of groupedJobs.slice(0, top)) {
    const seenTask = new Set();
    const picked = [];
    for (const t of job.tasks) {
      if (seenTask.has(t.name)) continue;
      seenTask.add(t.name);
      picked.push(t);
      if (picked.length >= inspectOpts.maxTasks) break;
    }
    const details = picked.map(t => inspectTaskInstance(client, t, inspectOpts));
    const entry = {
      streamJobName: job.streamJobName,
      abnormalTaskCount: job.abnormalTaskCount,
      withLogCount: job.withLogCount,
      neverStartedCount: job.neverStartedCount,
      latestSubmitTime: job.latestSubmitTime,
      latestStartTime: job.latestStartTime,
      omittedAbnormalTasks: job.abnormalTaskCount - details.length,
      truncatedLogs: details.filter(t => t.logTruncated).length,
      errorClusters: buildErrorClusters(details),
    };
    if (inspectOpts.includeTaskDetails) {
      entry.inspectedTasks = details;
    }
    diagnosedStreamJobs.push(entry);
  }

  return {
    abnormalCountInScope: withLogCount + neverStartedCount,
    withLogOrStartCount: withLogCount,
    neverStartedCount,
    uniqueStreamJobs: groupedJobs.length,
    streamJobList: groupedJobs.map(g => ({
      streamJobName: g.streamJobName,
      abnormalTaskCount: g.abnormalTaskCount,
      withLogCount: g.withLogCount,
      neverStartedCount: g.neverStartedCount,
      latestSubmitTime: g.latestSubmitTime,
      latestStartTime: g.latestStartTime,
    })),
    diagnosedTopStreamJobs: diagnosedStreamJobs,
  };
}
