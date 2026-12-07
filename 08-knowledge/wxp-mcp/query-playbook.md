# WxP MCP 查询实战手册

> 基于 2026-12-01 会话实证。所有结论附工具名与关键返回值；未核实部分标注为"未核实"。

## 1. 先分清命名空间——本次最大的坑

wxp-mcp 里有多个"看起来同名"的层级，工具只认其中一个。混淆会得出"搜不到"的错误结论。

| 命名空间 | 值示例 | 归属体系 | 用什么工具查 |
|---|---|---|---|
| 项目集 `projectSet` | `WiNEX`、`WiNEXRegion`、`基础集成`、`数据平台` | 模型设计器 | `model_query_tables_by_project`、`model_query_canvas_info(projectName=...)` |
| 模块 `moduleName` | `WiNEX HIS` | 模型画布目录（截图左侧树的一级节点） | `model_analyze(classId)` 的 `context.moduleName`；`model_query_class_id(moduleName=...)` 可做**精确匹配**校验（少 `WiNEX ` 前缀即查不到）；**不能当 projectName 用**。清单与核验状态见 [module-inventory.md](module-inventory.md) |
| 目录树显示名 | `WiNEX医务管理` | UI 目录树一级节点文案 | `model_query_canvas_info` **多命中**时的 `path` 第二段（`项目集>>节点>>文件夹>>画布`）。⚠️ 与 `moduleName` 存储值**可能不同**：实测 `WiNEX医务管理` ↔ `医务管理` |
| 画布 `component` | `患者档案` | 模型画布（截图右侧 tab） | `model_query_canvas_info(canvasName=...)` → canvasId |
| 文件夹 | `业务态`、`患者域`、`核心模型`、`费用域` | 模型画布目录 | ⚠️ `model_query_canvas_info` 查不到（不是画布）；只能从截图或 `model_analyze.context` 推断 |
| 系统 `systemName` | `配置管理`、`门诊收费`、`his配置系统` | 菜单路由树 level 1 | `menu_route_query(systemKeyword=系统名)` |
| 菜单分类/模块/元素 | `患者域`(L2)、`患者档案`(L3)、`元素` | 菜单路由树 | 只能先按系统名拉树再本地 grep；`systemKeyword` **只匹配系统名** |
| 实体/表 | `PERSON`、`PERSON_MERGE_FILE`、`ENIS_PATIENT_INFO` | 模型实体 | `model_query_table_info(英文表名)` |
| 字段 | `PERSON_ID`、`ACCOMPANY_INSPECTION` | 实体属性 | `model_query_fields_by_table_name`、`model_query_by_field_display_name` |
| 基准库 | `0330`、`2508` | 版本基准库 | `standard_search(keyword=版本号)`，**不是通用元数据搜索** |

**同名对照表**（实测）：

