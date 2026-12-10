# ads_od_outp_med_disp_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_outp_med_disp_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_运营决策(od)_门急诊发药用药明细表 |
| 字段数 | 13 |
| 主键 | `encounter_id`, `sys_soid`, `hospital_soid`, `time_key`, `dept_key`, `encounter_type_key`, `medicine_id`, `hospital_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（发药时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 挂号科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `encounter_id` | character varying | 128 | — | — | 是 | 是 | — | 就诊标识（用药人次去重业务主键） |
| 8 | `medicine_id` | character varying | 64 | — | — | 是 | 是 | — | 药品标识（品种数去重业务主键，对应CSV唯一键drug_id） |
| 9 | `encounter_type_key` | numeric | — | 19 | 0 | 是 | 是 | — | 就诊类型维度键（关联dim_encounter_type区分门诊/急诊） |
| 10 | `ab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗菌药物标志（dim_medicine_all_infor.antibactrl_flag，1=是） |
| 11 | `ess_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 基本药物标志（dim_medicine_all_infor.nedl_flag，1=是） |
| 12 | `op_em_med_use_enc_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080937 门急诊药品使用人次（就诊去重） |
| 13 | `outp_ess_drug_use_enc_qty` | numeric | — | 19 | 0 | 否 | 否 | — | HSI08080934 门诊使用基本药物人次（就诊去重） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；13 列，主键 encounter_id, sys_soid, hospital_soid, time_key, dept_key, encounter_type_key, medicine_id, hospital_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
