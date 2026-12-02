# 修饰词新建需求清单 — 消化内镜

> **批次号**: 消化内镜_05
> **生成时间**: 2026-05-08
> **来源专业**: 消化内镜
> **来源政策**: 消化内镜诊疗技术医疗质量控制指标（2022年版）
> **指标解析标准版本**: V1.2.25
> **上位规范版本**: 修饰词体系总表 V2.3
> **未命中修饰词总数**: 29 个

---

## 1. 需新建的修饰词后缀

| 序号 | 后缀代码（建议） | 含义（建议中文名） | 后缀分类 | 来源发文指标 | 引用指标编码 | 引用次数 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `_ENDO` | 消化内镜 | 场景修饰 | #1-#11 全专业通用 | EXM_END_TST_PAT_CNT_ENDO 等 | 11 |
| 2 | `_UGI` | 上消化道 | 检查类型 | #4 上消化道内镜检查完整率; #12 食管癌早期诊断率; #13 胃癌早期诊断率 | EXM_END_TST_PAT_CNT_UGI 等 | 6 |
| 3 | `_COLO` | 结肠镜 | 检查类型 | #5-#7 结肠镜检查; #14 腺瘤检出率; #15 结直肠癌早期诊断率 | EXM_END_TST_PAT_CNT_COLO 等 | 8 |
| 4 | `_ERCP` | ERCP | 操作类型 | #8 ERCP深插管; #17 胆总管结石清除 | EXM_END_TRT_PAT_CNT_ERCP 等 | 4 |
| 5 | `_EUS` | 超声内镜 | 检查类型 | #9 EUS检查完整率 | EXM_END_TST_PAT_CNT_EUS 等 | 2 |
| 6 | `_MCCE` | 磁控胶囊胃镜 | 检查类型 | #10 磁控胶囊胃镜检查完整率 | EXM_END_TST_PAT_CNT_MCCE 等 | 2 |
| 7 | `_ESD` | ESD | 操作类型 | #16 消化道早癌ESD完整切除率 | EXM_END_TRT_PAT_CNT_ESD 等 | 2 |
| 8 | `_EUSFNA` | EUS-FNA | 操作类型 | #18 EUS-FNA标本病理阳性率 | EXM_END_TRT_PAT_CNT_EUSFNA 等 | 2 |
| 9 | `_L4` | 四级诊疗技术 | 等级修饰 | #2 四级消化内镜诊疗技术占比 | EXM_END_TST_PAT_CNT_ENDO_L4 | 1 |
| 10 | `_L3` | 三级诊疗技术 | 等级修饰 | #3 三级消化内镜诊疗技术占比 | EXM_END_TST_PAT_CNT_ENDO_L3 | 1 |
| 11 | `_COMP_PASS` | 检查完整 | 质量修饰 | #4 上消化道完整率; #9 EUS完整率; #10 磁控胶囊完整率 | _UGI_COMP_PASS / _EUS_COMP_PASS / _MCCE_COMP_PASS | 3 |
| 12 | `_BOWEL_GOOD` | 肠道准备优良 | 质量修饰 | #5 肠道准备优良率 | EXM_END_TST_PAT_CNT_COLO_BOWEL_GOOD | 1 |
| 13 | `_CECUM` | 盲肠到达 | 质量修饰 | #6 盲肠插镜成功率 | EXM_END_TST_PAT_CNT_COLO_CECUM | 1 |
| 14 | `_WD6M` | 退镜≥6分钟 | 质量修饰 | #7 退镜检查时间≥6分钟率 | EXM_END_TST_PAT_CNT_COLO_WD6M | 1 |
| 15 | `_DEEP_CAN` | 深插管成功 | 质量修饰 | #8 ERCP选择性深插管成功率 | EXM_END_TRT_PAT_CNT_ERCP_DEEP_CAN | 1 |
| 16 | `_SEV_COMP` | 严重并发症 | 并发症修饰 | #11 消化内镜相关严重并发症发生率 | EXM_END_TST_PAT_CNT_ENDO_SEV_COMP | 1 |
| 17 | `_EARLY_EC` | 早期食管癌 | 疾病分期 | #12 食管癌早期诊断率 | EXM_END_TST_PAT_CNT_UGI_EARLY_EC | 1 |
| 18 | `_EC` | 食管癌 | 疾病子类 | #12 食管癌早期诊断率 | EXM_END_TST_PAT_CNT_UGI_EC | 1 |
| 19 | `_EARLY_GC` | 早期胃癌 | 疾病分期 | #13 胃癌早期诊断率 | EXM_END_TST_PAT_CNT_UGI_EARLY_GC | 1 |
| 20 | `_GC` | 胃癌 | 疾病子类 | #13 胃癌早期诊断率 | EXM_END_TST_PAT_CNT_UGI_GC | 1 |
| 21 | `_ADENOMA` | 腺瘤检出 | 疾病子类 | #14 结直肠腺瘤检出率 | EXM_END_TST_PAT_CNT_COLO_ADENOMA | 1 |
| 22 | `_EARLY_CRC` | 早期结直肠癌 | 疾病分期 | #15 结直肠癌早期诊断率 | EXM_END_TST_PAT_CNT_COLO_EARLY_CRC | 1 |
| 23 | `_CRC` | 结直肠癌 | 疾病子类 | #15 结直肠癌早期诊断率 | EXM_END_TST_PAT_CNT_COLO_CRC | 1 |
| 24 | `_EARLY_CA` | 消化道早癌 | 疾病分期 | #16 消化道早癌ESD完整切除率 | EXM_END_TRT_PAT_CNT_ESD_EARLY_CA 等 | 2 |
| 25 | `_R0` | R0切除 | 质量修饰 | #16 消化道早癌ESD完整切除率 | EXM_END_TRT_PAT_CNT_ESD_EARLY_CA_R0 | 1 |
| 26 | `_STONE_CLR` | 结石清除 | 操作修饰 | #17 ERCP胆总管结石清除成功率 | EXM_END_TRT_PAT_CNT_ERCP_STONE_CLR | 1 |
| 27 | `_STONE_OK` | 结石清除成功 | 质量修饰 | #17 ERCP胆总管结石清除成功率 | EXM_END_TRT_PAT_CNT_ERCP_STONE_OK | 1 |
| 28 | `_PATH_POS` | 病理阳性 | 质量修饰 | #18 EUS-FNA标本病理阳性率 | EXM_END_TRT_PAT_CNT_EUSFNA_PATH_POS | 1 |
| 29 | `_PANC_MAL` | 胰腺恶性肿瘤 | 疾病子类 | #18 EUS-FNA标本病理阳性率 | EXM_END_TRT_PAT_CNT_EUSFNA_PANC_MAL | 1 |

