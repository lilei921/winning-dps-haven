# ODR DWS/ADS Task Catalog

来源文件：`C:\Users\Administrator\Desktop\ODR_DWS_ADS表清单.xlsx`

该知识库内置 `ODR_DWS_ADS表清单.xlsx` 的专业、ADS 表、DWS 表及 ADS->DWS 依赖关系，用于海豚调度重跑 ODR DWS/ADS 任务。

## 使用规则

- 用户要求重跑某个专业 DWS/ADS 作业时，先按 `odr_dws_ads_catalog.profession_index.json` 定位专业。
- 执行顺序固定为先 DWS、后 ADS。
- 同名任务只执行一次。
- ADS 的依赖 DWS 以 `odr_dws_ads_catalog.ads_dependency_index.json` 为准，并合并专业映射表中的 DWS。
- 找不到专业或任务时，不猜测任务名，输出清单缺口。

## 执行入口

执行工具：`scripts/dolphinscheduler_odr_runner.py`

配置文件：`config/dolphinscheduler_config.json`

默认参数：
- `dt` 不指定时默认为昨天，格式 `yyyyMMdd`。
- `flag` 不指定时默认为 `0`。

## 海豚调度启动参数约束

- DolphinScheduler 3.1.8 的启动接口使用 `startParams`，格式必须与前端一致：`{"dt":"20250101","flag":"0"}`。
- 不要使用 `globalParams`，也不要把 `startParams` 写成 `[{"prop":"dt","direct":"IN","type":"VARCHAR","value":"20250101"}]`。这种属性数组会被接口忽略，流程会继续使用默认 `${system.biz.date}`。
- 执行后抽查任务日志 `raw script` 或 `[1.Run]`，确认实际命令包含用户指定 `dt`。

只生成计划，不触发海豚调度：
```bash
python3 -B scripts/dolphinscheduler_odr_runner.py 疼痛专业
```

真实执行：
```bash
python3 -B scripts/dolphinscheduler_odr_runner.py 疼痛专业 --dt 20260614 --flag 0 --execute
```

真实执行完成后，需要返回成功任务清单和失败任务清单。

## 统计

- 专业数：43
- 专业映射行数：338
- ADS->DWS 依赖数：314
- ADS 任务数：192
- DWS 任务数：182
