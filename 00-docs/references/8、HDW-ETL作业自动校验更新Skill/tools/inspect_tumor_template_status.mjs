import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

function norm(value) {
  return String(value ?? "").trim();
}

const path = process.argv[2];
const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(path));
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const idx = Object.fromEntries(headers.map((h, i) => [h, i]));
const counts = {};
const tableFlags = new Map();
for (const row of values.slice(1)) {
  const status = norm(row[idx["是否出数"]]) || "<空>";
  counts[status] = (counts[status] || 0) + 1;
  const table = norm(row[idx["HDW表"]]);
  const flag = norm(row[idx["HDW_FLAG字段"]]);
  if (table && flag) tableFlags.set(`${table}.${flag}`, (tableFlags.get(`${table}.${flag}`) || 0) + 1);
}
console.log(JSON.stringify({
  rows: values.length - 1,
  columns: headers.length,
  statusCounts: counts,
  tableFlagCount: tableFlags.size,
  tableFlagSamples: [...tableFlags.entries()].slice(0, 30),
  sampleRows: values.slice(1, 8).map(row => ({
    指标编码: row[idx["指标编码"]],
    HDW表: row[idx["HDW表"]],
    HDW_FLAG字段: row[idx["HDW_FLAG字段"]],
    ADS结果: row[idx["ADS结果"]],
    DWS结果: row[idx["DWS结果"]],
    HDW结果: row[idx["HDW结果"]],
    是否出数: row[idx["是否出数"]],
  })),
}, null, 2));
