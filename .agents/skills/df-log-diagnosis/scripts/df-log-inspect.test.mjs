import test from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { buildTimeWindow, parseArgs } from './lib/args.mjs';
import {
  parseLosslessJson,
  stringifyLosslessJson,
  stripInt64Sentinels,
  unwrapId,
} from './lib/lossless-json.mjs';
import {
  classifyTaskError,
  computeSchedulerFreshness,
  evaluateJobTrend,
  extractConfigEvidence,
  matchesJobNameExact,
  normalizeRootCause,
  sanitizeLine,
} from './lib/sanitize-and-parse.mjs';
import {
  DfClient,
  collectFailedTasksRecursive,
  inspectProcessInstance,
  streamJobPageArgs,
} from './lib/df-client.mjs';
import { buildDiagnosisSummary } from './lib/summary.mjs';
import { runJobDiagnosis, runPatrol } from './df-log-inspect.mjs';

test('args: 严格拦截拼错参数与非法枚举/数值', () => {
  assert.throws(() => parseArgs(['patrol', '--org', '1', '--hour', '24']), /不支持参数 --hour/);
  assert.throws(() => parseArgs(['patrol', '--org', '1', '--mode', 'all']), /无效 --mode/);
  assert.throws(() => parseArgs(['job', '--org', '1', '--name', 'x', '--execution-mode', 'FOO']), /无效 --execution-mode/);
  assert.throws(() => parseArgs(['patrol', '--org', '1', '--hours', '-2']), /大于 0/);
  assert.throws(() => parseArgs(['patrol', '--org', '1', '--limit', '0']), /正整数/);

  const ok = parseArgs([
    'patrol',
    '--org',
    '卫宁集团',
    '--mode',
    'both',
    '--hours',
    '2',
    '--include-recovered',
    '--verbose',
    '--out',
    '/tmp/out.json',
    '--stall-minutes',
    '25',
  ]);
  assert.equal(ok.command, 'patrol');
  assert.equal(ok.opts.mode, 'both');
  assert.equal(ok.opts.hours, 2);
  assert.equal(ok.opts['include-recovered'], true);
  assert.equal(ok.opts.verbose, true);
  assert.equal(ok.opts['stall-minutes'], 25);

  assert.throws(
    () => buildTimeWindow({ since: '2026-12-21 12:00:00', until: '2026-12-21 10:00:00' }),
    /晚于/,
  );
});

test('lossless-json: 64位超安全整数雪花ID往返字节级保真', () => {
  const raw = '{"id":501173052949129217,"small":42,"pi":3.1415926535897932,"note":"id=501173052949129217"}';
  // 验证标准 JSON.parse 确实会丢精度
  assert.notEqual(String(JSON.parse(raw).id), '501173052949129217');

  const parsed = parseLosslessJson(raw);
  assert.equal(unwrapId(parsed.id), '501173052949129217');
  assert.equal(parsed.small, 42);
  assert.equal(parsed.note, 'id=501173052949129217');

  const roundtrip = stringifyLosslessJson(parsed);
  assert.match(roundtrip, /"id":501173052949129217,/);

  const stripped = stripInt64Sentinels(parsed);
  assert.equal(stripped.id, '501173052949129217');
  assert.equal(typeof stripped.id, 'string');
});

test('sanitizeLine: 全面脱敏凭据、Batch SQL 与医疗行级 PII', () => {
  const p1 = sanitizeLine('jdbc:postgresql://host/db?user=a&password=SuperSecret123&ssl=true');
  assert.ok(!p1.includes('SuperSecret123'));

  const p2 = sanitizeLine('DETAIL: Failing row contains (张三, 310101199001011234, 住院号88888, null).');
  assert.ok(!p2.includes('张三') && !p2.includes('310101199001011234'));
  assert.match(p2, /Failing row contains \(\[行级数据已脱敏\]\)/);

  const p3 = sanitizeLine('DETAIL: Key (patient_id, id_card)=(P999, 310101199001011234) already exists.');
  assert.ok(!p3.includes('310101199001011234'));
  assert.match(p3, /DETAIL: Key \(patient_id, id_card\)=\(\[键值已脱敏\]\) already exists/);

  const p4 = sanitizeLine('Error on record +I[张三, 310101199001011234] and GenericRowData(李四, 13800138000)');
  assert.ok(!p4.includes('张三') && !p4.includes('李四') && !p4.includes('13800138000'));

  const p5 = sanitizeLine(
    "Batch entry 0 UPDATE ods_win60.medicine SET name='某药品敏感值' WHERE id=1 was aborted: ERROR: column \"time_stamp\" of relation \"medicine\" does not exist",
  );
  assert.ok(!p5.includes('某药品敏感值'));
  assert.match(p5, /UPDATE ods_win60\.medicine/);
});

