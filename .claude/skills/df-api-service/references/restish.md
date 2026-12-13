# Restish 调用方法（阶段一验证入口）

适用于已授权的 DEV 验证任务，尚未作为默认执行路径。依赖 Node.js 18+、官方 Restish 2.3.0、已准备且审查过的本地 OpenAPI 3.x JSON、已授权的 DF 网关、机构及用户。目标网关必须为直接访问入口，不发生未授权跳转；生产及跨环境安全尚待验收。Windows 运行机须确认 OS 临时目录及文件 ACL 仅授权用户可读；Unix 使用私有临时目录和 0600 文件。禁止共享临时会话配置。

## 认证

在 Skill 自身 assets/config.json 中维护 baseUrl、userId、字符串 orgId、passwordEnv、frameSpec 和 integrationSpec。契约路径相对于配置文件解析，也可指定绝对路径。任务启动前将密码注入指定环境变量。不得使用远程未审查契约或将实际密码写入配置。Frame 必须包含已确认的 getHospitalInfo / userLogin 路由；产品契约尚未提供时，使用已验证的 DEV PoC 契约文件（由任务启动前准备，不依赖仓库根目录）。Integration 契约必须与当前部署及网关一致。

~~~sh
node "<skill-dir>/scripts/df-auth.mjs" login
node "<skill-dir>/scripts/df-auth.mjs" login --config /absolute/path/task-config.json
~~~

任选其一，成功时 stdout 仅返回本任务临时 Restish 配置绝对路径。将其记为 CFG。helper 调用机构查询和登录各一次，唯一匹配 orgId，验证业务 success，且只向 Integration 的 task Profile 注入 Token 和机构 Header。Frame 其他受保护接口未在阶段一配置认证。登录失败不生成可用会话；不自动重试。认证错误输出不包含原始报文或密钥。

## API 调用

在获准操作范围内使用原生命令。以下为 Bash 示例；Windows 须使用字节安全的调用方式。清除可能覆盖行为的 RSH_* 环境变量，使用可信 Restish 安装；禁止额外覆盖认证、目标地址、重试或输出选项。

~~~sh
restish --rsh-config "$CFG" --rsh-profile task df-integration --help
restish --rsh-config "$CFG" --rsh-profile task df-integration page-etl-job --help
restish --rsh-config "$CFG" --rsh-profile task df-integration page-etl-job "$ORG" @./page-request.json --rsh-retry 0 --rsh-no-cache --rsh-timeout 30s > response.json
~~~

以实际 Help 为准；ORG 必须与任务配置一致。相对 @./ 文件路径基于当前工作目录，不使用 Windows 盘符绝对 @file。复杂 DTO 保持原生 JSON；已验证的 String ID 可走文件方式，涉及裸 int64 或精确小数时先验证 stdin 等路径是否无损。原始响应禁止 filter、-o 或 collection；stderr 独立保存，PowerShell 5.1 不使用文本重定向保存原始字节。

CLI 退出 0 不代表业务成功，按原生响应判断；写入、执行及未知副作用接口不得在没有明确授权时调用。失败或超时后先核实实际状态，不自动重复提交。正式切换前仍需验证确定性操作范围保护、真实认证异常及重定向、文件传输和环境隔离；不把本阶段说明作为生产写入授权。异步运行实例与终态由专业调用方负责。

## 结束会话

~~~sh
node "<skill-dir>/scripts/df-auth.mjs" logout "$CFG"
~~~

仅删除本地临时配置，不代表服务端撤销 Token。任务异常中断时按私有目录管理要求清理残留会话；不提交 Token、密文、原始敏感响应。

## 测试

~~~sh
node --test "<skill-dir>/scripts/df-auth.test.mjs"
~~~

测试使用合成配置和替换的 Restish 子进程调用函数，不发送真实 HTTP 请求；真实 Restish / DF 兼容性需单独回归。
