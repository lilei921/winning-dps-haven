# ads_mahp_mra_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_mahp_mra_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_病案管理(mra)_病案归档指标汇总表（关联住院就诊模型） |
| 字段数 | 54 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（出院科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 11 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 12 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 15 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 16 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 17 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 18 | `oper_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医生代理键 |
| 19 | `rptd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 归档病案数 |
| 20 | `rptd_2d_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 2个工作日内归档病案数 |
| 21 | `rptd_adm_24h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院记录24小时内完成数 |
| 22 | `rptd_surg_opr_24h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术记录24小时内完成数 |
| 23 | `rptd_dis_24h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院记录24小时内完成数 |
| 24 | `rptd_fp_24h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 病案首页24小时内完成数 |
| 25 | `rptd_ctmri_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受CT/MRI检查的归档病案数 |
| 26 | `rptd_ctmri_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CT/MRI检查记录符合数 |
| 27 | `rptd_path_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 开展病理检查的归档病案数 |
| 28 | `rptd_path_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 病理检查记录符合数 |
| 29 | `rptd_bac_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 开展细菌培养检查的归档病案数 |
| 30 | `rptd_bac_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 细菌培养检查记录符合数 |
| 31 | `rptd_atb_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用抗菌药物的归档病案数 |
| 32 | `rptd_atb_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抗菌药物使用记录符合数 |
| 33 | `rptd_chemo_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受恶性肿瘤化学治疗的归档病案数 |
| 34 | `rptd_chemo_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 恶性肿瘤化学治疗记录符合数 |
| 35 | `rptd_radio_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受恶性肿瘤放射治疗的归档病案数 |
| 36 | `rptd_radio_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 恶性肿瘤放射治疗记录符合数 |
| 37 | `rptd_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者归档病案数 |
| 38 | `rptd_surg_rcd_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术相关记录完整数 |
| 39 | `rptd_impl_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 使用植入物的归档病案数 |
| 40 | `rptd_impl_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 植入物相关记录符合数 |
| 41 | `rptd_blood_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 存在临床用血的归档病案数 |
| 42 | `rptd_blood_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床用血相关记录符合数 |
| 43 | `rptd_wr_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 医师查房记录完整数 |
| 44 | `rptd_rsc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受抢救的归档病案数 |
| 45 | `rptd_rsc_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抢救记录及时完成数 |
| 46 | `rptd_rcd_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 归档病历内容完整数 |
| 47 | `rptd_dx_corr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 主要诊断填写正确数 |
| 48 | `rptd_dxcd_corr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 主要诊断编码正确数 |
| 49 | `rptd_surg_fill_corr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 主要手术填写正确数 |
| 50 | `rptd_surg_cd_corr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 主要手术编码正确数 |
| 51 | `rptd_cpy_err_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 不合理复制病历数 |
| 52 | `rptd_ic_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 存在知情同意书签署的归档病案数 |
| 53 | `rptd_ic_sign_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 知情同意书规范签署数 |
| 54 | `rptd_a_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 甲级归档病案数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；54 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
