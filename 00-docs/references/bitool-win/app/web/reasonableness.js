/* 统计报表 · 指标数据合理性分析。
 * 只读接口 /api/reports/reasonableness；实时查询 ADS 值（补录/复合走平台 paraCal），按统一指标规则校验。
 */
const state = {
  start: "",
  end: "",
  system: "quality",
  env: "",
  data: null,
  status: "all",
  menu: "",
  menuLabel: "",
  menuOpen: false,
  menuQuery: "",
  menuTotalText: "",
  menuOptionsList: [],
  search: "",
  sort: "severity",
  page: 1,
  pageSize: 20,
  loading: false,
  rows: [],
  menuOptionsToken: 0,
  rules: [],
  rulesLoaded: false,
  rulesError: "",
  catalog: [],
  catalogLoaded: false,
  catalogLoading: false,
  catalogQuery: "",
  catalogFilter: "",
  catalogPage: 1,
  catalogPageSize: 50,
  editingRule: null,
  rangeTextDirty: false,
  toastTimer: null,
  archived: null,
};

const $ = (sel, root = document) => root.querySelector(sel);
const $$ = (sel, root = document) => [...root.querySelectorAll(sel)];
const esc = (v) => String(v ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));

async function api(path, options = {}) {
  const headers = {
    Accept: "application/json",
    ...(options.body ? { "Content-Type": "application/json" } : {}),
    ...(options.headers || {}),
  };
  const res = await fetch(path, { ...options, headers });
  const body = await res.json().catch(() => ({}));
  if (!res.ok || body.error) throw new Error(body.error || `HTTP ${res.status}`);
  return body.data;
}

function systemName(key) {
  return { operation: "运营决策", quality: "质量指标", performance: "绩效考核" }[key] || key;
}

function statusTagClass(status) {
  if (status === "ok") return "ok";
  if (status === "policy" || status === "benchmark") return "policy";
  if (status === "structure") return "structure";
  if (status === "direction") return "info";
  return "gray";
}

function valueTypeLabel(type) {
  return { rate: "率/构成比", ratio: "比值", mean: "均值", index: "指数", count: "计数", duration: "时长", score: "得分" }[type] || "其他";
}

function statusRank(status) {
  return { structure: 0, policy: 1, benchmark: 1, gray: 2, direction: 3, ok: 4 }[status] ?? 5;
}

function setTheme() {
  document.documentElement.setAttribute("data-theme", "light");
  document.documentElement.setAttribute("data-theme-mode", "light");
  const button = $("#themeBtn");
  if (button) button.textContent = "浅色";
}

/* ---------------- KPI / 覆盖 / 排名 ---------------- */

function hideDataError() {
  const box = $("#dataError");
  if (!box) return;
  box.classList.add("hidden");
  box.innerHTML = "";
}

function showDataError(message) {
  const box = $("#dataError");
  if (!box) return;
  box.innerHTML = `<b>数据源查询失败</b>：${esc(message)}<span class="data-error-hint">请检查当前环境的 ODR 连接（config/environments.json）后，点击右上角「刷新分析」重试。指标公式与区间规则不受影响。</span>`;
  box.classList.remove("hidden");
}

function renderKpiSkeleton() {
  const items = [
    { name: "合理率", hero: true, foot: "（合理 + 方向性）÷ 已计算" },
    { name: "应查指标", foot: "有公式的复合指标" },
    { name: "已计算", foot: "ADS/平台 paraCal 有值且可计算" },
    { name: "结构异常", foot: "违反非负/整数/分子≤分母" },
    { name: "政策/标杆", foot: "超出政策阈值或行业标杆" },
    { name: "数据不足", foot: "ADS/平台 paraCal 无值 / 分子分母缺值" },
  ];
  $("#kpis").innerHTML = items.map((item) => `
    <div class="kpi ${item.hero ? "hero" : ""}">
      <div class="k-name">${item.name}</div>
      <div class="k-val">-</div>
      <div class="k-foot">${esc(item.foot)}</div>
    </div>`).join("");
}

function renderKpis(data) {
  const s = data.summary || {};
  const sc = data.scope || {};
  const items = [
    { name: "合理率", value: s.rate, unit: "%", hero: true, foot: `${s.ok} 合理 / ${s.checked} 已计算（应查 ${s.total}）`, status: "all" },
    { name: "应查指标", value: s.total, foot: `${sc.canvas_count} 个菜单 · 有公式的复合指标`, status: "all" },
    { name: "已计算", value: s.checked, foot: "ADS/平台 paraCal 有值且可计算", status: "checked" },
    { name: "结构异常", value: s.structure, foot: `原子指标 ${s.atoms_red || 0} 个违反结构约束`, red: (s.structure || 0) > 0, status: "structure" },
    { name: "政策/标杆", value: s.policy, foot: "超出政策阈值或行业标杆", amber: (s.policy || 0) > 0, status: "policy" },
    { name: "数据不足", value: s.gray, foot: "ADS/平台 paraCal 无值 / 分子分母缺值", status: "gray" },
  ];
  $("#kpis").innerHTML = items.map((item) => `
    <div class="kpi clickable ${item.hero ? "hero" : ""}" data-status="${item.status}" title="点击筛选清单">
      <div class="k-name">${item.name}</div>
      <div class="k-val ${item.red ? "red" : item.amber ? "amber" : ""}">${item.value ?? "-"}${item.unit ? `<small>${item.unit}</small>` : ""}</div>
      <div class="k-foot">${esc(item.foot)}</div>
    </div>`).join("");
  const modeText = sc.mode === "live" ? " · 实时查询 ADS / paraCal" : "";
  const timeText = new Date().toLocaleTimeString("zh-CN", { hour12: false });
  $("#headMeta").textContent = `${data.environment_name || data.environment_key} · ${systemName(state.system)} · ${sc.window_start} ~ ${sc.window_end}${modeText} · ${timeText}`;
  if (data.rules_source) $("#ruleHint").textContent = `只读 · 实时查询 ADS / paraCal 值 · 规则：${String(data.rules_source).split("/").pop()}`;
}

function renderCoverageSkeleton() {
  $("#cvApplied").textContent = "—";
  $("#cvIssues").textContent = "—";
  $("#cvAppliedFoot").textContent = "已计算指标均应用统一规则";
  $("#cvIssuesFoot").textContent = "结构异常 / 政策标杆偏离";
  $("#rulesCurrent").textContent = "当前分析：待查询";
}

function renderCoverage(data) {
  const s = data.summary || {};
  const checked = Number(s.checked) || 0;
  const structure = Number(s.structure) || 0;
  const policy = Number(s.policy) || 0;
  const issues = structure + policy;
  $("#cvApplied").innerHTML = `${checked}<small> 个指标</small>`;
  $("#cvAppliedFoot").textContent = "已计算指标均已应用统一规则；阈值可在规则明细中修改";
  $("#cvIssues").innerHTML = `${issues}<small> 个</small>`;
  $("#cvIssuesFoot").textContent = `结构异常 ${structure} · 政策/标杆偏离 ${policy}`;
  $("#rulesCurrent").textContent = `当前分析：${checked} 个指标已应用规则 · ${issues} 个规则异常`;
}

