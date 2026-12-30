// 离线检索 BI Metric / Server OpenAPI 3.0.3 发现契约、查看单接口参数与 Schema，并验证 Restish 2.3.0 加载及全域文档一致性。
import { spawnSync } from 'node:child_process';
import { mkdtemp, readdir, readFile, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { cleanEnv, validateContract } from './bi-auth.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const defaultSkillDir = path.resolve(here, '..');
const placeholderOrigin = 'https://bi.example.invalid';
const HTTP_METHODS = new Set(['get', 'put', 'post', 'delete', 'options', 'head', 'patch']);
// 已知且在文档中显式标注的前端实测与 Swagger 声明差异（前端 GET，Swagger POST）
const KNOWN_METHOD_OVERRIDES = new Set(['GET /api/v1/screenFilter/listAllByScreen']);

function runRestish(args, options) {
  const result = spawnSync('restish', args, {
    ...options,
    shell: false,
    stdio: ['ignore', 'pipe', 'pipe'],
    timeout: 45000,
    maxBuffer: 16 * 1024 * 1024,
  });
  if (result.error?.code === 'ENOENT') throw Error('Restish 未安装或不在 PATH');
  if (result.error || result.status !== 0) {
    throw Error('Restish 执行失败（退出码: ' + (result.status ?? '未取得') + '）');
  }
  return result.stdout.toString('utf8');
}

export function normalizeRoute(rawPath) {
  const clean = String(rawPath).split('?')[0].replace(/\/+$/, '') || '/';
  return clean
    .replace(/\{[^}]+\}|<[^>]+>/g, '{}')
    .replace(/\/\d+(?=\/|$)/g, '/{}');
}

export function parseHelpCommands(helpText) {
  const commands = new Map();
  let section = 'header';
  for (const line of helpText.split(/\r?\n/)) {
    if (/^Usage:\s*$/.test(line)) { section = 'usage'; continue; }
    if (/^Examples:\s*$/.test(line)) { section = 'examples'; continue; }
    if (/^Flags:\s*$/.test(line)) break;
    if (/^\S/.test(line)) { section = 'group'; continue; }
    if (section !== 'group') continue;
    const match = line.match(/^\s{2}(\S+)\s+(.+?)\s*$/);
    if (!match) continue;
    commands.set(match[1], match[2]);
  }
  return commands;
}

export async function loadOperations(skillDir = defaultSkillDir, serviceFilter = 'all') {
  const services = serviceFilter === 'all' ? ['metric', 'server'] : [serviceFilter];
  const entries = [];
  for (const service of services) {
    if (!['metric', 'server'].includes(service)) throw Error('无效服务名: ' + service);
    const specPath = path.resolve(skillDir, 'references/openapi', `${service}.openapi.json`);
    const doc = await validateContract(specPath, placeholderOrigin, { allowPlaceholder: true });
    for (const [route, item] of Object.entries(doc.paths)) {
      for (const [method, op] of Object.entries(item)) {
        if (!HTTP_METHODS.has(method)) continue;
        const gatewayPath = route.startsWith('/api/v1/') ? '/prod-api/' + route.slice('/api/v1/'.length) : route;
        entries.push({
          service,
          method: method.toUpperCase(),
          path: route,
          gatewayPath,
          operationId: op.operationId ?? '',
          summary: op.summary ?? '',
          tags: op.tags ?? [],
          deprecated: op.deprecated === true,
        });
      }
    }
  }
  return entries;
}

export async function lookupOperations(keyword, { skillDir = defaultSkillDir, service = 'all', limit = 30 } = {}) {
  const needle = String(keyword ?? '').trim().toLowerCase();
  if (!needle) throw Error('检索关键字不能为空');
  const all = await loadOperations(skillDir, service);
  const matched = all.filter(item =>
    item.path.toLowerCase().includes(needle) ||
    item.gatewayPath.toLowerCase().includes(needle) ||
    item.operationId.toLowerCase().includes(needle) ||
    item.summary.toLowerCase().includes(needle) ||
    item.tags.some(t => t.toLowerCase().includes(needle)),
  );
  return { total: matched.length, items: matched.slice(0, limit) };
}

function summarizeSchema(doc, schema, depth = 0) {
  if (!schema || typeof schema !== 'object') return null;
  if (schema.$ref) {
    const name = schema.$ref.split('/').pop();
    const target = doc.components?.schemas?.[name];
    if (!target || depth > 1) return { ref: name };
    const req = new Set(target.required ?? []);
    const fields = Object.entries(target.properties ?? {}).map(([k, v]) => {
      let type = v.type ?? (v.$ref ? v.$ref.split('/').pop() : 'object');
      if (type === 'array' && v.items) {
        type = `array<${v.items.type ?? (v.items.$ref ? v.items.$ref.split('/').pop() : 'object')}>`;
      }
      return { name: k, type, required: req.has(k), description: (v.description ?? '').replace(/\s+/g, ' ').trim() };
    });
    return { schema: name, required: [...req], fieldCount: fields.length, fields };
  }
  if (schema.type === 'array' && schema.items) {
    return { type: 'array', items: summarizeSchema(doc, schema.items, depth + 1) };
  }
  if (schema.properties) {
    const req = new Set(schema.required ?? []);
    return {
      type: schema.type ?? 'object',
      fields: Object.entries(schema.properties).map(([k, v]) => ({
        name: k,
        type: v.type ?? (v.$ref ? v.$ref.split('/').pop() : 'object'),
        required: req.has(k),
      })),
    };
  }
  return { type: schema.type ?? 'object', format: schema.format };
}

