# 保存导入升级作业：saveUpgradeJob

- 用途：将 `upgrade/preLoadExcels` 解析得到的 `UpgradeJobDto` 正式写入目标机构。
- 方法与路径：`POST /dataintegration/api/v1/upgrade/saveUpgradeJob?orgId=<orgId>`（Restish 命令 `df-integration save-upgrade-job <org-id>`）。
- **此接口实际写入（可能新增或覆盖作业及关联资源）**，调用前必须核实 `jobList[].existFlag` 与 `jobList[].upgradeOperate`（`ADD` / `UPDATE` / `SKIP`）。
- 实测时间：2026-12-17（UTC+8），在机构 `490029647110144` 先删除隔离测试作业 `test_restish_f_20261217`，再将 `preLoadExcels.data`（`jobList[0].upgradeOperate="ADD"`）提交本接口，HTTP 200，`success=true, data=null`；随后 `pageEtlJob` 回查确认原 ID `544436026507264` 作业完整恢复落库（测后已再次 `deleteJob` 清理为 0 残留）。
- 样本报文：[响应](response.json)。
