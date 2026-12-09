# 质量指标详情 API 梳理

## 补充：质量指标-2025入口与床位配置接口明细

2026-12-09 对当前账号重新加载[床位配置](http://172.17.1.163:18888/report/container/show/500047962604374026)，并实际切换“卫生技术人员配备”“部分科室资源配备”采集。以下示例针对床位配置，筛选为按月、2026-10 至 2026-12、院区和科室全部；字段是本次观测值，**不是完整接口契约，不能据此认定必填或所有报表通用**。统一前缀为 `/prod-api`；返回示例为摘录，省略无关字段和认证信息。

### 1. 菜单和路由：GET /auth/getRouters

- 入参：本次请求 URL 没有查询参数，未见请求体；请求依赖当前登录态，未在本文记录认证信息。
- 返回：`success=true`，`data` 为路由数组。本次包含“质量指标-2025”“指标管理”“补录管理”“分析引擎”“交付管理”“目标管理”6 个顶级节点。每个节点可用 `children` 嵌套子菜单。
- “质量指标-2025”下 4 个分类依次为资源配置与运行数据、医疗服务能力与医院质量安全、重点专业质量控制、重点医疗技术临床应用质量控制，子菜单数依次为 5、5、27、11。

床位配置节点的实际返回摘录：

```json
{
  "id": "e23175cf8dfc46b7a13edcef6a8468dc",
  "path": "/report/container/show/500047962604374026",
  "component": "/report/container/show",
  "hidden": false,
  "meta": {"title": "床位配置", "noCache": false},
  "children": [],
  "isHome": false,
  "menuType": "2",
  "menuName": "床位配置",
  "cdsx": 1
}
```

`id` 是菜单 ID；`path` 末尾的 `500047962604374026` 是报表 ID；`component` 为报表容器路径。`meta.title` 是显示名称，`hidden` 表示菜单隐藏状态，`children` 为子节点，`cdsx` 在本例与菜单顺序一致，其确切处理逻辑尚未核验。床位配置和同组其他菜单的 `isHome` 均为 `false`，不能据此证明默认选中规则。

### 2. 报表元数据：GET /report/get/{reportId}

- 入参：路径参数 `reportId=500047962604374026`，本次无查询参数或请求体。
- 返回：`data` 是报表对象，以下是本次实际关键字段：

```json
{
  "success": true,
  "data": {
    "reportId": "500047962604374026",
    "reportName": "床位配置1（2025年版）-skills",
    "screenIds": "500047962604374016",
    "linkFilterId": "537693286532128771",
    "screenNames": null
  }
}
```

`screenIds` 给出画布 ID，`linkFilterId` 给出报表过滤器 ID；本例的 `screenIds` 是字符串，不能仅凭此例推断多画布时的编码规则。

### 3. 过滤器定义和筛选项

**GET /filter/get/{filterId}**：路径参数为 `537693286532128771`，本次无查询参数或请求体。`data` 为过滤器对象，本次包含 `filterId`、`filterName=床位配置1（2025年版）-skills`、`filterCode=cb1a931160e49828`、`config`、`dimens` 等字段。

**GET /filter/item/list/{filterId}/0**：本次路径为 `/filter/item/list/537693286532128771/0`，无查询参数或请求体；末尾 `0` 的确切业务含义未核验。返回 `data` 为 3 个筛选项对象：

| filterItemCode | filterItemName | filterItemType | 本次其他字段 |
|---|---|---|---|
| `timekey` | 时间 | `time` | `config` 是 JSON 字符串，含日、月、年设置，本次 `defaultCheck=month`。 |
| `yykey` | 院区 | `checkSelect` | `modelCode=234893354813147138`；`data` 中含院区候选项。 |
| `kskey` | 科室 | `checkSelect` | `parentItemCode=yykey`，`modelCode=257361136163389442`；本次 `data=null`，后续由模型计算获取选项。 |

筛选项还包含 `filterItemId`、`dimKey`、`allOption`、`defaultValue` 等。配置返回的日期字段与实际最终查询日期不一定一致，应以发送给数据计算接口的参数和页面状态为准。

### 4. 画布定义：GET /screen/get/{screenId}

- 入参：路径参数 `screenId=500047962604374016`，本次无查询参数或请求体。
- 返回：`data.screenId` 为该画布 ID，`screenName=床位配置1（2025年版）-skills`；还包括 `config`、`filterConfig`、`filterItemConfig` 等配置字段。本次 `linkReportId=null`，因此不能假设它总能反向定位报表；本例从报表返回的 `screenIds` 关联画布。

**GET /screenFilter/listAllByScreen?linkScreenId=500047962604374016**：入参是查询参数 `linkScreenId`，无请求体。`data` 是包含 `filterId`、`filterName`、`filterCode`、`filterType`、`linkScreenId` 等的数组。本次返回 76 条，其中没有 `linkScreenId` 等于请求值的记录，且存在其他画布 ID 或 `null`；因此不能根据接口名称推断响应已按该参数过滤，具体用途和服务端过滤规则待源码核验。

### 5. 筛选项模型计算：POST /dvDataModel/cal

本次请求体：

```json
{
  "modelId": "257361136163389442",
  "params": {
    "yykey": "-1",
    "urlParams": {"yykey": "-1"},
    "body": {"yykey": "-1"},
    "CONDITION": "<PARAMS><yykey>-1</yykey></PARAMS>"
  }
}
```

本次 `modelId` 与科室筛选项的 `modelCode` 一致；`yykey=-1` 对应页面选择“全部院区”。响应 `success=true`，`data` 为 171 个选项对象，摘录如下：

```json
{
  "success": true,
  "data": [
    {"value": 154, "label": "护理部", "pinyin": "hlb"},
    {"value": 129, "label": "检验科", "pinyin": "jyk"}
  ]
}
```

选项数量随环境和筛选条件变化。重复出现的 `yykey` 及 XML 条件的具体服务端用途，本次未核验。

### 6. 批量计算组件：POST /dvDataModel/paraCal

请求体为数组，本次一个请求包含 5 个组件。下面只摘录“核定床位数”卡片的关键字段，实际请求还包含大量图表、展示与计算配置：

```json
[
  {
    "componentId": "card1_gum0anKY0",
    "dataModelCalDto": {
      "modelId": "0",
      "editMode": false,
      "params": {
        "indicatorCaliberCode": "HSI03034318_1",
        "indicatorGatherIndexId": "HSI03034318_1",
        "indicatorGatherId": "HSI03034318_1",
        "indicatorData": [{"indicatorId": "HSI03034318", "indicatorName": "核定床位数", "indicatorBusinessCode": "IP_WDI_APR_BED_S_DCNT"}],
        "statisticPeriod": "month",
        "statisticDims": ["全院"],
        "startDateKey": "2026-10-01",
        "endDateKey": "2026-12-31 23:59:59",
        "hospitalSoids": ["-1"],
        "yykey": ["-1"],
        "kskey": ["-1"],
        "elementId": "500047962604374026",
        "filterTimeType": "month"
      }
    }
  }
]
```

`componentId` 用于对应组件和返回数据；`indicatorCaliberCode` 等指定指标口径；`statisticPeriod`、起止日期与 `statisticDims` 指定本次时间和统计维度；`yykey`、`kskey` 表示本次筛选，`elementId` 对应当前报表。`modelId=0` 仅为本次该组件的实际值。

响应 `data` 是以 `componentId` 为键的对象；每个键下为数据系列数组。核定床位数的实际返回摘录：

```json
{
  "success": true,
  "data": {
    "card1_gum0anKY0": [{
      "legendName": "核定床位数",
      "dataList": [{
        "name": "核定床位数",
        "value": "14",
        "realValue": "14",
        "unit": "张",
        "samePeriodValue": "0",
        "yearOnYearValue": 0,
        "cyclePeriodValue": "12",
        "monthOnMonthValue": 16.67
      }]
    }]
  }
}
```

`value`、同期、同比、环期和环比均为当前条件下的观测值；本例 `value` 是字符串，而比较值可能是数值或字符串，消费方不能假设统一类型。

### 7. 菜单切换与请求边界

| 菜单 | reportId | filterId | screenId | 首次打开时 paraCal |
|---|---|---|---|---:|
| 床位配置 | `500047962604374026` | `537693286532128771` | `500047962604374016` | 重新加载时 1 次 |
| 卫生技术人员配备 | `500050202429818891` | `534374470842349570` | `500050202429818881` | 2 次 |
| 部分科室资源配备 | `500044964717201419` | `534374934698817538` | `500044964717201409` | 6 次 |

本次返回已打开的床位配置页签，只捕获到 `POST /operlog/add` 和 `POST /operlog/add/redHouseLog` 各 1 次，未捕获重新加载配置或计算请求；这不能推断其他缓存、刷新或筛选场景的行为。上述加载过程并非严格串行，各接口的 HTTP 200 也不能单独证明数据正确。

## 采集范围

- 页面：[神经系统疾病医疗质量控制指标报表](http://172.17.1.163:18888/report/container/show/498950778839191561#/)，报表 ID：`498950778839191561`。
- 采集时间：2026-12-09；使用已登录账号，在浏览器中重新加载页面，捕获主页面及报表 iframe 发往 `/prod-api/` 的请求。
- 本次筛选条件：按月，2026-10 至 2026-12；院区、科室均为全部。这里只覆盖本次加载捕获到的请求；不同权限、配置、缓存、筛选条件或操作可能产生其他调用。
- 本次捕获 **51 次请求、19 个不同的 HTTP 方法与路径组合**。其中批量计算请求响应体均返回 `success=true`；抓取时只有其中 1 次保留了 HTTP 状态，其余 19 次状态未捕获，不能推断为失败。其他 31 次均捕获到 HTTP 200。
- 页面会嵌套 `/report/show/498950778839191561?debugMode=0&caliberMode=0#/`。静态资源和非 `/prod-api/` 请求不在本清单内。

## 页面加载调用链

```text
登录态、路由和系统配置
  → report/get/{reportId}              读取报表元数据
  → filter/get/{filterId}              读取过滤器
  → filter/item/list/{filterId}/0      读取时间、院区、科室配置
  → screen/get/{screenId}              读取画布和组件配置
  → dvDataModel/cal                    读取科室选项
  → dvDataModel/paraCal                分批计算卡片、仪表盘、趋势图数据
```

以上为根据本次请求与响应归纳的主要流程，实际请求存在并行；不是严格的时序依赖证明。

## 一、报表和数据接口

统一前缀：`http://172.17.1.163:18888/prod-api`。

| 方法与路径 | 次数 | 本次用途与关键返回 |
|---|---:|---|
| `GET /report/get/498950778839191561` | 1 | 报表元数据。返回报表名称、`screenIds`、`linkFilterId` 等，用于定位画布及过滤器。 |
| `GET /filter/get/499174074198591489` | 1 | 读取报表关联过滤器定义。 |
| `GET /filter/item/list/499174074198591489/0` | 1 | 返回 3 个过滤项：时间 `timekey`、院区 `yykey`、科室 `kskey`。 |
| `GET /screen/get/498950776691707904` | 1 | 读取画布定义；响应含 `screenId`、`screenName`、`config`、`filterConfig` 等。`config` 是画布及组件配置。 |
| `GET /screenFilter/listAllByScreen?linkScreenId=498950776691707904` | 1 | 读取与该画布关联的过滤器列表。 |
| `POST /dvDataModel/cal` | 1 | 计算筛选项数据；本次 `modelId=257361136163389442`，按 `yykey=-1` 查询，返回 171 条含 `value`、`label`、`pinyin` 的科室选项。 |
| `POST /dvDataModel/paraCal` | 20 | 批量计算画布组件；本次每批最多 5 个，共 97 个组件请求项。响应 `data` 以 `componentId` 为键，返回各组件的数据序列。 |

### 批量计算请求示例

以下保留目标指标的关键字段；实际 POST body 是数组，每个数组元素对应一个组件，包含更多展示及筛选参数。

```json
[
  {
    "componentId": "card1_3xS4vi7Mg",
    "dataModelCalDto": {
      "modelId": "0",
      "editMode": false,
      "params": {
        "indicatorGatherIndexId": "HSI03033405_1",
        "indicatorCaliberCode": "HSI03033405_1",
        "statisticPeriod": "month",
        "startDateKey": "2026-10-01",
        "endDateKey": "2026-12-31 23:59:59",
        "statisticDims": ["全院"],
        "yykey": ["-1"],
        "kskey": ["-1"],
        "elementId": "498950778839191561"
      }
    }
  }
]
```

本次对应响应中，`data.card1_3xS4vi7Mg[0].dataList[0]` 的 `name` 为“育龄期女性癫痫患者妊娠宣教执行率”，`value=130.0`、`unit=%`，并携带 `remark` 业务公式、同期与同比等数据。`value` 是本次筛选条件下的观测结果，不代表固定值。

## 二、登录态、菜单及系统配置接口

| 方法与路径 | 次数 | 本次观察到的用途 |
|---|---:|---|
| `GET /auth/getUserByToken` | 2 | 获取当前登录用户及机构信息。 |
| `GET /auth/getRouters` | 1 | 获取当前用户可见的菜单和路由。 |
| `POST /sys/config/configKeys` | 12 | 批量获取前端配置；本次涉及 `system.language.enabled`、`new.indicator.logic`、`favicon`、`front.config`、`system.language.types`、`system.theme.config`、`theme.default.skin.used`、`sidebar.default.width`、`browser.title`、`close.page.clearToken`、`open_watermark`、`frozen.open`。相同配置在页面和 iframe 初始化时重复请求。 |
| `GET /sys/config/configKey/verify.sk.config` | 2 | 获取该配置项；配置值未在本文记录。 |
| `GET /sys/config/configKey/system.multiOrg.enabled` | 1 | 获取多机构开关配置。 |
| `GET /sys/config/configKey/winex.client.tool` | 1 | 获取客户端工具相关开关。 |
| `GET /sys/config/configKey/help.doc.url` | 1 | 获取帮助文档地址配置。 |
| `GET /sys/config/configKey/home.loadPage.count` | 1 | 获取首页加载数量配置。 |
| `GET /sys/config/configKey/system.collapseLogo` | 1 | 获取菜单收起时的 Logo 配置。 |
| `GET /sys/config/configKey/open_watermark` | 1 | 获取水印配置。 |
| `GET /sys/config/configKey/time.shortcut` | 1 | 获取时间快捷选项配置；本次返回 `data=null`。 |
| `GET /sys/config/configKey/indicator.caliber.onlineWatermark` | 1 | 获取指标口径上线状态水印配置。 |

## 三、点击指标后触发的接口

这不是上述 51 次首次加载请求的一部分。在此前的页面操作中，点击“育龄期女性癫痫患者妊娠宣教执行率”名称触发：

`POST /indicator/caliber/getIndicatorCaliberDefinition`

请求使用 `indicatorCaliberCode=HSI03033405_1`、`elementId=498950778839191561` 和当前时间、院区、科室等筛选条件。返回指标定义、计算表达式、分子及分母；此前捕获结果分别为 26、20 人次。完整请求与响应及进一步溯源见[指标溯源记录](./指标溯源记录-育龄期女性癫痫患者妊娠宣教执行率.md)和[接口记录](./指标溯源接口记录-育龄期女性癫痫患者妊娠宣教执行率.json)。

## 四、卡片右上角“详情”：指标口径详情弹窗

2026-12-09 再次抓包：点击目标指标卡片右上角“详情”图标，弹出标题为“指标口径详情”的页面。该页面由多个接口共同完成，不能用单一接口代表全部内容：

| 接口 | 本次用途与关键参数 |
|---|---|
| `GET /indicator/getIndicatorGatherDetail?gatherId=HSI03033405_1` | 获取指标集合详情及依赖信息，响应包含 `chName`、`indicators`、`depends`、`fzIndicator`、`fmIndicator` 等；本次调用 2 次。 |
| `POST /indicator/caliber/getIndicatorCaliberDefinition` | 获取口径定义、公式及分子分母。本次请求含 `indicatorCaliberCode=HSI03033405_1`、`elementId=indicatorDetail`、`dimXName=时间`。该接口也用于点击指标名称后的“指标口径说明”弹窗。 |
| `POST /dvDataModel/paraCal` | 获取详情页的表格和趋势图数据；一个数组请求含 `componentId=table` 和 `componentId=chart` 两项，响应 `data` 对应包含 `table`、`chart`。两项均使用 `indicatorGatherIndexId=HSI03033405_1`、`statisticDims=["时间"]`、`elementId=indicatorDetail`；表格分页 `pageNo=1`、`pageSize=50`。 |
| `POST /appIndicator/getDimDrillDownSeqList` | 请求体 `["HSI03033405_1"]`，获取维度下钻顺序。 |
| `POST /appIndicator/getDimValueByDimName` | 请求体 `["院区名称"]`，获取维度值。 |
| `GET /filter/get/499174074198591489`、`GET /filter/item/list/499174074198591489/0`、`POST /dvDataModel/cal` | 获取详情页筛选器、筛选项及科室选项。 |
| `GET /sys/config/configKey/drill.page.id`、`indicator.detail.table.config`、`indicator.detail.table.json`、`indicator.detail.bar.json`、`indicator.detail.line.json`、`indicator.detail.cal.config`、`backTrack.config`、`time.shortcut` | 获取详情页、下钻与时间等配置；路径均以 `/sys/config/configKey/` 为前缀。 |
| `GET /dict/data/type/indicator_api_filter_param` | 获取指标计算的可选筛选参数字典。 |
| `POST /operlog/add`、`POST /operlog/add/redHouseLog` | 记录详情下钻操作。 |

详情页表格本次展示：2026 年 10 月为 0，11 月为 130%、分子 26 人次、分母 20 人次，12 月为 0；这些均为本次筛选条件下的页面结果。登录凭据和操作日志中的用户信息未记录。

### 点击公式中的指标

在“指标口径详情”弹窗内点击公式的分子或分母，页面保持在该弹窗，将下方表格和趋势图切换为所选指标的按时间统计结果，并显示“查看明细”入口。本次只验证公式点击，未点击“查看明细”，因此不推断其接口或明细内容。

点击分子 `IP_WDO_DIS_PAT_CNT_D0426` 时：

- `POST /indicator/caliber/getIndicatorCaliberDefinition`：请求中的 `indicatorGatherIndexId`、`indicatorGatherId`、`indicatorCaliberCode` 切换为分子口径 `HSI03033290_1`，用于获取该口径定义。
- `POST /dvDataModel/paraCal`：请求数组中的 `table` 与 `chart` 两项均切换为 `HSI03033290_1`，返回分子统计表格及趋势数据。请求保留当前时间、院区、科室与维度；本次 `elementId=indicatorDetail`。`indicatorData` 中仍含原复合指标信息，因此不能仅依据该字段判断当前所选口径。
- 页面本次显示 2026 年 10 月、11 月、12 月分别为 0、26、0 人次，以及同期、同比、环期、环比和“查看明细”。

点击分母 `IP_WDO_DIS_PAT_CNT_D0425` 时，同样调用上述两个接口，口径编码切换为 `HSI03033291_1`；本次页面显示 10 月、11 月、12 月分别为 0、20、0 人次。上述数值仅对应本次筛选范围。

### 跨报表验证：核定床位数

2026-12-09 使用[床位配置报表](http://172.17.1.163:18888/report/container/show/500047962604374026)验证“核定床位数”。业务编码 `IP_WDI_APR_BED_S_DCNT`，指标 ID `HSI03034318`，口径编码 `HSI03034318_1`。

- 点击指标名称，调用 `POST /indicator/caliber/getIndicatorCaliberDefinition`；返回 `success=true`、指标名称、业务口径和单位“张”。其 `calExpression`、`dependIndexJson`、`fzIndicator`、`fmIndicator` 均为 `null`，与有分子和分母的复合指标返回不同。
- 点击卡片右上角“详情”，调用 `GET /indicator/getIndicatorGatherDetail?gatherId=HSI03034318_1`、`POST /indicator/caliber/getIndicatorCaliberDefinition` 和 `POST /dvDataModel/paraCal`。其中 `paraCal` 同样以 `table`、`chart` 两项批量请求，返回对应表格和趋势图数据；请求使用 `indicatorCaliberCode=HSI03034318_1`、`elementId=indicatorDetail`。
- 核定床位数的详情页直接显示“核定床位数(张) 明细”表格，不显示分子、分母的计算公式；因此本例验证了详情页接口复用，但不能验证点击公式中的子指标。
- 报表卡片在按月、2026 年 10 月至 12 月、全部院区和科室的筛选下显示 14 张。指标详情返回的可用维度包含院区名称、时间、病区和科室。

两种不同报表、不同指标类型的实测表明，这些接口具备复用能力；这不等于已证明所有报表或指标均适用，实际字段和是否存在公式、分子分母取决于指标配置。

本文未记录认证请求头、用户信息或配置项的敏感值；接口实际权限和服务端内部实现不由本次浏览器抓包证明。
