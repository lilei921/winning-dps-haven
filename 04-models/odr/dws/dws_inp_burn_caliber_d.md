# dws_inp_burn_caliber_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_burn_caliber_d` |
| 对象类型 | TABLE |
| 表注释 | 烧伤患者出院口径前置表 |
| 字段数 | 24 |
| 主键 | `sys_soid`, `encounter_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；关联 dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳；源表更新时间 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；业务系统来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；1:删除,0:正常 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间；记录创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间；记录最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；ETL装载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识；业务主键，来源HIS.IP_DISCHARGE/EMR |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识；患者源系统标识 |
| 14 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键；关联 dim_dept |
| 15 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 16 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 17 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 18 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间；出院统计时间；与清单事件时间字段 discharge_date 对应；无需单独STAT_DATE |
| 19 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间；死亡统计时间；与清单事件时间字段 death_date 对应；院内死亡时非空 |
| 20 | `burn_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 烧伤科标志；1:是(所属科室为烧伤科),0:否; DICT物化:DICT_DEPT.科室 = 烧伤科 |
| 21 | `delayed_resuscitation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 延迟复苏标志；1:是(烧伤患者入院后延迟接受液体复苏治疗),0:否; TAG物化:delayed_resuscitation_flag = 1 |
| 22 | `tracheotomy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 气管切开标志；1:是(烧伤患者住院期间行气管切开),0:否; TAG物化:tracheotomy_flag = 1 |
| 23 | `ventilation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 机械通气标志；1:是(烧伤患者住院期间使用呼吸机含无创或有创),0:否; TAG物化:ventilation_flag = 1 |
| 24 | `burn_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 烧伤死亡标志；1:是(住院烧伤患者院内死亡),0:否; 由DEATH_AT非空派生 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；24 列，主键 sys_soid, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
