# 输血业务系统数据字典知识库

来源文件：`C:\Users\Administrator\Desktop\08 表结构设计-输血.sql`  
生成时间：`2026-06-13T21:07:56`

## 用途

该知识库来自输血业务系统 SQL Server 表结构设计文件，用于生成、校验和修复输血、血库、血液成分、输血申请、配血、发血、输血记录、输血反应和质控相关 HDW 抽取 SQL 时查证源系统表、字段、字段类型、主键和中文说明。

## 文件说明

- `transfusion_db_metadata.tables.jsonl`：逐表知识库，一行一张表。
- `transfusion_db_metadata.fields.jsonl`：逐字段知识库，一行一个字段，适合按表名、字段名和中文说明检索。
- `transfusion_db_metadata.table_index.json`：按 `transfusion.table` 建立的表级索引。
- `transfusion_db_metadata.column_index.json`：按字段名反查出现在哪些表。
- `metadata.json`：来源、生成时间、表/字段规模、类型分布等元数据。

## 规模

- 表数量：109
- 字段数量：3736
- 原始 schema 数量：1
- 有表注释的表：98
- 有字段注释的字段：3662
- 有主键的表：108

## 复用规则

1. 生成或修复输血相关逻辑前，先查 `transfusion_db_metadata.table_index.json` 和 `transfusion_db_metadata.fields.jsonl`。
2. 不要仅凭英文字段名猜测逻辑；必须结合表注释、字段中文说明、字段类型、主键和业务上下文。
3. 该知识库证明的是输血源系统侧字段存在，不等同于 ODS 可执行证据；写 SQL 前仍要用 `references/ods-table-manifest/` 和 `references/ods-source-table-structure/` 确认落地库表。
4. 如果输血源系统有字段但 ODS 未确认落地，报告为“源系统字段存在，ODS 落地/可执行来源未确认”，不要直接臆造可执行 SQL。
5. SQL Server 源字段名保留原始大小写；写 PostgreSQL/ODS 脚本时再按实际 ODS 字段名转换。

## 字段数最多的表 Top 20

| 表 | 注释 | 字段数 | 主键 |
|---|---|---:|---|
| `transfusion.LIS_APPLYSHEETLIST` | 申请单主表 | 249 | SHEETNO |
| `transfusion.LIS_APPLYSHEETLIST_HISTORY` | 申请单主表 | 176 | SHEETNO |
| `transfusion.XK_BLOODINOUT` | 血袋物品表 | 142 | BLOODINOUTID |
| `transfusion.XK_PROVIDEBLOOD` | 备发血血袋表 | 136 | SERIALNO |
| `transfusion.XK_LIST` | 备发血记录表 | 131 | SERIALNO |
| `transfusion.XK_BLOODINOUTMOD` | 血袋物品修改记录表 | 122 | SERIALNO |
| `transfusion.XK_LISTMOD` | 备发血修改记录 | 111 | SERIALNO |
| `transfusion.XK_ADVERSEREACTION` | 输血不良发应 | 101 | ADVERSEREACTIONID |
| `transfusion.XK_VERIFYSHEETLIST` | 已审核/已拒绝申请单 | 89 | SERIALNO |
| `transfusion.XK_BLOODINOUT_WANDA` |  | 88 | BLOODINOUTID |
| `transfusion.XK_UNVERIFYSHEETLIST` | 未审核申请单 | 86 | SERIALNO |
| `transfusion.XK_PROVIDEBLOODMOD` | 备发血血袋记录表 | 79 | SERIALNO |
| `transfusion.XK_DIFFICULTLIST` | 疑难配血-主表 | 78 | SERIALNO |
| `transfusion.LIS_APPLYSHEETITEM` | 申请单申请项目 | 74 | SERIALNO |
| `transfusion.XK_OPERATIONSELFBLOOD` | 术中自体血登记 | 74 | SERIALNO |
| `transfusion.XK_SELFBLOOD` | 自体血登记 | 61 | SELFBLOODID |
| `transfusion.LIS_APPLYITEM` | 申请项目 | 60 | HOSPITALCODE, LISORDERCODE |
| `transfusion.XK_BOOKINGSHEET` |  | 58 | SERIALNO |
| `transfusion.XK_TRANSCUREPLAN` | 输血治疗计划 | 52 | SERIALNO |
| `transfusion.XK_PATSURGERY` | 手术 | 47 | SERIALNO |
