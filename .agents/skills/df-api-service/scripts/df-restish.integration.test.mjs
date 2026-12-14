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
  const redirected = [];
  const fileBytes = Buffer.from([0x50, 0x4b, 0x03, 0x04, 0, 0xff, 0x0d, 0x0a]);
  const other = createServer(async (req, res) => {
    const chunks = []; for await (const chunk of req) chunks.push(chunk);
    redirected.push({ headers: req.headers, body: Buffer.concat(chunks) });
    res.end('{}');
  });
  await new Promise(resolve => other.listen(0, '127.0.0.1', resolve));
  t.after(() => new Promise(resolve => other.close(resolve)));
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
    else if (req.url?.startsWith('/dataintegration/api/v1/job/pageEtlJob?') || req.url?.startsWith('/dataintegration/api/v1/job/saveJob')) {
      const queryOrg = new URL(req.url, 'http://localhost').searchParams.get('orgId');
      if (queryOrg !== req.headers['accept-system-org']) { res.statusCode = 403; res.end('{"success":false}'); }
      else res.end(response);
    }
    else if (req.url === '/portalService/dfDiDatasource/get/123') res.end(response);
    else if (req.method === 'POST' && req.url === '/dataintegration/api/v1/job/exportJobs?multiFile=false') { res.setHeader('Content-Type', 'application/octet-stream'); res.end(fileBytes); }
    else if (req.url === '/dataintegration/api/v1/upgrade/preLoadExcels') res.end(response);
    else if (req.url === '/dataintegration/api/v1/job/unauthorized') { res.statusCode = 401; res.end('{"success":false}'); }
    else if (req.url === '/dataintegration/api/v1/job/slow') { setTimeout(() => res.end(response), 250); }
    else if (/^\/dataintegration\/api\/v1\/job\/redirect(307|308)$/.test(req.url)) {
      res.writeHead(Number(req.url.slice(-3)), { Location: 'http://127.0.0.1:' + other.address().port + '/receive' }); res.end();
    }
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
  const read = await run('df-call.mjs', [cfg, body, output, '--', 'df-integration', 'page-etl-job', orgId], env);
  assert.equal(read.code, 0, read.stderr.toString());
  assert.deepEqual(await readFile(output), response);
  const writeOutput = path.join(dir, 'save.json');
  // 当前完整契约的必填参数以原生 Help 为准；saveJob 需要 orgId Query。
  const write = await run('df-call.mjs', [cfg, body, writeOutput, '--', 'df-integration', 'save-job', orgId], env);
  assert.equal(write.code, 0, write.stderr.toString());
  assert.deepEqual(await readFile(writeOutput), response);
  const frameOutput = path.join(dir, 'frame.json');
  const frame = await run('df-call.mjs', [cfg, '-', frameOutput, '--', 'get', '/portalService/dfDiDatasource/get/123'], env);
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
  // The save path must preserve the complete request, not just the echoed response.
  assert.equal(new URL(requests[3].url, 'http://localhost').searchParams.get('orgId'), orgId);
  assert.match(requests[3].body.toString(), /"id"\s*:\s*9223372036854775807(?:[,}\s])/);
  assert.deepEqual(JSON.parse(requests[3].body.toString().replace('9223372036854775807','"9223372036854775807"')),
    JSON.parse((await readFile(body, 'utf8')).replace('9223372036854775807','"9223372036854775807"')));

  const invoke = (name, input, args) => run('df-call.mjs', [cfg, input, path.join(dir, name), '--', ...args], env);
  // Client does not interpret OpenAPI-generated positionals. Mock enforces org isolation.
  const beforeWrong = requests.length;
  const wrongNumeric = await invoke('wrong-org-number.json', body, ['df-integration','save-job','123']);
  assert.notEqual(wrongNumeric.code, 0);
  assert.equal(requests.length, beforeWrong + 1);
  assert.equal(new URL(requests.at(-1).url, 'http://localhost').searchParams.get('orgId'), '123');

  const exportBody = path.join(dir, 'export-request.json'); await writeFile(exportBody, '[{"id":"123"}]');
  const download = await invoke('download.bin', exportBody, ['post','/dataintegration/api/v1/job/exportJobs?multiFile=false']);
  assert.equal(download.code, 0, download.stderr.toString());
  assert.deepEqual(await readFile(path.join(dir, 'download.bin')), fileBytes);
  const uploadFile = path.join(dir,'upload.bin'); await writeFile(uploadFile, fileBytes);
  const upload = await invoke('upload.json', '-', ['post','/dataintegration/api/v1/upgrade/preLoadExcels','-c','multipart',
    'files[]: @' + uploadFile.split(path.sep).join('/')]);
  assert.equal(upload.code, 0, upload.stderr.toString());
  assert.match(requests.at(-1).headers['content-type'], /^multipart\/form-data; boundary=/);
  assert.ok(requests.at(-1).body.includes(fileBytes));
  assert.match(requests.at(-1).body.toString('latin1'), /name="files"; filename="upload.bin"/);

  for (const [name, args] of [
    ['unauthorized', ['post','/dataintegration/api/v1/job/unauthorized']],
    ['slow', ['post','/dataintegration/api/v1/job/slow','-t','50ms']],
  ]) {
    const count = requests.length;
    const result = await invoke(name + '.json', body, args);
    assert.notEqual(result.code, 0);
    assert.equal(requests.length, count + 1, '失败请求不重放');
  }
  // Diagnostic only: Restish follows redirects. This local test deliberately has no egress restriction.
  // A successful characterization is not a security PASS; protected real calls require the runtime network boundary.
  for (const status of [307, 308]) {
    const count = redirected.length, before = requests.length;
    const result = await invoke('redirect' + status + '.json', body, ['post','/dataintegration/api/v1/job/redirect' + status]);
    assert.equal(requests.length, before + 1, '必须实际发送一次重定向测试请求');
    const observed = redirected.slice(count);
    t.diagnostic(JSON.stringify({ redirect: status, exitCode: result.code, followed: observed.length > 0,
      authorizationForwarded: observed.some(x => !!x.headers.authorization),
      orgHeaderForwarded: observed.some(x => !!x.headers['accept-system-org']),
      bodyForwarded: observed.some(x => x.body.length > 0) }));
  }
});
