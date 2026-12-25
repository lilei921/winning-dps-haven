import { buildDiagnosisSummary } from '../summary.mjs';

export function collectEvidenceGaps(output) {
  const gaps = new Set();
  for (const page of output.coverage || []) {
    if (page.windowTruncated || page.stopReason === 'QUERY_ERROR') gaps.add(page.source + ': ' + page.stopReason);
    if (page.missingTime) gaps.add(page.source + ': MISSING_TIME');
    if (page.duplicates) gaps.add(page.source + ': DUPLICATE_ROWS');
  }
  if (output.status) gaps.add(output.status);
  if (output.diagnosis?.childTasks?.length === 0) gaps.add('NO_CHILD_TASKS');
  const batch = output.batch;
  if (batch?.abnormalJobList.filter(j => !j.currentlyRecovered).length > batch?.diagnosedTopJobs.length)
    gaps.add('BATCH_TOP_LIMIT');
  const stream = output.stream || output.streamDiagnosis;
  if (stream && stream.uniqueStreamJobs > stream.diagnosedTopStreamJobs.length) gaps.add('STREAM_TOP_LIMIT');
  const diagnoses = [output.diagnosis, ...(output.diagnoses || []),
    ...(batch?.diagnosedTopJobs || []).map(j => j.latestDiagnosis),
    ...(stream?.diagnosedTopStreamJobs || [])].filter(Boolean);
  for (const diag of diagnoses) {
    if (diag.blockingInstanceLookup) gaps.add('BLOCKING_' + diag.blockingInstanceLookup.status);
    if (diag.errorLayer === 'INSPECT_ERROR') gaps.add('INSPECT_ERROR');
    if (diag.errorLayer !== 'JOB_LEVEL_INTERCEPT' && (diag.taskSummary?.omittedAbnormalTasks || diag.omittedAbnormalTasks)) gaps.add('TASK_SAMPLE');
    if (diag.truncatedLogs) gaps.add('LOG_TRUNCATED');
    for (const cluster of diag.errorClusters || []) {
      const code = cluster.classification?.code;
      if (['NO_EXCEPTION_MARKER', 'UNKNOWN_TASK_ERROR', 'LOG_SERVICE_UNAVAILABLE', 'LOG_NOT_READY', 'INSPECT_ERROR', 'ENGINE_RESULT_NULL'].includes(code)) gaps.add(code);
    }
  }
  if (output.detail?.classification?.code &&
      ['NO_EXCEPTION_MARKER', 'UNKNOWN_TASK_ERROR', 'LOG_SERVICE_UNAVAILABLE', 'LOG_NOT_READY', 'INSPECT_ERROR', 'ENGINE_RESULT_NULL'].includes(output.detail.classification.code))
    gaps.add(output.detail.classification.code);
  if (output.detail?.logTruncated) gaps.add('LOG_TRUNCATED');
  if (stream && !(stream.matchedInWindow ?? output.matchedStreamTaskRecords)) gaps.add('NO_STREAM_RECORDS');
  if (batch && !batch.matchedInWindow) gaps.add('NO_BATCH_RECORDS');
  return [...gaps];
}

// 兼容既有汇总结构，并在每条聚类上标记它所能证明的内容。
export function attachSummary(output) {
  const summary = (!output.status && buildDiagnosisSummary(output)) || {
    overview: { org: output.orgName, sampledAt: output.sampledAt, command: output.command,
      status: output.status,
      executionMode: output.executionMode },
    rootCauseSummary: [], actionChecklist: [],
  };
  for (const group of summary.rootCauseSummary) {
    group.evidenceType = group.code === 'LOG_SERVICE_UNAVAILABLE' ? 'LOG_ACCESS'
      : group.code === 'JOB_LEVEL_INTERCEPT' ? 'EXECUTION_STATE' : 'ERROR_PATTERN';
  }
  for (const item of summary.actionChecklist) item.purpose = 'VERIFY';
  summary.evidenceGaps = collectEvidenceGaps(output);
  summary.scope = 'OBSERVATIONS_ONLY';
  return { ...output, summary };
}
