# dws_et_encounter_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_et_encounter_d` |
| 对象类型 | TABLE |
| 表注释 | dws_急诊急救(et)_急诊就诊日表 |
| 字段数 | 55 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 院区范围标识，主键1 |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统范围标识，主键2 |
| 3 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 4 | `updated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 更新时间 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 6 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | — | 当前有效标志，1:是,0:否 |
| 7 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 删除标志，1:删除,0:正常 |
| 8 | `src_sys` | character varying | 64 | — | — | 否 | 否 | — | 来源系统 |
| 9 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 急诊就诊标识 |
| 10 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键，关联 dim_encounter_type |
| 12 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 13 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 14 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称，急诊/门诊/住院/体检等 |
| 15 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 姓名 |
| 16 | `idcard_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别代码 |
| 17 | `idcard_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别编码 |
| 18 | `idcard_type_name` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别名称 |
| 19 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件号码 |
| 20 | `identity_type_code` | character varying | 64 | — | — | 否 | 否 | — | 身份标识类型代码 |
| 21 | `identity_type_no` | character varying | 64 | — | — | 否 | 否 | — | 身份标识类型编码 |
| 22 | `identity_type_name` | character varying | 64 | — | — | 否 | 否 | — | 身份标识类型名称 |
| 23 | `identity_no` | character varying | 64 | — | — | 否 | 否 | — | 身份标识号码 |
| 24 | `case_no` | character varying | 64 | — | — | 否 | 否 | — | 病案号 |
| 25 | `contact_name` | character varying | 128 | — | — | 否 | 否 | — | 联系人姓名 |
| 26 | `telephone_no` | character varying | 64 | — | — | 否 | 否 | — | 电话号码 |
| 27 | `inpat_enc_reg_seq_no` | character varying | 64 | — | — | 否 | 否 | — | 住院就诊登记流水号 |
| 28 | `med_insti_insur_name` | character varying | 128 | — | — | 否 | 否 | — | 医疗机构的医疗保险名称 |
| 29 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键，dim_person_gender |
| 30 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码 |
| 31 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码 |
| 32 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称 |
| 33 | `age` | numeric | — | 4 | 0 | 否 | 否 | — | 就诊时年龄 |
| 34 | `age_unit` | character varying | 64 | — | — | 否 | 否 | — | 就诊时年龄单位，岁/月/天 |
| 35 | `visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 就诊时间，默认当前统计时间范围 |
| 36 | `depart_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 离急诊时间 |
| 37 | `visit_way_key` | numeric | — | 19 | 0 | 否 | 否 | — | 来院方式代理键，dim_visit_way |
| 38 | `visit_way_code` | character varying | 64 | — | — | 否 | 否 | — | 来院方式代码 |
| 39 | `visit_way_no` | character varying | 64 | — | — | 否 | 否 | — | 来院方式编码 |
| 40 | `visit_way_name` | character varying | 128 | — | — | 否 | 否 | — | 来院方式名称，自行来院/120转运/转诊/其他 |
| 41 | `return_to_key` | numeric | — | 19 | 0 | 否 | 否 | — | 急诊转归代理键，dim_return_to |
| 42 | `return_to_code` | character varying | 64 | — | — | 否 | 否 | — | 急诊转归代码 |
| 43 | `return_to_no` | character varying | 64 | — | — | 否 | 否 | — | 急诊转归编码 |
| 44 | `return_to_name` | character varying | 128 | — | — | 否 | 否 | — | 急诊转归名称，离院/留观/住院/转院/死亡 |
| 45 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键，dim_dept |
| 46 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 47 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编号 |
| 48 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 49 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键，dim_doctor |
| 50 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 医生标识 |
| 51 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 医生编号 |
| 52 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 医生名称 |
| 53 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院soid |
| 54 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 55 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；55 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
