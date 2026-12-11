# 数据源维护：dfDiDatasource

## 实测范围与结果

依据 [Frame OpenAPI 接口索引](../../frame-openapi/api-index.md) 中 `/api/v1/dfDiDatasource/*` 的 8 个操作逐项实测。页面经 `portalService` 网关调用时，实际路径去掉 `/api/v1` 前缀。

- 环境：`http://172.17.1.96:8888`；机构：`2604-winex`，`accept-system-org=490029647110144`。
- 实测时间：2026-12-11（UTC+8）；参考数据源：`HDW_greenplum`，ID `331555549422239744`。
- 新建测试数据源：`AI_API_TEST_greenplum_20261211`，保存后 ID 为 `538293710112210945`。
- 8 个接口均取得 HTTP 200、`success=true` 的成功响应。测试记录已删除并回查不存在；参考数据源未执行保存或删除。
- 报文中的数据库密码、可能含凭据的备注均已脱敏；`<已脱敏>` 不是可直接调用的密码值。

| Swagger 操作 | 网关实际方法与路径 | 本次结果 | 主要报文 |
|---|---|---|---|
| 分页查询 | `POST /portalService/dfDiDatasource/list` | 成功，返回 12 条 | [请求](list-request.json)、[响应](list-response.json) |
| 获取集群列表 | `GET /portalService/dfDiDatasource/getClusterList` | 成功，返回 5 个集群 | [响应](cluster-list-response.json) |
| 获取单个信息 | `GET /portalService/dfDiDatasource/get/{id}` | 成功 | [响应](get-reference-response.json) |
| 获取单个信息（不隐藏密码） | `GET /portalService/dfDiDatasource/get/original/{id}` | 成功，但本次仍未返回明文密码 | [响应](get-original-reference-response.json) |
| 获取单个详情（带加密密码） | `GET /portalService/dfDiDatasource/detail/{id}` | 成功，返回另一种加密密码 | [响应](detail-reference-response.json) |
| 测试数据源连通性 | `POST /portalService/dfDiDatasource/testConnection` | 成功，`data="连接成功!"` | [请求](test-connection-frontend-request.json)、[响应](test-connection-frontend-response.json) |
| 保存 | `POST /portalService/dfDiDatasource/save` | 成功创建，`data="成功！"` | [请求](save-request.json)、[响应](save-response.json) |
| 删除 | `POST /portalService/dfDiDatasource/delete/{ids}` | 成功删除测试记录，`data="成功！"` | [响应](delete-response.json)、[删除后回查](list-after-delete-response.json) |

## 请求头与通用调用

| 请求头 | 本次值 |
|---|---|
| `Content-Type` | `application/json`；POST JSON 请求使用 |
| `Accept` | `application/json` |
| `accept-system-org` | `490029647110144` |
| `authorization` | `datafactory@<token>`，真实值不写入仓库 |

先在当前终端设置 `DF_AUTHORIZATION`，再在本目录运行：

```powershell
# 查询数据源列表；真实认证值仅通过当前终端环境变量传入。
curl.exe -X POST 'http://172.17.1.96:8888/portalService/dfDiDatasource/list' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@list-request.json'
```

所有成功响应均为统一信封：`success=true`、`errorDetail=null`，业务结果位于 `data`；`appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` 本次均为 `null`，`blockInWarn=false`。HTTP 200 仍须结合 `success` 判断，失败样本也可能返回 HTTP 200。

## 调用顺序

```text
list：定位参考数据源及 datasourceId
    ↓
get / get/original / detail：取得完整配置，观察不同密码字段
    ↓ 使用真实数据库密码生成前端 AES 密文
testConnection：验证临时完整配置，datasourceId=null
    ↓ 同一请求体
save：创建临时数据源，响应不含新 ID
    ↓
list + get：按测试名称找到新 ID 并回查
    ↓
delete/{id}：仅删除刚创建的测试记录
    ↓
list：确认测试 ID 和名称均不存在
```

## 1. 分页查询：list

请求模型为 `PageParams<DfDiDatasource>`，本次使用 `pageNum=1`、`pageSize=100`，并在 `model.name` 中传入 `HDW_greenplum`。响应 `data` 是数组，`count` 是字符串 `"12"`，不是独立的分页对象。

**本次 `model.name` 未产生筛选效果**：请求只写一个名称，响应却包含当前机构全部 12 条数据源。保存后的同类请求返回 13 条，删除后回到 12 条。因此本次回查在客户端按 `name` 精确匹配，不能依赖服务端按 `model.name` 过滤；其他查询字段及 `queryParams` 未验证。

