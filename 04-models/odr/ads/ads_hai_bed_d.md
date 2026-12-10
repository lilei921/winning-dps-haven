# ads_hai_bed_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_hai_bed_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_医院感染(hai)_住院患者器械与床位日快照 |
| 字段数 | 45 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（快照日期） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 院区范围标识 |
| 8 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 9 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 10 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 11 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 14 | `src_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表数据加载时间 |
| 15 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 16 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 17 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 18 | `census_date` | date | — | — | — | 否 | 否 | — | 统计日期 |
| 19 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 20 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 21 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 22 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 23 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 24 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 25 | `inp_days` | numeric | — | 19 | 4 | 否 | 否 | — | 在院日数 |
| 26 | `actual_bed_no` | character varying | 64 | — | — | 否 | 否 | — | 实际床位号 |
| 27 | `bed_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 床位病区名称 |
| 28 | `cvc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CVC标志 |
| 29 | `cvc_device_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CVC器械标志 |
| 30 | `picc_device_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PICC器械标志 |
| 31 | `port_device_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输液港器械标志 |
| 32 | `umbili_device_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脐静脉器械标志 |
| 33 | `ventilator_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 呼吸机标志 |
| 34 | `urinary_catheter_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 导尿管标志 |
| 35 | `tracheal_tube_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 气管插管标志 |
| 36 | `gastro_catheter_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胃管标志 |
| 37 | `gi_tube_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胃肠管标志 |
| 38 | `physical_restraint_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 约束标志 |
| 39 | `neo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿标志 |
| 40 | `open_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 开放床位标志 |
| 41 | `bed_day_count` | numeric | — | 19 | 4 | 否 | 否 | — | 实际占用床日数（日级，通常一行一日取1） |
| 42 | `cvc_day_count` | numeric | — | 19 | 4 | 否 | 否 | — | 中央血管导管使用天数（日级） |
| 43 | `ventilator_day_count` | numeric | — | 19 | 4 | 否 | 否 | — | 有创呼吸机使用天数（日级） |
| 44 | `urinary_catheter_day_count` | numeric | — | 19 | 4 | 否 | 否 | — | 导尿管使用天数（日级） |
| 45 | `hai_prevalence_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医院感染现患标志；1:是,0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；45 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
