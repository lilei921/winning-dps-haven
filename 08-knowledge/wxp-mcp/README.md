# WxP MCP 元数据查询知识

> - 建立日期：2026-12-01
> - 来源：本会话对 `wxp-mcp` 的实际调用与结果核对（WiNEX 项目，患者档案/患者域/PERSON 案例）
> - 接入方式：项目根目录 `.mcp.json`，`stdio` 类型，`node C:/Users/lilei/.cache/WinCode/wxp-mcp/dist/index.js`，环境变量 `WXP_TENANTSESSION` 由 MCP 进程读取（`.mcp.json` 中含明文，勿提交）
> - 适用范围：用 wxp-mcp 定位 WxP 平台中的菜单路由、模型画布、实体表和字段血缘
> - 未核实事项：工具全量清单未逐一验证，本文只记录**实际调用过并验证**的工具；编码含义（如 `status=872116/872117`）未从平台文档确认，不做推断

## 文档索引

| 文档 | 用途 |
|---|---|
| [query-playbook.md](query-playbook.md) | 查询逻辑：命名空间区分、工具选择决策、踩坑纠正记录、完整实战链路 |
| [tool-reference.md](tool-reference.md) | 本次用过的工具速查：参数、返回结构、大结果处理 |
| [canvas-directory-design.md](canvas-directory-design.md) | 基于本次实证的模型目录设计思考（建议方案，未实施） |
| [module-inventory.md](module-inventory.md) | WiNEX 模块清单（模型设计器一级节点）核验记录：34 个 UI 模块的 MCP 侧确认状态、名称不一致项、核验方法 |
| [winex-his-canvas-table-count.md](winex-his-canvas-table-count.md) | WiNEX HIS 全部 129 个画布的目录、ID 和表数量，采集于 2026-12-07 |
| [winex-medical-records-canvas-table-count.md](winex-medical-records-canvas-table-count.md) | 病案管理全部 14 个画布的目录、ID 和表数量，含 browser 采集方法与 MCP 交叉验证，采集于 2026-12-07 |
| [winex-nursing-doc-canvas-table-count.md](winex-nursing-doc-canvas-table-count.md) | WiNEX护理文书 26 个画布的目录、ID 和表数量，含 browser 采集方法，采集于 2026-12-07 |
| [winex-emr-canvas-table-count.md](winex-emr-canvas-table-count.md) | WiNEX电子病历 38 个画布的目录、ID 和表数量，含文件夹汇总和跨画布去重结果，采集于 2026-12-07 |

## 三条最重要结论

1. **同名对象分属不同体系**：`患者档案` 既是菜单模块（门诊收费/日常工作/患者档案），又是模型画布；画布内按表名去重统计为 128 张表。`患者域` 既是菜单分类（配置管理/患者域），又是画布文件夹。
2. **`WiNEX HIS` 是 moduleName，不是 projectName**：`model_query_tables_by_project("WiNEX HIS")` 必为空；但 `model_analyze` 的 context 明确返回 `moduleName: "WiNEX HIS"`、`component: "患者档案"`、`projectSet: "WiNEX"`。
3. **大结果必须落盘再聚合**：`model_query_tables_by_project`、`model_analyze`、`model_get_data_lineage_canvas`、`menu_route_query` 内联会超限（万行级），用 `fileOutput` 落盘后 Grep 或 PowerShell 聚合；PowerShell 5.1 读 UTF-8 JSON 必须加 `-Encoding UTF8`。

本目录遵循 [08-knowledge 规范](../README.md)：记录适用范围、依据、规则及未核实事项；讨论记录不作为产品契约。

2026-12-07 递归读取模型设计器目录，WiNEX HIS 包含 129 个画布，其中业务态 69、定义态 58、应急管理 2。逐画布按表名去重后的数量之和为 1,713，包含引用实体和标记为不生成物理表的实体，14 个画布计数为 0。画布间可能引用同一表，因此该和数不是全模块去重表数。

同日读取病案管理模块，包含 14 个画布，逐画布表数量之和为 680，跨画布按表名去重后同为 680。统计口径和画布明细见 [病案管理清单](winex-medical-records-canvas-table-count.md)。

同日读取 WiNEX护理文书 模块，包含 26 个画布（业务态 9、定义态 12、护理智能体 5），逐画布表数量之和为 535，跨画布按表名去重后同为 535，其中 2 个画布处于审核中。统计口径和画布明细见 [护理文书清单](winex-nursing-doc-canvas-table-count.md)。

同日读取 WiNEX电子病历 模块，包含 38 个画布，逐画布表数量之和为 654，跨画布按表名不区分大小写去重后为 643。统计口径和画布明细见 [电子病历清单](winex-emr-canvas-table-count.md)。

wxp-mcp 没有"模块 → 画布列表"的枚举接口，上述病案管理、护理文书和电子病历模块的画布通过 ego-browser 读取模型设计器目录树并逐画布解析实体节点得到，方法见 [tool-reference.md](tool-reference.md) §14。

2026-12-07 递归采集 WiNEX病区护士站：22 个画布，逐画布表数之和 395，跨画布按表名去重 391。详见 [病区护士站清单](winex-ward-canvas-table-count.md)及[表名数据](winex-ward-canvas-tables.json)。
