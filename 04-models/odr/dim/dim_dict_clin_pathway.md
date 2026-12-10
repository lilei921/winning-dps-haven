# dim_dict_clin_pathway

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_dict_clin_pathway` |
| 对象类型 | TABLE |
| 表注释 | dim_临床路径(cp)_临床路径 |
| 字段数 | 42 |
| 主键 | `clin_pathway_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 5 | `clin_pathway_key` | numeric | — | 19 | 0 | 是 | 是 | — | 临床路径代理键 |
| 6 | `serial_no` | integer | — | 32 | 0 | 否 | 否 | — | 自增序列号 |
| 7 | `clin_pathway_id` | character varying | 64 | — | — | 否 | 是 | — | 临床路径ID |
| 8 | `clin_pathway_no` | character varying | 64 | — | — | 否 | 否 | — | 临床路径编码 |
| 9 | `clin_pathway_name` | character varying | 128 | — | — | 否 | 否 | — | 临床路径名称 |
| 10 | `pinyin` | character varying | 64 | — | — | 否 | 否 | — | 拼音 |
| 11 | `wubi` | character varying | 64 | — | — | 否 | 否 | — | 五笔 |
| 12 | `clin_pathway_type_code` | character varying | 64 | — | — | 否 | 否 | — | 临床路径类型代码 |
| 13 | `clin_pathway_type_no` | character varying | 64 | — | — | 否 | 否 | — | 临床路径类型编码 |
| 14 | `clin_pathway_type_name` | character varying | 128 | — | — | 否 | 否 | — | 临床路径类型名称 |
| 15 | `exec_standard_code` | character varying | 64 | — | — | 否 | 否 | — | 执行标准代码 |
| 16 | `exec_standard_no` | character varying | 64 | — | — | 否 | 否 | — | 执行标准编码 |
| 17 | `exec_standard_name` | character varying | 128 | — | — | 否 | 否 | — | 执行标准名称 |
| 18 | `clin_pathway_level_code` | character varying | 64 | — | — | 否 | 否 | — | 临床路径等级代码 |
| 19 | `clin_pathway_level_no` | character varying | 64 | — | — | 否 | 否 | — | 临床路径等级编码 |
| 20 | `clin_pathway_level_name` | character varying | 128 | — | — | 否 | 否 | — | 临床路径等级名称 |
| 21 | `standard_disease_id` | character varying | 64 | — | — | 否 | 否 | — | 标准病种ID |
| 22 | `standard_disease_no` | character varying | 64 | — | — | 否 | 否 | — | 标准病种编码 |
| 23 | `standard_disease_name` | character varying | 128 | — | — | 否 | 否 | — | 标准病种名称 |
| 24 | `inp_day_upper_limit` | integer | — | 32 | 0 | 否 | 否 | — | 住院日下限 |
| 25 | `inp_day_lower_limit` | integer | — | 32 | 0 | 否 | 否 | — | 住院日上限 |
| 26 | `surg_day_upper_limit` | integer | — | 32 | 0 | 否 | 否 | — | 手术日下限 |
| 27 | `surg_day_lower_limit` | integer | — | 32 | 0 | 否 | 否 | — | 手术日上限 |
| 28 | `charge_upper_limit` | numeric | — | 16 | 4 | 否 | 否 | — | 费用下限 |
| 29 | `charge_day_lower_limit` | numeric | — | 16 | 4 | 否 | 否 | — | 费用上限 |
| 30 | `oprt_by_no` | character varying | 64 | — | — | 否 | 否 | — | 操作员编码 |
| 31 | `oprt_by_name` | character varying | 128 | — | — | 否 | 否 | — | 操作员名称 |
| 32 | `oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 操作时间 |
| 33 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态 |
| 34 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 35 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 36 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | 逻辑删除 |
| 37 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源创建日期时间 |
| 38 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 源修改日期时间 |
| 39 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 目标创建日期时间 |
| 40 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 目标修改日期时间 |
| 41 | `local_table_created_at` | character varying | 64 | — | — | 否 | 否 | — | 本地时间戳 |
| 42 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；42 列，主键 clin_pathway_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
