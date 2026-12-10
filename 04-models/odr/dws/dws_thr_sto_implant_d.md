# dws_thr_sto_implant_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_thr_sto_implant_d` |
| 对象类型 | TABLE |
| 表注释 | 口腔种植体事实表 |
| 字段数 | 21 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `implant_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID；主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键；关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志；0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `implant_id` | character varying | 64 | — | — | 是 | 是 | — | 种植体标识；种植体计数业务主键；用于THR_STO_TRT_MAT_CNT_IMPLNT |
| 13 | `dental_treat_id` | character varying | 64 | — | — | 否 | 否 | — | 口腔诊疗操作标识；关联口腔诊疗操作 |
| 14 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识；关联基础就诊模型 |
| 15 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识；关联基础就诊模型 |
| 16 | `implant_no` | character varying | 64 | — | — | 否 | 否 | — | 种植体编码；院内种植体编码 |
| 17 | `implant_name` | character varying | 128 | — | — | 否 | 否 | — | 种植体名称；院内种植体名称 |
| 18 | `tooth_position_no` | character varying | 64 | — | — | 否 | 否 | — | 牙位编号；种植体牙位定位 |
| 19 | `dental_treat_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 口腔诊疗完成时间；指标统计时间：口腔诊疗完成时间；与清单事件时间字段 dental_treat_time 对应；无需单独STAT_DATE |
| 20 | `implant_loss_prepros_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IMPLANT_LOSS_PREPROS_FLAG；1:是(修复前种植体脱落标志),0:否; TAG物化:种植体修复前脱落标志 |
| 21 | `implant_placement_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IMPLANT_PLACEMENT_FLAG；1:是(口腔种植标志),0:否; DICT物化:DICT_DENTAL_TREAT_TYPE.诊疗类型 = 口腔种植 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；21 列，主键 hosp_scope_soid, sys_soid, implant_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
