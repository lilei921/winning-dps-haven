# 流程：物理元数据、值域映射、ETL 参数与入湖状态核查

> 适用场景：只读探索数据源的 Schema/表/列物理结构、联查值域映射元数据、查询 5 级作用域 ETL 参数与内置映射函数，以及核查/刷新一键入湖元数据准备状态。<br>
> 会话前提：已取得 `$DF_SESSION`、独立私有目录 `$WORK`；每步检查 CLI 退出码为 `0` 且 `success === true`。

## 路径选择
- **查某数据源下有哪些 Schema、表与字段类型/主键/非空** → 路径 A
- **查值映射（平台组织 → 平台系统 → 系统域 → 域列表）** → 路径 B
- **查 ETL 作用域参数 `${paramKey}` 与映射函数** → 路径 C
- **核查或刷新一键入湖作业的元数据准备状态** → 路径 D

---

## 路径 A：数据源 → Schema → 表 → 列物理结构探索

```shell
# 1. 拉取数据源列表并在客户端精确筛选目标 datasourceId（后端 model.name 不生效）
printf '%s\n' '{"pageNum":1,"pageSize":200,"model":{}}' > "$WORK/01-ds-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-ds-req.json" "$WORK/01-ds-res.json" -- post /portalService/dfDiDatasource/list

# 2. 查该数据源下全部 Schema（注意：Paimon 返回项外层带双引号如 '"default"'，后续传参/绑定须去引号）
printf '%s\n' '{"datasourceId":"<ds-id>"}' > "$WORK/02-schema-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-schema-req.json" "$WORK/02-schema-res.json" -- df-integration get-schemas <org-id>

# 3. 查指定 Schema 下的全部表/视图（注意：tableName 传参实测未过滤，在客户端匹配；表 id 跨次可能变化）
printf '%s\n' '{"datasourceId":"<ds-id>","schemaName":"<schema>"}' > "$WORK/03-tables-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-tables-req.json" "$WORK/03-tables-res.json" -- df-integration get-tables <org-id>

# 4. 查目标表的完整列结构（columnName/columnType/Precision/Scale/isPrimarykey/notNull/position）
printf '%s\n' '{"datasourceId":"<ds-id>","schemaName":"<schema>","tableName":"<table-name>"}' > "$WORK/04-cols-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/04-cols-req.json" "$WORK/04-cols-res.json" -- df-integration get-columns <org-id>
```

---

## 路径 B：值域映射元数据联查（全无 Body，传 `-`）

```shell
# 1. 查机构值域元数据（含 id、codeSystemId、name；db-id 可选）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/01-qorg.json" -- df-integration query-org <org-id> --db-id <db-id>

# 2. 按需查值映射列名元数据
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/02-qmeta.json" -- df-integration query-value-mapping-meta <db-id> <org-id>

# 3. 查平台系统列表（取 data[].sysId 喂给第 4 步）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/03-qplat.json" -- df-integration query-plat <db-id> <org-id>

# 4. 查系统域列表（取 data[].codeSystemId 与第 3 步 sysId 喂给第 5 步）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/04-qdomain.json" -- df-integration query-plat-domain <db-id> <sys-id> <org-id>

# 5. 查域值列表（空数组样本不能直接解释为业务上不存在映射，须以真实业务配置核实组合）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/05-qdlist.json" -- df-integration query-domain-list <db-id> <third-sys-id> <code-system-id> <org-id>
```

---

## 路径 C：ETL 5 级作用域参数与字段映射函数核查

> **注意防重名**：`basic/getEtlParameters` 因与 `schedule/getEtlParameters` 重名，Restish 命令为 **`get-etl-parameters-1`**；先用 `df-integration --help | grep -i getEtlParameters` 确认路由。另外 `get-parameter-scope` 返回的是数据类型枚举（`VARCHAR`/`INTEGER` 等），**不是**作用域枚举。

```shell
# C1. 分页查机构可见参数全表
printf '%s\n' '{"index":1,"size":50,"searchKey":"","key":{}}' > "$WORK/01-pparam-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-pparam-req.json" "$WORK/01-pparam-res.json" -- df-integration page-etl-parameter <org-id>

# C2. 按精确作用域查参数（paramScope 支持 SYSTEM / GLOBAL / ORG / JOB / TASK；JOB/TASK 级补传 jobId/taskId）
printf '%s\n' '{"orgId":"<org-id>","paramScope":"TASK","jobId":"<job-id>","taskId":"<task-id>"}' > "$WORK/02-gparam-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-gparam-req.json" "$WORK/02-gparam-res.json" -- df-integration get-etl-parameters-1 <org-id>

# C3. 查字段映射内置函数分组（TableOutput mappings[].sourceType="fun" 可用表达式；注意命令名为 list-group）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/03-funcs.json" -- df-integration list-group
```

---

## 路径 D：一键入湖元数据状态核查与异步刷新（仅 `etlType=1`）

```shell
printf '%s\n' '{"jobId":"<lake-job-id>","orgId":"<org-id>","page":1,"pageSize":20}' > "$WORK/01-lake-req.json"

# 1. 查总览：total / metadataReady / canPrepare / canExecute / dispatcherEnabled 及 7 种表状态计数
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-lake-req.json" "$WORK/01-lake-summary.json" -- df-integration summary <org-id>

# 2. 查逐表明细：rows[].{taskId, tableName, status, errorCode, errorMessage, errorDetail, refreshedAt}
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-lake-req.json" "$WORK/02-lake-tables.json" -- df-integration tables <org-id>

# 3. [写操作，需授权] 仅在存在 MISSING/STALE/FAILED 且获准触发时异步刷新（返回 accepted/alreadyProcessing/requiresSave）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-lake-req.json" "$WORK/03-lake-refresh.json" -- df-integration refresh <org-id>
```

刷新提交后，重新执行步骤 1 与步骤 2 轮询确认 `metadataReady` 与各表 `status` 收敛为 `SUCCESS`。
