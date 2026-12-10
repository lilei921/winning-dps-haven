# dws_od_outp_record_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_od_outp_record_d` |
| 对象类型 | TABLE |
| 表注释 | dws_od_outp_门诊就诊基本档案 |
| 字段数 | 102 |
| 主键 | `hospital_soid`, `encounter_id`, `sys_soid` |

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
| 12 | `omrn` | character varying | 64 | — | — | 否 | 否 | — | 门（急）诊病历号 |
| 13 | `family_name` | character varying | 64 | — | — | 否 | 否 | — | 姓 |
| 14 | `given_name` | character varying | 64 | — | — | 否 | 否 | — | 名 |
| 15 | `mid_name` | character varying | 128 | — | — | 否 | 否 | — | 中间名 |
| 16 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 姓名 |
| 17 | `pinyin` | character varying | 64 | — | — | 否 | 否 | — | 拼音 |
| 18 | `wubi` | character varying | 64 | — | — | 否 | 否 | — | 五笔 |
| 19 | `contact_name` | character varying | 128 | — | — | 否 | 否 | — | 联系人姓名 |
| 20 | `contact_family_name` | character varying | 64 | — | — | 否 | 否 | — | 联系人-姓 |
| 21 | `contact_given_name` | character varying | 64 | — | — | 否 | 否 | — | 联系人-名 |
| 22 | `contact_mid_name` | character varying | 128 | — | — | 否 | 否 | — | 联系人-中间名 |
| 23 | `age` | character varying | 32 | — | — | 否 | 否 | — | 年龄 |
| 24 | `age_segment_code` | character varying | 64 | — | — | 否 | 否 | — | 年龄分段代码 |
| 25 | `age_segment_desc` | character varying | 64 | — | — | 否 | 否 | — | 年龄分段说明 |
| 26 | `nationality_code` | character varying | 64 | — | — | 否 | 否 | — | 国籍代码 |
| 27 | `nationality_no` | character varying | 64 | — | — | 否 | 否 | — | 国籍编码-冗 |
| 28 | `nationality_name` | character varying | 128 | — | — | 否 | 否 | — | 国籍名称-冗 |
| 29 | `nation_code` | character varying | 64 | — | — | 否 | 否 | — | 民族代码 |
| 30 | `nation_no` | character varying | 64 | — | — | 否 | 否 | — | 民族编码-冗 |
| 31 | `nation_name` | character varying | 128 | — | — | 否 | 否 | — | 民族名称-冗 |
| 32 | `religion_code` | character varying | 64 | — | — | 否 | 否 | — | 宗教信仰代码 |
| 33 | `religion_no` | character varying | 64 | — | — | 否 | 否 | — | 宗教信仰编码-冗 |
| 34 | `religion_name` | character varying | 128 | — | — | 否 | 否 | — | 宗教信仰名称-冗 |
| 35 | `marital_status_code` | character varying | 64 | — | — | 否 | 否 | — | 婚姻状况代码 |
| 36 | `marital_status_no` | character varying | 64 | — | — | 否 | 否 | — | 婚姻状况编码-冗 |
| 37 | `marital_status_name` | character varying | 128 | — | — | 否 | 否 | — | 婚姻状况名称-冗 |
| 38 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码 |
| 39 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | 性别编码-冗 |
| 40 | `gender_name` | character varying | 128 | — | — | 否 | 否 | — | 性别名称-冗 |
| 41 | `idcard_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别代码（默认） |
| 42 | `idcard_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件类别编码-冗 |
| 43 | `idcard_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊证件类别名称-冗 |
| 44 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊证件号码（默认） |
| 45 | `identity_type_code` | character varying | 64 | — | — | 否 | 否 | — | 身份证类型代码（默认） |
| 46 | `identity_type_no` | character varying | 64 | — | — | 否 | 否 | — | 身份证类型编码-冗 |
| 47 | `identity_type_name` | character varying | 128 | — | — | 否 | 否 | — | 身份证类型名称-冗 |
| 48 | `identity_no` | character varying | 64 | — | — | 否 | 否 | — | 个人身份证号码（默认） |
| 49 | `telephone_no` | character varying | 64 | — | — | 否 | 否 | — | 电话号码 |
| 50 | `addr_country_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-国家代码 |
| 51 | `addr_country_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-国家编码-冗 |
| 52 | `addr_country_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-国家名称-冗 |
| 53 | `addr_province_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)代码 |
| 54 | `addr_province_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)编码-冗 |
| 55 | `addr_province_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-省(自治区、直辖市)名称-冗 |
| 56 | `addr_city_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-市(地区、州)代码 |
| 57 | `addr_city_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-市(地区、州)编码-冗 |
| 58 | `addr_city_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-市(地区、州)名称-冗 |
| 59 | `addr_county_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-县(区)代码 |
| 60 | `addr_county_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-县(区)编码-冗 |
| 61 | `addr_county_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-县(区)名称-冗 |
| 62 | `addr_town_code` | character varying | 64 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)代码 |
| 63 | `addr_town_no` | character varying | 64 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)编码-冗 |
| 64 | `addr_town_name` | character varying | 128 | — | — | 否 | 否 | — | 地址-乡(镇、街道办事处)名称-冗 |
| 65 | `addr_village` | character varying | 128 | — | — | 否 | 否 | — | 地址-村(街、路、弄等) |
| 66 | `addr_house_no` | character varying | 128 | — | — | 否 | 否 | — | 地址-门牌号码 |
| 67 | `postal_no` | character varying | 64 | — | — | 否 | 否 | — | 邮政编码 |
| 68 | `addr_detail` | character varying | 256 | — | — | 否 | 否 | — | 详细地址 |
| 69 | `special_care_level_code` | character varying | 64 | — | — | 否 | 否 | — | 关照等级代码 |
| 70 | `special_care_level_no` | character varying | 64 | — | — | 否 | 否 | — | 关照等级编码-冗 |
| 71 | `special_care_level_name` | character varying | 128 | — | — | 否 | 否 | — | 关照等级名称-冗 |
| 72 | `poverty_level_code` | character varying | 64 | — | — | 否 | 否 | — | 贫困等级代码 |
| 73 | `poverty_level_no` | character varying | 64 | — | — | 否 | 否 | — | 贫困等级编码-冗 |
| 74 | `poverty_level_name` | character varying | 128 | — | — | 否 | 否 | — | 贫困等级名称-冗 |
| 75 | `patient_secret_level_code` | character varying | 64 | — | — | 否 | 否 | — | 患者信息保密代码 |
| 76 | `patient_secret_level_no` | character varying | 32 | — | — | 否 | 否 | — | 患者信息保密编码-冗 |
| 77 | `patient_secret_level_name` | character varying | 64 | — | — | 否 | 否 | — | 患者信息保密名称-冗 |
| 78 | `education_code` | character varying | 64 | — | — | 否 | 否 | — | 学历代码 |
| 79 | `education_no` | character varying | 64 | — | — | 否 | 否 | — | 学历编码-冗 |
| 80 | `education_name` | character varying | 128 | — | — | 否 | 否 | — | 学历名称-冗 |
| 81 | `degree_code` | character varying | 64 | — | — | 否 | 否 | — | 学位代码 |
| 82 | `degree_no` | character varying | 64 | — | — | 否 | 否 | — | 学位编码-冗 |
| 83 | `degree_name` | character varying | 128 | — | — | 否 | 否 | — | 学位名称-冗 |
| 84 | `occupation_code` | character varying | 64 | — | — | 否 | 否 | — | 职业分类代码 |
| 85 | `occupation_no` | character varying | 64 | — | — | 否 | 否 | — | 职业分类编码-冗 |
| 86 | `occupation_name` | character varying | 128 | — | — | 否 | 否 | — | 职业分类名称-冗 |
| 87 | `professional_title_code` | character varying | 64 | — | — | 否 | 否 | — | 职称代码 |
| 88 | `professional_title_no` | character varying | 64 | — | — | 否 | 否 | — | 职称编码-冗 |
| 89 | `professional_title_name` | character varying | 128 | — | — | 否 | 否 | — | 职称名称-冗 |
| 90 | `company_name` | character varying | 128 | — | — | 否 | 否 | — | 工作单位名称 |
| 91 | `company_telephone` | character varying | 24 | — | — | 否 | 否 | — | 工作单位电话号码 |
| 92 | `company_nature_code` | character varying | 64 | — | — | 否 | 否 | — | 单位性质代码 |
| 93 | `company_nature_no` | character varying | 64 | — | — | 否 | 否 | — | 单位性质编码-冗 |
| 94 | `company_nature_name` | character varying | 128 | — | — | 否 | 否 | — | 单位性质名称-冗 |
| 95 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院SOID |
| 96 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 97 | `is_del` | smallint | — | 16 | 0 | 否 | 是 | — | 逻辑删除 |
| 98 | `created_at` | timestamp without time zone | — | — | — | 否 | 是 | — | 创建日期时间 |
| 99 | `modified_at` | timestamp without time zone | — | — | — | 否 | 是 | — | 最后修改日期时间 |
| 100 | `bld_donation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 献血者标志 |
| 101 | `hosp_scope_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院机构SOID |
| 102 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；102 列，主键 hospital_soid, encounter_id, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