数据源主要字段包括 `datasourceId`、`orgId`、`type`、`ip`、`port`、`dbName`、`name`、`username`、`password`、`clusterId`、`dbClass`、`schemaJson` 和 `schemas`。完整定义见 [DfDiDatasource 模型](../../frame-openapi/models/D.md#schema-a7166501e64c)。

## 2. 集群列表：getClusterList

GET 无请求体，成功返回 5 项：`VIP集群`、`采集集群`、`计算集群137`、`GP数仓集群`、`172.17.1.218`。记录包含 `clusterId`、`name`、`restAddress`、`restPort`、`label`、`orgId`、`isDefault` 等字段，完整数据见[响应](cluster-list-response.json)。

参考数据源使用的是 `clusterId="1"`（`采集集群`）。列表结果不单独证明集群节点当前可用。

## 3. 三种详情：get、get/original、detail

三个 GET 均使用参考数据源 ID `331555549422239744`，无请求体：

```text
GET /portalService/dfDiDatasource/get/331555549422239744
GET /portalService/dfDiDatasource/get/original/331555549422239744
GET /portalService/dfDiDatasource/detail/331555549422239744
```

本次除 `password` 外，三个响应的 `data` 字段和值相同：

| 接口 | 本次原始密码表现（文档中已脱敏） |
|---|---|
| `get/{id}` | `<WNSM4>` 开头，总长 31 字符 |
| `get/original/{id}` | `<WNSM4>` 开头，总长 31 字符；与 `get` 的密文值不同 |
| `detail/{id}` | `<WNSM4>` 开头，总长 243 字符；与前两者均不同 |

因此，虽然 Swagger 将 `get/original` 描述为“不隐藏密码”，**本次它没有返回可直接用于数据库连接的明文密码**。三个接口的密文差异及其可解密性未继续验证，不应把详情中的 `<WNSM4>` 值直接作为 `testConnection` 或 `save` 的入参。

## 4. 连通性测试：testConnection

请求体是完整 `DfDiDatasource` 对象。新增时按 Swagger 描述设置 `datasourceId=null`；本次复制参考数据源的 Greenplum 连接配置，改用独立测试名称和备注，并设置 `confirmDuplicate=true`。

### 密码格式

成功请求的数据库密码采用 DataFactory 前端格式：

- AES-256-CBC，PKCS7 填充，输出 Base64。
- 密钥和 IV 与现有 `frontend_encrypt_password` 实现一致，见 `00-docs/references/skills/6-df-job-auto-config/scripts/df_job_client.py`。
- 将真实明文密码加密后的 Base64 放入 `password`；仓库样本中的 `<已脱敏>` 必须先替换，不能直接调用。

成功响应为 `data="连接成功!"`，见[请求](test-connection-frontend-request.json)和[响应](test-connection-frontend-response.json)。

### 密码格式失败对照

| `password` 输入 | 本次结果 | 报文 |
|---|---|---|
| 详情接口返回的 `<WNSM4>` 存储密文 | HTTP 200，`success=false`，根因 `AESUtils.decryptPass` 报“密码错误” | [请求](test-connection-request.json)、[响应](test-connection-response.json) |
| 数据库明文密码 | HTTP 200，`success=false`，同一解密位置报“密码错误” | [请求](test-connection-plain-request.json)、[响应](test-connection-plain-response.json) |
| 前端 AES-256-CBC Base64 密文 | HTTP 200，`success=true`，`连接成功!` | [请求](test-connection-frontend-request.json)、[响应](test-connection-frontend-response.json) |

失败响应包含服务端堆栈，仅用于定位本次错误，不代表其他错误均有相同根因。

## 5. 保存：save

本次将连通性测试成功的同一请求体提交给 `save`，HTTP 200、`success=true`，`data="成功！"`，见[请求](save-request.json)和[响应](save-response.json)。

`save` 响应**不返回新数据源 ID**。随后调用 `list`，在全部 13 条记录中按测试名称找到唯一一项，取得 ID `538293710112210945`；再通过 `get/{id}` 回查成功：

- [保存后列表请求](list-after-save-request.json)、[保存后列表响应](list-after-save-response.json)
- [新建记录摘录](save-created-item.json)、[新建记录详情](get-created-response.json)

本次只验证了新增，未验证更新已有数据源、停用、重复名称、重复连接配置的提示与确认流程。`confirmDuplicate=true` 是本次请求条件，不能据此推断所有保存都必须传该值。

## 6. 删除：delete/{ids}

```text
POST /portalService/dfDiDatasource/delete/538293710112210945
```

无请求体。删除前已从保存后列表核验目标 ID、测试名称和机构 ID，确保目标仅为本次新建记录。响应 HTTP 200、`success=true`、`data="成功！"`，见[响应](delete-response.json)。

删除后再次调用 `list`，返回 12 条，目标 ID 和测试名称均不存在，见[回查请求](list-after-delete-request.json)和[回查响应](list-after-delete-response.json)。该结果证明列表中已不可见；未检查数据库底层是否物理删除，也未验证逗号分隔多 ID、重复删除、跨机构删除或已被作业引用的数据源。

## 样本边界

仅覆盖一个环境、一个机构、一个 Greenplum 连接和单次新增—删除流程。未验证其他数据库类型、分页边界、更新、错误认证、权限不足、并发操作和关联作业约束。参考数据源的密码和备注不进入仓库；文档中的配置只适用于本次测试环境。
