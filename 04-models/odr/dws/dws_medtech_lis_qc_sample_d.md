# dws_medtech_lis_qc_sample_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_medtech_lis_qc_sample_d` |
| 对象类型 | TABLE |
| 表注释 | dws_门诊管理(outp)_检验标本质控表（外部复用） |
| 字段数 | 197 |
| 主键 | `lis_qctag_sample_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统来源 |
| 5 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构soid |
| 6 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 抽取时间 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除0:否1:是 |
| 8 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 9 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 修改时间 |
| 10 | `medtech_rpt_id` | character varying | 64 | — | — | 否 | 否 | — | 医技报告标识（唯一编码） |
| 11 | `publish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 发布时间 |
| 12 | `cli_order_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱标识 |
| 13 | `cli_order_item_id` | character varying | 64 | — | — | 否 | 否 | — | 医嘱项标识 |
| 14 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 医嘱开立时间 |
| 15 | `source_barcode` | character varying | 64 | — | — | 否 | 否 | — | 条码拆解源条码 |
| 16 | `barcode` | character varying | 64 | — | — | 否 | 否 | — | 条形码（业务主键1） |
| 17 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 18 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊登记流水号 |
| 19 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 门诊/住院病历号 |
| 20 | `full_name` | character varying | 64 | — | — | 否 | 否 | — | 姓名 |
| 21 | `birth_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出生日期 |
| 22 | `age` | numeric | — | 19 | 0 | 否 | 否 | — | 年龄 |
| 23 | `age_unit` | character varying | 64 | — | — | 否 | 否 | — | 年龄单位 |
| 24 | `empi_id` | character varying | 64 | — | — | 否 | 否 | — | EMPIID |
| 25 | `phone` | character varying | 64 | — | — | 否 | 否 | — | 联系电话 |
| 26 | `contact_addr_detail` | character varying | 256 | — | — | 否 | 否 | — | 联系人详细地址 |
| 27 | `company_name` | character varying | 64 | — | — | 否 | 否 | — | 工作单位 |
| 28 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 29 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码 |
| 30 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 31 | `gender_name` | character varying | 64 | — | — | 否 | 否 | — | 性别名称 |
| 32 | `nation_code` | character varying | 64 | — | — | 否 | 否 | — | 民族代码 |
| 33 | `nation_no` | character varying | 64 | — | — | 否 | 否 | — | 民族编码 |
| 34 | `nation_name` | character varying | 64 | — | — | 否 | 否 | — | 民族名称 |
| 35 | `nationality_code` | character varying | 64 | — | — | 否 | 否 | — | 国籍代码 |
| 36 | `nationality_no` | character varying | 64 | — | — | 否 | 否 | — | 国籍编码 |
| 37 | `nationality_name` | character varying | 64 | — | — | 否 | 否 | — | 国籍名称 |
| 38 | `idcard_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别代码 |
| 39 | `idcard_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别编码 |
| 40 | `idcard_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别名称 |
| 41 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 证件号 |
| 42 | `med_insti_insur_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗保险代理键 |
| 43 | `med_insti_insur_id` | character varying | 64 | — | — | 否 | 否 | — | 医疗保险标识 |
| 44 | `med_insti_insur_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗保险编码 |
| 45 | `med_insti_insur_name` | character varying | 64 | — | — | 否 | 否 | — | 医疗保险名称 |
| 46 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 47 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 48 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 49 | `encounter_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型名称 |
| 50 | `req_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请病区代理键 |
| 51 | `req_ward_id` | character varying | 64 | — | — | 否 | 否 | — | 申请病区标识 |
| 52 | `req_ward_no` | character varying | 64 | — | — | 否 | 否 | — | 申请病区编码 |
| 53 | `req_ward_name` | character varying | 128 | — | — | 否 | 否 | — | 申请病区名称 |
| 54 | `bed_no` | character varying | 64 | — | — | 否 | 否 | — | 床号 |
| 55 | `newborn_no` | character varying | 64 | — | — | 否 | 否 | — | 婴儿序号 |
| 56 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请科室代理键 |
| 57 | `req_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 申请科室标识 |
| 58 | `req_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 申请科室编码 |
| 59 | `req_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 申请科室名称 |
| 60 | `req_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 申请医生代理键 |
| 61 | `req_doctor_by_id` | character varying | 64 | — | — | 否 | 否 | — | 申请医生标识 |
| 62 | `req_doctor_by_no` | character varying | 64 | — | — | 否 | 否 | — | 申请医生编码 |
| 63 | `req_doctor_by_name` | character varying | 128 | — | — | 否 | 否 | — | 申请医生名称 |
| 64 | `pat_prop_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病人特征代理键 |
| 65 | `pat_prop_id` | character varying | 64 | — | — | 否 | 否 | — | 病人特征标识 |
| 66 | `pat_prop_no` | character varying | 64 | — | — | 否 | 否 | — | 病人特征编码 |
| 67 | `pat_prop_name` | character varying | 128 | — | — | 否 | 否 | — | 病人特征名称 |
| 68 | `diagnosis_code` | character varying | 256 | — | — | 否 | 否 | — | 诊断代码 |
| 69 | `diagnosis_no` | character varying | 256 | — | — | 否 | 否 | — | 诊断编码 |
| 70 | `diagnosis_name` | character varying | 256 | — | — | 否 | 否 | — | 诊断名称 |
| 71 | `pathol_dx_desc` | character varying | 512 | — | — | 否 | 否 | — | 病理诊断(检验所用) |
| 72 | `specimen_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标本种类代理键 |
| 73 | `specimen_id` | character varying | 64 | — | — | 否 | 否 | — | 标本种类标识 |
| 74 | `specimen_no` | character varying | 64 | — | — | 否 | 否 | — | 标本种类编码 |
| 75 | `specimen_name` | character varying | 128 | — | — | 否 | 否 | — | 标本种类名称 |
| 76 | `specimen_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标本大类代理键 |
| 77 | `specimen_type_no` | character varying | 64 | — | — | 否 | 否 | — | 标本大类编码 |
| 78 | `specimen_type_name` | character varying | 128 | — | — | 否 | 否 | — | 标本大类名称 |
| 79 | `sample_desc_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标本说明代理键 |
| 80 | `sample_desc_id` | character varying | 64 | — | — | 否 | 否 | — | 标本说明标识 |
| 81 | `sample_desc_no` | character varying | 64 | — | — | 否 | 否 | — | 标本说明编码 |
| 82 | `sample_desc_name` | character varying | 128 | — | — | 否 | 否 | — | 标本说明名称 |
| 83 | `sample_place` | character varying | 64 | — | — | 否 | 否 | — | 采样站点 |
| 84 | `sample_place_name` | character varying | 128 | — | — | 否 | 否 | — | 采样站点名称 |
| 85 | `sampled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 采样时间 |
| 86 | `sampled_by_no` | character varying | 64 | — | — | 否 | 否 | — | 采样人编码 |
| 87 | `sampled_by_name` | character varying | 64 | — | — | 否 | 否 | — | 采样人名称 |
| 88 | `sampled_position_no` | character varying | 64 | — | — | 否 | 否 | — | 采集部位编码 |
| 89 | `sampled_position_name` | character varying | 128 | — | — | 否 | 否 | — | 采集部位名称 |
| 90 | `collect_type` | character varying | 256 | — | — | 否 | 否 | — | 采集方式(检验所用) |
| 91 | `collect_source` | character varying | 64 | — | — | 否 | 否 | — | 采集标本来源 |
| 92 | `bind_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 绑定时间 |
| 93 | `bind_by_no` | character varying | 64 | — | — | 否 | 否 | — | 绑定人编码 |
| 94 | `bind_by_name` | character varying | 64 | — | — | 否 | 否 | — | 绑定人姓名 |
| 95 | `bind_pc_name` | character varying | 256 | — | — | 否 | 否 | — | 绑定计算机名称 |
| 96 | `bind_batch_no` | character varying | 64 | — | — | 否 | 否 | — | 打印批号 |
| 97 | `unbind_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 取消绑定标志 |
| 98 | `sample_mod_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 更新采样时间标志 |
| 99 | `sample_mod_no` | character varying | 64 | — | — | 否 | 否 | — | 更新采样时间人编码 |
| 100 | `sample_mod_by_name` | character varying | 64 | — | — | 否 | 否 | — | 更新采样时间人姓名 |
| 101 | `sample_mod_pc_name` | character varying | 256 | — | — | 否 | 否 | — | 更新采样时间计算机名称 |
| 102 | `nurse_confirm_batch_no` | character varying | 64 | — | — | 否 | 否 | — | 护士派发批号 |
| 103 | `nurse_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 护士派发日期 |
| 104 | `nurse_confirm_no` | character varying | 64 | — | — | 否 | 否 | — | 护士派发编码 |
| 105 | `nurse_confirm_name` | character varying | 64 | — | — | 否 | 否 | — | 护士派发姓名 |
| 106 | `nurse_confirm_pc_name` | character varying | 64 | — | — | 否 | 否 | — | 护士派发计算机 |
| 107 | `attendant_plate` | character varying | 256 | — | — | 否 | 否 | — | 护工工号牌扫描 |
| 108 | `attendant_batch_no` | character varying | 64 | — | — | 否 | 否 | — | 护工签收批号 |
| 109 | `attendant_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 护工签收时间 |
| 110 | `attendant_sign_by_no` | character varying | 64 | — | — | 否 | 否 | — | 护工签收编码 |
| 111 | `attendant_sign_by_name` | character varying | 64 | — | — | 否 | 否 | — | 护工签收姓名 |
| 112 | `attendant_sign_pc_name` | character varying | 256 | — | — | 否 | 否 | — | 护工签收计算机 |
| 113 | `attendant_plate_2` | character varying | 256 | — | — | 否 | 否 | — | 护工工号牌扫描 |
| 114 | `attendant_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 护工确认时间 |
| 115 | `attendant_confirm_by_no` | character varying | 64 | — | — | 否 | 否 | — | 护工确认员工编码 |
| 116 | `attendant_confirm_by_name` | character varying | 256 | — | — | 否 | 否 | — | 护工确认员工姓名 |
| 117 | `attendant_confirm_pc_name` | character varying | 64 | — | — | 否 | 否 | — | 护工确认计算机 |
| 118 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 签收时间 |
| 119 | `sign_by_no` | character varying | 64 | — | — | 否 | 否 | — | 签收人编码 |
| 120 | `sign_by_name` | character varying | 256 | — | — | 否 | 否 | — | 签收人姓名 |
| 121 | `sign_batch_no` | character varying | 64 | — | — | 否 | 否 | — | 签收批号 |
| 122 | `sign_no` | character varying | 64 | — | — | 否 | 否 | — | 签收序号 |
| 123 | `sign_pc_name` | character varying | 64 | — | — | 否 | 否 | — | 签收计算机名称 |
| 124 | `split_by_no` | character varying | 64 | — | — | 否 | 否 | — | 条码拆解人编码 |
| 125 | `split_by_name` | character varying | 64 | — | — | 否 | 否 | — | 条码拆解人姓名 |
| 126 | `split_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 条码拆解时间 |
| 127 | `group_barcode_count` | numeric | — | 19 | 0 | 否 | 否 | — | 一组条码中条码数量 |
| 128 | `group_barcode_no` | character varying | 64 | — | — | 否 | 否 | — | 一组条码中条码序号 |
| 129 | `exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 执行时间 |
| 130 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 131 | `exec_dept_id` | character varying | 64 | — | — | 否 | 否 | — | 执行科室标识 |
| 132 | `exec_dept_no` | character varying | 64 | — | — | 否 | 否 | — | 执行科室编码 |
| 133 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 134 | `inst_no` | character varying | 64 | — | — | 否 | 否 | — | 入库仪器编码 |
| 135 | `inst_name` | character varying | 128 | — | — | 否 | 否 | — | 入库仪器名称 |
| 136 | `inst_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 仪器工作组代理键 |
| 137 | `inst_group_id` | character varying | 64 | — | — | 否 | 否 | — | 仪器工作组标识 |
| 138 | `inst_group_no` | character varying | 64 | — | — | 否 | 否 | — | 仪器工作组编码 |
| 139 | `inst_group_name` | character varying | 128 | — | — | 否 | 否 | — | 仪器工作组名称 |
| 140 | `barcode_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 条码分组代理键 |
| 141 | `barcode_group_id` | character varying | 64 | — | — | 否 | 否 | — | 条码分组标识 |
| 142 | `barcode_group_no` | character varying | 64 | — | — | 否 | 否 | — | 条码分组编码 |
| 143 | `barcode_group_name` | character varying | 128 | — | — | 否 | 否 | — | 条码分组名称 |
| 144 | `his_charging_item_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | HIS收费项目集合代理键 |
| 145 | `his_charging_item_group_id` | character varying | 512 | — | — | 否 | 否 | — | HIS收费项目集合标识 |
| 146 | `his_charging_item_group_no` | character varying | 512 | — | — | 否 | 否 | — | HIS收费项目集合编码 |
| 147 | `his_charging_item_group_name` | character varying | 4000 | — | — | 否 | 否 | — | HIS收费项目集合名称 |
| 148 | `group_item_group_no` | character varying | 512 | — | — | 否 | 否 | — | 组合项目代码 |
| 149 | `group_item_group_name` | character varying | 4000 | — | — | 否 | 否 | — | 组合项目名称 |
| 150 | `labtest_item_group_no` | character varying | 512 | — | — | 否 | 否 | — | LIS项目代码集合 |
| 151 | `charge_amount` | numeric | — | 19 | 4 | 否 | 否 | — | 收费金额 |
| 152 | `qt_work_group_id` | character varying | 64 | — | — | 否 | 否 | — | 质量指标专业组标识 |
| 153 | `qt_work_group_no` | character varying | 64 | — | — | 否 | 否 | — | 质量指标专业组编码 |
| 154 | `qt_work_group_name` | character varying | 128 | — | — | 否 | 否 | — | 质量指标专业组名称 |
| 155 | `qt_pat_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 质量指标病人类型代理键 |
| 156 | `qt_pat_type_no` | character varying | 64 | — | — | 否 | 否 | — | 质量指标病人类型编码 |
| 157 | `qt_pat_type_name` | character varying | 128 | — | — | 否 | 否 | — | 质量指标病人类型名称 |
| 158 | `qt_sample_status` | character varying | 64 | — | — | 否 | 否 | — | 标本状态 |
| 159 | `unqual_spc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 不合格标本标志 |
| 160 | `unqual_reason_type` | character varying | 64 | — | — | 否 | 否 | — | 不合格原因分类 |
| 161 | `unqual_reason_type_name` | character varying | 128 | — | — | 否 | 否 | — | 不合格原因分类名称 |
| 162 | `unqual_reason_info` | character varying | 256 | — | — | 否 | 否 | — | 不合格原因 |
| 163 | `unqual_spc_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 不合格标本工作组代理键 |
| 164 | `unqual_spc_group_id` | character varying | 64 | — | — | 否 | 否 | — | 不合格标本工作组标识 |
| 165 | `unqual_spc_group_no` | character varying | 64 | — | — | 否 | 否 | — | 不合格标本工作组编码 |
| 166 | `unqual_spc_group_name` | character varying | 128 | — | — | 否 | 否 | — | 不合格标本工作组名称 |
| 167 | `qt_operate_type` | character varying | 64 | — | — | 否 | 否 | — | 操作类型（撤销签收/拒绝签收/不合格登记） |
| 168 | `operated_by_no` | character varying | 64 | — | — | 否 | 否 | — | 操作人员编码 |
| 169 | `operated_by_name` | character varying | 128 | — | — | 否 | 否 | — | 操作人员名称 |
| 170 | `operated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 操作时间 |
| 171 | `urgent_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 加急标志 |
| 172 | `infect_disease_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 传染病标志 |
| 173 | `manual_registe` | character varying | 64 | — | — | 否 | 否 | — | 手工登记（0-正常1-手工2-输血3-三方下载） |
| 174 | `barcode_status` | character varying | 64 | — | — | 否 | 否 | — | 条码状态（5绑定0签收0.5部分入库1入库） |
| 175 | `multi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 混采总条码标志 |
| 176 | `multi_type` | character varying | 64 | — | — | 否 | 否 | — | 混采类型（单采/总条码/子条码） |
| 177 | `speci_type_error_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 标本类型错误标志 |
| 178 | `container_error_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 采集容器错误标志 |
| 179 | `volumn_error_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 采集量错误标志 |
| 180 | `hemoculture_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血培养标志 |
| 181 | `hemoculture_fail_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血培养污染标志 |
| 182 | `anticoagulant_fail_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗凝标本凝集标志 |
| 183 | `anticoagulant_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 需抗凝标本标志 |
| 184 | `lab_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 检验科标志 |
| 185 | `ref_inst_code` | character varying | 64 | — | — | 否 | 否 | — | 送检机构代码 |
| 186 | `test_inst_code` | character varying | 64 | — | — | 否 | 否 | — | 检验机构代码 |
| 187 | `his_req_no` | character varying | 64 | — | — | 否 | 否 | — | HIS申请单号 |
| 188 | `smoking_history` | character varying | 256 | — | — | 否 | 否 | — | 吸烟史(检验所用) |
| 189 | `medication` | character varying | 256 | — | — | 否 | 否 | — | 用药(检验所用) |
| 190 | `precautions` | character varying | 500 | — | — | 否 | 否 | — | 注意事项 |
| 191 | `lis_qctag_sample_id` | character varying | 64 | — | — | 是 | 是 | — | 检验报告标本管理标签ID |
| 192 | `specimen_type_id` | character varying | 64 | — | — | 否 | 否 | — | 标本大类标识 |
| 193 | `specimen_error_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 采血相关差错标志 |
| 194 | `iv_collection_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 静脉采血标志 |
| 195 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构 |
| 196 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 抽取时间 |
| 197 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 数据来源 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；197 列，主键 lis_qctag_sample_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
