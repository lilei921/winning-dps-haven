# HDW 基础数据集成

本目录管理医院业务系统及数据湖向 HDW 集成的实际 ETL 作业。以统一的 HDW 模型为目标，针对不同源系统组合、数据提供方式和执行环境维护可复用的 DF Job / Task、映射、SQL 及原生配置快照，为 ODR、BI 和其他数据应用提供基础数据。

上级入口：[ETL 作业资产](../README.md)。

## 1. 集成范围

本目录包括业务系统直接集成至 HDW、数据湖至 HDW 两类基础集成；患者、就诊、医嘱等通用基础数据归此。共享统一 [HDW 目标模型](../../04-models/hdw/README.md)，不按源系统组合重复维护模型。

业务系统入湖、质量指标专用加工及共享 ODR 加工由 ETL 上级入口导航，不归本目录。

## 2. 目录、清单与发版版本

现场每家医院的 HDW 目标数据库先确定，工程资产按目标数据库 → 公版集成类别 → 实际 Job / Task 组织。GP 和 MSSQL 是平等、独立的工程实现，共享业务定义及标准模型，不建立方言转换或配置继承机制。

| 公版类别 | Greenplum | SQL Server |
| --- | --- | --- |
| 5x | [gp/5x/catalog.md](gp/5x/catalog.md)（94 份） | [mssql/5x/catalog.md](mssql/5x/catalog.md)（94 份） |
| winex | [gp/winex/catalog.md](gp/winex/catalog.md)（54 份） | [mssql/winex/catalog.md](mssql/winex/catalog.md)（54 份） |
| 5x-winex | [gp/5x-winex/catalog.md](gp/5x-winex/catalog.md)（24 份） | [mssql/5x-winex/catalog.md](mssql/5x-winex/catalog.md)（24 份） |
| upload | [gp/upload/catalog.md](gp/upload/catalog.md)（50 份） | [mssql/upload/catalog.md](mssql/upload/catalog.md)（50 份） |

各数据库的非公版作业按真实资产在对应 `non-standard/` 建立，不预建空目录。公版类别不是模型版本或单一源系统版本。目录只用于缩小检索范围；具体适用性由真实依赖和证据判断。

### 2.1 发版范围与来源

V6.0.2612 原始发版包：GP 222 份（原 05 公版作业）、MSSQL 222 份（原 07 公版作业（MSSQL））、入湖 7 份（原 06 入湖作业，已归 [lake/](../lake/README.md)）。迁移前固定 [Git 快照](https://github.com/lilei921/winning-dps-haven/tree/d68e2fbe92162759e145a4cf0c97303ce5524925/05-etl/hdw/V6.0.2612) 保留原目录；原始文件字节不变，原业务分类见各公版清单。四个 2026-12-01 患者域样例目标数据源 ID 均为 331555549422239744、schema public，与 WiNEX 样例已记录的 Greenplum 目标一致，按该配置证据归 GP。四份样例 Excel 已移除当前工作树，原件仍可从 [固定 Git 快照](https://github.com/lilei921/winning-dps-haven/tree/8f5f5267ec193ff80f483d0516c148b9aeff59cd/05-etl/hdw/gp) 追溯；样例 JSON 仅作为原采集配置与模型提取证据保留，不代表 V6.0.2612 发版配置，不将其作为发版部署基线。

正式发布由发布范围记录和固定 Git Tag / Commit 表达，不为每次发布复制目录；仓库快照本身不证明全部资产已正式发布或实际部署。当前未创建正式 Tag，也未执行 DF 部署或验证。

### 2.2 原发版清单（待确认归属）

原件：[HDW公版作业表清单.xlsx](HDW公版作业表清单.xlsx)，原件 Blob SHA `385e97e0b90137f4e6bf894630abc25302ad682b`。按 Sheet 拆为四份 Markdown，暂就近保留于 HDW 根目录，因为原件没有标注数据库类型及发版版本。确认后将实际关系归入对应数据库/公版类别的 catalog.md，不建立独立 release-catalog/ 或未经核实的重复清单。

| Sheet | 作业名称数 | 目标表条目数 | 来源关系数 |
| --- | ---: | ---: | ---: |
| [卫宁5x](catalog-5x.md) | 150 | 664 | 2527 |
| [winex](catalog-winex.md) | 55 | 252 | 1494 |
| [5xhis+winex](catalog-5x-winex.md) | 24 | 112 | 766 |
| [三方中间库](catalog-upload.md) | 50 | 379 | 444 |
| 合计（类别相加） | 279 | 1407 | 5231 |

原声明与 V6.0.2612 导出范围并不等同；清单及实际导出均不以文件名直接判定覆盖或内部 Job 对应。UAT 采集及实施选型时核对清单、实际 Job、目标表、来源表及差异；未确认的信息不作为已验证依赖。

## 3. Job / Task 与工程资产

以实际 DF Job 为完整配置归档和交付单元，按真实作业名称组织目录；Task 是研发、测试及复用的细粒度单元。不因一个 Job 包含多个目标表而拆分原生配置。

| 资产 | 用途 |
| --- | --- |
| 原始 Excel（带导出时间戳） | 保留 DF 原生导出证据及完整配置 |
| 模型化 JSON（稳定名称） | 结构化配置快照，用于检索、解读和版本比较；不假定可直接导入 DF |
| 独立 SQL（按需） | SQL 型 Task 的日常文本研发入口，与实际脚本 Node 对应 |
| Job README / table-dependencies.md（按需） | 实际源目标依赖、适用条件、模型引用、差异和验证限制 |

映射型、同步型等非 SQL Task 优先维护实际 DF 原生映射、节点及配置，不强制拆出 SQL。独立 SQL 与原生配置中的脚本不得作为两个独立权威版本维护。源、目标和辅助输入表按真实归属关联模型；作业内嵌表结构仅为配置快照，不能直接当作已核实的标准模型。

现有案例：[WiNEX-患者信息](gp/winex/WiNEX-患者信息/README.md)，包含采集样例 JSON、历史原始 Excel 引用、五个 Task 的源目标模型引用，以及待验证问题。其他现有患者域样例按实际需要逐步补充依赖和适用条件，不推断未核实信息。

## 4. 现场选型与适用条件

先根据现场 Environment Profile 确定 HDW 目标数据库（GP 或 MSSQL），再按业务系统组合、供数方式选择公版类别；核实实际源系统厂商与版本、源目标模型及 Job / Task 依赖后选用。目录类别不证明兼容性，不默认最新批次最适用。源模型缺失、清单不一致或适用性未确认时，应保留待核实状态；不同实现组合后验证必要的完整 Job 及上下游结果。现场差异按实际可复用实现维护，不按医院复制整套公版。

通用研发及交付要求见 [ETL 工程设计](../../00-docs/design/04-data-engineering.md)；具体作业的依赖、差异及验证证据在对应作业目录维护。
