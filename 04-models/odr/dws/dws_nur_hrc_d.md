# dws_nur_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_nur_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | 护理人力配置快照 |
| 字段数 | 55 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `report_detail_id`, `snapshot_at` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID-主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID-主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键-关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | 0 | 逻辑删除标志-0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `report_detail_id` | character varying | 64 | — | — | 是 | 是 | — | 报告明细标识-业务主键 |
| 13 | `stat_date_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告统计日期 |
| 14 | `stat_type_no` | character varying | 64 | — | — | 否 | 否 | — | 统计报告类型编码-1日报,2月报,3年报 |
| 15 | `stat_type_name` | character varying | 64 | — | — | 否 | 否 | — | 统计报告类型名称 |
| 16 | `stat_source_no` | character varying | 64 | — | — | 否 | 否 | — | 统计数据来源编码 |
| 17 | `stat_source_name` | character varying | 64 | — | — | 否 | 否 | — | 统计数据来源名称 |
| 18 | `stat_dat_ver` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告刷新时间戳-数据版本控制 |
| 19 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键-关联dim_ward |
| 20 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识-关联字典病区代码 |
| 21 | `ward_no` | character varying | 32 | — | — | 否 | 否 | — | 病区编码 |
| 22 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 23 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键-关联dim_dept |
| 24 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识-关联字典科室DICT_DEPT |
| 25 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 26 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 27 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键-关联dim_doctor |
| 28 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工ID-关联字典员工DICT_EMPLOYEE |
| 29 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 30 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 |
| 31 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键-关联dim_gender |
| 32 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码-30141:37043男,37044女 |
| 33 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码-0未知,1男,2女 |
| 34 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称 |
| 35 | `nursing_grade_code` | character varying | 64 | — | — | 否 | 否 | — | 护理层级代码 |
| 36 | `nursing_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 护理层级编码 |
| 37 | `nursing_grade_name` | character varying | 128 | — | — | 否 | 否 | — | 护理层级名称 |
| 38 | `nursing_level_code` | character varying | 64 | — | — | 否 | 否 | — | 护理等级代码 |
| 39 | `nursing_level_no` | character varying | 64 | — | — | 否 | 否 | — | 护理等级编码 |
| 40 | `nursing_level_name` | character varying | 128 | — | — | 否 | 否 | — | 护理等级名称 |
| 41 | `entry_date_at` | date | — | — | — | 否 | 否 | — | 入职日期-用于灵活的工作年限分段分析 |
| 42 | `working_years` | numeric | — | 19 | 2 | 否 | 否 | — | 工作年限 |
| 43 | `nurse_cert_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护士执业证书标志-1:有,0:无 |
| 44 | `ward_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病区护士标志-1:是,0:否 |
| 45 | `icu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ICU护士标志-1:是,0:否 |
| 46 | `pediatric_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科护士标志-1:是,0:否 |
| 47 | `work_year_lt_5_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 工作年限<5年标志-1:是,0:否 |
| 48 | `work_year_ge_20_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 工作年限>=20年标志-1:是,0:否 |
| 49 | `hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 院区标识-多院区集团分析 |
| 50 | `hospital_area_no` | character varying | 64 | — | — | 否 | 否 | — | 院区编码 |
| 51 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间；指标统计时间：当前时间（与清单事件时间字段 current_time 对应）；无需单独 STAT_DATE |
| 52 | `nursing_post_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护理岗位标志；1:是(临床/管理/其他护理岗位及返聘/休假护士),0:否; TAG:护理岗位标志=是；排除非护理岗位 |
| 53 | `ward_post_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病区岗位标志；1:是(在有实际住院床位的病区工作，含重症医学科),0:否; TAG:病区岗位标志=是 |
| 54 | `period_start_active_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 期初在职标志；1:是(统计周期起始日在职),0:否; TAG:期初在职标志=是 |
| 55 | `period_end_active_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 期末在职标志；1:是(统计周期结束日在职),0:否; TAG:期末在职标志=是 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；55 列，主键 hosp_scope_soid, sys_soid, report_detail_id, snapshot_at。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
