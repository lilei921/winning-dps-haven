/* ==========================================================================
   工作台交互增强（v5）
   负责：系统页签、画布头同步、工具栏菜单、矩阵筛选、行操作、修复建议弹窗。
   依赖 app.js 中的全局状态与函数（classic script 共享全局词法环境）。
   ========================================================================== */
(function () {
  "use strict";

  const $ = (id) => document.getElementById(id);
  const on = (node, type, handler) => node && node.addEventListener(type, handler);

  function closeMenus(except) {
    document.querySelectorAll(".floating-menu.open").forEach((menu) => {
      if (menu !== except) menu.classList.remove("open");
    });
    document.querySelectorAll(".ops-popover.open").forEach((menu) => {
      if (menu !== except) menu.classList.remove("open");
    });
    document.querySelectorAll('[aria-expanded="true"]').forEach((button) => {
      if (button.id !== "openSettingsMenu" && button.id !== "openThemeMenu" && button.id !== "openCanvasMenu" && button.id !== "generateSqlMenuButton" && !button.dataset.rowOps) return;
      if (!except || !button.closest(".floating-menu, .ops-popover")) button.setAttribute("aria-expanded", "false");
    });
  }

  function toggleMenu(button, menu) {
    if (!button || !menu) return;
    const willOpen = !menu.classList.contains("open");
    closeMenus(menu);
    menu.classList.toggle("open", willOpen);
    button.setAttribute("aria-expanded", willOpen ? "true" : "false");
  }

  /* ── 系统页签 ─────────────────────────────────────────────── */

  function syncSystemTabs() {
    if (typeof state === "undefined") return;
    document.querySelectorAll("[data-system-tab]").forEach((button) => {
      const selected = button.dataset.systemTab === state.selectedSystem;
      button.classList.toggle("selected", selected);
      button.setAttribute("aria-selected", selected ? "true" : "false");
      button.tabIndex = selected ? 0 : -1;
    });
  }

  function initSystemTabs() {
    const tabs = $("systemTabs");
    if (!tabs) return;
    on(tabs, "click", (event) => {
      const button = event.target.closest("[data-system-tab]");
      if (!button) return;
      const value = button.dataset.systemTab || "";
      const select = $("systemSelect");
      if (!select || select.value === value) return;
      select.value = value;
      select.dispatchEvent(new Event("change", { bubbles: true }));
      syncSystemTabs();
    });
    on($("systemSelect"), "change", syncSystemTabs);
    syncSystemTabs();
  }

  /* ── 工具栏菜单 ───────────────────────────────────────────── */

  function initMenus() {
    on($("openCanvasMenu"), "click", (event) => {
      event.stopPropagation();
      toggleMenu($("openCanvasMenu"), $("canvasMenu"));
    });
    on($("generateSqlMenuButton"), "click", (event) => {
      event.stopPropagation();
      toggleMenu($("generateSqlMenuButton"), $("generateSqlMenu"));
    });
    on($("generateSqlMenu"), "click", () => closeMenus());
    on($("canvasMenu"), "click", () => closeMenus());
    document.addEventListener("click", (event) => {
      if (event.target.closest(".floating-menu, .ops-popover, #openCanvasMenu, #generateSqlMenuButton, #openSettingsMenu, #openThemeMenu, [data-row-ops]")) return;
      closeMenus();
    });
    document.addEventListener("keydown", (event) => {
      if (event.key !== "Escape") return;
      closeMenus();
      if (typeof closeIssueAdviceModal === "function") closeIssueAdviceModal();
    });
  }

  /* ── 画布选择同步 ─────────────────────────────────────────── */

  function initCanvasHead() {
    const tree = $("canvasTree");
    if (!tree) return;
    on(tree, "click", (event) => {
      if (!event.target.closest(".tree-item")) return;
      if (typeof updateCanvasHead === "function") updateCanvasHead();
      const active = tree.querySelector(".tree-item.active");
      if (active) active.scrollIntoView({ block: "nearest" });
    });
    on($("systemSelect"), "change", () => {
      if (typeof updateCanvasHead === "function") updateCanvasHead();
    });
    if (typeof updateCanvasHead === "function") updateCanvasHead();
  }

  /* ── 矩阵筛选与行操作 ─────────────────────────────────────── */

  function applyMatrixFilter(filter) {
    if (typeof state === "undefined") return;
    state.matrixFilter = filter || "all";
    state.currentPage = 1;
    if (typeof renderCanvasRows === "function") renderCanvasRows(state.canvasRows || []);
  }

  function initMatrix() {
    const chips = $("matrixFilterChips");
    on(chips, "click", (event) => {
      const button = event.target.closest("[data-matrix-filter]");
      if (!button) return;
      applyMatrixFilter(button.dataset.matrixFilter || "all");
    });

    const issueView = $("issueView");
    on(issueView, "click", (event) => {
      const switchMatrix = event.target.closest("[data-issue-action='switch-matrix']");
      if (switchMatrix) {
        if (typeof setCanvasView === "function") setCanvasView("matrix");
        return;
      }
      const detail = event.target.closest("[data-issue-detail]");
      if (detail && typeof openIssueAdviceModal === "function") {
        openIssueAdviceModal(Number(detail.dataset.issueDetail), detail.dataset.issueCode || "");
        return;
      }
      const group = event.target.closest("[data-issue-regenerate-group]");
      if (group && typeof regenerateIndicatorCodes === "function") {
        const codes = String(group.dataset.issueCodes || "").split(",").filter(Boolean);
        regenerateIndicatorCodes(codes, { closeAdvice: group.dataset.issueCloseAfter === "1" }).catch((error) => {
          if (typeof toast === "function") toast(error.message, "error");
        });
        return;
      }
      const single = event.target.closest("[data-issue-regenerate]");
      if (single && typeof regenerateIndicatorCodes === "function") {
        regenerateIndicatorCodes([single.dataset.issueRegenerate]).catch((error) => {
          if (typeof toast === "function") toast(error.message, "error");
        });
      }
    });

    const body = $("indicatorRows");
    on(body, "click", (event) => {
      if (event.target.closest("[data-run-one]")) {
        closeMenus();
        return;
      }
      const opButton = event.target.closest("[data-row-ops]");
      if (opButton) {
        event.stopPropagation();
        const code = opButton.dataset.rowOps;
        const popover = body.querySelector(`.ops-popover[data-ops-for="${CSS.escape(code)}"]`);
        if (!popover) return;
        const willOpen = !popover.classList.contains("open");
        closeMenus(popover);
        popover.classList.toggle("open", willOpen);
        opButton.setAttribute("aria-expanded", willOpen ? "true" : "false");
        return;
      }
      const action = event.target.closest("[data-row-action]");
      if (action) {
        const code = action.dataset.code || "";
        const row = (state.canvasRows || []).find((item) => item.code === code);
        closeMenus();
        if (!row) return;
        state.layerSqlContextRow = {
          folderName: state.selectedCanvasName || "",
          indicatorCode: code,
          indicatorCodeValue: code,
        };
        state.contextFolder = { name: state.selectedCanvasName || "" };
        if (action.dataset.rowAction === "run") {
          if (typeof checkCurrentIndicatorForContextRow === "function") {
            checkCurrentIndicatorForContextRow().catch((error) => toast(error.message, "error"));
          }
        } else if (action.dataset.rowAction === "regenerate") {
          regenerateIndicatorCodes([code]).catch((error) => toast(error.message, "error"));
        } else if (action.dataset.rowAction === "drilldown") {
          if (typeof generateDrilldownSqlForContextRow === "function") {
            generateDrilldownSqlForContextRow().catch((error) => toast(error.message, "error"));
          }
        } else if (action.dataset.rowAction === "more") {
          // 阻止事件继续冒泡到 document：后者会把刚打开的旧右键菜单立即隐藏。
          event.stopPropagation();
          const trigger = body.querySelector(`[data-row-ops="${CSS.escape(code)}"]`);
          if (trigger) {
            const rect = trigger.getBoundingClientRect();
            if (typeof showIndicatorRowContextMenu === "function") {
              showIndicatorRowContextMenu(rect.left, rect.bottom + 4, {
                folderName: state.selectedCanvasName || "",
                indicatorCode: code,
              });
            }
          }
        }
        return;
      }
      const sqlButton = event.target.closest("[data-open-row-sql]");
      if (sqlButton) {
        const code = sqlButton.dataset.openRowSql;
        const row = (state.canvasRows || []).find((item) => item.code === code);
        if (!row) return;
        if (typeof openLayerSqlForRow === "function") openLayerSqlForRow(row);
        else {
          if (typeof openLayerSqlModal === "function") openLayerSqlModal(true);
          if (typeof renderCellLayerSql === "function") renderCellLayerSql(row, sqlButton.dataset.layer || "dws");
        }
      }
    });

    on($("issueAdviceModal"), "click", (event) => {
      if (event.target.closest("[data-issue-close-advice]") || event.target.closest("#closeIssueAdviceModal")) {
        closeIssueAdviceModal();
      }
    });
    on($("modalBackdrop"), "click", () => closeIssueAdviceModal());
  }

  /* ── 结果面板与运行坞 ─────────────────────────────────────── */

  function initResultPanel() {
    on($("showRunResult"), "click", () => {
      if (typeof setResultPanelHidden === "function") setResultPanelHidden(false);
    });
    on($("resultPanel"), "click", (event) => {
      if (event.target.closest("#hideResultPanel")) closeMenus();
    });
  }

  /* ── 启动 ─────────────────────────────────────────────────── */

  function boot() {
    initSystemTabs();
    initMenus();
    initCanvasHead();
    initMatrix();
    initResultPanel();
    if (typeof state !== "undefined" && typeof setCanvasView === "function") {
      setCanvasView(state.canvasView || "matrix");
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", boot);
  } else {
    boot();
  }
})();
