import fs from "node:fs/promises";
import { SpreadsheetFile, Workbook } from "@oai/artifact-tool";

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
if (!args.flagJson || !args.atomicJson || !args.output) {
  throw new Error("--flagJson --atomicJson and --output are required");
}

const flagPayload = JSON.parse(await fs.readFile(args.flagJson, "utf8"));
const atomicPayload = JSON.parse(await fs.readFile(args.atomicJson, "utf8"));
const rows = flagPayload.rows
  .filter((row) =>
    row.flag_position === "聚合判定" &&
    Number(row.total_rows || 0) > 0 &&
    Number(row.rows_98175 || 0) === 0 &&
    Number(row.rows_98176 || 0) === Number(row.total_rows || 0)
  )
  .map((row, index) => [
    index + 1,
    row.indicator_code,
    row.indicator_name,
    row.period,
    row.hdw_table,
    row.hdw_flag_field,
    row.field_comment || "",
    row.total_rows,
    row.rows_98175,
    row.rows_98176,
    row.rows_null,
    row.flag_classification,
  ]);

const workbook = Workbook.create();
const sheet = workbook.worksheets.add("执行后全部98176");
sheet.showGridLines = false;

const summaryRows = [
  ["DF执行结果", args.executeSummary || "肿瘤专业10个子转换已执行"],
  ["原子指标总数", atomicPayload.total],
  ["正常有值原子指标数", atomicPayload.summary?.["正常有值"] || 0],
  ["仍为0原子指标数", atomicPayload.summary?.["0"] || 0],
  ["NULL原子指标数", atomicPayload.summary?.["NULL"] || 0],
  ["聚合判定FLAG全部98176明细数", rows.length],
  ["校验时间", flagPayload.generated_at],
];

sheet.getRangeByIndexes(0, 0, summaryRows.length, 2).values = summaryRows;
sheet.getRangeByIndexes(0, 0, summaryRows.length, 1).format = {
  fill: "#E8EEF7",
  font: { name: "Microsoft YaHei", bold: true, color: "#1F2937", size: 10 },
  borders: { preset: "all", style: "thin", color: "#CBD5E1" },
};
sheet.getRangeByIndexes(0, 1, summaryRows.length, 1).format = {
  font: { name: "Microsoft YaHei", color: "#1F2937", size: 10 },
  alignment: { vertical: "top", horizontal: "left" },
  wrapText: true,
  borders: { preset: "all", style: "thin", color: "#CBD5E1" },
};

const headers = [
  "序号",
  "指标编码",
  "指标名称",
  "统计期间",
  "HDW表",
  "HDW_FLAG字段",
  "字段中文注释",
  "样本行数",
  "98175行数",
  "98176行数",
  "NULL行数",
  "FLAG结论",
];

const startRow = summaryRows.length + 2;
const matrix = [headers, ...rows];
sheet.getRangeByIndexes(startRow, 0, matrix.length, headers.length).values = matrix;
const endCol = colName(headers.length);
const endRow = startRow + matrix.length;
sheet.getRange(`${colName(1)}${startRow + 1}:${endCol}${endRow}`).format = {
  font: { name: "Microsoft YaHei", size: 10, color: "#1F2937" },
  alignment: { vertical: "top", horizontal: "left" },
  wrapText: true,
  borders: { preset: "all", style: "thin", color: "#D9E2EC" },
};
sheet.getRange(`${colName(1)}${startRow + 1}:${endCol}${startRow + 1}`).format = {
  fill: "#1F4E78",
  font: { name: "Microsoft YaHei", size: 10, bold: true, color: "#FFFFFF" },
  alignment: { vertical: "middle", horizontal: "center" },
  wrapText: true,
  borders: { preset: "all", style: "thin", color: "#B7C9DA" },
};
sheet.getRange(`${colName(1)}${startRow + 1}:${endCol}${startRow + 1}`).format.rowHeightPx = 38;
sheet.getRange(`${colName(1)}${startRow + 2}:${endCol}${endRow}`).format.rowHeightPx = 72;
sheet.freezePanes.freezeRows(startRow + 1);
sheet.freezePanes.freezeColumns(2);

const widths = [70, 150, 380, 170, 190, 230, 430, 100, 100, 100, 100, 140];
for (let i = 0; i < widths.length; i += 1) {
  sheet.getRangeByIndexes(0, i, endRow, 1).format.columnWidthPx = widths[i];
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 1000,
});

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(JSON.stringify({
  output: args.output,
  rows: rows.length,
  formulaErrors: errors.ndjson,
}, null, 2));
