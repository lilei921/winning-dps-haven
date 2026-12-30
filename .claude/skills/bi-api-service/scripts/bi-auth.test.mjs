import test from 'node:test';
import assert from 'node:assert/strict';
import { generateKeyPairSync, privateDecrypt, constants } from 'node:crypto';
import { access, mkdir, mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { readFileSync, writeSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import {
  cleanEnv,
  encryptLoginPassword,
  login,
  logout,
  normalizeAccessToken,
  orgs,
  sessionFromToken,
  validateContract,
} from './bi-auth.mjs';
import { executeCall, nativeCommand } from './bi-call.mjs';

test('RSA-OAEP-SHA256 加密结果可按服务端私钥正确解密', () => {
  const { publicKey, privateKey } = generateKeyPairSync('rsa', {
    modulusLength: 2048,
    publicKeyEncoding: { type: 'spki', format: 'der' },
    privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
  });
  const base64Spki = publicKey.toString('base64');
  const encrypted = encryptLoginPassword('测试密码@2026!', base64Spki);
  const decrypted = privateDecrypt(
    { key: privateKey, padding: constants.RSA_PKCS1_OAEP_PADDING, oaepHash: 'sha256' },
    Buffer.from(encrypted, 'base64'),
  ).toString('utf8');
  assert.equal(decrypted, '测试密码@2026!');
});

test('cleanEnv 过滤敏感令牌、密码与所有 RSH_* 环境变量', () => {
  const cleaned = cleanEnv(
    { PATH: '/usr/bin', BI_ACCESS_TOKEN: 'secret', BI_PASSWORD: 'pw', RSH_CONFIG: '/tmp/a', RSH_TOKEN: 'x' },
    ['BI_ACCESS_TOKEN', 'BI_PASSWORD'],
  );
  assert.deepEqual(cleaned, { PATH: '/usr/bin' });
});

test('orgs 公开查询不留存会话目录且校验机构数组结构', async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'bi-orgs-test-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const cfg = path.join(dir, 'config.json');
  await writeFile(cfg, JSON.stringify({ baseUrl: 'https://bi.example.invalid', username: 'tester' }));

  const calls = [];
  let sessionDir;
  const run = (args, opts) => {
    sessionDir = opts.cwd;
    calls.push(args);
    if (args[0] === '--version') return Buffer.from('restish version 2.3.0');
    assert.equal(args[4], 'get');
    assert.equal(args[5], 'https://bi.example.invalid/prod-api/auth/getUserOrgList?userName=tester');
    return Buffer.from(JSON.stringify({ success: true, data: [{ orgid: '0000001', orgName: 'BI研发部' }] }));
  };

  const out = await orgs(cfg, { run, env: { RSH_CONFIG: 'bad' } });
  assert.equal(JSON.parse(out.toString('utf8')).data[0].orgid, '0000001');
  assert.equal(calls.length, 2);
  await assert.rejects(access(sessionDir));
});

test('sessionFromToken 建立隔离会话（支持 Bearer 前缀剥离与 plat-token）且 logout 安全清理', async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'bi-sess-test-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const cfg = path.join(dir, 'config.json');
  await writeFile(cfg, JSON.stringify({
    baseUrl: 'https://bi.example.invalid',
    gatewayPrefix: '/prod-api',
    orgId: '0000001',
    tokenEnv: 'BI_TEST_TOKEN',
    platTokenEnv: 'BI_TEST_PLAT',
  }));

  const run = args => {
    if (args[0] === '--version') return Buffer.from('restish version 2.3.0');
    throw Error('unexpected call: ' + args.join(' '));
  };

  await assert.rejects(sessionFromToken(cfg, { run, env: {} }), /缺少令牌环境变量/);

  const sessionCfg = await sessionFromToken(cfg, {
    run,
    env: { BI_TEST_TOKEN: 'Bearer synthetic-jwt', BI_TEST_PLAT: 'synthetic-plat', RSH_CONFIG: 'ignored' },
  });
  t.after(() => rm(path.dirname(sessionCfg), { recursive: true, force: true }));

  const gateway = JSON.parse(await readFile(path.join(path.dirname(sessionCfg), 'gateway.json'), 'utf8'));
  assert.deepEqual(gateway.apis['bi-gateway'].profiles.task.headers, [
    'Authorization: Bearer synthetic-jwt',
    'X-LOCALE: zh_CN',
    'plat-token: synthetic-plat',
  ]);
  await mkdir(path.join(path.dirname(sessionCfg), 'cache/sub'), { recursive: true });
  await logout(sessionCfg);
  await assert.rejects(access(sessionCfg));
  await assert.rejects(access(path.dirname(sessionCfg)));
});

