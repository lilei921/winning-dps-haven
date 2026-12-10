# ads_inp_order_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_order_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)_住院医嘱汇总表 |
| 字段数 | 26 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（医嘱开立时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 11 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 12 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生维度键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 15 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 16 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 17 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别维度键 |
| 18 | `order_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医嘱类型维度键 |
| 19 | `antibiotic_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 抗菌药物分级维度键 |
| 20 | `prescribing_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立科室维度键 |
| 21 | `prescribing_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立病区维度键 |
| 22 | `prescribing_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开立医生维度键 |
| 23 | `long_order_stop_same_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 长期医嘱当日终止数 |
| 24 | `long_order_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 长期医嘱总数 |
| 25 | `special_antibiotic_consult_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 特殊级抗菌药物有会诊医嘱数 |
| 26 | `special_antibiotic_order_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 特殊级抗菌药物医嘱总数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
