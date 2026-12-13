import { createCipheriv } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { readFile, writeFile, mkdtemp, rm, rmdir, realpath, stat, unlink } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const defaultConfig = path.resolve(here, '../assets/config.json');
const prefix = 'df-restish-';
const json = async file => JSON.parse(await readFile(file, 'utf8'));
const save = (file, value) => writeFile(file, JSON.stringify(value, null, 2) + '\n', { mode: 0o600 });
function required(value, name) {
  if (typeof value !== 'string' || !value.trim() || /[\r\n\0]/.test(value)) throw Error('无效配置: ' + name);
  return value;
}
export function encryptPassword(password) {
  const cipher = createCipheriv('aes-256-cbc',
    Buffer.from('Yv+A7casjhgCl9wzpb9AHzH/N1s7faCb'), Buffer.from('5e8y6w45ju8w9jq8'));
  return Buffer.concat([cipher.update(password, 'utf8'), cipher.final()]).toString('base64');
}

// 阶段一只使用已核实的网关路由和原始契约中的四个查询操作。
export const READ_OPERATIONS = Object.freeze({
  "page-etl-job": [
    "/api/v1/job/pageEtlJob",
    "pageEtlJob",
    true
  ],
  "get-job-detail": [
    "/api/v1/job/getJobDetail",
    "getJobDetail",
    false
  ],
  "get-task-details": [
    "/api/v1/task/getTaskDetails",
    "getTaskDetails",
    false
  ],
  "get-task-detail": [
    "/api/v1/task/getTaskDetail",
    "getTaskDetail",
    false
  ]
});
function authContract() {
  const paths = {};
  for (const [route, operationId, fields] of [
    ['/portal/login/getHospitalInfo', 'getHospitalInfo', ['userId']],
    ['/portal/login/userLogin', 'userLogin', ['userId', 'orgId', 'password']],
  ]) paths[route] = { post: { operationId, security: [], requestBody: { required: true,
    content: { 'application/json': { schema: { type: 'object',
      properties: Object.fromEntries(fields.map(field => [field, { type: 'string' }])) } } } },
    responses: { 200: { description: 'DF business response', content: {
      'application/json': { schema: { type: 'object' } } } } } } };
  return { openapi: '3.0.3', info: { title: 'DF Frame authentication', version: '1.0' },
    servers: [{ url: '/portalService' }], paths };
}
async function integrationContract(file, origin, bundled) {
  let source;
  try { source = await json(file); } catch { throw Error('Integration 契约无法读取'); }
  if (!/^3\.0\./.test(source?.openapi ?? '') || !source.paths || !source.components?.schemas)
    throw Error('Integration 需要 OpenAPI 3.0.x JSON 及 schemas');
  const paths = {};
  for (const [route, id] of Object.values(READ_OPERATIONS)) {
    const item = source.paths[route];
    const operation = item?.post;
    if (operation?.operationId !== id) throw Error('Integration 缺少已验证操作: ' + id);
    const servers = operation.servers ?? item.servers ?? source.servers;
    // 仅内置的、已去除采集地址的原始快照可以补入已实测前缀。
    if ((!servers && !bundled) || (servers && (!Array.isArray(servers) || !servers.length ||
        servers.some(server => {
          if (typeof server?.url !== 'string' || /[{}\\]/.test(server.url)) return true;
          const url = new URL(server.url, origin);
          return url.origin !== origin || url.pathname.replace(/\/$/, '') !== '/dataintegration' || url.search || url.hash;
        })))) throw Error('Integration 网关路由未确认: ' + id);
    const { parameters, requestBody, responses, tags, summary, description } = operation;
    paths[route] = { post: { operationId: id, parameters, requestBody, responses, tags, summary, description } };
    if (item.parameters) paths[route].parameters = item.parameters;
  }
  // 仅信任本地、预先审查的快照。不复制可执行 CLI 配置、远端引用或其他操作。
  // 检查实际 $ref（包含 Schema 内的引用），不把普通属性名 servers 当成路由。
  function checkRefs(value) {
    if (!value || typeof value !== 'object') return;
    for (const [key, val] of Object.entries(value)) {
      if (key === '$ref' && (typeof val !== 'string' || !val.startsWith('#/')))
        throw Error('Integration 契约包含外部引用');
      checkRefs(val);
    }
  }
  const result = { openapi: source.openapi, info: source.info,
    servers: [{ url: '/dataintegration' }], paths, components: source.components };
  checkRefs(result);
  return result;
}
export function cleanEnv(env, passwordEnv) {
  return Object.fromEntries(Object.entries(env).filter(([key]) =>
    key.toUpperCase() !== passwordEnv?.toUpperCase() && !key.toUpperCase().startsWith('RSH_')));
}
function runRestish(args, options) {
  const result = spawnSync('restish', args, { ...options, shell: false,
    stdio: ['ignore', 'pipe', 'pipe'], timeout: 45000, maxBuffer: 16 * 1024 * 1024 });
  if (result.error?.code === 'ENOENT') throw Error('Restish 未安装或不在 PATH');
  if (result.error?.code === 'ETIMEDOUT') throw Error('Restish 调用超时；结果未知，不自动重试');
  if (result.error || result.status !== 0) throw Error('Restish 调用失败（退出码: ' + (result.status ?? '未取得') + '）');
  return result.stdout;
}
function parseResponse(bytes, label) {
  let data;
  try { data = JSON.parse(bytes.toString('utf8')); }
  catch { throw Error(label + ' 响应不是有效 JSON'); }
  if (data?.success !== true) throw Error(label + ' 业务失败');
  return data.data;
}

