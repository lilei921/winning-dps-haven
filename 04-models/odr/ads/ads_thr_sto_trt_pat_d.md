# ads_thr_sto_trt_pat_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_thr_sto_trt_pat_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_口腔(den)_口腔诊疗患者去重明细表 |
| 字段数 | 17 |
| 主键 | `hospital_soid`, `dental_treat_id`, `pat_id`, `sys_soid`, `time_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（口腔诊疗完成时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `pat_id` | character varying | 64 | — | — | 是 | 是 | — | 患者标识 |
| 8 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 9 | `dental_treat_id` | character varying | 64 | — | — | 是 | 是 | — | 口腔诊疗操作标识 |
| 10 | `dental_treat_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 口腔诊疗类型代理键 |
| 11 | `ortho_gingivitis_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ortho_gingivitis_1y_flag筛选标志 |
| 12 | `orthodontic_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | orthodontic_treat_flag筛选标志 |
| 13 | `ortho_demineral_1y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ortho_demineral_1y_flag筛选标志 |
| 14 | `scaling_bleed_2h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | scaling_bleed_2h_flag筛选标志 |
| 15 | `supragingival_scaling_flag` | numeric | — | 4 | 0 | 否 | 否 | — | supragingival_scaling_flag筛选标志 |
| 16 | `perio_abscess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | perio_abscess_flag筛选标志 |
| 17 | `periodontal_scaling_flag` | numeric | — | 4 | 0 | 否 | 否 | — | periodontal_scaling_flag筛选标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；17 列，主键 hospital_soid, dental_treat_id, pat_id, sys_soid, time_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
