# dws_inp_bseed_fup_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_bseed_fup_d` |
| 对象类型 | TABLE |
| 表注释 | 放射性粒子植入术后随访完成业务表 |
| 字段数 | 33 |
| 主键 | `sys_soid`, `followup_at`, `hosp_scope_soid`, `encounter_id` |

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
| 14 | `followup_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 随访时间 |
| 15 | `procedure_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 治疗执行时间 |
| 16 | `followup_id` | character varying | 64 | — | — | 否 | 否 | — | 随访记录标识 |
| 17 | `followup_status_code` | character varying | 64 | — | — | 否 | 否 | — | 随访状态代码 |
| 18 | `followup_source` | character varying | 64 | — | — | 否 | 否 | — | 随访来源 |
| 19 | `recist_result_code` | character varying | 64 | — | — | 否 | 否 | — | RECIST评价结果代码 |
| 20 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 |
| 21 | `procedure_id` | character varying | 64 | — | — | 否 | 否 | — | 治疗操作标识 |
| 22 | `bseed_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射性粒子植入治疗标志 |
| 23 | `bseed_fup_window_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 粒子植入术后随访期标志 |
| 24 | `bseed_effective_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 粒子植入治疗有效标志 |
| 25 | `fup_window_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 粒子植入术后满30天随访期标志 |
| 26 | `death_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 粒子植入术后30天内死亡标志 |
| 27 | `fup_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 粒子植入随访完成标志 |
| 28 | `fup_window_2m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 粒子植入术后满2个月随访期标志 |
| 29 | `survival_2m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 粒子植入术后2个月存活标志 |
| 30 | `fup_window_6m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 粒子植入术后满6个月随访期标志 |
| 31 | `survival_6m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 粒子植入术后6个月存活标志 |
| 32 | `fup_window_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 粒子植入术后满1年随访期标志 |
| 33 | `survival_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 粒子植入术后1年存活标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；33 列，主键 sys_soid, followup_at, hosp_scope_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