function renderRanks(data) {
  const canvases = data?.canvases || [];
  const problems = canvases
    .filter((row) => Number(row.problem) > 0)
    .sort((a, b) => (b.problem - a.problem) || (a.rate - b.rate))
    .slice(0, 5);
  $("#problemRank").innerHTML = problems.length
    ? problems.map((row, index) => {
        const width = Math.max(3, Math.min(100, (Number(row.problem) / Math.max(1, Number(row.total))) * 100));
        return `<div class="rank-row" title="${esc(row.menu_path || row.folder_name)} · 问题 ${row.problem}/${row.total}">
          <span class="nm"><b class="rank-no">${index + 1}</b>${esc(row.menu_name || row.folder_name)}</span>
          <span class="bar"><i class="problem" style="width:${width}%"></i></span>
          <span class="pct problem">${row.problem} 个</span>
        </div>`;
      }).join("")
    : `<div class="rank-empty">暂无政策/结构问题菜单</div>`;

  const low = canvases
    .filter((row) => Number(row.checked) > 0)
    .sort((a, b) => (a.rate - b.rate) || (b.total - a.total))
    .slice(0, 5);
  $("#lowRank").innerHTML = low.length
    ? low.map((row, index) => `
        <div class="rank-row" title="${esc(row.menu_path || row.folder_name)} · ${row.ok}/${row.checked} 合理">
          <span class="nm"><b class="rank-no">${index + 1}</b>${esc(row.menu_name || row.folder_name)}</span>
          <span class="bar"><i class="${row.rate >= 80 ? "good" : "problem"}" style="width:${Math.max(2, Math.min(100, row.rate))}%"></i></span>
          <span class="pct ${row.rate >= 80 ? "good" : "problem"}">${row.rate}%</span>
        </div>`).join("")
    : `<div class="rank-empty">暂无可计算菜单</div>`;
}

/* ---------------- 清单表 ---------------- */

function menuScopedRows() {
  const rows = state.data?.details || [];
  return state.menu ? rows.filter((row) => row.folder_name === state.menu) : rows;
}

function scopedCounts(rows) {
  return {
    total: rows.length,
    checked: rows.filter((row) => row.status !== "gray").length,
    ok: rows.filter((row) => ["ok", "direction"].includes(row.status)).length,
    policy: rows.filter((row) => ["policy", "benchmark"].includes(row.status)).length,
    structure: rows.filter((row) => row.status === "structure").length,
    direction: rows.filter((row) => row.status === "direction").length,
    gray: rows.filter((row) => row.status === "gray").length,
  };
}

function filteredRows() {
  const rows = menuScopedRows();
  const keyword = state.search.trim().toLowerCase();
  const filtered = rows.filter((row) => {
    if (state.status === "policy" && !["policy", "benchmark"].includes(row.status)) return false;
    if (state.status === "structure" && row.status !== "structure") return false;
    if (state.status === "direction" && row.status !== "direction") return false;
    if (state.status === "checked" && row.status === "gray") return false;
    if (state.status === "gray" && row.status !== "gray") return false;
    if (state.status === "ok" && !["ok", "direction"].includes(row.status)) return false;
    if (!keyword) return true;
    return `${row.name || ""} ${row.code || ""} ${row.menu_name || ""} ${row.menu_path || ""} ${row.folder_name || ""}`.toLowerCase().includes(keyword);
  });
  if (state.sort === "menu") {
    return filtered.sort((a, b) => String(a.menu_path || a.menu_name || "").localeCompare(String(b.menu_path || b.menu_name || ""), "zh-CN") || String(a.name).localeCompare(String(b.name), "zh-CN"));
  }
  if (state.sort === "name") {
    return filtered.sort((a, b) => String(a.name || "").localeCompare(String(b.name || ""), "zh-CN"));
  }
  return filtered.sort((a, b) => (statusRank(a.status) - statusRank(b.status)) || String(a.menu_name || "").localeCompare(String(b.menu_name || ""), "zh-CN") || String(a.name || "").localeCompare(String(b.name || ""), "zh-CN"));
}

function pageSlice(rows) {
  const totalPages = Math.max(1, Math.ceil(rows.length / state.pageSize));
  state.page = Math.min(Math.max(1, state.page), totalPages);
  const start = (state.page - 1) * state.pageSize;
  return { rows: rows.slice(start, start + state.pageSize), totalPages };
}

function renderPager(container, total, totalPages) {
  if (!total) {
    container.innerHTML = "";
    return;
  }
  const current = state.page;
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
      state.page = page;
      renderTable(state.data);
    });
  });
}

function renderTable(data) {
  if (!data) {
    $("#listSub").textContent = state.loading ? "正在实时查询 ADS / paraCal 值并计算区间…" : "尚未查询";
    $("#listBody").innerHTML = "";
    $("#listPager").innerHTML = "";
    $("#listEmpty").classList.add("hidden");
    return;
  }
  const base = menuScopedRows();
  const counts = scopedCounts(base);
  state.rows = filteredRows();
  const { rows, totalPages } = pageSlice(state.rows);
  const scopeLabel = state.menu ? "当前菜单 · " : "";
  $("#listSub").textContent = `${scopeLabel}${base.length} 个指标 · 已计算 ${counts.checked} · 筛选后 ${state.rows.length}`;
  $("#cAll").textContent = counts.total;
  $("#cChecked").textContent = counts.checked;
  $("#cPolicy").textContent = counts.policy;
  $("#cStructure").textContent = counts.structure;
  $("#cDirection").textContent = counts.direction;
  $("#cGray").textContent = counts.gray;
  $("#cOk").textContent = counts.ok;
  $("#listWarn").textContent = "统计区间待接入";
  $$("#statusFilters .chip").forEach((chip) => chip.classList.toggle("on", chip.dataset.status === state.status));
  $("#listBody").innerHTML = rows.map((row) => {
    const tagClass = statusTagClass(row.status);
    const source = row.policy?.source || (row.status === "gray" ? "—" : "默认规则（结构范围）");
    return `<tr data-code="${esc(row.code)}" data-folder="${esc(row.folder_name)}">
      <td><span class="reason-menu-name" title="${esc(row.menu_path || row.folder_name)}">${esc(row.menu_name || row.folder_name)}</span><span class="reason-menu-path">${esc(row.menu_path || "")}</span></td>
      <td><span class="reason-name" title="${esc(row.name)}">${esc(row.name || row.code)}</span><span class="reason-code">${esc(row.code)}${row.level === "atom" ? " · 原子" : ""}</span></td>
      <td class="num"><span class="reason-value ${esc(row.status)}">${esc(row.value || "—")}</span></td>
      <td><span class="reason-range">${esc(row.range_text || "—")}</span></td>
      <td><span class="tag ${tagClass}">${esc(row.status_text || "—")}</span></td>
      <td><span class="reason-source" title="${esc(source)}">${esc(source)}</span><button class="reason-detail" type="button" data-detail="1">详情</button></td>
    </tr>`;
  }).join("");
  $("#listEmpty").classList.toggle("hidden", rows.length > 0);
  renderPager($("#listPager"), state.rows.length, totalPages);
}

function menuOrderValue(value) {
  const number = Number(value);
  return Number.isFinite(number) ? number : 1e9;
}

function compareMenuTree(a, b) {
  return (menuOrderValue(a.parentOrder) - menuOrderValue(b.parentOrder))
    || (menuOrderValue(a.order) - menuOrderValue(b.order))
    || String(a.path || a.label).localeCompare(String(b.path || b.label), "zh-CN");
}

