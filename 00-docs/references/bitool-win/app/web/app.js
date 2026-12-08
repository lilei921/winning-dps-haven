const state = {
  scope: null,
  runId: null,
  pollTimer: null,
  selected: new Set(),
  inputFolders: [],
  expandedCanvasGroups: new Set(),
  canvasGroupsInitialized: false,
  contextFolder: null,
  selectedCanvasName: "",
  canvasRows: [],
  // 补录指标不进入矩阵，但问题视图仍会展示它们，需要单独保存代码→名称/补录标记
  canvasIndicatorNames: new Map(),
  canvasSupplementalCodes: new Set(),
  indicatorSearchQuery: "",
  currentPage: 1,
  pageSize: 20,
  currentLayerSql: "",
  currentSourceSql: "",
  sidebarMinWidth: 220,
  resultPanelMinWidth: 280,
  scriptReloadRunId: "",
  currentLayerSqlDetailFolder: "",
  currentLayerSqlDetail: { columns: [], rows: [] },
  layerSqlSearchQuery: "",
  layerSqlContextRow: null,
  layerSqlBrowserRow: null,
  currentDrilldownSql: "",
  drilldownRowCode: "",
  drilldownBusy: false,
  progressMode: "qc",
  canvasView: "matrix",
  matrixFilter: "all",
  lastProgress: null,
  lastQcAt: "",
  alerts: [],
  caseContext: { caseId: "", issues: [] },
  currentScriptGenerationProgress: null,
  scriptStepFilterDraft: "",
  scriptStepFilterQuery: "",
  environments: { active_profile: "", profiles: {} },
  pendingEnvironmentAction: null,
  datafactoryJobs: [],
  datafactoryOrganizations: [],
  datafactoryJobsSearchQuery: "",
  datafactoryJobsPage: 1,
  datafactoryJobsPageSize: 50,
  datafactoryJobScriptRunId: "",
  datafactoryJobScriptPollTimer: null,
  datafactoryJobContextRow: null,
  currentDatafactoryJobSourceSql: "",
  odrJobs: [],
  odrJobsSearchQuery: "",
  odrJobsTypeFilter: "",
  odrJobsPage: 1,
  odrJobsPageSize: 50,
  odrJobScriptRunId: "",
  odrJobScriptPollTimer: null,
  odrJobContextRow: null,
  currentOdrJobSourceSql: "",
  indicatorListKeyword: "",
  indicatorListType: "",
  indicatorListDrilldownFilter: "",
  indicatorListPage: 1,
  indicatorListPageSize: 50,
  indicatorListSearchTimer: null,
  indicatorDrilldownPlatform: {},
  indicatorListContextRow: null,
  indicatorListDrilldownCodes: [],
  workspaceMode: "qc",
  academyTab: "overview",
  selectedAcademyCode: "",
  selectedSystem: "quality",
  canvasReparseRunId: "",
  canvasReparseKind: "",
  environmentGeneration: 0,
  desiredEnvironmentKey: "",
  environmentSwitchPromise: null,
  canvasDependencies: null,
  dependencyView: "summary",
  dependencyLayer: "ADS",
  dependencySearch: "",
  dependencyStatus: "",
  dependencyPage: 1,
  dependencyPageSize: 20,
  expandedDependencyRows: new Set(),
  dependencyRequestToken: 0,
  dependencyRequestController: null,
  dependencyExportToken: 0,
  dependencyExportController: null,
  dependencyReturnFocus: null,
  deepLinkApplied: false,
};

function initialQueryParam(name) {
  try {
    const search = String(window.location?.search || "");
    const match = search.match(new RegExp(`[?&]${name}=([^&]*)`));
    return match ? decodeURIComponent(match[1].replace(/\+/g, " ")) : "";
  } catch {
    return "";
  }
}

state.canvasView = initialQueryParam("view") === "issues" ? "issues" : "matrix";

const SIDEBAR_WIDTH_STORAGE_KEY = "biCanvasValueTool.sidebarWidth";
const RESULT_PANEL_WIDTH_STORAGE_KEY = "biCanvasValueTool.resultPanelWidth";
const RESULT_PANEL_HIDDEN_STORAGE_KEY = "biCanvasValueTool.resultPanelHidden";
const SYSTEM_SELECTION_STORAGE_KEY = "biCanvasValueTool.selectedSystem";
const SUPPORTED_SYSTEMS = new Set(["operation", "quality", "performance"]);
const MAX_QUALITY_DATE_RANGE_DAYS = 31;
const LAYER_KEYS = ["ads", "dws", "hdw", "ods"];
const SCRIPT_GENERATION_OPERATIONS = ["script_generation", "single_script_generation", "page_script_generation", "system_script_generation"];
const LAYER_SQL_COLUMNS = {
  ads: "ADS脚本信息",
  dws: "DWS脚本信息",
  hdw: "HDW脚本信息",
  ods: "ODS脚本信息",
};
const LAYER_STATUS_COLUMNS = {
  ads: "ADS状态",
  dws: "DWS状态",
  hdw: "HDW状态",
  ods: "ODS状态",
};
const LAYER_LABELS = { ads: "ADS", dws: "DWS", hdw: "HDW", ods: "ODS" };
// 下钻明细 SQL 状态：未生成 / 已生成（本地有 SQL 但未同步）/ 已更新到系统 /
// 已生成（平台）（本地没有记录，但平台库里已有配置，由服务端读库同步）。
// 重新生成后与上次保存的 SQL 指纹不一致时，状态会自动退回「已生成」。
const DRILLDOWN_STATUS_LABELS = {
  not_generated: "未生成",
  generated: "已生成",
  saved: "已更新到系统",
  platform: "已生成（平台）",
};
const DRILLDOWN_STATUS_CLASSES = {
  not_generated: "neutral",
  generated: "warn",
  saved: "ok",
  platform: "ok",
};
const ACADEMY_TABS = ["overview", "mapping", "sql", "diagnosis"];
const ACADEMY_TAB_LABELS = {
  overview: "血缘总览",
  mapping: "字段映射",
  sql: "SQL对照",
  diagnosis: "异常诊断",
};

const $ = (id) => document.getElementById(id);

function valueOf(id, fallback = "") {
  const el = $(id);
  return el ? el.value.trim() : fallback;
}

function setValue(id, value) {
  const el = $(id);
  if (el) el.value = value;
}

function bindIfPresent(id, eventName, handler) {
  const el = $(id);
  if (el) el.addEventListener(eventName, handler);
}

function clampLayoutWidth(width, minWidth, maxWidth) {
  return Math.max(minWidth, Math.min(Number(width) || minWidth, maxWidth));
}

function readSavedLayoutWidth(key) {
  try {
    const value = Number(window.localStorage?.getItem(key));
    return Number.isFinite(value) && value > 0 ? value : null;
  } catch {
    return null;
  }
}

function saveLayoutWidth(key, width) {
  try {
    window.localStorage?.setItem(key, String(Math.round(width)));
  } catch {
    // Ignore storage failures so private/incognito browser modes can still resize for the current session.
  }
}

function loadSystemSelection() {
  let selectedSystem = "quality";
  try {
    const savedSystem = window.localStorage?.getItem(SYSTEM_SELECTION_STORAGE_KEY) || "";
    if (SUPPORTED_SYSTEMS.has(savedSystem)) selectedSystem = savedSystem;
  } catch {
    // Keep the default system when browser storage is unavailable.
  }
  state.selectedSystem = selectedSystem;
  setValue("systemSelect", selectedSystem);
}

function selectSystem(value) {
  const selectedSystem = SUPPORTED_SYSTEMS.has(value) ? value : "quality";
  state.selectedSystem = selectedSystem;
  setValue("systemSelect", selectedSystem);
  try {
    window.localStorage?.setItem(SYSTEM_SELECTION_STORAGE_KEY, selectedSystem);
  } catch {
    // The selection still applies to the current page when storage is unavailable.
  }
}

function sidebarMaxWidth() {
  return Math.max(state.sidebarMinWidth, Math.min(560, window.innerWidth - 520));
}

function setSidebarWidth(width, persist = false) {
  const appShell = document.querySelector(".app-shell");
  if (!appShell) return state.sidebarMinWidth;
  const nextWidth = clampLayoutWidth(width, state.sidebarMinWidth, sidebarMaxWidth());
  appShell.style.setProperty("--sidebar-width", `${Math.round(nextWidth)}px`);
  if (persist) saveLayoutWidth(SIDEBAR_WIDTH_STORAGE_KEY, nextWidth);
  return nextWidth;
}

function resultPanelMaxWidth() {
  const contentGrid = document.querySelector(".content-grid");
  const gridWidth = contentGrid?.getBoundingClientRect().width || window.innerWidth;
  return Math.max(state.resultPanelMinWidth, gridWidth - 566);
}

function setResultPanelWidth(width, persist = false) {
  const contentGrid = document.querySelector(".content-grid");
  if (!contentGrid) return state.resultPanelMinWidth;
  const nextWidth = clampLayoutWidth(width, state.resultPanelMinWidth, resultPanelMaxWidth());
  contentGrid.style.setProperty("--result-panel-width", `${Math.round(nextWidth)}px`);
  if (persist) saveLayoutWidth(RESULT_PANEL_WIDTH_STORAGE_KEY, nextWidth);
  return nextWidth;
}

function loadSavedLayoutWidths() {
  const savedSidebarWidth = readSavedLayoutWidth(SIDEBAR_WIDTH_STORAGE_KEY);
  if (savedSidebarWidth) setSidebarWidth(savedSidebarWidth);
  const savedResultPanelWidth = readSavedLayoutWidth(RESULT_PANEL_WIDTH_STORAGE_KEY);
  if (savedResultPanelWidth) setResultPanelWidth(savedResultPanelWidth);
}

function setResultPanelHidden(hidden, persist = true) {
  const contentGrid = document.querySelector(".content-grid");
  if (!contentGrid) return;
  contentGrid.classList.toggle("result-panel-hidden", Boolean(hidden));
  $("showResultPanel")?.classList.toggle("ui-hidden", !hidden);
  if (!persist) return;
  try {
    window.localStorage?.setItem(RESULT_PANEL_HIDDEN_STORAGE_KEY, hidden ? "1" : "0");
  } catch {
    // The current page still reflects the requested visibility.
  }
}

function loadResultPanelVisibility() {
  let hidden = true;
  try {
    const saved = window.localStorage?.getItem(RESULT_PANEL_HIDDEN_STORAGE_KEY);
    hidden = saved === null || saved === undefined ? true : saved === "1";
  } catch {
    hidden = true;
  }
  setResultPanelHidden(hidden, false);
}

function startSidebarResize(event) {
  if (event.button !== undefined && event.button !== 0) return;
  const appShell = document.querySelector(".app-shell");
  if (!appShell) return;
  event.preventDefault();
  const shellLeft = appShell.getBoundingClientRect().left;
  appShell.classList.add("resizing");
  $("sidebarResizer").setPointerCapture?.(event.pointerId);

  const onPointerMove = (moveEvent) => {
    setSidebarWidth(moveEvent.clientX - shellLeft, true);
  };
  const stopResize = () => {
    appShell.classList.remove("resizing");
    document.removeEventListener("pointermove", onPointerMove);
    document.removeEventListener("pointerup", stopResize);
    document.removeEventListener("pointercancel", stopResize);
  };

  document.addEventListener("pointermove", onPointerMove);
  document.addEventListener("pointerup", stopResize);
  document.addEventListener("pointercancel", stopResize);
}

function startResultPanelResize(event) {
  if (event.button !== undefined && event.button !== 0) return;
  const contentGrid = document.querySelector(".content-grid");
  const resizer = $("resultPanelResizer");
  if (!contentGrid || !resizer) return;
  event.preventDefault();
  const gridRight = contentGrid.getBoundingClientRect().right;
  contentGrid.classList.add("resizing");
  resizer.setPointerCapture?.(event.pointerId);

  const onPointerMove = (moveEvent) => {
    setResultPanelWidth(gridRight - moveEvent.clientX, true);
  };
  const stopResize = () => {
    contentGrid.classList.remove("resizing");
    document.removeEventListener("pointermove", onPointerMove);
    document.removeEventListener("pointerup", stopResize);
    document.removeEventListener("pointercancel", stopResize);
  };

  document.addEventListener("pointermove", onPointerMove);
  document.addEventListener("pointerup", stopResize);
  document.addEventListener("pointercancel", stopResize);
}

function inferToastType(message) {
  const text = String(message || "");
  if (/(失败|错误|异常|报错|缺少|未找到|加载失败|HTTP\s*[45]\d\d)/.test(text)) return "error";
  if (/(成功|已保存|已切换|已删除|已更新|已请求|完成|通过|已复制)/.test(text)) return "success";
  return "";
}

function toast(message, type = "") {
  const el = $("toast");
  const status = type || inferToastType(message);
  el.textContent = message;
  el.classList.remove("success", "error");
  if (status) el.classList.add(status);
  el.classList.add("open");
  clearTimeout(toast.timer);
  toast.timer = setTimeout(() => el.classList.remove("open"), 2600);
}

async function api(path, options = {}) {
  const init = { ...options };
  if (init.body && typeof init.body !== "string") {
    init.body = JSON.stringify(init.body);
    init.headers = { "Content-Type": "application/json", ...(init.headers || {}) };
  }
  const response = await fetch(path, init);
  const payload = await response.json();
  if (!response.ok || payload.error) {
    throw new Error(payload.error || `HTTP ${response.status}`);
  }
  const data = payload.data ?? payload;
  if (data && typeof data === "object" && payload.environment_key) {
    Object.defineProperty(data, "environment_key", {
      value: payload.environment_key,
      enumerable: false,
      configurable: true,
    });
  }
  return data;
}

async function postJson(path, payload) {
  const response = await fetch(path, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(payload),
  });
  const data = await response.json();
  return { ok: response.ok && !data.error, data };
}

function parseDateOnly(value) {
  const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(String(value || "").trim());
  if (!match) return null;
  const year = Number(match[1]);
  const month = Number(match[2]);
  const day = Number(match[3]);
  const date = new Date(Date.UTC(year, month - 1, day));
  if (
    date.getUTCFullYear() !== year ||
    date.getUTCMonth() !== month - 1 ||
    date.getUTCDate() !== day
  ) {
    return null;
  }
  return date;
}

function validateQualityDateRange(start, end) {
  const startValue = String(start || "").trim();
  const endValue = String(end || "").trim();
  const startDate = parseDateOnly(startValue);
  const endDate = parseDateOnly(endValue);
  if (!startValue || !endValue || !startDate || !endDate) return { ok: true };
  const days = Math.round((endDate.getTime() - startDate.getTime()) / 86400000);
  if (days < 0) {
    return { ok: false, message: "校验范围开始时间不能晚于结束时间" };
  }
  if (days > MAX_QUALITY_DATE_RANGE_DAYS) {
    return { ok: false, message: "校验范围开始时间和结束时间之间只能小于等于31天" };
  }
  return { ok: true };
}

function ensureQualityDateRange() {
  const validation = validateQualityDateRange(valueOf("startDate"), valueOf("endDate"));
  if (!validation.ok) toast(validation.message, "error");
  return validation.ok;
}

function inputPayload() {
  return {
    system: state.selectedSystem,
    mode: valueOf("mode", "canvas"),
    canvas_id: valueOf("canvasId"),
    canvas_name: valueOf("canvasName", state.selectedCanvasName),
    indicator_code: valueOf("indicatorCode"),
    canvas_indicators_path: valueOf("canvasIndicatorsPath"),
    indicator_definitions_path: valueOf("indicatorDefinitionsPath"),
    atomic_expansion_path: valueOf("atomicExpansionPath"),
    sql_dir: valueOf("sqlDir"),
    dependency_fields_path: valueOf("dependencyFieldsPath"),
    params: {
      start: valueOf("startDate"),
      end: valueOf("endDate"),
      hospital_key: valueOf("hospitalKey"),
      hospital_soid: valueOf("hospitalSoid", "-1").split(",").map((item) => item.trim()).filter(Boolean),
    },
  };
}

function datasourcePayload() {
  const odrEnabled = datasourceFieldsConfigured("odr");
  const hdwEnabled = datasourceFieldsConfigured("hdw");
  const dfDbEnabled = [
    "dfDbHost",
    "dfDbDatabase",
    "dfDbUsername",
    "dfDbPassword",
    "dfDbSchema",
  ].some((id) => valueOf(id));
  return {
    timeout: Number($("queryTimeout").value || 60),
    data_sources: {
      odr: {
        name: "ODR",
        db_type: valueOf("odrDbType", "postgresql"),
        host: $("odrHost").value.trim(),
        port: Number($("odrPort").value || defaultDatasourcePort(valueOf("odrDbType", "postgresql"))),
        database: $("odrDatabase").value.trim(),
        username: $("odrUsername").value.trim(),
        password: $("odrPassword").value,
        schema: $("odrSchema").value.trim(),
        enabled: odrEnabled,
      },
      hdw_ods: {
        name: "HDW/ODS",
        db_type: valueOf("hdwDbType", "postgresql"),
        host: $("hdwHost").value.trim(),
        port: Number($("hdwPort").value || defaultDatasourcePort(valueOf("hdwDbType", "postgresql"))),
        database: $("hdwDatabase").value.trim(),
        username: $("hdwUsername").value.trim(),
        password: $("hdwPassword").value,
        schema: $("hdwSchema").value.trim(),
        enabled: hdwEnabled,
      },
      datafactory: {
        name: "DF 数据库",
        db_type: "postgresql",
        host: $("dfDbHost").value.trim(),
        port: Number($("dfDbPort").value || 5432),
        database: $("dfDbDatabase").value.trim(),
        username: $("dfDbUsername").value.trim(),
        password: $("dfDbPassword").value,
        schema: $("dfDbSchema").value.trim(),
        enabled: dfDbEnabled,
      },
    },
    layer_routes: { ADS: "odr", DWS: "odr", HDW: "hdw_ods", ODS: "hdw_ods" },
  };
}

function datasourceFieldsConfigured(prefix) {
  return ["Host", "Database", "Username", "Password", "Schema"]
    .some((suffix) => valueOf(`${prefix}${suffix}`));
}

function fillDatasource(data) {
  $("queryTimeout").value = data.timeout || 60;
  const sources = data.data_sources || {};
  fillDatasourceFields("odr", sources.odr || {});
  fillDatasourceFields("hdw", sources.hdw_ods || sources.hdw || sources.ods || {});
  fillDatasourceFields("dfDb", sources.datafactory || {});
}

function fillDatasourceFields(prefix, source) {
  const dbTypeElement = $(`${prefix}DbType`);
  if (dbTypeElement) {
    dbTypeElement.value = source.db_type || "postgresql";
    if (dbTypeElement.dataset) {
      dbTypeElement.dataset.previousDefault = String(defaultDatasourcePort(dbTypeElement.value));
    }
  }
  $(`${prefix}Host`).value = source.host || "";
  $(`${prefix}Port`).value = source.port || defaultDatasourcePort(source.db_type);
  $(`${prefix}Database`).value = source.database || "";
  $(`${prefix}Username`).value = source.username || "";
  $(`${prefix}Password`).value = source.password || "";
  $(`${prefix}Schema`).value = source.schema || "";
}

function defaultDatasourcePort(dbType) {
  if (dbType === "doris") return 9030;
  if (dbType === "sqlserver") return 1433;
  return 5432;
}

function updateDatasourcePortForType(prefix) {
  const typeElement = $(`${prefix}DbType`);
  const portElement = $(`${prefix}Port`);
  if (!typeElement || !portElement) return;
  const previousDefault = typeElement.dataset?.previousDefault || "5432";
  if (!portElement.value || portElement.value === previousDefault) {
    portElement.value = String(defaultDatasourcePort(typeElement.value));
  }
  if (typeElement.dataset) {
    typeElement.dataset.previousDefault = String(defaultDatasourcePort(typeElement.value));
  }
}

function activeEnvironmentLabel() {
  const profiles = state.environments.profiles || {};
  const key = state.environments.active_profile || $("environmentSelect")?.value || "";
  const profile = profiles[key] || {};
  const name = profile.name || key || "未加载";
  return key && name !== key ? `${name}（${key}）` : name;
}

function updateEnvironmentBadges() {
  const label = activeEnvironmentLabel();
  ["datasourceEnvironmentBadge", "scriptSourceEnvironmentBadge"].forEach((id) => {
    const badge = $(id);
    if (badge) badge.textContent = `当前环境：${label}`;
  });
}

function renderEnvironmentSelect(data) {
  state.environments = data || { active_profile: "", profiles: {} };
  const profiles = state.environments.profiles || {};
  const activeKey = state.environments.active_profile || Object.keys(profiles)[0] || "";
  const select = $("environmentSelect");
  if (!select) return;
  select.innerHTML = Object.entries(profiles)
    .map(([key, profile]) => `<option value="${escapeHtml(key)}">${escapeHtml(profile.name || key)}</option>`)
    .join("");
  select.value = activeKey;
  const meta = $("environmentMeta");
  if (meta) {
    const count = Object.keys(profiles).length;
    meta.textContent = count ? `${count} 套` : "未配置";
  }
  updateEnvironmentBadges();
  renderEnvironmentManagementRows();
}

function renderEnvironmentManagementRows() {
  const root = $("environmentManagementRows");
  if (!root) return;
  const profiles = state.environments.profiles || {};
  const activeKey = state.environments.active_profile || "";
  const entries = Object.entries(profiles);
  const count = $("environmentManagementCount");
  if (count) count.textContent = `共 ${entries.length} 套环境`;
  root.innerHTML = entries.map(([key, profile]) => {
    const isActive = key === activeKey;
    const deleteDisabled = entries.length <= 1;
    return `
      <tr data-environment-key="${escapeHtml(key)}">
        <td><strong>${escapeHtml(profile.name || key)}</strong></td>
        <td class="mono-cell">${escapeHtml(key)}</td>
        <td>${isActive ? '<span class="environment-active-chip">当前环境</span>' : '<span class="environment-idle-chip">可切换</span>'}</td>
        <td class="environment-row-actions">
          ${isActive ? "" : `<button class="ghost-button" type="button" data-environment-action="activate">切换</button>`}
          <button class="ghost-button" type="button" data-environment-action="rename">编辑</button>
          <button class="ghost-button" type="button" data-environment-action="copy">复制</button>
          <button class="danger-button" type="button" data-environment-action="delete" ${deleteDisabled ? "disabled" : ""}>删除</button>
        </td>
      </tr>`;
  }).join("");
}

function openEnvironmentManagementModal() {
  closeFloatingMenus();
  renderEnvironmentManagementRows();
  $("modalBackdrop").classList.add("open");
  $("environmentManagementModal").classList.add("open");
}

function closeEnvironmentManagementModal() {
  $("environmentManagementModal")?.classList.remove("open");
  if (!$("environmentNameModal")?.classList.contains("open")) {
    $("modalBackdrop").classList.remove("open");
  }
}

function environmentPayload(name, copyCurrent = false) {
  const activeKey = $("environmentSelect")?.value || state.environments.active_profile || "default";
  const usedKeys = new Set(Object.keys(state.environments.profiles || {}));
  const seed = Date.now() % 10000;
  let key = "";
  for (let offset = 0; offset < 10000; offset += 1) {
    const suffix = String((seed + offset) % 10000).padStart(4, "0");
    const candidate = `env-${suffix}`;
    if (!usedKeys.has(candidate)) {
      key = candidate;
      break;
    }
  }
  if (!key) throw new Error("环境编号已用尽");
  return {
    key,
    name: name || "新环境",
    copy_from: copyCurrent ? activeKey : "",
  };
}

function openEnvironmentNameModal(action) {
  closeFloatingMenus();
  state.pendingEnvironmentAction = action;
  $("environmentModalTitle").textContent = action.title || "环境命名";
  $("environmentModalHint").textContent = action.hint || "为当前环境配置命名，便于区分生产、测试等多套配置。";
  $("environmentModalName").value = action.defaultName || "";
  $("confirmEnvironmentModal").textContent = action.confirmLabel || "确认";
  $("modalBackdrop").classList.add("open");
  $("environmentNameModal").classList.add("open");
  setTimeout(() => $("environmentModalName").focus(), 0);
}

function closeEnvironmentNameModal() {
  $("environmentNameModal").classList.remove("open");
  if (!$("environmentManagementModal")?.classList.contains("open")) {
    $("modalBackdrop").classList.remove("open");
  }
  state.pendingEnvironmentAction = null;
}

async function confirmEnvironmentNameModal() {
  const action = state.pendingEnvironmentAction;
  if (!action) return;
  const name = valueOf("environmentModalName");
  if (!name) {
    toast("请输入环境名称");
    $("environmentModalName").focus();
    return;
  }
  if (action.renameKey) {
    const data = await api("/api/environments/rename", {
      method: "POST",
      body: { key: action.renameKey, name },
    });
    renderEnvironmentSelect(data);
    closeEnvironmentNameModal();
    openEnvironmentManagementModal();
    toast(`环境名称已更新：${name}`, "success");
    return;
  }
  const payload = environmentPayload(name, action.copyCurrent);
  if (action.copyFrom) payload.copy_from = action.copyFrom;
  if (action.blank) payload.blank = true;
  await api("/api/environments", { method: "POST", body: payload });
  await enqueueEnvironmentActivation(payload.key);
  closeEnvironmentNameModal();
  openEnvironmentManagementModal();
  toast(`${action.successPrefix || "环境已保存"}：${payload.name}`);
}

async function loadEnvironments() {
  try {
    const data = await api("/api/environments");
    renderEnvironmentSelect(data);
  } catch (error) {
    toast(`环境加载失败：${error.message || error}`);
  }
}

function resetEnvironmentOwnedState() {
  stopDatafactoryJobScriptPolling();
  stopOdrJobScriptPolling();
  closeAllModals();
  state.runId = null;
  state.scope = null;
  state.selected.clear();
  state.inputFolders = [];
  state.selectedCanvasName = "";
  state.canvasRows = [];
  resetCanvasIndicatorDirectory();
  state.currentPage = 1;
  state.selectedAcademyCode = "";
  state.datafactoryJobs = [];
  state.datafactoryOrganizations = [];
  state.datafactoryJobsPage = 1;
  state.datafactoryJobScriptRunId = "";
  state.datafactoryJobContextRow = null;
  state.currentDatafactoryJobSourceSql = "";
  state.odrJobs = [];
  state.odrJobsPage = 1;
  state.odrJobScriptRunId = "";
  state.odrJobContextRow = null;
  state.currentOdrJobSourceSql = "";
  renderInputFolders([]);
  clearCanvasRowsForEmptyFolderList();
  renderDatafactoryJobs("正在读取当前环境 DF 作业清单");
  renderOdrJobs("正在读取当前环境 ODR 作业清单");
}

async function switchEnvironment() {
  const key = $("environmentSelect")?.value;
  if (!key) return;
  await enqueueEnvironmentActivation(key);
}

function responseMatchesEnvironment(data, expectedKey) {
  return !expectedKey || !data?.environment_key || data.environment_key === expectedKey;
}

function enqueueEnvironmentActivation(key) {
  state.desiredEnvironmentKey = key;
  ++state.environmentGeneration;
  if (state.environmentSwitchPromise) return state.environmentSwitchPromise;
  state.environmentSwitchPromise = (async () => {
    while (state.desiredEnvironmentKey) {
      const targetKey = state.desiredEnvironmentKey;
      const generation = state.environmentGeneration;
      const data = await api("/api/environments/active", { method: "POST", body: { key: targetKey } });
      if (state.desiredEnvironmentKey !== targetKey) continue;
      renderEnvironmentSelect(data);
      resetEnvironmentOwnedState();
      await Promise.all([
        loadDatasource(generation, targetKey),
        loadScriptSource(generation, targetKey),
        loadInputFolders(generation, targetKey),
        loadDatafactoryJobs(generation, targetKey),
        loadOdrJobs(generation, targetKey),
      ]);
      if (state.desiredEnvironmentKey !== targetKey) continue;
      toast(`已切换到${(data.profiles?.[data.active_profile] || {}).name || targetKey}`);
      break;
    }
  })().finally(() => {
    state.environmentSwitchPromise = null;
  });
  return state.environmentSwitchPromise;
}

async function copyEnvironment(key = "") {
  closeFloatingMenus();
  const sourceKey = key || $("environmentSelect")?.value || state.environments.active_profile || "default";
  const activeName = state.environments.profiles?.[sourceKey]?.name || sourceKey;
  openEnvironmentNameModal({
    title: "复制当前环境",
    hint: `复制“${activeName}”的数据源和脚本来源配置，保存为一套新环境。`,
    defaultName: `${activeName} 副本`,
    confirmLabel: "复制",
    copyCurrent: true,
    copyFrom: sourceKey,
    successPrefix: "已复制环境",
  });
}

async function createEnvironment() {
  closeFloatingMenus();
  closeEnvironmentManagementModal();
  openEnvironmentNameModal({
    title: "新增空白环境",
    hint: "创建一套空白数据源和脚本来源配置，适合维护新的生产、测试或演示环境。",
    defaultName: "新环境",
    confirmLabel: "新增",
    copyCurrent: false,
    blank: true,
    successPrefix: "已新增环境",
  });
}

async function renameEnvironment(key) {
  const profile = state.environments.profiles?.[key];
  if (!profile) return;
  openEnvironmentNameModal({
    title: "编辑环境名称",
    hint: "环境标识和数据目录保持不变，仅修改前台显示名称。",
    defaultName: profile.name || key,
    confirmLabel: "保存",
    renameKey: key,
  });
}

async function deleteEnvironment(key = "") {
  closeFloatingMenus();
  const targetKey = key || $("environmentSelect")?.value;
  if (!targetKey) return;
  const name = state.environments.profiles?.[targetKey]?.name || targetKey;
  if (window.confirm && !window.confirm(`确认删除环境“${name}”？删除后环境将从清单移除，是否继续？`)) return;
  const data = await api(`/api/environments/${encodeURIComponent(targetKey)}`, { method: "DELETE" });
  renderEnvironmentSelect(data);
  if (state.environments.active_profile !== targetKey) {
    await enqueueEnvironmentActivation(state.environments.active_profile);
  }
  renderEnvironmentManagementRows();
  toast(`环境已删除：${name}`, "success");
}

function scriptSourcePayload() {
  const orgSelect = $("scriptDatafactoryOrgId");
  const selectedOrg = state.datafactoryOrganizations.find((org) => String(org.org_id || "") === valueOf("scriptDatafactoryOrgId"));
  const selectedOptionOrgName = orgSelect?.selectedOptions?.[0]?.dataset?.orgName || "";
  return {
    bi_host: valueOf("scriptBiHost"),
    bi_username: valueOf("scriptBiUsername"),
    bi_password: $("scriptBiPassword").value,
    bi_version: valueOf("scriptBiVersion"),
    quality_host: valueOf("scriptQualityHost"),
    quality_username: valueOf("scriptQualityUsername"),
    quality_password: $("scriptQualityPassword").value,
    quality_version: valueOf("scriptQualityVersion"),
    performance_host: valueOf("scriptPerformanceHost"),
    performance_username: valueOf("scriptPerformanceUsername"),
    performance_password: $("scriptPerformancePassword").value,
    performance_version: valueOf("scriptPerformanceVersion"),
    df_host: valueOf("scriptDfHost"),
    df_username: valueOf("scriptDfUsername"),
    df_password: $("scriptDfPassword").value,
    df_version: valueOf("scriptDfVersion"),
    datafactory_org_id: valueOf("scriptDatafactoryOrgId"),
    datafactory_org_name: selectedOrg?.org_name || selectedOptionOrgName,
    source_sql_dir: valueOf("scriptSourceSqlDir"),
    refresh_latest_scripts: $("scriptRefreshLatest").checked,
    never_refresh_source_sql: $("scriptNeverRefreshSourceSql").checked,
    optimize_generated_sql: $("scriptOptimizeGeneratedSql").checked,
  };
}

function fillScriptSource(data) {
  setValue("scriptBiHost", data.bi_host || "");
  setValue("scriptBiUsername", data.bi_username || "");
  setValue("scriptBiPassword", data.bi_password || "");
  setValue("scriptBiVersion", data.bi_version || "V2612");
  setValue("scriptQualityHost", data.quality_host || "");
  setValue("scriptQualityUsername", data.quality_username || "");
  setValue("scriptQualityPassword", data.quality_password || "");
  setValue("scriptQualityVersion", data.quality_version || "V2612");
  setValue("scriptPerformanceHost", data.performance_host || "");
  setValue("scriptPerformanceUsername", data.performance_username || "");
  setValue("scriptPerformancePassword", data.performance_password || "");
  setValue("scriptPerformanceVersion", data.performance_version || "V2612");
  setValue("scriptDfHost", data.df_host || "");
  setValue("scriptDfUsername", data.df_username || "");
  setValue("scriptDfPassword", data.df_password || "");
  setValue("scriptDfVersion", data.df_version || "V2612");
  renderScriptDatafactoryOrgSelect(data.datafactory_org_id || "", data.datafactory_org_name || "");
  setValue("scriptSourceSqlDir", data.source_sql_dir || "");
  $("scriptRefreshLatest").checked = data.refresh_latest_scripts !== false;
  $("scriptNeverRefreshSourceSql").checked = data.never_refresh_source_sql === true;
  $("scriptRefreshLatest").disabled = $("scriptNeverRefreshSourceSql").checked;
  $("scriptOptimizeGeneratedSql").checked = data.optimize_generated_sql !== false;
}

async function loadScriptSource(expectedGeneration = state.environmentGeneration, expectedKey = state.environments.active_profile) {
  try {
    const data = await api("/api/script-source");
    if (expectedGeneration !== state.environmentGeneration || !responseMatchesEnvironment(data, expectedKey)) return;
    fillScriptSource(data);
    await loadDatafactoryOrganizations(data.datafactory_org_id || "", expectedGeneration, expectedKey);
  } catch (error) {
    if (expectedGeneration !== state.environmentGeneration) return;
    toast(error.message);
  }
}

function uniqueDatafactoryOrganizations(jobs, orgs = []) {
  const byId = new Map();
  // 先放 DF 机构表：没有作业的机构（如“2612发版-基准”）也要能选中。
  for (const org of orgs || []) {
    const orgId = String(org?.org_id || "").trim();
    if (!orgId || byId.has(orgId)) continue;
    byId.set(orgId, {
      org_id: orgId,
      org_name: String(org.org_name || orgId).trim() || orgId,
    });
  }
  for (const row of jobs || []) {
    const orgId = String(row.org_id || "").trim();
    if (!orgId || byId.has(orgId)) continue;
    byId.set(orgId, {
      org_id: orgId,
      org_name: String(row.org_name || orgId).trim() || orgId,
    });
  }
  return Array.from(byId.values()).sort((a, b) => a.org_name.localeCompare(b.org_name, "zh-Hans-CN"));
}

function renderScriptDatafactoryOrgSelect(selectedId = "", selectedName = "") {
  const select = $("scriptDatafactoryOrgId");
  if (!select) return;
  const options = [...state.datafactoryOrganizations];
  const normalizedSelectedId = String(selectedId || "").trim();
  if (normalizedSelectedId && !options.some((org) => org.org_id === normalizedSelectedId)) {
    options.push({ org_id: normalizedSelectedId, org_name: selectedName || normalizedSelectedId });
  }
  select.innerHTML = [
    '<option value="">未选择机构</option>',
    ...options.map((org) => (
      `<option value="${escapeHtml(org.org_id)}" data-org-name="${escapeHtml(org.org_name)}">` +
      `${escapeHtml(org.org_name)} (${escapeHtml(org.org_id)})</option>`
    )),
  ].join("");
  select.value = normalizedSelectedId;
  renderScriptReadonlyOrgMirrors();
}

const SCRIPT_READONLY_ORG_SELECTS = ["scriptBiOrgId", "scriptQualityOrgId", "scriptPerformanceOrgId"];

function renderScriptReadonlyOrgMirrors() {
  const source = $("scriptDatafactoryOrgId");
  if (!source) return;
  const value = source.value || "";
  const label = value ? (source.selectedOptions?.[0]?.textContent || value) : "暂未启用";
  for (const id of SCRIPT_READONLY_ORG_SELECTS) {
    const select = $(id);
    if (!select) continue;
    select.innerHTML = `<option value="${escapeHtml(value)}">${escapeHtml(label)}</option>`;
    select.value = value;
  }
}

async function loadDatafactoryOrganizations(selectedId = "", expectedGeneration = state.environmentGeneration, expectedKey = state.environments.active_profile) {
  try {
    const data = await api("/api/datafactory/jobs");
    if (expectedGeneration !== state.environmentGeneration || !responseMatchesEnvironment(data, expectedKey)) return;
    state.datafactoryJobs = data.jobs || state.datafactoryJobs || [];
    state.datafactoryOrganizations = uniqueDatafactoryOrganizations(state.datafactoryJobs, data.orgs);
    renderScriptDatafactoryOrgSelect(selectedId || valueOf("scriptDatafactoryOrgId"));
  } catch {
    if (expectedGeneration !== state.environmentGeneration) return;
    renderScriptDatafactoryOrgSelect(selectedId || valueOf("scriptDatafactoryOrgId"));
  }
}

function renderDatasourceValidation(result, fallbackError = "") {
  const root = $("datasourceValidationRows");
  const rawSources = (result && result.sources) || {};
  if (Array.isArray(rawSources) || (result && result.mode !== "direct_query" && Object.keys(rawSources).length)) {
    root.innerHTML = `
      <div class="validation-summary fail">
        <strong>未执行真实连接校验</strong>
        <span>当前服务端返回的是旧格式结果，不代表这些数据源真的连接失败。请停止当前服务后重新执行 ./run.sh，再点击校验。</span>
      </div>`;
    return;
  }
  const sources = { ...rawSources };
  if (!sources.hdw_ods && (sources.hdw || sources.ods)) {
    sources.hdw_ods = { ...(sources.hdw || sources.ods), name: "HDW/ODS" };
  }
  const keys = ["odr", "hdw_ods", "datafactory"];
  if (!Object.keys(sources).length) {
    root.innerHTML = `<div class="validation-empty">${escapeHtml(fallbackError || "尚未校验")}</div>`;
    return;
  }
  const failedSummary = fallbackError
    ? `<div class="validation-summary fail"><strong>失败原因</strong><span>${escapeHtml(fallbackError)}</span></div>`
    : "";
  root.innerHTML = failedSummary + keys
    .map((key) => {
      const row = sources[key] || {};
      const ok = row.status === "ready";
      const disabled = row.status === "disabled";
      const unconfigured = row.status === "unconfigured";
      const label = row.name || (key === "hdw_ods" ? "HDW/ODS" : key === "datafactory" ? "DF 数据库" : key.toUpperCase());
      const message = ok
        ? "连接通过"
        : disabled
          ? "未启用"
          : unconfigured
            ? row.error || "未维护数据源配置"
            : row.error || fallbackError || "连接失败：服务端未返回具体原因，请重新校验或查看启动终端日志";
      return `
        <div class="validation-card ${ok ? "ok" : disabled ? "disabled" : "fail"}">
          <div class="validation-card-head">
            <strong>${escapeHtml(label)}</strong>
            <span>${ok ? "通过" : disabled ? "未启用" : unconfigured ? "未配置" : "失败"}</span>
          </div>
          <small>${escapeHtml(message)}</small>
        </div>`;
    })
    .join("");
}

