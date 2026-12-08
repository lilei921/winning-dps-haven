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

function yesNo(value) {
  return value ? "是" : "否";
}

const args = parseArgs(process.argv.slice(2));
if (!args.json || !args.output) {
  throw new Error("--json and --output are required");
}

const payload = JSON.parse(await fs.readFile(args.json, "utf8"));
const workbook = Workbook.create();
const sheet = workbook.worksheets.add("FLAG拆解统计");
sheet.showGridLines = false;

const headers = [
  "指标编码",
  "指标名称",
  "原子指标聚合值",
  "统计期间",
  "HDW表",
  "HDW_FLAG字段",
  "FLAG位置",
  "字段中文注释",
  "样本行数",
  "98175行数",
  "98176行数",
  "NULL行数",
  "其他值行数",
  "等价0行数",
  "是否全部等价0",
  "是否全部98176",
  "FLAG结论",
  "错误信息",
];

const rows = payload.rows.map((row) => [
  row.indicator_code,
  row.indicator_name,
  row.indicator_value,
  row.period,
  row.hdw_table,
  row.hdw_flag_field,
  row.flag_position,
  row.field_comment || "未匹配到字段中文注释",
  row.total_rows,
  row.rows_98175,
  row.rows_98176,
  row.rows_null,
  row.rows_other,
  row.equivalent_zero_rows,
  yesNo(row.all_equivalent_zero),
  yesNo(row.all_98176),
  row.flag_classification,
  row.error,
]);

const summaryRows = [
  ["统计对象", `${payload.zero_indicator_count} 个聚合值为 0 的肿瘤画布原子指标`],
  ["FLAG明细行数", payload.flag_row_count],
  ["全部98176", payload.summary["全部98176"] || 0],
  ["全部等价0：98176或NULL", payload.summary["全部等价0：98176或NULL"] || 0],
  ["存在98175", payload.summary["存在98175"] || 0],
  ["聚合判定FLAG中全部98176", payload.select_flag_summary["全部98176"] || 0],
  ["聚合判定FLAG中全部等价0：98176或NULL", payload.select_flag_summary["全部等价0：98176或NULL"] || 0],
  ["聚合判定FLAG中存在98175", payload.select_flag_summary["存在98175"] || 0],
];

sheet.getRangeByIndexes(0, 0, summaryRows.length, 2).values = summaryRows;
sheet.getRangeByIndexes(0, 0, summaryRows.length, 1).format = {
  fill: "#E8EEF7",
  font: { name: "Microsoft YaHei", bold: true, color: "#1F2937", size: 10 },
  borders: { preset: "all", style: "thin", color: "#CBD5E1" },
};
sheet.getRangeByIndexes(0, 1, summaryRows.length, 1).format = {
  font: { name: "Microsoft YaHei", color: "#1F2937", size: 10 },
  borders: { preset: "all", style: "thin", color: "#CBD5E1" },
};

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
sheet.getRange(`${colName(1)}${startRow + 1}:${endCol}${startRow + 1}`).format.rowHeightPx = 42;
sheet.getRange(`${colName(1)}${startRow + 2}:${endCol}${endRow}`).format.rowHeightPx = 72;
sheet.freezePanes.freezeRows(startRow + 1);
sheet.freezePanes.freezeColumns(6);

const widths = [150, 360, 120, 180, 180, 220, 110, 430, 100, 100, 100, 100, 100, 100, 130, 130, 210, 320];
for (let i = 0; i < widths.length; i += 1) {
  sheet.getRangeByIndexes(0, i, endRow, 1).format.columnWidthPx = widths[i];
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});

await fs.mkdir("tmp/tumor_zero_atomic_flag_distribution_previews", { recursive: true });
const preview = await workbook.render({ sheetName: "FLAG拆解统计", range: "A1:R24", scale: 1, format: "png" });
await fs.writeFile("tmp/tumor_zero_atomic_flag_distribution_previews/FLAG拆解统计.png", new Uint8Array(await preview.arrayBuffer()));

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(JSON.stringify({
  output: args.output,
  rows: rows.length,
  columns: headers.length,
  summary: payload.summary,
  selectFlagSummary: payload.select_flag_summary,
  formulaErrors: errors.ndjson,
}, null, 2));
