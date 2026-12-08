import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

function norm(value) {
  return String(value ?? "").trim();
}

const path = process.argv[2];
const sheetName = process.argv[3] || "校验结果标准输出";
if (!path) throw new Error("workbook path required");

const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(path));
const sheet = workbook.worksheets.getItem(sheetName);
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const rows = values.slice(1).map((row) => headers.map((_, i) => row[i] ?? ""));
process.stdout.write(JSON.stringify({ headers, rows }));
