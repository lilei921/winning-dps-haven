# dws_od_medtech_ris_appt_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_medtech_ris_appt_d` |
| 对象类型 | TABLE |
| 表注释 | dws_运营决策(od)_医技检查预约宽表 |
| 字段数 | 59 |
| 主键 | `sys_soid`, `medtech_ris_appt_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_ris_appt_id` | character varying | 64 | — | — | 是 | 是 | — | 检查预约标识；数据库主键；粒度：一行一次检查预约 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | HOSP_SCOPE_SOID；数据库主键；粒度：一行一次检查预约 |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID；数据库主键；粒度：一行一次检查预约 |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键；数据库实际字段 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码；数据库实际字段 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID；数据库实际字段 |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳；数据库实际字段 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源；数据库实际字段 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除；数据库实际字段 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间；数据库实际字段 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间；数据库实际字段 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间；数据库实际字段 |
| 13 | `medtech_ris_appt_no` | character varying | 64 | — | — | 否 | 否 | — | 检查预约序号；数据库实际字段 |
| 14 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识；数据库实际字段 |
| 15 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码；138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 |
| 16 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码-冗；数据库实际字段 |
| 17 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称-冗；数据库实际字段 |
| 18 | `enc_reg_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记流水号；数据库实际字段 |
| 19 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者ID；数据库实际字段 |
| 20 | `person_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名；数据库实际字段 |
| 21 | `biz_role_id` | character varying | 64 | — | — | 否 | 否 | — | 业务角色标识；数据库实际字段 |
| 22 | `clin_req_no` | character varying | 64 | — | — | 否 | 否 | — | 电子申请单序号；数据库实际字段 |
| 23 | `cli_order_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱标识；数据库实际字段 |
| 24 | `clin_order_no` | character varying | 64 | — | — | 否 | 否 | — | 医嘱序号；数据库实际字段 |
| 25 | `clin_order_item_no` | character varying | 64 | — | — | 否 | 否 | — | 医嘱项序号；数据库实际字段 |
| 26 | `appt_exam_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 预约检查时间；数据库实际字段 |
| 27 | `appt_time_period` | character varying | 64 | — | — | 否 | 否 | — | 预约检查时间段(HH:MM-HH:MM)；数据库实际字段 |
| 28 | `appt_device_no` | character varying | 64 | — | — | 否 | 否 | — | 预约设备编码（DICT_EXAM_INST）；数据库实际字段 |
| 29 | `appt_device_name` | character varying | 128 | — | — | 否 | 否 | — | 预约设备名称；数据库实际字段 |
| 30 | `appt_resource_no` | character varying | 64 | — | — | 否 | 否 | — | 预约资源编码；数据库实际字段 |
| 31 | `appt_resource_name` | character varying | 128 | — | — | 否 | 否 | — | 预约资源名称；数据库实际字段 |
| 32 | `self_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 自选标志；1:是,0:否 |
| 33 | `req_dept_code` | character varying | 64 | — | — | 否 | 否 | — | 申请科室代码（DICT_DEPT）；数据库实际字段 |
| 34 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请科室代理键；数据库实际字段 |
| 35 | `req_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 申请科室编码-冗；数据库实际字段 |
| 36 | `req_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 申请科室名称-冗；数据库实际字段 |
| 37 | `req_area_id` | character varying | 64 | — | — | 否 | 否 | — | 申请院区代码（DICT_BRANCH）；数据库实际字段 |
| 38 | `req_area_no` | character varying | 64 | — | — | 否 | 否 | — | 申请院区编码-冗；数据库实际字段 |
| 39 | `req_area_name` | character varying | 64 | — | — | 否 | 否 | — | 申请院区名称-冗；数据库实际字段 |
| 40 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 检查科室标识（DICT_DEPT）；数据库实际字段 |
| 41 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 检查科室代理键；数据库实际字段 |
| 42 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 检查科室编码-冗；数据库实际字段 |
| 43 | `exec_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 检查科室名称-冗；数据库实际字段 |
| 44 | `appt_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 预约排序号；数据库实际字段 |
| 45 | `exam_item_id` | character varying | 64 | — | — | 否 | 否 | — | 检查项目标识；数据库实际字段 |
| 46 | `exam_item_no` | character varying | 64 | — | — | 否 | 否 | — | 检查项目编码；数据库实际字段 |
| 47 | `exam_item_name` | character varying | 128 | — | — | 否 | 否 | — | 检查项目名称；数据库实际字段 |
| 48 | `cs_id` | character varying | 64 | — | — | 否 | 否 | — | 临床服务标识；数据库实际字段 |
| 49 | `cs_no` | character varying | 128 | — | — | 否 | 否 | — | 临床服务编码；数据库实际字段 |
| 50 | `cs_name` | character varying | 128 | — | — | 否 | 否 | — | 临床服务名称；数据库实际字段 |
| 51 | `exam_type_code` | character varying | 64 | — | — | 否 | 否 | — | 检查类型代码；98078:检查,98079:超声,98080:普放,98081:CT,98082:MRI,98083:电生理,98084:内镜,98085:核医学,98086:功能性检查,98087:其它检查 |
| 52 | `exam_type_no` | character varying | 64 | — | — | 否 | 否 | — | 检查类型编码-冗；数据库实际字段 |
| 53 | `exam_type_name` | character varying | 128 | — | — | 否 | 否 | — | 检查类型名称-冗；数据库实际字段 |
| 54 | `appt_date_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 预约操作日期；数据库实际字段 |
| 55 | `appt_by` | character varying | 64 | — | — | 否 | 否 | — | 操作人标识（DICT_EMPLOYEE）；数据库实际字段 |
| 56 | `appt_by_no` | character varying | 64 | — | — | 否 | 否 | — | 操作人编码-冗；数据库实际字段 |
| 57 | `appt_by_name` | character varying | 128 | — | — | 否 | 否 | — | 操作人名称-冗；数据库实际字段 |
| 58 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键；数据库实际字段 |
| 59 | `exam_reg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检查登记标识 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；59 列，主键 sys_soid, medtech_ris_appt_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
