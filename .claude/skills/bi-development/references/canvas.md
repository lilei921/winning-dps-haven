# 画布研发（Server 服务）

端到端步骤见 [画布与组件研发 SOP](workflows/canvas-and-component.md) 与 [从零新建报表、过滤器与画布 SOP](workflows/create-report-and-screen.md)。

## 核心契约与接口（网关 `/prod-api/` 前缀）

| 场景 | Method & Path | 契约模型 / 说明 | 核实状态 |
| --- | --- | --- | --- |
| 查报表元数据 | `GET /prod-api/report/get/{reportId}` | 正向获取 `screenIds` 与 `linkFilterId` | **已实测 PASS** |
| 查画布完整配置 | `GET /prod-api/screen/get/{screenId}` | 返回 `DvScreen`（`config` 为 JSON 字符串） | **已实测 PASS** |
| 保存画布完整信息 | `POST /prod-api/screen/saveAllInfo` | `DvScreenSaveDto`（`reportId`、`dvScreen`、`filterConfig`、`filterItemConfig`） | 契约已核对，待 P6 实测 |
| 导出画布 | `GET /prod-api/screen/export/{ids}` | 二进制 ZIP 导出包（含模型/SQL/过滤器 JSON），保留原始字节 | **已实测 PASS（7.54 MB ZIP）** |
| 查画布过滤器列表 | `GET /prod-api/screenFilter/listAllByScreen?linkScreenId=` | 历史页面实测为 **GET**（Swagger 声明为 POST），且返回可能未按参数过滤 | 历史页面实测（含坑点） |

## 研发要点与避坑

- **正向定位，不反向假设**：区分 `reportId` 与 `screenId`；实测 `screen/get/{id}` 返回的 `linkReportId` 常为 `null`，不能假定可从画布反推报表，须从 `report/get/{reportId}` 的 `screenIds` 正向关联。
- **保留 `config` 的 JSON 字符串类型**：实测 `data.config` 为大型 JSON 字符串（样本近 70 KB），包含完整画布布局与全部组件实例配置；编辑时解析 → 定向修改 → 序列化回字符串写回 `dvScreen.config`，绝不改变字段类型或丢弃未涉及组件。
- **实例 vs 共享定义**：画布中的单个组件实例随 `screen/saveAllInfo` 保存，不要默认调共享组件定义接口，详见 [组件研发](component.md)。
- **L4 与导出验证**：布局/样式/绑定变更必须做实际浏览器渲染核对（位置、溢出、联动与下钻）；导出画布时核查组件、模型、图片与环境引用完整性，未经目标环境导入与回读验证不得宣称可跨环境部署。
