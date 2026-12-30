# 流程：原生计算、SQL 核对、异步试算与独立验数（L2 / L3）

> 适用场景：指标、口径、数据模型或加工变更后的计算验证，以及零值、偏差、分子分母异常排障。<br>
> 会话前提：已取得 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"`；工作目录 `$WORK` 为独立私有目录；每步检查退出码 `0` **且** `success === true`。<br>
> **验收铁律**：测试前必须先从业务规则、物理表或独立 DB SQL 建立 **Expected**，严禁用待测 BI 输出反推预期。预期不符 = `FAIL`，缺少证据或环境阻断 = `BLOCKED`，满足适用验证才为 `PASS`。

---

## 一、按场景选择计算入口

| 场景 | 服务 | 网关路径 | 核实状态与实测返回特征 |
| --- | --- | --- | --- |
| 指标默认计算校验 | Metric | `POST /prod-api/appIndicator/defaultCalc` | **已真机实测 PASS**：返回 `data: { success, message, sql }` |
| 获取指标实际计算 SQL | Server | `POST /prod-api/indicator/getDataSql` | **已真机实测 PASS**：返回真实计算 SQL（L3 根因定位首选） |
| 指标实时取数 | Server | `POST /prod-api/indicator/getData` | 实测触达后端校验：`IndicatorGatherCalDto` 除 `indicatorCaliberCode`/`indicatorId`/`standardId` 外还必填 `chartType`（缺省报 `10001: chartType：组件类型不能为空！`），优先使用 `getDataSql` + `paraCal` |
| 指标口径定义与分子分母 | Server | `POST /prod-api/indicator/caliber/getIndicatorCaliberDefinition` | 历史页面+真机实测：无底表/异常时 HTTP 200 但 `success: false`（如 `11051`） |
| 单数据模型计算 | Server | `POST /prod-api/dvDataModel/cal` | **已真机实测 PASS**：返回模型数据行数组 |
| 批量画布组件计算 | Server | `POST /prod-api/dvDataModel/paraCal` | **已真机实测 PASS**：响应 `data.<componentId>[]` 含完整数值/同比/环比/单位 |
| 专业级异步试算 | Metric | `POST /prod-api/appIndicator/v3/deliverGuide/trial-runs` | 契约已核对；`16002` 测试库实测报 `10000: SQLGrammarException`（目标库试算表未就绪） |

---

## 二、同步计算与 SQL 获取（优先使用，轻量低风险）

### A. Metric 默认计算校验（已真机实测 PASS）
```shell
printf '%s\n' '{"indicatorId":"<indicatorId>","caliberCode":"<caliberCode>"}' > "$WORK/01-defcalc-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/01-defcalc-req.json" "$WORK/01-defcalc-res.json" -- post /prod-api/appIndicator/defaultCalc -c application/json
```
- 核对 `success === true` 且检查 `data.success`、`data.message` 与 `data.sql`。

### B. Server 获取指标计算 SQL（已真机实测 PASS）
```shell
printf '%s\n' '{"indicatorId":"<indicatorId>","indicatorCaliberCode":"<caliberCode>","indicatorGatherIndexId":"<caliberCode>","standardId":"1","statisticPeriod":"month","statisticDims":["全院"],"startDateKey":"2026-10-01","endDateKey":"2026-12-31 23:59:59","hospitalSoids":["-1"]}' > "$WORK/02-datasql-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/02-datasql-req.json" "$WORK/02-datasql-res.json" -- post /prod-api/indicator/getDataSql -c application/json
```

### C. Server 批量组件计算（`dvDataModel/paraCal`，已真机实测 PASS）
```shell
cat > "$WORK/03-paracal-req.json" <<'EOF'
[
  {
    "componentId": "verify_card_1",
    "dataModelCalDto": {
      "modelId": "0",
      "editMode": false,
      "params": {
        "indicatorCaliberCode": "<caliberCode>",
        "indicatorGatherIndexId": "<caliberCode>",
        "indicatorGatherId": "<caliberCode>",
        "statisticPeriod": "month",
        "statisticDims": ["全院"],
        "startDateKey": "2026-10-01",
        "endDateKey": "2026-12-31 23:59:59",
        "hospitalSoids": ["-1"],
        "yykey": ["-1"],
        "kskey": ["-1"],
        "elementId": "<reportId>",
        "filterTimeType": "month"
      }
    }
  }
]
EOF
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/03-paracal-req.json" "$WORK/03-paracal-res.json" -- post /prod-api/dvDataModel/paraCal -c application/json
```
- 检查 `data.verify_card_1[0].dataList[0]` 的 `value`、`realValue`、`unit`、`samePeriodValue`、`cyclePeriodValue`、`exception`（注意 `value` 可能是字符串或数值）。

