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
const outputPath =
  process.env.MERGE_OUTPUT_PATH || path.join(root, "outputs", "23个HDW-ETL校验Excel合并_单sheet.xlsx");

const payload = JSON.parse(await fs.readFile(dataPath, "utf8"));
const headers = ["来源文件", "来源工作表", ...payload.canonical_headers];
const rows = [];

for (const item of payload.workbooks) {
  for (const row of item.rows) {
    rows.push([item.file_name, item.sheet_name, ...row]);
  }
}

const workbook = Workbook.create();
const sheet = workbook.worksheets.add("合并总表");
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

const bodyRange = sheet.getRangeByIndexes(1, 0, rowCount - 1, colCount);
bodyRange.format = {
  font: { color: "#1F2937" },
  wrapText: true,
};
bodyRange.format.borders = { preset: "all", style: "thin", color: "#E5E7EB" };

sheet.freezePanes.freezeRows(1);
const widths = [
  58, 22, 8, 14, 22, 18, 34, 14, 30, 38, 34, 48, 42, 18, 30, 56, 34, 34, 24, 24, 30, 56, 56, 22, 48, 38, 18, 18, 38,
];
widths.forEach((width, index) => {
  if (index < colCount) sheet.getRangeByIndexes(0, index, rowCount, 1).format.columnWidth = width;
});
sheet.getRangeByIndexes(0, 0, 1, colCount).format.rowHeight = 32;
sheet.getRangeByIndexes(1, 0, rowCount - 1, colCount).format.rowHeight = 86;
sheet.tables.add(sheet.getRangeByIndexes(0, 0, rowCount, colCount).address, true, "MergedSingleSheetTable");

await fs.mkdir(path.dirname(outputPath), { recursive: true });
const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(outputPath);

console.log(
  JSON.stringify(
    {
      outputPath,
      sheets: 1,
      sourceFiles: payload.file_count,
      rows: rows.length,
      columns: headers.length,
      headerMismatches: payload.header_mismatches.length,
    },
    null,
    2,
  ),
);
