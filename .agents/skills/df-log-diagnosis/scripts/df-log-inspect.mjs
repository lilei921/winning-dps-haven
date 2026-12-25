#!/usr/bin/env node
/**
 * df-log-inspect.mjs (v0.3)
 * 只读 DF 报错日志诊断 CLI 入口：
 * - 强制机构确认与无修改配置动态切换（orgs / --org）
 * - 巡检（patrol）、单作业（job）、单实例（instance）三种模式
 * - 信号中断自动清理临时会话与私有目录（SIGINT / SIGTERM）
 * - 默认精简输出（省略冗余 failedTaskDetails），支持 --verbose 与 --out <file> 落盘防撑爆上下文
 */
import { mkdirSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  buildTimeWindow,
  filterByTimeWindow,
  getRecordTimeMs,
  formatLocalDateTime,
  parseArgs,
  printUsage,
} from './lib/args.mjs';
import {
  DfClient,
  belongsToJob,
  inspectProcessInstance,
  inspectStreamTasks,
  inspectTaskInstance,
  matchTargetOrg,
  readConfiguredDefaultOrgId,
  resolveBaseConfigPath,
  resolveDfApiDir,
  streamJobPageArgs,
} from './lib/df-client.mjs';
import { stripInt64Sentinels, unwrapId } from './lib/lossless-json.mjs';
import {
  ABNORMAL_STATES,
  computeSchedulerFreshness,
  evaluateJobTrend,
  matchesJobNameExact,
  normalizeJobBaseName,
} from './lib/sanitize-and-parse.mjs';
import { attachSummary } from './lib/summary/report.mjs';
export { collectEvidenceGaps } from './lib/summary/report.mjs';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

