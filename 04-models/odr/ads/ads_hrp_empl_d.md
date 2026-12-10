# ads_hrp_empl_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_hrp_empl_d` |
| 对象类型 | TABLE |
| 表注释 | ads_人力资源(hrp)_人力资源职工信息 |
| 字段数 | 86 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `empl_key` | numeric | — | 19 | 0 | 否 | 否 | — | 职工代理健 |
| 3 | `empl_id` | character varying | 20 | — | — | 否 | 否 | — | 职工标识 |
| 4 | `empl_no` | character varying | 20 | — | — | 否 | 否 | — | 职工工号 |
| 5 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理健 |
| 6 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 7 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 8 | `staff_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 在编标志 |
| 9 | `appt_expertise_key` | numeric | — | 19 | 0 | 否 | 否 | — | 聘任专业技术资格代理健 |
| 10 | `expertise_key` | numeric | — | 19 | 0 | 否 | 否 | — | 专业技术资格代理健 |
| 11 | `talent_pool_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 人才储备标志 |
| 12 | `title_key` | numeric | — | 19 | 0 | 否 | 否 | — | 职称代理健 |
| 13 | `title_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 职称类别代理健 |
| 14 | `doctor_job_title_grade_key` | numeric | — | 19 | 0 | 否 | 否 | — | 职称级别代理健 |
| 15 | `empl_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 职工类型代理健 |
| 16 | `phy_practice_scope_class_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医师执业范围大类代理健 |
| 17 | `phy_practice_scope_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医师执业范围小类代理健 |
| 18 | `highest_degree_key` | numeric | — | 19 | 0 | 否 | 否 | — | 最高学位代理健 |
| 19 | `hemo_expertise_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血液净化专业标识 |
| 20 | `hygienic_personnel_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 卫生技术人员标志 |
| 21 | `nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护士标志 |
| 22 | `ward_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病区护士标志 |
| 23 | `hos_infection_management_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医院感染管理专职人员标志 |
| 24 | `emergency_on_duty_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科在岗医师标志 |
| 25 | `emergency_fixation_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科固定医师标志 |
| 26 | `emergency_on_duty_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科在岗护士标志 |
| 27 | `emergency_fixation_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科固定护士标志 |
| 28 | `dept_critical_medic_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重症医学科医师标志 |
| 29 | `dept_critical_medici_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 重症医学科护士标志 |
| 30 | `dept_anesthesiology_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉科医师标志 |
| 31 | `chinese_medicine_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医科中医类别医师标志 |
| 32 | `chinese_medicine_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中医科护士标志 |
| 33 | `rehabilitation_dept_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复科医师标志 |
| 34 | `rehabilitation_dept_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复科护士标志 |
| 35 | `rehabilitation_division_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 康复师标志 |
| 36 | `id_dept_fixation_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科固定医师标志 |
| 37 | `id_dept_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科医师标识 |
| 38 | `id_dept_on_duty_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科在岗医师标志 |
| 39 | `id_dept_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科护士标志 |
| 40 | `id_dept_on_duty_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 感染性疾病科在岗护士标志 |
| 41 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 42 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键 |
| 43 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载日期 |
| 44 | `pedc_ward_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 儿科病区执业护士标志 |
| 45 | `wk_in_ward_less5y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病区工作年限＜5 年的护士 |
| 46 | `wk_in_ward_moer20y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病区工作年限 ≥ 20 年的护士 |
| 47 | `quid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 离职标志 |
| 48 | `pathologist_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理医师标志 |
| 49 | `pathologist_personnel_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理技术人员标志 |
| 50 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统id |
| 51 | `pharmacy_technical_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 药学专业技术人员标志 |
| 52 | `ultrasound_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声医生标识 |
| 53 | `operating_room_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术科室医师标志 |
| 54 | `operating_anesthesiology_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术间麻醉护士标志 |
| 55 | `anes_dept_fixed_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉科固定护士标识 |
| 56 | `bld_tran_dept_technical_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 输血科专职专业技术人员 |
| 57 | `employee_type_key` | numeric | — | 19 | 0 | 否 | 否 | 0 | 职工类型代理健 |
| 58 | `dept_pedc_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | 0 | 儿科医师标志 |
| 59 | `emergency_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊科标识 |
| 60 | `regn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 完成注册标识 |
| 61 | `fixed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 固定在岗标识 |
| 62 | `anes_dept_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉科护士标识 |
| 63 | `psychiatrist_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 精神科医师标志 |
| 64 | `graduate_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 最高学历研究生及以上医师标志 |
| 65 | `rads_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射科医师标志 |
| 66 | `pain_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛科医师标志 |
| 67 | `pain_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 疼痛科护士标志 |
| 68 | `registered_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 注册执业医师标志 |
| 69 | `burn_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 烧伤科标志；对应指标 HR_HCM_MGT_DOC_S_DCNT_MD_BURN / HR_HCM_MGT_NUR_S_DCNT_BURN |
| 70 | `doctor_staff_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 医师人员标志；对应指标 HR_HCM_MGT_DOC_S_DCNT_MD_BURN |
| 71 | `nursing_post_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护理岗位标志 1:是,0:否（执业护士人数口径必要条件） |
| 72 | `nur_work_lt1_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护龄<1年标志 1:是,0:否（工作年限<1年的执业护士数） |
| 73 | `nur_work_1to2_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护龄1≤y<2年标志 1:是,0:否（工作年限1≤y<2年的执业护士数） |
| 74 | `nur_work_2to5_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护龄2≤y<5年标志 1:是,0:否（工作年限2≤y<5年的执业护士数） |
| 75 | `nur_work_5to10_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护龄5≤y<10年标志 1:是,0:否（工作年限5≤y<10年的执业护士数） |
| 76 | `nur_work_10to20_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护龄10≤y<20年标志 1:是,0:否（工作年限10≤y<20年的执业护士数） |
| 77 | `nur_title_pn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护士（初级）职称标志 1:是,0:否（护士（初级）职称执业护士数） |
| 78 | `nur_title_ns_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 护师（初级）职称标志 1:是,0:否（护师（初级）职称执业护士数） |
| 79 | `nur_title_sns_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主管护师职称标志 1:是,0:否（主管护师职称执业护士数） |
| 80 | `nur_title_ans_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 副主任护师职称标志 1:是,0:否（副主任护师职称执业护士数） |
| 81 | `nur_title_cns_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主任护师职称标志 1:是,0:否（主任护师职称执业护士数） |
| 82 | `nur_edu_zz_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中专学历护士标志 1:是,0:否（中专学历执业护士数） |
| 83 | `nur_edu_col_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 大专学历护士标志 1:是,0:否（大专学历执业护士数） |
| 84 | `nur_edu_bac_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 本科学历护士标志 1:是,0:否（本科学历执业护士数） |
| 85 | `nur_edu_mas_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 硕士学历护士标志 1:是,0:否（硕士学历执业护士数） |
| 86 | `nur_edu_phd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 博士学历护士标志 1:是,0:否（博士学历执业护士数） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；86 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
