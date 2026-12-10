# dws_phm_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_phm_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_人力资本(hr)_药事人力配置 |
| 字段数 | 31 |
| 主键 | `employee_id`, `snapshot_at`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID 主键组成部分 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID 主键组成部分 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 关联dim_hospital |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联dim_dept |
| 13 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 14 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 15 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 16 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 关联员工维度表 |
| 17 | `employee_id` | character varying | 64 | — | — | 是 | 是 | — | 员工标识 主键组成部分 |
| 18 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码 |
| 19 | `employee_name` | character varying | 128 | — | — | 否 | 否 | — | 员工名称 |
| 20 | `snapshot_at` | timestamp without time zone | — | — | — | 是 | 是 | — | 快照时间 主键组成部分，每日0:00拍照 |
| 21 | `effective_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 生效日期 |
| 22 | `expiry_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 失效日期 |
| 23 | `job_category_code` | character varying | 64 | — | — | 否 | 否 | — | 岗位类别代码 医生/护士/药师/技师等 |
| 24 | `job_category_name` | character varying | 128 | — | — | 否 | 否 | — | 岗位类别名称 |
| 25 | `job_title_code` | character varying | 64 | — | — | 否 | 否 | — | 职称代码 |
| 26 | `job_title_name` | character varying | 128 | — | — | 否 | 否 | — | 职称名称 主任药师/副主任药师/主管药师/药师/药士等 |
| 27 | `registered_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 注册医师标志 1:是(国家电子化注册已激活在岗注册医师),0:否 |
| 28 | `pharmacist_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药师标志 1:是(取得药学专业任职资格在岗药师),0:否 |
| 29 | `clinical_pharmacist_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床药师标志 1:是(取得临床药师资格在岗药师),0:否 |
| 30 | `on_duty_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 在岗标志 1:在岗,0:不在岗 |
| 31 | `primary_practice_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主要执业机构标志 1:是(以主要执业机构统计),0:否 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；31 列，主键 employee_id, snapshot_at, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
