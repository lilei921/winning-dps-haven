import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

function parseArgs(argv) {
  const args = { columns: [] };
  for (let i = 0; i < argv.length; i += 1) {
    if (!argv[i].startsWith("--")) continue;
    const key = argv[i].slice(2);
    if (key === "column") {
      args.columns.push(argv[i + 1]);
    } else {
      args[key] = argv[i + 1];
    }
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

const args = parseArgs(process.argv.slice(2));
if (!args.input || !args.output || !args.columns.length) {
  throw new Error("--input, --output and at least one --column are required");
}

const removeColumns = new Set(args.columns.map(norm));
const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(args.input));
const sheet = workbook.worksheets.getItem(args.sheet || "校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const kept = headers.map((header, index) => ({ header, index })).filter(({ header }) => !removeColumns.has(header));
const removed = headers.filter((header) => removeColumns.has(header));
const missing = [...removeColumns].filter((header) => !headers.includes(header));

const outputValues = values.map((row, rowIndex) => {
  if (rowIndex === 0) return kept.map(({ header }) => header);
  return kept.map(({ index }) => row[index] ?? "");
});

const rowCount = outputValues.length;
const colCount = outputValues[0].length;
sheet.getRangeByIndexes(0, 0, rowCount, colCount).values = outputValues;
if (headers.length > colCount) {
  sheet.getRangeByIndexes(0, colCount, rowCount, headers.length - colCount).clear({ applyTo: "all" });
}

sheet.freezePanes.freezeRows(1);
sheet.freezePanes.freezeColumns(3);
sheet.showGridLines = false;
const full = `A1:${colName(colCount)}${rowCount}`;
sheet.getRange(full).format = {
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

const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(args.output);
console.log(
  JSON.stringify(
    {
      output: args.output,
      rows: rowCount - 1,
      beforeColumns: headers.length,
      afterColumns: colCount,
      removed,
      missing,
      formulaErrors: errors.ndjson,
      headers: outputValues[0],
    },
    null,
    2,
  ),
);
