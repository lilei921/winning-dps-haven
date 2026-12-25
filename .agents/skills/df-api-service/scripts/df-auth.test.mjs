import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, mkdir, writeFile, readFile, rm, access } from 'node:fs/promises';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { tmpdir } from 'node:os';
import { createDecipheriv } from 'node:crypto';
import { login, logout, hospitals, encryptPassword, integrationContract } from './df-auth.mjs';
import { nativeCommand, executeCall } from './df-call.mjs';
const OPERATIONS = [['/api/v1/job/pageEtlJob','pageEtlJob'], ['/api/v1/job/getJobDetail','getJobDetail'], ['/api/v1/job/saveJob','saveJob'], ['/framework/service/server/set_available','registerServices']];

async function fixture(t, options = {}) {
  const dir = await mkdtemp(path.join(tmpdir(), 'df-auth-test-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const config = { baseUrl: options.baseUrl ?? 'https://df.example.invalid', userId: 'synthetic',
    orgId: options.orgId ?? '9007199254740993', passwordEnv: 'DF_TEST_PASSWORD',
    integrationSpec: 'integration.json' };
  const integration = { openapi: '3.0.3', info: { title: 'fixture', version: '1' },
    servers: [{ url: options.server ?? '/dataintegration' }], components: { schemas: {} },
    paths: Object.fromEntries(OPERATIONS.map(([route, operationId]) => [route, { post: { operationId, responses: { 200: { description: 'OK' } } } }])) };
  for (const [file, value] of Object.entries({ 'integration.json': integration, 'config.json': config }))
    await writeFile(path.join(dir, file), JSON.stringify(value));
  const calls = [];
  let session;
  const run = (args, opts) => {
    session = opts.cwd;
    calls.push(args);
    assert.equal(opts.env.DF_TEST_PASSWORD, undefined);
    assert.equal(opts.env.RSH_CONFIG, undefined);
    if (args[0] === '--version') return Buffer.from(options.version ?? 'Restish v2.3.0');
    assert.ok(args.includes('--rsh-no-cache'));
    assert.equal(args[args.indexOf('--rsh-retry') + 1], '0');
    const runtime = JSON.parse(readFileSync(args[1], 'utf8'));
    assert.equal(runtime.apis['df-frame'].base_url, config.baseUrl);
    assert.equal(runtime.apis['df-frame'].profiles.task.headers, undefined);
    assert.equal(runtime.apis['df-integration']?.profiles.task.headers, undefined);
    assert.equal(runtime.apis['df-frame'].spec_files[0], path.join(session, 'frame-auth.openapi.json'));
    const operation = args[5];
    if (operation === 'get-hospital-info') {
      assert.deepEqual(JSON.parse(readFileSync(path.join(session, 'hospital.json'))), { userId: 'synthetic' });
      return Buffer.from(JSON.stringify({ success: true, data: options.hospitals ?? [{ dataId: config.orgId }] }));
    }
    assert.equal(operation, 'user-login');
    const body = JSON.parse(readFileSync(path.join(session, 'login.json')));
    assert.equal(body.orgId, config.orgId);
    assert.equal(body.password, encryptPassword('synthetic-password'));
    return Buffer.from(JSON.stringify(options.loginResponse ?? { success: true, data: { portal_accessToken: 'synthetic-token' } }));
  };
  return { file: path.join(dir, 'config.json'), calls, run, session: () => session,
    env: { DF_TEST_PASSWORD: 'synthetic-password', RSH_CONFIG: 'unexpected.json' } };
}

test('AES 密文能按 DF 前端算法解密', () => {
  const decipher = createDecipheriv('aes-256-cbc', Buffer.from('Yv+A7casjhgCl9wzpb9AHzH/N1s7faCb'), Buffer.from('5e8y6w45ju8w9jq8'));
  assert.equal(Buffer.concat([decipher.update(encryptPassword('测试密码'), 'base64'), decipher.final()]).toString(), '测试密码');
});
test('认证成功后只向 Integration 注入 Token；删除临时请求；logout 清理配置', async t => {
  const f = await fixture(t);
  const file = await login(f.file, f);
  t.after(() => rm(path.dirname(file), { recursive: true, force: true }));
  const runtime = JSON.parse(await readFile(file));
  assert.deepEqual(runtime.apis['df-integration'].profiles.task.headers,
    ['Authorization: datafactory@synthetic-token', 'Accept-system-org: 9007199254740993']);
  assert.equal(runtime.apis['df-frame'].profiles.task.headers, undefined);
  const gateway = JSON.parse(await readFile(path.join(path.dirname(file), 'gateway.json')));
  assert.deepEqual(gateway.apis['df-gateway'].profiles.task.headers, runtime.apis['df-integration'].profiles.task.headers);
  const contract = JSON.parse(await readFile(path.join(path.dirname(file), 'integration.openapi.json')));
  assert.equal(contract.paths['/api/v1/job/saveJob'].post.operationId, 'saveJob');
  assert.equal(contract.paths['/framework/service/server/set_available'], undefined);
  for (const name of ['login.json', 'hospital.json']) await assert.rejects(access(path.join(path.dirname(file), name)));
  assert.equal(f.calls.length, 3);
  await mkdir(path.join(path.dirname(file), 'cache/nested'), { recursive: true });
  await writeFile(path.join(path.dirname(file), 'cache/nested/entry.bin'), 'restish-cache');
  await logout(file);
  await assert.rejects(access(file));
  await assert.rejects(access(path.join(path.dirname(file), 'gateway.json')));
  await assert.rejects(access(path.dirname(file)));
});
test('机构不匹配时不登录，清理整个会话', async t => {
  const f = await fixture(t, { hospitals: [{ dataId: 'other' }] });
  await assert.rejects(login(f.file, f), /机构未唯一匹配/);
  assert.equal(f.calls.length, 2);
  await assert.rejects(access(f.session()));
});
test('业务登录失败时不保留密文或配置', async t => {
  const f = await fixture(t, { loginResponse: { success: false, data: { portal_accessToken: 'not-valid' } } });
  await assert.rejects(login(f.file, f), /登录 业务失败/);
  await assert.rejects(access(f.session()));
});
test('不同环境生成独立会话配置', async t => {
  const a = await fixture(t);
  const b = await fixture(t, { baseUrl: 'https://uat.example.invalid', orgId: 'other-org' });
  const x = await login(a.file, a);
  t.after(() => rm(path.dirname(x), { recursive: true, force: true }));
  const y = await login(b.file, b);
  t.after(() => rm(path.dirname(y), { recursive: true, force: true }));
  assert.notEqual(x, y);
  const cfg = JSON.parse(await readFile(y));
  assert.equal(cfg.apis['df-integration'].base_url, 'https://uat.example.invalid');
  assert.equal(cfg.apis['df-integration'].profiles.task.headers[1], 'Accept-system-org: other-org');
});
test('未确认跨域契约、非字符串机构、缺失密码均在执行前阻断', async t => {
  for (const options of [{ server: 'https://other.example.invalid/portalService' }, { orgId: 123 }]) {
    const f = await fixture(t, options);
    await assert.rejects(login(f.file, f));
    assert.equal(f.calls.length, 0);
  }
  const f = await fixture(t);
  await assert.rejects(login(f.file, { ...f, env: {} }), /缺少密码/);
  assert.equal(f.calls.length, 0);
});
test('错误 Restish 版本不发请求', async t => {
  const f = await fixture(t, { version: 'Restish v2.2.0' });
  await assert.rejects(login(f.file, f), /v2.3.0/);
  assert.equal(f.calls.length, 1);
  await assert.rejects(access(f.session()));
});

test('机构查询不要求 orgId 或密码且不保留会话', async t => {
  const f = await fixture(t);
  const config = JSON.parse(await readFile(f.file));
  delete config.orgId; delete config.passwordEnv;
  await writeFile(f.file, JSON.stringify(config));
  const response = await hospitals(f.file, { ...f, env: {} });
  assert.equal(JSON.parse(response).success, true);
  assert.equal(f.calls.length, 2);
  await assert.rejects(access(f.session()));
});
test('原生生成命令支持读写；禁止覆盖 Runtime 与跨域路径', () => {
  const context = { origin: 'https://df.example.invalid', orgId: 'org' };
  const cfg = path.join(tmpdir(), 'restish.json');
  assert.deepEqual(nativeCommand(cfg, context, ['df-integration', 'save-job']).slice(4, 6), ['df-integration', 'save-job']);
  const args = ['df-integration', 'save-job', 'org', '-H', 'Accept: application/json', '-q=orgId=org', '-c', 'json', '-t', '1m', '--rsh-validate'];
  assert.deepEqual(nativeCommand(cfg, context, args).slice(4, 4 + args.length), args);
  assert.equal(nativeCommand(cfg, context, args).includes('--rsh-timeout'), false);
  assert.deepEqual(nativeCommand(cfg, context, ['df-integration', 'save-job', 'constructor']).slice(4, 7), ['df-integration','save-job','constructor']);
  const raw = nativeCommand(cfg, context, ['get', '/portalService/dfDiDatasource/get/123']);
  assert.equal(raw[1], path.join(tmpdir(), 'gateway.json'));
  assert.equal(raw[5], 'https://df.example.invalid/portalService/dfDiDatasource/get/123');
  for (const args of [
    ['df-integration', 'save-job', '--rsh-retry', '3'],
    ['df-integration', 'save-job', '--rsh-server=https://other.invalid'],
    ['df-integration', 'save-job', '-s', 'https://other.invalid'],
    ['df-integration', 'save-job', '--rsh-header', 'Authorization: other'],
    ['df-integration', 'save-job', '--rsh-query', 'orgId=other'],
    ['df-integration', 'save-job', '-q', 'orgId=other'],
    ['df-integration', 'save-job', '-H=Authorization: other'],
    ['df-integration', 'save-job', '-HAuthorization: other'],
    ['df-integration', 'save-job', '-H', 'missing-colon'],
    ['df-integration', 'save-job', '--authorization=other'],
    ['df-integration', 'save-job', '--org-id', 'other'],
    ['df-integration', 'save-job', '-p', 'other'],
    ['df-integration', 'save-job', '--rsh-retry-unsafe'],
    ['df-integration', 'save-job', '--rsh-ignore-status-code'],
    ['df-integration', 'save-job', '-o', 'json'],
    ['df-integration', 'save-job', '--rsh-no-paginate=false'],
    ['df-integration', 'save-job', '--rsh-insecure'],
    ['get', '/dataintegration/api/v1/job/pageEtlJob?ORGID=other'],
    ['get', '//other.invalid/portalService/dfDiDatasource/list'],
    ['get', '/dataintegration/framework/service/server/queryAll'],
    ['get', '/dataintegration/api/v1/job/pageEtlJob?orgId=other'],
  ]) assert.throws(() => nativeCommand(cfg, context, args));
});
test('字节传输入口不解析 DTO，保留失败响应及原生退出码', async t => {
  const f = await fixture(t);
  const cfg = await login(f.file, f);
  t.after(() => rm(path.dirname(cfg), { recursive: true, force: true }));
  const dir = path.dirname(f.file);
  const body = path.join(dir, 'body.json'), out = path.join(dir, 'response.json');
  const raw = Buffer.from('{"id":9223372036854775807,"text":"中文"}');
  await writeFile(body, raw);
  const { writeSync } = await import('node:fs');
  const spawn = (exe, args, options) => {
    assert.equal(exe, 'restish');
    assert.equal(args[5], 'save-job');
    assert.deepEqual(readFileSync(options.stdio[0]), raw);
    assert.equal(options.env.DF_TEST_PASSWORD, undefined);
    assert.equal(options.env.RSH_CONFIG, undefined);
    writeSync(options.stdio[1], raw);
    writeSync(options.stdio[2], 'synthetic error');
    return { status: 1 };
  };
  assert.equal(executeCall(cfg, body, out, ['df-integration', 'save-job'], { spawn, env: f.env }), 1);
  assert.deepEqual(await readFile(out), raw);
  assert.equal((await readFile(out + '.stderr', 'utf8')), 'synthetic error');
  assert.throws(() => executeCall(cfg, body, out, ['df-integration', 'save-job'], { spawn }), /EEXIST/);
});

test('产品契约按原样使用，内置兼容投影不改变 DTO 定义', async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'df-contract-test-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const file = path.join(dir, 'contract.json');
  const spec = { openapi: '3.0.3', info: {title: 'product', version: '1'}, servers: [{url: '/dataintegration'}],
    paths: {'/api/v1/job/saveJob': {post: {operationId:'saveJob', responses: {200: {description: 'OK'}}}}} };
  await writeFile(file, JSON.stringify(spec));
  assert.deepEqual(await integrationContract(file, 'https://df.example.invalid', false), spec);
  const withInternal = {...spec, paths: {...spec.paths, '/framework/manage': {get: {operationId:'manage'}}}};
  await writeFile(file, JSON.stringify(withInternal));
  assert.deepEqual(await integrationContract(file, 'https://df.example.invalid', false), spec);
  spec.paths['/api/v1/job/saveJob'].post.servers = [{url:'https://other.invalid/dataintegration'}];
  await writeFile(file, JSON.stringify(spec));
  await assert.rejects(integrationContract(file, 'https://df.example.invalid', false), /网关路由未确认/);
});
