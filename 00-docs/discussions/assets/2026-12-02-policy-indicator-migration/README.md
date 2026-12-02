# 2026-12-02 政策与指标资产迁移

迁移基线：5730259d27fcfdb227dfd3d6b53e924bc3d8e9e9。依据设计 07、08 与用户确认，仅整理 01、02，将医院系统字典迁入 03-sources；其他源模型、ETL、BI 保留现状。

| 项目 | 数量 |
| --- | ---: |
| 原政策条目 | 133 |
| 原指标条目 | 504 |
| 原条目合计 | 637 |
| Git Blob SHA 完全相同的政策副本 | 33 |
| 空占位文件 | 1 |
| Python 运行缓存 | 1 |
| 保留原始资产位置 | 602 |

01 保留 97、02 保留 500、03 接收 1、历史资料归档 4。原始资产使用原 Blob，保留原内容；不同政策年份、地方、NCIS、医院的完整解析成果及历史汇总不删除。新增 README 导航与原路径映射。

[path-map.csv](path-map.csv) 记录全部 637 个原始条目的原路径、目标路径、原 Blob SHA 和动作。历史报告与二进制中旧路径保留原貌，使用映射查询；缺失的原始政策、运营输入、校验脚本待补。现行规范的主要路径引用已专项更新，不改变原业务规则。保留原始版本后缀与来源线索。

## 待核实

评审第三、第五章正式适用性；五份 2022 年医疗技术 CSV 缺同版本独立原件；国家、地方、医院、NCIS 的复用关系；标准和字典版本冲突；标签口径；审批及缺失脚本。迁移不等于审批，未生成政策 Markdown，未创建新 Skill，未重新验证指标、SQL 或 BI。

## 现行规范路径调整

目录迁移提交 df6ceea 中 602 个保留资产位置与原始 Blob SHA 一致；后续仅对以下 9 份文本规范更新实际路径、稳定交付文件名或补充历史来源导航。原始内容仍可通过迁移基线和 path-map.csv 中的原 SHA 获取。没有修改业务规则、字典内容和版本声明。

- `01-policies/policy-pdf-parser-最终版.md`
- `02-indicators/semantics/业务域编码字典.md`
- `02-indicators/semantics/修饰词字典-专科扩展附录.md`
- `02-indicators/standards/修饰词建立标准.md`
- `02-indicators/standards/修饰词建立标准（指引）.md`
- `02-indicators/standards/指标建设规范.md`
- `02-indicators/standards/指标解析标准.md`
- `02-indicators/standards/指标解析自动校验核心规则清单.md`
- `02-indicators/standards/运营决策指标解析标准.md`

运营决策标准引用的原始输入文件在迁移前仓库未找到，保留其历史引用，不把其他派生文件当成原输入。历史报告及字典扩展附录的来源批次路径保留原貌；未进行全仓历史文本的路径改写。

## 后续业务板块调整

2026-12-02 政策目录增加正式业务板块层级，原映射表中的目标路径 `01-policies/<文件或专题>`（政策根 README 除外）现为 `01-policies/quality-indicators/<文件或专题>`。原映射保留为历史迁移证据；现行政策入口见 [01-policies](../../../../01-policies/README.md)。

## 质量指标政策板块扁平化

2026-12-02 再次调整：原 `01-policies/quality-indicators/hospital-assessment/` 下的评审总标准、采集评价指南、云南实施细则和第一、二章 CSV 上移至 `01-policies/quality-indicators/` 根目录，原 README 合并至板块 README，专题目录移除。历史 path-map.csv 保留为原迁移证据，现行路径以 [质量指标政策导航](../../../../01-policies/quality-indicators/README.md) 为准。
