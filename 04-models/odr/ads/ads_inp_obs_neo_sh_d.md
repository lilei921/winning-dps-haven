# ads_inp_obs_neo_sh_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_obs_neo_sh_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_住院(inp)_上海三级妇产评审剖宫产新生儿汇总 |
| 字段数 | 18 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（出生） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（责任科室，来自新生儿DWS.dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 8 | `cs_term_live_apgar_le7_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出生5分钟Apgar评分≤7分的足月剖宫产活产儿数 |
| 9 | `cs_term_live_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 足月剖宫产活产儿数 |
| 10 | `cs_live_trauma_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生新生儿产伤的剖宫产活产儿数 |
| 11 | `cs_live_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 剖宫产活产儿数 |
| 12 | `live_macrosomia_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 巨大儿数 |
| 13 | `live_birth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 活产数 |
| 14 | `term_live_apgar_lt7_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 足月新生儿5分钟Apgar评分＜7分数 |
| 15 | `term_live_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 足月活产数 |
| 16 | `hbsag_neo_hepbvac_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | HBsAg 阳性产妇所生婴儿及时接种首剂乙肝疫苗的人数 |
| 17 | `hbsag_neo_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | HBsAg 阳性产妇所生婴儿人数 |
| 18 | `hbsag_neo_hbig_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | HBsAg 阳性产妇所生婴儿及时注射乙肝免疫球蛋白的人数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；18 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