test('classifyTaskError & normalizeRootCause: 覆盖 PG / Oracle / MySQL / Flink OOM', () => {
  const oraDdl = classifyTaskError({ rootCause: 'Caused by: java.sql.SQLException: ORA-00904: "TIME_STAMP": invalid identifier' });
  assert.equal(oraDdl.code, 'DDL_SCHEMA_MISMATCH');
  assert.equal(normalizeRootCause('ORA-00904: "TIME_STAMP": invalid identifier').entities.column, 'TIME_STAMP');

  const mysqlDup = classifyTaskError({ rootCause: "Duplicate entry '123' for key 'PRIMARY'" });
  assert.equal(mysqlDup.code, 'DATA_CONSTRAINT_VIOLATION');

  const flinkOom = classifyTaskError({ rootCause: 'Caused by: java.lang.OutOfMemoryError: Java heap space' });
  assert.equal(flinkOom.code, 'FLINK_MEMORY_OR_CHECKPOINT');

  const flinkCkpt = classifyTaskError({ rootCause: 'Checkpoint expired before completing.' });
  assert.equal(flinkCkpt.code, 'FLINK_MEMORY_OR_CHECKPOINT');

  const pgNorm = normalizeRootCause('ERROR: column "time_stamp" of relation "medicine" does not exist');
  assert.equal(pgNorm.template, 'ERROR: column "time_stamp" of relation "<table>" does not exist');
  assert.equal(pgNorm.entities.table, 'medicine');
  assert.equal(pgNorm.entities.column, 'time_stamp');
});

test('extractConfigEvidence: 跳过块注释与行内注释定位异常 SQL 符号行', () => {
  const script = [
    '-- header',
    '/* old sql with || pipe inside block comment',
    '   SELECT a || b FROM t1 */',
    'SELECT /* inline || comment */ col1,',
    "  col2 || '_' || col3 AS key_col -- real pipe here",
    'FROM demo',
  ].join('\n');
  const task = {
    taskParams: JSON.stringify({
      steps: [
        {
          data: {
            type: 'transform',
            steps: [{ data: { type: 'SqlInput', name: '脚本输入', schema: 'WINDBA', script } }],
          },
        },
      ],
    }),
  };
  const ev = extractConfigEvidence(task, 'SQLServerException: “|”附近有语法错误', { syntaxToken: '|' });
  assert.equal(ev.matchedSqlSnippets.length, 1);
  assert.equal(ev.matchedSqlSnippets[0].hits.length, 1);
  assert.equal(ev.matchedSqlSnippets[0].hits[0].hitLine, 5);
});

test('matchesJobNameExact / evaluateJobTrend / computeSchedulerFreshness: 边界修复验证', () => {
  assert.equal(matchesJobNameExact('WiNEX-门诊就诊(卫宁集团)-STREAMING', 'WiNEX-门诊就诊'), true);
  assert.equal(matchesJobNameExact('winex_batch1-BATCH-4-20261221141500123', 'winex_batch1'), true);
  assert.equal(matchesJobNameExact('WiNEX-门诊就诊-测试(卫宁集团)-STREAMING', 'WiNEX-门诊就诊'), false);

  // 最新正在 RUNNING_EXECUTION，上次是 FAILURE -> 绝不误判 RECOVERED_RECENTLY
  assert.equal(
    evaluateJobTrend([{ state: 'RUNNING_EXECUTION' }, { state: 'FAILURE' }, { state: 'SUCCESS' }]),
    'RUNNING_AFTER_FAILURE',
  );
  assert.equal(evaluateJobTrend([{ state: 'SUCCESS' }, { state: 'FAILURE' }]), 'RECOVERED_RECENTLY');

  // 小时级调度（间隔 60m）静默 40m 不误报停摆
  const now = new Date(2026, 11, 21, 15, 0, 0).getTime();
  const hourlyRows = [
    { startTime: '2026-12-21 14:20:00', name: 'h', state: 'SUCCESS' },
    { startTime: '2026-12-21 13:20:00', name: 'h', state: 'SUCCESS' },
    { startTime: '2026-12-21 12:20:00', name: 'h', state: 'SUCCESS' },
    { startTime: '2026-12-21 11:20:00', name: 'h', state: 'SUCCESS' },
    { startTime: '2026-12-21 10:20:00', name: 'h', state: 'SUCCESS' },
  ];
  const hourlyFresh = computeSchedulerFreshness(hourlyRows, now);
  assert.equal(hourlyFresh.possibleSchedulerStall, false);

  // 高频 5 分钟调度静默 25 分钟 -> 触发停摆告警
  const freqRows = [
    { startTime: '2026-12-21 14:35:00', name: 'f', state: 'SUCCESS' },
    { startTime: '2026-12-21 14:30:00', name: 'f', state: 'SUCCESS' },
    { startTime: '2026-12-21 14:25:00', name: 'f', state: 'SUCCESS' },
    { startTime: '2026-12-21 14:20:00', name: 'f', state: 'SUCCESS' },
    { startTime: '2026-12-21 14:15:00', name: 'f', state: 'SUCCESS' },
  ];
  const freqFresh = computeSchedulerFreshness(freqRows, now);
  assert.equal(freqFresh.possibleSchedulerStall, true);
  assert.equal(freqFresh.thresholdMinutes, 15);
});