export function runPatrol(client, orgId, opts) {
  const mode = opts.mode || 'batch';
  const limit = opts.limit || 30;
  const top = opts.top || 5;
  const maxPages = opts['max-pages'] || 10;
  const nowMs = Date.now();
  const timeWindow = buildTimeWindow(opts, nowMs);
  // 历史复盘（显式指定 --until）或传入 --include-recovered 时包含已自愈作业
  const includeRecovered = Boolean(opts['include-recovered'] || timeWindow.untilMs);
  const inspectOpts = {
    orgId,
    maxPages: opts['max-pages'] || 10,
    maxTasks: opts['max-tasks'] || 15,
    maxLogPages: opts['max-log-pages'] || 20,
    contextLines: opts['context-lines'] || 30,
    withConfig: !opts['no-config-snapshot'],
    includeTaskDetails: Boolean(opts.verbose || opts.out),
  };

  const result = {
    command: 'patrol',
    orgId,
    mode,
    sampledAt: formatLocalDateTime(new Date(nowMs)),
    timeWindow: timeWindow.active
      ? { since: timeWindow.sinceText, until: timeWindow.untilText, maxPages }
      : null,
  };

  if (mode === 'batch' || mode === 'both') {
    const fetched = client.fetchWindowedPages(['df-integration', 'batch-job-page', orgId], {
      timeWindow,
      limit,
      maxPages,
    });
    const rows = fetched.rows.slice().sort((a, b) => (getRecordTimeMs(b) ?? 0) - (getRecordTimeMs(a) ?? 0));
    const schedulerFreshness = computeSchedulerFreshness(rows, nowMs, {
      untilMs: timeWindow.untilMs,
      stallMinutesOverride: opts['stall-minutes'] || null,
    });

    const stateCounts = {};
    const latestStateByJob = new Map();
    const abnormalByJob = new Map();
    for (const r of rows) {
      stateCounts[r.state] = (stateCounts[r.state] || 0) + 1;
      const base = normalizeJobBaseName(r.name);
      const identity = JSON.stringify([base, unwrapId(r.etlJobId), unwrapId(r.processDefinitionCode)]);
      if (!latestStateByJob.has(identity)) {
        latestStateByJob.set(identity, { state: r.state, startTime: r.startTime, id: unwrapId(r.id) });
      }
      if (!ABNORMAL_STATES.has(r.state)) continue;
      if (!abnormalByJob.has(identity)) {
        abnormalByJob.set(identity, {
          identity, jobBaseName: base,
          occurrencesInWindow: 0,
          states: {},
          latestInstance: r,
        });
      }
      const entry = abnormalByJob.get(identity);
      entry.occurrencesInWindow += 1;
      entry.states[r.state] = (entry.states[r.state] || 0) + 1;
    }

    const abnormalJobs = [...abnormalByJob.values()]
      .map(j => {
        const latestOverall = latestStateByJob.get(j.identity);
        const currentlyRecovered = latestOverall?.state === 'SUCCESS';
        return {
          ...j,
          currentlyRecovered,
          latestOverallState: latestOverall?.state ?? j.latestInstance.state,
        };
      })
      .sort((a, b) => {
        if (a.currentlyRecovered !== b.currentlyRecovered) return a.currentlyRecovered ? 1 : -1;
        return b.occurrencesInWindow - a.occurrencesInWindow;
      });

    const toDiagnose = (includeRecovered ? abnormalJobs : abnormalJobs.filter(j => !j.currentlyRecovered)).slice(0, top);
    const diagnosed = toDiagnose.map(job => ({
      jobBaseName: job.jobBaseName,
      occurrencesInWindow: job.occurrencesInWindow,
      statesInWindow: job.states,
      currentlyRecovered: job.currentlyRecovered,
      latestDiagnosis: inspectProcessInstance(client, job.latestInstance, inspectOpts),
    }));

    result.batch = {
      totalRecords: fetched.totalRecords,
      pagesFetched: fetched.pagesFetched,
      scannedRecords: fetched.scannedRecords,
      matchedInWindow: rows.length,
      windowTruncated: fetched.windowTruncated,
      schedulerFreshness,
      stateDistribution: stateCounts,
      uniqueAbnormalJobsInWindow: abnormalJobs.length,
      abnormalJobList: abnormalJobs.map(j => ({
        jobBaseName: j.jobBaseName,
        occurrencesInWindow: j.occurrencesInWindow,
        statesInWindow: j.states,
        currentlyRecovered: j.currentlyRecovered,
        latestOverallState: j.latestOverallState,
        etlJobId: unwrapId(j.latestInstance.etlJobId),
        latestAbnormalId: unwrapId(j.latestInstance.id),
        latestAbnormalState: j.latestInstance.state,
        latestAbnormalStartTime: j.latestInstance.startTime,
        latestAbnormalDuration: j.latestInstance.duration,
      })),
      diagnosedTopJobs: diagnosed,
    };
  }

  if (mode === 'stream' || mode === 'both') {
    // 走原生 HTTP 路由，避免 stream-job-page-1 重名后缀漂移
    const fetched = client.fetchWindowedPages(streamJobPageArgs(orgId), {
      timeWindow,
      limit: Math.max(limit, 50),
      maxPages,
    });
    const streamDiag = inspectStreamTasks(client, fetched.rows, { top, inspectOpts });
    result.stream = {
      totalRecords: fetched.totalRecords,
      pagesFetched: fetched.pagesFetched,
      scannedRecords: fetched.scannedRecords,
      matchedInWindow: fetched.rows.length,
      windowTruncated: fetched.windowTruncated,
      ...streamDiag,
    };
  }

  return result;
}

