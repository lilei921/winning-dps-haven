# ads_et_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_et_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_急诊(et)_急诊人力资源快照表 |
| 字段数 | 30 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（快照时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编号 |
| 8 | `hospital_name` | character varying | 128 | — | — | 否 | 否 | — | 医院名称 |
| 9 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 10 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 11 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 12 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 |
| 13 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工标识（快照去重业务主键） |
| 14 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 15 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工姓名 |
| 16 | `effective_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 生效日期 |
| 17 | `expiry_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 失效日期 |
| 18 | `job_category` | character varying | 64 | — | — | 否 | 否 | — | 岗位类别 |
| 19 | `job_title` | character varying | 64 | — | — | 否 | 否 | — | 职称 |
| 20 | `is_ed_doctor` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊医师标志（1:是,0:否） |
| 21 | `is_ed_nurse` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊护士标志（1:是,0:否） |
| 22 | `on_duty_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 在岗标志 |
| 23 | `full_time_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全职标志 |
| 24 | `continuing_edu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 继续教育标志 |
| 25 | `active_staff_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 在职员工标志 |
| 26 | `roster_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 名册标志 |
| 27 | `em_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科室标志（DICT物化:科室∈{急诊科}） |
| 28 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 29 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 30 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；30 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
