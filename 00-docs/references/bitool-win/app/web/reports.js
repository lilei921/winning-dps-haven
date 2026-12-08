/* 统计报表 · 出数率。只读接口 /api/reports/output-rate，不修改任何既有数据。 */
const state = {
  start: "",
  end: "",
  system: "quality",
  env: "",
  envName: "",
  data: null,
  filter: "all",
  search: "",
  menuFilter: "all",
  menuSearch: "",
  menuSort: "menu",
  menuSkeleton: [],
  menuSkeletonSystem: "",
  menuSkeletonToken: 0,
  loading: false,
  reportSeq: 0,
  archived: null,
};

const reportScope = ["canvas", "extracted"].includes(document.body?.dataset?.reportScope)
  ? document.body.dataset.reportScope
  : "atomic";
const reportScopeLabel = { canvas: "菜单页面指标", extracted: "已抽数指标", atomic: "原子指标" }[reportScope];
const extractedState = { names: [], items: [], matchedCount: 0, filename: "", updatedAt: "", busy: false, selected: new Set(), visibleNames: [] };

const $ = (sel, root = document) => root.querySelector(sel);
const $$ = (sel, root = document) => [...root.querySelectorAll(sel)];
const esc = (v) => String(v ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));

async function api(path, options = {}) {
  const headers = { Accept: "application/json", ...(options.body ? { "Content-Type": "application/json" } : {}), ...(options.headers || {}) };
  const res = await fetch(path, { ...options, headers });
  const body = await res.json().catch(() => ({}));
  if (!res.ok || body.error) throw new Error(body.error || `HTTP ${res.status}`);
  return body.data;
}

function valuesText(item) {
  const entries = Object.entries(item.values || {});
  if (!entries.length) return "—";
  return entries.map(([layer, value]) => `${layer}=${value}`).join(" · ");
}

function renderKpis(data) {
  const s = data.summary;
  const sc = data.scope;
  const live = sc.mode === "live";
  const items = [
    { name: "出数率", value: s.rate, unit: "%", hero: true, foot: `ADS 有数 ${s.has_data} / 应出数 ${s.total}`, drill: "all" },
    { name: "非零出数率", value: s.nonzero_rate ?? (s.total ? Math.round((s.nonzero || 0) * 1000 / s.total) / 10 : 0), unit: "%", foot: `非零 ${s.nonzero || 0} / 应出数 ${s.total}`, drill: "nonzero" },
    { name: reportScope === "canvas" ? "配置指标数" : reportScope === "extracted" ? "已抽数指标数" : "应出数指标", value: s.total, foot: `${sc.canvas_count} 个菜单 · ${reportScopeLabel}`, drill: "all" },
    { name: "ADS 有数指标", value: s.has_data, foot: "ADS 层查询到数据", drill: "data" },
    { name: "零数据指标", value: s.zero, foot: "ADS 无数据或查询失败", red: s.zero > 0, drill: "zero" },
    live
      ? { name: "查询失败", value: s.errors || 0, foot: "ADS 查询报错的指标", red: (s.errors || 0) > 0, drill: "error" }
      : { name: "四层一致率", value: s.consistency_total ? s.consistency_rate : "—", unit: s.consistency_total ? "%" : "", foot: s.consistency_total ? `${s.consistent} 个一致` : "本次结果无可比一致性数据" },
    { name: "统计菜单", value: sc.canvas_count, foot: `窗口 ${sc.window_start} ~ ${sc.window_end}`, drill: "canvases" },
  ];
  $("#kpis").innerHTML = items.map((item) => `
    <div class="kpi clickable ${item.hero ? "hero" : ""}" data-drill="${item.drill}" title="点击查看指标明细">
      <div class="k-name">${item.name}</div>
      <div class="k-val ${item.red ? "red" : ""}">${item.value}${item.unit ? `<small>${item.unit}</small>` : ""}</div>
      <div class="k-foot">${esc(item.foot)}</div>
    </div>`).join("");
  const modeText = sc.mode === "live" ? " · 实时查业务库" : "";
  const timeText = sc.mode === "live" ? ` · ${new Date().toLocaleTimeString("zh-CN", { hour12: false })}` : "";
  $("#headMeta").textContent = `${data.environment_name || data.environment_key} · ${systemName(state.system)} · ${data.scope.window_start} ~ ${data.scope.window_end}${modeText}${timeText}`;
}

function renderKpiSkeleton() {
  const items = [
    { name: "出数率", hero: true, foot: "ADS 有数 - / 应出数 -" },
    { name: "非零出数率", foot: "非零 - / 应出数 -" },
    { name: reportScope === "canvas" ? "配置指标数" : reportScope === "extracted" ? "已抽数指标数" : "应出数指标", foot: `- 个菜单 · ${reportScopeLabel}` },
    { name: "ADS 有数指标", foot: "ADS 层查询到数据" },
    { name: "零数据指标", foot: "ADS 无数据或查询失败" },
    { name: "查询失败", foot: "ADS 查询报错的指标" },
    { name: "统计菜单", foot: `窗口 ${state.start} ~ ${state.end}` },
  ];
  $("#kpis").innerHTML = items.map((item) => `
    <div class="kpi ${item.hero ? "hero" : ""}">
      <div class="k-name">${item.name}</div>
      <div class="k-val">-</div>
      <div class="k-foot">${esc(item.foot)}</div>
    </div>`).join("");
}

function systemName(key) {
  return { operation: "运营决策", quality: "质量指标", performance: "绩效考核" }[key] || key;
}

function renderTopCanvases(data) {
  const rows = [...(data.canvases || [])].filter((row) => !row.unmatched)
    .sort((a, b) => (b.rate - a.rate) || String(a.folder_name).localeCompare(String(b.folder_name), "zh-CN"))
    .slice(0, 5);
  if (!rows.length) {
    $("#canvasTopRank").innerHTML = `<div class="rank-empty">暂无菜单统计</div>`;
    return;
  }
  $("#canvasTopRank").innerHTML = rows.map((row, index) => `
    <div class="rank-row" title="${esc(row.menu_path || row.folder_name)} · ${row.has_data}/${row.total}">
      <span class="nm"><b class="rank-no">${index + 1}</b>${esc(row.menu_name || row.folder_name)}</span>
      <span class="bar"><i style="width:${row.rate}%"></i></span>
      <span class="pct">${row.rate}%</span>
    </div>`).join("");
}

function renderCanvases(data) {
  const rows = [...(data.canvases || [])].filter((row) => !row.unmatched)
    .sort((a, b) => (a.rate - b.rate) || String(a.folder_name).localeCompare(String(b.folder_name), "zh-CN"))
    .slice(0, 5);
  if (!rows.length) {
    $("#canvasRank").innerHTML = `<div class="rank-empty">暂无菜单统计</div>`;
    return;
  }
  $("#canvasRank").innerHTML = rows.map((row, index) => `
    <div class="rank-row ${row.rate < 80 ? "low" : ""}" title="${esc(row.menu_path || row.folder_name)} · ${row.has_data}/${row.total}">
      <span class="nm"><b class="rank-no">${index + 1}</b>${esc(row.menu_name || row.folder_name)}</span>
      <span class="bar"><i style="width:${row.rate}%"></i></span>
      <span class="pct">${row.rate}%</span>
    </div>`).join("");
}

function canvasNonzeroRate(row) {
  const total = Number(row.total) || 0;
  if (!total) return 0;
  if (row.nonzero_rate != null) return Number(row.nonzero_rate) || 0;
  return Math.round((Number(row.nonzero) || 0) * 1000 / total) / 10;
}

function renderNonzeroTopCanvases(data) {
  const rows = [...(data.canvases || [])].filter((row) => !row.unmatched)
    .sort((a, b) => (canvasNonzeroRate(b) - canvasNonzeroRate(a)) || String(a.folder_name).localeCompare(String(b.folder_name), "zh-CN"))
    .slice(0, 5);
  if (!rows.length) {
    $("#canvasNonzeroTopRank").innerHTML = `<div class="rank-empty">暂无菜单统计</div>`;
    return;
  }
  $("#canvasNonzeroTopRank").innerHTML = rows.map((row, index) => {
    const rate = canvasNonzeroRate(row);
    return `
    <div class="rank-row" title="${esc(row.menu_path || row.folder_name)} · 非零 ${Number(row.nonzero) || 0}/${row.total}">
      <span class="nm"><b class="rank-no">${index + 1}</b>${esc(row.menu_name || row.folder_name)}</span>
      <span class="bar"><i style="width:${Math.max(0, Math.min(100, rate))}%"></i></span>
      <span class="pct">${rate}%</span>
    </div>`;
  }).join("");
}

function renderNonzeroCanvases(data) {
  const rows = [...(data.canvases || [])].filter((row) => !row.unmatched)
    .sort((a, b) => (canvasNonzeroRate(a) - canvasNonzeroRate(b)) || String(a.folder_name).localeCompare(String(b.folder_name), "zh-CN"))
    .slice(0, 5);
  if (!rows.length) {
    $("#canvasNonzeroRank").innerHTML = `<div class="rank-empty">暂无菜单统计</div>`;
    return;
  }
  $("#canvasNonzeroRank").innerHTML = rows.map((row, index) => {
    const rate = canvasNonzeroRate(row);
    return `
    <div class="rank-row ${rate < 80 ? "low" : ""}" title="${esc(row.menu_path || row.folder_name)} · 非零 ${Number(row.nonzero) || 0}/${row.total}">
      <span class="nm"><b class="rank-no">${index + 1}</b>${esc(row.menu_name || row.folder_name)}</span>
      <span class="bar"><i style="width:${Math.max(0, Math.min(100, rate))}%"></i></span>
      <span class="pct">${rate}%</span>
    </div>`;
  }).join("");
}

