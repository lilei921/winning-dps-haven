import { createCipheriv } from 'node:crypto';
import { readFile, writeFile, mkdir } from 'node:fs/promises';
import path from 'node:path';

const args = process.argv.slice(2);
const command = args.shift();
function option(name) {
  const i = args.indexOf(name);
  if (i < 0) return undefined;
  if (!args[i + 1] || args[i + 1].startsWith('--')) throw Error(`${name} 缺少值`);
  return args[i + 1];
}
async function jsonFile(file) { return JSON.parse(await readFile(file, 'utf8')); }
function type(value) { return value === null ? 'null' : Array.isArray(value) ? 'array' : typeof value; }
function compare(sample, actual, location = '$', errors = []) {
  // 样本不是完整契约：null 及空数组不能推断具体类型。
  if (sample === null) return errors;
  if (type(sample) !== type(actual)) { errors.push(`${location}: 期望类型 ${type(sample)}，实际 ${type(actual)}`); return errors; }
  if (Array.isArray(sample)) {
    if (sample.length) actual.forEach((v, i) => compare(sample[0], v, `${location}[${i}]`, errors));
  } else if (typeof sample === 'object') {
    for (const [k, v] of Object.entries(sample)) {
      if (!(k in actual)) errors.push(`${location}.${k}: 字段缺失`);
      else compare(v, actual[k], `${location}.${k}`, errors);
    }
  }
  return errors;
}
function check(errors) { if (errors.length) throw Error(errors.join('\n')); }
function substitute(value, config) {
  if (Array.isArray(value)) return value.map(v => substitute(v, config));
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, substitute(v, config)]));
  return typeof value === 'string' ? value.replaceAll('${orgId}', String(config.orgId)) : value;
}
function urlFor(base, endpoint, query) {
  if (typeof endpoint !== 'string' || !endpoint.startsWith('/') || endpoint.startsWith('//') || endpoint.includes('\\')) throw Error('path 必须为以 / 开头的相对网关路径');
  const url = new URL(endpoint, base);
  if (url.origin !== new URL(base).origin) throw Error('接口地址必须与配置的服务同源');
  for (const [key, value] of Object.entries(query || {})) {
    if (value !== null && typeof value === 'object') throw Error(`query.${key} 必须为标量`);
    if (value !== null && value !== undefined) url.searchParams.set(key, String(value));
  }
  return url;
}
async function request(config, method, endpoint, query, body, token, responseType = 'json', retryOnUnauthorized = false) {
  const headers = { Accept: 'application/json', 'X-LOCALE': 'zh_CN' };
  if (body !== undefined) headers['Content-Type'] = 'application/json';
  if (token) { headers.Authorization = `datafactory@${token}`; headers['Accept-system-org'] = String(config.orgId); }
  const response = await fetch(urlFor(config.baseUrl, endpoint, query), { method, headers, body: body === undefined ? undefined : JSON.stringify(body), redirect: 'manual', signal: AbortSignal.timeout(30000) });
  // 首次只读请求遇到 401 时先重试，不依赖错误响应的格式。
  if (retryOnUnauthorized && response.status === 401) { await response.arrayBuffer(); return { status: 401 }; }
  if (responseType === 'binary') return { status: response.status, body: await response.arrayBuffer() };
  const text = await response.text();
  try { return { status: response.status, body: JSON.parse(text) }; }
  catch { throw Error(`HTTP ${response.status}：响应不是有效 JSON`); }
}
// 打印响应正文：JSON 格式化输出，二进制响应只输出长度，避免把大文件写进终端。
function printResponse(result) {
  if (result.body === undefined) { console.log(`HTTP ${result.status}：响应无正文`); return; }
  if (result.body instanceof ArrayBuffer) { console.log(`HTTP ${result.status}：二进制响应，${result.body.byteLength} 字节`); return; }
  console.log(JSON.stringify(result.body, null, 2));
}
// 保存响应正文到文件：自动创建父目录；二进制按原始字节写入，JSON 按格式化文本写入。
async function saveResponse(file, result) {
  if (result.body === undefined) return;
  const target = path.resolve(file);
  await mkdir(path.dirname(target), { recursive: true });
  if (result.body instanceof ArrayBuffer) await writeFile(target, Buffer.from(result.body));
  else await writeFile(target, `${JSON.stringify(result.body, null, 2)}\n`, 'utf8');
}
function expiry(token) {
  try { const n = JSON.parse(Buffer.from(token.split('.')[1], 'base64url').toString()).exp; return typeof n === 'number' ? n * 1000 : 0; } catch { return 0; }
}
function identity(config) {
  return { baseUrl: new URL(config.baseUrl).origin, userId: config.userId, orgId: String(config.orgId) };
}
async function saveConfig(configPath, config) {
  await writeFile(configPath, `${JSON.stringify(config, null, 2)}\n`, 'utf8');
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
  if (!['login', 'logout', 'hospitals', 'run'].includes(command)) throw Error('用法: http-test.mjs <login|logout|hospitals|run> --config 文件 [--case 文件] [--allow-write] [--show-response] [--response-out 文件]');
  const configPath = option('--config');
  if (!configPath) throw Error('必须指定 --config');
  const config = await jsonFile(configPath);
  if (!config.baseUrl || !config.userId || config.orgId === undefined || config.orgId === '') throw Error('配置必须包含 baseUrl、userId 和 orgId');
  const base = new URL(config.baseUrl);
  if (!['http:', 'https:'].includes(base.protocol) || base.username || base.password || base.pathname !== '/' || base.search || base.hash) throw Error('baseUrl 必须是无路径和凭据的 HTTP(S) 服务地址');
  if (command === 'logout') { if ('auth' in config) { delete config.auth; await saveConfig(configPath, config); } console.log('已清除配置中的 token'); return; }
  if (command === 'login') { await login(config, configPath); console.log('登录成功，token 已保存到配置文件'); return; }
  if (command === 'hospitals') {
    const result = await request(config, 'POST', '/portalService/portal/login/getHospitalInfo', null, { userId: config.userId });
    if (result.status !== 200 || result.body?.success !== true || !Array.isArray(result.body.data)) throw Error(`机构查询失败：HTTP ${result.status}`);
    console.log(JSON.stringify(result.body.data.map(({ dataId, dataName }) => ({ dataId, dataName })), null, 2)); return;
  }
  const casePath = option('--case');
  if (!casePath) throw Error('run 必须指定 --case');
  const c = substitute(await jsonFile(casePath), config);
  if (!['read', 'write'].includes(c.effect)) throw Error('用例 effect 必须明确为 read 或 write');
  if (c.effect === 'write' && !args.includes('--allow-write')) throw Error('写入类用例需要 --allow-write 和已确认的目标环境、机构与对象');
  if (!c.method || !c.path || !c.expect || !Number.isInteger(c.expect.status)) throw Error('用例必须包含 method、path 和 expect.status');
  const method = c.method.toUpperCase();
  if (!/^[A-Z]+$/.test(method) || (['GET', 'HEAD'].includes(method) && c.body !== undefined)) throw Error('请求方法无效或 GET/HEAD 包含请求体');
  if (c.responseType && !['json', 'binary'].includes(c.responseType)) throw Error('responseType 仅支持 json 或 binary');
  // 拒绝不兼容的断言，避免发出可能有副作用的业务请求。
  if (c.responseType === 'binary' && (c.responseSample || c.expect.success !== undefined || c.expect.fields)) throw Error('binary 不支持 JSON 响应断言');
  urlFor(config.baseUrl, c.path, c.query);
  const sample = async file => jsonFile(path.resolve(path.dirname(path.resolve(casePath)), file));
  if (c.requestSample) check(compare(await sample(c.requestSample), c.body));
  let token = await getToken(config, configPath);
  let result = await request(config, method, c.path, c.query, c.body, token, c.responseType, c.effect === 'read');
  if (result.status === 401 && c.effect === 'read') { token = await login(config, configPath); result = await request(config, method, c.path, c.query, c.body, token, c.responseType); }
  // 可选返回响应：--show-response 打印正文，--response-out 保存正文；断言失败时也会输出，便于排查。
  const showResponse = args.includes('--show-response');
  const responseOut = option('--response-out');
  if (showResponse) printResponse(result);
  if (responseOut) await saveResponse(responseOut, result);
  const errors = [];
  if (result.status !== c.expect.status) errors.push(`HTTP 状态：期望 ${c.expect.status}，实际 ${result.status}`);
  if (c.expect.success !== undefined && result.body?.success !== c.expect.success) errors.push('业务 success 与预期不符');
  for (const [field, expectedType] of Object.entries(c.expect.fields || {})) {
    const value = field.split('.').reduce((v, key) => v?.[key], result.body);
    if (type(value) !== expectedType) errors.push(`${field}: 期望类型 ${expectedType}，实际 ${type(value)}`);
  }
  if (c.responseSample) compare(await sample(c.responseSample), result.body, '$', errors);
  check(errors);
  console.log(`PASS ${c.name || c.path}：HTTP ${result.status}，已通过配置的检查`);
}
main().catch(error => { console.error(`FAIL: ${error.message}${error.cause?.code ? ` (${error.cause.code})` : ''}`); process.exitCode = 1; });
