# 数据源管理

已实测网关路径前缀：`/portalService/dfDiDatasource/`。通过 `node "<skill-dir>/scripts/df-call.mjs" "<session>" <body-file|-> <response-file> -- <Restish 命令>` 执行（无请求体传 `-`）。

DF Frame Swagger 2.0 的 DfDiDatasource 与 PageParams 模型见 [frame Swagger](openapi/frame-swagger.json)。实测网关使用 portalService 路径；不能直接把 Swagger /api/v1 路径当网关路径。

| Method | Path | Restish 命令 | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|---|
| POST | list | `post /portalService/dfDiDatasource/list` | read | Body PageParams：pageNum、pageSize、model（含 name） | data 数组，count 样本为字符串；model.name 样本未生效，客户端精确筛选 | df-di-datasource |
| GET | getClusterList | `get /portalService/dfDiDatasource/getClusterList` | read | 无 Body（传 `-`） | data 集群数组，含 clusterId、name、restAddress、restPort、orgId 等 | df-di-datasource |
| GET | get/{id} | `get /portalService/dfDiDatasource/get/<id>` | read | Path 数据源 ID，无 Body（传 `-`） | data DfDiDatasource；密码为存储密文，不是可复用前端密文 | df-di-datasource |
| GET | get/original/{id} | `get /portalService/dfDiDatasource/get/original/<id>` | read | Path 数据源 ID，无 Body（传 `-`） | 本次仍为存储密文，未得到明文 | df-di-datasource |
| GET | detail/{id} | `get /portalService/dfDiDatasource/detail/<id>` | read | Path 数据源 ID，无 Body（传 `-`） | data 数据源详情，密文与其他详情接口不同 | df-di-datasource |
| POST | testConnection | `post /portalService/dfDiDatasource/testConnection` | write | 完整 DfDiDatasource，新建样本 datasourceId=null，前端加密 password | data 连接成功提示；明文、详情密文样本失败；会连接目标数据库 | df-di-datasource |
| POST | save | `post /portalService/dfDiDatasource/save` | write | 完整 DfDiDatasource；新建样本使用已验证的 testConnection 请求 | 成功提示不返回新 ID，按 list 前后差异及名称确认，再 get 回查 | df-di-datasource |
| POST | delete/{ids} | `post /portalService/dfDiDatasource/delete/<ids>` | write | Path 已核实数据源 ID；无 Body（传 `-`） | 临时测试记录删除成功且列表不再返回；未验证多 ID、关联作业、物理删除 | df-di-datasource |

## 密码与原生模型

字段包括 datasourceId、orgId、type、ip、port、dbName、name、username、password、clusterId、dbClass、schemaJson、schemas。testConnection/save 已验证需前端 AES-256-CBC、PKCS7、Base64 格式。算法与 scripts/df-auth.mjs 登录实现一致；Restish 不会自动加密业务 Body 中任意 password 字段，调用方需在本地依契约准备，不写入共享文件。详情返回的 WNSM4 密文不能直接使用。confirmDuplicate=true 是测试条件，不是已证明的通用必填值。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
