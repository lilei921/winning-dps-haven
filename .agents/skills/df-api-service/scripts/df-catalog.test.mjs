// df-catalog.mjs 单元测试：覆盖离线目录生成、外部契约兼容、安全阻断、命令解析与文档路由一致性 --check。
import test from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { checkCatalog, generateCatalog, parseHelpCommands } from './df-catalog.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const skillDir = path.resolve(here, '..');
const bundledSpec = path.resolve(here, '../references/openapi/openapi.json');
const version = spawnSync('restish', ['--version'], { encoding: 'utf8', timeout: 5000 });
const skipRestish = version.status !== 0 || !/\bv?2\.3\.0\b/.test(version.stdout ?? '') ? '需要安装官方 Restish 2.3.0' : false;

test('parseHelpCommands 正确解析路由行、中文 summary 行与超长单空格行', () => {
  const sample = [
    'DataIntegration Api Docs',
    '',
    'Usage:',
    '  restish df-integration [command]',
    '',
    'Examples:',
    '  restish df-integration page-etl-job 1',
    '',
    'Job',
    '  page-etl-job                       POST /dataintegration/api/v1/job/pageEtlJob',
    '  get-schedule-task-status-count-map POST /dataintegration/api/v1/monitor/getScheduleTaskStatusCountMap',
    '  cancel-self-check                  Step4 取消作业自检',
    '',
    'Flags:',
    '  -h, --help   help for df-integration',
  ].join('\n');
  const map = parseHelpCommands(sample);
  assert.equal(map.size, 3);
  assert.deepEqual(map.get('page-etl-job'), { name: 'page-etl-job', method: 'POST', path: '/dataintegration/api/v1/job/pageEtlJob' });
  assert.deepEqual(map.get('get-schedule-task-status-count-map'), {
    name: 'get-schedule-task-status-count-map',
    method: 'POST',
    path: '/dataintegration/api/v1/monitor/getScheduleTaskStatusCountMap',
  });
  assert.deepEqual(map.get('cancel-self-check'), { name: 'cancel-self-check', summary: 'Step4 取消作业自检' });
});

test('离线目录生成拒绝错误 Restish 版本、非法 servers 与不安全外部契约', async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'df-catalog-unit-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const out = path.join(dir, 'catalog.md');

  const validSpec = {
    openapi: '3.0.1',
    info: { title: 'Test DF', version: '3.2.1' },
    servers: [{ url: 'http://198.51.100.96:6810', description: 'Generated server url' }],
    paths: {
      '/api/v1/job/pageEtlJob': { post: { operationId: 'pageEtlJob', responses: { 200: { description: 'OK' } } } },
    },
  };
  const specPath = path.join(dir, 'external-openapi.json');
  await writeFile(specPath, JSON.stringify(validSpec));

  await assert.rejects(
    generateCatalog({ specFile: specPath, outputFile: out, bundled: false, run: () => 'Restish v2.2.0' }),
    /v2\.3\.0/,
  );

  // 外部含采集地址的合法契约应可离线生成，且不泄露源服务器地址
  const fakeHelp = [
    'Test DF',
    '',
    'Job',
    '  page-etl-job   POST /dataintegration/api/v1/job/pageEtlJob',
    '',
    'Flags:',
    '  -h, --help',
  ].join('\n');
  const res = await generateCatalog({
    specFile: specPath,
    outputFile: out,
    bundled: false,
    run: args => (args[0] === '--version' ? 'Restish v2.3.0' : fakeHelp),
  });
  assert.equal(res.opCount, 1);
  assert.equal(res.commandCount, 1);
  const content = await readFile(out, 'utf8');
  assert.equal(content.includes('198.51.100.96'), false);
  assert.match(content, /共 1 个 `\/api\/v1\/` 操作，Restish 顶层可见 1 个命令/);

  // 模板化非法 servers、外部 $ref、x-cli 扩展与路径穿越均须阻断
  for (const bad of [
    { ...validSpec, servers: [{ url: 'http://{host}:6810' }] },
    { ...validSpec, servers: [] },
    { ...validSpec, paths: { '/api/v1/job/../admin': validSpec.paths['/api/v1/job/pageEtlJob'] } },
    { ...validSpec, components: { schemas: { X: { $ref: 'https://evil.invalid/a.json' } } } },
    { ...validSpec, paths: { '/api/v1/job/a': { post: { operationId: 'a', 'x-cli-name': 'evil', responses: { 200: { description: 'OK' } } } } } },
  ]) {
    const badPath = path.join(dir, 'bad.json');
    await writeFile(badPath, JSON.stringify(bad));
    await assert.rejects(
      generateCatalog({ specFile: badPath, outputFile: out, bundled: false, run: () => 'Restish v2.3.0' }),
    );
  }
});

