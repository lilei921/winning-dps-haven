# dws_medtech_recog_rec_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_recog_rec_d` |
| 对象类型 | TABLE |
| 表注释 | dws_检查检验(MEDTECH)_检查检验互认原始记录表 |
| 字段数 | 29 |
| 主键 | `sys_soid`, `recog_rec_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `recog_rec_id` | character varying | 64 | — | — | 是 | 是 | — | 互认记录标识 |
| 13 | `report_id` | character varying | 64 | — | — | 否 | 否 | — | 报告标识 |
| 14 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 15 | `recog_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 互认发生时间 |
| 16 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告时间 |
| 17 | `recog_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 互认确认时间 |
| 18 | `exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检查标志 |
| 19 | `lab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验标志 |
| 20 | `source_hosp_code` | character varying | 64 | — | — | 否 | 否 | — | 来源医疗机构编码 |
| 21 | `source_hosp_name` | character varying | 256 | — | — | 否 | 否 | — | 来源医疗机构名称 |
| 22 | `recog_status` | character varying | 32 | — | — | 否 | 否 | — | 互认状态 |
| 23 | `recog_oper_id` | character varying | 64 | — | — | 否 | 否 | — | 审核操作人员ID |
| 24 | `mutual_recog_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检查检验结果互认采纳标志 |
| 25 | `mutual_scope_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检查检验结果互认适用范围标志 |
| 26 | `inhosp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院患者标识 |
| 27 | `outhosp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊患者标识 |
| 28 | `dept_code` | character varying | 64 | — | — | 否 | 否 | — | 申请科室编码 |
| 29 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 申请科室名称 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；29 列，主键 sys_soid, recog_rec_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
