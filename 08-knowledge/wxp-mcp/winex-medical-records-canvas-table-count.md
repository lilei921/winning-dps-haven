# WiNEX 病案管理画布表数量

采集日期：2026-12-07。项目集为 `WiNEX`，模块为 `病案管理`。递归展开模型设计器目录，逐个打开画布并按实体表名去重计数。包含引用实体和标记为不生成物理表的实体，不含视图与说明图形。

共 14 个画布，各画布表数量之和为 680，跨画布按表名去重后为 680（14 个画布的表名集合两两不重复）。此数据为采集时的模型设计器快照，物理数据库中的表需另行核实。

| 目录路径 | 画布 ID | 表数量 |
|---|---|---:|
| MDM-病案-报表/MDM-病案-报表 | 1BA920F4-0097-4027-BBC4-D6133A2E53F0 | 82 |
| MDM_病案/病案主数据 | 33A0329B-51D1-4717-A51C-8A691FB92510 | 46 |
| MDM_病案/病案无纸化主数据 | 11514781-E0F4-4122-AC7B-E370F904172F | 70 |
| MDM_病案/病案示踪 | 43deef49-b20d-496f-908a-187d9ba2560b | 15 |
| MDM_病案/病案翻拍 | 521b8020-b28f-468d-af66-1adc80074aa4 | 5 |
| MDM_病案/病案首页主数据 | 3A430350-3EAA-43BE-8240-23EBE5B25587 | 99 |
| 病案-基础病案DMTS/病案-基础病案DMTS | E70B2BF1-729C-4689-835B-6C7CCF84FC06 | 57 |
| 病案-报表/病案-报表 | BB3AF04C-C3AC-4070-B90C-ACE3EB559916 | 45 |
| 病案-无纸化/病案-无纸化 | CF09484F-ACC8-4D07-9323-08E9C3863666 | 114 |
| 病案-示踪/病案示踪 | cd38f805-9f0b-484a-914d-35636e043ac3 | 23 |
| 病案-翻拍/病案翻拍 | c67e93eb-33cd-4d72-a653-22e3ef6e9f1f | 6 |
| 病案-门诊首页/病案门诊首页 | d805ef2f-3dd4-4b81-8b66-2b1b9422af1b | 21 |
| 病案-首页/病案首页 | 33B0DD63-EED6-4193-8792-F1AD0F4F5379 | 93 |
| 病案-首页/重症病案首页 | 5a9fa15b-ea09-423d-bfe5-e274aea8e842 | 4 |

目录结构为「病案管理 → 9 个目录（package）→ 14 个画布」，画布均为一级子节点，无嵌套目录，也没有审核中（review）状态的画布。

## 采集方法与证据

- wxp-mcp 没有"模块 → 画布列表"的枚举接口：`model_query_canvas_info` 只支持按画布名或表名精确反查，传模块名 `病案管理` 返回 0 条。本次通过 ego-browser 打开 WxP 运营平台 → 模型设计器（`/cloud/wxp-ops` 内嵌 `/mdclient/app/win/mdDesigner`），读取目录树 DOM 递归展开 `病案管理` 节点。
- 目录树图标：`new_package.svg` 为目录、`new_file.svg` 为画布、`component_review_resources.svg` 为审核中的画布。逐一点击画布节点后，从 `POST /mdclient/core` 响应 `pagemeta.exec[1]` 的 `setOptions({...})` 载荷读取 `componentId` 与 `dmClass[]`，按 `defaulttblname` 去重计数。
- 交叉验证一：`model_query_canvas_info` 抽查 `MAHP_DATABASE_CONFIG`、`PL_CHECK`、`MAHP_ICHI_OPERATION`，返回的画布 ID 与目录读取结果一致。
- 交叉验证二：画布「病案无纸化主数据」UI 侧 `dmClass` 为 70 张表；`table_analysis(PL_ARCHIVE_BUSINESS_UNIT)` 返回 `canvasTables` 69 张（不含被分析表自身），加自身 1 张恰为 70。`model_analyze.context.existingModelsInComponent` 的 69 条同样不含自身，三者可互相印证。

## 未核实事项

- 计数为采集时快照，模型设计器后续变更会导致数量变化；物理表是否存在未由数据库 catalog 核实。
- `dmClass` 是否包含仅用于展示、不生成物理表的实体未逐项判定；"生成表=否"的实体仍计入。
- 画布间表名不重复仅是本次快照的结论，不代表不同画布不能引用同一实体。
