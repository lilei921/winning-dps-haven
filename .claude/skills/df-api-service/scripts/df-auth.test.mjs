import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, writeFile, readFile, rm, access } from 'node:fs/promises';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { tmpdir } from 'node:os';
import { createDecipheriv } from 'node:crypto';
import { login, logout, encryptPassword } from './df-auth.mjs';

async function fixture(t, options = {}) {
  const dir = await mkdtemp(path.join(tmpdir(), 'df-auth-test-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const frame = { openapi: '3.0.3', servers: [{ url: options.server ?? '/portalService' }], paths: {
    '/portal/login/getHospitalInfo': { post: { operationId: 'getHospitalInfo' } },
    '/portal/login/userLogin': { post: { operationId: 'userLogin' } },
  } };
  const config = { baseUrl: options.baseUrl ?? 'https://df.example.invalid', userId: 'synthetic',
    orgId: options.orgId ?? '9007199254740993', passwordEnv: 'DF_TEST_PASSWORD',
    frameSpec: 'frame.json', integrationSpec: 'integration.json' };
  for (const [file, value] of Object.entries({ 'frame.json': frame,
    'integration.json': { openapi: '3.0.3', paths: {} }, 'config.json': config }))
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
    assert.equal(runtime.apis['df-integration'].profiles.task.headers, undefined);
    assert.equal(runtime.apis['df-frame'].spec_files[0], path.join(dir, 'frame.json'));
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
  for (const name of ['login.json', 'hospital.json']) await assert.rejects(access(path.join(path.dirname(file), name)));
  assert.equal(f.calls.length, 3);
  await logout(file);
  await assert.rejects(access(file));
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
