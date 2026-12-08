# 癫痫专题目录拆分静态校验（2026-12-08）

固定基线 Commit `6b0034ea34a6fba96e9f9d1f98a785ef7ba45cb3`：[完整指标 CSV](https://github.com/lilei921/winning-dps-haven/blob/6b0034ea34a6fba96e9f9d1f98a785ef7ba45cb3/02-indicators/quality-indicators/specialty-qc/神经系统专业/indicators.csv)、[完整标签 CSV](https://github.com/lilei921/winning-dps-haven/blob/6b0034ea34a6fba96e9f9d1f98a785ef7ba45cb3/02-indicators/quality-indicators/specialty-qc/神经系统专业/tag-requirements.csv)。原报告及调研 Excel 保留不变。

| 校验项 | 结果 |
| --- | --- |
| CSV 解析及列数 | 264 条数据记录，全部 42 列（含带引号的多行字段） |
| 指标分区 | 癫痫 60 条，其他四个专题 204 条，原始字段和记录文本不变 |
| 指标独立编码 | 癫痫 47 个；与其余四个专题交集为 0 |
| 分子分母 | 癫痫全部非空引用在专题内存在；其他专题不依赖癫痫独有编码 |
| 标签需求 | 癫痫引用 23 个名称均可在原标签清单定位；22 专属迁入，1 共享留专业根；根目录 80 条、专题 22 条，共 102 条 |
| 回组检查 | 按原记录次序合并分区，含原表头、引用、换行及原始字段文本，与输入完整 CSV 一致 |
| 字典及修饰词候选 | 不拆分，引用专业级权威需求；候选语义和跨专业复用尚待产品确认 |

以上只验证目录拆分和记录保真、专业内显式依赖闭合，不确认业务语义正确、外部全部引用完整、政策版本适用、审批或实际数据执行通过。原专业完整交付可通过上述固定 Commit 追溯；后续交付按子专题及共享资产组合，其他四个专题暂不物理拆分。
