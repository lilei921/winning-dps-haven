# ads_oper_anes_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_oper_anes_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_麻醉(anes)_人力资源快照表 |
| 字段数 | 23 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL处理时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 统计时间（天级，由snapshot_at日期派生） |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键（关联dim_hospital） |
| 4 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID（来源：DWS透传） |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编号 |
| 6 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（关联dim_dept） |
| 7 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室ID |
| 8 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 9 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 10 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 11 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围SOID |
| 12 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工维度键（关联dim_employee） |
| 13 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工ID |
| 14 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工工号 |
| 15 | `employee_name` | character varying | 64 | — | — | 否 | 否 | — | 员工姓名 |
| 16 | `snapshot_at` | character varying | 64 | — | — | 否 | 否 | — | 快照时间（DWS层业务时间） |
| 17 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 是否当前快照 1=是 0=否 |
| 18 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统标识 |
| 19 | `anes_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 麻醉科室人员标志 1=是 0=否（所属科室为麻醉科） |
| 20 | `anes_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 麻醉医生标志 1=是 0=否 |
| 21 | `anes_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 麻醉护士标志 1=是 0=否 |
| 22 | `cert_valid_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 资质有效标志 1=有效 0=无效（麻醉资质证书在有效期内） |
| 23 | `fod_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 固定在岗标志 1=是 0=否（排除规培外院/进修生/支援医师/多点执业） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
