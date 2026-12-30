# 流程：BI 数据模型查询、计算测试与多方言 SQL 维护

> 适用场景：定位 BI Server 侧数据模型（`DvDataModel`）、核查多库方言 SQL 或 API 配置、执行边界测试计算及获准保存。<br>
> 会话前提：已取得 `$BI_SESSION` 并执行 `bi-auth.mjs verify "$BI_SESSION"`；工作目录 `$WORK` 为独立私有目录。<br>
> 核实状态：`dvDataModel/list`、`dvDataModel/cal` 与画布导出包读取 `model_*.json`/`sqlConfig_*.json` 已**真机实测 PASS**（2026-12-28）；`testModel` 与 `save` 已对照最新 OpenAPI 契约核对，写操作须显式授权。

---

## 一、步骤 1：定位模型列表、详情与数据源

```shell
# 1a. 分页查询模型列表（已真机实测 PASS；坑点：路径为 /list，不是 /pageList）
printf '%s\n' '{"pageNum":1,"pageSize":50}' > "$WORK/01-dm-list-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/01-dm-list-req.json" "$WORK/01-dm-list-res.json" -- post /prod-api/dvDataModel/list -c application/json

# 1b. 查询单模型详情
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/02-dm-get.json" -- get "/prod-api/dvDataModel/get/<modelId>"
```
- **真机边界坑点**：`dvDataModel/list` 返回项主键为 **`modelId`**（非 `id`）；`GET /prod-api/dvDataModel/get/{id}` 与 `POST /prod-api/dvDataModel/export/{id}` 对部分模型或受限账号实测可能返回 HTTP 200 但 `success: false`（`10000: 系统繁忙`）。若该模型关联了报表画布且需要只读核查 SQL 定义，可通过 `GET /prod-api/screen/export/<screenId>` 导出 ZIP，直接查阅包内的 `model_<screenId>_<modelId>.json` 与 `sqlConfig_<screenId>_<configId>.json`（已真机实测 PASS）。
- 如需核对数据源 `dsId`，按 [公共属性与资源绑定](../attribute-binding.md#5-数据源列表server-服务--强安全脱敏警告) 脱敏提取，**严禁打印 `dvDataSource/listAll` 原始响应中的数据库明文密码**。

---

## 二、步骤 2：编辑候选 `DvDataModel` 与多方言 SQL（契约已核对）

`DvDataModel`（27 字段，可用 `bi-catalog.mjs inspect server post /prod-api/dvDataModel/save` 查全字段）按 `type` 分类：
- `DB` / `THIRD_DB`（数据库模型）：核心配置在嵌套对象 **`dvDataModelSqlConfig`**（`DvDataModelSqlConfig`，24 字段）：
  - `dsId`、`sqlType`（`SQL` / `PROCEDURE`）、`sqlParams`、`cols`、`objNum`（默认 4000）、`isForcePage`（0/1）
  - **五类库方言 SQL 字段**：`sqlPg`、`sqlMssql`、`sqlMysql`、`sqlOracle`、`sqlDameng`——仅更新目标数据库对应方言字段，**保留其他方言与未涉及字段**。
- `API` / `THIRD_API`（接口模型）：维护 `apiType`（`GET`/`POST`）、`apiUrl`、`apiParams`、`apiHeaders`、`apiBody`、`script`。
- `STATIC`（静态模型）：维护 `staticData`。

---

## 三、步骤 3：边界计算测试（执行前确认无写副作用）

```shell
# 3a. 对已有持久化模型执行代表性参数与边界值计算（已真机实测 PASS）
printf '%s\n' '{"modelId":"<modelId>","params":{"yykey":"-1","urlParams":{"yykey":"-1"},"body":{"yykey":"-1"},"CONDITION":"<PARAMS><yykey>-1</yykey></PARAMS>"}}' > "$WORK/03-dm-cal-req.json"
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/03-dm-cal-req.json" "$WORK/03-dm-cal-res.json" -- post /prod-api/dvDataModel/cal -c application/json

# 3b. 对候选模型 DTO 执行测试（契约已核对，先确认 SQL/存储过程/远端 API 无副作用）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/04-dm-save-req.json" "$WORK/04-dm-test-res.json" -- post /prod-api/dvDataModel/testModel -c application/json
```
- 对照 Expected 核实返回列标识、数据类型、空值、去重粒度与边界参数（如 `-1` 全部、单院区、空结果）行为。

---

## 四、步骤 4：保存、L1 回读与下游复核

```shell
# 4a. 保存模型（须显式授权；先备份原模型或用 dvDataModel/export/{id} 导出备份）
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" "$WORK/04-dm-save-req.json" "$WORK/05-dm-save-res.json" -- post /prod-api/dvDataModel/save -c application/json

# 4b. 回读核验并复测下游筛选项/组件计算
node "$BI_API_DIR/scripts/bi-call.mjs" "$BI_SESSION" - "$WORK/06-dm-after.json" -- get "/prod-api/dvDataModel/get/<modelId>"
```
- 若该模型被筛选项（`filterItem.modelCode`）或画布组件引用，须补充验证下游下拉选项与组件 `paraCal` / L4 展示是否正常。
