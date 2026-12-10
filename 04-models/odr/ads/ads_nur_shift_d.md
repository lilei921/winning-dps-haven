# ads_nur_shift_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_nur_shift_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_护理(nur)_护理排班汇总表 |
| 字段数 | 20 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（班次日期） |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 8 | `nurse_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 护士人数-当日值班护士人数(去重) |
| 9 | `day_shift_hours_amt` | numeric | — | 19 | 2 | 否 | 否 | — | 白班工时-当日白班护理小时数 |
| 10 | `night_shift_hours_amt` | numeric | — | 19 | 2 | 否 | 否 | — | 夜班工时-当日夜班护理小时数 |
| 11 | `charge_nurse_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 责任护士人数-当日责任护士人数 |
| 12 | `day_shift_nurse_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 白班护士人数-当日白班值班护士人数 |
| 13 | `night_shift_nurse_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 夜班护士人数-当日小夜班+夜班值班护士人数 |
| 14 | `charge_nurse_day_shift_hours_amt` | numeric | — | 19 | 0 | 否 | 否 | — | 责任护士白班工时-当日白班护理小时数 |
| 15 | `charge_nurse_night_shift_hours_amt` | numeric | — | 19 | 0 | 否 | 否 | — | 责任护士夜班工时-当日白班护理小时数 |
| 16 | `day_shift_plan_dur` | numeric | — | 19 | 2 | 否 | 否 | — | 白班计划时长（小时） |
| 17 | `night_shift_plan_dur` | numeric | — | 19 | 2 | 否 | 否 | — | 夜班计划时长（小时） |
| 18 | `day_resp_nurse_dur` | numeric | — | 19 | 2 | 否 | 否 | — | 白班责任护士工时（小时） |
| 19 | `night_resp_nurse_dur` | numeric | — | 19 | 2 | 否 | 否 | — | 夜班责任护士工时（小时） |
| 20 | `ward_nurse_work_dur` | numeric | — | 19 | 2 | 否 | 否 | — | 病区执业护士实际上班小时数（小时） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；20 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
