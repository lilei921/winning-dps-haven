# dws_inp_endocr_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_endocr_d` |
| 对象类型 | TABLE |
| 表注释 | 内分泌科住院出院业务汇总表 |
| 字段数 | 34 |
| 主键 | `sys_soid`, `hosp_scope_soid`, `encounter_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 院区编码 (机构标识) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 (系统标识) |
| 3 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 (就诊唯一标识) |
| 4 | `pat_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 (患者源系统ID) |
| 5 | `hospital_key` | numeric | — | 19 | 0 | 否 | 是 | — | 机构维度键 (关联dim_hospital) |
| 6 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间维度键 (关联dim_time) |
| 7 | `dept_key` | numeric | — | 19 | 0 | 否 | 是 | — | 科室维度键 (关联dim_dept) |
| 8 | `endo_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 内分泌科出院标志 (1:是,0:否) |
| 9 | `endo_t2dm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 2型糖尿病标志 (病种:2型糖尿病标志) |
| 10 | `endo_gd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲亢标志 (病种:甲亢标志) |
| 11 | `endo_tao_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲状腺功能障碍性突眼标志 (病种:甲状腺功能障碍性突眼标志) |
| 12 | `endo_thca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲状腺癌标志 (病种:甲状腺癌标志) |
| 13 | `endo_rh_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 难治性高血压标志 (病种:难治性高血压标志) |
| 14 | `endo_acro_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肢端肥大症标志 (病种:肢端肥大症标志) |
| 15 | `endo_cs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 库欣综合征标志 (病种:库欣综合征标志) |
| 16 | `endo_op_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 骨质疏松症标志 (病种:骨质疏松症标志) |
| 17 | `endo_t2dm_cv_scrn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 血糖血压血脂监测完成标志 (条件:2型糖尿病完成血糖血压血脂监测标志) |
| 18 | `endo_t2dm_dr_scrn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 视网膜病变筛查完成标志 (条件:2型糖尿病完成视网膜病变筛查标志) |
| 19 | `endo_t2dm_dkd_eval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 糖尿病肾病评估完成标志 (条件:2型糖尿病完成糖尿病肾病评估标志) |
| 20 | `endo_t2dm_dpn_eval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 周围神经病变评估完成标志 (条件:2型糖尿病完成周围神经病变评估标志) |
| 21 | `endo_t2dm_as_eval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 动脉粥样硬化病变评估完成标志 (条件:2型糖尿病完成动脉粥样硬化病变评估标志) |
| 22 | `endo_t2dm_df_eval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 糖尿病足评估完成标志 (条件:2型糖尿病完成糖尿病足评估标志) |
| 23 | `endo_t2dm_sevcomp_mdt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 难治严重并发症MDT完成标志 (条件:2型糖尿病完成难治严重并发症MDT标志) |
| 24 | `endo_gd_trab_test_flag` | numeric | — | 4 | 0 | 否 | 否 | — | TRAb/TSI抗体检测完成标志 (条件:甲亢完成TRAb/TSI抗体检测标志) |
| 25 | `endo_tao_img_coll_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 标准化眼征图像采集完成标志 (条件:甲状腺功能障碍性突眼完成标准化眼征图像采集标志) |
| 26 | `endo_thca_cyto_test_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 细胞学基因检查完成标志 (条件:甲状腺癌完成细胞学基因检查标志) |
| 27 | `endo_rh_arr_test_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肾素醛固酮比值(ARR)检测完成标志 (条件:难治性高血压完成肾素醛固酮比值(ARR)检测标志) |
| 28 | `endo_acro_igf1_test_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IGF-1检测完成标志 (条件:肢端肥大症完成IGF-1检测标志) |
| 29 | `endo_cs_dex_test_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 地塞米松试验完成标志 (条件:库欣综合征完成地塞米松试验标志) |
| 30 | `endo_op_frax_eval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 骨折风险评估完成标志 (条件:骨质疏松症完成骨折风险评估标志) |
| 31 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 32 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 33 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 34 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；34 列，主键 sys_soid, hosp_scope_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