export async function inspectOperation(service, method, rawPath, { skillDir = defaultSkillDir } = {}) {
  if (!['metric', 'server'].includes(service)) throw Error('无效服务名: ' + service);
  const m = String(method).toLowerCase();
  if (!HTTP_METHODS.has(m)) throw Error('无效 HTTP Method: ' + method);
  const specPath = path.resolve(skillDir, 'references/openapi', `${service}.openapi.json`);
  const doc = await validateContract(specPath, placeholderOrigin, { allowPlaceholder: true });
  const targetPath = rawPath.startsWith('/prod-api/') ? '/api/v1/' + rawPath.slice('/prod-api/'.length) : rawPath;
  const pathItem = doc.paths[targetPath];
  const op = pathItem?.[m];
  if (!op) throw Error(`在 ${service} 契约中未找到操作: ${m.toUpperCase()} ${targetPath}`);
  const params = [...(pathItem.parameters ?? []), ...(op.parameters ?? [])]
    .filter(p => p.in !== 'header')
    .map(p => ({
      name: p.name,
      in: p.in,
      required: p.required === true,
      type: p.schema?.type ?? 'string',
      description: (p.description ?? '').replace(/\s+/g, ' ').trim(),
    }));
  const bodyContent = op.requestBody?.content ?? {};
  const body = Object.entries(bodyContent).map(([contentType, def]) => ({
    contentType,
    required: op.requestBody?.required === true,
    schema: summarizeSchema(doc, def.schema),
  }));
  return {
    service,
    method: m.toUpperCase(),
    swaggerPath: targetPath,
    gatewayPath: targetPath.startsWith('/api/v1/') ? '/prod-api/' + targetPath.slice('/api/v1/'.length) : targetPath,
    operationId: op.operationId ?? '',
    summary: op.summary ?? '',
    tags: op.tags ?? [],
    parameters: params,
    requestBody: body,
  };
}

