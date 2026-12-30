// 独立集成测试：仅连接本机合成 HTTP Server，使用真实 Restish 2.3.0 验证完整 BI 认证、网关、直连与字节传输链路。
import test from 'node:test';
import assert from 'node:assert/strict';
import { constants, generateKeyPairSync, privateDecrypt } from 'node:crypto';
import { createServer } from 'node:http';
import { spawn, spawnSync } from 'node:child_process';
import { mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const version = spawnSync('restish', ['--version'], { encoding: 'utf8', timeout: 5000 });
const skipRestish = version.status !== 0 || !/\bv?2\.3\.0\b/.test(version.stdout ?? '') ? '需要安装官方 Restish 2.3.0' : false;

function run(script, args, env) {
  return new Promise((resolve, reject) => {
    const child = spawn(process.execPath, [path.join(here, script), ...args], { env, stdio: ['ignore', 'pipe', 'pipe'] });
    const out = [];
    const err = [];
    child.stdout.on('data', b => out.push(b));
    child.stderr.on('data', b => err.push(b));
    child.on('error', reject);
    child.on('close', code => resolve({ code, stdout: Buffer.concat(out), stderr: Buffer.concat(err) }));
  });
}

test('官方 Restish 2.3.0：RSA 登录、v1 Cookie 注入、网关/直连调用、大整数保真、二进制上传下载、防重放与注销', { timeout: 120000, skip: skipRestish }, async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'bi-restish-integration-'));
  t.after(() => rm(dir, { recursive: true, force: true }));

  const { publicKey, privateKey } = generateKeyPairSync('rsa', {
    modulusLength: 2048,
    publicKeyEncoding: { type: 'spki', format: 'der' },
    privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
  });
  const syntheticJwt = 'eyJhbGciOiJIUzUxMiJ9.eyJzdWIiOiJ0ZXN0ZXIifQ.synthetic-sig';
  const v1CookieVal = 'v1.' + Buffer.from(syntheticJwt, 'utf8').toString('base64');
  const orgId = '0000001';
  const zipBytes = Buffer.from([0x50, 0x4b, 0x03, 0x04, 0x00, 0xff, 0x0d, 0x0a]);
  const bigIntPayload = Buffer.from('{"success":true,"data":{"detailId":9223372036854775807,"text":"中文"}}');

  const requests = [];
  const server = createServer(async (req, res) => {
    const chunks = [];
    for await (const chunk of req) chunks.push(chunk);
    const body = Buffer.concat(chunks);
    requests.push({ url: req.url, method: req.method, headers: req.headers, body });
    res.setHeader('Content-Type', 'application/json');

    if (req.url === '/prod-api/auth/getUserOrgList?userName=tester') {
      res.end(JSON.stringify({ success: true, data: [{ orgid: orgId, orgName: 'BI研发部', isManagementAuthority: '0' }] }));
    } else if (req.url === '/prod-api/auth/password-key') {
      res.end(JSON.stringify({ success: true, data: { keyId: 'k-1', publicKey: publicKey.toString('base64') } }));
    } else if (req.url === '/prod-api/auth/loginRsa') {
      const parsed = JSON.parse(body.toString('utf8'));
      const plain = privateDecrypt(
        { key: privateKey, padding: constants.RSA_PKCS1_OAEP_PADDING, oaepHash: 'sha256' },
        Buffer.from(parsed.password, 'base64'),
      ).toString('utf8');
      if (plain !== 'synthetic-pw' || parsed.keyId !== 'k-1' || parsed.orgId !== orgId) {
        res.end(JSON.stringify({ success: false, errorDetail: { code: '10001', message: 'bad cred' } }));
      } else {
        res.end(JSON.stringify({ success: true, data: { access_token: syntheticJwt, plat_token: 'plat-1' } }));
      }
    } else if (req.url === '/prod-api/auth/getUserByToken' || req.url === '/api/v1/auth/getUserByToken') {
      if (req.headers.authorization !== 'Bearer ' + syntheticJwt) {
        res.statusCode = 401;
        res.end('{"success":false}');
      } else {
        res.end(JSON.stringify({
          success: true,
          hostport: '15004',
          data: { userInfo: { userName: 'tester', orgId, orgName: 'BI研发部' } },
        }));
      }
    } else if (req.url === '/prod-api/appIndicator/v2/queryIndicatorList' || req.url === '/api/v1/appIndicator/v2/queryIndicatorList') {
      if (req.headers.authorization !== 'Bearer ' + syntheticJwt) {
        res.statusCode = 401;
        res.end('{"success":false}');
      } else {
        res.end(bigIntPayload);
      }
    } else if (req.url === '/prod-api/appIndicator/v2/exportIndicatorBatch') {
      res.setHeader('Content-Type', 'application/octet-stream');
      res.end(zipBytes);
    } else if (req.url === '/prod-api/appIndicator/v2/importIndicatorList/import?isOverWrite=0') {
      res.end(JSON.stringify({ success: true, data: 'imported' }));
    } else if (req.url === '/prod-api/auth/logout') {
      res.end(JSON.stringify({ success: true, data: null }));
    } else if (req.url === '/prod-api/fail401') {
      res.statusCode = 401;
      res.end('{"success":false}');
    } else if (req.url === '/prod-api/slow') {
      setTimeout(() => res.end('{"success":true}'), 250);
    } else {
      res.statusCode = 404;
      res.end('{}');
    }
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  t.after(() => new Promise(resolve => server.close(resolve)));

  const baseUrl = 'http://127.0.0.1:' + server.address().port;
  const cfgPath = path.join(dir, 'task.json');
  await writeFile(cfgPath, JSON.stringify({
    baseUrl,
    gatewayPrefix: '/prod-api',
    username: 'tester',
    orgId,
    metricBaseUrl: baseUrl,
    serverBaseUrl: baseUrl,
    passwordEnv: 'BI_INT_PW',
    tokenEnv: 'BI_INT_TOKEN',
  }), { mode: 0o600 });

  const env = { ...process.env, BI_INT_PW: 'synthetic-pw', BI_INT_TOKEN: v1CookieVal };

  // 1. 公开 orgs 查询（不携带 Authorization）
  const orgRes = await run('bi-auth.mjs', ['orgs', '--config', cfgPath], env);
  assert.equal(orgRes.code, 0, orgRes.stderr.toString());
  assert.equal(JSON.parse(orgRes.stdout.toString()).data[0].orgid, orgId);
  assert.equal(requests[0].headers.authorization, undefined);

  // 2. RSA-OAEP-SHA256 login + 脱敏 verify + 远端 logout
  const loginRes = await run('bi-auth.mjs', ['login', '--config', cfgPath], env);
  assert.equal(loginRes.code, 0, loginRes.stderr.toString());
  const loginSession = loginRes.stdout.toString().trim();
  const verifyRes = await run('bi-auth.mjs', ['verify', loginSession], env);
  assert.equal(verifyRes.code, 0, verifyRes.stderr.toString());
  const verified = JSON.parse(verifyRes.stdout.toString());
  assert.equal(verified.authenticated, true);
  assert.equal(verified.userName, 'tester');
  assert.equal(verified.orgId, orgId);
  assert.equal(verifyRes.stdout.toString().includes(syntheticJwt), false);

  const logoutRes = await run('bi-auth.mjs', ['logout', loginSession, '--remote'], env);
  assert.equal(logoutRes.code, 0, logoutRes.stderr.toString());
  assert.equal(requests.at(-1).url, '/prod-api/auth/logout');

  // 3. v1.<base64(jwt)> 令牌注入会话 + 网关大整数保真 + 直连 bi-metric/bi-server 生成命令
  const sessRes = await run('bi-auth.mjs', ['session', '--config', cfgPath], env);
  assert.equal(sessRes.code, 0, sessRes.stderr.toString());
  const sess = sessRes.stdout.toString().trim();
  t.after(() => run('bi-auth.mjs', ['logout', sess], env));

  const bodyFile = path.join(dir, 'req.json');
  await writeFile(bodyFile, '{"pageNum":1,"pageSize":2,"detailId":9223372036854775807}');
  const invoke = (name, input, args) => run('bi-call.mjs', [sess, input, path.join(dir, name), '--', ...args], env);

  // 3a. 网关 POST + 大整数请求与响应字节保真
  const gwRes = await invoke('gw.json', bodyFile, ['post', '/prod-api/appIndicator/v2/queryIndicatorList', '-c', 'application/json']);
  assert.equal(gwRes.code, 0, gwRes.stderr.toString());
  assert.deepEqual(await readFile(path.join(dir, 'gw.json')), bigIntPayload);
  assert.equal(requests.at(-1).headers.authorization, 'Bearer ' + syntheticJwt);
  assert.match(requests.at(-1).body.toString(), /"detailId"\s*:\s*9223372036854775807/);

  // 3b. 直连 bi-metric & bi-server 生成命令（验证已剥离 securitySchemes 不再报 missing credential bindings）
  const dmRes = await invoke('dm.json', bodyFile, ['bi-metric', 'query-indicator-list-v2using-post']);
  assert.equal(dmRes.code, 0, dmRes.stderr.toString());
  assert.deepEqual(await readFile(path.join(dir, 'dm.json')), bigIntPayload);

  const dsRes = await invoke('ds.json', '-', ['bi-server', 'get-user-by-token-using-get']);
  assert.equal(dsRes.code, 0, dsRes.stderr.toString());
  assert.equal(JSON.parse(await readFile(path.join(dir, 'ds.json'), 'utf8')).data.userInfo.userName, 'tester');

  // 3c. 二进制 ZIP 无损下载
  const dlRes = await invoke('export.zip', bodyFile, ['post', '/prod-api/appIndicator/v2/exportIndicatorBatch', '-c', 'application/json']);
  assert.equal(dlRes.code, 0, dlRes.stderr.toString());
  assert.deepEqual(await readFile(path.join(dir, 'export.zip')), zipBytes);

  // 3d. multipart 二进制文件上传
  const upFile = path.join(dir, 'upload.zip');
  await writeFile(upFile, zipBytes);
  const upRes = await invoke('import.json', '-', [
    'post', '/prod-api/appIndicator/v2/importIndicatorList/import?isOverWrite=0',
    '-c', 'multipart', 'file: @' + upFile.split(path.sep).join('/'),
  ]);
  assert.equal(upRes.code, 0, upRes.stderr.toString());
  assert.match(requests.at(-1).headers['content-type'], /^multipart\/form-data; boundary=/);
  assert.ok(requests.at(-1).body.includes(zipBytes));

  // 3e. 失败（401）与超时（50ms）均只发送 1 次请求，绝不重放
  for (const [name, args] of [
    ['fail401.json', ['post', '/prod-api/fail401']],
    ['slow.json', ['post', '/prod-api/slow', '-t', '50ms']],
  ]) {
    const before = requests.length;
    const r = await invoke(name, bodyFile, args);
    assert.notEqual(r.code, 0);
    assert.equal(requests.length, before + 1, '失败或超时请求不得重放');
  }
});
