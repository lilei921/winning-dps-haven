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

function valueForHeader(item, header) {
  const alias = headerAliases.get(header);
  if (alias && norm(item[alias])) return item[alias];
  const direct = item[header];
  if (norm(direct)) return direct;
  if (alias) return item[alias] ?? "";
  return direct ?? "";
}

const args = parseArgs(process.argv.slice(2));
if (!args.input || !args.data || !args.schema || !args.output) {
  throw new Error("--input, --data, --schema and --output are required");
}

const schema = JSON.parse(await fs.readFile(args.schema, "utf8"));
const payload = JSON.parse(await fs.readFile(args.data, "utf8"));
const headers = schema.columns;
const sheetName = schema.standard_sheet;
const headerAliases = new Map([
  ["ODS缺表提示", "缺表提示"],
  ["业务系统是否需要改造", "是否需要改造"],
]);

const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(args.input));
for (const sheet of [...workbook.worksheets.items]) {
  if (sheet.name !== sheetName) sheet.delete();
}
const sheet = workbook.worksheets.getItem(sheetName);
const existing = sheet.getUsedRange(true).values;
if (existing.length > 0) {
  sheet.getRangeByIndexes(0, 0, Math.max(existing.length, 1), Math.max(existing[0].length, headers.length)).clear({
    applyTo: "all",
  });
}

const rows = payload.rows.map((item) =>
  headers.map((header) => valueForHeader(item, header)),
);
const matrix = [headers, ...rows];
const rowCount = matrix.length;
const colCount = headers.length;
const lastCol = colName(colCount);

sheet.getRangeByIndexes(0, 0, rowCount, colCount).values = matrix;
sheet.freezePanes.freezeRows(1);
sheet.freezePanes.freezeColumns(3);
sheet.showGridLines = false;

sheet.getRange(`A1:${lastCol}${rowCount}`).format = {
  font: { name: "Microsoft YaHei", size: 10, color: "#1F2937" },
  alignment: { vertical: "top", horizontal: "left" },
  wrapText: true,
  borders: { preset: "all", style: "thin", color: "#D9E2EC" },
};
sheet.getRange(`A1:${lastCol}1`).format = {
  fill: "#1F4E78",
  font: { name: "Microsoft YaHei", size: 10, bold: true, color: "#FFFFFF" },
  alignment: { vertical: "middle", horizontal: "center" },
  wrapText: true,
  borders: { preset: "all", style: "thin", color: "#B7C9DA" },
};
sheet.getRange(`A1:${lastCol}1`).format.rowHeightPx = 42;
if (rowCount > 1) {
  sheet.getRange(`A2:${lastCol}${rowCount}`).format.rowHeightPx = 78;
}

const widths = new Map([
  ["序号", 60],
  ["专业", 160],
  ["所属业务域", 230],
  ["指标编码", 180],
  ["指标名称", 280],
  ["指标类型", 110],
  ["发文指标名称", 280],
  ["政策要求", 360],
  ["政策说明", 360],
  ["业务规范", 420],
  ["业务计算标准", 340],
  ["统计时间", 240],
  ["数据来源系统", 260],
  ["数据来源明细表", 360],
  ["数据来源明细字段", 440],
  ["依赖的数据字典", 360],
  ["ODS缺表提示", 420],
  ["HDW表", 260],
  ["HDW_FLAG字段", 280],
  ["HDW字段中文注释", 360],
  ["是否出数", 340],
  ["校验修复结果", 520],
  ["修复建议分类", 160],
  ["建议或不建议原因", 420],
  ["是否已修复", 260],
  ["业务系统是否需要改造", 280],
  ["改造类型", 300],
  ["改造方式", 420],
]);
for (let i = 0; i < headers.length; i += 1) {
  sheet.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = widths.get(headers[i]) || 180;
}

const centerHeaders = new Set(["序号", "指标类型", "修复建议分类", "是否已修复", "业务系统是否需要改造"]);
for (let i = 0; i < headers.length; i += 1) {
  if (!centerHeaders.has(headers[i]) || rowCount <= 1) continue;
  sheet.getRangeByIndexes(1, i, rowCount - 1, 1).format = {
    alignment: { vertical: "top", horizontal: "center" },
    wrapText: true,
  };
}

const validation = {
  output: args.output,
  sheets: workbook.worksheets.items.map((item) => item.name),
  expectedSheet: sheetName,
  rows: rowCount - 1,
  cols: colCount,
  headerMatchesSchema: headers.every((header, index) => matrix[0][index] === header),
  removedColumnsPresent: schema.removed_columns.filter((header) => headers.includes(header)),
};

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 100 },
  maxChars: 3000,
});

const previewDir = "tmp/all_profession_validation_output_previews";
await fs.mkdir(previewDir, { recursive: true });
const preview = await workbook.render({ sheetName, range: "A1:L18", scale: 1, format: "png" });
await fs.writeFile(`${previewDir}/standard_output_preview.png`, new Uint8Array(await preview.arrayBuffer()));

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(
  JSON.stringify(
    {
      ...validation,
      formulaErrorScan: errors.ndjson,
      firstRowSample: Object.fromEntries(headers.map((header, index) => [header, matrix[1]?.[index] ?? ""])),
      lastRowSample: Object.fromEntries(headers.map((header, index) => [header, matrix[matrix.length - 1]?.[index] ?? ""])),
    },
    null,
    2,
  ),
);
