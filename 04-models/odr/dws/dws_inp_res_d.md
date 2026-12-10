# dws_inp_res_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_res_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院(inp)_呼吸内科业务信息 |
| 字段数 | 52 |
| 主键 | `sys_soid`, `encounter_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 2 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 3 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 4 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 5 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 7 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 8 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 9 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 0:否,1:是 |
| 10 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 11 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 12 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 13 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 16 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 17 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 18 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 急诊/门诊/住院/体检等 |
| 19 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 核心时间字段 |
| 20 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 关联dim_dept |
| 21 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 出院科室 |
| 22 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 出院科室 |
| 23 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 出院科室名称 |
| 24 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 关联dim_doctor |
| 25 | `doctor_id` | character varying | 64 | — | — | 否 | 否 | — | 主治医生标识 |
| 26 | `doctor_no` | character varying | 64 | — | — | 否 | 否 | — | 主治医生编码 |
| 27 | `doctor_name` | character varying | 128 | — | — | 否 | 否 | — | 主治医生名称 |
| 28 | `primary_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主诊断代理键 关联dim_diag |
| 29 | `primary_diag_code` | character varying | 64 | — | — | 否 | 否 | — | 主诊断代码 |
| 30 | `primary_diag_name` | character varying | 128 | — | — | 否 | 否 | — | 主诊断名称 |
| 31 | `pte_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急性PTE标志 主诊断∈{I26 急性肺血栓栓塞症} |
| 32 | `aecopd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 慢阻肺急性加重标志 主诊断∈{J44 慢性阻塞性肺疾病伴急性加重} |
| 33 | `copd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 慢阻肺标志 主诊断∈{J44 慢性阻塞性肺疾病} |
| 34 | `cap_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CAP标志 主诊断∈{J18.9 社区获得性肺炎} |
| 35 | `pte_dxchk_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急性PTE确诊检查完成标志 CT肺动脉造影/放射性核素肺通气灌注扫描/磁共振肺动脉造影/肺动脉造影中任一项 |
| 36 | `dvt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 深静脉血栓相关检查完成标志 静脉超声/CT静脉造影/放射性核素静脉显象/磁共振静脉造影/静脉造影中任一项 |
| 37 | `pte_rstrat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危险分层相关检查完成标志 影像学检查（超声心动图/CT肺动脉造影）+心脏生物学标志物（BNP/NT-proBNP/肌钙蛋白） |
| 38 | `throm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 溶栓治疗标志 住院期间使用阿替普酶/瑞替普酶/尿激酶/链激酶等溶栓药物 |
| 39 | `pte_hrisk_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 高危急性PTE患者标志 出现休克或持续性低血压（收缩压<90mmHg或下降≥40mmHg，持续≥15分钟） |
| 40 | `acgl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗凝治疗标志 住院期间使用肝素/低分子肝素/华法林/利伐沙班/达比加群等抗凝药物 |
| 41 | `pte_mbleed_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 大出血标志 致死性出血/重要部位器官出血/血红蛋白下降≥20g/L或需输≥2U全血或红细胞/手术部位出血需再次手术 |
| 42 | `abg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 动脉血气分析检查完成标志 住院期间至少完成一次动脉血气分析 |
| 43 | `chest_img_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胸部影像学检查完成标志 住院期间完成胸部X线/CT检查 |
| 44 | `ecg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心电图检查完成标志 住院期间完成心电图检查 |
| 45 | `echo_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 超声心动图检查完成标志 住院期间完成超声心动图检查 |
| 46 | `precltr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗感染治疗前病原学送检标志 痰/肺泡灌洗液/胸腔积液涂片培养、鼻咽拭子病毒检测、非典型病原体检测、血培养中任一项，且送检时间早于首次抗感染药物使用时间 |
| 47 | `nebbd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 雾化吸入支气管扩张剂标志 |
| 48 | `imv_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有创机械通气标志 住院期间使用有创机械通气治疗（气管插管/经气管切开机械通气） |
| 49 | `dth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院死亡标志 出院方式=死亡 |
| 50 | `cap_seveval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CAP严重程度评估标志 住院期间完成CURB-65/CRB/PSI评分系统中任一项评估 |
| 51 | `cap_lowrisk_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 低危CAP患者标志 CURB-65评分0-1分/CRB评分0分/PSI评分≤90分 |
| 52 | `mv_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 机械通气标志 住院期间接受无创/有创机械通气治疗 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；52 列，主键 sys_soid, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
