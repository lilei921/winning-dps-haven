// 阶段一只读验证入口，不是通用 CLI 或服务端权限机制。
import { spawnSync } from 'node:child_process';
import { openSync, closeSync, readFileSync, realpathSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { READ_OPERATIONS, cleanEnv } from './df-auth.mjs';

export function readCommand(config, operation, orgId) {
  if (!Object.hasOwn(READ_OPERATIONS, operation)) throw Error('阶段一仅允许已验证的只读操作');
  if (typeof orgId !== 'string' || !orgId || orgId.startsWith('-') || /[\r\n\0]/.test(orgId))
    throw Error('会话缺少有效机构');
  return ['--rsh-config', config, '--rsh-profile', 'task', 'df-integration', operation,
    ...(READ_OPERATIONS[operation][2] ? [orgId] : []),
    '--rsh-retry', '0', '--rsh-no-cache', '--rsh-no-paginate', '--rsh-timeout', '30s'];
}
export function executeRead(config, operation, body, output, { spawn = spawnSync, env = process.env } = {}) {
  if (!Object.hasOwn(READ_OPERATIONS, operation)) throw Error('阶段一仅允许已验证的只读操作');
  const cfg = realpathSync(config);
  const dir = path.dirname(cfg);
  if (path.dirname(dir) !== realpathSync(tmpdir()) || !path.basename(dir).startsWith('df-restish-') ||
      path.basename(cfg) !== 'restish.json' || !statSync(cfg).isFile())
    throw Error('需要 df-auth 生成的临时会话');
  const context = JSON.parse(readFileSync(path.join(dir, 'context.json'), 'utf8'));
  if (typeof context.orgId !== 'string' || !context.orgId) throw Error('会话缺少机构');
  const args = readCommand(cfg, operation, context.orgId);
  // 直接连接文件描述符，不解析/重写 JSON，不经过 Shell 文本管道。
  // 独占创建输出，避免覆盖已有证据；调用方提供私有输出目录。
  const handles = [];
  const open = (file, flags) => { const fd = openSync(file, flags, 0o600); handles.push(fd); return fd; };
  try {
    const input = open(body, 'r');
    const stdout = open(output, 'wx');
    const stderr = open(output + '.stderr', 'wx');
    const result = spawn('restish', args, { shell: false, env: cleanEnv(env, context.passwordEnv),
      stdio: [input, stdout, stderr], timeout: 45000 });
    return result.status ?? 1;
  } finally { for (const fd of handles) closeSync(fd); }
}
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const args = process.argv.slice(2);
    if (args.length !== 4) throw Error('用法: df-read.mjs <restish.json> <operation> <body.json> <response.json>');
    process.exitCode = executeRead(...args);
  } catch (error) {
    console.error(/^(阶段一|需要 df-auth|会话缺少|用法:)/.test(error.message) ? error.message :
      '读取失败；检查输入文件、会话和输出路径。');
    process.exitCode = 1;
  }
}
