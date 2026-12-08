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

function splitTables(value) {
  return norm(value)
    .split(/[;\n,，、；]+/)
    .map((item) => item.trim())
    .filter(Boolean)
    .filter((item) => item !== "/")
    .map((item) => item.toLowerCase().replace(/^"+|"+$/g, ""));
}

const args = parseArgs(process.argv.slice(2));
if (!args.input || !args.output || !args.tablesJson) {
  throw new Error("--input, --output and --tablesJson are required");
}

const dbTablesText = await fs.readFile(args.tablesJson, "utf8");
const dbTablesPayload = JSON.parse(dbTablesText.charCodeAt(0) === 0xfeff ? dbTablesText.slice(1) : dbTablesText);
const existingTables = new Set(
  dbTablesPayload.tables.map((row) => `${row.table_schema}.${row.table_name}`.toLowerCase()),
);
const existingBareNames = new Set(dbTablesPayload.tables.map((row) => String(row.table_name).toLowerCase()));

const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(args.input));
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const sourceHeaders = [...headers];

const removeColumns = new Set(["缺表标志", "建议接入源表"]);
const keptHeaders = headers.filter((header) => !removeColumns.has(header));
if (!keptHeaders.includes("缺表提示")) {
  const insertAfter = keptHeaders.indexOf("标签需求");
  keptHeaders.splice(insertAfter >= 0 ? insertAfter + 1 : keptHeaders.length, 0, "缺表提示");
}

const sourceIdx = Object.fromEntries(sourceHeaders.map((header, i) => [header, i]));
const outIdx = Object.fromEntries(keptHeaders.map((header, i) => [header, i]));
const outputValues = [keptHeaders];
const stats = { noMissing: 0, missing: 0, noSourceDetail: 0 };
const missingTableCounts = {};

for (const row of values.slice(1)) {
  const out = keptHeaders.map((header) => row[sourceIdx[header]] ?? "");
  const sourceTables = splitTables(row[sourceIdx["数据来源明细表"]]);
  const missing = [];
  for (const table of sourceTables) {
    const bare = table.includes(".") ? table.split(".").pop() : table;
    if (!existingTables.has(table) && !existingBareNames.has(bare)) {
      missing.push(table);
      missingTableCounts[table] = (missingTableCounts[table] || 0) + 1;
    }
  }
  if (!sourceTables.length) {
    out[outIdx["缺表提示"]] = "缺少源表：模板未提供数据来源明细表，需补充该指标实际ODS来源表。";
    stats.noSourceDetail += 1;
  } else if (missing.length) {
    out[outIdx["缺表提示"]] = `缺少源表：${[...new Set(missing)].join("；")}`;
    stats.missing += 1;
  } else {
    out[outIdx["缺表提示"]] = "不缺表";
    stats.noMissing += 1;
  }
  outputValues.push(out);
}

const rowCount = outputValues.length;
const colCount = keptHeaders.length;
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
sheet.getRange(`A2:${colName(colCount)}${rowCount}`).format.rowHeightPx = 96;
for (let i = 0; i < keptHeaders.length; i += 1) {
  let width = 180;
  if (keptHeaders[i] === "缺表提示") width = 360;
  if (keptHeaders[i] === "业务规范") width = 520;
  if (keptHeaders[i] === "数据来源明细表") width = 300;
  if (keptHeaders[i] === "数据来源明细字段") width = 420;
  sheet.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = width;
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});
const previewDir = "tmp/tumor_missing_prompt_only_previews";
await fs.mkdir(previewDir, { recursive: true });
const image = await workbook.render({ sheetName: "校验结果标准输出", range: "A1:K18", scale: 1, format: "png" });
await fs.writeFile(`${previewDir}/校验结果标准输出.png`, new Uint8Array(await image.arrayBuffer()));

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(JSON.stringify({
  output: args.output,
  rows: rowCount - 1,
  beforeColumns: headers.length,
  afterColumns: colCount,
  removedColumns: [...removeColumns].filter((header) => headers.includes(header)),
  stats,
  missingTableCounts,
  formulaErrors: errors.ndjson,
  headers: keptHeaders,
}, null, 2));
