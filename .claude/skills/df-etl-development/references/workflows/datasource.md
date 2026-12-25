# 流程：新建数据源（连通性测试 → 保存 → 差集回读）

> 适用场景：在获准维护数据源的环境下新建 DF Frame 数据源、验证连通性、落库并查回新生成的 `datasourceId`（含按需删除临时数据源）。<br>
> 会话前提：已取得 `$DF_SESSION`、独立私有目录 `$WORK`；**数据源密码明文须经环境变量传入，严禁写入共享仓库或打印到对话**。

## 前置确认（高风险写操作，任一不明确即暂停）
- 默认**不因缺失数据源擅自新建共享资源**；仅在任务明确要求创建数据源且获得授权时执行。
- 已明确目标 `<org-id>`、数据源名称、数据库类型 `type`（如 `greenplum` / `mssql` / `paimon` / `ssh`）、`ip`、`port`、`dbName`、`username`、密码环境变量（如 `DS_PASSWORD`）、`dbClass`（如 `BUSINESS`）及所属 `clusterId`。
- 每步检查 CLI 退出码为 `0` 且响应 JSON `success === true`。

---

## 步骤 1：查集群并拍“创建前数据源列表基线”

```shell
# 1a. 查可用集群（按需取 clusterId）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/01-clusters-res.json" -- get /portalService/dfDiDatasource/getClusterList

# 1b. [必做] 拍创建前数据源列表基线（save 不返回新 ID，靠前后差集定位；model.name 不生效，拉全量后客户端过滤）
printf '%s\n' '{"pageNum":1,"pageSize":200,"model":{}}' > "$WORK/02-list-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-list-req.json" "$WORK/02-list-before.json" -- post /portalService/dfDiDatasource/list
```

- 记录 `02-list-before.json -> data[]` 中所有已有 `datasourceId`（并确认目标 `name` 未与现有共享源冲突）。

---

## 步骤 2：本地生成前端 AES 密文并组装 `DfDiDatasource`

> **关键坑点**：`testConnection` 与 `save` **不接受明文密码**，也**不接受** `get/{id}` 或 `detail/{id}` 返回的存储密文（WNSM4）；必须使用与登录一致的 AES-256-CBC/PKCS7/Base64 前端密文，直接复用 `df-auth.mjs` 已导出的 `encryptPassword` 在私有文件内生成：

```shell
node --input-type=module -e '
import fs from "node:fs";
import { pathToFileURL } from "node:url";
const { encryptPassword } = await import(pathToFileURL(process.argv[1]));
const pwd = process.env.DS_PASSWORD;
if (!pwd) throw Error("缺少环境变量 DS_PASSWORD");
const dto = {
  datasourceId: null,
  orgId: "<org-id>",
  name: "<数据源名称>",
  type: "<数据库类型如 greenplum>",
  ip: "<host>",
  port: 5432,
  dbName: "<dbName>",
  username: "<username>",
  password: encryptPassword(pwd),
  clusterId: "<cluster-id>",
  dbClass: "BUSINESS",
  serviceType: "serviceName",
  isDel: 0,
  isEnable: 0,
  remark: "<备注>"
};
fs.writeFileSync(process.argv[2], JSON.stringify(dto, null, 2) + "\n", { mode: 0o600 });
' "$DF_API_DIR/scripts/df-auth.mjs" "$WORK/03-ds-req.json"
```

> 按数据库类型补齐特有字段（如 `pdbName`、`schemas`、`schemaJson`、`sysId`、`firmId`、`confirmDuplicate` 等，参照 `df-api-service/references/openapi/frame-swagger.json` 的 `DfDiDatasource`）。

---

## 步骤 3：连通性测试（会实际连接目标库）

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-ds-req.json" "$WORK/04-test-res.json" -- post /portalService/dfDiDatasource/testConnection
```

- 必须确认 `success === true` 方可继续保存；测试失败时排查网络、凭据或类型参数，**不得跳过测试直接盲存**。

---

## 步骤 4：单次保存数据源

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-ds-req.json" "$WORK/05-save-res.json" -- post /portalService/dfDiDatasource/save
```

- **若超时或结果不明：严禁自动重发**，直接执行步骤 5 查列表确认是否已入库。

---

## 步骤 5：前后差集定位新 ID 并回读详情

```shell
# 5a. 重新拉取列表，与 02-list-before.json 做差集并按 name 精确匹配，拿到新 <new-ds-id>
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-list-req.json" "$WORK/06-list-after.json" -- post /portalService/dfDiDatasource/list

# 5b. 用新 ID 回读完整详情（注意响应内 password 为存储密文，按敏感信息保护）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/07-get-res.json" -- get /portalService/dfDiDatasource/get/<new-ds-id>
```

- **验收标准**：`07-get-res.json -> data` 中的 `datasourceId`、`orgId`、`name`、`type`、`ip`、`port`、`dbName`、`clusterId` 与预期一致。

### 清理临时测试数据源（高危不可逆）
```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/08-del-res.json" -- post /portalService/dfDiDatasource/delete/<new-ds-id>
```
删除后再调 `list` 确认记录已不在列表中（仅删除已明确核实且无关联业务的临时数据源）。
