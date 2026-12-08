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

const preferredOrder = [
  "序号",
  "专业",
  "所属业务域",
  "指标编码",
  "指标清单编码",
  "画布编码匹配状态",
  "画布编码匹配说明",
  "指标名称",
  "指标类型",
  "发文指标名称",
  "政策要求",
  "政策计算公式",
  "政策说明",
  "指标意义",
  "业务规范",
  "业务计算标准",
  "业务筛选条件",
  "统计口径",
  "统计时间",
  "事件时间字段",
  "数据来源系统",
  "数据来源明细表",
  "数据来源明细字段",
  "来源确认依据",
  "依赖的数据字典",
  "依赖标准术语",
  "标签需求",
  "主实体",
  "事实粒度",
  "唯一键",
  "分析维度",
  "Gap标志",
  "HDW表",
  "HDW_FLAG字段",
  "HDW字段中文注释",
  "SQL片段",
  "ADS结果",
  "DWS结果",
  "HDW结果",
  "是否出数",
  "ADS校验状态",
  "DWS校验状态",
  "HDW校验状态",
  "数据质量问题",
  "校验修复结果",
  "修复建议分类",
  "建议或不建议原因",
  "是否已修复",
  "修复状态说明",
  "当前库98175命中数_全表_复核",
  "当前库98175命中数_IS_DEL0_复核",
  "是否需要改造",
  "改造类型",
  "改造方式",
  "协同建议",
  "质控科核对状态",
  "医务科核对状态",
  "流水线核对状态",
  "海豚调度重跑dt",
  "海豚调度重跑flag",
  "海豚调度DWS重跑结果",
  "海豚调度ADS重跑结果",
  "海豚调度重跑总结果",
  "备注",
];

const compactWidths = new Map([
  ["序号", 60],
  ["专业", 150],
  ["所属业务域", 210],
  ["指标编码", 170],
  ["指标清单编码", 220],
  ["画布编码匹配状态", 130],
  ["指标类型", 100],
  ["统计时间", 130],
  ["事件时间字段", 150],
  ["主实体", 130],
  ["事实粒度", 130],
  ["唯一键", 150],
  ["分析维度", 200],
  ["Gap标志", 110],
  ["HDW表", 160],
  ["HDW_FLAG字段", 170],
  ["ADS结果", 90],
  ["DWS结果", 90],
  ["HDW结果", 90],
  ["是否出数", 110],
  ["ADS校验状态", 120],
  ["DWS校验状态", 120],
  ["HDW校验状态", 120],
  ["是否已修复", 110],
  ["当前库98175命中数_全表_复核", 180],
  ["当前库98175命中数_IS_DEL0_复核", 190],
  ["是否需要改造", 130],
  ["改造类型", 150],
  ["海豚调度重跑dt", 130],
  ["海豚调度重跑flag", 130],
  ["海豚调度DWS重跑结果", 150],
  ["海豚调度ADS重跑结果", 150],
  ["海豚调度重跑总结果", 150],
]);

const wideWidths = new Map([
  ["指标名称", 260],
  ["发文指标名称", 260],
  ["政策要求", 360],
  ["政策计算公式", 360],
  ["政策说明", 360],
  ["指标意义", 280],
  ["业务规范", 320],
  ["业务计算标准", 340],
  ["业务筛选条件", 300],
  ["统计口径", 340],
  ["数据来源系统", 260],
  ["数据来源明细表", 300],
  ["数据来源明细字段", 420],
  ["来源确认依据", 360],
  ["依赖的数据字典", 260],
  ["依赖标准术语", 260],
  ["标签需求", 260],
  ["HDW字段中文注释", 260],
  ["SQL片段", 520],
  ["数据质量问题", 320],
  ["校验修复结果", 320],
  ["修复建议分类", 180],
  ["建议或不建议原因", 360],
  ["修复状态说明", 300],
  ["改造方式", 320],
  ["协同建议", 360],
  ["质控科核对状态", 150],
  ["医务科核对状态", 150],
  ["流水线核对状态", 150],
  ["备注", 260],
]);

const input = await FileBlob.load(args.input);
const workbook = await SpreadsheetFile.importXlsx(input);

const standard = workbook.worksheets.getItem("校验结果标准输出");
const values = standard.getUsedRange(true).values;
const currentHeaders = values[0].map(norm);
const currentIndex = Object.fromEntries(currentHeaders.map((header, i) => [header, i]));
const orderedHeaders = [
  ...preferredOrder.filter((header) => currentIndex[header] !== undefined),
  ...currentHeaders.filter((header) => !preferredOrder.includes(header)),
];

