import { constants, publicEncrypt } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { lstat, mkdtemp, readFile, realpath, rm, rmdir, stat, unlink, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const defaultConfig = path.resolve(here, '../assets/config.json');
const prefix = 'bi-restish-';
const HTTP_METHODS = new Set(['get', 'put', 'post', 'delete', 'options', 'head', 'patch']);

const json = async file => JSON.parse(await readFile(file, 'utf8'));
const save = (file, value) => writeFile(file, JSON.stringify(value, null, 2) + '\n', { mode: 0o600 });

function required(value, name) {
  if (typeof value !== 'string' || !value.trim() || /[\r\n\0]/.test(value)) {
    throw Error('无效配置: ' + name);
  }
  return value.trim();
}

function optionalString(value, name) {
  if (value === undefined || value === null || value === '') return undefined;
  return required(value, name);
}

function validateOrigin(rawUrl, name) {
  let parsed;
  try {
    parsed = new URL(required(rawUrl, name));
  } catch {
    throw Error(name + ' 必须为已授权的 HTTP(S) origin');
  }
  if (
    !['http:', 'https:'].includes(parsed.protocol) ||
    parsed.username ||
    parsed.password ||
    parsed.pathname !== '/' ||
    parsed.search ||
    parsed.hash
  ) {
    throw Error(name + ' 必须为已授权的 HTTP(S) origin');
  }
  return parsed.origin;
}

export function toPublicKeyPem(publicKey) {
  const trimmed = required(publicKey, 'publicKey');
  if (trimmed.includes('-----BEGIN PUBLIC KEY-----')) return trimmed;
  const base64 = trimmed.replace(/\s+/g, '');
  if (!base64 || /[^A-Za-z0-9+/=]/.test(base64)) throw Error('登录加密公钥无效');
  const lines = base64.match(/.{1,64}/g) ?? [];
  return ['-----BEGIN PUBLIC KEY-----', ...lines, '-----END PUBLIC KEY-----'].join('\n');
}

// 依据 BI 前端 app.js 实证实现：RSA-OAEP + SHA-256（含 MGF1-SHA256），每次登录实时取钥，不内置密钥。
export function encryptLoginPassword(password, publicKey) {
  if (typeof password !== 'string' || !password) throw Error('密码不能为空');
  const pem = toPublicKeyPem(publicKey);
  try {
    return publicEncrypt(
      { key: pem, padding: constants.RSA_PKCS1_OAEP_PADDING, oaepHash: 'sha256' },
      Buffer.from(password, 'utf8'),
    ).toString('base64');
  } catch {
    throw Error('登录密码 RSA-OAEP-SHA256 加密失败');
  }
}

export function cleanEnv(env, secretEnvNames = []) {
  const blocked = new Set(secretEnvNames.filter(Boolean).map(name => name.toUpperCase()));
  return Object.fromEntries(
    Object.entries(env).filter(([key]) => {
      const upper = key.toUpperCase();
      return !blocked.has(upper) && !upper.startsWith('RSH_');
    }),
  );
}

export async function validateContract(file, expectedOrigin, { allowPlaceholder = false } = {}) {
  let source;
  try {
    source = await json(file);
  } catch {
    throw Error('BI 契约无法读取');
  }
  if (!/^3\.0\./.test(source?.openapi ?? '') || !source.paths || typeof source.paths !== 'object' || Array.isArray(source.paths)) {
    throw Error('BI 契约需要 OpenAPI 3.0.x JSON 及 paths');
  }
  function checkServers(servers, label) {
    if (servers === undefined) return;
    if (!Array.isArray(servers) || !servers.length) throw Error('BI 契约 servers 无效: ' + label);
    for (const server of servers) {
      if (typeof server?.url !== 'string' || !server.url.trim() || /[{}\\]/.test(server.url)) {
        throw Error('BI 契约 servers 未确认: ' + label);
      }
      if (allowPlaceholder && server.url === 'http://127.0.0.1:1') continue;
      const resolved = new URL(server.url, expectedOrigin);
      if (resolved.origin !== expectedOrigin || resolved.search || resolved.hash) {
        throw Error('BI 契约 servers 超出已授权 origin: ' + label);
      }
    }
  }
  checkServers(source.servers, 'servers');
  let opCount = 0;
  for (const [route, item] of Object.entries(source.paths)) {
    if (!route.startsWith('/') || item?.$ref || /[\\?#]/.test(route) || /%2e|%2f|%5c|%25/i.test(route) ||
        route.split('/').some(part => part === '..' || part === '.')) {
      throw Error('BI 契约路径未确认: ' + route);
    }
    if (item?.servers !== undefined) checkServers(item.servers, route);
    for (const [method, operation] of Object.entries(item ?? {})) {
      if (!HTTP_METHODS.has(method)) continue;
      if (operation?.servers !== undefined) checkServers(operation.servers, route);
      opCount++;
    }
  }
  if (!opCount) throw Error('BI 契约缺少有效操作');
  function checkRefs(value) {
    if (!value || typeof value !== 'object') return;
    for (const [key, val] of Object.entries(value)) {
      if (key === '$ref' && (typeof val !== 'string' || !val.startsWith('#/'))) {
        throw Error('BI 契约包含外部引用');
      }
      if (/^x-(?:cli|restish)(?:-|$)/i.test(key)) {
        throw Error('BI 契约包含未经确认的 CLI 扩展');
      }
      checkRefs(val);
    }
  }
  checkRefs(source);
  return source;
}

function runRestish(args, options) {
  const result = spawnSync('restish', args, {
    ...options,
    shell: false,
    stdio: [options.input !== undefined ? 'pipe' : 'ignore', 'pipe', 'pipe'],
    timeout: 45000,
    maxBuffer: 16 * 1024 * 1024,
  });
  if (result.error?.code === 'ENOENT') throw Error('Restish 未安装或不在 PATH');
  if (result.error?.code === 'ETIMEDOUT') throw Error('Restish 调用超时；结果未知，不自动重试');
  if (result.error || result.status !== 0) {
    throw Error('Restish 调用失败（退出码: ' + (result.status ?? '未取得') + '）');
  }
  return result.stdout;
}

function parseBusinessResponse(bytes, label) {
  let payload;
  try {
    payload = JSON.parse(bytes.toString('utf8'));
  } catch {
    throw Error(label + ' 响应不是有效 JSON');
  }
  if (payload?.success !== true) {
    const code = payload?.errorDetail?.code;
    throw Error(label + ' 业务失败' + (code ? '（code: ' + code + '）' : ''));
  }
  return payload.data;
}

function ensureRestishVersion(run, options) {
  const out = run(['--version'], options).toString('utf8');
  if (!/\bv?2\.3\.0\b/.test(out)) throw Error('需要官方 Restish v2.3.0');
}

export function normalizeAccessToken(rawToken) {
  let token = required(rawToken, 'accessToken').replace(/^Bearer\s+/i, '');
  // 兼容 WiNEX BI 浏览器会话 Cookie（如 WiNEX_BI_SESSION_15004）中的 v1.<base64(jwt)> 封装格式
  if (/^v\d+\.[A-Za-z0-9+/=_-]+$/.test(token)) {
    const encoded = token.replace(/^v\d+\./, '').replace(/-/g, '+').replace(/_/g, '/');
    const decoded = Buffer.from(encoded, 'base64').toString('utf8').trim();
    if (/^eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$/.test(decoded)) {
      token = decoded;
    }
  }
  if (!token || /\s/.test(token)) throw Error('无效配置: accessToken');
  return token;
}

function buildAuthHeaders(accessToken, platToken, locale = 'zh_CN') {
  const token = normalizeAccessToken(accessToken);
  const headers = ['Authorization: Bearer ' + token, 'X-LOCALE: ' + required(locale, 'locale')];
  if (platToken) headers.push('plat-token: ' + required(platToken, 'platToken'));
  return headers;
}

// Restish 2.3.0 会把 OpenAPI 中声明的 7 个 securitySchemes（含 W-FLOW/X-DEBUG 等非鉴权头）视作必填 credential bindings；
// 真实会话头已由 profiles.task.headers 统一注入，因此生成临时运行时契约时剥离顶层与操作级 security 声明。
function stripSwaggerSecurity(spec, targetOrigin) {
  const next = { ...spec, servers: [{ url: targetOrigin }] };
  delete next.security;
  if (next.components && typeof next.components === 'object') {
    const { securitySchemes: _ignored, ...restComponents } = next.components;
    next.components = restComponents;
  }
  const nextPaths = {};
  for (const [route, item] of Object.entries(spec.paths)) {
    const nextItem = { ...item };
    for (const method of Object.keys(nextItem)) {
      if (!HTTP_METHODS.has(method) || !nextItem[method] || typeof nextItem[method] !== 'object') continue;
      const { security: _opSec, ...restOp } = nextItem[method];
      nextItem[method] = restOp;
    }
    nextPaths[route] = nextItem;
  }
  next.paths = nextPaths;
  return next;
}

async function prepareRuntimeSession({
  origin,
  gatewayPrefix,
  metricOrigin,
  serverOrigin,
  metricSpec,
  serverSpec,
  headers,
  orgId,
  secretEnvNames,
}) {
  const session = await mkdtemp(path.join(tmpdir(), prefix));
  const restishConfig = path.join(session, 'restish.json');
  const gatewayConfig = path.join(session, 'gateway.json');
  const apis = {};
  const registeredServices = [];

  try {
    if (metricOrigin) {
      const src = metricSpec ?? path.resolve(here, '../references/openapi/metric.openapi.json');
      const spec = await validateContract(src, metricOrigin, { allowPlaceholder: !metricSpec });
      const target = path.join(session, 'metric.openapi.json');
      await save(target, stripSwaggerSecurity(spec, metricOrigin));
      apis['bi-metric'] = {
        base_url: metricOrigin,
        spec_files: [target],
        profiles: { task: { base_url: metricOrigin, headers } },
      };
      registeredServices.push('bi-metric');
    }
    if (serverOrigin) {
      const src = serverSpec ?? path.resolve(here, '../references/openapi/server.openapi.json');
      const spec = await validateContract(src, serverOrigin, { allowPlaceholder: !serverSpec });
      const target = path.join(session, 'server.openapi.json');
      await save(target, stripSwaggerSecurity(spec, serverOrigin));
      apis['bi-server'] = {
        base_url: serverOrigin,
        spec_files: [target],
        profiles: { task: { base_url: serverOrigin, headers } },
      };
      registeredServices.push('bi-server');
    }
    if (!registeredServices.length) {
      apis['bi-gateway'] = {
        base_url: origin,
        profiles: { task: { base_url: origin, headers } },
      };
    }
    await save(restishConfig, { apis });
    await save(gatewayConfig, {
      apis: {
        'bi-gateway': {
          base_url: origin,
          profiles: { task: { base_url: origin, headers } },
        },
      },
    });
    await save(path.join(session, 'context.json'), {
      origin,
      gatewayPrefix,
      orgId: orgId ?? null,
      registeredServices,
      metricOrigin: metricOrigin ?? null,
      serverOrigin: serverOrigin ?? null,
      secretEnvNames: secretEnvNames.filter(Boolean),
    });
    return restishConfig;
  } catch (error) {
    await rm(session, { recursive: true, force: true });
    throw error;
  }
}

function normalizeGatewayPrefix(raw) {
  const value = raw === undefined ? '/prod-api' : required(raw, 'gatewayPrefix');
  if (!value.startsWith('/') || value.startsWith('//') || /[\\\s?#]/.test(value)) {
    throw Error('无效配置: gatewayPrefix');
  }
  return value.replace(/\/+$/, '') || '/';
}

async function loadTaskConfig(configFile) {
  const configPath = path.resolve(configFile);
  let config;
  try {
    config = await json(configPath);
  } catch {
    throw Error('无法读取任务配置');
  }
  const origin = validateOrigin(config.baseUrl, 'baseUrl');
  const gatewayPrefix = normalizeGatewayPrefix(config.gatewayPrefix);
  const metricOrigin = config.metricBaseUrl ? validateOrigin(config.metricBaseUrl, 'metricBaseUrl') : undefined;
  const serverOrigin = config.serverBaseUrl ? validateOrigin(config.serverBaseUrl, 'serverBaseUrl') : undefined;
  const resolveSpec = raw => (raw ? path.resolve(path.dirname(configPath), required(raw, 'spec')) : undefined);
  return {
    configPath,
    config,
    origin,
    gatewayPrefix,
    metricOrigin,
    serverOrigin,
    metricSpec: resolveSpec(config.metricSpec),
    serverSpec: resolveSpec(config.serverSpec),
    locale: optionalString(config.locale, 'locale') ?? 'zh_CN',
  };
}

// 公开接口查询用户可登录机构列表，不创建持久化会话。
export async function orgs(configFile = defaultConfig, { run = runRestish, env = process.env } = {}) {
  const { config, origin, gatewayPrefix } = await loadTaskConfig(configFile);
  const username = required(config.username, 'username');
  const session = await mkdtemp(path.join(tmpdir(), prefix));
  const pubConfig = path.join(session, 'public.json');
  const options = { cwd: session, env: cleanEnv(env) };
  try {
    ensureRestishVersion(run, options);
    await save(pubConfig, {
      apis: { 'bi-public': { base_url: origin, profiles: { task: { base_url: origin } } } },
    });
    const url = `${origin}${gatewayPrefix}/auth/getUserOrgList?userName=${encodeURIComponent(username)}`;
    const bytes = run(
      ['--rsh-config', pubConfig, '--rsh-profile', 'task', 'get', url, '--rsh-retry', '0', '--rsh-no-cache', '--rsh-no-paginate', '--rsh-timeout', '30s'],
      options,
    );
    const list = parseBusinessResponse(bytes, '机构查询');
    if (!Array.isArray(list)) throw Error('机构查询 响应不是机构数组');
    return bytes;
  } finally {
    await rm(session, { recursive: true, force: true });
  }
}

// 从环境变量（默认 BI_ACCESS_TOKEN）注入已通过浏览器/正规认证获取的临时会话令牌，建立隔离 Restish 会话。
export async function sessionFromToken(configFile = defaultConfig, { run = runRestish, env = process.env } = {}) {
  const { config, origin, gatewayPrefix, metricOrigin, serverOrigin, metricSpec, serverSpec, locale } = await loadTaskConfig(configFile);
  const tokenEnv = optionalString(config.tokenEnv, 'tokenEnv') ?? 'BI_ACCESS_TOKEN';
  const platTokenEnv = optionalString(config.platTokenEnv, 'platTokenEnv') ?? 'BI_PLAT_TOKEN';
  const accessToken = env[tokenEnv];
  if (typeof accessToken !== 'string' || !accessToken.trim()) {
    throw Error('缺少令牌环境变量: ' + tokenEnv);
  }
  const platToken = optionalString(env[platTokenEnv], platTokenEnv);
  const orgId = optionalString(config.orgId, 'orgId');
  const secretEnvNames = [tokenEnv, platTokenEnv, optionalString(config.passwordEnv, 'passwordEnv')];
  const headers = buildAuthHeaders(accessToken, platToken, locale);
  ensureRestishVersion(run, { env: cleanEnv(env, secretEnvNames) });
  return prepareRuntimeSession({
    origin,
    gatewayPrefix,
    metricOrigin,
    serverOrigin,
    metricSpec,
    serverSpec,
    headers,
    orgId,
    secretEnvNames,
  });
}

// RSA-OAEP-SHA256 登录（仅适用于免图形验证码环境或调用方显式提供 code + uuid）。
export async function login(
  configFile = defaultConfig,
  { run = runRestish, env = process.env, captchaCode, captchaUuid } = {},
) {
  const { config, origin, gatewayPrefix, metricOrigin, serverOrigin, metricSpec, serverSpec, locale } = await loadTaskConfig(configFile);
  const username = required(config.username, 'username');
  const orgId = optionalString(config.orgId, 'orgId');
  const passwordEnv = optionalString(config.passwordEnv, 'passwordEnv') ?? 'BI_PASSWORD';
  const password = env[passwordEnv];
  if (typeof password !== 'string' || !password) {
    throw Error('缺少密码环境变量: ' + passwordEnv);
  }
  const secretEnvNames = [passwordEnv, optionalString(config.tokenEnv, 'tokenEnv'), optionalString(config.platTokenEnv, 'platTokenEnv')];
  const childEnv = cleanEnv(env, secretEnvNames);
  const probeDir = await mkdtemp(path.join(tmpdir(), prefix));
  const pubConfig = path.join(probeDir, 'public.json');
  const options = { cwd: probeDir, env: childEnv };

  let accessToken;
  let platToken;
  let resolvedOrgId = orgId;
  try {
    ensureRestishVersion(run, options);
    await save(pubConfig, {
      apis: { 'bi-public': { base_url: origin, profiles: { task: { base_url: origin } } } },
    });

    const orgUrl = `${origin}${gatewayPrefix}/auth/getUserOrgList?userName=${encodeURIComponent(username)}`;
    const orgList = parseBusinessResponse(
      run(['--rsh-config', pubConfig, '--rsh-profile', 'task', 'get', orgUrl, '--rsh-retry', '0', '--rsh-no-cache', '--rsh-no-paginate', '--rsh-timeout', '30s'], options),
      '机构查询',
    );
    if (!Array.isArray(orgList) || !orgList.length) throw Error('机构查询 未返回可用机构');
    let matchedOrg;
    if (orgId) {
      const matches = orgList.filter(item => String(item?.orgid ?? '') === orgId);
      if (matches.length !== 1) throw Error('当前机构未唯一匹配（机构 ID 必须为字符串）');
      matchedOrg = matches[0];
    } else if (orgList.length === 1) {
      matchedOrg = orgList[0];
      resolvedOrgId = String(matchedOrg.orgid);
    } else {
      throw Error('账号存在多个机构，必须在配置中指定 orgId');
    }

    const keyUrl = `${origin}${gatewayPrefix}/auth/password-key`;
    const keyData = parseBusinessResponse(
      run(['--rsh-config', pubConfig, '--rsh-profile', 'task', 'get', keyUrl, '--rsh-retry', '0', '--rsh-no-cache', '--rsh-no-paginate', '--rsh-timeout', '30s'], options),
      '公钥获取',
    );
    const keyId = required(keyData?.keyId, 'keyId');
    const encryptedPassword = encryptLoginPassword(password, keyData?.publicKey);

    const loginBody = {
      username,
      password: encryptedPassword,
      keyId,
      orgId: String(matchedOrg.orgid),
      isManagerOrgFlag: Number(matchedOrg.isManagementAuthority ?? 0),
    };
    if (captchaCode !== undefined || captchaUuid !== undefined) {
      loginBody.code = required(captchaCode, 'captchaCode');
      loginBody.uuid = required(captchaUuid, 'captchaUuid');
    }

    const loginUrl = `${origin}${gatewayPrefix}/auth/loginRsa`;
    const loginData = parseBusinessResponse(
      run(
        ['--rsh-config', pubConfig, '--rsh-profile', 'task', 'post', loginUrl, '--rsh-content-type', 'application/json', '--rsh-retry', '0', '--rsh-no-cache', '--rsh-no-paginate', '--rsh-timeout', '30s'],
        { ...options, input: Buffer.from(JSON.stringify(loginBody), 'utf8') },
      ),
      '登录',
    );
    accessToken = required(loginData?.access_token, 'access_token');
    platToken = optionalString(loginData?.plat_token, 'plat_token');
  } finally {
    await rm(probeDir, { recursive: true, force: true });
  }

  const headers = buildAuthHeaders(accessToken, platToken, locale);
  return prepareRuntimeSession({
    origin,
    gatewayPrefix,
    metricOrigin,
    serverOrigin,
    metricSpec,
    serverSpec,
    headers,
    orgId: resolvedOrgId,
    secretEnvNames,
  });
}

export async function verifySession(configFile, { run = runRestish, env = process.env } = {}) {
  const root = await realpath(tmpdir());
  const file = await realpath(path.resolve(configFile));
  const dir = path.dirname(file);
  if (
    path.dirname(dir) !== root ||
    !path.basename(dir).startsWith(prefix) ||
    path.basename(file) !== 'restish.json' ||
    !(await stat(file)).isFile()
  ) {
    throw Error('不是有效的 BI 临时会话配置');
  }
  const context = await json(path.join(dir, 'context.json'));
  const gatewayCfg = path.join(dir, 'gateway.json');
  const options = { cwd: dir, env: cleanEnv(env, context.secretEnvNames ?? []) };
  ensureRestishVersion(run, options);
  const url = `${context.origin}${context.gatewayPrefix}/auth/getUserByToken`;
  const bytes = run(
    ['--rsh-config', gatewayCfg, '--rsh-profile', 'task', 'get', url, '--rsh-retry', '0', '--rsh-no-cache', '--rsh-no-paginate', '--rsh-timeout', '20s'],
    options,
  );
  const data = parseBusinessResponse(bytes, '会话校验');
  const userInfo = data?.userInfo ?? data ?? {};
  let raw;
  try { raw = JSON.parse(bytes.toString('utf8')); } catch { raw = {}; }
  return {
    authenticated: true,
    origin: context.origin,
    gatewayPrefix: context.gatewayPrefix,
    hostport: raw.hostport ?? null,
    userName: userInfo.userName ?? userInfo.username ?? null,
    orgId: userInfo.orgId ?? data?.orgId ?? context.orgId ?? null,
    orgName: userInfo.orgName ?? data?.orgName ?? null,
    registeredServices: context.registeredServices ?? [],
  };
}

export async function logout(configFile, { remote = false, run = runRestish, env = process.env } = {}) {
  const root = await realpath(tmpdir());
  const file = await realpath(path.resolve(configFile));
  const dir = path.dirname(file);
  if (
    path.dirname(dir) !== root ||
    !path.basename(dir).startsWith(prefix) ||
    path.basename(file) !== 'restish.json' ||
    !(await stat(file)).isFile()
  ) {
    throw Error('不是有效的 BI 临时会话配置');
  }
  if (remote) {
    const context = await json(path.join(dir, 'context.json'));
    const gatewayCfg = path.join(dir, 'gateway.json');
    const url = `${context.origin}${context.gatewayPrefix}/auth/logout`;
    run(
      ['--rsh-config', gatewayCfg, '--rsh-profile', 'task', 'post', url, '--rsh-content-type', 'application/json', '--rsh-retry', '0', '--rsh-no-cache', '--rsh-no-paginate', '--rsh-timeout', '15s'],
      { cwd: dir, env: cleanEnv(env, context.secretEnvNames ?? []), input: Buffer.from('{}', 'utf8') },
    );
  }
  await unlink(file);
  for (const name of ['context.json', 'gateway.json', 'metric.openapi.json', 'server.openapi.json', 'public.json']) {
    await rm(path.join(dir, name), { force: true });
  }
  const cacheDir = path.join(dir, 'cache');
  const cacheInfo = await lstat(cacheDir).catch(() => null);
  if (cacheInfo?.isDirectory()) await rm(cacheDir, { recursive: true, force: true });
  await rmdir(dir).catch(error => {
    if (error.code !== 'ENOTEMPTY') throw error;
  });
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const [command, ...rest] = process.argv.slice(2);
    let configFile = defaultConfig;
    let captchaCode;
    let captchaUuid;
    let remote = false;
    let targetSession;

    if (command === 'verify') {
      if (rest.length !== 1) throw Error('用法: bi-auth.mjs verify <restish.json>');
      console.log(JSON.stringify(await verifySession(rest[0]), null, 2));
    } else if (command === 'logout') {
      for (const arg of rest) {
        if (arg === '--remote') remote = true;
        else if (!targetSession) targetSession = arg;
        else throw Error('用法: bi-auth.mjs logout <restish.json> [--remote]');
      }
      if (!targetSession) throw Error('用法: bi-auth.mjs logout <restish.json> [--remote]');
      await logout(targetSession, { remote });
    } else if (['orgs', 'session', 'login'].includes(command)) {
      for (let i = 0; i < rest.length; i++) {
        if (rest[i] === '--config' && rest[i + 1]) configFile = rest[++i];
        else if (command === 'login' && rest[i] === '--code' && rest[i + 1]) captchaCode = rest[++i];
        else if (command === 'login' && rest[i] === '--uuid' && rest[i + 1]) captchaUuid = rest[++i];
        else throw Error('用法: bi-auth.mjs orgs|session|login [--config file] [--code c --uuid u] | verify <restish.json> | logout <restish.json> [--remote]');
      }
      if (command === 'orgs') process.stdout.write(await orgs(configFile));
      else if (command === 'session') console.log(await sessionFromToken(configFile));
      else console.log(await login(configFile, { captchaCode, captchaUuid }));
    } else {
      throw Error('用法: bi-auth.mjs orgs|session|login [--config file] | verify <restish.json> | logout <restish.json> [--remote]');
    }
  } catch (error) {
    const safePrefix = /^(无效配置: |无法读取任务配置$|baseUrl |metricBaseUrl |serverBaseUrl |缺少密码环境变量|缺少令牌环境变量|登录加密公钥无效$|登录密码 |密码不能为空$|BI 契约|Restish |需要官方 Restish|机构查询 |账号存在多个机构|当前机构未唯一匹配|公钥获取 |登录 |会话校验 |不是有效的 BI 临时会话配置$|用法: )/;
    console.error(error instanceof Error && safePrefix.test(error.message) ? error.message : 'BI 认证操作失败；检查本机配置、环境变量及文件权限。');
    process.exitCode = 1;
  }
}