function menuPathParts(path) {
  return String(path || "").split(/\s*\/\s*/).filter(Boolean);
}

function menuDepth(path) {
  return Math.max(0, menuPathParts(path).length - 1);
}

function menuGroupLabel(path) {
  const parts = menuPathParts(path);
  return parts.length > 1 ? parts[parts.length - 2] : (parts[0] || "未分组");
}

function menuGroupPath(path) {
  const parts = menuPathParts(path);
  return parts.length > 1 ? parts.slice(0, -1).join(" / ") : "未分组";
}

function menuOptionsFromFolders(folders) {
  return (folders || [])
    .map((row) => ({
      folder: String(row.name || ""),
      label: String(row.menu_title || row.name || ""),
      path: String(row.menu_path || ""),
      parentOrder: row.menu_parent_cdsx,
      order: row.cdsx ?? row.menu_cdsx ?? row.index,
    }))
    .filter((row) => row.folder && row.label)
    .sort(compareMenuTree);
}

function menuOptionsFromCanvases(canvases) {
  return (canvases || [])
    .map((row) => ({
      folder: String(row.folder_name || ""),
      label: String(row.menu_name || row.folder_name || ""),
      path: String(row.menu_path || ""),
      parentOrder: row.menu_parent_cdsx,
      order: row.menu_cdsx ?? row.index,
    }))
    .filter((row) => row.folder && row.label)
    .sort(compareMenuTree);
}

function restoreMenuInput() {
  const input = $("#menuInput");
  if (!input) return;
  input.value = state.menu ? state.menuLabel : "";
  input.placeholder = state.menu ? "" : "全部菜单（可搜索）";
  const selected = state.menu ? state.menuOptionsList.find((row) => row.folder === state.menu) : null;
  input.title = selected?.path || state.menuLabel || "搜索菜单";
}

function renderMenuDropdown() {
  const list = $("#menuDropdownList");
  if (!list) return;
  const query = state.menuQuery.trim().toLowerCase();
  const options = state.menuOptionsList.filter((option) => {
    if (!query) return true;
    return `${option.label} ${option.path} ${option.folder}`.toLowerCase().includes(query);
  });
  const parts = [];
  parts.push(`<button type="button" class="menu-option all ${state.menu ? "" : "on"}" data-menu-folder="" data-menu-label="">
    <span class="mo-name">全部菜单</span>
    <span class="mo-count">${esc(state.menuTotalText || "")}</span>
    ${state.menu ? "" : '<span class="mo-check">✓</span>'}
  </button>`);
  let lastGroup = "";
  for (const option of options) {
    const group = menuGroupLabel(option.path);
    if (group !== lastGroup) {
      parts.push(`<div class="menu-group" title="${esc(menuGroupPath(option.path))}">${esc(group)}</div>`);
      lastGroup = group;
    }
    const depth = Math.max(0, menuDepth(option.path) - 1);
    parts.push(`<button type="button" class="menu-option ${state.menu === option.folder ? "on" : ""}" data-menu-folder="${esc(option.folder)}" data-menu-label="${esc(option.label)}" style="padding-left:${8 + depth * 14}px" title="${esc(option.path || option.label)}">
      <span class="mo-name">${esc(option.label)}</span>
      ${state.menu === option.folder ? '<span class="mo-check">✓</span>' : ""}
    </button>`);
  }
  if (!options.length) parts.push(`<div class="menu-empty">没有匹配的菜单</div>`);
  list.innerHTML = parts.join("");
  $("#menuDropdown").classList.toggle("hidden", !state.menuOpen);
}

function openMenuDropdown() {
  state.menuOpen = true;
  $("#menuDropdown").classList.remove("hidden");
  $("#menuInput").setAttribute("aria-expanded", "true");
  renderMenuDropdown();
}

function closeMenuDropdown() {
  state.menuOpen = false;
  $("#menuDropdown").classList.add("hidden");
  $("#menuInput").setAttribute("aria-expanded", "false");
}

function focusMenuInput() {
  state.menuQuery = "";
  const input = $("#menuInput");
  if (!input) return;
  input.value = "";
  input.placeholder = "搜索菜单";
  input.title = "输入菜单名称搜索";
  openMenuDropdown();
  input.focus();
  input.select();
}

function selectMenu(folder, label) {
  state.menu = folder || "";
  state.menuLabel = folder ? (label || "") : "";
  state.menuQuery = "";
  restoreMenuInput();
  closeMenuDropdown();
  state.page = 1;
  renderTable(state.data);
}

async function loadMenuOptions() {
  const input = $("#menuInput");
  if (!input) return;
  const token = ++state.menuOptionsToken;
  let folders = [];
  try {
    const params = new URLSearchParams({ system: state.system });
    if (state.env) params.set("env", state.env);
    const data = await api(`/api/input-folders?${params.toString()}`);
    folders = Array.isArray(data?.folders) ? data.folders : [];
  } catch (error) {
    return;
  }
  if (token !== state.menuOptionsToken) return;
  state.menuOptionsList = menuOptionsFromFolders(folders);
  state.menuTotalText = `${folders.length} 个菜单`;
  if (state.menu && !state.menuOptionsList.some((row) => row.folder === state.menu)) {
    state.menu = "";
    state.menuLabel = "";
  } else if (state.menu) {
    const selected = state.menuOptionsList.find((row) => row.folder === state.menu);
    if (selected) state.menuLabel = selected.label;
  }
  restoreMenuInput();
  renderMenuDropdown();
}

function renderMenuOptions(data) {
  state.menuOptionsToken += 1;
  const input = $("#menuInput");
  if (!input) return;
  const canvases = data?.canvases || [];
  const total = Number(data?.summary?.total) || 0;
  state.menuOptionsList = menuOptionsFromCanvases(canvases);
  state.menuTotalText = `${canvases.length} 个菜单 / ${total} 个指标`;
  if (state.menu && !state.menuOptionsList.some((row) => row.folder === state.menu)) {
    state.menu = "";
    state.menuLabel = "";
  } else if (state.menu) {
    const selected = state.menuOptionsList.find((row) => row.folder === state.menu);
    if (selected) state.menuLabel = selected.label;
  }
  restoreMenuInput();
  renderMenuDropdown();
}

const KIND_LABELS = { hard: "明文阈值", target: "目标值", benchmark: "行业/评审标杆", direction: "仅方向" };
const DIRECTION_LABELS = { 高优: "高优", 低优: "低优", 适度: "适度", 中性: "中性" };
const UNIT_LABELS = { "": "无", "%": "%", ratio: "比值", "DDDs/百床日": "DDDs/百床日", minutes: "分钟", hours: "小时" };

function normalizeRuleName(name) {
  return String(name || "").trim().toLowerCase();
}

function kindLabel(value) {
  return KIND_LABELS[value] || value || "—";
}

