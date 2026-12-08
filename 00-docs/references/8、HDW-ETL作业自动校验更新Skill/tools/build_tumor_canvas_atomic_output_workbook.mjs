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

function diseaseFromTable(table) {
  const map = {
    onc_qctag_inp_bc: "乳腺癌",
    onc_qctag_inp_lc: "肺癌",
    onc_qctag_inp_hcc: "肝癌",
    onc_qctag_inp_cc: "宫颈癌",
    onc_qctag_inp_gc: "胃癌",
    onc_qctag_inp_crc: "结直肠癌",
    onc_qctag_inp_ec: "食管癌",
    onc_qctag_inp_tc: "甲状腺癌",
    onc_qctag_inp_pc: "前列腺癌",
    onc_qctag_inp_rc: "肾癌",
  };
  return map[table] || "肿瘤专业";
}

function outputStatus(row) {
  if (row.output_state === "正常有值") return "已出数";
  if (row.output_state === "0") return "未出数：HDW层聚合值=0";
  if (row.output_state === "NULL") return "未出数：HDW层聚合结果为NULL";
  return `无法校验：${row.reason || "HDW层SQL未返回可分类结果"}`;
}

function repairCategory(row) {
  if (row.output_state === "正常有值") return "无需修复";
  if (row.output_state === "0") return "需业务确认";
  if (row.output_state === "NULL") return "上游数据治理";
  return "需业务确认";
}

function reformNeed(row) {
  if (row.output_state === "正常有值") return "不需要改造";
  return "需业务确认后判断";
}

function reformType(row) {
  if (row.output_state === "正常有值") return "不涉及改造";
  if (row.output_state === "0") return "上游数据治理";
  if (row.output_state === "NULL") return "数据源接入或上游数据治理";
  return "数据源接入或上游数据治理";
}

function reformWay(row) {
  if (row.output_state === "正常有值") {
    return `不涉及改造：统计期间${row.period}，HDW层聚合值=${row.aggregate_value}，原子指标正常有值。`;
  }
  if (row.output_state === "0") {
    return `需确认统计期间${row.period}内是否真实无命中；如非真实无命中，复核来源字段、FLAG取值和ETL映射。`;
  }
  if (row.output_state === "NULL") {
    return `需确认统计期间${row.period}内目标表是否有数据、关键FLAG是否落地；如源表缺失，补齐对应业务来源表或字段。`;
  }
  return `需处理HDW层SQL执行问题：${row.reason || "未取得可执行结果"}`;
}

async function readFieldComments() {
  const path = "references/modifier-hdw-full-columns/modifier_hdw_full_columns.records.jsonl";
  const text = await fs.readFile(path, "utf8").catch(() => "");
  const comments = new Map();
  for (const line of text.split(/\r?\n/)) {
    if (!line.trim()) continue;
    const item = JSON.parse(line);
    const table = norm(item.source_table_name || item.hdw_table_name).toLowerCase();
    const field = norm(item.source_field_name || item.target_field).toUpperCase();
    if (!table || !field) continue;
    const key = `${table}.${field}`;
    const comment = norm(item.source_field_description || item.target_field_comment || item.business_description);
    if (comment && !comments.has(key)) comments.set(key, comment);
  }
  return comments;
}

function fieldCommentText(row, comments) {
  const parts = [];
  for (const table of row.hdw_tables || []) {
    for (const field of row.hdw_flag_fields || []) {
      const comment = comments.get(`${table}.${field}`);
      if (comment) parts.push(`${field}：${comment}`);
    }
  }
  if (parts.length) return parts.join("\n");
  const fields = (row.hdw_flag_fields || []).join("、");
  return fields
    ? `HDW层SQL涉及FLAG字段：${fields}；未在本地字段注释知识库中匹配到逐字段中文注释。`
    : "不涉及FLAG字段：按HDW层结构化字段或时间条件聚合。";
}

