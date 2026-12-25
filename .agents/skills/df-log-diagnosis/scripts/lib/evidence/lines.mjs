import { sanitizeLine } from '../sanitize-and-parse.mjs';

// 只选取诊断行。跳过 SQL、行载荷和含直接身份字段的行，不提供原文透传选项。
export function diagnosticLines(message, limit = 30, tailScanned = false) {
  const lines = [];
  const source = String(message ?? '').split(/\r?\n/);
  for (let i = source.length - 1; i >= 0 && lines.length < limit; i--) {
    const raw = source[i];
    if (!/\b(error|warn|warning|fatal|failed|failure|caused by|checkpoint|timeout)\b|exception/i.test(raw)) continue;
    if (/\b(select|insert|update|delete|values|merge|jdbc|row|rowdata|patient\w*|id_card|phone|mobile|address)\b|姓名|身份证|住院号|患者|[+-][IUD]\[/i.test(raw)) continue;
    const text = sanitizeLine(raw).replace(/(['"])[^'"]*\1/g, '[已隐藏]').replace(/\d{7,}/g, '[数字已隐藏]');
    lines.push({ line: tailScanned ? undefined : i + 1, text: text.slice(0, 400) });
  }
  return lines.reverse();
}
