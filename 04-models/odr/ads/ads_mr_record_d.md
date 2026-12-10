# ads_mr_record_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_mr_record_d` |
| 对象类型 | TABLE |
| 表注释 | ads_病历(mr)_记录时效汇总表 |
| 字段数 | 20 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg4_mdt_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前完成多学科讨论的四级手术例数 |
| 2 | `key_record_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 关键诊疗行为相关记录完整的住院患者数 |
| 3 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 5 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（记录时间） |
| 6 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 7 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 8 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 9 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 10 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 11 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 12 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 13 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 14 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 15 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生维度键 |
| 16 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 17 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 18 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 19 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别维度键 |
| 20 | `surgery_day_handover_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 四级手术当日床旁交接班数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；20 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
