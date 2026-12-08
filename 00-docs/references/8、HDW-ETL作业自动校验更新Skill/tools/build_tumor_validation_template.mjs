import fs from "node:fs/promises";
import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

const templatePath = "C:/Users/Administrator/Desktop/肿瘤专业校验结果.xlsx";
const dataPath = "tmp/tumor_validation_template_data.json";
const outputPath = "C:/Users/Administrator/Desktop/肿瘤专业校验结果_标准输出模板.xlsx";

function colName(n) {
  let s = "";
  while (n > 0) {
    const m = (n - 1) % 26;
    s = String.fromCharCode(65 + m) + s;
    n = Math.floor((n - m) / 26);
  }
  return s;
}

function value(v) {
  if (v === undefined || v === null) return "";
  return String(v);
}

const data = JSON.parse(await fs.readFile(dataPath, "utf8"));
const input = await FileBlob.load(templatePath);
const workbook = await SpreadsheetFile.importXlsx(input);

const headers = [
  "序号",
  "专业",
  "指标编码",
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
  "数据来源明细字段",
  "依赖的数据字典",
  "依赖标准术语",
  "标签需求",
  "主实体",
  "事实粒度",
  "唯一键",
  "是否出数",
  "ADS结果",
  "DWS结果",
  "HDW结果",
  "数据质量问题",
  "是否需要改造",
  "改造类型",
  "改造方式",
  "协同建议",
  "质控科核对状态",
  "医务科核对状态",
  "流水线核对状态",
  "分析维度",
  "Gap标志",
  "备注",
];

const standard = workbook.worksheets.add("校验结果标准输出");
standard.showGridLines = false;
const rows = [
  headers,
  ...data.rows.map((row) => headers.map((header) => value(row[header]))),
];
const rowCount = rows.length;
const colCount = headers.length;
standard.getRangeByIndexes(0, 0, rowCount, colCount).values = rows;
standard.freezePanes.freezeRows(1);

const fullAddress = `A1:${colName(colCount)}${rowCount}`;
const fullRange = standard.getRange(fullAddress);
fullRange.format = {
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
standard.getRange(`A2:${colName(colCount)}${rowCount}`).format.rowHeightPx = 72;

const widths = [
  60, 150, 210, 240, 90, 240, 340, 360, 360, 260,
  300, 320, 260, 320, 160, 160, 220, 320, 220, 220,
  220, 160, 160, 160, 100, 90, 90, 90, 300, 120,
  180, 300, 320, 140, 140, 150, 240, 180, 240,
];
for (let i = 0; i < colCount; i += 1) {
  standard.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = widths[i] || 160;
}

standard.tables.add(fullAddress, true, "TumorValidationStandardOutput");

const rule = workbook.worksheets.add("协同流程与填写规则");
rule.showGridLines = false;
const ruleRows = [
  ["模块", "标准内容", "填写规则"],
  ["基本信息", "专业、指标名称、政策要求、政策计算公式", "来自指标清单_V1.2.csv，作为与医院业务科室协同的基线。"],
  ["业务标准", "业务规范、业务计算标准", "优先采用指标清单中的业务口径；如现场口径不同，由质控科确认后修订。"],
  ["计算标准", "统计口径、数据来源系统、数据来源明细字段、依赖的数据字典", "先从业务系统字典、ODS落地字段、DF/DWS/ADS脚本链路确认，不使用HDW public结果表倒推业务来源。"],
  ["数据质量信息", "是否出数、是否需要改造", "执行ADS/DWS/HDW/ODS分层校验后填写；无结果、全0、全空、98175/98176异常需记录原因。"],
  ["改造信息", "是否需要改造、改造类型、改造方式", "按问题原因选择病历模板、系统功能、评估表单、接口采集、字典对照、数据集成等类型。"],
  ["协同流程", "质控科先核对口径和改造方案", "清单形成后先由质控科确认政策口径、业务口径和改造建议。"],
  ["协同流程", "联合质控科和医务科提升数据质量", "对需要改造的指标，联合医务科确认业务责任、录入流程、模板节点和系统改造方案。"],
  ["流水线核对", "核对数据、改造系统、复核结果", "按待校验、已校验、待质控确认、待医务确认、改造中、改造完成、已复核通过推进。"],
  ["状态枚举", "是否出数", "待校验、是、否、部分出数、异常。"],
  ["状态枚举", "是否需要改造", "待判断、是、否。"],
  ["状态枚举", "改造类型", "病历模板、系统功能、评估表单、接口采集、字典对照、数据集成、无需改造、待判断。"],
];
rule.getRangeByIndexes(0, 0, ruleRows.length, 3).values = ruleRows;
rule.freezePanes.freezeRows(1);
rule.getRange(`A1:C${ruleRows.length}`).format = {
  font: { name: "Microsoft YaHei", size: 10, color: "#1F2937" },
  wrapText: true,
  alignment: { vertical: "top", horizontal: "left" },
  borders: { preset: "all", style: "thin", color: "#D9E2EC" },
};
rule.getRange("A1:C1").format = {
  fill: "#38761D",
  font: { name: "Microsoft YaHei", size: 10, bold: true, color: "#FFFFFF" },
  alignment: { vertical: "middle", horizontal: "center" },
};
rule.getRange("A:A").format.columnWidthPx = 120;
rule.getRange("B:B").format.columnWidthPx = 280;
rule.getRange("C:C").format.columnWidthPx = 680;
rule.getRange(`A2:C${ruleRows.length}`).format.rowHeightPx = 56;
rule.tables.add(`A1:C${ruleRows.length}`, true, "ValidationRules");

const inspect = await workbook.inspect({
  kind: "sheet,table",
  maxChars: 6000,
  tableMaxRows: 4,
  tableMaxCols: 8,
  tableMaxCellChars: 100,
});
console.log(inspect.ndjson);

const preview1 = await workbook.render({
  sheetName: "校验结果标准输出",
  range: "A1:J12",
  scale: 1,
  format: "png",
});
await fs.mkdir("tmp", { recursive: true });
await fs.writeFile("tmp/tumor_validation_standard_preview.png", new Uint8Array(await preview1.arrayBuffer()));

const preview2 = await workbook.render({
  sheetName: "协同流程与填写规则",
  autoCrop: "all",
  scale: 1,
  format: "png",
});
await fs.writeFile("tmp/tumor_validation_rules_preview.png", new Uint8Array(await preview2.arrayBuffer()));

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 100 },
  summary: "formula error scan",
});
console.log(errors.ndjson);

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(outputPath);
console.log(JSON.stringify({ outputPath, records: data.record_count, sheetsAdded: 2 }, null, 2));
