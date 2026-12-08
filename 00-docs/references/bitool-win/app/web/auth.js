/* 可选本地令牌登录（P2）。后端未启用 METRICS_AUTH_TOKEN 时，此脚本只透传 fetch。 */
(() => {
  const KEY = "metricsAuthToken";
  const token = window.localStorage?.getItem(KEY) || "";
  const originalFetch = window.fetch.bind(window);

  function showLogin() {
    if (document.getElementById("authOverlay")) return;
    const overlay = document.createElement("div");
    overlay.id = "authOverlay";
    overlay.className = "auth-overlay";
    const card = document.createElement("div");
    card.className = "auth-card";
    const title = document.createElement("h2");
    title.textContent = "需要访问令牌";
    const hint = document.createElement("p");
    hint.textContent = "当前工具启用了本地认证。请输入 METRICS_AUTH_TOKEN 对应的令牌。";
    const input = document.createElement("input");
    input.type = "password";
    input.placeholder = "访问令牌";
    const button = document.createElement("button");
    button.type = "button";
    button.textContent = "进入";
    button.addEventListener("click", () => {
      const value = input.value.trim();
      if (!value) return;
      window.localStorage?.setItem(KEY, value);
      window.location.reload();
    });
    input.addEventListener("keydown", (event) => {
      if (event.key === "Enter") button.click();
    });
    card.append(title, hint, input, button);
    overlay.append(card);
    document.body.append(overlay);
    input.focus();
  }

  if (token) {
    window.fetch = async (input, init = {}) => {
      const headers = new Headers(init.headers || {});
      if (!headers.has("Authorization")) headers.set("Authorization", `Bearer ${token}`);
      const response = await originalFetch(input, { ...init, headers });
      if (response.status === 401) showLogin();
      return response;
    };
  }
})();
