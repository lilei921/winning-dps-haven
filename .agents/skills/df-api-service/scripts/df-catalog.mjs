// 从 OpenAPI 3.0.x 契约离线生成 Restish df-integration 全量命令快照（references/catalog.md），
// 并支持 --check 校验 SKILL.md 与 references/*.md 中标注的命令名及路由映射是否与契约一致。
import { spawnSync } from 'node:child_process';
import { mkdtemp, readdir, readFile, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { cleanEnv, integrationContract } from './df-auth.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const defaultSkillDir = path.resolve(here, '..');
const defaultSpec = path.resolve(here, '../references/openapi/openapi.json');
const defaultOutput = path.resolve(here, '../references/catalog.md');
const placeholderOrigin = 'https://df.example.invalid';
const HTTP_METHODS = new Set(['get', 'put', 'post', 'delete', 'options', 'head', 'patch']);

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

function validateOfflineServers(servers, label) {
  if (servers === undefined) return;
  if (!Array.isArray(servers) || !servers.length) {
    throw Error('Integration 网关路由未确认: ' + label);
  }
  for (const server of servers) {
    if (typeof server?.url !== 'string' || !server.url.trim() || /[{}\\]/.test(server.url)) {
      throw Error('Integration 网关路由未确认: ' + label);
    }
  }
}

// 离线目录生成与文档校验不发起任何网络请求，且始终绑定不可路由的 placeholderOrigin；
// 对外部契约做结构与安全预检后剥离采集环境 servers，再交由 integrationContract 执行全套路径/$ref/CLI 扩展校验。
async function loadOfflineContract(resolvedSpec, bundled, tempDir) {
  if (bundled) {
    return integrationContract(resolvedSpec, placeholderOrigin, true);
  }
  let raw;
  try {
    raw = JSON.parse(await readFile(resolvedSpec, 'utf8'));
  } catch {
    throw Error('Integration 契约无法读取');
  }
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) {
    throw Error('Integration 需要 OpenAPI 3.0.x JSON 及 paths');
  }
  validateOfflineServers(raw.servers, 'servers');
  const sanitized = { ...raw };
  delete sanitized.servers;
  if (sanitized.paths && typeof sanitized.paths === 'object' && !Array.isArray(sanitized.paths)) {
    const nextPaths = {};
    for (const [route, item] of Object.entries(sanitized.paths)) {
      if (!item || typeof item !== 'object' || Array.isArray(item)) {
        nextPaths[route] = item;
        continue;
      }
      validateOfflineServers(item.servers, route);
      const nextItem = { ...item };
      delete nextItem.servers;
      for (const [method, operation] of Object.entries(nextItem)) {
        if (!HTTP_METHODS.has(method) || !operation || typeof operation !== 'object') continue;
        validateOfflineServers(operation.servers, route);
        const { servers: _ignored, ...restOp } = operation;
        nextItem[method] = restOp;
      }
      nextPaths[route] = nextItem;
    }
    sanitized.paths = nextPaths;
  }
  const sanitizedPath = path.join(tempDir, 'offline-input.openapi.json');
  await writeFile(sanitizedPath, JSON.stringify(sanitized, null, 2) + '\n', { mode: 0o600 });
  return integrationContract(sanitizedPath, placeholderOrigin, true);
}

// 解析 Restish 顶层 df-integration --help 输出中的全部可见子命令及路由映射。
export function parseHelpCommands(helpText) {
  const commands = new Map();
  let section = 'header';
  for (const line of helpText.split(/\r?\n/)) {
    if (/^Usage:\s*$/.test(line)) {
      section = 'usage';
      continue;
    }
    if (/^Examples:\s*$/.test(line)) {
      section = 'examples';
      continue;
    }
    if (/^Flags:\s*$/.test(line)) {
      break;
    }
    if (/^\S/.test(line)) {
      section = 'group';
      continue;
    }
    if (section !== 'group') continue;
    const match = line.match(/^\s{2}([a-z0-9][a-z0-9-]*)\s+(.+?)\s*$/);
    if (!match) continue;
    const [, name, desc] = match;
    const route = desc.match(/^(GET|POST|PUT|DELETE|PATCH|OPTIONS|HEAD)\s+(\/\S+)$/);
    if (route) {
      commands.set(name, { name, method: route[1], path: route[2] });
    } else {
      commands.set(name, { name, summary: desc });
    }
  }
  return commands;
}

