import test from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { inspectOperation, lookupOperations, parseHelpCommands, verifyDiscovery } from './bi-catalog.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const skillDir = path.resolve(here, '..');
const version = spawnSync('restish', ['--version'], { encoding: 'utf8', timeout: 5000 });
const skipRestish = version.status !== 0 || !/\bv?2\.3\.0\b/.test(version.stdout ?? '') ? '需要安装官方 Restish 2.3.0' : false;

test('parseHelpCommands 正确解析 Restish 输出中的英文与中文命令名', () => {
  const sample = [
    'Api文档',
    '',
    'Usage:',
    '  restish bi-server [command]',
    '',
    '智能分析',
    '  智能分析                                智能分析:趋势分析',
    '  智能分析-1                              智能分析:波士顿矩阵分析',
    '登录授权',
    '  login-rsa-using-post                    loginRsa',
    '',
    'Flags:',
    '  -h, --help   help for bi-server',
  ].join('\n');
  const map = parseHelpCommands(sample);
  assert.equal(map.size, 3);
  assert.equal(map.get('login-rsa-using-post'), 'loginRsa');
  assert.equal(map.get('智能分析-1'), '智能分析:波士顿矩阵分析');
});

test('lookupOperations 可按路径与关键字离线检索 Metric 与 Server 接口', async () => {
  const metricRes = await lookupOperations('queryIndicatorDetailByBusinessCode', { skillDir, service: 'metric' });
  assert.equal(metricRes.total, 1);
  assert.equal(metricRes.items[0].method, 'GET');
  assert.equal(metricRes.items[0].gatewayPath, '/prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode');

  const serverRes = await lookupOperations('/auth/loginRsa', { skillDir, service: 'server' });
  assert.equal(serverRes.total, 1);
  assert.equal(serverRes.items[0].method, 'POST');
  assert.equal(serverRes.items[0].gatewayPath, '/prod-api/auth/loginRsa');
});

test('inspectOperation 可离线透视单接口参数与请求体 Schema（支持 /prod-api/ 与 /api/v1/ 路径）', async () => {
  const info = await inspectOperation('metric', 'post', '/prod-api/appIndicator/v2/saveIndicatorInfo', { skillDir });
  assert.equal(info.swaggerPath, '/api/v1/appIndicator/v2/saveIndicatorInfo');
  assert.equal(info.requestBody[0].schema.schema, 'IndicatorInfoNewReq');
  assert.ok(info.requestBody[0].schema.fields.some(f => f.name === 'detailList'));

  const trial = await inspectOperation('metric', 'post', '/api/v1/appIndicator/v3/deliverGuide/trial-runs', { skillDir });
  assert.equal(trial.requestBody[0].schema.schema, 'TrialRunReq');
  assert.deepEqual(trial.requestBody[0].schema.required.sort(), ['periodFrom', 'periodTo', 'reportId', 'sysCode']);
});

test('Restish 2.3.0：内置 Metric 与 Server 契约离线发现及全域文档声明校验全部通过', { timeout: 120000, skip: skipRestish }, async () => {
  const res = await verifyDiscovery({ skillDir });
  assert.equal(res.ok, true, res.errors.join('\n'));
  assert.equal(res.stats.metric.opCount, 1229);
  assert.equal(res.stats.metric.schemaCount, 447);
  assert.ok(res.stats.metric.commandCount > 1000);
  assert.equal(res.stats.server.opCount, 607);
  assert.equal(res.stats.server.schemaCount, 223);
  assert.ok(res.stats.server.commandCount > 500);
  assert.ok(res.checkedRoutes >= 100);
  assert.ok(res.checkedCommands >= 2);
});
