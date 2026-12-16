# Restish 调用方法

## 准备与发现

候选 Runtime 为官方 Restish 2.3.0。使用当前实际安装目录 `<skill-dir>`，将 [配置模板](../assets/config.example.json) 复制至任务私有位置或 Skill 私有 `assets/config.json`，替换为本机绝对契约路径。模板仅用于离线命令发现，目标为不可用的本地占位地址，不填真实凭据。

~~~shell
restish --rsh-config "<discovery-config>" --rsh-profile task bi-metric --help
restish --rsh-config "<discovery-config>" --rsh-profile task bi-server --help
restish --rsh-config "<discovery-config>" --rsh-profile task bi-metric <operation> --help
~~~

两份 OpenAPI 独立注册；生成命令、参数、实际行为以目标 Runtime Help 和可信契约为准。当前仍需真实 Restish 验证 Help，不能直接把 operationId 当作命令名。

## 真实调用

- 由任务提供实际授权 origin、与部署匹配的可信对外契约或已核实的明确网关路径、身份、机构及私有文件目录。网络出站条件仅允许授权目标 origin（包括重定向目标）；未确认时不携带认证材料发送请求。
- 内置 Swagger 派生文件只供发现。实际浏览器采集使用 `/prod-api/`；原始契约为 `/api/v1/`。按接口逐项核实路由，不全量替换前缀或假定两个服务网关相同。
- 确认 [认证与会话](authentication.md) 后使用独立的实际任务 Profile；与部署匹配的对外契约可生成命令。只有原生路径已确定时可使用 Restish 原生 HTTP Method。
- 实际任务的 Restish 配置采用 `apis.<service>.base_url`、绝对 `spec_files`（使用已核实对外契约时）及 `profiles.task.base_url`，仅在受保护的 Profile 中填写核实后的认证/机构 Header（`profiles.task.headers`）。原生 HTTP 使用独立网关配置，避免两服务相同 origin 时选错认证；公开认证请求不携带已有 Token。清理可能覆盖任务配置的 RSH 环境变量。

以下为待 POC 核实的原生命令形态，以 Bash 字节重定向为例（Windows 可用 cmd.exe；不要使用可能重编码的文本管道）。

~~~shell
restish --rsh-config "<task-config>" --rsh-profile task bi-metric <verified-operation> --rsh-retry 0 --rsh-no-cache --rsh-no-paginate < request.json > response.json 2> response.stderr
restish --rsh-config "<task-config>" --rsh-profile task get "<verified-origin-and-path>" --rsh-retry 0 --rsh-no-cache --rsh-no-paginate > response.json 2> response.stderr
~~~

输出使用不存在的私有文件，按实际需要设置超时；先核实真实 Restish 的响应字节、stdin、媒体类型和退出码。不使用自动认证重放，不使用未知路由或服务端提供的可执行 helper。原生文件上传按实际 multipart 字段/参数；下载保留原始字节，不进行格式转换。业务响应、状态、所需原始错误按任务留存。

### 精度与未知结果

保留真实字符串 ID；如果存在超出安全整数范围的裸数字或精确小数，先验证选定传输方法的输入与输出无损；未验证时不执行可能损坏数据的写入。原生请求文件优先通过已验证的字节传输，不擅自修正类型。HTTP 200 不等于业务成功；401、超时等结果未知时先核实实际状态，再按授权决定是否重新认证和执行。
