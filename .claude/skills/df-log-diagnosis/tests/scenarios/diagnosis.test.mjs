import assert from 'node:assert/strict';
import test from 'node:test';
import { parseArgs } from '../../scripts/lib/args.mjs';
import { DfClient, matchTargetOrg } from '../../scripts/lib/df-client.mjs';
import { runCommand } from '../../scripts/df-log-inspect.mjs';

const org = { orgId: '8', orgName: '样例机构' };
const process = { orgId: '8', id: '999999999999999919', etlJobId: '919191919191919191',
  name: '示例-BATCH-20260101093000', startTime: '2026-01-01 09:30:00', state: 'FAILURE' };
const task = { id: '56789', name: '解析', taskType: 'SQL', startTime: process.startTime,
  state: 'FAILURE', logPath: 'local', retryTimes: 2 };
const unknown = '--- Exception Start ---\nCaused by: CodecException: unsupported frame version token=private123\n--- Exception End ---';
const rowset = data => ({ count: data.length, data });

// 从 CLI 参数到最终报告，仅替换网络边界，遇到未声明的路由立即失败。
function execute(argv, overrides = {}) {
  const { command, opts } = parseArgs([...argv, '--org', '8']);
  const routes = {
    'batch-job-page': () => rowset([process]),
    'get-task-instances': () => rowset([task]),
    'read-log': () => ({ data: { lineNum: 3, message: unknown } }),
    ...overrides,
  };
  const calls = [];
  const client = Object.create(DfClient.prototype);
  client.call = (body, route) => {
    calls.push(route[1]);
    return routes[route[1]](body, route);
  };
  const result = runCommand(command, client, org, opts);
  for (const name of calls) assert.ok(Object.hasOwn(routes, name), name);
  assert.doesNotMatch(JSON.stringify(result), /private123/);
  return result;
}

test('机构消歧和互斥参数在查询前生效', () => {
  assert.equal(matchTargetOrg([org, { orgName: '样例二', orgId: '9' }], '样例').status, 'AMBIGUOUS');
  for (const cmd of ['schedule', 'tasks', 'log', 'runs']) {
    assert.throws(() => parseArgs([cmd, '--help']), /未知子命令/);
  }
  for (const cmd of ['job', 'instance', 'patrol']) {
    assert.throws(() => parseArgs([cmd, '--org', '8', '--use-default-org']), /机构参数冲突/);
  }
});

test('作业查询串联调度、运行记录、流程和脱敏日志', () => {
  const job = execute(['job', '--name', '示例'], {
    'page-etl-schedule-job': () => rowset([
      { id: '5', jobId: process.etlJobId, name: '示例', releaseState: 'ONLINE', password: 'private123' },
    ]),
    'get-job-logs': () => rowset([process]),
  });
  assert.equal(job.scheduleJob.releaseState, 'ONLINE');
  const [run] = job.historySummary.recentRuns;
  assert.equal(run.etlJobId, job.scheduleJob.etlJobId);
  const [child] = execute(['instance', '--process-id', run.id]).diagnosis.childTasks;
  assert.equal(child.retryTimes, 2);
  const detail = execute(['instance', '--task-id', child.taskInstanceId], {
    'read-log': (_, route) => {
      assert.equal(route[2], '56789');
      return { data: { lineNum: 3, message: 'ERROR Authorization: Bearer private123\nERROR patient_name=private123\nERROR INSERT INTO t VALUES (private123)' } };
    },
  }).detail;
  assert.deepEqual(detail.diagnosticLines.map(x => x.line), [1]);
});

test('巡检未知异常保留可核对的证据，不生成修复指令', () => {
  const output = execute(['patrol', '--mode', 'batch', '--verbose']);
  assert.equal(output.summary.scope, 'OBSERVATIONS_ONLY');
  assert.ok(output.summary.evidenceGaps.includes('UNKNOWN_TASK_ERROR'));
  assert.equal(output.summary.rootCauseSummary[0].evidenceType, 'ERROR_PATTERN');
  assert.equal(output.summary.actionChecklist[0].purpose, 'VERIFY');
  assert.match(JSON.stringify(output.batch), /unsupported frame version/);
});

test('日志读取失败和没有匹配诊断行是两个结果', () => {
  for (const [message, expected] of [['view task instance log error: null', 'LOG_SERVICE_UNAVAILABLE'],
    ['startup completed', 'NO_EXCEPTION_MARKER'], ['', 'LOG_NOT_READY']]) {
    const output = execute(['instance', '--task-id', '123'], { 'read-log': () => ({ data: { message, lineNum: 0 } }) });
    assert.deepEqual(output.summary.evidenceGaps, [expected]);
    assert.equal(output.detail.classification.code, expected);
  }
});

test('覆盖边界区分有序跨界、窗口不足和乱序，保留分页上限', () => {
  const earlier = { ...process, id: '1', startTime: '2025-12-31 09:30:00' };
  for (const [data, expected] of [[[process, earlier], 'OBSERVED_BOUNDARY'], [[process], 'PARTIAL'],
    [[earlier, process], 'PARTIAL'], [[process, { id: '2', startTime: 'invalid' }], 'DATA_GAPS']]) {
    const output = execute(['patrol', '--since', '2026-01-01', '--max-pages', '1'], {
      'batch-job-page': () => ({ count: 100, data }),
    });
    assert.equal(output.coverage[0].windowEvidence, expected);
    assert.equal(output.coverage[0].stopReason, 'PAGE_LIMIT');
    assert.equal(output.batch.matchedInWindow, 1);
  }
});

test('回放窗口以指定终点回推，运行中没有直属任务不等同于拦截', () => {
  const runs = execute(['patrol', '--until', '2026-01-01 10:00:00', '--hours', '1']);
  assert.equal(runs.timeWindow.since, '2026-01-01 09:00:00');
  const result = execute(['instance', '--process-id', process.id], {
    'batch-job-page': () => rowset([{ ...process, state: 'RUNNING_EXECUTION' }]),
    'get-task-instances': () => rowset([]),
  });
  assert.equal(result.diagnosis.state, 'RUNNING_EXECUTION');
  assert.deepEqual(result.summary.evidenceGaps, ['NO_CHILD_TASKS']);
  assert.deepEqual(result.summary.rootCauseSummary, []);
});

test('同窗两种失败保留各自的证据类型与查询边界', () => {
  const other = { ...process, id: '2', name: 'B', etlJobId: '222' };
  const output = execute(['patrol', '--since', '2026-01-01', '--max-pages', '1'], {
    'batch-job-page': () => ({ count: 100, data: [process, other] }),
    'get-task-instances': row => rowset([{ ...task, id: row.id }]),
    'read-log': (_, route) => ({ data: { message: route[2] === '2' ? unknown : 'view task instance log error: null', lineNum: 3 } }),
  });
  assert.equal(output.coverage[0].windowEvidence, 'PARTIAL');
  const groups = output.summary.rootCauseSummary;
  assert.equal(groups.length, 2);
  assert.deepEqual(groups.find(x => x.evidenceType === 'LOG_ACCESS').affectedJobs, ['示例-BATCH']);
  assert.deepEqual(groups.find(x => x.evidenceType === 'ERROR_PATTERN').affectedJobs, ['B']);
});