// 依赖注入仅用于本地测试；正式 CLI 使用固定的 Restish 子进程。
export async function login(configFile = defaultConfig, { run = runRestish, env = process.env } = {}) {
  const configPath = path.resolve(configFile);
  let config;
  try { config = await json(configPath); } catch { throw Error('无法读取任务配置'); }
  const origin = new URL(required(config.baseUrl, 'baseUrl'));
  if (!['http:', 'https:'].includes(origin.protocol) || origin.username || origin.password ||
      origin.pathname !== '/' || origin.search || origin.hash) throw Error('baseUrl 必须为已授权的 HTTP(S) 网关 origin');
  const userId = required(config.userId, 'userId');
  const orgId = required(config.orgId, 'orgId');
  if (orgId.startsWith('-')) throw Error('无效配置: orgId');
  const passwordEnv = required(config.passwordEnv, 'passwordEnv');
  const password = env[passwordEnv];
  if (typeof password !== 'string' || !password) throw Error('缺少密码环境变量');
  const source = config.integrationSpec ? path.resolve(path.dirname(configPath), required(config.integrationSpec, 'integrationSpec')) :
    path.resolve(here, '../references/openapi/openapi.json');
  const contract = await integrationContract(source, origin.origin, !config.integrationSpec);
  const childEnv = cleanEnv(env, passwordEnv);
  const session = await mkdtemp(path.join(tmpdir(), prefix));
  const restishConfig = path.join(session, 'restish.json');
  const frameSpec = path.join(session, 'frame-auth.openapi.json');
  const integrationSpec = path.join(session, 'integration-read.openapi.json');
  const registration = spec => ({ base_url: origin.origin, spec_files: [spec],
    profiles: { task: { base_url: origin.origin } } });
  const runtime = { apis: {
    'df-frame': registration(frameSpec),
    'df-integration': registration(integrationSpec),
  } };
  const options = { cwd: session, env: childEnv };
  const call = (operation, file) => run([
    '--rsh-config', restishConfig, '--rsh-profile', 'task', 'df-frame', operation,
    '@./' + file, '--rsh-retry', '0', '--rsh-no-cache', '--rsh-timeout', '30s',
  ], options);
  try {
    if (!/\bv?2\.3\.0\b/.test(run(['--version'], options).toString('utf8')))
      throw Error('需要官方 Restish v2.3.0');
    await save(frameSpec, authContract());
    await save(integrationSpec, contract);
    await save(restishConfig, runtime);
    await save(path.join(session, 'hospital.json'), { userId });
    const hospitals = parseResponse(call('get-hospital-info', 'hospital.json'), '机构查询');
    if (!Array.isArray(hospitals) || hospitals.filter(item => item?.dataId === orgId).length !== 1)
      throw Error('当前机构未唯一匹配（机构 ID 必须保持字符串）');
    await unlink(path.join(session, 'hospital.json'));
    await save(path.join(session, 'login.json'), { userId, orgId, password: encryptPassword(password) });
    const data = parseResponse(call('user-login', 'login.json'), '登录');
    const token = required(data?.portal_accessToken, 'portal_accessToken');
    await unlink(path.join(session, 'login.json'));
    runtime.apis['df-integration'].profiles.task.headers = [
      'Authorization: datafactory@' + token, 'Accept-system-org: ' + orgId,
    ];
    await save(restishConfig, runtime);
    await save(path.join(session, 'context.json'), { orgId, passwordEnv });
    return restishConfig;
  } catch (error) {
    await rm(session, { recursive: true, force: true });
    throw error;
  }
}

export async function logout(configFile) {
  // 只删除本 helper 创建的 OS 临时会话配置，不接受任意目录递归删除。
  const root = await realpath(tmpdir());
  const file = await realpath(path.resolve(configFile));
  const dir = path.dirname(file);
  if (path.dirname(dir) !== root || !path.basename(dir).startsWith(prefix) ||
      path.basename(file) !== 'restish.json' || !(await stat(file)).isFile())
    throw Error('不是有效的 DF 临时会话配置');
  await unlink(file);
  for (const name of ['context.json', 'frame-auth.openapi.json', 'integration-read.openapi.json', 'hospital.json', 'login.json'])
    await rm(path.join(dir, name), { force: true });
  await rmdir(dir).catch(error => { if (error.code !== 'ENOTEMPTY') throw error; });
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const [command, ...args] = process.argv.slice(2);
    if (command === 'login' && (!args.length || (args.length === 2 && args[0] === '--config')))
      console.log(await login(args[1]));
    else if (command === 'logout' && args.length === 1) await logout(args[0]);
    else throw Error('用法: df-auth.mjs login [--config file] | logout <restish.json>');
  } catch (error) {
    // 仅输出本 helper 自己定义的安全诊断；不输出底层异常或原始报文。
    const message = error instanceof Error && /^(无效配置: |无法读取任务配置$|baseUrl 必须|缺少密码环境变量$|Integration |Restish |需要官方 Restish|机构查询 |当前机构未唯一匹配|登录 |不是有效的 DF 临时会话配置$|用法: )/.test(error.message) ? error.message : 'DF 认证操作失败；检查本机配置及文件权限。';
    console.error(message);
    process.exitCode = 1;
  }
}
