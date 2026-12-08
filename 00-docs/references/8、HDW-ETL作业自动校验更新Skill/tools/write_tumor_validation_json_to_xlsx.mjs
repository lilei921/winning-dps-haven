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

const args = parseArgs(process.argv.slice(2));
if (!args.input || !args.json || !args.output) {
  throw new Error("--input, --json and --output are required");
}

const payload = JSON.parse(await fs.readFile(args.json, "utf8"));
const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(args.input));
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const headers = payload.headers;
const rows = payload.rows.map((item) => headers.map((header) => item[header] ?? ""));
const matrix = [headers, ...rows];
const rowCount = matrix.length;
const colCount = headers.length;
sheet.getRangeByIndexes(0, 0, rowCount, colCount).values = matrix;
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
  borders: { preset: "all", style: "thin", color: "#B7C9DA" },
};
sheet.getRange(`A1:${colName(colCount)}1`).format.rowHeightPx = 40;
sheet.getRange(`A2:${colName(colCount)}${rowCount}`).format.rowHeightPx = 72;

const widths = new Map([
  ["序号", 60],
  ["专业", 150],
  ["所属业务域", 210],
  ["指标编码", 170],
  ["指标名称", 260],
  ["发文指标名称", 260],
  ["政策要求", 360],
  ["政策说明", 360],
  ["业务规范", 320],
  ["业务计算标准", 340],
  ["业务筛选条件", 300],
  ["数据来源明细表", 300],
  ["数据来源明细字段", 420],
  ["SQL片段", 520],
  ["ADS结果", 230],
  ["DWS结果", 230],
  ["HDW结果", 260],
  ["是否出数", 110],
  ["校验修复结果", 360],
  ["修复状态说明", 360],
]);
for (let i = 0; i < headers.length; i += 1) {
  sheet.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = widths.get(headers[i]) || 180;
}

for (const header of ["ADS结果", "DWS结果", "HDW结果", "是否出数", "是否已修复", "是否需要改造"]) {
  const col = headers.indexOf(header);
  if (col >= 0) {
    sheet.getRangeByIndexes(1, col, rowCount - 1, 1).format = {
      alignment: { vertical: "top", horizontal: "center" },
      wrapText: true,
    };
  }
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});

const previewDir = "tmp/tumor_db_validated_previews";
await fs.mkdir(previewDir, { recursive: true });
const image = await workbook.render({ sheetName: "校验结果标准输出", range: "A1:L18", scale: 1, format: "png" });
await fs.writeFile(`${previewDir}/校验结果标准输出.png`, new Uint8Array(await image.arrayBuffer()));

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(
  JSON.stringify(
    {
      output: args.output,
      rows: rowCount - 1,
      cols: colCount,
      statusCounts: payload.statusCounts,
      dwsAdsTablesFound: payload.dwsAdsTablesFound,
      formulaErrors: errors.ndjson,
    },
    null,
    2,
  ),
);
