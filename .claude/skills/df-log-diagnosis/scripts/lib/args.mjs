/**
 * args.mjs
 * 严格的 CLI 参数白名单解析、枚举与数值校验，以及本地时区时间窗口工具。
 */

export const VALID_COMMANDS = new Set(['orgs', 'patrol', 'job', 'instance']);

const COMMON_VALUE_FLAGS = new Set([
  'df-api-dir',
  'config',
  'org',
  'org-id',
  'out',
  'max-tasks',
  'context-lines',
  'max-log-pages',
  'stall-minutes',
]);

const COMMON_BOOL_FLAGS = new Set([
  'help',
  'use-default-org',
  'no-config-snapshot',
  'verbose',
]);

const COMMAND_VALUE_FLAGS = {
  orgs: new Set(['df-api-dir', 'config', 'out']),
  patrol: new Set([
    ...COMMON_VALUE_FLAGS,
    'mode',
    'limit',
    'top',
    'since',
    'until',
    'hours',
    'max-pages',
  ]),
  job: new Set([
    ...COMMON_VALUE_FLAGS,
    'name',
    'schedule-id',
    'execution-mode',
    'history',
    'inspect-latest',
    'since',
    'until',
    'hours',
    'max-pages',
  ]),
  instance: new Set([
    ...COMMON_VALUE_FLAGS,
    'task-id',
    'process-id',
    'scan-limit',
    'max-pages',
  ]),
};

const COMMAND_BOOL_FLAGS = {
  orgs: new Set(['help']),
  patrol: new Set([...COMMON_BOOL_FLAGS, 'include-recovered']),
  job: new Set([...COMMON_BOOL_FLAGS]),
  instance: new Set([...COMMON_BOOL_FLAGS]),
};

export function printUsage() {
  console.error(`用法:
  node df-log-inspect.mjs orgs [选项]
  node df-log-inspect.mjs patrol --org <机构名或ID> [选项]
  node df-log-inspect.mjs job --org <机构名或ID> (--name <名称或关键词> | --schedule-id <调度作业ID>) [选项]
  node df-log-inspect.mjs instance --org <机构名或ID> (--task-id <任务实例ID> | --process-id <流程实例ID>) [选项]

通用选项:
  --df-api-dir <dir>              df-api-service 目录路径（默认自动向上查找）
  --config <file>                 指定 df-api-service 基础配置文件（默认 assets/config.json）
  --org <名称或ID>                目标机构名称或 ID（必传；动态临时登录，不改动原 config.json）
  --org-id <id>                   --org 的别名，按机构 ID 指定
  --use-default-org               显式复用配置文件中的默认机构（未传 --org 时默认阻断并列出可选机构）
  --out <file>                    新建私有文件（0600，拒绝覆盖），stdout 返回摘要、查询范围及路径
  --verbose                       输出全量 failedTaskDetails 明细（默认仅输出聚簇后的 errorClusters 与 summary）
  --max-tasks <n>                 单个流程/流作业最多下钻提取多少个异常子任务（默认 15）
  --context-lines <n>             无异常标记或 EngineJobResult: null 时前文回溯行数（默认 30）
  --max-log-pages <n>             单任务 readLog 顺翻最大页数（每页 1000 行，默认 20；超长日志自动回捞末尾）
  --no-config-snapshot            关闭 taskParams 配置快照联动（默认开启）

时间窗口选项（适用于 patrol / job）:
  --since <YYYY-MM-DD[ HH:mm:ss]> 起始时间（本地时间，含边界）
  --until <YYYY-MM-DD[ HH:mm:ss]> 结束时间（本地时间，含边界）
  --hours <n>                     快捷时间窗：最近 N 小时（等价于设置 --since）
  --max-pages <n>                 每次分页查询的页数上限（每页最多 50 条，默认 10）

patrol 选项:
  --mode <batch|stream|both>      巡检范围（默认 batch）
  --limit <n>                     未指定时间窗口时的记录上限（默认 30）
  --top <n>                       最多下钻分析多少个去重后的异常作业（默认 5）
  --include-recovered             对已自愈（最新 SUCCESS）的异常作业也执行下钻（传 --until 历史复盘时默认开启）
  --stall-minutes <n>             自定义调度停摆判定阈值（分钟；默认基于样本运行间隔中位数自适应判定）

job 选项:
  --name <str>                    作业名称或关键词
  --schedule-id <id>              调度作业 ID（精确指定；自动调 getScheduleJob 补全元信息与模式）
  --execution-mode <BATCH|STREAMING>  重名或查实时流作业时按执行模式过滤
  --history <n>                   拉取该作业近 N 次运行历史（默认 10）
  --inspect-latest <n>            下钻分析最新 N 次失败实例（默认 1）

instance 选项:
  --task-id <id>                  直接读取指定任务实例 ID 的日志
  --process-id <id>               按流程实例 ID 下钻失败子任务（从近期 batchJobPage 定位）
  --scan-limit <n>                --process-id 查找范围条数（默认 100）
`);
}