function withStructural(rule, item) {
  const structural = rule?.structural_text ? rule : item?.rule || {};
  const business = item?.rule || {};
  const hasBusiness = rule?.min === null || rule?.min === undefined || rule?.max === null || rule?.max === undefined;
  const useBusiness = hasBusiness && (business.min !== null && business.min !== undefined || business.max !== null && business.max !== undefined);
  return {
    ...rule,
    min: useBusiness && (rule?.min === null || rule?.min === undefined) ? business.min : rule?.min,
    max: useBusiness && (rule?.max === null || rule?.max === undefined) ? business.max : rule?.max,
    unit: rule?.unit || business.unit || structural.structural_unit || "",
    range_text: useBusiness && business.range_text ? business.range_text : rule?.range_text,
    structural_text: structural.structural_text || rule?.structural_text || "",
    structural_min: structural.structural_min ?? rule?.structural_min ?? null,
    structural_max: structural.structural_max ?? rule?.structural_max ?? null,
    structural_unit: structural.structural_unit || rule?.structural_unit || "",
  };
}

function formatRuleThreshold(rule) {
  const min = rule?.min;
  const max = rule?.max;
  const suffix = rule?.unit === "%" ? "%" : "";
  let bounds = "";
  if (min !== null && min !== undefined && max !== null && max !== undefined) bounds = `${min}${suffix}–${max}${suffix}`;
  else if (min !== null && min !== undefined) bounds = `≥${min}${suffix}`;
  else if (max !== null && max !== undefined) bounds = `≤${max}${suffix}`;
  const text = String(rule?.range_text || "").trim();
  if (!bounds) return text || "未设置阈值";
  if (!text || text === bounds) return bounds;
  if (/\d/.test(text)) return text;
  return `${bounds} · ${text}`;
}

function kindTagClass(value) {
  if (value === "hard") return "structure";
  if (value === "target") return "warn";
  if (value === "benchmark") return "info";
  return "idle";
}

function numberText(value) {
  if (value === null || value === undefined || value === "") return "—";
  const number = Number(value);
  return Number.isFinite(number) ? String(number) : String(value);
}

function parseNullableNumber(value) {
  const text = String(value ?? "").trim();
  if (!text) return null;
  const number = Number(text);
  if (!Number.isFinite(number)) throw new Error("数值字段必须是数字");
  return number;
}

function showToast(message, tone = "ok") {
  const box = $("#toast");
  if (!box) return;
  box.textContent = message;
  box.className = `toast show ${tone}`;
  clearTimeout(state.toastTimer);
  state.toastTimer = setTimeout(() => {
    box.className = "toast";
  }, 2600);
}

async function loadRules(force = false) {
  if (state.rulesLoaded && !force) return;
  $("#rulesSub").textContent = "指标规则目录加载中…";
  try {
    const data = await api("/api/reports/reasonableness/rules");
    state.rules = Array.isArray(data.anchors) ? data.anchors : [];
    state.rulesLoaded = true;
    state.rulesError = "";
    if (state.catalogLoaded) renderCatalog();
    else $("#rulesSub").textContent = `${state.rules.length} 条已配置规则 · 正在加载全环境指标目录…`;
  } catch (error) {
    state.rulesError = error.message;
    $("#rulesSub").textContent = `规则加载失败：${error.message}`;
  }
}

async function loadCatalog() {
  if (state.catalogLoaded || state.catalogLoading) return;
  state.catalogLoading = true;
  $("#catalogSub").textContent = "正在加载全环境指标规则目录…";
  try {
    const data = await api("/api/reports/reasonableness/rules/catalog");
    state.catalog = Array.isArray(data.items) ? data.items : [];
    state.catalogLoaded = true;
    renderCatalog();
  } catch (error) {
    $("#rulesSub").textContent = `规则目录加载失败：${error.message}`;
    $("#catalogSub").textContent = "加载失败";
    $("#catalogEmpty").textContent = `规则目录加载失败：${error.message}`;
    $("#catalogEmpty").classList.remove("hidden");
  } finally {
    state.catalogLoading = false;
  }
}

function renderCatalog() {
  if (!state.catalogLoaded) return;
  const ruleByCode = new Map(state.rules.map((rule) => [rule.code, rule]));
  const ruleByName = new Map(state.rules.filter((rule) => rule.name).map((rule) => [normalizeRuleName(rule.name), rule]));
  const ruleFor = (item) => ruleByCode.get(item.code) || ruleByName.get(normalizeRuleName(item.name)) || item.rule || null;
  const configured = state.catalog.filter((item) => ruleByCode.has(item.code) || ruleByName.has(normalizeRuleName(item.name))).length;
  const defaults = Math.max(0, state.catalog.length - configured);
  const keyword = state.catalogQuery.trim().toLowerCase();
  const filtered = state.catalog.filter((item) => {
    if (state.catalogFilter === "parent" && item.level !== "parent") return false;
    if (state.catalogFilter === "atom" && item.level !== "atom") return false;
    if (!keyword) return true;
    return `${item.name || ""} ${item.code || ""} ${item.formula || ""} ${(item.envs || []).join(" ")}`.toLowerCase().includes(keyword);
  });
  $("#catalogSub").textContent = `${state.catalog.length} 个指标 · 默认业务 ${defaults} / 已配置 ${configured} 个（${state.rules.length} 条规则） · 阈值可编辑`;
  $("#rulesSub").textContent = `${state.catalog.length} 个指标（全环境去重）· 默认业务 ${defaults} / 已配置 ${configured} 个（${state.rules.length} 条规则） · 规则按 code 全局生效`;
  const totalPages = Math.max(1, Math.ceil(filtered.length / state.catalogPageSize));
  state.catalogPage = Math.min(Math.max(1, state.catalogPage), totalPages);
  const start = (state.catalogPage - 1) * state.catalogPageSize;
  const rows = filtered.slice(start, start + state.catalogPageSize);
  $("#catalogRows").innerHTML = rows.map((item) => {
    const rule = ruleFor(item);
    const displayRule = rule ? withStructural(rule, item) : null;
    const threshold = formatRuleThreshold(displayRule);
    const structuralText = displayRule?.structural_text ? ` · 结构 ${displayRule.structural_text}` : "";
    const meta = `${kindLabel(displayRule?.kind)}${displayRule?.enabled === false ? "（停用）" : ""} · ${displayRule?.source || "未设置依据"}${structuralText}`;
    return `<tr>
      <td><span class="rule-name" title="${esc(item.name)}">${esc(item.name || item.code)}</span><span class="rule-code">${esc(item.code)}</span><span class="cat-env">覆盖 ${(item.envs || []).length} 个环境</span></td>
      <td>${item.level === "parent" ? "复合指标" : "原子指标"}</td>
      <td>${esc(valueTypeLabel(item.value_type))}</td>
      <td><span class="cat-formula" title="${esc(item.formula || "")}">${esc(item.formula || "—")}</span></td>
      <td><div class="rule-single"><span class="rule-threshold" title="${esc(threshold)}">${esc(threshold)}</span><span class="rule-meta" title="${esc(rule?.source || "")}">${esc(meta)}</span></div></td>
      <td><button class="rule-edit" type="button" data-cat-code="${esc(item.code)}">编辑规则</button></td>
    </tr>`;
  }).join("");
  $("#catalogEmpty").textContent = "没有匹配的指标";
  $("#catalogEmpty").classList.toggle("hidden", filtered.length > 0);
  const pages = [];
  let from = Math.max(1, state.catalogPage - 2);
  const to = Math.min(totalPages, from + 4);
  from = Math.max(1, to - 4);
  for (let page = from; page <= to; page += 1) pages.push(page);
  $("#catalogPager").innerHTML = `<span class="total">共 ${filtered.length} 条 · 第 ${state.catalogPage} / ${totalPages} 页</span>
    <button type="button" data-cat-page="${state.catalogPage - 1}" ${state.catalogPage <= 1 ? "disabled" : ""}>上一页</button>
    ${pages.map((page) => `<button type="button" data-cat-page="${page}" class="${page === state.catalogPage ? "on" : ""}">${page}</button>`).join("")}
    <button type="button" data-cat-page="${state.catalogPage + 1}" ${state.catalogPage >= totalPages ? "disabled" : ""}>下一页</button>`;
}

