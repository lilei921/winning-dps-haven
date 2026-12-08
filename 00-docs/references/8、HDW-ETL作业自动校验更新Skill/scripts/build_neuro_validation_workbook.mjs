import fs from "node:fs/promises";
import path from "node:path";
import { SpreadsheetFile, Workbook } from "@oai/artifact-tool";

const root = process.cwd();
const dataPath = path.join(root, "tmp", "neuro_validation_standard_output_data.json");
const outputPath = path.join(root, "outputs", "神经专业HDW-ETL脚本完整校验_标准输出.xlsx");
const templatePath = path.join(
  root,
  "references",
  "validation-output-standard-template",
  "validation_output_standard_template.xlsx",
);
const sheetName = "校验结果标准输出";

const payload = JSON.parse(await fs.readFile(dataPath, "utf8"));
const headers = payload.headers;
const rows = payload.rows;
function buildWorkbook(dataRows) {
  const matrix = [headers, ...dataRows.map((row) => headers.map((header) => row[header] ?? ""))];
  const workbook = Workbook.create();
  const sheet = workbook.worksheets.add(sheetName);
  sheet.showGridLines = false;

  const rowCount = matrix.length;
  const colCount = headers.length;
  const target = sheet.getRangeByIndexes(0, 0, rowCount, colCount);
  target.values = matrix;

  const headerRange = sheet.getRangeByIndexes(0, 0, 1, colCount);
  headerRange.format = {
    fill: "#1F4E79",
    font: { bold: true, color: "#FFFFFF" },
    wrapText: true,
  };
  headerRange.format.borders = { preset: "all", style: "thin", color: "#B7C9D6" };

  const bodyRange = sheet.getRangeByIndexes(1, 0, Math.max(rowCount - 1, 1), colCount);
  bodyRange.format = {
    font: { color: "#1F2937" },
    wrapText: true,
  };
  bodyRange.format.borders = { preset: "all", style: "thin", color: "#E5E7EB" };

  sheet.freezePanes.freezeRows(1);
  const widths = [
    8, 12, 24, 18, 34, 14, 28, 42, 34, 46, 42, 24, 28, 56, 34, 34, 24, 24, 30, 52, 52, 22, 48, 38, 18, 18, 18,
  ];
  widths.forEach((width, index) => {
    sheet.getRangeByIndexes(0, index, rowCount, 1).format.columnWidth = width;
  });
  sheet.getRangeByIndexes(0, 0, 1, colCount).format.rowHeight = 34;
  sheet.getRangeByIndexes(1, 0, Math.max(rowCount - 1, 1), colCount).format.rowHeight = 120;
  sheet.getRangeByIndexes(0, 0, rowCount, colCount).format.autofitRows();
  return workbook;
}

function columnName(indexOneBased) {
  let value = indexOneBased;
  let name = "";
  while (value > 0) {
    value -= 1;
    name = String.fromCharCode(65 + (value % 26)) + name;
    value = Math.floor(value / 26);
  }
  return name;
}

const workbook = buildWorkbook(rows);
await fs.mkdir(path.dirname(outputPath), { recursive: true });
const output = await SpreadsheetFile.exportXlsx(workbook);
let finalOutputPath = outputPath;
try {
  await output.save(outputPath);
} catch (error) {
  if (error?.code !== "EBUSY") throw error;
  finalOutputPath = path.join(root, "outputs", "神经专业HDW-ETL脚本完整校验_标准输出_修正版.xlsx");
  await output.save(finalOutputPath);
}

const templateWorkbook = buildWorkbook([]);
const templateOutput = await SpreadsheetFile.exportXlsx(templateWorkbook);
await templateOutput.save(templatePath);

console.log(JSON.stringify({ outputPath: finalOutputPath, templatePath, rows: rows.length, columns: headers.length }, null, 2));
process.exitCode = 0;