function renderDatasourceValidating() {
  $("datasourceValidationRows").innerHTML = `
    <div class="validation-card pending">
      <div class="validation-card-head">
        <strong>ODR / HDW/ODS</strong>
        <span>校验中</span>
      </div>
      <small>正在连接数据库并执行 select 1 as bi_value</small>
    </div>`;
}

function renderScriptSourceValidation(result, fallbackError = "") {
  const root = $("scriptSourceValidationRows");
  const sources = (result && result.sources) || {};
  const keys = [
    ["bi", "运营决策"],
    ["quality", "质量指标"],
    ["performance", "绩效考核"],
    ["df", "数据工厂"],
  ];
  if (!Object.keys(sources).length) {
    root.innerHTML = `<div class="validation-empty">${escapeHtml(fallbackError || "尚未校验")}</div>`;
    return;
  }
  const failedSummary = fallbackError
    ? `<div class="validation-summary fail"><strong>失败原因</strong><span>${escapeHtml(fallbackError)}</span></div>`
    : "";
  root.innerHTML = failedSummary + keys
    .map(([key, defaultName]) => {
      const row = sources[key] || {};
      const ok = row.status === "ready";
      const disabled = !sources[key] || row.status === "disabled";
      const label = row.name || defaultName;
      const message = ok
        ? row.message || "登录通过"
        : disabled
          ? row.message || "未配置"
          : row.error || fallbackError || "登录失败：服务端未返回具体原因，请查看启动终端日志";
      return `
        <div class="validation-card ${ok ? "ok" : disabled ? "disabled" : "fail"}">
          <div class="validation-card-head">
            <strong>${escapeHtml(label)}</strong>
            <span>${ok ? "通过" : disabled ? "未配置" : "失败"}</span>
          </div>
          <small>${escapeHtml(message)}</small>
        </div>`;
    })
    .join("");
}

function renderScriptSourceValidating() {
  $("scriptSourceValidationRows").innerHTML = `
    <div class="validation-card pending">
      <div class="validation-card-head">
        <strong>运营决策 / 质量指标 / 绩效考核 / 数据工厂</strong>
        <span>校验中</span>
      </div>
      <small>正在使用脚本来源账号登录，不会触发四层脚本生成</small>
    </div>`;
}

async function loadDatasource(expectedGeneration = state.environmentGeneration, expectedKey = state.environments.active_profile) {
  try {
    const data = await api("/api/datasources");
    if (expectedGeneration !== state.environmentGeneration || !responseMatchesEnvironment(data, expectedKey)) return;
    fillDatasource(data);
  } catch (error) {
    if (expectedGeneration !== state.environmentGeneration) return;
    toast(error.message);
  }
}

function canvasMenuSegments(folder) {
  return String(folder.menu_path || "")
    .split("/")
    .map((segment) => segment.trim())
    .filter(Boolean);
}

function canvasGroupName(folder) {
  const segments = canvasMenuSegments(folder);
  return segments.length >= 2 ? segments[segments.length - 2] : "其他画布";
}

function canvasDisplayName(folder) {
  const segments = canvasMenuSegments(folder);
  return String(folder.menu_title || segments[segments.length - 1] || folder.name).trim();
}

function groupInputFolders(folders) {
  const groups = [];
  const byName = new Map();
  folders.forEach((folder) => {
    const name = canvasGroupName(folder);
    if (!byName.has(name)) {
      const group = { name, cdsx: String(folder.menu_parent_cdsx || "").trim(), folders: [] };
      byName.set(name, group);
      groups.push(group);
    }
    byName.get(name).folders.push(folder);
  });
  return groups.sort((left, right) => {
    const leftNumber = Number(left.cdsx);
    const rightNumber = Number(right.cdsx);
    const leftValid = left.cdsx !== "" && Number.isFinite(leftNumber);
    const rightValid = right.cdsx !== "" && Number.isFinite(rightNumber);
    if (leftValid && rightValid && leftNumber !== rightNumber) return leftNumber - rightNumber;
    if (leftValid !== rightValid) return leftValid ? -1 : 1;
    return 0;
  });
}

const SYSTEM_LABELS = { operation: "运营决策", quality: "质量指标", performance: "绩效考核" };

function currentCanvasFolder() {
  return (state.inputFolders || []).find((folder) => folder.name === state.selectedCanvasName) || null;
}

function canvasHeadTitle(folder) {
  if (!folder) return "选择左侧画布开始";
  return folder.menu_title || canvasDisplayName(folder) || folder.name || "未命名画布";
}

function headTimeLabel(value) {
  const date = value instanceof Date ? value : new Date(value);
  if (Number.isNaN(date.getTime())) return String(value || "");
  const pad = (number) => String(number).padStart(2, "0");
  return `${pad(date.getMonth() + 1)}-${pad(date.getDate())} ${pad(date.getHours())}:${pad(date.getMinutes())}`;
}

function lastQcHeadText(rows) {
  const progress = state.lastProgress || {};
  const result = progress.result || {};
  const status = String(progress.status || "pending");
  const isScriptGeneration = SCRIPT_GENERATION_OPERATIONS.includes(result.operation);
  if (isScriptGeneration) {
    if (status === "running") return `生成脚本中 · ${Math.round(Number(progress.percent || 0))}%`;
    if (status === "success") return "脚本已重新生成，待四端校验";
    if (status === "failed") return "脚本生成失败，请查看结果面板";
    if (status === "cancelled") return "脚本生成已取消";
    return "尚未校验";
  }
  if (status === "running") return `校验进行中 · ${Math.round(Number(progress.percent || 0))}%`;
  if (["success", "failed", "cancelled"].includes(status)) {
    const parts = [];
    if (result.indicator_count !== undefined) parts.push(`${result.indicator_count} 指标`);
    if (result.consistent_count !== undefined) parts.push(`一致 ${result.consistent_count}`);
    if (result.inconsistent_count !== undefined) parts.push(`不一致 ${result.inconsistent_count}`);
    const time = state.lastQcAt ? `上次校验 ${state.lastQcAt}` : "校验已结束";
    return parts.length ? `${time} · ${parts.join(" · ")}` : time;
  }
  const withValue = rows.filter((row) => LAYER_KEYS.some((layer) => comparableLayerValue(row[layer]))).length;
  if (withValue) return `已有 ${withValue} 项结果，可执行四端校验`;
  return "尚未校验";
}

function updateCanvasHead() {
  const folder = currentCanvasFolder();
  const title = $("canvasTitle");
  const crumbs = $("canvasCrumbs");
  const meta = $("canvasMetricMeta");
  const lastRun = $("canvasLastRun");
  if (title) title.textContent = canvasHeadTitle(folder);
  if (crumbs) {
    const systemLabel = SYSTEM_LABELS[state.selectedSystem] || "BI-指标运维";
    const path = String(folder?.menu_path || "").trim();
    crumbs.textContent = path ? `${systemLabel} / ${path}` : systemLabel;
  }
  if (meta) {
    const count = (state.canvasRows || []).length;
    const total = folder?.atomic_indicator_count;
    meta.innerHTML = `<b>${count || Number(total) || 0}</b> 个原子指标`;
  }
  if (lastRun) lastRun.textContent = lastQcHeadText(state.canvasRows || []);
  const runButton = $("runSelected");
  if (runButton) {
    const count = (state.canvasRows || []).length;
    runButton.textContent = count ? `四端校验 · ${count} 项` : "四端校验";
  }
}


function updateCanvasNavSummary(folders) {
  const countEl = $("canvasNavCount");
  const indicatorEl = $("canvasNavIndicatorCount");
  const total = folders.reduce((sum, folder) => sum + Number(folder.atomic_indicator_count || 0), 0);
  if (countEl) countEl.textContent = `${folders.length} 个`;
  if (indicatorEl) indicatorEl.textContent = `${total} 项指标`;
}

function renderInputFolders(folders, { expandAll = false } = {}) {
  const root = $("canvasTree");
  updateCanvasNavSummary(folders || []);
  if (!folders.length) {
    root.innerHTML = '<div class="empty-cell">暂无文件夹</div>';
    return;
  }
  const groups = groupInputFolders(folders);
  const selectedGroup = groups.find((group) => group.folders.some((folder) => folder.name === state.selectedCanvasName));
  if (!state.canvasGroupsInitialized && groups.length) {
    state.expandedCanvasGroups.add(selectedGroup?.name || groups[0].name);
    state.canvasGroupsInitialized = true;
  }
  root.innerHTML = groups.map((group) => {
    const expanded = expandAll || state.expandedCanvasGroups.has(group.name);
    return `
      <section class="canvas-group ${expanded ? "expanded" : ""}">
        <button class="canvas-group-header" type="button" data-canvas-group="${escapeHtml(group.name)}" aria-expanded="${expanded ? "true" : "false"}">
          <img class="canvas-group-icon" src="assets/icons/grid-four.svg" alt="" aria-hidden="true">
          <span class="canvas-group-name">${escapeHtml(group.name)}</span>
          <span class="tree-count">${group.folders.reduce((sum, folder) => sum + Number(folder.atomic_indicator_count || 0), 0)}</span>
          <img class="canvas-group-chevron" src="assets/icons/chevron-down.svg" alt="" aria-hidden="true">
        </button>
        <div class="canvas-group-items">
          ${group.folders.map((folder, index) => `
            <button
              class="tree-item ${folder.name === state.selectedCanvasName ? "active" : ""}"
              type="button"
              data-input-index="${escapeHtml(folder.index || index + 1)}"
              data-input-name="${escapeHtml(folder.name)}"
              data-input-path="${escapeHtml(folder.path)}"
              title="${escapeHtml(folder.path)}"
            >
              <span class="tree-name">${escapeHtml(canvasDisplayName(folder))}</span>
              ${folder.atomic_indicator_count !== undefined ? `<span class="tree-count">${Number(folder.atomic_indicator_count) || 0}</span>` : ""}
            </button>`).join("")}
        </div>
      </section>`;
  }).join("");
  updateCanvasHead();
}

function filterInputFolders() {
  const keyword = $("menuSearch").value.trim().toLowerCase();
  const folders = keyword
    ? state.inputFolders.filter((folder) => [folder.name, folder.menu_title, folder.menu_path]
        .some((value) => String(value || "").toLowerCase().includes(keyword)))
    : state.inputFolders;
  renderInputFolders(folders, { expandAll: Boolean(keyword) });
}

function clearCanvasRowsForEmptyFolderList() {
  state.selected.clear();
  state.canvasRows = [];
  resetCanvasIndicatorDirectory();
  state.currentPage = 1;
  state.selectedAcademyCode = "";
  renderCanvasRows([]);
}

async function loadInputFolders(expectedGeneration = state.environmentGeneration, expectedKey = state.environments.active_profile) {
  const requestedSystem = state.selectedSystem;
  try {
    const data = await api(`/api/input-folders?system=${encodeURIComponent(requestedSystem)}`);
    if (expectedGeneration !== state.environmentGeneration || requestedSystem !== state.selectedSystem || !responseMatchesEnvironment(data, expectedKey)) return;
    state.inputFolders = data.folders || [];
    state.expandedCanvasGroups.clear();
    state.canvasGroupsInitialized = false;
    if (!state.deepLinkApplied) {
      state.deepLinkApplied = true;
      const requestedCanvas = initialQueryParam("canvas");
      if (requestedCanvas) {
        const target = state.inputFolders.find(
          (folder) => folder.name === requestedCanvas || folder.menu_title === requestedCanvas || canvasDisplayName(folder) === requestedCanvas
        );
        if (target) state.selectedCanvasName = target.name;
      }
    }
    if (!state.inputFolders.some((folder) => folder.name === state.selectedCanvasName)) {
      state.selectedCanvasName = state.inputFolders[0]?.name || "";
    }
    renderInputFolders(state.inputFolders);
    if (state.selectedCanvasName) {
      await loadCanvasRows(state.selectedCanvasName, expectedGeneration, expectedKey);
    } else {
      clearCanvasRowsForEmptyFolderList();
    }
  } catch (error) {
    if (expectedGeneration !== state.environmentGeneration || requestedSystem !== state.selectedSystem) return;
    state.inputFolders = [];
    state.selectedCanvasName = "";
    clearCanvasRowsForEmptyFolderList();
    $("canvasTree").innerHTML = `<div class="empty-cell">菜单加载失败：${escapeHtml(error.message)}</div>`;
    toast(error.message);
  }
}

function datafactoryJobsSearchText(row) {
  return [
    row.parent_job_id,
    row.parent_job_name,
    row.child_job_id,
    row.child_job_name,
    row.org_id,
    row.org_name,
    row.extract_script_fetched_at,
  ].map((value) => String(value || "").toLowerCase()).join(" ");
}

function filteredDatafactoryJobs() {
  const keyword = String(state.datafactoryJobsSearchQuery || "").trim().toLowerCase();
  if (!keyword) return state.datafactoryJobs;
  return state.datafactoryJobs.filter((row) => datafactoryJobsSearchText(row).includes(keyword));
}

function datafactoryJobsPageCount(total = filteredDatafactoryJobs().length) {
  return Math.max(1, Math.ceil(total / state.datafactoryJobsPageSize));
}

function clampDatafactoryJobsPage(total = filteredDatafactoryJobs().length) {
  state.datafactoryJobsPage = Math.max(1, Math.min(state.datafactoryJobsPage, datafactoryJobsPageCount(total)));
}

function pagedDatafactoryJobs() {
  const rows = filteredDatafactoryJobs();
  clampDatafactoryJobsPage(rows.length);
  const start = (state.datafactoryJobsPage - 1) * state.datafactoryJobsPageSize;
  return rows.slice(start, start + state.datafactoryJobsPageSize);
}

function renderDatafactoryJobsPagination(total = filteredDatafactoryJobs().length) {
  clampDatafactoryJobsPage(total);
  const start = total ? (state.datafactoryJobsPage - 1) * state.datafactoryJobsPageSize + 1 : 0;
  const end = total ? Math.min(total, state.datafactoryJobsPage * state.datafactoryJobsPageSize) : 0;
  const pageSize = $("datafactoryJobsPageSize");
  if (pageSize && pageSize.value !== String(state.datafactoryJobsPageSize)) {
    pageSize.value = String(state.datafactoryJobsPageSize);
  }
  if ($("datafactoryJobsPageInfo")) {
    $("datafactoryJobsPageInfo").textContent = total ? `第 ${start}-${end} 条 / 共 ${total} 条` : "共 0 条";
  }
  const pageNo = $("datafactoryJobsPageNo");
  if (pageNo) pageNo.textContent = `${state.datafactoryJobsPage} / ${datafactoryJobsPageCount(total)}`;
  const prev = $("datafactoryJobsPrevPage");
  const next = $("datafactoryJobsNextPage");
  if (prev) prev.disabled = state.datafactoryJobsPage <= 1;
  if (next) next.disabled = state.datafactoryJobsPage >= datafactoryJobsPageCount(total);
}

function setDatafactoryJobsPage(page) {
  state.datafactoryJobsPage = Number(page) || 1;
  renderDatafactoryJobs();
}

function setDatafactoryJobsPageSize(size) {
  state.datafactoryJobsPageSize = Math.max(1, Number(size) || 50);
  state.datafactoryJobsPage = 1;
  renderDatafactoryJobs();
}

function datafactoryJobTargetPayload(row) {
  return {
    parent_job_id: row?.parent_job_id || "",
    parent_job_name: row?.parent_job_name || "",
    child_job_id: row?.child_job_id || "",
    child_job_name: row?.child_job_name || "",
    org_id: row?.org_id || "",
    org_name: row?.org_name || "",
  };
}

function currentDatafactoryPageTargets() {
  return pagedDatafactoryJobs().map((row) => datafactoryJobTargetPayload(row));
}

function renderDatafactoryJobs(message = "") {
  const root = $("datafactoryJobsRows");
  const countEl = $("datafactoryJobsCount");
  if (!root || !countEl) return;
  if (message) {
    root.innerHTML = `<tr><td colspan="5" class="empty-cell">${escapeHtml(message)}</td></tr>`;
    countEl.textContent = "共 0 条";
    return;
  }

  const filteredRows = filteredDatafactoryJobs();
  const rows = pagedDatafactoryJobs();
  renderDatafactoryJobsPagination(filteredRows.length);
  countEl.textContent = `共 ${state.datafactoryJobs.length} 条${filteredRows.length === state.datafactoryJobs.length ? "" : `，筛选 ${filteredRows.length} 条`}`;
  if (!state.datafactoryJobs.length) {
    root.innerHTML = '<tr><td colspan="5" class="empty-cell">暂无 DF 作业关系</td></tr>';
    return;
  }
  if (!rows.length) {
    root.innerHTML = '<tr><td colspan="5" class="empty-cell">没有匹配的 DF 作业关系</td></tr>';
    return;
  }

  root.innerHTML = rows
    .map((row, index) => `
      <tr data-datafactory-row-index="${index}" title="双击查看已保存抽取脚本">
        <td title="${escapeHtml(row.parent_job_name || "")}">${escapeHtml(row.parent_job_name || "")}</td>
        <td title="${escapeHtml(row.child_job_name || "")}">${escapeHtml(row.child_job_name || "")}</td>
        <td class="mono-cell">${escapeHtml(row.org_id || "")}</td>
        <td>${escapeHtml(row.org_name || "")}</td>
        <td class="mono-cell">${escapeHtml(row.extract_script_fetched_at || "")}</td>
      </tr>`)
    .join("");
}

function renderDatafactoryJobsLoading(message = "正在加载 DF 作业清单...", countText = "加载中") {
  const root = $("datafactoryJobsRows");
  const countEl = $("datafactoryJobsCount");
  if (root) root.innerHTML = `<tr><td colspan="5" class="empty-cell">${escapeHtml(message)}</td></tr>`;
  if (countEl) countEl.textContent = countText;
}

async function loadDatafactoryJobs(expectedGeneration = state.environmentGeneration, expectedKey = state.environments.active_profile) {
  renderDatafactoryJobsLoading();
  const data = await api("/api/datafactory/jobs");
  if (expectedGeneration !== state.environmentGeneration || !responseMatchesEnvironment(data, expectedKey)) return;
  if (data.exists === false) {
    state.datafactoryJobs = [];
    state.datafactoryOrganizations = [];
    renderScriptDatafactoryOrgSelect(valueOf("scriptDatafactoryOrgId"));
    renderDatafactoryJobs("未找到本地 DF 作业清单缓存，请点击刷新从 DF 数据库生成清单");
    return;
  }
  state.datafactoryJobs = data.jobs || [];
  state.datafactoryJobsPage = 1;
  state.datafactoryOrganizations = uniqueDatafactoryOrganizations(state.datafactoryJobs, data.orgs);
  renderScriptDatafactoryOrgSelect(valueOf("scriptDatafactoryOrgId"));
  renderDatafactoryJobs();
}

async function refreshDatafactoryJobs({ silent = false } = {}) {
  renderDatafactoryJobsLoading();
  const data = await api("/api/datafactory/jobs/refresh", { method: "POST" });
  state.datafactoryJobs = data.jobs || [];
  state.datafactoryJobsPage = 1;
  state.datafactoryOrganizations = uniqueDatafactoryOrganizations(state.datafactoryJobs, data.orgs);
  renderScriptDatafactoryOrgSelect(valueOf("scriptDatafactoryOrgId"));
  renderDatafactoryJobs();
  if (!silent) {
    toast(`DF 作业清单已刷新并保存，共 ${state.datafactoryJobs.length} 条`, "success");
  }
  return state.datafactoryJobs.length;
}

async function fetchDatafactoryJobScripts(targets = null, missingOnly = false) {
  stopDatafactoryJobScriptPolling();
  setDatafactoryJobScriptProgressVisible(true);
  const targetCount = Array.isArray(targets) ? targets.length : 0;
  const targetSuffix = targetCount ? `（${targetCount} 个作业）` : "";
  const actionLabel = missingOnly ? "缺失脚本补齐" : "全量脚本获取";
  renderDatafactoryJobScriptProgress({ status: "pending", percent: 0, current_step: `正在提交 DF ${actionLabel}任务${targetSuffix}` }, "");
  renderDatafactoryJobsLoading(`正在提交 DF ${actionLabel}任务${targetSuffix}...`, "提交中");
  const body = { async: true };
  if (missingOnly) body.missing_only = true;
  if (Array.isArray(targets) && targets.length) body.targets = targets;
  const data = await api("/api/datafactory/jobs/extract-scripts", {
    method: "POST",
    body,
  });
  state.datafactoryJobScriptRunId = data.run_id || "";
  if (!state.datafactoryJobScriptRunId) {
    throw new Error("DF 抽取脚本后台任务未返回 run_id");
  }
  renderDatafactoryJobsLoading(`DF ${actionLabel}中...`, "获取中");
  state.datafactoryJobScriptPollTimer = setInterval(pollDatafactoryJobScriptFetch, 1200);
  pollDatafactoryJobScriptFetch();
  toast(`DF ${actionLabel}任务已提交${targetSuffix}`, "success");
}

async function fetchDatafactoryCurrentRowJobScripts() {
  const row = state.datafactoryJobContextRow;
  hideContextMenu();
  if (!row) {
    toast("未选择 DF 作业");
    return;
  }
  await fetchDatafactoryJobScripts([datafactoryJobTargetPayload(row)]);
}

async function fetchDatafactoryCurrentPageJobScripts() {
  const targets = currentDatafactoryPageTargets();
  hideContextMenu();
  if (!targets.length) {
    toast("当前页没有可获取的 DF 作业");
    return;
  }
  await fetchDatafactoryJobScripts(targets);
}

function stopDatafactoryJobScriptPolling() {
  clearInterval(state.datafactoryJobScriptPollTimer);
  state.datafactoryJobScriptPollTimer = null;
}

function setDatafactoryJobScriptProgressVisible(visible) {
  const panel = $("datafactoryJobScriptProgress");
  if (!panel) return;
  panel.classList.toggle("ui-hidden", !visible);
}

function renderDatafactoryJobScriptProgress(progress = {}, logs = "") {
  setDatafactoryJobScriptProgressVisible(true);
  const percent = Math.max(0, Math.min(100, Number(progress.percent || 0)));
  const totals = progress.totals || {};
  const completed = Number(totals.completed_groups || 0);
  const total = Number(totals.groups || 0);
  const fetched = Number(totals.fetched_jobs || 0);
  const progressText = progress.current_step || "DF 抽取脚本后台获取中";
  const summary = total ? `（父作业组 ${completed}/${total}，命中 ${fetched}）` : "";
  if ($("datafactoryJobScriptProgressText")) $("datafactoryJobScriptProgressText").textContent = `${progressText}${summary}`;
  if ($("datafactoryJobScriptProgressPercent")) $("datafactoryJobScriptProgressPercent").textContent = `${percent}%`;
  if ($("datafactoryJobScriptProgressBar")) $("datafactoryJobScriptProgressBar").style.width = `${percent}%`;
  if ($("datafactoryJobScriptLogs")) {
    $("datafactoryJobScriptLogs").textContent = logs || "";
    $("datafactoryJobScriptLogs").scrollTop = $("datafactoryJobScriptLogs").scrollHeight;
  }
}

async function pollDatafactoryJobScriptFetch() {
  const runId = state.datafactoryJobScriptRunId;
  if (!runId) return;
  try {
    const progress = await api(`/api/runs/${runId}/progress`);
    const logs = await api(`/api/runs/${runId}/logs`);
    renderDatafactoryJobScriptProgress(progress, logs || "");
    const percent = Math.max(0, Math.min(100, Number(progress.percent || 0)));
    const totals = progress.totals || {};
    const groupText = totals.groups
      ? `，父作业组 ${Number(totals.completed_groups || 0)}/${Number(totals.groups || 0)}`
      : "";
    renderDatafactoryJobsLoading(`${progress.current_step || "DF 抽取脚本后台获取中"}（${percent}%${groupText}）`, `${percent}%`);
    if (!["success", "failed", "cancelled"].includes(progress.status)) return;
    stopDatafactoryJobScriptPolling();
    if (progress.status === "success") {
      const result = progress.result?.jobs ? progress.result : await api("/api/datafactory/jobs");
      state.datafactoryJobs = result.jobs || [];
      state.datafactoryOrganizations = uniqueDatafactoryOrganizations(state.datafactoryJobs, result.orgs);
      renderScriptDatafactoryOrgSelect(valueOf("scriptDatafactoryOrgId"));
      renderDatafactoryJobs();
      const fetchedCount = Number(result.fetched_job_count || totals.fetched_jobs || 0);
      const failedCount = Number(result.failed_group_count || totals.failed_groups || 0);
      const suffix = failedCount ? `，${failedCount} 个父作业获取失败` : "";
      toast(result.message || `DF 抽取脚本已获取并保存，命中 ${fetchedCount} 个子作业${suffix}`, failedCount ? "warning" : "success");
      state.datafactoryJobScriptRunId = "";
      return;
    }
    const message = progress.error || progress.current_step || "DF 抽取脚本获取失败";
    state.datafactoryJobScriptRunId = "";
    // 失败只提示错误，不回填错误文案到表格，避免把已加载的作业清单清空。
    renderDatafactoryJobs();
    toast(message, "error");
  } catch (error) {
    stopDatafactoryJobScriptPolling();
    state.datafactoryJobScriptRunId = "";
    renderDatafactoryJobs();
    toast(error.message || "DF 抽取脚本获取失败", "error");
  }
}

function datafactoryJobSourceSqlUrl(row) {
  const params = new URLSearchParams();
  for (const key of ["parent_job_id", "parent_job_name", "child_job_id", "child_job_name", "org_id", "org_name"]) {
    params.set(key, row?.[key] || "");
  }
  return `/api/datafactory/jobs/source-sql?${params.toString()}`;
}

function openDatafactoryScriptModal() {
  $("modalBackdrop").classList.add("open");
  $("datafactoryScriptModal").classList.add("open");
}

function closeDatafactoryScriptModal() {
  $("datafactoryScriptModal").classList.remove("open");
  state.currentDatafactoryJobSourceSql = "";
}

function renderDatafactoryScriptLoading(row) {
  $("datafactoryScriptTitle").textContent = row?.child_job_name || "DF作业抽取脚本";
  $("datafactoryScriptMeta").textContent = `${row?.parent_job_name || "-"} / ${row?.org_name || row?.org_id || "-"}`;
  $("datafactoryScriptBody").innerHTML = `<div class="source-sql-loading">正在读取 ${escapeHtml(row?.child_job_name || "")} 的本地抽取脚本...</div>`;
}

function renderDatafactoryScript(row, data) {
  const sourceSql = String(data.source_sql || "");
  state.currentDatafactoryJobSourceSql = sourceSql;
  const targetTables = (data.target_tables || []).join(", ");
  $("datafactoryScriptTitle").textContent = data.child_job_name || row?.child_job_name || "DF作业抽取脚本";
  $("datafactoryScriptMeta").textContent = `${data.parent_job_name || row?.parent_job_name || "-"} / ${data.org_name || row?.org_name || data.org_id || row?.org_id || "-"}${targetTables ? ` / ${targetTables}` : ""}`;
  $("datafactoryScriptBody").innerHTML = sourceSql
    ? `<div class="source-sql-head">
        <strong>${escapeHtml(data.child_job_name || row?.child_job_name || "")} 抽取脚本</strong>
        <span>${escapeHtml(data.source || "")}</span>
      </div>
      <div class="script-block-shell source-script-block">
        <button class="ghost-button script-block-copy" type="button" data-copy-datafactory-job-source-sql>复制脚本</button>
        <pre class="source-sql-pre">${escapeHtml(sourceSql)}</pre>
      </div>`
    : `<div class="empty-cell">该 DF 子作业本地脚本为空</div>`;
}

async function openDatafactoryJobScript(row) {
  if (!row) return;
  openDatafactoryScriptModal();
  renderDatafactoryScriptLoading(row);
  try {
    const data = await api(datafactoryJobSourceSqlUrl(row));
    renderDatafactoryScript(row, data);
  } catch (error) {
    state.currentDatafactoryJobSourceSql = "";
    $("datafactoryScriptBody").innerHTML = `<div class="validation-summary fail"><strong>未找到抽取脚本</strong><span>${escapeHtml(error.message || error)}</span></div>`;
    toast(error.message || error, "error");
  }
}

async function copyDatafactoryJobSourceSqlScript() {
  await copyTextToClipboard(state.currentDatafactoryJobSourceSql, "DF作业抽取脚本已复制");
}

function odrJobsSearchText(row) {
  return [
    row.type,
    row.job_name,
    row.node_name,
    row.target_table,
    row.source_table,
    row.job_id,
    row.extract_script_fetched_at,
  ].map((value) => String(value || "").toLowerCase()).join(" ");
}

function filteredOdrJobs() {
  const keyword = String(state.odrJobsSearchQuery || "").trim().toLowerCase();
  const typeFilter = String(state.odrJobsTypeFilter || "").trim().toUpperCase();
  return state.odrJobs.filter((row) => {
    const typeMatches = !typeFilter || String(row.type || "").trim().toUpperCase() === typeFilter;
    const keywordMatches = !keyword || odrJobsSearchText(row).includes(keyword);
    return typeMatches && keywordMatches;
  });
}

function odrJobsPageCount(total = filteredOdrJobs().length) {
  return Math.max(1, Math.ceil(total / state.odrJobsPageSize));
}

function clampOdrJobsPage(total = filteredOdrJobs().length) {
  state.odrJobsPage = Math.max(1, Math.min(state.odrJobsPage, odrJobsPageCount(total)));
}

function pagedOdrJobs() {
  const rows = filteredOdrJobs();
  clampOdrJobsPage(rows.length);
  const start = (state.odrJobsPage - 1) * state.odrJobsPageSize;
  return rows.slice(start, start + state.odrJobsPageSize);
}

function renderOdrJobsPagination(total = filteredOdrJobs().length) {
  clampOdrJobsPage(total);
  const start = total ? (state.odrJobsPage - 1) * state.odrJobsPageSize + 1 : 0;
  const end = total ? Math.min(total, state.odrJobsPage * state.odrJobsPageSize) : 0;
  const pageSize = $("odrJobsPageSize");
  if (pageSize && pageSize.value !== String(state.odrJobsPageSize)) {
    pageSize.value = String(state.odrJobsPageSize);
  }
  if ($("odrJobsPageInfo")) {
    $("odrJobsPageInfo").textContent = total ? `第 ${start}-${end} 条 / 共 ${total} 条` : "共 0 条";
  }
  const pageNo = $("odrJobsPageNo");
  if (pageNo) pageNo.textContent = `${state.odrJobsPage} / ${odrJobsPageCount(total)}`;
  const prev = $("odrJobsPrevPage");
  const next = $("odrJobsNextPage");
  if (prev) prev.disabled = state.odrJobsPage <= 1;
  if (next) next.disabled = state.odrJobsPage >= odrJobsPageCount(total);
}

function setOdrJobsPage(page) {
  state.odrJobsPage = Number(page) || 1;
  renderOdrJobs();
}

function setOdrJobsPageSize(size) {
  state.odrJobsPageSize = Math.max(1, Number(size) || 50);
  state.odrJobsPage = 1;
  renderOdrJobs();
}

function odrJobTargetPayload(row) {
  return {
    type: row?.type || "",
    job_id: row?.job_id || "",
    job_name: row?.job_name || "",
    target_table: row?.target_table || "",
  };
}

function currentOdrPageTargets() {
  return pagedOdrJobs().map((row) => odrJobTargetPayload(row));
}

function renderOdrJobs(message = "") {
  const root = $("odrJobsRows");
  const countEl = $("odrJobsCount");
  if (!root || !countEl) return;
  if (message) {
    root.innerHTML = `<tr><td colspan="7" class="empty-cell">${escapeHtml(message)}</td></tr>`;
    countEl.textContent = "共 0 条";
    return;
  }

  const filteredRows = filteredOdrJobs();
  const rows = pagedOdrJobs();
  renderOdrJobsPagination(filteredRows.length);
  countEl.textContent = `共 ${state.odrJobs.length} 条${filteredRows.length === state.odrJobs.length ? "" : `，筛选 ${filteredRows.length} 条`}`;
  if (!state.odrJobs.length) {
    root.innerHTML = '<tr><td colspan="7" class="empty-cell">暂无 ODR 作业清单</td></tr>';
    return;
  }
  if (!rows.length) {
    root.innerHTML = '<tr><td colspan="7" class="empty-cell">没有匹配的 ODR 作业</td></tr>';
    return;
  }

  root.innerHTML = rows
    .map((row, index) => `
      <tr data-odr-row-index="${index}" title="双击查看已保存抽取脚本">
        <td><span class="odr-type-chip ${escapeHtml(String(row.type || "").toLowerCase())}">${escapeHtml(row.type || "")}</span></td>
        <td title="${escapeHtml(row.job_name || "")}">${escapeHtml(row.job_name || "")}</td>
        <td title="${escapeHtml(row.node_name || "")}">${escapeHtml(row.node_name || "")}</td>
        <td class="mono-cell" title="${escapeHtml(row.target_table || "")}">${escapeHtml(row.target_table || "")}</td>
        <td class="mono-cell" title="${escapeHtml(row.source_table || "")}">${escapeHtml(row.source_table || "")}</td>
        <td class="mono-cell">${escapeHtml(row.job_id || "")}</td>
        <td class="mono-cell">${escapeHtml(row.extract_script_fetched_at || "")}</td>
      </tr>`)
    .join("");
}

function renderOdrJobsLoading(message = "正在加载 ODR 作业清单...", countText = "加载中") {
  const root = $("odrJobsRows");
  const countEl = $("odrJobsCount");
  if (root) root.innerHTML = `<tr><td colspan="7" class="empty-cell">${escapeHtml(message)}</td></tr>`;
  if (countEl) countEl.textContent = countText;
}

function setOdrJobScriptProgressVisible(visible) {
  const panel = $("odrJobScriptProgress");
  if (!panel) return;
  panel.classList.toggle("ui-hidden", !visible);
}

function renderOdrJobScriptProgress(progress = {}, logs = "") {
  setOdrJobScriptProgressVisible(true);
  const percent = Math.max(0, Math.min(100, Number(progress.percent || 0)));
  const totals = progress.totals || {};
  const completed = Number(totals.completed_jobs || 0);
  const total = Number(totals.jobs || 0);
  const fetched = Number(totals.fetched_jobs || 0);
  const progressText = progress.current_step || "ODR 抽取脚本后台获取中";
  const summary = total ? `（${completed}/${total}，命中 ${fetched}）` : "";
  if ($("odrJobScriptProgressText")) $("odrJobScriptProgressText").textContent = `${progressText}${summary}`;
  if ($("odrJobScriptProgressPercent")) $("odrJobScriptProgressPercent").textContent = `${percent}%`;
  if ($("odrJobScriptProgressBar")) $("odrJobScriptProgressBar").style.width = `${percent}%`;
  if ($("odrJobScriptLogs")) {
    $("odrJobScriptLogs").textContent = logs || "";
    $("odrJobScriptLogs").scrollTop = $("odrJobScriptLogs").scrollHeight;
  }
}

async function loadOdrJobs(expectedGeneration = state.environmentGeneration, expectedKey = state.environments.active_profile) {
  renderOdrJobsLoading();
  const data = await api("/api/odr/jobs");
  if (expectedGeneration !== state.environmentGeneration || !responseMatchesEnvironment(data, expectedKey)) return;
  if (data.exists === false) {
    state.odrJobs = [];
    renderOdrJobs("未找到本地 ODR 作业清单缓存，请点击刷新并保存");
    return;
  }
  state.odrJobs = data.jobs || [];
  state.odrJobsPage = 1;
  renderOdrJobs();
}

async function refreshOdrJobs() {
  renderOdrJobsLoading();
  const data = await api("/api/odr/jobs/refresh", { method: "POST" });
  state.odrJobs = data.jobs || [];
  state.odrJobsPage = 1;
  renderOdrJobs();
  const suffix = data.warning ? "，已使用本地缓存兜底" : "";
  toast(`ODR 作业清单已刷新并保存，共 ${state.odrJobs.length} 条${suffix}`, data.warning ? "warning" : "success");
}

async function fetchOdrJobScripts(targets = null, missingOnly = false) {
  stopOdrJobScriptPolling();
  setOdrJobScriptProgressVisible(true);
  const targetCount = Array.isArray(targets) ? targets.length : 0;
  const targetSuffix = targetCount ? `（${targetCount} 个作业）` : "";
  const actionLabel = missingOnly ? "缺失脚本补齐" : "全量脚本获取";
  renderOdrJobScriptProgress({ status: "pending", percent: 0, current_step: `正在提交 ODR ${actionLabel}任务${targetSuffix}` }, "");
  renderOdrJobsLoading(`正在提交 ODR ${actionLabel}任务${targetSuffix}...`, "提交中");
  const body = { async: true };
  if (missingOnly) body.missing_only = true;
  if (Array.isArray(targets) && targets.length) body.targets = targets;
  const data = await api("/api/odr/jobs/extract-scripts", {
    method: "POST",
    body,
  });
  state.odrJobScriptRunId = data.run_id || "";
  if (!state.odrJobScriptRunId) {
    throw new Error("ODR 抽取脚本后台任务未返回 run_id");
  }
  renderOdrJobsLoading(`ODR ${actionLabel}中...`, "获取中");
  state.odrJobScriptPollTimer = setInterval(pollOdrJobScriptFetch, 1200);
  pollOdrJobScriptFetch();
  toast(`ODR ${actionLabel}任务已提交${targetSuffix}`, "success");
}

