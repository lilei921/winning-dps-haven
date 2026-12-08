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
const dataPath = process.env.MERGE_DATA_PATH || path.join(root, "tmp", "outputs_hdw_etl_excels_merge_data.json");
const outputPath = process.env.MERGE_OUTPUT_PATH || path.join(root, "outputs", "23个HDW-ETL校验Excel合并.xlsx");

function sanitizeSheetName(name, used) {
  let text = String(name || "Sheet")
    .replace(/\.xlsx$/i, "")
    .replace(/[\[\]\:\*\?\/\\]/g, "_")
    .replace(/HDW-ETL脚本完整校验_标准输出/g, "")
    .replace(/_HDW-ETL脚本校验_标准输出_对标神经版/g, "")
    .replace(/HDW-ETL脚本校验_标准输出_对标神经版/g, "")
    .replace(/专业/g, "")
    .replace(/_/g, "")
    .trim();
  if (!text) text = "Sheet";
  text = text.slice(0, 31);
  const base = text.slice(0, 28);
  let candidate = text;
  let index = 2;
  while (used.has(candidate)) {
    candidate = `${base}${index}`.slice(0, 31);
    index += 1;
  }
  used.add(candidate);
  return candidate;
}

function writeTableSheet(workbook, sheetName, headers, rows, widths, tableName) {
  const sheet = workbook.worksheets.add(sheetName);
  sheet.showGridLines = false;
  const matrix = [headers, ...rows];
  const rowCount = matrix.length;
  const colCount = headers.length;
  const range = sheet.getRangeByIndexes(0, 0, rowCount, colCount);
  range.values = matrix;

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
  widths.forEach((width, index) => {
    if (index < colCount) sheet.getRangeByIndexes(0, index, rowCount, 1).format.columnWidth = width;
  });
  sheet.getRangeByIndexes(0, 0, 1, colCount).format.rowHeight = 32;
  if (rowCount > 1) sheet.getRangeByIndexes(1, 0, rowCount - 1, colCount).format.rowHeight = 86;
  sheet.tables.add(sheet.getRangeByIndexes(0, 0, rowCount, colCount).address, true, tableName);
  return sheet;
}

const payload = JSON.parse(await fs.readFile(dataPath, "utf8"));
const workbook = Workbook.create();
const usedSheetNames = new Set();

const summaryHeaders = ["序号", "来源文件", "来源工作表", "数据行数", "列数"];
const summaryRows = payload.workbooks.map((item, index) => [
  index + 1,
  item.file_name,
  item.sheet_name,
  item.row_count,
  item.column_count,
]);
writeTableSheet(
  workbook,
  sanitizeSheetName("文件清单", usedSheetNames),
  summaryHeaders,
  summaryRows,
  [8, 58, 24, 14, 10],
  "SourceFileTable",
);

const detailHeaders = ["来源文件", "来源工作表", ...payload.canonical_headers];
const detailRows = [];
for (const item of payload.workbooks) {
  for (const row of item.rows) {
    detailRows.push([item.file_name, item.sheet_name, ...row]);
  }
}
const standardWidths = [
  58, 22, 8, 14, 22, 18, 34, 14, 30, 38, 34, 48, 42, 18, 30, 56, 34, 34, 24, 24, 30, 56, 56, 22, 48, 38, 18, 18, 38,
];
writeTableSheet(
  workbook,
  sanitizeSheetName("合并总表", usedSheetNames),
  detailHeaders,
  detailRows,
  standardWidths,
  "MergedValidationTable",
);

payload.workbooks.forEach((item, index) => {
  const sheetName = sanitizeSheetName(item.file_name, usedSheetNames);
  writeTableSheet(workbook, sheetName, item.headers, item.rows, standardWidths.slice(2), `SourceTable${index + 1}`);
});

await fs.mkdir(path.dirname(outputPath), { recursive: true });
const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(outputPath);

console.log(
  JSON.stringify(
    {
      outputPath,
      sourceFiles: payload.file_count,
      totalRows: payload.total_rows,
      sheets: payload.workbooks.length + 2,
      headerMismatches: payload.header_mismatches.length,
    },
    null,
    2,
  ),
);
