# ads_od_oper_proc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_oper_proc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_运营决策(od)_住院手术操作汇总表 |
| 字段数 | 17 |
| 主键 | `hospital_soid`, `sys_soid`, `hospital_key`, `time_key`, `dept_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（手术结束时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 手术科室维度键（oper_dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院手术台次（就诊类型=住院） |
| 8 | `surg_l34_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院三四级手术台次（oper_grade_no∈3,4） |
| 9 | `surg_l1_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院一级手术台次 |
| 10 | `surg_l2_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院二级手术台次 |
| 11 | `surg_l3_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院三级手术台次 |
| 12 | `surg_l4_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院四级手术台次 |
| 13 | `day_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 日间手术台次（day_surgery_flag=1） |
| 14 | `mis_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院微创手术台次（minimally_invasive_oper_flag=1 且住院） |
| 15 | `delay_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院延迟结束手术台次（delay_finish_oper_flag=1 且住院） |
| 16 | `oper_room_dur` | numeric | — | 19 | 2 | 否 | 否 | — | 手术室利用时长（分钟，出室-入室求和） |
| 17 | `link_intv_dur` | numeric | — | 19 | 2 | 否 | 否 | — | 连台间隔时长（分钟，oper_waiting_time求和） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；17 列，主键 hospital_soid, sys_soid, hospital_key, time_key, dept_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
