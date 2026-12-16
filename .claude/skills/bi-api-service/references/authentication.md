# 认证与会话

Server 契约中的认证入口包括：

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

LoginBody、UserSwitchOrg 见 Server 契约。实际认证路由、加密、Header、Token 格式及登录流程以匹配部署的前端、产品源码或可信实测为依据，不猜测或改用未经授权的认证入口。

## 任务会话

1. 离线发现、公开接口不要求业务登录态；需要认证时使用任务指定环境、身份、机构及授权。
2. 复用有效且已核实匹配任务范围的会话；必要时按真实产品机制登录或切换机构，并核实实际身份与机构。
3. 仅核实本次任务所需服务的授权访问。跨服务任务按实际需要核实各服务，确认认证兼容后才复用 Token。
4. 认证材料存放在获准私有 Profile；公开认证请求不携带已有 Token。环境、身份或机构变化时重新建立或核实认证上下文。任务结束清理不再需要的本地认证材料；真实注销仅在有需要且确认会话归属时执行。

缺少认证依据或必要输入时，仅阻塞相应的受保护请求。不提交真实配置、凭据或认证材料至共享 Git。
