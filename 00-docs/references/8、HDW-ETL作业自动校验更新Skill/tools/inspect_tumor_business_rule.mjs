import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

function norm(value) {
  return String(value ?? "").trim();
}

const path = process.argv[2];
if (!path) throw new Error("workbook path required");

const workbook = await SpreadsheetFile.importXlsx(await FileBlob.load(path));
const sheet = workbook.worksheets.getItem("校验结果标准输出");
const values = sheet.getUsedRange(true).values;
const headers = values[0].map(norm);
const idx = Object.fromEntries(headers.map((header, i) => [header, i]));

console.log(JSON.stringify({
  rows: values.length - 1,
  samples: values.slice(1, 8).map(row => ({
    指标编码: row[idx["指标编码"]],
    指标名称: row[idx["指标名称"]],
    政策要求: row[idx["政策要求"]],
    政策说明: row[idx["政策说明"]],
    业务筛选条件: row[idx["业务筛选条件"]],
    依赖的数据字典: row[idx["依赖的数据字典"]],
    业务规范: row[idx["业务规范"]],
  })),
}, null, 2));
