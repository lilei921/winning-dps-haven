# 指标研发

## 定位和配置

- 使用实际 `indicatorBusinessCode` 定位指标详情，区分 `indicatorId`、`indicatorBusinessCode`、`caliberCode`；根据口径引用定位依赖原子指标、维度映射及下钻。
- 指标详情读取、保存请求（如 IndicatorInfoNewReq）、原生导出包分别按实际契约使用。已观察的详情包含 `caliberDefineList[].caliberDetailList`，保存请求存在 `detailList`，不能直接将查询响应作为保存 Body。依据已核实的写入结构组织候选对象；未确证的字段映射不猜测。
- `dependIndex` 中的引用使用口径编码，`dependIndexJson` 是 JSON 字符串；按需解析以理解依赖，保留原生字符串类型、运算关系及未涉及配置。

## 计算和试算

- 根据任务确定统计期间、机构、维度、筛选、数据水位及独立预期，选择实际默认计算或试算接口。
- 发起专业级试算时，按 TrialRunReq 核实 `sysCode`、`reportId`、`periodFrom`、`periodTo` 及 `caliberCodes`。reportId 跨系统共用，须结合 sysCode 确定对象；caliberCodes 为空或不传代表当前范围内全部指标，单指标试算须传入明确非空口径范围。
- 按实际研发目的选择 `runJob`：false/不传基于当前数据校验；true 重新抽取数据再校验，涉及实际调度与数据影响，仅在任务授权且核实目标范围后使用。试算提交本身不等于只读查询。
- 使用提交返回的真实 runId 关联批次进度、终态及单指标结果；按需获取分子、分母、汇总和下钻明细，与独立预期核对。不能仅凭 HTTP 成功或最新记录判断本次执行成功。

导出指标时核实实际包是否包含依赖原子指标、公共口径及必要关联。
