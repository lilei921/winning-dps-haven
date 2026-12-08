import fs from "node:fs/promises";
import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

function parseArgs(argv) {
  const args = {};
  for (let i = 0; i < argv.length; i += 1) {
    if (!argv[i].startsWith("--")) continue;
    args[argv[i].slice(2)] = argv[i + 1];
    i += 1;
  }
  return args;
}

function colName(n) {
  let s = "";
  while (n > 0) {
    const m = (n - 1) % 26;
    s = String.fromCharCode(65 + m) + s;
    n = Math.floor((n - m) / 26);
  }
  return s;
}

function norm(value) {
  return String(value ?? "").trim();
}

function compact(value, limit = 260) {
  const text = norm(value).replace(/\s+/g, " ");
  if (!text) return "";
  return text.length > limit ? `${text.slice(0, limit)}...` : text;
}

function sentence(value) {
  const text = norm(value).replace(/[。；;,.，]+$/g, "");
  return text ? `${text}。` : "";
}

function splitDicts(value) {
  return norm(value).split(/[;；\n]+/).map((item) => item.trim()).filter(Boolean);
}

function inferObject(text) {
  if (/率|比例/.test(text)) return "患者/出院人次比例指标";
  if (/出院人次|住院|出院/.test(text)) return "住院/出院人次";
  if (/患者数|患者总数|患者/.test(text)) return "患者";
  return "指标定义对象";
}

function inferInclusion(text, filterText) {
  const pieces = [];
  const cancerMatch = filterText.match(/ICD-10\.主诊断\s*∈\s*\{([^}]+)\}/);
  if (cancerMatch) {
    pieces.push(`按ICD-10主诊断纳入：${cancerMatch[1]}`);
  } else if (/乳腺癌|肺癌|肝癌|宫颈癌|胃癌|结直肠癌|食管癌|甲状腺癌|前列腺癌|肾癌/.test(text)) {
    pieces.push("按对应癌种诊断纳入目标病例");
  }
  if (/首次治疗/.test(text)) pieces.push("纳入接受首次治疗相关病例");
  if (/首次非手术治疗/.test(text)) pieces.push("纳入接受首次非手术治疗相关病例");
  if (/手术/.test(text)) pieces.push("纳入手术治疗或手术相关病例");
  if (/早期/.test(text)) pieces.push("纳入符合早期分期条件病例");
  if (/晚期|进展期|转移/.test(text)) pieces.push("纳入符合晚期/转移/进展期条件病例");
  if (!pieces.length) pieces.push("按政策定义和业务筛选条件纳入目标病例");
  return [...new Set(pieces)].join("；");
}

function inferExclusion(text) {
  const pieces = [];
  if (/首次治疗/.test(text)) {
    pieces.push("首次治疗不包含为明确诊断或病情采取的穿刺、活检、检查等诊疗措施");
  }
  if (/非手术治疗/.test(text)) {
    pieces.push("非手术治疗按放疗、化疗、靶向治疗、内分泌治疗、免疫治疗等治疗识别");
  }
  if (/死亡|30天|再入院/.test(text)) {
    pieces.push("按出院转归、死亡、再入院等结果事件口径限定统计窗口");
  }
  return pieces.length ? [...new Set(pieces)].join("；") : "无额外排除条件时按政策说明和业务筛选条件执行";
}

function inferKeyJudgement(text, filterText) {
  const tags = [...filterText.matchAll(/TAG:([^=；;]+)=\s*是/g)].map((m) => m[1].trim());
  const pieces = [];
  if (tags.length) pieces.push(`关键标签判定：${tags.join("、")}`);
  if (/TNM|分期/.test(text)) pieces.push("TNM/分期需以结构化分期记录或可核验病历记录为准");
  if (/检查|超声|CT|核磁|PET|X线|影像/.test(text)) pieces.push("检查评估需按检查项目和检查时间早于治疗时间判定");
  if (/病理/.test(text)) pieces.push("病理诊断需按病理报告或病理诊断记录判定");
  if (/手术|切除|活检|清扫|保乳|根治/.test(text)) pieces.push("手术相关标签需按手术记录/手术操作编码判定");
  if (/化疗|放疗|靶向|免疫|内分泌|药物|治疗/.test(text)) pieces.push("治疗相关标签需结合医嘱、药品、手术和治疗记录综合判定");
  if (!pieces.length) pieces.push("关键判定按业务筛选条件和指标定义执行");
  return [...new Set(pieces)].join("；");
}

