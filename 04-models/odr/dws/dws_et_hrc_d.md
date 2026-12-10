# dws_et_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_et_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_急诊急救(et)_急诊人力资源快照表 |
| 字段数 | 31 |
| 主键 | `employee_id`, `snapshot_at`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_name` | character varying | 128 | — | — | 否 | 否 | — | 医院名称 |
| 6 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 7 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 8 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 9 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 13 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键，关联员工维度表 |
| 14 | `employee_id` | character varying | 64 | — | — | 是 | 是 | — | 员工标识 |
| 15 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编号 |
| 16 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工名称 |
| 17 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间，每日0:00拍照 |
| 18 | `effective_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 生效日期 |
| 19 | `expiry_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 失效日期 |
| 20 | `job_category` | character varying | 64 | — | — | 否 | 否 | — | 岗位类别，医生/护士/技师等 |
| 21 | `job_title` | character varying | 64 | — | — | 否 | 否 | — | 职称，主任医师/副主任医师/主治医师/住院医师等 |
| 22 | `is_ed_doctor` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊医师标志，1:是,0:否 |
| 23 | `is_ed_nurse` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊护士标志，1:是,0:否 |
| 24 | `on_duty_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 在岗标志，1:在岗,0:不在岗 |
| 25 | `full_time_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全职标志，1:全职,0:进修/规培/兼职 |
| 26 | `continuing_edu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 继续教育达标标志，1:达标,0:未达标 |
| 27 | `active_staff_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有效在岗人员标志，1:有效,0:不计入 |
| 28 | `roster_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 排班在岗标志，1:排班在岗,0:休假/培训 |
| 29 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 30 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志，1:删除,0:正常 |
| 31 | `em_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科室标志；1:是(科室∈{急诊科}),0:否; DICT物化:DICT_DEPT.科室∈{急诊科} |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；31 列，主键 employee_id, snapshot_at, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
