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

async function loadSpec(file, origin, name) {
  let spec;
  try { spec = await json(file); } catch { throw Error(name + ' 不是可读取的 JSON 契约'); }
  if (!/^3\./.test(spec?.openapi ?? '') || !spec.paths || typeof spec.paths !== 'object')
    throw Error(name + ' 必须是已准备的 OpenAPI 3.x JSON');
  // 只接受预先审查的本地契约；不启用远程 CLI 配置或外部引用。
  function inspect(value) {
    if (!value || typeof value !== 'object') return;
    for (const [k, v] of Object.entries(value)) {
      if (k === 'x-cli-config' || (k === '$ref' && (typeof v !== 'string' || !v.startsWith('#/'))))
        throw Error(name + ' 含不支持的外部配置或引用');
      if (k === 'servers' && Array.isArray(v)) {
        for (const server of v) {
          if (typeof server?.url !== 'string' || /[{}\\]/.test(server.url) ||
              new URL(server.url, origin).origin !== origin)
            throw Error(name + ' 含未确认的 server');
        }
      }
      inspect(v);
    }
  }
  inspect(spec);
  return spec;
}
function checkFrame(spec, origin) {
  for (const [id, expected] of [
    ['getHospitalInfo', '/portalService/portal/login/getHospitalInfo'],
    ['userLogin', '/portalService/portal/login/userLogin'],
  ]) {
    const matches = Object.entries(spec.paths).filter(([, item]) => item?.post?.operationId === id);
    if (matches.length !== 1) throw Error('Frame 缺少唯一认证操作: ' + id);
    const [route, item] = matches[0];
    const servers = item.post.servers ?? item.servers ?? spec.servers ?? [{ url: '/' }];
    if (!route.startsWith('/') || !servers.length || servers.some(server => {
      const url = new URL(server.url, origin);
      return url.search || url.hash || url.pathname.replace(/\/$/, '') + route !== expected;
    })) throw Error('Frame 认证网关路径未确认: ' + id);
  }
}
function runRestish(args, options) {
  const result = spawnSync('restish', args, { ...options, shell: false,
    stdio: ['ignore', 'pipe', 'pipe'], timeout: 45000, maxBuffer: 16 * 1024 * 1024 });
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
  const passwordEnv = required(config.passwordEnv, 'passwordEnv');
  const password = env[passwordEnv];
  if (typeof password !== 'string' || !password) throw Error('缺少密码环境变量');
  const frameSpec = path.resolve(path.dirname(configPath), required(config.frameSpec, 'frameSpec'));
  const integrationSpec = path.resolve(path.dirname(configPath), required(config.integrationSpec, 'integrationSpec'));
  checkFrame(await loadSpec(frameSpec, origin.origin, 'Frame'), origin.origin);
  await loadSpec(integrationSpec, origin.origin, 'Integration');
  const childEnv = Object.fromEntries(Object.entries(env).filter(([key]) =>
    key.toUpperCase() !== passwordEnv.toUpperCase() && !key.toUpperCase().startsWith('RSH_')));
  const session = await mkdtemp(path.join(tmpdir(), prefix));
  const restishConfig = path.join(session, 'restish.json');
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
  await rmdir(dir).catch(error => { if (error.code !== 'ENOTEMPTY') throw error; });
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const [command, ...args] = process.argv.slice(2);
    if (command === 'login' && (!args.length || (args.length === 2 && args[0] === '--config')))
      console.log(await login(args[1]));
    else if (command === 'logout' && args.length === 1) await logout(args[0]);
    else throw Error('用法: df-auth.mjs login [--config file] | logout <restish.json>');
  } catch {
    // 不将潜在含密码、Token 或原始响应的异常内容输出。
    console.error('DF 认证操作失败；请检查配置、契约、Restish 版本、机构及认证状态。');
    process.exitCode = 1;
  }
}
