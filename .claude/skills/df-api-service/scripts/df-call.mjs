// Restish 原生命令的跨平台字节传输入口，不解析请求/响应，不实现 HTTP。
import { spawnSync } from 'node:child_process';
import { openSync, closeSync, readFileSync, realpathSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { cleanEnv } from './df-auth.mjs';

const rawMethods = new Set(['get', 'post', 'put', 'patch', 'delete', 'head', 'options']);
const requestFlags = new Set(['--rsh-content-type', '--rsh-query', '--rsh-header', '--rsh-timeout', '--rsh-max-body-size']);
export function nativeCommand(config, context, nativeArgs) {
  if (!context.orgId || typeof context.orgId !== 'string') throw Error('会话缺少有效机构');
  const args = [...nativeArgs];
  let selected = config;
  if (rawMethods.has(args[0])) {
    if (!args[1]?.startsWith('/') || args[1].startsWith('//') || /[\\\s]/.test(args[1]))
      throw Error('原生 HTTP 命令需要已确认的相对网关路径');
    const url = new URL(args[1], context.origin);
    if (url.origin !== context.origin || url.hash ||
        !['/dataintegration/api/v1/', '/portalService/dfDiDatasource/'].some(prefix => url.pathname.startsWith(prefix)))
      throw Error('网关路径超出 DF 产品范围');
    if (url.searchParams.getAll('orgId').some(value => value !== context.orgId))
      throw Error('机构 Query 与会话不一致');
    args[1] = url.href;
    selected = path.join(path.dirname(config), 'gateway.json');
  } else if (args[0] !== 'df-integration' || !/^[a-zA-Z0-9][a-zA-Z0-9-]*$/.test(args[1] ?? '')) {
    throw Error('需要原生 df-integration 操作或已确认的 HTTP Method 与网关路径');
  }
  // 保留原生业务参数；不允许本次调用覆盖会话、重试、输出或路由配置。
  for (let i = 2; i < args.length; i++) {
    const arg = args[i];
    if (arg === '--' || /^-[a-zA-Z]/.test(arg)) throw Error('使用原生长参数，不覆盖 Runtime 配置');
    if (!arg.startsWith('--rsh-')) continue;
    const eq = arg.indexOf('=');
    const flag = eq < 0 ? arg : arg.slice(0, eq);
    if (!requestFlags.has(flag)) throw Error('不允许覆盖 Runtime 配置: ' + flag);
    const value = eq < 0 ? args[++i] : arg.slice(eq + 1);
    if (!value || value.startsWith('--')) throw Error('原生请求参数缺少值: ' + flag);
    if (flag === '--rsh-header') {
      const name = value.split(':', 1)[0].trim().toLowerCase();
      if (!name || ['authorization', 'accept-system-org', 'host', 'cookie', 'proxy-authorization'].includes(name))
        throw Error('不允许覆盖会话 Header');
    }
    if (flag === '--rsh-query' && value.split('=', 1)[0].toLowerCase() === 'orgid' &&
        value.slice(value.indexOf('=') + 1) !== context.orgId) throw Error('机构 Query 与会话不一致');
  }
  if (!args.some(arg => arg === '--rsh-timeout' || arg.startsWith('--rsh-timeout=')))
    args.push('--rsh-timeout', '30s');
  return ['--rsh-config', selected, '--rsh-profile', 'task', ...args,
    '--rsh-retry', '0', '--rsh-no-cache', '--rsh-no-paginate'];
}

export function executeCall(config, effect, body, output, nativeArgs, { spawn = spawnSync, env = process.env } = {}) {
  if (!['read', 'write'].includes(effect)) throw Error('按接口实际副作用声明 read 或 write；授权由任务提供');
  const cfg = realpathSync(config);
  const dir = path.dirname(cfg);
  if (path.dirname(dir) !== realpathSync(tmpdir()) || !path.basename(dir).startsWith('df-restish-') ||
      path.basename(cfg) !== 'restish.json' || !statSync(cfg).isFile())
    throw Error('需要 df-auth 生成的临时会话');
  const context = JSON.parse(readFileSync(path.join(dir, 'context.json'), 'utf8'));
  const args = nativeCommand(cfg, context, nativeArgs);
  const handles = [];
  const open = (file, flags) => { const fd = openSync(file, flags, 0o600); handles.push(fd); return fd; };
  try {
    const input = body === '-' ? 'ignore' : open(body, 'r');
    const stdout = open(output, 'wx');
    const stderr = open(output + '.stderr', 'wx');
    const result = spawn('restish', args, { shell: false, env: cleanEnv(env, context.passwordEnv),
      stdio: [input, stdout, stderr] });
    return result.status ?? 1;
  } finally { for (const fd of handles) closeSync(fd); }
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const [config, effect, body, output, separator, ...args] = process.argv.slice(2);
    if (!config || !effect || !body || !output || separator !== '--' || args.length < 2)
      throw Error('用法: df-call.mjs <restish.json> <read|write> <body-file|-> <response-file> -- <Restish 原生命令及参数>');
    process.exitCode = executeCall(config, effect, body, output, args);
  } catch (error) {
    console.error(/^(用法:|按接口|需要 df-auth|会话缺少|原生 HTTP|网关路径|机构 Query|需要原生|使用原生|不允许|原生请求)/.test(error.message) ?
      error.message : 'Restish 执行失败；检查输入、会话、私有输出路径及 stderr，结果未知时不自动重试。');
    process.exitCode = 1;
  }
}