function menuRate(has, total) {
  const denominator = Number(total) || 0;
  if (!denominator) return null;
  return Math.round((Number(has) || 0) * 1000 / denominator) / 10;
}

function menuRateClass(value) {
  if (value === null) return "";
  if (value <= 0) return "zero";
  if (value < 80) return "warn";
  return "ok";
}

function menuOrderNumber(value) {
  const text = String(value ?? "").trim();
  if (!text) return 1e9;
  const number = Number(text);
  return Number.isFinite(number) ? number : 1e9;
}

function compareMenuOrder(a, b) {
  return (menuOrderNumber(a.menu_parent_cdsx) - menuOrderNumber(b.menu_parent_cdsx))
    || (menuOrderNumber(a.menu_cdsx) - menuOrderNumber(b.menu_cdsx));
}

function normalizedMenuRows(data) {
  return (data?.canvases || []).map((canvas) => {
    const total = Number(canvas.total) || 0;
    const hasData = Number(canvas.has_data) || 0;
    const nonTotal = canvas.non_supplemental_total == null ? total : Number(canvas.non_supplemental_total) || 0;
    const nonHas = canvas.non_supplemental_has_data == null ? hasData : Number(canvas.non_supplemental_has_data) || 0;
    const suppTotal = Number(canvas.supplemental_total) || 0;
    const suppHas = Number(canvas.supplemental_has_data) || 0;
    const nonzero = Number(canvas.nonzero) || 0;
    const nonNonzero = canvas.non_supplemental_nonzero == null ? nonzero : Number(canvas.non_supplemental_nonzero) || 0;
    const suppNonzero = Number(canvas.supplemental_nonzero) || 0;
    const unmarkedTotal = Number(canvas.unmarked_total) || 0;
    return {
      ...canvas,
      total,
      hasData,
      nonTotal,
      nonHas,
      suppTotal,
      suppHas,
      nonzero,
      nonNonzero,
      suppNonzero,
      suppRate: menuRate(suppHas, suppTotal),
      suppNonzeroRate: menuRate(suppNonzero, suppTotal),
      unmarkedTotal,
      rate: menuRate(hasData, total),
      nonRate: menuRate(nonHas, nonTotal),
      nonzeroRate: menuRate(nonzero, total),
      nonNonzeroRate: menuRate(nonNonzero, nonTotal),
    };
  });
}

function filteredMenuRows() {
  const rows = normalizedMenuRows(state.data);
  const keyword = state.menuSearch.trim().toLowerCase();
  const filtered = rows.filter((row) => {
    if (state.menuFilter === "zero" && row.rate !== 0) return false;
    if (state.menuFilter === "supp" && row.suppTotal <= 0) return false;
    if (!keyword) return true;
    return `${row.menu_name || ""} ${row.menu_path || ""} ${row.folder_name || ""}`.toLowerCase().includes(keyword);
  });
  const byName = (a, b) => String(a.menu_path || a.menu_name || a.folder_name || "").localeCompare(
    String(b.menu_path || b.menu_name || b.folder_name || ""), "zh-CN",
  );
  const byMenu = (a, b) => (Number(Boolean(a.unmatched)) - Number(Boolean(b.unmatched))) || compareMenuOrder(a, b) || byName(a, b);
  if (state.menuSort === "menu") return filtered.sort(byMenu);
  if (state.menuSort === "totalDesc") return filtered.sort((a, b) => (b.total - a.total) || byName(a, b));
  if (state.menuSort === "nonRateDesc") {
    return filtered.sort((a, b) => ((b.nonRate ?? -1) - (a.nonRate ?? -1)) || byName(a, b));
  }
  if (state.menuSort === "nonzeroRateDesc") {
    return filtered.sort((a, b) => ((b.nonzeroRate ?? -1) - (a.nonzeroRate ?? -1)) || byName(a, b));
  }
  return filtered.sort((a, b) => ((b.rate ?? -1) - (a.rate ?? -1)) || byName(a, b));
}

function menuRateCell(value) {
  if (value === null) return `<td class="ml-rate"><span class="ml-na">—</span></td>`;
  const klass = menuRateClass(value);
  const width = Math.max(0, Math.min(100, value));
  return `<td class="ml-rate ${klass}"><b class="ml-pct">${value.toFixed(1)}%</b><span class="ml-bar"><i style="width:${width}%"></i></span></td>`;
}

function menuCountCell(value, start = false, options = null) {
  const klass = start ? "ml-num ml-gstart" : "ml-num";
  if (!options || Number(value) === 0) return `<td class="${klass}">${value}</td>`;
  const hasDataAttr = options.hasData ? ' data-menu-has-data="1"' : "";
  const nonzeroAttr = options.nonzero ? ' data-menu-nonzero="1"' : "";
  return `<td class="${klass} ml-click" data-menu-group="${options.group}" data-menu-folder="${esc(options.folder || "")}"${hasDataAttr}${nonzeroAttr} title="${esc(options.title || "查看指标明细")}">${value}</td>`;
}

function menuFooterRateCell(value) {
  if (value === null) return `<td class="ml-rate"><span class="ml-na">—</span></td>`;
  const klass = menuRateClass(value);
  const width = Math.max(0, Math.min(100, value));
  return `<td class="ml-rate ${klass}"><b class="ml-pct">${value.toFixed(1)}%</b><span class="ml-bar"><i style="width:${width}%"></i></span></td>`;
}

function menuDashCell(start = false) {
  const klass = start ? "ml-num ml-gstart" : "ml-num";
  return `<td class="${klass}"><span class="ml-na">—</span></td>`;
}

function menuFooter(rows, filtered) {
  const sum = (key) => rows.reduce((total, row) => total + Number(row[key] || 0), 0);
  const total = sum("total");
  const hasData = sum("hasData");
  const nonTotal = sum("nonTotal");
  const nonHas = sum("nonHas");
  const suppTotal = sum("suppTotal");
  const suppHas = sum("suppHas");
  const suppNonzero = sum("suppNonzero");
  const nonzero = sum("nonzero");
  const nonNonzero = sum("nonNonzero");
  const allRate = menuRate(hasData, total);
  const nonRate = menuRate(nonHas, nonTotal);
  const nonzeroRate = menuRate(nonzero, total);
  const nonNonzeroRate = menuRate(nonNonzero, nonTotal);
  const label = filtered ? `筛选结果 · ${rows.length} 个菜单` : `合计 · ${rows.length} 个菜单`;
  return `<tr>
    <td>${label}</td>
    <td class="ml-num">${total}</td>
    <td class="ml-num ml-gstart">${total}</td><td class="ml-num">${hasData}</td>${menuFooterRateCell(allRate)}<td class="ml-num">${nonzero}</td>${menuFooterRateCell(nonzeroRate)}
    <td class="ml-num ml-gstart">${nonTotal}</td><td class="ml-num">${nonHas}</td>${menuFooterRateCell(nonRate)}<td class="ml-num">${nonNonzero}</td>${menuFooterRateCell(nonNonzeroRate)}
    <td class="ml-num ml-gstart">${suppTotal}</td><td class="ml-num">${suppHas}</td>${menuFooterRateCell(menuRate(suppHas, suppTotal))}<td class="ml-num">${suppNonzero}</td>${menuFooterRateCell(menuRate(suppNonzero, suppTotal))}
  </tr>`;
}

function skeletonMenuRows() {
  const keyword = state.menuSearch.trim().toLowerCase();
  const byName = (a, b) => String(a.menu_name || a.folder_name || "").localeCompare(
    String(b.menu_name || b.folder_name || ""), "zh-CN",
  );
  return (state.menuSkeleton || [])
    .map((folder) => ({
      menu_name: folder.menu_title || folder.name || "",
      menu_path: folder.menu_path || "",
      folder_name: folder.name || "",
      menu_parent_cdsx: folder.menu_parent_cdsx || "",
      menu_cdsx: folder.cdsx || "",
    }))
    .filter((row) => {
      if (!keyword) return true;
      return `${row.menu_name} ${row.menu_path} ${row.folder_name}`.toLowerCase().includes(keyword);
    })
    .sort((a, b) => compareMenuOrder(a, b) || byName(a, b));
}

function skeletonDashCell(start = false, rate = false) {
  const klass = rate ? "ml-rate" : start ? "ml-num ml-gstart" : "ml-num";
  return `<td class="${klass}"><span class="ml-na">-</span></td>`;
}

function renderMenuSkeleton(statusText = "尚未查询") {
  const rows = skeletonMenuRows();
  const allCount = (state.menuSkeleton || []).length;
  $("#menuListSub").textContent = `${allCount} 个菜单 · ${statusText}`;
  $("#menuFilterAll").textContent = String(allCount);
  $("#menuFilterZero").textContent = "-";
  $("#menuFilterSupp").textContent = "-";
  $("#menuListSort").disabled = true;
  $("#menuListExport").disabled = true;
  $$(".menu-list-filters .chip").forEach((chip) => {
    chip.disabled = true;
    chip.classList.toggle("on", chip.dataset.menuFilter === "all");
  });
  $("#menuListWarn").textContent = "";
  $("#menuListBody").innerHTML = rows.map((row) => `
    <tr>
      <td><div class="ml-menu-name"><span title="${esc(row.menu_name)}">${esc(row.menu_name)}</span></div><div class="ml-menu-path" title="${esc(row.menu_path)}">${esc(row.menu_path)}</div></td>
      ${skeletonDashCell()}${skeletonDashCell(true)}${skeletonDashCell()}${skeletonDashCell(false, true)}${skeletonDashCell()}${skeletonDashCell(false, true)}${skeletonDashCell(true)}${skeletonDashCell()}${skeletonDashCell(false, true)}${skeletonDashCell()}${skeletonDashCell(false, true)}${skeletonDashCell(true)}${skeletonDashCell()}${skeletonDashCell(false, true)}${skeletonDashCell()}${skeletonDashCell(false, true)}
    </tr>`).join("");
  $("#menuListFoot").innerHTML = rows.length
    ? `<tr><td>合计 · ${rows.length} 个菜单</td>${Array.from({ length: 16 }, (_, index) => skeletonDashCell(index === 1 || index === 6 || index === 11)).join("")}</tr>`
    : "";
  $("#menuListEmpty").classList.toggle("hidden", rows.length > 0);
  $("#menuListFootNote").textContent = statusText === "正在查询…" ? "正在实时查询业务库…" : "查询后展示出数统计";
}

