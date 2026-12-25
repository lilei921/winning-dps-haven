# 表、字段、基础元数据

已实测网关路径前缀：`/dataintegration/api/v1/`。通过 `node "<skill-dir>/scripts/df-call.mjs" "<session>" <body-file|-> <response-file> -- <Restish 命令>` 执行（无请求体传 `-`）。

basic、task、knowledge 是不同控制器；以下 Path 已包含控制器名称。查询所需数据源、Schema、表名、系统与编码体系取自实际环境。

| Method | Path | Restish 命令 | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|---|
| POST | basic/getSchemas | `df-integration get-schemas <org-id>` | read | Query orgId；Body datasourceId | data 为 Schema 名称字符串数组（GP、MSSQL、Paimon 均已实测）；**Paimon 返回项外层带双引号**（如 `'"default"'`），绑定 `targetSchemaName` 须去引号或对照 Frame `dfDiDatasource/get/{id}` 的 `schemas[].schemaName` | get-schemas |
| POST | basic/getTables | `df-integration get-tables <org-id>` | read | Body datasourceId、schemaName；tableName 对照曾提供 | data 表/视图数组；tableName 实测未筛选，表对象 id 跨次曾变化 | get-tables |
| POST | basic/getColumns | `df-integration get-columns <org-id>` | read | Body datasourceId、schemaName、tableName | data 列数组，含 columnName、columnType、columnPrecision、columnScale、isPrimarykey、notNull、position 等 | get-columns |
| POST | basic/getTopicTree | `df-integration get-topic-tree` | read | 无 Query；Body `{}` 或 `{"topicType":"transfer"}` / `{"topicType":"schedule"}` | data 主题树数组，节点含 id（string）、parentId（根为 `"-1"`）、topicCode、topicName、topicType、childes、leaf；传 `keyWords` 会清空子节点且不滤顶级节点，应按 `topicType` 拉全树后递归遍历 `childes` 匹配 | get-topic-tree |
| POST | basic/getEtlProducts | `df-integration get-etl-products` | read | 无 Query；Body `{}` | data 产品数组，含 id（string）、productCode、productName、isPublished、isEnable | get-etl-products |
| POST | basic/getEtlProductById | `df-integration get-etl-product-by-id <id>` | read | Query id（必需）；无 Body（传 `-`） | data 单条 EtlProduct 对象 | get-etl-product-by-id |
| POST | basic/getId | `df-integration get-id` | read | 无 Query、无 Body（传 `-`） | data 为字符串雪花 ID；新建 Job/Task 亦可由 saveJob 省略 id 自动生成 | get-id |
| POST | basic/selectSysDictDatas | `df-integration select-sys-dict-datas` | read | 无 Query；Body `{}`（全量）或 `{"dictType":"<类型>"}` | data 字典项数组（dictCode、dictLabel、dictValue、dictType、isDefault 等）；支持按 dictType 精准过滤；确认覆盖 `db_type`/`db_class`/`job_type` 等，**不含 `Job.etlType`** | select-sys-dict-datas |
| POST | basic/getSysOrgs | `df-integration get-sys-orgs` | read | 无 Query、无 Body（传 `-`） | data 平台全量系统机构字典（orgId、orgCode、orgName、orgType 等）；不代表当前账号可登录机构，鉴权机构仍以 `portal/login/getHospitalInfo` 为准 | get-sys-orgs |
| POST | basic/getTenantList | `df-integration get-tenant-list` | read | 无 Query、无 Body（传 `-`） | data 租户数组（id、tenantCode、description、queueId）；绑定调度 `tenantCode` | get-tenant-list |
| POST | basic/getOffsetTypes | `df-integration get-offset-types` | read | 无 Query、无 Body（传 `-`） | data 为键值字典（如 `"1":"近一周"`、`"101":"近一天"`）；绑定调度 `offsetTime` | get-offset-types |
| POST | basic/getParameterScope | `df-integration get-parameter-scope` | read | 无 Query、无 Body（传 `-`） | data 实测返回 11 种 ETL 参数数据类型枚举（VARCHAR/INTEGER/LONG 等），**非** TASK/JOB/GLOBAL 作用域 | get-parameter-scope |
| POST | basic/pageEtlParameter | `df-integration page-etl-parameter <org-id>` | read | Query orgId；Body PageSet（index、size、key） | data 分页参数数组、count（实测返回 121 条）；含 paramScope、paramKey、paramDirect（IN/OUT）、paramType、paramValue | page-etl-parameter |
| POST | basic/getEtlParameters | `df-integration get-etl-parameters-1 <org-id>` | read | Query orgId；Body orgId、paramScope（SYSTEM/GLOBAL/ORG/JOB/TASK），按需带 jobId/taskId | 5 级作用域均已实测（GLOBAL/ORG/JOB 非空）；因与 `schedule/getEtlParameters` 重名，命令带 `-1` 后缀 | get-etl-parameters |
| POST | basic/pageMsgSource | `df-integration page-msg-source <org-id>` | read | Query orgId；Body pageNum、pageSize、searchKey | data 消息源数组、count（96 当前为 0）；供 Kafka/消息步骤选消息源 | page-msg-source |
| POST | basic/pageMsgTemplate | `df-integration page-msg-template <org-id>` | read | Query orgId；Body PageSet | data 消息模板数组、count（96 当前为 0）；供消息步骤选 `templateKey` | page-msg-template |
| POST | basic/pageNlpSource | `df-integration page-nlp-source <org-id>` | read | Query orgId；Body PageSet | data NLP 源数组、count（96 当前为 0）；供 `NlpInput` 步骤选择 | page-nlp-source |
| POST | basic/functionListGroup | `df-integration list-group` | read | 无 Query、无 Body（传 `-`） | data 函数分组数组（8 组，`sub[]` 含 `sqlFunc`/`keyword`/`group`/`desc`）；注意命令名为 `list-group` | function-list-group |
| POST | knowledge/getFirmConfigs | `df-integration get-firm-configs <org-id>` | read | Query orgId；Body `{}` | data 来源厂商数组（id、code、name、shortName、isEnable）；新版作业表单实际接口，字符串 id 绑定 `Job.firmId` | get-firm-configs |
| POST | knowledge/getSysConfigs | `df-integration get-sys-configs <org-id>` | read | Query orgId；Body `{}` | data 来源业务系统数组（id、code、name、shortName、versionNo、systemType）；新版作业表单实际接口，字符串 id 绑定 `Job.sourceSysId` | get-sys-configs |
| POST | task/queryOrg | `df-integration query-org <org-id> [--db-id <db-id>]` | read | Query orgId，无 Body（传 `-`）；dbId 可选 | data 组织数组，含 id、codeSystemId、name、shortName | query-org |
| POST | task/queryValueMappingMeta | `df-integration query-value-mapping-meta <db-id> <current-org-id>` | read | Query dbId、currentOrgId，无 Body（传 `-`） | data 映射列名数组 | query-value-mapping-meta |
| POST | task/queryPlat | `df-integration query-plat <db-id> <current-org-id> [--org-id <org-id>]` | read | Query dbId、currentOrgId，无 Body（传 `-`） | data 系统数组，含 sysId、name、code | query-plat |
| POST | task/queryPlatDomain | `df-integration query-plat-domain <db-id> <sys-id> <current-org-id>` | read | Query dbId、sysId、currentOrgId，无 Body（传 `-`） | data 系统域数组，含 domainId、domainName、codeSystemId 等 | query-plat-domain |
| POST | task/queryDomainList | `df-integration query-domain-list <db-id> <third-sys-id> <code-system-id> <current-org-id> [--plat-sys-id <id>]` | read | Query dbId、thirdSysId、codeSystemId、currentOrgId，无 Body（传 `-`） | data 空数组样本，映射存在性未核实；可选 platSysId 未测试 | query-domain-list |
| POST | task/queryBaseDataSystemNames | `df-integration query-base-data-system-names <org-id>` | read | Query orgId，无 Body（传 `-`） | 样本内部错误（10001，下游地址缺 URL scheme）；新版作业表单已改用 `knowledge/getSysConfigs` | query-base-data-system-names |
| POST | task/queryBaseDataFirmNames | `df-integration query-base-data-firm-names <org-id>` | read | Query orgId，无 Body（传 `-`） | 样本内部错误（10001，下游地址缺 URL scheme）；新版作业表单已改用 `knowledge/getFirmConfigs` | query-base-data-firm-names |

## 关联与查询提示

- 新建作业下拉选项发现组合：主题用 `basic/getTopicTree`（`topicType="transfer"`），产品用 `basic/getEtlProducts`，数据源用 Frame [datasource](datasource.md) `list`，Schema 用 `basic/getSchemas`，来源厂商用 `knowledge/getFirmConfigs`，来源系统用 `knowledge/getSysConfigs`，通用枚举用 `basic/selectSysDictDatas`。
- 调度/步骤常用选项发现：租户用 `basic/getTenantList`，时间偏移用 `basic/getOffsetTypes`，告警组与任务组见 [environment](environment.md)，字段映射内置函数用 `basic/functionListGroup`（`list-group`），ETL 参数用 `basic/pageEtlParameter` 或 `basic/getEtlParameters`（`get-etl-parameters-1`）。
- 值映射查询关联：`queryPlat.data[].sysId` → `queryPlatDomain`；`queryPlatDomain.data[].codeSystemId` 与平台系统 ID → `queryDomainList` 的 `codeSystemId`、`thirdSysId`。以真实业务配置核实组合，不将空数组解释为不存在映射。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
