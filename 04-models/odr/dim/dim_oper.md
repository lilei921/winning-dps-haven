# dim_oper

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DIM |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dim_oper` |
| 对象类型 | TABLE |
| 表注释 | dim_手术麻醉(oper)_手术信息 |
| 字段数 | 65 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `oper_no` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | 医院代码 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | 数据加载日期 |
| 5 | `oper_key` | numeric | — | 19 | 0 | 否 | 是 | — | 手术代理键 |
| 6 | `oper_no` | character varying | 64 | — | — | 是 | 是 | — | 手术代码 |
| 7 | `oper_name` | character varying | 256 | — | — | 否 | 是 | — | 手术名称 |
| 8 | `oper_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 手术等级编码 |
| 9 | `oper_grade_name` | character varying | 100 | — | — | 否 | 否 | — | 手术等级名称 |
| 10 | `cas_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 颈动脉支架置入术标志 |
| 11 | `dsa_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脑血管造影术标志 |
| 12 | `gli_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胶质瘤切除术标志 |
| 13 | `cag_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 单纯冠脉造影手术患者标志 |
| 14 | `day_surgery_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 日间手术标志 |
| 15 | `mas_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 微创手术标志 |
| 16 | `thr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 髋关节置换术 |
| 17 | `cs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 剖宫产标志 |
| 18 | `lc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肺癌（手术治疗）标志 |
| 19 | `tc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲状腺癌（手术治疗)标志 |
| 20 | `bc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乳腺癌（手术治疗）标志 |
| 21 | `avr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 主动脉瓣置换术标志 |
| 22 | `mvr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 二尖瓣置换术标志 |
| 23 | `asd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 房间隔缺损手术标志 |
| 24 | `vsd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 室间隔缺损手术标志 |
| 25 | `men_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脑膜瘤（初发手术治疗）标志 |
| 26 | `pa_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 垂体腺瘤（初发手术治疗）标志 |
| 27 | `ep_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 异位妊娠（手术治疗）标志 |
| 28 | `um_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 子宫肌瘤（手术治疗）标志 |
| 29 | `gc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胃癌（手术治疗）标志 |
| 30 | `tn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 甲状腺结节（手术治疗）标志 |
| 31 | `pacg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 原发性急性闭角型青光眼（手术治疗）标志 |
| 32 | `coc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 结肠癌（手术治疗）标志 |
| 33 | `ddh_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发育性髋关节发育不 良（手术治疗）标志 |
| 34 | `pt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 腮腺肿瘤（手术治疗）标志 |
| 35 | `tcss_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 舌鳞状细胞癌（手术治疗）标志 |
| 36 | `oit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 口腔种植术标志 |
| 37 | `cc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 宫颈癌（手术治疗）标志 |
| 38 | `lut_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肺脏移植技术标志 |
| 39 | `lit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肝脏移植技术标志 |
| 40 | `asct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 异基因造血干细胞移植技术标志 |
| 41 | `lat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 同种胰岛移植技术标志 |
| 42 | `stt_of_ams_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 同种异体运动系统结构性组织移植技术标志 |
| 43 | `act_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 同种异体角膜移植技术标志 |
| 44 | `grt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 性别重置技术标志 |
| 45 | `proton_heavy_iar_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 质子和重离子加速器放射治疗标志 |
| 46 | `rpit_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放射性粒子植入治疗标志 |
| 47 | `tat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肿瘤消融治疗标志 |
| 48 | `vat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心室辅助技术标志 |
| 49 | `sys_soid` | character varying | 32 | — | — | 是 | 是 | — | 系统ID |
| 50 | `is_current` | numeric | — | 4 | 0 | 否 | 否 | 1 | 是否有效 |
| 51 | `surg_type_code` | character varying | 64 | — | — | 否 | 否 | — | 手术类型代码 |
| 52 | `surg_type_no` | character varying | 64 | — | — | 否 | 否 | — | 手术类型编码 |
| 53 | `surg_type_name` | character varying | 128 | — | — | 否 | 否 | — | 手术类型名称 |
| 54 | `category_code` | character varying | 64 | — | — | 否 | 否 | — | 类别代码 |
| 55 | `category_no` | character varying | 64 | — | — | 否 | 否 | — | 类别编码 |
| 56 | `category_name` | character varying | 128 | — | — | 否 | 否 | — | 类别名称 |
| 57 | `stat_standard_oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 标准代理健 |
| 58 | `stat_standard_oper_no` | character varying | 64 | — | — | 否 | 否 | — | 标准编码 |
| 59 | `stat_standard_oper_name` | character varying | 128 | — | — | 否 | 否 | — | 标准名称 |
| 60 | `stat_oper_grade_no` | character varying | 64 | — | — | 否 | 否 | — | 标准手术等级编码 |
| 61 | `stat_oper_grade_name` | character varying | 100 | — | — | 否 | 否 | — | 标准手术等级名称 |
| 62 | `stat_surg_type_no` | character varying | 64 | — | — | 否 | 否 | — | 标准手术类型编码 |
| 63 | `stat_surg_type_name` | character varying | 128 | — | — | 否 | 否 | — | 标准手术类型名称 |
| 64 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院机构SOID |
| 65 | `source_oper_no` | character varying | 64 | — | — | 否 | 否 | — | 原手术代码 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；65 列，主键 hosp_scope_soid, sys_soid, oper_no。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