test('login 按前端流程执行 getUserOrgList → password-key → RSA-OAEP-SHA256 loginRsa 并支持远端 logout', async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'bi-login-test-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const { publicKey, privateKey } = generateKeyPairSync('rsa', {
    modulusLength: 2048,
    publicKeyEncoding: { type: 'spki', format: 'der' },
    privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
  });
  const cfg = path.join(dir, 'config.json');
  await writeFile(cfg, JSON.stringify({
    baseUrl: 'https://bi.example.invalid',
    username: 'tester',
    orgId: '0000001',
    passwordEnv: 'BI_TEST_PW',
  }));

  const steps = [];
  const run = (args, opts) => {
    assert.equal(opts.env.BI_TEST_PW, undefined);
    assert.equal(opts.env.RSH_CONFIG, undefined);
    if (args[0] === '--version') return Buffer.from('restish version 2.3.0');
    const url = args[5];
    steps.push(url);
    if (url.includes('/auth/getUserOrgList')) {
      return Buffer.from(JSON.stringify({
        success: true,
        data: [{ orgid: '0000001', orgName: 'BI研发部', isManagementAuthority: '0' }],
      }));
    }
    if (url.includes('/auth/password-key')) {
      return Buffer.from(JSON.stringify({
        success: true,
        data: { keyId: 'key-1', publicKey: publicKey.toString('base64') },
      }));
    }
    if (url.includes('/auth/loginRsa')) {
      const body = JSON.parse(opts.input.toString('utf8'));
      assert.equal(body.username, 'tester');
      assert.equal(body.keyId, 'key-1');
      assert.equal(body.orgId, '0000001');
      assert.equal(body.isManagerOrgFlag, 0);
      assert.equal(body.code, '1234');
      assert.equal(body.uuid, 'u-1');
      const plain = privateDecrypt(
        { key: privateKey, padding: constants.RSA_PKCS1_OAEP_PADDING, oaepHash: 'sha256' },
        Buffer.from(body.password, 'base64'),
      ).toString('utf8');
      assert.equal(plain, 'secret-pass');
      return Buffer.from(JSON.stringify({
        success: true,
        data: { access_token: 'tok-abc', plat_token: 'plat-xyz' },
      }));
    }
    if (url.includes('/auth/logout')) {
      return Buffer.from(JSON.stringify({ success: true, data: null }));
    }
    throw Error('unexpected url: ' + url);
  };

  const sessionCfg = await login(cfg, {
    run,
    env: { BI_TEST_PW: 'secret-pass', RSH_CONFIG: 'bad' },
    captchaCode: '1234',
    captchaUuid: 'u-1',
  });
  t.after(() => rm(path.dirname(sessionCfg), { recursive: true, force: true }));
  assert.equal(steps.length, 3);
  await logout(sessionCfg, { remote: true, run, env: { BI_TEST_PW: 'secret-pass' } });
  assert.equal(steps.length, 4);
  assert.ok(steps[3].endsWith('/prod-api/auth/logout'));
  await assert.rejects(access(path.dirname(sessionCfg)));
});

test('bi-call nativeCommand 校验网关范围、服务注册与受保护 Header 拦截', () => {
  const cfg = path.join(tmpdir(), 'restish.json');
  const ctx = {
    origin: 'https://bi.example.invalid',
    gatewayPrefix: '/prod-api',
    registeredServices: [],
  };

  const okGw = nativeCommand(cfg, ctx, ['post', '/prod-api/appIndicator/v2/queryIndicatorList', '-c', 'application/json']);
  assert.equal(okGw[1], path.join(tmpdir(), 'gateway.json'));
  assert.equal(okGw[5], 'https://bi.example.invalid/prod-api/appIndicator/v2/queryIndicatorList');
  assert.ok(okGw.includes('--rsh-no-cache'));
  assert.ok(okGw.includes('--rsh-no-paginate'));

  // 未注册直连服务时拒绝 bi-metric
  assert.throws(() => nativeCommand(cfg, ctx, ['bi-metric', 'query-indicator-list-using-post']), /未注册该服务/);

  // 注册直连服务后放行
  const ctxWithSvc = { ...ctx, registeredServices: ['bi-metric'] };
  assert.equal(nativeCommand(cfg, ctxWithSvc, ['bi-metric', 'query-indicator-list-using-post'])[5], 'query-indicator-list-using-post');

  // 非法网关路径与受保护 Header 全部拦截
  for (const bad of [
    ['get', '/api/v1/auth/getUserByToken'],
    ['get', '//evil.invalid/prod-api/auth/getUserByToken'],
    ['get', '/prod-api/../admin'],
    ['get', '/prod-api/%2e%2e/admin'],
    ['post', '/prod-api/appIndicator/v2/queryIndicatorList', '-H', 'Authorization: Bearer hack'],
    ['post', '/prod-api/appIndicator/v2/queryIndicatorList', '--rsh-header', 'plat-token: hack'],
    ['post', '/prod-api/appIndicator/v2/queryIndicatorList', '--rsh-retry', '2'],
    ['post', '/prod-api/appIndicator/v2/queryIndicatorList', '-o', 'json'],
  ]) {
    assert.throws(() => nativeCommand(cfg, ctx, bad));
  }
});