test('真递归 SUB_PROCESS 展开 + 单任务容错隔离 + 默认省略 failedTaskDetails', () => {
  const mockClient = {
    call(body, cmdArgs) {
      const op = cmdArgs[1];
      if (op === 'get-task-instances') {
        return {
          success: true,
          data: [
            { id: '10', name: 'sub-L1', taskType: 'SUB_PROCESS', state: 'FAILURE', startTime: '2026-12-21 10:00:00', logPath: '/a' },
            { id: '11', name: 'ok-task', taskType: 'DF', state: 'SUCCESS', startTime: '2026-12-21 10:00:00', logPath: '/b' },
          ],
        };
      }
      if (op === 'get-sub-process-task-instances') {
        if (body.id === '10') {
          return {
            success: true,
            data: [{ id: '20', name: 'sub-L2', taskType: 'SUB_PROCESS', state: 'FAILURE', startTime: '2026-12-21 10:00:01', logPath: '/c' }],
          };
        }
        if (body.id === '20') {
          return {
            success: true,
            data: [
              { id: '30', name: 'timeout-leaf', taskType: 'DF', state: 'FAILURE', startTime: '2026-12-21 10:00:02', logPath: '/d', host: '10.0.0.1:6813' },
              { id: '31', name: 'real-leaf', taskType: 'DF', state: 'FAILURE', startTime: '2026-12-21 10:00:02', logPath: '/e', host: '10.0.0.1:6813' },
            ],
          };
        }
      }
      throw new Error(`unexpected op: ${op}`);
    },
    readFullTaskLog(taskId) {
      if (taskId === '30') throw new Error('ETIMEDOUT reading log');
      return {
        text: [
          '-------------------------------------- Exception Start -------------------------------------',
          '<<<<< Error Source: DF-Flink-Cluster >>>>>',
          'Caused by: org.postgresql.util.PSQLException: ERROR: column "x" of relation "t_demo" does not exist',
          '-------------------------------------- Exception End --------------------------------------',
        ].join('\n'),
        returnedNull: false,
        truncated: false,
        tailScanned: false,
        readLines: 4,
      };
    },
  };

  const pi = { id: '501173052949129217', name: 'nested-job', state: 'FAILURE', startTime: '2026-12-21 10:00:00' };
  const collected = collectFailedTasksRecursive(mockClient, pi);
  assert.equal(collected.abnormalTasks.length, 2);
  assert.deepEqual(collected.abnormalTasks[0]._subProcessChain, ['sub-L1', 'sub-L2']);

  const diag = inspectProcessInstance(mockClient, pi, {
    orgId: '1',
    maxTasks: 10,
    maxLogPages: 5,
    contextLines: 20,
    withConfig: false,
    includeTaskDetails: false,
  });
  // 默认不含冗余 failedTaskDetails
  assert.equal('failedTaskDetails' in diag, false);
  // 单任务超时被隔离为 INSPECT_ERROR，不影响另一个叶子任务正常产出 DDL_SCHEMA_MISMATCH
  const codes = diag.errorClusters.map(c => c.classification.code).sort();
  assert.deepEqual(codes, ['DDL_SCHEMA_MISMATCH', 'INSPECT_ERROR']);
});

