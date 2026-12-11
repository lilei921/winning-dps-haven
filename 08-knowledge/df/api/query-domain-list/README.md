# 查询值域映射结果：queryDomainList

## 接口与实测结果

- 方法：`POST`；地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/queryDomainList`。
- 2026-12-11（UTC+8），组织 `490029692674048`，HTTP 200，`success=true`，`data=[]`。[原始响应](response.json)。
- 此次以 `queryPlat` 返回的第一条系统作为 `thirdSysId`，以 `queryPlatDomain` 返回的第一条记录中的 `codeSystemId` 为编码体系；实际映射关系是否存在及参数组合是否符合业务配置未核实，空数组不能证明该值域不存在映射。

## 请求头与调用

先在当前终端设置 `DF_AUTHORIZATION`：

```powershell
# 查询指定系统和编码体系的值域映射结果。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/queryDomainList?dbId=309704052944293888&thirdSysId=531443468607488&codeSystemId=531443540836352&currentOrgId=490029692674048' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION"
```

## 请求参数

本次无请求体。`dbId` 为目标作业源数据源 ID；`thirdSysId` 来自 [queryPlat 响应](../query-plat/response.json)；`codeSystemId` 来自 [queryPlatDomain 响应](../query-plat-domain/response.json)；`currentOrgId` 为当前组织。本次未传可选参数 `platSysId`。

## 返回结果与边界

本次 `success=true`、`errorDetail=null`、`data=[]`，非空项结构未验证。仅测试上述一组参数，未测试其他系统、编码体系、参数缺失或错误认证；HTTP 200 仍需结合 `success` 判断。
