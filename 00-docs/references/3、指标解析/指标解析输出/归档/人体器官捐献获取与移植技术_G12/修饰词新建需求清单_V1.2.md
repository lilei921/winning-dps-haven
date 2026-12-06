# 修饰词新建需求清单 — 人体器官捐献获取与移植技术 (G12)

> **批次**：G12  
> **日期**：2026-05-20（闭环日期：2026-05-21）
> **来源**：指标解析过程中 L2 校验自动识别的 G1-字典缺失:修饰词
> **闭环状态**：✅ **已全部合入《业务域编码字典》V2.16 §7.2**

---

## 闭环说明

本清单 11 条修饰词需求已于 **2026-05-21** 全部合入《业务域编码字典.md》V2.16 §7.2 业务限定，并配套追加复合使用规则。具体落位见字典文件。

---

## 已合入清单（共 11 项）

| # | 后缀代码 | 中文名 | 业务含义 | 关联指标编码 | 字典分类 | 闭环版本 |
|---|----------|-----------|----------|-------------|----------|----------|
| 1 | `_PROCURE` | 器官获取完成 | 已完成器官获取手术的捐献者 | PUB_OPO_CFM_PAT_CNT_PROCURE; RATE_PUB_OPO_CFM_PAT_PROCURE | PUB/OPO 流程节点 | 字典V2.16 |
| 2 | `_TXPL` | 器官移植完成 | 器官已用于移植 / 手术类型为器官移植 | PUB_OPO_PRO_ORG_CNT_TXPL; SUR_IOP_OPR_PAT_CNT_TXPL; RATE_PUB_OPO_PRO_ORG_TXPL; RATE_PUB_OPO_PRO_ORG_UTIL | PUB/OPO 流程节点（兼容 SUR 域派生） | 字典V2.16 |
| 3 | `_DBD` | 脑死亡来源 | `DICT:DICT_DONOR_DEATH.类型 = DBD` | PUB_OPO_CFM_PAT_CNT_DBD; RATE_PUB_OPO_CFM_PAT_DBD | PUB/OPO 供体死亡类型 | 字典V2.16 |
| 4 | `_DCD` | 心脏死亡来源 | `DICT:DICT_DONOR_DEATH.类型 = DCD` | PUB_OPO_CFM_PAT_CNT_DCD; RATE_PUB_OPO_CFM_PAT_DCD | PUB/OPO 供体死亡类型 | 字典V2.16 |
| 5 | `_DBCD` | 脑心双死亡来源 | `DICT:DICT_DONOR_DEATH.类型 = DBCD` | PUB_OPO_CFM_PAT_CNT_DBCD; RATE_PUB_OPO_CFM_PAT_DBCD | PUB/OPO 供体死亡类型 | 字典V2.16 |
| 6 | `_PNF` | 原发性移植物无功能 | Primary Non-Function | SUR_IOP_OPR_PAT_CNT_PNF; SUR_IOP_OPR_PAT_CNT_TXPL_DBD_PNF/DCD_PNF/DBCD_PNF | SUR 移植并发症 | 字典V2.16 |
| 7 | `_DGF` | 移植物功能延迟恢复 | Delayed Graft Function | SUR_IOP_OPR_PAT_CNT_DGF; SUR_IOP_OPR_PAT_CNT_TXPL_DBD_DGF/DCD_DGF/DBCD_DGF | SUR 移植并发症 | 字典V2.16 |
| 8 | `_MARGINAL` | 边缘供器官 | 来自扩展标准供体（ECD）的器官 | PUB_OPO_PRO_ORG_CNT_MARGINAL; RATE_PUB_OPO_PRO_ORG_MARGINAL | PUB/OPO 器官质量 | 字典V2.16 |
| 9 | `_BIOPSY_PRE` | 获取前活检 | 活检时间早于器官获取手术开始时间 | PUB_OPO_PRO_ORG_CNT_BIOPSY_PRE; RATE_PUB_OPO_PRO_ORG_BIOPSY_PRE | PUB/OPO 活检时机 | 字典V2.16 |
| 10 | `_BIOPSY_POST` | 获取后活检 | 活检时间介于器官获取手术结束与移植手术开始之间 | PUB_OPO_PRO_ORG_CNT_BIOPSY_POST; RATE_PUB_OPO_PRO_ORG_BIOPSY_POST | PUB/OPO 活检时机 | 字典V2.16 |
| 11 | `_CULTURE_POS` | 培养阳性 | 保存液病原菌培养结果为阳性 | PUB_OPO_PRO_ORG_CNT_CULTURE_POS; RATE_PUB_OPO_PRO_ORG_CULTURE_POS | PUB/OPO 器官质量 | 字典V2.16 |

---

## 组合使用说明（已写入字典 §7.2.x 复合规则）

部分指标使用多个修饰词组合：

| 组合后缀 | 中文名 | 使用场景 |
|----------|--------|----------|
| `_TXPL_DBD` | 器官移植+脑死亡来源 | DBD来源器官移植患者人次 |
| `_TXPL_DCD` | 器官移植+心脏死亡来源 | DCD来源器官移植患者人次 |
| `_TXPL_DBCD` | 器官移植+脑心双死亡来源 | DBCD来源器官移植患者人次 |
| `_TXPL_DBD_PNF` | 器官移植+脑死亡来源+原发性无功能 | DBD来源器官移植后PNF |
| `_TXPL_DCD_PNF` | 器官移植+心脏死亡来源+原发性无功能 | DCD来源器官移植后PNF |
| `_TXPL_DBCD_PNF` | 器官移植+脑心双死亡来源+原发性无功能 | DBCD来源器官移植后PNF |
| `_TXPL_DBD_DGF` | 器官移植+脑死亡来源+移植物功能延迟恢复 | DBD来源器官移植后DGF |
| `_TXPL_DCD_DGF` | 器官移植+心脏死亡来源+移植物功能延迟恢复 | DCD来源器官移植后DGF |
| `_TXPL_DBCD_DGF` | 器官移植+脑心双死亡来源+移植物功能延迟恢复 | DBCD来源器官移植后DGF |

> **修饰词顺序规则**（已写入字典）：流程节点 → 供体类型 → 并发症 → 质量/时机

---

## 字典 §七 落位

| 类别 | 后缀 | 落位章节 |
|------|------|---------|
| 业务限定-流程节点 | `_PROCURE`, `_TXPL` | 字典 §7.2 |
| 业务限定-供体类型 | `_DBD`, `_DCD`, `_DBCD` | 字典 §7.2（依赖 `DICT_DONOR_DEATH`） |
| 业务限定-并发症 | `_PNF`, `_DGF` | 字典 §7.2 |
| 业务限定-器官质量 | `_MARGINAL`, `_CULTURE_POS` | 字典 §7.2 |
| 业务限定-时机 | `_BIOPSY_PRE`, `_BIOPSY_POST` | 字典 §7.2 |
