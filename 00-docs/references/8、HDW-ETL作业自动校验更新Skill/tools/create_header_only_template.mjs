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

const args = parseArgs(process.argv.slice(2));
if (!args.input || !args.output) {
  throw new Error("--input and --output are required");
}

const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(args.input));
const sheet = workbook.worksheets.getItem(args.sheet || "校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const colCount = headers.length;
const oldRowCount = values.length;

sheet.getRangeByIndexes(0, 0, 1, colCount).values = [headers];
if (oldRowCount > 1) {
  sheet.getRangeByIndexes(1, 0, oldRowCount - 1, colCount).clear({ applyTo: "all" });
}

sheet.freezePanes.freezeRows(1);
sheet.freezePanes.freezeColumns(3);
sheet.showGridLines = false;
sheet.getRange(`A1:${colName(colCount)}1`).format = {
  fill: "#1F4E78",
  font: { name: "Microsoft YaHei", size: 10, bold: true, color: "#FFFFFF" },
  alignment: { vertical: "middle", horizontal: "center" },
  wrapText: true,
  borders: { preset: "all", style: "thin", color: "#B7C9DA" },
};
sheet.getRange(`A1:${colName(colCount)}1`).format.rowHeightPx = 40;

const widths = new Map([
  ["序号", 60],
  ["专业", 150],
  ["所属业务域", 210],
  ["指标编码", 170],
  ["指标名称", 260],
  ["业务规范", 520],
  ["数据来源明细表", 300],
  ["数据来源明细字段", 420],
  ["依赖的数据字典", 340],
  ["改造方式", 420],
]);
for (let i = 0; i < headers.length; i += 1) {
  sheet.getRangeByIndexes(0, i, 1, 1).format.columnWidthPx = widths.get(headers[i]) || 180;
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(JSON.stringify({
  output: args.output,
  sheets: workbook.worksheets.items.map((item) => item.name),
  columns: colCount,
  dataRows: 0,
  removedRows: oldRowCount - 1,
  formulaErrors: errors.ndjson,
  headers,
}, null, 2));