| 名称 | 菜单树里 | 画布树里 | 实体层 |
|---|---|---|---|
| 患者档案 | `门诊收费/日常工作/患者档案`（L3 模块），另有 2 处同名：`基础业务管理/门诊收费/日常工作/患者档案`、`药房工作站/门诊供药/门诊发药/患者档案` | 画布 `患者档案`，canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E`，画布节点按表名去重为 128 张表 | `PERSON_MERGE_FILE`（患者合并档案表）等 |
| 患者域 | `配置管理/患者域`（L2 分类，含 15 子节点） | `业务态/患者域` 文件夹，含 `家庭签约`、`就诊卡管理`、`患者档案` | 无实体，但字段注释里有 3 处"患者域-"前缀（ENIS_PATIENT_INFO） |
| 配置管理 | 6 处同名：level 1 系统（id `4300000015`）、以及数据资产管理/药库工作站/药房工作站/基础业务管理/门诊收费下的 L2 分类 | WiNEX HIS 的应急管理目录下有同名画布 | 未逐项核对 |

2026-12-07 在模型设计器中递归展开 WiNEX HIS 目录并逐画布统计，完整路径和表数量见 [画布统计清单](winex-his-canvas-table-count.md)。`model_analyze` 的 126 条上下文记录与画布节点的 128 张表采用不同来源，集合差异尚未逐项核对。

## 2. 工具选择决策表

| 需求 | 工具 | 关键参数与限制 |
|---|---|---|
| 找系统/菜单/路由 | `menu_route_query` | `systemKeyword` **只匹配系统名**；查模块要传系统名拉树后 grep，或 `fileOutput` 拉全量（120 系统 / 11538 节点） |
| 按英文表名找实体 | `model_query_table_info` | 传英文表名，**不支持中文表名**（传"患者档案"返回空）；同名表会返回多个项目下的实体 |
| 列项目下所有表 | `model_query_tables_by_project` | WiNEX 项目约 48k 行，**禁止内联**，结果落盘后 grep |
| 按中文含义找字段 | `model_query_by_field_display_name` | 模糊匹配字段注释，返回表名/中文名/字段名/注释；搜"患者档案"命中 33 条，"患者域"命中 3 条 |
| 查表全部字段 | `model_query_fields_by_table_name` | 需 `projectName` + 英文 `tableName` |
| 查画布 ID | `model_query_canvas_info` | 项目集 + **画布名或英文表名**（二选一）；单命中只返回 canvasId，多命中才附 path；文件夹名查不到 |
| 查 classId / propertyId | `model_query_class_id`、`model_query_entity_property_id` | `model_query_entity_property_id` 仅在 WiNEX 项目集下查询；`model_query_class_id` 的 `moduleName` 参数不要乱填（实测填 HIS 返回空） |
| 查模型变更/画布上下文 | `model_analyze(classId)` | 返回超 14k 行，必须落盘；`context` 含 projectSet/component/moduleName/tableName/existingModelsInComponent（本次 126 个） |
| 查数据血缘 | `model_get_data_lineage_canvas(classId)` | 返回超 12k 行；`relations` 数组含 source/target classId、propertyId、业务域、负责人、字段、时间等 |
| 查基准库版本 | `standard_search` | 只匹配基准库名（如 `0330`），用 `PERSON`/`患者档案`/`HIS` 作 keyword 全部返回空 |

## 3. 踩坑与纠正记录

| # | 最初判断 | 实证纠正 | 教训 |
|---|---|---|---|
| 1 | "WiNEX HIS 搜不到" | `model_analyze.context.moduleName = "WiNEX HIS"`；截图左侧一级节点也是它 | `projectName` 查不到 ≠ 对象不存在，先确认它在哪个命名空间 |
| 2 | `menu_route_query` 搜到"患者档案" | 传 `systemKeyword="患者档案"` 报错：`未找到匹配系统关键字，共 120 个系统`。之前是从 `systemKeyword="HIS"` 拉下的整棵树里 grep 到的 | `systemKeyword` 只匹配系统名，不能传模块名 |
| 3 | "患者域不是菜单" | 全量落盘后发现 `配置管理/患者域` L2 分类 + 15 子节点 | 不要凭一次 `systemKeyword` 失败就下结论，先拉全量 |
| 4 | `standard_search` 全空 = 会话缺失 | 检查发现 shell 环境变量确实未设，但 `.mcp.json` 已给 MCP 进程配了 `WXP_TENANTSESSION`；真实原因是它是基准库搜索 | 排查认证前先确认工具语义 |
| 5 | 画布上 PERSON ↔ PERSON_MERGE_FILE 有"数据血缘" | 血缘 relations 中 `targetDbName=PERSON_MERGE_FILE` **0 条**；截图里的"患者合并档案关系"是模型关系线，不是血缘 | 模型关系 ≠ 数据血缘，画布上可能分层展示 |
| 6 | PowerShell 聚合 JSON 报错乱码 | `Get-Content -Raw` 默认 ANSI 读 UTF-8 中文 JSON 失败；必须 `-Encoding UTF8` | 落盘聚合固定写法：`Get-Content -Raw -Encoding UTF8 <file> | ConvertFrom-Json` |

## 4. 实战链路（可直接复用）

### 链路 A：从模糊业务词定位实体

```
关键词（中文/英文）
├─ 想找字段含义 → model_query_by_field_display_name(displayName, projectName="WINEX")
├─ 想找表       → model_query_table_info(英文表名)   ← 中文表名不支持
│                  └─ 多项目同名 → 按 projectName 筛选
└─ 想找菜单     → menu_route_query(fileOutput=全量) → 本地 grep fullPath
```

本次实例：
- `患者域` → 字段层命中 `ENIS_PATIENT_INFO`（患者基本信息表）的 3 个字段注释 `患者域-陪送检/高低危/住院指征`；菜单层命中 `配置管理/患者域`。
- `PERSON` → `model_query_table_info` 返回 4 个实体：WiNEX-个人信息(周钢)、WiNEXRegion-居民档案表(张泽宣)、基础集成-个人(陈炳燃)、数据平台-患者信息(宋元成)。

### 链路 B：从截图画布反查 MCP 身份

```
截图左侧树：WiNEX HIS > 业务态 > 患者域 > 患者档案（画布 tab）
   │            │         │         └─ component → model_query_canvas_info(canvasName="患者档案") → canvasId
   │            │         └─ 文件夹 → canvas_info 查不到，从 model_analyze.context 或截图确认
   │            └─ 文件夹 → 同上
   └─ moduleName → model_analyze(classId).context.moduleName
