import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

const path = process.argv[2];
if (!path) throw new Error("workbook path required");

const input = await FileBlob.load(path);
const workbook = await SpreadsheetFile.importXlsx(input);
const sheet = workbook.worksheets.getItem("全部98176推荐口径");
const used = sheet.getUsedRange(true).values;
const detailHeader = used[10] || [];
const firstDetail = used[11] || [];
const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 1000,
});

console.log(JSON.stringify({
  sheetName: "全部98176推荐口径",
  usedRows: used.length,
  usedColumns: Math.max(...used.map((row) => row.length)),
  summaryUniqueFlags: used[3]?.[1],
  summaryRecommended: used[4]?.[1],
  detailHeader,
  firstDetail,
  formulaErrors: errors.ndjson,
}, null, 2));
