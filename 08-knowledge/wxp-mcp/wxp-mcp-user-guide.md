# WxP MCP 使用指南

> 适用范围：查询 WxP 的菜单、模型、画布、表字段和血缘。本文整合历史实测与设计建议；现场数据为 2026-12-01 至 2026-12-07 的快照，使用前应核验当前环境。目录设计部分仅为建议，尚未实施。

## 导航

- [查询方法与实战](#查询方法与实战)
- [工具参考](#工具参考)
- [WiNEX 模块核验记录](#winex-模块核验记录)
- [画布目录设计建议](#画布目录设计建议)

## 查询方法与实战

> 基于 2026-12-01 会话实证。所有结论附工具名与关键返回值；未核实部分标注为"未核实"。

### 1. 先分清命名空间——本次最大的坑

wxp-mcp 里有多个"看起来同名"的层级，工具只认其中一个。混淆会得出"搜不到"的错误结论。

| 命名空间 | 值示例 | 归属体系 | 用什么工具查 |
|---|---|---|---|
| 项目集 `projectSet` | `WiNEX`、`WiNEXRegion`、`基础集成`、`数据平台` | 模型设计器 | `model_query_tables_by_project`、`model_query_canvas_info(projectName=...)` |
| 模块 `moduleName` | `WiNEX HIS` | 模型画布目录（截图左侧树的一级节点） | `model_analyze(classId)` 的 `context.moduleName`；`model_query_class_id(moduleName=...)` 可做**精确匹配**校验（少 `WiNEX ` 前缀即查不到）；**不能当 projectName 用**。清单与核验状态见 [WiNEX 模块核验记录](#winex-模块核验记录) |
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

### 2. 工具选择决策表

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

### 3. 踩坑与纠正记录

| # | 最初判断 | 实证纠正 | 教训 |
|---|---|---|---|
| 1 | "WiNEX HIS 搜不到" | `model_analyze.context.moduleName = "WiNEX HIS"`；截图左侧一级节点也是它 | `projectName` 查不到 ≠ 对象不存在，先确认它在哪个命名空间 |
| 2 | `menu_route_query` 搜到"患者档案" | 传 `systemKeyword="患者档案"` 报错：`未找到匹配系统关键字，共 120 个系统`。之前是从 `systemKeyword="HIS"` 拉下的整棵树里 grep 到的 | `systemKeyword` 只匹配系统名，不能传模块名 |
| 3 | "患者域不是菜单" | 全量落盘后发现 `配置管理/患者域` L2 分类 + 15 子节点 | 不要凭一次 `systemKeyword` 失败就下结论，先拉全量 |
| 4 | `standard_search` 全空 = 会话缺失 | 检查发现 shell 环境变量确实未设，但 `.mcp.json` 已给 MCP 进程配了 `WXP_TENANTSESSION`；真实原因是它是基准库搜索 | 排查认证前先确认工具语义 |
| 5 | 画布上 PERSON ↔ PERSON_MERGE_FILE 有"数据血缘" | 血缘 relations 中 `targetDbName=PERSON_MERGE_FILE` **0 条**；截图里的"患者合并档案关系"是模型关系线，不是血缘 | 模型关系 ≠ 数据血缘，画布上可能分层展示 |
| 6 | PowerShell 聚合 JSON 报错乱码 | `Get-Content -Raw` 默认 ANSI 读 UTF-8 中文 JSON 失败；必须 `-Encoding UTF8` | 落盘聚合固定写法：`Get-Content -Raw -Encoding UTF8 <file> | ConvertFrom-Json` |

### 4. 实战链路（可直接复用）

#### 链路 A：从模糊业务词定位实体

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

#### 链路 B：从截图画布反查 MCP 身份

```
截图左侧树：WiNEX HIS > 业务态 > 患者域 > 患者档案（画布 tab）
   │            │         │         └─ component → model_query_canvas_info(canvasName="患者档案") → canvasId
   │            │         └─ 文件夹 → canvas_info 查不到，从 model_analyze.context 或截图确认
   │            └─ 文件夹 → 同上
   └─ moduleName → model_analyze(classId).context.moduleName
画布里的实体 → model_query_canvas_info(tableName="PERSON"/"PERSON_MERGE_FILE") → 与画布名返回同一 canvasId
```

本次结果：`患者档案`、`PERSON`、`PERSON_MERGE_FILE` 三者都返回 `7526BD84-715A-4F39-98FC-C7586E9DD85E`，证实同画布。

#### 链路 C：数据血缘聚合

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

#### 链路 D：全量菜单落盘一次搞定

```
menu_route_query(fileOutput="<绝对路径>") → 仅返回统计摘要
统计：120 系统 / 819 分类 / 4860 模块 / 5693 元素 / 46 功能区 = 11538 节点，4644 带路由字段，0 失败
之后所有菜单查询直接 Grep 本地 JSON，不再调 MCP
```

### 5. 大结果处理规范

| 工具 | 典型体积 | 处理 |
|---|---|---|
| `model_query_tables_by_project` | 48,487 行 | 不内联；结果落盘后 Grep |
| `model_analyze` | 14,754 行 / 424 KB | 结果自动落盘；用 PowerShell 提取 `context` 等关键字段 |
| `model_get_data_lineage_canvas` | 12,500 行 / 429 KB | 同上；聚合 `relations` |
| `menu_route_query`（带 systemKeyword） | 6,019 行 / 176 KB | 用 `fileOutput` 主动落盘，避免超限 |
| `menu_route_query`（全量） | 万行级 | 必须 `fileOutput` |

⚠️ 落盘文件在会话工具结果目录，不是项目资产；需要长期保留的结论请提炼进本指南。

## 工具参考

> 本次会话实际调用并验证的工具（§12 为 2026-12-07 补充）。工具名省略公共前缀 `mcp__wxp-mcp__`。
> 未调用过的工具（DDL/DML patch、菜单血缘保存、模型实体保存、提交评审等）不在本文范围，需要时按 MCP schema 现场确认。

### 1. `menu_route_query` —— 菜单路由树

- **用途**：查询预制数据全量菜单/信息资源，系统 → 分类 → 模块 → 功能区 → 元素 五层展平。
- **参数**：`systemKeyword`（按系统名/编码模糊过滤）、`fileOutput`（全量 JSON 落盘绝对路径）、`tenantSession`（可选，走 MCP 环境变量）。
- **关键限制**：`systemKeyword` **只匹配系统名**（level 1），传模块名返回 `错误：未找到匹配系统关键字「X」，共 120 个系统`。
- **返回字段**：`level`、`levelName`、`id`、`code`、`name`、`systemId`、`systemName`、`systemRelativeUri`、`fullPath`、`infoResourceRoute`、`relativeUri`、`infoResourceUrl`、`appMenuChangeUri`、`appMenuLoadTypeCode`、`seqNo`、`status`、`enabledFlag`。
- **实证统计**：全量 120 系统 / 819 分类 / 4860 模块 / 46 功能区 / 5693 元素 = 11538 节点，4644 带路由字段，0 失败。
- **典型用法**：先 `fileOutput` 落盘，之后本地 Grep `fullPath`；不要依赖内联返回。

### 2. `model_query_table_info` —— 按表名查实体

- **参数**：`tableName`（英文表名）。
- **返回**：`id`（即 classId）、`defaultTblName`、`displayName`、`responsePerson`、`projectName`。
- **限制**：只认英文表名；同名表跨项目全部返回。
- **实证**：`PERSON` → 4 条（WiNEX/个人信息/周钢、WiNEXRegion/居民档案表/张泽宣、基础集成/个人/陈炳燃、数据平台/患者信息/宋元成）；`患者档案` → 空。

### 3. `model_query_tables_by_project` —— 项目全量表

- **参数**：`projectName`（支持简称映射：winex→WiNEX、wxp→WxP平台 等）。
- **返回**：该项目全量表列表。
- **限制**：结果极大（WiNEX 约 48k 行 / 1.18 MB），必须落盘；项目名与 moduleName 不可混用。
- **实证**：`WINEX` 成功但超限落盘；`WiNEX HIS`、`患者域` 均返回空。

### 4. `model_query_by_field_display_name` —— 按中文注释找字段

- **参数**：`projectName`、`displayName`（中文模糊）。
- **返回**：`tableEnglishName`、`tableChineseName`、`fieldName`、`fieldComment`。
- **实证**：`患者档案` → 33 条（EXAM_PERSON 检查患者档案信息、EMR_QC_RECORD 质控患者档案等）；`患者域` → 3 条，全部来自 `ENIS_PATIENT_INFO`（患者基本信息表）：`ACCOMPANY_INSPECTION` 陪送检、`HIGH_RISK` 高/低危、`HOSPITAL_INDICATION` 住院指征。
- **注意**：命中的是字段注释，不是表名或实体名；不要据此断言"有同名实体"。

### 5. `model_query_fields_by_table_name` —— 查表全部字段

- **参数**：`projectName`、`tableName`。
- **返回**：同上（表英文名/中文名/字段名/注释）。
- **实证**：`ENIS_PATIENT_INFO` 70+ 字段；`PERSON_MERGE_FILE` 11 字段（见本文 §7）。

### 6. `model_query_canvas_info` —— 查画布 ID

- **参数**：`projectName` + `canvasName` **或** `tableName`（互斥，至少传其一）。
- **返回**：`{total, canvasList:[{canvasId, path?}]}`；单命中只给 canvasId，多命中才附逐级 path（项目集≫主题域≫文件夹≫画布）。
- **限制**：只能查画布，**文件夹名查不到**（`患者域`、`业务态` 均返回 0）。
- **实证**（projectName=`WiNEX`）：

| 查询 | 结果 |
|---|---|
| `canvasName=患者档案` | canvasId `7526BD84-715A-4F39-98FC-C7586E9DD85E` |
| `tableName=PERSON` | 同上 |
| `tableName=PERSON_MERGE_FILE` | 同上 |
| `canvasName=患者域` / `业务态` | total 0 |

### 7. `model_query_class_id` —— 按表查 classId

- **参数**：`projectName`、`tableName`、`moduleName`（可空）。
- **实证**：`projectName=WiNEX HIS, tableName=PERSON` → 空（WiNEX HIS 不是项目名）；`projectName=HIS` → 空；`projectName=WiNEX, moduleName=HIS` → 空（moduleName 不要猜）。
- **替代方案**：直接用 `model_query_table_info(tableName)` 返回的 `id` 作为 classId，更可靠。

### 8. `standard_search` —— 基准库搜索

- **参数**：`projectName`（WINEX/WINNING/HIS/EMR/DATAFACTORY，默认 WINEX）、`keyword`（版本号如 0330、2508）、`databaseType`。
- **语义**：搜**基准库列表**，不是通用元数据搜索。
- **实证**：`keyword=HIS/PERSON/患者档案/患者域`、`projectName=HIS` 全部返回 `[]`。
- **注意**：不要用它找表或字段；认证由 MCP 进程环境变量提供，与 shell 环境变量无关。

### 9. `model_analyze` —— 模型变更与画布上下文

- **参数**：`classId`。
- **返回顶层键**：`scenario`、`context`、`newModelInput`、`newFieldInput`、`newRelationInput`、`dataLineage`、`userIntent`、`productConfigList`、`projectConfigList`。
- **`context` 关键字段**：`projectSet`、`component`、`moduleName`、`tableName`、`existingModelsInComponent`（本次 126 个实体，含 name/tableName/fields）。
- **实证**（classId `2174AFB3-556B-412C-BB99-A19E4C95E668`）：`projectSet=WiNEX`、`component=患者档案`、`moduleName=WiNEX HIS`、`tableName=PERSON`。
- **注意**：结果 14,754 行 / 424 KB，自动落盘；用 PowerShell 聚合，不要内联。

### 10. `model_get_data_lineage_canvas` —— 数据血缘画布

- **参数**：`classId`、`propertyId`（可选）、`onlyConfirmed`（默认 true）。
- **返回**：`relations` 数组，每条含 `dataLineageId`、`sourceClassId/PropertyId`、`sourceNameCn/En`、`sourceDbName`、`sourceProductName`、`sourceDeptOwner/CenterOwner`、`sourcePropertyName`、`targetId/PropertyId`、`targetNameCn/En`、`targetDbName`、`targetProductName`、`targetPropertyName`、`relationType`、`relationStatus`、`modifiedAt/By`、`serviceName`、`className`、`pageLabel`、`menuLevelTypeName`、`bindType` 等。
- **实证**（PERSON classId）：246 条关系；源字段 Top：`PERSON_ID` 179、`VALUE_ID` 28、`ENCOUNTER_ID` 8；源表 Top：`PERSON` 102、`INPATIENT_ENCOUNTER` 36、`VALUE_SET` 28；目标产品 Top：WiNEX数据平台 144、WiNEX公共服务 79；`PERSON_MERGE_FILE` 作为目标 **0 条**。
- **注意**：结果 12,500 行 / 429 KB，自动落盘。

### 11. 关键实体速查（本次实证）

| 实体 | classId | 中文名 | 负责人 | 项目 |
|---|---|---|---|---|
| PERSON | `2174AFB3-556B-412C-BB99-A19E4C95E668` | 个人信息 | 周钢 | WiNEX |
| PERSON_MERGE_FILE | `4bf6ef1f-6a49-4266-2ca8-8bfc92440a8a` | 患者合并档案表 | 周钢 | WiNEX |
| ENIS_PATIENT_INFO | `da92a6f6-7947-18f7-4e25-a34bf02d839c` | 患者基本信息表 | 周帅 | WiNEX |

`PERSON_MERGE_FILE` 字段：主键 `PERSON_MERGE_FILE_ID`、`PERSON_ID`（个人信息标识）、`MASTER_PERSON_ID`（主档案标识）、`EMPI`（EMPI号）、`HIS_MERGE_FLAG`（HIS合并档案标志）、`HOSPITAL_SOID`（医院SOID）、`IS_DEL`（逻辑删除）、`CREATED_AT/BY`、`MODIFIED_AT/BY`。

画布"患者档案"中 40 个患者/个人相关实体举例：`PERSONAL_TRAUMA_HISTORY`（个人外伤史）、`PERSONAL_DISEASE_HISTORY`（个人疾病史）、`PERSONAL_RELEVANT_FILE`（个人相关资料）、`BUSINESS_HOSPITAL`（个人有业务发生的医院列表）、`PERSON_PREVIEW`（预建档个人信息）、`PERSON_STATUS`（个人状况）、`PERSONAL_BLACKLIST`（黑名单）等。

### 12. `table_analysis` —— 表结构 + 同画布全量表（2026-12-07 新增实证）

- **用途**：一次调用拿到指定表的**完整字段元数据**，以及**同画布全部表**的完整字段元数据；是"按画布批量采集模型"的最高效工具。
- **参数**：`tableName`（英文表名）、`projectName`（默认 `winex`，简称映射见 `model_query_class_id`）。
- **返回顶层键**：`tableName`、`className`、`projectName`、`deptOwner`、`centerOwner`、`fieldCount`、`fields`、`indexes`、`terminologyInfos`、`canvasTables`、`productNames`。
- **字段结构**（`fields` 与 `canvasTables[].properties` 同构）：`fieldName`、`displayName`、`dataType`（Java 逻辑类型，如 `java.lang.Long`）、`attrLen`、`precise`、`nullable`、`isPk`、`description`、`codeSystemId/Name`、`conceptDomainName`、`relations[]`、`references[]`、`publishTime`、`workItemId`、`demandId`。
- **`canvasTables`**：同画布其他表，含 `classId`、`className`、`tableName`、`properties[]`、`terminologyInfos[]`；**不含被分析表自身**。
- **体积**：单次 230 KB～1.7 MB（画布越大越大），必然超限落盘；不要内联读取。
- **与 `model_analyze` 的字段差异**：`model_analyze.context.existingModelsInComponent[].fields` **缺少审计字段**（`CREATED_AT/BY`、`MODIFIED_AT/BY`、`HOSPITAL_SOID`、`IS_DEL` 等），且不含类型说明的 `description`。采集完整模型必须用 `table_analysis`，不能用 `model_analyze` 的字段列表代替。
- **采集技巧**：对同一画布的任一表调用一次，就能得到画布内绝大多数表；`canvasTables` 可能比 `existingModelsInComponent` 少几张（实测 119 vs 126），差异表需逐表补采。
- **枚举限制**：当前 wxp-mcp 没有模块下画布列表的枚举工具。`model_query_canvas_info` 支持按画布名或表名精确查询，`model_query_class_id` 需要表名。已知实体可通过 `model_analyze.context` 反查模块和画布；全量目录可以在模型设计器中递归展开后读取，包含没有实体的画布。
- **实证（2026-12-07，moduleName=`WiNEX HIS`）**：画布「患者档案」127 表 / 1871 字段；画布「账户中心」16 表 / 271 字段；两画布 moduleName 相同但 component 不同，说明**一个模块可以有多个画布**。采集结果落在 `03-sources/his/winning/winex/v6.0/models/`。

### 13. 模型设计器画布目录与表数量

- 2026-12-07 递归展开 WiNEX HIS 目录得到 129 个画布，其中业务态 69、定义态 58、应急管理 2；逐画布明细见 [统计清单](winex-his-canvas-table-count.md)。
- 逐个打开画布，读取实体节点的表名，在画布内去重。统计包括引用实体和标记为不生成物理表的实体，排除视图及说明图形；14 个画布计数为 0。
- 画布表数量之和为 1,713，画布之间可能重复，未计算全模块去重总数。目录和表数量均为采集时快照。
- 「患者档案」本次画布节点统计为 128 张表。上文 127 表是先前表结构采集结果，`model_analyze` 的 126 是其 `existingModelsInComponent` 返回条数，三次结果的集合差异尚未逐项核对。

### 14. 模块画布枚举与逐画布表计数（2026-12-07 新增，ego-browser）

- **背景**：wxp-mcp 没有"模块 → 画布列表"接口，`model_query_canvas_info(projectName="WiNEX", canvasName="病案管理")` 返回 0；模块下画布只能从模型设计器目录树读取。
- **入口**：WxP 运营平台 `https://wxpcpp.winning.com.cn:2443/login/`，登录后进入 `/cloud/wxp-ops/index.html#/page/model-designer`，模型设计器在 iframe 内（`/mdclient/app/win/mdDesigner?ssoToken=...`）。同源，`page.evaluate` 可直接读 `iframe.contentDocument`。
- **目录树**：`ul.ltree`，节点 `li` 的 id 为 `treenode_metaDataTree<UUID>`（下划线形式）；图标区分类型：`new_package.svg` 目录、`new_file.svg` 画布、`component_review_resources.svg` 审核中画布、`new_domain.svg` 模块。懒加载：点击 `:scope > span.switch` 展开，子节点出现在 `:scope > ul > li`。
- **逐画布计数**：点击画布 `<a>` 触发 `POST /mdclient/core`（`requestType=processEvent`，响应 0.5～4.5 MB）。取 `contents[0].pagemeta.exec[1]`，内容是 `setOptions({...})` 字符串，去掉函数名前缀与末尾括号后 `JSON.parse`；其中 `componentId`（画布 ID + `_0`）、`componentName`、`dmClass[]`（画布实体数组）可用。按 `dmClass[].defaulttblname` 去重即画布表数。
- **计数口径核对**：`dmClass.length` 含画布全部实体（含引用实体），与 `table_analysis` 的 `canvasTables`（不含被分析表自身）+ 1 相等；`model_analyze.context.existingModelsInComponent` 也不含自身。实测「病案无纸化主数据」三者均为 70/69/69。
- **执行限制**：单次 `page.evaluate` 约 15 秒上限，批量打开画布时每次 evaluate 只处理 1～3 张，勿一次遍历整个模块。
- **实证结果**：病案管理 14 画布 / 680 表；WiNEX护理文书 26 画布（业务态 9、定义态 12、护理智能体 5，含 2 个审核中）/ 535 表。明细见 [病案管理清单](winex-medical-records-canvas-table-count.md)、[护理文书清单](winex-nursing-doc-canvas-table-count.md)。
- 2026-12-07 对病案管理模块使用相同口径，递归读取 14 个画布，画布内数量之和与跨画布按表名去重数量均为 680。`model_query_canvas_info` 抽查 3 个实体的画布 ID 与目录结果一致，完整路径及 ID 见 [病案管理清单](winex-medical-records-canvas-table-count.md)。
- 同日对 `WiNEX电子病历` 递归读取 38 个画布，画布内数量之和为 654，跨画布按表名不区分大小写去重为 643。`model_query_canvas_info` 查询同名“病历模板”返回的路径和 ID 与目录结果一致；完整路径及 ID 见 [电子病历清单](winex-emr-canvas-table-count.md)。

## WiNEX 模块核验记录

> - 建立日期：2026-12-07（首版）、2026-12-07 反查补齐
> - 依据：用户提供的模型设计器「模型列表」截图 2 张（项目集 `WiNEX`）+ wxp-mcp 实测
> - 性质：**核验记录**。模块清单以平台 UI 目录树为准，本文记录"MCP 侧能否对上"及命名差异
> - 适用范围：用 `moduleName` 做模型设计器检索时，判断某个名字是否真实可用

### 1. 结论摘要

| 项 | 数量 |
|---|---|
| 截图中的一级节点（moduleName 候选） | 34 |
| MCP 侧 `moduleName` **精确匹配**确认 | **29** |
| 有实体证据、但 `moduleName` 与 UI 显示名不一致 | 3（`WiNEX医务管理`→`医务管理`；`WiNEX闭环管理`→`WiNEX闭环`；`WiNEX Polaris`→`医务科质量监管`） |
| 用户确认无表、MCP 无法验证（视为空容器） | 2（`WiNEX门诊护士站`、`中台服务管理平台`） |
| MCP 侧存在、UI 未列出 | 0（原判定已被推翻，见 3.2） |

**关键结论：模型设计器里有三套标识，必须分清。**

| 标识 | 例子 | 从哪拿 |
|---|---|---|
| 目录树节点显示名 | `WiNEX医务管理` | `model_query_canvas_info` 返回的 `path` 第二段 |
| API 存储的 `moduleName` | `医务管理` | `model_analyze.context.moduleName` |
| 产品线 `productName` | `WiNEX基础业务` | 数据血缘 `swimlaneName` / `entityProductName` |

三者**互不相等**，用错就查不到或得出错误结论。

### 2. 核验方法（三道工具）

#### 方法 A：`model_query_class_id` 精确匹配（轻量，最省）

```
model_query_class_id(projectName="WiNEX", tableName=<已知表>, moduleName=<待验证 moduleName>)
```

- 返回 `["<classId>"]` → 该表确实属于这个 moduleName，**字面值正确**
- 返回 `[]` → 该表不在该模块名下（名称错，或表选错）

输出只有一行，不受大结果限制。**注意它比对的是 API 存储值，不是 UI 显示名**：
`WiNEX医务管理` 返回 `[]`，`医务管理` 才命中。

#### 方法 B：`model_analyze(classId).context.moduleName`（权威，但重）

唯一能"从表反推模块"的手段。结果 10 万～100 万字符，自动落盘：

```bash
grep -m1 -o '"moduleName": "[^"]*"' <落盘文件>
grep -m1 -o '"component": "[^"]*"' <落盘文件>
```

#### 方法 C：`model_query_canvas_info(canvasName=...)` 读 path（发现树节点名）

画布名在多个模块重复时，返回逐级路径：

```
WiNEX>>WiNEX医务管理>>MDM_医务管理>>基础设置
项目集>>模块(显示名)>>文件夹>>画布
```

只有**多命中**才返回 path，单命中只给 canvasId。这是唯一能拿到"树节点显示名"的接口。

### 3. 已确认的模块（32 个）

#### 3.1 `moduleName` 与 UI 完全一致（29 个）

| # | UI 名称 | 证据实体（表 / classId） |
|---|---|---|
| 1 | WiNEX HIS | `PERSON` / `2174AFB3-556B-412C-BB99-A19E4C95E668`；`ACCOUNT` / `60A7D599-CF91-4B62-964A-881A940022B3` |
| 2 | WiNEX MY | `MY_ROLE_PERMISSION` / `0788ac15-1e66-4d97-cde7-da5830b44ba4` |
| 3 | WiNEX专科 | `ORAL_DIAG_PER_FAV_TAG_DEPT`、`OPHTH_EXAM_TEMPLATE`、`GYN_EMR_AUXILIARY_EXAM` |
| 4 | WiNEX住院医生站 | `INP_CLI_ORDER_ITEM_EXT` / `03964925-f4e1-1431-db34-c1f0f0a476e3`；`INP_SURGICAL_ANESTHESIA_PLAN`（component：医嘱流程跟踪） |
| 5 | WiNEX健康体检 | `PE_APP_CHANNEL` / `0355dd36-853f-4f50-b79e-e9b5dfa71976` |
| 6 | WiNEX分诊 | `TRIAGE_RECEPTION_SERVICE` / `08e892df-1a4b-7dee-fe04-a9911ae6eca2` |
| 7 | WiNEX护理文书 | `NIS_DATA_POOL`、`CHART_MAIN_ENCOUNTER_HISTORY` |
| 8 | WiNEX治疗 | `TMIS_TREAT_GROUP_THERAPIST` / `08af8f68-c8e7-6260-8494-08435b710095`（component：基础管理） |
| 9 | WiNEX电子病历 | `EMR_QC_RHB_RECORD`、`INP_EMR_TASK_TRIGGER_CONDITION` |
| 10 | WiNEX病区护士站 | `INPATIENT_ENCOUNTER` / `A6012FC0-D751-4877-972F-32FC1C9D8194` |
| 11 | WiNEX病理 | `PIS_SECTION_HQ_STD` / `01312765-d7e9-f521-440e-225220b0cfaf` |
| 12 | WiNEX知识中台 | `MKD_CHECK_RECORD_DRUG` / `03630cb8-e4e6-7dfd-e27a-e23a640d3286` |
| 13 | WiNEX移动护理 | `CYCLE_EXEC_SETTING` / `d25c7c56-ffe0-5e9f-647e-e1412c456d9b` |
| 14 | WiNEX门诊医生站 | `CLINICAL_ORDER_SPEC_DIS` / `d8b070cb-5ab2-03cf-f777-c25c0f928d7d` |
| 15 | WiNEX集成应用 | `EXAM_CV_DETAIL`、`DRUG_TRACE_RECON_DETAIL` |
| 16 | 执行域 | `EXEC_INTERFACE_DLL` / `85842F0E-6ED9-4224-9644-A2BB84F951D1`（component：待定 - 执行接口配置） |
| 17 | 病案管理 | `MAHP_DATABASE_CONFIG`、`OUTP_MA_TRTIP_ALLERGY`、`PL_BIZ_SYSTEM_CLASS`、`PL_ARCHIVE_BUSINESS_UNIT`、`QC_PROBLEM_APPLY`、`SURGERY_SELF_BLOOD`；[14 个画布统计](winex-medical-records-canvas-table-count.md) |
| 18 | WiNEX费用管理 | `IMIS_MDS_INPATIENT_FEE_DETAIL` / `f26dbdba-f3e4-b823-1860-0e231c086fd7`；`BSP_PARAM_VALUES`（component：BSP_参数） |
| 19 | WiNEX药品管理 | `MED_PURCHASE_SMPAA_ORD` / `072d966d-ff71-9e3c-ebbb-b8000fc54fd0` |
| 20 | WiNEX技术中台 | `CDP_MRT_CLASS` / `0eafc21c-1638-bf18-6aea-ed3b277c1c08`（component：病历模板） |
| 21 | PACS | `EXAM_APPOINT_CHARGE_ITEM` / `b1826526-6bbc-f7a6-eb87-3c8e2c34c692`；`DOC_SCHEDULE_DIC` / `0c30efc5-9f1d-9ab5-9531-7b95fec8f7f3`（用户指定的样本表，2026-12-07 实测命中） |
| 22 | WiNEX急诊护士 | `ENIS_ORDER_CHECK_DETAILS` / `21e6b9ad-d049-4461-0bb8-0eb22e7c97ac`；`ENIS_TRIAGE_DETAILS` / `b63db1fd-fb55-8e59-5df3-cf65b392eff3` |
| 23 | WiNEX手术 | `SAMS_COST_DTL` / `eb7db986-e18f-b287-2298-cc27689664d9`；`SAMS_OBS_DATA` / `0c794e44-78ce-4754-9f35-eaa675ff8001` |
| 24 | WiNEX病历质控 | `EMR_QC_PARAMETER` / `743f0874-9125-5052-a7f4-bd8532cb5a5a` |
| 25 | 临床域 | `MID_CLINIC_PATH_MAIN` / `9e474f98-3d79-fd49-be73-68e8fefdf000`；`MID_CPR_PATTERN_DETAIL_CY` / `1b1d7a35-5258-957d-922d-fd11406c0bea` |
| 26 | WiNEX_Cloud | `SAAS_BASE_ROLE` / `7bc99bbc-2328-454d-88fd-58da74b00cb1` |
| 27 | WiNEX业务中台 | `CLI_DIAG` / `b87f0231-7ddc-4b3c-8f4f-05414e8dab1a` |
| 28 | WiNEX患者权益 | `PINTS_PACKAGE` / `56553699-d991-c267-91f7-7248d2d47f78` |
| 29 | WiNEX归档 | `MATERNITY_DIAGNOSIS_INFO` / `88C08BEF-CA04-47E8-9DAE-D89810168614`；`TCM_DIAGNOSIS_INFO` / `DFD89BEB-F6DF-441E-A57E-9030257EC386`；`PATIENT_ENCOUNTER_DIAGNOSIS` / `D306A717-FB83-4511-A8C9-9DE7888C57CB` |

#### 3.2 名称不一致（3 个）

| UI 显示名 | 实际 `moduleName` | 证据 |
|---|---|---|
| `WiNEX医务管理` | **`医务管理`**（无 `WiNEX ` 前缀） | `MED_TEAM_MEMBER_LEVEL` / `db543a05-121a-d2f7-eb1e-22a7f8ef145a`；`CLI_SURG_CLASS_AUTH_IMPORT` / `4384c39b-c261-b1b6-b825-ff6a656073e2`；`MRAS_RECTIFY` / `f5c91116-0118-0ddf-3395-0eae05542d95`；`MRAS_CONSUL_QUALITY` / `2dc63f50-9415-507a-cee4-0e372d8cbf5c` |
| `WiNEX闭环管理` | **`WiNEX闭环`**（去掉"管理"） | `CYCLE_SETTING_ROLE_BASE` / `11cc8c2d-a0c0-7922-0264-f56810205b97`（component：业务闭环）；`CYCLE_SETTING_ROLE` / `f4e78af1-b85b-49e7-9e67-47aa5552302e`；`CYCLE_QC_RULE_CONDITION` / `6bc5b495-382f-4b4e-9e0e-a0458d8362b2` |
| `WiNEX Polaris` | **`医务科质量监管`**（完全不同名） | `POL_PORTAL` / `3e8d17ad-c604-8552-bd70-9fdc99fb262b`；`POL_RULEWARN_MESREC` / `b23a66f9-2f9e-87a1-3ed6-90d48eece254`；`POL_PATIENT_RUN` / `d77e14ea-b722-3bf7-e5ad-31b4b507c911`；`POL_SCENE_MSG_CONFIG` / `e65d0c1b-f12c-0196-4bc6-fabc28b9470d`；`POL_MSI_GROUP` / `b860c813-b1ec-3130-a96a-927036bc2322` |

##### `WiNEX Polaris` ↔ `医务科质量监管` 的证据链（重要）

```
model_query_canvas_info(tableName="POL_PORTAL")
  → canvasId 039d2f21-2ff3-439c-8f48-fabdeeacfedc

model_query_canvas_info(canvasName="MDM_设置管理")   # 多命中，返回 path
  → WiNEX>>WiNEX Polaris>>MDM_定义态>>MDM_设置管理
    canvasId=039d2f21-...   ← 与上面同一画布

model_analyze(classId="3e8d17ad-...")   # POL_PORTAL 所在画布
  → moduleName = "医务科质量监管"
```

同一画布，两个接口给出两个名字：**树节点显示 `WiNEX Polaris`，`moduleName` 存储 `医务科质量监管`**。
所以 `医务科质量监管` 不是"截图之外的额外模块"，它就是 `WiNEX Polaris` 节点的存储名。

复现：

```
model_query_class_id(WiNEX, MED_TEAM_MEMBER_LEVEL, "WiNEX医务管理") → []
model_query_class_id(WiNEX, MED_TEAM_MEMBER_LEVEL, "医务管理")     → ["db543a05-..."]
```

同一现象在目录树 path 里也得到印证：`model_query_canvas_info(canvasName="基础设置")` 返回
`WiNEX>>WiNEX医务管理>>MDM_医务管理>>基础设置`——**树节点显示名带前缀，存储值不带**。

### 4. 关于 `医务科质量监管`（已归并）

早期版本把 `医务科质量监管` 当作"MCP 有、截图没有"的额外模块。**该结论已推翻**：它是 `WiNEX Polaris` 节点在 API 中的存储名（证据链见 3.2 末）。

后续用 `moduleName` 检索 `POL_*` 系列表（质量预警、核心制度运行、MDM 设置管理、场景消息、MSI 分组）时，应使用 `医务科质量监管`，而不是 `WiNEX Polaris`。

实测对照（同一批表，只换 moduleName）：

| 表 | `moduleName="医务科质量监管"` | `moduleName="WiNEX Polaris"` |
|---|---|---|
| `POL_SCENE_MSG_CONFIG` | `["e65d0c1b-..."]` | `[]` |
| `POL_MSI_GROUP` | `["b860c813-..."]` | `[]` |

→ 业务上它们确实是 Polaris 模块的表；技术上是 `moduleName` 用了另一个名字。**两者不矛盾，是同一条数据的两个字段。**

### 5. 用户确认无表、MCP 无法验证的节点（2 个）

| UI 节点 | 状态 | 说明 |
|---|---|---|
| `WiNEX门诊护士站` | 用户确认无表 | 尝试过 `OUTP_MA_ELEMENT_MAPPING`、`INJECTION_INFO`、`INFUSION_INSPECTION` 均未命中；该节点可能为空容器，或其实体挂在其他模块下 |
| `中台服务管理平台` | 用户确认无表 | 尝试过 `PLATFORM_STRUC_RESULT` 未命中；`moduleName` 字面值无法通过实体反查 |

两者作为目录树节点真实存在，但没有实体可供 `model_query_class_id` 精确匹配验证。**如果要确认它们的 `moduleName` 字面值**，只能在设计器里保存一次该节点下的画布提交评审，或向平台方索取模块字典。

### 5.1 已完成的排除记录（供复查）

| 表 | 曾误判的模块 | 实测归属 |
|---|---|---|
| `PL_ARCHIVE_BUSINESS_UNIT` | `WiNEX归档` | 病案管理 |
| `QC_PROBLEM_APPLY`、`QC_PROBLEM`、`NQC_REPOSITORY` | `WiNEX病历质控` | 病案管理 |
| `BSP_PARAM_VALUES` | `WiNEX业务中台` | WiNEX费用管理 |
| `SURGERY_SELF_BLOOD`、`INP_SURGICAL_ANESTHESIA_PLAN` | `WiNEX手术` | 病案管理 / WiNEX住院医生站 |
| `SAAS_INFO_EMERGENCY_DATA` | `WiNEX急诊护士` | 未命中（`ENIS_*` 才是） |
| `CDP_MRT_CLASS` | `临床域` | WiNEX技术中台 |
| `POL_RULEWARN_MESREC`、`POL_PATIENT_RUN`、`POL_MSI_PLAN` | `WiNEX Polaris` | 医务科质量监管（即 Polaris 的存储名） |
| `WiNEX闭环管理` | `CYCLE_QCB_RULE` | 未能确认（`CYCLE_EXEC_SETTING` 属 WiNEX移动护理） |

判读：**大量业务表集中在 病案管理 / WiNEX电子病历 / WiNEX住院医生站 / 医务管理 这几个大模块**，这些节点的画布数量无法仅凭样本表的归属判断（如 PACS、Cloud、归档这类集成/平台类节点）。

**补全方法**：在模型设计器里点开该节点，任选一个画布 → `model_query_canvas_info(canvasName=<画布名>)` 多命中即可读到 path；或对画布内任一表 `model_analyze` 读 `moduleName`。

### 6. 命名空间反例（不要混用三套标识）

| 表 | 血缘 `swimlaneName` / `entityProductName` | 真实 `moduleName` |
|---|---|---|
| `CLINICAL_ORDER_SPEC_DIS` | WiNEX门诊医生 | **WiNEX门诊医生站** |
| `INPATIENT_ENCOUNTER` | WiNEX大临床 | **WiNEX病区护士站** |
| `ACCOUNT` | WiNEX基础业务 | **WiNEX HIS** |
| `MED_TEAM_MEMBER_LEVEL` | — | **医务管理**（UI 显示 `WiNEX医务管理`） |
| `BSP_PARAM_VALUES` | — | **WiNEX费用管理**（`BSP` 前缀不代表业务中台） |
| `CDP_MRT_CLASS` | — | **WiNEX技术中台**（`CDP` 前缀不代表临床域） |
| `PL_ARCHIVE_BUSINESS_UNIT` | — | **病案管理**（`PL` 前缀不代表归档） |
| `SAMS_COST_DTL` / `SAMS_OBS_DATA` | — | **WiNEX手术**（`SAMS`=手术麻醉系统，非"服务"） |
| `MID_CLINIC_PATH_MAIN` / `MID_CPR_PATTERN_DETAIL_CY` | — | **临床域**（`MID` 前缀，且 `_CY` 后缀不代表草药） |
| `ENIS_ORDER_CHECK_DETAILS` / `ENIS_TRIAGE_DETAILS` | — | **WiNEX急诊护士**（`ENIS` 前缀不专属患者域） |
| `EXAM_APPOINT_CHARGE_ITEM` / `DOC_SCHEDULE_DIC` | — | **PACS**（`EXAM`/`DOC` 前缀不代表集成应用） |
| `SAAS_BASE_ROLE` | — | **WiNEX_Cloud**（`SAAS` 前缀不代表 SaaS 平台） |
| `CLI_DIAG` | — | **WiNEX业务中台**（`CLI` 前缀不代表临床/手术） |
| `CYCLE_SETTING_ROLE_BASE` | — | **WiNEX闭环**（UI 显示 `WiNEX闭环管理`） |
| `POL_PORTAL` / `POL_RULEWARN_*` / `POL_PATIENT_RUN` | — | **医务科质量监管**（UI 显示 `WiNEX Polaris`） |
| `MRAS_RECTIFY` / `MRAS_CONSUL_QUALITY` | — | **医务管理**（`MRAS` 前缀不专属病案，同前缀表也散落在病案管理） |
| `MATERNITY_DIAGNOSIS_INFO` / `TCM_DIAGNOSIS_INFO` / `PATIENT_ENCOUNTER_DIAGNOSIS` | — | **WiNEX归档**（产科/中医/就诊诊断表的归档副本，不代表专科模块） |

教训：**表名前缀不能推断模块归属**，**UI 显示名也不能当查询值**。`BSP`→费用管理、`CDP`→技术中台、`PL`→病案管理、`SAMS`→手术、`MID`→临床域、`SAAS`→WiNEX_Cloud、`CLI`→业务中台；而 `POL` 系列表在 UI 上挂在 `WiNEX Polaris` 节点下。

### 7. 复现命令清单

```bash
# 1) 取表 classId
model_query_table_info(tableName="PERSON")

# 2) 读真实模块（结果自动落盘，再 grep）
model_analyze(classId="2174AFB3-556B-412C-BB99-A19E4C95E668")
grep -m1 -o '"moduleName": "[^"]*"' <落盘文件>

# 3) 校验 moduleName 字面值（轻量）
model_query_class_id(projectName="WiNEX", tableName="PERSON", moduleName="WiNEX HIS")   # → ["2174AFB3-..."]
model_query_class_id(projectName="WiNEX", tableName="PERSON", moduleName="病案管理")     # → []

# 4) 读目录树显示名（多命中才有 path）
model_query_canvas_info(projectName="WiNEX", canvasName="基础设置")
```

### 8. 未核实事项

- 2 个节点用户确认无表（`WiNEX门诊护士站`、`中台服务管理平台`），其 `moduleName` 字面值无法通过实体反查。
- 截图是否包含全部模块（滚动截断 / 角色过滤）未确认。
- 树节点显示名与 `moduleName` 存储值的映射规则未总结出规律——已出现三种差异：去前缀（`WiNEX医务管理`→`医务管理`）、减词（`WiNEX闭环管理`→`WiNEX闭环`）、完全不同（`WiNEX Polaris`→`医务科质量监管`）。
- 各模块的命中依赖用户指定的样本表，未穷举模块下的全部画布。

## 画布目录设计建议

> - 依据：2026-12-01 会话截图（模型设计器画布树）+ wxp-mcp 实证查询（画布、实体、血缘、菜单）
> - 性质：**建议方案，未在平台实施**。修改画布名称/目录会影响菜单 `relativeUri`、数据血缘和下游引用，实施前需评审与备份。
> - 范围：仅讨论模型设计器的**画布目录组织**；菜单树的目录结构由平台产品决定，不在本文建议范围。
> - 2026-12-07 补充：`家庭签约`、`就诊卡管理` 均已确认为画布。患者档案画布按节点表名去重为 128 张表，早期 `model_analyze` 返回 126 条上下文记录，集合差异尚未逐项核对。完整统计见 [画布清单](winex-his-canvas-table-count.md)。

### 1. 现状

截图左侧树 + MCP 实证还原：

```
WiNEX [项目集]
└─ WiNEX HIS [moduleName]
   ├─ 业务态 [文件夹]
   │  ├─ 公共业务
   │  ├─ 就诊域
   │  ├─ 常用视图
   │  ├─ 患者域 [文件夹]
   │  │  ├─ 家庭签约
   │  │  ├─ 就诊卡管理
   │  │  └─ 患者档案 [画布 canvasId=7526BD84-...，126 条上下文记录]
   │  ├─ 核心模型
   │  └─ 费用域
   └─ 定义态 [文件夹]
```

MCP 侧对应事实：

| 事实 | 证据 |
|---|---|
| `WiNEX HIS` 是 moduleName，`患者档案` 是 component | `model_analyze.context` 原文 |
| `PERSON`、`PERSON_MERGE_FILE` 与画布"患者档案"同属一个 canvasId | `model_query_canvas_info` 三次查询同 ID |
| 画布上下文含 126 条记录 | `model_analyze.context.existingModelsInComponent` 计数 |
| PERSON 血缘 246 条，核心关联键 `PERSON_ID` 占 179 条 | `model_get_data_lineage_canvas` 聚合 |
| `配置管理/患者域` 是菜单 L2 分类，含 15 子节点（年龄设置、患者MPI规则、就诊卡规则等） | 全量菜单 JSON |
| `PERSON_MERGE_FILE` 与 PERSON 之间是模型关系，不是数据血缘 | 血缘 relations 中该目标 0 条 |

### 2. 问题诊断

1. **分类维度混用**。`业务态` 下同时放了技术分组（`公共业务`、`核心模型`、`常用视图`）和业务域（`就诊域`、`患者域`、`费用域`），同一层出现两种划分标准，使用者不知道该按业务找还是按技术找。
2. **画布粒度差异**。`患者域` 下的 `家庭签约`、`就诊卡管理`、`患者档案` 均为画布，分别统计到 1、3、128 张表，画布规模差异较大。
3. **单画布过载**。"患者档案" 126 个实体、PERSON 单实体 246 条血缘，打开画布后难以定位；`PERSON_ID` 179 条血缘横跨数据平台、公共服务、基础业务等多个产品，说明这张画布实际承担了跨领域枢纽职责。
4. **同名跨体系歧义**。`患者档案` 在菜单树是门诊收费下的 L3 模块，在画布树是画布，在实体层对应 `PERSON_MERGE_FILE`；`患者域` 同样是菜单分类 + 画布文件夹；`配置管理` 在系统、分类多个层级重名 6 处。人类凭上下文能区分，Agent 检索会误判。
5. **业务模型与主数据配置割裂**。菜单 `配置管理/患者域` 的 16 个配置项（患者MPI规则、患者脱敏方案、就诊卡规则等）与业务画布的 PERSON 实体群在业务上强相关，但分散在两套体系，没有显式映射。

### 3. 设计原则

| 原则 | 含义 |
|---|---|
| 单一分类维度 | 一级按**业务域**划分（患者域、就诊域、费用域），技术基础另设一组，不与业务域混放 |
| 聚合根驱动 | `PERSON` 是患者域的聚合根（`PERSON_ID` 血缘 179 条），目录围绕它组织，而不是围绕画布大小 |
| 画布粒度控制 | 单画布建议 30–50 个实体；超过则按业务对象拆分，保留"主画布 + 子画布"关系 |
| 命名去重 | 文件夹 = 业务域（`患者域`）；画布 = 业务对象（`患者主索引`、`患者健康史`）；实体 = 英文表名（`PERSON_MERGE_FILE`） |
| 双体系映射 | 菜单配置项与业务画布不强行合并，用映射表建立关联，保留各自系统的权威性 |

### 4. 建议目录结构

```
WiNEX HIS [moduleName]
├─ 患者域 [业务域]
│  ├─ 患者主索引 [画布]        PERSON、PERSON_MERGE_FILE、EMPI 关联实体
│  ├─ 患者基本信息 [画布]      ENIS_PATIENT_INFO、PERSONAL_* 基础信息类
│  ├─ 患者健康史 [画布]        PERSONAL_DISEASE_HISTORY / TRAUMA_HISTORY / ALLERGY_HISTORY 等
│  ├─ 就诊卡与签约 [画布]      现"家庭签约""就诊卡管理"对应实体
│  └─ 配置映射 [文档，非画布]  → 配置管理/患者域 16 节点（见第五节的映射表）
├─ 就诊域 [业务域]
├─ 费用域 [业务域]
├─ 公共与核心 [技术基础]
│  ├─ 公共业务
│  ├─ 核心模型
│  └─ 常用视图
└─ 定义态 [保留，用途待评审]
```

拆分理由：

- **患者主索引**：以 `PERSON` + `PERSON_MERGE_FILE` 为核心，承载 `PERSON_ID`/`MASTER_PERSON_ID`/`EMPI` 主索引语义，是跨产品血缘的枢纽。
- **患者基本信息**：`ENIS_PATIENT_INFO`（患者基本信息表）与 `PERSON` 通过 `PERSON_ID` 关联，字段注释里 3 处"患者域-"前缀，独立性足够。
- **患者健康史**：画布里已有 `PERSONAL_DISEASE_HISTORY`、`PERSONAL_TRAUMA_HISTORY`、`PERSONAL_ALLERGY_HISTORY`、`PERSONAL_CHILDHOOD_HISTORY` 等多个同类实体，天然成组。
- **就诊卡与签约**：对应菜单 `配置管理/患者域` 的就诊卡生成/绑定规则，以及画布"家庭签约""就诊卡管理"，业务上闭环。
- **配置映射不做画布**：菜单配置项是平台配置数据，不是业务实体，放进画布会污染模型语义；用文档映射即可。

### 5. 业务术语映射表（建议维护为长期资产）

| 业务术语 | 菜单 fullPath | 画布 | 核心实体 | 负责人 |
|---|---|---|---|---|
| 患者档案（业务） | `门诊收费/日常工作/患者档案` | 患者档案 | `PERSON`、`PERSON_MERGE_FILE` | 周钢 |
| 患者档案（配置） | `配置管理/患者域` | — | — | — |
| 患者基本信息 | — | 患者档案 | `ENIS_PATIENT_INFO` | 周帅 |
| 患者MPI规则 | `配置管理/患者域/患者MPI规则` | — | `PERSON_MERGE_FILE.EMPI` | 周钢 |
| 就诊卡规则 | `配置管理/患者域/就诊卡生成规则`、`就诊卡绑定规则` | — | — | — |

作用：把 Agent 检索时最容易混淆的同名对象一次性消歧；本指南的命名空间表即由此扩展而来。

### 6. 落地步骤（建议顺序）

1. **先建映射表，零风险**——把第五节的映射表补全，不改动平台结构，立刻消除检索歧义。
2. **评估画布拆分**——核对 126 个实体的引用关系、跨画布连线、`relativeUri` 绑定和血缘依赖，再决定拆分边界；先复制画布做验证，不直接改生产画布。
3. **统一命名**——按"文件夹=业务域、画布=业务对象"重命名，需评审 `menu_route_query` 中 `relativeUri` 是否受影响。
4. **文档化**——把最终结构回写本指南，保持 Agent 可检索。

### 7. 未核实事项

- `业务态`、`定义态` 的官方语义未在平台文档中确认，本文按"技术分层 vs 业务域"理解，实施前需与模型管理员核对。
- `家庭签约`、`就诊卡管理` 已于 2026-12-07 通过 `model_query_canvas_info` 和模型设计器目录核实为画布。
- `status=872116/872117`、`enabledFlag=98360/98361` 的编码含义未确认，不作为启停判断依据。
- 画布拆分对现有血缘、菜单路由、下游作业的实际影响未做回归验证。
