# BI 数据模型研发（Server 服务）

端到端步骤见 [BI 数据模型研发 SOP](workflows/data-model.md)；数据源脱敏查询见 [公共属性绑定](attribute-binding.md)。

## 核心契约与接口（网关 `/prod-api/` 前缀）

| 场景 | Method & Path | 契约模型 / 说明 | 核实状态 |
| --- | --- | --- | --- |
| 分页查模型列表 | `POST /prod-api/dvDataModel/list` | 路径是 `/list`（非 `/pageList`）；主键为 **`modelId`** | **已实测 PASS**（`count` 为字符串） |
| 查模型详情 | `GET /prod-api/dvDataModel/get/{id}` | 返回 `DvDataModel`（部分模型受限报 `success: false` 时改走 `screen/export`） | 已实测（含受限边界） |
| 模型单次计算 | `POST /prod-api/dvDataModel/cal` | `DataModelCalDto`：`{ modelId, params, editMode }` | **已实测 PASS** |
| 画布组件批量计算 | `POST /prod-api/dvDataModel/paraCal` | `[{ componentId, dataModelCalDto }]` | **已实测 PASS** |
| 测试 / 保存模型 | `POST /prod-api/dvDataModel/testModel` / `save` | `DvDataModel`（27 字段） | 契约已核对，待 P3 实测 |
| 同步 SQL 字段元数据 | `POST /prod-api/dvDataModel/syncSqlFields` | 契约声明 | 契约已核对 |
| 导出 / 导入模型 | `POST /prod-api/dvDataModel/export/{id}` / `import` | ZIP 导出导入（当前 `15004` 部分模型实测返回 `10000: 系统繁忙`，只读备份保底走 `screen/export`） | 导出已实测（环境受限）；导入待 P5 |

## 研发要点与避坑

- **区分概念**：BI 配置模型（`DvDataModel`，支持 `type`: `DB` / `THIRD_DB` / `API` / `THIRD_API` / `STATIC`）不等同物理数仓表；数据库模型 SQL 存在嵌套对象 `dvDataModelSqlConfig` 中，按库方言区分 `sqlPg` / `sqlMssql` / `sqlMysql` / `sqlOracle` / `sqlDameng`（以及 `sqlType`: `SQL` / `PROCEDURE`、`objNum` 默认 4000、`isForcePage`）。
- **下游引用与安全**：模型常被过滤器下拉项（`filterItem.modelCode`）或画布组件直接引用；执行 `cal`/`testModel` 前确认 SQL/存储过程/API 无写副作用。
- **敏感数据源提醒**：查询数据源列表（`POST /prod-api/dvDataSource/listAll`）时响应含明文数据库凭据，只提取 `dsId`、`name`、`type`，严禁打印或落库。
- **验证要求**：使用代表性参数与边界值（如 `-1` 全部、空值、单院区）执行 `cal` 比对独立预期，核实列标识、类型、空值、重复行及下游绑定。
