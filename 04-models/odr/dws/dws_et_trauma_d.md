# dws_et_trauma_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_et_trauma_d` |
| 对象类型 | TABLE |
| 表注释 | dws_急诊急救(et)_急诊创伤日表 |
| 字段数 | 37 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `et_trauma_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 院区范围标识，主键1 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统范围标识，主键2 |
| 3 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 4 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 6 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志，1:是,0:否 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志，1:删除,0:正常 |
| 8 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统 |
| 9 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识，关联 DWS_OP_ENCOUNTER_D |
| 10 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识，关联 DWS_OP_ENCOUNTER_D |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键，关联 dim_encounter_type |
| 12 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 13 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 14 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称，急诊/门诊/住院/体检等 |
| 15 | `et_trauma_id` | character varying | 64 | — | — | 是 | 是 | — | 急诊创伤记录标识 |
| 16 | `trauma_adm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创伤就诊时间，主要统计时间 |
| 17 | `surgery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 开始手术时间 |
| 18 | `trauma_adm_to_surg_min` | numeric | — | 8 | 2 | 否 | 否 | — | 就诊至手术时长(分钟)，手术时间-就诊时间;限严重创伤 |
| 19 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键，dim_hospital |
| 20 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 21 | `hospital_name` | character varying | 128 | — | — | 否 | 否 | — | 医疗机构名称 |
| 22 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键，dim_dept |
| 23 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 24 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 25 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 26 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键，dim_doctor |
| 27 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 28 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编号 |
| 29 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 医生名称 |
| 30 | `trauma_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 创伤量化评估标志，1:完成评估,0:未评估;ISS/RTS/TRISS |
| 31 | `trauma_assess_score` | numeric | — | 8 | 2 | 否 | 否 | — | 创伤量化评估分值，ISS/RTS评分值 |
| 32 | `severe_trauma_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重创伤标志，1:是,0:否;ISS>=16或临床判定 |
| 33 | `survive_24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 24小时存活标志，1:存活超24h,0:24h内死亡 |
| 34 | `surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术标志，1:行手术,0:未手术 |
| 35 | `valid_trauma_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有效创伤病例标志，1:有效,0:排除 |
| 36 | `severe_trauma_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重创伤手术标志，1:严重创伤且手术,0:否 |
| 37 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；37 列，主键 hosp_scope_soid, sys_soid, et_trauma_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