export function runJobDiagnosis(client, orgId, opts) {
  const name = opts.name ? String(opts.name).trim() : null;
  const scheduleId = opts['schedule-id'] ? String(opts['schedule-id']).trim() : null;
  if (!name && !scheduleId) {
    throw new Error('job 模式必须提供 --name 或 --schedule-id');
  }

  const wantedMode = opts['execution-mode'] || null;
  const historySize = opts.history || 10;
  const inspectLatest = opts['inspect-latest'] || 1;
  const maxPages = opts['max-pages'] || 10;
  const timeWindow = buildTimeWindow(opts);
  const inspectOpts = {
    orgId,
    maxPages: opts['max-pages'] || 10,
    maxTasks: opts['max-tasks'] || 15,
    maxLogPages: opts['max-log-pages'] || 20,
    contextLines: opts['context-lines'] || 30,
    withConfig: !opts['no-config-snapshot'],
    includeTaskDetails: Boolean(opts.verbose || opts.out),
  };

  let targetScheduleJob = null;
  let isStreaming = wantedMode === 'STREAMING';
  let records = [];
  let sourcePath = isStreaming ? 'get-stream-logs' : 'get-job-logs';
  let windowTruncated = false;
  let pagesFetched = 1;

  if (scheduleId) {
    // 仅传 --schedule-id 时自动调 get-schedule-job 补全名称、执行模式与元信息
    try {
      const detailResp = client.call({ id: scheduleId, orgId }, ['df-integration', 'get-schedule-job']);
      const sj = detailResp.data;
      if (sj && !Array.isArray(sj) && typeof sj === 'object' && (!sj.id || unwrapId(sj.id) === scheduleId)) {
        const modeFromServer = sj.executionMode ? String(sj.executionMode).toUpperCase() : null;
        if (!wantedMode && modeFromServer) {
          isStreaming = modeFromServer === 'STREAMING';
        }
        targetScheduleJob = {
          scheduleJobId: unwrapId(sj.id) || scheduleId,
          etlJobId: unwrapId(sj.jobId),
          name: sj.name || null,
          executionMode: modeFromServer || wantedMode || 'BATCH',
          releaseState: sj.releaseState || null,
          failureStrategy: sj.failureStrategy || null,
          executionType: sj.executionType || null,
          crontab: sj.crontab ?? null,
        };
      }
    } catch {
      // 元数据缺失时仍可按用户给出的 ID 查询运行历史。
      (client.coverage ??= []).push({ source: 'get-schedule-job', stopReason: 'QUERY_ERROR' });
    }
    if (!targetScheduleJob) {
      targetScheduleJob = { scheduleJobId: scheduleId, orgId, executionMode: wantedMode || 'BATCH' };
    }
    sourcePath = isStreaming ? 'get-stream-logs' : 'get-job-logs';
    const fetched = client.fetchWindowedPages(['df-integration', sourcePath], {
      timeWindow,
      limit: historySize,
      maxPages,
      key: { id: scheduleId, orgId },
    });
    records = fetched.rows;
    windowTruncated = fetched.windowTruncated;
    pagesFetched = fetched.pagesFetched;
  } else {
    const schedules = client.fetchWindowedPages(['df-integration', 'page-etl-schedule-job', orgId],
      { maxPages, scanAll: true, searchKey: name });
    const rawCandidates = schedules.rows.filter(row => belongsToJob(row, orgId, {}));
    if (schedules.windowTruncated) return { command: 'job', orgId, status: 'INCOMPLETE_JOB_SEARCH',
      message: '调度候选未查全，扩大 --max-pages 或按调度 ID 查询' };
    const dedupMap = new Map();
    for (const c of rawCandidates) {
      const cid = unwrapId(c.id);
      if (!dedupMap.has(cid)) dedupMap.set(cid, c);
    }
    let candidates = [...dedupMap.values()];
    if (wantedMode) {
      candidates = candidates.filter(c => String(c.executionMode || '').toUpperCase() === wantedMode);
    }
    const exact = candidates.filter(c => c.name === name);
    const matched = exact.length ? exact : candidates;

    if (matched.length > 1 || (matched.length && !exact.length)) {
      return {
        command: 'job',
        orgId,
        status: 'AMBIGUOUS_JOB_NAME',
        queryName: name,
        message: `无法唯一精确匹配，找到 ${matched.length} 个调度候选，请补充 --execution-mode BATCH|STREAMING 或使用 --schedule-id 指定`,
        candidates: matched.map(c => ({
          scheduleJobId: unwrapId(c.id),
          etlJobId: unwrapId(c.jobId),
          name: c.name,
          executionMode: c.executionMode,
          releaseState: c.releaseState,
          crontab: c.crontab ?? null,
        })),
      };
    }

    if (matched.length === 1) {
      const m0 = matched[0];
      isStreaming = String(m0.executionMode || '').toUpperCase() === 'STREAMING';
      targetScheduleJob = {
        scheduleJobId: unwrapId(m0.id),
        etlJobId: unwrapId(m0.jobId),
        name: m0.name,
        executionMode: m0.executionMode,
        releaseState: m0.releaseState,
        failureStrategy: m0.failureStrategy,
        executionType: m0.executionType,
        crontab: m0.crontab ?? null,
      };
      sourcePath = isStreaming ? 'get-stream-logs' : 'get-job-logs';
      const fetched = client.fetchWindowedPages(['df-integration', sourcePath], {
        timeWindow,
        limit: historySize,
        maxPages,
        key: { id: unwrapId(m0.id), orgId },
      });
      records = fetched.rows;
      windowTruncated = fetched.windowTruncated;
      pagesFetched = fetched.pagesFetched;
    }
  }

  // 两种入口共享回查逻辑。未确认的 ID 不能用其他同名作业替代。
  const matchTarget = targetScheduleJob?.name || name;
  records = records.filter(row => belongsToJob(row, orgId, targetScheduleJob || {}));
  if (!records.length && matchTarget && (!scheduleId || targetScheduleJob?.name)) {
    sourcePath = isStreaming ? 'stream-job-page-fallback' : 'batch-job-page-fallback';
    const route = isStreaming ? streamJobPageArgs(orgId) : ['df-integration', 'batch-job-page', orgId];
    const fetched = client.fetchWindowedPages(route, {
      timeWindow, scanAll: true, maxPages, searchKey: isStreaming ? null : matchTarget,
    });
    const groups = new Map();
    for (const row of fetched.rows) {
      const label = isStreaming ? row.processInstanceName : row.name;
      if (!matchesJobNameExact(label, matchTarget) || !belongsToJob(row, orgId, targetScheduleJob || {})) continue;
      const base = normalizeJobBaseName(label);
      const key = JSON.stringify([base, unwrapId(row.etlJobId), unwrapId(row.processDefinitionCode)]);
      if (!groups.has(key)) groups.set(key, { name: base, etlJobId: unwrapId(row.etlJobId), rows: [] });
      groups.get(key).rows.push(row);
    }
    const candidates = [...groups.values()];
    if (candidates.length > 1) return { command: 'job', orgId, status: 'AMBIGUOUS_JOB_NAME',
      candidates: candidates.map(({ name, etlJobId }) => ({ name, etlJobId })) };
    records = candidates[0]?.rows || [];

    windowTruncated = fetched.windowTruncated;
    pagesFetched = fetched.pagesFetched;
  }

  records = filterByTimeWindow(records, timeWindow)
    .sort((a, b) => (getRecordTimeMs(b) ?? 0) - (getRecordTimeMs(a) ?? 0));
  if (!timeWindow.active) records = records.slice(0, historySize);
  if (!records.length) return { command: 'job', orgId, sourcePath, scheduleJob: targetScheduleJob,
    status: 'NO_MATCHING_RECORDS', windowTruncated, pagesFetched,
    message: '当前范围内未匹配到运行记录，需核实作业标识、运行模式与查询范围' };

  if (isStreaming) {
    const streamDiag = inspectStreamTasks(client, records, { top: 5, inspectOpts });
    return {
      command: 'job',
      executionMode: 'STREAMING',
      orgId,
      sampledAt: formatLocalDateTime(new Date()),
      timeWindow: timeWindow.active ? { since: timeWindow.sinceText, until: timeWindow.untilText, maxPages } : null,
      pagesFetched,
      windowTruncated,
      sourcePath,
      scheduleJob: targetScheduleJob,
      matchedStreamTaskRecords: records.length,
      streamDiagnosis: streamDiag,
    };
  }

  const stateCounts = {};
  for (const pi of records) {
    stateCounts[pi.state] = (stateCounts[pi.state] || 0) + 1;
  }
  const abnormalInstances = records.filter(pi => ABNORMAL_STATES.has(pi.state));
  const trendPattern = evaluateJobTrend(records);

  const diagnoses = abnormalInstances
    .slice(0, inspectLatest)
    .map(pi => inspectProcessInstance(client, pi, inspectOpts));

  return {
    command: 'job',
    executionMode: 'BATCH',
    orgId,
    sampledAt: formatLocalDateTime(new Date()),
    timeWindow: timeWindow.active ? { since: timeWindow.sinceText, until: timeWindow.untilText, maxPages } : null,
    sourcePath,
    scheduleJob: targetScheduleJob,
    historySummary: {
      checkedRuns: records.length,
      pagesFetched,
      windowTruncated,
      stateDistribution: stateCounts,
      trendPattern,
      recentRuns: records.slice(0, Math.max(historySize, 20)).map(pi => ({
        id: unwrapId(pi.id),
        etlJobId: unwrapId(pi.etlJobId),
        name: pi.name,
        state: pi.state,
        startTime: pi.startTime,
        endTime: pi.endTime,
        duration: pi.duration,
        commandType: pi.commandType,
      })),
    },
    diagnoses,
  };
}

