# dws_hai_bed_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_hai_bed_d` |
| 对象类型 | TABLE |
| 表注释 | dws_院感患者占床快照表 |
| 字段数 | 43 |
| 主键 | `hosp_scope_soid`, `encounter_id`, `snapshot_at`, `sys_soid` |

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
| 11 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 12 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 13 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 14 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 15 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间 |
| 16 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 17 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 18 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 19 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 20 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 21 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 22 | `census_date` | date | — | — | — | 否 | 否 | — | 在院日期 |
| 23 | `inp_days` | numeric | — | — | — | 否 | 否 | — | 住院天数 |
| 24 | `actual_bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床位编号 |
| 25 | `bed_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 病区名称 |
| 26 | `cvc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血管导管使用标志（复合） |
| 27 | `cvc_device_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CVC使用标志 |
| 28 | `picc_device_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PICC使用标志 |
| 29 | `port_device_flag` | numeric | — | 4 | 0 | 否 | 否 | — | PORT使用标志 |
| 30 | `umbili_device_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脐静脉导管使用标志 |
| 31 | `ventilator_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有创呼吸机使用标志 |
| 32 | `urinary_catheter_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 导尿管使用标志 |
| 33 | `tracheal_tube_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 气管插管使用标志 |
| 34 | `gastro_catheter_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胃管使用标志 |
| 35 | `gi_tube_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肠内营养管使用标志 |
| 36 | `physical_restraint_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 约束带使用标志 |
| 37 | `neo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新生儿标志 |
| 38 | `open_bed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 开放床位标志 |
| 39 | `bed_day_count` | numeric | — | 19 | 4 | 否 | 否 | — | 实际占用床日数；日级床日度量；通常一行一日取1，用于 IP_WDT_MON_BED_DAY |
| 40 | `cvc_day_count` | numeric | — | 19 | 4 | 否 | 否 | — | 中央血管导管使用天数；血管导管累计使用天数；由 CVC_FLAG/CVC_DEVICE_FLAG 等口径前置计算 |
| 41 | `ventilator_day_count` | numeric | — | 19 | 4 | 否 | 否 | — | 有创呼吸机使用天数；有创呼吸机累计使用天数；由 VENTILATOR_FLAG 口径前置计算 |
| 42 | `urinary_catheter_day_count` | numeric | — | 19 | 4 | 否 | 否 | — | 导尿管使用天数；导尿管累计使用天数；由 URINARY_CATHETER_FLAG 口径前置计算 |
| 43 | `hai_prevalence_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医院感染现患标志；1:是,0:否；TAG物化：每日0点在院且处于医院感染状态 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；43 列，主键 hosp_scope_soid, encounter_id, snapshot_at, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