async function fetchOdrCurrentRowJobScripts() {
  const row = state.odrJobContextRow;
  hideContextMenu();
  if (!row) {
    toast("未选择 ODR 作业");
    return;
  }
  await fetchOdrJobScripts([odrJobTargetPayload(row)]);
}

async function fetchOdrCurrentPageJobScripts() {
  const targets = currentOdrPageTargets();
  hideContextMenu();
  if (!targets.length) {
    toast("当前页没有可获取的 ODR 作业");
    return;
  }
  await fetchOdrJobScripts(targets);
}

function stopOdrJobScriptPolling() {
  clearInterval(state.odrJobScriptPollTimer);
  state.odrJobScriptPollTimer = null;
}

async function pollOdrJobScriptFetch() {
  const runId = state.odrJobScriptRunId;
  if (!runId) return;
  try {
    const progress = await api(`/api/runs/${runId}/progress`);
    const logs = await api(`/api/runs/${runId}/logs`);
    renderOdrJobScriptProgress(progress, logs || "");
    const percent = Math.max(0, Math.min(100, Number(progress.percent || 0)));
    const totals = progress.totals || {};
    const jobText = totals.jobs
      ? `，作业 ${Number(totals.completed_jobs || 0)}/${Number(totals.jobs || 0)}，命中 ${Number(totals.fetched_jobs || 0)}`
      : "";
    renderOdrJobsLoading(`${progress.current_step || "ODR 抽取脚本后台获取中"}（${percent}%${jobText}）`, `${percent}%`);
    if (!["success", "failed", "cancelled"].includes(progress.status)) return;
    stopOdrJobScriptPolling();
    if (progress.status === "success") {
      const result = progress.result?.jobs ? progress.result : await api("/api/odr/jobs");
      state.odrJobs = result.jobs || [];
      renderOdrJobs();
      const fetchedCount = Number(result.fetched_job_count || totals.fetched_jobs || 0);
      const failedCount = Number(result.failed_job_count || 0);
      const suffix = failedCount ? `，${failedCount} 个作业未命中脚本` : "";
      toast(result.message || `ODR 抽取脚本已获取并保存，命中 ${fetchedCount} 个作业${suffix}`, failedCount ? "warning" : "success");
      state.odrJobScriptRunId = "";
      return;
    }
    const message = progress.error || progress.current_step || "ODR 抽取脚本获取失败";
    state.odrJobScriptRunId = "";
    // 失败/取消时也回读清单：已获取的脚本已增量落盘，不能显示成一条都没成功。
    await reloadOdrJobsAfterFailure();
    renderOdrJobs();
    toast(message, "error");
  } catch (error) {
    stopOdrJobScriptPolling();
    state.odrJobScriptRunId = "";
    await reloadOdrJobsAfterFailure();
    renderOdrJobs();
    toast(error.message || "ODR 抽取脚本获取失败", "error");
  }
}

async function reloadOdrJobsAfterFailure() {
  try {
    const result = await api("/api/odr/jobs");
    if (result && Array.isArray(result.jobs)) state.odrJobs = result.jobs;
  } catch (_error) {
    // 清单读取失败时保留原有列表，不覆盖用户当前看到的作业。
  }
}

function odrJobSourceSqlUrl(row) {
  const params = new URLSearchParams();
  for (const key of ["type", "job_id", "job_name", "target_table"]) {
    params.set(key, row?.[key] || "");
  }
  return `/api/odr/jobs/source-sql?${params.toString()}`;
}

function openOdrJobsModal() {
  closeFloatingMenus();
  closeLayerSqlModal();
  closeDatafactoryJobsModal();
  closeDatafactoryScriptModal();
  closeOdrScriptModal();
  closeIndicatorListModal();
  closeUpgradeNotesModal();
  closeUserManualModal();
  closeEnvironmentNameModal();
  $("modalBackdrop").classList.add("open");
  $("odrJobsModal").classList.add("open");
  loadOdrJobs().catch((error) => {
    renderOdrJobs(error.message || "ODR 作业清单加载失败");
    toast(error.message, "error");
  });
  setTimeout(() => $("odrJobsSearch")?.focus(), 0);
}

function closeOdrJobsModal() {
  closeOdrScriptModal();
  closeIndicatorListModal();
  $("odrJobsModal").classList.remove("open");
  $("modalBackdrop").classList.remove("open");
  state.odrJobContextRow = null;
  hideContextMenu();
}

function openOdrScriptModal() {
  $("modalBackdrop").classList.add("open");
  $("odrScriptModal").classList.add("open");
}

function closeOdrScriptModal() {
  $("odrScriptModal").classList.remove("open");
  state.currentOdrJobSourceSql = "";
}

function indicatorListApiPath() {
  const params = new URLSearchParams();
  params.set("keyword", state.indicatorListKeyword || "");
  if (state.indicatorListType) params.set("indicator_type", state.indicatorListType);
  if (state.indicatorListDrilldownFilter) params.set("drilldown_status", state.indicatorListDrilldownFilter);
  params.set("page", String(state.indicatorListPage));
  params.set("page_size", String(state.indicatorListPageSize));
  return `/api/indicator-list?${params.toString()}`;
}

function openIndicatorListModal() {
  closeFloatingMenus();
  closeLayerSqlModal();
  closeDatafactoryJobsModal();
  closeDatafactoryScriptModal();
  closeOdrScriptModal();
  closeOdrJobsModal();
  closeUpgradeNotesModal();
  closeUserManualModal();
  closeEnvironmentNameModal();
  $("modalBackdrop").classList.add("open");
  $("indicatorListModal").classList.add("open");
  state.indicatorListPage = 1;
  loadIndicatorList().catch((error) => {
    renderIndicatorListMessage(error.message || "指标清单加载失败");
    toast(error.message, "error");
  });
  setTimeout(() => $("indicatorListSearch")?.focus(), 0);
}

function closeIndicatorListModal() {
  $("indicatorListModal").classList.remove("open");
  if (!$("odrJobsModal")?.classList.contains("open")) {
    $("modalBackdrop").classList.remove("open");
  }
}

function indicatorStatusLabel(value) {
  const text = String(value ?? "").trim();
  if (text === "0") return "启用";
  if (text === "1") return "停用";
  return text || "-";
}

function renderIndicatorListMessage(message) {
  const root = $("indicatorListRows");
  if (root) root.innerHTML = `<tr><td colspan="7" class="empty-cell">${escapeHtml(message)}</td></tr>`;
  if ($("indicatorListCount")) $("indicatorListCount").textContent = "共 0 条";
  if ($("indicatorListPageInfo")) $("indicatorListPageInfo").textContent = "共 0 条";
  if ($("indicatorListPageNo")) $("indicatorListPageNo").textContent = "1 / 1";
  if ($("indicatorListPrevPage")) $("indicatorListPrevPage").disabled = true;
  if ($("indicatorListNextPage")) $("indicatorListNextPage").disabled = true;
}

function renderIndicatorList(data = {}) {
  const root = $("indicatorListRows");
  const rows = Array.isArray(data.rows) ? data.rows : [];
  const total = Number(data.total || 0);
  const filtered = Number(data.filtered || 0);
  const totalPages = Math.max(1, Number(data.total_pages || 1));
  state.indicatorListPage = Math.max(1, Number(data.page || 1));

  const meta = $("indicatorListMeta");
  if (meta) {
    if (data.fetched_at) {
      const system = data.system_label || data.system || "未标注系统";
      const host = data.host ? ` / ${data.host}` : "";
      meta.textContent = `${system}${host} · 获取于 ${data.fetched_at} · 共 ${total} 条`;
      const attempts = Array.isArray(data.attempts) ? data.attempts.filter(Boolean) : [];
      if (attempts.length) {
        meta.textContent += ` · 已尝试：${attempts.join("；")}`;
        meta.title = attempts.join("\n");
      } else {
        meta.title = "";
      }
    } else {
      meta.textContent = "从平台指标定义库获取；未取用时请点击“从平台刷新”";
      meta.title = "";
    }
  }
  if ($("indicatorListCount")) {
    $("indicatorListCount").textContent = `共 ${total} 条${filtered === total ? "" : `，匹配 ${filtered} 条`}`;
  }
  const pageSizeSelect = $("indicatorListPageSize");
  if (pageSizeSelect && pageSizeSelect.value !== String(state.indicatorListPageSize)) {
    pageSizeSelect.value = String(state.indicatorListPageSize);
  }
  const typeFilterSelect = $("indicatorListTypeFilter");
  if (typeFilterSelect && typeFilterSelect.value !== String(state.indicatorListType || "")) {
    typeFilterSelect.value = String(state.indicatorListType || "");
  }
  const drilldownFilterSelect = $("indicatorListDrilldownFilter");
  if (drilldownFilterSelect && drilldownFilterSelect.value !== String(state.indicatorListDrilldownFilter || "")) {
    drilldownFilterSelect.value = String(state.indicatorListDrilldownFilter || "");
  }
  const start = filtered ? (state.indicatorListPage - 1) * state.indicatorListPageSize + 1 : 0;
  const end = filtered ? Math.min(filtered, state.indicatorListPage * state.indicatorListPageSize) : 0;
  if ($("indicatorListPageInfo")) {
    $("indicatorListPageInfo").textContent = filtered ? `第 ${start}-${end} 条 / 共 ${filtered} 条` : "共 0 条";
  }
  if ($("indicatorListPageNo")) $("indicatorListPageNo").textContent = `${state.indicatorListPage} / ${totalPages}`;
  if ($("indicatorListPrevPage")) $("indicatorListPrevPage").disabled = state.indicatorListPage <= 1;
  if ($("indicatorListNextPage")) $("indicatorListNextPage").disabled = state.indicatorListPage >= totalPages;

  if (!root) return;
  if (!total) {
    root.innerHTML = '<tr><td colspan="7" class="empty-cell">当前环境还没有指标清单缓存，请点击“从平台刷新”</td></tr>';
    return;
  }
  if (!rows.length) {
    root.innerHTML = '<tr><td colspan="7" class="empty-cell">没有匹配的指标</td></tr>';
    return;
  }
  root.innerHTML = rows
    .map((row) => `
      <tr data-indicator-id="${escapeHtml(row.indicatorId || "")}" data-indicator-type="${escapeHtml(row.indicatorTypeLabel || "")}">
        <td class="mono-cell" title="${escapeHtml(row.indicatorId || "")}">${escapeHtml(row.indicatorId || "")}</td>
        <td title="${escapeHtml(row.indicatorName || "")}">${escapeHtml(row.indicatorName || row.indicatorDisplayName || "")}</td>
        <td>${escapeHtml(row.businessDomainName || "")}</td>
        <td>${escapeHtml(row.indicatorTypeLabel || "")}</td>
        <td class="drilldown-status-cell">${drilldownStatusText(row)}</td>
        <td>${escapeHtml(indicatorStatusLabel(row.indicatorStatus))}</td>
        <td class="mono-cell">${escapeHtml(row.updateTime || "")}</td>
      </tr>`)
    .join("");
  refreshIndicatorDrilldownStatus(rows);
}

function isCompositeIndicator(row) {
  return String(row.indicatorTypeLabel || "").trim() === "复合";
}

function drilldownStatusText(row) {
  if (isCompositeIndicator(row)) return "-";
  const id = String(row.indicatorId || "");
  const platform = state.indicatorDrilldownPlatform?.[id];
  if (platform === true) return "已维护";
  if (platform === false) return "未维护";
  return row.drilldownMaintained ? "已维护" : "未维护";
}

async function refreshIndicatorDrilldownStatus(rows) {
  // 复合指标不维护下钻明细，不发起平台状态查询。
  const ids = (rows || [])
    .filter((row) => !isCompositeIndicator(row))
    .map((row) => String(row.indicatorId || ""))
    .filter(Boolean);
  if (!ids.length) return;
  const pending = ids.filter((id) => !(id in (state.indicatorDrilldownPlatform || {})));
  if (!pending.length) return;
  try {
    const data = await api(`/api/indicator-list/drilldown-status?ids=${encodeURIComponent(pending.join(","))}`);
    if (!data || typeof data !== "object") return;
    state.indicatorDrilldownPlatform = { ...(state.indicatorDrilldownPlatform || {}), ...data };
    const root = $("indicatorListRows");
    if (!root) return;
    for (const tr of root.querySelectorAll("tr[data-indicator-id]")) {
      const id = tr.dataset.indicatorId;
      if (!(id in data)) continue;
      const cell = tr.querySelector(".drilldown-status-cell");
      if (cell) cell.textContent = data[id] ? "已维护" : "未维护";
    }
  } catch {
    /* 平台状态查询失败时保留本地扫描结果 */
  }
}

async function loadIndicatorList() {
  renderIndicatorListMessage("正在加载指标清单...");
  const data = await api(indicatorListApiPath());
  renderIndicatorList(data);
}

async function refreshIndicatorList() {
  const button = $("refreshIndicatorList");
  if (button) {
    button.disabled = true;
    button.textContent = "获取中...";
  }
  renderIndicatorListMessage("正在从平台获取指标清单，全量数据可能需要几十秒...");
  try {
    const data = await api("/api/indicator-list/refresh", { method: "POST" });
    state.indicatorListPage = 1;
    await loadIndicatorList();
    toast(`指标清单已更新：${data.system_label || data.system || "平台"}，共 ${data.count || 0} 条`, "success");
  } catch (error) {
    renderIndicatorListMessage(error.message || "指标清单获取失败");
    toast(error.message || "指标清单获取失败", "error");
  } finally {
    if (button) {
      button.disabled = false;
      button.textContent = "从平台刷新";
    }
  }
}

function setIndicatorListPage(page) {
  state.indicatorListPage = Math.max(1, Number(page) || 1);
  loadIndicatorList().catch((error) => toast(error.message, "error"));
}

function setIndicatorListPageSize(size) {
  state.indicatorListPageSize = Math.max(1, Number(size) || 50);
  state.indicatorListPage = 1;
  loadIndicatorList().catch((error) => toast(error.message, "error"));
}

function indicatorListPageCodes() {
  const root = $("indicatorListRows");
  if (!root) return [];
  // 复合指标不维护下钻明细，批量操作直接排除。
  return Array.from(root.querySelectorAll("tr[data-indicator-id]"))
    .filter((tr) => String(tr.dataset.indicatorType || "").trim() !== "复合")
    .map((tr) => tr.dataset.indicatorId)
    .filter(Boolean);
}

function submitIndicatorListDrilldown(codes, mode) {
  const action = mode === "update" ? "更新" : "生成";
  const unique = Array.from(new Set((codes || []).filter(Boolean)));
  if (!unique.length) {
    toast("没有可处理的指标", "error");
    return;
  }
  toast(`已提交${action}任务：${unique.length} 个指标，请关注右侧进度`);
  api("/api/indicator-list/drilldown", { method: "POST", body: { codes: unique, mode } })
    .then((data) => {
      state.indicatorListDrilldownCodes = unique;
      state.runId = data.run_id;
      setRunProgressMode("quality_drilldown");
      setProgress({
        status: "running",
        percent: 1,
        current_step: `已提交 ${Number(data.total || 0)} 个指标的下钻明细 SQL ${action}任务`,
      });
      $("logsTab").textContent = "等待任务开始";
      startPolling();
      if (Number(data.skipped || 0)) {
        toast(`${data.skipped} 个指标未在画布中找到，将尝试独立生成 DWS SQL（结果见进度日志）`, "error");
      }
    })
    .catch((error) => toast(error.message || `下钻明细 SQL ${action}任务提交失败`, "error"));
}

function renderOdrScriptLoading(row) {
  $("odrScriptTitle").textContent = row ? `${row.type} / ${row.target_table}` : "ODR作业抽取脚本";
  $("odrScriptMeta").textContent = row ? `${row.job_name || "-"} / 来源表 ${row.source_table || "-"}` : "双击 ODR 作业清单行查看本地已保存脚本";
  $("odrScriptBody").innerHTML = `<div class="source-sql-loading">正在读取 ${escapeHtml(row?.target_table || row?.job_name || "")} 的本地抽取脚本...</div>`;
}

function renderOdrScript(row, data) {
  const sourceSql = String(data.source_sql || "");
  state.currentOdrJobSourceSql = sourceSql;
  $("odrScriptTitle").textContent = `${data.type || row?.type || ""} / ${data.target_table || row?.target_table || ""}`;
  $("odrScriptMeta").textContent = `${data.job_name || row?.job_name || "-"} / 来源表 ${data.source_table || row?.source_table || "-"}`;
  $("odrScriptBody").innerHTML = state.currentOdrJobSourceSql
    ? `<div class="source-sql-head">
        <strong>${escapeHtml(data.type || row?.type || "")} ${escapeHtml(data.target_table || row?.target_table || "")} 抽取脚本</strong>
        <span>${escapeHtml(data.source || data.job_id || row?.job_id || "")}</span>
      </div>
      <div class="script-block-shell source-script-block">
        <button class="ghost-button script-block-copy" type="button" data-copy-odr-job-source-sql>复制脚本</button>
        <pre class="source-sql-pre">${escapeHtml(state.currentOdrJobSourceSql)}</pre>
      </div>`
    : `<div class="validation-summary fail"><strong>未找到抽取脚本</strong><span>未找到该 ODR 作业已保存抽取脚本，请先点击“重新获取全部脚本”或“补齐缺失脚本”。</span></div>`;
}

async function openOdrJobScript(row) {
  if (!row) return;
  openOdrScriptModal();
  renderOdrScriptLoading(row);
  try {
    const data = await api(odrJobSourceSqlUrl(row));
    renderOdrScript(row, data);
  } catch (error) {
    state.currentOdrJobSourceSql = "";
    $("odrScriptBody").innerHTML = `<div class="validation-summary fail"><strong>未找到抽取脚本</strong><span>${escapeHtml(error.message || error)}</span></div>`;
    toast(error.message || error, "error");
  }
}

async function copyOdrJobSourceSqlScript() {
  await copyTextToClipboard(state.currentOdrJobSourceSql, "ODR作业抽取脚本已复制");
}

function normalizeCanvasRows(rawRows, drilldownStatusMap = {}) {
  const rows = [];
  const seen = new Set();
  for (const row of rawRows || []) {
    const code = String(row["原子指标代码"] || row["关联画布配置指标代码"] || "").trim();
    if (!code || seen.has(code)) continue;
    seen.add(code);
    const layerErrors = Object.fromEntries(LAYER_KEYS.map((layer) => [layer, extractLayerGenerationError(row, layer)]));
    const layerMissing = Object.fromEntries(
      LAYER_KEYS.map((layer) => [layer, isLayerMissingInDetail(row, layer, layerErrors[layer])])
    );
    const layerUpstreamUntraceable = upstreamUntraceableLayers(layerErrors);
    const initialResults = Object.fromEntries(
      LAYER_KEYS.map((layer) => [layer, initialLayerResultText(row, layer, layerErrors[layer], layerUpstreamUntraceable[layer])])
    );
    rows.push({
      code,
      name: String(row["原子指标名称"] || row["关联画布配置指标名称"] || "").trim(),
      configCode: String(row["关联画布配置指标代码"] || "").trim(),
      configName: String(row["关联画布配置指标名称"] || "").trim(),
      indicatorType: String(row["指标类型"] || "").trim(),
      factTable: String(row["事实表"] || "").trim(),
      metricColumn: String(row["度量值"] || "").trim(),
      supplemental: isSupplementalIndicator(row),
      ads: initialResults.ads,
      dws: initialResults.dws,
      hdw: initialResults.hdw,
      ods: initialResults.ods,
      initialResults,
      zeroReasons: {},
      layerEmptyValues: {},
      layerErrors,
      layerMissing,
      initialLayerMissing: { ...layerMissing },
      layerUpstreamUntraceable,
      layerSql: Object.fromEntries(LAYER_KEYS.map((layer) => [layer, extractLayerSql(row, layer)])),
      layerStatus: Object.fromEntries(
        LAYER_KEYS.map((layer) => [layer, String(row[LAYER_STATUS_COLUMNS[layer]] || "").trim()])
      ),
      drilldown: normalizeDrilldownState((drilldownStatusMap || {})[code]),
    });
  }
  return rows;
}

function normalizeDrilldownState(state) {
  const source = state || {};
  const status = Object.prototype.hasOwnProperty.call(DRILLDOWN_STATUS_LABELS, source.status) ? source.status : "not_generated";
  return {
    status,
    status_label: String(source.status_label || DRILLDOWN_STATUS_LABELS[status]),
    generated_at: String(source.generated_at || ""),
    saved_at: String(source.saved_at || ""),
    fact_table: String(source.fact_table || ""),
  };
}

function drilldownOf(row) {
  return normalizeDrilldownState(row && row.drilldown);
}

function formatDrilldownTime(value) {
  const text = String(value || "").replace("T", " ");
  const match = text.match(/^\d{4}-(\d{2}-\d{2}) (\d{2}:\d{2})/);
  return match ? `${match[1]} ${match[2]}` : text;
}

function renderDrilldownSqlCell(row) {
  const drilldown = drilldownOf(row);
  const label = DRILLDOWN_STATUS_LABELS[drilldown.status];
  const chipClass = DRILLDOWN_STATUS_CLASSES[drilldown.status] || "neutral";
  const time = drilldown.status === "saved" ? drilldown.saved_at : drilldown.generated_at;
  const timeHtml = time ? `<small class="drilldown-time">${escapeHtml(formatDrilldownTime(time))}</small>` : "";
  return `<span class="status-chip ${chipClass}">${escapeHtml(label)}</span>${timeHtml}`;
}

function filterSupplementalIndicators(rows) {
  return (rows || []).filter((row) => {
    return !row.supplemental;
  });
}

function rememberCanvasIndicatorDirectory(rows) {
  const names = new Map();
  const supplementalCodes = new Set();
  for (const row of rows || []) {
    if (!row.code) continue;
    if (row.name) names.set(row.code, row.name);
    if (row.supplemental) supplementalCodes.add(row.code);
  }
  state.canvasIndicatorNames = names;
  state.canvasSupplementalCodes = supplementalCodes;
}

function resetCanvasIndicatorDirectory() {
  state.canvasIndicatorNames = new Map();
  state.canvasSupplementalCodes = new Set();
}

// 问题视图的数据来自 Case/Issue 索引，包含被矩阵过滤掉的补录指标；
// 名称要按“当前画布全部指标”解析，不能只看矩阵行。
function indicatorNameByCode() {
  const names = new Map(state.canvasIndicatorNames || []);
  for (const row of state.canvasRows || []) {
    if (row.code && row.name && !names.has(row.code)) names.set(row.code, row.name);
  }
  return names;
}

function extractLayerSql(row, layer) {
  return String(row[LAYER_SQL_COLUMNS[layer]] || "").trim();
}

function extractLayerGenerationError(row, layer) {
  const text = String(row["错误信息"] || "").trim();
  if (!text) return "";
  const layerName = String(layer || "").toUpperCase();
  const layerNames = LAYER_KEYS.map((item) => item.toUpperCase()).join("|");
  const pattern = new RegExp(
    `(?:^|[;；]\\s*)${layerName}\\s*[:：]\\s*([\\s\\S]*?)(?=\\s*[;；]\\s*(?:${layerNames})\\s*[:：]|$)`,
    "i"
  );
  const match = text.match(pattern);
  return match ? match[1].trim() : "";
}

function isLayerMissingInDetail(row, layer, layerError = "") {
  const status = String(row[LAYER_STATUS_COLUMNS[layer]] || "").trim();
  return status === "未生成" || isNoGenerationSkipText(status) || (!extractLayerSql(row, layer) && Boolean(layerError));
}

function isUntraceableLayerError(error = "") {
  return String(error || "").includes("不可追溯");
}

function isConstantNoGenerationText(value = "") {
  return normalizedNoGenerationText(value).includes("常量指标，无需生成");
}

function isIntermediateLibraryNoGenerationText(value = "") {
  const text = normalizedNoGenerationText(value);
  return text.includes("中间库") && text.includes("不生成");
}

function isUntraceableHdwSourceNoGenerationText(value = "") {
  return normalizedNoGenerationText(value).includes("HDW源字段不可追溯，ODS层不生成");
}

function isUnavailableOdsSourceNoGenerationText(value = "") {
  return normalizedNoGenerationText(value).includes("ODS源表测试库不可用，ODS层不生成");
}

function untraceableHdwSourceNoGenerationText(value = "") {
  const baseText = "HDW源字段不可追溯，ODS层不生成";
  const normalized = normalizedNoGenerationText(value);
  const start = normalized.indexOf(baseText);
  if (start < 0) return "";
  return `${baseText}${normalized.slice(start + baseText.length)}`;
}

function unavailableOdsSourceNoGenerationText(value = "") {
  const baseText = "ODS源表测试库不可用，ODS层不生成";
  const normalized = normalizedNoGenerationText(value);
  const start = normalized.indexOf(baseText);
  if (start < 0) return "";
  return `${baseText}${normalized.slice(start + baseText.length)}`;
}

function normalizedNoGenerationText(value = "") {
  return String(value || "").replace(/\s+/g, "");
}

function noGenerationSkipText(value = "") {
  const text = String(value || "");
  if (isConstantNoGenerationText(text)) return "常量指标，无需生成";
  if (isIntermediateLibraryNoGenerationText(text)) return "中间库、不生成";
  if (isUntraceableHdwSourceNoGenerationText(text)) return untraceableHdwSourceNoGenerationText(text);
  if (isUnavailableOdsSourceNoGenerationText(text)) return unavailableOdsSourceNoGenerationText(text);
  return "";
}

function isNoGenerationSkipText(value = "") {
  return Boolean(noGenerationSkipText(value));
}

function upstreamUntraceableLayers(layerErrors = {}) {
  const result = {};
  let inherited = false;
  for (const layer of LAYER_KEYS) {
    result[layer] = inherited;
    if (isUntraceableLayerError(layerErrors[layer])) {
      inherited = true;
    }
  }
  return result;
}

function initialLayerResultText(row, layer, layerError = "", upstreamUntraceable = false) {
  if (!isLayerMissingInDetail(row, layer, layerError)) return "";
  const hasLayerError = Boolean(String(layerError || "").trim());
  const status = String(row[LAYER_STATUS_COLUMNS[layer]] || "").trim();
  const skipText = noGenerationSkipText(status) || noGenerationSkipText(layerError);
  if (skipText) return skipText;
  if (upstreamUntraceable) return "不可追溯";
  return hasLayerError ? notGeneratedLayerText(layerError) : "脚本没有生成";
}

function isSupplementalIndicator(row) {
  const value = String(
    row["原子指标是否补录类"] || row["是否补录类"] || row["是否补录"] || row["补录指标"] || ""
  ).trim().toLowerCase();
  return ["是", "true", "1", "y", "yes"].includes(value);
}

function renderIndicatorName(row) {
  const tag = row.supplemental ? ' <span class="supplemental-tag">【补录指标】</span>' : "";
  return `${escapeHtml(row.name)}${tag}`;
}

function layerResultText(row, fallbackError = "") {
  if (!row) return "";
  const status = String(row.status || "");
  if (status === "success") return String(row.result_value ?? "");
  if (status === "not_generated") return notGeneratedLayerText(resultErrorForDisplay(row, fallbackError));
  if (status === "skipped") return "已跳过";
  return `失败：${row.error || status || "执行失败"}`;
}

function resultErrorForDisplay(result, fallbackError = "") {
  const error = String(result?.error || "").trim();
  if (result.error === "未生成该层 SQL" && fallbackError) return fallbackError;
  return error || fallbackError;
}

function notGeneratedLayerText(error = "") {
  const text = String(error || "").trim();
  if (!text || text === "未生成该层 SQL") return "脚本没有生成";
  const skipText = noGenerationSkipText(text);
  if (skipText) return skipText;
  const detailedUntraceable = text.match(/[A-Z]+层时间字段[^;；。]*给的是[^;；。]*，[A-Z]+层不可追溯。?/i);
  if (detailedUntraceable) return detailedUntraceable[0];
  if (text.includes("不可追溯")) return "不可追溯";
  return `脚本未生成：${text}`;
}

function layerZeroReason(row) {
  if (!row || String(row.status || "") !== "success") return "";
  const reason = String(row.zero_reason || "").trim();
  if (!reason) return "";
  const metricColumn = String(row.zero_diagnostics?.metric_column || "").trim();
  if (metricColumn && reason.includes("指标值字段计算结果为0")) {
    return `指标值字段（${metricColumn}）计算结果为0`;
  }
  return reason.replace("当前层SQL执行成功，", "");
}

function isSuccessfulEmptyLayerResult(row) {
  return String(row?.status || "") === "success" && !String(row?.result_value ?? "").trim();
}

function displayLayerResultValue(value, isEmptyValue = false) {
  return isEmptyValue ? "空值" : String(value ?? "");
}

function numericCount(value) {
  const number = Number(value);
  return Number.isFinite(number) ? number : 0;
}

function layerKey(layer) {
  return String(layer || "").trim().toLowerCase();
}

function targetLayersForDifferenceDiagnosis(diagnosis) {
  const leftLayer = layerKey(diagnosis.left_layer);
  const rightLayer = layerKey(diagnosis.right_layer);
  const dwsOnlyCount = numericCount(diagnosis.dws_only_count);
  const hdwOnlyCount = numericCount(diagnosis.hdw_only_count);
  const targets = [];
  if (diagnosis.pair === "DWS-HDW") {
    if (dwsOnlyCount > 0) targets.push("dws");
    if (hdwOnlyCount > 0) targets.push("hdw");
  }
  if (!targets.length && leftLayer && rightLayer) {
    targets.push(leftLayer, rightLayer);
  }
  return Array.from(new Set(targets.filter((layer) => LAYER_KEYS.includes(layer))));
}

function layerDiagnosisText(diagnosis, layer) {
  const summary = layerSpecificDiagnosisSummary(diagnosis, layer);
  if (!summary) return "";
  const layerName = String(layer || "").toUpperCase();
  if (diagnosis.pair === "DWS-HDW" && layer === "dws" && numericCount(diagnosis.dws_only_count) > 0) {
    return `${layerName}层疑似多取数：${summary}`;
  }
  if (diagnosis.pair === "DWS-HDW" && layer === "hdw" && numericCount(diagnosis.hdw_only_count) > 0) {
    return `${layerName}层疑似多取数：${summary}`;
  }
  return `${layerName}层差异诊断：${summary}`;
}

function layerSpecificDiagnosisSummary(diagnosis, layer) {
  if (diagnosis.pair !== "DWS-HDW") {
    return compactDifferenceDiagnosisSummary(diagnosis);
  }
  const parts = [];
  const summaryParts = compactDifferenceDiagnosisSummary(diagnosis).split("；").filter(Boolean);
  if (layer === "dws" && numericCount(diagnosis.dws_only_count) > 0) {
    parts.push(`DWS 比 HDW 多 ${numericCount(diagnosis.dws_only_count)} 条`);
    parts.push(...summaryParts.filter((part) => /DWS-only/i.test(part)));
  }
  if (layer === "hdw" && numericCount(diagnosis.hdw_only_count) > 0) {
    parts.push(`HDW 比 DWS 多 ${numericCount(diagnosis.hdw_only_count)} 条`);
    parts.push(...summaryParts.filter((part) => /HDW-only/i.test(part)));
  }
  parts.push(...summaryParts.filter((part) => part.includes("明细 key 超过")));
  return Array.from(new Set(parts)).join("；");
}

function compactDifferenceDiagnosisSummary(diagnosis) {
  const summary = String(diagnosis.summary || "").trim();
  if (!summary) return "";
  return summary
    .split(/[;；]/)
    .map((part) => part.trim())
    .filter((part) => part && !/比\s*(?:DWS|HDW)\s*多\s*0\s*条/.test(part))
    .join("；");
}

function addLayerDiagnosis(groupedRow, layer, text) {
  const value = String(text || "").trim();
  if (!value || !LAYER_KEYS.includes(layer)) return;
  groupedRow.layerDiagnoses = groupedRow.layerDiagnoses || {};
  groupedRow.layerDiagnoses[layer] = groupedRow.layerDiagnoses[layer] || [];
  if (!groupedRow.layerDiagnoses[layer].includes(value)) {
    groupedRow.layerDiagnoses[layer].push(value);
  }
}

function addDifferenceDiagnosis(groupedRow, diagnosis) {
  for (const layer of targetLayersForDifferenceDiagnosis(diagnosis || {})) {
    addLayerDiagnosis(groupedRow, layer, layerDiagnosisText(diagnosis, layer));
  }
}

function applyLayerResults(rows, layerResults, consistencyResults = []) {
  const grouped = {};
  for (const result of layerResults || []) {
    const code = String(result.indicator_code || "");
    const layer = String(result.layer || "").toLowerCase();
    if (!code || !["ads", "dws", "hdw", "ods"].includes(layer)) continue;
    grouped[code] = grouped[code] || {};
    grouped[code][layer] = result;
    grouped[code].zeroReasons = grouped[code].zeroReasons || {};
    grouped[code].zeroReasons[layer] = layerZeroReason(result);
    grouped[code].layerEmptyValues = grouped[code].layerEmptyValues || {};
    grouped[code].layerEmptyValues[layer] = isSuccessfulEmptyLayerResult(result);
    grouped[code].layerMissing = grouped[code].layerMissing || {};
    grouped[code].layerMissing[layer] = String(result.status || "") === "not_generated";
    for (const diagnosis of result.difference_diagnostics || []) {
      addDifferenceDiagnosis(grouped[code], diagnosis);
    }
  }
  for (const result of consistencyResults || []) {
    const code = String(result.indicator_code || "");
    if (!code) continue;
    grouped[code] = grouped[code] || {};
    for (const diagnosis of result.difference_diagnostics || []) {
      addDifferenceDiagnosis(grouped[code], diagnosis);
    }
  }
  return rows.map((row) => {
    const groupedData = grouped[row.code] || {};
    const layerErrors = row.layerErrors || {};
    const layerUpstreamUntraceable = row.layerUpstreamUntraceable || {};
    const layerData = {};
    for (const layer of LAYER_KEYS) {
      const result = groupedData[layer];
      if (result) {
        layerData[layer] =
          layerUpstreamUntraceable[layer] && String(result.status || "") === "not_generated"
            ? "不可追溯"
            : layerResultText(result, layerErrors[layer]);
      }
    }
    const merged = {
      ...row,
      ...layerData,
      zeroReasons: { ...(row.zeroReasons || {}), ...(groupedData.zeroReasons || {}) },
      layerEmptyValues: { ...(row.layerEmptyValues || {}), ...(groupedData.layerEmptyValues || {}) },
      layerMissing: { ...(row.layerMissing || {}), ...(groupedData.layerMissing || {}) },
      layerDiagnoses: {
        ...(row.layerDiagnoses || {}),
        ...Object.fromEntries(
          Object.entries(groupedData.layerDiagnoses || {}).map(([layer, values]) => [layer, (values || []).join("；")])
        ),
      },
      layerSql: { ...(row.layerSql || {}) },
    };
    return row.supplemental
      ? { ...merged, ads: "-", dws: "-", hdw: "-", ods: "-", zeroReasons: {}, layerEmptyValues: {}, layerMissing: {}, layerDiagnoses: {} }
      : merged;
  });
}

function comparableLayerValue(value) {
  const text = String(value ?? "").trim();
  if (!text || text.startsWith("失败：") || isLayerScriptMissing(text) || text === "已跳过" || isNoGenerationSkipText(text)) return "";
  if (/^[+-]?\d+(\.\d+)?$/.test(text)) return `num:${Number(text)}`;
  return `text:${text}`;
}

function isLayerScriptMissing(value) {
  const text = String(value ?? "").trim();
  return text === "脚本没有生成" || text === "未生成" || text.startsWith("脚本未生成：") || text.includes("不可追溯");
}

function isFourLayerConsistent(row) {
  if (row.supplemental) return false;
  const values = [row.ads, row.dws, row.hdw, row.ods].map(comparableLayerValue);
  return values.every(Boolean) && values.every((value) => value === values[0]);
}

function adjacentLayerMismatchClasses(row) {
  if (row.supplemental) return {};
  const layers = ["ads", "dws", "hdw", "ods"];
  const values = Object.fromEntries(layers.map((layer) => [layer, comparableLayerValue(row[layer])]));
  const mismatches = {};
  for (let index = 0; index < layers.length - 1; index += 1) {
    const left = layers[index];
    const right = layers[index + 1];
    if (values[left] && values[right] && values[left] !== values[right]) {
      mismatches[left] = true;
      mismatches[right] = true;
    }
  }
  return mismatches;
}

function isUntraceableLayerCell(row, layer) {
  const value = String(row?.[layer] ?? "");
  const layerError = String((row?.layerErrors || {})[layer] || "");
  const upstreamUntraceable = Boolean((row?.layerUpstreamUntraceable || {})[layer]);
  return value.includes("不可追溯") || isUntraceableLayerError(layerError) || upstreamUntraceable;
}

function isConstantSkipLayerCell(row, layer) {
  const value = String(row?.[layer] ?? "");
  const layerError = String((row?.layerErrors || {})[layer] || "");
  return isNoGenerationSkipText(value) || isNoGenerationSkipText(layerError);
}

function resultCellClass(row, layer, mismatches) {
  const missing = isLayerScriptMissing(row[layer]) || Boolean((row.layerMissing || {})[layer]);
  const untraceable = isUntraceableLayerCell(row, layer);
  const constantSkip = isConstantSkipLayerCell(row, layer);
  const missingNeedsWarning = missing && !untraceable && !constantSkip;
  return `result-cell${mismatches[layer] ? " mismatch-cell" : ""}${missingNeedsWarning ? " script-missing-cell" : ""}${untraceable ? " untraceable-cell" : ""}${constantSkip ? " constant-skip-cell" : ""}`;
}

function layerResultReason(row, layer) {
  const value = row[layer] ?? "";
  const reason = (row.zeroReasons || {})[layer] || "";
  if (!reason) return "";
  const comparableValue = comparableLayerValue(value);
  return comparableValue === "num:0" || !String(value ?? "").trim() ? reason : "";
}

function renderLayerResultCell(row, layer) {
  const value = row[layer] ?? "";
  const displayValue = displayLayerResultValue(value, Boolean((row.layerEmptyValues || {})[layer]));
  const reason = layerResultReason(row, layer);
  const reasonHtml = reason ? `<small class="zero-reason">${escapeHtml(reason)}</small>` : "";
  const diagnosis = String((row.layerDiagnoses || {})[layer] || "").trim();
  const diagnosisHtml = diagnosis ? `<small class="difference-diagnosis-cell">${escapeHtml(diagnosis)}</small>` : "";
  return `${escapeHtml(displayValue)}${reasonHtml}${diagnosisHtml}`;
}

