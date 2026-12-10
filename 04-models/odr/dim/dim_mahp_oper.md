# dim_mahp_oper

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_mahp_oper` |
| 对象类型 | TABLE |
| 表注释 | dim_病案(mahp)_手术信息 |
| 字段数 | 23 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `mahp_oper_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `mahp_oper_key` | numeric | — | 19 | 0 | 否 | 是 | — | 病案手术代码代理键 |
| 6 | `mahp_oper_id` | character varying | 64 | — | — | 否 | 是 | — | 病案手术操作ID |
| 7 | `mahp_oper_no` | character varying | 64 | — | — | 是 | 是 | — | 病案手术操作编码 |
| 8 | `mahp_oper_name` | character varying | 128 | — | — | 否 | 是 | — | 病案手术操作名称 |
| 9 | `surg_type_code` | character varying | 64 | — | — | 否 | 否 | — | 手术类型代码138152:日间手术,138153:门急诊手术,138154:住院手术 |
| 10 | `surg_type_no` | character varying | 64 | — | — | 否 | 否 | — | 手术类型编码 |
| 11 | `surg_type_name` | character varying | 128 | — | — | 否 | 否 | — | 手术类型名称 |
| 12 | `surg_level_no` | character varying | 64 | — | — | 否 | 否 | — | 手术等级编码 |
| 13 | `surg_level_name` | character varying | 128 | — | — | 否 | 否 | — | 手术等级名称 |
| 14 | `category_code` | character varying | 64 | — | — | 否 | 否 | — | 类别代码1:手术，2:诊断性操作，3:治疗性操作，4:介入治疗 |
| 15 | `category_no` | character varying | 64 | — | — | 否 | 否 | — | 类别编码 |
| 16 | `category_name` | character varying | 128 | — | — | 否 | 否 | — | 类别名称 |
| 17 | `hospital_name` | character varying | 64 | — | — | 否 | 否 | — | 医院名称 |
| 18 | `sys_soid` | character varying | 32 | — | — | 是 | 是 | — | 系统ID |
| 19 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 20 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 21 | `stat_standard_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 22 | `stat_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 23 | `stat_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，主键 hosp_scope_soid, sys_soid, mahp_oper_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
