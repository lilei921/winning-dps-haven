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

function stripBom(text) {
  return text.charCodeAt(0) === 0xfeff ? text.slice(1) : text;
}

function parseCsv(text) {
  const rows = [];
  let row = [];
  let cell = "";
  let inQuotes = false;
  const data = stripBom(text);
  for (let i = 0; i < data.length; i += 1) {
    const ch = data[i];
    if (inQuotes) {
      if (ch === '"') {
        if (data[i + 1] === '"') {
          cell += '"';
          i += 1;
        } else {
          inQuotes = false;
        }
      } else {
        cell += ch;
      }
    } else if (ch === '"') {
      inQuotes = true;
    } else if (ch === ",") {
      row.push(cell);
      cell = "";
    } else if (ch === "\n") {
      row.push(cell.replace(/\r$/, ""));
      rows.push(row);
      row = [];
      cell = "";
    } else {
      cell += ch;
    }
  }
  row.push(cell.replace(/\r$/, ""));
  if (row.length > 1 || norm(row[0])) rows.push(row);
  return rows;
}

function splitSources(value) {
  return norm(value)
    .split(/[;；,\n、]+/)
    .map((item) => norm(item))
    .filter((item) => item && item !== "/");
}

function normalizeTableToken(value) {
  return norm(value).toLowerCase();
}

function isSourceSatisfied(required, existingTables) {
  const existing = existingTables.map(normalizeTableToken);
  const candidates = SOURCE_TABLE_EQUIVALENTS[required] || [required];
  return candidates.some((candidate) => existing.some((table) => table.includes(candidate.toLowerCase())));
}

function ensureColumn(headers, name, afterName) {
  const existing = headers.indexOf(name);
  if (existing >= 0) return existing;
  const afterIndex = headers.indexOf(afterName);
  const insertAt = afterIndex >= 0 ? afterIndex + 1 : headers.length;
  headers.splice(insertAt, 0, name);
  return insertAt;
}

function rowByHeaders(row, headers, sourceHeaders) {
  const sourceIndex = Object.fromEntries(sourceHeaders.map((header, i) => [header, i]));
  return headers.map((header) => row[sourceIndex[header]] ?? "");
}

const SOURCE_TABLE_EQUIVALENTS = {
  "HIS.IP_DISCHARGE": [
    "ods_win60.inpatient_encounter",
    "ods_win60.inp_patient_enc_diagnosis",
    "ods_win60.mahp_dmts_main",
  ],
  "EMR.IP_VISIT": [
    "ods_win60.inpatient_record",
    "ods_win60.inpatient_emr_section",
    "ods_win60.mahp_dmts_tumour",
  ],
};

const args = parseArgs(process.argv.slice(2));
if (!args.input || !args.output || !args.fullTemplate || !args.csv) {
  throw new Error("--input, --output, --fullTemplate and --csv are required");
}

const csvRows = parseCsv(await fs.readFile(args.csv, "utf8"));
const csvHeaders = csvRows[0].map(norm);
const csvIndex = Object.fromEntries(csvHeaders.map((header, i) => [header, i]));
const indicatorSourcesByOriginalCode = new Map();
for (const row of csvRows.slice(1)) {
  const code = norm(row[csvIndex["指标编码"]]);
  if (!code) continue;
  indicatorSourcesByOriginalCode.set(code, {
    gap: norm(row[csvIndex["Gap 标志"]]),
    sources: splitSources(row[csvIndex["源系统/源主题表"]]),
  });
}

const fullWorkbook = await SpreadsheetFile.importXlsx(await FileBlob.load(args.fullTemplate));
const fullSheet = fullWorkbook.worksheets.getItem("校验结果标准输出");
const fullValues = fullSheet.getUsedRange(true).values;
const fullHeaders = fullValues[0].map(norm);
const fullIndex = Object.fromEntries(fullHeaders.map((header, i) => [header, i]));
const originalCodeByCanvasCode = new Map();
for (const row of fullValues.slice(1)) {
  const canvasCode = norm(row[fullIndex["指标编码"]]);
  const originalCode = norm(row[fullIndex["指标清单编码"]]);
  if (canvasCode && originalCode && !originalCodeByCanvasCode.has(canvasCode)) {
    originalCodeByCanvasCode.set(canvasCode, originalCode);
  }
}

