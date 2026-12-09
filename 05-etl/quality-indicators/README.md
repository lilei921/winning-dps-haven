# 质量指标 ETL 工程资产

按稳定业务领域、专题组织质量指标专用数据加工；共用 ODS 同步只维护一次。标签前置、DWS、ADS 是加工类型，出现成组资产时才在专题内细分。保留原生 Job 配置与 Task 优先 SQL 实现，模型契约仍归 04-models。

| 实际资产 | 入口 |
| --- | --- |
| 共用标签前置 ODS | [ods/](ods/README.md) |
| 专科质控 | [specialty-qc/](specialty-qc/README.md)：[神经系统专业](specialty-qc/神经系统专业/README.md)、[门诊管理专业](specialty-qc/门诊管理专业/README.md)、[门诊专项](specialty-qc/门诊专项/README.md)、[住院专项](specialty-qc/住院专项/README.md) |

医院评审、医疗技术、单病种、核心制度、医院管理等按真实业务专用作业增量建立；共享实现引用唯一维护位置，不为未出现资产预建目录。

各专题维护原始配置、脚本、依赖清单及实际验证状态。
