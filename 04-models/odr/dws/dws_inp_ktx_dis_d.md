# dws_inp_ktx_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_ktx_dis_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院诊疗(inp)_肾脏移植技术住院出院及术后结局质控业务表 |
| 字段数 | 39 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `encounter_id` |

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
| 17 | `main_surgery_id` | character varying | 64 | — | — | 否 | 否 | — | 主手术标识 |
| 18 | `main_oper_code` | character varying | 64 | — | — | 否 | 否 | — | 主手术操作编码 |
| 19 | `main_oper_name` | character varying | 256 | — | — | 否 | 否 | — | 主手术操作名称 |
| 20 | `ktx_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肾脏移植手术标志 |
| 21 | `warm_ischemia_minutes` | numeric | — | 19 | 4 | 否 | 否 | — | 热缺血时间分钟数 |
| 22 | `cold_ischemia_hours` | numeric | — | 19 | 4 | 否 | 否 | — | 冷缺血时间小时数 |
| 23 | `donor_type_code` | character varying | 64 | — | — | 否 | 否 | — | 供体类型代码 |
| 24 | `donor_type_name` | character varying | 128 | — | — | 否 | 否 | — | 供体类型名称 |
| 25 | `donor_relationship_code` | character varying | 64 | — | — | 否 | 否 | — | 供受者关系代码 |
| 26 | `donor_relationship_name` | character varying | 128 | — | — | 否 | 否 | — | 供受者关系名称 |
| 27 | `postop_creatinine_1w_umol_l` | numeric | — | 19 | 4 | 否 | 否 | — | 术后一周血肌酐 |
| 28 | `discharged_way_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院方式代理键 |
| 29 | `discharged_way_no` | character varying | 64 | — | — | 否 | 否 | — | 出院方式编码 |
| 30 | `discharged_way_name` | character varying | 128 | — | — | 否 | 否 | — | 出院方式名称 |
| 31 | `death_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后30天内死亡标志 |
| 32 | `warm_ischemia_le_10m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 热缺血时间≤10分钟标志 |
| 33 | `cold_ischemia_le_24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 冷缺血时间≤24小时标志 |
| 34 | `living_related_donor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 亲属间活体捐献标志 |
| 35 | `donor_major_comp_30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 捐献者术后30天内重大并发症标志 |
| 36 | `dgf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 移植肾功能延迟恢复标志 |
| 37 | `vasc_comp_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1年内血管并发症标志 |
| 38 | `acute_rejection_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后1年内急性排斥反应标志 |
| 39 | `infection_100d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后100天内感染标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；39 列，主键 hosp_scope_soid, sys_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