function renderMenuListMessage(message, subText) {
  $("#menuListSub").textContent = subText;
  $("#menuListBody").innerHTML = `<tr><td colspan="17" class="menu-list-placeholder">${esc(message)}</td></tr>`;
  $("#menuListFoot").innerHTML = "";
  $("#menuListEmpty").classList.add("hidden");
  for (const id of ["menuFilterAll", "menuFilterZero", "menuFilterSupp"]) $(`#${id}`).textContent = "-";
  $("#menuListSort").disabled = true;
  $("#menuListExport").disabled = true;
  $$(".menu-list-filters .chip").forEach((chip) => { chip.disabled = true; });
  $("#menuListWarn").textContent = "";
  $("#menuListFootNote").textContent = "—";
}

async function loadMenuSkeleton() {
  const token = ++state.menuSkeletonToken;
  const system = state.system;
  try {
    const data = await api(`/api/input-folders?system=${encodeURIComponent(system)}`);
    if (token !== state.menuSkeletonToken || system !== state.system) return;
    state.menuSkeleton = Array.isArray(data.folders) ? data.folders : [];
    state.menuSkeletonSystem = system;
  } catch {
    if (token !== state.menuSkeletonToken || system !== state.system) return;
    if (!state.data) {
      if ((state.menuSkeleton || []).length) renderMenuSkeleton();
      else renderMenuListMessage("菜单清单加载失败，查询后展示", "尚未查询");
    }
    return;
  }
  if (state.data) return;
  if ((state.menuSkeleton || []).length) renderMenuSkeleton();
  else renderMenuListMessage("当前系统暂无菜单", "尚未查询");
}

function renderMenuList(data) {
  if (!data) {
    if ((state.menuSkeleton || []).length) renderMenuSkeleton();
    else renderMenuListMessage("正在加载菜单…", "正在加载菜单…");
    return;
  }
  const allRows = normalizedMenuRows(data);
  const rows = filteredMenuRows();
  const totalIndicators = allRows.reduce((total, row) => total + row.total, 0);
  const suppTotal = allRows.reduce((total, row) => total + row.suppTotal, 0);
  const unmarked = Number(data.summary?.unmarked_total)
    || allRows.reduce((total, row) => total + row.unmarkedTotal, 0);
  $("#menuListSub").textContent = `${allRows.length} 个菜单 · ${totalIndicators} 个指标 · 补录 ${suppTotal} 个`;
  $("#menuListSort").disabled = false;
  $$(".menu-list-filters .chip").forEach((chip) => { chip.disabled = false; });
  $("#menuFilterAll").textContent = String(allRows.length);
  $("#menuFilterZero").textContent = String(allRows.filter((row) => row.rate === 0).length);
  $("#menuFilterSupp").textContent = String(allRows.filter((row) => row.suppTotal > 0).length);
  $("#menuListWarn").textContent = unmarked > 0 ? `${unmarked} 个指标未标记补录属性，按“非补录”统计` : "";
  $$(".menu-list-filters .chip").forEach((chip) => chip.classList.toggle("on", chip.dataset.menuFilter === state.menuFilter));

  $("#menuListBody").innerHTML = rows.map((row) => {
    const name = row.menu_name || row.folder_name || "";
    const path = row.menu_path || row.folder_name || "";
    const badge = row.suppTotal > 0 ? `<b class="ml-supp-badge">补录 ${row.suppTotal}</b>` : "";
    const folder = row.folder_name || "";
    const suppCells = row.suppTotal > 0
      ? `<td class="ml-num ml-gstart ml-click" data-menu-group="supp" data-menu-folder="${esc(folder)}" title="查看补录指标明细">${row.suppTotal}</td>${menuCountCell(row.suppHas, false, { group: "supp", folder, hasData: true, title: "查看补录有数指标明细" })}${menuRateCell(row.suppRate)}${menuCountCell(row.suppNonzero, false, { group: "supp", folder, nonzero: true, title: "查看补录非零指标明细" })}${menuRateCell(row.suppNonzeroRate)}`
      : `${menuDashCell(true)}${menuDashCell()}<td class="ml-rate"><span class="ml-na">—</span></td>${menuDashCell()}<td class="ml-rate"><span class="ml-na">—</span></td>`;
    return `<tr data-menu-folder="${esc(folder)}">
      <td><div class="ml-menu-name"><span title="${esc(name)}">${esc(name)}</span>${badge}</div><div class="ml-menu-path" title="${esc(path)}">${esc(path)}</div></td>
      ${menuCountCell(row.total, false, { group: "all", folder, title: "查看全部指标明细" })}
      ${menuCountCell(row.total, true, { group: "all", folder, title: "查看全部指标明细" })}${menuCountCell(row.hasData, false, { group: "all", folder, hasData: true, title: "查看有数指标明细" })}${menuRateCell(row.rate)}${menuCountCell(row.nonzero, false, { group: "all", folder, nonzero: true, title: "查看非零指标明细" })}${menuRateCell(row.nonzeroRate)}
      ${menuCountCell(row.nonTotal, true, { group: "non", folder, title: "查看非补录指标明细" })}${menuCountCell(row.nonHas, false, { group: "non", folder, hasData: true, title: "查看非补录有数指标明细" })}${menuRateCell(row.nonRate)}${menuCountCell(row.nonNonzero, false, { group: "non", folder, nonzero: true, title: "查看非补录非零指标明细" })}${menuRateCell(row.nonNonzeroRate)}
      ${suppCells}
    </tr>`;
  }).join("");
  $("#menuListFoot").innerHTML = rows.length ? menuFooter(rows, rows.length !== allRows.length || Boolean(state.menuSearch) || state.menuFilter !== "all") : "";
  $("#menuListEmpty").classList.toggle("hidden", rows.length > 0);
  $("#menuListFootNote").textContent = suppTotal > 0
    ? "补录指标结果来自平台 paraCal 接口；「已补录」按统计区间内平台返回了数值统计"
    : "当前系统未配置补录指标";
  $("#menuListExport").disabled = rows.length === 0;
}

function exportMenuListCsv() {
  const rows = filteredMenuRows();
  if (!rows.length) return;
  const header = ["菜单", "菜单路径", "指标数", "全部应出", "全部有数", "全部出数率", "全部非零数", "全部非零出数率", "非补录应出", "非补录有数", "非补录出数率", "非补录非零数", "非补录非零出数率", "补录数", "已补录", "补录率", "补录非零数", "补录非零出数率"];
  const lines = [header.join(",")];
  for (const row of rows) {
    lines.push([
      row.menu_name || row.folder_name || "",
      row.menu_path || "",
      row.total,
      row.total,
      row.hasData,
      row.rate === null ? "" : `${row.rate.toFixed(1)}%`,
      row.nonzero,
      row.nonzeroRate === null ? "" : `${row.nonzeroRate.toFixed(1)}%`,
      row.nonTotal,
      row.nonHas,
      row.nonRate === null ? "" : `${row.nonRate.toFixed(1)}%`,
      row.nonNonzero,
      row.nonNonzeroRate === null ? "" : `${row.nonNonzeroRate.toFixed(1)}%`,
      row.suppTotal,
      "",
      "",
      "",
      "",
    ].map((value) => `"${String(value).replace(/"/g, '""')}"`).join(","));
  }
  const blob = new Blob(["\ufeff" + lines.join("\n")], { type: "text/csv;charset=utf-8" });
  const url = URL.createObjectURL(blob);
  const link = document.createElement("a");
  link.href = url;
  link.download = `菜单出数清单-${state.env || "env"}-${new Date().toISOString().slice(0, 10)}.csv`;
  link.click();
  URL.revokeObjectURL(url);
}