function parsePositiveInt(val, flag) {
  if (!/^\d+$/.test(String(val))) {
    throw new Error(`参数 --${flag} 必须为正整数，收到: ${val}`);
  }
  const n = Number(val);
  if (!Number.isSafeInteger(n) || n <= 0) {
    throw new Error(`参数 --${flag} 必须为正整数，收到: ${val}`);
  }
  return n;
}

function parsePositiveNumber(val, flag) {
  const n = Number(val);
  if (!Number.isFinite(n) || n <= 0) {
    throw new Error(`参数 --${flag} 必须为大于 0 的数值，收到: ${val}`);
  }
  return n;
}

export function parseArgs(argv) {
  if (!argv.length || argv[0] === '-h' || argv[0] === '--help') {
    return { command: null, opts: { help: true } };
  }
  const [command, ...rest] = argv;
  if (!VALID_COMMANDS.has(command)) {
    throw new Error(`未知子命令: ${command}（可选: orgs | patrol | job | instance）`);
  }

  const allowedValue = COMMAND_VALUE_FLAGS[command];
  const allowedBool = COMMAND_BOOL_FLAGS[command];
  const opts = {};

  for (let i = 0; i < rest.length; i++) {
    const token = rest[i];
    if (token === '-h' || token === '--help') {
      opts.help = true;
      continue;
    }
    if (!token.startsWith('--')) {
      throw new Error(`未知位置参数: ${token}`);
    }
    const eqIdx = token.indexOf('=');
    const key = eqIdx >= 0 ? token.slice(2, eqIdx) : token.slice(2);
    const inlineVal = eqIdx >= 0 ? token.slice(eqIdx + 1) : null;

    if (allowedBool.has(key)) {
      if (inlineVal !== null) {
        if (!['true', 'false'].includes(inlineVal)) {
          throw new Error(`布尔选项 --${key} 仅支持 true/false，收到: ${inlineVal}`);
        }
        opts[key] = inlineVal === 'true';
      } else {
        opts[key] = true;
      }
      continue;
    }

    if (!allowedValue.has(key)) {
      throw new Error(`子命令 ${command} 不支持参数 --${key}（请检查拼写或运行 --help）`);
    }

    let val;
    if (inlineVal !== null) {
      val = inlineVal;
    } else {
      const next = rest[i + 1];
      if (next === undefined || next.startsWith('--')) {
        throw new Error(`参数 --${key} 缺少取值`);
      }
      val = next;
      i++;
    }
    if (!String(val).trim()) {
      throw new Error(`参数 --${key} 不能为空`);
    }
    opts[key] = val;
  }

  if (opts.help) return { command, opts };

  if ([opts.org, opts['org-id'], opts['use-default-org']].filter(Boolean).length > 1)
    throw new Error('机构参数冲突，请只指定一个机构入口');
  if (command === 'job' && Boolean(opts.name) === Boolean(opts['schedule-id']))
    throw new Error('请指定 --name 或 --schedule-id 其中之一');
  if (command === 'instance' && Boolean(opts['task-id']) === Boolean(opts['process-id']))
    throw new Error('请指定 --task-id 或 --process-id 其中之一');
  for (const key of ['task-id', 'process-id', 'schedule-id']) {
    if (opts[key] && !/^\d+$/.test(opts[key])) throw new Error('--' + key + ' 必须为数字 ID');
  }
  // 枚举与数值合法性校验
  if (opts.mode !== undefined) {
    const m = String(opts.mode).toLowerCase();
    if (!['batch', 'stream', 'both'].includes(m)) {
      throw new Error(`无效 --mode: ${opts.mode}（仅支持 batch | stream | both）`);
    }
    opts.mode = m;
  }
  if (opts['execution-mode'] !== undefined) {
    const em = String(opts['execution-mode']).toUpperCase();
    if (!['BATCH', 'STREAMING'].includes(em)) {
      throw new Error(`无效 --execution-mode: ${opts['execution-mode']}（仅支持 BATCH | STREAMING）`);
    }
    opts['execution-mode'] = em;
  }

  for (const intFlag of ['limit', 'top', 'max-pages', 'max-tasks', 'context-lines', 'max-log-pages', 'history', 'inspect-latest', 'scan-limit', 'stall-minutes']) {
    if (opts[intFlag] !== undefined) {
      opts[intFlag] = parsePositiveInt(opts[intFlag], intFlag);
    }
  }
  if (opts.hours !== undefined) {
    opts.hours = parsePositiveNumber(opts.hours, 'hours');
  }

  return { command, opts };
}

