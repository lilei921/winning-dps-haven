# dim_diet_type

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_diet_type` |
| 对象类型 | TABLE |
| 表注释 | dim_临床营养(ntr)_医疗膳食类型维度 |
| 字段数 | 11 |
| 主键 | `hosp_scope_soid`, `diet_type_no`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；关联维度：dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 6 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 7 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志；1:当前有效,0:非当前 |
| 8 | `diet_type_key` | numeric | — | 19 | 0 | 否 | 是 | — | 膳食类型代理键；由 SEQ_DIM_DIET_TYPE 生成 |
| 9 | `diet_type_code` | character varying | 64 | — | — | 否 | 否 | — | 膳食类型代码；标准代码：DTRG/DTSF/DTSL/DTLQ/DTDM/DTLP/DTLPU |
| 10 | `diet_type_no` | character varying | 64 | — | — | 是 | 是 | — | 膳食类型编码；业务编码，主键组成部分 |
| 11 | `diet_type_name` | character varying | 128 | — | — | 否 | 否 | — | 膳食类型名称；普通膳食/软食/半流质饮食/流质饮食/糖尿病膳食/限制蛋白质膳食/低嘌呤膳食 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；11 列，主键 hosp_scope_soid, diet_type_no, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
