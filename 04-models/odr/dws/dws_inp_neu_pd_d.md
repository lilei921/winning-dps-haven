# dws_inp_neu_pd_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_neu_pd_d` |
| 对象类型 | TABLE |
| 表注释 | dws_神经系统(neu)_帕金森病日粒度业务表 |
| 字段数 | 39 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `encounter_id` |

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
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `admission_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 15 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 16 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 |
| 17 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术操作代理键 |
| 18 | `oper_code` | character varying | 64 | — | — | 否 | 否 | — | 手术操作代码 |
| 19 | `oper_name` | character varying | 256 | — | — | 否 | 否 | — | 手术操作名称 |
| 20 | `oper_type_name` | character varying | 128 | — | — | 否 | 否 | — | 手术类型 |
| 21 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 22 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 23 | `hoehn_yahr_stage` | character varying | 32 | — | — | 否 | 否 | — | Hoehn-Yahr分期 |
| 24 | `updrs_score` | numeric | — | 10 | 2 | 否 | 否 | — | UPDRS评分 |
| 25 | `mmse_score` | numeric | — | 10 | 2 | 否 | 否 | — | MMSE评分 |
| 26 | `moca_score` | numeric | — | 10 | 2 | 否 | 否 | — | MoCA评分 |
| 27 | `pd_stddx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | MDS或中国PD诊断标准使用住院帕金森病患者标志 |
| 28 | `pd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院帕金森病患者标志 |
| 29 | `pd_mrict_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 头颅MRI或CT检查完成住院帕金森病患者标志 |
| 30 | `pd_ldopa_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急性左旋多巴试验评测完成住院帕金森病患者标志 |
| 31 | `pd_hyst_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床分期完成住院帕金森病患者标志 |
| 32 | `pd_updrs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全面神经功能缺损评估完成住院帕金森病患者标志 |
| 33 | `pd_mcscr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 运动并发症筛查完成住院帕金森病患者标志 |
| 34 | `pd_cogscr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 认知功能障碍筛查完成住院帕金森病患者标志 |
| 35 | `pd_ohscr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 体位性低血压筛查完成住院帕金森病患者标志 |
| 36 | `pd_mc_dbs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DBS适应症筛选评估完成合并运动并发症住院帕金森病患者标志 |
| 37 | `pd_mc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 合并运动并发症住院帕金森病患者标志 |
| 38 | `pd_rehab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复评估完成住院帕金森病患者标志 |
| 39 | `pd_adscr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 焦虑抑郁症状筛查完成住院帕金森病患者标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；39 列，主键 hosp_scope_soid, sys_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