test('readFullTaskLog: 刚好满页不误标 truncated + 超长日志末尾回捞异常栈', () => {
  const tmp = mkdtempSync(path.join(tmpdir(), 'df-test-cfg-'));
  const cfgFile = path.join(tmp, 'config.json');
  writeFileSync(cfgFile, JSON.stringify({ baseUrl: 'http://127.0.0.1:1', userId: 'u', orgId: '1', password: 'p' }));

  try {
    const client = new DfClient(tmp, cfgFile, { authMod: {}, callMod: {} });
    // 场景 A: 刚好 1000 行读完，再探测 1 行返回 0 -> truncated 必须为 false
    client.call = (_body, cmdArgs) => {
      const skip = Number(cmdArgs[3]);
      if (skip === 0) return { success: true, data: { lineNum: 1000, message: 'info line' } };
      return { success: true, data: { lineNum: 0, message: '' } };
    };
    const resA = client.readFullTaskLog('1', 1);
    assert.equal(resA.truncated, false);
    assert.equal(resA.tailScanned, false);

    // 场景 B: 前 1 页 1000 行全 INFO，后续还有 2000 行，末尾藏着 Exception Start ~ End
    client.call = (_body, cmdArgs) => {
      const skip = Number(cmdArgs[3]);
      const limit = Number(cmdArgs[4]);
      if (skip === 0) return { success: true, data: { lineNum: 1000, message: 'INFO start' } };
      if (skip === 1000 && limit === 1) return { success: true, data: { lineNum: 1, message: 'INFO mid' } };
      if (skip === 1001) {
        return {
          success: true,
          data: {
            lineNum: 50,
            message: [
              '-------------------------------------- Exception Start -------------------------------------',
              'Caused by: java.lang.OutOfMemoryError: Java heap space',
              '-------------------------------------- Exception End --------------------------------------',
            ].join('\n'),
          },
        };
      }
      return { success: true, data: { lineNum: 0, message: '' } };
    };
    const resB = client.readFullTaskLog('2', 1);
    assert.equal(resB.tailScanned, true);
    assert.equal(resB.truncated, false);
    assert.match(resB.text, /OutOfMemoryError/);

    client.closeSyncBestEffort();
  } finally {
    rmSync(tmp, { recursive: true, force: true });
  }
});

test('DfClient.login: 动态切机构时临时 runtime-config.json 登录后立即销毁', async () => {
  const tmp = mkdtempSync(path.join(tmpdir(), 'df-test-login-'));
  const cfgFile = path.join(tmp, 'config.json');
  writeFileSync(cfgFile, JSON.stringify({ baseUrl: 'http://127.0.0.1:1', userId: 'u', orgId: '1', password: 'secret' }));
  let seenTempPath = null;

  try {
    const client = new DfClient(tmp, cfgFile, {
      authMod: {
        async login(effectiveConfig) {
          seenTempPath = effectiveConfig;
          assert.equal(existsSync(effectiveConfig), true);
          return path.join(tmp, 'fake-restish.json');
        },
        async logout() {},
      },
      callMod: {},
    });
    await client.login('999');
    assert.ok(seenTempPath && seenTempPath.endsWith('runtime-config.json'));
    // 登录返回后临时配置文件必须已立即删除
    assert.equal(existsSync(seenTempPath), false);
    await client.close();
  } finally {
    rmSync(tmp, { recursive: true, force: true });
  }
});

test('patrol --mode both & job(STREAMING): summary 完整聚合实时流并生成 actionChecklist，且走原生路由', () => {
  const seenRoutes = [];
  const mockClient = {
    fetchWindowedPages(cmdArgs) {
      seenRoutes.push(cmdArgs);
      if (['batch-job-page', 'page-etl-schedule-job'].includes(cmdArgs[1])) {
        return { totalRecords: 1, pagesFetched: 1, scannedRecords: 1, rows: [], windowTruncated: false };
      }
      return {
        totalRecords: 1,
        pagesFetched: 1,
        scannedRecords: 1,
        rows: [
          {
            id: '9001',
            name: 'outp_reg',
            processInstanceName: 'WiNEX-门诊(卫宁集团)-STREAMING',
            taskExecuteType: 'STREAM',
            state: 'FAILURE',
            submitTime: '2026-12-21 14:00:00',
            startTime: null,
            logPath: null,
          },
        ],
        windowTruncated: false,
      };
    },
    call() {
      return { success: true, data: [] };
    },
  };

  const patrolOut = {
    orgId: '1',
    orgName: '卫宁集团',
    ...runPatrol(mockClient, '1', { mode: 'both', limit: 10, top: 3 }),
  };
  // 验证 streamJobPage 走的是原生 HTTP 路由而非漂移的 stream-job-page-1
  assert.deepEqual(seenRoutes[1], streamJobPageArgs('1'));

  const patrolSummary = buildDiagnosisSummary(patrolOut);
  assert.equal(patrolSummary.rootCauseSummary.length, 1);
  assert.equal(patrolSummary.rootCauseSummary[0].scope, 'STREAM');
  assert.equal(patrolSummary.rootCauseSummary[0].code, 'STREAM_NEVER_STARTED');
  assert.equal(patrolSummary.actionChecklist.length, 1);

  const jobOut = {
    orgId: '1',
    orgName: '卫宁集团',
    ...runJobDiagnosis(mockClient, '1', { name: 'WiNEX-门诊', 'execution-mode': 'STREAMING' }),
  };
  const jobSummary = buildDiagnosisSummary(jobOut);
  assert.equal(jobSummary.actionChecklist.length, 1);
});
