# 集成作业

已实测网关路径前缀：`/dataintegration/api/v1/job/`。下表 Path 为此前缀下的相对路径，调用时拼成完整 Path。

从 pageEtlJob.data[] 选择单条完整 Job 对象。查询任务列表见 [task](task.md)。已有 Job 的 saveJob 使用该对象并以 getTaskDetails.data 替换 tasks；不要传外层响应信封或空任务占位数组。新建、部分任务更新及空 tasks 的语义未确认。

| Method | Path | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|
| POST | pageEtlJob | read | Body：index、size、searchKey、key；样本 key.shareFlag=-1 | data 作业数组、count；搜索、分页规则未全面验证 | page-etl-job |
| POST | getJobDetails | read | Body：{}、orgId 或 id+orgId | data 数组；无正文失败，空对象可成功 | get-job-details |
| POST | getJobDetail | read | Body：pageEtlJob.data[] 单条完整 Job | data 单个 Job，含 tasks；仅 id 曾返回空对象，仅 id+orgId 曾重复键失败 | get-job-detail |
| POST | saveJob | write | 完整 Job + getTaskDetails.data 赋给 tasks | data 保存后的 Job；已有完整对象保存已验证，独立新建未验证；原值保存亦改变 updateTime | save-job |
| POST | checkBigDataJob | read | 完整 Job | data 数组，样本为空 | check-big-data-job |
| GET | getJobShares | read | Query jobId、orgId，无正文 | data 共享记录数组，样本为空 | get-job-shares |
| POST | copyJob | write | Query orgId；Body 完整 Job；需要任务时使用实际 tasks | 成功提示不含新 ID；回查列表和任务列表，空 tasks 样本产生空任务副本，含 tasks 样本复制成功，因其他字段也不同，根因未确认 | copy-job |
| POST | deleteJob | write | Body 完整目标 Job；本次无 query | 已验证离线测试副本删除及列表回查；不证明物理删除所有关联数据 | delete-job |
| POST | updateJobs | write | Query orgId；Body Job 数组 | 单项备注变更已验证，不用列表空 tasks 更新有任务作业 | update-jobs |
| POST | updateRemark | write | Query orgId；Body jobId、orgId、remark | 备注更新后回查成功 | update-remark |
| POST | exportJobs | read | Query multiFile=false；Body Job 数组 | HTTP 200 返回 XLSX，不是 JSON；保存响应文件，未验证导入或多作业导出 | export-jobs |
| POST | testJob | write | Job 对象 | 空 tasks 样本业务失败，未验证整库/入湖调试成功 | test-job |
| POST | checkBatchAndStream | read | 完整 Job，tasks 来自任务列表 | 含 tasks 样本 data=true；空 tasks 失败；与页面模式选择关联，模式语义以目标版本为准 | create-schedule |
| POST | createSchedule | write | Job 含 tasks、executionModes、workCluster | 同时使用 STREAMING、BATCH 的样本重复键失败；未验证直接创建成功 | create-schedule |
| POST | batchCreateSchedule | write | Body 含 executionModes、workCluster、jobList（Job 数组） | 单作业 BATCH 实测创建离线调度成功，列表对象 tasks=[] 亦成功；成功提示不含新 ID，按调度列表回查 | batch-create-schedule |
| POST | singleCreateSchedule | write | 目标 Job 对象 | 无任务且无调度的样本失败；有效输入未验证 | single-create-schedule |

集成作业加入调度的结果应通过 [schedule](schedule.md) 回查；集成作业 ID 与调度作业 ID 不可混用。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
