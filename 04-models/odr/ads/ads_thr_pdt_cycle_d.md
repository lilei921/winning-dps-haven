# ads_thr_pdt_cycle_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_thr_pdt_cycle_d` |
| 对象类型 | TABLE |
| 表注释 | ads_治疗服务(thr)_腹膜透析治疗周期明细表 |
| 字段数 | 27 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（腹透退出/末次治疗） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（腹膜透析科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编码 |
| 8 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 9 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构SOID |
| 10 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 11 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `dialysis_patient_id` | character varying | 64 | — | — | 否 | 否 | — | 透析患者登记标识 |
| 16 | `pdt_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 透析科室标识 |
| 17 | `pdt_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 透析科室编号 |
| 18 | `pdt_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 透析科室名称 |
| 19 | `pd_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 腹膜透析开始时间 |
| 20 | `last_pd_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 末次腹膜透析时间 |
| 21 | `pd_exit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 腹膜透析退出时间 |
| 22 | `pd_treatment_months` | numeric | — | 19 | 4 | 否 | 否 | — | 腹膜透析治疗月数 |
| 23 | `exit_reason_code` | character varying | 64 | — | — | 否 | 否 | — | 退出原因代码 |
| 24 | `exit_reason_name` | character varying | 128 | — | — | 否 | 否 | — | 退出原因名称 |
| 25 | `dialysis_status_code` | character varying | 64 | — | — | 否 | 否 | — | 透析状态代码 |
| 26 | `dialysis_status_name` | character varying | 128 | — | — | 否 | 否 | — | 透析状态名称 |
| 27 | `pd_exit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 腹透退出标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