function indicatorSearchTokens(query) {
  return String(query || "")
    .trim()
    .toLowerCase()
    .split(/\s+/)
    .filter(Boolean);
}

function indicatorRowSearchText(row) {
  const values = [row.code, row.name, row.ads, row.dws, row.hdw, row.ods];
  for (const layer of LAYER_KEYS) {
    values.push((row.zeroReasons || {})[layer], (row.layerErrors || {})[layer], (row.layerDiagnoses || {})[layer]);
  }
  return values.join(" ").toLowerCase();
}

function filterIndicatorRows(rows) {
  const tokens = indicatorSearchTokens(state.indicatorSearchQuery);
  if (!tokens.length) return rows;
  return rows.filter((row) => {
    const text = indicatorRowSearchText(row);
    return tokens.every((token) => text.includes(token));
  });
}

function indicatorPageCount(total) {
  return Math.max(1, Math.ceil(total / state.pageSize));
}

function clampIndicatorPage(total) {
  const pages = indicatorPageCount(total);
  state.currentPage = Math.max(1, Math.min(state.currentPage, pages));
}

function renderPagination(total) {
  clampIndicatorPage(total);
  const pages = indicatorPageCount(total);
  const start = total ? (state.currentPage - 1) * state.pageSize + 1 : 0;
  const end = total ? Math.min(total, state.currentPage * state.pageSize) : 0;
  const pageSize = $("indicatorPageSize");
  if (pageSize && pageSize.value !== String(state.pageSize)) {
    pageSize.value = String(state.pageSize);
  }
  $("indicatorPageInfo").textContent = total ? `第 ${start}-${end} 条 / 共 ${total} 条` : "共 0 条";
  $("indicatorPageNo").textContent = `${state.currentPage} / ${pages}`;
  $("prevIndicatorPage").disabled = !total || state.currentPage <= 1;
  $("nextIndicatorPage").disabled = !total || state.currentPage >= pages;
}

function setIndicatorPage(page) {
  state.currentPage = Number(page) || 1;
  renderCanvasRows(state.canvasRows);
}

function setIndicatorPageSize(size) {
  const nextSize = Number(size) || 20;
  state.pageSize = Math.max(1, nextSize);
  state.currentPage = 1;
  renderCanvasRows(state.canvasRows);
}

function setIndicatorSearchQuery(query) {
  state.indicatorSearchQuery = query || "";
  state.currentPage = 1;
  renderCanvasRows(state.canvasRows);
}

function classifyCanvasIssue(error = "") {
  const text = String(error || "");
  if (/NOW\(\)|不可追溯|CURRENT_DATE/i.test(text)) {
    return {
      key: "time",
      label: "时间字段不可追溯",
      advice: "把 SNAPSHOT_AT / TIME_KEY 改成业务时间字段（如 VISIT_TIME、DISCHARGE_AT），不要使用 NOW() 或 CURRENT_DATE；修改上游 source_sql 后重新生成。",
    };
  }
  if (/DIM_/i.test(text)) {
    return {
      key: "dim",
      label: "引用 DIM_* 维表",
      advice: "生成器不允许在四层脚本中直接引用 DIM_* 维表；请先在 DWS/HDW 中完成维表关联，或在 source_sql 中改用可追溯的字段。",
    };
  }
  if (/无法继续反推|上游.{0,8}未生成|上一层.{0,8}未生成|层 SQL 未生成/i.test(text)) {
    return {
      key: "upstream",
      label: "上游未生成",
      advice: "先修复上游层（ADS → DWS → HDW → ODS 的顺序）的脚本或 source_sql，再重新生成本层；直接重生成下游不会成功。",
    };
  }
  if (/source_sql/i.test(text)) {
    return {
      key: "source",
      label: "缺少 source_sql",
      advice: "刷新 ODR/DF 作业并补取该表的 source_sql，确认覆盖后再重新生成。",
    };
  }
  if (/静态校验失败/.test(text)) {
    return {
      key: "static",
      label: "静态校验失败",
      advice: "按错误提示补齐派生表输出字段/别名可见性，检查 ODS 契约后再重生成。",
    };
  }
  if (/生成失败/.test(text)) {
    return { key: "failed", label: "生成失败", advice: "查看原始错误与对应 SQL，修复上游或生成规则后重试。" };
  }
  return { key: "other", label: "其他原因", advice: "查看原始错误；保留原文，不做强行归类。" };
}

function isCanvasIssueSkipped(error = "") {
  const text = String(error || "");
  if (/不可追溯/.test(text)) return false;
  return /中间库|无需生成|跳过|补录|常量指标/.test(text);
}

const CAUSE_META = {
  TIME_FIELD_NOW: { label: "时间字段不可追溯", advice: "把 SNAPSHOT_AT/TIME_KEY 改成业务时间字段，不要使用 NOW()/CURRENT_DATE。" },
  DIM_REF: { label: "引用 DIM_* 维表", advice: "把维表关联前移到 DWS/HDW，或改用可追溯字段。" },
  SOURCE_SQL_MISSING: { label: "缺少 source_sql", advice: "刷新 ODR/DF 作业并补取 source_sql。" },
  UPSTREAM_NOT_GENERATED: { label: "上游未生成", advice: "按 ADS→DWS→HDW→ODS 顺序修复。" },
  DEFINITION_FAIL: { label: "指标定义失败", advice: "检查登录/Token 与指标定义接口。" },
  EMPTY_CANVAS: { label: "空画布", advice: "重新解析菜单与画布。" },
  SQL_STATIC_INVALID: { label: "静态校验失败", advice: "补齐派生表输出字段/别名。" },
  UNTRACEABLE_FIELD: { label: "字段不可追溯", advice: "补齐 source_sql 字段映射或登记例外。" },
  RESULT_MISMATCH: { label: "四层结果不一致", advice: "对比 WHERE/GROUP BY/去重键，用下钻定位。" },
};

function untraceableUnverifiedCodes(rows = []) {
  const codes = new Set();
  for (const row of rows) {
    if (!row || row.supplemental) continue;
    if (!LAYER_KEYS.some((layer) => isUntraceableLayerCell(row, layer))) continue;
    // 只有“不可追溯且没有其它待修复层”的指标才整体退出待修复问题列表。
    if (matrixRowStatus(row).key !== "unrun") continue;
    codes.add(String(row.code || ""));
  }
  return codes;
}

function isUntraceableIssue(issue, untraceableCodes = new Set()) {
  const cause = String(issue?.cause_code || "");
  const detail = String(issue?.detail || "");
  if (cause === "UNTRACEABLE_FIELD" || cause === "TIME_FIELD_NOW" || detail.includes("不可追溯")) return true;
  return untraceableCodes.has(String(issue?.indicator_code || ""));
}

function collectCaseIssues(issues = [], untraceableCodes = new Set()) {
  const groups = new Map();
  for (const issue of issues) {
    if (!["open", "acknowledged"].includes(issue.status || "open")) continue;
    // 不可追溯不再进入待修复问题列表；上游连带层同样按不可追溯排除。
    if (isUntraceableIssue(issue, untraceableCodes)) continue;
    const cause = issue.cause_code || "OTHER";
    const meta = CAUSE_META[cause] || { label: classifyCanvasIssue(issue.detail || "").label, advice: classifyCanvasIssue(issue.detail || "").advice };
    if (!groups.has(cause)) groups.set(cause, { key: cause, ...meta, layers: new Set(), items: [] });
    const group = groups.get(cause);
    if (issue.layer) group.layers.add(issue.layer);
    group.items.push({
      code: issue.indicator_code || "-",
      name: "",
      layer: issue.layer || "-",
      reason: issue.detail || "",
      status: issue.status || "open",
    });
  }
  return Array.from(groups.values()).sort((a, b) => b.items.length - a.items.length);
}

function collectCanvasIssues(rows = []) {
  const groups = new Map();
  const seen = new Set();
  for (const row of rows) {
    for (const layer of LAYER_KEYS) {
      const error = String((row.layerErrors || {})[layer] || "").trim();
      const missing = Boolean((row.layerMissing || {})[layer]);
      if (!error && !missing) continue;
      // 不可追溯（含上游连带）不再算待修复问题，矩阵行状态为待校验。
      if (isUntraceableLayerCell(row, layer)) continue;
      if (error && isCanvasIssueSkipped(error)) continue;
      const key = `${row.code}|${layer}|${error || "missing"}`;
      if (seen.has(key)) continue;
      seen.add(key);
      const cause = classifyCanvasIssue(error);
      if (!groups.has(cause.key)) groups.set(cause.key, { ...cause, layers: new Set(), items: [] });
      const group = groups.get(cause.key);
      group.layers.add(layer.toUpperCase());
      group.items.push({
        code: row.code,
        name: row.name,
        layer: layer.toUpperCase(),
        reason: error || "未生成（无错误信息）",
      });
    }
  }
  return Array.from(groups.values()).sort((a, b) => b.items.length - a.items.length);
}

function aggregateIssueGroupItems(items) {
  const byCode = new Map();
  for (const item of items) {
    const code = item.code || "-";
    if (!byCode.has(code)) {
      byCode.set(code, {
        code,
        name: item.name || "",
        layers: new Set(),
        reasons: [],
        status: item.status || "open",
      });
    }
    const target = byCode.get(code);
    if (item.layer && item.layer !== "-") target.layers.add(String(item.layer).toUpperCase());
    if (item.reason && !target.reasons.includes(item.reason)) target.reasons.push(item.reason);
    if (!target.name && item.name) target.name = item.name;
  }
  return Array.from(byCode.values()).map((item) => ({
    ...item,
    layers: Array.from(item.layers),
    reason: item.reasons[0] || "",
    layerText: Array.from(item.layers).join(" + ") || "-",
  }));
}

function issueLayerChip(layer) {
  return `<span class="status-chip ${layer === "ODS" || layer === "HDW" ? "warn" : "info"}">${escapeHtml(layer)}</span>`;
}

function issueGroupCodes(group) {
  return Array.from(new Set((group?.items || []).map((item) => item.code).filter((code) => code && code !== "-")));
}

function filterIssueGroups(groups) {
  const tokens = indicatorSearchTokens(state.indicatorSearchQuery);
  if (!tokens.length) return groups;
  return groups
    .map((group) => ({
      ...group,
      items: (group.items || []).filter((item) => {
        const text = `${item.code || ""} ${item.name || ""} ${item.reason || ""} ${group.label || ""}`.toLowerCase();
        return tokens.every((token) => text.includes(token));
      }),
    }))
    .filter((group) => group.items.length);
}

function renderIssueView() {
  const root = $("issueView");
  if (!root) return;
  const usingCase = Boolean(state.caseContext.caseId);
  const untraceableCodes = untraceableUnverifiedCodes(state.canvasRows || []);
  const allGroups = usingCase
    ? collectCaseIssues(state.caseContext.issues || [], untraceableCodes)
    : collectCanvasIssues(state.canvasRows || []);
  const groups = filterIssueGroups(allGroups);
  state.issueGroups = groups;
  const nameByCode = indicatorNameByCode();
  const supplementalCodes = state.canvasSupplementalCodes || new Set();
  const totalAll = allGroups.reduce((sum, group) => sum + aggregateIssueGroupItems(group.items).length, 0);
  const total = groups.reduce((sum, group) => sum + aggregateIssueGroupItems(group.items).length, 0);
  const countEl = $("issueCount");
  if (countEl) countEl.textContent = String(totalAll);
  if (!groups.length) {
    const message = !state.selectedCanvasName
      ? "请先选择左侧画布"
      : allGroups.length && state.indicatorSearchQuery
        ? "没有匹配的问题"
        : usingCase
          ? "Case 当前没有待修复问题"
          : "当前画布没有待修复问题";
    root.innerHTML = `<div class="issue-empty"><strong>${message}</strong><span>${state.selectedCanvasName ? "四端校验后，四层缺失或结果不一致会按根因归组显示在这里。" : "选择画布后，这里会汇总待修复问题与修复建议。"}</span></div>`;
    return;
  }
  const summary = `<div class="issue-summary">
    <strong>${total} 项待修复</strong>
    <span>· ${groups.length} 类根因</span>
    <span>· ${usingCase ? "数据源：Case API" : "数据源：画布明细"}</span>
    <div class="issue-summary-actions">
      <button class="ghost-button" type="button" data-issue-action="switch-matrix">在矩阵中查看</button>
    </div>
  </div>`;
  root.innerHTML = summary + groups
    .map((group, groupIndex) => {
      const rows = aggregateIssueGroupItems(group.items).map((item) => ({
        ...item,
        name: item.name || nameByCode.get(item.code) || "",
      }));
      const codes = issueGroupCodes(group);
      const layers = Array.from(group.layers);
      const rowsHtml = rows
        .slice(0, 40)
        .map((item) => `<div class="issue-row">
          <div class="issue-indicator">
            <span class="indicator-code">${escapeHtml(item.code)}</span>
            ${item.name && item.name !== item.code ? `<span class="indicator-name"><span title="${escapeHtml(item.name)}">${escapeHtml(item.name)}</span></span>` : ""}
            ${supplementalCodes.has(item.code) ? '<span class="supplemental-tag">补录</span>' : ""}
          </div>
          <div class="issue-layers">${(item.layers.length ? item.layers : ["-"]).map((layer) => issueLayerChip(layer)).join("")}</div>
          <div class="issue-reason" title="${escapeHtml(item.reasons.join("\n"))}">${escapeHtml(item.reason || "未生成（无错误信息）")}</div>
          <div class="issue-row-actions">
            <button class="ghost-button" type="button" data-issue-detail="${groupIndex}" data-issue-code="${escapeHtml(item.code)}">详情</button>
            <button class="ghost-button" type="button" data-issue-regenerate="${escapeHtml(item.code)}" title="请先按修复建议修改上游，再重新生成">重新生成</button>
          </div>
        </div>`)
        .join("");
      return `<section class="issue-group" data-issue-group="${groupIndex}">
        <header>
          <div class="issue-group-title">
            <strong>${escapeHtml(group.label)}</strong>
            ${layers.map((layer) => issueLayerChip(layer)).join("")}
            <span class="status-chip neutral">${rows.length} 项</span>
            <small>${escapeHtml(group.advice || "")}</small>
          </div>
          <div class="issue-group-actions">
            <button class="soft-button" type="button" data-issue-detail="${groupIndex}">修复建议</button>
            <button class="ghost-button" type="button" data-issue-regenerate-group="${groupIndex}" data-issue-codes="${escapeHtml(codes.join(","))}" title="请先按修复建议修改上游 source_sql">批量重新生成 ${codes.length} 项</button>
          </div>
        </header>
        <p class="issue-advice"><b>原因</b><span>${escapeHtml((group.items[0] && group.items[0].reason) || group.advice || "")}</span></p>
        <div class="issue-table">
          <div class="issue-table-head"><span>指标</span><span>未生成层</span><span>原因</span><span></span></div>
          ${rowsHtml}
          ${rows.length > 40 ? `<div class="issue-more">另有 ${rows.length - 40} 项同类问题未展开。</div>` : ""}
        </div>
      </section>`;
    })
    .join("");
}

function openIssueAdviceModal(groupIndex, code = "") {
  const group = (state.issueGroups || [])[groupIndex];
  if (!group) return;
  const nameByCode = indicatorNameByCode();
  const rows = aggregateIssueGroupItems(group.items).map((item) => ({
    ...item,
    name: item.name || nameByCode.get(item.code) || "",
  }));
  const selected = rows.find((item) => item.code === code) || rows[0];
  const codes = issueGroupCodes(group);
  const title = $("issueAdviceTitle");
  const subtitle = $("issueAdviceSubtitle");
  const body = $("issueAdviceBody");
  if (title) title.textContent = `修复建议 · ${group.label}`;
  if (subtitle) subtitle.textContent = `影响 ${codes.length} 个指标 · ${Array.from(group.layers).join(" / ") || "-"} 层`;
  if (!body) return;
  const affected = rows
    .slice(0, 8)
    .map((item) => `<li><code>${escapeHtml(item.code)}</code><span>${escapeHtml(item.name || "")}</span><span class="status-chip neutral">${escapeHtml(item.layerText)}</span></li>`)
    .join("");
  const original = selected?.reasons?.join("\n") || group.items[0]?.reason || "";
  body.innerHTML = `
    <div class="advice-block">
      <h4>为什么会失败</h4>
      <p>${escapeHtml(group.advice || "查看原始错误并在上游修复后重新生成。")}</p>
    </div>
    <div class="advice-block">
      <h4>需要修改的位置</h4>
      <p>先修改 source_sql / 画布口径中的上游计算，再回到本画布重新生成；直接重复生成不会改变结果。</p>
      <div class="advice-code">${escapeHtml(group.key === "time" ? "SNAPSHOT_AT = NOW()  →  SNAPSHOT_AT = VISIT_TIME / DISCHARGE_AT" : group.key === "dim" ? "HDW 脚本中直接引用 DIM_*  →  先在 DWS source_sql 中投影真实字段" : "按原始错误提示修改上游 SQL 或补齐 source_sql")}</div>
    </div>
    <div class="advice-block">
      <h4>原始错误</h4>
      <pre class="advice-error">${escapeHtml(original || group.advice || "")}</pre>
    </div>
    <div class="advice-block">
      <h4>受影响指标（${codes.length}）</h4>
      <ul class="advice-list">${affected || "<li>暂无指标明细</li>"}</ul>
    </div>
    <div class="advice-actions">
      <button class="ghost-button" type="button" data-issue-close-advice>取消</button>
      <button class="primary-button" type="button" data-issue-regenerate-group="${groupIndex}" data-issue-codes="${escapeHtml(codes.join(","))}" data-issue-close-after="1">已按建议修改，重新生成 ${codes.length} 项</button>
    </div>`;
  $("modalBackdrop")?.classList.add("open");
  $("issueAdviceModal")?.classList.add("open");
}

function closeIssueAdviceModal() {
  $("issueAdviceModal")?.classList.remove("open");
  $("modalBackdrop")?.classList.remove("open");
}

async function regenerateIndicatorCodes(codes, options = {}) {
  const folderName = state.selectedCanvasName || "";
  const indicatorCodes = Array.from(new Set((codes || []).filter(Boolean)));
  if (!folderName) {
    toast("请先选择左侧画布");
    return;
  }
  if (!indicatorCodes.length) {
    toast("没有可重新生成的指标");
    return;
  }
  const data = await api("/api/generate-layer-sql", {
    method: "POST",
    body: { system: state.selectedSystem, folder_name: folderName, indicator_codes: indicatorCodes },
  });
  state.runId = data.run_id;
  state.scriptReloadRunId = "";
  resetScriptStepFilter();
  setRunProgressMode("script_generation");
  setProgress({
    status: "running",
    percent: 1,
    current_step: indicatorCodes.length === 1
      ? `已提交 ${indicatorCodes[0]} 四端脚本重新生成`
      : `已提交 ${indicatorCodes.length} 个指标四端脚本重新生成`,
  });
  startPolling();
  if (options.closeAdvice) closeIssueAdviceModal();
  toast(`已提交 ${indicatorCodes.length} 个指标的四端脚本重新生成`, "success");
}

async function loadCaseIssues(folderName) {
  const target = folderName || currentCaseFolderName();
  if (!target) {
    state.caseContext = { caseId: "", issues: [] };
    renderIssueView();
    return;
  }
  const envKey = state.environments?.active_profile || "";
  const systemLabel = caseSystemLabel(state.selectedSystem);
  const query = new URLSearchParams({ system: systemLabel, q: target, limit: "50" });
  if (envKey) query.set("env", envKey);
  try {
    const cases = await api(`/api/cases?${query.toString()}`);
    const matched = (cases || []).find((item) => item.canvas_dir === target);
    if (!matched) {
      state.caseContext = { caseId: "", issues: [] };
      renderIssueView();
      return;
    }
    const issues = await api(`/api/issues?case_id=${encodeURIComponent(matched.case_id)}`);
    state.caseContext = { caseId: matched.case_id, issues: issues || [] };
    renderIssueView();
  } catch {
    state.caseContext = { caseId: "", issues: [] };
    renderIssueView();
  }
}

async function exportCasesCsv() {
  const envKey = state.environments?.active_profile || "";
  const params = new URLSearchParams();
  if (envKey) params.set("env", envKey);
  const suffix = params.toString() ? `?${params.toString()}` : "";
  try {
    const response = await fetch(`/api/cases/export${suffix}`, { cache: "no-store" });
    if (!response.ok) throw new Error(`导出失败（${response.status}）`);
    const blob = await response.blob();
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = `cases-${envKey || "all"}.csv`;
    document.body.appendChild(link);
    link.click();
    link.remove();
    URL.revokeObjectURL(url);
    toast("Case 清单已导出", "success");
  } catch (error) {
    toast(error.message, "error");
  }
}

function syncCanvasViewChrome() {
  const issueMode = state.canvasView === "issues";
  $("issueView")?.classList.toggle("ui-hidden", !issueMode);
  document.querySelector("#qcWorkspace .table-scroll")?.classList.toggle("ui-hidden", issueMode);
  $("indicatorPagination")?.classList.toggle("ui-hidden", issueMode);
  $("matrixToolbar")?.classList.toggle("ui-hidden", issueMode);
  document.querySelectorAll("#showMatrixView, #showIssueView").forEach((button) => {
    const selected = button.id === (issueMode ? "showIssueView" : "showMatrixView");
    button.classList.toggle("selected", selected);
    button.setAttribute("aria-selected", selected ? "true" : "false");
  });
}

function setCanvasView(mode) {
  state.canvasView = mode === "issues" ? "issues" : "matrix";
  syncCanvasViewChrome();
  if (state.canvasView === "issues") {
    renderIssueView();
    loadCaseIssues().catch(() => {});
  }
}

function layerMatrixState(row, layer) {
  const raw = row[layer] ?? "";
  const text = String(raw ?? "").trim();
  const missing = Boolean((row.layerMissing || {})[layer]) || isLayerScriptMissing(text);
  const skip = isConstantSkipLayerCell(row, layer) || text === "已跳过";
  const untraceable = isUntraceableLayerCell(row, layer);
  const failed = text.startsWith("失败：");
  if (untraceable) return { kind: "untraceable", label: "不可追溯", text: text || "不可追溯" };
  if (skip) {
    return {
      kind: "skip",
      label: isIntermediateLibraryNoGenerationText(text) ? "中间库、不生成" : "跳过",
      text: noGenerationSkipText(text) || "按设计跳过",
    };
  }
  if (missing) return { kind: "missing", label: "未生成", text: "未生成" };
  if (failed) return { kind: "failed", label: "失败", text };
  if ((row.layerEmptyValues || {})[layer]) return { kind: "value", label: "", text: "空值" };
  if (!text) {
    const generatedBySql = Boolean(String((row.layerSql || {})[layer] || "").trim());
    const generatedByStatus = /已生成|success/i.test(String((row.layerStatus || {})[layer] || ""));
    if (generatedBySql || generatedByStatus) return { kind: "generated", label: "已生成", text: "已生成" };
    return { kind: "empty", label: "-", text: "-" };
  }
  return { kind: "value", label: "", text };
}

function matrixRowStatus(row) {
  if (row.supplemental) return { key: "skipped", label: "补录", className: "neutral" };
  const states = LAYER_KEYS.map((layer) => layerMatrixState(row, layer));
  if (states.every((state) => state.kind === "skip")) return { key: "skipped", label: "跳过", className: "neutral" };
  if (states.some((state) => ["missing", "failed"].includes(state.kind))) {
    return { key: "pending", label: "待修复", className: "fail" };
  }
  // 不可追溯表示上游血缘无法证明、生成器按设计不再往下生成，不算待修复问题：
  // 行状态退回待校验，等上游 source_sql 补齐或业务确认后再校验。
  if (states.some((state) => state.kind === "untraceable")) {
    return { key: "unrun", label: "待校验", className: "neutral" };
  }
  const values = states.filter((state) => state.kind === "value");
  if (values.length === 4) {
    return isFourLayerConsistent(row)
      ? { key: "consistent", label: "一致", className: "ok" }
      : { key: "inconsistent", label: "不一致", className: "fail" };
  }
  if (values.length === 0) return { key: "unrun", label: "待校验", className: "neutral" };
  return { key: "partial", label: "部分结果", className: "warn" };
}

function matrixStatusCounts(rows) {
  const counts = { all: rows.length, consistent: 0, inconsistent: 0, pending: 0, unrun: 0, skipped: 0 };
  for (const row of rows) {
    const status = matrixRowStatus(row);
    if (status.key === "consistent") counts.consistent += 1;
    else if (status.key === "inconsistent") counts.inconsistent += 1;
    else if (status.key === "skipped") counts.skipped += 1;
    else if (status.key === "unrun") counts.unrun += 1;
    else counts.pending += 1;
  }
  return counts;
}

function filterMatrixRows(rows) {
  const filter = state.matrixFilter;
  if (!filter || filter === "all") return rows;
  return rows.filter((row) => {
    const key = matrixRowStatus(row).key;
    if (filter === "pending") return key === "pending" || key === "partial";
    if (filter === "unrun") return key === "unrun";
    if (filter === "skipped") return key === "skipped";
    return key === filter;
  });
}

function renderMatrixSummary(rows, filteredRows) {
  const counts = matrixStatusCounts(rows);
  const pairs = [
    ["matrixAllCount", counts.all],
    ["matrixConsistentCount", counts.consistent],
    ["matrixInconsistentCount", counts.inconsistent],
    ["matrixUnrunCount", counts.unrun],
    ["matrixPendingCount", counts.pending],
    ["matrixSkippedCount", counts.skipped],
  ];
  for (const [id, value] of pairs) {
    const node = $(id);
    if (node) node.textContent = String(value);
  }
  const totalEl = $("matrixTotalCount");
  if (totalEl) totalEl.textContent = String(counts.all);
  const countEl = $("matrixCount");
  if (countEl) countEl.textContent = `显示 ${filteredRows.length} / ${rows.length}`;
  document.querySelectorAll("#matrixFilterChips [data-matrix-filter]").forEach((button) => {
    const selected = button.dataset.matrixFilter === state.matrixFilter;
    button.classList.toggle("selected", selected);
    button.setAttribute("aria-selected", selected ? "true" : "false");
  });
}

function renderMatrixIndicatorCell(row) {
  const tag = row.supplemental ? ' <span class="supplemental-tag">补录</span>' : "";
  const name = row.name || "-";
  return `<td class="indicator-cell"><div class="indicator-meta"><span class="indicator-code">${escapeHtml(row.code)}</span><div class="indicator-name"><span title="${escapeHtml(name)}">${escapeHtml(name)}</span>${tag}</div></div></td>`;
}

function renderMatrixOperationCell(row) {
  const code = escapeHtml(row.code);
  const sqlLayer = LAYER_KEYS.find((layer) => String((row.layerSql || {})[layer] || "").trim()) || "dws";
  return `<td class="ops-cell"><div class="indicator-ops">
    <button class="row-action" type="button" data-open-row-sql="${code}" data-layer="${sqlLayer}" title="查看该指标四层计算 SQL">SQL</button>
    <div class="ops-menu">
      <button class="row-action" type="button" data-row-ops="${code}" aria-haspopup="true" aria-expanded="false" title="更多指标操作">⋯</button>
      <div class="ops-popover" data-ops-for="${code}">
        <button type="button" data-row-action="run" data-code="${code}">该指标四端校验</button>
        <button type="button" data-row-action="regenerate" data-code="${code}">重新生成四端 SQL</button>
        <button type="button" data-row-action="drilldown" data-code="${code}">生成下钻明细 SQL</button>
        <button type="button" data-row-action="more" data-code="${code}">更多操作…</button>
      </div>
    </div>
  </div></td>`;
}

function renderCanvasRows(rows, layerResults = [], consistencyResults = []) {
  const body = $("indicatorRows");
  const renderedRows = applyLayerResults(rows, layerResults, consistencyResults);
  state.canvasRows = renderedRows;
  const filteredRows = filterMatrixRows(filterIndicatorRows(renderedRows));
  const total = filteredRows.length;
  $("metricTotal").textContent = renderedRows.length;
  renderMatrixSummary(renderedRows, filteredRows);
  updateCanvasHead();
  renderPagination(total);
  if (!renderedRows.length) {
    body.innerHTML = '<tr><td colspan="8" class="empty-cell">当前画布没有可校验的原子指标</td></tr>';
    renderAcademyWorkspace();
    renderIssueView();
    return;
  }
  if (!total) {
    const message = state.matrixFilter !== "all" && !filterIndicatorRows(renderedRows).length
      ? "未找到匹配的原子指标"
      : "当前筛选条件下没有指标";
    body.innerHTML = `<tr><td colspan="8" class="empty-cell">${message}</td></tr>`;
    renderAcademyWorkspace();
    renderIssueView();
    return;
  }
  const start = (state.currentPage - 1) * state.pageSize;
  const pageRows = filteredRows.slice(start, start + state.pageSize);
  body.innerHTML = pageRows
    .map((row) => {
      const mismatches = adjacentLayerMismatchClasses(row);
      const status = matrixRowStatus(row);
      return `
        <tr class="${status.key === "consistent" ? "consistent-row" : ""}" data-code="${escapeHtml(row.code)}" data-regenerate-indicator-code="${escapeHtml(row.code)}">
          ${renderMatrixIndicatorCell(row)}
          <td class="status-cell"><span class="status-chip ${status.className}">${escapeHtml(status.label)}</span></td>
          ${LAYER_KEYS.map((layer) => {
            const info = layerMatrixState(row, layer);
            if (info.kind === "value") return `<td class="${resultCellClass(row, layer, mismatches)} layer-cell-wrap" data-layer="${layer}" title="双击查看${layer.toUpperCase()}层计算SQL"><span class="layer-value${mismatches[layer] ? " mismatch" : ""}" title="${escapeHtml(info.text)}">${escapeHtml(info.text)}</span></td>`;
            if (info.kind === "empty") return `<td class="${resultCellClass(row, layer, mismatches)} layer-cell-wrap" data-layer="${layer}" title="双击查看${layer.toUpperCase()}层计算SQL"><span class="layer-value">-</span></td>`;
            const flagClass = info.kind === "missing" || info.kind === "failed"
              ? "missing"
              : info.kind === "untraceable"
                ? "untraceable"
                : info.kind === "generated"
                  ? "generated"
                  : "skip";
            return `<td class="${resultCellClass(row, layer, mismatches)} layer-cell-wrap" data-layer="${layer}" title="双击查看${layer.toUpperCase()}层计算SQL · ${escapeHtml(String(row[layer] || info.text))}"><span class="layer-flag ${flagClass}">${escapeHtml(info.label)}</span></td>`;
          }).join("")}
          <td class="drilldown-cell" data-drilldown-code="${escapeHtml(row.code)}" title="双击查看下钻明细SQL">${renderDrilldownSqlCell(row)}</td>
          ${renderMatrixOperationCell(row)}
        </tr>`;
    })
    .join("");
  renderAcademyWorkspace();
  renderIssueView();
  if (state.canvasView === "issues") syncCanvasViewChrome();
}

function setWorkspaceMode(mode) {
  state.workspaceMode = mode === "academy" ? "academy" : "qc";
  const academyMode = state.workspaceMode === "academy";
  $("qcWorkspace")?.classList.toggle("ui-hidden", academyMode);
  $("academyWorkspace")?.classList.toggle("ui-hidden", !academyMode);
  document.querySelector(".content-grid")?.classList.toggle("academy-mode", academyMode);
  document.querySelectorAll("[data-workspace-mode]").forEach((button) => {
    const selected = button.dataset.workspaceMode === state.workspaceMode;
    button.classList.toggle("selected", selected);
    button.setAttribute("aria-selected", selected ? "true" : "false");
  });
  if (academyMode) renderAcademyWorkspace();
}

function displayText(value, fallback = "-") {
  const text = String(value ?? "").trim();
  return text || fallback;
}

function limitedText(value, maxLength = 96) {
  const text = displayText(value);
  return text.length > maxLength ? `${text.slice(0, maxLength)}...` : text;
}

function tableReferencesForLayer(row, layer) {
  return extractSqlTableReferences((row.layerSql || {})[layer] || "");
}

function primaryTableForLayer(row, layer) {
  const refs = tableReferencesForLayer(row, layer);
  return refs.find((table) => table.role === "primary")?.name || refs[0]?.name || (layer === "ads" ? row.factTable : "");
}

function allAcademyTables(row) {
  const tables = [];
  if (row.factTable) tables.push(row.factTable);
  for (const layer of LAYER_KEYS) {
    for (const table of tableReferencesForLayer(row, layer)) {
      tables.push(table.name);
    }
  }
  return Array.from(new Set(tables.filter(Boolean)));
}

