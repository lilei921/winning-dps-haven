# dws_bld_bty_caliber_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_bld_bty_caliber_d` |
| 对象类型 | TABLE |
| 表注释 | dws_输血(bld)_血型鉴定口径前置事实表 |
| 字段数 | 30 |
| 主键 | `typing_id`, `sys_soid`, `hosp_scope_soid`, `specimen_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `typing_id` | character varying | 64 | — | — | 是 | 是 | — | 血型鉴定试验标识；业务主键1，血型鉴定试验唯一标识 |
| 2 | `specimen_id` | character varying | 64 | — | — | 是 | 是 | — | 标本标识；业务主键2，血型鉴定标本标识 |
| 3 | `typing_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 检测时间；指标统计时间：检测时间；与清单事件时间字段 typing_time 对应 |
| 4 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 人员标识；受检者或供血者人员标识 |
| 5 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识；受血者场景关联就诊 |
| 6 | `birth_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出生日期；用于计算采集时月龄 |
| 7 | `age_month` | numeric | — | 19 | 0 | 否 | 否 | — | 采集时月龄；采集日期与出生日期之差折算月龄 |
| 8 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键；关联维度：DIM_DEPT |
| 9 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识；科室源系统标识 |
| 10 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 11 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 12 | `abo_bld_type_code` | character varying | 64 | — | — | 否 | 否 | — | ABO血型代码 |
| 13 | `abo_bld_type_name` | character varying | 128 | — | — | 否 | 否 | — | ABO血型名称 |
| 14 | `rhd_bld_type_code` | character varying | 64 | — | — | 否 | 否 | — | RH(D)血型代码 |
| 15 | `rhd_bld_type_name` | character varying | 128 | — | — | 否 | 否 | — | RH(D)血型名称 |
| 16 | `ge4m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 月龄大于等于4月标志；1:是,0:否；TAG物化：受检者采集标本时月龄不小于4个月 |
| 17 | `abo_fr_test_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ABO正反定型联合检测标志；1:是,0:否；TAG物化：同一标本同时开展ABO正定型与反定型 |
| 18 | `donor_spec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 供血者标本标志；1:是,0:否；TAG物化：入库供血者血液标本 |
| 19 | `bty_recheck_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血型复查标志；1:是,0:否；TAG物化：对标本进行血型复查 |
| 20 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID；业务主键3 |
| 21 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；业务主键4 |
| 22 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；关联维度：DIM_HOSPITAL |
| 23 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 24 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 25 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 26 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 27 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除标志；0:否,1:是 |
| 28 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 29 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 30 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；30 列，主键 typing_id, sys_soid, hosp_scope_soid, specimen_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
