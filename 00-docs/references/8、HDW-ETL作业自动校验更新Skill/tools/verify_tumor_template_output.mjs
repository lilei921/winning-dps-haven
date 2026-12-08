import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";
import fs from "node:fs/promises";

const path = process.argv[2];
if (!path) throw new Error("workbook path required");

function norm(value) {
  return String(value ?? "").trim();
}

const input = await FileBlob.load(path);
const workbook = await SpreadsheetFile.importXlsx(input);
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const idx = Object.fromEntries(headers.map((header, i) => [header, i]));
const columns = [
  "指标清单编码",
  "专业",
  "所属业务域",
  "海豚调度重跑dt",
  "海豚调度重跑flag",
  "海豚调度DWS重跑结果",
  "海豚调度ADS重跑结果",
  "海豚调度重跑总结果",
];
const missingColumns = columns.filter((name) => idx[name] === undefined);
const dataRows = values.slice(1);
const missingValues = {};
for (const name of columns) {
  if (idx[name] === undefined) continue;
  missingValues[name] = dataRows.filter((row) => !norm(row[idx[name]])).length;
}
const samples = dataRows.slice(0, 5).map((row) =>
  Object.fromEntries(columns.filter((name) => idx[name] !== undefined).map((name) => [name, row[idx[name]]])),
);
const mojibakePattern = /�|锛|鈥|鐨|涓|浣|瀛|鏍|鎸|绯|妯|缁|犲/;
let mojibakeHits = 0;
for (const row of values) {
  for (const cell of row) {
    if (mojibakePattern.test(norm(cell))) mojibakeHits += 1;
  }
}
const errors = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 50 },
  maxChars: 2000,
});
const previewDir = "tmp/tumor_template_rerun_previews";
await fs.mkdir(previewDir, { recursive: true });
for (const sheetName of [
  "肿瘤专业_三层均为0原子指标_HDW_FLAG字段明细_981",
  "校验结果标准输出",
  "协同流程与填写规则",
]) {
  const image = await workbook.render({
    sheetName,
    range: "A1:H20",
    scale: 1,
    format: "png",
  });
  await fs.writeFile(
    `${previewDir}/${sheetName.replace(/[\\/:*?"<>|]/g, "_")}.png`,
    new Uint8Array(await image.arrayBuffer()),
  );
}
console.log(
  JSON.stringify(
    {
      rows: dataRows.length,
      cols: headers.length,
      missingColumns,
      missingValues,
      samples,
      mojibakeHits,
      formulaErrorScan: errors.ndjson,
    },
    null,
    2,
  ),
);
