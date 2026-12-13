# Restish DF 真实接口 POC

依据 [验证方案](../../discussions/2026-12-13-restish-df-live-poc.md) 执行 B01～B08。

## 当前状态

- Restish 2.3.0、Python 3.12.10、Node.js 22.22.2 已确认。
- 已生成两操作 Frame 契约，以及第一阶段六操作、第二阶段增量后的共 25 操作 Integration 投影。
- B01 PASS：Restish 经 Frame 网关取得真实机构列表，并按指定 String orgId 唯一匹配机构。
- B02 PASS：Restish 登录成功，Integration 已复用同一 Token 和机构；临时登录请求及原始 Token 响应已删除，仅留存脱敏结果。
- B03 PASS：`pageEtlJob` 唯一匹配 `WiNEX-住院费用_副本_202612111040`，Job ID=`542323719725056`，机构和 OFFLINE 状态正确。
- B04 PASS：完整 Job 查询成功，6 个 DF Task 的 ID 集合、Job ID 和机构关联一致；已组装 `job-before.json`。
- B05 PASS：Task `542323724328960` 完整详情查询成功，含 9 个 Step、8 个 Hop；Job/Task DTO 未发现超安全整数或精确小数，本机 Mock 的 `@file` 请求体逐字段、值和 JSON 类型严格一致。
- B06 PASS：仅修改完整 Job 顶层 remark 并保存；`pageEtlJob/getJobDetail/getTaskDetails` 回读一致，除 Job 服务端 `updateTime` 外无其他差异。
- B07 PASS：仅修改完整 DF Task 顶层 remark 并保存；回读确认产品重建 352 个列元数据 ID，并更新任务、步骤、表和映射维护时间。按稳定 Step/Hop ID 对齐返回顺序后，其余字段、值和类型（含映射、SQL、数据源、目标表及关联）严格一致。
- B08 PASS：按先 Task、后 Job 顺序，基于最新完整 DTO 恢复原始 remark 并回读。Job/Task 业务字段和任务 ID 集合均恢复；无未解释差异。服务端维护时间及重建的列元数据物理 ID 按方案不回滚。
- 已清理 Integration Token；临时加密登录请求和原始 Token 响应均已删除。
- 详细结果：`private/evidence/B06-result.json`、`B07-result.json`、`B08-task-result.json`、`B08-final-result.json`。

## 第二阶段状态

- 已按方案第 6 节将 ETL 调试、日志、调度及监控操作加入本地契约；按方案 6.2 补充 `log/getTaskInstances` 用于执行实例关联，共 26 个操作。
- 切换机构后使用 `490029692674048`（2604-5x）、作业 `5X-手术麻醉执行记录_副本_202612111400`（`542372807651328`）、任务 `surg_exec_record`（`542372812279808`）。
- C01 PASS：完整 DF Task 读取成功（10 Step、9 Hop），DTO 无超安全整数；`generateSql` 返回 SQL（SHA-256 `fa7a1fc803f6301f0d2a29ffceb340a8af70ae9af3ea741afa8de312d1509f0c`），目标表 `public.surg_exec_record` 基线 7475 行。
- C02 PASS：一次 `testDfTask` 提交，唯一关联实例 `543033839271936`，终态 `SUCCESS`。
- C03 PASS：日志完整分页（1285 行偏移）确认 `SUCCESS`；目标表本次写入 100 行，业务键唯一、无空值，`encounter_type_no=4`、`sys_soid=WN_SM` 等转换结果正确。
- C04 PASS（复用）：该作业已存在唯一 BATCH 调度 `542387322699776`（9 子任务、OFFLINE），按方案不创建重复调度。
- C05 PASS：仅修改调度顶层 remark 并保存；回读 remark 生效，9 个任务节点、拓扑和 Cron 配置不变，仅服务端维护时间和重建的 relation 物理 ID 变化。
- C06 PASS（按方案验收口径）：`executeOnce` 需至少勾选一个子任务；前两次业务失败（未产生实例），第三次仅勾选 `surg_exec_record` 后提交成功。流程实例 `543036182089728`、任务实例 `543036188299264` 唯一关联；运行约 18 分钟仍未终态（`select-count` 2→764、`insert-count=0`），按授权调用 `task/stopTask` 停止，终态 `KILL`、流程 `STOP`。Restish 的职责是提交与结果获取，执行时长由外部计算负责；目标表本次部分写入 94 行。
- C07 PASS（`surg_bld_transfusion` 重测）：12:00:04 Cron 触发唯一流程实例 `543050974085120`、任务实例 `543050980315136`，终态 **SUCCESS**（12:02:08–12:02:50）；触发完成后等待 20 秒下线，首次成功，父作业及 9 个任务 `OFFLINE`。目标表 `public.surg_bld_transfusion` 本次重写 1364 行，业务键唯一、`hospital_soid` 与 `sys_soid` 正确；`encounter_type_no=4 → 住院` 416 行、`1 → 门诊` 11 行、`1 → NULL` 937 行，NULL 与历史基线一致。无活动实例。
- C08 PASS：用户手动全量上线后，流程实例 `543047402708992` 的 9 个任务全部终态（8 SUCCESS、`surg_exec_record` KILL）；调度已下线，父作业及 9 个任务 `OFFLINE`，全部流程实例 `STOP`，无活动实例。`surg_bld_transfusion` 目标表写入 1364 行，业务键唯一、`hospital_soid` 与 `sys_soid` 正确、`encounter_type_no=4/住院`。调度 `remark` 残留 `restish-poc-20261213T025750Z`（null/空串被忽略）；Integration Token 已移除，未调用删除接口。
- 长任务策略见 [长时间运行 ETL 任务应对策略](../../discussions/2026-12-13-restish-long-running-task-strategy.md)。
- 结果证据：`private/evidence/C06-result.json`、`C08-result.json`。
- 第一阶段的 `WiNEX-住院费用_副本_202612111040` 只获得配置保存/恢复验证，不自动视为可执行 ETL 或调度的授权对象。
- 上线和 Cron 触发必须单独明确授权；未确认前不调用 `scheduleOnline`。

## 目录边界

- `scripts/`：可入库的契约准备、无损比较与执行辅助脚本。
- `private/`：真实配置、凭据派生文件、Token、DTO、原始响应和证据；已被 `.gitignore` 排除。
- 所有真实业务 HTTP 请求必须使用官方 Restish 2.3.0，辅助脚本不得替代业务请求。

## 准备契约

从仓库根目录执行：

```sh
python -X utf8 00-docs/references/restish-poc-df/scripts/prepare_contracts.py
```

开始真实验证前，必须另行确认 DEV origin、userId、预期 orgId、离线授权 Job ID 和 DF Task ID。密码仅通过本机私密凭据提供。B01～B05 全部通过后才允许进入写入阶段。
