# dws_inp_obs_neo_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_obs_neo_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院(inp)_产科新生儿信息 |
| 字段数 | 31 |
| 主键 | `newborn_sno`, `hosp_scope_soid`, `sys_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 4 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 13 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 14 | `newborn_sno` | numeric | — | 16 | 0 | 是 | 是 | — | 新生儿序号 |
| 15 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识（新生儿） |
| 16 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联dim_dept |
| 17 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 18 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 19 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 20 | `birth_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出生时间 主要统计时间 |
| 21 | `birth_weight` | numeric | — | 8 | 0 | 否 | 否 | — | 出生体重 单位：g |
| 22 | `gestational_week_birth` | numeric | — | 16 | 0 | 否 | 否 | — | 出生孕周 出生时的孕周 |
| 23 | `apgar_1min_score` | numeric | — | 16 | 0 | 否 | 否 | — | 1分钟Apgar评分 0-10分 |
| 24 | `apgar_5min_score` | numeric | — | 16 | 0 | 否 | 否 | — | 5分钟Apgar评分 0-10分 |
| 25 | `apgar_10min_score` | numeric | — | 16 | 0 | 否 | 否 | — | 10分钟Apgar评分 0-10分 |
| 26 | `gender_code` | character varying | 32 | — | — | 否 | 否 | — | 新生儿性别代码 |
| 27 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 新生儿性别名称 |
| 28 | `live_birth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 活产儿标志 1:是（妊娠满28周及以上或出生体重达1000g及以上且娩出后有心跳呼吸脐带搏动肌张力4项之一）,0:否 |
| 29 | `term_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 足月标志 1:是（分娩孕周≥37周）,0:否 |
| 30 | `macrosomia_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 巨大儿标志 1:是（出生体重≥4000g）,0:否 |
| 31 | `apgar_5min_lt7_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 5分钟Apgar评分<7分标志 1:是（出生后5分钟Apgar评分<7分）,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；31 列，主键 newborn_sno, hosp_scope_soid, sys_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
