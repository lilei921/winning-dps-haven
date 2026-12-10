# dws_bld_transfusion_req_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_bld_transfusion_req_d` |
| 对象类型 | TABLE |
| 表注释 | dws_输血(bld)_输血申请单 |
| 字段数 | 86 |
| 主键 | `bld_transfusion_req_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 9 | `enc_reg_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记流水号 |
| 10 | `bld_transfusion_req_id` | character varying | 64 | — | — | 是 | 是 | — | 输血申请单标识,主键1 |
| 11 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 12 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 13 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 14 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 15 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 16 | `inp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 住院号码 |
| 17 | `outp_med_record_no` | character varying | 64 | — | — | 否 | 否 | — | 门诊号码 |
| 18 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 19 | `bld_transfusion_req_no` | character varying | 64 | — | — | 否 | 否 | — | 源系统申请单号 |
| 20 | `req_type_code` | character varying | 64 | — | — | 否 | 否 | — | 源申请单分类代码 |
| 21 | `req_type_name` | character varying | 64 | — | — | 否 | 否 | — | 源申请单分类名称 |
| 22 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 申请日期 |
| 23 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请科室代理键 |
| 24 | `req_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 申请科室标识 |
| 25 | `req_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 申请科室编码 |
| 26 | `req_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 申请科室名称 |
| 27 | `req_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请病区代理键 |
| 28 | `req_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 申请病区标识 |
| 29 | `req_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 申请病区编码 |
| 30 | `req_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 申请病区名称 |
| 31 | `bed_no` | character varying | 32 | — | — | 否 | 否 | — | 床位号 |
| 32 | `req_doctor_by_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请医生代理键 |
| 33 | `req_doctor_by` | character varying | 64 | — | — | 否 | 否 | — | 申请医生标识 |
| 34 | `req_doctor_by_no` | character varying | 64 | — | — | 否 | 否 | — | 申请医生编码 |
| 35 | `req_doctor_by_name` | character varying | 128 | — | — | 否 | 否 | — | 申请医生名称 |
| 36 | `exam_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 检查科室代理键 |
| 37 | `exam_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 检查科室标识 |
| 38 | `exam_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 检查科室编码 |
| 39 | `exam_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 检查科室名称 |
| 40 | `void_by_no` | character varying | 32 | — | — | 否 | 否 | — | 作废操作员编码 |
| 41 | `void_by_name` | character varying | 64 | — | — | 否 | 否 | — | 作废操作员名称 |
| 42 | `void_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 作废日期 |
| 43 | `confirm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 确认标志 |
| 44 | `urgent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加急标志 |
| 45 | `past_disease_desc` | character varying | 256 | — | — | 否 | 否 | — | 临床信息（病史资料） |
| 46 | `exam_purpose_desc` | character varying | 256 | — | — | 否 | 否 | — | 检查目的 |
| 47 | `bt_consent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 签订输血知情同意书标志 |
| 48 | `bt_location_code` | character varying | 256 | — | — | 否 | 否 | — | 输血地点代码 |
| 49 | `bt_location_name` | character varying | 256 | — | — | 否 | 否 | — | 输血地点名称 |
| 50 | `bt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 输血时间 |
| 51 | `superior_doctor_by_no` | character varying | 32 | — | — | 否 | 否 | — | 上级医生编码 |
| 52 | `superior_doctor_by_name` | character varying | 64 | — | — | 否 | 否 | — | 上级医生名称 |
| 53 | `director_doctor_by_no` | character varying | 32 | — | — | 否 | 否 | — | 主任医生编码 |
| 54 | `director_doctor_by_name` | character varying | 64 | — | — | 否 | 否 | — | 主任医生名称 |
| 55 | `req_receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 申请单接收时间 |
| 56 | `req_receive_by_no` | character varying | 32 | — | — | 否 | 否 | — | 申请单接受操作员编码 |
| 57 | `req_receive_by_name` | character varying | 64 | — | — | 否 | 否 | — | 申请单接受操作员名 |
| 58 | `req_receive_status_code` | character varying | 64 | — | — | 否 | 否 | — | 申请单接受状态 |
| 59 | `req_status_code` | character varying | 64 | — | — | 否 | 否 | — | 申请单状态 |
| 60 | `receive_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 接收申请单标志 |
| 61 | `fill_spec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 填写规范标志 |
| 62 | `bld_eligible_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 符合用血条件标志 |
| 63 | `qualified_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 合格申请单标志 |
| 64 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 65 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID，主键3 |
| 66 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除 0:否 1:是 |
| 67 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建日期时间 |
| 68 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 69 | `bld_transfusion_qty` | numeric | — | 19 | 0 | 否 | 否 | — | 申请单数量 |
| 70 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 71 | `req_status_no` | character varying | 32 | — | — | 否 | 否 | — | 申请状态编码 |
| 72 | `req_status_name` | character varying | 64 | — | — | 否 | 否 | — | 申请状态名称 |
| 73 | `newborn_no` | character varying | 64 | — | — | 否 | 否 | — | 新生儿编码 |
| 74 | `req_dept_code` | character varying | 64 | — | — | 否 | 否 | — | 申请科室代码 |
| 75 | `req_ward_code` | character varying | 64 | — | — | 否 | 否 | — | 申请病区代码 |
| 76 | `exam_dept_code` | character varying | 64 | — | — | 否 | 否 | — | 检查科室代码 |
| 77 | `void_by` | character varying | 64 | — | — | 否 | 否 | — | 作废操作员号 |
| 78 | `superior_doctor_by` | character varying | 64 | — | — | 否 | 否 | — | 上级医生代码 |
| 79 | `director_doctor_by` | character varying | 64 | — | — | 否 | 否 | — | 主任医生代码 |
| 80 | `req_receive_by` | character varying | 64 | — | — | 否 | 否 | — | 申请单接受操作员 |
| 81 | `bld_antibody_screening` | character varying | 256 | — | — | 否 | 否 | — | 血清抗筛 |
| 82 | `pat_bld_type` | character varying | 256 | — | — | 否 | 否 | — | 受血者血型 |
| 83 | `hiv` | character varying | 256 | — | — | 否 | 否 | — | HIV检查结果 |
| 84 | `hbsag` | character varying | 256 | — | — | 否 | 否 | — | 乙肝表面抗原 |
| 85 | `anti_hcv` | character varying | 256 | — | — | 否 | 否 | — | Anti-HCV |
| 86 | `syphilis` | character varying | 256 | — | — | 否 | 否 | — | 梅毒 |
| 87 | `plt` | character varying | 256 | — | — | 否 | 否 | — | 血小板 |
| 88 | `past_mat_hx` | character varying | 256 | — | — | 否 | 否 | — | 生育史 |
| 89 | `rh_bld_type` | character varying | 256 | — | — | 否 | 否 | — | RH血型 |
| 90 | `hgb` | character varying | 256 | — | — | 否 | 否 | — | 血红蛋白 |
| 91 | `hct_percent` | character varying | 256 | — | — | 否 | 否 | — | 血细胞比容 |
| 92 | `alt` | character varying | 256 | — | — | 否 | 否 | — | ALT |
| 93 | `bt_hx` | character varying | 256 | — | — | 否 | 否 | — | 输血史 |
| 94 | `reserve_bld_appt_code` | character varying | 64 | — | — | 否 | 否 | — | 备血预约 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；86 列，主键 bld_transfusion_req_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
