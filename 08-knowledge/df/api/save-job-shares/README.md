# 保存作业跨机构共享：saveJobShares

- 用途：设置或撤销集成作业的跨机构共享列表。
- 方法与路径：`POST /dataintegration/api/v1/job/saveJobShares?orgId=<orgId>`。
- **关键契约偏差（已实测）**：OpenAPI 契约声明 Body 为包装对象 `{request: JobShareRequest, userName}`，但真机与前端实际接收**平铺 `JobShareRequest`**：`{"jobId":"<id>","orgId":"<orgId>","shareOrgIds":["<targetOrgId>"]}`；撤销全部共享传 `"shareOrgIds": []`。因此调用时优先使用原生相对路径 `post "/dataintegration/api/v1/job/saveJobShares?orgId=<orgId>"` 传入平铺 JSON。
- 实测时间：2026-12-17（UTC+8），对隔离测试作业实测共享给机构 `1` → `getJobShares` 回查到非空共享记录（注意 `id`/`jobId`/`orgId`/`shareOrgId` 返回为 JSON 整数）→ 传 `shareOrgIds: []` 撤销 → `getJobShares` 回查为空数组 `[]`。
- 完整报文：[共享请求](request-share.json) | [共享响应](response-share.json) | [回查记录](response-get-shares.json) | [撤销请求](request-unshare.json) | [撤销回查](response-get-shares-after.json)。
