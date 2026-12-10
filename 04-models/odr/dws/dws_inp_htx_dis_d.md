# dws_inp_htx_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_htx_dis_d` |
| 对象类型 | TABLE |
| 表注释 | dws_心脏移植(htx)_心脏移植技术住院出院及院内死亡质控业务表 |
| 字段数 | 35 |
| 主键 | `encounter_id`, `sys_soid`, `hosp_scope_soid` |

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
| 14 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 15 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 16 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 17 | `surgery_id` | character varying | 64 | — | — | 否 | 否 | — | 手术标识 |
| 18 | `main_oper_code` | character varying | 64 | — | — | 否 | 否 | — | 主手术操作编码 |
| 19 | `main_oper_name` | character varying | 256 | — | — | 否 | 否 | — | 主手术操作名称 |
| 20 | `htx_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心脏移植手术标志 |
| 21 | `donor_ischemia_minutes` | numeric | — | 19 | 4 | 否 | 否 | — | 供体心脏缺血时间分钟数 |
| 22 | `post_mv_hours` | numeric | — | 19 | 4 | 否 | 否 | — | 术后机械通气小时数 |
| 23 | `discharged_way_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院方式代理键 |
| 24 | `discharged_way_no` | character varying | 64 | — | — | 否 | 否 | — | 出院方式编码 |
| 25 | `discharged_way_name` | character varying | 128 | — | — | 否 | 否 | — | 出院方式名称 |
| 26 | `death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 死亡标志 |
| 27 | `ethics_approval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 伦理委员会决议通过标志 |
| 28 | `preop_inv_pap_monitor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前有创肺动脉压监测标志 |
| 29 | `preop_cpet_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前CPET检查标志 |
| 30 | `donor_ischemia_le_6h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 供体心脏缺血时间≤6小时标志 |
| 31 | `ecmo_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中术后ECMO使用标志 |
| 32 | `iabp_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中术后IABP使用标志 |
| 33 | `crrt_use_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中术后CRRT使用标志 |
| 34 | `post_mv_le_48h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后机械通气时间≤48小时标志 |
| 35 | `post_complication_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后并发症标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；35 列，主键 encounter_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