export function runInstanceDiagnosis(client, orgId, opts) {
  const taskId = opts['task-id'] ? String(opts['task-id']).trim() : null;
  const processId = opts['process-id'] ? String(opts['process-id']).trim() : null;
  if (!taskId && !processId) {
    throw new Error('instance 模式必须提供 --task-id 或 --process-id');
  }
  const inspectOpts = {
    orgId,
    maxPages: opts['max-pages'] || 10,
    maxTasks: opts['max-tasks'] || 15,
    maxLogPages: opts['max-log-pages'] || 20,
    contextLines: opts['context-lines'] || 30,
    withConfig: !opts['no-config-snapshot'],
    includeTaskDetails: Boolean(opts.verbose || opts.out),
  };

  if (taskId) {
    const detail = inspectTaskInstance(
      client,
      { id: taskId, name: `(taskInstance:${taskId})`, taskType: null, state: null, startTime: null, endTime: null, logPath: null },
      { ...inspectOpts, directRead: true },
    );
    return {
      command: 'instance',
      targetType: 'task',
      orgId,
      sampledAt: formatLocalDateTime(new Date()),
      detail,
    };
  }

  const limit = opts['scan-limit'] || 100;
  const matches = row => unwrapId(row.id) === String(opts['process-id']) && belongsToJob(row, orgId, {});
  const fetched = client.fetchWindowedPages(['df-integration', 'batch-job-page', orgId], {
    limit, maxPages: opts['max-pages'] || limit, untilMatch: matches,
  });
  const targetPi = fetched.rows.find(matches);
  if (!targetPi) {
    throw new Error(`已扫描 ${fetched.scannedRecords} 条周期记录（${fetched.stopReason}），未找到实例 ${processId}` +
      (fetched.windowTruncated ? '，可扩大 --scan-limit 或按作业查询' : ''));
  }
  return {
    command: 'instance',
    scannedRecords: fetched.scannedRecords,
    pagesFetched: fetched.pagesFetched,
    targetType: 'process',
    orgId,
    sampledAt: formatLocalDateTime(new Date()),
    diagnosis: inspectProcessInstance(client, targetPi, { ...inspectOpts, includeChildren: true }),
  };
}

