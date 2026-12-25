# 查询系统机构列表：getSysOrgs

## 接口与实测结果

- 用途：查询平台系统全量机构字典列表（含共享机构选择等场景）。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/getSysOrgs`
- 实测时间：2026-12-15 16:23（UTC+8），使用官方 Restish v2.3.0（`df-api-service`）实测。HTTP 200，`success=true`，返回 25 条系统机构记录。
- 样本文件：[响应样本（前 5 条）](response-sample.json)。

## 请求与边界

- 无需 Query 参数，无请求体。
- 返回字段：`orgId`（string）、`sysOrgCode`、`orgCode`、`orgName`、`orgType`、`parentOrg`、`isDel`、`isEnable` 等。
- **区分登录机构查询**：本接口返回平台全量机构字典，不代表当前登录账号对所有机构都有登录或操作权限；登录鉴权机构匹配仍以 Frame `portal/login/getHospitalInfo` 为准。