const reordered = values.map((row, rowIndex) => {
  if (rowIndex === 0) return orderedHeaders;
  return orderedHeaders.map((header) => row[currentIndex[header]] ?? "");
});

const rowCount = reordered.length;
const colCount = orderedHeaders.length;
standard.getRangeByIndexes(0, 0, rowCount, colCount).values = reordered;
standard.freezePanes.freezeRows(1);
standard.freezePanes.freezeColumns(3);
standard.showGridLines = false;

const fullAddress = `A1:${colName(colCount)}${rowCount}`;
standard.getRange(fullAddress).format = {
  font: { name: "Microsoft YaHei", size: 10, color: "#1F2937" },
  alignment: { vertical: "top", horizontal: "left" },
  wrapText: true,
  borders: { preset: "all", style: "thin", color: "#D9E2EC" },
};
standard.getRange(`A1:${colName(colCount)}1`).format = {
  fill: "#1F4E78",
  font: { name: "Microsoft YaHei", size: 10, bold: true, color: "#FFFFFF" },
  alignment: { vertical: "middle", horizontal: "center" },
  wrapText: true,
  borders: { preset: "all", style: "thin", color: "#B7C9DA" },
};
standard.getRange(`A1:${colName(colCount)}1`).format.rowHeightPx = 40;
standard.getRange(`A2:${colName(colCount)}${rowCount}`).format.rowHeightPx = 64;

for (let i = 0; i < orderedHeaders.length; i += 1) {
  const header = orderedHeaders[i];
  const width = compactWidths.get(header) || wideWidths.get(header) || 180;
  standard.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = width;
}

// Align result/status columns to the center for quick scanning.
for (const header of [
  "ADS结果",
  "DWS结果",
  "HDW结果",
  "是否出数",
  "是否已修复",
  "是否需要改造",
  "海豚调度重跑dt",
  "海豚调度重跑flag",
]) {
  const col = orderedHeaders.indexOf(header);
  if (col >= 0) {
    standard.getRangeByIndexes(1, col, rowCount - 1, 1).format = {
      alignment: { vertical: "top", horizontal: "center" },
      wrapText: true,
    };
  }
}

// Keep the supporting sheets visually consistent.
for (const sheetName of workbook.worksheets.items.map((sheet) => sheet.name)) {
  if (sheetName === "校验结果标准输出") continue;
  const sheet = workbook.worksheets.getItem(sheetName);
  const used = sheet.getUsedRange(true);
  if (!used) continue;
  const range = used.address.split("!").pop() || used.address;
  sheet.showGridLines = false;
  sheet.freezePanes.freezeRows(1);
  sheet.getRange(range).format = {
    font: { name: "Microsoft YaHei", size: 10, color: "#1F2937" },
    alignment: { vertical: "top", horizontal: "left" },
    wrapText: true,
    borders: { preset: "all", style: "thin", color: "#D9E2EC" },
  };
  const lastCol = range.match(/:([A-Z]+)\d+$/)?.[1] || "H";
  sheet.getRange(`A1:${lastCol}1`).format = {
    fill: "#1F4E78",
    font: { name: "Microsoft YaHei", size: 10, bold: true, color: "#FFFFFF" },
    alignment: { vertical: "middle", horizontal: "center" },
    wrapText: true,
  };
}

const formulaErrors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});
const previewDir = "tmp/tumor_template_layout_previews";
await fs.mkdir(previewDir, { recursive: true });
for (const sheetName of [
  "肿瘤专业_三层均为0原子指标_HDW_FLAG字段明细_981",
  "校验结果标准输出",
  "协同流程与填写规则",
]) {
  const image = await workbook.render({ sheetName, range: "A1:J18", scale: 1, format: "png" });
  await fs.writeFile(
    `${previewDir}/${sheetName.replace(/[\\/:*?"<>|]/g, "_")}.png`,
    new Uint8Array(await image.arrayBuffer()),
  );
}

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(
  JSON.stringify(
    {
      output: args.output,
      rows: rowCount - 1,
      cols: colCount,
      firstColumns: orderedHeaders.slice(0, 12),
      lastColumns: orderedHeaders.slice(-8),
      formulaErrors: formulaErrors.ndjson,
    },
    null,
    2,
  ),
);
