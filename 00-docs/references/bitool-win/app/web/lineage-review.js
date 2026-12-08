const reviewState = {
  folders: [],
  rows: [],
  selectedCode: "",
  selectedNodeId: "metric",
  updatedAt: "2026-07-07 10:30",
};

const nodeDetails = {
  metric: {
    layer: "指标",
    type: "主指标",
    field: "指标值 / 分子 / 分母",
    relation: "当前查看指标",
    sql: "select numerator_value / nullif(denominator_value, 0) as metric_value\nfrom metric_lineage;",
  },
  "atomic-main": {
    layer: "指标",
    type: "分子原子指标",
    field: "发生术中牙齿损伤的插管全麻例数",
    relation: "直接血缘",
    sql: "select count(1) as numerator_value\nfrom ads_anes_qc_d\nwhere teeth_injury_flag = 1;",
  },
  "atomic-denominator": {
    layer: "指标",
    type: "分母原子指标",
    field: "插管全麻例数",
    relation: "间接血缘",
    sql: "select count(1) as denominator_value\nfrom ads_anes_qc_d\nwhere intub_general_anes_flag = 1;",
  },
  "ads-main": {
    layer: "ADS层",
    type: "结果表字段",
    field: "teeth_injury_count",
    relation: "直接血缘",
    sql: "select sum(teeth_injury_count) as ads_value\nfrom ads_anes_qc_d\nwhere time_key between @kssj and @jssj;",
  },
  "ads-branch": {
    layer: "ADS层",
    type: "结果表字段",
    field: "intub_general_count",
    relation: "间接血缘",
    sql: "select sum(intub_general_count) as ads_value\nfrom ads_anes_qc_d\nwhere time_key between @kssj and @jssj;",
  },
  "dws-main": {
    layer: "DWS层",
    type: "宽表字段",
    field: "TEETH_INJURY_FLAG, ANES_COMPLETE_TIME",
    relation: "字段血缘",
    sql: "select sum(case when teeth_injury_flag = 1 then 1 else 0 end) as dws_value\nfrom dws_oper_anes_d\nwhere anes_complete_time between @kssj and @jssj;",
  },
  "dws-branch": {
    layer: "DWS层",
    type: "宽表字段",
    field: "INTUB_GENERAL_ANES_FLAG, ANES_COMPLETE_TIME",
    relation: "字段血缘",
    sql: "select sum(case when intub_general_anes_flag = 1 then 1 else 0 end) as dws_value\nfrom dws_oper_anes_d\nwhere anes_complete_time between @kssj and @jssj;",
  },
  "source-main": {
    layer: "HDW/ODS",
    type: "源字段",
    field: "OPER_ANES_RECORD.TEETH_INJURY_FLAG",
    relation: "字段血缘",
    sql: "select teeth_injury_flag, anes_complete_time\nfrom oper_anes_record\nwhere is_del = 0;",
  },
  "source-branch": {
    layer: "HDW/ODS",
    type: "源字段",
    field: "OPER_ANES_RECORD.INTUB_GENERAL_ANES_FLAG",
    relation: "字段血缘",
    sql: "select intub_general_anes_flag, anes_complete_time\nfrom oper_anes_record\nwhere is_del = 0;",
  },
};

const $ = (id) => document.getElementById(id);

function nodeSelector(nodeId) {
  return `[data-node-id="${String(nodeId || "").replaceAll("\\", "\\\\").replaceAll('"', '\\"')}"]`;
}

