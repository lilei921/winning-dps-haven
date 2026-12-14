// 独立集成测试：只连接本机合成 HTTP Server，不使用真实 DF 凭据。
import test from 'node:test';
import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import { spawn, spawnSync } from 'node:child_process';
import { mkdtemp, writeFile, readFile, rm } from 'node:fs/promises';
import path from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const version = spawnSync('restish', ['--version'], { encoding: 'utf8', timeout: 5000 });
function run(script, args, env) {
  return new Promise((resolve, reject) => {
    const child = spawn(process.execPath, [path.join(here, script), ...args], { env, stdio: ['ignore', 'pipe', 'pipe'] });
    const out = [], err = [];
    child.stdout.on('data', bytes => out.push(bytes));
    child.stderr.on('data', bytes => err.push(bytes));
    child.on('error', reject);
    child.on('close', code => resolve({ code, stdout: Buffer.concat(out), stderr: Buffer.concat(err) }));
  });
}
test('官方 Restish 2.3.0：认证、机构、生成的读写命令、Frame 原生 HTTP 与原始响应', { timeout: 120000,
  skip: version.status !== 0 || !/\bv?2\.3\.0\b/.test(version.stdout ?? '') ? '需要安装官方 Restish 2.3.0' : false }, async t => {
  const dir = await mkdtemp(path.join(tmpdir(), 'df-restish-integration-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const orgId = '9007199254740993';
  const requests = [];
  const response = Buffer.from('{"success":true,"data":{"id":9223372036854775807,"text":"中文"}}');
  const server = createServer(async (req, res) => {
    const chunks = [];
    for await (const chunk of req) chunks.push(chunk);
    requests.push({ url: req.url, method: req.method, headers: req.headers, body: Buffer.concat(chunks) });
    res.setHeader('Content-Type', 'application/json');
    if (req.url === '/portalService/portal/login/getHospitalInfo')
      res.end(JSON.stringify({ success: true, data: [{ dataId: orgId }] }));
    else if (req.url === '/portalService/portal/login/userLogin')
      res.end(JSON.stringify({ success: true, data: { portal_accessToken: 'synthetic-token' } }));
    else if (req.url?.startsWith('/dataintegration/api/v1/job/pageEtlJob?') || req.url?.startsWith('/dataintegration/api/v1/job/saveJob') || req.url === '/portalService/dfDiDatasource/get/123') res.end(response);
    else { res.statusCode = 404; res.end('{}'); }
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  t.after(() => new Promise(resolve => server.close(resolve)));
  const config = path.join(dir, 'config.json');
  const env = { ...process.env, DF_TEST_PASSWORD: 'synthetic-password' };
  await writeFile(config, JSON.stringify({ baseUrl: 'http://127.0.0.1:' + server.address().port,
    userId: 'synthetic', orgId, passwordEnv: 'DF_TEST_PASSWORD' }));
  const login = await run('df-auth.mjs', ['login', '--config', config], env);
  assert.equal(login.code, 0, login.stderr.toString());
  const cfg = login.stdout.toString().trim();
  t.after(() => run('df-auth.mjs', ['logout', cfg], env));
  const body = path.join(dir, 'body.json'), output = path.join(dir, 'response.json');
  await writeFile(body, '{"pageNum":1,"pageSize":10,"model":{"id":9223372036854775807}}');
  const read = await run('df-call.mjs', [cfg, 'read', body, output, '--', 'df-integration', 'page-etl-job', orgId], env);
  assert.equal(read.code, 0, read.stderr.toString());
  assert.deepEqual(await readFile(output), response);
  const writeOutput = path.join(dir, 'save.json');
  // 当前完整契约的必填参数以原生 Help 为准；saveJob 需要 orgId Query。
  const write = await run('df-call.mjs', [cfg, 'write', body, writeOutput, '--', 'df-integration', 'save-job', orgId], env);
  assert.equal(write.code, 0, write.stderr.toString());
  assert.deepEqual(await readFile(writeOutput), response);
  const frameOutput = path.join(dir, 'frame.json');
  const frame = await run('df-call.mjs', [cfg, 'read', '-', frameOutput, '--', 'get', '/portalService/dfDiDatasource/get/123'], env);
  assert.equal(frame.code, 0, frame.stderr.toString());
  assert.deepEqual(await readFile(frameOutput), response);
  assert.equal(requests.length, 5);
  assert.ok(requests.slice(0,4).every(req => req.method === 'POST'));
  assert.equal(requests[4].method, 'GET');
  assert.equal(requests[0].headers.authorization, undefined);
  assert.equal(requests[1].headers.authorization, undefined);
  assert.equal(requests[2].headers.authorization, 'datafactory@synthetic-token');
  assert.equal(requests[2].headers['accept-system-org'], orgId);
  for (const req of requests.slice(3)) {
    assert.equal(req.headers.authorization, 'datafactory@synthetic-token');
    assert.equal(req.headers['accept-system-org'], orgId);
  }
  assert.equal(new URL(requests[2].url, 'http://localhost').searchParams.get('orgId'), orgId);
  assert.match(requests[2].body.toString(), /"id"\s*:\s*9223372036854775807(?:[,}\s])/);
});
