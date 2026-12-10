# dws_od_inp_record_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_inp_record_d` |
| 对象类型 | TABLE |
| 表注释 | dws_od_inp_住院就诊基本档案 |
| 字段数 | 97 |
| 主键 | `sys_soid`, `hospital_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 是 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 20 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 源表时间戳 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载时间 |
| 6 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 7 | `source_encounter_id` | character varying | 64 | — | — | 否 | 是 | — | 源就诊标识 |
| 8 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 9 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码-冗 |
| 10 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称-冗 |
| 11 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 个人信息标识 |
| 12 | `imrn` | character varying | 64 | — | — | 否 | 否 | — | 住院病历号 |
| 13 | `case_no` | character varying | 32 | — | — | 否 | 否 | — | 病案号 |
| 14 | `family_name` | character varying | 64 | — | — | 否 | 否 | — | 姓 |
| 15 | `given_name` | character varying | 64 | — | — | 否 | 否 | — | 名 |
| 16 | `mid_name` | character varying | 128 | — | — | 否 | 否 | — | 中间名 |
| 17 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 姓名 |
| 18 | `pinyin` | character varying | 64 | — | — | 否 | 否 | — | 拼音 |
| 19 | `wubi` | character varying | 64 | — | — | 否 | 否 | — | 五笔 |
| 20 | `contact_name` | character varying | 128 | — | — | 否 | 否 | — | 联系人姓名 |
| 21 | `contact_family_name` | character varying | 64 | — | — | 否 | 否 | — | 联系人-姓 |
| 22 | `contact_given_name` | character varying | 64 | — | — | 否 | 否 | — | 联系人-名 |
| 23 | `contact_mid_name` | character varying | 128 | — | — | 否 | 否 | — | 联系人-中间名 |
| 24 | `age` | character varying | 32 | — | — | 否 | 否 | — | 年龄 |
| 25 | `age_segment_code` | character varying | 64 | — | — | 否 | 否 | — | 年龄分段代码 |
| 26 | `age_segment_desc` | character varying | 64 | — | — | 否 | 否 | — | 年龄分段说明 |
| 27 | `nationality_code` | character varying | 64 | — | — | 否 | 否 | — | 国籍代码 |
| 28 | `nationality_no` | character varying | 64 | — | — | 否 | 否 | — | 国籍编码-冗 |
| 29 | `nationality_name` | character varying | 128 | — | — | 否 | 否 | — | 国籍名称-冗 |
| 30 | `nation_code` | character varying | 64 | — | — | 否 | 否 | — | 民族代码 |
| 31 | `nation_no` | character varying | 64 | — | — | 否 | 否 | — | 民族编码-冗 |
| 32 | `nation_name` | character varying | 128 | — | — | 否 | 否 | — | 民族名称-冗 |
| 33 | `religion_code` | character varying | 64 | — | — | 否 | 否 | — | 宗教信仰代码 |
| 34 | `religion_no` | character varying | 64 | — | — | 否 | 否 | — | 宗教信仰编码-冗 |
| 35 | `religion_name` | character varying | 128 | — | — | 否 | 否 | — | 宗教信仰名称-冗 |
| 36 | `marital_status_code` | character varying | 64 | — | — | 否 | 否 | — | 婚姻状况代码 |
| 37 | `marital_status_no` | character varying | 64 | — | — | 否 | 否 | — | 婚姻状况编码-冗 |
| 38 | `marital_status_name` | character varying | 128 | — | — | 否 | 否 | — | 婚姻状况名称-冗 |
| 39 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码 |
| 40 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码-冗 |
| 41 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称-冗 |
| 42 | `idcard_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别代码（默认） |
| 43 | `idcard_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别编码-冗 |
| 44 | `idcard_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊证件类别名称-冗 |
| 45 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件号码（默认） |
| 46 | `identity_type_code` | character varying | 64 | — | — | 否 | 否 | — | 身份证类型代码（默认） |
| 47 | `identity_type_no` | character varying | 64 | — | — | 否 | 否 | — | 身份证类型编码-冗 |
| 48 | `identity_type_name` | character varying | 128 | — | — | 否 | 否 | — | 身份证类型名称-冗 |
| 49 | `identity_no` | character varying | 64 | — | — | 否 | 否 | — | 个人身份证号码（默认） |
| 50 | `telephone_no` | character varying | 64 | — | — | 否 | 否 | — | 电话号码 |
| 51 | `addr_country_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-国家代码 |
| 52 | `addr_country_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-国家编码-冗 |
| 53 | `addr_country_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-国家名称-冗 |
| 54 | `addr_province_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)代码 |
| 55 | `addr_province_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)编码-冗 |
| 56 | `addr_province_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)名称-冗 |
| 57 | `addr_city_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-市(地区、州)代码 |
| 58 | `addr_city_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-市(地区、州)编码-冗 |
| 59 | `addr_city_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-市(地区、州)名称-冗 |
| 60 | `addr_county_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-县(区)代码 |
| 61 | `addr_county_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-县(区)编码-冗 |
| 62 | `addr_county_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-县(区)名称-冗 |
| 63 | `addr_town_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)代码 |
| 64 | `addr_town_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)编码-冗 |
| 65 | `addr_town_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)名称-冗 |
| 66 | `addr_village` | character varying | 128 | — | — | 否 | 否 | — | 地址-村(街、路、弄等) |
| 67 | `addr_house_no` | character varying | 128 | — | — | 否 | 否 | — | 地址-门牌号码 |
| 68 | `postal_no` | character varying | 64 | — | — | 否 | 否 | — | 邮政编码 |
| 69 | `addr_detail` | character varying | 256 | — | — | 否 | 否 | — | 详细地址 |
| 70 | `special_care_level_code` | character varying | 64 | — | — | 否 | 否 | — | 关照等级代码 |
| 71 | `special_care_level_no` | character varying | 64 | — | — | 否 | 否 | — | 关照等级编码-冗 |
| 72 | `special_care_level_name` | character varying | 128 | — | — | 否 | 否 | — | 关照等级名称-冗 |
| 73 | `poverty_level_code` | character varying | 64 | — | — | 否 | 否 | — | 贫困等级代码 |
| 74 | `poverty_level_no` | character varying | 64 | — | — | 否 | 否 | — | 贫困等级编码-冗 |
| 75 | `poverty_level_name` | character varying | 128 | — | — | 否 | 否 | — | 贫困等级名称-冗 |
| 76 | `employee_id` | character varying | 64 | — | — | 否 | 否 | — | 员工标识 |
| 77 | `employee_no` | character varying | 64 | — | — | 否 | 否 | — | 员工编码-冗 |
| 78 | `patient_secret_level_code` | character varying | 64 | — | — | 否 | 否 | — | 患者信息保密代码 |
| 79 | `patient_secret_level_no` | character varying | 32 | — | — | 否 | 否 | — | 患者信息保密编码-冗 |
| 80 | `patient_secret_level_name` | character varying | 64 | — | — | 否 | 否 | — | 患者信息保密名称-冗 |
| 81 | `fam_plan_type_code` | character varying | 64 | — | — | 否 | 否 | — | 计划生育类别代码 |
| 82 | `fam_plan_type_no` | character varying | 64 | — | — | 否 | 否 | — | 计划生育类别编码 |
| 83 | `fam_plan_type_name` | character varying | 128 | — | — | 否 | 否 | — | 计划生育类别名称 |
| 84 | `fam_plan_op_type_code` | character varying | 64 | — | — | 否 | 否 | — | 计划生育手术类别代码 |
| 85 | `fam_plan_op_type_no` | character varying | 64 | — | — | 否 | 否 | — | 计划生育手术类别编码 |
| 86 | `fam_plan_op_type_name` | character varying | 128 | — | — | 否 | 否 | — | 计划生育手术类别名称 |
| 87 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院SOID |
| 88 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 89 | `is_del` | smallint | — | 16 | 0 | 否 | 是 | — | 逻辑删除 |
| 90 | `created_at` | timestamp without time zone | — | — | — | 否 | 是 | — | 创建日期时间 |
| 91 | `modified_at` | timestamp without time zone | — | — | — | 否 | 是 | — | 最后修改日期时间 |
| 92 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理健 |
| 93 | `birth_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 出生日期 |
| 94 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 95 | `bld_donation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 献血者标志 |
| 96 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |
| 97 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；97 列，主键 sys_soid, hospital_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
