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

const countBy = (name) => {
  const result = {};
  for (const row of values.slice(1)) {
    const v = norm(row[idx[name]]) || "<空>";
    result[v] = (result[v] || 0) + 1;
  }
  return result;
};

console.log(JSON.stringify({
  rows: values.length - 1,
  counts: {
    是否需要改造: countBy("是否需要改造"),
    改造类型: countBy("改造类型"),
    改造方式: countBy("改造方式"),
    是否出数: countBy("是否出数"),
    是否已修复: countBy("是否已修复"),
    修复建议分类: countBy("修复建议分类"),
  },
  samples: values.slice(1, 12).map(row => ({
    指标编码: row[idx["指标编码"]],
    指标名称: row[idx["指标名称"]],
    是否出数: row[idx["是否出数"]],
    缺表提示: row[idx["缺表提示"]],
    校验修复结果: row[idx["校验修复结果"]],
    修复建议分类: row[idx["修复建议分类"]],
    是否已修复: row[idx["是否已修复"]],
    是否需要改造: row[idx["是否需要改造"]],
    改造类型: row[idx["改造类型"]],
    改造方式: row[idx["改造方式"]],
  })),
}, null, 2));
