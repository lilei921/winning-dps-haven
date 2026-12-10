# ads_outp_visit_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_outp_visit_d` |
| 对象类型 | TABLE |
| 表注释 | ADS层-门诊就诊人次汇总表 |
| 字段数 | 18 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（就诊） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生维度键 |
| 8 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 9 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 10 | `vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊就诊人次 |
| 11 | `emr_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用电子病历的门诊就诊人次 |
| 12 | `std_dx_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用标准诊断的门诊就诊人次 |
| 13 | `ntr_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 营养门诊诊疗总人次 |
| 14 | `ntr_cpl_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 营养门诊诊疗投诉发生人次 |
| 15 | `op_drug_pat_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊用药患者人次数（drug_use_flag=1且encounter_type_code=138138） |
| 16 | `emg_drug_pat_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 急诊用药患者人次数（drug_use_flag=1且encounter_type_code=138139） |
| 17 | `ntr_emm_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成能量代谢测定的营养门诊患者人次 |
| 18 | `ntr_bca_vis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成人体成分分析的营养门诊患者人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；18 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
