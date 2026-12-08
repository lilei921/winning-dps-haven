import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

const path = process.argv[2];
const sheetName = process.argv[3] || "校验结果标准输出";
if (!path) throw new Error("workbook path required");

const input = await FileBlob.load(path);
const workbook = await SpreadsheetFile.importXlsx(input);
const sheet = workbook.worksheets.getItem(sheetName);
const values = sheet.getUsedRange(true).values;
console.log(JSON.stringify(values[0], null, 2));
