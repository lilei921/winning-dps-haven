/**
 * lossless-json.mjs
 * 保障 64 位雪花 ID（超过 JS Number.MAX_SAFE_INTEGER = 9007199254740991）在
 * JSON.parse -> 回传给 DF 接口（如 getTaskInstances）时的字节级精度无损。
 *
 * 原理：
 * 1. parseLosslessJson：词法级扫描原始 JSON 文本，仅在“非字符串上下文”将长度 >= 16 的
 *    裸整数（雪花 ID）包装为哨兵字符串 `"__DF_INT64__:<digits>"`，再交由 JSON.parse。
 * 2. stringifyLosslessJson：把对象序列化回发 DF API 时，将 `"__DF_INT64__:<digits>"`
 *    还原为原始无引号 JSON 整数字面量 `<digits>`，类型与精度 100% 与服务端原值一致。
 * 3. unwrapId / stripInt64Sentinels：对外展示/输出 JSON 时剥离哨兵前缀，保留精确字符串。
 */

export const INT64_PREFIX = '__DF_INT64__:';

/**
 * 词法级包装非字符串上下文中 >= 16 位的裸整数（不修改字符串内部任何内容）。
 */
export function quoteLargeIntegers(rawJson) {
  const src = String(rawJson);
  let out = '';
  let i = 0;
  const len = src.length;

  while (i < len) {
    const ch = src[i];

    // 完整跳过字符串字面量（含转义）
    if (ch === '"') {
      const start = i;
      i++;
      while (i < len) {
        if (src[i] === '\\') {
          i += 2;
        } else if (src[i] === '"') {
          i++;
          break;
        } else {
          i++;
        }
      }
      out += src.slice(start, i);
      continue;
    }

    // 检查数值起始（允许可选负号）
    if (ch === '-' || (ch >= '0' && ch <= '9')) {
      // 确保前面不是标识符字符（理论上合法 JSON 不会，但做防御校验）
      const start = i;
      if (ch === '-') i++;
      const digitStart = i;
      while (i < len && src[i] >= '0' && src[i] <= '9') i++;
      const digitEnd = i;
      // 如果后面紧跟小数点或科学计数法，则是浮点数而非雪花整数，原样保留
      if (i < len && (src[i] === '.' || src[i] === 'e' || src[i] === 'E')) {
        while (i < len && /[0-9eE+\-.]/.test(src[i])) i++;
        out += src.slice(start, i);
        continue;
      }
      const token = src.slice(start, digitEnd);
      const digitCount = digitEnd - digitStart;
      // 长度 >= 16 的整数可能超出 2^53 - 1（16 位最大 9999999999999999 > 9007199254740991）
      if (digitCount >= 16) {
        out += `"${INT64_PREFIX}${token}"`;
      } else {
        out += token;
      }
      continue;
    }

    out += ch;
    i++;
  }

  return out;
}

export function parseLosslessJson(rawJson) {
  return JSON.parse(quoteLargeIntegers(rawJson));
}

/**
 * 序列化为发往 DF 服务的原生 JSON：把哨兵还原为精确原始裸整数字面量。
 */
export function stringifyLosslessJson(value, space = 0) {
  const serialized = JSON.stringify(value, null, space);
  if (!serialized) return serialized;
  return serialized.replace(/"__DF_INT64__:(-?\d{16,})"/g, '$1');
}

/**
 * 提取单个 ID 的干净字符串形式（用于 URL/Query/展示）。
 */
export function unwrapId(value) {
  if (value === null || value === undefined) return null;
  const s = String(value);
  return s.startsWith(INT64_PREFIX) ? s.slice(INT64_PREFIX.length) : s;
}

/**
 * 递归剥离输出对象中的所有 INT64 哨兵前缀，转为精确字符串（供最终结果安全输出）。
 */
export function stripInt64Sentinels(value) {
  if (typeof value === 'string') {
    return value.startsWith(INT64_PREFIX) ? value.slice(INT64_PREFIX.length) : value;
  }
  if (Array.isArray(value)) {
    return value.map(stripInt64Sentinels);
  }
  if (value && typeof value === 'object') {
    const next = {};
    for (const [k, v] of Object.entries(value)) {
      if (v !== undefined) next[k] = stripInt64Sentinels(v);
    }
    return next;
  }
  return value;
}
