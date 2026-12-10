# ads_oper_opo_txpl_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_oper_opo_txpl_d` |
| 对象类型 | TABLE |
| 表注释 | ads_手术(oper)_器官移植手术执行汇总表 |
| 字段数 | 29 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 9 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 10 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主管医生维度键 |
| 11 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 12 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 13 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 14 | `surgeon_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医师维度键 |
| 15 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 术种维度键 |
| 16 | `oper_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术级别维度键 |
| 17 | `oper_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术类型维度键 |
| 18 | `organ_txpl_oper_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 器官移植手术患者人次 |
| 19 | `organ_txpl_pnf_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 年度器官移植PNF病例人次 |
| 20 | `organ_txpl_dgf_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 年度器官移植DGF病例人次 |
| 21 | `organ_txpl_dbd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | DBD来源器官移植患者人次 |
| 22 | `organ_txpl_dcd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | DCD来源器官移植患者人次 |
| 23 | `organ_txpl_dbcd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | DBCD来源器官移植患者人次 |
| 24 | `organ_txpl_dbd_pnf_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 年度DBD来源器官移植PNF病例人次 |
| 25 | `organ_txpl_dcd_pnf_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 年度DCD来源器官移植PNF病例人次 |
| 26 | `organ_txpl_dbcd_pnf_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 年度DBCD来源器官移植PNF病例人次 |
| 27 | `organ_txpl_dbd_dgf_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 年度DBD来源器官移植DGF病例人次 |
| 28 | `organ_txpl_dcd_dgf_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 年度DCD来源器官移植DGF病例人次 |
| 29 | `organ_txpl_dbcd_dgf_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 年度DBCD来源器官移植DGF病例人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；29 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
