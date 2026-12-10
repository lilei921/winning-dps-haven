# ads_od_inp_encounter_cp_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_inp_encounter_cp_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_运营决策(od)_住院临床路径汇总表 |
| 字段数 | 14 |
| 主键 | `time_key`, `sys_soid`, `hospital_soid`, `hospital_key`, `dept_key`, `clin_pathway_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（出院出区时间discharged_from_ward_at） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 科室维度键（current_dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `clin_pathway_key` | numeric | — | 19 | 0 | 是 | 是 | — | 临床路径维度键（clin_pathway_key） |
| 8 | `cp_eligible_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床路径符合例数（eligible_cp_flag=1） |
| 9 | `cp_enter_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床路径入径例数（cp_enter_flag=1，各CP率分母） |
| 10 | `cp_finish_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床路径完成例数（cp_finish_flag=1） |
| 11 | `cp_exit_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床路径退出例数（cli_path_exec_status_name=退出） |
| 12 | `cp_cure_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床路径治愈好转例数（cp_cure_flag=1或cp_turnaround_flag=1） |
| 13 | `cp_death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床路径死亡例数（cp_death_flag=1） |
| 14 | `cp_variation_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床路径变异例数（cp_variation_flag=1） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；14 列，主键 time_key, sys_soid, hospital_soid, hospital_key, dept_key, clin_pathway_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
