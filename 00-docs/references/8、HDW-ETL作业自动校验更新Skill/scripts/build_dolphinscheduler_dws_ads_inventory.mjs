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
const workflowsDir =
  process.env.DOLPHIN_WORKFLOWS_DIR ||
  path.join(root, "runs", "dolphinscheduler_export_split_workflows_20260624_195852");
const outputPath =
  process.env.DWS_ADS_INVENTORY_OUTPUT ||
  path.join(root, "outputs", "海豚工作流DWS_ADS所在工作流清单.xlsx");

function normalizeTaskName(name) {
  return String(name || "").trim().toLowerCase();
}

function layerOf(name) {
  if (name.startsWith("dws_")) return "DWS";
  if (name.startsWith("ads_")) return "ADS";
  return "";
}

function stringifyScript(task) {
  const params = task.taskParams || {};
  return String(params.rawScript || "").trim();
}

async function loadRows() {
  const entries = await fs.readdir(workflowsDir, { withFileTypes: true });
  const files = entries
    .filter((entry) => entry.isFile() && entry.name.endsWith(".json"))
    .map((entry) => entry.name)
    .sort((a, b) => a.localeCompare(b, "zh-Hans-CN"));

  const rows = [];
  const summaries = new Map();
  const workflowSummaries = new Map();

  for (const fileName of files) {
    const fullPath = path.join(workflowsDir, fileName);
    const payload = JSON.parse(await fs.readFile(fullPath, "utf8"));
    const workflowName = payload.processDefinition?.name || path.basename(fileName, ".json");
    const tasks = payload.taskDefinitionList || [];
    const taskByCode = new Map(tasks.map((task) => [task.code, task]));
    const upstream = new Map();
    const downstream = new Map();

    for (const relation of payload.processTaskRelationList || []) {
      const pre = taskByCode.get(relation.preTaskCode);
      const post = taskByCode.get(relation.postTaskCode);
      const preName = normalizeTaskName(pre?.name);
      const postName = normalizeTaskName(post?.name);
      if (preName && postName) {
        if (!upstream.has(postName)) upstream.set(postName, []);
        if (!downstream.has(preName)) downstream.set(preName, []);
        upstream.get(postName).push(preName);
        downstream.get(preName).push(postName);
      }
    }

    let workflowDws = 0;
    let workflowAds = 0;
    for (const task of tasks) {
      const tableName = normalizeTaskName(task.name);
      const layer = layerOf(tableName);
      if (!layer) continue;
      if (layer === "DWS") workflowDws += 1;
      if (layer === "ADS") workflowAds += 1;

      rows.push({
        layer,
        tableName,
        workflowName,
        workflowFile: fileName,
        taskCode: String(task.code || ""),
        taskType: task.taskType || "",
        upstream: (upstream.get(tableName) || []).filter((name) => layerOf(name)).join("\n"),
        downstream: (downstream.get(tableName) || []).filter((name) => layerOf(name)).join("\n"),
        rawScript: stringifyScript(task),
      });

      if (!summaries.has(tableName)) {
        summaries.set(tableName, { layer, tableName, workflows: new Set(), taskCount: 0 });
      }
      summaries.get(tableName).workflows.add(workflowName);
      summaries.get(tableName).taskCount += 1;
    }

    workflowSummaries.set(workflowName, {
      workflowName,
      workflowFile: fileName,
      dwsCount: workflowDws,
      adsCount: workflowAds,
      totalCount: workflowDws + workflowAds,
    });
  }

  rows.sort(
    (a, b) =>
      a.layer.localeCompare(b.layer) ||
      a.tableName.localeCompare(b.tableName) ||
      a.workflowName.localeCompare(b.workflowName, "zh-Hans-CN"),
  );

  const tableSummaryRows = [...summaries.values()]
    .map((item) => ({
      layer: item.layer,
      tableName: item.tableName,
      workflowCount: item.workflows.size,
      taskCount: item.taskCount,
      workflows: [...item.workflows].sort((a, b) => a.localeCompare(b, "zh-Hans-CN")).join("\n"),
      duplicateFlag: item.workflows.size > 1 ? "是" : "否",
    }))
    .sort((a, b) => b.workflowCount - a.workflowCount || a.layer.localeCompare(b.layer) || a.tableName.localeCompare(b.tableName));

  const workflowSummaryRows = [...workflowSummaries.values()].sort((a, b) =>
    a.workflowName.localeCompare(b.workflowName, "zh-Hans-CN"),
  );

  return { rows, tableSummaryRows, workflowSummaryRows, files };
}

