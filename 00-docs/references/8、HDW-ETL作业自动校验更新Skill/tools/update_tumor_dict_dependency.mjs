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

function add(set, value) {
  if (value) set.add(value);
}

function inferDependency(row, idx) {
  const text = [
    row[idx["指标名称"]],
    row[idx["发文指标名称"]],
    row[idx["政策要求"]],
    row[idx["政策说明"]],
    row[idx["业务规范"]],
    row[idx["业务计算标准"]],
    row[idx["业务筛选条件"]],
    row[idx["标签需求"]],
    row[idx["数据来源明细字段"]],
    row[idx["HDW_FLAG字段"]],
    row[idx["HDW字段中文注释"]],
  ].map(norm).join("\n");

  const deps = new Set();

  if (/ICD-10|主诊断|诊断|恶性肿瘤|癌/.test(text)) {
    add(deps, "ICD-10诊断字典");
  }
  if (/ICD-9|ICD-9-CM-3|手术|术式|切除|活检|清扫|保乳|根治|消融|介入|内镜|淋巴结/.test(text)) {
    add(deps, "ICD-9-CM-3手术操作字典");
  }
  if (/TERM:|TAG:|98175|98176|FLAG|_FLAG|value_set|标准术语|性别|就诊类型|组织机构|科室/.test(text)) {
    add(deps, "public.value_set标准术语字典");
  }
  if (/TNM|分期|T1|T2|T3|T4|N0|N1|M0|M1|早期|晚期|临床分期|病理分期/.test(text)) {
    add(deps, "肿瘤TNM/分期结构化值集");
  }
  if (/医嘱|药|化疗|放疗|靶向|免疫|内分泌|治疗|I131|碘|药物|曲妥珠单抗|帕妥珠单抗/.test(text)) {
    add(deps, "医嘱项目/药品治疗规则字典");
  }
  if (/检查|超声|CT|核磁|MRI|PET|X线|影像|评估策略/.test(text)) {
    add(deps, "检查项目/影像项目规则字典");
  }
  if (/检验|HER2|ER|PR|KRAS|EGFR|ALK|ROS1|PD-L1|分子|基因|检测/.test(text)) {
    add(deps, "检验项目/分子病理项目规则字典");
  }
  if (/病理|病理学|切缘|R0|活检|术后病理/.test(text)) {
    add(deps, "病理诊断/病理项目规则字典");
  }
  if (/出院|住院|转归|死亡|30天|再入院|随访|生存/.test(text)) {
    add(deps, "住院就诊/出院转归业务字典");
  }

  if (!deps.size) {
    return "无固定数据字典，依赖规则识别";
  }
  return [...deps].join("；");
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
if (idx["依赖的数据字典"] === undefined) {
  throw new Error("依赖的数据字典 column not found");
}

const counts = {};
let updated = 0;
for (let r = 1; r < values.length; r += 1) {
  const inferred = inferDependency(values[r], idx);
  if (norm(values[r][idx["依赖的数据字典"]]) !== inferred) updated += 1;
  values[r][idx["依赖的数据字典"]] = inferred;
  counts[inferred] = (counts[inferred] || 0) + 1;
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
sheet.getRange(`A2:${colName(colCount)}${rowCount}`).format.rowHeightPx = 72;
for (let i = 0; i < headers.length; i += 1) {
  const width = headers[i] === "依赖的数据字典" ? 340 : 180;
  sheet.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = width;
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});
const previewDir = "tmp/tumor_dict_dependency_previews";
await fs.mkdir(previewDir, { recursive: true });
const image = await workbook.render({ sheetName: "校验结果标准输出", range: "A1:R18", scale: 1, format: "png" });
await fs.writeFile(`${previewDir}/校验结果标准输出.png`, new Uint8Array(await image.arrayBuffer()));

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(JSON.stringify({
  output: args.output,
  rows: rowCount - 1,
  cols: colCount,
  updated,
  counts,
  formulaErrors: errors.ndjson,
}, null, 2));
