# 卫宁健康影像信息管理软件V6.0.250714数据字典知识库

来源文件：`C:\Users\Administrator\Desktop\卫宁健康影像信息管理软件V6.0.250714_数据字典.docx`  
生成时间：`2026-06-14T00:00:57`

## 用途

该知识库来自卫宁健康影像信息管理软件 Word 数据字典，用于生成、校验和修复检查、影像、放射、RIS、PACS、登记、预约、排班、技师、报告、质控、图像处理、设备维修和知情同意相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键、可空约束、备注和中文说明。

## 文件说明

- `imaging_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `imaging_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，适合按表名、字段名和中文说明检索。
- `imaging_db_metadata.table_index.json`：按 `wn_imaging.table_name` 建立的表级索引，包含字段列表。
- `imaging_db_metadata.column_index.json`：按字段名反查出现在哪些影像源系统表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：245
- 字段数量：3332
- 有字段中文名的字段：3039
- 有备注的字段：267
- 有主键定义的表：226
- source schema：`wn_imaging`

## 复用规则

1. 生成或修复检查/影像/RIS/PACS 相关逻辑前，先查 `imaging_db_metadata.table_index.json` 和 `imaging_db_metadata.fields.jsonl`。
2. 不要仅凭英文字段名猜逻辑；必须结合表中文名、字段中文名、字段类型、主键、可空约束和备注。
3. 该知识库证明影像源系统侧字段含义；写可执行 HDW/ODS SQL 前，还必须结合 ODS schema manifest、ODS 字段知识库或实际数据库确认字段已落地。
4. 如果影像源系统有字段但 ODS/实际库未确认，报告“源系统字段存在，ODS 落地/可执行来源未确认”，不要直接臆造可执行 SQL。

## 字段数最多的表 Top 20

| 表 | 注释 | 字段数 | 主键 |
|---|---|---:|---|
| `wn_imaging.RIS_List_Modify` | 登记信息修改纪录表 | 132 | ModID |
| `wn_imaging.RIS_List` | 登记信息表 | 129 | ApplyNo |
| `wn_imaging.RIS_List_History` | 登记信息历史表 | 129 | ApplyNo |
| `wn_imaging.RIS_TaskList` | 分诊列表表 | 78 | SerialNo |
| `wn_imaging.Pis_ApplySample_Modify` | 术中标本采集信息修改记录表 | 78 | SerialNo |
| `wn_imaging.ris_SurveyRelateRecord` | 病人随访结果记录表 | 70 | ModID |
| `wn_imaging.Pis_ApplySample` | 术中标本采集信息主表 | 65 | SampleID |
| `wn_imaging.Ris_ReportCrisisInfo` | 危急值信息表 | 54 | SerialNo |
| `wn_imaging.Ris_ReportCrisisInfo_Modify` | 危急值信息修改记录表 | 54 | SerialNo |
| `wn_imaging.Pis_ItemStatusManager` | 病理医嘱状态表 | 46 | SerialNo |
| `wn_imaging.Ris_InterfaceInfoConfig` | 界面信息配置表 | 44 | SERIALNO |
| `wn_imaging.ris_SurveyRecord` | 病人随访记录表 | 43 | SurveyID |
| `wn_imaging.ApplyInfoList` | 申请信息列表 | 38 | ApplyNo |
| `wn_imaging.RIS_SPS` | 三方Pacs图像信息表 | 36 | SPS_ID |
| `wn_imaging.Pis_StockIn` | 试剂入库表 | 35 | ID |
| `wn_imaging.RIS_AcceptItems` | 费用信息表 | 34 | SerialNo |
| `wn_imaging.RIS_AcceptItems_History` | 费用信息历史表 | 34 | SerialNo |
| `wn_imaging.Ris_AcceptItems_Modify` |  | 33 | SerialNo |
| `wn_imaging.PIS_STOCKOUT` | 试剂出库表 | 33 | ID |
| `wn_imaging.LAB_STAFF` | 员工资料表 | 32 |  |
