# Lake · 业务系统入湖

本目录管理医院业务系统 → 数据湖的入湖作业，与 [HDW 基础集成](../hdw/README.md) 平级。湖 → HDW 的集成仍归 HDW。按公版体系（5X、WiNEX）优先选型，5X 按实际来源系统和 Job 归档；系统短名与 [医院业务系统字典](../../03-sources/医院系统字典.md) 对齐（OR 手术麻醉、ER 急诊、QIS 院感功能模块、RIS 检查）。目录分类不替代实际源端依赖核实。

| 公版体系 | 已收录原始导出 | 清单 |
| --- | ---: | --- |
| 5X | 6 | [5x/catalog.md](5x/catalog.md) |
| WiNEX | 1 | [winex/catalog.md](winex/catalog.md) |

当前 WiNEX 只有一个完整入湖 Job，直接保留其原生配置；未来实际拆分后按真实系统和 Job 归档，不提前建空目录或拆分原生文件。Task 为研发粒度，Job 为原生交付单元。源模型由 03-sources 维护，作业内嵌表结构为配置快照。

发版批次为 V6.0.2612，来自 [迁移前固定仓库快照](https://github.com/lilei921/winning-dps-haven/tree/d68e2fbe92162759e145a4cf0c97303ce5524925/05-etl/hdw/V6.0.2612/06%20入湖作业)。文件原样迁移，未做 DF 导入、运行或业务验证。后续正式发布以 Git Tag 和实际发布范围记录为准。
