# ads_inp_death_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_death_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)_死亡病例管理汇总表 |
| 字段数 | 27 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（死亡时间） |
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
| 18 | `nursing_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院护理级别维度键 |
| 19 | `death_discussion_5d_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 死亡5日内完成讨论数 |
| 20 | `death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院死亡人数 |
| 21 | `med_admin_dth_disc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 医务部门组织死亡讨论数 |
| 22 | `medical_dispute_death_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 纠纷死亡病例数 |
| 23 | `dept_director_chair_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 科主任主持死亡讨论数 |
| 24 | `death_record_uploaded_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 死亡患者病案上传数 |
| 25 | `death_record_required_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 应上传死亡病案总数 |
| 26 | `surgery_lv4_death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 四级手术死亡数 |
| 27 | `surgery_lv3_death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 三级手术死亡数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
