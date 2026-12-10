# dws_hai_hh_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_hai_hh_d` |
| 对象类型 | TABLE |
| 表注释 | dws_手卫生观察表 |
| 字段数 | 29 |
| 主键 | `observation_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 6 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 8 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 9 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 10 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 11 | `observation_id` | character varying | 64 | — | — | 是 | 是 | — | 观察时机标识 |
| 12 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 13 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 14 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 15 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 16 | `observation_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 观察时间 |
| 17 | `stat_date` | date | — | — | — | 否 | 否 | — | 统计日期 |
| 18 | `staff_type` | character varying | 64 | — | — | 否 | 否 | — | 工作人员类别 |
| 19 | `profession_category` | character varying | 64 | — | — | 否 | 否 | — | 职业类别 |
| 20 | `hh_indication_code` | character varying | 64 | — | — | 否 | 否 | — | 手卫生指征代码 |
| 21 | `hh_indication_name` | character varying | 128 | — | — | 否 | 否 | — | 手卫生指征名称 |
| 22 | `disinfection_type_code` | character varying | 64 | — | — | 否 | 否 | — | 消毒类型代码 |
| 23 | `disinfection_type_name` | character varying | 128 | — | — | 否 | 否 | — | 消毒类型名称 |
| 24 | `key_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重点科室标志 |
| 25 | `hh_survey_execute_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执行调查标志(统计) |
| 26 | `hh_survey_pass_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 调查合格标志(统计) |
| 27 | `hh_observation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手卫生观察标志；1:是,0:否；TAG物化：属于手卫生监测观察的时机 |
| 28 | `hh_performed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实际执行手卫生标志；1:是,0:否；TAG物化：该观察时机中工作人员实际执行手卫生操作 |
| 29 | `hh_correct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手卫生执行正确标志；1:是,0:否；TAG物化：方法、步骤、时长均符合 WS/T 313-2019 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；29 列，主键 observation_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
