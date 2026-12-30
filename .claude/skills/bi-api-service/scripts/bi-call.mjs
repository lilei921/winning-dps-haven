// Restish 原生命令的跨平台字节传输入口，不解析请求/响应，不实现 HTTP。
import { spawnSync } from 'node:child_process';
import { closeSync, openSync, readFileSync, realpathSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { cleanEnv } from './bi-auth.mjs';

const rawMethods = new Set(['get', 'post', 'put', 'patch', 'delete', 'head', 'options']);
const serviceApis = new Set(['bi-metric', 'bi-server']);
const aliases = { '-H': '--rsh-header', '-q': '--rsh-query', '-c': '--rsh-content-type', '-t': '--rsh-timeout' };
const requestFlags = new Set(['--rsh-content-type', '--rsh-query', '--rsh-header', '--rsh-timeout', '--rsh-max-body-size', '--rsh-ca-cert']);
const protectedHeaders = new Set(['authorization', 'plat-token', 'host', 'cookie', 'proxy-authorization']);

export function nativeCommand(config, context, nativeArgs) {
  if (!context?.origin || typeof context.origin !== 'string') throw Error('会话缺少有效 origin');
  const gatewayPrefix = context.gatewayPrefix ?? '/prod-api';
  const args = [...nativeArgs];
  let selected = config;

  if (rawMethods.has(args[0])) {
    if (!args[1]?.startsWith('/') || args[1].startsWith('//') || /[\\\s]/.test(args[1])) {
      throw Error('原生 HTTP 命令需要已确认的相对网关路径');
    }
    const url = new URL(args[1], context.origin);
    const allowedPrefix = gatewayPrefix === '/' ? '/' : gatewayPrefix + '/';
    if (
      url.origin !== context.origin ||
      url.hash ||
      !url.pathname.startsWith(allowedPrefix) ||
      /%2e|%2f|%5c|%25/i.test(url.pathname) ||
      url.pathname.split('/').some(part => part === '..' || part === '.')
    ) {
      throw Error('网关路径超出当前 BI 会话授权范围');
    }
    args[1] = url.href;
    selected = path.join(path.dirname(config), 'gateway.json');
  } else if (serviceApis.has(args[0])) {
    const registered = new Set(context.registeredServices ?? []);
    if (!registered.has(args[0])) {
      throw Error('当前会话未注册该服务契约: ' + args[0] + '（请改用原生网关路径或配置对应直连地址）');
    }
    if (!args[1] || args[1].startsWith('-') || /[\s\\]/.test(args[1])) {
      throw Error('缺少有效的 Restish 服务命令名');
    }
  } else {
    throw Error('需要已确认的原生 HTTP 网关命令（如 get/post /prod-api/...）或已注册的 bi-metric/bi-server 操作');
  }

  let hasTimeout = false;
  for (let i = 2; i < args.length; i++) {
    const arg = args[i];
    const eq = arg.indexOf('=');
    const name = eq < 0 ? arg : arg.slice(0, eq);
    const short = Object.hasOwn(aliases, name);
    const flag = short ? aliases[name] : name;

    if (arg === '--' || (/^-[a-zA-Z]/.test(arg) && !short)) {
      throw Error('不允许覆盖 Runtime 配置；短参数仅支持 -H/-q/-c/-t');
    }
    if (!flag.startsWith('--rsh-')) {
      if (flag.startsWith('--') && protectedHeaders.has(flag.slice(2).toLowerCase())) {
        throw Error('不允许覆盖会话 Header');
      }
      continue;
    }
    if (flag === '--rsh-validate' && (eq < 0 || /^(true|false)$/.test(arg.slice(eq + 1)))) continue;
    if (!requestFlags.has(flag)) throw Error('不允许覆盖 Runtime 配置: ' + flag);
    const value = eq < 0 ? args[++i] : arg.slice(eq + 1);
    if (!value || /^-/.test(value) || /[\r\n\0]/.test(value)) {
      throw Error('原生请求参数缺少或包含无效值: ' + flag);
    }
    if (flag === '--rsh-header') {
      const colon = value.indexOf(':');
      const header = value.slice(0, colon).trim().toLowerCase();
      if (colon <= 0 || !/^[!#$%&'*+.^_`|~0-9a-z-]+$/.test(header) || protectedHeaders.has(header)) {
        throw Error('不允许覆盖会话 Header');
      }
    }
    if (flag === '--rsh-query') {
      const split = value.indexOf('=');
      if (split <= 0) throw Error('原生 Query 参数无效');
    }
    if (flag === '--rsh-timeout') hasTimeout = true;
  }

  if (!hasTimeout) args.push('--rsh-timeout', '30s');
  return ['--rsh-config', selected, '--rsh-profile', 'task', ...args, '--rsh-retry', '0', '--rsh-no-cache', '--rsh-no-paginate'];
}

export function executeCall(config, body, output, nativeArgs, { spawn = spawnSync, env = process.env } = {}) {
  const cfg = realpathSync(config);
  const dir = path.dirname(cfg);
  if (
    path.dirname(dir) !== realpathSync(tmpdir()) ||
    !path.basename(dir).startsWith('bi-restish-') ||
    path.basename(cfg) !== 'restish.json' ||
    !statSync(cfg).isFile()
  ) {
    throw Error('需要 bi-auth 生成的临时会话');
  }
  const context = JSON.parse(readFileSync(path.join(dir, 'context.json'), 'utf8'));
  const args = nativeCommand(cfg, context, nativeArgs);
  const handles = [];
  const open = (file, flags) => {
    const fd = openSync(file, flags, 0o600);
    handles.push(fd);
    return fd;
  };
  try {
    const input = body === '-' ? 'ignore' : open(body, 'r');
    const stdout = open(output, 'wx');
    const stderr = open(output + '.stderr', 'wx');
    const result = spawn('restish', args, {
      shell: false,
      env: cleanEnv(env, context.secretEnvNames ?? []),
      stdio: [input, stdout, stderr],
    });
    if (result.error) {
      throw Error(result.error.code === 'ENOENT' ? 'Restish 未安装或不在 PATH' : 'Restish 子进程启动或执行失败；结果未知');
    }
    return result.status ?? 1;
  } finally {
    for (const fd of handles) closeSync(fd);
  }
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const [config, body, output, separator, ...args] = process.argv.slice(2);
    if (!config || !body || !output || separator !== '--' || args.length < 2) {
      throw Error('用法: bi-call.mjs <restish.json> <body-file|-> <response-file> -- <Restish 原生命令及参数>');
    }
    process.exitCode = executeCall(config, body, output, args);
  } catch (error) {
    const safePrefix = /^(用法:|Restish |需要 bi-auth|会话缺少|原生 HTTP|网关路径|当前会话未注册|缺少有效|需要已确认|不允许|原生请求|原生 Query)/;
    console.error(
      error instanceof Error && safePrefix.test(error.message)
        ? error.message
        : 'Restish 执行失败；检查输入、会话、私有输出路径及 stderr，结果未知时不自动重试。',
    );
    process.exitCode = 1;
  }
}
