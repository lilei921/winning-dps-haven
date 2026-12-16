---
name: bi-api-service
description: 基于 BI Metric、Server 原生契约和 Restish 调用 BI API，适用于认证、指标与口径、加工、模型、计算、画布、组件、页面及文件传输。
---

# BI API Service

## 职责

依据可信 BI 原生 API 契约执行请求并取得原生结果。调用方决定专业语义、目标对象、调用顺序、授权范围及验收。

## 执行方法

1. 使用任务已准备的环境、机构、身份、授权范围和可信契约；按 [Restish 调用方法](references/restish.md) 准备任务会话。独立使用不依赖 Haven Workspace。
2. 按 [认证与会话](references/authentication.md) 建立并核实登录态；认证过程未核实或缺必要输入时，仅阻塞对应真实请求。
3. 根据 [功能域接口与契约](references/operations.md) 确定 Metric / Server、Method、Path、参数及实际副作用；使用 Restish 原生 Help 发现命令。
4. 对已确认对外路由使用 Restish 原生调用，保存所需原生响应、CLI 状态和错误。内置契约仅用于发现，不直接连接真实环境。
5. 区分 HTTP/CLI、BI 业务结果及异步终态；专业验证、配置回读与运行实例关联由调用方负责。按任务生命周期保管或清理认证材料。

## 边界

- 写入、删除、计算执行及副作用未知的操作须有实际授权；Method 不能作为副作用依据。结果未知先回查，不自动重发。
- 保留原生 DTO、ID、字段类型及文件字节；精确数字、上传下载按实际传输证据核实。
- 使用获准私有配置和过程文件；不提交凭据、敏感响应及实际环境配置。
