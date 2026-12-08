import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

function norm(value) {
  return String(value ?? "").trim();
}

const path = process.argv[2];
const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(path));
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const idx = Object.fromEntries(headers.map((header, i) => [header, i]));
const counts = {};
for (const row of values.slice(1)) {
  const v = norm(row[idx["依赖的数据字典"]]) || "<空>";
  counts[v] = (counts[v] || 0) + 1;
}
console.log(JSON.stringify({
  counts,
  samples: values.slice(1, 12).map(row => ({
    指标编码: row[idx["指标编码"]],
    指标名称: row[idx["指标名称"]],
    业务筛选条件: row[idx["业务筛选条件"]],
    标签需求: row[idx["标签需求"]],
    HDW_FLAG字段: row[idx["HDW_FLAG字段"]],
    依赖的数据字典: row[idx["依赖的数据字典"]],
  })),
}, null, 2));
