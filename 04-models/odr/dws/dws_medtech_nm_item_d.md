# dws_medtech_nm_item_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_nm_item_d` |
| 对象类型 | TABLE |
| 表注释 | 核医学检查项目 |
| 字段数 | 36 |
| 主键 | `sys_soid`, `item_id`, `hosp_scope_soid`, `snapshot_at` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 数据快照时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 3 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编号 |
| 4 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗卫生机构编号 |
| 5 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 6 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构范围SOID |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构SOID |
| 9 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 10 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 11 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 12 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 14 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 15 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 16 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 17 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 18 | `inst_no` | character varying | 64 | — | — | 否 | 否 | — | 仪器/站点编号 |
| 19 | `inst_name` | character varying | 128 | — | — | 否 | 否 | — | 仪器/站点名称 |
| 20 | `item_id` | character varying | 64 | — | — | 是 | 是 | — | 检查项目标识 |
| 21 | `item_no` | character varying | 64 | — | — | 否 | 否 | — | 检查项目编码 |
| 22 | `item_name` | character varying | 128 | — | — | 否 | 否 | — | 检查项目名称 |
| 23 | `iqc_req_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 室内质控要求标志 |
| 24 | `iqc_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 室内质控完成标志 |
| 25 | `eqc_spec_inst_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 室间质评专项机构标志 |
| 26 | `eqc_join_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 参加室间质评关联标志 |
| 27 | `lab_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实验室业务科室标志 |
| 28 | `target_value` | character varying | 128 | — | — | 否 | 否 | — | 靶值或结果参考 |
| 29 | `cv_need_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 变异系数关注标志 |
| 30 | `interlab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 室间比对标志 |
| 31 | `no_eqc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 未参加室间质评标志 |
| 32 | `bt_compat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 方法学比对/互通性标志 |
| 33 | `nm_exm_item_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 核医学检查项目域标志 |
| 34 | `nm_lab_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 核医学实验室科室类别标志 |
| 35 | `eqa_offered_eligible_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 室间质评已开展且已组织标志 |
| 36 | `eqa_participated_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 参加室间质评标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；36 列，主键 sys_soid, item_id, hosp_scope_soid, snapshot_at。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
