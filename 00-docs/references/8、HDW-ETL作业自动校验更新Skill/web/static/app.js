const fields = [
  "profession",
  "indicatorCodes",
  "jobId",
  "jobName",
  "transformNames",
  "sqlDir",
  "repairDir",
  "dfConfig",
  "dbConfig",
  "dbConnection",
  "timestamp",
];

const checks = [
  "skipRuntimeCheck",
  "requireRuntimeCheck",
  "executeUpdate",
  "executeDfDebug",
];

let activeJobId = null;
let pollTimer = null;

function $(id) {
  return document.getElementById(id);
}

function formData() {
  const data = {};
  for (const id of fields) {
    data[id] = $(id).value.trim();
  }
  for (const id of checks) {
    data[id] = $(id).checked;
  }
  return data;
}

function setStatus(message) {
  $("serverStatus").textContent = message;
}

function renderJob(job) {
  if (!job) {
    return;
  }
  activeJobId = job.id;
  $("activeJobLabel").textContent = job.id;
  $("jobStatus").textContent = job.status || "-";
  $("returnCode").textContent = job.returnCode === null || job.returnCode === undefined ? "-" : String(job.returnCode);
  $("logBox").textContent = job.log || "任务已启动，等待输出。";

  const output = job.output || {};
  $("workDir").textContent = output.workDir || "-";

  const links = [];
  if (output.markdownReport) {
    links.push(["流水线报告", output.markdownReport]);
  }
  if (output.pipelineReport) {
    links.push(["JSON 报告", output.pipelineReport]);
  }
  if (output.repairSqlDir) {
    links.push(["修复目录说明", `${output.repairSqlDir}\\manifest.json`]);
  }

  $("reportLinks").innerHTML = "";
  for (const [label, path] of links) {
    const link = document.createElement("a");
    link.href = `/api/file?path=${encodeURIComponent(path)}`;
    link.target = "_blank";
    link.textContent = label;
    $("reportLinks").appendChild(link);
  }

  if (job.status === "running") {
    setStatus("运行中");
  } else if (job.status === "success") {
    setStatus("完成");
  } else if (job.status === "failed") {
    setStatus("失败");
  }
}

async function refreshActiveJob() {
  if (!activeJobId) {
    return;
  }
  const response = await fetch(`/api/jobs/${activeJobId}`);
  const job = await response.json();
  renderJob(job);
  if (job.status !== "running" && pollTimer) {
    clearInterval(pollTimer);
    pollTimer = null;
  }
}

async function startJob() {
  const data = formData();
  if (data.executeUpdate && !confirm("确认要把修复 SQL 回写到 DataFactory？这会调用真实保存接口。")) {
    return;
  }
  if (data.executeDfDebug && !confirm("确认要触发 DF 设计器调试执行？这可能实际执行 SQL。")) {
    return;
  }

  setStatus("提交中");
  const response = await fetch("/api/jobs", {
    method: "POST",
    headers: {"Content-Type": "application/json"},
    body: JSON.stringify(data),
  });
  const payload = await response.json();
  if (!response.ok) {
    setStatus("参数错误");
    $("logBox").textContent = payload.error || "启动失败";
    return;
  }
  renderJob(payload);
  if (pollTimer) {
    clearInterval(pollTimer);
  }
  pollTimer = setInterval(refreshActiveJob, 1500);
}

async function refreshJobs() {
  if (activeJobId) {
    await refreshActiveJob();
    return;
  }
  const response = await fetch("/api/jobs");
  const payload = await response.json();
  if (payload.jobs && payload.jobs.length) {
    renderJob(payload.jobs[0]);
  }
}

function resetForm() {
  for (const id of fields) {
    if (id === "dfConfig") {
      $(id).value = "config\\df_login_config.json";
    } else if (id === "dbConfig") {
      $(id).value = "config\\postgresql_connections.json";
    } else if (id === "timestamp") {
      $(id).value = "1970-01-01 00:00:00";
    } else {
      $(id).value = "";
    }
  }
  for (const id of checks) {
    $(id).checked = false;
  }
}

$("runBtn").addEventListener("click", startJob);
$("refreshBtn").addEventListener("click", refreshJobs);
$("resetBtn").addEventListener("click", resetForm);