function exportDrillCsv() {
  if (drillState.kind === "canvases") return;
  const rows = filterRows(drillBaseRows());
  if (!rows.length) return;
  const header = ["菜单", "指标编码", "指标名称", "指标值", "状态", "是否补录", "说明"];
  const lines = [header.join(",")];
  for (const item of rows) {
    lines.push([
      item.menu_name || item.folder_name || "",
      item.code,
      item.name || "",
      item.value || "",
      item.has_data ? "有数据" : "无数据",
      item.supplemental ? "是" : "否",
      item.error || "",
    ].map((value) => `"${String(value).replace(/"/g, '""')}"`).join(","));
  }
  const blob = new Blob(["\ufeff" + lines.join("\n")], { type: "text/csv;charset=utf-8" });
  const url = URL.createObjectURL(blob);
  const link = document.createElement("a");
  const title = String($("#drillTitle").textContent || "指标明细").replace(/[\\/:*?"<>|\s]+/g, "_").replace(/^_+|_+$/g, "") || "指标明细";
  link.href = url;
  link.download = `${title}-${new Date().toISOString().slice(0, 10)}.csv`;
  link.click();
  URL.revokeObjectURL(url);
}

function renderAll(data) {
  state.data = data;
  renderKpis(data);
  renderTopCanvases(data);
  renderCanvases(data);
  renderNonzeroTopCanvases(data);
  renderNonzeroCanvases(data);
  renderMenuList(data);
  const scopeUnit = reportScope === "canvas" ? "菜单页面指标" : reportScope === "extracted" ? "已抽数指标" : "原子指标";
  const scopeRule = reportScope === "canvas"
    ? "菜单页面指标的「有数」：复合指标取平台 paraCal 返回值，其余指标按展开的全部原子指标均有数且能计算出指标值计算（比率分母为 0 视为无数据）；「非零」按返回/计算值不等于 0 计算。"
    : reportScope === "extracted"
      ? `按已保存清单中的指标名称匹配原子指标；未匹配的名称计入零数据。清单 ${extractedState.names.length} 个，匹配 ${extractedState.names.length - (data.summary.unmatched_total || 0)} 个，未匹配 ${data.summary.unmatched_total || 0} 个。`
      : "";
  const scopeText = reportScope === "extracted"
    ? `当前环境<b>已保存</b>的<b>${scopeUnit}清单</b>（按指标名称匹配原子指标）`
    : `当前选定系统的<b>全部菜单</b>配置的<b>${scopeUnit}</b>（按菜单+指标去重）`;
  const rateDenominator = reportScope === "extracted" ? "已保存清单的指标数" : `菜单配置的${scopeUnit}数`;
  $("#defNote").innerHTML = `<b>统计范围：</b>${scopeText}。<b>口径说明：</b>「有数」= 普通指标实时查询业务库 <b>ADS 层</b>（把 ADS 计算 SQL 改写成存在性查询执行），补录指标和复合指标调用平台 <b>paraCal</b> 接口取值；「零数据」= 查不到数据、脚本未生成或查询报错；「出数率」= ADS 有数指标数 ÷ ${rateDenominator}。${scopeRule}每次统计都会重新连接业务库执行查询，标题栏显示查询时间。`;
}

function setBusy(busy) {
  state.loading = busy;
  $("#refreshBtn").disabled = busy;
  $("#queryBtn").disabled = busy;
  const archiveBtn = $("#archiveBtn");
  if (archiveBtn) archiveBtn.disabled = busy || !state.data;
  $("#refreshBtn").textContent = busy ? "查询中…" : "刷新统计";
  $("#queryBtn").textContent = busy ? "查询中…" : "查询";
}

const ARCHIVE_SCOPE_LABELS = {
  atomic: "原子指标出数率",
  canvas: "菜单页面指标出数率",
  extracted: "已抽数指标出数率",
};
const archiveState = { items: [], loading: false };

function archiveScopeValue() {
  return reportScope === "extracted" ? "extracted" : reportScope;
}

function showToast(message, tone = "ok") {
  const box = $("#toast");
  if (!box) return;
  box.textContent = message;
  box.className = `toast show ${tone}`;
  clearTimeout(showToast.timer);
  showToast.timer = setTimeout(() => {
    box.className = "toast";
  }, 3200);
}

async function archiveCurrentReport() {
  if (!state.data || state.loading) return;
  const button = $("#archiveBtn");
  if (button) {
    button.disabled = true;
    button.textContent = "归档中…";
  }
  try {
    const meta = await api("/api/reports/archive", {
      method: "POST",
      body: JSON.stringify({
        env: state.env,
        system: state.system,
        scope: archiveScopeValue(),
        start: state.start,
        end: state.end,
        report: state.data,
      }),
    });
    showToast(`已归档：${String(meta.archived_at || "").replace("T", " ")}（${meta.row_count ?? 0} 条）`);
  } catch (error) {
    showToast(`归档失败：${error.message}`, "error");
  } finally {
    if (button) {
      button.disabled = !state.data || state.loading;
      button.textContent = "归档";
    }
  }
}

function openArchiveModal() {
  $("#archiveModal").classList.add("show");
  $("#backdrop").classList.add("show");
  loadArchives();
}

function closeArchiveModal() {
  $("#archiveModal").classList.remove("show");
  const drillOpen = Boolean($("#drillModal")?.classList.contains("show"));
  const extractOpen = Boolean($("#extractModal")?.classList.contains("show"));
  if (!drillOpen && !extractOpen) {
    $("#backdrop").classList.remove("show");
  }
}

async function loadArchives() {
  archiveState.loading = true;
  $("#archiveBody").innerHTML = '<tr><td colspan="7" class="empty-cell">正在读取归档记录…</td></tr>';
  $("#archiveEmpty").classList.add("hidden");
  try {
    const params = new URLSearchParams({ env: state.env, system: state.system, scope: archiveScopeValue() });
    const items = await api(`/api/reports/archives?${params.toString()}`);
    archiveState.items = Array.isArray(items) ? items : [];
  } catch (error) {
    archiveState.items = [];
    showToast(`归档记录读取失败：${error.message}`, "error");
  } finally {
    archiveState.loading = false;
    renderArchives();
  }
}

function renderArchives() {
  const items = archiveState.items || [];
  $("#archiveCount").textContent = items.length ? `${items.length} 条` : "";
  $("#archiveBody").innerHTML = items.map((meta) => {
    const summary = meta.summary || {};
    const total = meta.row_count ?? summary.total ?? "—";
    const hasData = summary.has_data ?? "—";
    const archivedAt = String(meta.archived_at || "").replace("T", " ");
    const windowText = `${meta.start || "—"} ~ ${meta.end || "—"}`;
    const envText = meta.env_name || meta.env_key || "";
    const href = `/api/reports/archives/${encodeURIComponent(meta.id)}/download?format=csv&env=${encodeURIComponent(meta.env_key || state.env)}`;
    return `<tr>
      <td class="mono">${esc(archivedAt)}</td>
      <td>${esc(ARCHIVE_SCOPE_LABELS[meta.scope] || meta.scope || "")}</td>
      <td>${esc(envText)}</td>
      <td class="mono">${esc(windowText)}</td>
      <td class="num">${esc(String(total))}</td>
      <td class="num">${esc(String(hasData))}</td>
      <td><div class="archive-actions"><button class="hbtn" type="button" data-archive-open="${esc(meta.id)}">打开</button><a class="hbtn" href="${esc(href)}">CSV</a></div></td>
    </tr>`;
  }).join("");
  $("#archiveEmpty").classList.toggle("hidden", items.length > 0);
  $("#archiveFootHint").textContent = items.length ? "打开归档后为只读视图；点击「查询」返回实时统计" : "";
}

async function openArchivedReport(archiveId) {
  try {
    const payload = await api(`/api/reports/archives/${encodeURIComponent(archiveId)}?env=${encodeURIComponent(state.env)}`);
    const meta = payload.meta || {};
    const report = payload.report;
    if (!report) throw new Error("归档内容为空");
    state.archived = meta;
    state.data = report;
    renderAll(report);
    closeArchiveModal();
    $("#headMeta").textContent = `归档 · ${String(meta.archived_at || "").replace("T", " ")} · ${meta.env_name || meta.env_key || ""} · ${meta.system || ""} · ${meta.start || ""} ~ ${meta.end || ""}`;
    showToast(`已打开归档：${String(meta.archived_at || "").replace("T", " ")}（只读）`);
  } catch (error) {
    showToast(`打开归档失败：${error.message}`, "error");
  }
}

function renderError(message) {
  state.data = null;
  $("#headMeta").textContent = `统计失败：${message}`;
  $("#kpis").innerHTML = `<div class="loading-box error">实时查询失败：${esc(message)}</div>`;
  if ((state.menuSkeleton || []).length) renderMenuSkeleton("统计失败");
  else renderMenuListMessage(`统计失败：${message}`, "统计失败");
}

function cancelReport() {
  state.reportSeq += 1;
  state.loading = false;
  setBusy(false);
}

function resetToIdle() {
  cancelReport();
  state.data = null;
  state.archived = null;
  state.menuFilter = "all";
  state.menuSearch = "";
  state.menuSort = "menu";
  $("#menuListSearch").value = "";
  $("#menuListSort").value = "menu";
  if (state.menuSkeletonSystem !== state.system) {
    state.menuSkeleton = [];
    state.menuSkeletonSystem = "";
  }
  $("#headMeta").textContent = reportScope === "extracted" && !extractedState.names.length
    ? "尚未查询：请先导入已抽数指标清单"
    : "尚未查询：选择统计区间后点击「查询」";
  renderKpiSkeleton();
  $("#canvasTopRank").innerHTML = `<div class="rank-empty">尚未查询</div>`;
  $("#canvasRank").innerHTML = `<div class="rank-empty">尚未查询</div>`;
  $("#canvasNonzeroTopRank").innerHTML = `<div class="rank-empty">尚未查询</div>`;
  $("#canvasNonzeroRank").innerHTML = `<div class="rank-empty">尚未查询</div>`;
  if (reportScope === "extracted") {
    if (!extractedState.names.length) {
      renderMenuListMessage("请先导入已抽数指标清单", "尚未导入");
    } else {
      renderMenuListMessage(`已保存 ${extractedState.names.length} 个指标，点击「查询」查看出数率`, "待查询");
    }
    return;
  }
  renderMenuList(null);
  loadMenuSkeleton().catch(() => {});
}

function normalizeExtractName(value) {
  return String(value || "").replace(/\s+/g, " ").trim();
}

function buildExtractedReport(base) {
  const names = [...new Set((extractedState.names || []).map(normalizeExtractName).filter(Boolean))];
  const byName = new Map();
  const byCode = new Map();
  for (const item of base.details || []) {
    const key = normalizeExtractName(item.name);
    if (key) {
      if (!byName.has(key)) byName.set(key, []);
      byName.get(key).push(item);
    }
    if (item.code) {
      if (!byCode.has(item.code)) byCode.set(item.code, []);
      byCode.get(item.code).push(item);
    }
  }
  const details = names.map((name) => {
    const matches = byName.get(name) || [];
    if (!matches.length) {
      return {
        code: "", name, folder_name: "__unmatched__", menu_name: "未匹配指标",
        menu_path: "导入清单中未找到同名原子指标", has_data: false, nonzero: false,
        value: "—", error: "画布中未找到同名原子指标", unmatched: true,
        supplemental: false, supplemental_flag: "", values: {}, layers: {}, match_count: 0,
      };
    }
    const codeMatches = [];
    for (const code of new Set(matches.map((item) => item.code).filter(Boolean))) {
      codeMatches.push(...(byCode.get(code) || []));
    }
    const allMatches = [...matches];
    for (const item of codeMatches) {
      if (!allMatches.some((row) => row.code === item.code && row.folder_name === item.folder_name)) allMatches.push(item);
    }
    const chosen = allMatches.find((item) => item.has_data) || matches[0] || allMatches[0];
    const hasData = allMatches.some((item) => item.has_data);
    const nonzero = allMatches.some((item) => item.nonzero);
    const aliasName = chosen && chosen.name !== name ? chosen.name : "";
    return {
      ...chosen,
      name,
      has_data: hasData,
      nonzero,
      match_count: allMatches.length,
      match_note: aliasName ? "同编码取数（该编码在已生成 ADS 的画布中有数据）" : "",
      unmatched: false,
    };
  });
  const matched = details.filter((item) => !item.unmatched);
  const total = details.length;
  const hasData = matched.filter((item) => item.has_data).length;
  const nonzero = matched.filter((item) => item.nonzero).length;
  const supp = matched.filter((item) => item.supplemental);
  const nonSupp = matched.filter((item) => !item.supplemental);
  const unmarked = matched.filter((item) => !String(item.supplemental_flag || "").trim()).length;
  const errors = matched.filter((item) => item.error).length;
  const summary = {
    ...(base.summary || {}),
    total,
    has_data: hasData,
    nonzero,
    zero: total - hasData,
    rate: total ? Math.round(hasData * 1000 / total) / 10 : 0,
    nonzero_rate: total ? Math.round(nonzero * 1000 / total) / 10 : 0,
    errors,
    supplemental_total: supp.length,
    supplemental_has_data: supp.filter((item) => item.has_data).length,
    supplemental_nonzero: supp.filter((item) => item.nonzero).length,
    non_supplemental_total: nonSupp.length,
    non_supplemental_has_data: nonSupp.filter((item) => item.has_data).length,
    non_supplemental_nonzero: nonSupp.filter((item) => item.nonzero).length,
    unmarked_total: unmarked,
    unmatched_total: total - matched.length,
  };
  const groups = new Map();
  for (const item of details) {
    const key = item.unmatched ? "__unmatched__" : item.folder_name || item.menu_name || "__unknown__";
    if (!groups.has(key)) {
      groups.set(key, {
        folder_name: key,
        menu_name: item.unmatched ? "未匹配指标" : item.menu_name || item.folder_name,
        menu_path: item.unmatched ? "导入清单中未找到同名原子指标" : item.menu_path || item.folder_name,
        menu_parent_cdsx: item.menu_parent_cdsx || "",
        menu_cdsx: item.menu_cdsx || "",
        unmatched: Boolean(item.unmatched),
        details: [],
      });
    }
    groups.get(key).details.push(item);
  }
  const canvases = [...groups.values()].map((group) => {
    const rows = group.details;
    const groupHas = rows.filter((item) => item.has_data).length;
    const groupNonzero = rows.filter((item) => item.nonzero).length;
    const groupSupp = rows.filter((item) => item.supplemental);
    const groupNonSupp = rows.filter((item) => !item.supplemental);
    return {
      folder_name: group.folder_name,
      menu_name: group.menu_name,
      menu_path: group.menu_path,
      menu_parent_cdsx: group.menu_parent_cdsx,
      menu_cdsx: group.menu_cdsx,
      unmatched: group.unmatched,
      total: rows.length,
      has_data: groupHas,
      nonzero: groupNonzero,
      zero: rows.length - groupHas,
      rate: rows.length ? Math.round(groupHas * 1000 / rows.length) / 10 : 0,
      nonzero_rate: rows.length ? Math.round(groupNonzero * 1000 / rows.length) / 10 : 0,
      supplemental_total: groupSupp.length,
      supplemental_has_data: groupSupp.filter((item) => item.has_data).length,
      supplemental_nonzero: groupSupp.filter((item) => item.nonzero).length,
      non_supplemental_total: groupNonSupp.length,
      non_supplemental_has_data: groupNonSupp.filter((item) => item.has_data).length,
      non_supplemental_nonzero: groupNonSupp.filter((item) => item.nonzero).length,
      unmarked_total: group.unmatched ? 0 : rows.filter((item) => !String(item.supplemental_flag || "").trim()).length,
    };
  });
  canvases.sort((a, b) => {
    if (a.unmatched !== b.unmatched) return a.unmatched ? 1 : -1;
    return compareMenuOrder(a, b) || String(a.menu_name || "").localeCompare(String(b.menu_name || ""), "zh-CN");
  });
  return {
    ...base,
    summary,
    canvases,
    details,
    scope: {
      ...(base.scope || {}),
      granularity: "extracted",
      canvas_count: canvases.length,
      imported_count: total,
      matched_count: matched.length,
      unmatched_count: total - matched.length,
    },
  };
}

function applyExtractedData(data) {
  extractedState.selected.clear();
  extractedState.items = (data.items || []).map((item) => ({ ...item, name: normalizeExtractName(item.name) })).filter((item) => item.name);
  extractedState.names = [...new Set(extractedState.items.map((item) => item.name))];
  extractedState.matchedCount = Number(data.matched_count) || extractedState.items.filter((item) => item.matched_name).length;
  extractedState.filename = data.filename || "";
  extractedState.updatedAt = data.updated_at || "";
  updateExtractBar();
}

function unmatchedExtractNames() {
  return extractedState.items.filter((item) => !item.matched_name).map((item) => item.name);
}

function updateExtractBulkActions() {
  const button = $("#extractDeleteUnmatched");
  if (!button) return;
  const count = unmatchedExtractNames().length;
  button.disabled = count === 0;
  button.textContent = count ? `删除未匹配（${count}）` : "删除未匹配";
}

function updateExtractBar() {
  const meta = $("#extractMeta");
  if (!meta) return;
  const count = extractedState.names.length;
  const matched = extractedState.matchedCount || extractedState.items.filter((item) => item.matched_name).length;
  meta.textContent = count
    ? `已保存 ${count} 个指标 · 已匹配 ${matched} 个 · 未匹配 ${count - matched} 个${extractedState.filename ? ` · ${extractedState.filename}` : ""}`
    : "尚未导入，支持 CSV / Excel，按指标名称匹配原子指标";
  $("#extractManageBtn").disabled = !count;
  $("#extractClearBtn").disabled = !count;
  updateExtractBulkActions();
}

async function loadExtractedList() {
  if (!$("#extractBar")) return;
  try {
    const params = new URLSearchParams({ system: state.system });
    if (state.env) params.set("env", state.env);
    const data = await api(`/api/reports/extracted-list?${params.toString()}`);
    applyExtractedData(data);
  } catch (error) {
    extractedState.names = [];
    extractedState.items = [];
    extractedState.matchedCount = 0;
    extractedState.filename = "";
    extractedState.updatedAt = "";
    updateExtractBar();
    $("#extractMeta").textContent = `指标清单读取失败：${error.message}`;
  }
}

function fileToBase64(file) {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => {
      const result = String(reader.result || "");
      resolve(result.includes(",") ? result.split(",")[1] : result);
    };
    reader.onerror = () => reject(new Error("读取文件失败"));
    reader.readAsDataURL(file);
  });
}

