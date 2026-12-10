# ads_medtech_ris_ri_report_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_medtech_ris_ri_report_d` |
| 对象类型 | TABLE |
| 表注释 | ads_医技(medtech)_放射影像检查报告 |
| 字段数 | 26 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间维度键(报告发布时间) |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 省份地址维度键 |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 城市地址维度键 |
| 11 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 区县地址维度键 |
| 12 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生维度键(就诊主治医生) |
| 13 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 14 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别维度键 |
| 15 | `ct_mri_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CT和MRI检查报告数 |
| 16 | `artifact_ct_mri_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出现不良伪影的CT和MRI检查报告数 |
| 17 | `emg_xray_ct_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 急诊X线和CT检查报告数 |
| 18 | `emg_xray_ct_2h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 2小时内完成的急诊X线和CT检查报告数 |
| 19 | `rad_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射影像检查报告数 |
| 20 | `rad_std_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 书写规范的放射影像检查报告数 |
| 21 | `rad_cv_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 放射影像危急值报告数 |
| 22 | `rad_cv_10m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 10分钟内完成通报的放射影像危急值报告数 |
| 23 | `mri_pros_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 前列腺病变磁共振检查报告数 |
| 24 | `mri_pros_pi_rads_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PI-RADS分类的前列腺病变磁共振检查报告数 |
| 25 | `mg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺钼靶检查报告数 |
| 26 | `mg_bi_rads_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | BI-RADS分类的乳腺钼靶检查报告数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；26 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
