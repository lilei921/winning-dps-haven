# ads_inp_ltx_fup_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_ltx_fup_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)_肝脏移植术后随访结果汇总表（含疾病分层） |
| 字段数 | 30 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（随访） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（住院就诊当前科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生维度键 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 10 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 11 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 12 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 13 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 14 | `survival_1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1年随访窗口内存活肝脏移植受者人次 |
| 15 | `survival_3y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后3年随访窗口内存活肝脏移植受者人次 |
| 16 | `survival_5y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后5年随访窗口内存活肝脏移植受者人次 |
| 17 | `dfs_1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1年随访窗口内无病生存肝脏移植受者人次 |
| 18 | `dfs_3y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后3年随访窗口内无病生存肝脏移植受者人次 |
| 19 | `dfs_5y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后5年随访窗口内无病生存肝脏移植受者人次 |
| 20 | `lost_to_followup_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 失访肝脏移植受者随访记录人次 |
| 21 | `effective_followup_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肝脏移植受者随访记录有效随访次数 |
| 22 | `benign_survival_1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1年随访窗口内存活良性肝病肝脏移植受者人次 |
| 23 | `benign_survival_3y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后3年随访窗口内存活良性肝病肝脏移植受者人次 |
| 24 | `benign_survival_5y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后5年随访窗口内存活良性肝病肝脏移植受者人次 |
| 25 | `hcc_survival_1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1年随访窗口内存活肝癌肝脏移植受者人次 |
| 26 | `hcc_survival_3y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后3年随访窗口内存活肝癌肝脏移植受者人次 |
| 27 | `hcc_survival_5y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后5年随访窗口内存活肝癌肝脏移植受者人次 |
| 28 | `hcc_dfs_1y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后1年随访窗口内无病生存肝癌肝脏移植受者人次 |
| 29 | `hcc_dfs_3y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后3年随访窗口内无病生存肝癌肝脏移植受者人次 |
| 30 | `hcc_dfs_5y_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后5年随访窗口内无病生存肝癌肝脏移植受者人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；30 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
