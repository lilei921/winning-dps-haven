# 配置目录（重构起点）

本目录**只放示例配置**，不包含任何真实账号、密码、Token 或医院连接信息。原工具的
`config/environments.json`、`config/datasource.json`、`config/script_source.json`
被有意排除。

运行前需要生成以下实际配置（均已被 `.gitignore` 忽略）：

| 实际文件 | 从哪个示例复制 | 用途 |
|---|---|---|
| `config/environments.json` | `environments.example.json` | 环境 profile、active 环境、数据源/脚本来源 |
| `config/datasource.json` | `datasource.example.json` | 当前环境数据源的兼容镜像 |
| `config/script_source.json` | `script_source.example.json` | 当前环境脚本来源的兼容镜像 |
| `app/script_runtime/config/bi_delivery.local.json` | `bi_delivery.example.json` | 内置脚本运行时的 DV/数据库配置 |

建议：

1. 复制示例后逐个填写主机、库名、账号、密码；
2. 本地文件权限设为 `0600`；
3. 不要把实际配置提交到版本库；
4. `bi_delivery.example.json` 的密码使用环境变量名 `DV_LOGIN_PASSWORD`，不要写明文。

运行时依赖见根目录 `requirements.txt`（与 `requirements-windows.txt` 同一组）；测试依赖见
`requirements-dev.txt`。macOS/Linux 的 `pymssql` 如安装困难，可在重构第一阶段按平台拆分依赖。
