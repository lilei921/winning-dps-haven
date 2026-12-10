# ads_pub_opo_org_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_pub_opo_org_d` |
| 对象类型 | TABLE |
| 表注释 | ads_公共服务(pub)_OPO获取器官汇总表 |
| 字段数 | 12 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `procured_organ_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 获取器官例数 |
| 8 | `organ_txpl_completed_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 移植器官例数 |
| 9 | `pre_procurement_biopsy_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 获取前活检器官例数 |
| 10 | `post_procurement_biopsy_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 获取后活检器官例数 |
| 11 | `marginal_organ_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 边缘供器官例数 |
| 12 | `preservation_culture_pos_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 保存液培养阳性器官例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；12 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