async function importExtractFile(file) {
  if (!file) return;
  if (file.size > 10 * 1024 * 1024) {
    $("#extractMeta").textContent = "文件超过 10MB，请拆分后导入";
    return;
  }
  $("#extractImportBtn").disabled = true;
  $("#extractMeta").textContent = `正在导入 ${file.name}…`;
  try {
    const contentBase64 = await fileToBase64(file);
    const data = await api("/api/reports/extracted-list/import", {
      method: "POST",
      body: JSON.stringify({
        system: state.system,
        env: state.env,
        filename: file.name,
        content_base64: contentBase64,
      }),
    });
    applyExtractedData(data);
    $("#extractMeta").textContent = `已保存 ${data.count} 个指标 · 已匹配 ${data.matched_count ?? 0} 个 · 本次新增 ${data.added} 个${data.duplicates ? ` · 跳过重复 ${data.duplicates} 个` : ""}`;
    resetToIdle();
    await loadReport();
  } catch (error) {
    $("#extractMeta").textContent = `导入失败：${error.message}`;
  } finally {
    $("#extractImportBtn").disabled = false;
  }
}

async function deleteExtracted(names, clear = false) {
  try {
    const data = await api("/api/reports/extracted-list/delete", {
      method: "POST",
      body: JSON.stringify({ system: state.system, env: state.env, names, clear }),
    });
    applyExtractedData(data);
    renderExtractModal();
    resetToIdle();
    if (extractedState.names.length) await loadReport();
  } catch (error) {
    $("#extractModalHint").textContent = `删除失败：${error.message}`;
  }
}