### D. Server 单数据模型计算（`dvDataModel/cal`，已真机实测 PASS）
```shell
printf '%s\n' '{"modelId":"<modelId>","params":{"yykey":"-1","urlParams":{"yykey":"-1"},"body":{"yykey":"-1"},"CONDITION":"<PARAMS><yykey>-1</yykey></PARAMS>"}}' > "$WORK/04-cal-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/04-cal-req.json" "$WORK/04-cal-res.json" -- post /prod-api/dvDataModel/cal -c application/json
```

---

## 三、交付指引专业级异步试算（`trial-runs`）

### 风险门禁与提交（`TrialRunReq`）
```shell
printf '%s\n' '{"sysCode":"zlzb","reportId":500047962604374026,"periodFrom":"2026-10-01","periodTo":"2026-12-28","caliberCodes":["<caliberCode>"],"runJob":false}' > "$WORK/05-trial-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/05-trial-req.json" "$WORK/05-trial-res.json" -- post /prod-api/appIndicator/v3/deliverGuide/trial-runs -c application/json
```
- **防串系统**：`sysCode`（`yyjc`/`jxkh`/`zlzb`）与 `reportId` 必须同传。
- **防全量重算**：单指标试算务必传明确非空 `caliberCodes` 数组（空或不传 = 全专业重算）。
- **防写数触发**：`runJob` 默认 `false`（仅校验当前数据）；`runJob: true` 会触发 DF 调度重抽数据，**未经显式授权严禁传 `true`**。
- **环境阻断识别**：若目标环境返回 `10000: SQLGrammarException: could not extract ResultSet`（如 2026-12-28 在 `16002` 实测所见），表明目标库未初始化交付指引试算表，标记该异步试算路径为 `BLOCKED`，改用第二节同步计算接口完成验证。

### 异步轮询与明细拉取（取得真实 `runId` 后）
```shell
# 务必保存提交返回的 runId（该接口无历史批次列表端点）；每次轮询用新文件名
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/06-trial-prog-01.json" -- get "/prod-api/appIndicator/v3/deliverGuide/trial-runs/<runId>/progress"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/06-trial-state-01.json" -- get "/prod-api/appIndicator/v3/deliverGuide/trial-runs/<runId>"
# 到达终态后拉取指标结果分页与单指标三层排查详情
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/07-trial-inds.json" -- get "/prod-api/appIndicator/v3/deliverGuide/trial-runs/<runId>/indicators?pageNum=1&pageSize=20"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/08-trial-ind-det.json" -- get "/prod-api/appIndicator/v3/deliverGuide/trial-runs/<runId>/indicators/<indId>"
# 如需人工暂停：
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/09-trial-abort.json" -- post "/prod-api/appIndicator/v3/deliverGuide/trial-runs/<runId>/abort"
```

---

## 四、L3 独立验数与根因排查链
1. **核对参数一致**：时间区间（`startDateKey`/`endDateKey`、`23:59:59` 边界）、周期粒度（`statisticPeriod`）、院区/科室筛选、统计维度、是否走缓存（`useCache`）或固化备份（`frozen`/`recordId`）。
2. **SQL 与物理底表独立核对**：对照 `defaultCalc` / `getDataSql` 生成的 SQL，用独立 DB 工具查询物理 `ads_*`/`dws_*`/`dwd_*` 表核对分子、分母、去重粒度、除零/空值处理、百分比系数（`percentType`）与小数位（`decimalDigit`）。
3. **断点定责**：若物理底表本身无数据或加工逻辑有误，记录断点并衔接 `df-etl-development` / 加工侧排查，**严禁为出数擅自篡改业务口径**。
