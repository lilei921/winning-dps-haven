# 认证与机构

下表列出完整网关路径。

普通业务请求由 Restish 的本次任务 Profile 复用当前 DF Token。认证头为 Authorization: datafactory@<token>；机构头为 Accept-system-org: <orgId>。登录和登录前机构查询使用对应专用命令。

| Method | Path | 调用命令 | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|---|
| POST | /portalService/portal/login/getHospitalInfo | `node "<skill-dir>/scripts/df-auth.mjs" hospitals` | read | Body 为 userId 对象，无认证头 | data 数组，dataId 为机构 ID、dataName 为名称；未知用户返回空数组，空对象曾返回机构，无正文失败，GET 不支持 | get-hospital-info |
| POST | /portalService/portal/login/userLogin | `node "<skill-dir>/scripts/df-auth.mjs" login` | write | Body 含 userId、orgId、前端 AES-256-CBC PKCS7 Base64 密文 password；脚本 login 负责加密 | data.portal_accessToken 为 JWT，实测约 24 小时；明文或错误密文失败，orgId 缺省曾成功，但业务调用仍需机构上下文 | user-login |

机构与业务组织 ID 应取自当前环境，不能使用历史样本值。Token 的 exp 是秒级时间戳；created 在样本中为毫秒级。机构查询结果不能单独证明当前用户在各机构的业务操作权限。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
