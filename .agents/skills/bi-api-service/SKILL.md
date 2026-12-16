---
name: bi-api-service
description: 基于 BI Metric、Server 原生契约和 Restish 发现及执行 BI API，适用于认证、指标、口径、加工、模型、计算、画布、组件、页面及文件传输。
---

# BI API Service

## 职责

提供 BI 原生 API 的契约发现、认证、会话与调用方法。调用方决定专业语义、目标对象、操作范围及验收；Restish 执行请求并取得原生结果。独立使用不依赖 Haven Workspace。

## 执行方法

1. 按需读取 [功能域与契约](references/operations.md)，确定目标服务、Method、Path、参数及实际副作用。离线发现无需登录。
2. 真实调用使用任务提供的环境、身份、机构、授权及可信接口证据；仅为当前操作建立或复用 [认证会话](references/authentication.md)。
3. 按 [Restish 调用方法](references/restish.md) 选择已核实的对外契约命令或原生 HTTP 命令，执行授权请求并留存原生结果。
4. 返回 CLI/HTTP 状态、BI 业务响应及适用的异步标识或状态，不将提交成功等同于执行完成。配置回读、运行实例关联及专业验收由调用方按任务需要完成。

缺少必要条件或副作用无法确认时，仅阻塞受影响的操作。敏感材料与原生传输遵循上述调用及会话方法。