function extractSqlFieldNames(sql, metricColumn = "") {
  const fields = [];
  const seen = new Set();
  const addField = (value) => {
    const field = String(value || "").trim().replace(/[`,;"\]]+$/g, "").replace(/^[`"\[]+/g, "");
    if (!field || field.includes("@")) return;
    const upper = field.toUpperCase();
    if (["SELECT", "FROM", "WHERE", "JOIN", "ON", "AS", "AND", "OR", "CASE", "WHEN", "THEN", "ELSE", "END"].includes(upper)) return;
    if (!seen.has(upper)) {
      seen.add(upper);
      fields.push(upper);
    }
  };
  addField(metricColumn);
  const cleaned = stripSqlComments(sql);
  let match;
  const qualifiedFieldPattern = /\b[A-Za-z_][A-Za-z0-9_@$]*\.([A-Za-z_][A-Za-z0-9_@$]*)\b/g;
  while ((match = qualifiedFieldPattern.exec(cleaned)) !== null) {
    addField(match[1]);
    if (fields.length >= 5) return fields;
  }
  const aggregatePattern = /\b(?:sum|count|max|min|avg)\s*\(\s*(?:distinct\s+)?(?:[A-Za-z_][A-Za-z0-9_@$]*\.)?([A-Za-z_][A-Za-z0-9_@$]*|\*)/gi;
  while ((match = aggregatePattern.exec(cleaned)) !== null) {
    addField(match[1] === "*" ? "COUNT(*)" : match[1]);
    if (fields.length >= 5) return fields;
  }
  return fields.slice(0, 5);
}

function conversionLogicSummary(sql) {
  const text = String(sql || "");
  if (!text.trim()) return "未生成";
  const parts = [];
  if (/\bcount\s*\(/i.test(text)) parts.push("COUNT 聚合");
  if (/\bsum\s*\(/i.test(text)) parts.push("SUM 聚合");
  if (/\bavg\s*\(/i.test(text)) parts.push("AVG 聚合");
  if (/\bcase\s+when\b/i.test(text)) parts.push("CASE 条件");
  if (/\bdistinct\b/i.test(text)) parts.push("DISTINCT 去重");
  if (/\bjoin\b/i.test(text)) parts.push("JOIN 关联");
  if (/\bwhere\b/i.test(text)) parts.push("WHERE 过滤");
  if (/\bgroup\s+by\b/i.test(text)) parts.push("GROUP BY 分组");
  return parts.length ? parts.join(" / ") : "SELECT 计算";
}

function academyLayerStatus(row, layer) {
  const missing = isLayerScriptMissing(row[layer]) || Boolean((row.layerMissing || {})[layer]);
  if (isConstantSkipLayerCell(row, layer)) return { label: "免生成", className: "neutral" };
  if (isUntraceableLayerCell(row, layer)) return { label: "不可追溯", className: "neutral" };
  if (missing) return { label: "缺失", className: "issue" };
  const mismatches = adjacentLayerMismatchClasses(row);
  if (mismatches[layer]) return { label: "待核对", className: "warn" };
  if (String((row.layerDiagnoses || {})[layer] || "").trim()) return { label: "有诊断", className: "warn" };
  if (String((row.layerSql || {})[layer] || "").trim()) return { label: "已生成", className: "ok" };
  return { label: "未校验", className: "neutral" };
}

function statusChipHtml(status) {
  return `<span class="status-chip ${escapeHtml(status.className || "neutral")}">${escapeHtml(status.label || "-")}</span>`;
}

function selectedAcademyRow() {
  const rows = state.canvasRows || [];
  if (!rows.length) return null;
  let row = rows.find((item) => item.code === state.selectedAcademyCode);
  if (!row) {
    row = rows[0];
    state.selectedAcademyCode = row.code || "";
  }
  return row;
}

function academyLayerNodes(row) {
  return [
    {
      key: "metric",
      label: "指标口径",
      table: row.configCode || row.code,
      field: row.configName || row.name,
      detail: row.indicatorType || "原子指标",
      status: { label: row.configCode ? "已配置" : "原子", className: "ok" },
    },
    ...LAYER_KEYS.map((layer) => {
      const table = primaryTableForLayer(row, layer);
      const fields = extractSqlFieldNames((row.layerSql || {})[layer] || "", row.metricColumn);
      return {
        key: layer,
        label: `${LAYER_LABELS[layer]} 层`,
        table: table || (layer === "ads" ? row.factTable : ""),
        field: fields.join(" / ") || row.metricColumn || `${LAYER_LABELS[layer]}_VALUE`,
        detail: conversionLogicSummary((row.layerSql || {})[layer] || ""),
        status: academyLayerStatus(row, layer),
      };
    }),
  ];
}

function renderAcademyLineage(row) {
  return `
    <section class="lineage-panel" aria-label="指标血缘链路">
      <div class="lineage-strip">
        ${academyLayerNodes(row).map((node) => `
          <div class="lineage-node ${escapeHtml(node.status.className || "neutral")}">
            <div class="lineage-layer">
              <strong>${escapeHtml(node.label)}</strong>
              ${statusChipHtml(node.status)}
            </div>
            <code title="${escapeHtml(node.table || "")}">${escapeHtml(displayText(node.table))}</code>
            <small title="${escapeHtml(node.field || "")}">${escapeHtml(limitedText(node.field, 76))}</small>
            <small>${escapeHtml(node.detail || "")}</small>
          </div>
        `).join("")}
      </div>
    </section>`;
}

function academyIssueCount(row) {
  return LAYER_KEYS.filter((layer) => academyLayerStatus(row, layer).className === "issue").length;
}

function academyWarnCount(row) {
  return LAYER_KEYS.filter((layer) => academyLayerStatus(row, layer).className === "warn").length;
}

function currentAcademyLayerStatusCounts() {
  const rows = state.canvasRows || [];
  return rows.reduce((counts, row) => {
    for (const layer of LAYER_KEYS) {
      const className = academyLayerStatus(row, layer).className;
      counts[className] = (counts[className] || 0) + 1;
    }
    return counts;
  }, {});
}

function renderAcademyPicker(row) {
  const rows = state.canvasRows || [];
  const counts = currentAcademyLayerStatusCounts();
  return `
    <section class="academy-picker-panel">
      <label><span>当前指标</span>
        <select id="academyIndicatorSelect" aria-label="当前指标">
          ${rows.map((item) => `
            <option value="${escapeHtml(item.code)}"${item.code === row.code ? " selected" : ""}>
              ${escapeHtml(item.code)} ${escapeHtml(item.name)}
            </option>
          `).join("")}
        </select>
      </label>
      <div class="academy-stats">
        <div class="academy-stat"><span>指标数</span><strong>${escapeHtml(rows.length)}</strong></div>
        <div class="academy-stat"><span>异常层</span><strong>${escapeHtml(counts.issue || 0)}</strong></div>
        <div class="academy-stat"><span>待核对</span><strong>${escapeHtml(counts.warn || 0)}</strong></div>
      </div>
    </section>`;
}

function renderAcademyHeader(row) {
  return `
    <header class="academy-head">
      <section class="academy-title-panel">
        <div class="academy-kicker">指标学院 / 指标血缘</div>
        <div class="academy-title-row">
          <div>
            <h1>${escapeHtml(row.name || "未命名原子指标")}</h1>
            <small>${escapeHtml(row.configName || row.configCode || "未关联画布配置指标")}</small>
          </div>
          <span class="academy-code" title="${escapeHtml(row.code)}">${escapeHtml(row.code || "-")}</span>
        </div>
        <div class="academy-meta-grid">
          <div class="academy-meta-item"><span>事实表</span><strong title="${escapeHtml(row.factTable || "")}">${escapeHtml(displayText(row.factTable))}</strong></div>
          <div class="academy-meta-item"><span>度量值</span><strong title="${escapeHtml(row.metricColumn || "")}">${escapeHtml(displayText(row.metricColumn))}</strong></div>
          <div class="academy-meta-item"><span>指标类型</span><strong>${escapeHtml(displayText(row.indicatorType))}</strong></div>
          <div class="academy-meta-item"><span>链路状态</span><strong>${escapeHtml(academyIssueCount(row) ? "存在异常" : academyWarnCount(row) ? "待核对" : "可追溯")}</strong></div>
        </div>
      </section>
      ${renderAcademyPicker(row)}
    </header>`;
}

function academyMappingRows(row) {
  return LAYER_KEYS.map((layer, index) => {
    const sql = (row.layerSql || {})[layer] || "";
    const previousLayer = index === 0 ? "指标口径" : LAYER_LABELS[LAYER_KEYS[index - 1]];
    const sourceTables = tableReferencesForLayer(row, layer);
    const sourceTableText = sourceTables.map((table) => table.name).join(" / ");
    const sourceFields = extractSqlFieldNames(sql, row.metricColumn);
    const targetField = layer === "ads" ? row.metricColumn || "ADS_VALUE" : `${LAYER_LABELS[layer]}_VALUE`;
    return {
      layer,
      targetLayer: LAYER_LABELS[layer],
      targetField,
      sourceLayer: sourceTableText || previousLayer,
      sourceField: sourceFields.join(" / ") || row.metricColumn || "-",
      logic: conversionLogicSummary(sql),
      status: academyLayerStatus(row, layer),
    };
  });
}

function renderAcademyMapping(row) {
  return `
    <div class="mapping-scroll">
      <table class="mapping-table">
        <thead>
          <tr>
            <th>目标层级</th>
            <th>目标字段</th>
            <th>来源层级</th>
            <th>来源字段</th>
            <th>转换逻辑</th>
            <th>证据SQL</th>
            <th>状态</th>
          </tr>
        </thead>
        <tbody>
          ${academyMappingRows(row).map((item) => `
            <tr>
              <td>${escapeHtml(item.targetLayer)}</td>
              <td><code>${escapeHtml(item.targetField)}</code></td>
              <td>${escapeHtml(item.sourceLayer)}</td>
              <td><code>${escapeHtml(item.sourceField)}</code></td>
              <td>${escapeHtml(item.logic)}</td>
              <td><button class="sql-link-button" type="button" data-academy-open-sql="${escapeHtml(item.layer)}">查看</button></td>
              <td>${statusChipHtml(item.status)}</td>
            </tr>
          `).join("")}
        </tbody>
      </table>
    </div>`;
}

function renderAcademyOverview(row) {
  const tables = allAcademyTables(row);
  const statuses = LAYER_KEYS.map((layer) => ({ layer, status: academyLayerStatus(row, layer) }));
  const notes = collectAcademyDiagnosis(row).slice(0, 4);
  return `
    <div class="overview-grid">
      <section class="overview-block">
        <h3>指标口径</h3>
        <dl>
          <dt>画布指标</dt><dd>${escapeHtml(displayText(row.configName || row.configCode))}</dd>
          <dt>原子指标</dt><dd>${escapeHtml(displayText(row.name))}</dd>
          <dt>事实表</dt><dd>${escapeHtml(displayText(row.factTable))}</dd>
          <dt>度量字段</dt><dd>${escapeHtml(displayText(row.metricColumn))}</dd>
        </dl>
      </section>
      <section class="overview-block">
        <h3>四层状态</h3>
        <div class="academy-pill-row">
          ${statuses.map(({ layer, status }) => `<span class="academy-pill">${escapeHtml(LAYER_LABELS[layer])} ${statusChipHtml(status)}</span>`).join("")}
        </div>
      </section>
      <section class="overview-block wide">
        <h3>来源表</h3>
        <div class="academy-pill-row">
          ${tables.length ? tables.map((table) => `<span class="academy-pill"><code>${escapeHtml(table)}</code></span>`).join("") : '<span class="academy-pill">未识别用表</span>'}
        </div>
      </section>
      <section class="overview-block wide">
        <h3>诊断摘要</h3>
        <div class="diagnosis-list">
          ${notes.length ? notes.map((note) => `<div class="diagnosis-note ${escapeHtml(note.type)}">${escapeHtml(note.text)}</div>`).join("") : '<div class="diagnosis-note ok">当前指标未识别到脚本缺失、不可追溯或相邻层差异。</div>'}
        </div>
      </section>
    </div>`;
}

function renderAcademySql(row) {
  return `
    <div class="sql-compare-grid">
      ${LAYER_KEYS.map((layer) => {
        const rawSql = String((row.layerSql || {})[layer] || "").trim();
        const renderedSql = rawSql ? renderSqlWithCurrentParams(rawSql, layer) : "未生成该层计算 SQL";
        const table = primaryTableForLayer(row, layer);
        return `
          <section class="sql-compare-block">
            <div class="sql-compare-head">
              <strong>${escapeHtml(LAYER_LABELS[layer])}</strong>
              <small title="${escapeHtml(table || "")}">${escapeHtml(displayText(table, "未识别主表"))}</small>
              <button class="sql-link-button" type="button" data-academy-open-sql="${escapeHtml(layer)}">打开</button>
            </div>
            <pre>${escapeHtml(renderedSql)}</pre>
          </section>`;
      }).join("")}
    </div>`;
}

function extractSqlFilterSnippets(sql) {
  const cleaned = stripSqlComments(sql).replace(/\s+/g, " ").trim();
  const match = cleaned.match(/\bwhere\b\s+([\s\S]*?)(?:\bgroup\s+by\b|\border\s+by\b|\bhaving\b|$)/i);
  if (!match) return [];
  return match[1]
    .split(/\s+and\s+/i)
    .map((item) => item.trim().replace(/[;)]$/g, ""))
    .filter(Boolean)
    .slice(0, 4);
}

function collectAcademyFilters(row) {
  const filters = [];
  for (const layer of LAYER_KEYS) {
    for (const filter of extractSqlFilterSnippets((row.layerSql || {})[layer] || "")) {
      filters.push(`${LAYER_LABELS[layer]}：${filter}`);
    }
  }
  return Array.from(new Set(filters)).slice(0, 6);
}

function collectAcademyDiagnosis(row) {
  const notes = [];
  const mismatches = adjacentLayerMismatchClasses(row);
  const addNote = (type, text) => {
    const value = String(text || "").trim();
    if (!value || notes.some((note) => note.text === value)) return;
    notes.push({ type, text: value });
  };
  for (const layer of LAYER_KEYS) {
    const label = LAYER_LABELS[layer];
    const status = academyLayerStatus(row, layer);
    if (status.className === "issue") addNote("issue", `${label}：脚本缺失或执行结果不可用`);
    if (mismatches[layer]) addNote("issue", `${label}：与相邻层结果不一致`);
    const layerError = String((row.layerErrors || {})[layer] || "").trim();
    if (layerError) addNote(isUntraceableLayerError(layerError) ? "issue" : "warn", `${label}：${notGeneratedLayerText(layerError)}`);
    const reason = layerResultReason(row, layer);
    if (reason) addNote("warn", `${label}：${reason}`);
    const diagnosis = String((row.layerDiagnoses || {})[layer] || "").trim();
    if (diagnosis) addNote("warn", `${label}：${diagnosis}`);
    if (status.className === "neutral" && status.label !== "未校验") addNote("warn", `${label}：${status.label}`);
  }
  return notes;
}

function renderAcademyDiagnosis(row) {
  const notes = collectAcademyDiagnosis(row);
  const filters = collectAcademyFilters(row);
  return `
    <div class="diagnosis-grid">
      <section class="diagnosis-section">
        <h3>异常诊断</h3>
        <div class="diagnosis-list">
          ${notes.length ? notes.map((note) => `<div class="diagnosis-note ${escapeHtml(note.type)}">${escapeHtml(note.text)}</div>`).join("") : '<div class="diagnosis-note ok">当前指标未识别到异常诊断。</div>'}
        </div>
      </section>
      <section class="diagnosis-section">
        <h3>过滤条件</h3>
        <div class="diagnosis-list">
          ${filters.length ? filters.map((filter) => `<div class="diagnosis-note">${escapeHtml(filter)}</div>`).join("") : '<div class="diagnosis-note ok">当前 SQL 未识别到 WHERE 过滤条件。</div>'}
        </div>
      </section>
    </div>`;
}

function renderAcademyActiveTab(row) {
  if (state.academyTab === "mapping") return renderAcademyMapping(row);
  if (state.academyTab === "sql") return renderAcademySql(row);
  if (state.academyTab === "diagnosis") return renderAcademyDiagnosis(row);
  return renderAcademyOverview(row);
}

function renderAcademyMainPanel(row) {
  return `
    <section class="academy-main-panel">
      <div class="academy-tabs" role="tablist" aria-label="指标血缘视图">
        ${ACADEMY_TABS.map((tab) => `
          <button class="academy-tab ${state.academyTab === tab ? "active" : ""}" type="button" data-academy-tab="${escapeHtml(tab)}" role="tab" aria-selected="${state.academyTab === tab ? "true" : "false"}">
            ${escapeHtml(ACADEMY_TAB_LABELS[tab])}
          </button>
        `).join("")}
      </div>
      <div class="academy-tab-view active">
        ${renderAcademyActiveTab(row)}
      </div>
    </section>`;
}

function renderAcademyDiagnosisPanel(row) {
  const tables = allAcademyTables(row);
  const notes = collectAcademyDiagnosis(row);
  const filters = collectAcademyFilters(row);
  const generated = LAYER_KEYS.filter((layer) => String((row.layerSql || {})[layer] || "").trim()).length;
  return `
    <aside class="academy-diagnosis-panel">
      <div class="academy-diagnosis-head">
        <strong>诊断摘要</strong>
        ${statusChipHtml(academyIssueCount(row) ? { label: "异常", className: "issue" } : academyWarnCount(row) ? { label: "待核对", className: "warn" } : { label: "正常", className: "ok" })}
      </div>
      <div class="diagnosis-metrics">
        <div class="diagnosis-item"><span>已生成层</span><strong>${escapeHtml(generated)}/4</strong></div>
        <div class="diagnosis-item"><span>来源表</span><strong>${escapeHtml(tables.length)}</strong></div>
        <div class="diagnosis-item"><span>异常项</span><strong>${escapeHtml(notes.filter((note) => note.type === "issue").length)}</strong></div>
        <div class="diagnosis-item"><span>过滤项</span><strong>${escapeHtml(filters.length)}</strong></div>
      </div>
      <section class="diagnosis-section">
        <h3>首要问题</h3>
        <div class="diagnosis-list">
          ${notes.length ? `<div class="diagnosis-note ${escapeHtml(notes[0].type)}">${escapeHtml(notes[0].text)}</div>` : '<div class="diagnosis-note ok">当前指标链路完整。</div>'}
        </div>
      </section>
      <section class="diagnosis-section">
        <h3>证据 SQL</h3>
        <div class="diagnosis-actions">
          ${LAYER_KEYS.map((layer) => `<button class="ghost-button" type="button" data-academy-open-sql="${escapeHtml(layer)}">${escapeHtml(LAYER_LABELS[layer])} SQL</button>`).join("")}
        </div>
      </section>
    </aside>`;
}

function renderAcademyWorkspace() {
  const root = $("academyWorkspace");
  if (!root) return;
  if (state.workspaceMode !== "academy" && root.classList.contains("ui-hidden")) return;
  const row = selectedAcademyRow();
  if (!row) {
    root.innerHTML = '<div class="academy-empty">请先选择左侧画布</div>';
    return;
  }
  root.innerHTML = `
    <div class="academy-shell">
      ${renderAcademyHeader(row)}
      ${renderAcademyLineage(row)}
      <div class="academy-body-grid">
        ${renderAcademyMainPanel(row)}
        ${renderAcademyDiagnosisPanel(row)}
      </div>
    </div>`;
}

function openAcademyLayerSql(layer) {
  const row = selectedAcademyRow();
  if (!row || !LAYER_KEYS.includes(layer)) {
    toast("未找到当前指标血缘 SQL");
    return;
  }
  openLayerSqlModal(true);
  renderCellLayerSql(row, layer);
}

function handleAcademyWorkspaceChange(event) {
  if (event.target.id !== "academyIndicatorSelect") return;
  state.selectedAcademyCode = event.target.value || "";
  renderAcademyWorkspace();
}

function handleAcademyWorkspaceClick(event) {
  const tabButton = event.target.closest("[data-academy-tab]");
  if (tabButton) {
    state.academyTab = ACADEMY_TABS.includes(tabButton.dataset.academyTab) ? tabButton.dataset.academyTab : "overview";
    renderAcademyWorkspace();
    return;
  }
  const sqlButton = event.target.closest("[data-academy-open-sql]");
  if (sqlButton) {
    openAcademyLayerSql(sqlButton.dataset.academyOpenSql || "");
  }
}

function currentVisibleIndicatorRows() {
  const filteredRows = filterIndicatorRows(state.canvasRows || []);
  const start = (state.currentPage - 1) * state.pageSize;
  return filteredRows.slice(start, start + state.pageSize);
}

function indicatorCodesFromRows(rows) {
  const seen = new Set();
  const codes = [];
  for (const row of rows || []) {
    const code = String(row.code || "").trim();
    if (!code || row.supplemental || seen.has(code)) continue;
    seen.add(code);
    codes.push(code);
  }
  return codes;
}

function hasFailedLayerSql(row) {
  if (!row || row.supplemental) return false;
  return LAYER_KEYS.some((layer) => {
    if (isConstantSkipLayerCell(row, layer)) return false;
    return isLayerScriptMissing(row[layer]) || Boolean((row.layerMissing || {})[layer]);
  });
}

function currentVisibleIndicatorCodes() {
  return indicatorCodesFromRows(currentVisibleIndicatorRows());
}

function currentVisibleFailedIndicatorCodes() {
  return indicatorCodesFromRows(currentVisibleIndicatorRows().filter(hasFailedLayerSql));
}

async function loadCanvasRows(folderName, expectedGeneration = state.environmentGeneration, expectedKey = state.environments.active_profile) {
  updateCanvasHead();
  $("indicatorRows").innerHTML = '<tr><td colspan="8" class="empty-cell">正在读取画布原子指标</td></tr>';
  $("metricTotal").textContent = "0";
  state.currentPage = 1;
  state.selectedAcademyCode = "";
  renderPagination(0);
  try {
    const data = await api(`/api/input-layer-sql?system=${encodeURIComponent(state.selectedSystem)}&folder=${encodeURIComponent(folderName)}`);
    // 画布切换后，先前画布的慢响应不能再覆盖当前画布的行，否则会出现“当前画布 + 上一画布指标”的错配
    if (expectedGeneration !== state.environmentGeneration || folderName !== state.selectedCanvasName || !responseMatchesEnvironment(data, expectedKey)) return;
    const canvasRows = normalizeCanvasRows(data.rows || [], data.drilldown || {});
    rememberCanvasIndicatorDirectory(canvasRows);
    renderCanvasRows(filterSupplementalIndicators(canvasRows));
    loadCaseIssues(folderName).catch(() => {});
  } catch (error) {
    if (expectedGeneration !== state.environmentGeneration || folderName !== state.selectedCanvasName) return;
    state.canvasRows = [];
    resetCanvasIndicatorDirectory();
    state.selectedAcademyCode = "";
    renderPagination(0);
    $("indicatorRows").innerHTML = `<tr><td colspan="8" class="empty-cell">读取失败：${escapeHtml(error.message)}</td></tr>`;
    renderAcademyWorkspace();
    updateCanvasHead();
    toast(error.message);
  }
}

function renderRows(scope) {
  const body = $("indicatorRows");
  state.selected.clear();
  const rows = scope.configured_indicators || [];
  $("metricTotal").textContent = rows.length;
  if (!rows.length) {
    body.innerHTML = '<tr><td colspan="6" class="empty-cell">无数据</td></tr>';
    return;
  }
  body.innerHTML = rows
    .map((row) => {
      const missing = (scope.missing_sql_codes || []).length > 0;
      const status = missing ? '<span class="status-chip warn">缺失SQL</span>' : '<span class="status-chip ok">可校验</span>';
      return `
        <tr data-code="${escapeHtml(row.code)}">
          <td class="check-cell"><input class="row-check" type="checkbox" value="${escapeHtml(row.code)}" /></td>
          <td>${escapeHtml(row.code || "")}</td>
          <td>${escapeHtml(row.name || "")}</td>
          <td>配置口径</td>
          <td>${escapeHtml(row.formula || "")}</td>
          <td>${status}</td>
          <td><button class="row-action" type="button" data-run-one="${escapeHtml(row.code)}">校验</button></td>
        </tr>`;
    })
    .join("");
}

function escapeHtml(value) {
  return String(value ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

async function resolveScope() {
  if (!ensureQualityDateRange()) return;
  const payload = inputPayload();
  const scope = await api("/api/scope/resolve", { method: "POST", body: payload });
  state.scope = scope;
  renderRows(scope);
  toast("查询完成");
}

async function startRun(mode, indicatorCode) {
  if (!ensureQualityDateRange()) return;
  const payload = inputPayload();
  payload.mode = mode || payload.mode;
  if (payload.mode === "selected_indicators") {
    payload.indicator_codes = Array.from(state.selected);
  }
  if (indicatorCode) {
    payload.mode = "single_indicator";
    payload.indicator_code = indicatorCode;
  }
  const data = await api("/api/run", { method: "POST", body: payload });
  state.runId = data.run_id;
  setRunProgressMode("qc");
  setProgress({ status: "running", percent: 1, current_step: "已提交" });
  startPolling();
}

function currentFolderRunPayload() {
  const folderName = state.selectedCanvasName || document.querySelector("#canvasTree .tree-item.active")?.dataset.inputName || "";
  if (!folderName) {
    return null;
  }
  return {
    system: state.selectedSystem,
    folder_name: folderName,
    params: inputPayload().params,
  };
}

async function startFolderRun() {
  if (!ensureQualityDateRange()) return;
  const payload = currentFolderRunPayload();
  if (!payload) {
    toast("请先选择左侧画布");
    return;
  }
  const data = await api("/api/run-folder", { method: "POST", body: payload });
  state.runId = data.run_id;
  setRunProgressMode("qc");
  setProgress({ status: "running", percent: 1, current_step: "已提交" });
  startPolling();
}

function resetCanvasRowsQcDisplay(rows) {
  return (rows || []).map((row) => {
    const initialResults = row.initialResults || {};
    const resetRow = {
      ...row,
      zeroReasons: {},
      layerEmptyValues: {},
      layerMissing: { ...(row.initialLayerMissing || {}) },
      layerDiagnoses: {},
    };
    for (const layer of LAYER_KEYS) {
      resetRow[layer] = initialResults[layer] || "";
    }
    return row.supplemental
      ? { ...resetRow, ads: "-", dws: "-", hdw: "-", ods: "-", zeroReasons: {}, layerEmptyValues: {}, layerMissing: {}, layerDiagnoses: {} }
      : resetRow;
  });
}

function clearQcResultView(message = "未找到已保存结果") {
  clearInterval(state.pollTimer);
  state.runId = null;
  setRunProgressMode("qc");
  setProgress({ status: "pending", percent: 0, current_step: message, result: {} });
  $("logsTab").textContent = "";
  renderLayers([]);
  renderConsistency([]);
  if (state.canvasRows.length) {
    renderCanvasRows(resetCanvasRowsQcDisplay(state.canvasRows), []);
  }
}

function renderSavedQcResult(data) {
  state.runId = data.run_id || null;
  clearInterval(state.pollTimer);
  setRunProgressMode("qc");
  setProgress(data.progress || { status: "success", percent: 100, current_step: "已加载保存结果" });
  if (data.saved_at) state.lastQcAt = headTimeLabel(data.saved_at);
  updateCanvasHead();
  $("logsTab").textContent = data.logs || `已加载保存于 ${data.saved_at || "-"} 的校验结果`;
  renderLayers(data.layer_results || []);
  if (state.canvasRows.length) {
    renderCanvasRows(state.canvasRows, data.layer_results || [], data.consistency_results || []);
  }
  renderConsistency(data.consistency_results || []);
}

async function querySavedQcResult() {
  if (!ensureQualityDateRange()) return;
  const payload = currentFolderRunPayload();
  if (!payload) {
    toast("请先选择左侧画布");
    return;
  }
  const data = await api("/api/qc-results/query", { method: "POST", body: payload });
  if (!data.found) {
    const message = data.stale ? "保存记录对应的运行目录不存在" : "未找到同条件保存的校验结果";
    clearQcResultView(message);
    toast(message);
    return;
  }
  renderSavedQcResult(data);
  toast("已加载同条件保存的校验结果", "success");
}

async function generateLayerSql() {
  const folderName = state.selectedCanvasName || document.querySelector("#canvasTree .tree-item.active")?.dataset.inputName || "";
  if (!folderName) {
    toast("请先选择左侧画布");
    return;
  }
  const data = await api("/api/generate-layer-sql", { method: "POST", body: { system: state.selectedSystem, folder_name: folderName } });
  state.runId = data.run_id;
  state.scriptReloadRunId = "";
  resetScriptStepFilter();
  setRunProgressMode("script_generation");
  setProgress({ status: "running", percent: 1, current_step: "已提交当前画布四端计算脚本生成" });
  startPolling();
}

async function generateSystemLayerSql() {
  const systemLabel = $("systemSelect")?.selectedOptions?.[0]?.textContent || "当前系统";
  const canvasCount = state.inputFolders.filter((folder) => Number(folder.atomic_indicator_count || 0) > 0).length;
  if (!canvasCount) {
    toast(`${systemLabel}没有可生成四层计算 SQL 的画布`);
    return;
  }
  if (!window.confirm(`是否生成${systemLabel}全部 ${canvasCount} 个有指标画布的四层计算 SQL？\n任务将按画布串行执行，并回填各画布文件。`)) return;
  const data = await api("/api/generate-system-layer-sql", { method: "POST", body: { system: state.selectedSystem } });
  state.runId = data.run_id;
  state.scriptReloadRunId = "";
  resetScriptStepFilter();
  setRunProgressMode("script_generation");
  setProgress({ status: "running", percent: 1, current_step: `已提交${systemLabel}全部画布四层计算脚本生成` });
  startPolling();
}

function setCanvasReparseButtonRunning(kind = "") {
  const running = Boolean(kind);
  const button = $("reparseCanvases");
  if (button) {
    button.disabled = running;
    button.textContent = kind === "canvases" ? "正在解析…" : "重新解析画布";
  }
  const menuButton = $("reparseCanvasMenu");
  if (menuButton) {
    menuButton.disabled = running;
    menuButton.textContent = kind === "menu" ? "正在解析…" : "重新解析菜单";
  }
  state.canvasReparseKind = kind;
}

async function reparseCurrentSystemCanvasMenu() {
  if (state.canvasReparseRunId) {
    toast("当前系统已有菜单或画布解析任务正在运行");
    return;
  }
  const systemName = $("systemSelect")?.selectedOptions?.[0]?.textContent?.trim() || "当前";
  const confirmed = window.confirm(
    `是否确认重新获取${systemName}系统的菜单画布信息？\n该操作仅更新菜单名称、路径、画布ID和排序，不修改画布下的指标及四层SQL。`,
  );
  if (!confirmed) return;
  setCanvasReparseButtonRunning("menu");
  try {
    const data = await api("/api/reparse-canvas-menu", {
      method: "POST",
      body: { system: state.selectedSystem },
    });
    state.runId = data.run_id;
    state.canvasReparseRunId = data.run_id;
    setRunProgressMode("canvas_reparse");
    setProgress({ status: "running", percent: 1, current_step: "已提交重新解析菜单任务" });
    startPolling();
    toast("重新解析菜单任务已提交", "success");
  } catch (error) {
    state.canvasReparseRunId = "";
    setCanvasReparseButtonRunning("");
    throw error;
  }
}

async function reparseCurrentSystemCanvases() {
  if (state.canvasReparseRunId) {
    toast("当前系统的画布正在解析中");
    return;
  }
  const systemName = $("systemSelect")?.selectedOptions?.[0]?.textContent?.trim() || "当前";
  const confirmed = window.confirm(
    `是否确认重新解析${systemName}系统的菜单画布及配置的指标信息？\n注意：已经生成的内容会被覆盖！！！`,
  );
  if (!confirmed) return;
  setCanvasReparseButtonRunning("canvases");
  try {
    const data = await api("/api/reparse-canvases", {
      method: "POST",
      body: { system: state.selectedSystem },
    });
    state.runId = data.run_id;
    state.canvasReparseRunId = data.run_id;
    setRunProgressMode("canvas_reparse");
    setProgress({ status: "running", percent: 1, current_step: "已提交重新解析画布任务" });
    startPolling();
    toast("重新解析画布任务已提交", "success");
  } catch (error) {
    state.canvasReparseRunId = "";
    setCanvasReparseButtonRunning("");
    throw error;
  }
}

async function reparseCurrentCanvasIndicators() {
  const folderName = state.contextFolder?.name || state.selectedCanvasName || "";
  hideContextMenu();
  if (!folderName) {
    toast("未选择画布", "error");
    return;
  }
  if (state.canvasReparseRunId) {
    toast("当前已有画布解析任务正在运行");
    return;
  }
  const confirmed = window.confirm(
    `是否确认重新解析当前画布“${folderName}”配置的指标？\n注意：已经生成的内容会被覆盖！！！`,
  );
  if (!confirmed) return;
  setCanvasReparseButtonRunning("canvases");
  try {
    const data = await api("/api/reparse-canvases", {
      method: "POST",
      body: { system: state.selectedSystem, folder_name: folderName },
    });
    state.runId = data.run_id;
    state.canvasReparseRunId = data.run_id;
    setRunProgressMode("canvas_reparse");
    setProgress({ status: "running", percent: 1, current_step: `已提交当前画布“${folderName}”指标解析` });
    startPolling();
    toast("当前画布指标解析任务已提交", "success");
  } catch (error) {
    state.canvasReparseRunId = "";
    setCanvasReparseButtonRunning("");
    throw error;
  }
}

async function regenerateLayerSqlForContextRow() {
  const row = state.layerSqlContextRow || {};
  const folderName = row.folderName || state.currentLayerSqlDetailFolder || state.contextFolder?.name || state.selectedCanvasName || "";
  const indicatorCode = row.indicatorCode || "";
  hideContextMenu();
  if (!folderName || !indicatorCode) {
    toast("未找到当前原子指标");
    return;
  }
  const data = await api("/api/generate-layer-sql", {
    method: "POST",
    body: { system: state.selectedSystem, folder_name: folderName, indicator_code: indicatorCode },
  });
  state.runId = data.run_id;
  state.scriptReloadRunId = "";
  resetScriptStepFilter();
  setRunProgressMode("script_generation");
  setProgress({ status: "running", percent: 1, current_step: `已提交 ${indicatorCode} 四端脚本重新生成` });
  startPolling();
}

async function generateCurrentPageLayerSqlForContextRow() {
  const row = state.layerSqlContextRow || {};
  const folderName = row.folderName || state.currentLayerSqlDetailFolder || state.contextFolder?.name || state.selectedCanvasName || "";
  const indicatorCodes = currentVisibleIndicatorCodes();
  hideContextMenu();
  if (!folderName) {
    toast("请先选择左侧画布");
    return;
  }
  if (!indicatorCodes.length) {
    toast("当前页没有可生成的原子指标");
    return;
  }
  const data = await api("/api/generate-layer-sql", {
    method: "POST",
    body: { system: state.selectedSystem, folder_name: folderName, indicator_codes: indicatorCodes },
  });
  state.runId = data.run_id;
  state.scriptReloadRunId = "";
  resetScriptStepFilter();
  setRunProgressMode("script_generation");
  setProgress({ status: "running", percent: 1, current_step: `已提交当前页 ${indicatorCodes.length} 个指标四端计算脚本生成` });
  startPolling();
}

async function generateCurrentPageFailedLayerSqlForContextRow() {
  const row = state.layerSqlContextRow || {};
  const folderName = row.folderName || state.currentLayerSqlDetailFolder || state.contextFolder?.name || state.selectedCanvasName || "";
  const indicatorCodes = currentVisibleFailedIndicatorCodes();
  hideContextMenu();
  if (!folderName) {
    toast("请先选择左侧画布");
    return;
  }
  if (!indicatorCodes.length) {
    toast("当前页没有失败节点可生成");
    return;
  }
  const data = await api("/api/generate-layer-sql", {
    method: "POST",
    body: { system: state.selectedSystem, folder_name: folderName, indicator_codes: indicatorCodes },
  });
  state.runId = data.run_id;
  state.scriptReloadRunId = "";
  resetScriptStepFilter();
  setRunProgressMode("script_generation");
  setProgress({ status: "running", percent: 1, current_step: `已提交当前页 ${indicatorCodes.length} 个失败节点计算脚本生成` });
  startPolling();
}

async function checkCurrentIndicatorForContextRow() {
  const row = state.layerSqlContextRow || {};
  const folderName = row.folderName || state.currentLayerSqlDetailFolder || state.contextFolder?.name || state.selectedCanvasName || "";
  const indicatorCode = row.indicatorCode || "";
  hideContextMenu();
  if (!ensureQualityDateRange()) return;
  if (!folderName || !indicatorCode) {
    toast("未找到当前原子指标");
    return;
  }
  const data = await api("/api/run-folder", {
    method: "POST",
    body: {
      folder_name: folderName,
      system: state.selectedSystem,
      indicator_code: indicatorCode,
      params: inputPayload().params,
    },
  });
  state.runId = data.run_id;
  setRunProgressMode("qc");
  setProgress({ status: "running", percent: 1, current_step: `已提交 ${indicatorCode} 单指标校验` });
  startPolling();
}

async function checkCurrentPageIndicatorsForContextRow() {
  const row = state.layerSqlContextRow || {};
  const folderName = row.folderName || state.currentLayerSqlDetailFolder || state.contextFolder?.name || state.selectedCanvasName || "";
  const indicatorCodes = currentVisibleIndicatorCodes();
  hideContextMenu();
  if (!ensureQualityDateRange()) return;
  if (!folderName) {
    toast("请先选择左侧画布");
    return;
  }
  if (!indicatorCodes.length) {
    toast("当前页没有可校验的原子指标");
    return;
  }
  const data = await api("/api/run-folder", {
    method: "POST",
    body: {
      folder_name: folderName,
      system: state.selectedSystem,
      indicator_codes: indicatorCodes,
      params: inputPayload().params,
    },
  });
  state.runId = data.run_id;
  setRunProgressMode("qc");
  setProgress({ status: "running", percent: 1, current_step: `已提交当前页 ${indicatorCodes.length} 个指标四端结果检验` });
  startPolling();
}

function renderDwsDrilldownRows(columns, rows) {
  if (!rows.length) {
    return `<tr><td class="empty-cell" colspan="${Math.max(columns.length, 1)}">DWS层未查询到明细数据</td></tr>`;
  }
  return rows
    .map((row) => {
      return `<tr>${columns
        .map((column) => {
          const value = row[column];
          const content = value === null || value === undefined ? '<span class="muted-cell">NULL</span>' : escapeHtml(value);
          return `<td>${content}</td>`;
        })
        .join("")}</tr>`;
    })
    .join("");
}

function renderDwsDrilldown(data) {
  const rows = data.rows || [];
  const columns = (data.columns && data.columns.length ? data.columns : Object.keys(rows[0] || {})).map((column) => String(column));
  state.currentLayerSql = data.sql || "";
  state.currentSourceSql = "";
  state.currentLayerSqlDetail = { columns: [], rows: [] };
  state.layerSqlSearchQuery = "";
  $("layerSqlBody").classList.add("layer-sql-detail-body");
  $("layerSqlMeta").innerHTML = `<span class="layer-sql-meta-text">${escapeHtml(data.indicator_code || "")} / ${escapeHtml(data.indicator_name || "-")} / </span><strong class="layer-sql-level">DWS明细</strong>`;
  const limitNote = data.limited ? `已展示前 ${data.limit || rows.length} 行` : `共 ${data.row_count || rows.length} 行`;
  const sourceText = [data.source, data.database, data.schema].filter(Boolean).join(" / ");
  const fieldMode = data.fallback_to_all
    ? "核心字段识别不足，已展示主表字段"
    : `核心字段 ${data.selected_fields?.length || 0} 个`;
  const grainText = data.grain?.label || "按来源记录一行";
  const reconciliation = data.reconciliation || {};
  const reconciliationText = reconciliation.message || "未执行回算";
  $("layerSqlBody").innerHTML = `
    <div class="dws-drilldown-summary">
      <span>${escapeHtml(limitNote)}</span>
      <span>${escapeHtml(sourceText || "DWS数据源")}</span>
      <span>${escapeHtml(data.table?.table_name || "")}</span>
      <span>${escapeHtml(fieldMode)}</span>
      <span>${escapeHtml(grainText)}</span>
      <span class="${reconciliation.status === "mismatch" ? "warning-text" : ""}">${escapeHtml(reconciliationText)}</span>
    </div>
    <div class="script-block-shell dws-drilldown-sql">
      <button class="ghost-button script-block-copy" type="button" data-copy-layer-sql>复制SQL</button>
      <pre class="cell-sql-pre">${escapeHtml(data.sql || "")}</pre>
    </div>
    <div class="dws-drilldown-table-scroll">
      <table class="dws-drilldown-table">
        <thead>
          <tr>${columns.length ? columns.map((column) => `<th>${escapeHtml(column)}</th>`).join("") : "<th>明细</th>"}</tr>
        </thead>
        <tbody>${renderDwsDrilldownRows(columns.length ? columns : ["明细"], rows)}</tbody>
      </table>
    </div>`;
}

function drilldownContextFolderName() {
  const row = state.layerSqlContextRow || {};
  return row.folderName || state.currentLayerSqlDetailFolder || state.contextFolder?.name || state.selectedCanvasName || "";
}

async function viewDwsDrilldownFor(folderName, indicatorCode) {
  if (!ensureQualityDateRange()) return;
  if (!folderName || !indicatorCode) {
    toast("未找到当前原子指标");
    return;
  }
  closeDrilldownSqlModal();
  openLayerSqlModal(true);
  $("layerSqlMeta").textContent = `${indicatorCode} / DWS明细加载中`;
  $("layerSqlBody").classList.remove("layer-sql-detail-body");
  $("layerSqlBody").innerHTML = '<div class="empty-cell">正在查询DWS层明细数据</div>';
  state.currentLayerSql = "";
  state.currentSourceSql = "";
  try {
    const data = await api("/api/dws-drilldown", {
      method: "POST",
      body: {
        folder_name: folderName,
        system: state.selectedSystem,
        indicator_code: indicatorCode,
        params: inputPayload().params,
        limit: 1000,
      },
    });
    renderDwsDrilldown(data);
  } catch (error) {
    $("layerSqlBody").classList.remove("layer-sql-detail-body");
    $("layerSqlBody").innerHTML = `<div class="validation-summary fail"><strong>DWS明细查询失败</strong><span>${escapeHtml(error.message || error)}</span></div>`;
    toast(error.message || error);
  }
}

async function viewDwsDrilldownForContextRow() {
  const row = state.layerSqlContextRow || {};
  hideContextMenu();
  return viewDwsDrilldownFor(row.folderName || drilldownContextFolderName(), row.indicatorCode || "");
}

function openDrilldownSqlModal() {
  closeLayerSqlModal();
  $("modalBackdrop").classList.add("open");
  $("drilldownSqlModal").classList.add("open");
}

function closeDrilldownSqlModal() {
  $("drilldownSqlModal").classList.remove("open");
  if (!$("layerSqlModal").classList.contains("open")) {
    $("modalBackdrop").classList.remove("open");
  }
  state.currentDrilldownSql = "";
  state.drilldownRowCode = "";
}

function renderDrilldownSqlLoading(message) {
  state.currentDrilldownSql = "";
  $("drilldownSqlBody").innerHTML = `<div class="empty-cell">${escapeHtml(message)}</div>`;
}

function renderDrilldownSqlModal(entry) {
  const status = Object.prototype.hasOwnProperty.call(DRILLDOWN_STATUS_LABELS, entry.status) ? entry.status : "not_generated";
  const chipClass = DRILLDOWN_STATUS_CLASSES[status] || "neutral";
  state.currentDrilldownSql = String(entry.sql || "");
  state.drilldownRowCode = String(entry.indicator_code || "");
  $("drilldownSqlMeta").innerHTML = `<span class="layer-sql-meta-text">${escapeHtml(entry.indicator_code || "")} / ${escapeHtml(entry.indicator_name || "-")} / </span><strong class="layer-sql-level">${escapeHtml(DRILLDOWN_STATUS_LABELS[status])}</strong>`;
  const meta = [
    entry.fact_table ? `事实表 ${entry.fact_table}` : "",
    entry.generated_at ? `生成于 ${formatDrilldownTime(entry.generated_at)}` : "",
    entry.saved_at ? `已更新于 ${formatDrilldownTime(entry.saved_at)}` : "",
  ].filter(Boolean);
  $("drilldownSqlBody").innerHTML = `
    <div class="drilldown-sql-summary">
      <span class="status-chip ${chipClass}">${escapeHtml(DRILLDOWN_STATUS_LABELS[status])}</span>
      ${meta.map((text) => `<span>${escapeHtml(text)}</span>`).join("")}
      <button class="ghost-button" type="button" data-drilldown-view-dws>查看DWS明细数据</button>
    </div>
    <div class="script-block-shell">
      <button class="ghost-button script-block-copy" type="button" data-copy-drilldown-sql>复制SQL</button>
      <pre class="cell-sql-pre">${escapeHtml(state.currentDrilldownSql)}</pre>
    </div>`;
}

async function copyDrilldownSqlScript() {
  await copyTextToClipboard(state.currentDrilldownSql, "下钻明细SQL已复制");
}

function applyDrilldownResults(results) {
  let changed = false;
  for (const item of results || []) {
    const row = findCanvasRow(item.indicator_code || "");
    if (!row) continue;
    row.drilldown = normalizeDrilldownState({ ...(row.drilldown || {}), status_label: "", ...item });
    changed = true;
  }
  if (changed) renderCanvasRows(state.canvasRows);
  return changed;
}

async function refreshCanvasDrilldownStatus() {
  const folderName = state.selectedCanvasName || document.querySelector("#canvasTree .tree-item.active")?.dataset.inputName || "";
  if (!folderName || !state.canvasRows.length) return;
  const data = await api(
    `/api/drilldown-sql/status?system=${encodeURIComponent(state.selectedSystem)}&folder=${encodeURIComponent(folderName)}`
  );
  const items = (data && data.items) || {};
  let changed = false;
  for (const row of state.canvasRows) {
    const item = items[row.code];
    const next = normalizeDrilldownState(item);
    if (next.status !== drilldownOf(row).status) {
      row.drilldown = next;
      changed = true;
    } else if (item) {
      row.drilldown = next;
    }
  }
  if (changed) renderCanvasRows(state.canvasRows);
}

async function requestDrilldownSqlGeneration(codes) {
  const folderName = drilldownContextFolderName();
  if (!folderName) throw new Error("未选择画布");
  return api("/api/drilldown-sql/generate", {
    method: "POST",
    body: {
      system: state.selectedSystem,
      folder_name: folderName,
      indicator_codes: codes,
      export: false,
    },
  });
}

async function generateDrilldownSqlForContextRow() {
  const row = state.layerSqlContextRow || {};
  const folderName = row.folderName || drilldownContextFolderName();
  const indicatorCode = row.indicatorCode || "";
  hideContextMenu();
  if (!folderName || !indicatorCode) {
    toast("未找到当前原子指标");
    return;
  }
  openDrilldownSqlModal();
  $("drilldownSqlMeta").textContent = `${indicatorCode} / 生成中`;
  renderDrilldownSqlLoading(`正在生成 ${indicatorCode} 的下钻明细查询sql`);
  const data = await requestDrilldownSqlGeneration([indicatorCode]);
  const item = (data.results || [])[0] || {};
  if (item.error) {
    $("drilldownSqlBody").innerHTML = `<div class="validation-summary fail"><strong>下钻明细SQL生成失败</strong><span>${escapeHtml(item.error)}</span></div>`;
    throw new Error(item.error);
  }
  applyDrilldownResults(data.results || []);
  renderDrilldownSqlModal({
    ...item,
    indicator_name: item.indicator_name || (findCanvasRow(indicatorCode) || {}).name || "",
  });
  toast(`${indicatorCode} 下钻明细查询sql已生成`, "success");
}

async function openStoredDrilldownSql(row) {
  const drilldown = drilldownOf(row);
  if (!row || drilldown.status === "not_generated") {
    toast("该指标尚未生成下钻明细查询sql，请右键选择「生成该指标的下钻明细查询sql」");
    return;
  }
  const folderName = drilldownContextFolderName();
  if (!folderName) {
    toast("未选择画布");
    return;
  }
  openDrilldownSqlModal();
  $("drilldownSqlMeta").textContent = `${row.code} / 加载中`;
  renderDrilldownSqlLoading("正在读取已生成的下钻明细查询sql");
  const entry = await api(
    `/api/drilldown-sql?system=${encodeURIComponent(state.selectedSystem)}&folder=${encodeURIComponent(folderName)}&code=${encodeURIComponent(row.code)}`
  );
  renderDrilldownSqlModal({ indicator_name: row.name, ...entry });
}

async function exportPageDrilldownSql() {
  const folderName = drilldownContextFolderName();
  const pageRows = currentVisibleIndicatorRows().filter((row) => !row.supplemental);
  // 常量指标与缺少 DWS 计算 SQL 的指标无法生成下钻，直接跳过，避免整批都是失败项。
  const targets = pageRows.filter((row) => String((row.layerSql || {}).dws || "").trim());
  const skipped = pageRows.length - targets.length;
  const codes = indicatorCodesFromRows(targets);
  hideContextMenu();
  if (!folderName) {
    toast("未选择画布");
    return;
  }
  if (!codes.length) {
    toast("当前页没有可生成下钻明细查询sql的原子指标");
    return;
  }
  if (state.drilldownBusy) {
    toast("正在生成下钻明细查询sql，请稍候");
    return;
  }
  state.drilldownBusy = true;
  toast(`正在生成当前页 ${codes.length} 个指标的下钻明细查询sql，请稍候`);
  try {
    const data = await requestDrilldownSqlGeneration(codes);
    applyDrilldownResults(data.results || []);
    const failed = (data.results || []).filter((item) => item.error);
    const skippedText = skipped ? `，跳过无DWS脚本 ${skipped} 个` : "";
    if (failed.length) {
      const first = failed[0];
      toast(`已生成 ${data.generated} 个${skippedText}，失败 ${failed.length} 个（如 ${first.indicator_code}：${first.error}）`, "error");
    } else {
      toast(`当前页 ${data.generated} 个指标的下钻明细查询sql已生成${skippedText}`, "success");
    }
  } finally {
    state.drilldownBusy = false;
  }
}

async function saveQualityDrilldownForContextRow() {
  const row = state.layerSqlContextRow || {};
  const folderName = row.folderName || state.currentLayerSqlDetailFolder || state.contextFolder?.name || state.selectedCanvasName || "";
  const indicatorCode = row.indicatorCode || "";
  hideContextMenu();
  if (!folderName || !indicatorCode) {
    toast("未找到当前原子指标", "error");
    return;
  }
  const data = await api("/api/quality-drilldown/save", {
    method: "POST",
    body: { system: state.selectedSystem, folder_name: folderName, indicator_code: indicatorCode },
  });
  applyDrilldownResults([
    {
      indicator_code: indicatorCode,
      status: data.drilldown_status || "saved",
      status_label: data.drilldown_status_label || DRILLDOWN_STATUS_LABELS.saved,
      generated_at: data.drilldown_generated_at || "",
      saved_at: data.saved_at || "",
    },
  ]);
  toast(`${indicatorCode} 下钻明细 SQL 已更新`, "success");
  return data;
}

async function saveQualityCanvasDrilldownForContextRow() {
  const row = state.layerSqlContextRow || {};
  const folderName = row.folderName || state.currentLayerSqlDetailFolder || state.contextFolder?.name || state.selectedCanvasName || "";
  hideContextMenu();
  if (!folderName) {
    toast("未找到当前画布", "error");
    return;
  }
  toast("正在更新该画布下原子指标的下钻明细 SQL，请稍候");
  const data = await api("/api/quality-drilldown/save-canvas", {
    method: "POST",
    body: { system: state.selectedSystem, folder_name: folderName },
  });
  state.runId = data.run_id;
  setRunProgressMode("quality_drilldown");
  setProgress({ status: "running", percent: 1, current_step: `已提交 ${data.total_atomic || 0} 个原子指标的下钻明细 SQL 更新` });
  $("logsTab").textContent = "等待任务开始";
  startPolling();
  toast("已提交批量更新任务，右侧将实时展示处理进度", "success");
  return data;
}

function setRunProgressMode(mode) {
  state.progressMode = ["script_generation", "canvas_reparse", "quality_drilldown"].includes(mode) ? mode : "qc";
  $("progressTitle").textContent =
    state.progressMode === "script_generation" ? "脚本生成进展" : state.progressMode === "canvas_reparse" ? "画布解析进展" : state.progressMode === "quality_drilldown" ? "下钻明细更新进展" : "校验进展";
}

function isScriptGenerationProgress(progress) {
  return (
    state.progressMode === "script_generation" ||
    SCRIPT_GENERATION_OPERATIONS.includes(progress.result?.operation)
  );
}

function scriptStepStatusLabel(status) {
  return {
    running: "执行中",
    success: "完成",
    warning: "注意",
    failed: "失败",
    info: "记录",
  }[status] || "记录";
}

function resetScriptStepFilter() {
  state.scriptStepFilterDraft = "";
  state.scriptStepFilterQuery = "";
}

function scriptStepFilterText(step) {
  const status = step.status || "info";
  return [
    status,
    scriptStepStatusLabel(status),
    step.title || "执行生成器步骤",
    step.detail || "",
  ].join(" ");
}

function scriptStepMatchesFilter(step, query) {
  const tokens = String(query || "")
    .trim()
    .toLowerCase()
    .split(/\s+/)
    .filter(Boolean);
  if (!tokens.length) return true;
  const text = scriptStepFilterText(step).toLowerCase();
  return tokens.every((token) => text.includes(token));
}

function filterScriptGenerationSteps(steps, query) {
  return steps.filter((step) => scriptStepMatchesFilter(step, query));
}

function applyScriptStepFilter() {
  state.scriptStepFilterQuery = state.scriptStepFilterDraft;
  if (!state.currentScriptGenerationProgress) return;
  $("scriptGenerationResult").innerHTML = renderScriptGenerationResult(state.currentScriptGenerationProgress);
}

function renderScriptGenerationFinalSummary(progress, message) {
  const result = progress.result || {};
  const total = Number(result.indicator_count ?? result.summary_count ?? 0);
  const failed = Number(result.failed_indicator_count ?? result.failed_layer_count ?? 0);
  const completed = Number(result.completed_indicator_count ?? Math.max(0, total - failed));
  const status = progress.status === "success" ? "生成结束" : progress.status === "cancelled" ? "生成已取消" : "生成失败";
  const counts = total > 0
    ? `<div class="script-result-final-counts">共 ${total} 个指标，成功 ${completed} 个，失败 ${failed} 个</div>`
    : "";
  const canvasCounts = result.operation === "system_script_generation"
    ? `<div class="script-result-final-counts">共 ${Number(result.canvas_count || 0)} 个画布，成功 ${Number(result.completed_canvas_count || 0)} 个，失败 ${Number(result.failed_canvas_count || 0)} 个</div>`
    : "";
  return `
    <div class="script-result-message"><strong>${escapeHtml(status)}</strong></div>
    ${canvasCounts}
    ${counts}
    <div class="script-result-final-message">${escapeHtml(message)}</div>`;
}

function renderScriptGenerationResult(progress) {
  const result = progress.result || {};
  const steps = Array.isArray(result.logic_results) && result.logic_results.length
    ? result.logic_results
    : Array.isArray(progress.steps)
      ? progress.steps
      : [];
  const message =
    result.message || (progress.status === "failed" && progress.error ? progress.error : progress.current_step) || "-";
  if (["success", "failed", "cancelled"].includes(progress.status)) {
    return renderScriptGenerationFinalSummary(progress, message);
  }
  if (!steps.length) {
    return `<div class="script-result-message">${escapeHtml(message)}</div>`;
  }
  const filteredSteps = filterScriptGenerationSteps(steps, state.scriptStepFilterQuery);
  const rows = filteredSteps.length ? filteredSteps
    .map((step) => {
      const status = step.status || "info";
      return `
        <div class="script-step-row status-${escapeHtml(status)}">
          <span class="script-step-status">${escapeHtml(scriptStepStatusLabel(status))}</span>
          <div class="script-step-content">
            <strong>${escapeHtml(step.title || "执行生成器步骤")}</strong>
            <small>${escapeHtml(step.detail || "")}</small>
          </div>
        </div>`;
    })
    .join("") : '<div class="script-step-empty">没有匹配的生成步骤</div>';
  const filterCount = state.scriptStepFilterQuery.trim()
    ? `匹配 ${filteredSteps.length} / ${steps.length} 条`
    : `共 ${steps.length} 条`;
  return `
    <div class="script-result-message">${escapeHtml(message)}</div>
    <form class="script-step-filter" data-script-step-filter-form>
      <input
        id="scriptStepFilterInput"
        type="search"
        placeholder="输入状态、标题、表名或指标代码"
        autocomplete="off"
        value="${escapeHtml(state.scriptStepFilterDraft)}"
      />
      <button class="ghost-button" type="submit">查询</button>
      <small>${escapeHtml(filterCount)}</small>
    </form>
    <div class="script-step-list">${rows}</div>`;
}

function updateResultPanelForProgress(progress) {
  const scriptGeneration = isScriptGenerationProgress(progress);
  if (scriptGeneration) {
    state.currentScriptGenerationProgress = progress;
    $("qcResultSummary").classList.add("ui-hidden");
    $("scriptGenerationResult").classList.remove("ui-hidden");
    $("scriptGenerationResult").innerHTML = renderScriptGenerationResult(progress);
  } else {
    state.currentScriptGenerationProgress = null;
    $("qcResultSummary").classList.remove("ui-hidden");
    $("scriptGenerationResult").classList.add("ui-hidden");
    $("scriptGenerationResult").textContent = "等待脚本生成";
  }
}

function updateProgressMetaForProgress(progress) {
  $("currentStep").classList.remove("ui-hidden");
  if (isScriptGenerationProgress(progress) && ["success", "failed", "cancelled"].includes(progress.status)) {
    $("currentStep").textContent = progress.status === "success" ? "生成结束" : statusLabel(progress.status);
    return;
  }
  $("currentStep").textContent =
    progress.status === "failed" && progress.error ? progress.error : progress.current_step || "-";
}

async function loadJobQueueStatus() {
  try {
    const jobs = await api("/api/jobs");
    const queued = (jobs || []).filter((job) => job.state === "queued").length;
    const running = (jobs || []).filter((job) => job.state === "running").length;
    const el = $("runDockQueue");
    if (!el) return;
    el.textContent = queued || running ? `队列 ${queued} 排队 / ${running} 运行` : "";
    el.title = (jobs || []).slice(0, 5).map((job) => `${job.type}:${job.state}`).join("\n");
  } catch {
    // 队列不可用时不影响主界面
  }
}

function updateRunDock(progress) {
  const dock = $("runDock");
  if (!dock) return;
  const status = String(progress.status || "pending");
  const percent = Math.max(0, Math.min(100, Number(progress.percent || 0)));
  const result = progress.result || {};
  const dot = $("runDockDot");
  if (dot) dot.className = `run-dock-dot ${status}`;
  const labels = { pending: "尚未校验", running: "四端校验中", success: "校验完成", failed: "校验失败", cancelled: "已取消" };
  $("runDockLabel").textContent = labels[status] || "校验";
  const bar = $("runDockBar");
  if (bar) bar.style.width = `${percent}%`;
  const summary = [];
  if (result.folder_name) summary.push(result.folder_name);
  if (status === "running") {
    summary.push(progress.current_step || "执行中", `${percent}%`);
  } else if (status === "success" || status === "failed" || status === "cancelled") {
    if (result.indicator_count !== undefined) summary.push(`指标 ${result.indicator_count}`);
    if (result.consistent_count !== undefined) summary.push(`一致 ${result.consistent_count}`);
    if (result.inconsistent_count !== undefined) summary.push(`不一致 ${result.inconsistent_count}`);
    if (result.failed_layer_count !== undefined) summary.push(`异常层 ${result.failed_layer_count}`);
    if (status !== "success" && progress.error) summary.push(progress.error);
  } else {
    summary.push("选择画布并运行后，这里显示本次结果摘要");
  }
  $("runDockMeta").textContent = summary.filter(Boolean).join(" · ");
}

function setProgress(progress) {
  const percent = Math.max(0, Math.min(100, Number(progress.percent || 0)));
  const isScriptGeneration = SCRIPT_GENERATION_OPERATIONS.includes(progress.result?.operation);
  state.lastProgress = progress;
  if (!isScriptGeneration && ["success", "failed", "cancelled"].includes(String(progress.status || ""))) {
    state.lastQcAt = headTimeLabel(new Date());
  }
  if (isScriptGeneration) {
    setRunProgressMode("script_generation");
  } else {
    setRunProgressMode(state.progressMode);
  }
  $("progressBar").style.width = `${percent}%`;
  $("progressPercent").textContent = `${percent}%`;
  $("runStatus").textContent = statusLabel(progress.status);
  const cancelButton = $("cancelRun");
  if (cancelButton) cancelButton.disabled = String(progress.status || "") !== "running";
  const result = progress.result || {};
  updateProgressMetaForProgress(progress);
  updateResultPanelForProgress(progress);
  $("summaryCount").textContent = result.summary_count ?? result.indicator_count ?? 0;
  $("abnormalCount").textContent = result.abnormal_count ?? result.failed_layer_count ?? 0;
  $("consistentCount").textContent = result.consistent_count ?? 0;
  $("inconsistentCount").textContent = result.inconsistent_count ?? 0;
  $("outputPath").textContent = result.summary_path ? result.summary_path.replace(/[/\\][^/\\]+$/, "") : "-";
  if (result.download_url) {
    $("downloadResult").href = result.download_url;
    $("downloadResult").classList.remove("disabled");
  } else {
    $("downloadResult").removeAttribute("href");
    $("downloadResult").classList.add("disabled");
  }
  updateRunDock(progress);
  updateCanvasHead();
  if (!isScriptGeneration) {
    const idle = String(progress.status || "pending") === "pending";
    $("resultPanelIdle")?.classList.toggle("ui-hidden", !idle);
    if (idle) $("qcResultSummary")?.classList.add("ui-hidden");
    else $("qcResultSummary")?.classList.remove("ui-hidden");
  }
}

function statusLabel(status) {
  return {
    pending: "等待",
    running: "运行中",
    success: "完成",
    failed: "失败",
    cancelled: "已取消",
  }[status] || "未开始";
}

function startPolling() {
  clearInterval(state.pollTimer);
  state.pollTimer = setInterval(pollRun, 1000);
  pollRun();
}

async function pollRun() {
  if (!state.runId) return;
  try {
    const progress = await api(`/api/runs/${state.runId}/progress`);
    setProgress(progress);
    const logs = await api(`/api/runs/${state.runId}/logs`);
    $("logsTab").textContent = logs || "";
    const layers = await api(`/api/runs/${state.runId}/layer-results`);
    renderLayers(layers || []);
    const consistency = await api(`/api/runs/${state.runId}/consistency-results`);
    if (state.canvasRows.length) {
      renderCanvasRows(state.canvasRows, layers || [], consistency || []);
    }
    renderConsistency(consistency || []);
    if (["success", "failed", "cancelled"].includes(progress.status)) {
      clearInterval(state.pollTimer);
      if (progress.result?.operation === "quality_drilldown_save") {
        const summary = progress.result.summary || progress.totals || {};
        const failed = Array.isArray(progress.result.failed) ? progress.result.failed.length : Number(summary.failed || 0);
        toast(`画布下钻明细 SQL 更新完成：成功 ${summary.success || 0}，跳过常量 ${summary.skipped_constant || 0}，失败 ${failed}`, failed ? "error" : "success");
        refreshCanvasDrilldownStatus().catch(() => {});
      }
      if (progress.result?.operation === "indicator_list_drilldown") {
        const summary = progress.result.summary || {};
        const failed = Array.isArray(progress.result.failed) ? progress.result.failed.length : Number(summary.failed || 0);
        const isUpdate = progress.result.mode === "update";
        for (const code of state.indicatorListDrilldownCodes || []) {
          delete state.indicatorDrilldownPlatform?.[code];
        }
        state.indicatorListDrilldownCodes = [];
        if ($("indicatorListModal")?.classList.contains("open")) {
          loadIndicatorList().catch(() => {});
        }
        toast(
          `指标清单下钻明细 SQL ${isUpdate ? "更新" : "生成"}完成：生成 ${summary.generated || 0}`
          + `${isUpdate ? `，写回系统 ${summary.updated || 0}` : ""}，失败 ${failed}，跳过 ${summary.skipped || 0}`,
          failed ? "error" : "success",
        );
      }
      if (state.canvasReparseRunId === state.runId) {
        state.canvasReparseRunId = "";
        setCanvasReparseButtonRunning("");
        if (progress.status === "success") {
          await loadInputFolders();
          const count = Number(progress.result?.parsed_canvas_count || 0);
          if (progress.result?.operation === "canvas_menu_reparse") {
            const created = Number(progress.result?.created_canvas_count || 0);
            const hidden = Number(progress.result?.hidden_canvas_count || 0);
            toast(`菜单重新解析完成，共刷新 ${count} 个画布，新增 ${created} 个，隐藏旧画布 ${hidden} 个`, "success");
          } else {
            toast(`画布重新解析完成，共更新 ${count} 个画布`, "success");
          }
        } else {
          toast(progress.error || "菜单或画布重新解析失败", "error");
        }
      }
      if (
        progress.status === "success" &&
        SCRIPT_GENERATION_OPERATIONS.includes(progress.result?.operation) &&
        state.scriptReloadRunId !== state.runId
      ) {
        state.scriptReloadRunId = state.runId;
        if (state.selectedCanvasName) {
          await loadCanvasRows(state.selectedCanvasName);
        }
        const folderName = progress.result?.folder_name || state.currentLayerSqlDetailFolder || state.selectedCanvasName;
        if ($("layerSqlModal").classList.contains("open") && folderName) {
          await reloadLayerSqlDetail(folderName);
        }
        const scriptToast =
          progress.result?.operation === "single_script_generation"
            ? "当前指标四层脚本已更新"
            : progress.result?.operation === "page_script_generation"
              ? "当前页指标四层脚本已更新"
              : progress.result?.operation === "system_script_generation"
                ? `当前系统全部画布四层脚本生成完成：成功 ${Number(progress.result?.completed_canvas_count || 0)} 个，失败 ${Number(progress.result?.failed_canvas_count || 0)} 个`
                : "四层脚本已更新";
        toast(scriptToast, Number(progress.result?.failed_canvas_count || 0) ? "error" : "success");
      }
    }
  } catch (error) {
    clearInterval(state.pollTimer);
    if (state.canvasReparseRunId === state.runId) {
      state.canvasReparseRunId = "";
      setCanvasReparseButtonRunning("");
    }
    toast(error.message);
  }
}

function renderLayers(rows) {
  const root = $("layersTab");
  if (!rows.length) {
    root.innerHTML = '<div class="empty-cell">暂无分层结果</div>';
    return;
  }
  root.innerHTML = rows
    .slice(-40)
    .reverse()
    .map((row) => `
      <div class="layer-row">
        <strong>${escapeHtml(row.indicator_code)} ${escapeHtml(row.layer)}</strong>
        <div>${escapeHtml(row.status)} ${escapeHtml(displayLayerResultValue(row.result_value, isSuccessfulEmptyLayerResult(row)))}</div>
        <small>${escapeHtml(row.error || row.source || "")}</small>
      </div>
    `)
    .join("");
}

function renderConsistency(rows) {
  const root = $("consistencyTab");
  if (!rows.length) {
    root.innerHTML = '<div class="empty-cell">暂无一致性结果</div>';
    return;
  }
  root.innerHTML = rows
    .slice(-40)
    .reverse()
    .map((row) => {
      const diagnosis = row.diagnosis_summary
        ? `<div class="difference-diagnosis">${escapeHtml(row.diagnosis_summary)}</div>`
        : "";
      return `
        <div class="layer-row">
          <strong>${escapeHtml(row.indicator_code)} ${escapeHtml(row.is_consistent === "是" ? "一致" : "不一致")}</strong>
          <div>ADS ${escapeHtml(row.ads_value || "")} / DWS ${escapeHtml(row.dws_value || "")} / HDW ${escapeHtml(row.hdw_value || "")} / ODS ${escapeHtml(row.ods_value || "")}</div>
          <small>${escapeHtml(row.reason || row.check_status || "")}</small>
          ${diagnosis}
        </div>
      `;
    })
    .join("");
}

function hideContextMenu() {
  $("canvasContextMenu").classList.remove("open");
  $("indicatorRowContextMenu").classList.remove("open");
  $("datafactoryJobContextMenu").classList.remove("open");
  $("odrJobContextMenu").classList.remove("open");
  $("indicatorListContextMenu").classList.remove("open");
}

function positionContextMenu(menu, x, y) {
  const left = Math.min(x, window.innerWidth - menu.offsetWidth - 8);
  const top = Math.min(y, window.innerHeight - menu.offsetHeight - 8);
  menu.style.left = `${Math.max(8, left)}px`;
  menu.style.top = `${Math.max(8, top)}px`;
}

function showContextMenu(x, y, folder) {
  state.contextFolder = folder;
  const menu = $("canvasContextMenu");
  hideContextMenu();
  menu.classList.add("open");
  positionContextMenu(menu, x, y);
}

function showIndicatorRowContextMenu(x, y, row) {
  state.layerSqlContextRow = row;
  const menu = $("indicatorRowContextMenu");
  hideContextMenu();
  menu.classList.add("open");
  positionContextMenu(menu, x, y);
}

function showDatafactoryJobContextMenu(x, y, row) {
  state.datafactoryJobContextRow = row;
  const menu = $("datafactoryJobContextMenu");
  hideContextMenu();
  menu.classList.add("open");
  positionContextMenu(menu, x, y);
}

function showOdrJobContextMenu(x, y, row) {
  state.odrJobContextRow = row;
  const menu = $("odrJobContextMenu");
  hideContextMenu();
  menu.classList.add("open");
  positionContextMenu(menu, x, y);
}

function showIndicatorListContextMenu(x, y, row) {
  state.indicatorListContextRow = row;
  const menu = $("indicatorListContextMenu");
  const atomic = String(row?.indicatorType || "") === "原子";
  const rowButtons = [
    "generateIndicatorListRowDrilldownMenu",
    "updateIndicatorListRowDrilldownMenu",
  ];
  for (const id of rowButtons) {
    const button = $(id);
    if (button) {
      button.disabled = !atomic;
      button.title = atomic ? "" : "仅原子指标支持生成下钻明细 SQL";
    }
  }
  hideContextMenu();
  menu.classList.add("open");
  positionContextMenu(menu, x, y);
}

function openLayerSqlModal(compact = false) {
  $("modalBackdrop").classList.add("open");
  if (compact) {
    $("layerSqlModal").classList.add("compact");
  } else {
    $("layerSqlModal").classList.remove("compact");
  }
  $("layerSqlModal").classList.add("open");
}

function closeLayerSqlModal() {
  $("modalBackdrop").classList.remove("open");
  $("layerSqlModal").classList.remove("open");
  $("layerSqlModal").classList.remove("compact");
  state.currentLayerSql = "";
  state.currentSourceSql = "";
  state.currentLayerSqlDetail = { columns: [], rows: [] };
  state.layerSqlSearchQuery = "";
  state.layerSqlContextRow = null;
  state.layerSqlBrowserRow = null;
  hideContextMenu();
}

function dependencyStatusLabel(status) {
  return { resolved: "已解析", partial: "部分解析", absent: "缺少 SQL" }[status] || "待确认";
}

function dependencyStatusBadge(status) {
  const normalized = ["resolved", "partial", "absent"].includes(status) ? status : "partial";
  return `<span class="dependency-status ${normalized}">${escapeHtml(dependencyStatusLabel(normalized))}</span>`;
}

function dependencyTableCell(layerData, mode = "tables") {
  const tables = layerData?.tables || [];
  if (!tables.length) return '<span class="muted">—</span>';
  if (mode === "tables") {
    return `<div class="dependency-cell-list">${tables.map((table) => `<code>${escapeHtml(table.name || "")}</code>`).join("")}</div>`;
  }
  return `<div class="dependency-cell-list">${tables.map((table) => `
    <div><code>${escapeHtml(table.name || "")}</code><div class="dependency-field-list">${escapeHtml((table.fields || []).join(", ") || "未识别引用字段")}</div></div>`).join("")}</div>`;
}

function dependencySearchText(row, layers = LAYER_KEYS.map((layer) => layer.toUpperCase())) {
  return [
    row.config_indicator_code, row.config_indicator_name, row.atomic_indicator_code, row.atomic_indicator_name,
    ...layers.flatMap((layer) => (row.layers?.[layer]?.tables || []).flatMap((table) => [table.name, ...(table.fields || [])])),
  ].map((value) => String(value || "").toLowerCase()).join(" ");
}

function filteredDependencyRows() {
  const rows = state.canvasDependencies?.rows || [];
  const tokens = state.dependencySearch.trim().toLowerCase().split(/\s+/).filter(Boolean);
  const selectedLayers = state.dependencyLayer ? [state.dependencyLayer] : ["ADS", "DWS", "HDW", "ODS"];
  return rows.filter((row) => {
    const effectiveStatus = state.dependencyLayer
      ? (row.layers?.[state.dependencyLayer]?.status || "absent")
      : row.parsing_status;
    if (state.dependencyStatus && effectiveStatus !== state.dependencyStatus) return false;
    const text = dependencySearchText(row, selectedLayers);
    return tokens.every((token) => text.includes(token));
  });
}

function paginateDependencies(rows) {
  const pageCount = Math.max(1, Math.ceil(rows.length / state.dependencyPageSize));
  state.dependencyPage = Math.min(Math.max(1, state.dependencyPage), pageCount);
  const start = (state.dependencyPage - 1) * state.dependencyPageSize;
  $("dependencyPageInfo").textContent = `共 ${rows.length} 条`;
  $("dependencyPageNo").textContent = `${state.dependencyPage} / ${pageCount}`;
  $("dependencyPrevPage").disabled = state.dependencyPage <= 1;
  $("dependencyNextPage").disabled = state.dependencyPage >= pageCount;
  return rows.slice(start, start + state.dependencyPageSize);
}

function dependencySummaryRows() {
  const data = state.canvasDependencies || {};
  const layer = state.dependencyLayer || "ADS";
  const tokens = state.dependencySearch.trim().toLowerCase().split(/\s+/).filter(Boolean);
  const rows = (data.layers?.[layer] || []).map((item, index) => ({
    id: `table-${index}`,
    table: item.table,
    fields: item.fields || [],
    indicators: item.indicators || [],
    status: Number(item.unresolved_count || 0) ? "partial" : "resolved",
    note: Number(item.unresolved_count || 0) ? `${item.unresolved_count} 个引用待确认` : "",
  }));
  const sourceRows = new Map((data.rows || []).map((row) => [String(row.id), row]));
  (data.unresolved_items || []).filter((item) => item.layer === layer).forEach((item, index) => {
    const source = sourceRows.get(String(item.row_id)) || {};
    rows.push({
      id: `unresolved-${index}`,
      table: "—",
      fields: [],
      indicators: [{ code: item.atomic_indicator_code || "", name: source.atomic_indicator_name || item.atomic_indicator_name || "" }],
      status: item.kind === "absent_sql" ? "absent" : "partial",
      note: item.message || "无法解析",
    });
  });
  return rows.filter((row) => {
    if (state.dependencyStatus && row.status !== state.dependencyStatus) return false;
    const text = [row.table, ...row.fields, ...row.indicators.flatMap((indicator) => [indicator.code, indicator.name]), row.note].join(" ").toLowerCase();
    return tokens.every((token) => text.includes(token));
  });
}

function renderDependencySummaryView() {
  const rows = dependencySummaryRows();
  const page = paginateDependencies(rows);
  $("canvasDependencyTable").innerHTML = `
    <table class="dependency-table">
      <thead><tr><th>表名</th><th>引用字段</th><th>依赖指标</th><th>解析状态</th><th>说明</th></tr></thead>
      <tbody>${page.length ? page.map((row) => `
        <tr>
          <td><code>${escapeHtml(row.table)}</code></td>
          <td class="dependency-field-list">${escapeHtml(row.fields.join(", ") || "—")}</td>
          <td><div class="dependency-cell-list">${row.indicators.map((indicator) => `<span><code>${escapeHtml(indicator.code || "—")}</code>${indicator.name ? ` · ${escapeHtml(indicator.name)}` : ""}</span>`).join("") || "—"}</div></td>
          <td>${dependencyStatusBadge(row.status)}</td>
          <td>${escapeHtml(row.note || "—")}</td>
        </tr>`).join("") : '<tr><td colspan="5" class="empty-cell">当前筛选条件下没有依赖记录</td></tr>'}</tbody>
    </table>`;
}

function dependencyExpandedDetail(row) {
  return `<div class="dependency-detail-panel">${["ADS", "DWS", "HDW", "ODS"].map((layer) => {
    const data = row.layers?.[layer] || {};
    const unresolved = data.unresolved || [];
    return `<section class="dependency-detail-layer"><strong>${layer} · ${dependencyStatusLabel(data.status)}</strong>
      <small>来源状态：${escapeHtml(data.source_status || "未记录")}</small>
      <small>表：${escapeHtml((data.tables || []).map((table) => table.name).join(", ") || "—")}</small>
      <small>字段：${escapeHtml((data.tables || []).flatMap((table) => table.fields || []).join(", ") || "—")}</small>
      ${unresolved.map((item) => `<small class="dependency-unresolved">${escapeHtml(item.message || "无法解析")}</small>`).join("")}
    </section>`;
  }).join("")}</div>`;
}

function renderDependencyDictionaryView() {
  const rows = filteredDependencyRows();
  const page = paginateDependencies(rows);
  $("canvasDependencyTable").innerHTML = `
    <table class="dependency-table dictionary">
      <thead>
        <tr><th rowspan="2">详情</th><th rowspan="2" class="sticky-one">画布配置指标</th><th rowspan="2" class="sticky-two">原子指标</th><th rowspan="2">解析状态</th>${["ADS", "DWS", "HDW", "ODS"].map((layer) => `<th colspan="2">${layer}</th>`).join("")}</tr>
        <tr>${["ADS", "DWS", "HDW", "ODS"].map((layer) => `<th>表</th><th${layer === "ADS" ? "" : ' class="dependency-wide-field-column"'}>字段</th>`).join("")}</tr>
      </thead>
      <tbody>${page.length ? page.map((row) => {
        const expanded = state.expandedDependencyRows.has(String(row.id));
        const displayStatus = state.dependencyLayer ? (row.layers?.[state.dependencyLayer]?.status || "absent") : row.parsing_status;
        return `<tr data-dependency-row="${escapeHtml(row.id)}">
          <td><button class="ghost-button dependency-expand-button" type="button" data-expand-dependency="${escapeHtml(row.id)}" aria-expanded="${expanded}">${expanded ? "收起" : "展开"}</button></td>
          <td class="sticky-one"><code>${escapeHtml(row.config_indicator_code || "—")}</code><div>${escapeHtml(row.config_indicator_name || "")}</div></td>
          <td class="sticky-two"><code>${escapeHtml(row.atomic_indicator_code || "—")}</code><div>${escapeHtml(row.atomic_indicator_name || "")}</div></td>
          <td>${dependencyStatusBadge(displayStatus)}</td>
          ${["ADS", "DWS", "HDW", "ODS"].map((layer) => `<td>${dependencyTableCell(row.layers?.[layer], "tables")}</td><td${layer === "ADS" ? "" : ' class="dependency-wide-field-column"'}>${dependencyTableCell(row.layers?.[layer], "fields")}</td>`).join("")}
        </tr>${expanded ? `<tr class="dependency-detail-row"><td colspan="12">${dependencyExpandedDetail(row)}</td></tr>` : ""}`;
      }).join("") : '<tr><td colspan="12" class="empty-cell">当前筛选条件下没有指标依赖记录</td></tr>'}</tbody>
    </table>`;
}

function renderCanvasDependencies() {
  const data = state.canvasDependencies;
  if (!data) return;
  const summary = data.summary || {};
  const layerTableCounts = summary.layer_table_counts || {};
  const cards = [
    ["画布配置指标", summary.config_indicator_count], ["原子指标", summary.atomic_indicator_count],
    ["依赖ADS表", layerTableCounts.ADS], ["依赖DWS表", layerTableCounts.DWS],
    ["依赖HDW表", layerTableCounts.HDW], ["依赖ODS表", layerTableCounts.ODS],
    ["引用字段", summary.field_count],
    ["已读取 SQL", summary.parsed_sql_count], ["未解析项", summary.unresolved_count],
  ];
  $("canvasDependencySummary").innerHTML = cards.map(([label, value]) => `<div class="dependency-summary-card"><span>${escapeHtml(label)}</span><strong>${Number(value || 0)}</strong></div>`).join("");
  document.querySelectorAll("[data-dependency-view]").forEach((button) => {
    const selected = button.dataset.dependencyView === state.dependencyView;
    button.classList.toggle("selected", selected);
    button.setAttribute("aria-selected", selected ? "true" : "false");
    button.tabIndex = selected ? 0 : -1;
  });
  const summaryMode = state.dependencyView === "summary";
  $("dependencyLayerTabs").classList.toggle("ui-hidden", !summaryMode);
  $("exportDependencyExcel").classList.toggle("ui-hidden", summaryMode);
  document.querySelectorAll("[data-dependency-layer]").forEach((button) => {
    const selected = button.dataset.dependencyLayer === (state.dependencyLayer || "ADS");
    button.classList.toggle("selected", selected);
    button.setAttribute("aria-selected", selected ? "true" : "false");
    button.tabIndex = selected ? 0 : -1;
  });
  $("canvasDependencyTable").setAttribute(
    "aria-labelledby",
    summaryMode
      ? `dependencySummaryViewTab ${{ ADS: "dependencyAdsTab", DWS: "dependencyDwsTab", HDW: "dependencyHdwTab", ODS: "dependencyOdsTab" }[state.dependencyLayer || "ADS"]}`
      : "dependencyDictionaryViewTab",
  );
  $("dependencyLayerFilter").value = state.dependencyLayer;
  $("dependencyStatusFilter").value = state.dependencyStatus;
  $("dependencySearch").value = state.dependencySearch;
  if (summaryMode) renderDependencySummaryView();
  else renderDependencyDictionaryView();
}

function openCanvasDependencyModal() {
  const returnFocus = document.querySelector("#canvasTree .tree-item.active") || $("canvasTree") || document.activeElement;
  closeAllModals();
  state.dependencyReturnFocus = returnFocus;
  $("modalBackdrop").classList.add("open");
  $("canvasDependencyModal").classList.add("open");
  setTimeout(() => $("dependencySearch")?.focus(), 0);
}

function trapCanvasDependencyFocus(event) {
  if (event.key !== "Tab") return;
  const modal = $("canvasDependencyModal");
  if (!modal?.classList.contains("open")) return;
  const focusable = [...modal.querySelectorAll('button:not([disabled]), input:not([disabled]), select:not([disabled]), [href], [tabindex]:not([tabindex="-1"])')]
    .filter((element) => element.getAttribute("aria-hidden") !== "true" && element.offsetParent !== null);
  if (!focusable.length) return;
  const first = focusable[0];
  const last = focusable[focusable.length - 1];
  if (event.shiftKey && document.activeElement === first) {
    event.preventDefault();
    last.focus();
  } else if (!event.shiftKey && document.activeElement === last) {
    event.preventDefault();
    first.focus();
  }
}

function closeCanvasDependencyModal() {
  const modal = $("canvasDependencyModal");
  const wasOpen = modal?.classList.contains("open");
  modal?.classList.remove("open");
  if (wasOpen) {
    state.dependencyRequestToken += 1;
    state.dependencyRequestController?.abort();
    state.dependencyRequestController = null;
    state.dependencyExportToken += 1;
    state.dependencyExportController?.abort();
    state.dependencyExportController = null;
    if ($("exportDependencyExcel")) {
      $("exportDependencyExcel").disabled = false;
      $("exportDependencyExcel").textContent = "导出 Excel";
    }
  }
  $("modalBackdrop")?.classList.remove("open");
  state.expandedDependencyRows.clear();
  if (wasOpen && state.dependencyReturnFocus?.isConnected) {
    state.dependencyReturnFocus.focus();
  }
  if (wasOpen) state.dependencyReturnFocus = null;
}

function dependencyRequestMatches({ token, generation, system, folder, environmentKey, controller }) {
  return token === state.dependencyRequestToken
    && !controller.signal.aborted
    && generation === state.environmentGeneration
    && system === state.selectedSystem
    && folder === state.contextFolder?.name
    && environmentKey === state.environments.active_profile
    && $("canvasDependencyModal")?.classList.contains("open");
}

async function loadCanvasDependenciesForContextFolder() {
  const folder = state.contextFolder;
  if (!folder?.name) {
    toast("未选择画布");
    return;
  }
  hideContextMenu();
  state.canvasDependencies = null;
  state.dependencyView = "summary";
  state.dependencyLayer = "ADS";
  state.dependencySearch = "";
  state.dependencyStatus = "";
  state.dependencyPage = 1;
  openCanvasDependencyModal();
  state.dependencyRequestController?.abort();
  const controller = new AbortController();
  state.dependencyRequestController = controller;
  const requestToken = ++state.dependencyRequestToken;
  const requestGeneration = state.environmentGeneration;
  const requestSystem = state.selectedSystem;
  const requestFolder = folder.name;
  const requestEnvironmentKey = state.environments.active_profile || "";
  $("canvasDependencyMeta").textContent = `${folder.name} / 正在读取最终保存的指标四层脚本明细`;
  $("canvasDependencySummary").innerHTML = "";
  $("canvasDependencyTable").innerHTML = '<div class="empty-cell">正在分析表和字段依赖</div>';
  try {
    const data = await api(`/api/canvas-dependencies?system=${encodeURIComponent(requestSystem)}&folder=${encodeURIComponent(requestFolder)}&environment_key=${encodeURIComponent(requestEnvironmentKey)}`, { signal: controller.signal });
    if (!dependencyRequestMatches({
      token: requestToken, generation: requestGeneration, system: requestSystem,
      folder: requestFolder, environmentKey: requestEnvironmentKey, controller,
    })) return;
    if (!responseMatchesEnvironment(data, requestEnvironmentKey)) {
      $("canvasDependencyTable").innerHTML = '<div class="validation-summary fail"><strong>环境已变化</strong><span>服务端当前环境与本页面不一致，请刷新环境后重试。</span></div>';
      return;
    }
    state.canvasDependencies = data;
    $("canvasDependencyMeta").textContent = `${data.folder_name} / ${data.file_name} / 只读分析`;
    renderCanvasDependencies();
  } catch (error) {
    if (error.name === "AbortError" || !dependencyRequestMatches({
      token: requestToken, generation: requestGeneration, system: requestSystem,
      folder: requestFolder, environmentKey: requestEnvironmentKey, controller,
    })) return;
    $("canvasDependencyTable").innerHTML = `<div class="validation-summary fail"><strong>加载失败</strong><span>${escapeHtml(error.message)}</span></div>`;
    toast(error.message, "error");
  } finally {
    if (requestToken === state.dependencyRequestToken) state.dependencyRequestController = null;
  }
}

async function exportCanvasDependencyExcel() {
  const folderName = state.canvasDependencies?.folder_name || state.contextFolder?.name || "";
  if (!folderName) return;
  const button = $("exportDependencyExcel");
  state.dependencyExportController?.abort();
  const controller = new AbortController();
  state.dependencyExportController = controller;
  const exportToken = ++state.dependencyExportToken;
  const exportGeneration = state.environmentGeneration;
  const exportSystem = state.selectedSystem;
  const exportEnvironmentKey = state.environments.active_profile || "";
  button.disabled = true;
  button.textContent = "正在导出…";
  try {
    const response = await fetch("/api/canvas-dependencies/export", {
      method: "POST",
      signal: controller.signal,
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        system: exportSystem,
        environment_key: exportEnvironmentKey,
        folder_name: folderName,
        search: state.dependencySearch,
        layer: state.dependencyLayer,
        status: state.dependencyStatus,
      }),
    });
    if (!response.ok) {
      const payload = await response.json().catch(() => ({}));
      throw new Error(payload.error || `导出失败（HTTP ${response.status}）`);
    }
    const responseEnvironmentKey = response.headers.get("X-Environment-Key") || "";
    if (exportEnvironmentKey && responseEnvironmentKey !== exportEnvironmentKey) {
      throw new Error("当前环境已变化，已取消本次导出，请重新打开依赖列表");
    }
    const blob = await response.blob();
    if (
      exportToken !== state.dependencyExportToken
      || controller.signal.aborted
      || exportGeneration !== state.environmentGeneration
      || exportSystem !== state.selectedSystem
      || exportEnvironmentKey !== state.environments.active_profile
      || folderName !== (state.canvasDependencies?.folder_name || state.contextFolder?.name || "")
      || !$("canvasDependencyModal")?.classList.contains("open")
    ) return;
    const url = URL.createObjectURL(blob);
    const link = document.createElement("a");
    link.href = url;
    link.download = `指标依赖字典_${folderName.replace(/[\\/:*?"<>|]/g, "_")}.xlsx`;
    document.body.appendChild(link);
    link.click();
    link.remove();
    URL.revokeObjectURL(url);
    toast("指标依赖字典已导出", "success");
  } catch (error) {
    if (error.name !== "AbortError" && exportToken === state.dependencyExportToken) throw error;
  } finally {
    if (exportToken === state.dependencyExportToken) {
      state.dependencyExportController = null;
      button.disabled = false;
      button.textContent = "导出 Excel";
    }
  }
}

function openDatafactoryJobsModal() {
  closeFloatingMenus();
  closeLayerSqlModal();
  closeDatafactoryScriptModal();
  closeOdrJobsModal();
  closeOdrScriptModal();
  closeUpgradeNotesModal();
  closeUserManualModal();
  closeEnvironmentNameModal();
  $("modalBackdrop").classList.add("open");
  $("datafactoryJobsModal").classList.add("open");
  setTimeout(() => $("datafactoryJobsSearch")?.focus(), 0);
  loadDatafactoryJobs().catch((error) => {
    renderDatafactoryJobs(error.message || "DF 作业清单加载失败");
    toast(error.message, "error");
  });
}

function closeDatafactoryJobsModal() {
  closeDatafactoryScriptModal();
  $("datafactoryJobsModal").classList.remove("open");
  $("modalBackdrop").classList.remove("open");
  state.datafactoryJobContextRow = null;
  hideContextMenu();
}

function openUserManualModal() {
  closeLayerSqlModal();
  closeDatafactoryJobsModal();
  closeDatafactoryScriptModal();
  closeOdrJobsModal();
  closeOdrScriptModal();
  closeUpgradeNotesModal();
  $("modalBackdrop").classList.add("open");
  $("userManualModal").classList.add("open");
}

function closeUserManualModal() {
  $("userManualModal").classList.remove("open");
  $("modalBackdrop").classList.remove("open");
}

function openUpgradeNotesModal() {
  closeFloatingMenus();
  closeLayerSqlModal();
  closeDatafactoryJobsModal();
  closeDatafactoryScriptModal();
  closeOdrJobsModal();
  closeOdrScriptModal();
  closeUserManualModal();
  closeEnvironmentNameModal();
  $("modalBackdrop").classList.add("open");
  $("upgradeNotesModal").classList.add("open");
}

function closeUpgradeNotesModal() {
  $("upgradeNotesModal").classList.remove("open");
  $("modalBackdrop").classList.remove("open");
}

function closeAllModals() {
  closeCanvasDependencyModal();
  closeLayerSqlModal();
  closeDrilldownSqlModal();
  closeDatafactoryJobsModal();
  closeDatafactoryScriptModal();
  closeOdrJobsModal();
  closeOdrScriptModal();
  closeIndicatorListModal();
  closeUpgradeNotesModal();
  closeUserManualModal();
  closeEnvironmentNameModal();
  closeEnvironmentManagementModal();
}

function findCanvasRow(code) {
  return state.canvasRows.find((row) => row.code === code);
}

function quoteSqlString(value) {
  return `'${String(value ?? "").replaceAll("'", "''")}'`;
}

function endOfDayIfDateOnly(value) {
  const text = String(value ?? "").trim();
  return /^\d{4}-\d{2}-\d{2}$/.test(text) ? `${text} 23:59:59` : text;
}

function normalizeSqlList(value, quoteItems = false) {
  const values = Array.isArray(value)
    ? value
    : String(value ?? "")
        .split(",")
        .map((item) => item.trim())
        .filter(Boolean);
  return values.map((item) => (quoteItems ? quoteSqlString(item) : String(item))).join(",");
}

function replaceSchemaPlaceholder(sql, placeholder, schema) {
  const normalizedSchema = String(schema || "").trim();
  if (normalizedSchema) {
    return sql.replaceAll(`${placeholder}.`, `${normalizedSchema}.`).replaceAll(placeholder, normalizedSchema);
  }
  return sql.replaceAll(`${placeholder}.`, "").replaceAll(placeholder, "");
}

function layerSchema(layer) {
  const normalizedLayer = String(layer || "").toLowerCase();
  if (normalizedLayer === "ads" || normalizedLayer === "dws") return valueOf("odrSchema");
  if (normalizedLayer === "hdw" || normalizedLayer === "ods") return valueOf("hdwSchema");
  return "";
}

function renderSqlWithCurrentParams(sql, layer) {
  const params = inputPayload().params;
  const replacements = {
    "@kssj": quoteSqlString(params.start || ""),
    "@jssj": quoteSqlString(endOfDayIfDateOnly(params.end || "")),
    "@hospital_key": normalizeSqlList(params.hospital_key || "-1", false),
    "@hospital_soid": normalizeSqlList(params.hospital_soid?.length ? params.hospital_soid : "-1", true),
    "@PC_HOSP_SCOPE_SOID": normalizeSqlList(params.hospital_soid?.length ? params.hospital_soid : "-1", true),
  };
  let rendered = String(sql || "");
  for (const [placeholder, value] of Object.entries(replacements)) {
    rendered = rendered.replaceAll(placeholder, value);
  }
  const schema = layerSchema(layer);
  rendered = replaceSchemaPlaceholder(rendered, "@HDW_SCHEMA", schema);
  rendered = replaceSchemaPlaceholder(rendered, "@ODS_SCHEMA", schema);
  return rendered;
}

function stripSqlComments(sql) {
  return String(sql || "")
    .replace(/\/\*[\s\S]*?\*\//g, " ")
    .replace(/--.*$/gm, " ");
}

function normalizeSqlTableName(tableName) {
  let text = String(tableName || "").trim();
  if (!text || text.startsWith("(")) return "";
  text = text.split(/\s+/)[0].replace(/[;,)]$/g, "").replace(/^[`"\[]|[`"\]]$/g, "");
  if (!text || text.includes("@")) return "";
  const parts = text.split(".").map((item) => item.replace(/^[`"\[]|[`"\]]$/g, "").trim()).filter(Boolean);
  text = parts.length ? parts[parts.length - 1] : text;
  const upper = text.toUpperCase();
  if (["SELECT", "WHERE", "ON", "VALUES", "SET", "AS"].includes(upper)) return "";
  return upper;
}

function extractSqlTableReferences(sql) {
  const cleaned = stripSqlComments(sql);
  const tableReferences = [];
  const seen = new Set();
  const pattern = /\b(from|join|update|into|delete\s+from)\s+([`"\[]?[A-Za-z_][A-Za-z0-9_@$]*[`"\]]?(?:\.[`"\[]?[A-Za-z_][A-Za-z0-9_@$]*[`"\]]?)?)/gi;
  let match;
  while ((match = pattern.exec(cleaned)) !== null) {
    const tableName = normalizeSqlTableName(match[2]);
    if (!tableName || seen.has(tableName)) continue;
    seen.add(tableName);
    const role = match[1].toLowerCase().includes("join") ? "join" : "primary";
    tableReferences.push({ name: tableName, role });
  }
  return tableReferences;
}

function extractSqlTableNames(sql) {
  return extractSqlTableReferences(sql).map((table) => table.name);
}

function renderSqlTableLinks(sql) {
  const tables = extractSqlTableReferences(sql);
  if (!tables.length) {
    return '<div class="cell-sql-source-tables"><span>依赖表清单：</span><em>未识别用表</em></div>';
  }
  return `<div class="cell-sql-source-tables">
    <span>依赖表清单：</span>
    ${tables.map((table) => {
      const role = table.role === "join" ? "join" : "primary";
      const roleLabel = role === "join" ? "关联" : "主表";
      return `<button class="source-table-button ${role}" type="button" data-source-table="${escapeHtml(table.name)}" data-source-table-role="${role}" title="${escapeHtml(roleLabel)}">${escapeHtml(table.name)}<small>${roleLabel}</small></button>`;
    }).join("")}
  </div>`;
}

function renderLayerSqlMeta(row, layerName) {
  return `<span class="layer-sql-meta-text">${escapeHtml(row.code || "")} / ${escapeHtml(row.name || "-")} / </span><strong class="layer-sql-level">${escapeHtml(layerName)}层</strong>`;
}

function renderCellLayerSql(row, layer, target = $("layerSqlBody")) {
  const layerName = layer.toUpperCase();
  const rawSql = String((row.layerSql || {})[layer] || "").trim();
  const sql = renderSqlWithCurrentParams(rawSql, layer);
  state.currentLayerSql = sql;
  state.currentSourceSql = "";
  state.currentLayerSqlDetail = { columns: [], rows: [] };
  state.layerSqlSearchQuery = "";
  $("layerSqlBody").classList.remove("layer-sql-detail-body");
  $("layerSqlMeta").innerHTML = renderLayerSqlMeta(row, layerName);
  const sqlOnly = layer === "ods";
  if (!target) return;
  target.innerHTML = rawSql
    ? `<div class="cell-sql-panel${sqlOnly ? " sql-only" : ""}">
        ${sqlOnly ? "" : `<div class="cell-sql-toolbar">
          ${renderSqlTableLinks(sql)}
        </div>
        <div id="sourceSqlPanel" class="cell-sql-source-panel ui-hidden"></div>`}
        <div class="script-block-shell">
          <button class="ghost-button script-block-copy" type="button" data-copy-layer-sql>复制脚本</button>
          <pre class="cell-sql-pre">${escapeHtml(sql)}</pre>
        </div>
      </div>`
    : `<div class="empty-cell">未找到该层计算SQL</div>`;
}

function layerSqlAvailable(row) {
  return Object.fromEntries(
    LAYER_KEYS.map((layer) => [layer, Boolean(String((row.layerSql || {})[layer] || "").trim())])
  );
}

function renderLayerSqlBrowser(row, activeLayer = "ads") {
  const availability = layerSqlAvailable(row);
  const available = LAYER_KEYS.filter((layer) => availability[layer]);
  const selected = availability[activeLayer] ? activeLayer : available[0] || "ads";
  state.layerSqlBrowserRow = row;
  $("layerSqlBody").classList.remove("layer-sql-detail-body");
  $("layerSqlBody").innerHTML = `
    <div class="layer-sql-layer-tabs" role="tablist" aria-label="四层计算SQL">
      ${LAYER_KEYS.map((layer) => `<button class="layer-sql-layer-tab${layer === selected ? " active" : ""}" type="button" role="tab" data-layer-sql-tab="${layer}" aria-selected="${layer === selected ? "true" : "false"}" ${availability[layer] ? "" : "disabled"} title="${availability[layer] ? `查看 ${LAYER_LABELS[layer]} 层计算 SQL` : `${LAYER_LABELS[layer]} 层未生成计算 SQL`}">${LAYER_LABELS[layer]} 层</button>`).join("")}
      <span class="layer-sql-layer-note">${available.length} / 4 层已生成</span>
    </div>
    <div id="layerSqlPane" class="layer-sql-pane"></div>`;
  const pane = $("layerSqlPane");
  if (!available.length) {
    $("layerSqlMeta").innerHTML = renderLayerSqlMeta(row, "四层");
    if (pane) pane.innerHTML = '<div class="empty-cell">该指标尚未生成四层计算 SQL</div>';
    return;
  }
  renderCellLayerSql(row, selected, pane);
}

function openLayerSqlForRow(row) {
  if (!row) return;
  state.layerSqlContextRow = {
    folderName: state.selectedCanvasName || "",
    indicatorCode: row.code || "",
  };
  openLayerSqlModal(true);
  renderLayerSqlBrowser(row, "ads");
}

function setSourceSqlPanelExpanded(panel, expanded) {
  const container = panel?.closest(".cell-sql-panel");
  if (!container) return;
  if (expanded) {
    container.classList.add("source-open");
  } else {
    container.classList.remove("source-open");
  }
}

function missingSourceSqlPanel(table, role, message) {
  if (role === "join") {
    return `<div class="validation-summary source-sql-note"><strong>关联表未找到独立抽取脚本</strong><span>${escapeHtml(table)} 是当前计算 SQL 的 JOIN 关联表，当前 source_sql 库未纳入它的独立抽取脚本。请优先查看主表或已存在抽取脚本的关联表；原始提示：${escapeHtml(message)}</span></div>`;
  }
  return `<div class="validation-summary fail"><strong>未找到抽取脚本</strong><span>${escapeHtml(message)}</span></div>`;
}

async function openSourceSqlForTable(tableName, role = "primary") {
  const table = String(tableName || "").trim();
  const tableRole = role === "join" ? "join" : "primary";
  const panel = $("sourceSqlPanel");
  if (!table || !panel) return;
  state.currentSourceSql = "";
  setSourceSqlPanelExpanded(panel, true);
  panel.classList.remove("ui-hidden");
  panel.innerHTML = `<div class="source-sql-loading">正在读取 ${escapeHtml(table)} 的抽取脚本...</div>`;
  try {
    const data = await api(`/api/source-sql?table=${encodeURIComponent(table)}`);
    const sourceSql = String(data.source_sql || "");
    state.currentSourceSql = sourceSql;
    panel.innerHTML = `
      <div class="source-sql-head">
        <strong>${escapeHtml(data.table || table)} 抽取脚本</strong>
        <span>${escapeHtml(data.source || "")}</span>
      </div>
      <div class="script-block-shell source-script-block">
        <button class="ghost-button script-block-copy" type="button" data-copy-source-sql>复制脚本</button>
        <pre class="source-sql-pre">${escapeHtml(sourceSql)}</pre>
      </div>`;
  } catch (error) {
    state.currentSourceSql = "";
    panel.innerHTML = missingSourceSqlPanel(table, tableRole, error.message || error);
  }
}

async function copyTextToClipboard(text, successMessage = "脚本已复制") {
  const value = String(text || "");
  if (!value) {
    toast("没有可复制的脚本");
    return;
  }
  try {
    let clipboardError = null;
    if (navigator.clipboard && window.isSecureContext) {
      try {
        await navigator.clipboard.writeText(value);
        toast(successMessage);
        return;
      } catch (error) {
        clipboardError = error;
      }
    }
    const textarea = document.createElement("textarea");
    textarea.value = value;
    textarea.setAttribute("readonly", "");
    textarea.style.position = "fixed";
    textarea.style.left = "-9999px";
    document.body.appendChild(textarea);
    textarea.select();
    const copied = document.execCommand("copy");
    document.body.removeChild(textarea);
    if (!copied) throw clipboardError || new Error("浏览器未允许复制");
    toast(successMessage);
  } catch (error) {
    toast(`复制失败：${error.message || error}`);
  }
}

async function copyLayerSqlScript() {
  await copyTextToClipboard(state.currentLayerSql, "计算脚本已复制");
}

async function copySourceSqlScript() {
  await copyTextToClipboard(state.currentSourceSql, "抽取脚本已复制");
}

function openLayerSqlForResultCell(event) {
  const drilldownCell = event.target.closest("td.drilldown-cell");
  if (drilldownCell) {
    const drilldownRowNode = drilldownCell.closest("tr[data-code]");
    const drilldownRow = drilldownRowNode ? findCanvasRow(drilldownRowNode.dataset.code || "") : null;
    openStoredDrilldownSql(drilldownRow).catch((error) => toast(error.message));
    return;
  }
  const cell = event.target.closest("td.result-cell[data-layer]");
  if (!cell) return;
  const rowNode = cell.closest("tr[data-code]");
  const layer = cell.dataset.layer;
  const row = rowNode ? findCanvasRow(rowNode.dataset.code || "") : null;
  if (!row || !layer) {
    toast("未找到当前原子指标");
    return;
  }
  openLayerSqlModal(true);
  renderCellLayerSql(row, layer);
}

function layerColumnClass(column) {
  if (column === "原子指标代码" || column === "关联画布配置指标代码" || column === "画布ID" || column === "screen_id") return "code-cell";
  if (column.endsWith("状态")) return "status-cell";
  if (column.endsWith("脚本信息")) return "sql-cell";
  if (column.includes("错误")) return "error-cell";
  if (column.includes("名称") || column === "事实表" || column === "度量值" || column === "脚本文件") return "name-cell";
  return "";
}

function layerSqlRowText(row, columns) {
  return columns.map((column) => String(row[column] || "")).join(" ").toLowerCase();
}

function rowMatchesLayerSqlQuery(row, columns, query) {
  const tokens = String(query || "")
    .trim()
    .toLowerCase()
    .split(/\s+/)
    .filter(Boolean);
  if (!tokens.length) return true;
  const text = layerSqlRowText(row, columns);
  return tokens.every((token) => text.includes(token));
}

function renderLayerSqlTableRows(columns, indexedRows) {
  if (!indexedRows.length) {
    return `<tr><td class="empty-cell" colspan="${columns.length + 1}">未找到匹配的指标</td></tr>`;
  }
  return indexedRows
    .map(({ row, index }) => {
      return `
        <tr>
          <td class="row-no">${index + 1}</td>
          ${columns
            .map((column) => {
              const value = row[column] || "";
              const content = column.endsWith("脚本信息") ? `<pre>${escapeHtml(value)}</pre>` : escapeHtml(value);
              return `<td class="${layerColumnClass(column)}">${content}</td>`;
            })
            .join("")}
        </tr>`;
    })
    .join("");
}

function renderLayerSqlFilteredRows() {
  const columns = state.currentLayerSqlDetail.columns || [];
  const rows = state.currentLayerSqlDetail.rows || [];
  const query = state.layerSqlSearchQuery || "";
  const matchedRows = rows
    .map((row, index) => ({ row, index }))
    .filter(({ row }) => rowMatchesLayerSqlQuery(row, columns, query));
  const tableBody = document.querySelector("#layerSqlBody tbody");
  if (tableBody) {
    tableBody.innerHTML = renderLayerSqlTableRows(columns, matchedRows);
  }
  const count = $("layerSqlSearchCount");
  if (count) {
    count.textContent = query.trim() ? `匹配 ${matchedRows.length} / ${rows.length} 行` : `共 ${rows.length} 行`;
  }
}

function renderLayerSqlDetail(data) {
  state.currentLayerSql = "";
  state.currentSourceSql = "";
  state.currentLayerSqlDetailFolder = data.folder_name || "";
  $("layerSqlMeta").textContent = `${data.folder_name} / ${data.file_name} / ${data.row_count || 0} 行`;
  const body = $("layerSqlBody");
  const columns = data.columns || [];
  const rows = data.rows || [];
  state.currentLayerSqlDetail = { columns, rows };
  state.layerSqlSearchQuery = "";
  if (!columns.length || !rows.length) {
    body.classList.remove("layer-sql-detail-body");
    body.innerHTML = '<div class="empty-cell">明细文件无数据</div>';
    return;
  }
  body.classList.add("layer-sql-detail-body");
  body.innerHTML = `
    <div class="layer-sql-toolbar">
      <input id="layerSqlSearch" class="layer-sql-search" type="search" placeholder="检索指标代码、名称、画布指标或脚本内容" autocomplete="off" />
      <span id="layerSqlSearchCount" class="layer-sql-count">共 ${rows.length} 行</span>
    </div>
    <div class="layer-sql-table-scroll">
      <table class="layer-sql-table">
        <thead>
          <tr>
            <th class="row-no">序号</th>
            ${columns.map((column) => `<th class="${layerColumnClass(column)}">${escapeHtml(column)}</th>`).join("")}
          </tr>
        </thead>
        <tbody></tbody>
      </table>
    </div>`;
  renderLayerSqlFilteredRows();
}

function renderLayerSqlError(message) {
  state.currentLayerSql = "";
  state.currentSourceSql = "";
  state.currentLayerSqlDetail = { columns: [], rows: [] };
  state.layerSqlSearchQuery = "";
  $("layerSqlBody").classList.remove("layer-sql-detail-body");
  $("layerSqlMeta").textContent = state.contextFolder ? state.contextFolder.name : "加载失败";
  $("layerSqlBody").innerHTML = `<div class="validation-summary fail"><strong>加载失败</strong><span>${escapeHtml(message)}</span></div>`;
}

async function loadLayerSqlForContextFolder() {
  const folder = state.contextFolder;
  if (!folder || !folder.name) {
    toast("未选择画布");
    return;
  }
  hideContextMenu();
  openLayerSqlModal();
  $("layerSqlModal").classList.remove("compact");
  $("layerSqlMeta").textContent = `${folder.name} / 加载中`;
  $("layerSqlBody").classList.remove("layer-sql-detail-body");
  $("layerSqlBody").innerHTML = '<div class="empty-cell">正在读取指标四层脚本明细</div>';
  state.currentLayerSql = "";
  state.currentSourceSql = "";
  try {
    await reloadLayerSqlDetail(folder.name);
  } catch (error) {
    renderLayerSqlError(error.message);
    toast(error.message);
  }
}

async function reloadLayerSqlDetail(folderName) {
  const data = await api(`/api/input-layer-sql?system=${encodeURIComponent(state.selectedSystem)}&folder=${encodeURIComponent(folderName)}`);
  renderLayerSqlDetail(data);
}

function openDrawer(id) {
  closeFloatingMenus();
  closeDrawers();
  updateEnvironmentBadges();
  document.body.classList.add("drawer-open");
  $("drawerBackdrop").classList.add("open");
  $("drawerBackdrop").style.display = "block";
  const drawer = $(id);
  if (!drawer) return;
  drawer.classList.add("open");
  drawer.style.display = "grid";
}

function closeDrawers() {
  document.body.classList.remove("drawer-open");
  $("drawerBackdrop").classList.remove("open");
  $("drawerBackdrop").style.display = "";
  document.querySelectorAll(".drawer").forEach((drawer) => {
    drawer.classList.remove("open");
    drawer.style.display = "";
  });
}

function setMenuExpanded(buttonId, expanded) {
  const button = $(buttonId);
  if (button) button.setAttribute("aria-expanded", expanded ? "true" : "false");
}

function closeFloatingMenus() {
  document.querySelectorAll(".floating-menu").forEach((menu) => menu.classList.remove("open"));
  setMenuExpanded("openEnvironmentMenu", false);
  setMenuExpanded("openSettingsMenu", false);
  setMenuExpanded("openThemeMenu", false);
}

function toggleFloatingMenu(menuId, buttonId) {
  const menu = $(menuId);
  if (!menu) return;
  const shouldOpen = !menu.classList.contains("open");
  closeFloatingMenus();
  if (shouldOpen) {
    menu.classList.add("open");
    setMenuExpanded(buttonId, true);
  }
}

function toggleEnvironmentMenu() {
  toggleFloatingMenu("environmentMenu", "openEnvironmentMenu");
}

function toggleSettingsMenu() {
  toggleFloatingMenu("settingsMenu", "openSettingsMenu");
}

function caseDrawerEl(tag, className, text) {
  const el = document.createElement(tag);
  if (className) el.className = className;
  if (text !== undefined) el.textContent = text;
  return el;
}

function caseSystemLabel(key) {
  return { operation: "运营决策", quality: "质量指标", performance: "绩效考核" }[key] || key || "";
}

function currentCaseFolderName() {
  return state.selectedCanvasName
    || state.contextFolder?.name
    || document.querySelector("#canvasTree .tree-item.active")?.dataset.inputName
    || "";
}

async function openCaseDrawer() {
  const folderName = currentCaseFolderName();
  if (!folderName) {
    toast("请先选择左侧画布");
    return;
  }
  const systemLabel = caseSystemLabel(state.selectedSystem);
  openDrawer("caseDrawer");
  $("caseDrawerSubtitle").textContent = `${systemLabel} / ${folderName}`;
  const body = $("caseDrawerBody");
  body.replaceChildren(caseDrawerEl("p", "muted", "正在加载 Case…"));
  const query = new URLSearchParams({ system: systemLabel, q: folderName, limit: "50" });
  const envKey = state.environments?.active_profile || "";
  if (envKey) query.set("env", envKey);
  try {
    const cases = await api(`/api/cases?${query.toString()}`);
    const target = (cases || []).find((item) => item.canvas_dir === folderName);
    if (!target) {
      body.replaceChildren(
        caseDrawerEl("p", "muted", "该画布还没有 Case。请先运行索引（make index）或创建 Case。"),
        caseDrawerEl("p", "muted", "索引接口：POST /api/index/rebuild"),
      );
      return;
    }
    await refreshCaseDrawer(target.case_id);
  } catch (error) {
    body.replaceChildren(caseDrawerEl("p", "muted", `加载失败：${error.message}`));
  }
}

async function refreshCaseDrawer(caseId) {
  const body = $("caseDrawerBody");
  body.replaceChildren(caseDrawerEl("p", "muted", "正在加载详情…"));
  try {
    const [detail, domain, readiness, timeline, approvals, delivery] = await Promise.all([
      api(`/api/cases/${encodeURIComponent(caseId)}`),
      api(`/api/cases/${encodeURIComponent(caseId)}/state`).catch(() => null),
      api(`/api/cases/${encodeURIComponent(caseId)}/readiness`).catch(() => null),
      api(`/api/cases/${encodeURIComponent(caseId)}/timeline`).catch(() => []),
      api(`/api/cases/${encodeURIComponent(caseId)}/approvals`).catch(() => []),
      api(`/api/cases/${encodeURIComponent(caseId)}/delivery`).catch(() => null),
    ]);
    const read = detail?.case || {};
    const domainCase = domain?.case || null;
    body.replaceChildren();

    const head = caseDrawerEl("div", "case-drawer-head");
    head.append(caseDrawerEl("h3", "", read.canvas_dir || "当前画布"));
    head.append(caseDrawerEl("span", `status-chip ${read.state === "Blocked" ? "issue" : read.state === "NeedsFix" ? "warn" : "ok"}`, read.state || "unknown"));
    if (domainCase && domainCase.state && domainCase.state !== read.state) {
      head.append(caseDrawerEl("span", "status-chip neutral", `领域态：${domainCase.state}`));
    }
    head.append(caseDrawerEl("span", "muted", `${read.system || ""} · ${read.indicator_count || 0} 指标`));
    body.append(head);
    if (read.state_reason) body.append(caseDrawerEl("p", "muted", `原因：${read.state_reason}`));

    const actions = caseDrawerEl("div", "case-drawer-actions");
    const applyButton = caseDrawerEl("button", "primary-button", "计算就绪并推进");
    applyButton.addEventListener("click", async () => {
      applyButton.disabled = true;
      try {
        await api(`/api/cases/${encodeURIComponent(caseId)}/readiness`, { method: "POST", body: {} });
        toast("已计算就绪并推进");
        await refreshCaseDrawer(caseId);
      } catch (error) {
        toast(error.message, "error");
        applyButton.disabled = false;
      }
    });
    const refreshButton = caseDrawerEl("button", "ghost-button", "刷新");
    refreshButton.addEventListener("click", () => refreshCaseDrawer(caseId));
    actions.append(applyButton, refreshButton);
    body.append(actions);

    const gateSection = caseDrawerEl("div", "case-drawer-section");
    gateSection.append(caseDrawerEl("strong", "", "就绪门禁"));
    const gates = readiness?.gates || [];
    if (!gates.length) {
      gateSection.append(caseDrawerEl("p", "muted", "尚未计算。"));
    } else {
      for (const gate of gates) {
        const row = caseDrawerEl("div", "case-drawer-gate");
        row.append(caseDrawerEl("strong", "", gate.gate));
        row.append(caseDrawerEl("span", `status-chip ${gate.status === "pass" ? "ok" : gate.status === "fail" ? "issue" : "warn"}`, gate.status));
        for (const item of (gate.blockers || []).slice(0, 3)) {
          const blocker = caseDrawerEl("div", "case-drawer-blocker");
          blocker.append(caseDrawerEl("code", "", item.code || ""), document.createTextNode(` ${item.message || ""}`));
          row.append(blocker);
        }
        gateSection.append(row);
      }
      if (readiness?.next_action) gateSection.append(caseDrawerEl("p", "muted", `下一步：${readiness.next_action}`));
    }
    body.append(gateSection);

    const issues = detail?.issues || [];
    const issueSection = caseDrawerEl("div", "case-drawer-section");
    issueSection.append(caseDrawerEl("strong", "", `问题（${issues.filter((item) => item.status === "open").length} 未关闭）`));
    if (!issues.length) {
      issueSection.append(caseDrawerEl("p", "muted", "无问题。"));
    } else {
      const list = caseDrawerEl("ul", "case-drawer-list");
      for (const issue of issues.slice(0, 8)) {
        const item = caseDrawerEl("li", "", `${issue.cause_code} · ${issue.indicator_code || ""} ${issue.layer || ""} · ${issue.status || "open"}`);
        if (issue.detail) item.append(document.createElement("br"), document.createTextNode(issue.detail));
        const actions = caseDrawerEl("span", "case-issue-actions");
        const addAction = (label, action, needNote) => {
          const button = caseDrawerEl("button", "ghost-button", label);
          button.addEventListener("click", async () => {
            let note = "";
            if (needNote) {
              if (!window.confirm(`确认${label}该问题？`)) return;
              note = `用户确认${label}`;
            }
            button.disabled = true;
            try {
              await api(`/api/issues/${encodeURIComponent(issue.issue_id)}/${action}`, {
                method: "POST",
                body: { note },
              });
              toast(`问题已${label}`);
              await refreshCaseDrawer(caseId);
              await loadCaseIssues(currentCaseFolderName());
            } catch (error) {
              toast(error.message, "error");
              button.disabled = false;
            }
          });
          actions.append(button);
        };
        if (issue.status === "open") addAction("确认", "acknowledge", false);
        if (issue.status === "open" || issue.status === "acknowledged") addAction("解决", "resolve", true);
        if (issue.status === "resolved" || issue.status === "wont_fix" || issue.status === "acknowledged") addAction("重新打开", "reopen", false);
        if (actions.childElementCount) item.append(actions);
        list.append(item);
      }
      issueSection.append(list);
    }
    body.append(issueSection);

    const approvalSection = caseDrawerEl("div", "case-drawer-section");
    approvalSection.append(caseDrawerEl("strong", "", `审批（${(approvals || []).length}）`));
    if (approvals?.length) {
      const list = caseDrawerEl("ul", "case-drawer-list");
      for (const item of approvals.slice(0, 6)) {
        const sign = item.signature_valid ? "签名有效" : "未签名";
        list.append(caseDrawerEl("li", "", `${item.decision} · ${item.reviewer} · ${sign} · ${(item.checklist || []).join(" / ") || "-"}`));
      }
      approvalSection.append(list);
    } else {
      approvalSection.append(caseDrawerEl("p", "muted", "暂无审批。"));
    }
    approvalSection.append(buildCaseApprovalForm(caseId));
    body.append(approvalSection);

    const deliverySection = caseDrawerEl("div", "case-drawer-section");
    deliverySection.append(caseDrawerEl("strong", "", "交付门禁（G6）"));
    if (!delivery) {
      deliverySection.append(caseDrawerEl("p", "muted", "无法读取交付状态。"));
    } else if (delivery.ready) {
      deliverySection.append(caseDrawerEl("span", "status-chip ok", "可交付"));
    } else {
      const list = caseDrawerEl("ul", "case-drawer-list");
      for (const item of (delivery.blockers || []).slice(0, 6)) {
        list.append(caseDrawerEl("li", "", `${item.code}：${item.message} → ${item.action || ""}`));
      }
      deliverySection.append(list);
    }
    if (delivery?.package) {
      deliverySection.append(
        caseDrawerEl("p", "muted", `最近交付包：${delivery.package.path}（${delivery.package.sha256.slice(0, 12)}…）`),
      );
    }
    const deliveryActions = caseDrawerEl("div", "case-drawer-actions");
    const manifestButton = caseDrawerEl("button", "ghost-button", "生成 manifest");
    manifestButton.addEventListener("click", async () => {
      manifestButton.disabled = true;
      try {
        await api(`/api/cases/${encodeURIComponent(caseId)}/manifest`, { method: "POST", body: {} });
        toast("manifest 已生成", "success");
        await refreshCaseDrawer(caseId);
      } catch (error) {
        toast(error.message, "error");
        manifestButton.disabled = false;
      }
    });
    const deliverButton = caseDrawerEl("button", "primary-button", "交付");
    deliverButton.disabled = !delivery?.ready;
    deliverButton.addEventListener("click", async () => {
      deliverButton.disabled = true;
      try {
        await api(`/api/cases/${encodeURIComponent(caseId)}/deliver`, { method: "POST", body: {} });
        toast("Case 已交付", "success");
        await refreshCaseDrawer(caseId);
      } catch (error) {
        toast(error.message, "error");
        deliverButton.disabled = false;
      }
    });
    const packageButton = caseDrawerEl("button", "ghost-button", "打包交付");
    packageButton.disabled = !delivery?.ready;
    packageButton.addEventListener("click", async () => {
      packageButton.disabled = true;
      try {
        const packageInfo = await api(`/api/cases/${encodeURIComponent(caseId)}/package`, { method: "POST", body: {} });
        toast(`已打包：${packageInfo.path}`, "success");
        await refreshCaseDrawer(caseId);
      } catch (error) {
        toast(error.message, "error");
        packageButton.disabled = false;
      }
    });
    if (delivery?.package?.exists) {
      const download = document.createElement("a");
      download.className = "ghost-button";
      download.href = `/api/cases/${encodeURIComponent(caseId)}/package/download`;
      download.download = `${caseId}.zip`;
      download.textContent = "下载交付包";
      deliveryActions.append(download);
    }
    deliveryActions.append(manifestButton, packageButton, deliverButton);
    deliverySection.append(deliveryActions);
    body.append(deliverySection);

    const eventSection = caseDrawerEl("div", "case-drawer-section");
    eventSection.append(caseDrawerEl("strong", "", "时间线"));
    if (!timeline?.length) {
      eventSection.append(caseDrawerEl("p", "muted", "暂无事件。"));
    } else {
      const list = caseDrawerEl("ul", "case-drawer-list");
      for (const event of timeline.slice(0, 10)) {
        const item = caseDrawerEl("li", "", `${event.created_at || ""} ${event.type} ${event.from_state || ""}→${event.to_state || ""}`);
        if (event.reason) item.append(document.createElement("br"), document.createTextNode(event.reason));
        list.append(item);
      }
      eventSection.append(list);
    }
    body.append(eventSection);

    const assistantSection = caseDrawerEl("div", "case-drawer-section");
    assistantSection.append(caseDrawerEl("strong", "", "交付助手（规则版）"));
    const assistantActions = caseDrawerEl("div", "case-drawer-actions");
    const attributionButton = caseDrawerEl("button", "ghost-button", "生成归因建议");
    attributionButton.addEventListener("click", async () => {
      attributionButton.disabled = true;
      try {
        const result = await api(`/api/cases/${encodeURIComponent(caseId)}/assistant/attribution`, {
          method: "POST",
          body: {},
        });
        const list = caseDrawerEl("ul", "case-drawer-list");
        for (const item of (result?.recommendations || []).slice(0, 6)) {
          const row = caseDrawerEl("li", "", `[${item.severity}] ${item.cause_code}（${item.count} 项）：${item.summary}`);
          row.append(document.createElement("br"), document.createTextNode(`建议：${(item.actions || [])[0] || "-"}`));
          list.append(row);
        }
        assistantSection.querySelector(".assistant-result")?.remove();
        const resultBox = caseDrawerEl("div", "assistant-result");
        resultBox.append(list);
        assistantSection.append(resultBox);
      } catch (error) {
        toast(error.message, "error");
      } finally {
        attributionButton.disabled = false;
      }
    });
    const docButton = caseDrawerEl("button", "ghost-button", "下载交付说明");
    docButton.addEventListener("click", async () => {
      docButton.disabled = true;
      try {
        const doc = await api(`/api/cases/${encodeURIComponent(caseId)}/assistant/delivery-doc`);
        const blob = new Blob([doc.markdown], { type: "text/markdown;charset=utf-8" });
        const url = URL.createObjectURL(blob);
        const link = document.createElement("a");
        link.href = url;
        link.download = doc.filename || "交付说明.md";
        document.body.appendChild(link);
        link.click();
        link.remove();
        URL.revokeObjectURL(url);
        toast("交付说明已生成", "success");
      } catch (error) {
        toast(error.message, "error");
      } finally {
        docButton.disabled = false;
      }
    });
    assistantActions.append(attributionButton, docButton);
    assistantSection.append(assistantActions);
    body.append(assistantSection);
  } catch (error) {
    body.replaceChildren(caseDrawerEl("p", "muted", `加载失败：${error.message}`));
  }
}

async function loadAlerts() {
  try {
    const envKey = state.environments?.active_profile || "";
    const suffix = envKey ? `?env=${encodeURIComponent(envKey)}` : "";
    const data = await api(`/api/alerts${suffix}`);
    state.alerts = data?.alerts || [];
    renderAlertBadge();
    if ($("alertDrawer")?.classList.contains("open")) renderAlertList();
  } catch (error) {
    state.alerts = [];
    renderAlertBadge();
  }
}

function renderAlertBadge() {
  const badge = $("alertBadge");
  if (!badge) return;
  const errors = state.alerts.filter((item) => item.severity === "error").length;
  const warnings = state.alerts.filter((item) => item.severity === "warning").length;
  const total = errors + warnings;
  badge.classList.toggle("ui-hidden", total === 0);
  badge.classList.toggle("error", errors > 0);
  const count = $("alertCount");
  if (count) count.textContent = String(total);
  badge.title = errors ? `${errors} 个错误 / ${warnings} 个警告` : `${warnings} 个警告`;
}

function renderAlertList() {
  const list = $("alertList");
  if (!list) return;
  list.replaceChildren();
  if (!state.alerts.length) {
    list.append(caseDrawerEl("p", "muted", "当前没有告警。"));
    return;
  }
  for (const alert of state.alerts) {
    const item = caseDrawerEl("div", `alert-item ${alert.severity || "warning"}`);
    item.append(caseDrawerEl("strong", "", `${alert.code} · ${alert.message}`));
    item.append(caseDrawerEl("small", "", `处理建议：${alert.action || "-"}`));
    if (alert.evidence?.length) {
      item.append(caseDrawerEl("small", "", `证据：${alert.evidence.slice(0, 5).join(", ")}`));
    }
    list.append(item);
  }
}

function buildCaseApprovalForm(caseId) {
  const form = caseDrawerEl("div", "case-approval-form");
  const reviewer = caseDrawerEl("input", "case-approval-input");
  reviewer.placeholder = "reviewer（必填）";
  const decision = document.createElement("select");
  decision.className = "case-approval-input";
  decision.append(new Option("approved", "approved"), new Option("rejected", "rejected"));
  const target = caseDrawerEl("input", "case-approval-input");
  target.placeholder = "target（默认 delivery）";
  target.value = "delivery";
  const checklist = caseDrawerEl("textarea", "case-approval-input");
  checklist.placeholder = "checklist（一行一条）";
  checklist.rows = 2;
  const note = caseDrawerEl("input", "case-approval-input");
  note.placeholder = "note（resolve/wontfix 必填）";
  const submit = caseDrawerEl("button", "ghost-button", "提交审批");
  submit.addEventListener("click", async () => {
    submit.disabled = true;
    try {
      await api(`/api/cases/${encodeURIComponent(caseId)}/approvals`, {
        method: "POST",
        body: {
          reviewer: reviewer.value.trim(),
          decision: decision.value,
          target: target.value.trim() || "delivery",
          checklist: checklist.value.split(/\n+/).map((line) => line.trim()).filter(Boolean),
          note: note.value.trim(),
        },
      });
      toast("审批已记录", "success");
      await refreshCaseDrawer(caseId);
    } catch (error) {
      toast(error.message, "error");
      submit.disabled = false;
    }
  });
  form.append(reviewer, decision, target, checklist, note, submit);
  return form;
}

function bindEvents() {
  bindIfPresent("systemSelect", "change", (event) => {
    closeCanvasDependencyModal();
    state.canvasDependencies = null;
    selectSystem(event.target.value);
    state.selectedCanvasName = "";
    state.contextFolder = null;
    setValue("canvasName", "");
    clearCanvasRowsForEmptyFolderList();
    loadInputFolders().catch((error) => toast(error.message));
  });
  bindIfPresent("reparseCanvases", "click", () => {
    reparseCurrentSystemCanvases().catch((error) => toast(error.message, "error"));
  });
  bindIfPresent("reparseCanvasMenu", "click", () => {
    reparseCurrentSystemCanvasMenu().catch((error) => toast(error.message, "error"));
  });
  bindIfPresent("openDatasourceDrawer", "click", () => openDrawer("datasourceDrawer"));
  bindIfPresent("odrDbType", "change", () => updateDatasourcePortForType("odr"));
  bindIfPresent("hdwDbType", "change", () => updateDatasourcePortForType("hdw"));
  bindIfPresent("openScriptSourceDrawer", "click", () => openDrawer("scriptSourceDrawer"));
  bindIfPresent("openDatafactoryJobs", "click", () => openDatafactoryJobsModal());
  bindIfPresent("openOdrJobs", "click", () => openOdrJobsModal());
  bindIfPresent("openUserManual", "click", () => {
    closeFloatingMenus();
    openUserManualModal();
  });
  bindIfPresent("openUpgradeNotes", "click", openUpgradeNotesModal);
  bindIfPresent("openEnvironmentMenu", "click", openEnvironmentManagementModal);
  bindIfPresent("openSettingsMenu", "click", toggleSettingsMenu);
  bindIfPresent("openCaseDrawer", "click", () => { openCaseDrawer().catch((error) => toast(error.message, "error")); });
  bindIfPresent("showMatrixView", "click", () => setCanvasView("matrix"));
  bindIfPresent("showIssueView", "click", () => setCanvasView("issues"));
  bindIfPresent("alertBadge", "click", () => {
    loadAlerts().finally(() => {
      renderAlertList();
      openDrawer("alertDrawer");
    });
  });
  bindIfPresent("refreshAlerts", "click", () => {
    loadAlerts().then(renderAlertList).catch((error) => toast(error.message, "error"));
  });
  bindIfPresent("closeAlertDrawer", "click", closeDrawers);
  bindIfPresent("showRunResult", "click", () => {
    setResultPanelHidden(false);
    $("resultPanel")?.scrollIntoView({ behavior: "smooth", block: "nearest" });
  });
  bindIfPresent("closeCaseDrawer", "click", closeDrawers);
  bindIfPresent("showQcWorkspace", "click", () => setWorkspaceMode("qc"));
  bindIfPresent("showAcademyWorkspace", "click", () => setWorkspaceMode("academy"));
  bindIfPresent("academyWorkspace", "change", handleAcademyWorkspaceChange);
  bindIfPresent("academyWorkspace", "click", handleAcademyWorkspaceClick);
  bindIfPresent("sidebarResizer", "pointerdown", startSidebarResize);
  bindIfPresent("resultPanelResizer", "pointerdown", startResultPanelResize);
  bindIfPresent("drawerBackdrop", "click", closeDrawers);
  document.querySelectorAll("[data-close]").forEach((button) => button.addEventListener("click", closeDrawers));
  bindIfPresent("menuSearch", "input", filterInputFolders);
  $("canvasTree").addEventListener("click", (event) => {
    const groupButton = event.target.closest(".canvas-group-header");
    if (groupButton) {
      const groupName = groupButton.dataset.canvasGroup || "";
      if (state.expandedCanvasGroups.has(groupName)) state.expandedCanvasGroups.delete(groupName);
      else state.expandedCanvasGroups.add(groupName);
      filterInputFolders();
      return;
    }
    const button = event.target.closest(".tree-item");
    if (!button) return;
    document.querySelectorAll("#canvasTree .tree-item").forEach((item) => item.classList.remove("active"));
    button.classList.add("active");
    state.selectedCanvasName = button.dataset.inputName || "";
    state.layerSqlContextRow = null;
    setValue("canvasName", state.selectedCanvasName);
    // 点击画布菜单默认回到矩阵视图
    setCanvasView("matrix");
    loadCanvasRows(state.selectedCanvasName);
  });
  $("canvasTree").addEventListener("contextmenu", (event) => {
    const button = event.target.closest(".tree-item");
    if (!button) return;
    event.preventDefault();
    document.querySelectorAll("#canvasTree .tree-item").forEach((item) => item.classList.remove("active"));
    button.classList.add("active");
    state.selectedCanvasName = button.dataset.inputName || "";
    state.layerSqlContextRow = null;
    setValue("canvasName", state.selectedCanvasName);
    showContextMenu(event.clientX, event.clientY, {
      name: button.dataset.inputName || "",
      path: button.dataset.inputPath || "",
      index: button.dataset.inputIndex || "",
    });
  });
  $("viewLayerSqlMenu").addEventListener("click", () => loadLayerSqlForContextFolder());
  bindIfPresent("viewCanvasDependenciesMenu", "click", () => {
    loadCanvasDependenciesForContextFolder().catch((error) => toast(error.message, "error"));
  });
  bindIfPresent("reparseCurrentCanvasMenu", "click", () => {
    reparseCurrentCanvasIndicators().catch((error) => toast(error.message, "error"));
  });
  $("regenerateLayerSqlMenu").addEventListener("click", () => {
    regenerateLayerSqlForContextRow().catch((error) => toast(error.message));
  });
  $("generateCurrentPageLayerSqlMenu").addEventListener("click", () => {
    generateCurrentPageLayerSqlForContextRow().catch((error) => toast(error.message));
  });
  $("generateCurrentPageFailedLayerSqlMenu").addEventListener("click", () => {
    generateCurrentPageFailedLayerSqlForContextRow().catch((error) => toast(error.message));
  });
  $("checkCurrentIndicatorMenu").addEventListener("click", () => {
    checkCurrentIndicatorForContextRow().catch((error) => toast(error.message));
  });
  $("checkCurrentPageIndicatorsMenu").addEventListener("click", () => {
    checkCurrentPageIndicatorsForContextRow().catch((error) => toast(error.message));
  });
  bindIfPresent("viewDwsDrilldownMenu", "click", () => {
    generateDrilldownSqlForContextRow().catch((error) => toast(error.message));
  });
  bindIfPresent("exportPageDrilldownSqlMenu", "click", () => {
    exportPageDrilldownSql().catch((error) => toast(error.message, "error"));
  });
  bindIfPresent("closeDrilldownSqlModal", "click", closeDrilldownSqlModal);
  $("saveQualityDrilldownMenu").addEventListener("click", () => {
    saveQualityDrilldownForContextRow().catch((error) => toast(error.message, "error"));
  });
  $("saveQualityCanvasDrilldownMenu").addEventListener("click", () => {
    saveQualityCanvasDrilldownForContextRow().catch((error) => toast(error.message, "error"));
  });
  $("closeLayerSqlModal").addEventListener("click", closeLayerSqlModal);
  $("closeDatafactoryJobsModal").addEventListener("click", closeDatafactoryJobsModal);
  $("closeDatafactoryScriptModal").addEventListener("click", closeDatafactoryScriptModal);
  $("closeOdrJobsModal").addEventListener("click", closeOdrJobsModal);
  $("closeOdrScriptModal").addEventListener("click", closeOdrScriptModal);
  bindIfPresent("refreshDatafactoryJobs", "click", () => {
    refreshDatafactoryJobs().catch((error) => {
      renderDatafactoryJobs(error.message || "DF 作业清单加载失败");
      toast(error.message, "error");
    });
  });
  bindIfPresent("fetchDatafactoryJobScripts", "click", () => {
    fetchDatafactoryJobScripts().catch((error) => {
      renderDatafactoryJobs(error.message || "DF 抽取脚本获取失败");
      toast(error.message, "error");
    });
  });
  bindIfPresent("fetchMissingDatafactoryJobScripts", "click", () => {
    fetchDatafactoryJobScripts(null, true).catch((error) => {
      renderDatafactoryJobs(error.message || "DF 缺失脚本补齐失败");
      toast(error.message, "error");
    });
  });
  bindIfPresent("fetchDatafactoryCurrentRowJobScriptsMenu", "click", () => {
    fetchDatafactoryCurrentRowJobScripts().catch((error) => {
      renderDatafactoryJobs(error.message || "DF 抽取脚本获取失败");
      toast(error.message, "error");
    });
  });
  bindIfPresent("fetchDatafactoryCurrentPageJobScriptsMenu", "click", () => {
    fetchDatafactoryCurrentPageJobScripts().catch((error) => {
      renderDatafactoryJobs(error.message || "DF 抽取脚本获取失败");
      toast(error.message, "error");
    });
  });
  bindIfPresent("datafactoryJobsSearch", "input", (event) => {
    state.datafactoryJobsSearchQuery = event.target.value || "";
    state.datafactoryJobsPage = 1;
    renderDatafactoryJobs();
  });
  bindIfPresent("datafactoryJobsPageSize", "change", (event) => setDatafactoryJobsPageSize(event.target.value));
  bindIfPresent("datafactoryJobsPrevPage", "click", () => setDatafactoryJobsPage(state.datafactoryJobsPage - 1));
  bindIfPresent("datafactoryJobsNextPage", "click", () => setDatafactoryJobsPage(state.datafactoryJobsPage + 1));
  $("datafactoryJobsRows").addEventListener("contextmenu", (event) => {
    const rowNode = event.target.closest("tr[data-datafactory-row-index]");
    if (!rowNode) return;
    event.preventDefault();
    const row = pagedDatafactoryJobs()[Number(rowNode.dataset.datafactoryRowIndex)];
    if (!row) return;
    showDatafactoryJobContextMenu(event.clientX, event.clientY, row);
  });
  bindIfPresent("datafactoryJobsRows", "dblclick", (event) => {
    const rowNode = event.target.closest("tr[data-datafactory-row-index]");
    if (!rowNode) return;
    const row = pagedDatafactoryJobs()[Number(rowNode.dataset.datafactoryRowIndex)];
    openDatafactoryJobScript(row).catch((error) => toast(error.message));
  });
  bindIfPresent("refreshOdrJobs", "click", () => {
    refreshOdrJobs().catch((error) => {
      renderOdrJobs(error.message || "ODR 作业清单加载失败");
      toast(error.message, "error");
    });
  });
  bindIfPresent("fetchOdrJobScripts", "click", () => {
    fetchOdrJobScripts().catch((error) => {
      renderOdrJobs(error.message || "ODR 抽取脚本获取失败");
      toast(error.message, "error");
    });
  });
  bindIfPresent("fetchMissingOdrJobScripts", "click", () => {
    fetchOdrJobScripts(null, true).catch((error) => {
      renderOdrJobs(error.message || "ODR 缺失脚本补齐失败");
      toast(error.message, "error");
    });
  });
  bindIfPresent("fetchOdrCurrentRowJobScriptsMenu", "click", () => {
    fetchOdrCurrentRowJobScripts().catch((error) => {
      renderOdrJobs(error.message || "ODR 抽取脚本获取失败");
      toast(error.message, "error");
    });
  });
  bindIfPresent("fetchOdrCurrentPageJobScriptsMenu", "click", () => {
    fetchOdrCurrentPageJobScripts().catch((error) => {
      renderOdrJobs(error.message || "ODR 抽取脚本获取失败");
      toast(error.message, "error");
    });
  });
  bindIfPresent("odrJobsSearch", "input", (event) => {
    state.odrJobsSearchQuery = event.target.value || "";
    state.odrJobsPage = 1;
    renderOdrJobs();
  });
  bindIfPresent("odrJobsTypeFilter", "change", (event) => {
    state.odrJobsTypeFilter = event.target.value || "";
    state.odrJobsPage = 1;
    renderOdrJobs();
  });
  bindIfPresent("odrJobsPageSize", "change", (event) => setOdrJobsPageSize(event.target.value));
  bindIfPresent("odrJobsPrevPage", "click", () => setOdrJobsPage(state.odrJobsPage - 1));
  bindIfPresent("odrJobsNextPage", "click", () => setOdrJobsPage(state.odrJobsPage + 1));
  $("odrJobsRows").addEventListener("contextmenu", (event) => {
    const rowNode = event.target.closest("tr[data-odr-row-index]");
    if (!rowNode) return;
    event.preventDefault();
    const row = pagedOdrJobs()[Number(rowNode.dataset.odrRowIndex)];
    if (!row) return;
    showOdrJobContextMenu(event.clientX, event.clientY, row);
  });
  bindIfPresent("odrJobsRows", "dblclick", (event) => {
    const rowNode = event.target.closest("tr[data-odr-row-index]");
    if (!rowNode) return;
    const row = pagedOdrJobs()[Number(rowNode.dataset.odrRowIndex)];
    openOdrJobScript(row).catch((error) => toast(error.message));
  });
  bindIfPresent("openIndicatorList", "click", () => openIndicatorListModal());
  bindIfPresent("openIndicatorListMenu", "click", () => openIndicatorListModal());
  bindIfPresent("closeIndicatorListModal", "click", closeIndicatorListModal);
  bindIfPresent("refreshIndicatorList", "click", () => {
    refreshIndicatorList().catch((error) => toast(error.message, "error"));
  });
  bindIfPresent("indicatorListSearch", "input", (event) => {
    state.indicatorListKeyword = event.target.value || "";
    if (state.indicatorListSearchTimer) clearTimeout(state.indicatorListSearchTimer);
    state.indicatorListSearchTimer = setTimeout(() => {
      state.indicatorListSearchTimer = null;
      state.indicatorListPage = 1;
      loadIndicatorList().catch((error) => toast(error.message, "error"));
    }, 260);
  });
  bindIfPresent("indicatorListTypeFilter", "change", (event) => {
    state.indicatorListType = event.target.value || "";
    state.indicatorListPage = 1;
    loadIndicatorList().catch((error) => toast(error.message, "error"));
  });
  bindIfPresent("indicatorListDrilldownFilter", "change", (event) => {
    state.indicatorListDrilldownFilter = event.target.value || "";
    state.indicatorListPage = 1;
    loadIndicatorList().catch((error) => toast(error.message, "error"));
  });
  bindIfPresent("indicatorListPageSize", "change", (event) => setIndicatorListPageSize(event.target.value));
  bindIfPresent("indicatorListPrevPage", "click", () => setIndicatorListPage(state.indicatorListPage - 1));
  bindIfPresent("indicatorListNextPage", "click", () => setIndicatorListPage(state.indicatorListPage + 1));
  bindIfPresent("indicatorListRows", "contextmenu", (event) => {
    const tr = event.target.closest("tr[data-indicator-id]");
    if (!tr) return;
    event.preventDefault();
    showIndicatorListContextMenu(event.clientX, event.clientY, {
      indicatorId: tr.dataset.indicatorId || "",
      indicatorType: tr.dataset.indicatorType || "",
    });
  });
  bindIfPresent("generateIndicatorListRowDrilldownMenu", "click", () => {
    const row = state.indicatorListContextRow || {};
    hideContextMenu();
    if (!row.indicatorId) {
      toast("未找到当前指标", "error");
      return;
    }
    submitIndicatorListDrilldown([row.indicatorId], "generate");
  });
  bindIfPresent("updateIndicatorListRowDrilldownMenu", "click", () => {
    const row = state.indicatorListContextRow || {};
    hideContextMenu();
    if (!row.indicatorId) {
      toast("未找到当前指标", "error");
      return;
    }
    submitIndicatorListDrilldown([row.indicatorId], "update");
  });
  bindIfPresent("generateIndicatorListPageDrilldownMenu", "click", () => {
    hideContextMenu();
    submitIndicatorListDrilldown(indicatorListPageCodes(), "generate");
  });
  bindIfPresent("updateIndicatorListPageDrilldownMenu", "click", () => {
    hideContextMenu();
    submitIndicatorListDrilldown(indicatorListPageCodes(), "update");
  });
  $("closeUserManualModal").addEventListener("click", closeUserManualModal);
  bindIfPresent("closeCanvasDependencyModal", "click", closeCanvasDependencyModal);
  bindIfPresent("canvasDependencyModal", "keydown", trapCanvasDependencyFocus);
  document.querySelectorAll("[data-dependency-view]").forEach((button) => button.addEventListener("click", () => {
    state.dependencyView = button.dataset.dependencyView || "summary";
    state.dependencyLayer = state.dependencyView === "summary" ? (state.dependencyLayer || "ADS") : "";
    state.dependencyPage = 1;
    renderCanvasDependencies();
  }));
  document.querySelectorAll("[data-dependency-layer]").forEach((button) => button.addEventListener("click", () => {
    state.dependencyLayer = button.dataset.dependencyLayer || "ADS";
    state.dependencyPage = 1;
    renderCanvasDependencies();
  }));
  document.querySelectorAll("[data-dependency-view], [data-dependency-layer]").forEach((button) => button.addEventListener("keydown", (event) => {
    if (!["ArrowLeft", "ArrowRight"].includes(event.key)) return;
    const buttons = [...button.parentElement.querySelectorAll('[role="tab"]')].filter((item) => !item.classList.contains("ui-hidden"));
    const currentIndex = buttons.indexOf(button);
    if (currentIndex < 0) return;
    event.preventDefault();
    const offset = event.key === "ArrowRight" ? 1 : -1;
    const next = buttons[(currentIndex + offset + buttons.length) % buttons.length];
    next.focus();
    next.click();
  }));
  bindIfPresent("dependencySearch", "input", (event) => {
    state.dependencySearch = event.target.value || "";
    state.dependencyPage = 1;
    renderCanvasDependencies();
  });
  bindIfPresent("dependencyLayerFilter", "change", (event) => {
    state.dependencyLayer = event.target.value || "";
    if (state.dependencyView === "summary" && !state.dependencyLayer) state.dependencyLayer = "ADS";
    state.dependencyPage = 1;
    renderCanvasDependencies();
  });
  bindIfPresent("dependencyStatusFilter", "change", (event) => {
    state.dependencyStatus = event.target.value || "";
    state.dependencyPage = 1;
    renderCanvasDependencies();
  });
  bindIfPresent("dependencyPageSize", "change", (event) => {
    state.dependencyPageSize = Math.max(1, Number(event.target.value || 20));
    state.dependencyPage = 1;
    renderCanvasDependencies();
  });
  bindIfPresent("dependencyPrevPage", "click", () => {
    state.dependencyPage -= 1;
    renderCanvasDependencies();
  });
  bindIfPresent("dependencyNextPage", "click", () => {
    state.dependencyPage += 1;
    renderCanvasDependencies();
  });
  bindIfPresent("exportDependencyExcel", "click", () => {
    exportCanvasDependencyExcel().catch((error) => toast(error.message, "error"));
  });
  bindIfPresent("canvasDependencyTable", "click", (event) => {
    const button = event.target.closest("[data-expand-dependency]");
    if (!button) return;
    const rowId = String(button.dataset.expandDependency || "");
    if (state.expandedDependencyRows.has(rowId)) state.expandedDependencyRows.delete(rowId);
    else state.expandedDependencyRows.add(rowId);
    renderCanvasDependencies();
  });
  $("closeUpgradeNotesModal").addEventListener("click", closeUpgradeNotesModal);
  $("closeEnvironmentManagementModal").addEventListener("click", closeEnvironmentManagementModal);
  $("closeEnvironmentNameModal").addEventListener("click", closeEnvironmentNameModal);
  $("cancelEnvironmentModal").addEventListener("click", closeEnvironmentNameModal);
  $("environmentNameForm").addEventListener("submit", (event) => {
    event.preventDefault();
    confirmEnvironmentNameModal().catch((error) => toast(error.message));
  });
  $("modalBackdrop").addEventListener("click", closeAllModals);
  $("layerSqlBody").addEventListener("click", (event) => {
    const layerTab = event.target.closest("[data-layer-sql-tab]");
    if (layerTab && state.layerSqlBrowserRow) {
      renderLayerSqlBrowser(state.layerSqlBrowserRow, layerTab.dataset.layerSqlTab || "ads");
      return;
    }
    const sourceTableButton = event.target.closest("[data-source-table]");
    if (sourceTableButton) {
      openSourceSqlForTable(
        sourceTableButton.dataset.sourceTable || "",
        sourceTableButton.dataset.sourceTableRole || "primary",
      ).catch((error) => toast(error.message));
      return;
    }
    if (event.target.closest("[data-copy-source-sql]")) {
      copySourceSqlScript();
      return;
    }
    if (!event.target.closest("[data-copy-layer-sql]")) return;
    copyLayerSqlScript();
  });
  bindIfPresent("drilldownSqlBody", "click", (event) => {
    if (event.target.closest("[data-copy-drilldown-sql]")) {
      copyDrilldownSqlScript();
      return;
    }
    if (!event.target.closest("[data-drilldown-view-dws]")) return;
    viewDwsDrilldownFor(drilldownContextFolderName(), state.drilldownRowCode).catch((error) => toast(error.message));
  });
  $("datafactoryScriptBody").addEventListener("click", (event) => {
    if (!event.target.closest("[data-copy-datafactory-job-source-sql]")) return;
    copyDatafactoryJobSourceSqlScript();
  });
  $("odrScriptBody").addEventListener("click", (event) => {
    if (!event.target.closest("[data-copy-odr-job-source-sql]")) return;
    copyOdrJobSourceSqlScript();
  });
  $("layerSqlBody").addEventListener("input", (event) => {
    if (event.target.id !== "layerSqlSearch") return;
    state.layerSqlSearchQuery = event.target.value || "";
    renderLayerSqlFilteredRows();
  });
  $("scriptGenerationResult").addEventListener("input", (event) => {
    if (event.target.id !== "scriptStepFilterInput") return;
    state.scriptStepFilterDraft = event.target.value || "";
  });
  $("scriptGenerationResult").addEventListener("submit", (event) => {
    if (!event.target.closest("[data-script-step-filter-form]")) return;
    event.preventDefault();
    applyScriptStepFilter();
  });
  document.addEventListener("click", (event) => {
    if (
      !event.target.closest(".floating-menu") &&
      !event.target.closest("#openEnvironmentMenu") &&
      !event.target.closest("#openSettingsMenu")
    ) {
      closeFloatingMenus();
    }
    if (!event.target.closest("#canvasContextMenu") && !event.target.closest("#indicatorRowContextMenu") && !event.target.closest("#indicatorListContextMenu")) hideContextMenu();
  });
  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape") {
      closeFloatingMenus();
      hideContextMenu();
      closeAllModals();
    }
  });
  window.addEventListener("resize", hideContextMenu);
  $("canvasTree").addEventListener("scroll", hideContextMenu);
  bindIfPresent("resolveScope", "click", () => resolveScope().catch((error) => toast(error.message)));
  bindIfPresent("querySavedQcResult", "click", () => {
    querySavedQcResult().catch((error) => toast(error.message));
  });
  bindIfPresent("exportCases", "click", () => {
    exportCasesCsv().catch((error) => toast(error.message, "error"));
  });
  bindIfPresent("indicatorSearchInput", "input", (event) => setIndicatorSearchQuery(event.target.value));
  $("runSelected").addEventListener("click", () => {
    startFolderRun().catch((error) => toast(error.message));
  });
  bindIfPresent("generateLayerSql", "click", () => {
    generateLayerSql().catch((error) => toast(error.message));
  });
  bindIfPresent("generateSystemLayerSql", "click", () => {
    generateSystemLayerSql().catch((error) => toast(error.message));
  });
  bindIfPresent("hideResultPanel", "click", () => setResultPanelHidden(true));
  bindIfPresent("showResultPanel", "click", () => setResultPanelHidden(false));
  bindIfPresent("indicatorPageSize", "change", (event) => setIndicatorPageSize(event.target.value));
  bindIfPresent("prevIndicatorPage", "click", () => setIndicatorPage(state.currentPage - 1));
  bindIfPresent("nextIndicatorPage", "click", () => setIndicatorPage(state.currentPage + 1));
  $("cancelRun").addEventListener("click", async () => {
    if (!state.runId) return;
    await api(`/api/runs/${state.runId}/cancel`, { method: "POST", body: {} });
    toast("已请求取消");
  });
  bindIfPresent("environmentSelect", "change", () => switchEnvironment().catch((error) => toast(error.message)));
  bindIfPresent("createEnvironment", "click", () => createEnvironment().catch((error) => toast(error.message)));
  bindIfPresent("environmentManagementRows", "click", (event) => {
    const button = event.target.closest("[data-environment-action]");
    const row = event.target.closest("tr[data-environment-key]");
    if (!button || !row) return;
    const key = row.dataset.environmentKey || "";
    const action = button.dataset.environmentAction;
    if (action === "activate") {
      closeEnvironmentManagementModal();
      enqueueEnvironmentActivation(key).catch((error) => toast(error.message));
    } else if (action === "rename") {
      renameEnvironment(key).catch((error) => toast(error.message));
    } else if (action === "copy") {
      copyEnvironment(key).catch((error) => toast(error.message));
    } else if (action === "delete") {
      deleteEnvironment(key).catch((error) => toast(error.message));
    }
  });
  $("saveDatasource").addEventListener("click", async () => {
    try {
      const data = await api("/api/datasources", { method: "POST", body: datasourcePayload() });
      fillDatasource(data);
      toast("数据源已保存", "success");
    } catch (error) {
      toast(`数据源保存失败：${error.message || error}`, "error");
    }
  });
  bindIfPresent("saveScriptSource", "click", async () => {
    try {
      const data = await api("/api/script-source", { method: "POST", body: scriptSourcePayload() });
      fillScriptSource(data);
      toast("脚本来源保存成功", "success");
    } catch (error) {
      toast(`脚本来源保存失败：${error.message || error}`, "error");
    }
  });
  bindIfPresent("scriptDatafactoryOrgId", "change", renderScriptReadonlyOrgMirrors);
  bindIfPresent("scriptNeverRefreshSourceSql", "change", (event) => {
    const checked = event.currentTarget.checked;
    $("scriptRefreshLatest").disabled = checked;
    if (checked) $("scriptRefreshLatest").checked = false;
  });
  bindIfPresent("scriptRefreshLatest", "change", (event) => {
    if (event.currentTarget.checked) $("scriptNeverRefreshSourceSql").checked = false;
  });
  bindIfPresent("validateScriptSource", "click", async () => {
    const payload = scriptSourcePayload();
    renderScriptSourceValidating();
    try {
      const response = await postJson("/api/script-source/test", payload);
      const result = response.data.data || {};
      if (result.config) fillScriptSource(result.config);
      renderScriptSourceValidation(result, response.data.error || "");
      let orgSuffix = "";
      let toastType = response.ok ? "success" : "error";
      let summary = response.ok ? "登录校验通过" : "登录校验失败";
      // 数据工厂登录校验通过后，重建 DF 作业清单缓存，机构下拉同步刷新。
      const dfReady = result?.sources?.df?.status === "ready";
      if (dfReady && String(payload.df_host || "").trim()) {
        if (!response.ok) summary = "数据工厂登录校验通过，其余系统未全部通过";
        try {
          await refreshDatafactoryJobs({ silent: true });
          const orgCount = state.datafactoryOrganizations.length;
          orgSuffix = orgCount
            ? `，机构列表已刷新（${orgCount} 个机构）`
            : "，机构列表仍为空，请检查 DF 数据库与作业清单";
          if (!orgCount) toastType = "error";
        } catch (error) {
          orgSuffix = `，机构列表刷新失败：${error.message || error}`;
          toastType = "error";
        }
      }
      toast(`脚本来源已保存，${summary}${orgSuffix}`, toastType);
    } catch (error) {
      renderScriptSourceValidation(null, error.message);
      toast(error.message, "error");
    }
  });
  $("validateDatasource").addEventListener("click", async () => {
    renderDatasourceValidating();
    try {
      const response = await postJson("/api/datasources/test", datasourcePayload());
      const result = response.data.data || {};
      renderDatasourceValidation(result, response.data.error || "");
      toast(response.ok ? "配置校验通过" : "配置校验失败", response.ok ? "success" : "error");
    } catch (error) {
      renderDatasourceValidation(null, error.message);
      toast(error.message, "error");
    }
  });
  bindIfPresent("selectAll", "change", (event) => {
    document.querySelectorAll(".row-check").forEach((check) => {
      check.checked = event.target.checked;
      if (check.checked) state.selected.add(check.value);
      else state.selected.delete(check.value);
    });
  });
  $("indicatorRows").addEventListener("change", (event) => {
    if (!event.target.classList.contains("row-check")) return;
    if (event.target.checked) state.selected.add(event.target.value);
    else state.selected.delete(event.target.value);
  });
  $("indicatorRows").addEventListener("contextmenu", (event) => {
    const row = event.target.closest("tr[data-regenerate-indicator-code]");
    if (!row) return;
    event.preventDefault();
    const indicatorCode = row.dataset.regenerateIndicatorCode || "";
    if (!indicatorCode) {
      toast("当前行缺少原子指标代码");
      return;
    }
    showIndicatorRowContextMenu(event.clientX, event.clientY, {
      folderName: state.selectedCanvasName || document.querySelector("#canvasTree .tree-item.active")?.dataset.inputName || "",
      indicatorCode,
    });
  });
  $("indicatorRows").addEventListener("click", (event) => {
    const button = event.target.closest("[data-run-one]");
    if (!button) return;
    startRun("single_indicator", button.dataset.runOne).catch((error) => toast(error.message));
  });
  $("indicatorRows").addEventListener("dblclick", openLayerSqlForResultCell);
  document.querySelectorAll(".tab").forEach((button) => {
    button.addEventListener("click", () => {
      document.querySelectorAll(".tab").forEach((item) => item.classList.remove("active"));
      document.querySelectorAll(".tab-body").forEach((item) => item.classList.remove("active"));
      button.classList.add("active");
      $(`${button.dataset.tab}Tab`).classList.add("active");
    });
  });
}

if ($("canvasTree")) {
  loadSavedLayoutWidths();
  loadResultPanelVisibility();
  loadSystemSelection();
  bindEvents();
  loadEnvironments();
  loadInputFolders();
  loadDatasource();
  loadScriptSource();
  loadAlerts();
  loadJobQueueStatus();
  setInterval(loadAlerts, 60000);
  setInterval(loadJobQueueStatus, 15000);
}
