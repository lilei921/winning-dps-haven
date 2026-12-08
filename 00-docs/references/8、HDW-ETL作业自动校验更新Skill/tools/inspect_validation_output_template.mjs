import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

const workbookPath = process.argv[2];
const preferredSheet = process.argv[3] || "校验结果标准输出";

if (!workbookPath) {
  throw new Error("workbook path is required");
}

const input = await FileBlob.load(workbookPath);
const workbook = await SpreadsheetFile.importXlsx(input);
const sheets = workbook.worksheets.items.map((sheet) => sheet.name);
const sheetName = sheets.includes(preferredSheet) ? preferredSheet : sheets[0];
const sheet = workbook.worksheets.getItem(sheetName);
const used = sheet.getUsedRange(true);
const values = used ? used.values : [];
const headers = values[0] || [];

console.log(JSON.stringify({
  workbookPath,
  sheets,
  standardSheet: sheetName,
  headerCount: headers.length,
  headers,
  dataRowCount: Math.max(0, values.length - 1),
}, null, 2));
