# WxP MCP 工具速查（实证部分）

> 本次会话实际调用并验证的工具（§12 为 2026-12-07 补充）。工具名省略公共前缀 `mcp__wxp-mcp__`。
> 未调用过的工具（DDL/DML patch、菜单血缘保存、模型实体保存、提交评审等）不在本文范围，需要时按 MCP schema 现场确认。

## 1. `menu_route_query` —— 菜单路由树

- **用途**：查询预制数据全量菜单/信息资源，系统 → 分类 → 模块 → 功能区 → 元素 五层展平。
- **参数**：`systemKeyword`（按系统名/编码模糊过滤）、`fileOutput`（全量 JSON 落盘绝对路径）、`tenantSession`（可选，走 MCP 环境变量）。
- **关键限制**：`systemKeyword` **只匹配系统名**（level 1），传模块名返回 `错误：未找到匹配系统关键字「X」，共 120 个系统`。
- **返回字段**：`level`、`levelName`、`id`、`code`、`name`、`systemId`、`systemName`、`systemRelativeUri`、`fullPath`、`infoResourceRoute`、`relativeUri`、`infoResourceUrl`、`appMenuChangeUri`、`appMenuLoadTypeCode`、`seqNo`、`status`、`enabledFlag`。
- **实证统计**：全量 120 系统 / 819 分类 / 4860 模块 / 46 功能区 / 5693 元素 = 11538 节点，4644 带路由字段，0 失败。
- **典型用法**：先 `fileOutput` 落盘，之后本地 Grep `fullPath`；不要依赖内联返回。

## 2. `model_query_table_info` —— 按表名查实体

- **参数**：`tableName`（英文表名）。
- **返回**：`id`（即 classId）、`defaultTblName`、`displayName`、`responsePerson`、`projectName`。
- **限制**：只认英文表名；同名表跨项目全部返回。
- **实证**：`PERSON` → 4 条（WiNEX/个人信息/周钢、WiNEXRegion/居民档案表/张泽宣、基础集成/个人/陈炳燃、数据平台/患者信息/宋元成）；`患者档案` → 空。

## 3. `model_query_tables_by_project` —— 项目全量表

- **参数**：`projectName`（支持简称映射：winex→WiNEX、wxp→WxP平台 等）。
- **返回**：该项目全量表列表。
- **限制**：结果极大（WiNEX 约 48k 行 / 1.18 MB），必须落盘；项目名与 moduleName 不可混用。
- **实证**：`WINEX` 成功但超限落盘；`WiNEX HIS`、`患者域` 均返回空。

## 4. `model_query_by_field_display_name` —— 按中文注释找字段

- **参数**：`projectName`、`displayName`（中文模糊）。
- **返回**：`tableEnglishName`、`tableChineseName`、`fieldName`、`fieldComment`。
- **实证**：`患者档案` → 33 条（EXAM_PERSON 检查患者档案信息、EMR_QC_RECORD 质控患者档案等）；`患者域` → 3 条，全部来自 `ENIS_PATIENT_INFO`（患者基本信息表）：`ACCOMPANY_INSPECTION` 陪送检、`HIGH_RISK` 高/低危、`HOSPITAL_INDICATION` 住院指征。
- **注意**：命中的是字段注释，不是表名或实体名；不要据此断言"有同名实体"。

## 5. `model_query_fields_by_table_name` —— 查表全部字段

- **参数**：`projectName`、`tableName`。
- **返回**：同上（表英文名/中文名/字段名/注释）。
- **实证**：`ENIS_PATIENT_INFO` 70+ 字段；`PERSON_MERGE_FILE` 11 字段（见本文 §7）。

## 6. `model_query_canvas_info` —— 查画布 ID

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

## 7. `model_query_class_id` —— 按表查 classId

- **参数**：`projectName`、`tableName`、`moduleName`（可空）。
- **实证**：`projectName=WiNEX HIS, tableName=PERSON` → 空（WiNEX HIS 不是项目名）；`projectName=HIS` → 空；`projectName=WiNEX, moduleName=HIS` → 空（moduleName 不要猜）。
- **替代方案**：直接用 `model_query_table_info(tableName)` 返回的 `id` 作为 classId，更可靠。