function writeSheet(sheet, headers, rows, widths, tableName) {
  const matrix = [headers.map((header) => header.label), ...rows.map((row) => headers.map((header) => row[header.key] ?? ""))];
  const rowCount = matrix.length;
  const colCount = headers.length;
  const range = sheet.getRangeByIndexes(0, 0, rowCount, colCount);
  range.values = matrix;
  sheet.showGridLines = false;
  sheet.freezePanes.freezeRows(1);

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

  widths.forEach((width, index) => {
    sheet.getRangeByIndexes(0, index, rowCount, 1).format.columnWidth = width;
  });
  sheet.getRangeByIndexes(0, 0, 1, colCount).format.rowHeight = 30;
  if (rowCount > 1) {
    sheet.getRangeByIndexes(1, 0, rowCount - 1, colCount).format.rowHeight = 42;
  }
  sheet.tables.add(sheet.getRangeByIndexes(0, 0, rowCount, colCount).address, true, tableName);
}

const { rows, tableSummaryRows, workflowSummaryRows, files } = await loadRows();

const workbook = Workbook.create();

const summary = workbook.worksheets.add("汇总");
writeSheet(
  summary,
  [
    { key: "metric", label: "项目" },
    { key: "value", label: "数量" },
  ],
  [
    { metric: "工作流 JSON 文件数", value: files.length },
    { metric: "DWS/ADS 任务总数", value: rows.length },
    { metric: "DWS 任务数", value: rows.filter((row) => row.layer === "DWS").length },
    { metric: "ADS 任务数", value: rows.filter((row) => row.layer === "ADS").length },
    { metric: "唯一 DWS/ADS 表数", value: tableSummaryRows.length },
    { metric: "出现在 2 个及以上工作流的表数", value: tableSummaryRows.filter((row) => row.workflowCount > 1).length },
  ],
  [32, 18],
  "SummaryTable",
);

const detail = workbook.worksheets.add("DWS_ADS所在工作流");
writeSheet(
  detail,
  [
    { key: "index", label: "序号" },
    { key: "layer", label: "层级" },
    { key: "tableName", label: "DWS/ADS表名" },
    { key: "workflowName", label: "所在工作流" },
    { key: "workflowFile", label: "工作流JSON文件" },
    { key: "taskCode", label: "任务编码" },
    { key: "taskType", label: "任务类型" },
    { key: "upstream", label: "上游DWS/ADS任务" },
    { key: "downstream", label: "下游DWS/ADS任务" },
    { key: "rawScript", label: "脚本命令" },
  ],
  rows.map((row, index) => ({ index: index + 1, ...row })),
  [8, 10, 34, 38, 42, 20, 12, 34, 34, 72],
  "InventoryTable",
);

const tableSummary = workbook.worksheets.add("按表统计");
writeSheet(
  tableSummary,
  [
    { key: "index", label: "序号" },
    { key: "layer", label: "层级" },
    { key: "tableName", label: "DWS/ADS表名" },
    { key: "workflowCount", label: "所在工作流数" },
    { key: "taskCount", label: "任务出现次数" },
    { key: "duplicateFlag", label: "是否多工作流出现" },
    { key: "workflows", label: "所在工作流" },
  ],
  tableSummaryRows.map((row, index) => ({ index: index + 1, ...row })),
  [8, 10, 34, 16, 16, 18, 70],
  "TableSummaryTable",
);

const workflowSummary = workbook.worksheets.add("按工作流统计");
writeSheet(
  workflowSummary,
  [
    { key: "index", label: "序号" },
    { key: "workflowName", label: "工作流名称" },
    { key: "workflowFile", label: "工作流JSON文件" },
    { key: "dwsCount", label: "DWS数量" },
    { key: "adsCount", label: "ADS数量" },
    { key: "totalCount", label: "合计" },
  ],
  workflowSummaryRows.map((row, index) => ({ index: index + 1, ...row })),
  [8, 42, 48, 12, 12, 12],
  "WorkflowSummaryTable",
);

await fs.mkdir(path.dirname(outputPath), { recursive: true });
const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(outputPath);

console.log(
  JSON.stringify(
    {
      outputPath,
      workflowFiles: files.length,
      rows: rows.length,
      uniqueTables: tableSummaryRows.length,
      dwsRows: rows.filter((row) => row.layer === "DWS").length,
      adsRows: rows.filter((row) => row.layer === "ADS").length,
      duplicateTables: tableSummaryRows.filter((row) => row.workflowCount > 1).length,
    },
    null,
    2,
  ),
);
