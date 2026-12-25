# 查询主题树：getTopicTree

## 接口与实测结果

- 用途：查询集成作业或调度作业的主题分类树，用于选择 `JobDetail.topicId`。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/getTopicTree`
- 实测时间：2026-12-15 16:23（UTC+8），使用官方 Restish v2.3.0（`df-api-service`）在机构 `490029647110144` 实测。
- 样本文件：[空对象请求](request-empty.json) | [集成主题请求](request-transfer.json) | [集成主题样本](response-transfer-sample.json) | [调度主题请求](request-schedule.json) | [调度主题样本](response-schedule-sample.json) | [关键词对照请求](request-keywords.json)。

## 请求与筛选行为

无需 Query 参数，请求体为 JSON 对象：

| 请求体 | 实测结果 | 说明 |
|---|---|---|
| `{}` | `success=true`，返回 67 个顶级节点（共 339 个节点） | 包含 `transfer`（265）、`schedule`（73）、`all`（1） |
| `{"topicType":"transfer"}` | `success=true`，返回 40 个顶级节点（共 265 个节点） | 集成作业主题树，全为 `topicType="transfer"` |
| `{"topicType":"schedule"}` | `success=true`，返回 27 个顶级节点（共 74 个节点） | 调度主题树，含 `schedule`（73）与 `all`（1） |
| `{"topicType":"transfer","keyWords":"ODS"}` | `success=true`，返回 40 个顶级节点（共 40 个节点） | **未按关键词筛选顶级节点，且子节点被清空**；客户端应按 `topicType` 拉全树后递归遍历 `childes` 本地匹配 `topicName` |

## 节点结构 `data[]`

| 字段 | 类型（本次） | 说明 |
|---|---|---|
| `id` | string | 主题 ID，绑定至 `JobDetail.topicId`（如 `"0"` 为默认主题） |
| `parentId` | string | 上级主题 ID，根节点为 `"-1"` |
| `topicCode` | string | 主题编码 |
| `topicName` | string | 主题名称 |
| `topicType` | string | 主题类型：`transfer` / `schedule` / `all` |
| `childes` | array | 子主题数组（注意字段拼写为 `childes`，非 `children`） |
| `leaf` | boolean | 是否叶子节点 |
| `remark` | string / null | 备注 |

## 样本边界

本次仅在 `172.17.1.96:8888` 单一组织验证了空对象、`topicType` 与 `keyWords` 四组只读查询；未测试无正文请求或其他查询键。
