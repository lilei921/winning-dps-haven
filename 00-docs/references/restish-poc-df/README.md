# Restish DF 真实接口 POC

依据 [验证方案](../../discussions/2026-12-13-restish-df-live-poc.md) 执行 B01～B08。

## 当前状态

- Restish 2.3.0、Python 3.12.10、Node.js 22.22.2 已确认。
- 已生成两操作 Frame 契约与六操作 Integration 投影。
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