function populateExtractMenuFilter() {
  const select = $("#extractMenuFilter");
  if (!select) return;
  const current = select.value;
  const counts = new Map();
  let unmatched = 0;
  for (const item of extractedState.items) {
    if (!item.menu_name) {
      unmatched += 1;
      continue;
    }
    counts.set(item.menu_name, (counts.get(item.menu_name) || 0) + 1);
  }
  const options = [...counts.entries()].sort((a, b) => a[0].localeCompare(b[0], "zh-CN"));
  select.innerHTML = `<option value="">全部菜单</option>`
    + options.map(([name, count]) => `<option value="${esc(name)}">${esc(name)}（${count}）</option>`).join("")
    + (unmatched ? `<option value="__unmatched__">未匹配（${unmatched}）</option>` : "");
  select.value = [...select.options].some((option) => option.value === current) ? current : "";
}

function renderExtractModal() {
  const list = $("#extractList");
  if (!list) return;
  const keyword = ($("#extractSearch").value || "").trim().toLowerCase();
  const menuFilter = $("#extractMenuFilter")?.value || "";
  const rows = extractedState.items
    .filter((item) => {
      if (menuFilter === "__unmatched__" && item.menu_name) return false;
      if (menuFilter && menuFilter !== "__unmatched__" && item.menu_name !== menuFilter) return false;
      if (!keyword) return true;
      return item.name.toLowerCase().includes(keyword)
        || String(item.matched_name || "").toLowerCase().includes(keyword)
        || String(item.menu_name || "").toLowerCase().includes(keyword);
    });
  extractedState.visibleNames = rows.map((item) => item.name);
  $("#extractModalCount").textContent = `${rows.length} / ${extractedState.items.length} 个 · 已匹配 ${extractedState.matchedCount}`;
  $("#extractModalHint").textContent = extractedState.filename ? `来源：${extractedState.filename} · ${extractedState.updatedAt}` : "";
  list.innerHTML = rows.map((item) => `
    <div class="extract-row ${extractedState.selected.has(item.name) ? "selected" : ""}">
      <label class="extract-check"><input type="checkbox" data-extract-select="${esc(item.name)}" ${extractedState.selected.has(item.name) ? "checked" : ""} aria-label="选择 ${esc(item.name)}" /></label>
      <span class="menu" title="${esc(item.menu_name || "—")}${item.menu_count > 1 ? ` · 共 ${item.menu_count} 个菜单` : ""}">${esc(item.menu_name || "—")}${item.menu_count > 1 ? `<em>等${item.menu_count}个</em>` : ""}</span>
      <span class="nm" title="${esc(item.name)}">${esc(item.name)}</span>
      <span class="match ${item.matched_name ? "" : "miss"}" title="${esc(item.matched_name || "未匹配")}">${esc(item.matched_name || "未匹配")}</span>
      <button class="x" type="button" data-extract-delete="${esc(item.name)}" title="删除">×</button>
    </div>`).join("");
  list.classList.toggle("hidden", rows.length === 0);
  $("#extractEmpty").classList.toggle("hidden", rows.length > 0);
  updateExtractBulkActions();
  syncExtractSelection();
}

function syncExtractSelection() {
  const selected = extractedState.selected;
  const visible = extractedState.visibleNames || [];
  const visibleSelected = visible.filter((name) => selected.has(name));
  const selectAll = $("#extractSelectAll");
  if (selectAll) {
    selectAll.checked = visible.length > 0 && visibleSelected.length === visible.length;
    selectAll.indeterminate = visibleSelected.length > 0 && visibleSelected.length < visible.length;
  }
  const button = $("#extractDeleteSelected");
  if (button) {
    button.disabled = selected.size === 0;
    button.textContent = selected.size ? `删除勾选行（${selected.size}）` : "删除勾选行";
  }
}

function openExtractModal() {
  if (!extractedState.names.length) return;
  extractedState.selected.clear();
  $("#extractSearch").value = "";
  populateExtractMenuFilter();
  $("#extractMenuFilter").value = "";
  renderExtractModal();
  $("#backdrop").classList.add("show");
  $("#extractModal").classList.add("show");
}

function closeExtractModal() {
  $("#extractModal").classList.remove("show");
  if (!$("#drillModal").classList.contains("show")) $("#backdrop").classList.remove("show");
}

async function loadReport() {
  if (state.loading) return;
  if (reportScope === "extracted" && !extractedState.names.length) {
    $("#headMeta").textContent = "请先导入已抽数指标清单";
    renderKpiSkeleton();
    renderMenuListMessage("请先导入已抽数指标清单", "尚未导入");
    return;
  }
  const seq = ++state.reportSeq;
  state.data = null;
  state.archived = null;
  setBusy(true);
  $("#headMeta").textContent = "正在实时查询业务库 ADS 层并调用平台 paraCal…";
  renderKpiSkeleton();
  renderMenuList(null);
  if ((state.menuSkeleton || []).length) $("#menuListSub").textContent = `${state.menuSkeleton.length} 个菜单 · 正在查询…`;
  try {
    const apiScope = reportScope === "canvas" ? "canvas" : "atomic";
    const params = new URLSearchParams({ system: state.system, live: "1", scope: apiScope });
    if (state.start) params.set("start", state.start);
    if (state.end) params.set("end", state.end);
    if (state.env) params.set("env", state.env);
    const payload = await api(`/api/reports/output-rate?${params.toString()}`);
    if (seq !== state.reportSeq) return;
    const data = reportScope === "extracted" ? buildExtractedReport(payload) : payload;
    renderAll(data);
  } catch (error) {
    if (seq === state.reportSeq) renderError(error.message);
  } finally {
    if (seq === state.reportSeq) setBusy(false);
  }
}

async function loadEnvironments() {
  try {
    const data = await api("/api/environments");
    const profiles = data.profiles || {};
    state.env = data.active_profile || Object.keys(profiles)[0] || "";
    $("#envSelect").innerHTML = Object.entries(profiles)
      .map(([key, profile]) => `<option value="${esc(key)}" ${key === state.env ? "selected" : ""}>${esc(profile.name || key)}</option>`)
      .join("");
  } catch (error) {
    $("#envSelect").innerHTML = `<option value="">环境加载失败</option>`;
  }
}

const drillState = { kind: "", menu: "", indicator: "", status: "", supplemental: "", hasDataOnly: false, nonzeroOnly: false, page: 1, pageSize: 20 };
const DRILL_TITLES = {
  all: "全部指标",
  data: "ADS 有数指标",
  nonzero: "非零指标",
  zero: "零数据指标",
  error: "查询失败指标",
  canvases: "菜单列表",
};

function openDrill(kind, options = {}) {
  if (!state.data) return;
  drillState.kind = kind;
  drillState.menu = "";
  drillState.indicator = "";
  drillState.status = "";
  drillState.supplemental = options.supplemental || "";
  drillState.hasDataOnly = options.hasData === true;
  drillState.nonzeroOnly = options.nonzero === true;
  drillState.page = 1;
  $("#menuSearch").value = "";
  $("#indicatorSearch").value = "";
  $("#drillStatusFilter").value = "";
  renderDrill();
  $("#backdrop").classList.add("show");
  $("#drillModal").classList.add("show");
}

function closeDrill() {
  $("#backdrop").classList.remove("show");
  $("#drillModal").classList.remove("show");
}

function drillBaseRows() {
  const details = state.data?.details || [];
  const kind = drillState.kind;
  if (kind === "data") return details.filter((item) => item.has_data);
  if (kind === "nonzero") return details.filter((item) => item.nonzero);
  if (kind === "zero") return details.filter((item) => !item.has_data);
  if (kind === "error") return details.filter((item) => item.error);
  if (kind.startsWith("canvas:")) {
    const folder = kind.slice("canvas:".length);
    let rows = details.filter((item) => item.folder_name === folder);
    if (drillState.supplemental === "supp") rows = rows.filter((item) => item.supplemental);
    if (drillState.supplemental === "non") rows = rows.filter((item) => !item.supplemental);
    if (drillState.hasDataOnly) rows = rows.filter((item) => item.has_data);
    if (drillState.nonzeroOnly) rows = rows.filter((item) => item.nonzero);
    return rows;
  }
  return details;
}

function filterRows(rows) {
  const indicator = drillState.indicator.trim().toLowerCase();
  return rows.filter((item) => {
    if (drillState.status === "has" && !item.has_data) return false;
    if (drillState.status === "zero" && item.has_data) return false;
    if (indicator && !`${item.code} ${item.name}`.toLowerCase().includes(indicator)) return false;
    return true;
  });
}

function pageSlice(rows) {
  const size = drillState.pageSize;
  const totalPages = Math.max(1, Math.ceil(rows.length / size));
  drillState.page = Math.min(Math.max(1, drillState.page), totalPages);
  const start = (drillState.page - 1) * size;
  return { rows: rows.slice(start, start + size), totalPages };
}

function renderPager(container, total, totalPages, handler) {
  const current = drillState.page;
  const pages = [];
  let from = Math.max(1, current - 2);
  const to = Math.min(totalPages, from + 4);
  from = Math.max(1, to - 4);
  for (let page = from; page <= to; page += 1) pages.push(page);
  container.innerHTML = `
    <span class="total">共 ${total} 条 · 第 ${current} / ${totalPages} 页</span>
    <button type="button" data-page="${current - 1}" ${current <= 1 ? "disabled" : ""}>上一页</button>
    ${pages.map((page) => `<button type="button" data-page="${page}" class="${page === current ? "on" : ""}">${page}</button>`).join("")}
    <button type="button" data-page="${current + 1}" ${current >= totalPages ? "disabled" : ""}>下一页</button>`;
  container.querySelectorAll("button[data-page]").forEach((button) => {
    button.addEventListener("click", () => {
      const page = Number(button.dataset.page);
      if (!Number.isFinite(page)) return;
      drillState.page = page;
      renderDrill();
      handler?.();
    });
  });
}

