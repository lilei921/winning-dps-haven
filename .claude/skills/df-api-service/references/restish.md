# Restish 调用方法（阶段一验证入口）

仅用于已授权 DEV 只读验证。需要 Node.js 18+、官方 Restish 2.3.0、可信 DF 网关和当前机构账号。执行前由任务启动方确认该账号的服务端只读权限、OS 私有目录权限及目标网关的直接访问路径。当前 Restish 会跟随重定向；未验证 307/308 正文及机构 Header 转发前，真实验证必须在仅允许目标 origin 的网络执行环境中进行，不具备条件则不调用真实 DF。不将本入口作为生产或写入授权。

## 认证

配置 Skill 自身 assets/config.json：baseUrl、userId、字符串 orgId、passwordEnv。密码从指定环境变量读取。默认从随 Skill 分发的 Integration 2026-12-11 契约生成四个已验证只读操作的临时投影；仅适用于已核实兼容的 DEV。Frame 使用已实测的两项认证契约。可选 integrationSpec 指向预先审查的同版本 OpenAPI 3.0.x JSON（相对于配置文件或绝对路径），须明确实际 /dataintegration server 和对应 operationId；不猜测其他路由。临时投影不作为产品正式契约。

~~~sh
node "<skill-dir>/scripts/df-auth.mjs" login
node "<skill-dir>/scripts/df-auth.mjs" login --config /absolute/path/task-config.json
~~~

任选其一。成功时 stdout 仅返回本任务临时 Restish 配置绝对路径，记为 CFG。helper 经 Restish 查询机构并唯一匹配 orgId，完成登录，仅向 Integration 注入 Token 和机构 Header。失败不自动重试，输出不含凭据。Frame 其他受保护操作在本阶段不支持。

## 发现、调用及结果

~~~sh
restish --rsh-config "$CFG" --rsh-profile task df-integration --help
node "<skill-dir>/scripts/df-read.mjs" "$CFG" page-etl-job page-request.json response.json
~~~

第二条为阶段一正式验证入口，仅允许 page-etl-job、get-job-detail、get-task-details、get-task-detail；page-etl-job 的 orgId Query 来自会话。其余业务操作仍由已具备的当前 Skill 路径承担，不自动回退。入口不接受任意 Restish flags，服务端权限仍是最终边界；直接调用 Restish 不受该入口保护。

请求 JSON 经 stdin 文件描述符传入 Restish，输出及 stderr 保存原始字节（response.json、response.json.stderr），均须位于获准私有目录且不存在同名文件。调用时禁用重试、缓存和自动分页。该方式避免 PowerShell 5.1 文本转码及 A06 已知 @file 长整数损失；A06 仅验证合成长整数，不承诺所有高精度小数或真实 DTO 已通过回归。CLI 退出码不等同于业务 success；按 DF 原生响应判断。异步终态与业务数据验收由专业调用方负责。

## 结束会话

~~~sh
node "<skill-dir>/scripts/df-auth.mjs" logout "$CFG"
~~~

仅清理本地临时会话，不撤销服务端 Token。异常中断后清理私有临时目录；不提交 Token、密文及原始敏感响应。Windows ACL 和实际网关、认证异常、字节传输均需验收。

## 验证

~~~sh
node --test "<skill-dir>/scripts/df-auth.test.mjs"
node --test "<skill-dir>/scripts/df-restish.integration.test.mjs"
~~~

函数级测试使用合成数据及替换的 Restish 子进程，不证明真实 Restish HTTP 行为。独立集成测试使用实际 Restish 和本地 Mock，检查原生路由、Header、只读限制和长整数/响应传输；未安装指定版本会明确 SKIP，不能视为通过。正式接入须使用官方版本完成本地 Mock（含 307/308、401、超时、两环境、原始字节及禁止写入），再使用获准 DEV 实际回归。产品正式契约、Frame 受保护 API、真实写入及文件导入导出另行按场景验收。