const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(args.input));
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const originalHeaders = values[0].map(norm);
const headers = [...originalHeaders];
const gapCol = headers.indexOf("Gap标志");
if (gapCol < 0) throw new Error("Gap标志 column not found");
headers[gapCol] = "缺表标志";
ensureColumn(headers, "缺表提示", "缺表标志");
ensureColumn(headers, "建议接入源表", "缺表提示");

const rebuilt = [headers];
const hidx = Object.fromEntries(headers.map((header, i) => [header, i]));
const sourceHeaders = originalHeaders.map((header) => (header === "Gap标志" ? "缺表标志" : header));
const sourceIdx = Object.fromEntries(sourceHeaders.map((header, i) => [header, i]));

let missingRows = 0;
for (const row of values.slice(1)) {
  const out = rowByHeaders(row, headers, sourceHeaders);
  const canvasCode = norm(out[hidx["指标编码"]]);
  const originalCode = originalCodeByCanvasCode.get(canvasCode) || canvasCode;
  const indicator = indicatorSourcesByOriginalCode.get(originalCode);
  const requiredSources = indicator?.sources || [];
  const existingTables = splitSources(out[hidx["数据来源明细表"]]);
  const missingSources = requiredSources.filter((source) => !isSourceSatisfied(source, existingTables));

  if (missingSources.length) {
    out[hidx["缺表标志"]] = "是";
    out[hidx["缺表提示"]] = `现有数据来源表未覆盖指标清单要求的源主题表：${missingSources.join("；")}。`;
    out[hidx["建议接入源表"]] = missingSources.join("\n");
    missingRows += 1;
  } else if (requiredSources.length) {
    out[hidx["缺表标志"]] = "否";
    out[hidx["缺表提示"]] = `指标清单要求源主题表 ${requiredSources.join("；")}，当前已由现场 ODS 表覆盖。`;
    out[hidx["建议接入源表"]] = "";
  } else {
    out[hidx["缺表标志"]] = "否";
    out[hidx["缺表提示"]] = "指标清单未指定额外源主题表；按当前 DF/ODS 来源表判断暂无缺表。";
    out[hidx["建议接入源表"]] = "";
  }
  rebuilt.push(out);
}

const rowCount = rebuilt.length;
const colCount = headers.length;
sheet.getRangeByIndexes(0, 0, rowCount, colCount).values = rebuilt;
if (originalHeaders.length > colCount) {
  sheet.getRangeByIndexes(0, colCount, rowCount, originalHeaders.length - colCount).clear({ applyTo: "all" });
}

sheet.freezePanes.freezeRows(1);
sheet.freezePanes.freezeColumns(3);
sheet.showGridLines = false;
const fullAddress = `A1:${colName(colCount)}${rowCount}`;
sheet.getRange(fullAddress).format = {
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

const widths = new Map([
  ["缺表标志", 110],
  ["缺表提示", 360],
  ["建议接入源表", 260],
  ["数据来源明细表", 300],
  ["数据来源明细字段", 420],
  ["SQL片段", 520],
]);
for (let i = 0; i < headers.length; i += 1) {
  sheet.getRangeByIndexes(0, i, rowCount, 1).format.columnWidthPx = widths.get(headers[i]) || 180;
}

const formulaErrors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});

const previewDir = "tmp/tumor_template_missing_table_previews";
await fs.mkdir(previewDir, { recursive: true });
const image = await workbook.render({
  sheetName: "校验结果标准输出",
  range: "A1:L18",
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
      columns: colCount,
      missingRows,
      satisfiedRows: rowCount - 1 - missingRows,
      formulaErrors: formulaErrors.ndjson,
      headers,
    },
    null,
    2,
  ),
);