function escapeHtml(value) {
  return String(value ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

async function api(path) {
  const response = await fetch(path);
  const payload = await response.json();
  if (!response.ok || payload.error) throw new Error(payload.error || `HTTP ${response.status}`);
  return payload.data ?? payload;
}

function normalizeRows(rawRows) {
  const seen = new Set();
  const rows = [];
  for (const row of rawRows || []) {
    const code = String(row["原子指标代码"] || row["关联画布配置指标代码"] || "").trim();
    if (!code || seen.has(code)) continue;
    seen.add(code);
    rows.push({
      code,
      name: String(row["原子指标名称"] || row["关联画布配置指标名称"] || code).trim(),
      adsSql: String(row["ADS脚本信息"] || "").trim(),
      dwsSql: String(row["DWS脚本信息"] || "").trim(),
      hdwSql: String(row["HDW脚本信息"] || "").trim(),
      odsSql: String(row["ODS脚本信息"] || "").trim(),
    });
  }
  return rows;
}

function fallbackRows() {
  return [
    { code: "HSI03032453", name: "术中牙齿损伤发生率" },
    { code: "HSI03032424_1", name: "发生术中牙齿损伤的插管全麻例数" },
    { code: "HSI03032425_1", name: "插管全麻例数" },
  ];
}

async function loadReviewData() {
  try {
    const folderData = await api("/api/input-folders");
    reviewState.folders = folderData.folders || [];
    const preferred = reviewState.folders.find((folder) => folder.name.includes("麻醉")) || reviewState.folders[0];
    if (!preferred) throw new Error("没有 input 画布目录");
    const detail = await api(`/api/input-layer-sql?folder=${encodeURIComponent(preferred.name)}`);
    reviewState.rows = normalizeRows(detail.rows || []);
  } catch {
    reviewState.rows = fallbackRows();
  }
  if (!reviewState.rows.length) reviewState.rows = fallbackRows();
  reviewState.selectedCode = reviewState.rows[0].code;
  renderIndicatorList();
  applySelectedIndicator();
  selectNode("metric");
}

function filteredRows() {
  const keyword = String($("indicatorFilter")?.value || "").trim().toLowerCase();
  if (!keyword) return reviewState.rows;
  return reviewState.rows.filter((row) => `${row.code} ${row.name}`.toLowerCase().includes(keyword));
}

function renderIndicatorList() {
  const rows = filteredRows();
  $("indicatorCount").textContent = String(reviewState.rows.length);
  $("indicatorList").innerHTML = rows.length
    ? rows.map((row) => `
      <button class="indicator-item ${row.code === reviewState.selectedCode ? "active" : ""}" type="button" data-indicator-code="${escapeHtml(row.code)}">
        <strong>${escapeHtml(row.name)}</strong>
        <span>${escapeHtml(row.code)}</span>
      </button>
    `).join("")
    : '<button class="indicator-item" type="button">没有匹配指标</button>';
}

function applySelectedIndicator() {
  const row = reviewState.rows.find((item) => item.code === reviewState.selectedCode) || reviewState.rows[0] || fallbackRows()[0];
  const title = row.name || "术中牙齿损伤发生率";
  $("lineageTitle").textContent = `指标 / ${title}`;
  $("metricCode").textContent = row.code || "HSI03032453";
  const metric = document.querySelector('[data-node-id="metric"]');
  if (metric) {
    metric.querySelector("strong").textContent = title;
    metric.querySelector("p").textContent = row.code || "HSI03032453";
  }
  nodeDetails.metric.sql = row.adsSql || nodeDetails.metric.sql;
  nodeDetails["ads-main"].sql = row.adsSql || nodeDetails["ads-main"].sql;
  nodeDetails["dws-main"].sql = row.dwsSql || nodeDetails["dws-main"].sql;
  nodeDetails["source-main"].sql = row.hdwSql || row.odsSql || nodeDetails["source-main"].sql;
}

function selectNode(nodeId) {
  reviewState.selectedNodeId = nodeId;
  document.querySelectorAll(".graph-node").forEach((node) => {
    node.classList.toggle("selected", node.dataset.nodeId === nodeId);
  });
  const node = document.querySelector(nodeSelector(nodeId));
  const detail = nodeDetails[nodeId] || nodeDetails.metric;
  $("inspectorLayer").textContent = detail.layer;
  $("inspectorTitle").textContent = node?.querySelector("strong")?.textContent || "节点详情";
  $("inspectorType").textContent = detail.type;
  $("inspectorField").textContent = detail.field;
  $("inspectorRelation").textContent = detail.relation;
  $("inspectorUpdated").textContent = reviewState.updatedAt;
  $("inspectorSql").textContent = detail.sql;
}

function setDirectOnly() {
  $("graphCanvas").classList.toggle("direct-only", $("directOnlyToggle").checked);
}

function refreshLineage() {
  const now = new Date();
  const pad = (value) => String(value).padStart(2, "0");
  reviewState.updatedAt = `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())} ${pad(now.getHours())}:${pad(now.getMinutes())}`;
  selectNode(reviewState.selectedNodeId);
  $("refreshLineage").textContent = "已更新";
  setTimeout(() => {
    $("refreshLineage").textContent = "链路更新";
  }, 1400);
}

async function copyEvidence() {
  const sql = $("inspectorSql").textContent || "";
  try {
    await navigator.clipboard.writeText(sql);
    $("copyEvidence").textContent = "已复制";
  } catch {
    $("copyEvidence").textContent = "复制失败";
  }
  setTimeout(() => {
    $("copyEvidence").textContent = "复制证据";
  }, 1400);
}

function focusSelectedNode() {
  const node = document.querySelector(nodeSelector(reviewState.selectedNodeId));
  node?.scrollIntoView({ block: "center", inline: "center", behavior: "smooth" });
}

function bindReviewEvents() {
  $("indicatorFilter").addEventListener("input", renderIndicatorList);
  $("indicatorList").addEventListener("click", (event) => {
    const button = event.target.closest("[data-indicator-code]");
    if (!button) return;
    reviewState.selectedCode = button.dataset.indicatorCode || "";
    renderIndicatorList();
    applySelectedIndicator();
    selectNode("metric");
  });
  $("graphCanvas").addEventListener("click", (event) => {
    const node = event.target.closest(".graph-node[data-node-id]");
    if (!node) return;
    selectNode(node.dataset.nodeId || "metric");
  });
  document.querySelectorAll(".entity-tabs button").forEach((button) => {
    button.addEventListener("click", () => {
      document.querySelectorAll(".entity-tabs button").forEach((item) => item.classList.remove("selected"));
      button.classList.add("selected");
    });
  });
  $("directOnlyToggle").addEventListener("change", setDirectOnly);
  $("refreshLineage").addEventListener("click", refreshLineage);
  $("lineageSearch").addEventListener("click", () => {
    renderIndicatorList();
    applySelectedIndicator();
  });
  $("copyEvidence").addEventListener("click", copyEvidence);
  $("focusSelectedNode").addEventListener("click", focusSelectedNode);
  document.querySelector(".close-button")?.addEventListener("click", () => {
    window.location.href = "/";
  });
  setDirectOnly();
}

bindReviewEvents();
loadReviewData();
