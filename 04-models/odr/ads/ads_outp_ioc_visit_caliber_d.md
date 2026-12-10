# ads_outp_ioc_visit_caliber_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_outp_ioc_visit_caliber_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_门诊(outp)_互联网在线问诊汇总 |
| 字段数 | 14 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（在线问诊时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 是 | — | 系统标识 |
| 7 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 在线医生维度键 |
| 8 | `visit_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 互联网在线问诊人次 |
| 9 | `emr_completed_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成电子病历的互联网在线问诊人次 |
| 10 | `drug_rx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 开具药品处方的互联网在线问诊人次 |
| 11 | `drug_delivery_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 药品配送的互联网在线问诊人次 |
| 12 | `off_hour_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非工作时间互联网在线问诊人次 |
| 13 | `satisfaction_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 患者满意的互联网在线问诊人次 |
| 14 | `complaint_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生患者投诉的互联网在线问诊人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；14 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
