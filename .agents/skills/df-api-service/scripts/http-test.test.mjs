import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { createDecipheriv } from 'node:crypto';
import { mkdtemp, readFile, writeFile, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

test('登录、缓存、请求和响应校验及写操作控制', async () => {
  const dir = await mkdtemp(path.join(tmpdir(), 'http-test-spec-'));
  let logins = 0, calls = 0;
  const token = `header.${Buffer.from(JSON.stringify({ exp: Math.floor(Date.now() / 1000) + 3600 })).toString('base64url')}.signature`;
  const server = createServer(async (req, res) => {
    let raw = ''; for await (const chunk of req) raw += chunk;
    res.setHeader('content-type', 'application/json');
    if (req.url === '/portalService/portal/login/userLogin') {
      logins++;
      const input = JSON.parse(raw);
      const decipher = createDecipheriv('aes-256-cbc', Buffer.from('Yv+A7casjhgCl9wzpb9AHzH/N1s7faCb'), Buffer.from('5e8y6w45ju8w9jq8'));
      assert.equal(Buffer.concat([decipher.update(Buffer.from(input.password, 'base64')), decipher.final()]).toString(), 'secret');
      res.end(JSON.stringify({ success: true, data: { portal_accessToken: token } })); return;
    }
    calls++;
    assert.equal(req.headers.authorization, `datafactory@${token}`);
    assert.equal(req.headers['accept-system-org'], '123');
    assert.equal(req.url, '/api?orgId=123');
    res.end(JSON.stringify({ success: true, data: [{ id: 'x' }] }));
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const script = path.join(path.dirname(fileURLToPath(import.meta.url)), 'http-test.mjs');
  const config = path.join(dir, 'config.json'), testCase = path.join(dir, 'case.json');
  const run = (...args) => new Promise((resolve, reject) => {
    const child = spawn(process.execPath, [script, ...args, '--config', config]); let output = '';
    child.stdout.on('data', s => output += s); child.stderr.on('data', s => output += s);
    child.on('error', reject); child.on('close', code => resolve({ code, output }));
  });
  try {
    await writeFile(config, JSON.stringify({ baseUrl: `http://127.0.0.1:${server.address().port}`, userId: 'tester', password: 'secret', orgId: '123' }));
    const c = { effect: 'read', method: 'POST', path: '/api', query: { orgId: '${orgId}' }, body: { size: 2 }, requestSample: 'request.json', responseSample: 'response.json', expect: { status: 200, success: true, fields: { data: 'array' } } };
    await writeFile(path.join(dir, 'request.json'), JSON.stringify({ size: 1 }));
    await writeFile(path.join(dir, 'response.json'), JSON.stringify({ success: true, data: [{ id: 'sample' }] }));
    await writeFile(testCase, JSON.stringify(c));
    const first = await run('run', '--case', testCase);
    assert.equal(first.code, 0, first.output);
    let saved = JSON.parse(await readFile(config, 'utf8'));
    assert.equal(saved.auth.token, token);
    assert.equal(saved.auth.baseUrl, `http://127.0.0.1:${server.address().port}`);
    assert.equal(saved.auth.userId, 'tester'); assert.equal(saved.auth.orgId, '123');
    assert.equal(saved.password, 'secret');
    assert.equal((await run('run', '--case', testCase)).code, 0);
    assert.equal(logins, 1); assert.equal(calls, 2);
    c.body.size = 'bad'; await writeFile(testCase, JSON.stringify(c));
    assert.equal((await run('run', '--case', testCase)).code, 1); assert.equal(calls, 2);
    c.body.size = 2; c.effect = 'write'; await writeFile(testCase, JSON.stringify(c));
    assert.equal((await run('run', '--case', testCase)).code, 1); assert.equal(calls, 2);
    assert.equal((await run('run', '--case', testCase, '--allow-write')).code, 0);
    c.expect.fields.data = 'object'; await writeFile(testCase, JSON.stringify(c));
    assert.equal((await run('run', '--case', testCase, '--allow-write')).code, 1);
    c.effect = 'read'; c.expect.fields.data = 'array'; await writeFile(testCase, JSON.stringify(c));
    // 过期、格式错误及身份不匹配的 token 均须重新登录并写回。
    for (const change of [
      auth => { auth.token = `header.${Buffer.from(JSON.stringify({ exp: 1 })).toString('base64url')}.signature`; },
      auth => { auth.token = 'invalid'; },
      auth => { auth.orgId = 'other'; },
      auth => { auth.userId = 'other'; },
      auth => { auth.baseUrl = 'http://other'; },
    ]) {
      saved = JSON.parse(await readFile(config, 'utf8')); change(saved.auth);
      await writeFile(config, JSON.stringify(saved));
      const before = logins;
      const refreshed = await run('run', '--case', testCase);
      assert.equal(refreshed.code, 0, refreshed.output); assert.equal(logins, before + 1);
      saved = JSON.parse(await readFile(config, 'utf8')); assert.equal(saved.auth.token, token);
      assert.equal(saved.auth.orgId, '123'); assert.equal(saved.auth.userId, 'tester');
      assert.equal(saved.auth.baseUrl, `http://127.0.0.1:${server.address().port}`);
    }
    const beforeLogin = logins;
    assert.equal((await run('login')).code, 0); assert.equal(logins, beforeLogin + 1);
    assert.equal((await run('logout')).code, 0);
    saved = JSON.parse(await readFile(config, 'utf8'));
    assert.equal('auth' in saved, false); assert.equal(saved.password, 'secret');
  } finally { await new Promise(resolve => server.close(resolve)); await rm(dir, { recursive: true, force: true }); }
});

test('只读 401 重试一次，写入不重试，二进制断言在请求前校验', async () => {
  const dir = await mkdtemp(path.join(tmpdir(), 'http-test-401-'));
  let logins = 0, calls = 0, mode = 'retry';
  const token = `header.${Buffer.from(JSON.stringify({ exp: Math.floor(Date.now() / 1000) + 3600 })).toString('base64url')}.signature`;
  const server = createServer((req, res) => {
    if (req.url === '/portalService/portal/login/userLogin') {
      logins++;
      res.setHeader('content-type', 'application/json');
      res.end(JSON.stringify({ success: true, data: { portal_accessToken: token } }));
      return;
    }
    calls++;
    if (mode !== 'retry' || calls === 1) {
      res.writeHead(401, { 'content-type': 'text/plain' });
      res.end('Unauthorized');
      return;
    }
    res.setHeader('content-type', 'application/json');
    res.end(JSON.stringify({ success: true }));
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const script = path.join(path.dirname(fileURLToPath(import.meta.url)), 'http-test.mjs');
  const config = path.join(dir, 'config.json'), testCase = path.join(dir, 'case.json');
  const run = (...args) => new Promise((resolve, reject) => {
    const child = spawn(process.execPath, [script, ...args, '--config', config]); let output = '';
    child.stdout.on('data', s => output += s); child.stderr.on('data', s => output += s);
    child.on('error', reject); child.on('close', code => resolve({ code, output }));
  });
  try {
    await writeFile(config, JSON.stringify({ baseUrl: `http://127.0.0.1:${server.address().port}`, userId: 'retry-tester', password: 'secret', orgId: '123' }));
    const c = { effect: 'read', method: 'POST', path: '/api', expect: { status: 200, success: true } };
    await writeFile(testCase, JSON.stringify(c));
    const retried = await run('run', '--case', testCase);
    assert.equal(retried.code, 0, retried.output);
    assert.equal(logins, 2); assert.equal(calls, 2);

    // 连续 401 最多重试一次，且第二次仍须按 JSON 模式解析。
    mode = 'always401'; calls = 0;
    const repeated = await run('run', '--case', testCase);
    assert.equal(repeated.code, 1); assert.match(repeated.output, /HTTP 401/);
    assert.equal(logins, 3); assert.equal(calls, 2);

    c.effect = 'write'; calls = 0;
    await writeFile(testCase, JSON.stringify(c));
    const write401 = await run('run', '--case', testCase, '--allow-write');
    assert.equal(write401.code, 1); assert.equal(logins, 3); assert.equal(calls, 1);

    // 三类不兼容的 JSON 断言都必须在登录和业务请求之前拒绝。
    for (const assertion of [{ responseSample: 'response.json' }, { expect: { status: 200, success: true } }, { expect: { status: 200, fields: { data: 'array' } } }]) {
      const invalid = { effect: 'write', method: 'POST', path: '/api', responseType: 'binary', expect: { status: 200 }, ...assertion };
      await writeFile(testCase, JSON.stringify(invalid));
      const before = { logins, calls };
      const result = await run('run', '--case', testCase, '--allow-write');
      assert.equal(result.code, 1); assert.match(result.output, /binary 不支持 JSON 响应断言/);
      assert.deepEqual({ logins, calls }, before);
    }
  } finally {
    await run('logout');
    await new Promise(resolve => server.close(resolve));
    await rm(dir, { recursive: true, force: true });
  }
});

test('GET 请求与响应输出/保存', async () => {
  const dir = await mkdtemp(path.join(tmpdir(), 'http-test-get-'));
  let calls = 0;
  const token = `header.${Buffer.from(JSON.stringify({ exp: Math.floor(Date.now() / 1000) + 3600 })).toString('base64url')}.signature`;
  const server = createServer((req, res) => {
    if (req.url === '/portalService/portal/login/userLogin') {
      res.setHeader('content-type', 'application/json');
      res.end(JSON.stringify({ success: true, data: { portal_accessToken: token } }));
      return;
    }
    calls++;
    // GET 用例必须真正以 GET 发出，并带上 query。
    assert.equal(req.method, 'GET');
    assert.equal(req.url, '/api?orgId=123');
    res.setHeader('content-type', 'application/json');
    res.end(JSON.stringify({ success: true, data: [{ id: 'x' }] }));
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const script = path.join(path.dirname(fileURLToPath(import.meta.url)), 'http-test.mjs');
  const config = path.join(dir, 'config.json'), testCase = path.join(dir, 'case.json');
  const run = (...args) => new Promise((resolve, reject) => {
    const child = spawn(process.execPath, [script, ...args, '--config', config]); let output = '';
    child.stdout.on('data', s => output += s); child.stderr.on('data', s => output += s);
    child.on('error', reject); child.on('close', code => resolve({ code, output }));
  });
  try {
    await writeFile(config, JSON.stringify({ baseUrl: `http://127.0.0.1:${server.address().port}`, userId: 'get-tester', password: 'secret', orgId: '123' }));
    const c = { name: 'GET 用例', effect: 'read', method: 'GET', path: '/api', query: { orgId: '${orgId}' }, expect: { status: 200, success: true, fields: { data: 'array' } } };
    await writeFile(testCase, JSON.stringify(c));

    // --show-response 打印正文，--response-out 保存正文。
    const out = path.join(dir, 'response.json');
    const result = await run('run', '--case', testCase, '--show-response', '--response-out', out);
    assert.equal(result.code, 0, result.output);
    assert.match(result.output, /"id": "x"/);
    assert.equal(JSON.parse(await readFile(out, 'utf8')).data.length, 1);
    assert.equal(calls, 1);

    // 断言失败时仍输出响应，但退出码为 1。
    c.expect.fields.data = 'object'; await writeFile(testCase, JSON.stringify(c));
    const failed = await run('run', '--case', testCase, '--show-response');
    assert.equal(failed.code, 1);
    assert.match(failed.output, /"id": "x"/);
    assert.equal(calls, 2);

    // GET 带请求体必须在发出请求前拒绝。
    c.expect.fields.data = 'array'; c.body = {}; await writeFile(testCase, JSON.stringify(c));
    const before = calls;
    const invalid = await run('run', '--case', testCase);
    assert.equal(invalid.code, 1);
    assert.match(invalid.output, /GET\/HEAD 包含请求体/);
    assert.equal(calls, before);
  } finally {
    await run('logout');
    await new Promise(resolve => server.close(resolve));
    await rm(dir, { recursive: true, force: true });
  }
});
