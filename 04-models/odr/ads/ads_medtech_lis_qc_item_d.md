# ads_medtech_lis_qc_item_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_lis_qc_item_d` |
| 对象类型 | TABLE |
| 表注释 | ads_医技(medtech)_检验项目质量报告 |
| 字段数 | 37 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（snapshot_at） |
| 2 | `qc_item_id` | character varying | 256 | — | — | 否 | 否 | — | 报告质控标识 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构soid |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 10 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 11 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 14 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 15 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 16 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 17 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 18 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 19 | `inst_no` | character varying | 64 | — | — | 否 | 否 | — | 仪器编码 |
| 20 | `inst_name` | character varying | 128 | — | — | 否 | 否 | — | 仪器名称 |
| 21 | `item_id` | character varying | 64 | — | — | 否 | 否 | — | 项目标识 |
| 22 | `item_no` | character varying | 64 | — | — | 否 | 否 | — | 项目编码 |
| 23 | `item_name` | character varying | 128 | — | — | 否 | 否 | — | 项目名称 |
| 24 | `iqc_req_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 应开展室内质控标志 |
| 25 | `iqc_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 开展室内质控标志 |
| 26 | `eqc_spec_inst_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特定机构开展室间质控项目标志 |
| 27 | `eqc_join_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 参与室间质控项目标志 |
| 28 | `lab_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验科标志 |
| 29 | `cv_over_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 变异系数高于要求标志 |
| 30 | `cv_need_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 对室内质控项目变异系数有要求标志 |
| 31 | `interlab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执行实验室间比对标志 |
| 32 | `no_eqc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 无室间质评计划标志 |
| 33 | `bt_compat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血型相容性标识 |
| 34 | `manual_item_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手工项目标志 |
| 35 | `aux_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 辅助项目标志 |
| 36 | `stop_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 停用标志 |
| 37 | `alt_evaluation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用替代评价方法标志，1=是，0=否，NULL=未知 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；37 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
