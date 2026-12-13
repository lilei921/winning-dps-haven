---
name: df-api-service
description: 依据 DF 原生 API 契约完成认证、查询、修改、执行及结果获取，适用于 DF 研发、资产采集、部署应用、运行诊断和接口测试。
---

# DF API Service

## 职责

在当前任务授权范围内调用 DF 原生 API，取得可信的原生响应。业务语义、操作对象、调用顺序及专业验收由调用方决定。

## 运行准备

使用 Node.js 18+。内部资源路径相对于当前 Skill 安装目录。

使用任务提供的 DF 网关、用户、机构及凭据配置；默认读取 `assets/config.json`，模板见 [config.example.json](assets/config.example.json)，也可通过 `--config` 指定任务专用配置。并行任务使用独立配置；不自行选择或切换环境。

## 执行方法

1. 按任务读取 [接口知识及契约](references/README.md)，核实目标版本、实际网关路径、参数、认证及接口副作用。
2. 按需查询机构或登录；普通 DF 请求由执行脚本管理认证上下文。
3. 按原生契约准备请求，参考 [GET 示例](assets/request.get.example.json)、[POST 示例](assets/request.post.example.json) 和 [请求与响应](references/request.md)。
4. 执行请求，保存所需响应和错误信息；任务结束后清理本地认证缓存。

将下列 `<skill-dir>` 替换为当前 Skill 安装目录的绝对路径。

~~~shell
node "<skill-dir>/scripts/df-api.mjs" hospitals
node "<skill-dir>/scripts/df-api.mjs" login
node "<skill-dir>/scripts/df-api.mjs" request --request request.json --output response.json
node "<skill-dir>/scripts/df-api.mjs" logout
~~~

写入、删除、执行及副作用不明的请求声明 `effect: write` 并显式传入 `--allow-write`。操作授权不由该参数授予；HTTP Method 本身不能判断副作用。

## 结果

区分 HTTP 结果、DF 业务结果与异步任务终态，按实际接口契约判断。保留原生响应、DTO 字段及类型；所需回读、运行实例关联、业务验证与交付由专业调用方负责。

## 边界

- 仅在已授权的环境、机构、对象和操作范围内执行，不猜测接口路由或业务数据。
- 不自动重试写入、删除、执行；结果未知时先核实实际状态。
- 使用无损方式处理原生 DTO，不擅自改变 ID 类型。
- 实际配置、Token 及请求响应可能含敏感信息，仅按授权保存，不提交共享 Git 或打包分发。