## 8. `standard_search` —— 基准库搜索

- **参数**：`projectName`（WINEX/WINNING/HIS/EMR/DATAFACTORY，默认 WINEX）、`keyword`（版本号如 0330、2508）、`databaseType`。
- **语义**：搜**基准库列表**，不是通用元数据搜索。
- **实证**：`keyword=HIS/PERSON/患者档案/患者域`、`projectName=HIS` 全部返回 `[]`。
- **注意**：不要用它找表或字段；认证由 MCP 进程环境变量提供，与 shell 环境变量无关。

## 9. `model_analyze` —— 模型变更与画布上下文

- **参数**：`classId`。
- **返回顶层键**：`scenario`、`context`、`newModelInput`、`newFieldInput`、`newRelationInput`、`dataLineage`、`userIntent`、`productConfigList`、`projectConfigList`。
- **`context` 关键字段**：`projectSet`、`component`、`moduleName`、`tableName`、`existingModelsInComponent`（本次 126 个实体，含 name/tableName/fields）。
- **实证**（classId `2174AFB3-556B-412C-BB99-A19E4C95E668`）：`projectSet=WiNEX`、`component=患者档案`、`moduleName=WiNEX HIS`、`tableName=PERSON`。
- **注意**：结果 14,754 行 / 424 KB，自动落盘；用 PowerShell 聚合，不要内联。

## 10. `model_get_data_lineage_canvas` —— 数据血缘画布

- **参数**：`classId`、`propertyId`（可选）、`onlyConfirmed`（默认 true）。
- **返回**：`relations` 数组，每条含 `dataLineageId`、`sourceClassId/PropertyId`、`sourceNameCn/En`、`sourceDbName`、`sourceProductName`、`sourceDeptOwner/CenterOwner`、`sourcePropertyName`、`targetId/PropertyId`、`targetNameCn/En`、`targetDbName`、`targetProductName`、`targetPropertyName`、`relationType`、`relationStatus`、`modifiedAt/By`、`serviceName`、`className`、`pageLabel`、`menuLevelTypeName`、`bindType` 等。
- **实证**（PERSON classId）：246 条关系；源字段 Top：`PERSON_ID` 179、`VALUE_ID` 28、`ENCOUNTER_ID` 8；源表 Top：`PERSON` 102、`INPATIENT_ENCOUNTER` 36、`VALUE_SET` 28；目标产品 Top：WiNEX数据平台 144、WiNEX公共服务 79；`PERSON_MERGE_FILE` 作为目标 **0 条**。
- **注意**：结果 12,500 行 / 429 KB，自动落盘。

## 11. 关键实体速查（本次实证）

| 实体 | classId | 中文名 | 负责人 | 项目 |
|---|---|---|---|---|
| PERSON | `2174AFB3-556B-412C-BB99-A19E4C95E668` | 个人信息 | 周钢 | WiNEX |
| PERSON_MERGE_FILE | `4bf6ef1f-6a49-4266-2ca8-8bfc92440a8a` | 患者合并档案表 | 周钢 | WiNEX |
| ENIS_PATIENT_INFO | `da92a6f6-7947-18f7-4e25-a34bf02d839c` | 患者基本信息表 | 周帅 | WiNEX |

`PERSON_MERGE_FILE` 字段：主键 `PERSON_MERGE_FILE_ID`、`PERSON_ID`（个人信息标识）、`MASTER_PERSON_ID`（主档案标识）、`EMPI`（EMPI号）、`HIS_MERGE_FLAG`（HIS合并档案标志）、`HOSPITAL_SOID`（医院SOID）、`IS_DEL`（逻辑删除）、`CREATED_AT/BY`、`MODIFIED_AT/BY`。

画布"患者档案"中 40 个患者/个人相关实体举例：`PERSONAL_TRAUMA_HISTORY`（个人外伤史）、`PERSONAL_DISEASE_HISTORY`（个人疾病史）、`PERSONAL_RELEVANT_FILE`（个人相关资料）、`BUSINESS_HOSPITAL`（个人有业务发生的医院列表）、`PERSON_PREVIEW`（预建档个人信息）、`PERSON_STATUS`（个人状况）、`PERSONAL_BLACKLIST`（黑名单）等。