async function buildCatalogSnapshot({
  specFile = defaultSpec,
  bundled = path.resolve(specFile) === defaultSpec,
  run = runRestish,
  env = process.env,
} = {}) {
  const resolvedSpec = path.resolve(specFile);
  const childEnv = cleanEnv(env);
  const dir = await mkdtemp(path.join(tmpdir(), 'df-restish-catalog-'));
  const specPath = path.join(dir, 'integration.openapi.json');
  const cfgPath = path.join(dir, 'restish.json');
  const options = { cwd: dir, env: childEnv };
  try {
    const contract = await loadOfflineContract(resolvedSpec, bundled, dir);
    if (!/\bv?2\.3\.0\b/.test(run(['--version'], options))) {
      throw Error('需要官方 Restish v2.3.0');
    }
    await writeFile(specPath, JSON.stringify(contract, null, 2) + '\n', { mode: 0o600 });
    await writeFile(
      cfgPath,
      JSON.stringify(
        {
          apis: {
            'df-integration': {
              base_url: placeholderOrigin,
              spec_files: [specPath],
              profiles: { task: { base_url: placeholderOrigin } },
            },
          },
        },
        null,
        2,
      ) + '\n',
      { mode: 0o600 },
    );
    const helpText = run(
      ['--rsh-config', cfgPath, '--rsh-profile', 'task', 'df-integration', '--help'],
      options,
    ).trimEnd();
    const commands = parseHelpCommands(helpText);
    const specTitle = contract.info?.title ?? 'DF Integration';
    const specVersion = contract.info?.version ?? 'unknown';
    let opCount = 0;
    let deprecatedCount = 0;
    for (const item of Object.values(contract.paths)) {
      for (const [k, op] of Object.entries(item)) {
        if (!HTTP_METHODS.has(k)) continue;
        opCount++;
        if (op?.deprecated === true) deprecatedCount++;
      }
    }
    const commandCount = commands.size;
    const hiddenCount = Math.max(0, opCount - commandCount);
    const countSummary = hiddenCount > 0
      ? `共 ${opCount} 个 \`/api/v1/\` 操作，Restish 顶层可见 ${commandCount} 个命令；另有 ${hiddenCount} 个${deprecatedCount === hiddenCount ? ' `deprecated`' : ''}操作在顶层 \`--help\` 中隐藏`
      : `共 ${opCount} 个 \`/api/v1/\` 操作，Restish 顶层可见 ${commandCount} 个命令`;
    const sourceLabel = bundled ? '内置快照 `references/openapi/openapi.json`' : path.basename(resolvedSpec);
    const markdown = [
      '# DF Integration Restish 全量命令目录',
      '',
      `> 契约：${specTitle}（版本 \`${specVersion}\`，${countSummary}）<br>`,
      `> 来源：${sourceLabel}<br>`,
      '> 刷新方式：`node "<skill-dir>/scripts/df-catalog.mjs"`（使用外部契约时传 `--spec <openapi.json>`）<br>',
      '> 一致性校验：`node "<skill-dir>/scripts/df-catalog.mjs" --check`（核对文档标注命令与契约路由是否一致）<br>',
      '> 单命令参数详情：`restish --rsh-config "<session>" --rsh-profile task df-integration <command> --help`',
      '',
      '以下为 Restish v2.3.0 对当前 Integration 契约生成的全量顶层可见命令快照。执行调用时须经由 `df-call.mjs` 传入 `-- df-integration <command> ...`（详见 [Restish 调用方法](restish.md)）。标记 `deprecated` 的操作在顶层 `--help` 中隐藏且执行会向 `stdout` 输出弃用警告污染 JSON 响应，应走原生 HTTP；Frame 认证与数据源接口不在此列表内，分别见 [authentication.md](authentication.md) 与 [datasource.md](datasource.md)。',
      '',
      '```text',
      helpText,
      '```',
      '',
    ].join('\n');
    return {
      markdown,
      helpText,
      commands,
      opCount,
      commandCount,
      deprecatedCount,
      specVersion,
      bundled,
    };
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
}

export async function generateCatalog({
  specFile = defaultSpec,
  outputFile = defaultOutput,
  bundled = path.resolve(specFile) === defaultSpec,
  run = runRestish,
  env = process.env,
} = {}) {
  const resolvedOutput = path.resolve(outputFile);
  const snapshot = await buildCatalogSnapshot({ specFile, bundled, run, env });
  await writeFile(resolvedOutput, snapshot.markdown, 'utf8');
  return {
    outputFile: resolvedOutput,
    opCount: snapshot.opCount,
    commandCount: snapshot.commandCount,
    deprecatedCount: snapshot.deprecatedCount,
    specVersion: snapshot.specVersion,
  };
}

// 校验 SKILL.md 与 references/*.md 中写死的全部 df-integration 命令是否存在，
// 并核对功能域表中的命令在当前契约下映射的 METHOD + PATH 与表格声明完全一致。
export async function checkCatalog({
  specFile = defaultSpec,
  skillDir = defaultSkillDir,
  bundled = path.resolve(specFile) === defaultSpec,
  run = runRestish,
  env = process.env,
} = {}) {
  const resolvedSkillDir = path.resolve(skillDir);
  const snapshot = await buildCatalogSnapshot({ specFile, bundled, run, env });
  const errors = [];
  let checkedRefs = 0;
  let checkedRoutes = 0;
  let catalogSynced = null;

  if (bundled) {
    const catalogPath = path.join(resolvedSkillDir, 'references/catalog.md');
    try {
      const current = await readFile(catalogPath, 'utf8');
      catalogSynced = current === snapshot.markdown;
      if (!catalogSynced) {
        errors.push('references/catalog.md 与当前契约生成结果不一致，请运行 df-catalog.mjs 刷新');
      }
    } catch {
      catalogSynced = false;
      errors.push('缺少 references/catalog.md，请运行 df-catalog.mjs 生成');
    }
  }

  const refDir = path.join(resolvedSkillDir, 'references');
  const refFiles = (await readdir(refDir))
    .filter(name => name.endsWith('.md') && name !== 'catalog.md')
    .sort()
    .map(name => ({ rel: path.join('references', name), abs: path.join(refDir, name), isDomain: !['README.md', 'restish.md'].includes(name) }));
  const docFiles = [
    { rel: 'SKILL.md', abs: path.join(resolvedSkillDir, 'SKILL.md'), isDomain: false },
    ...refFiles,
  ];

  for (const doc of docFiles) {
    const text = await readFile(doc.abs, 'utf8');
    const prefixMatch = text.match(/已实测网关路径前缀：`([^`]+)`/);
    const gatewayPrefix = prefixMatch ? prefixMatch[1] : '';
    const lines = text.split(/\r?\n/);
    let inFence = false;

    for (let idx = 0; idx < lines.length; idx++) {
      const line = lines[idx];
      const lineNo = idx + 1;
      if (/^(?:```|~~~)/.test(line.trim())) {
        inFence = !inFence;
        continue;
      }

      // 1. 校验行内全部 df-integration <cmd> 命令引用（跳过 --help 与占位符 <...>）
      const cmdRegex = /\bdf-integration\s+([a-z0-9][a-z0-9-]*)/g;
      let m;
      while ((m = cmdRegex.exec(line)) !== null) {
        const cmd = m[1];
        checkedRefs++;
        if (!snapshot.commands.has(cmd)) {
          errors.push(`${doc.rel}:${lineNo} 引用了不存在或已隐藏的命令: df-integration ${cmd}`);
        }
      }

      // 2. 校验功能域表格行中的 Method + Path 与 Restish 实际路由精确匹配
      if (inFence || !doc.isDomain || !line.startsWith('|')) continue;
      const cells = line.split('|').slice(1, -1).map(c => c.trim());
      if (cells.length < 3) continue;
      const [methodCell, pathCell, cmdCell] = cells;
      if (!/^(GET|POST|PUT|DELETE|PATCH|OPTIONS|HEAD)$/.test(methodCell)) continue;
      const cmdMatch = cmdCell.match(/^`df-integration\s+([a-z0-9][a-z0-9-]*)(?:\s|`)/);
      if (!cmdMatch) continue;
      const cmd = cmdMatch[1];
      const entry = snapshot.commands.get(cmd);
      if (!entry) continue;
      const expectedPath = pathCell.startsWith('/') ? pathCell : gatewayPrefix + pathCell;
      if (entry.method && entry.path) {
        checkedRoutes++;
        if (entry.method !== methodCell || entry.path !== expectedPath) {
          errors.push(
            `${doc.rel}:${lineNo} 命令路由漂移: df-integration ${cmd} 在当前契约映射为 ${entry.method} ${entry.path}，但文档声明为 ${methodCell} ${expectedPath}`,
          );
        }
      }
    }
  }

  return {
    ok: errors.length === 0,
    errors,
    checkedRefs,
    checkedRoutes,
    catalogSynced,
    opCount: snapshot.opCount,
    commandCount: snapshot.commandCount,
    deprecatedCount: snapshot.deprecatedCount,
    specVersion: snapshot.specVersion,
  };
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const args = process.argv.slice(2);
    let specFile = defaultSpec;
    let outputFile = defaultOutput;
    let bundled = true;
    let checkMode = false;
    for (let i = 0; i < args.length; i++) {
      if (args[i] === '--spec' && args[i + 1]) {
        specFile = args[++i];
        bundled = false;
      } else if (args[i] === '--output' && args[i + 1]) {
        outputFile = args[++i];
      } else if (args[i] === '--check') {
        checkMode = true;
      } else {
        throw Error('用法: df-catalog.mjs [--spec <openapi.json>] [--output <catalog.md>] [--check]');
      }
    }
    if (checkMode && outputFile !== defaultOutput) {
      throw Error('用法: --check 模式不可同时指定 --output');
    }
    if (checkMode) {
      const res = await checkCatalog({ specFile, bundled });
      if (!res.ok) {
        for (const err of res.errors) console.error(err);
        process.exitCode = 1;
      } else {
        console.log(
          `校验通过：契约版本 ${res.specVersion}（${res.opCount} 个操作 / ${res.commandCount} 个顶层可见命令），已核验 ${res.checkedRefs} 处命令引用与 ${res.checkedRoutes} 条表格路由映射` +
            (res.catalogSynced === true ? '，references/catalog.md 已同步' : ''),
        );
      }
    } else {
      const res = await generateCatalog({ specFile, outputFile, bundled });
      console.log(
        `已生成 ${res.outputFile}（${res.opCount} 个操作 / ${res.commandCount} 个顶层可见命令，契约版本 ${res.specVersion}）`,
      );
    }
  } catch (error) {
    console.error(error instanceof Error ? error.message : '生成命令目录失败');
    process.exitCode = 1;
  }
}
