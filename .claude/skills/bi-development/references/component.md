# 组件研发（Server 服务）

先识别实际研发对象，**严禁将画布组件实例与共享组件定义混为一谈**（端到端操作见 [画布与组件研发 SOP](workflows/canvas-and-component.md)）：

| 对象 | 标识与存储契约 | 研发方法与保存入口 |
| --- | --- | --- |
| **画布组件实例** | 位于画布 `GET /prod-api/screen/get/{screenId}` 响应的 `data.config`（JSON 字符串）内；包含 `componentId`、布局坐标、样式、指标口径绑定（`indicatorCaliberCode` / `indicatorGatherIndexId`）或数据模型绑定（`modelId`） | 解析 `config` 定向调整目标实例配置，保持实例标识、引用与未变字段，重新序列化为 JSON 字符串后经 `POST /prod-api/screen/saveAllInfo`（`DvScreenSaveDto`）保存并回读 |
| **公共 / 个人组件定义** | 独立资产 `DvGraphsChart`（27 字段：`chartId`、`chartCode`、`chartName`、`chartCategory`、`chartOwnerType` 1=公共/2=个人、`chartType` 1=原子/2=组合/3=CODE、`chartVersion`、`config`、`compilerCode`） | 经 `POST /prod-api/graphs/chart/list` 与 `GET /prod-api/graphs/chart/get/{chartId}`（**已真机实测 PASS**）定位并核实归属、版本及全局引用范围；**仅当任务明确要求修改共享组件定义并已确认保存语义时**，才使用 `POST /prod-api/graphs/chart/save` |

## 校验要点

- 画布中单个实例的布局、数据绑定或筛选修改，**不默认调用** `graphs/chart/save`。
- 涉及指标/模型数据绑定时，配合 `POST /prod-api/dvDataModel/paraCal`（按 `componentId` 核对返回数据系列）与 L4 浏览器渲染验证数值、筛选、单位、小数位与格式。
