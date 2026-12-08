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

function hasAny(text, words) {
  return words.some((word) => text.includes(word));
}

function inferBusinessRemodelType(text) {
  const types = [];
  if (hasAny(text, ["TNM", "分期", "病历", "病理诊断", "病理学", "HER2", "KRAS", "EGFR", "PD-L1"])) {
    types.push("病历模板/结构化字段");
  }
  if (hasAny(text, ["评估", "策略", "随访", "计划"])) {
    types.push("评估表单");
  }
  if (hasAny(text, ["ICD-10", "ICD-9", "字典", "value_set", "TERM", "TAG"])) {
    types.push("字典对照");
  }
  if (hasAny(text, ["医嘱", "药", "化疗", "放疗", "靶向", "免疫", "内分泌", "检查", "检验", "影像"])) {
    types.push("业务系统采集/接口字段");
  }
  return types.length ? [...new Set(types)].join(" + ") : "业务采集口径确认";
}

function inferBusinessRemodelWay(text) {
  const actions = [];
  if (hasAny(text, ["TNM", "分期"])) actions.push("补充或规范TNM/分期结构化录入节点");
  if (hasAny(text, ["病理", "HER2", "KRAS", "EGFR", "PD-L1", "分子"])) actions.push("补充病理/分子病理结构化结果采集和映射");
  if (hasAny(text, ["手术", "切除", "活检", "清扫"])) actions.push("维护手术操作编码/术式名称对照");
  if (hasAny(text, ["医嘱", "药", "化疗", "放疗", "靶向", "免疫", "内分泌"])) actions.push("维护治疗医嘱、药品、放化疗项目规则对照");
  if (hasAny(text, ["检查", "超声", "CT", "核磁", "PET", "影像"])) actions.push("维护检查/影像项目字典和检查时间取数规则");
  if (hasAny(text, ["ICD-10", "ICD-9", "字典", "value_set", "TERM", "TAG"])) actions.push("补齐本地字典到标准术语的映射");
  return actions.length ? [...new Set(actions)].join("；") : "由质控科确认业务采集路径，信息科补充结构化采集或字典映射";
}

function decide(row, idx) {
  const status = norm(row[idx["是否出数"]]);
  const missingPrompt = norm(row[idx["缺表提示"]]);
  const repairResult = norm(row[idx["校验修复结果"]]);
  const repairClass = norm(row[idx["修复建议分类"]]);
  const fixed = norm(row[idx["是否已修复"]]);
  const hdwTable = norm(row[idx["HDW表"]]);
  const flags = norm(row[idx["HDW_FLAG字段"]]);
  const text = [
    row[idx["指标名称"]],
    row[idx["业务规范"]],
    row[idx["业务筛选条件"]],
    row[idx["依赖的数据字典"]],
    row[idx["标签需求"]],
    row[idx["校验修复结果"]],
    row[idx["修复建议分类"]],
    row[idx["建议或不建议原因"]],
  ].map(norm).join("\n");

  if (missingPrompt && missingPrompt !== "不缺表") {
    return {
      need: "是",
      type: "数据源接入",
      way: `${missingPrompt}；按现场ODS规范接入缺失源表后，再重跑DF/DWS/ADS并复核。`,
    };
  }

  if (status === "无法校验" && (!hdwTable || !flags)) {
    return {
      need: "否-需补充映射",
      type: "指标到HDW字段映射补充",
      way: "当前不判定业务系统改造；需先补齐该指标对应HDW表和HDW_FLAG字段映射，再连库复核是否出数。",
    };
  }

  if (status === "已出数") {
    return {
      need: "否",
      type: "无需业务系统改造",
      way: "当前HDW结果表已形成98175命中，保留现有业务采集和ETL口径，后续仅需质控科复核口径合理性。",
    };
  }

  if (status === "未出数") {
    if (/是/.test(fixed) || /已修复|关联口径已优化/.test(repairClass)) {
      return {
        need: "否-先复核数据",
        type: "已完成ETL/标签逻辑修复",
        way: "脚本或关联口径已修复，但当前库仍未形成98175组合命中；先复核样本病例和字段填报情况，确认不是样本期内无符合病例后，再判断是否需要业务改造。",
      };
    }
    if (/不建议直接修复|不建议严格修复/.test(repairClass)) {
      return {
        need: "是-需业务确认",
        type: inferBusinessRemodelType(text),
        way: `${inferBusinessRemodelWay(text)}；当前不建议仅靠ETL硬修复，需质控科/医务科确认业务采集规则后实施。`,
      };
    }
    if (/建议修复-待实施|建议修复/.test(repairClass) || /未形成98175/.test(repairResult)) {
      return {
        need: "否-优先ETL修复",
        type: "ETL/标签逻辑待修复",
        way: "当前源表不缺，优先按修复建议调整HDW_FLAG判定逻辑并重跑；修复后仍无命中时，再按业务系统改造路径评估。",
      };
    }
    return {
      need: "是-需业务确认",
      type: inferBusinessRemodelType(text),
      way: `${inferBusinessRemodelWay(text)}；需结合未出数样本确认是业务未采集、字段未填报、字典未映射还是ETL口径问题。`,
    };
  }

  return {
    need: "需复核",
    type: "校验状态未明确",
    way: "先明确是否出数状态和HDW复核结果，再判断业务系统是否需要改造。",
  };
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
for (const required of ["是否需要改造", "改造类型", "改造方式", "是否出数", "缺表提示", "校验修复结果", "修复建议分类", "是否已修复"]) {
  if (idx[required] === undefined) throw new Error(`${required} column not found`);
}

const counts = {};
for (let r = 1; r < values.length; r += 1) {
  const result = decide(values[r], idx);
  values[r][idx["是否需要改造"]] = result.need;
  values[r][idx["改造类型"]] = result.type;
  values[r][idx["改造方式"]] = result.way;
  const key = `${result.need}|${result.type}`;
  counts[key] = (counts[key] || 0) + 1;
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
  if (headers[i] === "业务规范") width = 520;
  if (headers[i] === "改造方式") width = 420;
  if (headers[i] === "改造类型") width = 220;
  if (headers[i] === "是否需要改造") width = 150;
  sheet.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = width;
}

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});
const previewDir = "tmp/tumor_remodel_decision_previews";
await fs.mkdir(previewDir, { recursive: true });
const image = await workbook.render({ sheetName: "校验结果标准输出", range: "V1:AD18", scale: 1, format: "png" });
await fs.writeFile(`${previewDir}/改造判断列.png`, new Uint8Array(await image.arrayBuffer()));

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(JSON.stringify({
  output: args.output,
  rows: rowCount - 1,
  cols: colCount,
  counts,
  formulaErrors: errors.ndjson,
  samples: values.slice(1, 8).map(row => ({
    指标编码: row[idx["指标编码"]],
    是否出数: row[idx["是否出数"]],
    是否需要改造: row[idx["是否需要改造"]],
    改造类型: row[idx["改造类型"]],
    改造方式: row[idx["改造方式"]],
  })),
}, null, 2));