## 12. `table_analysis` —— 表结构 + 同画布全量表（2026-12-07 新增实证）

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

## 13. 模型设计器画布目录与表数量

- 2026-12-07 递归展开 WiNEX HIS 目录得到 129 个画布，其中业务态 69、定义态 58、应急管理 2；逐画布明细见 [统计清单](winex-his-canvas-table-count.md)。
- 逐个打开画布，读取实体节点的表名，在画布内去重。统计包括引用实体和标记为不生成物理表的实体，排除视图及说明图形；14 个画布计数为 0。
- 画布表数量之和为 1,713，画布之间可能重复，未计算全模块去重总数。目录和表数量均为采集时快照。
- 「患者档案」本次画布节点统计为 128 张表。上文 127 表是先前表结构采集结果，`model_analyze` 的 126 是其 `existingModelsInComponent` 返回条数，三次结果的集合差异尚未逐项核对。

## 14. 模块画布枚举与逐画布表计数（2026-12-07 新增，ego-browser）

- **背景**：wxp-mcp 没有"模块 → 画布列表"接口，`model_query_canvas_info(projectName="WiNEX", canvasName="病案管理")` 返回 0；模块下画布只能从模型设计器目录树读取。
- **入口**：WxP 运营平台 `https://wxpcpp.winning.com.cn:2443/login/`，登录后进入 `/cloud/wxp-ops/index.html#/page/model-designer`，模型设计器在 iframe 内（`/mdclient/app/win/mdDesigner?ssoToken=...`）。同源，`page.evaluate` 可直接读 `iframe.contentDocument`。
- **目录树**：`ul.ltree`，节点 `li` 的 id 为 `treenode_metaDataTree<UUID>`（下划线形式）；图标区分类型：`new_package.svg` 目录、`new_file.svg` 画布、`component_review_resources.svg` 审核中画布、`new_domain.svg` 模块。懒加载：点击 `:scope > span.switch` 展开，子节点出现在 `:scope > ul > li`。
- **逐画布计数**：点击画布 `<a>` 触发 `POST /mdclient/core`（`requestType=processEvent`，响应 0.5～4.5 MB）。取 `contents[0].pagemeta.exec[1]`，内容是 `setOptions({...})` 字符串，去掉函数名前缀与末尾括号后 `JSON.parse`；其中 `componentId`（画布 ID + `_0`）、`componentName`、`dmClass[]`（画布实体数组）可用。按 `dmClass[].defaulttblname` 去重即画布表数。
- **计数口径核对**：`dmClass.length` 含画布全部实体（含引用实体），与 `table_analysis` 的 `canvasTables`（不含被分析表自身）+ 1 相等；`model_analyze.context.existingModelsInComponent` 也不含自身。实测「病案无纸化主数据」三者均为 70/69/69。
- **执行限制**：单次 `page.evaluate` 约 15 秒上限，批量打开画布时每次 evaluate 只处理 1～3 张，勿一次遍历整个模块。
- **实证结果**：病案管理 14 画布 / 680 表；WiNEX护理文书 26 画布（业务态 9、定义态 12、护理智能体 5，含 2 个审核中）/ 535 表。明细见 [病案管理清单](winex-medical-records-canvas-table-count.md)、[护理文书清单](winex-nursing-doc-canvas-table-count.md)。
- 2026-12-07 对病案管理模块使用相同口径，递归读取 14 个画布，画布内数量之和与跨画布按表名去重数量均为 680。`model_query_canvas_info` 抽查 3 个实体的画布 ID 与目录结果一致，完整路径及 ID 见 [病案管理清单](winex-medical-records-canvas-table-count.md)。
- 同日对 `WiNEX电子病历` 递归读取 38 个画布，画布内数量之和为 654，跨画布按表名不区分大小写去重为 643。`model_query_canvas_info` 查询同名“病历模板”返回的路径和 ID 与目录结果一致；完整路径及 ID 见 [电子病历清单](winex-emr-canvas-table-count.md)。

