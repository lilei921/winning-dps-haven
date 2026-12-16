# 认证与会话

Server 原生契约可发现以下认证操作；是否为实际部署的前端认证路径、参数使用方式及 Token 机制须以真实证据确定。

| Method | Swagger Path | 用途 |
| --- | --- | --- |
| GET | /api/v1/auth/password-key | 获取登录密码相关 Key |
| POST | /api/v1/auth/login | 登录 |
| POST | /api/v1/auth/loginRsa | RSA 登录入口 |
| POST | /api/v1/auth/loginUnencrypted | 另一登录入口 |
| GET | /api/v1/auth/getUserOrgList | 获取用户机构列表 |
| POST | /api/v1/auth/switchOrg | 切换机构 |
| GET | /api/v1/auth/getUserByToken | 获取当前用户 |
| POST | /api/v1/auth/logout | 注销 |

LoginBody、UserSwitchOrg 见 Server 契约。按实际前端、产品源码或可信实测确认应使用的登录流程、加密及认证头，不尝试较弱或未经授权的入口。页面读取已观察到 getUserByToken，但现有采集不包含独立认证证据。

任务会话建立步骤：

1. 从任务获取环境、身份、目标机构和授权；确认真实认证路由、凭据注入方式。
2. 依据已核实的认证方法取得当前任务会话，核实实际用户和机构；需要切换时按真实产品语义操作。
3. 分别验证 Metric 和 Server 的最小授权读取能力；只有证据确认共享认证时才复用同一 Token。
4. 认证材料仅置于获准私有 Profile，切换环境、身份、机构重新建立会话；任务完成清理不需要的本地材料。只有明确需要并确认远端会话归属时才调用真实注销接口，不影响其他任务会话。

现阶段没有已验证的 BI 专用登录 helper。条件不足时保留离线契约发现能力，不猜测真实路由、加密、Header 或 Token 前缀。
