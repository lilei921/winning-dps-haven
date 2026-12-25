/**
 * summary.mjs
 * 为 patrol（完整覆盖周期 + 实时流）、job（BATCH + STREAMING）、instance（task + process）
 * 统一生成确定性查询后总结（overview + rootCauseSummary + actionChecklist）。
 */

export function formatRate(numerator, denominator) {
  if (!denominator || denominator <= 0) return '无样本';
  return `${((numerator / denominator) * 100).toFixed(1)}% (${numerator}/${denominator})`;
}

// 兼容 actionChecklist 字段，只输出取证方向。实际修复和优先顺序由调查者判断。
function buildClusterAction(code, label, affectedCount, hosts, tables, template, scope, priority = null) {
  const checks = {
    LOG_SERVICE_UNAVAILABLE: '核对日志读取结果与受影响 Worker ' + (hosts?.join(', ') || '未知'),
    LOG_NOT_READY: '比对任务启动时间与日志落盘状态',
    ENGINE_RESULT_NULL: '查看引擎返回空结果之前的日志',
    INSPECT_ERROR: '核对失败的查询及其覆盖范围',
    STREAM_NEVER_STARTED: '核对提交时间、启动状态及任务日志可用性',
    UNKNOWN_TASK_ERROR: '保留脱敏异常原文并对照相邻任务和历史成功实例',
  };
  return { type: code || 'UNKNOWN_TASK_ERROR', priority: priority ?? 'P1',
    action: (checks[code] || '核对异常片段、任务状态和同期配置') + '（' + scope + '）' };
}

