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

const args = parseArgs(process.argv.slice(2));
if (!args.input || !args.output) {
  throw new Error("--input and --output are required");
}

const removeColumns = new Set([
  "指标清单编码",
  "画布编码匹配状态",
  "画布编码匹配说明",
  "政策计算公式",
  "指标意义",
  "统计口径",
  "事件时间字段",
  "来源确认依据",
  "依赖标准术语",
  "主实体",
  "事实粒度",
  "唯一键",
  "分析维度",
  "ADS校验状态",
  "DWS校验状态",
  "HDW校验状态",
  "数据质量问题",
  "当前库98175命中数_全表_复核",
  "当前库98175命中数_IS_DEL0_复核",
  "质控科核对状态",
  "医务科核对状态",
  "流水线核对状态",
  "海豚调度重跑dt",
  "海豚调度重跑flag",
  "海豚调度DWS重跑结果",
  "海豚调度ADS重跑结果",
  "海豚调度重跑总结果",
]);

const compactWidths = new Map([
  ["序号", 60],
  ["专业", 150],
  ["所属业务域", 210],
  ["指标编码", 170],
  ["指标类型", 100],
  ["统计时间", 130],
  ["Gap标志", 110],
  ["HDW表", 160],
  ["HDW_FLAG字段", 170],
  ["ADS结果", 90],
  ["DWS结果", 90],
  ["HDW结果", 90],
  ["是否出数", 110],
  ["是否已修复", 110],
  ["是否需要改造", 130],
  ["改造类型", 150],
]);

const wideWidths = new Map([
  ["指标名称", 260],
  ["发文指标名称", 260],
  ["政策要求", 360],
  ["政策说明", 360],
  ["业务规范", 320],
  ["业务计算标准", 340],
  ["业务筛选条件", 300],
  ["数据来源系统", 260],
  ["数据来源明细表", 300],
  ["数据来源明细字段", 420],
  ["依赖的数据字典", 260],
  ["标签需求", 260],
  ["HDW字段中文注释", 260],
  ["SQL片段", 520],
  ["校验修复结果", 320],
  ["修复建议分类", 180],
  ["建议或不建议原因", 360],
  ["修复状态说明", 300],
  ["改造方式", 320],
  ["协同建议", 360],
  ["备注", 260],
]);

const input = await FileBlob.load(args.input);
const workbook = await SpreadsheetFile.importXlsx(input);
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const keptIndexes = headers
  .map((header, index) => ({ header, index }))
  .filter(({ header }) => !removeColumns.has(header));
const missingRemoveColumns = [...removeColumns].filter((header) => !headers.includes(header));

const reduced = values.map((row, rowIndex) => {
  if (rowIndex === 0) return keptIndexes.map(({ header }) => header);
  return keptIndexes.map(({ index }) => row[index] ?? "");
});

const rowCount = reduced.length;
const colCount = reduced[0].length;
sheet.getRangeByIndexes(0, 0, rowCount, colCount).values = reduced;
if (headers.length > colCount) {
  const clearStart = colCount;
  sheet
    .getRangeByIndexes(0, clearStart, rowCount, headers.length - colCount)
    .clear({ applyTo: "all" });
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
  borders: { preset: "all", style: "thin", color: "#B7C9DA" },
};
sheet.getRange(`A1:${colName(colCount)}1`).format.rowHeightPx = 40;
sheet.getRange(`A2:${colName(colCount)}${rowCount}`).format.rowHeightPx = 64;

for (let i = 0; i < reduced[0].length; i += 1) {
  const header = reduced[0][i];
  const width = compactWidths.get(header) || wideWidths.get(header) || 180;
  sheet.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = width;
}

for (const header of ["ADS结果", "DWS结果", "HDW结果", "是否出数", "是否已修复", "是否需要改造"]) {
  const col = reduced[0].indexOf(header);
  if (col >= 0) {
    sheet.getRangeByIndexes(1, col, rowCount - 1, 1).format = {
      alignment: { vertical: "top", horizontal: "center" },
      wrapText: true,
    };
  }
}

const formulaErrors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});

const previewDir = "tmp/tumor_template_trimmed_previews";
await fs.mkdir(previewDir, { recursive: true });
const image = await workbook.render({
  sheetName: "校验结果标准输出",
  range: `A1:${colName(Math.min(colCount, 10))}18`,
  scale: 1,
  format: "png",
});
await fs.writeFile(`${previewDir}/校验结果标准输出.png`, new Uint8Array(await image.arrayBuffer()));

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(
  JSON.stringify(
    {
      output: args.output,
      rows: rowCount - 1,
      beforeColumns: headers.length,
      afterColumns: colCount,
      removedColumns: headers.filter((header) => removeColumns.has(header)),
      missingRemoveColumns,
      remainingHeaders: reduced[0],
      formulaErrors: formulaErrors.ndjson,
    },
    null,
    2,
  ),
);
