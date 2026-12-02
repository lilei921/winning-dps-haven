# 修饰词新建需求清单

> 批次号: 放射影像_23
> 生成时间: 2026-05-22
> 来源专业: 放射影像
> 未命中修饰词总数: 9 个

---

## 1. 需新建的修饰词后缀

| 序号 | 后缀代码（建议） | 含义（建议中文名） | 后缀分类 | 来源发文指标 | 引用指标编码 | 引用次数 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `_ARTIFACT` | 不良伪影 | 质量事件 | 放射影像检查图像伪影率 | EXM_IEX_RPT_RPTD_CNT_CTMRI_ARTIFACT | 1 |
| 2 | `_EM` | 急诊 | 就诊类型限定 | 急诊放射影像检查报告2小时完成率 | EXM_IEX_RPT_RPTD_CNT_EM_XRCT_2H, EXM_IEX_RPT_RPTD_CNT_EM_XRCT | 2 |
| 3 | `_XRCT` | X线+CT检查 | 检查类型限定 | 急诊放射影像检查报告2小时完成率 | EXM_IEX_RPT_RPTD_CNT_EM_XRCT_2H, EXM_IEX_RPT_RPTD_CNT_EM_XRCT | 2 |
| 4 | `_2H` | 2小时内 | 时间窗口 | 急诊放射影像检查报告2小时完成率 | EXM_IEX_RPT_RPTD_CNT_EM_XRCT_2H | 1 |
| 5 | `_CT` | CT检查 | 检查类型限定 | 增强CT检查静脉对比剂外渗发生率 | EXM_IEX_TST_PAT_CNT_CT_ENH_EXTRAV, EXM_IEX_TST_PAT_CNT_CT_ENH | 2 |
| 6 | `_ENH` | 增强（对比剂） | 检查方式限定 | 增强CT检查静脉对比剂外渗发生率 | EXM_IEX_TST_PAT_CNT_CT_ENH_EXTRAV, EXM_IEX_TST_PAT_CNT_CT_ENH | 2 |
| 7 | `_MRI` | 磁共振 | 检查类型限定 | PI-RADS分类率 | EXM_IEX_RPT_RPTD_CNT_MRI_PROSTATE_PIRADS, EXM_IEX_RPT_RPTD_CNT_MRI_PROSTATE | 2 |
| 8 | `_PROSTATE` | 前列腺 | 检查部位限定 | PI-RADS分类率 | EXM_IEX_RPT_RPTD_CNT_MRI_PROSTATE_PIRADS, EXM_IEX_RPT_RPTD_CNT_MRI_PROSTATE | 2 |
| 9 | `_PIRADS` | PI-RADS分类 | 报告规范限定 | PI-RADS分类率 | EXM_IEX_RPT_RPTD_CNT_MRI_PROSTATE_PIRADS | 1 |
| 10 | `_MAMMO` | 钼靶 | 检查类型限定 | BI-RADS分类率 | EXM_IEX_RPT_RPTD_CNT_MAMMO_BREAST_BIRADS, EXM_IEX_RPT_RPTD_CNT_MAMMO_BREAST | 2 |

> **已复用的修饰词后缀**（不在本清单，仅做溯源说明）：
> - `_CTMRI`：CT/MRI检查，来源《修饰词字典-专科扩展附录》V1.3 §6 病案管理
> - `_QUAL`：书写合格，来源《修饰词字典-专科扩展附录》V1.3 §49 超声诊断
> - `_10MIN`：10分钟内，来源《修饰词字典-专科扩展附录》V1.3 §49 超声诊断
> - `_BREAST`：乳腺病变，来源《修饰词字典-专科扩展附录》V1.3 §49 超声诊断
> - `_BIRADS`：BI-RADS分类，来源《修饰词字典-专科扩展附录》V1.3 §49 超声诊断
> - `_EXTRAV`：外渗，来源《修饰词字典-专科扩展附录》V1.3 §15 核医学

## 2. 后缀分类建议

| 分组 | 后缀列表 | 建议归属 | 说明 |
| --- | --- | --- | --- |
| 检查类型限定 | `_CT`, `_MRI`, `_XRCT`, `_MAMMO` | 主字典 §二 通用业务限定 或 专科扩展附录 | CT/MRI/钼靶为常用影像学检查类型，跨专业复用度高，建议晋升主字典 §二 |
| 就诊类型限定 | `_EM` | 主字典 §二 通用业务限定 | 急诊为通用就诊类型，与 `_IP`/`_OP`/`_OPED` 同级 |
| 检查方式限定 | `_ENH` | 主字典 §二 通用业务限定 | 增强/平扫为通用检查方式区分 |
| 检查部位限定 | `_PROSTATE` | 专科扩展附录 | 前列腺检查为泌尿/影像专科场景 |
| 时间窗口 | `_2H` | 主字典 §一 时间修饰 | 2小时时效窗口，与 `_10MIN`/`_48H` 同系列 |
| 质量事件 | `_ARTIFACT` | 专科扩展附录 | 不良伪影为放射影像专属质控概念 |
| 报告规范限定 | `_PIRADS` | 专科扩展附录 | PI-RADS为前列腺磁共振专用分类体系 |

## 3. 待确认事项

- `_EM`（急诊）：建议确认主字典 §二 是否已有相同含义的后缀（如 `_EMGCY` 等变体），避免重复创建
- `_CT` / `_MRI`：部分批次可能已使用字面相同的后缀（如核医学批次），需确认跨批次统一命名
- `_XRCT`（X线+CT）：为本批次特有组合，若后续无其他专业复用，可考虑仅放入专科扩展附录
