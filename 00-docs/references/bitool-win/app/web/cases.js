/* Case 工作台（P1 第一版）：只读 Case API + 就绪推进。
 * 依赖现有 stdlib 静态服务与 /api/cases*，不引入构建链。 */
(() => {
  const state = { env: "", cases: [], selected: null, detail: null, readiness: null, timeline: [] };
  const $ = (id) => document.getElementById(id);

  function toast(message, type = "") {
    const el = $("toast");
    el.textContent = message;
    el.className = `toast ${type} open`;
    setTimeout(() => { el.className = `toast ${type}`; }, 2600);
  }

  async function api(path, options = {}) {
    const response = await fetch(path, { headers: { "Content-Type": "application/json" }, ...options });
    const payload = await response.json().catch(() => ({}));
    if (!response.ok) throw new Error(payload.error || `HTTP ${response.status}`);
    return payload;
  }

  function chip(text, kind) {
    const span = document.createElement("span");
    span.className = `chip ${kind || text}`;
    span.textContent = text;
    return span;
  }

  function node(tag, className, text) {
    const el = document.createElement(tag);
    if (className) el.className = className;
    if (text !== undefined) el.textContent = text;
    return el;
  }

  function renderCaseList() {
    const root = $("caseList");
    root.replaceChildren();
    const keyword = $("caseSearch").value.trim().toLowerCase();
    const rows = state.cases.filter((item) => {
      if (!keyword) return true;
      return [item.canvas_dir, item.menu_title, item.report_id, item.system]
        .filter(Boolean).some((value) => String(value).toLowerCase().includes(keyword));
    });
    $("caseCount").textContent = `${rows.length} / ${state.cases.length} 个 Case`;
    if (!rows.length) {
      root.append(node("p", "empty", state.cases.length ? "没有匹配的 Case" : "索引为空：先运行 make index"));
      return;
    }
    for (const item of rows) {
      const button = document.createElement("button");
      button.type = "button";
      button.className = `case-item${item.case_id === state.selected ? " active" : ""}`;
      button.append(node("strong", "", item.canvas_dir));
      const meta = node("small", "", `${item.system} · ${item.indicator_count} 指标 · `);
      meta.append(chip(item.state, item.state));
      button.append(meta);
      button.addEventListener("click", () => selectCase(item.case_id));
      root.append(button);
    }
  }

  function gateCard(gate) {
    const card = node("article", "gate-card");
    const head = document.createElement("header");
    head.append(node("strong", "", `${gate.gate}`), chip(gate.status, gate.status));
    card.append(head);
    const blockers = gate.blockers || [];
    if (!blockers.length) {
      card.append(node("p", "muted", gate.status === "pass" ? "通过" : "无阻塞项"));
    }
    for (const blocker of blockers.slice(0, 4)) {
      const box = node("div", "blocker");
      box.append(node("code", "", blocker.code || ""), document.createElement("br"), document.createTextNode(blocker.message || ""));
      if (blocker.action) {
        box.append(document.createElement("br"), node("span", "muted", `建议：${blocker.action}`));
      }
      card.append(box);
    }
    return card;
  }

  function renderDetail() {
    const root = $("caseDetail");
    root.replaceChildren();
    if (!state.detail) {
      root.append(node("p", "empty", "从左侧选择一个 Case。"));
      return;
    }
    const read = state.detail.case || {};
    const domain = (state.detail.domain && state.detail.domain.case) || null;
    const title = node("h2", "", read.canvas_dir || "未命名画布");
    const head = node("div", "");
    head.append(title);
    const chips = node("div", "toolbar");
    chips.append(chip(read.state || "unknown", read.state || "unknown"));
    if (domain && domain.state && domain.state !== read.state) {
      chips.append(chip(`领域态：${domain.state}`, domain.state));
    }
    chips.append(node("span", "muted", `${read.system || ""} · ${read.indicator_count || 0} 指标`));
    head.append(chips);
    root.append(head);

    if (read.state_reason) root.append(node("p", "muted", `原因：${read.state_reason}`));

    const actions = node("div", "toolbar");
    const applyButton = node("button", "primary", "计算就绪并推进");
    applyButton.addEventListener("click", applyReadiness);
    const refreshButton = node("button", "ghost", "刷新详情");
    refreshButton.addEventListener("click", () => selectCase(read.case_id, false));
    actions.append(applyButton, refreshButton);
    root.append(actions);

    root.append(node("h3", "", "就绪门禁"));
    const gates = state.readiness?.gates || [];
    if (!gates.length) {
      root.append(node("p", "muted", "尚未计算；点击“计算就绪并推进”。"));
    } else {
      const grid = node("div", "gate-grid");
      gates.forEach((gate) => grid.append(gateCard(gate)));
      root.append(grid);
      if (state.readiness.next_action) {
        root.append(node("p", "muted", `下一步：${state.readiness.next_action}`));
      }
    }

    const issues = state.detail.issues || [];
    root.append(node("h3", "", `问题（${issues.filter((item) => item.status === "open").length} 未关闭）`));
    if (!issues.length) root.append(node("p", "muted", "无问题。"));
    else {
      const list = node("ul", "issue-list");
      for (const issue of issues.slice(0, 20)) {
        const item = node("li", "");
        item.append(chip(issue.cause_code || "UNKNOWN", "unknown"), document.createTextNode(` ${issue.indicator_code || ""} ${issue.layer || ""}`));
        if (issue.detail) item.append(document.createElement("br"), node("span", "muted", issue.detail));
        list.append(item);
      }
      root.append(list);
    }

    const artifacts = state.detail.artifacts || [];
    root.append(node("h3", "", `交付物（${artifacts.length}）`));
    const artifactList = node("ul", "artifact-list");
    for (const artifact of artifacts.slice(0, 20)) {
      const item = node("li", "", `${artifact.kind} · ${artifact.path.split("/").pop()} · ${artifact.size} B`);
      if (artifact.sha256) item.append(document.createElement("br"), node("code", "", artifact.sha256.slice(0, 16) + "…"));
      artifactList.append(item);
    }
    if (!artifacts.length) artifactList.append(node("li", "muted", "无交付物"));
    root.append(artifactList);

    root.append(node("h3", "", "时间线"));
    if (!state.timeline.length) {
      root.append(node("p", "muted", "暂无事件；执行解析/生成/校验后会写入。"));
    } else {
      const list = node("ul", "event-list");
      for (const event of state.timeline.slice(0, 30)) {
        const item = node("li", "");
        item.append(node("time", "", event.created_at || ""), document.createTextNode(`${event.type} ${event.from_state || ""}→${event.to_state || ""}`));
        if (event.reason) item.append(document.createElement("br"), node("span", "muted", event.reason));
        list.append(item);
      }
      root.append(list);
    }
  }

  async function loadEnvironments() {
    try {
      const payload = await api("/api/index/summary");
      const environments = payload.data?.environments || [];
      const select = $("envSelect");
      select.replaceChildren(new Option("全部环境", ""));
      for (const env of environments) {
        select.append(new Option(`${env.env_key} · ${env.env_name || ""} (${env.cases})`, env.env_key));
      }
      if (!environments.length) toast("索引为空：先运行 make index", "error");
    } catch (error) {
      toast(`加载环境失败：${error.message}`, "error");
    }
  }

  async function loadCases() {
    try {
      const query = new URLSearchParams({ limit: "500" });
      if (state.env) query.set("env", state.env);
      const payload = await api(`/api/cases?${query}`);
      state.cases = payload.data || [];
      state.selected = null;
      state.detail = null;
      state.readiness = null;
      state.timeline = [];
      renderCaseList();
      renderDetail();
    } catch (error) {
      toast(`加载 Case 失败：${error.message}`, "error");
    }
  }

  async function selectCase(caseId, scroll = true) {
    state.selected = caseId;
    renderCaseList();
    try {
      const [detail, domain, readiness, timeline] = await Promise.all([
        api(`/api/cases/${encodeURIComponent(caseId)}`),
        api(`/api/cases/${encodeURIComponent(caseId)}/state`).catch(() => ({ data: {} })),
        api(`/api/cases/${encodeURIComponent(caseId)}/readiness`).catch(() => ({ data: {} })),
        api(`/api/cases/${encodeURIComponent(caseId)}/timeline`).catch(() => ({ data: [] })),
      ]);
      state.detail = { ...detail.data, domain: domain.data };
      state.readiness = readiness.data || null;
      state.timeline = timeline.data || [];
      renderDetail();
      if (scroll) $("caseDetail").scrollTop = 0;
    } catch (error) {
      toast(`加载详情失败：${error.message}`, "error");
    }
  }

  async function applyReadiness() {
    if (!state.selected) return;
    try {
      const payload = await api(`/api/cases/${encodeURIComponent(state.selected)}/readiness`, { method: "POST", body: "{}" });
      toast(`已推进：${payload.data?.state || "已更新"}`, "success");
      await loadCases();
      await selectCase(state.selected, false);
    } catch (error) {
      toast(`推进失败：${error.message}`, "error");
    }
  }

  function bind() {
    $("envSelect").addEventListener("change", (event) => { state.env = event.target.value; loadCases(); });
    $("caseSearch").addEventListener("input", renderCaseList);
    $("refreshButton").addEventListener("click", () => { loadEnvironments(); loadCases(); });
  }

  bind();
  loadEnvironments().then(loadCases);
})();