function sourceTableText(row) {
  const items = [];
  for (let i = 0; i < (row.hdw_tables || []).length; i += 1) {
    const table = row.hdw_tables[i];
    const cn = row.hdw_table_cn?.[i] || table;
    items.push(`${cn}（${table.toUpperCase()}）`);
  }
  return items.join("、") || "HDW层SQL未解析到结果表";
}

function buildOutputRow(row, index, columns, comments) {
  const mainTable = row.hdw_tables?.[0] || "";
  const domain = diseaseFromTable(mainTable);
  const flags = row.hdw_flag_fields?.length ? row.hdw_flag_fields.join("、") : "不涉及 FLAG 字段";
  const tableText = sourceTableText(row);
  const status = outputStatus(row);
  const aggregate = row.aggregate_value ?? "NULL";
  const result = row.output_state === "无法校验"
    ? `无法校验：${row.reason}`
    : `已校验：按画布HDW层SQL执行，统计期间${row.period}，聚合值=${aggregate}，出数分类=${row.output_state}。`;
  const reason = row.output_state === "正常有值"
    ? `不建议修复：HDW层SQL可执行且聚合值=${aggregate}，原子指标已有正常出数。`
    : row.output_state === "0"
      ? `需要业务确认：HDW层SQL可执行但聚合值=0，需判断统计期内是否真实无病例或无该业务事件。`
      : row.output_state === "NULL"
        ? `需要业务确认：HDW层SQL可执行但聚合结果为NULL，通常表示统计期内无符合WHERE条件的记录或关键字段未形成可聚合值。`
        : `需要业务确认：${row.reason}`;
  const values = {
    "序号": String(index + 1),
    "专业": "肿瘤专业",
    "所属业务域": domain,
    "指标编码": row.indicator_code,
    "指标名称": row.indicator_name,
    "指标类型": "原子指标",
    "发文指标名称": row.indicator_name,
    "政策要求": `画布原子指标出数校验：统计${row.indicator_name}。`,
    "政策说明": "本次不改写政策口径，直接执行画布生成的HDW层SQL，按返回聚合值判断出数状态。",
    "业务规范": `判断对象：${row.indicator_name}。\n判断条件：执行画布HDW层SQL中的WHERE条件和FLAG转换规则。\n数据证据：统计期间${row.period}，HDW聚合值=${aggregate}，分类=${row.output_state}。`,
    "业务计算标准": "HDW层SQL首列聚合值作为该原子指标出数值；聚合值为NULL归为NULL，聚合值为0归为0，聚合值非0归为正常有值。",
    "业务筛选条件": "以画布HDW层SQL的WHERE条件为准，未额外放宽或改写筛选条件。",
    "统计时间": row.period,
    "数据来源系统": "HOSPITAL_HDW现场库，public HDW结果表",
    "数据来源明细表": tableText,
    "数据来源明细字段": flags,
    "依赖的数据字典": row.hdw_flag_fields?.length ? "HDW FLAG字典：98175=是、98176=否。" : "不依赖数据字典：未解析到FLAG字段。",
    "缺表提示": row.output_state === "无法校验" && /不存在|relation .* does not exist/i.test(row.reason || "")
      ? `缺表：${row.reason}`
      : "不缺表：HDW层SQL可执行，目标结果表存在。",
    "HDW表": (row.hdw_tables || []).map((t) => t.toUpperCase()).join("、"),
    "HDW_FLAG字段": flags,
    "HDW字段中文注释": fieldCommentText(row, comments),
    "是否出数": status,
    "校验修复结果": result,
    "修复建议分类": repairCategory(row),
    "建议或不建议原因": reason,
    "是否已修复": row.output_state === "正常有值"
      ? "不需修复：本次仅校验出数情况，HDW层已有正常聚合值。"
      : "未修复：本次仅校验出数情况，未执行脚本或业务系统改造。",
    "是否需要改造": reformNeed(row),
    "改造类型": reformType(row),
    "改造方式": reformWay(row),
  };
  return columns.map((column) => values[column] ?? "");
}

