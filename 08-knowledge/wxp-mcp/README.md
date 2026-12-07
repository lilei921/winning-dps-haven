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

## 三条最重要结论

1. **同名对象分属不同体系**：`患者档案` 既是菜单模块（门诊收费/日常工作/患者档案），又是模型画布（component，含 126 个实体）；`患者域` 既是菜单分类（配置管理/患者域），又是画布文件夹。检索前先确定要查的是**菜单树**还是**画布树**。
2. **`WiNEX HIS` 是 moduleName，不是 projectName**：`model_query_tables_by_project("WiNEX HIS")` 必为空；但 `model_analyze` 的 context 明确返回 `moduleName: "WiNEX HIS"`、`component: "患者档案"`、`projectSet: "WiNEX"`。
3. **大结果必须落盘再聚合**：`model_query_tables_by_project`、`model_analyze`、`model_get_data_lineage_canvas`、`menu_route_query` 内联会超限（万行级），用 `fileOutput` 落盘后 Grep 或 PowerShell 聚合；PowerShell 5.1 读 UTF-8 JSON 必须加 `-Encoding UTF8`。

本目录遵循 [08-knowledge 规范](../README.md)：记录适用范围、依据、规则及未核实事项；讨论记录不作为产品契约。
