# ads_bld_dispense_busi_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_bld_dispense_busi_d` |
| 对象类型 | TABLE |
| 表注释 | ads_输血(bld)_发血分析 |
| 字段数 | 18 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 5 | `bld_component_key` | numeric | — | 19 | 0 | 否 | 否 | — | 血液成分码代理键 |
| 6 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键(发血时间) |
| 7 | `bld_dispense_vol` | numeric | — | 19 | 0 | 否 | 否 | — | 发血量(ML) |
| 8 | `blood_units_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 发血单位数 |
| 9 | `bld_dispense__qty` | numeric | — | 19 | 0 | 否 | 否 | — | 发血人次数 |
| 10 | `sys_soid` | character varying | 32 | — | — | 否 | 否 | — | 系统id |
| 11 | `bld_component_no` | character varying | 64 | — | — | 否 | 否 | — | 血液成分编码，用于按血品分类统计用血总量 |
| 12 | `bld_component_name` | character varying | 128 | — | — | 否 | 否 | — | 血液成分名称，用于按全血、红细胞、血浆等血品分类统计 |
| 13 | `bld_dispense_unit_qty` | numeric | — | 19 | 2 | 否 | 否 | — | 发血单位量，保留小数精度用于医疗机构年度用血总量 |
| 14 | `whole_blood_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 全血发血单位数 |
| 15 | `rbc_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 红细胞发血单位数 |
| 16 | `plasma_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 血浆发血单位数 |
| 17 | `clinical_blood_total_units_qty` | numeric | — | 19 | 0 | 否 | 否 | 0 | 临床用血总单位数：全血加红细胞加血浆 |
| 18 | `blood_product_category_rule_ver` | character varying | 32 | — | — | 否 | 否 | — | 血品分类成分码映射规则版本 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；18 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