function buildBusinessRule(row, idx) {
  const policy = compact(row[idx["政策要求"]], 180);
  const note = compact(row[idx["政策说明"]], 220);
  const filterText = compact(row[idx["业务筛选条件"]], 260);
  const dicts = splitDicts(row[idx["依赖的数据字典"]]).slice(0, 6).join("、");
  const objectText = [
    row[idx["指标名称"]],
    row[idx["发文指标名称"]],
    row[idx["政策要求"]],
    row[idx["政策说明"]],
    row[idx["业务筛选条件"]],
  ].map(norm).join("\n");
  const allText = [
    objectText,
    row[idx["依赖的数据字典"]],
  ].map(norm).join("\n");

  const parts = [
    `统计对象：${inferObject(objectText)}。`,
    `纳入规则：${inferInclusion(allText, norm(row[idx["业务筛选条件"]]))}。`,
    `排除/边界：${inferExclusion(allText)}。`,
    `关键判定：${inferKeyJudgement(allText, norm(row[idx["业务筛选条件"]]))}。`,
    `依据字典：${dicts || "无固定数据字典，依赖规则识别"}。`,
  ];
  if (filterText) parts.push(`业务筛选：${filterText}。`);
  if (policy) parts.push(`政策依据：${sentence(policy)}`);
  if (note) parts.push(`政策说明：${sentence(note)}`);
  return parts.join("\n");
}

const args = parseArgs(process.argv.slice(2));
if (!args.input || !args.output) {
  throw new Error("--input and --output are required");
}

const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(args.input));
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const idx = Object.fromEntries(headers.map((header, i) => [header, i]));
for (const required of ["业务规范", "政策要求", "政策说明", "业务筛选条件", "依赖的数据字典"]) {
  if (idx[required] === undefined) throw new Error(`${required} column not found`);
}

let updated = 0;
for (let r = 1; r < values.length; r += 1) {
  const rule = buildBusinessRule(values[r], idx);
  if (norm(values[r][idx["业务规范"]]) !== rule) updated += 1;
  values[r][idx["业务规范"]] = rule;
}

const rowCount = values.length;
const colCount = headers.length;
sheet.getRangeByIndexes(0, 0, rowCount, colCount).values = values;
sheet.freezePanes.freezeRows(1);
sheet.freezePanes.freezeColumns(3);
sheet.showGridLines = false;
const full = `A1:${colName(colCount)}${rowCount}`;
sheet.getRange(full).format = {
  font: { name: "Microsoft YaHei", size: 10, color: "#1F2937" },
  alignment: { vertical: "top", horizontal: "left" },
  wrapText: true,
  borders: { preset: "all", style: "thin", color: "#D9E2EC" },
};
sheet.getRange(`A1:${colName(colCount)}1`).format = {
  fill: "#1F4E78",
  font: { name: "Microsoft YaHei", size: 10, bold: true, color: "#FFFFFF" },
  alignment: { vertical: "middle", horizontal: "center" },
  wrapText: true,
};
sheet.getRange(`A1:${colName(colCount)}1`).format.rowHeightPx = 40;
sheet.getRange(`A2:${colName(colCount)}${rowCount}`).format.rowHeightPx = 96;
for (let i = 0; i < headers.length; i += 1) {
  const width = headers[i] === "业务规范" ? 520 : headers[i] === "依赖的数据字典" ? 340 : 180;
  sheet.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = width;
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});
const previewDir = "tmp/tumor_business_rule_previews";
await fs.mkdir(previewDir, { recursive: true });
const image = await workbook.render({ sheetName: "校验结果标准输出", range: "A1:K18", scale: 1, format: "png" });
await fs.writeFile(`${previewDir}/校验结果标准输出.png`, new Uint8Array(await image.arrayBuffer()));

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(JSON.stringify({
  output: args.output,
  rows: rowCount - 1,
  cols: colCount,
  updated,
  formulaErrors: errors.ndjson,
  sampleBusinessRules: values.slice(1, 4).map(row => row[idx["业务规范"]]),
}, null, 2));