test('executeCall 字节级透传大整数 DTO 且拒绝覆盖既有输出文件', async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'bi-call-test-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const cfg = path.join(dir, 'config.json');
  await writeFile(cfg, JSON.stringify({ baseUrl: 'https://bi.example.invalid', tokenEnv: 'BI_T' }));
  const sessionCfg = await sessionFromToken(cfg, {
    run: () => Buffer.from('restish version 2.3.0'),
    env: { BI_T: 'tok-123' },
  });
  t.after(() => rm(path.dirname(sessionCfg), { recursive: true, force: true }));

  const body = path.join(dir, 'req.json');
  const out = path.join(dir, 'res.json');
  const raw = Buffer.from('{"detailId":498016488188884995,"name":"中文"}');
  await writeFile(body, raw);

  const spawn = (exe, args, opts) => {
    assert.equal(exe, 'restish');
    assert.equal(opts.env.BI_T, undefined);
    assert.deepEqual(readFileSync(opts.stdio[0]), raw);
    writeSync(opts.stdio[1], raw);
    writeSync(opts.stdio[2], 'stderr-msg');
    return { status: 0 };
  };

  assert.equal(executeCall(sessionCfg, body, out, ['post', '/prod-api/appIndicator/v2/queryIndicatorList'], { spawn, env: { BI_T: 'tok-123' } }), 0);
  assert.deepEqual(await readFile(out), raw);
  assert.equal(await readFile(out + '.stderr', 'utf8'), 'stderr-msg');
  assert.throws(() => executeCall(sessionCfg, body, out, ['post', '/prod-api/appIndicator/v2/queryIndicatorList'], { spawn }), /EEXIST/);
});

test('normalizeAccessToken 支持裸 JWT、Bearer 前缀与 v1.<base64(jwt)> 浏览器会话 Cookie', () => {
  const sampleJwt = 'eyJhbGciOiJIUzUxMiJ9.eyJzdWIiOiJ0ZXN0In0.sig123';
  const v1Wrapped = 'v1.' + Buffer.from(sampleJwt, 'utf8').toString('base64');
  assert.equal(normalizeAccessToken(sampleJwt), sampleJwt);
  assert.equal(normalizeAccessToken('Bearer ' + sampleJwt), sampleJwt);
  assert.equal(normalizeAccessToken(v1Wrapped), sampleJwt);
});

test('sessionFromToken 注册直连服务时自动剥离 Swagger 冗余 securitySchemes', async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'bi-sec-strip-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const specFile = path.join(dir, 'mini.openapi.json');
  await writeFile(specFile, JSON.stringify({
    openapi: '3.0.3',
    info: { title: 'mini', version: '1' },
    servers: [{ url: 'https://metric.example.invalid' }],
    security: [{ Authorization: [] }, { 'W-FLOW': [] }],
    components: {
      securitySchemes: { Authorization: { type: 'apiKey', in: 'header', name: 'Authorization' } },
      schemas: {},
    },
    paths: {
      '/api/v1/ping': {
        get: {
          operationId: 'ping',
          security: [{ Authorization: [] }],
          responses: { 200: { description: 'OK' } },
        },
      },
    },
  }));
  const cfg = path.join(dir, 'cfg.json');
  await writeFile(cfg, JSON.stringify({
    baseUrl: 'https://bi.example.invalid',
    metricBaseUrl: 'https://metric.example.invalid',
    metricSpec: 'mini.openapi.json',
    tokenEnv: 'BI_SEC_T',
  }));
  const sess = await sessionFromToken(cfg, {
    run: () => Buffer.from('restish version 2.3.0'),
    env: { BI_SEC_T: 'synthetic-jwt' },
  });
  t.after(() => rm(path.dirname(sess), { recursive: true, force: true }));
  const generated = JSON.parse(await readFile(path.join(path.dirname(sess), 'metric.openapi.json'), 'utf8'));
  assert.equal(generated.security, undefined);
  assert.equal(generated.components.securitySchemes, undefined);
  assert.equal(generated.paths['/api/v1/ping'].get.security, undefined);
  await logout(sess);
});

test('validateContract 拦截外部 $ref、x-cli 扩展与非法路径', async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'bi-spec-test-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const base = {
    openapi: '3.0.3',
    info: { title: 't', version: '1' },
    servers: [{ url: 'http://127.0.0.1:1' }],
    paths: { '/api/v1/ok': { get: { operationId: 'ok', responses: { 200: { description: 'OK' } } } } },
  };
  for (const bad of [
    { ...base, paths: { '/api/v1/../bad': base.paths['/api/v1/ok'] } },
    { ...base, components: { schemas: { A: { $ref: 'https://evil.invalid/a.json' } } } },
    { ...base, paths: { '/api/v1/ok': { get: { operationId: 'ok', 'x-cli-name': 'x', responses: { 200: { description: 'OK' } } } } } },
  ]) {
    const file = path.join(dir, 'bad.json');
    await writeFile(file, JSON.stringify(bad));
    await assert.rejects(validateContract(file, 'https://bi.example.invalid', { allowPlaceholder: true }));
  }
});
