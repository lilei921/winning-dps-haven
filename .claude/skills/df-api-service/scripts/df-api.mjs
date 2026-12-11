import { createCipheriv } from 'node:crypto';
import { readFile, writeFile, mkdir } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const args = process.argv.slice(2);
const command = args.shift();
function option(name) {
  const i = args.indexOf(name);
  if (i < 0) return undefined;
  if (!args[i + 1] || args[i + 1].startsWith('--')) throw Error(`${name} 缺少值`);
  return args[i + 1];
}
async function jsonFile(file) {
  return JSON.parse(await readFile(file, 'utf8'), (key, value) => {
    if (typeof value === 'number' && (!Number.isFinite(value) || (Number.isInteger(value) && !Number.isSafeInteger(value))))
      throw Error('不安全的整数：' + key + '；ID 使用契约规定的字符串，原始数值 JSON 使用 bodyFile');
    return value;
  });
}
async function sampleFile(file) { return JSON.parse(await readFile(file, 'utf8')); }
function type(value) { return value === null ? 'null' : Array.isArray(value) ? 'array' : typeof value; }
function compare(sample, actual, location = '$', errors = []) {
  // 样本不是完整契约：null 及空数组不能推断具体类型。
  if (sample === null) return errors;
  if (type(sample) !== type(actual)) { errors.push(`${location}: 期望类型 ${type(sample)}，实际 ${type(actual)}`); return errors; }
  if (Array.isArray(sample)) {
    if (sample.length) actual.forEach((v, i) => compare(sample[0], v, `${location}[${i}]`, errors));
  } else if (typeof sample === 'object') {
    for (const [k, v] of Object.entries(sample)) {
      if (!Object.hasOwn(actual, k)) errors.push(`${location}.${k}: 字段缺失`);
      else compare(v, actual[k], `${location}.${k}`, errors);
    }
  }
  return errors;
}
function check(errors) { if (errors.length) throw Error(errors.join('\n')); }
function substitute(value, config) {
  if (Array.isArray(value)) return value.map(v => substitute(v, config));
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, substitute(v, config)]));
  if (typeof value === 'string' && value.includes('${orgId}')) {
    if (config.orgId === undefined || config.orgId === null || config.orgId === '') throw Error('使用 orgId 占位符时必须配置 orgId');
    return value.replaceAll('${orgId}', String(config.orgId));
  }
  return value;
}
function urlFor(base, endpoint, query) {
  if (typeof endpoint !== 'string' || !endpoint.startsWith('/') || endpoint.startsWith('//') || endpoint.includes('\\')) throw Error('path 必须为以 / 开头的相对网关路径');
  const url = new URL(endpoint, base);
  if (url.origin !== new URL(base).origin) throw Error('接口地址必须与配置的服务同源');
  if (query != null && (typeof query !== 'object' || Array.isArray(query))) throw Error('query 必须为对象');
  for (const [key, value] of Object.entries(query || {})) {
    if (value == null) continue;
    url.searchParams.delete(key);
    for (const item of Array.isArray(value) ? value : [value]) {
      if (item == null) continue;
      if (!['string', 'number', 'boolean'].includes(typeof item)) throw Error('query.' + key + ' 必须为标量或标量数组');
      url.searchParams.append(key, String(item));
    }
  }
  return url;
}
async function send(url, method, headers, body, timeoutMs = 30000) {
  const response = await fetch(url, { method, headers, body, redirect: 'manual', signal: AbortSignal.timeout(timeoutMs) });
  return { status: response.status, headers: Object.fromEntries(response.headers), bytes: Buffer.from(await response.arrayBuffer()) };
}
function parseJson(result) { return JSON.parse(result.bytes.toString('utf8')); }
// 登录和机构查询使用已知的 DF JSON 契约。
async function request(config, method, endpoint, query, body) {
  const headers = { Accept: 'application/json', 'X-LOCALE': 'zh_CN', 'Content-Type': 'application/json' };
  const result = await send(urlFor(config.baseUrl, endpoint, query), method, headers, JSON.stringify(body));
  try { return { ...result, body: parseJson(result) }; }
  catch { throw Error('认证接口响应不是有效 JSON：HTTP ' + result.status); }
}
async function prepare(c, resolveFile) {
  const method = typeof c.method === 'string' ? c.method.toUpperCase() : '';
  const bodyKeys = ['body', 'bodyFile', 'multipart'].filter(k => Object.hasOwn(c, k));
  if (!/^[A-Z]+$/.test(method) || ['CONNECT', 'TRACE', 'TRACK'].includes(method) ||
      (['GET', 'HEAD'].includes(method) && bodyKeys.length)) throw Error('请求方法无效或 GET/HEAD 包含请求体');
  if (bodyKeys.length > 1) throw Error('body、bodyFile、multipart 只能指定一种');
  if (c.headers != null && (typeof c.headers !== 'object' || Array.isArray(c.headers))) throw Error('headers 必须为对象');
  const headers = new Headers({ Accept: '*/*', 'X-LOCALE': 'zh_CN' });
  for (const [key, value] of Object.entries(c.headers || {})) {
    if (typeof value !== 'string') throw Error('headers.' + key + ' 必须为字符串');
    if (['host', 'content-length', 'transfer-encoding'].includes(key.toLowerCase())) throw Error('传输请求头由 HTTP 客户端管理');
    if (c.auth !== 'none' && ['authorization', 'accept-system-org'].includes(key.toLowerCase())) throw Error('DF 认证和机构请求头由配置管理');
    headers.set(key, value);
  }
  let body;
  if (bodyKeys[0] === 'body') {
    body = JSON.stringify(c.body);
    if (!headers.has('content-type')) headers.set('content-type', 'application/json');
  } else if (bodyKeys[0] === 'bodyFile') {
    body = await readFile(resolveFile(c.bodyFile));
    if (!headers.has('content-type')) headers.set('content-type', 'application/json');
  } else if (bodyKeys[0] === 'multipart') {
    if (headers.has('content-type')) throw Error('multipart 的 Content-Type 和 boundary 由 HTTP 客户端生成');
    if (!c.multipart || typeof c.multipart !== 'object' || Array.isArray(c.multipart)) throw Error('multipart 必须为对象');
    body = new FormData();
    for (const [key, value] of Object.entries(c.multipart)) {
      for (const item of Array.isArray(value) ? value : [value]) {
        if (typeof item === 'string' || typeof item === 'number' || typeof item === 'boolean') body.append(key, String(item));
        else if (item && typeof item.file === 'string') {
          const file = resolveFile(item.file);
          const blob = new Blob([await readFile(file)], { type: item.contentType || 'application/octet-stream' });
          body.append(key, blob, item.filename || path.basename(file));
        } else throw Error('multipart.' + key + ' 必须为标量或文件描述对象');
      }
    }
  }
  return { method, headers, body };
}
function showResponse(result, responseType) {
  const contentType = result.headers['content-type'] || '';
  const textual = responseType === 'json' || responseType === 'text' ||
    (responseType === 'auto' && /(?:^text\/|json|xml|javascript|x-www-form-urlencoded)/i.test(contentType));
  if (textual) process.stdout.write(result.bytes);
  else console.error('响应正文：' + result.bytes.length + ' 字节；使用 --output 保存');
}
async function saveOutput(file, bytes) {
  await mkdir(path.dirname(path.resolve(file)), { recursive: true });
  await writeFile(file, bytes, { mode: 0o600 });
}
function expiry(token) {
  try { const n = JSON.parse(Buffer.from(token.split('.')[1], 'base64url').toString()).exp; return typeof n === 'number' ? n * 1000 : 0; } catch { return 0; }
}
function identity(config) {
  return { baseUrl: new URL(config.baseUrl).origin, userId: config.userId, orgId: String(config.orgId) };
}
async function saveConfig(configPath, config) {
  await writeFile(configPath, `${JSON.stringify(config, null, 2)}\n`, { encoding: 'utf8', mode: 0o600 });
}
async function login(config, configPath) {
  const password = config.passwordEnv ? process.env[config.passwordEnv] : config.password;
  if (typeof password !== 'string' || !password) throw Error('请配置 password 或有效的 passwordEnv');
  const cipher = createCipheriv('aes-256-cbc', Buffer.from('Yv+A7casjhgCl9wzpb9AHzH/N1s7faCb'), Buffer.from('5e8y6w45ju8w9jq8'));
  const encrypted = Buffer.concat([cipher.update(password, 'utf8'), cipher.final()]).toString('base64');
  const result = await request(config, 'POST', '/portalService/portal/login/userLogin', null, { userId: config.userId, orgId: String(config.orgId), password: encrypted });
  const token = result.body?.data?.portal_accessToken;
  if (result.status !== 200 || result.body?.success !== true || typeof token !== 'string' || !token) throw Error(`登录失败：HTTP ${result.status}，请检查账号、密码和机构`);
  // 记录签发时的环境和身份，避免修改配置后误用旧 token。
  config.auth = { token, ...identity(config) };
  await saveConfig(configPath, config);
  return token;
}
async function getToken(config, configPath) {
  const auth = config.auth;
  const current = identity(config);
  if (auth && typeof auth.token === 'string' && expiry(auth.token) > Date.now() + 60000 &&
      auth.baseUrl === current.baseUrl && auth.userId === current.userId && auth.orgId === current.orgId) return auth.token;
  return login(config, configPath);
}
async function main() {
  if (!['login', 'logout', 'hospitals', 'request'].includes(command)) throw Error('用法: df-api.mjs <login|logout|hospitals|request> [--config 文件] [--request 文件] [--allow-write] [--show-response] [--output 文件] [--meta-out 文件]');
  const configPath = option('--config') ?? fileURLToPath(new URL('../../../../.agents/skills/df-api-service/assets/config.json', import.meta.url));
  const config = await jsonFile(configPath).catch(error => {
    if (error.code === 'ENOENT') throw Error('配置文件不存在：' + configPath + '；请参考 assets/config.example.json 创建配置');
    throw error;
  });
  if (typeof config.baseUrl !== 'string') throw Error('配置必须包含 baseUrl');
  const base = new URL(config.baseUrl);
  if (!['http:', 'https:'].includes(base.protocol) || base.username || base.password || base.pathname !== '/' || base.search || base.hash) throw Error('baseUrl 必须是无路径和凭据的 HTTP(S) 服务地址');
  const requireUser = () => { if (typeof config.userId !== 'string' || !config.userId) throw Error('配置必须包含 userId'); };
  const requireIdentity = () => {
    requireUser();
    if (!((typeof config.orgId === 'string' && config.orgId) || Number.isSafeInteger(config.orgId))) throw Error('DF 认证配置必须包含 orgId');
    config.orgId = String(config.orgId);
  };
  if (command === 'logout') { if ('auth' in config) { delete config.auth; await saveConfig(configPath, config); } console.log('已清除配置中的 token'); return; }
  if (command === 'login') { requireIdentity(); await login(config, configPath); console.log('登录成功，token 已保存到配置文件'); return; }
  if (command === 'hospitals') {
    requireUser();
    const result = await request(config, 'POST', '/portalService/portal/login/getHospitalInfo', null, { userId: config.userId });
    if (result.status !== 200 || result.body?.success !== true || !Array.isArray(result.body.data)) throw Error('机构查询失败：HTTP ' + result.status);
    if (result.body.data.some(x => typeof x.dataId === 'number' && !Number.isSafeInteger(x.dataId))) process.stdout.write(result.bytes);
    else console.log(JSON.stringify(result.body.data.map(({ dataId, dataName }) => ({ dataId, dataName })), null, 2));
    return;
  }
  const requestPath = option('--request');
  if (!requestPath) throw Error('request 必须指定 --request');
  const c = substitute(await jsonFile(requestPath), config);
  if (!['read', 'write'].includes(c.effect)) throw Error('请求 effect 必须明确为 read 或 write');
  if (c.effect === 'write' && !args.includes('--allow-write')) throw Error('写入类请求需要 --allow-write');
  if (c.auth !== undefined && !['df', 'none'].includes(c.auth)) throw Error('auth 仅支持 df 或 none');
  if (c.auth !== 'none') requireIdentity();
  const responseType = c.responseType ?? 'auto';
  if (!['auto', 'json', 'text', 'binary'].includes(responseType)) throw Error('responseType 仅支持 auto、json、text、binary');
  const expect = c.expect ?? {};
  if (!expect || typeof expect !== 'object' || Array.isArray(expect)) throw Error('expect 必须为对象');
  if (expect.status !== undefined && (!Number.isInteger(expect.status) || expect.status < 100 || expect.status > 599)) throw Error('expect.status 必须为有效 HTTP 状态码');
  if (expect.success !== undefined && typeof expect.success !== 'boolean') throw Error('expect.success 必须为 boolean');
  if (expect.fields !== undefined && (!expect.fields || typeof expect.fields !== 'object' || Array.isArray(expect.fields) ||
      Object.values(expect.fields).some(t => !['object','array','string','number','boolean','null','undefined'].includes(t)))) throw Error('expect.fields 必须为字段路径到类型的对象');
  const jsonAssertions = !!(c.responseSample || expect.success !== undefined || expect.fields);
  if (['binary', 'text'].includes(responseType) && jsonAssertions) throw Error(responseType + ' 不支持 JSON 响应断言');
  const timeoutMs = c.timeoutMs ?? 30000;
  if (!Number.isInteger(timeoutMs) || timeoutMs <= 0 || timeoutMs > 2147483647) throw Error('timeoutMs 必须为有效的正整数');
  const url = urlFor(config.baseUrl, c.path, c.query);
  const inputs = new Set([path.resolve(configPath), path.resolve(requestPath)]);
  const resolveFile = file => {
    if (typeof file !== 'string' || !file) throw Error('文件路径必须为非空字符串');
    const target = path.resolve(path.dirname(path.resolve(requestPath)), file);
    inputs.add(target); return target;
  };
  const prepared = await prepare(c, resolveFile);
  if (c.requestSample) {
    if (c.multipart || (c.body === undefined && c.bodyFile === undefined)) throw Error('requestSample 仅支持 JSON 请求体');
    const actual = c.bodyFile !== undefined ? JSON.parse(prepared.body.toString('utf8')) : c.body;
    check(compare(await sampleFile(resolveFile(c.requestSample)), actual));
  }
  const responseSample = c.responseSample ? await sampleFile(resolveFile(c.responseSample)) : undefined;
  const output = option('--output'), metaOut = option('--meta-out');
  const outputs = [output, metaOut].filter(Boolean).map(f => path.resolve(f));
  if (outputs.some(f => inputs.has(f)) || new Set(outputs).size !== outputs.length) throw Error('输出路径不能覆盖输入文件或其他输出');
  const perform = async token => {
    const headers = new Headers(prepared.headers);
    if (token) { headers.set('Authorization', 'datafactory@' + token); headers.set('Accept-system-org', config.orgId); }
    return send(url, prepared.method, headers, prepared.body, timeoutMs);
  };
  let result = await perform(c.auth === 'none' ? undefined : await getToken(config, configPath));
  if (result.status === 401 && expect.status !== 401 && c.effect === 'read' && c.auth !== 'none') result = await perform(await login(config, configPath));

  // 原始响应先交付，再校验；JSON 断言中的解析结果不参与输出或后续请求。
  if (output) await saveOutput(output, result.bytes);
  if (metaOut) await saveOutput(metaOut, JSON.stringify({ status: result.status, headers: result.headers, byteLength: result.bytes.length }, null, 2) + '\n');
  if (args.includes('--show-response')) showResponse(result, responseType);
  console.error('HTTP ' + result.status + ' | ' + (result.headers['content-type'] || '无 Content-Type') + ' | ' + result.bytes.length + ' bytes');

  const errors = [];
  if (expect.status !== undefined ? result.status !== expect.status : result.status < 200 || result.status >= 300)
    errors.push('HTTP 状态不符：' + result.status + (expect.status === undefined ? '（期望 2xx）' : '（期望 ' + expect.status + '）'));
  if (jsonAssertions || responseType === 'json') {
    let body;
    try { body = parseJson(result); }
    catch { errors.push('响应不是有效 JSON'); }
    if (body !== undefined) {
      if (expect.success !== undefined && body?.success !== expect.success) errors.push('业务 success 与预期不符');
      for (const [field, expectedType] of Object.entries(expect.fields || {})) {
        const value = field.split('.').reduce((v, key) => v != null && Object.hasOwn(Object(v), key) ? v[key] : undefined, body);
        if (type(value) !== expectedType) errors.push(field + ': 期望类型 ' + expectedType + '，实际 ' + type(value));
      }
      if (responseSample !== undefined) compare(responseSample, body, '$', errors);
    }
  }
  check(errors);
  console.error((c.expect || c.responseSample ? 'PASS ' : 'OK ') + (c.name || c.path));
}
main().catch(error => { console.error(`FAIL: ${error.message}${error.cause?.code ? ` (${error.cause.code})` : ''}`); process.exitCode = 1; });
