# ads_nur_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_nur_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_护理(nur)_护理人力配置快照表（快照类） |
| 字段数 | 55 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（快照时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 是 | — | 医疗机构SOID-主键组成部分 |
| 8 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 9 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 10 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 11 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志-0:否,1:是 |
| 12 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 13 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 14 | `report_detail_id` | character varying | 64 | — | — | 否 | 是 | — | 报告明细标识-业务主键 |
| 15 | `stat_date_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告统计日期 |
| 16 | `stat_type_no` | character varying | 64 | — | — | 否 | 否 | — | 统计报告类型编码-1日报,2月报,3年报 |
| 17 | `stat_type_name` | character varying | 64 | — | — | 否 | 否 | — | 统计报告类型名称 |
| 18 | `stat_source_no` | character varying | 64 | — | — | 否 | 否 | — | 统计数据来源编码 |
| 19 | `stat_source_name` | character varying | 64 | — | — | 否 | 否 | — | 统计数据来源名称 |
| 20 | `stat_dat_ver` | timestamp without time zone | — | — | — | 否 | 否 | — | 报告刷新时间戳-数据版本控制 |
| 21 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键-关联dim_ward |
| 22 | `ward_id` | character varying | 64 | — | — | 否 | 否 | — | 病区标识-关联字典病区代码 |
| 23 | `ward_no` | character varying | 32 | — | — | 否 | 否 | — | 病区编码 |
| 24 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 25 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识-关联字典科室DICT_DEPT |
| 26 | `dept_no` | character varying | 32 | — | — | 否 | 否 | — | 科室编码 |
| 27 | `dept_name` | character varying | 64 | — | — | 否 | 否 | — | 科室名称 |
| 28 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键-关联dim_doctor |
| 29 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工ID-关联字典员工DICT_EMPLOYEE |
| 30 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 31 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 |
| 32 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键-关联dim_gender |
| 33 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码-30141:37043男,37044女 |
| 34 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码-0未知,1男,2女 |
| 35 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称 |
| 36 | `nursing_grade_code` | character varying | 64 | — | — | 否 | 否 | — | 护理层级代码 |
| 37 | `nursing_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 护理层级编码 |
| 38 | `nursing_grade_name` | character varying | 128 | — | — | 否 | 否 | — | 护理层级名称 |
| 39 | `nursing_level_code` | character varying | 64 | — | — | 否 | 否 | — | 护理等级代码 |
| 40 | `nursing_level_no` | character varying | 64 | — | — | 否 | 否 | — | 护理等级编码 |
| 41 | `nursing_level_name` | character varying | 128 | — | — | 否 | 否 | — | 护理等级名称 |
| 42 | `entry_date_at` | date | — | — | — | 否 | 否 | — | 入职日期-用于灵活的工作年限分段分析 |
| 43 | `working_years` | numeric | — | 19 | 2 | 否 | 否 | — | 工作年限 |
| 44 | `nurse_cert_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护士执业证书标志-1:有,0:无 |
| 45 | `ward_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病区护士标志-1:是,0:否 |
| 46 | `icu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ICU护士标志-1:是,0:否 |
| 47 | `pediatric_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科护士标志-1:是,0:否 |
| 48 | `work_year_lt_5_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 工作年限<5年标志-1:是,0:否 |
| 49 | `work_year_ge_20_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 工作年限>=20年标志-1:是,0:否 |
| 50 | `hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | 院区标识-多院区集团分析 |
| 51 | `hospital_area_no` | character varying | 64 | — | — | 否 | 否 | — | 院区编码 |
| 52 | `nursing_post_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护理岗位标志-1:是(临床/管理/其他护理岗位及返聘/休假护士),0:否 |
| 53 | `ward_post_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病区岗位标志-1:是(在有实际住院床位的病区工作),0:否 |
| 54 | `period_start_active_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 期初在职标志-1:是(统计周期起始日在职),0:否 |
| 55 | `period_end_active_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 期末在职标志-1:是(统计周期结束日在职),0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；55 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