画布里的实体 → model_query_canvas_info(tableName="PERSON"/"PERSON_MERGE_FILE") → 与画布名返回同一 canvasId
```

本次结果：`患者档案`、`PERSON`、`PERSON_MERGE_FILE` 三者都返回 `7526BD84-715A-4F39-98FC-C7586E9DD85E`，证实同画布。

### 链路 C：数据血缘聚合

```
1. model_query_table_info(表名) → id 即 classId
   例：PERSON → 2174AFB3-556B-412C-BB99-A19E4C95E668
       PERSON_MERGE_FILE → 4bf6ef1f-6a49-4266-2ca8-8bfc92440a8a
2. model_get_data_lineage_canvas(classId) → 落盘
3. PowerShell 聚合（必须 -Encoding UTF8）：
   $l = Get-Content -Raw -Encoding UTF8 <file> | ConvertFrom-Json
   $l.relations.Count
   $l.relations | Group-Object sourcePropertyName | Sort-Object Count -Descending
   $l.relations | Group-Object targetProductName | Sort-Object Count -Descending
```

本次 PERSON 结果：246 条关系；源字段 `PERSON_ID` 179、`VALUE_ID` 28、`ENCOUNTER_ID` 8；源表 PERSON 102、INPATIENT_ENCOUNTER 36、VALUE_SET 28；目标产品 WiNEX数据平台 144、WiNEX公共服务 79。

### 链路 D：全量菜单落盘一次搞定

```
menu_route_query(fileOutput="<绝对路径>") → 仅返回统计摘要
统计：120 系统 / 819 分类 / 4860 模块 / 5693 元素 / 46 功能区 = 11538 节点，4644 带路由字段，0 失败
之后所有菜单查询直接 Grep 本地 JSON，不再调 MCP
```

## 5. 大结果处理规范

| 工具 | 典型体积 | 处理 |
|---|---|---|
| `model_query_tables_by_project` | 48,487 行 | 不内联；结果落盘后 Grep |
| `model_analyze` | 14,754 行 / 424 KB | 结果自动落盘；用 PowerShell 提取 `context` 等关键字段 |
| `model_get_data_lineage_canvas` | 12,500 行 / 429 KB | 同上；聚合 `relations` |
| `menu_route_query`（带 systemKeyword） | 6,019 行 / 176 KB | 用 `fileOutput` 主动落盘，避免超限 |
| `menu_route_query`（全量） | 万行级 | 必须 `fileOutput` |

⚠️ 落盘文件在会话工具结果目录，不是项目资产；需要长期保留的结论请提炼进本文或 `tool-reference.md`。
