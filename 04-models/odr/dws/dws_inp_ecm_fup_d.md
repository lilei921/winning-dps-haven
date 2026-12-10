# dws_inp_ecm_fup_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_ecm_fup_d` |
| 对象类型 | TABLE |
| 表注释 | dws_专科治疗(thr)_体外膜肺氧合技术出院随访完成业务表 |
| 字段数 | 26 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid`, `followup_at`, `ecmo_run_id` |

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
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `ecmo_run_id` | character varying | 64 | — | — | 是 | 是 | — | ECMO治疗记录标识 |
| 15 | `followup_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 随访时间 |
| 16 | `ecmo_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | ECMO治疗开始时间 |
| 17 | `followup_id` | character varying | 64 | — | — | 否 | 否 | — | 随访记录标识 |
| 18 | `followup_window_code` | character varying | 64 | — | — | 否 | 否 | — | 随访窗口代码 |
| 19 | `followup_status_code` | character varying | 64 | — | — | 否 | 否 | — | 随访状态代码 |
| 20 | `followup_status_name` | character varying | 128 | — | — | 否 | 否 | — | 随访状态名称 |
| 21 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 |
| 22 | `ecmo_followup_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ECMO随访完成标志 |
| 23 | `fup_window_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ECMO术后满30天随访期标志 |
| 24 | `death_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ECMO术后30天内死亡标志 |
| 25 | `fup_window_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ECMO术后满1年随访期标志 |
| 26 | `survival_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ECMO术后1年存活标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，主键 encounter_id, hosp_scope_soid, sys_soid, followup_at, ecmo_run_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