function openRulesModal() {
  closeDetail();
  $("#rulesModal").classList.remove("hidden");
  $("#backdrop").classList.add("show");
  state.catalogQuery = "";
  state.catalogFilter = "";
  state.catalogPage = 1;
  $("#catalogSearch").value = "";
  $("#catalogFilter").value = "";
  loadCatalog();
  loadRules(true);
}

function closeRulesModal() {
  $("#rulesModal").classList.add("hidden");
  if (!$("#detailDrawer").classList.contains("show") && !$("#ruleDrawer").classList.contains("show")) {
    $("#backdrop").classList.remove("show");
  }
}

const archiveState = { items: [], loading: false };
const ARCHIVE_SCOPE_LABELS = { reasonableness: "指标数据合理性分析" };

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
        scope: "reasonableness",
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
  $("#archiveModal").classList.remove("hidden");
  $("#backdrop").classList.add("show");
  loadArchives();
}

function closeArchiveModal() {
  $("#archiveModal").classList.add("hidden");
  if (!$("#rulesModal").classList.contains("hidden")) return;
  if (!$("#detailDrawer").classList.contains("show") && !$("#ruleDrawer").classList.contains("show")) {
    $("#backdrop").classList.remove("show");
  }
}

async function loadArchives() {
  archiveState.loading = true;
  $("#archiveBody").innerHTML = '<tr><td colspan="6" class="empty-cell">正在读取归档记录…</td></tr>';
  $("#archiveEmpty").classList.add("hidden");
  try {
    const params = new URLSearchParams({ env: state.env, system: state.system, scope: "reasonableness" });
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
  $("#archiveSub").textContent = items.length
    ? `${items.length} 条归档 · 打开后为只读视图，点击「查询」返回实时分析`
    : "暂无归档记录";
  $("#archiveBody").innerHTML = items.map((meta) => {
    const summary = meta.summary || {};
    const total = meta.row_count ?? summary.total ?? "—";
    const checked = summary.checked ?? "—";
    const archivedAt = String(meta.archived_at || "").replace("T", " ");
    const windowText = `${meta.start || "—"} ~ ${meta.end || "—"}`;
    const envText = meta.env_name || meta.env_key || "";
    const href = `/api/reports/archives/${encodeURIComponent(meta.id)}/download?format=csv&env=${encodeURIComponent(meta.env_key || state.env)}`;
    return `<tr>
      <td class="mono">${esc(archivedAt)}</td>
      <td>${esc(envText)}</td>
      <td class="mono">${esc(windowText)}</td>
      <td class="num">${esc(String(total))}</td>
      <td class="num">${esc(String(checked))}</td>
      <td><div class="archive-actions"><button class="hbtn" type="button" data-archive-open="${esc(meta.id)}">打开</button><a class="hbtn" href="${esc(href)}">CSV</a></div></td>
    </tr>`;
  }).join("");
  $("#archiveEmpty").classList.toggle("hidden", items.length > 0);
}

async function openArchivedReport(archiveId) {
  try {
    const payload = await api(`/api/reports/archives/${encodeURIComponent(archiveId)}?env=${encodeURIComponent(state.env)}`);
    const meta = payload.meta || {};
    const report = payload.report;
    if (!report) throw new Error("归档内容为空");
    state.archived = meta;
    state.data = report;
    state.page = 1;
    renderKpis(report);
    renderMenuOptions(report);
    renderCoverage(report);
    renderRanks(report);
    renderTable(report);
    closeArchiveModal();
    $("#headMeta").textContent = `归档 · ${String(meta.archived_at || "").replace("T", " ")} · ${meta.env_name || meta.env_key || ""} · ${meta.system || ""} · ${meta.start || ""} ~ ${meta.end || ""}`;
    showToast(`已打开归档：${String(meta.archived_at || "").replace("T", " ")}（只读）`);
  } catch (error) {
    showToast(`打开归档失败：${error.message}`, "error");
  }
}


function closeTopLayer() {
  if (!$("#archiveModal").classList.contains("hidden")) {
    closeArchiveModal();
    return;
  }
  if ($("#ruleDrawer").classList.contains("show")) {
    closeRuleEditor();
    return;
  }
  if ($("#detailDrawer").classList.contains("show")) {
    closeDetail();
    return;
  }
  if (!$("#rulesModal").classList.contains("hidden")) {
    closeRulesModal();
    return;
  }
  $("#backdrop").classList.remove("show");
}

function showRuleError(message) {
  const box = $("#ruleError");
  box.textContent = message;
  box.classList.remove("hidden");
}

function fillRuleForm(rule) {
  $("#ruleKind").value = rule.kind || "hard";
  $("#ruleDirection").value = rule.direction || "中性";
  $("#ruleUnit").value = rule.unit || "";
  $("#ruleMin").value = rule.min === null || rule.min === undefined ? "" : rule.min;
  $("#ruleMax").value = rule.max === null || rule.max === undefined ? "" : rule.max;
  $("#ruleTarget").value = rule.target === null || rule.target === undefined ? "" : rule.target;
  $("#ruleRangeText").value = rule.range_text || "";
  $("#ruleSource").value = rule.source || "";
  $("#ruleConfidence").value = rule.confidence || "中";
  $("#ruleNote").value = rule.note || "";
  $("#ruleEnabled").checked = rule.enabled !== false;
  state.rangeTextDirty = false;
}

function setRuleMeta(rule) {
  $("#ruleMeta").classList.remove("hidden");
  $("#ruleMeta").innerHTML = `<div><b>${esc(rule.name || rule.code)}</b> <code>${esc(rule.code)}</code></div><div>类型：${esc(kindLabel(rule.kind))} · 业务阈值：${esc(formatRuleThreshold(rule))} · 结构边界：${esc(rule.structural_text || "—")} · 依据：${esc(rule.source || "未设置")}</div>`;
  $("#ruleStructural").textContent = `结构边界：${rule.structural_text || "—"}（自动校验，非业务阈值）`;
}

function openRuleEditor(code, item = null) {
  const rule = state.rules.find((row) => row.code === code);
  if (!rule) return;
  closeDetail();
  const formRule = withStructural(rule, item);
  state.editingRule = { ...formRule, isNew: false, fixedIdentity: true };
  $("#ruleDrawerTitle").textContent = "编辑指标规则";
  $("#ruleNewFields").classList.add("hidden");
  $("#ruleBadge").textContent = formRule.code;
  setRuleMeta(formRule);
  fillRuleForm(formRule);
  $("#ruleError").classList.add("hidden");
  $("#ruleDrawer").classList.add("show");
  $("#backdrop").classList.add("show");
}

function openRuleCatalogRule(item) {
  const rule = item.rule || {};
  closeDetail();
  state.editingRule = {
    ...rule,
    code: item.code,
    name: item.name,
    level: item.level || "parent",
    isNew: true,
    fixedIdentity: true,
  };
  $("#ruleDrawerTitle").textContent = "编辑指标规则";
  $("#ruleNewFields").classList.add("hidden");
  $("#ruleBadge").textContent = item.code;
  setRuleMeta(state.editingRule);
  fillRuleForm(state.editingRule);
  $("#ruleError").classList.add("hidden");
  $("#ruleDrawer").classList.add("show");
  $("#backdrop").classList.add("show");
}

function openRuleCreator() {
  closeDetail();
  state.editingRule = { isNew: true, fixedIdentity: false, code: "", name: "", level: "parent" };
  $("#ruleDrawerTitle").textContent = "新增指标规则";
  $("#ruleBadge").textContent = "新规则";
  $("#ruleNewFields").classList.remove("hidden");
  $("#ruleCodeInput").value = "";
  $("#ruleNameInput").value = "";
  $("#ruleMeta").classList.add("hidden");
  $("#ruleStructural").textContent = "结构边界：保存后按指标类型自动生成（非业务阈值）";
  fillRuleForm({ kind: "direction", direction: "中性", unit: "", min: "", max: "", target: "", range_text: "", source: "", confidence: "中", note: "", enabled: true });
  $("#ruleError").classList.add("hidden");
  $("#ruleDrawer").classList.add("show");
  $("#backdrop").classList.add("show");
}

function closeRuleEditor() {
  $("#ruleDrawer").classList.remove("show");
  state.editingRule = null;
  if (!$("#detailDrawer").classList.contains("show") && $("#rulesModal").classList.contains("hidden")) {
    $("#backdrop").classList.remove("show");
  }
}

function syncRuleRangeText() {
  if (state.rangeTextDirty) return;
  let min;
  let max;
  let target;
  try {
    min = parseNullableNumber($("#ruleMin").value);
    max = parseNullableNumber($("#ruleMax").value);
    target = parseNullableNumber($("#ruleTarget").value);
  } catch (error) {
    return;
  }
  const suffix = $("#ruleUnit").value === "%" ? "%" : "";
  let text = "";
  if (min !== null && max !== null) text = `${min}${suffix}–${max}${suffix}`;
  else if (min !== null) text = `≥${min}${suffix}`;
  else if (max !== null) text = `≤${max}${suffix}`;
  else if (target !== null) text = `目标 ${target}${suffix}`;
  if (text) $("#ruleRangeText").value = text;
}

async function saveRule() {
  const rule = state.editingRule;
  if (!rule) return;
  let min;
  let max;
  let target;
  try {
    min = parseNullableNumber($("#ruleMin").value);
    max = parseNullableNumber($("#ruleMax").value);
    target = parseNullableNumber($("#ruleTarget").value);
  } catch (error) {
    showRuleError(error.message);
    return;
  }
  if (min !== null && max !== null && min > max) {
    showRuleError("下限不能大于上限");
    return;
  }
  const isNew = rule.isNew === true;
  const fromCatalog = rule.fixedIdentity === true;
  const code = isNew && !fromCatalog ? $("#ruleCodeInput").value.trim() : rule.code;
  const name = isNew && !fromCatalog ? $("#ruleNameInput").value.trim() : rule.name;
  if (isNew && !code) {
    showRuleError("指标编码不能为空");
    return;
  }
  if (isNew && !name) {
    showRuleError("指标名称不能为空");
    return;
  }
  const payload = {
    action: isNew ? "create" : "update",
    code,
    ...(isNew ? { name, level: rule.level || "parent" } : {}),
    kind: $("#ruleKind").value,
    direction: $("#ruleDirection").value,
    unit: $("#ruleUnit").value || null,
    min,
    max,
    target,
    range_text: $("#ruleRangeText").value.trim(),
    source: $("#ruleSource").value.trim(),
    confidence: $("#ruleConfidence").value,
    note: $("#ruleNote").value.trim(),
    enabled: $("#ruleEnabled").checked,
  };
  if (!payload.range_text) {
    showRuleError("区间文案不能为空");
    return;
  }
  if (!payload.source) {
    showRuleError("依据不能为空");
    return;
  }
  $("#ruleError").classList.add("hidden");
  const saveButton = $("#ruleSave");
  saveButton.disabled = true;
  saveButton.textContent = rule.isNew ? "新增中…" : "保存中…";
  try {
    const res = await fetch("/api/reports/reasonableness/rules", {
      method: "POST",
      headers: { "Content-Type": "application/json", Accept: "application/json" },
      body: JSON.stringify(payload),
    });
    const body = await res.json().catch(() => ({}));
    if (!res.ok || body.error) throw new Error(body.error || `HTTP ${res.status}`);
    const updated = body.data;
    if (isNew) {
      state.rules = [...state.rules, updated];
    } else {
      state.rules = state.rules.map((item) => (item.code === updated.code ? updated : item));
    }
    if (state.catalogLoaded) renderCatalog();
    closeRuleEditor();
    showToast(isNew ? "规则已新增；重新查询分析后生效" : "规则已保存；重新查询分析后生效", "ok");
    if (state.data) $("#listWarn").textContent = "规则已更新，请重新查询";
  } catch (error) {
    showRuleError(error.message);
  } finally {
    saveButton.disabled = false;
    saveButton.textContent = rule.isNew ? "新增" : "保存";
  }
}

function resetToIdle(options = {}) {
  const keepMenu = options.keepMenu === true;
  state.data = null;
  state.rows = [];
  hideDataError();
  state.page = 1;
  state.status = "all";
  if (!keepMenu) state.menu = "";
  state.menuOptionsToken += 1;
  state.search = "";
  state.sort = "severity";
  $("#listSearch").value = "";
  $("#listSort").value = "severity";
  if (!keepMenu) {
    state.menuLabel = "";
    state.menuOptionsList = [];
    state.menuTotalText = "";
  }
  state.menuQuery = "";
  closeMenuDropdown();
  restoreMenuInput();
  $$("#statusFilters .chip").forEach((chip) => chip.classList.toggle("on", chip.dataset.status === "all"));
  $("#headMeta").textContent = "尚未查询：选择统计区间后点击「查询」";
  renderKpiSkeleton();
  renderCoverageSkeleton();
  renderRanks(null);
  renderTable(null);
  $("#cAll").textContent = 0;
  $("#cChecked").textContent = 0;
  $("#cPolicy").textContent = 0;
  $("#cStructure").textContent = 0;
  $("#cDirection").textContent = 0;
  $("#cGray").textContent = 0;
  $("#cOk").textContent = 0;
  $("#listWarn").textContent = "统计区间待接入";
}

async function loadReport() {
  if (state.loading) return;
  closeCalendar();
  hideDataError();
  state.loading = true;
  state.data = null;
  state.archived = null;
  setBusy(true);
  $("#headMeta").textContent = "正在实时查询 ADS / paraCal 值并计算区间…";
  renderKpiSkeleton();
  renderCoverageSkeleton();
  renderRanks(null);
  renderTable(null);
  $("#listSub").textContent = "正在实时查询 ADS / paraCal 值并计算区间…";
  try {
    const params = new URLSearchParams({
      system: state.system,
      start: state.start,
      end: state.end,
      live: "1",
    });
    if (state.env) params.set("env", state.env);
    const data = await api(`/api/reports/reasonableness?${params.toString()}`);
    state.data = data;
    state.page = 1;
    hideDataError();
    renderKpis(data);
    renderMenuOptions(data);
    renderCoverage(data);
    renderRanks(data);
    renderTable(data);
  } catch (error) {
    showDataError(error.message);
    $("#headMeta").textContent = `分析失败：${error.message}`;
    $("#listSub").textContent = "分析失败";
    $("#listBody").innerHTML = `<tr><td colspan="6"><div class="loading-box error">${esc(error.message)}</div></td></tr>`;
    $("#listEmpty").classList.add("hidden");
    $("#listWarn").textContent = "";
  } finally {
    state.loading = false;
    setBusy(false);
  }
}

function setBusy(busy) {
  for (const id of ["queryBtn", "refreshBtn", "exportBtn", "listExport", "dateRangeBtn"]) {
    const button = $(`#${id}`);
    if (button) button.disabled = busy;
  }
  const archiveBtn = $("#archiveBtn");
  if (archiveBtn) archiveBtn.disabled = busy || !state.data;
  $("#envSelect").disabled = busy;
  $("#menuInput").disabled = busy;
  $("#menuCaret").disabled = busy;
  if (busy) {
    closeMenuDropdown();
    restoreMenuInput();
  }
  $$("#sysTabs button").forEach((button) => { button.disabled = busy; });
  $("#queryBtn").textContent = busy ? "查询中…" : "查询";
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

/* ---------------- 详情抽屉 ---------------- */

function findRow(code, folder) {
  return (state.data?.details || []).find((row) => row.code === code && row.folder_name === folder);
}

function openDetail(code, folder) {
  const row = findRow(code, folder);
  if (!row) return;
  closeRuleEditor();
  $("#detailTitle").textContent = row.name || row.code;
  $("#detailBadge").textContent = row.status_text || "";
  const policy = row.policy || null;
  const components = row.components || [];
  const kv = [
    ["菜单", `${row.menu_name || row.folder_name}${row.menu_path ? `<br><span style="color:var(--muted);font-size:11px">${esc(row.menu_path)}</span>` : ""}`],
    ["指标编码", `<code>${esc(row.code)}</code>`],
    ["当前值", `<b class="reason-value ${esc(row.status)}">${esc(row.value || "—")}</b>`],
    ["合理区间/阈值", esc(row.range_text || "—")],
    ["状态", `<span class="tag ${statusTagClass(row.status)}">${esc(row.status_text || "—")}</span>`],
    ["指标类型", esc(valueTypeLabel(row.value_type))],
    ["公式", row.formula ? `<code>${esc(row.formula)}</code>` : "—"],
  ];
  if (row.value_source) kv.push(["取值来源", esc(row.value_source)]);
  if (policy) {
    kv.push(["政策依据", esc(policy.source || "—")]);
    kv.push(["置信度", esc(policy.confidence || "—")]);
    if (policy.note) kv.push(["说明", esc(policy.note)]);
  }
  const compHtml = components.length
    ? `<div class="detail-section">
        <h4>原子组成与结构校验 <span class="hint">分子 ≤ 分母；非负、整数、率∈[0,100%]</span></h4>
        <table class="comp-table">
          <thead><tr><th>角色</th><th>原子指标</th><th class="num">值</th><th>状态</th><th>说明</th></tr></thead>
          <tbody>${components.map((item) => `
            <tr><td><span class="comp-role ${item.role}">${item.role === "num" ? "分子" : "分母"}</span></td>
            <td>${esc(item.name)}<span class="comp-code">${esc(item.code)}</span></td>
            <td class="num mono">${esc(item.value || "—")}</td>
            <td><span class="tag ${item.status === "red" ? "structure" : item.status === "gray" ? "gray" : "ok"}">${item.status === "red" ? "异常" : item.status === "gray" ? "缺值" : "正常"}</span></td>
            <td>${esc(item.reason || "—")}</td></tr>`).join("")}</tbody>
        </table>
      </div>`
    : "";
  const policyHtml = policy
    ? `<div class="detail-section"><h4>规则说明</h4><div class="detail-source">
        <div><b>锚定类型：</b>${esc(policy.anchor || policy.kind || "—")}　<b>方向：</b>${esc(policy.direction || "—")}</div>
        <div><b>依据：</b>${esc(policy.source || "—")}</div>
        ${policy.note ? `<div><b>备注：</b>${esc(policy.note)}</div>` : ""}
      </div></div>`
    : "";
  $("#detailBody").innerHTML = `
    <dl class="detail-kv">${kv.map(([key, value]) => `<dt>${key}</dt><dd>${value}</dd>`).join("")}</dl>
    <div class="detail-section"><h4>判定说明</h4><div class="detail-reason">${esc(row.reason || "—")}</div></div>
    ${compHtml}
    ${policyHtml}
    ${!policy && row.status === "gray" ? `<div class="detail-section"><h4>为什么是数据不足</h4><div class="detail-reason">实时查询 ADS 层/平台 paraCal 没有返回值，或分母为 0。先确认 ADS 脚本、平台指标配置和统计区间，再判断值是否合理。</div></div>` : ""}
  `;
  $("#backdrop").classList.add("show");
  $("#detailDrawer").classList.add("show");
}

function closeDetail() {
  $("#detailDrawer").classList.remove("show");
  if ($("#ruleDrawer").classList.contains("show") || !$("#rulesModal").classList.contains("hidden")) return;
  $("#backdrop").classList.remove("show");
}

/* ---------------- 导出 ---------------- */

function csvCell(value) {
  return `"${String(value ?? "").replace(/"/g, '""')}"`;
}

function exportRows(rows, filename) {
  if (!rows.length) return;
  const header = ["菜单", "指标编码", "指标名称", "当前值", "合理区间/阈值", "状态", "说明", "公式", "政策依据"];
  const lines = [header.map(csvCell).join(",")];
  for (const row of rows) {
    lines.push([
      row.menu_name || row.folder_name,
      row.code,
      row.name,
      row.value,
      row.range_text,
      row.status_text,
      row.reason,
      row.formula,
      row.policy?.source || "",
    ].map(csvCell).join(","));
  }
  const blob = new Blob(["\ufeff" + lines.join("\n")], { type: "text/csv;charset=utf-8" });
  const url = URL.createObjectURL(blob);
  const link = document.createElement("a");
  link.href = url;
  link.download = filename;
  link.click();
  URL.revokeObjectURL(url);
}

function exportAll() {
  exportRows(state.data?.details || [], `指标合理性分析-${state.env || "env"}-${state.start}-${state.end}.csv`);
}

function exportFiltered() {
  exportRows(state.rows || [], `指标合理性清单-${state.env || "env"}-${state.start}-${state.end}.csv`);
}

/* ---------------- 日期区间选择器 ---------------- */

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
  for (let i = 0; i < lead; i += 1) cells.push({ date: new Date(month.getFullYear(), month.getMonth(), i - lead + 1), out: true });
  for (let day = 1; day <= daysInMonth; day += 1) cells.push({ date: new Date(month.getFullYear(), month.getMonth(), day), out: false });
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
  resetToIdle({ keepMenu: true });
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

/* ---------------- 事件 ---------------- */

$$("#sysTabs button").forEach((btn) => btn.addEventListener("click", () => {
  state.system = btn.dataset.system;
  $$("#sysTabs button").forEach((item) => item.classList.toggle("on", item === btn));
  resetToIdle();
  loadMenuOptions().catch(() => {});
}));
$("#envSelect").addEventListener("change", (event) => {
  state.env = event.target.value;
  resetToIdle();
  loadMenuOptions().catch(() => {});
});
$("#queryBtn").addEventListener("click", loadReport);
$("#refreshBtn").addEventListener("click", loadReport);
$("#exportBtn").addEventListener("click", exportAll);
$("#listExport").addEventListener("click", exportFiltered);
function setListFullscreen(enabled) {
  const card = $("#listCard");
  const button = $("#listFullscreen");
  card.classList.toggle("fullscreen", enabled);
  document.body.classList.toggle("list-fullscreen", enabled);
  if (button) {
    button.title = enabled ? "退出全屏" : "全屏查看";
    button.setAttribute("aria-label", enabled ? "退出全屏" : "全屏查看");
    button.setAttribute("aria-pressed", enabled ? "true" : "false");
  }
}
$("#listFullscreen").addEventListener("click", () => {
  setListFullscreen(!$("#listCard").classList.contains("fullscreen"));
});
document.addEventListener("keydown", (event) => {
  if (event.key !== "Escape" || !$("#listCard").classList.contains("fullscreen")) return;
  if ($("#ruleDrawer").classList.contains("show") || $("#detailDrawer").classList.contains("show") || !$("#rulesModal").classList.contains("hidden")) return;
  setListFullscreen(false);
});
$("#kpis").addEventListener("click", (event) => {
  const card = event.target.closest("[data-status]");
  if (!card || !state.data) return;
  state.status = card.dataset.status;
  state.page = 1;
  renderTable(state.data);
  $("#listCard").scrollIntoView({ behavior: "smooth", block: "start" });
});
$("#statusFilters").addEventListener("click", (event) => {
  const chip = event.target.closest("[data-status]");
  if (!chip || !state.data) return;
  state.status = chip.dataset.status;
  state.page = 1;
  renderTable(state.data);
});
$("#listSearch").addEventListener("input", (event) => {
  state.search = event.target.value;
  state.page = 1;
  renderTable(state.data);
});
$("#listSort").addEventListener("change", (event) => {
  state.sort = event.target.value;
  state.page = 1;
  renderTable(state.data);
});
$("#menuInput").addEventListener("focus", focusMenuInput);
$("#menuInput").addEventListener("click", () => {
  if (!state.menuOpen) focusMenuInput();
});
$("#menuInput").addEventListener("input", (event) => {
  state.menuQuery = event.target.value;
  if (!state.menuOpen) openMenuDropdown();
  renderMenuDropdown();
});
$("#menuInput").addEventListener("keydown", (event) => {
  if (event.key === "Escape") {
    event.preventDefault();
    closeMenuDropdown();
    restoreMenuInput();
  }
  if (event.key === "Enter") {
    const first = $("#menuDropdownList .menu-option:not(.all)");
    if (first) {
      event.preventDefault();
      selectMenu(first.dataset.menuFolder, first.dataset.menuLabel);
    }
  }
});
$("#menuInput").addEventListener("blur", () => {
  setTimeout(() => {
    if (!state.menuOpen) return;
    if (document.activeElement?.closest("#menuCombobox")) return;
    closeMenuDropdown();
    restoreMenuInput();
  }, 120);
});
$("#menuCaret").addEventListener("click", () => {
  if (state.menuOpen) {
    closeMenuDropdown();
    restoreMenuInput();
  } else {
    focusMenuInput();
  }
});
$("#menuDropdownList").addEventListener("click", (event) => {
  const option = event.target.closest("[data-menu-folder]");
  if (option) selectMenu(option.dataset.menuFolder, option.dataset.menuLabel);
});
document.addEventListener("mousedown", (event) => {
  if (!event.target.closest("#menuCombobox") && state.menuOpen) {
    closeMenuDropdown();
    restoreMenuInput();
  }
});
$("#listBody").addEventListener("click", (event) => {
  const row = event.target.closest("tr[data-code]");
  if (row) openDetail(row.dataset.code, row.dataset.folder);
});
$("#listPager").addEventListener("click", (event) => {
  const button = event.target.closest("button[data-page]");
  if (button) {
    state.page = Number(button.dataset.page);
    renderTable(state.data);
  }
});
$("#detailClose").addEventListener("click", closeDetail);
$("#detailCloseBtn").addEventListener("click", closeDetail);
$("#backdrop").addEventListener("click", closeTopLayer);
document.addEventListener("keydown", (event) => { if (event.key === "Escape") closeTopLayer(); });
$("#archiveBtn").addEventListener("click", archiveCurrentReport);
$("#archivesBtn").addEventListener("click", openArchiveModal);
$("#archiveModalClose").addEventListener("click", closeArchiveModal);
$("#archiveBody").addEventListener("click", (event) => {
  const button = event.target.closest("[data-archive-open]");
  if (button) openArchivedReport(button.dataset.archiveOpen);
});
$("#rulesBtn").addEventListener("click", openRulesModal);
$("#rulesModalClose").addEventListener("click", closeRulesModal);
$("#ruleCreateBtn").addEventListener("click", () => openRuleCreator());
$("#catalogSearch").addEventListener("input", (event) => {
  state.catalogQuery = event.target.value;
  state.catalogPage = 1;
  renderCatalog();
});
$("#catalogFilter").addEventListener("change", (event) => {
  state.catalogFilter = event.target.value;
  state.catalogPage = 1;
  renderCatalog();
});
$("#catalogPager").addEventListener("click", (event) => {
  const button = event.target.closest("button[data-cat-page]");
  if (!button) return;
  state.catalogPage = Number(button.dataset.catPage) || 1;
  renderCatalog();
});
$("#catalogRows").addEventListener("click", (event) => {
  const button = event.target.closest("[data-cat-code]");
  if (!button) return;
  const item = state.catalog.find((row) => row.code === button.dataset.catCode);
  if (!item) return;
  const byCode = new Map(state.rules.map((rule) => [rule.code, rule]));
  const byName = new Map(state.rules.filter((rule) => rule.name).map((rule) => [normalizeRuleName(rule.name), rule]));
  const existing = byCode.get(item.code) || byName.get(normalizeRuleName(item.name));
  if (existing) openRuleEditor(existing.code, item);
  else openRuleCatalogRule(item);
});
$("#catalogClose").addEventListener("click", closeRulesModal);

["ruleMin", "ruleMax", "ruleTarget", "ruleUnit"].forEach((id) => {
  const input = $(`#${id}`);
  if (!input) return;
  input.addEventListener("input", syncRuleRangeText);
  input.addEventListener("change", syncRuleRangeText);
});
$("#ruleRangeText").addEventListener("input", () => { state.rangeTextDirty = true; });
$("#ruleSave").addEventListener("click", saveRule);
$("#ruleCancel").addEventListener("click", closeRuleEditor);
$("#ruleClose").addEventListener("click", closeRuleEditor);
$("#themeBtn").addEventListener("click", () => {
  const current = document.documentElement.getAttribute("data-theme") === "dark" ? "dark" : "light";
  setTheme(current === "dark" ? "light" : "dark");
});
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
  await loadEnvironments();
  resetToIdle();
  await loadMenuOptions();
  await loadRules();
})();
