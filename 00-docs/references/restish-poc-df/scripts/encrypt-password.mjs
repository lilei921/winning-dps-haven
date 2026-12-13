// 仅复用 DF 前端密码加密算法；本脚本不得发起任何 HTTP 请求。
import { createCipheriv } from 'node:crypto';
import { readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '../../../..');
const privateDir = path.resolve(here, '../private');
const source = JSON.parse(await readFile(
  path.join(root, '.claude/skills/df-api-service/assets/config.json'), 'utf8',
));
const password = source.passwordEnv ? process.env[source.passwordEnv] : source.password;
if (typeof password !== 'string' || !password) throw Error('未配置本机私密密码');

const cipher = createCipheriv(
  'aes-256-cbc',
  Buffer.from('Yv+A7casjhgCl9wzpb9AHzH/N1s7faCb'),
  Buffer.from('5e8y6w45ju8w9jq8'),
);
const encrypted = Buffer.concat([cipher.update(password, 'utf8'), cipher.final()]).toString('base64');
await writeFile(path.join(privateDir, 'login-request.json'), JSON.stringify({
  userId: source.userId,
  orgId: String(process.argv[2] || source.orgId),
  password: encrypted,
}), { encoding: 'utf8', mode: 0o600 });
console.log('已在本机私有目录生成加密登录请求；未发起 HTTP 请求。');