export async function verifyDiscovery({
  skillDir = defaultSkillDir,
  run = runRestish,
  env = process.env,
} = {}) {
  const resolvedSkillDir = path.resolve(skillDir);
  const dir = await mkdtemp(path.join(tmpdir(), 'bi-restish-check-'));
  const cfgPath = path.join(dir, 'restish.json');
  const options = { cwd: dir, env: cleanEnv(env) };
  const stats = {};
  const errors = [];

  try {
    if (!/\bv?2\.3\.0\b/.test(run(['--version'], options))) {
      throw Error('需要官方 Restish v2.3.0');
    }
    const apis = {};
    const pathSets = { metric: new Set(), server: new Set(), any: new Set() };
    const commandSets = { metric: new Set(), server: new Set() };

    for (const service of ['metric', 'server']) {
      const specPath = path.join(resolvedSkillDir, 'references/openapi', `${service}.openapi.json`);
      const doc = await validateContract(specPath, placeholderOrigin, { allowPlaceholder: true });
      let opCount = 0;
      for (const [route, item] of Object.entries(doc.paths)) {
        const nr = normalizeRoute(route);
        for (const method of Object.keys(item)) {
          if (!HTTP_METHODS.has(method)) continue;
          opCount++;
          const key = `${method.toUpperCase()} ${nr}`;
          pathSets[service].add(key);
          pathSets.any.add(key);
        }
      }
      apis[`bi-${service}`] = {
        base_url: placeholderOrigin,
        spec_files: [specPath],
        profiles: { task: { base_url: placeholderOrigin } },
      };
      stats[service] = { opCount, schemaCount: Object.keys(doc.components?.schemas ?? {}).length };
    }
    await writeFile(cfgPath, JSON.stringify({ apis }, null, 2) + '\n', { mode: 0o600 });

    for (const service of ['metric', 'server']) {
      const helpText = run(['--rsh-config', cfgPath, '--rsh-profile', 'task', `bi-${service}`, '--help'], options);
      const commands = parseHelpCommands(helpText);
      commandSets[service] = new Set(commands.keys());
      const suffixed = [...commands.keys()].filter(name => /-\d+$/.test(name)).length;
      stats[service].commandCount = commands.size;
      stats[service].suffixedCommands = suffixed;
      if (commands.size === 0) errors.push(`bi-${service} 未发现任何 Restish 命令`);
    }

    // 扫描 SKILL.md 与 references/*.md 中所有接口路径和 Restish 命令声明
    const refDir = path.join(resolvedSkillDir, 'references');
    const refFiles = (await readdir(refDir))
      .filter(name => name.endsWith('.md'))
      .sort()
      .map(name => ({ rel: path.join('references', name), abs: path.join(refDir, name) }));
    const docFiles = [
      { rel: 'SKILL.md', abs: path.join(resolvedSkillDir, 'SKILL.md') },
      ...refFiles,
    ];

    let checkedRoutes = 0;
    let checkedCommands = 0;
    for (const doc of docFiles) {
      const text = await readFile(doc.abs, 'utf8');
      const lines = text.split(/\r?\n/);
      for (let idx = 0; idx < lines.length; idx++) {
        const line = lines[idx];
        const lineNo = idx + 1;

        // 1. 校验 bi-metric / bi-server 具名命令引用（跳过占位符 <...> 与 --help）
        for (const cm of line.matchAll(/\bbi-(metric|server)\s+([a-z0-9][a-z0-9-]*)/g)) {
          const svc = cm[1];
          const cmd = cm[2];
          checkedCommands++;
          if (!commandSets[svc].has(cmd)) {
            errors.push(`${doc.rel}:${lineNo} 引用了不存在的命令: bi-${svc} ${cmd}`);
          }
        }

        // 2. 校验表格中的 | METHOD | /api/v1/... 或 /prod-api/... | 声明
        if (line.startsWith('|')) {
          const cells = line.split('|').slice(1, -1).map(c => c.trim());
          if (cells.length >= 2 && /^(GET|POST|PUT|DELETE|PATCH)$/.test(cells[0])) {
            const rawP = cells[1].replace(/^`|`$/g, '');
            if (rawP.startsWith('/api/v1/') || rawP.startsWith('/prod-api/')) {
              const apiP = rawP.startsWith('/prod-api/') ? '/api/v1/' + rawP.slice('/prod-api/'.length) : rawP;
              const key = `${cells[0]} ${normalizeRoute(apiP)}`;
              checkedRoutes++;
              const svcCell = cells[2]?.toLowerCase();
              const targetSet = (svcCell === 'metric' || svcCell === 'server') ? pathSets[svcCell] : pathSets.any;
              if (!targetSet.has(key) && !KNOWN_METHOD_OVERRIDES.has(key)) {
                errors.push(`${doc.rel}:${lineNo} 声明的接口在契约中不存在: ${cells[0]} ${rawP}`);
              }
            }
          }
          // 兼容 operations.md 的聚合行（| 对象 | Metric/Server | POST xxx；GET yyy |）
          const row = line.match(/^\|\s*[^|]+\|\s*(Metric|Server)\s*\|\s*(.+?)\s*\|$/);
          if (row) {
            const svc = row[1].toLowerCase();
            for (const om of row[2].matchAll(/\b(GET|POST|PUT|DELETE|PATCH)\s+([A-Za-z0-9_/{}-]+)/g)) {
              const key = `${om[1]} ${normalizeRoute('/api/v1/' + om[2])}`;
              checkedRoutes++;
              if (!pathSets[svc].has(key)) {
                errors.push(`${doc.rel}:${lineNo} 声明的接口在 ${row[1]} 契约中不存在: ${key}`);
              }
            }
          }
        }
      }
    }

    return { ok: errors.length === 0, errors, stats, checkedRoutes, checkedCommands };
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const args = process.argv.slice(2);
    if (args[0] === '--check' && args.length === 1) {
      const res = await verifyDiscovery();
      if (!res.ok) {
        for (const err of res.errors) console.error(err);
        process.exitCode = 1;
      } else {
        const m = res.stats.metric;
        const s = res.stats.server;
        console.log(
          `校验通过：Metric ${m.opCount} 操作 / ${m.commandCount} Restish 命令（含 ${m.suffixedCommands} 个重名后缀）、` +
            `Server ${s.opCount} 操作 / ${s.commandCount} Restish 命令（含 ${s.suffixedCommands} 个重名后缀）；` +
            `已核验 ${res.checkedRoutes} 条文档接口声明与 ${res.checkedCommands} 处 Restish 命令引用`,
        );
      }
    } else if (args[0] === 'lookup' && args[1]) {
      const keyword = args[1];
      let service = 'all';
      let limit = 30;
      for (let i = 2; i < args.length; i++) {
        if (args[i] === '--service' && args[i + 1]) service = args[++i];
        else if (args[i] === '--limit' && args[i + 1]) limit = Number(args[++i]) || 30;
        else throw Error('用法: bi-catalog.mjs lookup <keyword> [--service metric|server|all] [--limit N]');
      }
      const res = await lookupOperations(keyword, { service, limit });
      console.log(`命中 ${res.total} 个接口（展示前 ${res.items.length} 条）：`);
      for (const item of res.items) {
        console.log(`[${item.service}] ${item.method} ${item.gatewayPath}  (Swagger: ${item.path} | opId: ${item.operationId})  ${item.summary}`);
      }
    } else if (args[0] === 'inspect' && args.length === 4) {
      const info = await inspectOperation(args[1], args[2], args[3]);
      console.log(JSON.stringify(info, null, 2));
    } else {
      throw Error('用法: bi-catalog.mjs --check | lookup <keyword> [--service metric|server|all] [--limit N] | inspect <metric|server> <method> <path>');
    }
  } catch (error) {
    console.error(error instanceof Error ? error.message : 'BI 契约发现或校验失败');
    process.exitCode = 1;
  }
}
