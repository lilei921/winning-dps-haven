import fs from "node:fs/promises";
import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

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

const workbookPath = process.argv[2];
const csvPath = process.argv[3];
const input = await FileBlob.load(workbookPath);
const workbook = await SpreadsheetFile.importXlsx(input);
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const idx = Object.fromEntries(headers.map((h, i) => [h, i]));

const gapCounts = new Map();
for (const row of values.slice(1)) {
  const value = norm(row[idx["Gap标志"]]);
  gapCounts.set(value, (gapCounts.get(value) || 0) + 1);
}

const csvRows = parseCsv(await fs.readFile(csvPath, "utf8"));
const csvHeaders = csvRows[0].map(norm);
const cidx = Object.fromEntries(csvHeaders.map((h, i) => [h, i]));
const sourceCounts = new Map();
const gapCsvCounts = new Map();
for (const row of csvRows.slice(1)) {
  const source = norm(row[cidx["源系统/源主题表"]]);
  const gap = norm(row[cidx["Gap 标志"]]);
  if (source) sourceCounts.set(source, (sourceCounts.get(source) || 0) + 1);
  if (gap) gapCsvCounts.set(gap, (gapCsvCounts.get(gap) || 0) + 1);
}

console.log(
  JSON.stringify(
    {
      workbookGapCounts: Object.fromEntries(gapCounts),
      indicatorGapCounts: Object.fromEntries(gapCsvCounts),
      sourceSamples: [...sourceCounts.entries()].slice(0, 30),
      workbookSampleRows: values.slice(1, 8).map((row) => ({
        指标编码: row[idx["指标编码"]],
        指标名称: row[idx["指标名称"]],
        Gap标志: row[idx["Gap标志"]],
        数据来源明细表: row[idx["数据来源明细表"]],
      })),
    },
    null,
    2,
  ),
);
