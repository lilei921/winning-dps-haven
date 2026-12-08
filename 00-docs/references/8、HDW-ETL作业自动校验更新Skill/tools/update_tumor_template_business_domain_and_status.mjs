import fs from "node:fs/promises";
import { FileBlob, SpreadsheetFile } from "@oai/artifact-tool";

function parseArgs(argv) {
  const args = {};
  for (let i = 0; i < argv.length; i += 1) {
    const key = argv[i];
    if (!key.startsWith("--")) continue;
    args[key.slice(2)] = argv[i + 1];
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

function useful(value) {
  const text = norm(value);
  return text && text !== "/";
}

function stripBom(text) {
  return text.charCodeAt(0) === 0xfeff ? text.slice(1) : text;
}

function parseCsv(text) {
  const rows = [];
  let row = [];
  let cell = "";
  let inQuotes = false;
  const data = stripBom(text);
  for (let i = 0; i < data.length; i += 1) {
    const ch = data[i];
    if (inQuotes) {
      if (ch === '"') {
        if (data[i + 1] === '"') {
          cell += '"';
          i += 1;
        } else {
          inQuotes = false;
        }
      } else {
        cell += ch;
      }
      continue;
    }
    if (ch === '"') {
      inQuotes = true;
    } else if (ch === ",") {
      row.push(cell);
      cell = "";
    } else if (ch === "\n") {
      row.push(cell.replace(/\r$/, ""));
      rows.push(row);
      row = [];
      cell = "";
    } else {
      cell += ch;
    }
  }
  row.push(cell.replace(/\r$/, ""));
  if (row.length > 1 || norm(row[0])) rows.push(row);
  return rows;
}

function readIndicatorMap(csvRows) {
  const headers = csvRows[0].map(norm);
  const index = Object.fromEntries(headers.map((header, i) => [header, i]));
  const result = new Map();
  for (const row of csvRows.slice(1)) {
    const code = norm(row[index["指标编码"]]);
    if (!code) continue;
    const businessDomain = norm(row[index["业务域中文名"]]);
    const scenario = norm(row[index["业务场景中文名"]]);
    result.set(code, { businessDomain, scenario });
  }
  return result;
}

function fallbackDomain(profession) {
  const text = norm(profession);
  if (text.includes("-")) return text.split("-").pop().trim();
  return text || "肿瘤专业";
}

function combinedDomain(source, profession) {
  const parts = [];
  if (source && useful(source.businessDomain)) parts.push(norm(source.businessDomain));
  if (source && useful(source.scenario)) parts.push(norm(source.scenario));
  return parts.length ? parts.join(" / ") : fallbackDomain(profession);
}

function ensureHeader(headers, name) {
  const existing = headers.indexOf(name);
  if (existing >= 0) return existing;
  headers.push(name);
  return headers.length - 1;
}

function headerIndex(headers) {
  return Object.fromEntries(headers.map((header, i) => [norm(header), i]));
}

function statusByPrefix(report, prefix) {
  if (!report) return "";
  const rows = (report.results || []).filter((item) => norm(item.task_name).startsWith(prefix));
  if (!rows.length) return "";
  const ok = rows.filter((item) => item.status === "success").length;
  const failed = rows.length - ok;
  return failed ? `${ok}/${rows.length} 成功，${failed} 失败` : `${rows.length}/${rows.length} 成功`;
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  if (!args.input || !args.csv || !args.output) {
    throw new Error("--input, --csv and --output are required");
  }

  const csvRows = parseCsv(await fs.readFile(args.csv, "utf8"));
  const indicators = readIndicatorMap(csvRows);
  const scheduleReport = args.scheduleJson
    ? JSON.parse(stripBom(await fs.readFile(args.scheduleJson, "utf8")))
    : null;

  const input = await FileBlob.load(args.input);
  const workbook = await SpreadsheetFile.importXlsx(input);
  const sheet = workbook.worksheets.getItem("校验结果标准输出");
  const usedRange = sheet.getUsedRange(true);
  const values = usedRange.values;
  const headers = values[0].map(norm);
  const idx0 = headerIndex(headers);

  const domainCol = ensureHeader(headers, "所属业务域");
  const runDtCol = ensureHeader(headers, "海豚调度重跑dt");
  const runFlagCol = ensureHeader(headers, "海豚调度重跑flag");
  const dwsCol = ensureHeader(headers, "海豚调度DWS重跑结果");
  const adsCol = ensureHeader(headers, "海豚调度ADS重跑结果");
  const runStatusCol = ensureHeader(headers, "海豚调度重跑总结果");

  const idx = headerIndex(headers);
  const codeCol = idx["指标清单编码"] ?? idx["指标编码"];
  const professionCol = idx["专业"];
  if (codeCol === undefined || professionCol === undefined) {
    throw new Error("Required columns not found: 指标清单编码/指标编码, 专业");
  }

  const parameters = scheduleReport?.parameters || {};
  const successCount = (scheduleReport?.successTasks || []).length;
  const failedCount = (scheduleReport?.failedTasks || []).length;
  const totalCount = (scheduleReport?.results || []).length;
  const totalStatus = scheduleReport
    ? failedCount
      ? `${successCount}/${totalCount} 成功，${failedCount} 失败`
      : `${totalCount}/${totalCount} 成功`
    : "";
  const dwsStatus = statusByPrefix(scheduleReport, "dws_");
  const adsStatus = statusByPrefix(scheduleReport, "ads_");

  values[0] = headers;
  let updatedDomains = 0;
  for (let r = 1; r < values.length; r += 1) {
    while (values[r].length < headers.length) values[r].push("");
    const code = norm(values[r][codeCol]);
    const profession = norm(values[r][professionCol]);
    const domain = combinedDomain(indicators.get(code), profession);
    if (norm(values[r][domainCol]) !== domain) updatedDomains += 1;
    values[r][domainCol] = domain;
    values[r][runDtCol] = norm(parameters.dt);
    values[r][runFlagCol] = norm(parameters.flag);
    values[r][dwsCol] = dwsStatus;
    values[r][adsCol] = adsStatus;
    values[r][runStatusCol] = totalStatus;
  }

  const rowCount = values.length;
  const colCount = headers.length;
  sheet.getRangeByIndexes(0, 0, rowCount, colCount).values = values;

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
  };
  for (const col of [domainCol, runDtCol, runFlagCol, dwsCol, adsCol, runStatusCol]) {
    sheet.getRangeByIndexes(0, col, rowCount, 1).format.columnWidthPx =
      col === domainCol ? 220 : 180;
  }

  const errors = await workbook.inspect({
    kind: "match",
    searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
    options: { useRegex: true, maxResults: 50 },
    maxChars: 2000,
  });
  const overview = await workbook.inspect({
    kind: "table",
    sheetId: "校验结果标准输出",
    range: "A1:BK8",
    tableMaxRows: 8,
    tableMaxCols: Math.min(colCount, 63),
    tableMaxCellChars: 80,
    maxChars: 6000,
  });
  console.log(overview.ndjson);
  console.log(errors.ndjson);

  await fs.mkdir(args.outputDir || "outputs", { recursive: true });
  const output = await SpreadsheetFile.exportXlsx(workbook);
  await output.save(args.output);
  console.log(
    JSON.stringify(
      {
        output: args.output,
        rows: rowCount - 1,
        cols: colCount,
        updatedDomains,
        scheduleSuccess: successCount,
        scheduleFailed: failedCount,
      },
      null,
      2,
    ),
  );
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
