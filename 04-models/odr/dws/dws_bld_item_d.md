# dws_bld_item_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_bld_item_d` |
| 对象类型 | TABLE |
| 表注释 | dws_输血(bld)_输血项目 |
| 字段数 | 35 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `snapshot_at`, `inst_id`, `item_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间，主键1 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 3 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 4 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 6 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid，主键2 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 9 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID，主键3 |
| 10 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 14 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 15 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 16 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 17 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 18 | `inst_no` | character varying | 64 | — | — | 否 | 否 | — | 仪器编码，主键4 |
| 19 | `inst_name` | character varying | 128 | — | — | 否 | 否 | — | 仪器名称 |
| 20 | `item_id` | character varying | 64 | — | — | 是 | 是 | — | 项目ID，主键5 |
| 21 | `item_no` | character varying | 64 | — | — | 否 | 否 | — | 项目编码 |
| 22 | `item_name` | character varying | 128 | — | — | 否 | 否 | — | 项目名称 |
| 23 | `bt_compat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血型相容性标识 |
| 24 | `iqc_req_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 应开展室内质控标志 |
| 25 | `iqc_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实际开展室内质控标志 |
| 26 | `eqc_spec_inst_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特定机构开展室间质控项目标志 |
| 27 | `eqc_join_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 参与室间质控项目标志 |
| 28 | `no_eqc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 无室间质评计划标志 |
| 29 | `inst_id` | character varying | 64 | — | — | 是 | 是 | — | 仪器标识 |
| 30 | `bld_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血科标志 |
| 31 | `target_value` | numeric | — | 19 | 2 | 否 | 否 | — | 目标值 |
| 32 | `cv_need_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 对室内质控项目变异系数有要求标志 |
| 33 | `interlab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 执行实验室间比对标志 |
| 34 | `stop_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 停用标志 |
| 35 | `current_status` | character varying | 64 | — | — | 否 | 否 | — | 当前记录状态 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；35 列，主键 sys_soid, hosp_scope_soid, snapshot_at, inst_id, item_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
