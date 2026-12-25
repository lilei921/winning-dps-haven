import test from 'node:test';
import assert from 'node:assert/strict';
import { DfClient, findBlockingRunningInstances } from './lib/df-client.mjs';
import { mkdtempSync, readFileSync, rmSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { collectEvidenceGaps, writeAndEmit, runInstanceDiagnosis, runJobDiagnosis, runPatrol } from './df-log-inspect.mjs';

const clientFor = call => Object.assign(Object.create(DfClient.prototype), { call });
const instance = { id: '900719925474099311', name: 'sample-20251222101010', etlJobId: '7',
  orgId: '2', processDefinitionCode: '123_2', startTime: '2025-12-22 10:10:10', state: 'STOP' };

test('跨短页扫描，实际扫描上限精确到行，命中即止', () => {
  const client = clientFor(({ index }, route) => route[1] === 'batch-job-page'
    ? { count: 100, data: [{ ...instance, id: String(index * 2 - 1) }, { ...instance, id: String(index * 2) }] }
    : { data: [] });
  const query = id => runInstanceDiagnosis(client, '2', { 'process-id': id, 'scan-limit': 5 });
  assert.equal(query('5').pagesFetched, 3);
  assert.throws(() => query('6'), /5 条.*ROW_LIMIT/);
});

test('跨页乱序、缺时间、重复行与重复页分别记录', () => {
  const client = clientFor(({ index }) => ({ data: index === 1
    ? [{ id: '1', startTime: '2020-01-01 00:00:00' }, { id: '2' }] : [instance] }));
  const page = client.fetchWindowedPages(['df-integration', 'test'], {
    timeWindow: { active: true, sinceMs: Date.parse('2024-01-01') },
  });
  assert.deepEqual(page.rows, [instance]);
  assert.equal(page.missingTime, 1);
  assert.equal(page.stopReason, 'REPEATED_PAGE');
  assert.equal(page.windowTruncated, true);
});

test('关联候选排除其他机构、其他定义、自己、排队态和晚启动记录', () => {
  const running = { ...instance, id: '4', state: 'RUNNING_EXECUTION', startTime: '2025-12-22 09:00:00' };
  const data = [...[{ orgId: '3' }, { etlJobId: '8' }, { processDefinitionCode: '99' },
    { state: 'SERIAL_WAIT' }, { startTime: '2025-12-23 10:00:00' }, { id: instance.id }]
    .map((patch, i) => ({ ...running, id: String(i + 10), ...patch })), running];
  for (const mode of ['empty', 'error']) {
    const client = clientFor((_, route) => {
      if (route[1] === 'get-job-logs') {
        if (mode === 'error') throw Error('test');
        return { count: 0, data: [] };
      }
      return { count: data.length, data };
    });
    const lookup = findBlockingRunningInstances(client, instance, '2');
    assert.equal(lookup.status, 'CANDIDATE');
    assert.deepEqual(lookup.blockingInstances.map(x => x.processInstanceId), ['4']);
    assert.equal(lookup.attempts[0].stopReason, mode === 'error' ? 'QUERY_ERROR' : 'END');
  }
});

test('无结果保留未决状态，避免将空历史解释成成功或无阻塞', () => {
  const client = clientFor(() => ({ count: 0, data: [] }));
  assert.equal(findBlockingRunningInstances(client, instance, '2').status, 'UNRESOLVED');
  assert.equal(runJobDiagnosis(client, '2', { 'schedule-id': '1' }).status, 'NO_MATCHING_RECORDS');
});

test('运行历史同名异 ID 时禁止合并', () => {
  const client = clientFor((_, route) => route[1] === 'page-etl-schedule-job' ? { count: 0, data: [] }
    : { count: 2, data: [instance, { ...instance, id: '2', etlJobId: '8' }] });
  assert.equal(runJobDiagnosis(client, '2', { name: 'sample' }).status, 'AMBIGUOUS_JOB_NAME');
});

test('同名作业的成功不能覆盖另一 ID 的失败，按事件时间判断恢复', () => {
  const data = [instance, { ...instance, id: '5', etlJobId: '8', state: 'SUCCESS', startTime: '2025-12-22 11:55:00' }];
  const client = clientFor((_, route) => route[1] === 'batch-job-page' ? { count: data.length, data } : { data: [] });
  const run = () => runPatrol(client, '2', {}).batch.abnormalJobList[0].currentlyRecovered;
  assert.equal(run(), false);
  data.push({ ...data[1], id: '7', etlJobId: '7' });
  assert.equal(run(), true);
});

test('摘要保留采样、日志和失败的证据缺口', () => {
  const gaps = collectEvidenceGaps({
    coverage: [{ source: 'history', stopReason: 'QUERY_ERROR' }],
    diagnosis: { truncatedLogs: 1, taskSummary: { omittedAbnormalTasks: 3 },
      blockingInstanceLookup: { status: 'UNRESOLVED' } },
  });
  assert.deepEqual(gaps, ['history: QUERY_ERROR', 'BLOCKING_UNRESOLVED', 'TASK_SAMPLE', 'LOG_TRUNCATED']);
});

test('私有输出文件权限为 0600，拒绝覆盖已有证据', t => {
  const dir = mkdtempSync(path.join(tmpdir(), 'df-test-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const file = path.join(dir, 'result.json');
  t.mock.method(process.stdout, 'write', () => true);
  writeAndEmit({ command: 'first' }, file);
  assert.equal(statSync(file).mode & 0o777, 0o600);
  assert.throws(() => writeAndEmit({ command: 'second' }, file), { code: 'EEXIST' });
  assert.equal(JSON.parse(readFileSync(file)).command, 'first');
});
