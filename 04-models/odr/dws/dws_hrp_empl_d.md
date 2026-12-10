# dws_hrp_empl_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_hrp_empl_d` |
| 对象类型 | TABLE |
| 表注释 | dws_人力资源(hrp)_人力资源职工信息 |
| 字段数 | 158 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `empl_no`, `time_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `empl_key` | numeric | — | 19 | 0 | 否 | 否 | — | 职工代理健 |
| 5 | `empl_id` | character varying | 60 | — | — | 否 | 否 | — | 职工标识 |
| 6 | `empl_no` | character varying | 60 | — | — | 是 | 是 | — | 职工工号 |
| 7 | `empl_name` | character varying | 32 | — | — | 否 | 否 | — | 职工名称 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理健 |
| 9 | `gender_code` | character varying | 64 | — | — | 否 | 否 | — | 性别代码 |
| 10 | `gender_name` | character varying | 12 | — | — | 否 | 否 | — | 性别名称 |
| 11 | `birth_date` | date | — | — | — | 否 | 否 | — | 出生日期 |
| 12 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | 身份证件号码 |
| 13 | `empl_phone` | character varying | 60 | — | — | 否 | 否 | — | 职工电话 |
| 14 | `empl_email` | character varying | 128 | — | — | 否 | 否 | — | 职工邮箱 |
| 15 | `marital_status_code` | character varying | 32 | — | — | 否 | 否 | — | 婚姻状况代码 |
| 16 | `marital_status_name` | character varying | 64 | — | — | 否 | 否 | — | 婚姻状况名称 |
| 17 | `procreative_status_code` | character varying | 32 | — | — | 否 | 否 | — | 生育状况代码 |
| 18 | `political_status_code` | character varying | 32 | — | — | 否 | 否 | — | 政治面貌代码 |
| 19 | `political_status_name` | character varying | 32 | — | — | 否 | 否 | — | 政治面貌名称 |
| 20 | `first_work_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 参加工作日期 |
| 21 | `work_start_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 入职日期 |
| 22 | `work_end_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 离职日期 |
| 23 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 24 | `dept_code` | character varying | 32 | — | — | 否 | 否 | — | 科室编码 |
| 25 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 26 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 27 | `ward_code` | character varying | 32 | — | — | 否 | 否 | — | 病区编码 |
| 28 | `ward_name` | character varying | 64 | — | — | 否 | 否 | — | 病区名称 |
| 29 | `residential_address` | character varying | 256 | — | — | 否 | 否 | — | 详细居住地址 |
| 30 | `nationality_code` | character varying | 32 | — | — | 否 | 否 | — | 国籍代码 |
| 31 | `nationality_name` | character varying | 128 | — | — | 否 | 否 | — | 国籍名称 |
| 32 | `ethnic_group_code` | character varying | 32 | — | — | 否 | 否 | — | 民族代码 |
| 33 | `ethnic_group_name` | character varying | 64 | — | — | 否 | 否 | — | 民族名称 |
| 34 | `province_code` | character varying | 32 | — | — | 否 | 否 | — | 省市代码 |
| 35 | `province_name` | character varying | 64 | — | — | 否 | 否 | — | 省市名称 |
| 36 | `staff_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 在编标志 |
| 37 | `empl_work_status_code` | character varying | 32 | — | — | 否 | 否 | — | 工作状态代码 |
| 38 | `empl_work_status_name` | character varying | 32 | — | — | 否 | 否 | — | 工作状态名称 |
| 39 | `appt_expertise_key` | numeric | — | 19 | 0 | 否 | 否 | — | 聘任专业技术资格代理健 |
| 40 | `appt_expertise_code` | character varying | 32 | — | — | 否 | 否 | — | 聘任专业技术资格代码 |
| 41 | `appt_expertise_name` | character varying | 32 | — | — | 否 | 否 | — | 聘任专业技术资格名称 |
| 42 | `expertise_key` | numeric | — | 19 | 0 | 否 | 否 | — | 专业技术资格代理健 |
| 43 | `expertise_code` | character varying | 32 | — | — | 否 | 否 | — | 专业技术资格代码 |
| 44 | `expertise_name` | character varying | 32 | — | — | 否 | 否 | — | 专业技术资格名称 |
| 45 | `talent_pool_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 人才储备标志 |
| 46 | `title_key` | numeric | — | 19 | 0 | 否 | 否 | — | 职称代理健 |
| 47 | `title_code` | character varying | 32 | — | — | 否 | 否 | — | 职称代码 |
| 48 | `title_name` | character varying | 32 | — | — | 否 | 否 | — | 职称名称 |
| 49 | `title_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 职称类别代理健 |
| 50 | `title_category_code` | character varying | 32 | — | — | 否 | 否 | — | 职称类别代码 |
| 51 | `title_category_name` | character varying | 32 | — | — | 否 | 否 | — | 职称类别名称 |
| 52 | `doctor_job_title_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 职称级别代理健 |
| 53 | `title_level_code` | character varying | 32 | — | — | 否 | 否 | — | 聘任专业技术资格代码 |
| 54 | `title_level_name` | character varying | 32 | — | — | 否 | 否 | — | 聘任专业技术资格名称 |
| 55 | `employee_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 职工类型代理健 |
| 56 | `empl_type_code` | character varying | 32 | — | — | 否 | 否 | — | 职工类型代码 |
| 57 | `empl_type_name` | character varying | 32 | — | — | 否 | 否 | — | 职工类型名称 |
| 58 | `education_code` | character varying | 32 | — | — | 否 | 否 | — | 学历代码 |
| 59 | `education_name` | character varying | 32 | — | — | 否 | 否 | — | 学历名称 |
| 60 | `phy_practice_scope_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医师执业范围大类代理健 |
| 61 | `phy_practice_scope_class_code` | character varying | 32 | — | — | 否 | 否 | — | 医师执业范围大类代码 |
| 62 | `phy_practice_scope_class_name` | character varying | 32 | — | — | 否 | 否 | — | 医师执业范围大类名称 |
| 63 | `phy_practice_scope_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医师执业范围小类代理健 |
| 64 | `phy_practice_scope_type_code` | character varying | 32 | — | — | 否 | 否 | — | 医师执业范围小类代码 |
| 65 | `phy_practice_scope_type_name` | character varying | 32 | — | — | 否 | 否 | — | 医师执业范围小类名称 |
| 66 | `highest_degree_key` | numeric | — | 19 | 0 | 否 | 否 | — | 最高学位代理健 |
| 67 | `highest_degree_code` | character varying | 32 | — | — | 否 | 否 | — | 最高学位代码 |
| 68 | `highest_degree_name` | character varying | 32 | — | — | 否 | 否 | — | 最高学位名称 |
| 69 | `highest_edu_college_code` | character varying | 255 | — | — | 否 | 否 | — | 最高学历毕业院校代码 |
| 70 | `highest_edu_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 最高学历毕业时间 |
| 71 | `highest_edu_college_name` | character varying | 255 | — | — | 否 | 否 | — | 最高学位毕业院校名称 |
| 72 | `highest_degree_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 最高学位授予日期 |
| 73 | `personal_summary` | character varying | 2000 | — | — | 否 | 否 | — | 个人小结 |
| 74 | `yearend_summary` | character varying | 2000 | — | — | 否 | 否 | — | 年终总结 |
| 75 | `entry_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 录入日期 |
| 76 | `entry_by` | character varying | 64 | — | — | 否 | 否 | — | 录入人工号 |
| 77 | `hemo_expertise_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血液净化专业标志 |
| 78 | `hygienic_personnel_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 卫生技术人员标志 |
| 79 | `nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护士标志 |
| 80 | `ward_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病区护士标志 |
| 81 | `hos_infection_management_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医院感染管理专职人员标志 |
| 82 | `emergency_on_duty_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科在岗医师标志 |
| 83 | `emergency_fixation_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科固定医师标志 |
| 84 | `emergency_on_duty_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科在岗护士标志 |
| 85 | `emergency_fixation_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科固定护士标志 |
| 86 | `dept_critical_medic_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重症医学科医师标志 |
| 87 | `dept_critical_medici_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重症医学科护士标志 |
| 88 | `dept_anesthesiology_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉科医师标志 |
| 89 | `chinese_medicine_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医科中医类别医师标志 |
| 90 | `chinese_medicine_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医科护士标志 |
| 91 | `rehabilitation_dept_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复科医师标志 |
| 92 | `rehabilitation_dept_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复科护士标志 |
| 93 | `rehabilitation_division_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复师标志 |
| 94 | `id_dept_fixation_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科固定医师标志 |
| 95 | `id_dept_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科医师标志 |
| 96 | `id_dept_on_duty_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科在岗医师标志 |
| 97 | `id_dept_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科护士标志 |
| 98 | `id_dept_on_duty_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科在岗护士标志 |
| 99 | `entry_by_name` | character varying | 64 | — | — | 否 | 否 | — | 录入人名称 |
| 100 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 101 | `is_del` | integer | — | 32 | 0 | 否 | 否 | — | 逻辑删除 |
| 102 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 103 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改日期时间 |
| 104 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 105 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 106 | `pathologist_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理医师标志 |
| 107 | `pathologist_personnel_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理技术人员标志 |
| 108 | `empl_desc` | character varying | 64 | — | — | 否 | 否 | — | 人员类别 |
| 109 | `birth_desc` | character varying | 64 | — | — | 否 | 否 | — | 年龄段 |
| 110 | `age` | numeric | — | 19 | 0 | 否 | 否 | — | 年龄 |
| 111 | `station` | character varying | 64 | — | — | 否 | 否 | — | 岗位类别 |
| 112 | `major` | character varying | 64 | — | — | 否 | 否 | — | 专业 |
| 113 | `position_type` | character varying | 128 | — | — | 否 | 否 | — | 职务类型 |
| 114 | `position` | character varying | 64 | — | — | 否 | 否 | — | 职务 |
| 115 | `position_level` | character varying | 64 | — | — | 否 | 否 | — | 职务级别 |
| 116 | `title_levle` | character varying | 64 | — | — | 否 | 否 | — | 职称级别 |
| 117 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 统计标志 |
| 118 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键 |
| 119 | `operating_room_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术科室医师标志 |
| 120 | `operating_anesthesiology_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术间麻醉护士标志 |
| 121 | `pharmacy_technical_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药学专业技术人员标志 |
| 122 | `anes_dept_fixed_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉科固定护士标识 |
| 123 | `dept_pedc_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科医师标志 |
| 124 | `regn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 完成注册标识 |
| 125 | `fixed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 固定在岗标识 |
| 126 | `anes_dept_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉科护士标识 |
| 127 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 128 | `psychiatrist_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 精神科医师标志 |
| 129 | `rads_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射科医师标志 |
| 130 | `pain_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛科医师标志 |
| 131 | `pain_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛科护士标志 |
| 132 | `ultrasound_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声医生标识 |
| 133 | `on_duty_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 在岗统计标志 |
| 134 | `primary_practice_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主要执业机构标志 |
| 135 | `registered_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 注册执业医师标志 |
| 136 | `snapshot_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 人力快照时间 |
| 138 | `nursing_post_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护理岗位标志；1:是,0:否；TAG 物化，护理岗位人员口径 |
| 139 | `nur_work_lt1_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护龄小于1年标志；1:是,0:否；work_start_date 至 SNAPSHOT_AT 小于1年 |
| 140 | `nur_work_1to2_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护龄1至2年标志；1:是,0:否；护龄满1年且小于2年 |
| 141 | `nur_work_2to5_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护龄2至5年标志；1:是,0:否；护龄满2年且小于5年 |
| 142 | `nur_work_5to10_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护龄5至10年标志；1:是,0:否；护龄满5年且小于10年 |
| 143 | `nur_work_10to20_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护龄10至20年标志；1:是,0:否；护龄满10年且小于20年 |
| 144 | `nur_title_pn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护士职称标志；1:是,0:否；DICT 职称物化为护士 |
| 145 | `nur_title_ns_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护师职称标志；1:是,0:否；DICT 职称物化为护师 |
| 146 | `nur_title_sns_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主管护师职称标志；1:是,0:否；DICT 职称物化为主管护师 |
| 147 | `nur_title_ans_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 副主任护师职称标志；1:是,0:否；DICT 职称物化为副主任护师 |
| 148 | `nur_title_cns_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主任护师职称标志；1:是,0:否；DICT 职称物化为主任护师 |
| 149 | `nur_edu_zz_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中专学历护士标志；1:是,0:否；DICT 学历物化为中专 |
| 150 | `nur_edu_col_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 大专学历护士标志；1:是,0:否；DICT 学历物化为大专 |
| 151 | `nur_edu_bac_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 本科学历护士标志；1:是,0:否；DICT 学历物化为本科 |
| 152 | `nur_edu_mas_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 硕士学历护士标志；1:是,0:否；DICT 学历物化为硕士 |
| 153 | `nur_edu_phd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 博士学历护士标志；1:是,0:否；DICT 学历物化为博士 |
| 154 | `burn_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 烧伤科标志；1:是(所属科室为烧伤科),0:否; DICT物化:DICT_DEPT.科室 = 烧伤科 |
| 155 | `doctor_staff_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医师人员类型标志；1:是(人员类型为医师),0:否; DICT物化:DICT_STAFF_TYPE.人员类型 = 医师 |
| 156 | `emergency_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科标志；1:是,0:否；术语物化:DEPT_NAME 含 急诊 |
| 157 | `bld_tran_dept_technical_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 输血科技术人员标志；1:是,0:否；术语物化:APPT_EXPERTISE_NAME 含 输血 |
| 158 | `graduate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 研究生及以上学历标志；1:是,0:否；学历物化:研究生/硕士/博士 |
| 159 | `pedc_ward_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科病区护士标志；1:是,0:否；病区护士且 WARD_NAME 含 儿科 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；158 列，主键 hosp_scope_soid, sys_soid, empl_no, time_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
