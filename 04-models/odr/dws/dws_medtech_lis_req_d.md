# dws_medtech_lis_req_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_lis_req_d` |
| 对象类型 | TABLE |
| 表注释 | dws_医技(medtech)_医技检验申请 |
| 字段数 | 54 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `medtech_lis_req_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_lis_req_id` | character varying | 64 | — | — | 是 | 是 | — | 检验申请单标识；全院唯一检验申请序号 |
| 2 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识；全院就诊唯一编号 |
| 3 | `encounter_type_key` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 4 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 |
| 5 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码-冗余 |
| 6 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称-冗余 |
| 7 | `enc_reg_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记流水号 |
| 8 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者ID；全院患者唯一标识 |
| 9 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 |
| 10 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 门诊/住院病历号 |
| 11 | `newborn_no` | character varying | 64 | — | — | 否 | 否 | — | 婴儿序号 |
| 12 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床位号 |
| 13 | `req_dept_key` | numeric | — | 4 | 0 | 否 | 否 | — | 申请科室代理键 |
| 14 | `req_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 申请科室编码-冗余；关联科室字典 DICT_DEPT |
| 15 | `req_dept_name` | character varying | 64 | — | — | 否 | 否 | — | 申请科室名称-冗余 |
| 16 | `req_ward_key` | numeric | — | 4 | 0 | 否 | 否 | — | 申请病区代理键 |
| 17 | `req_ward_no` | character varying | 32 | — | — | 否 | 否 | — | 申请病区编码-冗余 |
| 18 | `req_ward_name` | character varying | 64 | — | — | 否 | 否 | — | 申请病区名称-冗余 |
| 19 | `req_doctor_key` | numeric | — | 4 | 0 | 否 | 否 | — | 申请医生代理键 |
| 20 | `req_doctor_by_no` | character varying | 64 | — | — | 否 | 否 | — | 申请医生编码-冗余；关联 DICT_EMPLOYEE |
| 21 | `req_doctor_by_name` | character varying | 128 | — | — | 否 | 否 | — | 申请医生名称-冗余 |
| 22 | `medtech_lis_req_no` | character varying | 64 | — | — | 否 | 否 | — | 源系统申请序号 |
| 23 | `req_type_code` | character varying | 64 | — | — | 否 | 否 | — | 源申请单分类代码 |
| 24 | `req_type_no` | character varying | 64 | — | — | 否 | 否 | — | 源申请单分类编码 |
| 25 | `req_type_name` | character varying | 64 | — | — | 否 | 否 | — | 源申请单分类名称 |
| 26 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 申请日期；检验申请人次的统计时间 |
| 27 | `urgent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加急标志；1:是,0:否；源值 98175:是,98176:否 |
| 28 | `req_status_no` | character varying | 64 | — | — | 否 | 否 | — | 申请单状态编码 |
| 29 | `req_status_name` | character varying | 128 | — | — | 否 | 否 | — | 申请单状态名称 |
| 30 | `req_receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 申请单接收时间 |
| 31 | `exec_dept_key` | numeric | — | 4 | 0 | 否 | 否 | — | 检验科室代理键 |
| 32 | `exec_dept_no` | character varying | 32 | — | — | 否 | 否 | — | 检验科室编码-冗余；关联 DICT_DEPT |
| 33 | `cli_order_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱标识 |
| 34 | `cli_order_item_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱项标识 |
| 35 | `specimen_code` | character varying | 64 | — | — | 否 | 否 | — | 标本类别代码 |
| 36 | `specimen_no` | character varying | 64 | — | — | 否 | 否 | — | 标本类别编码-冗余 |
| 37 | `specimen_name` | character varying | 128 | — | — | 否 | 否 | — | 标本类别名称-冗余 |
| 38 | `speci_text` | character varying | 512 | — | — | 否 | 否 | — | 标本说明信息 |
| 39 | `collection_method_notes` | character varying | 512 | — | — | 否 | 否 | — | 采集注意事项 |
| 40 | `void_by_no` | character varying | 128 | — | — | 否 | 否 | — | 作废操作员编码 |
| 41 | `void_by_name` | character varying | 128 | — | — | 否 | 否 | — | 作废操作员名称 |
| 42 | `void_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 作废日期 |
| 43 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 44 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 45 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 46 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳；取 HDW modified_at |
| 47 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid |
| 48 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 49 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 50 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 51 | `is_del` | integer | — | 32 | 0 | 否 | 否 | 0 | 逻辑删除 0:否 1:是 |
| 52 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 53 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 54 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；54 列，主键 hosp_scope_soid, sys_soid, medtech_lis_req_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
