# 查询时间偏移类型：getOffsetTypes

- 用途：查询调度执行设置中的时间偏移下拉字典（`ScheduleJobDto.offsetTime`）。
- 方法与路径：`POST /dataintegration/api/v1/basic/getOffsetTypes`（无 Query、无 Body；Restish 命令 `df-integration get-offset-types`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`。
- 返回结构：`data` 为键值对象，如 `{"1":"近一周","2":"近一个月","3":"近三个月","101":"近一天","102":"近两天","103":"近三天","105":"近五天","114":"近两周"}`。
- 完整报文：[响应](response.json)。
