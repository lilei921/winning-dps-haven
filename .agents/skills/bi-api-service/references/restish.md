# Restish 调用方法

## 离线发现

使用官方 Restish 2.3.0；具体命令、参数以该版本原生 Help 为准。将 [配置模板](../assets/config.example.json) 复制至任务私有位置或 Skill 私有 `assets/config.json`，将契约路径替换为实际 Skill 安装目录下的绝对路径。该模板仅用于离线发现，保留非真实目标占位地址，不填真实凭据。

~~~shell
restish --rsh-config "<discovery-config>" --rsh-profile task bi-metric --help
restish --rsh-config "<discovery-config>" --rsh-profile task bi-server --help
restish --rsh-config "<discovery-config>" --rsh-profile task bi-metric <operation> --help
~~~

按需发现目标服务和操作，不将 operationId 直接当作命令名。内置发现契约不作为真实网关契约。

## 真实请求

依据任务已授权的 origin、路径、身份、机构及 [认证上下文](authentication.md)，选择：

- 匹配实际部署的可信对外 OpenAPI：注册相应服务，使用 Restish 生成命令。
- 已核实的 Method + 网关路径：使用 Restish 原生 HTTP 命令，不要求完整对外 OpenAPI。

使用独立任务配置与 Profile，避免用户全局配置或 RSH 环境变量覆盖任务上下文。网络出站由任务运行环境限制在已授权 origin（包括重定向目标）。不得依据内置契约批量替换路径前缀、猜测 Method 或执行未核实的路由；按 [功能域与契约](operations.md) 定位实际接口证据。

实际任务配置结构示例（原生 HTTP）：

~~~json
{
  "apis": {
    "bi-gateway": {
      "base_url": "<verified-origin>",
      "profiles": {
        "task": {
          "base_url": "<verified-origin>",
          "headers": ["<verified-header-name>: <private-value>"]
        }
      }
    }
  }
}
~~~

示例为配置结构，不是实际 BI 认证头。按会话证据填写，公开请求不配置认证头。原生 HTTP 单独使用网关配置；使用可信对外契约生成命令时，按目标服务名称注册并提供绝对 `spec_files` 路径。同一 origin 的不同服务仍须对应实际服务及认证上下文。

以下为原生命令形态，按实际 Help、授权路径及请求结构填入参数。Bash 使用文件重定向；Windows 可使用 cmd.exe 的字节重定向，不通过可能重编码正文的文本管道。

~~~shell
restish --rsh-config "<task-config>" --rsh-profile task bi-metric <verified-operation> --rsh-retry 0 --rsh-no-cache --rsh-no-paginate < request.json > response.json 2> response.stderr
restish --rsh-config "<gateway-config>" --rsh-profile task get "<verified-origin-and-path>" --rsh-retry 0 --rsh-no-cache --rsh-no-paginate > response.json 2> response.stderr
restish --rsh-config "<gateway-config>" --rsh-profile task post "<verified-origin-and-path>" --rsh-content-type application/json --rsh-retry 0 --rsh-no-cache --rsh-no-paginate < request.json > response.json 2> response.stderr
~~~

只在实际接口需要请求体时传入 stdin；分页按本次任务范围及实际返回处理。输出使用不存在的私有文件，按需设置超时。

## 原生传输与结果

- JSON 请求优先使用 stdin 文件输入。Restish 2.3.0 的已验证 Windows Mock 中，`@file` 结构化输入发生裸长整数精度损失，stdin 保留了所测字段、值及类型（JSON 文本会重新序列化，不承诺请求字节完全一致）。不使用 `@file` 传输需要保真且含裸精确大整数的 DTO；尚未覆盖的精确数字、平台及请求形态按实际风险补充验证。
- 保留原生 ID、字段值及类型；不擅自把数字转为字符串或反向转换。上传按真实 multipart 契约及 Help；下载按实际媒体类型保留原始字节。必要时先验证未覆盖的文件传输路径。
- 区分 CLI/HTTP 状态、业务响应及异步标识或状态。Method 不代表读写性质；写入、删除、计算执行等操作按实际副作用和任务授权执行。结果未知时先回查实际状态，不自动认证重放或重发副作用请求。
- 必要响应及错误分别保存在获准私有位置，不提交敏感响应、实际连接参数或凭据。只使用可信契约，不运行契约指定的外部认证 helper。
