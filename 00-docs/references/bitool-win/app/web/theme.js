/* ==========================================================================
   皮肤切换：浅色 / 深色 / 跟随系统
   主题在 <head> 内联脚本中先行应用，避免刷新时闪白。
   ========================================================================== */
(function () {
  "use strict";

  const STORAGE_KEY = "biCanvasValueTool.theme";
  const MODES = new Set(["light", "dark", "system"]);
  const LABELS = { light: "浅色", dark: "深色", system: "跟随系统" };
  const ICONS = {
    light: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/></svg>',
    dark: '<svg viewBox="0 0 24 24"><path d="M20 14.5A8 8 0 0 1 9.5 4a7 7 0 1 0 10.5 10.5Z"/></svg>',
    system: '<svg viewBox="0 0 24 24"><rect x="3" y="4" width="18" height="12" rx="2"/><path d="M8 20h8M12 16v4"/></svg>',
  };

  const $ = (id) => document.getElementById(id);
  const media = window.matchMedia ? window.matchMedia("(prefers-color-scheme: dark)") : null;

  function storedMode() {
    try {
      const value = window.localStorage?.getItem(STORAGE_KEY) || "";
      return MODES.has(value) ? value : "light";
    } catch {
      return "light";
    }
  }

  function isDark(mode) {
    if (mode === "dark") return true;
    if (mode === "system") return Boolean(media?.matches);
    return false;
  }

  function updateChrome(mode) {
    const label = $("themeLabel");
    const icon = $("themeIcon");
    const button = $("openThemeMenu");
    if (label) label.textContent = LABELS[mode] || LABELS.light;
    if (icon) icon.innerHTML = ICONS[mode] || ICONS.light;
    if (button) {
      button.setAttribute("title", `当前皮肤：${LABELS[mode] || LABELS.light}（点击切换）`);
      button.setAttribute("aria-label", `当前皮肤：${LABELS[mode] || LABELS.light}`);
    }
    document.querySelectorAll("#themeMenu [data-theme-mode]").forEach((option) => {
      const selected = option.dataset.themeMode === mode;
      option.setAttribute("aria-checked", selected ? "true" : "false");
    });
  }

  function applyTheme(mode, { persist = true } = {}) {
    const nextMode = MODES.has(mode) ? mode : "light";
    const dark = isDark(nextMode);
    const root = document.documentElement;
    root.setAttribute("data-theme", dark ? "dark" : "light");
    root.setAttribute("data-theme-mode", nextMode);
    const themeColor = $("themeColor");
    if (themeColor) themeColor.setAttribute("content", dark ? "#0c1015" : "#f3f5f9");
    if (persist) {
      try {
        window.localStorage?.setItem(STORAGE_KEY, nextMode);
      } catch {
        // 存储不可用时只在当前页面生效。
      }
    }
    updateChrome(nextMode);
    window.dispatchEvent(new CustomEvent("themechange", { detail: { mode: nextMode, dark } }));
  }

  function closeThemeMenu() {
    const menu = $("themeMenu");
    const button = $("openThemeMenu");
    if (menu) menu.classList.remove("open");
    if (button) button.setAttribute("aria-expanded", "false");
  }

  function toggleThemeMenu() {
    if (typeof window.toggleFloatingMenu === "function") {
      window.toggleFloatingMenu("themeMenu", "openThemeMenu");
      return;
    }
    const menu = $("themeMenu");
    const button = $("openThemeMenu");
    if (!menu || !button) return;
    const open = !menu.classList.contains("open");
    menu.classList.toggle("open", open);
    button.setAttribute("aria-expanded", open ? "true" : "false");
  }

  function bind() {
    const button = $("openThemeMenu");
    const menu = $("themeMenu");
    if (button) {
      button.addEventListener("click", (event) => {
        event.stopPropagation();
        toggleThemeMenu();
      });
    }
    if (menu) {
      menu.addEventListener("click", (event) => {
        const option = event.target.closest("[data-theme-mode]");
        if (!option) return;
        applyTheme(option.dataset.themeMode || "light");
        if (typeof window.closeFloatingMenus === "function") window.closeFloatingMenus();
        else closeThemeMenu();
      });
      menu.addEventListener("keydown", (event) => {
        const options = Array.from(menu.querySelectorAll("[data-theme-mode]"));
        const index = options.indexOf(document.activeElement);
        if (event.key === "ArrowDown" || event.key === "ArrowUp") {
          event.preventDefault();
          if (!options.length) return;
          const delta = event.key === "ArrowDown" ? 1 : -1;
          const next = (Math.max(0, index) + delta + options.length) % options.length;
          options[next].focus();
        }
        if (event.key === "Escape") {
          closeThemeMenu();
          button?.focus();
        }
      });
    }
    if (media) {
      const onChange = () => {
        if (document.documentElement.getAttribute("data-theme-mode") === "system") {
          applyTheme("system", { persist: false });
        }
      };
      if (media.addEventListener) media.addEventListener("change", onChange);
      else media.addListener?.(onChange);
    }
  }

  applyTheme(storedMode(), { persist: false });
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", bind);
  } else {
    bind();
  }
})();
