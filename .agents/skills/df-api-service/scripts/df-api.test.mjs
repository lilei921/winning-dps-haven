import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { createDecipheriv } from 'node:crypto';
import { mkdtemp, readFile, writeFile, rm, mkdir, copyFile } from 'node:fs/promises';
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
  const script = path.join(path.dirname(fileURLToPath(import.meta.url)), 'df-api.mjs');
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
    const first = await run('request', '--request', testCase);
    assert.equal(first.code, 0, first.output);
    let saved = JSON.parse(await readFile(config, 'utf8'));
    assert.equal(saved.auth.token, token);
    assert.equal(saved.auth.baseUrl, `http://127.0.0.1:${server.address().port}`);
    assert.equal(saved.auth.userId, 'tester'); assert.equal(saved.auth.orgId, '123');
    assert.equal(saved.password, 'secret');
    assert.equal((await run('request', '--request', testCase)).code, 0);
    assert.equal(logins, 1); assert.equal(calls, 2);
    c.body.size = 'bad'; await writeFile(testCase, JSON.stringify(c));
    assert.equal((await run('request', '--request', testCase)).code, 1); assert.equal(calls, 2);
    c.body.size = 2; c.effect = 'write'; await writeFile(testCase, JSON.stringify(c));
    assert.equal((await run('request', '--request', testCase)).code, 1); assert.equal(calls, 2);
    assert.equal((await run('request', '--request', testCase, '--allow-write')).code, 0);
    c.expect.fields.data = 'object'; await writeFile(testCase, JSON.stringify(c));
    assert.equal((await run('request', '--request', testCase, '--allow-write')).code, 1);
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
      const refreshed = await run('request', '--request', testCase);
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
  const script = path.join(path.dirname(fileURLToPath(import.meta.url)), 'df-api.mjs');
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
    const retried = await run('request', '--request', testCase);
    assert.equal(retried.code, 0, retried.output);
    assert.equal(logins, 2); assert.equal(calls, 2);

    // 连续 401 最多重试一次，且保留最终 HTTP 状态。
    mode = 'always401'; calls = 0;
    const repeated = await run('request', '--request', testCase);
    assert.equal(repeated.code, 1); assert.match(repeated.output, /HTTP 401/);
    assert.equal(logins, 3); assert.equal(calls, 2);

    calls = 0;
    await writeFile(testCase, JSON.stringify({ ...c, expect: { status: 401 } }));
    assert.equal((await run('request', '--request', testCase)).code, 0);
    assert.equal(logins, 3); assert.equal(calls, 1);

    c.effect = 'write'; calls = 0;
    await writeFile(testCase, JSON.stringify(c));
    const write401 = await run('request', '--request', testCase, '--allow-write');
    assert.equal(write401.code, 1); assert.equal(logins, 3); assert.equal(calls, 1);

    // 三类不兼容的 JSON 断言都必须在登录和业务请求之前拒绝。
    for (const assertion of [{ responseSample: 'response.json' }, { expect: { status: 200, success: true } }, { expect: { status: 200, fields: { data: 'array' } } }]) {
      const invalid = { effect: 'write', method: 'POST', path: '/api', responseType: 'binary', expect: { status: 200 }, ...assertion };
      await writeFile(testCase, JSON.stringify(invalid));
      const before = { logins, calls };
      const result = await run('request', '--request', testCase, '--allow-write');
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
  const script = path.join(path.dirname(fileURLToPath(import.meta.url)), 'df-api.mjs');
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

    // --show-response 打印正文，--output 保存正文。
    const out = path.join(dir, 'response.json');
    const result = await run('request', '--request', testCase, '--show-response', '--output', out);
    assert.equal(result.code, 0, result.output);
    assert.match(result.output, /"id":\s*"x"/);
    assert.equal(JSON.parse(await readFile(out, 'utf8')).data.length, 1);
    assert.equal(calls, 1);

    // 断言失败时仍输出响应，但退出码为 1。
    c.expect.fields.data = 'object'; await writeFile(testCase, JSON.stringify(c));
    const failed = await run('request', '--request', testCase, '--show-response');
    assert.equal(failed.code, 1);
    assert.match(failed.output, /"id":\s*"x"/);
    assert.equal(calls, 2);

    // GET 带请求体必须在发出请求前拒绝。
    c.expect.fields.data = 'array'; c.body = {}; await writeFile(testCase, JSON.stringify(c));
    const before = calls;
    const invalid = await run('request', '--request', testCase);
    assert.equal(invalid.code, 1);
    assert.match(invalid.output, /GET\/HEAD 包含请求体/);
    assert.equal(calls, before);
  } finally {
    await run('logout');
    await new Promise(resolve => server.close(resolve));
    await rm(dir, { recursive: true, force: true });
  }
});