const args = parseArgs(process.argv.slice(2));
if (!args.json || !args.output) {
  throw new Error("--json and --output are required");
}

const schema = JSON.parse(await fs.readFile("references/validation-output-standard-template/schema.json", "utf8"));
const columns = schema.columns;
const payload = JSON.parse(await fs.readFile(args.json, "utf8"));
const comments = await readFieldComments();
const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(schema.template_file));
const sheet = workbook.worksheets.getItem(schema.standard_sheet);
const oldValues = sheet.getUsedRange(true).values;
const matrix = [columns, ...payload.rows.map((row, index) => buildOutputRow(row, index, columns, comments))];
const rowCount = matrix.length;
const colCount = columns.length;

sheet.getRangeByIndexes(0, 0, rowCount, colCount).values = matrix;
if (oldValues.length > rowCount) {
  sheet.getRangeByIndexes(rowCount, 0, oldValues.length - rowCount, Math.max(colCount, oldValues[0]?.length || colCount)).clear({ applyTo: "all" });
}

sheet.freezePanes.freezeRows(1);
sheet.freezePanes.freezeColumns(3);
sheet.showGridLines = false;
const endCol = colName(colCount);
sheet.getRange(`A1:${endCol}${rowCount}`).format = {
  font: { name: "Microsoft YaHei", size: 10, color: "#1F2937" },
  alignment: { vertical: "top", horizontal: "left" },
  wrapText: true,
  borders: { preset: "all", style: "thin", color: "#D9E2EC" },
};
sheet.getRange(`A1:${endCol}1`).format = {
  fill: "#1F4E78",
  font: { name: "Microsoft YaHei", size: 10, bold: true, color: "#FFFFFF" },
  alignment: { vertical: "middle", horizontal: "center" },
  wrapText: true,
  borders: { preset: "all", style: "thin", color: "#B7C9DA" },
};
sheet.getRange(`A1:${endCol}1`).format.rowHeightPx = 42;
sheet.getRange(`A2:${endCol}${rowCount}`).format.rowHeightPx = 118;

const widths = new Map([
  ["序号", 60],
  ["专业", 110],
  ["所属业务域", 130],
  ["指标编码", 150],
  ["指标名称", 300],
  ["指标类型", 100],
  ["发文指标名称", 300],
  ["政策要求", 320],
  ["政策说明", 320],
  ["业务规范", 420],
  ["业务计算标准", 360],
  ["业务筛选条件", 320],
  ["统计时间", 160],
  ["数据来源系统", 220],
  ["数据来源明细表", 340],
  ["数据来源明细字段", 360],
  ["依赖的数据字典", 260],
  ["缺表提示", 300],
  ["HDW表", 220],
  ["HDW_FLAG字段", 320],
  ["HDW字段中文注释", 460],
  ["是否出数", 180],
  ["校验修复结果", 420],
  ["修复建议分类", 150],
  ["建议或不建议原因", 420],
  ["是否已修复", 260],
  ["是否需要改造", 170],
  ["改造类型", 180],
  ["改造方式", 420],
]);
for (let i = 0; i < columns.length; i += 1) {
  sheet.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = widths.get(columns[i]) || 180;
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});

await fs.mkdir("tmp/tumor_canvas_atomic_output_previews", { recursive: true });
const preview = await workbook.render({ sheetName: schema.standard_sheet, range: "A1:J16", scale: 1, format: "png" });
await fs.writeFile("tmp/tumor_canvas_atomic_output_previews/校验结果标准输出.png", new Uint8Array(await preview.arrayBuffer()));

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(JSON.stringify({
  output: args.output,
  rows: payload.rows.length,
  columns: colCount,
  summary: payload.summary,
  formulaErrors: errors.ndjson,
}, null, 2));
