import fs from "node:fs/promises";
import path from "node:path";
import { pathToFileURL } from "node:url";

async function loadArtifactTool() {
  try {
    return await import("@oai/artifact-tool");
  } catch (error) {
    const nodePath = process.env.NODE_PATH?.split(path.delimiter).find(Boolean);
    if (!nodePath) throw error;
    const fallback = path.join(nodePath, "@oai", "artifact-tool", "dist", "artifact_tool.mjs");
    return await import(pathToFileURL(fallback).href);
  }
}

const { SpreadsheetFile, Workbook } = await loadArtifactTool();

const root = process.cwd();
const dataPath = process.env.VALIDATION_DATA_PATH || path.join(root, "tmp", "case_record_validation_standard_output_data.json");
const outputPath = process.env.VALIDATION_OUTPUT_PATH || path.join(root, "outputs", "病案管理专业HDW-ETL脚本完整校验_标准输出.xlsx");
const sheetName = process.env.VALIDATION_SHEET_NAME || "校验结果标准输出";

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
    8, 12, 24, 18, 34, 14, 28, 42, 34, 46, 42, 18, 28, 56, 34, 34, 24, 24, 30, 56, 56, 22, 48, 38, 18, 18, 38,
  ];
  widths.forEach((width, index) => {
    sheet.getRangeByIndexes(0, index, rowCount, 1).format.columnWidth = width;
  });
  sheet.getRangeByIndexes(0, 0, 1, colCount).format.rowHeight = 34;
  sheet.getRangeByIndexes(1, 0, Math.max(rowCount - 1, 1), colCount).format.rowHeight = 120;
  sheet.getRangeByIndexes(0, 0, rowCount, colCount).format.autofitRows();
  return workbook;
}

const workbook = buildWorkbook(rows);
await fs.mkdir(path.dirname(outputPath), { recursive: true });
const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(outputPath);

console.log(JSON.stringify({ outputPath, rows: rows.length, columns: headers.length }, null, 2));
process.exitCode = 0;
