# ads_inp_neu_ci_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_neu_ci_d` |
| 对象类型 | TABLE |
| 表注释 | ads_神经系统(neu)_脑梗死汇总 |
| 字段数 | 57 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `age_segment_key` | numeric | — | 19 | 0 | 否 | 否 | — | 年龄分段代理键 |
| 10 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 11 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 12 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 13 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 14 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 15 | `ci_nihss_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院时NIHSS评估完成住院脑梗死患者例数 |
| 16 | `ci_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院脑梗死患者例数 |
| 17 | `ci_24hed_ct30m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内急诊就诊30分钟内头颅CT完成住院脑梗死患者例数 |
| 18 | `ci_24hed_hcct_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内急诊就诊行头颅CT住院脑梗死患者例数 |
| 19 | `ci_24hed_lab45m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内急诊就诊45分钟内实验室检查完成住院脑梗死患者例数 |
| 20 | `ci_24hed_hlab_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内急诊就诊行实验室检查住院脑梗死患者例数 |
| 21 | `ci_45h_ivt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病4.5小时内静脉溶栓治疗住院脑梗死患者例数 |
| 22 | `ci_45h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病4.5小时内到院住院脑梗死患者例数 |
| 23 | `ci_ivt_dnt60_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | DNT小于60分钟静脉溶栓住院脑梗死患者例数 |
| 24 | `ci_ivt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 静脉溶栓治疗住院脑梗死患者例数 |
| 25 | `ci_6h_alvo_evt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病6小时内行血管内治疗前循环大血管闭塞住院脑梗死患者例数 |
| 26 | `ci_6h_alvo_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病6小时内到院前循环大血管闭塞住院脑梗死患者例数 |
| 27 | `ci_apt48_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院48小时内抗血小板药物治疗住院脑梗死患者例数 |
| 28 | `ci_ndis_dapt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内双重强化抗血小板治疗非致残性住院脑梗死患者例数 |
| 29 | `ci_ndis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院非致残性脑梗死患者例数 |
| 30 | `ci_nwlk_dvt48_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院48小时内DVT预防不能自行行走住院脑梗死患者例数 |
| 31 | `ci_nwlk_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 不能自行行走住院脑梗死患者例数 |
| 32 | `ci_vasc7_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院7天内血管评价完成住院脑梗死患者例数 |
| 33 | `ci_statin_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间他汀类药物治疗住院脑梗死患者例数 |
| 34 | `ci_af_acg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间抗凝治疗脑梗死合并房颤患者例数 |
| 35 | `ci_af_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院脑梗死合并房颤患者例数 |
| 36 | `ci_swlw_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 进食、水前吞咽功能筛查完成住院脑梗死患者例数 |
| 37 | `ci_rehab_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 康复评估完成住院脑梗死患者例数 |
| 38 | `ci_disat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院时抗栓药物治疗住院脑梗死患者例数 |
| 39 | `ci_disstat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院时他汀类药物治疗住院脑梗死患者例数 |
| 40 | `ci_htn_ahtn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院时降压药物治疗合并高血压住院脑梗死患者例数 |
| 41 | `ci_htn_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 合并高血压住院脑梗死患者例数 |
| 42 | `ci_dm_adm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院时降糖药物治疗合并糖尿病住院脑梗死患者例数 |
| 43 | `ci_dm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 合并糖尿病住院脑梗死患者例数 |
| 44 | `ci_af_disacg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院时抗凝药物治疗脑梗死合并房颤患者例数 |
| 45 | `dth_ci_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院脑梗死在院死亡例数 |
| 46 | `ci_24hevt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗住院脑梗死患者例数 |
| 47 | `ci_24h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内收治住院脑梗死患者例数 |
| 48 | `ci_24hevt_pimg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术前影像评估完成住院脑梗死患者例数 |
| 49 | `ci_24hevt_dpt90_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗入院至动脉穿刺90分钟内住院脑梗死患者例数 |
| 50 | `ci_24hevt_prt60_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗穿刺至再灌注60分钟内住院脑梗死患者例数 |
| 51 | `ci_24hevt_recan_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后即刻脑血管造影提示靶血管成功再通住院脑梗死患者例数 |
| 52 | `ci_24hevt_neoem_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术中新发部位栓塞住院脑梗死患者例数 |
| 53 | `ci_24hevt_sich_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后症状性颅内出血住院脑梗死患者例数 |
| 54 | `ci_24hevt_mrs90_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后90天mRS评估完成住院脑梗死患者例数 |
| 55 | `ci_24hevt_mrs02_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后90天mRS良好预后住院脑梗死患者例数 |
| 56 | `dth_ci_24hevt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后住院期间死亡脑梗死患者例数 |
| 57 | `ci_24hevt_dth90_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病24小时内行血管内治疗术后90天死亡脑梗死患者例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；57 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
