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
  return norm(value).split(/[;\n,，、；]+/).map((item) => item.trim()).filter(Boolean);
}

const tableNameCn = new Map([
  ["ods_win60.exam_register_item", "检查登记项目明细"],
  ["ods_win60.exam_report", "检查报告"],
  ["ods_win60.exam_task", "检查任务"],
  ["ods_win60.inp_cli_order_item", "住院医嘱项目明细"],
  ["ods_win60.inp_patient_enc_diagnosis", "住院就诊诊断明细"],
  ["ods_win60.inpatient_emr_section", "住院电子病历段落"],
  ["ods_win60.inpatient_encounter", "住院就诊记录"],
  ["ods_win60.inpatient_record", "住院病案记录"],
  ["ods_win60.mahp_dmts_chemotherapy", "病案首页肿瘤化疗信息"],
  ["ods_win60.mahp_dmts_clinical_diagnosis", "病案首页临床诊断信息"],
  ["ods_win60.mahp_dmts_clinical_operation", "病案首页临床手术操作信息"],
  ["ods_win60.mahp_dmts_exam", "病案首页检查信息"],
  ["ods_win60.mahp_dmts_main", "病案首页主表"],
  ["ods_win60.mahp_dmts_tumour", "病案首页肿瘤专病信息"],
  ["ods_wn_lis.mis_sample", "临床检验微生物样本信息"],
  ["ods_wn_sm.th_busi_doc_anaes_rec", "手麻麻醉记录单"],
  ["ods_wn_sm.th_busi_evt_opt_opername", "手麻已施手术明细"],
  ["ods_wn_sm.th_busi_operation_info", "手麻手术信息表"],
]);

function toChinese(value) {
  const items = splitTables(value);
  const translated = items.map((item) => {
    const key = item.toLowerCase();
    return tableNameCn.get(key) || `${item}（待补中文名）`;
  });
  return [...new Set(translated)].join("\n");
}

const args = parseArgs(process.argv.slice(2));
if (!args.input || !args.output) {
  throw new Error("--input and --output are required");
}

const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(args.input));
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const idx = Object.fromEntries(headers.map((header, i) => [header, i]));
if (idx["数据来源明细表"] === undefined) {
  throw new Error("数据来源明细表 column not found");
}

const unmapped = new Set();
for (let r = 1; r < values.length; r += 1) {
  for (const item of splitTables(values[r][idx["数据来源明细表"]])) {
    if (!tableNameCn.has(item.toLowerCase())) unmapped.add(item);
  }
  values[r][idx["数据来源明细表"]] = toChinese(values[r][idx["数据来源明细表"]]);
}

const rowCount = values.length;
const colCount = headers.length;
sheet.getRangeByIndexes(0, 0, rowCount, colCount).values = values;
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
for (let i = 0; i < headers.length; i += 1) {
  let width = 180;
  if (headers[i] === "数据来源明细表") width = 300;
  if (headers[i] === "数据来源明细字段") width = 420;
  if (headers[i] === "业务规范") width = 520;
  if (headers[i] === "改造方式") width = 420;
  sheet.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = width;
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});
const englishTableHits = await workbook.inspect({
  kind: "match",
  searchTerm: "ods_|th_busi_|mahp_|inpatient_|inp_|exam_|mis_",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});
const previewDir = "tmp/tumor_source_table_chinese_previews";
await fs.mkdir(previewDir, { recursive: true });
const image = await workbook.render({ sheetName: "校验结果标准输出", range: "M1:P18", scale: 1, format: "png" });
await fs.writeFile(`${previewDir}/数据来源明细表.png`, new Uint8Array(await image.arrayBuffer()));

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(JSON.stringify({
  output: args.output,
  rows: rowCount - 1,
  cols: colCount,
  unmapped: [...unmapped],
  formulaErrors: errors.ndjson,
  englishTableHits: englishTableHits.ndjson,
  samples: values.slice(1, 6).map((row) => row[idx["数据来源明细表"]]),
}, null, 2));