test('通用 API：原始字节、可选断言、文件上传、非 JSON、空响应和重复 query', async () => {
  const dir = await mkdtemp(path.join(tmpdir(), 'df-api-'));
  const raw = '{"id":9223372036854775807,"nested":{"id":9007199254740993}}';
  const binary = Buffer.from([0, 255, 13, 10, 80, 75]);
  let calls = 0;
  const server = createServer(async (req, res) => {
    const chunks = [];
    for await (const chunk of req) chunks.push(chunk);
    const body = Buffer.concat(chunks);
    calls++;
    if (req.url === '/echo?ids=1&ids=2') {
      assert.equal(req.method, 'POST');
      assert.equal(req.headers['x-custom'], 'value');
      assert.equal(body.toString(), raw);
      assert.equal(req.headers.authorization, undefined);
      res.setHeader('content-type', 'application/json');
      res.end(body);
    } else if (req.url === '/upload') {
      assert.match(req.headers['content-type'], /^multipart\/form-data; boundary=/);
      assert.match(body.toString('latin1'), /name="files"; filename="upload.xlsx"/);
      assert.ok(body.includes(binary));
      res.setHeader('content-type', 'application/octet-stream'); res.end(binary);
    } else if (req.url === '/method') {
      res.setHeader('content-type', 'text/plain'); res.end(req.method + ':' + body.toString());
    } else if (req.url === '/slow') {
      setTimeout(() => res.end('late'), 500);
    } else if (req.url === '/error') {
      res.writeHead(422, { 'content-type': 'text/plain' }); res.end('invalid input');
    } else if (req.url === '/empty') {
      res.writeHead(204); res.end();
    } else {
      res.setHeader('content-type', 'application/json'); res.end(raw);
    }
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const script = path.join(path.dirname(fileURLToPath(import.meta.url)), 'df-api.mjs');
  const config = path.join(dir, 'config.json'), request = path.join(dir, 'request.json');
  const out = path.join(dir, 'response'), meta = path.join(dir, 'meta.json');
  const run = async (c, ...args) => {
    await writeFile(request, JSON.stringify({ auth: 'none', effect: 'read', ...c }));
    return new Promise((resolve, reject) => {
      const child = spawn(process.execPath, [script, 'request', '--config', config, '--request', request, ...args]);
      let stdout = '', stderr = '';
      child.stdout.on('data', s => stdout += s); child.stderr.on('data', s => stderr += s);
      child.on('error', reject); child.on('close', code => resolve({ code, stdout, stderr }));
    });
  };
  try {
    await writeFile(config, JSON.stringify({ baseUrl: 'http://127.0.0.1:' + server.address().port }));
    await writeFile(path.join(dir, 'body.json'), raw);
    await writeFile(path.join(dir, 'upload.xlsx'), binary);
    let r = await run({ method: 'POST', path: '/echo', query: { ids: ['1', '2'] }, headers: { 'X-Custom': 'value' }, bodyFile: 'body.json' }, '--output', out, '--meta-out', meta, '--show-response');
    assert.equal(r.code, 0, r.stderr);
    assert.equal(r.stdout, raw);
    assert.equal(await readFile(out, 'utf8'), raw);
    const m = JSON.parse(await readFile(meta, 'utf8'));
    assert.equal(m.status, 200); assert.equal(m.headers['content-type'], 'application/json');
    r = await run({ method: 'POST', path: '/upload', effect: 'write', multipart: { files: [{ file: 'upload.xlsx' }], kind: 'etl' } }, '--allow-write', '--output', out);
    assert.equal(r.code, 0, r.stderr); assert.deepEqual(await readFile(out), binary);
    r = await run({ method: 'GET', path: '/error' }, '--output', out, '--show-response');
    assert.equal(r.code, 1); assert.equal(r.stdout, 'invalid input'); assert.equal(await readFile(out, 'utf8'), 'invalid input');
    r = await run({ method: 'GET', path: '/error', expect: { status: 422 } });
    assert.equal(r.code, 0, r.stderr);
    r = await run({ method: 'HEAD', path: '/empty' }, '--output', out);
    assert.equal(r.code, 0, r.stderr); assert.equal((await readFile(out)).length, 0);
    r = await run({ method: 'GET', path: '/json', expect: { fields: { id: 'number' } } }, '--output', out);
    assert.equal(r.code, 0, r.stderr); assert.equal(await readFile(out, 'utf8'), raw);
    await writeFile(path.join(dir, 'raw.txt'), 'raw body');
    for (const method of ['PUT', 'PATCH', 'DELETE', 'OPTIONS']) {
      r = await run({ method, path: '/method', effect: 'write', headers: { 'Content-Type': 'text/plain' }, bodyFile: 'raw.txt' }, '--allow-write', '--show-response');
      assert.equal(r.code, 0, r.stderr); assert.equal(r.stdout, method + ':raw body');
    }
    r = await run({ method: 'GET', path: '/slow', timeoutMs: 100 });
    assert.equal(r.code, 1); assert.match(r.stderr, /timeout|aborted/i);
    const before = calls;
    r = await run({ method: 'POST', path: '/json', body: { id: 9007199254740992 } });
    assert.equal(r.code, 1); assert.equal(calls, before);
    r = await run({ method: 'POST', path: '/json', body: {}, bodyFile: 'body.json' });
    assert.equal(r.code, 1); assert.equal(calls, before);
    r = await run({ method: 'POST', path: '/json', effect: 'write', responseSample: 'missing.json' }, '--allow-write');
    assert.equal(r.code, 1); assert.equal(calls, before);
    r = await run({ method: 'GET', path: '/json' }, '--output', config);
    assert.equal(r.code, 1); assert.equal(calls, before);
  } finally { await new Promise(resolve => server.close(resolve)); await rm(dir, { recursive: true, force: true }); }
});


test('Skill 任意位置安装、配置独立且不依赖当前工作目录', async () => {
  const dir = await mkdtemp(path.join(tmpdir(), 'df-api-portable-'));
  const source = fileURLToPath(new URL('./df-api.mjs', import.meta.url));
  const cwd = path.join(dir, 'workspace');
  const run = (script, ...args) => new Promise((resolve, reject) => {
    const child = spawn(process.execPath, [script, 'logout', ...args], { cwd });
    let output = '';
    child.stdout.on('data', s => output += s); child.stderr.on('data', s => output += s);
    child.on('error', reject); child.on('close', code => resolve({ code, output }));
  });
  try {
    await mkdir(cwd);
    const configs = [];
    const scripts = [];
    for (const location of ['standalone', 'runtime/installed skills/df-api-service']) {
      const root = path.join(dir, location);
      const script = path.join(root, 'scripts', 'df-api.mjs');
      const config = path.join(root, 'assets', 'config.json');
      await mkdir(path.dirname(script), { recursive: true });
      await mkdir(path.dirname(config), { recursive: true });
      await copyFile(source, script);
      const missing = await run(script);
      assert.equal(missing.code, 1); assert.match(missing.output, /配置文件不存在/);
      await writeFile(config, JSON.stringify({ baseUrl: 'http://localhost:8888', auth: { token: location } }));
      scripts.push(script);
      configs.push(config);
    }
    const first = await run(scripts[0]);
    assert.equal(first.code, 0, first.output);
    assert.deepEqual(JSON.parse(await readFile(configs[0], 'utf8')), { baseUrl: 'http://localhost:8888' });
    assert.equal(JSON.parse(await readFile(configs[1], 'utf8')).auth.token, 'runtime/installed skills/df-api-service');

    const override = path.join(cwd, 'override.json');
    await writeFile(override, JSON.stringify({ baseUrl: 'http://localhost:8888', auth: { token: 'override' } }));
    const explicit = await run(scripts[1], '--config', 'override.json');
    assert.equal(explicit.code, 0, explicit.output);
    assert.deepEqual(JSON.parse(await readFile(override, 'utf8')), { baseUrl: 'http://localhost:8888' });
    assert.equal(JSON.parse(await readFile(configs[1], 'utf8')).auth.token, 'runtime/installed skills/df-api-service');

    const second = await run(scripts[1]);
    assert.equal(second.code, 0, second.output);
    assert.deepEqual(JSON.parse(await readFile(configs[1], 'utf8')), { baseUrl: 'http://localhost:8888' });
  } finally { await rm(dir, { recursive: true, force: true }); }
});
