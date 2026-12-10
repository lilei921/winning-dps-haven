# ads_medtech_nm_item_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_nm_item_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_医技(medtech)_核医学检验项目室间质评明细 |
| 字段数 | 36 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（项目快照时间） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编号 |
| 8 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构编号 |
| 9 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 来源ETL时间 |
| 10 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识（来源） |
| 11 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 系统数据来源 |
| 12 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志 |
| 13 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 14 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 15 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室ID |
| 16 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 17 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 18 | `inst_no` | character varying | 64 | — | — | 否 | 否 | — | 机构编号 |
| 19 | `inst_name` | character varying | 128 | — | — | 否 | 否 | — | 机构名称 |
| 20 | `item_id` | character varying | 64 | — | — | 否 | 否 | — | 项目ID |
| 21 | `item_no` | character varying | 64 | — | — | 否 | 否 | — | 项目编号 |
| 22 | `item_name` | character varying | 128 | — | — | 否 | 否 | — | 项目名称 |
| 23 | `iqc_req_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 需室内质控标志 |
| 24 | `iqc_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 已做室内质控标志 |
| 25 | `eqc_spec_inst_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 室间质评指定机构标志 |
| 26 | `eqc_join_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 参加室间质评标志 |
| 27 | `lab_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实验室科室标志 |
| 28 | `target_value` | character varying | 128 | — | — | 否 | 否 | — | 靶值 |
| 29 | `cv_need_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 需危急值标志 |
| 30 | `interlab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实验室间比对标志 |
| 31 | `no_eqc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 未开展室间质评标志 |
| 32 | `bt_compat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血相容性标志 |
| 33 | `nm_exm_item_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 核医学检查项目标志 |
| 34 | `nm_lab_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 核医学实验室标志 |
| 35 | `eqa_offered_eligible_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 室间质评已开展且已组织标志 |
| 36 | `eqa_participated_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 参加室间质评标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；36 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