export function buildDiagnosisSummary(output) {
  const orgLabel = `${output.orgName || ''}(${output.orgId})`;

  if (output.command === 'patrol') {
    const batch = output.batch || null;
    const stream = output.stream || null;
    const batchMatched = batch?.matchedInWindow ?? 0;
    const batchSuccess = batch?.stateDistribution?.SUCCESS ?? 0;
    const abnormalList = batch?.abnormalJobList || [];
    const unrecoveredJobs = abnormalList.filter(j => !j.currentlyRecovered);
    const recoveredJobs = abnormalList.filter(j => j.currentlyRecovered);

    // 跨周期 + 实时流统一聚合根因大类
    const causeMap = new Map();
    const upsertCause = (key, init) => {
      if (!causeMap.has(key)) {
        causeMap.set(key, {
          ...init,
          affectedJobs: [],
          affectedTaskCount: 0,
          affectedTables: [],
          affectedHosts: [],
          blockingInstances: [],
        });
      }
      return causeMap.get(key);
    };

    // 1. 聚合周期作业（BATCH）
    for (const item of batch?.diagnosedTopJobs || []) {
      const diag = item.latestDiagnosis;
      if (!diag) continue;
      if (diag.errorLayer === 'JOB_LEVEL_INTERCEPT') {
        const entry = upsertCause('BATCH::JOB_LEVEL_INTERCEPT', {
          priority: 'P0',
          scope: 'BATCH',
          code: 'JOB_LEVEL_INTERCEPT',
          label: '作业级异常（未启动子任务）',
          rootCauseTemplate: diag.layerReason || 'serial_discard / 调度拦截',
        });
        if (!entry.affectedJobs.includes(item.jobBaseName)) entry.affectedJobs.push(item.jobBaseName);
        for (const bi of diag.blockingInstanceLookup?.blockingInstances || []) {
          entry.blockingInstances.push({
            jobBaseName: item.jobBaseName,
            processInstanceId: bi.processInstanceId,
            startTime: bi.startTime,
            duration: bi.duration,
            host: bi.host,
          });
        }
        continue;
      }

      for (const c of diag.errorClusters || []) {
        const code = c.classification?.code || 'UNKNOWN_TASK_ERROR';
        const template = c.rootCauseTemplate || c.classification?.label || '';
        const key = `BATCH::${code}::${template}`;
        const priority = ['LOG_SERVICE_UNAVAILABLE', 'FLINK_MEMORY_OR_CHECKPOINT'].includes(code)
          ? 'P0'
          : code === 'INSPECT_ERROR'
            ? 'P2'
            : 'P1';
        const entry = upsertCause(key, {
          priority,
          scope: 'BATCH',
          code,
          label: c.classification?.label || code,
          rootCauseTemplate: template,
        });
        if (!entry.affectedJobs.includes(item.jobBaseName)) entry.affectedJobs.push(item.jobBaseName);
        entry.affectedTaskCount += c.affectedCount || 0;
        for (const tbl of c.affectedTables || []) {
          if (!entry.affectedTables.includes(tbl)) entry.affectedTables.push(tbl);
        }
        for (const h of c.affectedHosts || []) {
          if (!entry.affectedHosts.includes(h)) entry.affectedHosts.push(h);
        }
      }
    }

    // 2. 聚合实时流作业（STREAM）——修复原遗漏
    for (const sJob of stream?.diagnosedTopStreamJobs || []) {
      for (const c of sJob.errorClusters || []) {
        const code = c.classification?.code || 'UNKNOWN_TASK_ERROR';
        const template = c.rootCauseTemplate || c.classification?.label || '';
        const key = `STREAM::${code}::${template}`;
        const priority = ['LOG_SERVICE_UNAVAILABLE', 'FLINK_MEMORY_OR_CHECKPOINT'].includes(code)
          ? 'P0'
          : code === 'STREAM_NEVER_STARTED' && sJob.withLogCount === 0
            ? 'P2'
            : 'P1';
        const entry = upsertCause(key, {
          priority,
          scope: 'STREAM',
          code,
          label: c.classification?.label || code,
          rootCauseTemplate: template,
        });
        if (!entry.affectedJobs.includes(sJob.streamJobName)) entry.affectedJobs.push(sJob.streamJobName);
        entry.affectedTaskCount += c.affectedCount || 0;
        for (const tbl of c.affectedTables || []) {
          if (!entry.affectedTables.includes(tbl)) entry.affectedTables.push(tbl);
        }
        for (const h of c.affectedHosts || []) {
          if (!entry.affectedHosts.includes(h)) entry.affectedHosts.push(h);
        }
      }
    }

    const rootCauseSummary = [...causeMap.values()]
      .sort((a, b) =>
        a.priority === b.priority
          ? b.affectedJobs.length - a.affectedJobs.length
          : a.priority.localeCompare(b.priority),
      )
      .map(e => {
        if (!e.affectedTables.length) delete e.affectedTables;
        if (!e.affectedHosts.length) delete e.affectedHosts;
        if (!e.blockingInstances.length) delete e.blockingInstances;
        if (!e.affectedTaskCount) delete e.affectedTaskCount;
        return e;
      });

    const actionChecklist = [];
    const freshness = batch?.schedulerFreshness;
    if (freshness?.possibleSchedulerStall) {
      actionChecklist.push({
        priority: 'P0',
        type: 'SCHEDULER_STALL',
        action: `核查调度服务状态：距上次运行（${freshness.latestRecordStartTime}）已静默 ${freshness.minutesSinceLastRun} 分钟无新触发（自适应阈值 ${freshness.thresholdMinutes} 分钟）`,
      });
    }

    for (const rc of rootCauseSummary) {
      if (rc.code === 'JOB_LEVEL_INTERCEPT') {
        if (rc.blockingInstances?.length) {
          for (const bi of rc.blockingInstances) {
            actionChecklist.push({
              priority: 'P0',
              type: 'VERIFY_BLOCKING_INSTANCE',
              action: `核实同作业在跑实例是否阻塞调度，实例 ${bi.processInstanceId}（${bi.jobBaseName}，自 ${bi.startTime} 起已运行 ${bi.duration}）`,
            });
          }
        } else {
          actionChecklist.push({
            priority: 'P2',
            type: rc.code,
            action: `核查被拦截作业 ${rc.affectedJobs.join('、')} 的并发策略与触发频率（阻塞关系未确认）`,
          });
        }
      } else {
        const scopeLabel = `${rc.scope === 'STREAM' ? '实时流作业 ' : '作业 '}${rc.affectedJobs.join('、')}`;
        actionChecklist.push(
          buildClusterAction(
            rc.code,
            rc.label,
            rc.affectedTaskCount || 0,
            rc.affectedHosts,
            rc.affectedTables,
            rc.rootCauseTemplate,
            scopeLabel,
            rc.priority,
          ),
        );
      }
    }

    return {
      overview: {
        org: orgLabel,
        sampledAt: output.sampledAt,
        timeWindow: output.timeWindow,
        batchSuccessRate: batch ? formatRate(batchSuccess, batchMatched) : null,
        batchStateDistribution: batch?.stateDistribution ?? null,
        batchWindowTruncated: batch?.windowTruncated ?? false,
        unrecoveredAbnormalJobs: unrecoveredJobs.length,
        recoveredAbnormalJobs: recoveredJobs.length,
        recoveredJobNames: recoveredJobs.length ? recoveredJobs.map(j => j.jobBaseName) : undefined,
        streamAbnormalCount: stream ? stream.abnormalCountInScope : null,
        streamUniqueAbnormalJobs: stream ? stream.uniqueStreamJobs : null,
        streamWindowTruncated: stream ? stream.windowTruncated : false,
        schedulerStallAlert: freshness?.possibleSchedulerStall
          ? `距上次调度（${freshness.latestRecordStartTime}）已静默 ${freshness.minutesSinceLastRun} 分钟（阈值 ${freshness.thresholdMinutes}m）`
          : null,
      },
      rootCauseSummary,
      actionChecklist,
    };
  }

  if (output.command === 'job') {
    if (output.status) return null;

    if (output.executionMode === 'STREAMING') {
      const sd = output.streamDiagnosis;
      const rootCauseSummary = (sd?.diagnosedTopStreamJobs || []).flatMap(j =>
        (j.errorClusters || []).map(c => ({
          streamJobName: j.streamJobName,
          code: c.classification?.code,
          label: c.classification?.label,
          affectedCount: c.affectedCount,
          affectedHosts: c.affectedHosts,
          affectedTables: c.affectedTables,
          rootCauseTemplate: c.rootCauseTemplate,
        })),
      );
      const actionChecklist = rootCauseSummary.map(rc =>
        buildClusterAction(
          rc.code,
          rc.label,
          rc.affectedCount,
          rc.affectedHosts,
          rc.affectedTables,
          rc.rootCauseTemplate,
          `实时流作业 ${rc.streamJobName}`,
        ),
      );

      return {
        overview: {
          org: orgLabel,
          jobName: output.scheduleJob?.name || null,
          executionMode: 'STREAMING',
          releaseState: output.scheduleJob?.releaseState || null,
          matchedRecords: output.matchedStreamTaskRecords,
          windowTruncated: output.windowTruncated ?? false,
          withLogOrStartCount: sd?.withLogOrStartCount ?? 0,
          neverStartedCount: sd?.neverStartedCount ?? 0,
        },
        rootCauseSummary,
        actionChecklist,
      };
    }

    const hs = output.historySummary;
    const latestDiag = output.diagnoses?.[0] || null;
    const successCount = hs?.stateDistribution?.SUCCESS ?? 0;
    const checkedRuns = hs?.checkedRuns ?? 0;
    const actionChecklist = [];

    if (latestDiag?.errorLayer === 'JOB_LEVEL_INTERCEPT') {
      const bis = latestDiag.blockingInstanceLookup?.blockingInstances || [];
      if (bis.length) {
        for (const bi of bis) {
          actionChecklist.push({
            priority: 'P0',
            type: 'VERIFY_BLOCKING_INSTANCE',
            action: `核实同作业在跑实例是否阻塞调度，实例 ${bi.processInstanceId}（自 ${bi.startTime} 起已运行 ${bi.duration}）`,
          });
        }
      } else {
        actionChecklist.push({
          priority: 'P1',
          type: 'JOB_LEVEL_INTERCEPT',
          action: `核查调度拦截原因：${latestDiag.layerReason}`,
        });
      }
    } else if (latestDiag) {
      for (const c of latestDiag.errorClusters || []) {
        actionChecklist.push(
          buildClusterAction(
            c.classification?.code,
            c.classification?.label,
            c.affectedCount,
            c.affectedHosts,
            c.affectedTables,
            c.rootCauseTemplate,
            `${c.affectedCount} 个子任务`,
          ),
        );
      }
    }

    return {
      overview: {
        org: orgLabel,
        jobName: output.scheduleJob?.name || latestDiag?.jobBaseName || null,
        executionMode: 'BATCH',
        releaseState: output.scheduleJob?.releaseState || null,
        crontab: output.scheduleJob?.crontab || null,
        historySuccessRate: formatRate(successCount, checkedRuns),
        windowTruncated: hs?.windowTruncated ?? false,
        trendPattern: hs?.trendPattern || null,
        latestErrorLayer: latestDiag?.errorLayer || (hs?.trendPattern === 'ALL_HEALTHY' ? 'HEALTHY' : null),
        latestTaskPassRate: latestDiag?.taskSummary
          ? formatRate(latestDiag.taskSummary.succeededTaskCount, latestDiag.taskSummary.totalTasks)
          : null,
      },
      rootCauseSummary: (latestDiag?.errorClusters || []).map(c => ({
        code: c.classification?.code,
        label: c.classification?.label,
        affectedCount: c.affectedCount,
        affectedHosts: c.affectedHosts,
        affectedTables: c.affectedTables,
        rootCauseTemplate: c.rootCauseTemplate,
      })),
      actionChecklist,
    };
  }

  if (output.command === 'instance') {
    if (output.targetType === 'task') {
      const d = output.detail;
      const primary = d?.exceptionBlocks?.[0] || null;
      const code = d?.classification?.code || 'UNKNOWN_TASK_ERROR';
      const label = d?.classification?.label || code;
      const template = primary?.rootCauseTemplate || label;
      const actionChecklist = [
        buildClusterAction(
          code,
          label,
          1,
          d?.host ? [d.host] : undefined,
          d?.configEvidence?.target?.table ? [d.configEvidence.target.table] : undefined,
          template,
          `任务实例 ${d?.taskInstanceId}`,
        ),
      ];
      return {
        overview: {
          org: orgLabel,
          targetType: 'task',
          taskInstanceId: d?.taskInstanceId,
          code,
          label,
          rootCauseTemplate: template,
        },
        rootCauseSummary: [
          {
            code,
            label,
            affectedCount: 1,
            affectedHosts: d?.host ? [d.host] : undefined,
            rootCauseTemplate: template,
          },
        ],
        actionChecklist,
      };
    }

    const diag = output.diagnosis;
    const actionChecklist = [];
    if (diag?.errorLayer === 'JOB_LEVEL_INTERCEPT') {
      const bis = diag.blockingInstanceLookup?.blockingInstances || [];
      if (bis.length) {
        for (const bi of bis) {
          actionChecklist.push({
            priority: 'P0',
            type: 'VERIFY_BLOCKING_INSTANCE',
            action: `核实同作业在跑实例是否阻塞调度，实例 ${bi.processInstanceId}（自 ${bi.startTime} 起已运行 ${bi.duration}）`,
          });
        }
      } else {
        actionChecklist.push({
          priority: 'P1',
          type: 'JOB_LEVEL_INTERCEPT',
          action: `核查调度拦截原因：${diag.layerReason}`,
        });
      }
    } else {
      for (const c of diag?.errorClusters || []) {
        actionChecklist.push(
          buildClusterAction(
            c.classification?.code,
            c.classification?.label,
            c.affectedCount,
            c.affectedHosts,
            c.affectedTables,
            c.rootCauseTemplate,
            `${c.affectedCount} 个子任务`,
          ),
        );
      }
    }

    return {
      overview: {
        org: orgLabel,
        targetType: 'process',
        processInstanceId: diag?.processInstanceId,
        jobBaseName: diag?.jobBaseName,
        errorLayer: diag?.errorLayer,
        taskPassRate: diag?.taskSummary
          ? formatRate(diag.taskSummary.succeededTaskCount, diag.taskSummary.totalTasks)
          : null,
      },
      rootCauseSummary: (diag?.errorClusters || []).map(c => ({
        code: c.classification?.code,
        label: c.classification?.label,
        affectedCount: c.affectedCount,
        affectedHosts: c.affectedHosts,
        affectedTables: c.affectedTables,
        rootCauseTemplate: c.rootCauseTemplate,
      })),
      actionChecklist,
    };
  }

  return null;
}