export function runCommand(command, client, org, opts) {
  const orgId = org.orgId;
  const sampledAt = formatLocalDateTime(new Date());
  let output;
  if (command === 'patrol') output = runPatrol(client, orgId, opts);
  else if (command === 'job') output = runJobDiagnosis(client, orgId, opts);
  else if (command === 'instance') output = runInstanceDiagnosis(client, orgId, opts);
  else throw new Error('未知诊断命令 ' + command);
  return attachSummary({ orgId, orgName: org.orgName, sampledAt, ...output, coverage: client.coverage || [] });
}

export function writeAndEmit(payload, outFilePath) {
  const cleanPayload = stripInt64Sentinels(payload);
  if (outFilePath) {
    const absOut = path.resolve(outFilePath);
    mkdirSync(path.dirname(absOut), { recursive: true });
    writeFileSync(absOut, JSON.stringify(cleanPayload, null, 2) + '\n', { mode: 0o600, flag: 'wx' });
    const stdoutBrief = {
      orgId: cleanPayload.orgId,
      orgName: cleanPayload.orgName,
      command: cleanPayload.command,
      sampledAt: cleanPayload.sampledAt,
      savedTo: absOut,
      status: cleanPayload.status,
      candidates: cleanPayload.candidates,
      message: cleanPayload.message,
      coverage: cleanPayload.coverage,
      summary: cleanPayload.summary ?? null,
    };
    process.stdout.write(JSON.stringify(stdoutBrief, null, 2) + '\n');
    return;
  }
  process.stdout.write(JSON.stringify(cleanPayload, null, 2) + '\n');
}

