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

function mergeBusinessRule(rule, tagRequirement) {
  const base = norm(rule);
  const tag = norm(tagRequirement);
  if (!tag) return base;
  if (base.includes(tag) || base.includes(`标签需求：${tag}`)) return base;
  return `${base}${base ? "\n" : ""}标签需求：${tag}`;
}

const args = parseArgs(process.argv.slice(2));
if (!args.input || !args.output) {
  throw new Error("--input and --output are required");
}

const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(args.input));
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const businessCol = headers.indexOf("业务规范");
const tagCol = headers.indexOf("标签需求");
if (businessCol < 0) throw new Error("业务规范 column not found");
if (tagCol < 0) throw new Error("标签需求 column not found");

let mergedRows = 0;
for (let r = 1; r < values.length; r += 1) {
  const before = norm(values[r][businessCol]);
  const tag = norm(values[r][tagCol]);
  values[r][businessCol] = mergeBusinessRule(before, tag);
  if (tag) mergedRows += 1;
}

const keptIndexes = headers.map((header, index) => ({ header, index })).filter(({ header }) => header !== "标签需求");
const outputValues = values.map((row, rowIndex) => {
  if (rowIndex === 0) return keptIndexes.map(({ header }) => header);
  return keptIndexes.map(({ index }) => row[index] ?? "");
});

const rowCount = outputValues.length;
const colCount = outputValues[0].length;
sheet.getRangeByIndexes(0, 0, rowCount, colCount).values = outputValues;
if (headers.length > colCount) {
  sheet.getRangeByIndexes(0, colCount, rowCount, headers.length - colCount).clear({ applyTo: "all" });
}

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
sheet.getRange(`A2:${colName(colCount)}${rowCount}`).format.rowHeightPx = 104;

const widths = new Map([
  ["序号", 60],
  ["专业", 150],
  ["所属业务域", 210],
  ["指标编码", 170],
  ["指标名称", 260],
  ["业务规范", 560],
  ["数据来源明细表", 300],
  ["数据来源明细字段", 420],
  ["依赖的数据字典", 340],
  ["改造方式", 420],
]);
for (let i = 0; i < outputValues[0].length; i += 1) {
  const header = outputValues[0][i];
  sheet.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = widths.get(header) || 180;
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});

const previewDir = "tmp/tumor_tag_merged_previews";
await fs.mkdir(previewDir, { recursive: true });
const image = await workbook.render({ sheetName: "校验结果标准输出", range: "A1:K18", scale: 1, format: "png" });
await fs.writeFile(`${previewDir}/业务规范合并标签需求.png`, new Uint8Array(await image.arrayBuffer()));

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(JSON.stringify({
  output: args.output,
  rows: rowCount - 1,
  beforeColumns: headers.length,
  afterColumns: colCount,
  mergedRows,
  removedColumn: "标签需求",
  formulaErrors: errors.ndjson,
  headers: outputValues[0],
  sampleBusinessRules: outputValues.slice(1, 4).map((row) => row[outputValues[0].indexOf("业务规范")]),
}, null, 2));