function pad2(n) {
  return String(n).padStart(2, '0');
}

export function formatLocalDateTime(date) {
  return (
    `${date.getFullYear()}-${pad2(date.getMonth() + 1)}-${pad2(date.getDate())} ` +
    `${pad2(date.getHours())}:${pad2(date.getMinutes())}:${pad2(date.getSeconds())}`
  );
}

export function parseLocalDateTime(str, isEndBoundary = false) {
  if (!str) return null;
  const trimmed = String(str).trim();
  const dateOnly = /^(\d{4})-(\d{2})-(\d{2})$/.exec(trimmed);
  if (dateOnly) {
    const [, y, m, d] = dateOnly;
    return isEndBoundary
      ? new Date(Number(y), Number(m) - 1, Number(d), 23, 59, 59, 999)
      : new Date(Number(y), Number(m) - 1, Number(d), 0, 0, 0, 0);
  }
  const full = /^(\d{4})-(\d{2})-(\d{2})[ T](\d{2}):(\d{2})(?::(\d{2}))?/.exec(trimmed);
  if (full) {
    const [, y, m, d, H, M, S] = full;
    return new Date(Number(y), Number(m) - 1, Number(d), Number(H), Number(M), Number(S || 0), 0);
  }
  const fallback = new Date(trimmed);
  if (Number.isNaN(fallback.getTime())) {
    throw new Error(`无法解析时间参数: ${str}（请使用 YYYY-MM-DD HH:mm:ss）`);
  }
  return fallback;
}

export function buildTimeWindow(opts, nowMs = Date.now()) {
  let sinceDate = opts.since ? parseLocalDateTime(opts.since, false) : null;
  const untilDate = opts.until ? parseLocalDateTime(opts.until, true) : null;
  if (opts.hours !== undefined) {
    const calc = new Date((untilDate?.getTime() ?? nowMs) - opts.hours * 3600 * 1000);
    if (!sinceDate || calc > sinceDate) sinceDate = calc;
  }
  if (sinceDate && untilDate && sinceDate > untilDate) {
    throw new Error('时间窗口无效: --since 晚于 --until');
  }
  return {
    active: Boolean(sinceDate || untilDate),
    sinceMs: sinceDate ? sinceDate.getTime() : null,
    untilMs: untilDate ? untilDate.getTime() : null,
    sinceText: sinceDate ? formatLocalDateTime(sinceDate) : null,
    untilText: untilDate ? formatLocalDateTime(untilDate) : null,
  };
}

export function getRecordTimeMs(record) {
  const raw =
    record?.startTime ||
    record?.commandStartTime ||
    record?.submitTime ||
    record?.firstSubmitTime ||
    record?.endTime;
  if (!raw) return null;
  try {
    const time = parseLocalDateTime(raw, false)?.getTime();
    return Number.isFinite(time) ? time : null;
  } catch {
    return null;
  }
}

export function filterByTimeWindow(records, timeWindow) {
  if (!timeWindow?.active) return records;
  return records.filter(r => {
    const ts = getRecordTimeMs(r);
    if (ts === null) return false;
    if (timeWindow.sinceMs !== null && ts < timeWindow.sinceMs) return false;
    if (timeWindow.untilMs !== null && ts > timeWindow.untilMs) return false;
    return true;
  });
}
