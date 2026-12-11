# 导出作业：exportJobs

## 接口与实测结果

2026-12-11（UTC+8），对作业 `542372807651328` 调用 `POST /dataintegration/api/v1/job/exportJobs?multiFile=false`，HTTP 200，响应为 414785 字节的 XLSX 文件，并非 JSON 信封。[请求](request.json) | [响应文件](response.xlsx) | [响应头](response-headers.txt)。

工作簿可正常读取，包含 25 个工作表；其中“作业”含 1 条数据，“任务”含 9 条数据（不计表头）。文件包含作业配置、数据源等现场信息，使用时应按实际权限管理。

## 请求与调用

请求体为作业对象数组，本次传入一条 [pageEtlJob 查询结果](../page-etl-job/response-20261211-current.json)；query 参数 `multiFile=false`。先在当前终端设置 `DF_AUTHORIZATION`：

```powershell
# 将已有作业导出为 Excel 文件。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/job/exportJobs?multiFile=false' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json' -o export.xlsx
```

本次 Content-Type 为 Excel MIME 类型；未测试 `multiFile=true`、多个作业、导入、缺字段或失败响应。导出可读取不能单独证明文件可成功导入。
