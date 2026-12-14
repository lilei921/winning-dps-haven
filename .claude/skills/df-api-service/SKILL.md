---
name: df-api-service
description: 通过 Restish 依据 DF 原生 API 契约完成机构查询、认证、查询、修改、执行、文件传输及结果获取；适用于 DF 研发、资产采集、部署应用、运行诊断和接口测试。
---

# DF API Service

## 职责

以 Restish 为唯一 API 执行引擎，依据 DF 原生契约取得可信结果。业务语义、操作对象、顺序及验收由调用方决定。

## 运行准备

安装官方 Restish 2.3.0 与 Node.js 18+。使用任务提供的网关、用户、机构、契约、授权范围和凭据。默认读取 `assets/config.json`，参见 [配置模板](assets/config.example.json)，可用 `--config` 指定任务专用配置。各任务使用独立会话。真实调用前确认私有目录权限及仅允许目标 origin 的网络环境（Restish 会跟随重定向）；不满足则阻塞，不向其他地址传递凭据。

## 执行方法

1. 按任务读取 [接口知识及契约](references/README.md)，核对实际路由、操作参数、版本及副作用。
2. 使用认证 helper 查询机构、登录，取得本次任务的 Restish 配置路径。
3. 通过 Restish 原生 Help 发现 Integration 命令与参数；按原生契约准备请求。Frame Swagger 与实际路由存在差异时使用 Restish 原生 HTTP 命令及已确认网关路径。
4. 使用 [Restish 调用方法](references/restish.md) 执行原生命令，保存响应、错误及必要证据；任务结束清理本地会话。

~~~shell
node "<skill-dir>/scripts/df-auth.mjs" hospitals
node "<skill-dir>/scripts/df-auth.mjs" login
restish --rsh-config "<session>" --rsh-profile task df-integration --help
node "<skill-dir>/scripts/df-call.mjs" "<session>" read page-request.json response.json -- df-integration page-etl-job <org-id>
node "<skill-dir>/scripts/df-auth.mjs" logout "<session>"
~~~

`<skill-dir>` 为当前安装目录绝对路径；`<session>` 为登录命令输出的 restish.json 绝对路径。`df-call.mjs` 仅连接文件描述符、绑定本次会话及安全调用参数，命令和业务参数由 Restish 解释。按实际副作用声明 `read` / `write`，写入、删除、执行及副作用不明的操作须已获任务授权。

## 结果与边界

- 区分 CLI/HTTP 结果、DF 业务结果与异步终态。回读、运行实例关联、业务验证与交付由专业调用方负责。
- 保留原生 DTO 与响应；字符串 ID 保持字符串。含裸长整数或高精度小数、文件媒体类型的场景须确认实际传输无损，否则阻塞，不擅自转换。
- 不自动重试、分页、重放写入或执行；401、超时或结果未知时先核实状态，重新认证不等于重新执行。
- 仅在任务授权的环境、机构和对象范围执行，不猜测路由；服务端权限是最终边界。
- 未验收的能力不宣称已通过；无可用 Restish 或目标契约不兼容时明确 BLOCKED。
- 实际配置、Token、请求及响应按授权存放在私有目录，不提交共享 Git 或打包分发。