---

## 2. 后缀分类建议

按《业务域编码字典 V2.10》§七 的分类体系，建议将上述新建后缀归入以下分组：

| 分组 | 后缀列表 | 说明 |
| --- | --- | --- |
| 场景修饰 | `_ENDO` | 限定消化内镜中心业务场景 |
| 检查类型 | `_UGI` `_COLO` `_EUS` `_MCCE` | 标识具体内镜检查类型 |
| 操作类型 | `_ERCP` `_ESD` `_EUSFNA` | 标识具体内镜操作类型 |
| 等级修饰 | `_L4` `_L3` | 消化内镜诊疗技术分级 |
| 质量修饰 | `_COMP_PASS` `_BOWEL_GOOD` `_CECUM` `_WD6M` `_DEEP_CAN` `_R0` `_STONE_OK` `_PATH_POS` | 操作质量/结局判定 |
| 操作修饰 | `_STONE_CLR` | 限定具体操作范围 |
| 并发症修饰 | `_SEV_COMP` | 标识严重并发症事件 |
| 疾病子类 | `_EC` `_GC` `_ADENOMA` `_CRC` `_PANC_MAL` | 标识特定疾病类型 |
| 疾病分期 | `_EARLY_EC` `_EARLY_GC` `_EARLY_CRC` `_EARLY_CA` | 标识早期/分期诊断 |

---

## 3. 待确认事项

- `_ENDO` 为全专业高频后缀，建议优先纳入 §七 通用场景修饰层
- `_COMP_PASS` 在上消化道/EUS/磁控胶囊三种检查类型中复用，需确认是否统一为通用"检查完整"后缀
- `_EARLY_EC` / `_EARLY_GC` / `_EARLY_CRC` / `_EARLY_CA` 四个早期分期后缀的命名前缀 `_EARLY_` 是否需要与其他专业（如病理、肿瘤外科）的早癌后缀对齐
- 疾病子类后缀（`_EC` `_GC` `_CRC` `_PANC_MAL`）的编码缩写需与 ICD-10 编码映射表保持一致