function renderDrill() {
  const isCanvas = drillState.kind === "canvases";
  $("#drillIndicatorView").classList.toggle("hidden", isCanvas);
  $("#drillCanvasView").classList.toggle("hidden", !isCanvas);
  $("#menuSearch").style.display = isCanvas ? "" : "none";
  $("#drillStatusFilter").style.display = isCanvas ? "none" : "";
  $("#indicatorSearch").style.display = isCanvas ? "none" : "";
  $("#drillExport").style.display = isCanvas ? "none" : "";
  if (isCanvas) {
    renderCanvasDrill();
    return;
  }
  const base = drillBaseRows();
  const filtered = filterRows(base);
  const { rows, totalPages } = pageSlice(filtered);
  let title = DRILL_TITLES[drillState.kind] || "指标明细";
  if (drillState.kind.startsWith("canvas:")) {
    const folder = drillState.kind.slice("canvas:".length);
    const canvas = (state.data?.canvases || []).find((row) => row.folder_name === folder);
    const titleParts = [];
    if (drillState.supplemental === "supp") titleParts.push("补录");
    if (drillState.supplemental === "non") titleParts.push("非补录");
    if (drillState.hasDataOnly) titleParts.push("有数");
    if (drillState.nonzeroOnly) titleParts.push("非零");
    const groupTitle = titleParts.length ? ` · ${titleParts.join(" · ")}` : "";
    title = `菜单：${canvas?.menu_name || folder}${groupTitle}`;
  }
  $("#drillTitle").textContent = title;
  $("#drillCount").textContent = `${filtered.length} 个指标`;
  $("#drillHint").textContent = filtered.length !== base.length ? `筛选自 ${base.length} 个` : "";
  $("#drillExport").disabled = filtered.length === 0;
  $("#drillBody").innerHTML = rows.map((item) => `
    <tr>
      <td class="canvas-cell" title="${esc(item.menu_path || item.folder_name)}">${esc(item.menu_name || item.folder_name)}</td>
      <td><div class="ind" title="${esc(item.name)} ${esc(item.code)}"><b>${esc(item.name || item.code)}${item.supplemental ? '<span class="ind-supp">补录</span>' : ""}</b><span>${esc(item.code)}</span></div></td>
      <td class="mono" style="font-size:12px" title="${esc(item.value_detail || "")}">${esc(item.value || "—")}</td>
      <td><span class="tag ${item.has_data ? "ok" : "bad"}">${item.has_data ? "有数据" : "无数据"}</span></td>
      <td style="font-size:11px;color:var(--muted)">${item.error ? esc(item.error) : esc(item.match_note || "—")}</td>
    </tr>`).join("");
  $("#drillEmpty").classList.toggle("hidden", filtered.length > 0);
  $("#drillFootHint").textContent = "";
  renderPager($("#drillPager"), filtered.length, totalPages);
}

function renderCanvasDrill() {
  const canvases = state.data?.canvases || [];
  const keyword = drillState.menu.trim().toLowerCase();
  const filtered = canvases.filter((row) => {
    if (!keyword) return true;
    return `${row.menu_name || ""} ${row.menu_path || ""} ${row.folder_name || ""}`.toLowerCase().includes(keyword);
  });
  const { rows, totalPages } = pageSlice(filtered);
  $("#drillTitle").textContent = "菜单列表";
  $("#drillCount").textContent = `${filtered.length} 个菜单`;
  $("#drillHint").textContent = "";
  $("#drillCanvasList").innerHTML = rows.map((row) => `
    <div class="canvas-item" data-canvas="${esc(row.folder_name)}" title="${esc(row.menu_path || row.folder_name)} · ${row.has_data}/${row.total}">
      <span class="nm">${esc(row.menu_name || row.folder_name)}</span>
      <span class="bar"><i style="width:${row.rate}%"></i></span>
      <span class="pct">${row.rate}%</span>
    </div>`).join("");
  $("#drillFootHint").textContent = "点击菜单查看该菜单的指标明细";
  renderPager($("#canvasPager"), filtered.length, totalPages);
}

function exportCsv() {
  const rows = state.data?.details || [];
  if (!rows.length) return;
  const header = ["指标编码", "指标名称", "菜单", "ADS", "DWS", "HDW", "ODS", "状态", "结果值", "最近校验"];
  const lines = [header.join(",")];
  for (const item of rows) {
    const status = !item.has_data ? "零数据" : item.check_status === "inconsistent" ? "有数(不一致)" : "有数";
    lines.push([item.code, item.name || "", item.menu_name || item.folder_name, ...["ADS", "DWS", "HDW", "ODS"].map((layer) => (item.values || {})[layer] || ""), status, item.value || valuesText(item), item.saved_at || ""]
      .map((value) => `"${String(value).replace(/"/g, '""')}"`).join(","));
  }
  const blob = new Blob(["\ufeff" + lines.join("\n")], { type: "text/csv;charset=utf-8" });
  const url = URL.createObjectURL(blob);
  const link = document.createElement("a");
  link.href = url;
  const reportLabel = reportScope === "canvas" ? "菜单页面指标出数率" : reportScope === "extracted" ? "已抽数指标出数率" : "原子指标出数率";
  link.download = `${reportLabel}-${state.env || "env"}-${new Date().toISOString().slice(0, 10)}.csv`;
  link.click();
  URL.revokeObjectURL(url);
}

function setTheme() {
  document.documentElement.setAttribute("data-theme", "light");
  document.documentElement.setAttribute("data-theme-mode", "light");
  const button = $("#themeBtn");
  if (button) button.textContent = "浅色";
}

/* 事件 */
$$("#sysTabs button").forEach((btn) => btn.addEventListener("click", async () => {
  state.system = btn.dataset.system;
  $$("#sysTabs button").forEach((item) => item.classList.toggle("on", item === btn));
  if (reportScope === "extracted") await loadExtractedList();
  resetToIdle();
}));
$("#envSelect").addEventListener("change", async (event) => {
  state.env = event.target.value;
  if (reportScope === "extracted") await loadExtractedList();
  resetToIdle();
});
$("#queryBtn").addEventListener("click", () => loadReport());
$("#archiveBtn").addEventListener("click", () => archiveCurrentReport());
$("#archivesBtn").addEventListener("click", () => openArchiveModal());
$("#archiveClose").addEventListener("click", closeArchiveModal);
$("#archiveCloseBtn").addEventListener("click", closeArchiveModal);
$("#archiveBody").addEventListener("click", (event) => {
  const button = event.target.closest("[data-archive-open]");
  if (button) openArchivedReport(button.dataset.archiveOpen);
});
$("#refreshBtn").addEventListener("click", loadReport);
$("#exportBtn").addEventListener("click", exportCsv);
$("#menuListSearch").addEventListener("input", (event) => {
  state.menuSearch = event.target.value;
  renderMenuList(state.data);
});
$("#menuListSort").addEventListener("change", (event) => {
  state.menuSort = event.target.value;
  renderMenuList(state.data);
});
$(".menu-list-filters").addEventListener("click", (event) => {
  const chip = event.target.closest("[data-menu-filter]");
  if (!chip) return;
  state.menuFilter = chip.dataset.menuFilter;
  renderMenuList(state.data);
});
$("#menuListExport").addEventListener("click", exportMenuListCsv);
function setMenuListFullscreen(enabled) {
  const card = $("#menuListCard");
  const button = $("#menuListFullscreen");
  card.classList.toggle("fullscreen", enabled);
  document.body.classList.toggle("menu-list-fullscreen", enabled);
  if (button) {
    button.title = enabled ? "退出全屏" : "全屏查看";
    button.setAttribute("aria-label", enabled ? "退出全屏" : "全屏查看");
    button.setAttribute("aria-pressed", enabled ? "true" : "false");
  }
}
$("#menuListFullscreen").addEventListener("click", () => {
  setMenuListFullscreen(!$("#menuListCard").classList.contains("fullscreen"));
});
document.addEventListener("keydown", (event) => {
  if (event.key !== "Escape" || !$("#menuListCard").classList.contains("fullscreen")) return;
  if ($("#drillModal").classList.contains("show")) return;
  setMenuListFullscreen(false);
});
$("#menuListBody").addEventListener("click", (event) => {
  const cell = event.target.closest("[data-menu-group]");
  if (!cell || !cell.dataset.menuFolder) return;
  openDrill("canvas:" + cell.dataset.menuFolder, {
    supplemental: cell.dataset.menuGroup,
    hasData: cell.dataset.menuHasData === "1",
    nonzero: cell.dataset.menuNonzero === "1",
  });
});
$("#kpis").addEventListener("click", (event) => {
  const card = event.target.closest("[data-drill]");
  if (card) openDrill(card.dataset.drill);
});
$("#drillCanvasList").addEventListener("click", (event) => {
  const item = event.target.closest("[data-canvas]");
  if (item) openDrill("canvas:" + item.dataset.canvas);
});
$("#menuSearch").addEventListener("input", (event) => {
  drillState.menu = event.target.value;
  drillState.page = 1;
  renderDrill();
});
$("#indicatorSearch").addEventListener("input", (event) => {
  drillState.indicator = event.target.value;
  drillState.page = 1;
  renderDrill();
});
$("#drillStatusFilter").addEventListener("change", (event) => {
  drillState.status = event.target.value;
  drillState.page = 1;
  renderDrill();
});
$("#drillExport").addEventListener("click", exportDrillCsv);
$("#drillClose").addEventListener("click", closeDrill);
$("#drillCloseBtn").addEventListener("click", closeDrill);
$("#backdrop").addEventListener("click", () => {
  if ($("#archiveModal")?.classList.contains("show")) closeArchiveModal();
  else if ($("#extractModal")?.classList.contains("show")) closeExtractModal();
  else closeDrill();
});
document.addEventListener("keydown", (event) => {
  if (event.key !== "Escape") return;
  if ($("#archiveModal")?.classList.contains("show")) closeArchiveModal();
  else if ($("#extractModal")?.classList.contains("show")) closeExtractModal();
  else closeDrill();
});