async function main() {
  const { command, opts } = parseArgs(process.argv.slice(2));
  if (!command || opts.help) {
    printUsage();
    process.exit(opts.help ? 0 : 1);
  }

  const dfApiDir = resolveDfApiDir(opts['df-api-dir'], __dirname);
  const baseConfigPath = resolveBaseConfigPath(dfApiDir, opts.config);
  const configuredDefaultOrgId = readConfiguredDefaultOrgId(baseConfigPath);
  const client = new DfClient(dfApiDir, baseConfigPath);

  const onSignal = signal => {
    client.closeSyncBestEffort();
    process.exit(signal === 'SIGINT' ? 130 : 143);
  };
  process.once('SIGINT', onSignal);
  process.once('SIGTERM', onSignal);

  try {
    const hospitals = await client.listHospitals();
    const defaultOrg = configuredDefaultOrgId
      ? hospitals.find(h => h.orgId === configuredDefaultOrgId) || { orgId: configuredDefaultOrgId, orgName: null }
      : null;

    if (command === 'orgs') {
      writeAndEmit(
        {
          command: 'orgs',
          sampledAt: formatLocalDateTime(new Date()),
          configuredDefault: defaultOrg,
          total: hospitals.length,
          availableOrgs: hospitals,
        },
        opts.out,
      );
      return;
    }

    const rawOrgInput = opts.org ?? opts['org-id'] ?? (opts['use-default-org'] ? configuredDefaultOrgId : null);
    if (!rawOrgInput || rawOrgInput === true) {
      writeAndEmit(
        {
          command,
          status: 'ORG_REQUIRED',
          message:
            '未指定目标机构。请从 availableOrgs 中选择并通过 --org <机构名称或ID> 指定（切勿静默查询未确认机构；若用户明确同意沿用默认机构，可传 --use-default-org）。',
          configuredDefault: defaultOrg,
          totalOrgs: hospitals.length,
          availableOrgs: hospitals,
        },
        null,
      );
      process.exitCode = 2;
      return;
    }

    const matched = matchTargetOrg(hospitals, rawOrgInput);
    if (matched.status !== 'EXACT') {
      writeAndEmit(
        {
          command,
          status: matched.status === 'AMBIGUOUS' ? 'AMBIGUOUS_ORG' : 'ORG_NOT_FOUND',
          queryOrg: String(rawOrgInput),
          message:
            matched.status === 'AMBIGUOUS'
              ? `“${rawOrgInput}”匹配到多个机构，请使用精确机构名称或 orgId 指定`
              : `未找到匹配“${rawOrgInput}”的机构，请从 availableOrgs 中选择`,
          candidates: matched.status === 'AMBIGUOUS' ? matched.matches : undefined,
          availableOrgs: matched.status === 'NOT_FOUND' ? hospitals : undefined,
        },
        null,
      );
      process.exitCode = 2;
      return;
    }

    const targetOrg = matched.org;
    await client.login(targetOrg.orgId);

    const output = runCommand(command, client, targetOrg, opts);
    writeAndEmit(output, opts.out);
    if (output.status) process.exitCode = 2;
  } finally {
    process.removeListener('SIGINT', onSignal);
    process.removeListener('SIGTERM', onSignal);
    await client.close();
  }
}

if (process.argv[1] && path.resolve(process.argv[1]) === __filename) {
  main().catch(err => {
    console.error('[df-log-inspect ERROR]', err instanceof Error ? err.message : String(err));
    process.exit(1);
  });
}
