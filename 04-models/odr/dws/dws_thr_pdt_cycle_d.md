# dws_thr_pdt_cycle_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_thr_pdt_cycle_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_腹膜透析连续治疗周期业务表 |
| 字段数 | 26 |
| 主键 | `hosp_scope_soid`, `pd_start_at`, `person_id`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `person_id` | character varying | 64 | — | — | 是 | 是 | — | 患者标识 |
| 13 | `dialysis_patient_id` | character varying | 64 | — | — | 否 | 否 | — | 透析患者登记标识 |
| 14 | `pdt_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 透析科室代理键 |
| 15 | `pdt_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 透析科室标识 |
| 16 | `pdt_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 透析科室编号 |
| 17 | `pdt_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 透析科室名称 |
| 18 | `pd_start_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 腹膜透析开始时间 |
| 19 | `last_pd_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 末次腹膜透析时间 |
| 20 | `pd_exit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 腹膜透析退出时间 |
| 21 | `pd_treatment_months` | numeric | — | 19 | 4 | 否 | 否 | — | 腹膜透析治疗月数 |
| 22 | `exit_reason_code` | character varying | 64 | — | — | 否 | 否 | — | 退出原因代码 |
| 23 | `exit_reason_name` | character varying | 128 | — | — | 否 | 否 | — | 退出原因名称 |
| 24 | `dialysis_status_code` | character varying | 64 | — | — | 否 | 否 | — | 透析状态代码 |
| 25 | `dialysis_status_name` | character varying | 128 | — | — | 否 | 否 | — | 透析状态名称 |
| 26 | `pd_exit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 腹透退出标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，主键 hosp_scope_soid, pd_start_at, person_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
