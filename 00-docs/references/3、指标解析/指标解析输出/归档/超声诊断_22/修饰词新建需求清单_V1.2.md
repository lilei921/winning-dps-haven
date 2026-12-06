# 修饰词新建需求清单 — 超声诊断专业（#22）

> **批次编号**：超声诊断_22
> **上位字典**：修饰词字典 V1.0 + 专科扩展附录 V1.0
> **目标合入**：《修饰词字典-专科扩展附录》V1.0 → 超声诊断专业待评审区
> **生成日期**：2026-05-21

---

## 1. 新建修饰词（7 条）

| # | 修饰词编码 | 中文名称 | 英文名称 | 类别 | 归属域 | 场景 | 活动 | 默认筛选条件 | 引用指标编码 | 说明 |
|---|-----------|---------|---------|------|--------|------|------|-------------|-------------|------|
| 1 | `_WORKLOAD` | 工作量 | Workload | 业务限定 | EXM | USX | RPT | — | AVG_EXM_USX_RPT_RPTD_CNT_WORKLOAD | 标准 §4.4.3 示例编码中使用；表达人均/月均工作量语义 |
| 2 | `_QCHK` | 质检合格 | Quality Check Passed | 业务限定 | EQP | EMM | RCD | `TAG:年度质检合格标志=是` | EQP_EMM_RCD_EQP_CNT_USX_QCHK | 设备年度质量计量检测合格 |
| 3 | `_10MIN` | 10分钟内 | Within 10 Minutes | 时间修饰 | / | / | / | — | EXM_USX_CRV_RPTD_CNT_10MIN | 补充 §一 时间修饰：分钟级窗口 |
| 4 | `_QUAL` | 书写合格 | Writing Qualified | 业务限定 | EXM | USX | RPT | `TAG:报告书写合格标志=是` | EXM_USX_RPT_RPTD_CNT_QUAL | 超声报告书写质量合格 |
| 5 | `_BREAST` | 乳腺病变 | Breast Lesion | 业务限定 | EXM | USX | RPT | `DICT:DICT_EXAM_SITE.检查部位∈{乳腺}` + `TAG:乳腺病变标志=是` | EXM_USX_RPT_RPTD_CNT_BREAST; EXM_USX_RPT_RPTD_CNT_BREAST_BIRADS | 限定乳腺病变相关超声报告 |
| 6 | `_BIRADS` | BI-RADS分类 | BI-RADS Classification | 业务限定 | EXM | USX | RPT | `TAG:BI-RADS分类完成标志=是` | EXM_USX_RPT_RPTD_CNT_BREAST_BIRADS | 限定已完成 BI-RADS 分类的报告 |
| 7 | `_POS` | 阳性 | Positive Finding | 业务限定 | / | / | / | `TAG:报告阳性标志=是` | EXM_USX_RPT_RPTD_CNT_OPED_POS; EXM_USX_RPT_RPTD_CNT_IP_POS | 超声报告存在异常发现；建议升级至 §二 通用限定 |

## 2. 组合修饰词（5 条）

> 以下为已有或新建修饰词的组合使用，需在附录中登记组合语义。

| # | 组合编码 | 构成 | 中文名称 | 引用指标编码 | 说明 |
|---|---------|------|---------|-------------|------|
| 1 | `_OPED` | `_OP` + `_EM` 合并 | 门急诊 | EXM_USX_RPT_RPTD_CNT_OPED; EXM_USX_RPT_RPTD_CNT_OPED_POS | 门诊+急诊联合就诊类型；原 `_OP` 仅含门诊，不覆盖急诊 |
| 2 | `_DX_MATCH` | 新建 | 诊断符合 | EXM_USX_RPT_RPTD_CNT_DX_MATCH | 超声诊断与病理/临床诊断一致 |
| 3 | `_DX_REF` | 新建 | 有诊断对照 | EXM_USX_RPT_RPTD_CNT_DX_REF | 存在可供对照的病理/临床诊断 |
| 4 | `_CA_STENOSIS` | 新建 | 颈动脉狭窄(≥50%) | EXM_USX_RPT_RPTD_CNT_CA_STENOSIS_DX_MATCH; EXM_USX_RPT_RPTD_CNT_CA_STENOSIS_REF | 颈动脉狭窄程度≥50%筛选 |
| 5 | `_BREAST_PATH` | `_BREAST` + 新建 | 乳腺占位+送病理 | EXM_USX_RPT_RPTD_CNT_BREAST_PATH | 乳腺占位且已获明确病理诊断 |
| 6 | `_FATAL_MALFORM` | 新建 | 致死性畸形检出 | RMC_MCH_RCD_PAT_DCNT_USX_FATAL_MALFORM | 配合G2-原子孕妇数；与`_USX`组合用于指标9分子 |

## 3. 跨域使用登记（4 条）

> 以下修饰词已存在于 §三 EXM 域，但在本批次中跨域使用。

| # | 修饰词编码 | 原始归属域 | 跨域使用域 | 引用指标编码 | 说明 |
|---|-----------|-----------|-----------|-------------|------|
| 1 | `_USX` | EXM/USX/TST | HR（人力资本） | HR_HCM_MGT_DOC_S_DCNT_USX | 限定超声专业医师人数 |
| 2 | `_USX` | EXM/USX/TST | EQP（资产与设备） | EQP_EMM_RCD_EQP_CNT_USX; EQP_EMM_RCD_EQP_CNT_USX_QCHK | 限定超声类仪器设备 |
| 3 | `_USX` | EXM/USX/TST | THR（治疗服务） | THR_ITR_TRT_SURG_CNT_USX; THR_ITR_TRT_SURG_CNT_USX_COMP | 限定超声引导下介入操作 |
| 4 | `_USX` | EXM/USX/TST | RMC（区域医疗） | RMC_MCH_RCD_PAT_DCNT_USX; RMC_MCH_RCD_PAT_DCNT_USX_FATAL_MALFORM | 限定超声产检孕妇数派生 |

> **建议**：`_USX` 在 HR/EQP/THR 三域的使用语义均为"超声专业/超声引导"，若后续更多专业批次出现同类跨域模式，建议将 `_USX` 从 §三 EXM 域限定升级为 §二 通用业务限定。

## 4. 处置路径

1. 上述新建修饰词（§1 + §2）→ 合入《修饰词字典-专科扩展附录》超声诊断专业待评审区
2. 跨域使用（§3）→ 登记至《修饰词字典-专科扩展附录》跨域使用记录区
3. 待 ≥2 个专业批次独立引用且语义稳定后，考虑将 `_POS`、`_OPED`、`_DX_MATCH` 等候选项升级至主字典 §二