if ($("#extractBar")) {
  $("#extractImportBtn").addEventListener("click", () => $("#extractFile").click());
  $("#extractFile").addEventListener("change", async (event) => {
    const file = event.target.files?.[0];
    event.target.value = "";
    if (file) await importExtractFile(file);
  });
  $("#extractManageBtn").addEventListener("click", openExtractModal);
  $("#extractClearBtn").addEventListener("click", async () => {
    if (!extractedState.names.length) return;
    if (!confirm(`确定删除全部 ${extractedState.names.length} 个已抽数指标？`)) return;
    await deleteExtracted([], true);
  });
  $("#extractModalClose").addEventListener("click", closeExtractModal);
  $("#extractModalCloseBtn").addEventListener("click", closeExtractModal);
  $("#extractSearch").addEventListener("input", renderExtractModal);
  $("#extractMenuFilter").addEventListener("change", renderExtractModal);
  $("#extractSelectAll").addEventListener("change", (event) => {
    const visible = extractedState.visibleNames || [];
    if (event.target.checked) visible.forEach((name) => extractedState.selected.add(name));
    else visible.forEach((name) => extractedState.selected.delete(name));
    renderExtractModal();
  });
  $("#extractDeleteSelected").addEventListener("click", async () => {
    const names = [...extractedState.selected];
    if (!names.length) return;
    if (!confirm(`确定删除勾选的 ${names.length} 个指标？`)) return;
    await deleteExtracted(names);
  });
  $("#extractDeleteUnmatched").addEventListener("click", async () => {
    const names = unmatchedExtractNames();
    if (!names.length) return;
    if (!confirm(`确定删除全部 ${names.length} 个未匹配指标？`)) return;
    await deleteExtracted(names);
  });
  $("#extractDeleteAll").addEventListener("click", async () => {
    if (!extractedState.names.length) return;
    if (!confirm(`确定删除全部 ${extractedState.names.length} 个已抽数指标？`)) return;
    closeExtractModal();
    await deleteExtracted([], true);
  });
  $("#extractList").addEventListener("change", (event) => {
    const checkbox = event.target.closest("[data-extract-select]");
    if (!checkbox) return;
    const name = checkbox.dataset.extractSelect;
    if (checkbox.checked) extractedState.selected.add(name);
    else extractedState.selected.delete(name);
    checkbox.closest(".extract-row")?.classList.toggle("selected", checkbox.checked);
    syncExtractSelection();
  });
  $("#extractList").addEventListener("click", async (event) => {
    const button = event.target.closest("[data-extract-delete]");
    if (!button) return;
    const name = button.dataset.extractDelete;
    if (!confirm(`确定删除「${name}」？`)) return;
    await deleteExtracted([name]);
  });
}

$("#themeBtn").addEventListener("click", () => {
  const current = document.documentElement.getAttribute("data-theme") === "dark" ? "dark" : "light";
  setTheme(current === "dark" ? "light" : "dark");
});

/* ---------------- 自定义日期区间选择器 ---------------- */
const picker = { month: null, start: null, end: null };

function ymd(date) {
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, "0")}-${String(date.getDate()).padStart(2, "0")}`;
}
function parseYmd(text) {
  const parts = String(text || "").split("-").map(Number);
  if (parts.length !== 3 || parts.some((item) => !Number.isFinite(item))) return null;
  return new Date(parts[0], parts[1] - 1, parts[2]);
}
function startOfMonth(date) {
  return new Date(date.getFullYear(), date.getMonth(), 1);
}
function addMonths(date, count) {
  return new Date(date.getFullYear(), date.getMonth() + count, 1);
}
function sameDay(a, b) {
  return a && b && a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
}
function updateRangeText() {
  $("#dateRangeText").textContent = `${state.start} 至 ${state.end}`;
}
function updateCalHint() {
  const hint = $("#calHint");
  if (!picker.start) hint.textContent = "请选择开始日期";
  else if (!picker.end) hint.textContent = "请选择结束日期";
  else hint.textContent = `${ymd(picker.start)} ~ ${ymd(picker.end)}`;
  $("#calOk").disabled = !picker.start;
}
function renderCalendar() {
  const month = picker.month;
  $("#calTitle").textContent = `${month.getFullYear()}年${month.getMonth() + 1}月`;
  const first = new Date(month.getFullYear(), month.getMonth(), 1);
  const daysInMonth = new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate();
  const lead = first.getDay();
  const cells = [];
  for (let i = 0; i < lead; i += 1) {
    cells.push({ date: new Date(month.getFullYear(), month.getMonth(), i - lead + 1), out: true });
  }
  for (let day = 1; day <= daysInMonth; day += 1) {
    cells.push({ date: new Date(month.getFullYear(), month.getMonth(), day), out: false });
  }
  while (cells.length % 7 !== 0) {
    const next = cells[cells.length - 1].date;
    cells.push({ date: new Date(next.getFullYear(), next.getMonth(), next.getDate() + 1), out: true });
  }
  const today = new Date();
  const { start, end } = picker;
  $("#calGrid").innerHTML = cells.map(({ date, out }) => {
    const classes = ["cal-day"];
    if (out) classes.push("out");
    if (sameDay(date, today)) classes.push("today");
    const isStart = sameDay(date, start);
    const isEnd = sameDay(date, end);
    if (isStart) classes.push("range-start");
    if (isEnd) classes.push("range-end");
    if (start && end && date > start && date < end) classes.push("in-range");
    return `<button type="button" class="${classes.join(" ")}" data-date="${ymd(date)}">${date.getDate()}</button>`;
  }).join("");
  updateCalHint();
}
function openCalendar() {
  picker.start = state.start ? parseYmd(state.start) : null;
  picker.end = state.end ? parseYmd(state.end) : null;
  picker.month = startOfMonth(picker.start || new Date());
  renderCalendar();
  $("#calendar").hidden = false;
  $("#dateRangeBtn").setAttribute("aria-expanded", "true");
  document.addEventListener("mousedown", onDocumentMouseDown);
}
function closeCalendar() {
  $("#calendar").hidden = true;
  $("#dateRangeBtn").setAttribute("aria-expanded", "false");
  document.removeEventListener("mousedown", onDocumentMouseDown);
}
function onDocumentMouseDown(event) {
  if (!event.target.closest("#dateRange")) closeCalendar();
}
function chooseDate(date) {
  if (!picker.start || (picker.start && picker.end)) {
    picker.start = date;
    picker.end = null;
  } else if (date < picker.start) {
    picker.end = picker.start;
    picker.start = date;
  } else {
    picker.end = date;
  }
  renderCalendar();
}
function applyPickerRange() {
  if (!picker.start) return;
  state.start = ymd(picker.start);
  state.end = ymd(picker.end || picker.start);
  updateRangeText();
  closeCalendar();
  resetToIdle();
}
function applyPreset(kind) {
  const today = new Date();
  let start;
  let end;
  if (kind === "month") {
    start = startOfMonth(today);
    end = today;
  } else if (kind === "lastmonth") {
    start = new Date(today.getFullYear(), today.getMonth() - 1, 1);
    end = new Date(today.getFullYear(), today.getMonth(), 0);
  } else if (kind === "quarter") {
    start = new Date(today.getFullYear(), Math.floor(today.getMonth() / 3) * 3, 1);
    end = today;
  } else if (kind === "year") {
    start = new Date(today.getFullYear(), 0, 1);
    end = today;
  } else {
    const days = kind === "7" ? 7 : 30;
    end = today;
    start = new Date(today.getTime() - (days - 1) * 24 * 60 * 60 * 1000);
  }
  picker.start = start;
  picker.end = end;
  applyPickerRange();
}

$("#dateRangeBtn").addEventListener("click", () => {
  if ($("#calendar").hidden) openCalendar();
  else closeCalendar();
});
$("#calPrev").addEventListener("click", () => { picker.month = addMonths(picker.month, -1); renderCalendar(); });
$("#calNext").addEventListener("click", () => { picker.month = addMonths(picker.month, 1); renderCalendar(); });
$("#calGrid").addEventListener("click", (event) => {
  const cell = event.target.closest("[data-date]");
  if (cell) chooseDate(parseYmd(cell.dataset.date));
});
$("#calOk").addEventListener("click", applyPickerRange);
$("#calCancel").addEventListener("click", closeCalendar);
$("#calPresets").addEventListener("click", (event) => {
  const button = event.target.closest("[data-preset]");
  if (button) applyPreset(button.dataset.preset);
});

(function initDates() {
  const end = new Date();
  const start = new Date(end.getTime() - 29 * 24 * 60 * 60 * 1000);
  state.end = ymd(end);
  state.start = ymd(start);
  updateRangeText();
  picker.month = startOfMonth(start);
})();

(async function init() {
  setTheme("light");
  document.body.classList.add("live");
  await loadEnvironments();
  if (reportScope === "extracted") await loadExtractedList();
  resetToIdle();
})();