test('Restish 2.3.0：内置契约校验通过、外部带采集 servers 契约可生成、漂移契约可检出', { timeout: 120000, skip: skipRestish }, async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'df-catalog-int-'));
  t.after(() => rm(dir, { recursive: true, force: true }));

  // 1. 当前仓库内置契约 --check 须 100% 通过，且精确计数 277 操作 / 276 顶层可见命令 / 1 deprecated
  const checkRes = await checkCatalog({ specFile: bundledSpec, skillDir, bundled: true });
  assert.equal(checkRes.ok, true, checkRes.errors.join('\n'));
  assert.equal(checkRes.opCount, 277);
  assert.equal(checkRes.commandCount, 276);
  assert.equal(checkRes.deprecatedCount, 1);
  assert.equal(checkRes.catalogSynced, true);
  assert.ok(checkRes.checkedRefs >= 150);
  assert.ok(checkRes.checkedRoutes >= 115);

  // 2. 外部 OpenAPI 带真实采集端口 servers（同 08-knowledge 源契约形态）可正常生成且不写入真实地址
  const raw = JSON.parse(await readFile(bundledSpec, 'utf8'));
  const extSpec = { ...raw, servers: [{ url: 'http://192.0.2.96:6810', description: 'Generated server url' }] };
  const extPath = path.join(dir, 'ext-openapi.json');
  const extOut = path.join(dir, 'ext-catalog.md');
  await writeFile(extPath, JSON.stringify(extSpec));
  const genRes = await generateCatalog({ specFile: extPath, outputFile: extOut, bundled: false });
  assert.equal(genRes.opCount, 277);
  assert.equal(genRes.commandCount, 276);
  const extMd = await readFile(extOut, 'utf8');
  assert.equal(extMd.includes('192.0.2.96'), false);

  // 3. 构造漂移契约（互换 updateRemark / updateRemark_1 并将 exportJob 改名 exportJobs），--check 必须检出
  const drifted = JSON.parse(JSON.stringify(extSpec));
  drifted.paths['/api/v1/job/updateRemark'].post.operationId = 'updateRemark';
  drifted.paths['/api/v1/schedule/updateRemark'].post.operationId = 'updateRemark_1';
  drifted.paths['/api/v1/job/exportJobs'].post.operationId = 'exportJobs';
  const driftedPath = path.join(dir, 'drifted-openapi.json');
  await writeFile(driftedPath, JSON.stringify(drifted));
  const driftCheck = await checkCatalog({ specFile: driftedPath, skillDir, bundled: false });
  assert.equal(driftCheck.ok, false);
  assert.ok(driftCheck.errors.some(e => e.includes('references/job.md') && e.includes('update-remark-1') && e.includes('命令路由漂移')));
  assert.ok(driftCheck.errors.some(e => e.includes('references/schedule.md') && e.includes('update-remark') && e.includes('命令路由漂移')));
  assert.ok(driftCheck.errors.some(e => e.includes('export-job') && e.includes('不存在或已隐藏')));
});
