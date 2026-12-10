# ads_et_trauma_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_et_trauma_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_急诊(et)_急诊创伤明细表 |
| 字段数 | 23 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（创伤接诊时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `et_trauma_id` | character varying | 64 | — | — | 否 | 否 | — | 创伤记录ID（去重业务主键） |
| 8 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 9 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 10 | `trauma_adm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创伤就诊时间 |
| 11 | `surgery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 12 | `trauma_adm_to_surg_min` | numeric | — | 19 | 2 | 否 | 否 | — | 创伤就诊至手术时长（分钟） |
| 13 | `trauma_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 创伤量化评估标志 |
| 14 | `trauma_assess_score` | numeric | — | 19 | 2 | 否 | 否 | — | 创伤评分 |
| 15 | `severe_trauma_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重创伤标志 |
| 16 | `survive_24h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 24h存活标志 |
| 17 | `surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术标志 |
| 18 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 19 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 20 | `valid_trauma_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有效创伤标志 |
| 21 | `severe_trauma_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 严重创伤手术标志 |
| 22 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 23 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
