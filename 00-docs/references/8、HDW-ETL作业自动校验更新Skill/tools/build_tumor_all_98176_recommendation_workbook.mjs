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
if (!args.json || !args.output) {
  throw new Error("--json and --output are required");
}

const payload = JSON.parse(await fs.readFile(args.json, "utf8"));
const workbook = Workbook.create();
const sheet = workbook.worksheets.add("全部98176推荐口径");
sheet.showGridLines = false;

const headers = [
  "HDW表",
  "HDW_FLAG字段",
  "字段中文注释",
  "受影响指标数",
  "受影响指标编码",
  "受影响指标名称",
  "统计期间",
  "FLAG样本行数",
  "FLAG_98175行数",
  "FLAG_98176行数",
  "FLAG_NULL行数",
  "推荐候选字段",
  "候选字段类型",
  "候选字段中文注释",
  "候选字段98175行数",
  "候选字段非空行数",
  "候选字段样例值",
  "推荐口径",
  "证据说明",
  "修复建议",
  "候选字段检查数",
  "候选Top3明细",
];

const rows = payload.rows.map((row) => [
  row.hdw_table,
  row.hdw_flag_field,
  row.field_comment,
  row.affected_indicator_count,
  row.affected_indicator_codes,
  row.affected_indicator_names,
  row.period,
  row.flag_total_rows,
  row.flag_rows_98175,
  row.flag_rows_98176,
  row.flag_rows_null,
  row.recommended_candidate_field,
  row.candidate_type,
  row.candidate_comment,
  row.candidate_rows_98175,
  row.candidate_rows_non_empty,
  row.candidate_sample_values,
  row.recommendation,
  row.evidence,
  row.repair_suggestion,
  row.candidate_checked_count,
  row.candidate_top3,
]);

const summaryRows = [
  ["专业", payload.profession],
  ["统计对象", "115个聚合值为0的画布原子指标中，聚合判定FLAG为全部98176或98176/NULL的字段"],
  ["聚合FLAG明细行数", payload.summary.all_98176_flag_rows],
  ["去重HDW_FLAG字段数", payload.summary.unique_hdw_flag_count],
  ["已给出有数据推荐口径字段数", payload.summary.with_recommended_candidate_count],
  ["未找到同范围候选字段数", payload.summary.without_recommended_candidate_count],
  ["涉及HDW表数", payload.summary.table_count],
  ["生成时间", payload.generated_at],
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
sheet.getRange(`${colName(1)}${startRow + 2}:${endCol}${endRow}`).format.rowHeightPx = 96;
sheet.freezePanes.freezeRows(startRow + 1);
sheet.freezePanes.freezeColumns(2);

const widths = [
  170, 230, 360, 110, 300, 360, 170, 100, 110, 110, 100,
  230, 160, 300, 130, 130, 260, 430, 430, 430, 120, 520,
];
for (let i = 0; i < widths.length; i += 1) {
  sheet.getRangeByIndexes(0, i, endRow, 1).format.columnWidthPx = widths[i];
}

sheet.getRange(`${colName(8)}${startRow + 2}:${colName(11)}${endRow}`).format.alignment = {
  vertical: "top",
  horizontal: "right",
};
sheet.getRange(`${colName(15)}${startRow + 2}:${colName(16)}${endRow}`).format.alignment = {
  vertical: "top",
  horizontal: "right",
};

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});

await fs.mkdir("tmp/tumor_all_98176_recommendation_previews", { recursive: true });
const preview = await workbook.render({
  sheetName: "全部98176推荐口径",
  range: "A1:V24",
  scale: 1,
  format: "png",
});
await fs.writeFile(
  "tmp/tumor_all_98176_recommendation_previews/全部98176推荐口径.png",
  new Uint8Array(await preview.arrayBuffer()),
);

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(JSON.stringify({
  output: args.output,
  rows: rows.length,
  columns: headers.length,
  summary: payload.summary,
  formulaErrors: errors.ndjson,
}, null, 2));
